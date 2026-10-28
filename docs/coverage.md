# Coverage

28 October 2026. This table describes executable behavior, not planned controls.

| Area | Status and authority | Evidence / limits |
| --- | --- | --- |
| Party control | Four original fixture actors; active actor selected by player | Invalid actors rejected; no level/class creation, split party or action economy |
| Exploration | Original three-location network, shared party travel, keyed door, chart recovery | Routes and door prerequisites checked; connected reciprocal content graph tested; no tactical geometry |
| Social interaction | Authored keeper request and offered key | Player chooses whether to ask or return chart; no model or persuasion system |
| Search | Explicit fixture campaign procedure: d20 + content bonus, target 12, one attempt per party | Seed/resume parity, both outcomes and failure recovery tested; no verified fifth-edition skill system |
| RNG | Core-owned seeded SplitMix64 with unbiased d20 sampling | Persisted with transaction; required development seed; production randomness policy still open |
| Inventory / objective | Shared stair key and single chart instance | Duplicate taking, illegal returns and completion rejected; no general inventory implementation |
| Persistence | SQLite schema 1; immutable versioned bundled content reference | Reopen, idempotency, stale writer, unknown version and injected ledger-write failure tests |
| Visibility | Player projection and player-visible receipts | No RNG/internal flags/undiscovered key location in initial projection; no full DM/NPC/individual knowledge model |
| Combat / interrupts | Not implemented | Must verify selected primary rules and pending decision persistence before claiming Stage 1 |
| Fifth-edition compendium | Not imported | No redistributed rulebook text; licensing/attribution review required for future SRD content |
| Local DM / generation | Not implemented | Targeted local cache audit found an incomplete model; latency and offline inference unproven |
| WinUI desktop / installer | Not implemented | Future WinUI 3 + Jupiter.UI + protobuf C ABI; mandatory install/Start verification remains |
