use journeyman_desktop::{
    Session,
    protocol::{Request, Response, request::Operation},
};
use tempfile::TempDir;

fn request(path: &std::path::Path, op: Operation, id: &str) -> Request {
    Request {
        schema_version: 1,
        request_id: id.into(),
        path: path.to_string_lossy().into_owned(),
        operation: op as i32,
        ..Default::default()
    }
}
fn ok(r: Response) -> Response {
    assert!(r.error.is_empty(), "{}", r.error);
    r
}

#[test]
fn desktop_commands_reopen_complete_and_reject_stale_catalogues() {
    let dir = TempDir::new().unwrap();
    let path = dir.path().join("campaign.sqlite");
    let s = Session::default();
    let mut q = request(&path, Operation::Create, "new");
    q.seed = 42;
    let mut snapshot = ok(s.dispatch(q)).snapshot.unwrap();
    assert_eq!(snapshot.revision, 0);
    assert_eq!(snapshot.party.len(), 4);
    for (i, label) in [
        "Ask Keeper",
        "to hall",
        "Unlock",
        "to dome",
        "Take the survey",
        "to hall",
        "to courtyard",
        "Return the survey",
    ]
    .iter()
    .enumerate()
    {
        let mut q = request(&path, Operation::Execute, &format!("action-{i}"));
        q.actor = snapshot.actor.clone();
        q.revision = snapshot.revision;
        q.action_id = snapshot
            .actions
            .iter()
            .find(|a| a.description.contains(label))
            .unwrap()
            .id
            .clone();
        let r = ok(s.dispatch(q.clone()));
        assert_eq!(r.committed_receipt_id, q.request_id);
        snapshot = r.snapshot.unwrap();
        // A catalogue from the preceding revision must not reinterpret its index.
        q.request_id = format!("stale-{i}");
        assert!(!s.dispatch(q).error.is_empty());
    }
    let r = ok(Session::default().dispatch(request(&path, Operation::Query, "resume")));
    let snapshot = r.snapshot.unwrap();
    assert!(snapshot.complete);
    assert_eq!(snapshot.revision, 8);
    assert_eq!(snapshot.journal.len(), 8);
    assert!(snapshot.journal.iter().all(|e| e.narration.is_empty()));
    assert!(
        !s.dispatch(request(&path, Operation::Create, "overwrite"))
            .error
            .is_empty()
    );
}

#[test]
fn bad_operations_and_failed_model_requests_preserve_the_save() {
    let dir = TempDir::new().unwrap();
    let path = dir.path().join("campaign.sqlite");
    let s = Session::default();
    ok(s.dispatch(request(&path, Operation::Create, "new")));
    let before = std::fs::read(&path).unwrap();
    let mut q = request(&path, Operation::Query, "unknown");
    q.operation = 999;
    assert!(!s.dispatch(q).error.is_empty());
    let mut q = request(&path, Operation::Query, "schema");
    q.schema_version = 2;
    assert!(!s.dispatch(q).error.is_empty());
    let mut q = request(&path, Operation::Interpret, "inference");
    q.actor = "mara".into();
    q.intent = "Ask the keeper".into();
    q.endpoint = "https://example.com/v1/chat/completions".into();
    q.model = "test".into();
    assert!(!s.dispatch(q).error.is_empty());
    assert!(
        !s.dispatch(request(&path, Operation::Confirm, "confirm"))
            .error
            .is_empty()
    );
    assert_eq!(std::fs::read(path).unwrap(), before);
}

#[test]
fn abi_owns_results_and_initializes_outputs_on_bad_input() {
    use journeyman_desktop::*;
    use prost::Message;
    unsafe {
        assert_eq!(jm_abi_version(), 1);
        let mut session = std::ptr::null_mut();
        assert_eq!(jm_create(&mut session), 0);
        let bad = [255];
        let mut result = std::ptr::dangling_mut();
        assert_eq!(jm_call(session, bad.as_ptr(), bad.len(), &mut result), 1);
        assert!(result.is_null());
        let data = Request {
            request_id: "echo".into(),
            schema_version: 1,
            operation: 999,
            ..Default::default()
        }
        .encode_to_vec();
        assert_eq!(jm_call(session, data.as_ptr(), data.len(), &mut result), 0);
        let mut bytes = std::ptr::null();
        let mut length = 0;
        assert_eq!(jm_result_bytes(result, &mut bytes, &mut length), 0);
        let response = Response::decode(std::slice::from_raw_parts(bytes, length)).unwrap();
        assert_eq!(response.request_id, "echo");
        assert!(!response.error.is_empty());
        jm_result_free(result);
        jm_cancel(session);
        jm_destroy(session);
    }
}
