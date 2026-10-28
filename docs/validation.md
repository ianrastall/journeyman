# Validation

28 October 2026, Windows x64, installed Rust 1.99.1 MSVC. No GUI milestone is claimed.

Run `./scripts/check.ps1` from the project root for formatting, locked tests, warnings-as-errors Clippy and a development build. Cargo uses the machine's configured shared target directory; do not assume the binary is under this repository's `target/`.

## Automated evidence

- `cargo fmt --all -- --check`: passed.
- `cargo test --workspace --locked`: 12 tests passed (one content test, nine campaign tests, two CLI process tests).
- `cargo clippy --workspace --all-targets --locked -- -D warnings`: passed.
- `cargo build --workspace --locked`: passed.

The process tests create a save through the actual CLI, reject an overwrite, select a party member, explore, quit, resume in another process, finish the task, inspect the saved result and verify all eight committed receipts. JSON command tests verify exact replay, invalid commands and malformed input exit codes.

Core tests cover invalid actor, invalid location, locked route, missing prerequisites, duplicate item operations, stale revision from another connection, exact receipt replay after later actions/reopen, conflicting request ID, save preservation and rejection of unknown database versions. A SQLite trigger injects a failure during ledger insertion after snapshot update: both the snapshot and ledger roll back, and a retry rolls the same die as a pristine campaign.

The initial seeded-resume test also passed across 40 seeds and both success/failure outcomes, taking about 135 seconds for the full campaign test group on this machine. The maintained test uses two golden seeds (0 rolls 16; 1 rolls 6) to retain both branches, resume parity and successful completion without hundreds of additional durable disk writes. There is no repeated search after a failed attempt, and the keeper route remains available.

Content tests validate unique location/actor IDs, reciprocal references and connected traversal. Initial player projection tests exclude RNG, internal search flags and the undiscovered spare-key location. This is initial visibility evidence, not comprehensive DM-secret or adversarial-model testing.

## Research evidence

All 24 selected math examples match the supplied research JSON through a read-only invocation of `verify_math.py`'s `run()` function. The two Markdown report copies have identical SHA-256 hashes. See [decisions](decisions.md) for source and environment details. These checks do not validate every game rule.

## Remaining acceptance work

The noncombat foundation runs without a model, but it is not the full Stage 1 adventure: combat, a meaningful interrupt, character rules and tactical maps remain. No direct primary-rule conformance claim is made. No inference latency or GUI interaction has been tested. No installer, Start Menu registration, upgrade or uninstall verification has been performed because the desktop shell has not been built.

The next persistence proof must exercise a pending decision across save/resume and enforce exactly-once resource/damage effects. The eventual GUI milestone must include the Jupiter.UI style checks, actual installed offline playthrough, Start launch and campaign-preserving upgrade/uninstall.
