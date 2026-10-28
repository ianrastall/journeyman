# Coverage

28 October 2026. This table describes executable behavior, not planned controls.

| Area | Status and authority | Evidence / limits |
| --- | --- | --- |
| Party control | Four original fixture actors; player chooses actions; combat focus follows initiative/reaction | Invalid actors and wrong-turn actions rejected; no legal level/class builds or split party |
| Exploration | Original three-location network, shared party travel, keyed door, chart recovery | Routes and door prerequisites checked; connected reciprocal content graph tested |
| Social interaction | Authored keeper request and offered key, reachable through interpreted intent | Player chooses whether to ask or return chart; no open-ended NPC dialogue or persuasion system |
| Search | Explicit fixture campaign procedure: d20 + content bonus, target 12, one attempt per party | Seed/resume parity, both outcomes and failure recovery tested; no verified fifth-edition skill system |
| RNG | Core-owned seeded SplitMix64 with unbiased d20 sampling | Persisted with transaction; required development seed; production randomness policy still open |
| Inventory / objective | Shared stair key and single chart instance | Duplicate taking, illegal returns and completion rejected; no general inventory implementation |
| Persistence | SQLite schema 1; immutable versioned bundled content reference | Reopen, idempotency, stale writer, unknown version and injected ledger-write failure tests |
| Visibility | Player projection and player-visible receipts | No RNG/internal flags/undiscovered key location in initial projection; no full DM/NPC/individual knowledge model |
| Combat | Optional original training sentinel; initiative, one attack/pass per turn, natural 1/20, critical dice, nonlethal knockout | Fixed five-square geometry and reach; no movement, cover, death saves, legal character builds or general conditions |
| Shield interrupt | Persisted hit-before-damage decision; slot/reaction spending; triggering attack rechecked; expiration on own turn start | Cast/decline, ineffective Shield, critical hit, skipped unconscious turn, reopen, competing responses, failed-write rollback and replay tested; no other spells or general effect timers |
| Knockout recovery | Explicit one-hour wait after training wakes knocked-out PCs at 1 HP | No HP/slot restoration; waiting is time advancement rather than an unconscious PC action |
| Fifth-edition sources | Selected primary combat/Shield procedures checked; no compendium imported | [Source audit and declared limits](combat-rules.md); no redistributed rulebook text, general spell/character coverage or full conformance claim |
| Local DM / generation | Loopback adapter; legal action selection, clarification, unsupported intent; player confirms; optional receipt narration | Qwen3-4B Q4_K_M / Vulkan live playthrough passed; malformed/stale/cancel/timeout/storage failures tested; prose remains experimental; [evidence and limits](local-dm.md) |
| WinUI desktop / installer | Installed 0.2.0; campaign creation/open/resume, party/actions/history, optional reviewed intent and narration, shared appearance settings | WinUI 3 + Jupiter.UI + generated protobuf C ABI; self-contained installer and stable update identity; bounded scenario, not general campaign UI; [desktop details](desktop.md) |
