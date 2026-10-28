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
