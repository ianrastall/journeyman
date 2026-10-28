use clap::{Parser, Subcommand};
use journeyman_core::{Action, Campaign, Command, combat::Event};
use std::{
    io::{self, Write},
    path::PathBuf,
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
    Play { save: PathBuf },
    /// Print the player-visible campaign state as JSON.
    Inspect { save: PathBuf },
    /// Print committed action receipts as JSON.
    History { save: PathBuf },
    /// Submit a JSON command from a file (request ID and revision required).
    Act { save: PathBuf, command: PathBuf },
}

fn play(mut campaign: Campaign) -> Result<(), Box<dyn std::error::Error>> {
    let mut actor = "mara".to_string();
    println!(
        "Journeyman — development scenario\nType help for commands. Each accepted action is saved."
    );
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
        let words: Vec<_> = input.split_whitespace().collect();
        let action = match words.as_slice() {
            ["quit"] | ["exit"] => break,
            ["help"] => {
                println!(
                    "look | party | actor ID | go courtyard/hall/dome | ask | search | unlock | take | return | challenge [PC IDs in tie order] | attack | pass | yield | shield | decline | wait | journal | history | quit"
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
        let command = Command {
            request_id: format!("cli-{}", view.revision + 1),
            expected_revision: view.revision,
            actor: actor.clone(),
            action,
        };
        match campaign.execute(&command) {
            Ok(receipt) => {
                if let Some(check) = receipt.roll {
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
        Operation::Play { save } => play(Campaign::open(save)?)?,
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
    }
    Ok(())
}
fn main() {
    if let Err(error) = run() {
        eprintln!("{error}");
        std::process::exit(1);
    }
}
