//! ABI 1: caller serializes calls; cancel may overlap a call. Input bytes are borrowed.
//! Rust owns session/result handles. Result bytes live until jm_result_free.
//! All non-null handles/pointers must be live allocations from the matching exports.
#![allow(clippy::missing_safety_doc)]
use journeyman_core::{Campaign, Command, Receipt, combat::Event};
use journeyman_local_dm::{
    CancellationToken, Decision, PreparedIntent, Proposal, narration_request, parse_narration,
    transport::{Config, LocalClient},
};
use prost::Message;
use std::{
    panic::{AssertUnwindSafe, catch_unwind},
    ptr,
    sync::Mutex,
};
pub mod protocol {
    include!(concat!(env!("OUT_DIR"), "/journeyman.desktop.rs"));
}
use protocol::*;

#[derive(Default)]
pub struct Session {
    proposal: Mutex<Option<(String, Proposal)>>,
    cancellation: Mutex<Option<CancellationToken>>,
}
impl Session {
    fn complete(
        &self,
        q: &Request,
        request: &journeyman_local_dm::CompletionRequest,
    ) -> Result<String, Box<dyn std::error::Error>> {
        let cancel = CancellationToken::new();
        *self.cancellation.lock().unwrap() = Some(cancel.clone());
        let result = (|| {
            let client = LocalClient::new(Config::new(&q.endpoint, &q.model))?;
            let runtime = tokio::runtime::Builder::new_current_thread()
                .enable_all()
                .build()?;
            Ok(runtime.block_on(client.complete(request, &cancel))?)
        })();
        *self.cancellation.lock().unwrap() = None;
        result
    }
    pub fn dispatch(&self, q: Request) -> Response {
        let mut r = Response {
            request_id: q.request_id.clone(),
            ..Default::default()
        };
        if let Err(e) = self.run(&q, &mut r) {
            r.error = e.to_string();
        }
        r
    }
    fn run(&self, q: &Request, r: &mut Response) -> Result<(), Box<dyn std::error::Error>> {
        if q.schema_version != 1 || q.request_id.trim().is_empty() || q.request_id.len() > 128 {
            return Err("Unsupported request schema or invalid request ID.".into());
        }
        use protocol::request::Operation::*;
        let op = protocol::request::Operation::try_from(q.operation)?;
        if op == Unspecified {
            return Err("Unknown operation.".into());
        }
        if op == Discard {
            self.proposal.lock().unwrap().take();
            return Ok(());
        }
        let mut c = if op == Create {
            Campaign::create(&q.path, q.seed)?
        } else {
            Campaign::open(&q.path)?
        };
        let actor = if q.actor.is_empty() {
            c.view()?.action_actor
        } else {
            q.actor.clone()
        };
        match op {
            Create | Query => {
                self.proposal.lock().unwrap().take();
            }
            Execute => {
                self.proposal.lock().unwrap().take();
                let v = c.view_for(&actor)?;
                if q.revision != v.revision {
                    return Err("Campaign changed; refresh before acting.".into());
                }
                let index = q
                    .action_id
                    .strip_prefix("action-")
                    .and_then(|s| s.parse::<usize>().ok())
                    .ok_or("Unknown action.")?;
                let action = v
                    .available_actions
                    .get(index)
                    .ok_or("Action is no longer available.")?
                    .clone();
                let receipt = c.execute(&Command {
                    request_id: q.request_id.clone(),
                    expected_revision: q.revision,
                    actor: actor.clone(),
                    action,
                })?;
                r.committed_receipt_id = receipt.request_id;
            }
            Interpret => {
                self.proposal.lock().unwrap().take();
                let p = PreparedIntent::new(&c, &actor, &q.intent, &q.request_id)?;
                match p.resolve(&self.complete(q, p.request())?)? {
                    Decision::Propose(p) => {
                        r.proposal = p.summary();
                        *self.proposal.lock().unwrap() = Some((q.path.clone(), p));
                    }
                    Decision::Clarify(s) => r.clarification = s,
                    Decision::Unsupported(s) => r.unsupported = s,
                }
            }
            Confirm => {
                let (path, p) = self
                    .proposal
                    .lock()
                    .unwrap()
                    .take()
                    .ok_or("No proposed action to confirm.")?;
                if path != q.path || p.command().actor != actor {
                    return Err("Campaign or character changed; request a new proposal.".into());
                }
                let receipt = c.execute(&p.into_command())?;
                r.committed_receipt_id = receipt.request_id;
            }
            Narrate => {
                if c.narration(&q.receipt_id)?.is_none() {
                    let receipt = c
                        .history()?
                        .into_iter()
                        .find(|r| r.request_id == q.receipt_id)
                        .ok_or("Unknown receipt.")?;
                    let request = narration_request(&receipt, &c.view()?)?;
                    let text = parse_narration(&self.complete(q, &request)?)?;
                    c.record_narration(&receipt.request_id, &text)?;
                }
            }
            Unspecified | Discard => unreachable!(),
        }
        // Active combat determines the actor; otherwise retain the player's selection.
        let v = c.view()?;
        let display_actor = if v.combat.as_ref().is_some_and(|b| b.outcome.is_none()) {
            v.action_actor
        } else {
            actor
        };
        r.snapshot = Some(snapshot(&c, &display_actor)?);
        Ok(())
    }
}

fn receipt_text(r: &Receipt) -> String {
    let mut text = r.message.clone();
    if let Some(d) = &r.roll {
        text.push_str(&format!(
            "\nRoll: {} + {} against {} — {}.",
            d.die,
            d.bonus,
            d.target,
            if d.success { "success" } else { "failure" }
        ));
    }
    for e in &r.combat_events {
        let line = match e {
            Event::Initiative { actor, total, .. } => format!("{actor}: initiative {total}."),
            Event::TurnStarted { actor, round, .. } => format!("Round {round}: {actor}'s turn."),
            Event::AttackRolled {
                attacker,
                target,
                die,
                bonus,
                armor_class,
                hit,
                critical,
            } => format!(
                "{attacker} attacks {target}: {die} + {bonus} against AC {armor_class}; {}{}.",
                if *hit { "hit" } else { "miss" },
                if *critical { ", critical hit" } else { "" }
            ),
            Event::ShieldCast {
                actor,
                slots_remaining,
            } => format!("{actor} casts Shield; {slots_remaining} slots remain."),
            Event::AttackStopped { target } => format!("Shield blocks the attack on {target}."),
            Event::Damage {
                target,
                amount,
                hp_after,
                knocked_out,
                ..
            } => format!(
                "{target} takes {amount} damage; {hp_after} HP remain{}.",
                if *knocked_out { ", unconscious" } else { "" }
            ),
            Event::TurnPassed { actor } => format!("{actor} ends the turn."),
            Event::EncounterEnded { outcome } => format!("Training ended: {outcome:?}."),
            Event::KnockoutRestFinished => "Knocked-out party members wake after one hour.".into(),
        };
        text.push('\n');
        text.push_str(&line);
    }
    text
}
fn snapshot(c: &Campaign, actor: &str) -> Result<Snapshot, Box<dyn std::error::Error>> {
    let v = c.view_for(actor)?;
    let narrations = c.narrations()?;
    let mut s = Snapshot {
        revision: v.revision,
        actor: actor.into(),
        location: v.location.name,
        description: v.location.description,
        objective: v.objective,
        complete: v.complete,
        inventory: v.inventory,
        ..Default::default()
    };
    for p in &v.party {
        let detail = v
            .combat
            .as_ref()
            .and_then(|b| b.fighters.iter().find(|f| f.profile.id == p.id))
            .map(|f| {
                format!(
                    "{}/{} HP · AC {} · {} slots{}",
                    f.hp,
                    f.profile.max_hp,
                    f.armor_class(),
                    f.slots,
                    if f.unconscious { " · Unconscious" } else { "" }
                )
            })
            .unwrap_or_else(|| format!("Search bonus +{}", p.search_bonus));
        s.party.push(PartyMember {
            id: p.id.clone(),
            name: p.name.clone(),
            detail,
        });
    }
    if let Some(b) = &v.combat {
        s.combat = if let Some(o) = &b.outcome {
            format!("Training: {o:?}")
        } else {
            format!("Training · Round {} · {}'s turn", b.round, v.action_actor)
        };
        if let Some(p) = &b.pending {
            s.pending = format!(
                "{} was hit ({} + {}). Choose Shield or decline before damage. Shield spends a reaction and one spell slot. No damage has been applied.",
                p.target, p.die, p.bonus
            );
        }
    }
    s.actions = v
        .available_actions
        .iter()
        .enumerate()
        .map(|(i, a)| LegalAction {
            id: format!("action-{i}"),
            description: a.description(),
        })
        .collect();
    s.journal = c
        .history()?
        .into_iter()
        .map(|r| JournalEntry {
            revision: r.revision,
            mechanical: receipt_text(&r),
            narration: narrations
                .iter()
                .find(|n| n.request_id == r.request_id)
                .map(|n| n.text.clone())
                .unwrap_or_default(),
        })
        .collect();
    Ok(s)
}

#[unsafe(no_mangle)]
pub extern "C" fn jm_abi_version() -> u32 {
    1
}
#[unsafe(no_mangle)]
pub unsafe extern "C" fn jm_create(out: *mut *mut Session) -> u32 {
    if out.is_null() {
        return 1;
    }
    unsafe {
        *out = ptr::null_mut();
    }
    catch_unwind(|| {
        unsafe {
            *out = Box::into_raw(Box::default());
        }
        0
    })
    .unwrap_or(2)
}
#[unsafe(no_mangle)]
pub unsafe extern "C" fn jm_call(
    session: *const Session,
    data: *const u8,
    length: usize,
    out: *mut *mut Vec<u8>,
) -> u32 {
    if out.is_null() {
        return 1;
    }
    unsafe {
        *out = ptr::null_mut();
    }
    if session.is_null() || data.is_null() || length > 1048576 {
        return 1;
    }
    catch_unwind(AssertUnwindSafe(|| {
        let Ok(q) = Request::decode(unsafe { std::slice::from_raw_parts(data, length) }) else {
            return 1;
        };
        let r = unsafe { &*session }.dispatch(q).encode_to_vec();
        unsafe {
            *out = Box::into_raw(Box::new(r));
        }
        0
    }))
    .unwrap_or(2)
}
#[unsafe(no_mangle)]
pub unsafe extern "C" fn jm_cancel(session: *const Session) {
    if !session.is_null() {
        let _ = catch_unwind(AssertUnwindSafe(|| {
            if let Some(c) = unsafe { &*session }.cancellation.lock().unwrap().as_ref() {
                c.cancel();
            }
        }));
    }
}
#[unsafe(no_mangle)]
pub unsafe extern "C" fn jm_result_bytes(
    result: *const Vec<u8>,
    out: *mut *const u8,
    length: *mut usize,
) -> u32 {
    if out.is_null() || length.is_null() {
        return 1;
    }
    unsafe {
        *out = ptr::null();
        *length = 0;
    }
    if result.is_null() {
        return 1;
    }
    let r = unsafe { &*result };
    unsafe {
        *out = r.as_ptr();
        *length = r.len();
    }
    0
}
#[unsafe(no_mangle)]
pub unsafe extern "C" fn jm_result_free(result: *mut Vec<u8>) {
    if !result.is_null() {
        unsafe {
            drop(Box::from_raw(result));
        }
    }
}
#[unsafe(no_mangle)]
pub unsafe extern "C" fn jm_destroy(session: *mut Session) {
    if !session.is_null() {
        unsafe {
            drop(Box::from_raw(session));
        }
    }
}
