//! Authoritative commands and persistence for the first development scenario.
//! No front end supplies dice, changes inventory or writes campaign tables.
use rusqlite::{Connection, OpenFlags, OptionalExtension, TransactionBehavior, params};
use serde::{Deserialize, Serialize};
use std::{error::Error, fmt, fs::OpenOptions, path::Path, time::Duration};

pub mod combat;
mod dice;

pub type Result<T> = std::result::Result<T, Fault>;

#[derive(Debug)]
pub struct Fault(pub String);
impl fmt::Display for Fault {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.0)
    }
}
impl Error for Fault {}
impl From<rusqlite::Error> for Fault {
    fn from(value: rusqlite::Error) -> Self {
        Self(value.to_string())
    }
}
impl From<serde_json::Error> for Fault {
    fn from(value: serde_json::Error) -> Self {
        Self(value.to_string())
    }
}
fn reject<T>(message: &str) -> Result<T> {
    Err(Fault(message.into()))
}

#[derive(Clone, Debug, Serialize, Deserialize)]
pub struct Actor {
    pub id: String,
    pub name: String,
    pub search_bonus: i32,
}
#[derive(Clone, Debug, Serialize, Deserialize)]
pub struct Location {
    pub id: String,
    pub name: String,
    pub description: String,
    pub exits: Vec<String>,
}
#[derive(Deserialize)]
struct Adventure {
    id: String,
    title: String,
    objective: String,
    locations: Vec<Location>,
    party: Vec<Actor>,
}
fn adventure() -> Adventure {
    serde_json::from_str(include_str!("../../../content/observatory.json"))
        .expect("the bundled adventure is validated by the test suite")
}

#[derive(Clone, Debug, PartialEq, Eq, Serialize, Deserialize)]
#[serde(tag = "kind", rename_all = "snake_case", deny_unknown_fields)]
pub enum Action {
    Move { destination: String },
    AskKeeper,
    Search,
    Unlock,
    TakeChart,
    ReturnChart,
    Challenge { tie_order: Vec<String> },
    Attack { target: String },
    PassTurn,
    Yield,
    ReactShield { decision_id: String, cast: bool },
    WaitKnockouts,
}
impl Action {
    /// Core-owned wording for reviewing a model's interpretation.
    pub fn description(&self) -> String {
        match self {
            Self::Move { destination } => format!("Move the party to {destination}"),
            Self::AskKeeper => "Ask Keeper Sen about the observatory".into(),
            Self::Search => "Search the instrument hall".into(),
            Self::Unlock => "Unlock the stair door with the party's key".into(),
            Self::TakeChart => "Take the survey chart".into(),
            Self::ReturnChart => "Return the survey chart to Keeper Sen".into(),
            Self::Challenge { tie_order } => format!("Begin training combat; PC initiative ties use {}", tie_order.join(", ")),
            Self::Attack { target } => format!("Make one melee attack against {target}"),
            Self::PassTurn => "End this character's turn without attacking".into(),
            Self::Yield => "Yield and end the training encounter".into(),
            Self::ReactShield { cast, .. } => if *cast { "Cast Shield, spending a reaction and one spell slot" } else { "Decline Shield and resolve the pending attack" }.into(),
            Self::WaitKnockouts => "Wait one hour for knocked-out party members to wake, without healing or restoring slots".into(),
        }
    }
}
#[derive(Clone, Debug, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Command {
    pub request_id: String,
    pub expected_revision: u64,
    pub actor: String,
    pub action: Action,
}
#[derive(Clone, Debug, PartialEq, Eq, Serialize, Deserialize)]
pub struct Receipt {
    pub request_id: String,
    pub revision: u64,
    pub actor: String,
    pub message: String,
    pub roll: Option<Check>,
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    pub combat_events: Vec<combat::Event>,
}
#[derive(Clone, Debug, PartialEq, Eq, Serialize, Deserialize)]
pub struct Check {
    pub die: u32,
    pub bonus: i32,
    pub target: i32,
    pub success: bool,
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
pub struct Narration {
    pub request_id: String,
    pub revision: u64,
    pub text: String,
}

// Never return this serialized save to a narrator or player-facing query.
#[derive(Clone, Debug, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
struct State {
    format: u32,
    content: String,
    revision: u64,
    rng: u64,
    location: String,
    key: bool,
    searched: bool,
    unlocked: bool,
    chart: bool,
    complete: bool,
    journal: Vec<String>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    combat: Option<combat::Combat>,
    #[serde(default)]
    waited_seconds: u64,
}
#[derive(Debug, Serialize)]
pub struct View {
    pub title: String,
    pub objective: String,
    pub revision: u64,
    pub location: Location,
    pub party: Vec<Actor>,
    pub inventory: Vec<String>,
    pub journal: Vec<String>,
    pub complete: bool,
    pub available_actions: Vec<Action>,
    pub action_actor: String,
    pub combat: Option<combat::CombatView>,
    pub waited_seconds: u64,
}

impl State {
    fn validate(&self) -> Result<()> {
        if self.format != 1 || self.content != adventure().id {
            return reject("Unsupported campaign or content version; the save was not changed.");
        }
        if !adventure().locations.iter().any(|l| l.id == self.location)
            || (self.complete && self.chart)
        {
            return reject("Invalid campaign state.");
        }
        if let Some(combat) = &self.combat {
            combat.validate()?;
            if combat.active() && (self.location != "hall" || self.complete) {
                return reject("Active encounter is outside its supported location.");
            }
        }
        Ok(())
    }

    // SplitMix64, with rejection sampling to avoid modulo bias. Persisted for
    // reproducible development sessions; not a production randomness contract.
    fn d20(&mut self) -> u32 {
        dice::roll(&mut self.rng, 20)
    }

    fn apply(&mut self, command: &Command) -> Result<Receipt> {
        let content = adventure();
        let actor = content
            .party
            .iter()
            .find(|a| a.id == command.actor)
            .ok_or_else(|| Fault("Unknown party member.".into()))?;
        if self.complete && !matches!(command.action, Action::WaitKnockouts) {
            return reject("This scenario is complete.");
        }
        let mut roll = None;
        let mut combat_events = Vec::new();
        let message = if let Some(combat) = self.combat.as_mut().filter(|c| c.active()) {
            combat.apply(
                &command.actor,
                &command.action,
                &mut self.rng,
                &mut combat_events,
            )?;
            let status = combat.view();
            if let Some(p) = status.pending {
                format!(
                    "The sentinel hits {}; awaiting that character's Shield decision before damage.",
                    p.target
                )
            } else if let Some(outcome) = status.outcome {
                format!("Training encounter ended: {outcome:?}.")
            } else {
                format!(
                    "Training round {}, turn {}: {} acts next. See mechanical history for rolls and damage.",
                    status.round,
                    status.turn,
                    status.current_actor.unwrap()
                )
            }
        } else if matches!(command.action, Action::WaitKnockouts) {
            self.combat
                .as_mut()
                .ok_or_else(|| Fault("No training encounter to recover from.".into()))?
                .rest_knockouts(&mut combat_events)?;
            self.waited_seconds = self
                .waited_seconds
                .checked_add(3600)
                .ok_or_else(|| Fault("Campaign time limit reached.".into()))?;
            "One quiet hour passes. Knocked-out party members wake at 1 HP; no HP or spell slots are restored.".into()
        } else {
            if self
                .combat
                .as_ref()
                .is_some_and(|c| !c.conscious(&command.actor))
            {
                return reject(
                    "That character is unconscious. Choose another conscious member or wait after combat.",
                );
            }
            match &command.action {
                Action::Challenge { tie_order } => {
                    if self.location != "hall" || self.combat.is_some() {
                        return reject(
                            "The training sentinel can be challenged once, in the instrument hall.",
                        );
                    }
                    self.combat = Some(combat::Combat::start(
                        &mut self.rng,
                        tie_order,
                        &mut combat_events,
                    )?);
                    "The party challenges the training sentinel. All melee attacks in this encounter use knockout; yielding is allowed on a PC turn.".into()
                }
                Action::Attack { .. }
                | Action::PassTurn
                | Action::Yield
                | Action::ReactShield { .. } => {
                    return reject("There is no active training encounter.");
                }
                Action::WaitKnockouts => unreachable!(),
                Action::Move { destination } => {
                    let room = content
                        .locations
                        .iter()
                        .find(|l| l.id == self.location)
                        .unwrap();
                    if !room.exits.contains(destination) {
                        return reject("There is no route to that location.");
                    }
                    if destination == "dome" && !self.unlocked {
                        return reject("The stair door is locked.");
                    }
                    self.location = destination.clone();
                    format!(
                        "The party enters {}.",
                        content
                            .locations
                            .iter()
                            .find(|l| &l.id == destination)
                            .unwrap()
                            .name
                    )
                }
                Action::AskKeeper => {
                    if self.location != "courtyard" {
                        return reject("Keeper Sen is in the courtyard.");
                    }
                    if self.key {
                        return reject("The party already has a stair key.");
                    }
                    self.key = true;
                    "Sen offers a stair key: 'The chart is in the dome. Bring it here if you find it.'"
                    .into()
                }
                Action::Search => {
                    if self.location != "hall" {
                        return reject(
                            "Only the instrument hall has a search procedure in this slice.",
                        );
                    }
                    if self.searched {
                        return reject("The instrument hall has already been searched.");
                    }
                    if self.key {
                        return reject("The party already has a stair key.");
                    }
                    let die = self.d20();
                    let success = die as i32 + actor.search_bonus >= 12;
                    roll = Some(Check {
                        die,
                        bonus: actor.search_bonus,
                        target: 12,
                        success,
                    });
                    self.searched = true;
                    if success {
                        self.key = true;
                        "A spare stair key is found beneath a loose instrument tray.".into()
                    } else {
                        "The search finds no key. Keeper Sen remains available in the courtyard."
                            .into()
                    }
                }
                Action::Unlock => {
                    if self.location != "hall" || !self.key || self.unlocked {
                        return reject(
                            "Unlock requires a stair key and a locked door in the instrument hall.",
                        );
                    }
                    self.unlocked = true;
                    "The stair door is unlocked; the key is retained.".into()
                }
                Action::TakeChart => {
                    if self.location != "dome" || self.chart {
                        return reject("There is no chart to take here.");
                    }
                    self.chart = true;
                    "The survey chart is added to the party inventory.".into()
                }
                Action::ReturnChart => {
                    if self.location != "courtyard" || !self.chart {
                        return reject(
                            "Return requires the chart and Keeper Sen in the courtyard.",
                        );
                    }
                    self.chart = false;
                    self.complete = true;
                    "Sen receives the survey chart. The observatory task is complete.".into()
                }
            }
        };
        self.revision = self
            .revision
            .checked_add(1)
            .filter(|r| *r <= i64::MAX as u64)
            .ok_or_else(|| Fault("Campaign revision limit reached.".into()))?;
        self.journal.push(message.clone());
        Ok(Receipt {
            request_id: command.request_id.clone(),
            revision: self.revision,
            actor: command.actor.clone(),
            message,
            roll,
            combat_events,
        })
    }

    fn view(&self) -> View {
        self.view_as(None)
    }

    fn view_as(&self, selected_actor: Option<&str>) -> View {
        let content = adventure();
        let mut location = content
            .locations
            .iter()
            .find(|l| l.id == self.location)
            .unwrap()
            .clone();
        if self.location == "hall" && self.unlocked {
            location.description = "Dust covers abandoned instruments. The stair door is unlocked; stairs lead to the dome and the courtyard lies behind you.".into();
        }
        if self.location == "hall" && self.combat.is_none() {
            location.description.push_str(
                " A dormant training sentinel can be challenged; it does not guard the stairs.",
            );
        }
        if self.location == "dome" && self.chart {
            location.description =
                "The chart cabinet is empty. Stairs lead down to the instrument hall.".into();
        }
        let mut actions: Vec<Action> = location
            .exits
            .iter()
            .map(|destination| Action::Move {
                destination: destination.clone(),
            })
            .collect();
        actions.extend([
            Action::AskKeeper,
            Action::Search,
            Action::Unlock,
            Action::TakeChart,
            Action::ReturnChart,
            Action::Challenge {
                tie_order: content.party.iter().map(|p| p.id.clone()).collect(),
            },
            Action::Attack {
                target: "sentinel".into(),
            },
            Action::PassTurn,
            Action::Yield,
            Action::WaitKnockouts,
        ]);
        let combat_view = self.combat.as_ref().map(|c| c.view());
        if let Some(p) = combat_view.as_ref().and_then(|c| c.pending.as_ref()) {
            actions.extend([
                Action::ReactShield {
                    decision_id: p.decision_id.clone(),
                    cast: true,
                },
                Action::ReactShield {
                    decision_id: p.decision_id.clone(),
                    cast: false,
                },
            ]);
        }
        let default_actor = self
            .combat
            .as_ref()
            .and_then(|c| c.required_actor())
            .map(str::to_string)
            .or_else(|| {
                content
                    .party
                    .iter()
                    .find(|p| self.combat.as_ref().is_none_or(|c| c.conscious(&p.id)))
                    .map(|p| p.id.clone())
            })
            .unwrap_or_else(|| content.party[0].id.clone());
        let action_actor = selected_actor.unwrap_or(&default_actor).to_string();
        // Use the same validation for affordances and submitted commands.
        actions.retain(|action| {
            self.clone()
                .apply(&Command {
                    request_id: "projection".into(),
                    expected_revision: self.revision,
                    actor: action_actor.clone(),
                    action: action.clone(),
                })
                .is_ok()
        });
        let mut inventory = Vec::new();
        if self.key {
            inventory.push("Stair key".into());
        }
        if self.chart {
            inventory.push("Survey chart".into());
        }
        View {
            title: content.title,
            objective: content.objective,
            revision: self.revision,
            location,
            party: content.party,
            inventory,
            journal: self.journal.clone(),
            complete: self.complete,
            available_actions: actions,
            action_actor,
            combat: combat_view,
            waited_seconds: self.waited_seconds,
        }
    }
}

pub struct Campaign {
    connection: Connection,
}
impl Campaign {
    /// Reserve a new file; never overwrite a player's existing campaign.
    pub fn create(path: impl AsRef<Path>, seed: u64) -> Result<Self> {
        OpenOptions::new()
            .write(true)
            .create_new(true)
            .open(path.as_ref())
            .map_err(|e| Fault(format!("Cannot create a new campaign: {e}")))?;
        let mut connection = Connection::open_with_flags(
            path,
            OpenFlags::SQLITE_OPEN_READ_WRITE | OpenFlags::SQLITE_OPEN_NO_MUTEX,
        )?;
        connection.busy_timeout(Duration::from_secs(5))?;
        let tx = connection.transaction_with_behavior(TransactionBehavior::Immediate)?;
        tx.execute_batch(
            "CREATE TABLE campaign (id INTEGER PRIMARY KEY CHECK (id=1), state TEXT NOT NULL);
            CREATE TABLE ledger (request_id TEXT PRIMARY KEY, revision INTEGER NOT NULL UNIQUE,
                command TEXT NOT NULL, receipt TEXT NOT NULL);
            PRAGMA user_version=1;",
        )?;
        let state = State {
            format: 1,
            content: adventure().id,
            revision: 0,
            rng: seed,
            location: "courtyard".into(),
            key: false,
            searched: false,
            unlocked: false,
            chart: false,
            complete: false,
            journal: Vec::new(),
            combat: None,
            waited_seconds: 0,
        };
        tx.execute(
            "INSERT INTO campaign VALUES (1, ?1)",
            [serde_json::to_string(&state)?],
        )?;
        tx.commit()?;
        Ok(Self { connection })
    }

    pub fn open(path: impl AsRef<Path>) -> Result<Self> {
        let connection = Connection::open_with_flags(
            path,
            OpenFlags::SQLITE_OPEN_READ_WRITE | OpenFlags::SQLITE_OPEN_NO_MUTEX,
        )?;
        connection.busy_timeout(Duration::from_secs(5))?;
        let version: u32 = connection.query_row("PRAGMA user_version", [], |r| r.get(0))?;
        if version != 1 {
            return reject("Unsupported database version; the save was not changed.");
        }
        let campaign = Self { connection };
        campaign.state()?;
        Ok(campaign)
    }

    fn state(&self) -> Result<State> {
        read_state(&self.connection)
    }
    pub fn view(&self) -> Result<View> {
        Ok(self.state()?.view())
    }

    /// One consistent snapshot with a catalogue validated for the player's actor.
    pub fn view_for(&self, actor: &str) -> Result<View> {
        if !adventure().party.iter().any(|a| a.id == actor) {
            return reject("Unknown party member.");
        }
        Ok(self.state()?.view_as(Some(actor)))
    }

    /// Generated prose is an optional annotation, never authoritative world state.
    /// First successful text wins; retries cannot rewrite a committed annotation.
    pub fn record_narration(&mut self, request_id: &str, text: &str) -> Result<Narration> {
        if text.trim().is_empty()
            || text.len() > 4096
            || text
                .chars()
                .any(|c| c.is_control() && c != '\n' && c != '\t')
        {
            return reject("Narration must be 1 to 4096 bytes of plain text.");
        }
        let tx = self
            .connection
            .transaction_with_behavior(TransactionBehavior::Immediate)?;
        let revision: u64 = tx.query_row(
            "SELECT revision FROM ledger WHERE request_id=?1",
            [request_id],
            |r| sql_revision(r, 0),
        )?;
        // Additive, created only on the first successful annotation write; old
        // saves remain untouched on open and retain schema/version compatibility.
        tx.execute_batch("CREATE TABLE IF NOT EXISTS narrations (request_id TEXT PRIMARY KEY REFERENCES ledger(request_id), text TEXT NOT NULL);")?;
        tx.execute(
            "INSERT OR IGNORE INTO narrations VALUES (?1,?2)",
            params![request_id, text],
        )?;
        let stored: String = tx.query_row(
            "SELECT text FROM narrations WHERE request_id=?1",
            [request_id],
            |r| r.get(0),
        )?;
        tx.commit()?;
        Ok(Narration {
            request_id: request_id.into(),
            revision,
            text: stored,
        })
    }

    pub fn narrations(&self) -> Result<Vec<Narration>> {
        let exists: bool = self.connection.query_row(
            "SELECT EXISTS(SELECT 1 FROM sqlite_master WHERE type='table' AND name='narrations')",
            [],
            |r| r.get(0),
        )?;
        if !exists {
            return Ok(Vec::new());
        }
        let mut statement = self.connection.prepare("SELECT n.request_id,l.revision,n.text FROM narrations n JOIN ledger l USING(request_id) ORDER BY l.revision")?;
        Ok(statement
            .query_map([], |r| {
                Ok(Narration {
                    request_id: r.get(0)?,
                    revision: sql_revision(r, 1)?,
                    text: r.get(2)?,
                })
            })?
            .collect::<std::result::Result<Vec<_>, _>>()?)
    }

    pub fn narration(&self, request_id: &str) -> Result<Option<Narration>> {
        let exists: bool = self.connection.query_row(
            "SELECT EXISTS(SELECT 1 FROM sqlite_master WHERE type='table' AND name='narrations')",
            [],
            |r| r.get(0),
        )?;
        if !exists {
            return Ok(None);
        }
        Ok(self.connection.query_row("SELECT n.request_id,l.revision,n.text FROM narrations n JOIN ledger l USING(request_id) WHERE n.request_id=?1",[request_id],|r|Ok(Narration {request_id:r.get(0)?,revision:sql_revision(r,1)?,text:r.get(2)?})).optional()?)
    }

    /// State, RNG, receipt and journal commit together. Replay is checked before
    /// revision so a retry after a lost response works even after later actions.
    pub fn execute(&mut self, command: &Command) -> Result<Receipt> {
        if command.request_id.is_empty() || command.request_id.len() > 128 {
            return reject("Request ID must contain 1 to 128 bytes.");
        }
        let encoded = serde_json::to_string(command)?;
        let tx = self
            .connection
            .transaction_with_behavior(TransactionBehavior::Immediate)?;
        let previous: Option<(String, String)> = tx
            .query_row(
                "SELECT command, receipt FROM ledger WHERE request_id=?1",
                [&command.request_id],
                |row| Ok((row.get(0)?, row.get(1)?)),
            )
            .optional()?;
        if let Some((old_command, old_receipt)) = previous {
            if old_command != encoded {
                return reject("Request ID was already used for a different command.");
            }
            return Ok(serde_json::from_str(&old_receipt)?);
        }
        let mut state = read_state(&tx)?;
        if state.revision != command.expected_revision {
            return reject("Stale campaign revision; refresh before acting.");
        }
        let receipt = state.apply(command)?;
        tx.execute(
            "UPDATE campaign SET state=?1 WHERE id=1",
            [serde_json::to_string(&state)?],
        )?;
        tx.execute(
            "INSERT INTO ledger VALUES (?1, ?2, ?3, ?4)",
            params![
                command.request_id,
                receipt.revision as i64,
                encoded,
                serde_json::to_string(&receipt)?
            ],
        )?;
        tx.commit()?;
        Ok(receipt)
    }

    pub fn history(&self) -> Result<Vec<Receipt>> {
        let mut query = self
            .connection
            .prepare("SELECT receipt FROM ledger ORDER BY revision")?;
        let rows = query.query_map([], |r| r.get::<_, String>(0))?;
        rows.map(|row| Ok(serde_json::from_str(&row?)?)).collect()
    }
}

fn read_state(connection: &Connection) -> Result<State> {
    let json: String =
        connection.query_row("SELECT state FROM campaign WHERE id=1", [], |r| r.get(0))?;
    let state: State = serde_json::from_str(&json)?;
    state.validate()?;
    Ok(state)
}

fn sql_revision(row: &rusqlite::Row<'_>, index: usize) -> rusqlite::Result<u64> {
    let value: i64 = row.get(index)?;
    u64::try_from(value).map_err(|e| {
        rusqlite::Error::FromSqlConversionFailure(
            index,
            rusqlite::types::Type::Integer,
            Box::new(e),
        )
    })
}

#[cfg(test)]
mod content_tests {
    use super::*;
    use std::collections::{HashSet, VecDeque};
    #[test]
    fn bundled_location_network_is_connected_and_references_exist() {
        let a = adventure();
        let ids: HashSet<_> = a.locations.iter().map(|l| l.id.clone()).collect();
        assert_eq!(ids.len(), a.locations.len());
        let mut queue = VecDeque::from(["courtyard".to_string()]);
        let mut seen = HashSet::new();
        while let Some(id) = queue.pop_front() {
            if !seen.insert(id.clone()) {
                continue;
            }
            let location = a.locations.iter().find(|l| l.id == id).unwrap();
            for exit in &location.exits {
                assert!(ids.contains(exit));
                let target = a.locations.iter().find(|l| l.id == *exit).unwrap();
                assert!(target.exits.contains(&id));
                queue.push_back(exit.clone());
            }
        }
        assert_eq!(seen, ids);
        assert_eq!(
            a.party.iter().map(|p| &p.id).collect::<HashSet<_>>().len(),
            a.party.len()
        );
    }
}
