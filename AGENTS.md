# Agent notes

## One plugin, the native exe

This repo is **Audio Device Switcher**, a fork of Audio Switcher Plus that keeps only its native C++ build (see [`README.md`](README.md)). There is no Node version and no demo edition: don't add either back.

- **Sources:** [`audio-switcher-exe/`](audio-switcher-exe/) - C++ in `Sources/`, manifest template in `sdPlugin/`.
- **Shared assets:** [`shared/`](shared/) - the button icons, the property inspector, the volume dial's touchscreen layouts (`layouts/`) and the `VERSION` file the build reads its version from (bump it there, not in the manifest). The build copies them into the plugin.
- **Build output:** the untracked `com.dannaberhardt.audiodeviceswitcher.sdPlugin/` at the repo root - don't edit it; likewise `dist/`.
- **Identifiers:** the plugin UUID is `com.dannaberhardt.audiodeviceswitcher`, and each action's UUID starts with it (`.toggle`, `.set`, `.soundcontrolpanel`, `.soundsettings`, `.volume`). They appear in `sdPlugin/manifest.json.cmake`, as constants in `Sources/AudioSwitcherStreamDeckPlugin.cpp`, as the project name in `audio-switcher-exe/CMakeLists.txt` and in `install.ps1` and `migrate-profiles.ps1` - change them together, or not at all (a new UUID makes it a different plugin to Stream Deck, and existing keys stop working).
- **Moving older keys over:** [`migrate-profiles.ps1`](migrate-profiles.ps1), run by `install.ps1` while Stream Deck is closed, rewrites keys of Audio Switcher and Audio Switcher Plus in Stream Deck's profiles to this plugin's UUIDs; the plugin's settings migration (`SettingsMigration.cpp`, `settings-migration.js`) then converts their settings. Keep its list of actions in step with the manifest's. It writes into the user's Stream Deck profiles, so the "ask before installing" rule below covers running it too.

Many comments in the C++ sources and the property inspector say a function "mirrors" one "in the Node plugin". That plugin lives on only upstream (morganscruggs/StreamDeck-Audio_Switcher_Plus); the comments are history, not something to keep in step.

## Settings defaults

[`DEFAULTS.md`](DEFAULTS.md) lists every setting of every action, plus the global ones: its options, its default, and what it's saved as. **Keep it up to date in the same change** whenever a setting is added, removed or renamed, or an option or a default changes, whether in the property inspector, the plugin or the settings migration. The defaults are set in the two places it names (the property inspector and the exe), and they must agree. If you find them disagreeing, or `DEFAULTS.md` out of step with the code, fix it or say so. When reporting back, say whether `DEFAULTS.md` was updated.

## Building

Before building, rebuilding, or installing, read the build steps in [`audio-switcher-exe/README.md`](audio-switcher-exe/README.md) ("Building From Source") rather than guessing.

**Fully quit Stream Deck before installing.** Its main process (`StreamDeck.exe`), not just the plugin's own process, holds file handles inside `%APPDATA%\Elgato\StreamDeck\Plugins\`, and the install step's auto-sync to that folder fails with a permission error if Stream Deck is running - the compile itself will still report success, so this is easy to misdiagnose as "installed but not picked up."

[`build-all.ps1`](build-all.ps1) at the repo root builds the plugin unattended while Stream Deck keeps running (the build's own copy into the Plugins folder is turned off with `SYNC_TO_STREAMDECK=0`), and with `-Package` packs it into `dist/`. It finds CMake on PATH, in `C:\Program Files\CMake`, or bundled with Visual Studio (found with vswhere). [`install.ps1`](install.ps1) installs what's been built: it quits Stream Deck only to copy the plugin in, and starts it again. Prefer them to running the steps by hand; keep them in step with the README's build steps.

**Ask before building, and ask again before installing.** Once a request's change is made, ask the user whether to build it rather than running `build-all.ps1` straight away (compile checks while making the change are fine). Once a build has finished, ask whether to install it - and never run `install.ps1`, or anything else that closes Stream Deck or writes into its Plugins folder, unless the user says to: installing restarts Stream Deck under them.

## Releasing

[`RELEASE.md`](RELEASE.md) lists every step of a release - follow it in order. Keep it in step with the scripts and workflows it describes (`build-all.ps1`, `install.ps1`, `.github/workflows/`) whenever one of them changes. Committing, tagging and pushing are only done when the user asks.
