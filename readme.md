# Journeyman

Journeyman is an offline, solo party RPG for Windows. Create adventurers, choose who goes on the expedition and play through a module using a two-page rulebook. The game resolves the available choices, rolls checks, runs enemies and keeps a journal.

[Download the Windows installer](https://github.com/ianrastall/journeyman/releases/latest) · [Write a module](docs/modules.md) · [Rules coverage and testing](HANDOFF.md)

## First session

1. Choose a class, species and alignment, enter a name and select **Join party**. Repeat for more heroes. The book assigns starting scores, hit points, equipment and spells. Adjust your gear or preparation before leaving.
2. Open **Adventures → The Quiet Observatory**. You can complete the survey without fighting. For combat, try the optional sentinel with a small party. **The Last Shift** takes the party through an abandoned mine.
3. Switch the acting hero to choose who makes a check. **Choices** works offline. **Local GM** can optionally match a typed request to a legal choice through a local llama.cpp server. Review the suggestion before confirming. The game runs without model weights or an internet connection.
4. In combat, choose a dotted square to move, or choose an action and then a highlighted target. The number below each token is HP. The log explains rolls and damage. Select **End turn** to let the next combatant act.
5. New heroes start at level 1 with 0 XP. At 300 XP the character book offers level 2. Choose the current class or another eligible class. Total character level is capped at 20.

The game saves locally after actions. Each module has one campaign per roster. Campaigns share the party's HP, equipment, resources and XP. The three practice encounters can be repeated. This is a work in progress with a bounded set of combat effects. See [coverage](HANDOFF.md) before designing a module.

## Running from source

Open **game/project.godot** with Godot 4.4.1. The generated rulebook cache is a [release asset](https://github.com/ianrastall/journeyman/releases/download/v0.6.0/srd.dat). Put it at **game/srd.dat**. The complete source archive on the release already includes it. The cache contains the original SRD PDF, the search index and rendered pages. Its SHA-256 is `eef179c8a5e04553e73f4b0df24acc5b7a9b667dc737fb895c1a84c45011096b`.

To build the installer, put the Godot console editor and its companion executable in **game/build**, the matching Windows x64 release template at **game/build/templates/windows_release_x86_64.exe** and install Inno Setup 6. Run `./build.ps1` in PowerShell on Windows. The script runs the game suites, exports, checks the packaged game and compiles the installer in the project root.

## Earlier editions

The [Classic implementation](classic-readme.md) remains in the repository alongside the Godot game. Classic uses Rust, SQLite and WinUI. Its original build script is now **build-classic.ps1**. Existing installations keep the Classic executable for old SQLite saves. The Godot game has a separate save format. See [migration](HANDOFF.md) for details.

[SRD credit and engine notices](game/LICENSE.md). The original adventures are homebrew. No third-party adventure or model weights are included.
