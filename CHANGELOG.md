# Changelog

## Unreleased

- First version as Audio Device Switcher, forked from Audio Switcher Plus 1.2.1 by Morgan Scruggs.
- New name and plugin UUID (`com.dannaberhardt.audiodeviceswitcher`), so it installs alongside Audio Switcher Plus. Keys made with Audio Switcher Plus don't carry over: set them up again with this plugin.
- Native (exe) build only - the Node version and its demo edition are gone.
- `install.ps1` moves keys made with Audio Switcher (Fred Emmott) and Audio Switcher Plus over to this plugin, keeping their settings (`migrate-profiles.ps1`).
- `install.ps1` no longer kills Stream Deck, which could leave its stored global settings (picked icons) unreadable: it asks Stream Deck to close, or you to quit it.
- A title for each of a key's devices, shown on the key while it shows that device, with `{name}`, `{type}` and `{device}` filled in from the device and `\n` for a new line.
