use std::io::Write;
use std::process::{Command, Stdio};
use tempfile::TempDir;

fn run(args: &[&str]) -> std::process::Output {
    Command::new(env!("CARGO_BIN_EXE_journeyman"))
        .args(args)
        .output()
        .unwrap()
}

#[test]
fn interactive_cli_resumes_and_completes_a_campaign_in_separate_processes() {
    let dir = TempDir::new().unwrap();
    let path = dir.path().join("play.sqlite");
    let path = path.to_str().unwrap();
    assert!(run(&["new", path, "--seed", "42"]).status.success());
    assert!(!run(&["new", path, "--seed", "99"]).status.success());
    for input in [
        "help\nparty\nactor tess\nlook\nask\ngo hall\nquit\n",
        "unlock\ngo dome\ntake\ngo hall\ngo courtyard\nreturn\nhistory\nquit\n",
    ] {
        let mut child = Command::new(env!("CARGO_BIN_EXE_journeyman"))
            .args(["play", path])
            .stdin(Stdio::piped())
            .stdout(Stdio::piped())
            .stderr(Stdio::piped())
            .spawn()
            .unwrap();
        child
            .stdin
            .take()
            .unwrap()
            .write_all(input.as_bytes())
            .unwrap();
        let output = child.wait_with_output().unwrap();
        assert!(
            output.status.success(),
            "{}",
            String::from_utf8_lossy(&output.stderr)
        );
        assert!(!String::from_utf8_lossy(&output.stdout).contains("Action rejected"));
    }
    let output = run(&["inspect", path]);
    assert!(output.status.success());
    let state: serde_json::Value = serde_json::from_slice(&output.stdout).unwrap();
    assert_eq!(state["complete"], true);
    assert_eq!(state["revision"], 8);
    let output = run(&["history", path]);
    assert!(output.status.success());
    let history: Vec<serde_json::Value> = serde_json::from_slice(&output.stdout).unwrap();
    assert_eq!(history.len(), 8);
    assert_eq!(history[0]["actor"], "tess");
}

#[test]
fn json_command_retries_and_malformed_input_have_correct_exit_status() {
    let dir = TempDir::new().unwrap();
    let save = dir.path().join("play.sqlite");
    let file = dir.path().join("command.json");
    let save = save.to_str().unwrap();
    assert!(run(&["new", save, "--seed", "0"]).status.success());
    std::fs::write(&file, r#"{"request_id":"one","expected_revision":0,"actor":"mara","action":{"kind":"ask_keeper"}}"#).unwrap();
    let first = run(&["act", save, file.to_str().unwrap()]);
    assert!(first.status.success());
    let retry = run(&["act", save, file.to_str().unwrap()]);
    assert!(retry.status.success());
    assert_eq!(first.stdout, retry.stdout);
    for bad in [
        r#"{"request_id":"two","expected_revision":1,"actor":"mara","action":{"kind":"set_hp","value":999}}"#,
        r#"{"request_id":"two","expected_revision":1,"actor":"mara","action":{"kind":"ask_keeper","dice":20}}"#,
        "not json",
    ] {
        std::fs::write(&file, bad).unwrap();
        assert!(!run(&["act", save, file.to_str().unwrap()]).status.success());
    }
    let output = run(&["inspect", save]);
    let state: serde_json::Value = serde_json::from_slice(&output.stdout).unwrap();
    assert_eq!(state["revision"], 1);
}

#[test]
fn cli_resumes_shield_and_decline_windows_and_yields_without_repeating_damage() {
    use journeyman_core::{
        Action, Campaign, Command,
        combat::{Event, Outcome},
    };
    for cast in [true, false] {
        let dir = TempDir::new().unwrap();
        let path = dir.path().join("combat.sqlite");
        let path = path.to_str().unwrap();
        assert!(run(&["new", path, "--seed", "2"]).status.success());
        let mut child = CommandProcess::play(path);
        let input = "go hall\nchallenge vale tess oren mara\nquit\n";
        child
            .stdin
            .take()
            .unwrap()
            .write_all(input.as_bytes())
            .unwrap();
        let output = child.wait_with_output().unwrap();
        assert!(output.status.success());
        assert!(!String::from_utf8_lossy(&output.stdout).contains("Action rejected"));
        let mut c = Campaign::open(path).unwrap();
        for _ in 0..30 {
            let v = c.view().unwrap();
            if v.combat.as_ref().unwrap().pending.is_some() {
                break;
            }
            c.execute(&Command {
                request_id: format!("prepare-{}", v.revision),
                expected_revision: v.revision,
                actor: v.action_actor,
                action: Action::PassTurn,
            })
            .unwrap();
        }
        assert!(c.view().unwrap().combat.unwrap().pending.is_some());
        let previous_damage = c
            .history()
            .unwrap()
            .iter()
            .flat_map(|r| &r.combat_events)
            .filter(|e| matches!(e, Event::Damage { .. }))
            .count();
        drop(c);
        let mut child = CommandProcess::play(path);
        let input = if cast {
            "party\nlook\nshield\nyield\nquit\n"
        } else {
            "party\nlook\ndecline\nyield\nquit\n"
        };
        child
            .stdin
            .take()
            .unwrap()
            .write_all(input.as_bytes())
            .unwrap();
        let output = child.wait_with_output().unwrap();
        assert!(output.status.success());
        let text = String::from_utf8_lossy(&output.stdout);
        assert!(text.contains("No damage has been applied"));
        assert!(!text.contains("Action rejected"));
        let c = Campaign::open(path).unwrap();
        let combat = c.view().unwrap().combat.unwrap();
        assert_eq!(combat.outcome, Some(Outcome::Yielded));
        assert!(combat.pending.is_none());
        assert_eq!(combat.fighters[0].slots, if cast { 0 } else { 1 });
        let receipts = c.history().unwrap();
        let events: Vec<_> = receipts.iter().flat_map(|r| &r.combat_events).collect();
        assert_eq!(
            events
                .iter()
                .filter(|e| matches!(e, Event::ShieldCast { .. }))
                .count(),
            if cast { 1 } else { 0 }
        );
        let damage = events
            .iter()
            .filter(|e| matches!(e, Event::Damage { .. }))
            .count()
            - previous_damage;
        assert!(damage <= 1);
        if !cast {
            assert_eq!(damage, 1);
        }
    }
}

struct CommandProcess;
impl CommandProcess {
    fn play(path: &str) -> std::process::Child {
        Command::new(env!("CARGO_BIN_EXE_journeyman"))
            .args(["play", path])
            .stdin(Stdio::piped())
            .stdout(Stdio::piped())
            .stderr(Stdio::piped())
            .spawn()
            .unwrap()
    }
}
