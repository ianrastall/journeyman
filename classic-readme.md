# Journeyman

Offline party RPG for Windows. One player controls the party; a local model interprets intent and narrates the development scenario, with a Rust core owning mechanics and campaign state.

Journeyman is the working implementation name adopted from Ian's suggestion on 28 October 2026, replacing the planning name Jordana. The [original handoff](../jordana/HANDOFF.md) remains unchanged as a source record. Its embedded suggested instructions are planning material; the current request is to begin implementation under the new name.

## Implemented

The Rust core and development CLI run a small original observatory task: choose an active party member, explore three connected locations, speak to the keeper, optionally search for a key, unlock the stairs, recover a chart and return it. There is a complete noncombat route even when the search fails.

Commands validate actor, location, prerequisites, request ID and expected campaign revision. SQLite commits campaign state, development RNG state, journal and receipt in one transaction. Retrying a committed request after reopening returns its original receipt. The player query exposes discoveries rather than the internal save.

The second increment adds an optional training-sentinel encounter: initiative, turns, melee attacks, critical hits, HP and nonlethal knockout. Mara can cast Shield in a persisted reaction window before damage; the decision survives quit/resume, and retries cannot spend resources or deal damage twice. Combat uses a fixed five-square formation. [Rules evidence and limits](docs/combat-rules.md) distinguish checked procedures from fixture assumptions.

The third increment adds a real local DM adapter. Natural-language requests produce a core-owned action summary for player confirmation, a clarification or an unsupported explanation. Outcomes save before optional generated narration, which is stored separately and resumes without regenerating it. A pinned Qwen3-4B quantization and llama.cpp Vulkan runtime have been provisioned and exercised on Ian's GTX 1660 Ti. See [setup, measured results and limitations](docs/local-dm.md).

The fourth increment delivers the first installed WinUI 3 desktop slice. Launch **Journeyman** from Start to create or reopen a campaign, select characters and legal actions, inspect the saved record, and review local-model proposals. The shell uses shared Jupiter.UI, a generated protobuf bridge and the same Rust command authority. [Desktop setup and architecture](docs/desktop.md).

This remains a partial handoff Stage 1 with a bounded inference proof. The prepared actors are development statistics, not verified level/class builds. General tactical movement, other spells, death saves and open-ended DM conversations are not implemented. No model weights or rulebook text are bundled in the repository.

## Run and build

The installed application is available as **Journeyman** in Windows Start. The normal release command, `./build.ps1`, checks the core and managed bridge and produces a self-contained Windows installer under `artifacts/installer/`. Campaigns and settings are stored separately and preserved during uninstall. The CLI remains a development/testing front end:

From `D:/jupiter/journeyman` with the installed Rust 1.99.1 MSVC toolchain:

```powershell
cargo test --workspace --locked
cargo run --locked -p journeyman-cli -- new "$env:TEMP/journeyman-demo.sqlite" --seed 42
cargo run --locked -p journeyman-cli -- play "$env:TEMP/journeyman-demo.sqlite"
```

Use another filename for a new campaign; creation refuses to replace an existing save. Seed is required because this is a reproducible development fixture. All accepted actions save immediately. Type `help`, `party` or `look` in the CLI. To finish without a roll:

```text
ask
go hall
unlock
go dome
take
go hall
go courtyard
return
quit
```

`inspect SAVE` and `history SAVE` print player state and committed receipts. `act SAVE COMMAND.json` accepts the same typed command API used by interactive play:

```json
{"request_id":"my-first-action","expected_revision":0,"actor":"mara","action":{"kind":"ask_keeper"}}
```

An exact retry must keep the request ID, revision, actor and action. Different intent requires a new request ID and a fresh revision. Internal saves contain future DM state and should not be passed to a model. The current history contains player-visible receipts only.

For combat, enter the hall and type `challenge` (or `challenge vale tess oren mara` to choose PC initiative tie priority). Use `attack`, `pass` or `yield` on a PC turn; the CLI focuses the current character without choosing an action for them. At Mara's pending hit, use `shield` or `decline`. `party`, `look` and `history` remain available, and `quit` preserves the decision. After a knockout, `wait` advances one hour and wakes the party at 1 HP without restoring HP or slots. An ended encounter remains visible as a combat record. The sentinel can be challenged once and does not guard the stairs.

For inference, start `./scripts/start-local-dm.ps1`, wait for `http://127.0.0.1:18081/health` to report ready, then add `--dm-endpoint http://127.0.0.1:18081/v1/chat/completions --dm-model journeyman-dm` to `play`. Enter `dm I ask Keeper Sen about the observatory.`, review the proposal and enter `confirm` or `cancel`. `story` reads saved prose; mechanical `history` remains separate. Stop the server with `./scripts/stop-local-dm.ps1`. Full provisioning and cancellation instructions are in [local-dm.md](docs/local-dm.md).

## Architecture and delivery

`core/domain` owns gameplay, validation, persistence and projections. `core/local-dm` maps constrained model replies to privately retained core commands; `core/cli` coordinates review, confirmation and optional narration. `content/observatory.json` contains original scenario data; `content/sentinel.json` adds original encounter profiles and positions. SQLite schema 1 and `observatory-foundation-v1` remain supported, with an additive versioned encounter, backward-compatible optional save fields and an optional receipt-linked narration table. Unknown versions are rejected without migration or overwrite.

The desktop application follows Jupiter style standard 1.1: WinUI 3/C#, Jupiter.UI with build-time checks and a narrow versioned protobuf C ABI over this core. `core/desktop` implements that facade; `apps/Journeyman.Interop` owns managed native handles and serialized background calls; `apps/Journeyman` owns presentation. The normal release command builds an installer, bundles prerequisites, registers an uninstaller and stable upgrade identity, preserves player data and registers **Journeyman** in Start. See [desktop delivery and validation](docs/desktop.md) and [validation](docs/validation.md).

See [decisions and source audit](docs/decisions.md), [coverage](docs/coverage.md) and [validation](docs/validation.md). No code or content distribution license has been chosen; this private implementation does not select one implicitly.
