//! Bounded, nonlethal melee encounter. No movement or arbitrary spell effects.
use crate::{Action, Fault, Result, dice, reject};
use serde::{Deserialize, Serialize};
use std::collections::HashSet;

#[derive(Clone, Debug, Serialize, Deserialize, PartialEq, Eq)]
pub struct Profile {
    pub id: String,
    pub name: String,
    pub max_hp: i32,
    pub armor_class: i32,
    pub dexterity: i32,
    pub attack_bonus: i32,
    pub damage_sides: u32,
    pub damage_bonus: i32,
    pub shield_slots: u32,
    /// Fixed five-foot squares; the supported encounter has no tactical movement.
    pub x: i32,
    pub y: i32,
}
#[derive(Deserialize)]
pub(crate) struct Definition {
    pub id: String,
    pub party: Vec<Profile>,
    pub sentinel: Profile,
}
pub(crate) fn definition() -> Definition {
    serde_json::from_str(include_str!("../../../content/sentinel.json"))
        .expect("validated bundled encounter")
}
#[derive(Clone, Debug, Serialize, Deserialize, PartialEq, Eq)]
pub struct Fighter {
    pub profile: Profile,
    pub hp: i32,
    pub unconscious: bool,
    pub slots: u32,
    pub reaction_available: bool,
    pub shield_active: bool,
}
impl Fighter {
    fn new(profile: Profile) -> Self {
        Self {
            hp: profile.max_hp,
            slots: profile.shield_slots,
            profile,
            unconscious: false,
            reaction_available: true,
            shield_active: false,
        }
    }
    pub fn armor_class(&self) -> i32 {
        self.profile.armor_class + if self.shield_active { 5 } else { 0 }
    }
    fn can_shield(&self) -> bool {
        !self.unconscious && self.reaction_available && self.slots > 0
    }
}
#[derive(Clone, Debug, Serialize, Deserialize, PartialEq, Eq)]
pub struct PendingAttack {
    pub decision_id: String,
    pub attacker: String,
    pub target: String,
    pub die: u32,
    pub bonus: i32,
    pub critical: bool,
    pub turn: u64,
}
#[derive(Clone, Debug, Serialize, Deserialize, PartialEq, Eq)]
#[serde(rename_all = "snake_case")]
pub enum Outcome {
    Victory,
    Defeat,
    Yielded,
}
#[derive(Clone, Debug, Serialize, Deserialize, PartialEq, Eq)]
#[serde(tag = "kind", rename_all = "snake_case")]
pub enum Event {
    Initiative {
        actor: String,
        die: u32,
        bonus: i32,
        total: i32,
    },
    TurnStarted {
        actor: String,
        round: u64,
        turn: u64,
    },
    AttackRolled {
        attacker: String,
        target: String,
        die: u32,
        bonus: i32,
        armor_class: i32,
        hit: bool,
        critical: bool,
    },
    ShieldCast {
        actor: String,
        slots_remaining: u32,
    },
    AttackStopped {
        target: String,
    },
    Damage {
        attacker: String,
        target: String,
        dice: Vec<u32>,
        bonus: i32,
        amount: i32,
        hp_after: i32,
        knocked_out: bool,
    },
    TurnPassed {
        actor: String,
    },
    EncounterEnded {
        outcome: Outcome,
    },
    KnockoutRestFinished,
}

#[derive(Clone, Debug, Serialize, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
pub(crate) struct Combat {
    content: String,
    fighters: Vec<Fighter>,
    order: Vec<usize>,
    cursor: usize,
    round: u64,
    turn: u64,
    pending: Option<PendingAttack>,
    outcome: Option<Outcome>,
}
#[derive(Debug, Serialize)]
pub struct CombatView {
    pub fighters: Vec<Fighter>,
    pub initiative_order: Vec<String>,
    pub current_actor: Option<String>,
    pub round: u64,
    pub turn: u64,
    pub pending: Option<PendingAttack>,
    pub outcome: Option<Outcome>,
}

pub(crate) fn attack_hits(die: u32, bonus: i32, armor_class: i32) -> bool {
    die == 20 || (die != 1 && die as i32 + bonus >= armor_class)
}

impl Combat {
    pub fn start(rng: &mut u64, tie_order: &[String], events: &mut Vec<Event>) -> Result<Self> {
        let d = definition();
        let expected: HashSet<_> = d.party.iter().map(|p| p.id.as_str()).collect();
        let supplied: HashSet<_> = tie_order.iter().map(String::as_str).collect();
        if expected != supplied || tie_order.len() != expected.len() {
            return reject("Choose a tie order containing every party member exactly once.");
        }
        let mut fighters: Vec<_> = d.party.into_iter().map(Fighter::new).collect();
        fighters.push(Fighter::new(d.sentinel));
        let mut initiative = Vec::new();
        for (index, f) in fighters.iter().enumerate() {
            let die = dice::roll(rng, 20);
            let total = die as i32 + f.profile.dexterity;
            events.push(Event::Initiative {
                actor: f.profile.id.clone(),
                die,
                bonus: f.profile.dexterity,
                total,
            });
            // Player supplies PC ties; the authored DM policy puts sentinel last on a tie.
            let priority = tie_order
                .iter()
                .position(|id| id == &f.profile.id)
                .unwrap_or(tie_order.len());
            initiative.push((index, total, priority));
        }
        initiative.sort_by(|a, b| b.1.cmp(&a.1).then(a.2.cmp(&b.2)));
        let mut c = Self {
            content: d.id,
            fighters,
            order: initiative.iter().map(|i| i.0).collect(),
            cursor: 0,
            round: 1,
            turn: 1,
            pending: None,
            outcome: None,
        };
        c.begin_turn(events);
        c.drive_enemy(rng, events)?;
        Ok(c)
    }

    pub fn validate(&self) -> Result<()> {
        let d = definition();
        let profiles: Vec<_> = d.party.into_iter().chain([d.sentinel]).collect();
        if self.content != d.id
            || self.fighters.len() != profiles.len()
            || self.fighters.iter().zip(&profiles).any(|(f, p)| {
                &f.profile != p
                    || f.hp < 1
                    || f.hp > p.max_hp
                    || f.slots > p.shield_slots
                    || (f.unconscious && f.hp != 1)
            })
            || self.order.len() != profiles.len()
            || self.order.iter().copied().collect::<HashSet<_>>() != (0..profiles.len()).collect()
            || self.cursor >= self.order.len()
            || self.turn == 0
            || self.round == 0
        {
            return reject("Invalid or unsupported encounter state.");
        }
        if let Some(p) = &self.pending {
            let Some(target) = self.fighters.iter().find(|f| f.profile.id == p.target) else {
                return reject("Invalid pending target.");
            };
            if !self.active()
                || self.current().profile.id != "sentinel"
                || p.attacker != "sentinel"
                || p.turn != self.turn
                || !(1..=20).contains(&p.die)
                || p.bonus != self.current().profile.attack_bonus
                || p.critical != (p.die == 20)
                || !target.can_shield()
                || !attack_hits(p.die, p.bonus, target.armor_class())
                || p.target == "sentinel"
                || p.decision_id != format!("sentinel-turn-{}", self.turn)
            {
                return reject("Invalid pending reaction state.");
            }
        } else if self.active() && self.current().profile.id == "sentinel" {
            return reject("Encounter stopped outside a player decision.");
        }
        Ok(())
    }

    pub fn active(&self) -> bool {
        self.outcome.is_none()
    }
    pub fn conscious(&self, actor: &str) -> bool {
        self.fighters
            .iter()
            .any(|f| f.profile.id == actor && !f.unconscious)
    }
    fn current(&self) -> &Fighter {
        &self.fighters[self.order[self.cursor]]
    }
    pub fn required_actor(&self) -> Option<&str> {
        if !self.active() {
            None
        } else if let Some(p) = &self.pending {
            Some(&p.target)
        } else {
            Some(&self.current().profile.id)
        }
    }
    pub fn view(&self) -> CombatView {
        CombatView {
            fighters: self.fighters.clone(),
            initiative_order: self
                .order
                .iter()
                .map(|i| self.fighters[*i].profile.id.clone())
                .collect(),
            current_actor: self.active().then(|| self.current().profile.id.clone()),
            round: self.round,
            turn: self.turn,
            pending: self.pending.clone(),
            outcome: self.outcome.clone(),
        }
    }
    fn begin_turn(&mut self, events: &mut Vec<Event>) {
        let f = &mut self.fighters[self.order[self.cursor]];
        f.shield_active = false;
        f.reaction_available = true;
        events.push(Event::TurnStarted {
            actor: f.profile.id.clone(),
            round: self.round,
            turn: self.turn,
        });
    }
    fn end(&mut self, outcome: Outcome, events: &mut Vec<Event>) {
        self.outcome = Some(outcome.clone());
        self.pending = None;
        events.push(Event::EncounterEnded { outcome });
    }
    fn advance(&mut self, events: &mut Vec<Event>) -> Result<()> {
        if self.fighters.last().unwrap().unconscious {
            self.end(Outcome::Victory, events);
            return Ok(());
        }
        if self
            .fighters
            .iter()
            .filter(|f| f.profile.id != "sentinel")
            .all(|f| f.unconscious)
        {
            self.end(Outcome::Defeat, events);
            return Ok(());
        }
        loop {
            self.cursor = (self.cursor + 1) % self.order.len();
            if self.cursor == 0 {
                self.round = self
                    .round
                    .checked_add(1)
                    .ok_or_else(|| Fault("Round limit reached.".into()))?;
            }
            self.turn = self
                .turn
                .checked_add(1)
                .ok_or_else(|| Fault("Turn limit reached.".into()))?;
            self.begin_turn(events);
            if !self.current().unconscious {
                return Ok(());
            }
        }
    }
    fn in_reach(&self, attacker: usize, target: usize) -> bool {
        let a = &self.fighters[attacker].profile;
        let b = &self.fighters[target].profile;
        (a.x - b.x).abs().max((a.y - b.y).abs()) <= 1
    }
    fn damage(
        &mut self,
        attacker: usize,
        target: usize,
        critical: bool,
        rng: &mut u64,
        events: &mut Vec<Event>,
    ) {
        let profile = self.fighters[attacker].profile.clone();
        let dice: Vec<_> = (0..if critical { 2 } else { 1 })
            .map(|_| dice::roll(rng, profile.damage_sides))
            .collect();
        let amount = (dice.iter().sum::<u32>() as i32 + profile.damage_bonus).max(0);
        let target = &mut self.fighters[target];
        let knocked_out = amount >= target.hp;
        // Every melee attack in this original training encounter opts for knockout.
        target.hp = (target.hp - amount).max(1);
        if knocked_out {
            target.unconscious = true;
        }
        events.push(Event::Damage {
            attacker: profile.id,
            target: target.profile.id.clone(),
            dice,
            bonus: profile.damage_bonus,
            amount,
            hp_after: target.hp,
            knocked_out,
        });
    }
    fn attack(&mut self, target: usize, rng: &mut u64, events: &mut Vec<Event>) -> Result<()> {
        let attacker = self.order[self.cursor];
        if self.fighters[target].unconscious || !self.in_reach(attacker, target) {
            return reject("Target is unconscious or outside melee reach.");
        }
        let die = dice::roll(rng, 20);
        let bonus = self.fighters[attacker].profile.attack_bonus;
        let hit = attack_hits(die, bonus, self.fighters[target].armor_class());
        events.push(Event::AttackRolled {
            attacker: self.fighters[attacker].profile.id.clone(),
            target: self.fighters[target].profile.id.clone(),
            die,
            bonus,
            armor_class: self.fighters[target].armor_class(),
            hit,
            critical: die == 20,
        });
        if hit && self.fighters[target].can_shield() {
            self.pending = Some(PendingAttack {
                decision_id: format!("sentinel-turn-{}", self.turn),
                attacker: self.fighters[attacker].profile.id.clone(),
                target: self.fighters[target].profile.id.clone(),
                die,
                bonus,
                critical: die == 20,
                turn: self.turn,
            });
            return Ok(());
        }
        if hit {
            self.damage(attacker, target, die == 20, rng, events);
        }
        self.advance(events)
    }
    fn drive_enemy(&mut self, rng: &mut u64, events: &mut Vec<Event>) -> Result<()> {
        while self.active() && self.pending.is_none() && self.current().profile.id == "sentinel" {
            // Fixed published training behavior: first conscious PC in roster order.
            let target = self
                .fighters
                .iter()
                .position(|f| f.profile.id != "sentinel" && !f.unconscious)
                .unwrap();
            self.attack(target, rng, events)?;
        }
        Ok(())
    }
    pub fn apply(
        &mut self,
        actor: &str,
        action: &Action,
        rng: &mut u64,
        events: &mut Vec<Event>,
    ) -> Result<()> {
        if !self.active() {
            return reject("The training encounter has ended.");
        }
        if let Some(pending) = self.pending.clone() {
            let Action::ReactShield { decision_id, cast } = action else {
                return reject("Resolve the pending Shield decision first.");
            };
            if actor != pending.target || decision_id != &pending.decision_id {
                return reject("Wrong actor or expired decision ID.");
            }
            let target = self
                .fighters
                .iter()
                .position(|f| f.profile.id == pending.target)
                .unwrap();
            if *cast {
                let f = &mut self.fighters[target];
                if !f.can_shield() {
                    return reject(
                        "Shield requires a conscious caster, an available reaction and a spell slot.",
                    );
                }
                f.slots -= 1;
                f.reaction_available = false;
                f.shield_active = true;
                events.push(Event::ShieldCast {
                    actor: actor.into(),
                    slots_remaining: f.slots,
                });
            }
            self.pending = None;
            if attack_hits(
                pending.die,
                pending.bonus,
                self.fighters[target].armor_class(),
            ) {
                self.damage(
                    self.order[self.cursor],
                    target,
                    pending.critical,
                    rng,
                    events,
                );
            } else {
                events.push(Event::AttackStopped {
                    target: actor.into(),
                });
            }
            self.advance(events)?;
        } else {
            if self.current().profile.id != actor || self.current().unconscious {
                return reject("It is another character's turn.");
            }
            match action {
                Action::Attack { target } => {
                    if target != "sentinel" {
                        return reject("Only the training sentinel is a supported target.");
                    }
                    self.attack(self.fighters.len() - 1, rng, events)?;
                }
                Action::PassTurn => {
                    events.push(Event::TurnPassed {
                        actor: actor.into(),
                    });
                    self.advance(events)?;
                }
                Action::Yield => {
                    self.end(Outcome::Yielded, events);
                }
                _ => return reject("Only attack, pass or yield is supported on a combat turn."),
            }
        }
        self.drive_enemy(rng, events)
    }
    pub fn rest_knockouts(&mut self, events: &mut Vec<Event>) -> Result<()> {
        if self.active()
            || !self
                .fighters
                .iter()
                .any(|f| f.profile.id != "sentinel" && f.unconscious)
        {
            return reject(
                "Wait is available only after combat when a party member is knocked out.",
            );
        }
        for f in &mut self.fighters {
            if f.profile.id != "sentinel" {
                f.unconscious = false;
                f.shield_active = false;
            }
        }
        events.push(Event::KnockoutRestFinished);
        Ok(())
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn arranged() -> Combat {
        let d = definition();
        Combat {
            content: d.id,
            fighters: d
                .party
                .into_iter()
                .chain([d.sentinel])
                .map(Fighter::new)
                .collect(),
            // Mara has already acted; Sentinel interrupts before Tess and Vale.
            order: vec![0, 1, 4, 2, 3],
            cursor: 2,
            round: 1,
            turn: 3,
            pending: None,
            outcome: None,
        }
    }
    fn pending(seed: u64) -> (Combat, u64, Vec<Event>) {
        let mut c = arranged();
        let mut rng = seed;
        let mut events = Vec::new();
        c.drive_enemy(&mut rng, &mut events).unwrap();
        assert!(c.pending.is_some());
        (c, rng, events)
    }
    fn react(c: &mut Combat, rng: &mut u64, cast: bool) -> Vec<Event> {
        let p = c.pending.clone().unwrap();
        let mut events = Vec::new();
        c.apply(
            &p.target,
            &Action::ReactShield {
                decision_id: p.decision_id,
                cast,
            },
            rng,
            &mut events,
        )
        .unwrap();
        events
    }

    #[test]
    fn attack_boundaries_natural_rolls_and_shield_ac() {
        assert!(!attack_hits(1, 100, 1));
        assert!(attack_hits(20, -100, 100));
        assert!(attack_hits(8, 4, 12));
        assert!(!attack_hits(7, 4, 12));
        assert!(!attack_hits(12, 4, 17));
        assert!(attack_hits(13, 4, 17));
    }

    #[test]
    fn miss_and_spent_slot_do_not_offer_a_reaction() {
        let mut c = arranged();
        c.drive_enemy(&mut 1, &mut Vec::new()).unwrap(); // natural 6 + 4 misses.
        assert!(c.pending.is_none());
        assert_eq!(c.fighters[0].hp, 12);
        let mut c = arranged();
        c.fighters[0].slots = 0;
        let mut events = Vec::new();
        c.drive_enemy(&mut 2, &mut events).unwrap();
        assert!(c.pending.is_none());
        assert!(events.iter().any(|e| matches!(e, Event::Damage { .. })));
        assert_eq!(c.fighters[0].slots, 0);
    }

    #[test]
    fn strong_hit_survives_shield_but_still_spends_the_chosen_resources() {
        let (mut c, mut rng, _) = pending(3); // 14 + 4 still hits AC17.
        let events = react(&mut c, &mut rng, true);
        assert_eq!(c.fighters[0].slots, 0);
        assert!(!c.fighters[0].reaction_available);
        assert!(
            events
                .iter()
                .any(|e| matches!(e,Event::Damage { dice,.. } if dice.len()==1))
        );
    }

    #[test]
    fn initiative_ties_follow_player_priority_with_sentinel_last() {
        let d = definition();
        let seed = (0..10000)
            .find(|seed| {
                let mut rng = *seed;
                let totals: Vec<_> = d
                    .party
                    .iter()
                    .chain([&d.sentinel])
                    .map(|p| dice::roll(&mut rng, 20) as i32 + p.dexterity)
                    .collect();
                totals.iter().collect::<HashSet<_>>().len() < totals.len()
            })
            .unwrap();
        let priority = vec!["vale".into(), "tess".into(), "oren".into(), "mara".into()];
        let mut events = Vec::new();
        let mut rng = seed;
        let c = Combat::start(&mut rng, &priority, &mut events).unwrap();
        let totals: std::collections::HashMap<_, _> = events
            .iter()
            .filter_map(|e| {
                if let Event::Initiative { actor, total, .. } = e {
                    Some((actor.as_str(), *total))
                } else {
                    None
                }
            })
            .collect();
        let order = c.view().initiative_order;
        for pair in order.windows(2) {
            let a = totals[pair[0].as_str()];
            let b = totals[pair[1].as_str()];
            assert!(a >= b);
            if a == b {
                let rank = |id: &String| {
                    priority
                        .iter()
                        .position(|p| p == id)
                        .unwrap_or(priority.len())
                };
                assert!(rank(&pair[0]) < rank(&pair[1]));
            }
        }
    }

    #[test]
    fn shield_blocks_trigger_and_lasts_until_own_turn_not_round_boundary() {
        let (mut c, mut rng, events) = pending(2); // 11 + 4 hits AC12, misses AC17.
        assert!(!events.iter().any(|e| matches!(e, Event::Damage { .. })));
        let events = react(&mut c, &mut rng, true);
        assert!(
            events
                .iter()
                .any(|e| matches!(e, Event::AttackStopped { .. }))
        );
        assert!(!events.iter().any(|e| matches!(e, Event::Damage { .. })));
        assert_eq!(c.fighters[0].hp, 12);
        assert_eq!(c.fighters[0].slots, 0);
        assert!(c.fighters[0].shield_active);
        assert!(!c.fighters[0].reaction_available);
        assert_eq!(c.required_actor(), Some("tess"));
        for actor in ["tess", "vale"] {
            c.apply(actor, &Action::PassTurn, &mut rng, &mut Vec::new())
                .unwrap();
        }
        assert_eq!(c.required_actor(), Some("mara"));
        assert_eq!(c.round, 2);
        assert!(!c.fighters[0].shield_active);
        assert!(c.fighters[0].reaction_available);
        assert_eq!(c.fighters[0].slots, 0); // Start of turn does not replenish spell slots.
    }

    #[test]
    fn shield_cannot_negate_critical_and_damage_doubles_dice_only() {
        let seed = (0..1000)
            .find(|s| {
                let mut rng = *s;
                dice::roll(&mut rng, 20) == 20
            })
            .unwrap();
        let (mut c, mut rng, _) = pending(seed);
        let events = react(&mut c, &mut rng, true);
        let damage = events
            .iter()
            .find_map(|e| {
                if let Event::Damage {
                    dice,
                    bonus,
                    amount,
                    ..
                } = e
                {
                    Some((dice, bonus, amount))
                } else {
                    None
                }
            })
            .unwrap();
        assert_eq!(damage.0.len(), 2);
        assert_eq!(*damage.1, 2);
        assert_eq!(*damage.2, damage.0.iter().sum::<u32>() as i32 + 2);
        assert_eq!(c.fighters[0].slots, 0);
    }

    #[test]
    fn decline_spends_no_slot_or_reaction_but_applies_damage_once() {
        let (mut c, mut rng, _) = pending(2);
        let events = react(&mut c, &mut rng, false);
        assert_eq!(
            events
                .iter()
                .filter(|e| matches!(e, Event::Damage { .. }))
                .count(),
            1
        );
        assert_eq!(c.fighters[0].slots, 1);
        assert!(c.fighters[0].reaction_available);
        assert!(!c.fighters[0].shield_active);
        assert!(c.fighters[0].hp < 12);
    }

    #[test]
    fn knockout_keeps_one_hp_skips_actor_and_wakes_without_healing() {
        let mut c = arranged();
        let mut rng = 1;
        let mut events = Vec::new();
        c.fighters[0].hp = 1;
        c.damage(4, 0, false, &mut rng, &mut events);
        assert_eq!(c.fighters[0].hp, 1);
        assert!(c.fighters[0].unconscious);
        for f in &mut c.fighters[1..4] {
            f.hp = 1;
            f.unconscious = true;
        }
        c.advance(&mut events).unwrap();
        assert_eq!(c.outcome, Some(Outcome::Defeat));
        c.rest_knockouts(&mut events).unwrap();
        assert!(c.fighters[..4].iter().all(|f| f.hp == 1 && !f.unconscious));
        assert_eq!(c.fighters[0].slots, 1);
    }

    #[test]
    fn unconscious_actor_still_starts_a_turn_and_expires_shield() {
        let mut c = arranged();
        c.fighters[0].hp = 1;
        c.fighters[0].shield_active = true;
        c.fighters[0].reaction_available = false;
        c.fighters[0].slots = 0;
        let mut rng = 1;
        let mut events = Vec::new();
        c.damage(4, 0, false, &mut rng, &mut events);
        assert!(c.fighters[0].shield_active); // Unconsciousness is not spell expiration.
        c.advance(&mut events).unwrap();
        for actor in ["tess", "vale"] {
            c.apply(actor, &Action::PassTurn, &mut rng, &mut events)
                .unwrap();
        }
        assert_eq!(c.required_actor(), Some("oren"));
        assert!(!c.fighters[0].shield_active);
        assert!(
            events
                .iter()
                .any(|e| matches!(e,Event::TurnStarted {actor,..} if actor=="mara"))
        );
    }

    #[test]
    fn content_geometry_and_character_references_are_valid() {
        let d = definition();
        let party = crate::adventure().party;
        assert_eq!(
            d.party.iter().map(|p| &p.id).collect::<Vec<_>>(),
            party.iter().map(|p| &p.id).collect::<Vec<_>>()
        );
        let mut cells = HashSet::new();
        for p in d.party.iter().chain([&d.sentinel]) {
            assert!(
                p.max_hp > 0 && p.armor_class > 0 && p.damage_sides > 0 && p.damage_sides <= 20
            );
            assert!(cells.insert((p.x, p.y)));
            if p.id != "sentinel" {
                assert_eq!(
                    (p.x - d.sentinel.x).abs().max((p.y - d.sentinel.y).abs()),
                    1
                );
            }
        }
    }
}
