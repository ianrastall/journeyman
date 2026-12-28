# Journeyman 0.6.0

## Migration and saves

Open **Journeyman** from Start. The Godot edition uses a separate game directory under the existing per-user Journeyman installation. Upgrades keep the older program accessible through **Journeyman Classic**. Fresh installs provide the Godot game only. Classic SQLite campaigns, settings and original model integrations remain with Classic. The Godot game does not convert Classic SQLite saves.

Godot stores the roster, campaign snapshots, journal and active encounter in **user://roster.dat**, normally under **%APPDATA%/Godot/app_userdata/Journeyman**. The previous write is retained as **roster.dat.bak**. On first launch, an existing Party Folio roster is copied if available. The old data stays in place. Characters without XP retain their levels at the minimum XP for their total character level. A fresh character starts at level 1 with 0 XP. The first increase is at 300 XP. An earned level can go into the selected class or a new class if its prerequisites are met.

## What the game resolves

- One player controls the active heroes. The book creates characters with starting gear, hit points, skills, spells and choices. The builder covers all 12 SRD classes, the 20 class levels, the included subclasses, 17 feats and 339 spells. It uses current scores and choices when validating multiclass builds. It does not reconstruct every prior training and preparation decision.
- **Adventures** loads the two built-in JSON modules and drop-in files. The game resolves movement between rooms, flags, legal choices, authored conversations, skill checks and XP. A shared roster can continue one saved playthrough of each module ID. New module revisions need a new ID to appear alongside a saved campaign.
- **Local GM** optionally sends typed intent, room name and eligible action labels to the existing loopback chat endpoint at http://127.0.0.1:18081/v1/chat/completions using the journeyman-dm alias. A valid action number is offered for confirmation. No model can set character stats, edit a save or create an arbitrary action. The Godot interface does not generate free-form scenes or narration. The existing [local server guide](docs/local-dm.md) covers the optional development server. Model weights are separate.
- Combat uses a 10 by 7 board with five-foot squares, up to 14 party members, blocked lines of sight, terrain costs, automatic initiative, enemy pursuit and attacks, reactions, saving throws, concentration, damage, death saves and encounter settlement. After movement or an action, use **End turn** to pass control. Combat disables changes to the roster. Hover a token for details or open Initiative.
- Weapon attacks include class attack counts, proficiency, selected masteries, criticals and eligible riders. Examples include Sneak Attack, Rage, Divine Smite, Uncanny Dodge, Stunning Strike and Shield. The Spells tab filters by preparation, remaining costs, turn economy, targeting and implemented effects. It offers supported attack, area, control, buff and healing spells. Automatic reactions can spend resources. **Long rest** restores the active party between encounters.

## Limits and homebrew choices

This is a playable first Godot release. Combat implements a subset of the builder's spell and class options. The supported spell tables and reaction rules are in **game/battle.gd**. Creature-targeted area templates, status timing, movement, opportunity attacks, weapon and form attacks, resistances and multi-target effects use simplified procedures. Combat does not implement every SRD spell, class interaction, monster, environment, item, or reaction decision. Unsupported options remain available in the builder and reader. No GM bookkeeping is required for supported encounters.

The authored modules define branching paths. Open-ended exploration and new enemy behavior require further development. The practice maps use homebrew opponents and repeatable XP. Retreat or defeat gives no XP. Fallen characters are recovered at 1 HP on leaving the fight. A party with no conscious heroes loses the encounter. The game lets the party rest between fights without a campaign clock. Classic and Godot use different rules engines.

## Verification on Windows x64

- Godot 4.4.1 ran all eight suites through **build.ps1**. Checks covered 240 single-class rows, 132 ordered class pairs, 108 class/species builds, 7,557 spell replacements, 816 gear checks, 36 simulated encounters across levels 1, 5 and 20, and 696 action trials. The battle suite took 14.21 s in the editor. These counts describe executed tests, not exhaustive rules conformance.
- The rendered adventure test reloaded a battle, returned through the Observatory, checked the one-time quest payout and earned level, then switched to the mine. An additional smoke test loaded the [module guide](docs/modules.md) example from a separate folder and finished its quest.
- The local GM transport was exercised against a mock loopback server. The configured GGUF was absent. Live inference quality was not measured.
- The Windows release smoke check took 90.6 ms inside the running game for module presence, opening the 364-page reader and checking the last page, high-level and multiclass builds and an encounter with legal actions. Startup time is excluded. Installation checks verified the packaged binaries, Windows uninstaller entry, both Start targets and a responsive Journeyman window. The previous roster, Classic binary and preferences retained their file hashes.

- The inherited Classic Rust workspace passed 49 tests with Cargo in locked offline mode.
