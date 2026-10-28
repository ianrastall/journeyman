use journeyman_core::{Action, Campaign, Command};
use serde_json::to_value;
use tempfile::TempDir;

fn command(revision: u64, action: Action) -> Command {
    Command {
        request_id: format!("test-{revision}"),
        expected_revision: revision,
        actor: "tess".into(),
        action,
    }
}
fn act(c: &mut Campaign, action: Action) {
    c.execute(&command(c.view().unwrap().revision, action))
        .unwrap();
}
fn go(c: &mut Campaign, destination: &str) {
    act(
        c,
        Action::Move {
            destination: destination.into(),
        },
    );
}
fn fixture(seed: u64) -> (TempDir, Campaign) {
    let dir = TempDir::new().unwrap();
    let campaign = Campaign::create(dir.path().join("save.sqlite"), seed).unwrap();
    (dir, campaign)
}
fn finish(c: &mut Campaign) {
    act(c, Action::Unlock);
    go(c, "dome");
    act(c, Action::TakeChart);
    go(c, "hall");
    go(c, "courtyard");
    act(c, Action::ReturnChart);
    assert!(c.view().unwrap().complete);
}

#[test]
fn original_noncombat_route_finishes_and_survives_reopen() {
    let (dir, mut c) = fixture(42);
    act(&mut c, Action::AskKeeper);
    go(&mut c, "hall");
    finish(&mut c);
    let before = to_value(c.view().unwrap()).unwrap();
    let receipts = c.history().unwrap();
    drop(c);
    let c = Campaign::open(dir.path().join("save.sqlite")).unwrap();
    assert_eq!(to_value(c.view().unwrap()).unwrap(), before);
    assert_eq!(c.history().unwrap(), receipts);
    assert_eq!(receipts.len(), 8);
}

#[test]
fn invalid_actor_stale_revision_and_illegal_route_leave_everything_unchanged() {
    let (_dir, mut c) = fixture(9);
    let before = to_value(c.view().unwrap()).unwrap();
    let mut unknown = command(0, Action::AskKeeper);
    unknown.actor = "model-invented-actor".into();
    let stale = command(99, Action::AskKeeper);
    let illegal = command(
        0,
        Action::Move {
            destination: "dome".into(),
        },
    );
    for cmd in [unknown, stale, illegal] {
        assert!(c.execute(&cmd).is_err());
        assert_eq!(to_value(c.view().unwrap()).unwrap(), before);
        assert!(c.history().unwrap().is_empty());
    }
}

#[test]
fn locked_door_and_duplicate_item_operations_are_rejected() {
    let (_dir, mut c) = fixture(1);
    go(&mut c, "hall");
    assert!(c.execute(&command(1, Action::Unlock)).is_err());
    assert!(
        c.execute(&command(
            1,
            Action::Move {
                destination: "dome".into()
            }
        ))
        .is_err()
    );
    assert!(c.execute(&command(1, Action::TakeChart)).is_err());
    go(&mut c, "courtyard");
    act(&mut c, Action::AskKeeper);
    assert!(c.execute(&command(3, Action::AskKeeper)).is_err());
    go(&mut c, "hall");
    act(&mut c, Action::Unlock);
    go(&mut c, "dome");
    act(&mut c, Action::TakeChart);
    let before = to_value(c.view().unwrap()).unwrap();
    assert!(c.execute(&command(7, Action::TakeChart)).is_err());
    assert_eq!(to_value(c.view().unwrap()).unwrap(), before);
}

#[test]
fn committed_request_replays_after_reopen_without_duplicate_effects() {
    let (dir, mut c) = fixture(3);
    let cmd = command(0, Action::AskKeeper);
    let receipt = c.execute(&cmd).unwrap();
    go(&mut c, "hall");
    drop(c);
    let mut c = Campaign::open(dir.path().join("save.sqlite")).unwrap();
    assert_eq!(c.execute(&cmd).unwrap(), receipt);
    assert_eq!(c.view().unwrap().revision, 2);
    assert_eq!(c.history().unwrap().len(), 2);
    let mut conflicting = cmd;
    conflicting.action = Action::Search;
    assert!(c.execute(&conflicting).is_err());
}

#[test]
fn seeded_roll_resumes_exactly_and_failure_cannot_softlock_the_adventure() {
    let mut saw_failure = false;
    let mut saw_success = false;
    // Golden seeds cover both outcomes without hundreds of durable disk writes.
    for (seed, expected_die) in [(0, 16), (1, 6)] {
        let (dir, mut c) = fixture(seed);
        go(&mut c, "hall");
        drop(c);
        let mut c = Campaign::open(dir.path().join("save.sqlite")).unwrap();
        let cmd = command(1, Action::Search);
        let receipt = c.execute(&cmd).unwrap();
        let check = receipt.roll.clone().unwrap();
        assert_eq!(check.die, expected_die);
        assert!((1..=20).contains(&check.die));
        let (_other_dir, mut other) = fixture(seed);
        go(&mut other, "hall");
        assert_eq!(receipt, other.execute(&cmd).unwrap());
        assert!(c.execute(&command(2, Action::Search)).is_err());
        drop(c);
        let mut c = Campaign::open(dir.path().join("save.sqlite")).unwrap();
        assert_eq!(c.execute(&cmd).unwrap(), receipt);
        if !check.success {
            saw_failure = true;
            go(&mut c, "courtyard");
            act(&mut c, Action::AskKeeper);
            go(&mut c, "hall");
        } else {
            saw_success = true;
        }
        finish(&mut c);
    }
    assert!(saw_failure && saw_success);
}

#[test]
fn two_connections_cannot_commit_the_same_revision() {
    let (dir, mut first) = fixture(1);
    let mut second = Campaign::open(dir.path().join("save.sqlite")).unwrap();
    let mut stale = command(
        0,
        Action::Move {
            destination: "hall".into(),
        },
    );
    stale.request_id = "other-request".into();
    act(&mut first, Action::AskKeeper);
    assert!(second.execute(&stale).is_err());
    assert_eq!(second.view().unwrap().revision, 1);
    assert_eq!(second.history().unwrap().len(), 1);
}

#[test]
fn database_failure_rolls_back_state_rng_and_receipt_together() {
    let (dir, mut c) = fixture(12);
    go(&mut c, "hall");
    let db = rusqlite::Connection::open(dir.path().join("save.sqlite")).unwrap();
    db.execute_batch("CREATE TRIGGER fail_ledger BEFORE INSERT ON ledger BEGIN SELECT RAISE(ABORT, 'simulated disk failure'); END;").unwrap();
    let before = to_value(c.view().unwrap()).unwrap();
    assert!(c.execute(&command(1, Action::Search)).is_err());
    assert_eq!(to_value(c.view().unwrap()).unwrap(), before);
    assert_eq!(c.history().unwrap().len(), 1);
    db.execute_batch("DROP TRIGGER fail_ledger;").unwrap();
    let after = c.execute(&command(1, Action::Search)).unwrap();
    let (_other_dir, mut other) = fixture(12);
    go(&mut other, "hall");
    assert_eq!(after, other.execute(&command(1, Action::Search)).unwrap());
}

#[test]
fn player_projection_does_not_export_hidden_state_or_undiscovered_key() {
    let (_dir, c) = fixture(1);
    let json = serde_json::to_string(&c.view().unwrap()).unwrap();
    assert!(!json.contains("rng"));
    assert!(!json.contains("spare"));
    assert!(!json.contains("loose instrument tray"));
    assert!(!json.contains("searched"));
}

#[test]
fn existing_save_and_unknown_versions_are_preserved() {
    let (dir, c) = fixture(1);
    let path = dir.path().join("save.sqlite");
    assert!(Campaign::create(&path, 2).is_err());
    assert_eq!(c.view().unwrap().revision, 0);
    drop(c);
    let db = rusqlite::Connection::open(&path).unwrap();
    db.execute_batch("PRAGMA user_version=99;").unwrap();
    drop(db);
    let before = std::fs::read(&path).unwrap();
    assert!(Campaign::open(&path).is_err());
    assert_eq!(std::fs::read(&path).unwrap(), before);
    assert!(Campaign::open(dir.path().join("missing.sqlite")).is_err());
    assert!(!dir.path().join("missing.sqlite").exists());
}
