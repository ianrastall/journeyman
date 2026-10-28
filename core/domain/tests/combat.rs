use journeyman_core::{
    Action, Campaign, Command,
    combat::{Event, Outcome},
};
use serde_json::{Value, to_value};
use tempfile::TempDir;

fn submit(c: &mut Campaign, actor: &str, action: Action) -> Command {
    let revision = c.view().unwrap().revision;
    let cmd = Command {
        request_id: format!("combat-{revision}"),
        expected_revision: revision,
        actor: actor.into(),
        action,
    };
    c.execute(&cmd).unwrap();
    cmd
}
fn fixture(seed: u64) -> (TempDir, Campaign) {
    let dir = TempDir::new().unwrap();
    let mut c = Campaign::create(dir.path().join("save.sqlite"), seed).unwrap();
    submit(
        &mut c,
        "mara",
        Action::Move {
            destination: "hall".into(),
        },
    );
    submit(
        &mut c,
        "mara",
        Action::Challenge {
            tie_order: ["mara", "oren", "tess", "vale"].map(str::to_string).into(),
        },
    );
    (dir, c)
}
fn await_reaction(c: &mut Campaign) {
    for _ in 0..30 {
        let v = c.view().unwrap();
        if v.combat.as_ref().unwrap().pending.is_some() {
            return;
        }
        assert!(v.combat.as_ref().unwrap().outcome.is_none());
        submit(c, &v.action_actor, Action::PassTurn);
    }
    panic!("expected a Shield reaction within bounded fixture turns");
}

#[test]
fn pending_reaction_reopens_and_commits_exactly_once_even_after_write_failure() {
    let (dir, mut c) = fixture(2);
    await_reaction(&mut c);
    let v = c.view().unwrap();
    let pending = v.combat.as_ref().unwrap().pending.clone().unwrap();
    let before = to_value(v).unwrap();
    drop(c);
    let path = dir.path().join("save.sqlite");
    let mut c = Campaign::open(&path).unwrap();
    assert_eq!(to_value(c.view().unwrap()).unwrap(), before);
    let cmd = Command {
        request_id: "cast-shield".into(),
        expected_revision: c.view().unwrap().revision,
        actor: pending.target,
        action: Action::ReactShield {
            decision_id: pending.decision_id,
            cast: true,
        },
    };
    let db = rusqlite::Connection::open(&path).unwrap();
    db.execute_batch("CREATE TRIGGER fail_receipt BEFORE INSERT ON ledger BEGIN SELECT RAISE(ABORT,'test failure'); END;").unwrap();
    assert!(c.execute(&cmd).is_err());
    assert_eq!(to_value(c.view().unwrap()).unwrap(), before);
    db.execute_batch("DROP TRIGGER fail_receipt;").unwrap();
    let receipt = c.execute(&cmd).unwrap();
    assert_eq!(
        receipt
            .combat_events
            .iter()
            .filter(|e| matches!(e, Event::ShieldCast { .. }))
            .count(),
        1
    );
    let after = to_value(c.view().unwrap()).unwrap();
    let history = c.history().unwrap();
    drop(c);
    let mut c = Campaign::open(&path).unwrap();
    assert_eq!(c.execute(&cmd).unwrap(), receipt);
    assert_eq!(c.history().unwrap(), history);
    assert_eq!(to_value(c.view().unwrap()).unwrap(), after);
    let mut second = cmd;
    second.request_id = "second-cast".into();
    second.expected_revision = c.view().unwrap().revision;
    assert!(c.execute(&second).is_err());
    assert_eq!(to_value(c.view().unwrap()).unwrap(), after);
}

#[test]
fn competing_reaction_choices_and_wrong_turn_attacks_cannot_mutate_state() {
    let (dir, mut c) = fixture(2);
    let v = c.view().unwrap();
    if v.combat.as_ref().unwrap().pending.is_none() {
        let wrong_actor = if v.action_actor == "oren" {
            "tess"
        } else {
            "oren"
        };
        let before = to_value(&v).unwrap();
        assert!(
            c.execute(&Command {
                request_id: "wrong-turn".into(),
                expected_revision: v.revision,
                actor: wrong_actor.into(),
                action: Action::Attack {
                    target: "sentinel".into()
                }
            })
            .is_err()
        );
        assert_eq!(to_value(c.view().unwrap()).unwrap(), before);
    }
    await_reaction(&mut c);
    let v = c.view().unwrap();
    let p = v.combat.unwrap().pending.unwrap();
    let mut other = Campaign::open(dir.path().join("save.sqlite")).unwrap();
    let make = |request_id: &str, cast| Command {
        request_id: request_id.into(),
        expected_revision: v.revision,
        actor: p.target.clone(),
        action: Action::ReactShield {
            decision_id: p.decision_id.clone(),
            cast,
        },
    };
    c.execute(&make("cast", true)).unwrap();
    let after = to_value(c.view().unwrap()).unwrap();
    assert!(other.execute(&make("decline", false)).is_err());
    assert_eq!(to_value(other.view().unwrap()).unwrap(), after);
}

#[test]
fn pending_window_rejects_wrong_actor_token_and_exploration_without_mutation() {
    let (_dir, mut c) = fixture(2);
    await_reaction(&mut c);
    let v = c.view().unwrap();
    let p = v.combat.as_ref().unwrap().pending.clone().unwrap();
    let before = to_value(&v).unwrap();
    let history = c.history().unwrap();
    for (actor, action) in [
        (
            "oren",
            Action::ReactShield {
                decision_id: p.decision_id.clone(),
                cast: true,
            },
        ),
        (
            "mara",
            Action::ReactShield {
                decision_id: "old-window".into(),
                cast: true,
            },
        ),
        (
            "mara",
            Action::Move {
                destination: "courtyard".into(),
            },
        ),
        ("mara", Action::Yield),
        ("mara", Action::WaitKnockouts),
    ] {
        let cmd = Command {
            request_id: "invalid".into(),
            expected_revision: v.revision,
            actor: actor.into(),
            action,
        };
        assert!(c.execute(&cmd).is_err());
        assert_eq!(to_value(c.view().unwrap()).unwrap(), before);
        assert_eq!(c.history().unwrap(), history);
    }
    assert_eq!(v.available_actions.len(), 2);
}

#[test]
fn fight_wins_then_original_objective_remains_completable() {
    let (_dir, mut c) = fixture(42);
    for _ in 0..100 {
        let v = c.view().unwrap();
        let combat = v.combat.unwrap();
        if let Some(outcome) = combat.outcome {
            assert_eq!(outcome, Outcome::Victory);
            break;
        }
        let action = if let Some(p) = combat.pending {
            Action::ReactShield {
                decision_id: p.decision_id,
                cast: true,
            }
        } else {
            Action::Attack {
                target: "sentinel".into(),
            }
        };
        submit(&mut c, &v.action_actor, action);
    }
    assert_eq!(
        c.view().unwrap().combat.unwrap().outcome,
        Some(Outcome::Victory)
    );
    let actor = c.view().unwrap().action_actor;
    submit(
        &mut c,
        &actor,
        Action::Move {
            destination: "courtyard".into(),
        },
    );
    submit(&mut c, &actor, Action::AskKeeper);
    submit(
        &mut c,
        &actor,
        Action::Move {
            destination: "hall".into(),
        },
    );
    submit(&mut c, &actor, Action::Unlock);
    submit(
        &mut c,
        &actor,
        Action::Move {
            destination: "dome".into(),
        },
    );
    submit(&mut c, &actor, Action::TakeChart);
    submit(
        &mut c,
        &actor,
        Action::Move {
            destination: "hall".into(),
        },
    );
    submit(
        &mut c,
        &actor,
        Action::Move {
            destination: "courtyard".into(),
        },
    );
    submit(&mut c, &actor, Action::ReturnChart);
    assert!(c.view().unwrap().complete);
}

#[test]
fn defeat_and_explicit_wait_preserve_injuries_and_allow_noncombat_route() {
    let (_dir, mut c) = fixture(1);
    for _ in 0..200 {
        let v = c.view().unwrap();
        let combat = v.combat.unwrap();
        if combat.outcome.is_some() {
            break;
        }
        let action = if let Some(p) = combat.pending {
            Action::ReactShield {
                decision_id: p.decision_id,
                cast: false,
            }
        } else {
            Action::PassTurn
        };
        submit(&mut c, &v.action_actor, action);
    }
    let combat = c.view().unwrap().combat.unwrap();
    assert_eq!(combat.outcome, Some(Outcome::Defeat));
    assert!(
        combat.fighters[..4]
            .iter()
            .all(|f| f.unconscious && f.hp == 1)
    );
    let v = c.view().unwrap();
    let cmd = Command {
        request_id: "unconscious-move".into(),
        expected_revision: v.revision,
        actor: "mara".into(),
        action: Action::Move {
            destination: "courtyard".into(),
        },
    };
    assert!(c.execute(&cmd).is_err());
    let wait = submit(&mut c, "mara", Action::WaitKnockouts);
    assert_eq!(c.view().unwrap().waited_seconds, 3600);
    c.execute(&wait).unwrap();
    assert_eq!(c.view().unwrap().waited_seconds, 3600);
    let combat = c.view().unwrap().combat.unwrap();
    assert!(
        combat.fighters[..4]
            .iter()
            .all(|f| !f.unconscious && f.hp == 1)
    );
    assert_eq!(combat.fighters[0].slots, 1);
    submit(
        &mut c,
        "mara",
        Action::Move {
            destination: "courtyard".into(),
        },
    );
    submit(&mut c, "mara", Action::AskKeeper);
}

#[test]
fn previous_foundation_saves_and_receipts_remain_readable_without_open_writes() {
    let dir = TempDir::new().unwrap();
    let path = dir.path().join("save.sqlite");
    let mut c = Campaign::create(&path, 7).unwrap();
    let cmd = submit(&mut c, "mara", Action::AskKeeper);
    drop(c);
    let db = rusqlite::Connection::open(&path).unwrap();
    let json: String = db
        .query_row("SELECT state FROM campaign", [], |r| r.get(0))
        .unwrap();
    let mut state: Value = serde_json::from_str(&json).unwrap();
    state.as_object_mut().unwrap().remove("waited_seconds");
    state.as_object_mut().unwrap().remove("combat");
    db.execute("UPDATE campaign SET state=?1", [state.to_string()])
        .unwrap();
    drop(db);
    let bytes = std::fs::read(&path).unwrap();
    let mut c = Campaign::open(&path).unwrap();
    assert_eq!(std::fs::read(&path).unwrap(), bytes);
    assert!(c.view().unwrap().combat.is_none());
    assert!(c.execute(&cmd).unwrap().combat_events.is_empty());
    assert_eq!(c.view().unwrap().revision, 1);
}
