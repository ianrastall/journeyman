use clap::{Parser, Subcommand};
use journeyman_core::{Action, Campaign, Command};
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
        println!(
            "\n{} | revision {} | active: {}",
            view.location.name, view.revision, actor
        );
        println!("{}", view.location.description);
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
                    "look | party | actor ID | go courtyard/hall/dome | ask | search | unlock | take | return | journal | history | quit"
                );
                println!("Objective: {}", view.objective);
                println!(
                    "Search is a development campaign procedure: d20 + the actor's search bonus against 12, once per party. Ask Sen for another route."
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
            }
            Err(error) => println!("Action rejected: {error}"),
        }
    }
    Ok(())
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
