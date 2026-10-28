# Journeyman

Offline party RPG for Windows. One player controls the party; a local model will run the DM, with a Rust core owning mechanics and campaign state.

Journeyman is the working implementation name adopted from Ian's suggestion on 28 October 2026, replacing the planning name Jordana. The [original handoff](../jordana/HANDOFF.md) remains unchanged as a source record. Its embedded suggested instructions are planning material; the current request is to begin implementation under the new name.

## Implemented

The Rust core and development CLI run a small original observatory task: choose an active party member, explore three connected locations, speak to the keeper, optionally search for a key, unlock the stairs, recover a chart and return it. There is a complete noncombat route even when the search fails.

Commands validate actor, location, prerequisites, request ID and expected campaign revision. SQLite commits campaign state, development RNG state, journal and receipt in one transaction. Retrying a committed request after reopening returns its original receipt. The player query exposes discoveries rather than the internal save.

This is the first foundation increment, not the complete handoff Stage 1. Combat, interrupts, character classes, spells, tactical geometry, local inference and the Windows GUI are not implemented. The fixture's search procedure and prepared actors are explicit development campaign data, not verified fifth-edition character sheets. No model or rulebook content is bundled.

## Run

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

## Architecture and delivery

`core/domain` owns gameplay, validation, persistence and projections. `core/cli` calls its public command API directly. `content/observatory.json` contains original scenario data with a version pinned in each save. SQLite schema 1 and content `observatory-foundation-v1` are the initial development formats; unknown versions are rejected without migration or overwrite.

The planned desktop application follows Jupiter style standard 1.1: WinUI 3/C#, Jupiter.UI with build-time checks, and a narrow versioned protobuf C ABI over this core. The GUI release command must build an installer, bundle prerequisites, register an uninstaller and stable upgrade identity, preserve player data and register **Journeyman** in Start. Installation and Start launch verification are required before GUI delivery. There is no GUI or installed application yet.

See [decisions and source audit](docs/decisions.md), [coverage](docs/coverage.md) and [validation](docs/validation.md). No code or content distribution license has been chosen; this private implementation does not select one implicitly.
