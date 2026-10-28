//! HTTP loopback only: no cloud fallback, proxies, redirects or DNS dependency.
use crate::{CancellationToken, CompletionRequest, DmError, Result, plain_text};
use reqwest::{Client, Url, redirect::Policy};
use serde::Deserialize;
use std::{net::IpAddr, time::Duration};

pub struct LocalClient {
    client: Client,
    endpoint: Url,
    model: String,
    timeout: Duration,
    max_bytes: usize,
}
pub struct Config {
    pub endpoint: String,
    pub model: String,
    pub timeout: Duration,
    pub max_response_bytes: usize,
}
impl Config {
    pub fn new(endpoint: impl Into<String>, model: impl Into<String>) -> Self {
        Self {
            endpoint: endpoint.into(),
            model: model.into(),
            timeout: Duration::from_secs(45),
            max_response_bytes: 65536,
        }
    }
}
#[derive(Deserialize)]
struct Envelope {
    choices: Vec<Choice>,
}
#[derive(Deserialize)]
struct Choice {
    message: Message,
    finish_reason: Option<String>,
}
#[derive(Deserialize)]
struct Message {
    role: String,
    content: Option<String>,
    tool_calls: Option<serde_json::Value>,
    function_call: Option<serde_json::Value>,
}

impl LocalClient {
    pub fn new(config: Config) -> Result<Self> {
        let mut endpoint = Url::parse(&config.endpoint)
            .map_err(|_| DmError::InvalidConfig("Invalid local DM endpoint URL.".into()))?;
        if endpoint.host_str() == Some("localhost") {
            endpoint
                .set_host(Some("127.0.0.1"))
                .map_err(|_| DmError::InvalidConfig("Invalid local DM host.".into()))?;
        }
        let ip = endpoint
            .host_str()
            .and_then(|s| s.trim_matches(['[', ']']).parse::<IpAddr>().ok());
        if endpoint.scheme() != "http"
            || !ip.is_some_and(|i| i.is_loopback())
            || endpoint.path() != "/v1/chat/completions"
            || endpoint.query().is_some()
            || endpoint.fragment().is_some()
            || !endpoint.username().is_empty()
            || endpoint.password().is_some()
        {
            return Err(DmError::InvalidConfig("Local DM requires an HTTP loopback /v1/chat/completions endpoint without credentials, query or fragment.".into()));
        }
        if !plain_text(&config.model, 128)
            || config.timeout < Duration::from_millis(10)
            || config.timeout > Duration::from_secs(120)
            || !(1024..=1048576).contains(&config.max_response_bytes)
        {
            return Err(DmError::InvalidConfig(
                "Invalid local DM model, timeout or response-size limit.".into(),
            ));
        }
        let client = Client::builder()
            .no_proxy()
            .redirect(Policy::none())
            .connect_timeout(Duration::from_secs(3))
            .build()
            .map_err(|_| DmError::Unavailable)?;
        Ok(Self {
            client,
            endpoint,
            model: config.model,
            timeout: config.timeout,
            max_bytes: config.max_response_bytes,
        })
    }
    pub async fn complete(
        &self,
        request: &CompletionRequest,
        cancel: &CancellationToken,
    ) -> Result<String> {
        if cancel.is_cancelled() {
            return Err(DmError::Cancelled);
        }
        let run = async {
            let mut response = self
                .client
                .post(self.endpoint.clone())
                .json(&request.body(&self.model))
                .send()
                .await
                .map_err(|_| DmError::Unavailable)?;
            if !response.status().is_success() {
                return Err(DmError::HttpStatus(response.status().as_u16()));
            }
            if response
                .content_length()
                .is_some_and(|n| n > self.max_bytes as u64)
            {
                return Err(DmError::ResponseTooLarge);
            }
            let mut bytes = Vec::new();
            while let Some(chunk) = response.chunk().await.map_err(|_| DmError::Unavailable)? {
                if bytes.len() + chunk.len() > self.max_bytes {
                    return Err(DmError::ResponseTooLarge);
                }
                bytes.extend_from_slice(&chunk);
            }
            let envelope: Envelope = serde_json::from_slice(&bytes).map_err(|_| {
                DmError::InvalidResponse("Local DM returned malformed response JSON.".into())
            })?;
            if envelope.choices.len() != 1 {
                return Err(DmError::InvalidResponse(
                    "Local DM must return exactly one completion.".into(),
                ));
            }
            let choice = envelope.choices.into_iter().next().unwrap();
            let tools = choice
                .message
                .tool_calls
                .as_ref()
                .is_some_and(|v| !v.is_null() && v.as_array().is_none_or(|a| !a.is_empty()));
            if choice.finish_reason.as_deref() != Some("stop")
                || choice.message.role != "assistant"
                || tools
                || choice.message.function_call.is_some_and(|v| !v.is_null())
            {
                return Err(DmError::InvalidResponse(
                    "Local DM response was incomplete or requested unsupported tools.".into(),
                ));
            }
            choice
                .message
                .content
                .filter(|s| !s.trim().is_empty())
                .ok_or_else(|| DmError::InvalidResponse("Local DM returned no content.".into()))
        };
        tokio::select! {
            biased;
            _=cancel.cancelled()=>Err(DmError::Cancelled),
            result=tokio::time::timeout(self.timeout,run)=>result.unwrap_or(Err(DmError::TimedOut)),
        }
    }
}
