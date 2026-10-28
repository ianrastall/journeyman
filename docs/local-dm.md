# Local DM development integration

28 October 2026. Journeyman now runs actual offline inference for the original observatory fixture. This is a bounded interpreter and event narrator, not a general campaign DM or completed desktop application.

## Start and play

From `D:/jupiter/journeyman`:

```powershell
# Already provisioned on Ian's machine; rerunning verifies the existing downloads.
./scripts/provision-dm.ps1
./scripts/start-local-dm.ps1
Invoke-RestMethod http://127.0.0.1:18081/health
# Continue after health reports status: ok.
cargo run --locked -p journeyman-cli -- new "$env:TEMP/journeyman-dm-demo.sqlite" --seed 42
cargo run --locked -p journeyman-cli -- play "$env:TEMP/journeyman-dm-demo.sqlite" --dm-endpoint http://127.0.0.1:18081/v1/chat/completions --dm-model journeyman-dm
```

Choose a different save filename if it already exists. In play:

```text
dm I ask Keeper Sen about the observatory.
confirm
dm I lead the party into the instrument hall.
cancel
story
quit
```

`dm` requests a proposal, clarification or unsupported explanation. Inspect the core-owned action summary, then `confirm` or `cancel`. Interpretation alone does not write the save. Changing actor, starting another interpretation or attempting a direct action discards the proposal. Confirmation rechecks the original campaign revision and rules. Clarification currently requires a new self-contained `dm` request; there is no conversational memory.

Direct commands remain available with or without inference. `history` is the mechanical record; `story` shows separately saved generated prose, including after reopening without a model. Outcomes save before narration starts. Timeout, cancellation, unavailable service, malformed output or failed narration storage cannot undo a committed action. Ctrl+C cancels an active inference request. Default request timeout is 45 seconds; `--dm-timeout-seconds` accepts 1–120.

The server is a manually started development process, not a Windows service or startup task. Quit does not stop it. Release its GPU/RAM with:

```powershell
./scripts/stop-local-dm.ps1
```

The stop helper verifies the recorded PID's executable path before stopping it. Campaigns, model files and logs remain. The start helper refuses an occupied port, uses a hidden window and records logs/PID under ignored `artifacts/local-dm/`. It selects `Vulkan0`, verified as the NVIDIA card on this machine; other machines need an audited device choice. First-run download management and process lifecycle in the eventual GUI remain unimplemented.

## Provisioned candidate

| Item | Pinned selection |
| --- | --- |
| Model | Publisher's [Qwen3-4B-GGUF](https://huggingface.co/Qwen/Qwen3-4B-GGUF), Q4_K_M, Apache 2.0 |
| Model revision | `bc640142c66e1fdd12af0bd68f40445458f3869b` |
| Model file | `D:/llm/models/journeyman/Qwen3-4B-Q4_K_M.gguf`, 2,497,280,256 bytes |
| Model SHA-256 | `7485fe6f11af29433bc51cab58009521f205840f5b4ae3a32fa7f92e8534fdf5` |
| Runtime | Official [llama.cpp b11669 Windows Vulkan x64](https://github.com/ggml-org/llama.cpp/releases/tag/b11669), reported build 11669, commit `620d2225c` |
| Runtime archive | 32,182,350 bytes; SHA-256 `2c07574e7bde71321cb785282b20cc821e951132149eeceeea32ddebdbf0598e` |
| Installed runtime | Ignored `.tools/llama-b11669-vulkan-x64/`; not on PATH |
| Serving | `127.0.0.1:18081`, alias `journeyman-dm`, Vulkan0, GPU layers 99, context 4096, one slot, six CPU threads |

The provisioning script uses pinned URLs and verifies both binary archive and model hashes before use. Mismatching existing files are preserved and rejected; interrupted downloads retain `.partial` files for resume. The model license is retained beside the weights. Weights, runtime, downloads, logs and benchmark saves are excluded from Git. This development choice does not select Journeyman's own code/content distribution license or a final shipping model.

## Authority and transport

`core/local-dm` enumerates only actions the core can currently validate for the selected actor. It privately retains exact commands and sends opaque IDs with core-owned descriptions. The model can select an offered ID, ask a question or report unsupported intent. It cannot supply commands, dice, HP, inventory updates, reaction tokens or database writes. A Shield window offers only cast/decline for its target, with the core's persisted decision token. Player confirmation remains necessary even for a schema-valid selection: choosing the wrong legal action is still possible.

Interpretation context is a curated player projection, excluding RNG, private save flags, undiscovered content, database paths and unbounded transcripts. Narration receives only the committed receipt and must match its revision at preparation. The optional `narrations` table is created on the first successful annotation transaction; opening old saves and preparing prompts do not rewrite them. Each annotation references a committed receipt, and the first stored text wins without changing the campaign revision or mechanical ledger.

The adapter uses the [llama.cpp chat completion API](https://github.com/ggml-org/llama.cpp/blob/master/tools/server/README.md), JSON Schema constrained output, temperature zero and disabled thinking. Its choose example writes `action_id` before `kind`, matching this backend's ordered schema grammar. The parser accepts either property order. Live checks caught an earlier prompt whose `kind`-first example made the backend exclude the choose branch after that prefix; a schema-free comparison selected the correct action. A grammar-valid response alone does not establish semantic correctness.

HTTP is restricted to literal loopback or normalized `localhost`, at `/v1/chat/completions`. No proxy, redirects, remote fallback or tools are enabled. The adapter bounds request text, full response size and total request duration, and supports cancellation during network I/O. It rejects truncated completions, tool calls, extra model fields, unknown action IDs and terminal controls. Mock service tests require no model download or external network.

## Measured proof and limits

Hardware: i7-10700, approximately 64 GiB RAM, NVIDIA GTX 1660 Ti with 6,144 MiB reported by `nvidia-smi`, driver 610.60. The pinned runtime loaded the model in approximately 7.54 seconds. These observations establish feasibility on Ian's machine, not a minimum specification.

Run `python -X utf8 scripts/benchmark-local-dm.py` after building and starting the server. It creates a fresh isolated save, tests five read-only interpretations, then sends eight natural-language intents through the actual CLI with explicit confirmation and checks all eight committed receipts and task completion. Results and transcript go to ignored `artifacts/local-dm/`. The maintained successful result is [local-dm-benchmark.json](local-dm-benchmark.json).

The successful run took 15.558 seconds for eight interpretation/confirmation/narration cycles. The first measured interpretation took 1,138 ms with the model already loaded; the identical repeated request took 189 ms with backend prompt caching. Other probes took 602–809 ms. All five matched the expected classification. These are individual observations from one small scenario, not statistical latency guarantees or evidence of general DM ability.

Earlier runs exposed wrong legal proposals on unsupported requests and invented quest completion in narration. Explicit response examples and receipt-only narration improved the observed run. Its eight narrations were manually reviewed: they followed the event sequence, but several awkwardly attributed engine messages to Mara, and key ownership wording was imprecise. Prose is still experimental. There is no semantic verifier proving every generated statement true; generated prose never becomes authoritative world state or input to future mechanical decisions.

The subsequent increment delivers the [installed WinUI shell](desktop.md), using this adapter through the generated protobuf bridge. Its Settings can connect to this separately started service; it does not yet manage GPU runtime/model provisioning.

Still absent: open-ended NPC conversation, authored-versus-generated campaign fact management, broader model evaluation, streaming, speech, general character/rules coverage and managed GUI inference provisioning.
