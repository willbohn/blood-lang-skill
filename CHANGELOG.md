# Changelog

## Unreleased

### Changed

- The [README](README.md#acknowledgments) credits BloodCraft Anything and Blood Anything for the ideas behind our evidence and porting checks.
- Existing work keeps its own compiler. The [Bloodshot table](references/bloodshot.md#compiler-compatibility) distinguishes declared builds, repairs and blocked trials. The private runner checks a rewrite preview before proposing a pin change and waits for delayed scheduled checks without using stale results.
- The standalone examples and guide target [Blood 0.0.30](https://github.com/anomalyco/blood/releases/tag/v0.0.30). The [upgrade workflow](references/toolchain.md#upgrade-an-existing-project) accounts for the intervening 0.0.29 changes and the new minimum checkout pin. [Bloodshot 0.1.2](references/bloodshot.md) built and rendered an inspected still on its declared Blood 0.0.23; the 0.0.30 pin-only probe stopped at workspace load.
- Every six hours, CI checks for new stable Blood and Bloodshot releases and changed assets. Pull requests and pushes to `main` check the active guide, replay commands, and Linux archive digest offline.
- A scheduled failure can trigger a private update draft and independent agent review. A separately authorized worker can open a PR and merge it once CI passes on the reviewed revision. Local checks never publish or install a release.

### Added

- [Linux desktop (`pkg/ui`) and Electron-to-Blood migration guide](references/desktop.md), covering Clang 19+ `#embed`, pinned `wgpu-native` v29.0.1.1, `BLOOD_CC` wrapping, `$ORIGIN` `RUNPATH` and `setgid` `AT_SECURE=1` traps, Wayland/KDE Plasma integration, pre-alpha security boundaries, side-by-side coexistence/rollback, and Arch Linux `vercmp` prerelease handling.
- Full `blood-tools` v0.3.0 17-tool inventory in [CLI comparisons](references/cli.md), plus a Bubblewrap sandbox run of `bmd` 0.1.0 (SHA-256 verified against `anomalyco/homebrew-tap` `9721f28b`).

- [Offline package checks](references/toolchain.md#verify-locked-packages-offline) distinguish a missing Git mirror from a missing source file on Blood 0.0.23.

- [Bloodshot on Linux](references/bloodshot.md), including the source launcher, [historical Copper Relay contact and audio checks](references/bloodshot.md#replay-copper-relay), and compiler trials.
- [Installation and first repair](README.md), the [MIT license](LICENSE), [contributor guide](CONTRIBUTING.md), [credits](CONTRIBUTORS.md), and [private security reporting instructions](SECURITY.md).
- [Compiler upgrade and rollback replay](tests/upgrade.md) for Blood 0.0.22 and 0.0.23. The native tests catch extra pairs and lost vector writes on 0.0.22 that the ten language repairs missed.
- Added compiler upgrade and maintenance checks, a separate optional Bloodshot track and a [Blood Anything planner evaluation](PORTING.md).
- How Blood builders make demo videos: screen recorders, scripted terminal sessions, Arteria scenes, films rendered in Blood and Anomaly's 3D pipeline. Demo videos are optional, and the video steps no longer depend on a particular agent or model provider.
- [Design guide](references/design.md) for Blood's website and launch-video styles, with a frame-verified timeline, community variants and a video analysis procedure. [A sample renderer](examples/media/) makes a 12-second clip in the video style.
- Check the installable guide on pull requests and main. Quote the hello output without triggering the local command marker guard.

- [Language guide](references/language.md) and [ten replayable repairs](examples/language/) for Blood 0.0.22. The replay checks both possible view owners, four runtime month inputs and separate diagnostics for missing `needs` and `fails` declarations.
- [Blood 0.0.22 toolchain guide](references/toolchain.md) and [hello package](examples/hello/) with an offline build, a deliberate type error and a verified repair on Linux x86-64.
- [Skill development roadmap](ROADMAP.md) with source checks, executable exercises, independent multi-model review at 0.4 and a full acceptance review before 1.0.
- [Source baseline](references/sources.md) for the 0.1.0 guide, including differences between the pinned code, website and releases.
- [CLI comparisons](references/cli.md) and [replay cases](examples/cli/README.md) for five Linux tool pairs. The checks caught a missing file row with `bdu -ab` and different encoding diagnostics with `bgrep -E`.

### Fixed

- The [CLI replay](examples/cli/README.md) now checks for missing tools, reports versions and preserves non-UTF-8 output without stopping the remaining cases.
- Corrected the simulated write fault, race comparison and ownership guidance. Distinguished compiler releases from CLI packages and removed an unsupported benchmark attribution.

## 0.1.0

### Added

- Initial guide to Blood ownership, effects, verification, concurrency and CLI selection.
