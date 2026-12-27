# Changelog

## Unreleased

### Changed

- The active examples and guide target the [latest published Blood release](https://github.com/anomalyco/blood/releases/latest), verified on 0.0.24. Older releases remain available for comparison and rollback.
- Every six hours, CI checks for new stable Blood and Bloodshot releases and changed assets. Pull requests and pushes to `main` check the active guide, replay commands, and Linux archive digest offline.
- Maintainers can now prepare a private update draft from a scheduled failure. Local checks run the compiler upgrade and rollback, then test the Bloodshot CLI, source build and frame separately. No check publishes or installs a release.

### Added

- [Bloodshot 0.1.1 on Linux](references/bloodshot.md), with the declared Blood 0.0.23 pin and the changes needed to render on 0.0.24.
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
