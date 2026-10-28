use journeyman_core::Campaign;
use serde_json::{Value, json};
use std::{
    io::{Read, Write},
    net::TcpListener,
    process::{Command, Stdio},
    thread,
    time::{Duration, Instant},
};
use tempfile::TempDir;

fn responder(narration_ok: bool) -> (String, thread::JoinHandle<()>) {
    let listener = TcpListener::bind("127.0.0.1:0").unwrap();
    listener.set_nonblocking(true).unwrap();
    let url = format!(
        "http://{}/v1/chat/completions",
        listener.local_addr().unwrap()
    );
    let task = thread::spawn(move || {
        for index in 0..2 {
            let started = Instant::now();
            let mut stream = loop {
                match listener.accept() {
                    Ok((s, _)) => break s,
                    Err(e) if e.kind() == std::io::ErrorKind::WouldBlock => {
                        assert!(started.elapsed() < Duration::from_secs(15));
                        thread::sleep(Duration::from_millis(5));
                    }
                    Err(e) => panic!("{e}"),
                }
            };
            stream.set_nonblocking(false).unwrap();
            stream
                .set_read_timeout(Some(Duration::from_secs(5)))
                .unwrap();
            let mut bytes = Vec::new();
            let end = loop {
                let mut part = [0; 2048];
                let n = stream.read(&mut part).unwrap();
                assert!(n > 0);
                bytes.extend_from_slice(&part[..n]);
                if let Some(p) = bytes.windows(4).position(|w| w == b"\r\n\r\n") {
                    break p + 4;
                }
            };
            let header = String::from_utf8_lossy(&bytes[..end]);
            let length: usize = header
                .lines()
                .find_map(|l| {
                    l.to_lowercase()
                        .strip_prefix("content-length:")
                        .map(|s| s.trim().parse().unwrap())
                })
                .unwrap();
            while bytes.len() < end + length {
                let mut part = [0; 2048];
                let n = stream.read(&mut part).unwrap();
                assert!(n > 0);
                bytes.extend_from_slice(&part[..n]);
            }
            let request: Value = serde_json::from_slice(&bytes[end..end + length]).unwrap();
            let data: Value =
                serde_json::from_str(request["messages"][1]["content"].as_str().unwrap()).unwrap();
            let content = if index == 0 {
                assert_eq!(data["visible_context"]["revision"], 0);
                let choice = data["offered_actions"]
                    .as_array()
                    .unwrap()
                    .iter()
                    .find(|c| c["description"].as_str().unwrap().contains("Keeper Sen"))
                    .unwrap();
                json!({"kind":"choose","action_id":choice["id"]}).to_string()
            } else {
                assert_eq!(data["receipt"]["revision"], 1);
                assert_eq!(data["task"], "narrate_committed_outcome");
                if !narration_ok {
                    stream.write_all(b"HTTP/1.1 503 Unavailable\r\nContent-Length: 0\r\nConnection: close\r\n\r\n").unwrap();
                    continue;
                }
                json!({"text":"Sen offers the party a stair key."}).to_string()
            };
            let body=json!({"choices":[{"finish_reason":"stop","message":{"role":"assistant","content":content}}]}).to_string();
            write!(stream,"HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{}",body.len(),body).unwrap();
        }
    });
    (url, task)
}

#[test]
fn cli_reviews_intent_before_commit_and_keeps_playable_save_when_narration_fails() {
    for narration_ok in [true, false] {
        let dir = TempDir::new().unwrap();
        let path = dir.path().join("save.sqlite");
        drop(Campaign::create(&path, 42).unwrap());
        let (url, server) = responder(narration_ok);
        let mut child = Command::new(env!("CARGO_BIN_EXE_journeyman"))
            .arg("play")
            .arg(&path)
            .args(["--dm-endpoint", &url, "--dm-model", "fixture"])
            .stdin(Stdio::piped())
            .stdout(Stdio::piped())
            .stderr(Stdio::piped())
            .spawn()
            .unwrap();
        child
            .stdin
            .take()
            .unwrap()
            .write_all(b"dm Ask the keeper about the observatory\nlook\nconfirm\nstory\nquit\n")
            .unwrap();
        let output = child.wait_with_output().unwrap();
        assert!(
            output.status.success(),
            "{}",
            String::from_utf8_lossy(&output.stderr)
        );
        let text = String::from_utf8_lossy(&output.stdout);
        assert!(text.contains("Proposed action: mara: Ask Keeper Sen"));
        assert!(text.contains("Type confirm to apply it"));
        assert!(!text.contains("Action rejected"));
        server.join().unwrap();
        let c = Campaign::open(&path).unwrap();
        assert_eq!(c.view().unwrap().revision, 1);
        assert_eq!(c.history().unwrap().len(), 1);
        assert_eq!(c.narrations().unwrap().len(), usize::from(narration_ok));
        if narration_ok {
            assert!(text.contains("DM narration, revision 1: Sen offers"));
            let mut resume = Command::new(env!("CARGO_BIN_EXE_journeyman"))
                .arg("play")
                .arg(&path)
                .stdin(Stdio::piped())
                .stdout(Stdio::piped())
                .spawn()
                .unwrap();
            resume
                .stdin
                .take()
                .unwrap()
                .write_all(b"story\nquit\n")
                .unwrap();
            let output = resume.wait_with_output().unwrap();
            assert!(
                String::from_utf8_lossy(&output.stdout)
                    .contains("Sen offers the party a stair key.")
            );
        } else {
            assert!(text.contains("Outcome saved. Optional narration unavailable"));
        }
    }
}
