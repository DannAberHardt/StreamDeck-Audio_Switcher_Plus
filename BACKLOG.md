# Backlog

Ideas and fixes not built yet.

## Own copy of the global settings

Stream Deck 8 keeps a plugin's global settings (device icons and colors, custom icons, "Show help text") in two parts: an AES key in Windows' Credential Manager (`com.dannaberhardt.audiodeviceswitcher/com.dannaberhardt.audiodeviceswitcher`) and the encrypted settings in the registry (`HKCU\Software\Elgato Systems GmbH\StreamDeck`). On 2026-12-16 the two stopped matching after icons were picked: from then on every start logged "Failed to parse account settings from credentials" and handed the plugin empty settings, so every picked icon was lost. Deleting both parts fixed it; it didn't happen again in a test with built-in and custom icons. The cause is unknown - most likely a Stream Deck bug (also reported for Stream Deck 7.6 by github.com/SectorTll/streamdeck_audio).

Idea: the plugin keeps its own copy, `%APPDATA%\com.dannaberhardt.audiodeviceswitcher\global-settings.json`, written (temp file, then renamed) on every `didReceiveGlobalSettings` with settings, and put back with `setGlobalSettings` when Stream Deck hands it none. Kept out of the plugin folder, which installing and Stream Deck updates replace. If built: add `GlobalSettingsFile()` to the identifier list in `AGENTS.md`, and note it in `DEFAULTS.md` (Global settings), `TROUBLESHOOTING.md` and `CHANGELOG.md`.
