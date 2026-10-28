# Validation

28 October 2026, Windows x64, installed Rust 1.99.1 MSVC. No GUI milestone is claimed.

Run `./scripts/check.ps1` from the project root for formatting, locked tests, warnings-as-errors Clippy and a development build. Cargo uses the machine's configured shared target directory; do not assume the binary is under this repository's `target/`.

## Automated evidence

- `cargo fmt --all -- --check`: passed.
- `cargo test --workspace --locked`: 49 tests passed (11 core unit/content tests, nine exploration campaign tests, six combat campaign tests, four CLI process tests, nine DM contract tests, seven HTTP transport tests and three desktop/ABI contract tests).
- `cargo clippy --workspace --all-targets --locked -- -D warnings`: passed.
- `cargo build --workspace --locked`: passed.

The process tests create a save through the actual CLI, reject an overwrite, select a party member, explore, quit, resume in another process, finish the task, inspect the saved result and verify all eight committed receipts. JSON command tests verify exact replay, invalid commands and malformed input exit codes.

Core tests cover invalid actor, invalid location, locked route, missing prerequisites, duplicate item operations, stale revision from another connection, exact receipt replay after later actions/reopen, conflicting request ID, save preservation and rejection of unknown database versions. A SQLite trigger injects a failure during ledger insertion after snapshot update: both the snapshot and ledger roll back, and a retry rolls the same die as a pristine campaign.

The initial seeded-resume test also passed across 40 seeds and both success/failure outcomes, taking about 135 seconds for the full campaign test group on this machine. The maintained test uses two golden seeds (0 rolls 16; 1 rolls 6) to retain both branches, resume parity and successful completion without hundreds of additional durable disk writes. There is no repeated search after a failed attempt, and the keeper route remains available.

Content tests validate unique location/actor IDs, reciprocal references and connected traversal. Initial player projection tests exclude RNG, internal search flags and the undiscovered spare-key location. This is initial visibility evidence, not comprehensive DM-secret or adversarial-model testing.

## Research evidence

All 24 selected math examples match the supplied research JSON through a read-only invocation of `verify_math.py`'s `run()` function. The two Markdown report copies have identical SHA-256 hashes. See [decisions](decisions.md) for source and environment details. These checks do not validate every game rule.

## Remaining acceptance work

The scenario now includes an optional short combat, meaningful Shield interrupt, bounded local-model adapter and installed desktop shell. This remains a partial Stage 1 slice: legal prepared character builds, reusable tactical layouts/movement and broader procedures remain. Selected combat rules have primary-source evidence in [combat-rules.md](combat-rules.md); there is no full rules conformance claim. Local inference has a measured fixture proof in [local-dm.md](local-dm.md). Desktop evidence is recorded below; broad GUI acceptance and cross-machine testing remain future work.

Further desktop milestones retain the Jupiter.UI style checks and installed playthrough/Start/data-preservation checks as release requirements. The first slice's evidence appears below.

## Combat and interrupt evidence

The second increment adds 17 tests. Unit tests check natural 1/20, meeting AC, Shield's increased AC, critical dice without doubled modifiers, declining without spending resources, a strong hit surviving Shield, no prompt on a miss/spent slot, player-supplied initiative ties, fixed geometry and references, knockout at 1 HP, and effect expiration when an unconscious actor's turn starts.

Campaign tests save during a pending reaction, reopen, inject a failed ledger write, resolve, reopen again and retry the exact command. State, RNG continuation, slots, reaction spending, HP and receipt history remain consistent. Wrong actors, expired decision tokens, exploration during a pending hit, wrong-turn attacks and a competing response from a second connection are rejected. A full fight reaches victory and the original chart objective can then finish. Passing throughout reaches defeat; an idempotent one-hour wait wakes the party without HP/slot recovery. Removing the additive fields reproduces the prior save shape and verifies read-only reopening plus old receipt replay.

The new CLI process test starts training with an explicit PC tie order, quits, advances to a pending hit through the core, resumes in a separate interactive process and exercises both `shield` and `decline`, inspection and yielding. It verifies one resource spend at most and one damage application at most. The original noncombat CLI playthrough remains covered.

Tests and development CLI use seeded RNG; these results do not select a production randomness policy, final shipping model or general combat rules implementation. Ended encounter statistics are retained as combat records, not a general clock-driven outside-combat effect simulation.

## Local DM evidence

The third increment adds 17 offline automated tests. Contract tests check read-only preparation/selection, player confirmation, exact replay after reopening, unknown/extra/malformed fields, prompt projection, stale revisions, actor-specific legal actions, matching narration snapshots, first-write annotation persistence and injected annotation failure after an already committed receipt. A pending Shield catalogue exposes only its two supported choices, retaining the real decision token privately.

HTTP tests use actual loopback sockets to verify the outgoing schema/no-tool request, local endpoint restrictions, malformed/truncated/tool responses, multiple completions, oversized known-length/chunked bodies, redirects, bounded timeout and cancellation after a request has reached the mock service. A CLI process test reviews before committing, persists prose across a separate process and preserves the playable outcome when narration returns HTTP 503. These tests do not require running inference.

The actual provisioned Qwen3-4B / llama.cpp service passed five interpretation probes and an eight-action CLI playthrough, with eight receipts and eight saved narrations. Total playthrough time was 15.558 seconds with the model already loaded. The repeat interpretation took 189 ms with prompt caching; this is a single fixture observation. Earlier runs exposed semantic errors and an ordered-grammar/prompt mismatch; the evidence and remaining prose defects are documented in [local-dm.md](local-dm.md), with the successful result in [local-dm-benchmark.json](local-dm-benchmark.json). No broad model accuracy or semantic narration guarantee is claimed.

The start/stop helpers were exercised against the pinned runtime: start hidden, report healthy, verify executable identity and stop. The inference server was stopped after validation to release GPU memory; weights and runtime remain installed in their development locations.

## Installed desktop evidence

The fourth increment adds three Rust desktop/ABI tests and an actual C# interop executable. Rust tests exercise all eight actions through typed desktop requests, independent-session resume, stale catalogue rejection, creation refusing overwrite, unknown operations/schema versions, failed inference preserving save bytes, native ABI version, malformed bytes, null output initialization, response ID echo and result allocation/free. The managed executable traverses the real LibraryImport/SafeHandle/protobuf boundary for the same full adventure and reopens all eight receipts through a new native session.

`./build.ps1` passed the full Rust check, managed/native proof, WinUI build with Jupiter style checking in Error mode, self-contained publish and Inno Setup compilation. The WinUI build reported zero warnings and zero errors. The package includes compiled XAML, resource indexes, native core, .NET 10.0.13 runtime, Windows App SDK and app-local Microsoft VC runtime DLLs. NuGet lock-mode restore and the managed/native proof were also checked after aligning all projects to the win-x64 RID.

Installed 0.2.0 per user on Ian's Windows 11 Pro build 26300. Verified the uninstaller registration and `Get-StartApps` entry `Journeyman / Jupiter.Journeyman`, resolved the Start shortcut to the installed executable, and launched that shortcut. On-screen checks used the computer-use skill: create a campaign, inspect party/inventory/actions, request a live local-model proposal, verify zero ledger rows before confirmation, confirm the keeper action and save its narration, perform direct movement, close and resume both outcomes/prose after reinstall. The title omits the generated filename identifier; empty combat regions are collapsed. Shared appearance controls were inspected and Settings sizing was corrected for the owner's display/DPI.

A same-version installed update, uninstall and reinstall each preserved exact SHA-256 hashes of the settings file and the two-receipt/two-narration campaign. Backup and verification evidence remain under ignored `artifacts/desktop-preservation*`. This proves the current installer lifecycle; an actual future-version upgrade and a clean-machine dependency run have not been tested. The fixed AppId and separate player-data directory define the future upgrade path. See [desktop.md](desktop.md).

The final installed executable, managed assemblies, Rust DLL, compiled main-window XAML and VC runtime were checked against the final publish output by SHA-256. Installer SHA-256: `EF59DAA83746EFB73D94F81E149D992212C0AB05D9E85455EA713CFF5C48DE1A`. The current local DM service was restarted for the desktop live proof; it is an external development process, not an installed app service. No app-specific content palette was introduced; shared Jupiter theme controls were inspected, but a full live contrast-theme acceptance run was not performed.
