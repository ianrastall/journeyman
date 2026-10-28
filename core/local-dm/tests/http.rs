use journeyman_local_dm::{
    CancellationToken, CompletionRequest, DmError,
    transport::{Config, LocalClient},
};
use serde_json::{Value, json};
use std::time::Duration;
use tokio::{
    io::{AsyncReadExt, AsyncWriteExt},
    net::TcpListener,
    sync::oneshot,
    task::JoinHandle,
};

fn request() -> CompletionRequest {
    CompletionRequest {
        system: "Return JSON only".into(),
        data: json!({"task":"test"}),
        schema: json!({"type":"object"}),
        max_tokens: 32,
    }
}
fn envelope(content: &str, finish: &str) -> String {
    json!({"choices":[{"message":{"role":"assistant","content":content},"finish_reason":finish}]})
        .to_string()
}
async fn server(
    raw: String,
    delay: Duration,
) -> (String, JoinHandle<Value>, oneshot::Receiver<()>) {
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let endpoint = format!(
        "http://{}/v1/chat/completions",
        listener.local_addr().unwrap()
    );
    let (notify, started) = oneshot::channel();
    let task = tokio::spawn(async move {
        let (mut stream, _) = listener.accept().await.unwrap();
        let mut bytes = Vec::new();
        let header_end = loop {
            let mut chunk = [0_u8; 1024];
            let count = stream.read(&mut chunk).await.unwrap();
            assert!(count > 0);
            bytes.extend_from_slice(&chunk[..count]);
            if let Some(i) = bytes.windows(4).position(|w| w == b"\r\n\r\n") {
                break i + 4;
            }
            assert!(bytes.len() < 65536);
        };
        let header = String::from_utf8_lossy(&bytes[..header_end]);
        let count: usize = header
            .lines()
            .find_map(|l| {
                l.to_lowercase()
                    .strip_prefix("content-length:")
                    .map(|s| s.trim().parse().unwrap())
            })
            .unwrap();
        while bytes.len() < header_end + count {
            let mut chunk = [0; 1024];
            let n = stream.read(&mut chunk).await.unwrap();
            assert!(n > 0);
            bytes.extend_from_slice(&chunk[..n]);
        }
        let data = serde_json::from_slice(&bytes[header_end..header_end + count]).unwrap();
        let _ = notify.send(());
        tokio::time::sleep(delay).await;
        let _ = stream.write_all(raw.as_bytes()).await;
        data
    });
    (endpoint, task, started)
}
fn response(body: &str) -> String {
    format!(
        "HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}",
        body.len()
    )
}

#[tokio::test]
async fn valid_local_completion_sends_schema_and_no_tools() {
    let (endpoint, task, _) = server(
        response(&envelope("{\"text\":\"hello\"}", "stop")),
        Duration::ZERO,
    )
    .await;
    let client = LocalClient::new(Config::new(endpoint, "fixture-model")).unwrap();
    assert_eq!(
        client
            .complete(&request(), &CancellationToken::new())
            .await
            .unwrap(),
        "{\"text\":\"hello\"}"
    );
    let body = task.await.unwrap();
    assert_eq!(body["stream"], false);
    assert_eq!(body["model"], "fixture-model");
    assert_eq!(body["response_format"]["type"], "json_object");
    assert_eq!(body["chat_template_kwargs"]["enable_thinking"], false);
    assert!(body.get("tools").is_none());
}

#[test]
fn endpoints_are_loopback_only_and_do_not_accept_credentials_or_queries() {
    for endpoint in [
        "https://example.com/v1/chat/completions",
        "http://192.168.1.4/v1/chat/completions",
        "http://example.com/v1/chat/completions",
        "http://user:secret@127.0.0.1/v1/chat/completions",
        "http://127.0.0.1/v1/chat/completions?file=save",
        "http://127.0.0.1/tools",
        "file:///D:/save.sqlite",
    ] {
        assert!(
            LocalClient::new(Config::new(endpoint, "fixture")).is_err(),
            "{endpoint}"
        );
    }
    assert!(
        LocalClient::new(Config::new(
            "http://localhost:8080/v1/chat/completions",
            "fixture"
        ))
        .is_ok()
    );
    assert!(
        LocalClient::new(Config::new(
            "http://[::1]:8080/v1/chat/completions",
            "fixture"
        ))
        .is_ok()
    );
}

#[tokio::test]
async fn rejects_truncation_tools_malformed_and_multiple_completions() {
    let tool=json!({"choices":[{"finish_reason":"stop","message":{"role":"assistant","content":"{}","tool_calls":[{"name":"delete_save"}]}}]}).to_string();
    let several=json!({"choices":[{"finish_reason":"stop","message":{"role":"assistant","content":"{}"}},{"finish_reason":"stop","message":{"role":"assistant","content":"{}"}}]}).to_string();
    for body in [
        envelope("{}", "length"),
        tool,
        several,
        "broken-json".into(),
    ] {
        let (endpoint, task, _) = server(response(&body), Duration::ZERO).await;
        let client = LocalClient::new(Config::new(endpoint, "fixture")).unwrap();
        assert!(matches!(
            client.complete(&request(), &CancellationToken::new()).await,
            Err(DmError::InvalidResponse(_))
        ));
        task.await.unwrap();
    }
}

#[tokio::test]
async fn rejects_large_content_length_and_chunked_body() {
    let body = "x".repeat(3000);
    let chunked = format!(
        "HTTP/1.1 200 OK\r\nTransfer-Encoding: chunked\r\nConnection: close\r\n\r\n{:X}\r\n{}\r\n0\r\n\r\n",
        body.len(),
        body
    );
    for raw in [response(&body), chunked] {
        let (endpoint, task, _) = server(raw, Duration::ZERO).await;
        let mut config = Config::new(endpoint, "fixture");
        config.max_response_bytes = 1024;
        let client = LocalClient::new(config).unwrap();
        assert!(matches!(
            client.complete(&request(), &CancellationToken::new()).await,
            Err(DmError::ResponseTooLarge)
        ));
        task.await.unwrap();
    }
}

#[tokio::test]
async fn redirects_are_rejected_and_no_remote_fallback_is_attempted() {
    let raw="HTTP/1.1 302 Found\r\nLocation: https://example.com/v1/chat/completions\r\nContent-Length: 0\r\nConnection: close\r\n\r\n".into();
    let (endpoint, task, _) = server(raw, Duration::ZERO).await;
    let client = LocalClient::new(Config::new(endpoint, "fixture")).unwrap();
    assert!(matches!(
        client.complete(&request(), &CancellationToken::new()).await,
        Err(DmError::HttpStatus(302))
    ));
    task.await.unwrap();
}

#[tokio::test]
async fn cancellation_interrupts_an_inflight_request_and_timeout_is_bounded() {
    let (endpoint, task, started) =
        server(response(&envelope("{}", "stop")), Duration::from_secs(5)).await;
    let client = LocalClient::new(Config::new(endpoint, "fixture")).unwrap();
    let cancel = CancellationToken::new();
    let copy = cancel.clone();
    let cancelling = tokio::spawn(async move {
        started.await.unwrap();
        copy.cancel();
    });
    let result = tokio::time::timeout(Duration::from_secs(1), client.complete(&request(), &cancel))
        .await
        .unwrap();
    assert!(matches!(result, Err(DmError::Cancelled)));
    cancelling.await.unwrap();
    task.abort();
    let (endpoint, task, _) =
        server(response(&envelope("{}", "stop")), Duration::from_secs(5)).await;
    let mut config = Config::new(endpoint, "fixture");
    config.timeout = Duration::from_millis(40);
    let client = LocalClient::new(config).unwrap();
    assert!(matches!(
        client.complete(&request(), &CancellationToken::new()).await,
        Err(DmError::TimedOut)
    ));
    task.abort();
}

#[tokio::test]
async fn already_cancelled_request_does_not_need_an_inference_service() {
    let client = LocalClient::new(Config::new(
        "http://127.0.0.1:1/v1/chat/completions",
        "fixture",
    ))
    .unwrap();
    let cancel = CancellationToken::new();
    cancel.cancel();
    assert!(matches!(
        client.complete(&request(), &cancel).await,
        Err(DmError::Cancelled)
    ));
}
