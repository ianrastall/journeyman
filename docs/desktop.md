# Journeyman desktop 0.2.0

First installed Windows slice, 28 October 2026. This puts the existing observatory scenario behind a WinUI 3 interface; it does not expand the rules or turn the bounded interpreter into a general DM.

## Use

Launch **Journeyman** from Windows Start. File > New campaign creates a separate save without replacing another campaign. File > Open campaign opens an existing `.sqlite` or `.db` save; the last successfully opened campaign resumes on launch. Select a party member and an available action, then **Perform selected action**. The core saves every accepted outcome immediately. Combat automatically focuses the current actor or Shield decision target.

The campaign record shows the core's outcome first, followed by optional generated prose in smaller text. Party statistics, shared inventory, training status and pending Shield costs remain visible. Training is optional. Current characters are development statistics, not verified class builds. New desktop campaigns use development seed 42; the CLI remains available for other explicit seeds.

File > Settings provides the shared Jupiter appearance controls and optional local DM connection settings. Model inference requires the separately provisioned local service described in [local-dm.md](local-dm.md); the installer does not download weights or start a GPU process. Enable the connection, enter party intent, choose **Interpret intent**, review the proposal and **Confirm proposal** or **Discard proposal**. Interpretation cannot change the campaign. Cancellation or narration failure leaves committed outcomes saved. The request timeout is 45 seconds. Direct actions work without inference.

Shortcuts: Ctrl+N new campaign, Ctrl+O open, F5 refresh, Ctrl+, settings, F1 help and Windows' Alt+F4 to close. Closing while a request is active asks the core to cancel inference and waits for the call to finish before releasing native resources. A transaction already committed is never rolled back by closing the window.

## Build and installation

```powershell
# Normal release command: checks, managed/native proof, publish and installer.
./build.ps1
```

Output: `artifacts/installer/Journeyman-0.2.0-Setup.exe`. The per-user installer installs under `%LOCALAPPDATA%/Programs/Journeyman`, registers the **Journeyman** Start shortcut and an uninstaller. It carries the .NET 10 runtime, Windows App SDK runtime, Rust DLL and app-local Microsoft VC x64 runtime files from the installed Visual Studio redistributable directory. No separate runtime installation is required by this package. Installer production fails if these prerequisites or compiled XAML resources are missing. `-SkipTests` skips already completed checks; it still produces an installer.

Build tools: pinned .NET SDK 10.0.113, Rust 1.99.1 MSVC, Visual Studio C++ build tools/redist and Inno Setup 6. The WinUI application references shared `Jupiter.UI` and runs its style check in Error mode on each build. The supported platform is Windows 11 x64 within Microsoft servicing: 24H2 Enterprise/Education or newer; Home/Pro 25H2 or newer. The binary minimum is build 26100, matching Jupiter.UI. Checked on Ian's Windows 11 Pro build 26300; this is not a clean-machine or multi-machine compatibility claim. See [Microsoft's servicing table](https://learn.microsoft.com/en-us/windows/release-health/windows11-release-information).

The installed application is a local private development delivery. No project code/content distribution license has been selected and nothing has been published externally.

## Data and updates

- Settings: `%LOCALAPPDATA%/Jupiter/Journeyman/settings.json`.
- New campaigns: `%LOCALAPPDATA%/Jupiter/Journeyman/Campaigns/`.
- Campaigns opened elsewhere remain at their chosen path.
- Application errors: `%LOCALAPPDATA%/Jupiter/Journeyman/errors.log` when an error occurs.

Application binaries and player data have separate locations. Installer AppId `{95EC86B8-75CF-4DEB-A8F0-BE5338F039F7}` and AppUserModelID `Jupiter.Journeyman` are stable. Future releases keep these identities and install in place; database migrations must preserve the existing schema/content-version checks. Never put player data in the installation folder or add uninstall-delete rules for it. Downgrading a newer campaign to an older core is unsupported.

## Managed/native boundary

`proto/desktop.proto` generates Rust/prost and C#/Google.Protobuf messages during their builds. ABI 1 is independent of protobuf schema version 1 and SQLite schema 1. Unknown protobuf fields follow protobuf's skip rules; unknown operations and unsupported schema versions fail without applying an action. Every response echoes its request ID. Domain failures occupy the response's error field; ABI status 0 means the response was delivered, 1 means invalid transport input, and 2 means a contained panic. Nonzero status leaves the result null. A panic requires restarting the client; no continuation after a damaged session is promised.

Exports: `jm_abi_version`, `jm_create`, `jm_call`, `jm_cancel`, `jm_result_bytes`, `jm_result_free`, `jm_destroy`. Windows x64 C calling convention; lengths are pointer-sized `usize`/`nuint` with checked managed conversion. Requests are limited to 1 MiB. Callers must supply valid live handles and pointer ranges; arbitrary invalid pointers cannot be made safe by validation. Result bytes are borrowed until the matching Rust result free. C# parses before freeing and wraps both owned handle types in SafeHandle. No raw JSON command tunnel, borrowed managed object or Rust domain layout crosses the boundary.

`CoreClient` serializes substantive calls off the dispatcher thread. Calls may move across pool threads. Campaign connections are opened and disposed inside each call, never moved between calls. Session proposal/cancellation storage uses independent mutexes, so cancelling inference does not queue behind its HTTP operation. Closing waits for the active call before deterministic disposal. The facade retains the exact prepared command; confirmation cannot replace its actor, campaign, effects, revision or Shield decision token. Direct action IDs are checked against a fresh actor-specific catalogue and the supplied revision.

Dependency baselines: [Windows App SDK 2.5.1](https://www.nuget.org/packages/Microsoft.WindowsAppSDK/2.5.1), [MVVM Toolkit 8.4.2](https://www.nuget.org/packages/CommunityToolkit.Mvvm/8.4.2), [Google.Protobuf 3.36.2](https://www.nuget.org/packages/Google.Protobuf/3.36.2), [Grpc.Tools 2.84.0](https://www.nuget.org/packages/Grpc.Tools/2.84.0), [prost 0.14.4](https://docs.rs/prost/0.14.4). Cargo.lock and NuGet lock files record the selected graph. Runtime servicing and future Windows App SDK upgrades remain Ian's project maintenance responsibility. Microsoft's [VC deployment guidance](https://learn.microsoft.com/en-us/cpp/windows/redistributing-visual-cpp-files) governs the app-local redistributable files.

Remaining work includes legal prepared characters, reusable maps/tactical movement, broader rules and model evaluation, general NPC/world generation, managed inference provisioning and a more developed campaign workspace.
