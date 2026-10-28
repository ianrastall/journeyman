# Initial decisions and source audit

28 October 2026.

## Product and first increment

Use Journeyman for the application and `D:/jupiter/journeyman` for its implementation. Preserve `D:/jupiter/jordana/HANDOFF.md` as the historical handoff, including its original name. There was no existing application or Git repository in that directory to migrate. The workspace request authorizes beginning actual development; the handoff's proposed details are not all settled requirements.

The initial executable path is an original authored exploration task with a deterministic core and CLI. This establishes persistence and authority before inference. The keeper offers a key without selecting the PCs' dialogue or committing them to a bargain. The party may instead search the hall, once; failure leaves the keeper route available. Returning the chart is the player's explicit choice.

Four fixture actors and a three-location network are reversible defaults. The actor list comes from content rather than a fixed four-slot engine array. Travel currently moves the whole party. This increment uses topological connections, not tactical geometry, distance or line of sight. NPC dialogue is authored text. Search uses the declared campaign procedure `d20 + actor search bonus >= 12`; it does not claim verified rules-as-written coverage. Character level and classes remain unset pending a source-backed combat scope.

SQLite with its bundled native runtime is selected for the initial store. Each command acquires an immediate write transaction, reads current authoritative state, checks receipts/revision, validates and commits snapshot plus receipt. A second connection cannot act against stale state. No in-memory state cache can drift from the database. Request IDs are scoped to one save. A completed command's exact retry works after later actions and reopen. Unknown save/content versions fail closed; migrations must be added before a format change. The current JSON snapshot is an internal persistence detail, not the future interop protocol.

## Local source evidence

- Read workspace AGENTS.md, jupiter-plan.md, canonical stack, binding style introduction/adoption requirements and Jupiter.UI readme. Inspected Chess Engine Compiler's maintained ABI and per-user installer for later integration patterns; no GUI has been copied or shipped.
- Read the complete planning handoff, library README, provenance manifest, editorial verification record and the report's chapter 17 source hierarchy/coverage. Primary books remain local references, not distributable app content. The manifest identifies the local Monster Manual PDF under a 2024 filename; the report identifies the revised book as 2025. Primary pages still need direct verification when actual mechanics are added.
- Root and `report/` Markdown copies are identical by SHA-256: `B87270BCFE2019AAB2723174638019BABFCA4189F8E5EE671B5BBBEE9134C27B`. No research report was imported into the repository.
- Executed `verify_math.py` through its `run()` function, compared all 24 exact/decimal results with the supplied JSON and passed. This avoided the script's main routine, which rewrites its source-side output file. Research files were not changed. These are selected example checks, not complete game-rules validation.
- Art CSV and map briefs remain reference material. No generated artwork or book extracts are bundled. The tiny observatory task was authored afresh for this increment, not transcribed from the report's integrated example.

## Environment and inference

Initial audit: observed Intel i7-10700 and 68,365,320,192 bytes physical RAM (about 63.7 GiB). Windows reports an NVIDIA GTX 1660 Ti plus Intel UHD 630. WMI's adapter-memory value is unreliable for actual VRAM sizing; do not select a model from that field. The third increment subsequently verified 6,144 MiB with `nvidia-smi` and measured actual Vulkan inference; see [local-dm.md](local-dm.md).

The default Rust resolves to 1.97.0, but 1.99.1 MSVC is already installed and responds successfully. Pin that installed toolchain for this workspace. Use the existing Jupiter package set for the initial core: rusqlite 0.40.2 with bundled SQLite, serde/serde_json, clap 4.6.7 and tempfile for tests; Cargo.lock records resolution. Checked the published crate documentation for [rusqlite 0.40.2](https://docs.rs/crate/rusqlite/0.40.2) and [clap 4.6.7](https://docs.rs/crate/clap/4.6.7). This is reuse of a compatible local baseline, not a claim that all packages are the latest.

No `ollama` or `llama-server` command was found on PATH, no matching Ollama/llama/LM Studio process was observed and Ollama was absent from the two standard executable locations checked. This is a targeted check, not an exhaustive disk inventory.

`D:/llm/models/ollama/manifests/registry.ollama.ai/library/qwen3-coder/30b` exists. It references a model layer of 18,556,688,736 bytes, digest `1194192cf2a187eb02722edcc3f77b11d21f537048ce04b67ccf8ba78863006a`. The layer is absent from that cache's blobs directory, which contains only config, license and parameter files (12,028 bytes total). This manifest was not evidence of an available model. The third increment provisions separate Qwen3-4B weights, preserving that cache.

The initial inference audit was unproven; the third increment now establishes a bounded structured-output and latency baseline with explicit development provisioning. Broader model quality and shipping lifecycle decisions remain open.

## Decisions still open

- Narrative/map balance and what campaign preparation the player can inspect.
- First supported level/classes and legal prepared character builds; broader combat procedures beyond the checked training/Shield fixture.
- Final shipping model/backend, GUI provisioning, managed process versus existing service, acceptable latency.
- Difficulty, death/reload behavior, advancement and campaign content boundaries.
- Code/content licenses and sharing scope. Do not publish the project until these are settled.

The next increment implemented the bounded combat/Shield proof described below. No full Stage 0 or Stage 1 completion is claimed while the listed gaps remain.

## Combat and persistent decision increment

28 October 2026: implemented an optional training encounter with all four PCs and an original sentinel. Selected primary-book procedures and official online rules/errata were checked for initiative, attack rolls, damage, knockout and Shield. See [the detailed evidence and fixture boundaries](combat-rules.md). PC level/classes remain open; fixture statistics do not imply legal prepared character builds.

Combat runs in fixed, explicitly recorded geometry. Player tie order and voluntary actions are inputs; the core owns enemy actions, rolls, resources and timing. The first interrupt is Shield after a hit but before damage. Its pending target, roll and turn are persisted. Spell slots, reaction use, HP and continuation commit together, with exactly-once replay and stale-choice rejection. Unconscious actors still have turn starts for effect expiry. The completed encounter remains a combat snapshot; a general exploration clock/effect scheduler remains future work.

The noncombat objective is unchanged. Training may be skipped or yielded; melee knockout is used throughout, and an explicit one-hour wait after training wakes knocked-out PCs without healing or restoring spell slots. These are bounded encounter choices, not campaign death/difficulty decisions.

Foundation saves/receipts remain readable through optional/defaulted fields in schema 1. The additive encounter has a separate content version, and opening an old save does not rewrite it. The previous binary cannot load new combat fields; downgrades are unsupported.

The next increment establishes the measured adapter below. Complete prepared character/source coverage and reusable map procedures as the playable slice grows, then deliver the installed WinUI/Jupiter.UI application. Journeyman's distribution licenses remain unselected.

## Local DM increment

Ian confirmed no local model was available. Provisioned the publisher's Apache-2.0 Qwen3-4B Q4_K_M weights outside the repository and the official pinned llama.cpp b11669 Vulkan runtime under ignored development tools, verifying download hashes. This is a reversible candidate for the measured machine rather than a final shipping commitment. [Local DM documentation](local-dm.md) records paths, sources, hashes, startup/shutdown, latency, failed evaluations and remaining quality limits.

The model interprets intent against a core-validated catalogue. It does not construct commands or effects, and every proposal waits for player confirmation. Narration occurs after the mechanical transaction, receives only the committed receipt and persists as an optional separate annotation. It is not future campaign fact or model context. Loopback-only transport has no cloud fallback, tool execution or redirect/proxy support. Cancellation, size limits and timeouts bound requests; direct commands continue without inference.

Selected [reqwest 0.13.5](https://docs.rs/crate/reqwest/0.13.5), [Tokio 1.54.1](https://docs.rs/crate/tokio/1.54.1) and [tokio-util 0.7.20](https://docs.rs/crate/tokio-util/0.7.20) after checking published primary documentation. Reqwest uses HTTP/JSON without TLS features because this adapter accepts only loopback HTTP. The default test suite uses mock local sockets and never downloads weights.

The following increment delivers the installed shell. Continue evaluating beyond the tiny fixture and improve narrative quality while completing legal prepared characters and reusable map procedures. Do not mistake the local interpreter proof for a complete general-purpose DM.

## First installed desktop slice

28 October 2026: implemented WinUI 3/C# with shared Jupiter.UI and the existing Rust authority behind a generated protobuf C ABI. The first workspace presents the current original scenario, party selection, core-validated actions, mechanical record and optional local-model proposal/narration flow. It uses a single-campaign document layout with a right inspector; no new game rules, tactical map or decorative imagery is implied.

Ship the bounded playable core now as a per-user Windows installer rather than waiting for full rules coverage. `build.ps1` is the normal release entry and produces the installer after Rust, managed/native and style checks. It bundles runtime prerequisites, registers Journeyman in Start and installs a registered uninstaller with a stable upgrade identity. Settings and player campaigns are separate from binaries and survive update/uninstall/reinstall, verified by hashes. This is private local delivery; no code/content license or external publication was selected. [Desktop details](desktop.md) document ABI ownership, lifecycle, platform scope and remaining work.
