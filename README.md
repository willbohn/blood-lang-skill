# ![Blood Lang Skill: an unofficial field guide. Two possible owners lend a view until its last read.](.github/field-guide.svg)

**Learn [Blood](https://github.com/anomalyco/blood) by breaking working programs.** Change one line, predict the compiler's refusal, then prove the repair with a fresh test. Read the [field guide](SKILL.md) directly or use it as the `blood-lang` skill in Hermes Agent.

[Try the first repair](#try-the-first-repair) · [Install the skill](#install-the-skill) · [Ten diagnostics](references/language.md#replay-results) · [CI results](https://github.com/willbohn/blood-lang-skill/actions/workflows/guide.yml) · [MIT](LICENSE)

## Try the first repair

Which line has to move? `longer` can return a view into either string.

```diff
 let chosen = longer(left, right)
-let a = take(move left)
 let size = chosen.len()
+let a = take(move left)
 let b = take(move right)
```

Before the change, Blood reports `live_view` at `main.blood:49:23`. Moving `left` could invalidate `chosen` before the read. Move the transfer **after** `chosen.len()` and both transfers are valid. No clone needed. [See the complete function and tests](examples/language/main.blood#L43-L75).

To run it on the [tested Arch Linux x86-64 setup](references/toolchain.md#replay-on-arch-linux), start at the repository root:

1. Run the [hello replay](examples/hello/README.md). It verifies the compiler download, prints “Hello, Blood!”, breaks the return type, and rebuilds the repaired package. Keep the printed scratch path.
2. Run the [language replay](examples/language/README.md) with that path. It checks ten refusals by name and location. After each repair, look for `executed=3 passed=3`. A cached pass can say `executed=0`.

Both replays use Bash, Clang, GNU tools, and Bubblewrap with user namespaces. Only the download needs the network. The compiler sees a scratch copy, not your checkout. Blood is pre-alpha. The examples were tested with **Blood 0.0.23**, not every host or development build.

## Install the skill

You don't need an agent or compiler to read the guide. For [Hermes Agent](https://hermes-agent.nousresearch.com/docs/user-guide/features/skills), review the Markdown first. From a clone of this repository, run this in a POSIX shell. It stops rather than overwrite an existing installation.

```sh
(
  set -eu
  parent="${HERMES_HOME:-$HOME/.hermes}/skills/software-development"
  mkdir -p "$parent"
  mkdir "$parent/blood-lang"
  cp -R SKILL.md references LICENSE "$parent/blood-lang/"
)
```

Check `hermes skills list` for `blood-lang`. In a new chat, try:

> Use blood-lang to explain why `live_view` and `use_after_move` need different repairs. Show the last read and the transfer in each case.

This copies the guide, its references, and the license. It doesn't install Blood, change your shell, or send data. Keep the checkout for the exercises. To update, back up your installed directory and move it aside before repeating the copy. Restore the backup to roll back.

## Choose a problem

| Question | Start here |
| --- | --- |
| Which compiler did this package actually run? | [Toolchain and manifest](references/toolchain.md) · [Upgrade and rollback](tests/upgrade.md) |
| Why does `quarter(13)` fail before the program starts? | [Refinements and runtime input](references/language.md#check-input-before-calling-the-refined-function) |
| Can I replace GNU `du` if `bdu -ab` exits successfully? | [Five CLI comparisons](references/cli.md) · [Replay the missing file row](examples/cli/README.md) |
| How do I test a failed write or compare `race` with `race_ok`? | [Test recipes](SKILL.md#procedure) · [Upstream evidence and limits](references/sources.md) |
| How do I make a demo? | [Design notes](references/design.md) · [Optional renderer](examples/media/README.md) |

The [roadmap](ROADMAP.md) separates completed checks from proposed experiments. [Porting](PORTING.md) and media are optional.

## Updating the guide

Use the [latest published compiler](https://github.com/anomalyco/blood/releases/latest). From the repository root, check the pin and Linux archive digest with Ruby and curl:

```bash
curl -qfsS --retry 2 --max-time 20 https://api.github.com/repos/anomalyco/blood/releases/latest | ruby ci/release.rb
```

GitHub Actions runs this check every six hours, on pull requests to `main`, and on pushes to `main`. It detects drift but doesn't run the compiler. If the lookup fails, freshness is unknown.

For a new release, read `UPGRADE.md`, the tagged guide, and `skills/blood`. Check new idioms against source. Update the [manifest](examples/hello/package.blood), replays, guide, and references together. Verify the release checksums and rerun both exercises and the [upgrade and rollback checks](tests/upgrade.md). Keep older results only as dated comparisons.

## Community

[Contributing](CONTRIBUTING.md) · [Contributors](CONTRIBUTORS.md) · [Private security reports](SECURITY.md) · [Changelog](CHANGELOG.md)

This is an independent project, not an official Anomaly publication. The original guide and examples use the [MIT license](LICENSE). Third-party tools, fonts, and media keep their own terms.
