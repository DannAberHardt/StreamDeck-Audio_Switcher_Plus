## Description

Audio Device Switcher is an Elgato Stream Deck plugin for setting the default Windows audio device. **Windows only** - macOS is not supported.

> **This is a fork** of [Morgan Scruggs](https://github.com/morganscruggs)' [Audio Switcher Plus](https://github.com/morganscruggs/StreamDeck-Audio_Switcher_Plus), itself a fork of [Fred Emmott](https://github.com/fredemmott)'s original [StreamDeck-AudioSwitcher](https://github.com/fredemmott/StreamDeck-AudioSwitcher). This fork keeps only the native C++ (exe) build, without a demo edition, under its own name and plugin UUID (`com.dannaberhardt.audiodeviceswitcher`), so it installs alongside either of them. All credit for the plugin's design and features goes to them.

Features (details in [the exe README](audio-switcher-exe/README.md)):

- a "Switch Audio Device" key for any number of devices - one sets it, two toggle, more step through them
- output, input, or both at once; the default device, the communications device, or both ("All")
- fuzzy device matching, hiding unplugged devices and Windows' device-type suffixes
- icons and colors per device or per key, including your own images, and backgrounds
- "Sound Control Panel" and "Sound Settings" keys
- an "Audio Device Volume" dial for the Stream Deck +, which can also switch devices

## Layout

- [`audio-switcher-exe/`](audio-switcher-exe/) - the plugin's C++ sources (`Sources/`), its manifest template (`sdPlugin/`), and its README and troubleshooting guide.
- [`shared/`](shared/) - the button icons, the property inspector, the dial's touchscreen layouts and the `VERSION` file, copied into the plugin by the build.
- [`DEFAULTS.md`](DEFAULTS.md) - every setting and its default.

## Building

Needs Visual Studio 2022 or its Build Tools with the "Desktop development with C++" workload (which brings CMake along). Packaging with `-Package` also needs Node.js. Two scripts at the repo root - one builds, the other installs:

```powershell
powershell -ExecutionPolicy Bypass -File build-all.ps1
powershell -ExecutionPolicy Bypass -File install.ps1
```

[`build-all.ps1`](build-all.ps1) builds the plugin into `com.dannaberhardt.audiodeviceswitcher.sdPlugin\` at the repo root (add `-Package` to also pack it into `dist\` as a `.streamDeckPlugin`). It never touches Stream Deck, which keeps running throughout. [`install.ps1`](install.ps1) then quits Stream Deck (asking it to close, or asking you to quit it - never killing it, which can lose the global settings) just long enough to copy the build into its Plugins folder, and starts it again - even if the copy fails. See [the exe README](audio-switcher-exe/README.md#building-from-source) for building by hand.

## Moving keys over from Audio Switcher and Audio Switcher Plus

While Stream Deck is closed, `install.ps1` also runs [`migrate-profiles.ps1`](migrate-profiles.ps1), which moves keys made with Fred Emmott's Audio Switcher or Morgan Scruggs' Audio Switcher Plus (exe, Node or demo) over to this plugin, keeping their devices and settings - a Set or Toggle key becomes a "Switch Audio Device" key with its devices. It backs up each Stream Deck profile it changes into `profile-backups\` first, and running it again changes nothing. Device icons and custom icons that Audio Switcher Plus kept in its global settings aren't moved. To see what it would move without changing anything, or to skip it:

```powershell
powershell -ExecutionPolicy Bypass -File migrate-profiles.ps1 -DryRun
powershell -ExecutionPolicy Bypass -File install.ps1 -SkipMigration
```

## Releasing

CI builds and packages the plugin on every push. [`RELEASE.md`](RELEASE.md) has every step of a release; pushing a tag that matches [`shared/VERSION`](shared/VERSION) drafts a GitHub release with the `.streamDeckPlugin` file and the exe's debug symbols.

## Notes

This uses undocumented and unsupported Windows APIs. These have apparently worked since Windows 7, but they might stop working at any time or have unexpected side effects.

The exe isn't code-signed, so Windows' Smart App Control can block it - see [TROUBLESHOOTING.md](audio-switcher-exe/TROUBLESHOOTING.md).

## Getting Help

Check [the troubleshooting guide](audio-switcher-exe/TROUBLESHOOTING.md) first. If that doesn't help, [open an issue](https://github.com/DannAberHardt/StreamDeck-Audio_Switcher_Plus/issues).

## Thanks

- Thanks to [Morgan Scruggs](https://github.com/morganscruggs) for [Audio Switcher Plus](https://github.com/morganscruggs/StreamDeck-Audio_Switcher_Plus), which this fork is based on.
- Thanks to [Fred Emmott](https://github.com/fredemmott) for creating the original [StreamDeck-AudioSwitcher](https://github.com/fredemmott/StreamDeck-AudioSwitcher).
- Thanks to "EreTIk" for finding/documenting the COM interface this relies on.
- Thanks to "LordValgor" for the idea of making the original plugin.

## License

This project is [MIT-licensed](LICENSE).
