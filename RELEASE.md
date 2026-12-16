# Releasing

How to put out a new version of Audio Device Switcher on GitHub. Work down the list in order. `X.Y.Z` stands for the new version.

The commands are PowerShell, run from the repo root.

## 1. Pick and set the version

- Pick the number: `X.Y.Z+1` for fixes and small additions, `X.Y+1.0` for bigger features.
- Set it in [`shared/VERSION`](shared/VERSION), and nowhere else. The build stamps it into the manifest as `X.Y.Z.0`.

## 2. Update the changelog

- Add a `## X.Y.Z` section at the top of [`CHANGELOG.md`](CHANGELOG.md): what users will notice, one line per change. Leave out changes nobody can see.
- Don't change an earlier version's section.

## 3. Check the docs

- [`DEFAULTS.md`](DEFAULTS.md) lists every setting. Check it covers any setting the release adds, changes or removes.
- Update [`audio-switcher-exe/README.md`](audio-switcher-exe/README.md) (the feature details live there) and [`README.md`](README.md) for new features.

## 4. Build and package

```powershell
powershell -ExecutionPolicy Bypass -File build-all.ps1 -Package
```

The packaging step prints `Version: X.Y.Z.0`. Check it shows the new version. If anything changes after this, build again.

## 5. Test on Stream Deck

- Install the plugin. This asks Stream Deck to quit (or you to quit it), copies it in and starts it again:

  ```powershell
  powershell -ExecutionPolicy Bypass -File install.ps1
  ```

- Check the older plugins' keys were moved over: `install.ps1` prints each key it moved (none, once they all have been).
- Try what changed, then a quick pass over the rest: the Switch Audio Device key (one, two and three devices; Output, Input and Both), the Sound Control Panel and Sound Settings keys, and on a Stream Deck + the volume dial (turn, press, tap to pick a device).

## 6. Commit, push and tag

- Commit `shared/VERSION`, `CHANGELOG.md` and the docs.
- Push `master` and wait for CI to pass. `ci.yml` builds and packages the plugin.
- Tag the release and push the tag. A `v` prefix works too, and a suffix such as `X.Y.Z-beta1` marks a prerelease.

  ```powershell
  git tag X.Y.Z; git push origin X.Y.Z
  ```

  CI's release job checks that the tag matches `shared/VERSION`, and fails if it doesn't. It then drafts a GitHub release with the `.streamDeckPlugin` file and the exe's debug symbols attached.

## 7. Publish the GitHub release

- Open the draft under the repo's Releases.
- Paste the version's bullets from [`CHANGELOG.md`](CHANGELOG.md).
- Publish it.
