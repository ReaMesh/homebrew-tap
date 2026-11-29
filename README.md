# ReaMesh Homebrew Tap

Install [ReaMesh](https://reamesh.com/) on macOS with Homebrew:

```sh
brew install --cask reamesh/tap/reamesh
```

On first launch the app installs its REAPER extension. ReaMesh updates itself
after that, so `brew upgrade` leaves it alone.

## Gatekeeper

ReaMesh is open source and signed ad-hoc. It isn't notarized by Apple, so macOS
blocks a downloaded copy on first launch until you allow it under
System Settings → Privacy & Security → Open Anyway.

The cask removes the `com.apple.quarantine` flag from `ReaMesh.app` right
after installing it, and the app opens without that step. The flag stays on
everything else you downloaded. If you'd rather go through Gatekeeper
yourself, download the DMG from the
[releases page](https://github.com/ReaMesh/ReaMesh/releases) instead.

## Uninstall

```sh
brew uninstall --cask reamesh
```

`brew uninstall --zap --cask reamesh` also deletes the app's settings and the
REAPER extension in `~/Library/Application Support/REAPER/UserPlugins`.

## Maintaining

The cask follows stable releases only. Pre-releases (the Beta channel) never
reach it.

`.github/workflows/bump.yml` checks for a new stable release every six hours.
When it finds one, a macOS runner points the cask at it, installs it, checks
that the quarantine flag is gone and pushes the commit. A failed install
pushes nothing.

To bump right away, run the workflow by hand under Actions (optionally with a
version), or locally:

```sh
scripts/bump.sh          # latest stable release
scripts/bump.sh 1.4.0    # a specific version
```

The script takes the DMG's SHA-256 from the GitHub release, updates
`Casks/reamesh.rb` and commits.
