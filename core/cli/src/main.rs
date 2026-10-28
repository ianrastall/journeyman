use clap::{Parser, Subcommand};
use journeyman_core::{Action, Campaign, Command, combat::Event};
use journeyman_local_dm::{
    CancellationToken, CompletionRequest, Decision, DmError, PreparedIntent, Proposal,
    narration_request, parse_narration,
    transport::{Config, LocalClient},
};
use std::{
    io::{self, Write},
    path::PathBuf,
    time::{Duration, Instant},
};

#[derive(Parser)]
#[command(
    name = "journeyman",
    version,
    about = "Journeyman development scenario"
)]
struct Arguments {
    #[command(subcommand)]
    operation: Operation,
}
#[derive(Subcommand)]
enum Operation {
    /// Create a development campaign, refusing to overwrite an existing file.
    New {
        save: PathBuf,
        #[arg(long)]
        seed: u64,
    },
    /// Play or resume the original observatory scenario.
    Play {
        save: PathBuf,
        #[arg(long, requires = "dm_model")]
        dm_endpoint: Option<String>,
        #[arg(long, requires = "dm_endpoint")]
        dm_model: Option<String>,
        #[arg(long,default_value_t=45,value_parser=clap::value_parser!(u64).range(1..=120))]
        dm_timeout_seconds: u64,
    },
    /// Print the player-visible campaign state as JSON.
    Inspect { save: PathBuf },
    /// Print committed action receipts as JSON.
    History { save: PathBuf },
    /// Submit a JSON command from a file (request ID and revision required).
    Act { save: PathBuf, command: PathBuf },
    /// Measure a local interpretation without applying an action.
    DmProbe {
        save: PathBuf,
        #[arg(long)]
        endpoint: String,
        #[arg(long)]
        model: String,
        #[arg(long, default_value = "mara")]
        actor: String,
        #[arg(long)]
        intent: String,
        #[arg(long,default_value_t=45,value_parser=clap::value_parser!(u64).range(1..=120))]
        timeout_seconds: u64,
    },
}

struct LocalDm {
    client: LocalClient,
    runtime: tokio::runtime::Runtime,
}
impl LocalDm {
    fn new(
        endpoint: String,
        model: String,
        seconds: u64,
    ) -> Result<Self, Box<dyn std::error::Error>> {
        let mut config = Config::new(endpoint, model);
        config.timeout = Duration::from_secs(seconds);
        Ok(Self {
            client: LocalClient::new(config)?,
            runtime: tokio::runtime::Builder::new_current_thread()
                .enable_all()
                .build()?,
        })
    }
    fn complete(&self, request: &CompletionRequest) -> journeyman_local_dm::Result<String> {
        let cancel = CancellationToken::new();
        self.runtime.block_on(async {
            tokio::select! {
                result=self.client.complete(request,&cancel)=>result,
                signal=tokio::signal::ctrl_c()=> {
                    cancel.cancel();
                    match signal {Ok(())=>Err(DmError::Cancelled),Err(_)=>Err(DmError::Unavailable)}
                }
            }
        })
    }
    fn narrate(
        &self,
        campaign: &mut Campaign,
        receipt: &journeyman_core::Receipt,
    ) -> Result<String, Box<dyn std::error::Error>> {
        if let Some(n) = campaign.narration(&receipt.request_id)? {
            return Ok(n.text);
        }
        let request = narration_request(receipt, &campaign.view()?)?;
        let text = parse_narration(&self.complete(&request)?)?;
        Ok(campaign.record_narration(&receipt.request_id, &text)?.text)
    }
}

fn play(mut campaign: Campaign, dm: Option<LocalDm>) -> Result<(), Box<dyn std::error::Error>> {
    let mut actor = "mara".to_string();
    let mut proposal: Option<Proposal> = None;
    println!(
        "Journeyman — development scenario\nType help for commands. Each accepted action is saved."
    );
    if dm.is_some() {
        println!(
            "Local DM enabled. Use dm followed by your intent, then confirm or cancel the proposed action. Ctrl+C cancels an inference request."
        );
    }
    loop {
        let view = campaign.view()?;
        if view.combat.as_ref().is_some_and(|c| c.outcome.is_none()) {
            actor = view.action_actor.clone();
        }
        println!(
            "\n{} | revision {} | active: {}",
            view.location.name, view.revision, actor
        );
        println!("{}", view.location.description);
        if let Some(c) = &view.combat {
            println!(
                "Encounter: {} | round {} | turn {}",
                c.outcome
                    .as_ref()
                    .map(|o| format!("{o:?}"))
                    .unwrap_or_else(|| "active".into()),
                c.round,
                c.turn
            );
            for f in &c.fighters {
                println!(
                    "{}: {}/{} HP, AC {}, slots {}, reaction {}{}",
                    f.profile.id,
                    f.hp,
                    f.profile.max_hp,
                    f.armor_class(),
                    f.slots,
                    if f.reaction_available {
                        "available"
                    } else {
                        "used"
                    },
                    if f.unconscious { ", unconscious" } else { "" }
                );
            }
            if let Some(p) = &c.pending {
                println!(
                    "{} was hit ({} + {}). Cast Shield for one slot and your reaction, or decline: shield / decline. No damage has been applied.",
                    p.target, p.die, p.bonus
                );
            }
        }
        println!(
            "Inventory: {}",
            if view.inventory.is_empty() {
                "empty".into()
            } else {
                view.inventory.join(", ")
            }
        );
        if view.complete {
            println!("Scenario complete. History and inspection remain available.");
        }
        print!("> ");
        io::stdout().flush()?;
        let mut input = String::new();
        if io::stdin().read_line(&mut input)? == 0 {
            break;
        }
        if let Some(intent) = input.trim().strip_prefix("dm ") {
            proposal = None;
            let Some(local) = &dm else {
                println!("Start play with --dm-endpoint and --dm-model to use a local DM.");
                continue;
            };
            let result = (|| {
                let prepared = PreparedIntent::new(
                    &campaign,
                    &actor,
                    intent,
                    &format!("dm-cli-{}", view.revision + 1),
                )?;
                prepared.resolve(&local.complete(prepared.request())?)
            })();
            match result {
                Ok(Decision::Propose(p)) => {
                    println!(
                        "Proposed action: {}. Type confirm to apply it or cancel to discard it.",
                        p.summary()
                    );
                    proposal = Some(p);
                }
                Ok(Decision::Clarify(question)) => println!("DM clarification: {question}"),
                Ok(Decision::Unsupported(reason)) => println!("Unsupported intent: {reason}"),
                Err(error) => println!("{error}"),
            }
            continue;
        }
        let words: Vec<_> = input.split_whitespace().collect();
        let mut confirmed = None;
        let action = match words.as_slice() {
            ["quit"] | ["exit"] => break,
            ["help"] => {
                println!(
                    "look | party | actor ID | go courtyard/hall/dome | ask | search | unlock | take | return | challenge [PC IDs in tie order] | attack | pass | yield | shield | decline | wait | journal | history | quit"
                );
                println!(
                    "dm INTENT | confirm | cancel | story. DM interpretations require player confirmation; generated narration is saved separately from mechanical history."
                );
                println!("Objective: {}", view.objective);
                println!(
                    "Search is a development campaign procedure: d20 + the actor's search bonus against 12, once per party. Ask Sen for another route."
                );
                println!(
                    "Challenge is optional in the hall. PC initiative ties use the order you supply, or the displayed party order. Sentinel ties go last. Combat focus follows the turn or reaction; use party to inspect anyone. Attack and pass end the current turn. Yield stops training without healing. Wait advances one hour after training to wake knocked-out PCs; it restores no HP or slots."
                );
                continue;
            }
            ["look"] => {
                println!(
                    "Available actions: {}",
                    serde_json::to_string(&view.available_actions)?
                );
                continue;
            }
            ["party"] => {
                for member in &view.party {
                    println!(
                        "{}: {} (search +{})",
                        member.id, member.name, member.search_bonus
                    );
                }
                continue;
            }
            ["actor", id] => {
                if view.party.iter().any(|a| a.id == *id) {
                    actor = id.to_string();
                    proposal = None;
                } else {
                    println!("Unknown party member. Use party to see IDs.");
                }
                continue;
            }
            ["journal"] => {
                for entry in &view.journal {
                    println!("{entry}");
                }
                continue;
            }
            ["history"] => {
                println!("{}", serde_json::to_string_pretty(&campaign.history()?)?);
                continue;
            }
            ["story"] => {
                for entry in campaign.narrations()? {
                    println!("DM narration, revision {}: {}", entry.revision, entry.text);
                }
                continue;
            }
            ["cancel"] => {
                proposal = None;
                println!("Proposed action discarded.");
                continue;
            }
            ["confirm"] => {
                let Some(p) = proposal.take() else {
                    println!("There is no proposed action to confirm.");
                    continue;
                };
                let command = p.into_command();
                let action = command.action.clone();
                confirmed = Some(command);
                action
            }
            ["go", destination] => Action::Move {
                destination: destination.to_string(),
            },
            ["ask"] => Action::AskKeeper,
            ["search"] => Action::Search,
            ["unlock"] => Action::Unlock,
            ["take"] => Action::TakeChart,
            ["return"] => Action::ReturnChart,
            ["challenge", order @ ..] => Action::Challenge {
                tie_order: if order.is_empty() {
                    view.party.iter().map(|p| p.id.clone()).collect()
                } else {
                    order.iter().map(|id| id.to_string()).collect()
                },
            },
            ["attack"] => Action::Attack {
                target: "sentinel".into(),
            },
            ["pass"] => Action::PassTurn,
            ["yield"] => Action::Yield,
            ["wait"] => Action::WaitKnockouts,
            ["shield"] | ["decline"] => {
                let Some(p) = view.combat.as_ref().and_then(|c| c.pending.as_ref()) else {
                    println!("There is no pending Shield decision.");
                    continue;
                };
                Action::ReactShield {
                    decision_id: p.decision_id.clone(),
                    cast: words[0] == "shield",
                }
            }
            [] => continue,
            _ => {
                println!("Unknown command. Type help.");
                continue;
            }
        };
        proposal = None;
        let command = confirmed.unwrap_or_else(|| Command {
            request_id: format!("cli-{}", view.revision + 1),
            expected_revision: view.revision,
            actor: actor.clone(),
            action,
        });
        match campaign.execute(&command) {
            Ok(receipt) => {
                if let Some(check) = &receipt.roll {
                    println!(
                        "d20 {} + {} against {}: {}",
                        check.die,
                        check.bonus,
                        check.target,
                        if check.success { "success" } else { "failure" }
                    );
                }
                println!("{}", receipt.message);
                for event in &receipt.combat_events {
                    print_event(event);
                }
                if let Some(local) = &dm {
                    match local.narrate(&mut campaign, &receipt) {
                        Ok(text) => println!("DM narration: {text}"),
                        Err(error) => {
                            println!("Outcome saved. Optional narration unavailable: {error}")
                        }
                    }
                }
            }
            Err(error) => println!("Action rejected: {error}"),
        }
    }
    Ok(())
}

fn print_event(event: &Event) {
    match event {
        Event::Initiative {
            actor,
            die,
            bonus,
            total,
        } => println!("{actor} initiative: {die} + {bonus} = {total}"),
        Event::TurnStarted { actor, round, turn } => {
            println!("Round {round}, turn {turn}: {actor}")
        }
        Event::AttackRolled {
            attacker,
            target,
            die,
            bonus,
            armor_class,
            hit,
            critical,
        } => println!(
            "{attacker} attacks {target}: {die} + {bonus} vs AC {armor_class}, {}{}",
            if *hit { "hit" } else { "miss" },
            if *critical { " (critical)" } else { "" }
        ),
        Event::ShieldCast {
            actor,
            slots_remaining,
        } => println!("{actor} casts Shield; {slots_remaining} slot(s) remain."),
        Event::AttackStopped { target } => println!("Shield prevents the hit on {target}."),
        Event::Damage {
            attacker,
            target,
            dice,
            bonus,
            amount,
            hp_after,
            knocked_out,
        } => println!(
            "{attacker} deals {dice:?} + {bonus} = {amount} damage to {target}; {hp_after} HP remain{}.",
            if *knocked_out { ", knocked out" } else { "" }
        ),
        Event::TurnPassed { actor } => println!("{actor} ends the turn without attacking."),
        Event::EncounterEnded { outcome } => println!("Training ends: {outcome:?}."),
        Event::KnockoutRestFinished => println!("Knocked-out party members wake after an hour."),
    }
}

fn run() -> Result<(), Box<dyn std::error::Error>> {
    match Arguments::parse().operation {
        Operation::New { save, seed } => {
            Campaign::create(&save, seed)?;
            println!(
                "Created {}. Resume with: journeyman play \"{}\"",
                save.display(),
                save.display()
            );
        }
        Operation::Play {
            save,
            dm_endpoint,
            dm_model,
            dm_timeout_seconds,
        } => {
            let dm = match (dm_endpoint, dm_model) {
                (Some(endpoint), Some(model)) => {
                    Some(LocalDm::new(endpoint, model, dm_timeout_seconds)?)
                }
                _ => None,
            };
            play(Campaign::open(save)?, dm)?;
        }
        Operation::Inspect { save } => println!(
            "{}",
            serde_json::to_string_pretty(&Campaign::open(save)?.view()?)?
        ),
        Operation::History { save } => println!(
            "{}",
            serde_json::to_string_pretty(&Campaign::open(save)?.history()?)?
        ),
        Operation::Act { save, command } => {
            let command: Command = serde_json::from_slice(&std::fs::read(command)?)?;
            println!(
                "{}",
                serde_json::to_string_pretty(&Campaign::open(save)?.execute(&command)?)?
            );
        }
        Operation::DmProbe {
            save,
            endpoint,
            model,
            actor,
            intent,
            timeout_seconds,
        } => {
            let campaign = Campaign::open(save)?;
            let local = LocalDm::new(endpoint, model, timeout_seconds)?;
            let prepared = PreparedIntent::new(&campaign, &actor, &intent, "probe-not-applied")?;
            let started = Instant::now();
            let decision = prepared.resolve(&local.complete(prepared.request())?)?;
            let result = match decision {
                Decision::Propose(p) => serde_json::json!({"kind":"propose","summary":p.summary()}),
                Decision::Clarify(question) => {
                    serde_json::json!({"kind":"clarify","question":question})
                }
                Decision::Unsupported(reason) => {
                    serde_json::json!({"kind":"unsupported","reason":reason})
                }
            };
            println!(
                "{}",
                serde_json::to_string_pretty(
                    &serde_json::json!({"elapsed_ms":started.elapsed().as_millis(),"result":result,"applied":false})
                )?
            );
        }
    }
    Ok(())
}
fn main() {
    if let Err(error) = run() {
        eprintln!("{error}");
        std::process::exit(1);
    }
}
