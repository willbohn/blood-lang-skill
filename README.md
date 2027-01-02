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

Both replays use Bash, Clang, GNU tools, and Bubblewrap with user namespaces. Only the download needs the network. The compiler sees a scratch copy, not your checkout. Blood is pre-alpha. The examples were tested with **Blood 0.0.30**, not every host or development build.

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

The copy works offline from a local checkout and doesn't need a provider
account. It doesn't install Blood, change your shell, or send data. The guide
and its six references were checked in a clean Hermes home on Arch Linux
x86-64 with neither network access nor the checkout mounted. The compiler
exercises require the separate [tested toolchain setup](references/toolchain.md#replay-on-arch-linux).
Other hosts were not tested in this install check.

If `mkdir` reports that `blood-lang` already exists, the copy stops without
overwriting it. To update, move that directory to a new backup path outside
the skills directory. Repeat the copy and check that Hermes lists the skill
and can open `references/toolchain.md`. If the copy fails or is interrupted,
move the incomplete directory out of the skills directory, then restore the
backup to the original path. To remove the skill, move its directory out of
the skills directory. Keep any local edits you want to retain.

## Choose a problem

| Question | Start here |
| --- | --- |
| Which compiler did this package actually run? | [Toolchain and manifest](references/toolchain.md) · [Upgrade and rollback](tests/upgrade.md) |
| How do I upgrade an existing app? | [Preview the official rewrite, repair remaining issues and verify rollback](references/toolchain.md#upgrade-an-existing-project) |
| Why does `quarter(13)` fail before the program starts? | [Refinements and runtime input](references/language.md#check-input-before-calling-the-refined-function) |
| Can I replace GNU `du` if `bdu -ab` exits successfully? | [CLI comparisons & `blood-tools` v0.3.0 inventory](references/cli.md) · [Replay the missing file row](examples/cli/README.md) |
| How do I package a Linux `pkg/ui` app or coexist alongside Electron? | [Linux desktop & Electron migration guide](references/desktop.md) |
| How do I test a failed write or compare `race` with `race_ok`? | [Test recipes](SKILL.md#procedure) · [Upstream evidence and limits](references/sources.md) |
| How do I make a demo? | [Design notes](references/design.md) · [Bloodshot on Linux](references/bloodshot.md) · [Optional renderer](examples/media/README.md) |
| How do I check when picture and sound meet? | [Replay Copper Relay](references/bloodshot.md#replay-copper-relay) · [Linux evidence](examples/media/bloodshot/README.md) |

The [roadmap](ROADMAP.md) separates completed checks from proposed experiments. [Porting](PORTING.md) and media are optional.

## Updating the guide

Target the [latest published Blood compiler](https://github.com/anomalyco/blood/releases/latest) for the guide and new standalone projects. For [existing work](references/toolchain.md#choose-the-compiler), keep the project's compiler and locked dependencies. A new film in a tagged Bloodshot workspace counts as existing work. Keep older releases for active dependencies, reproduction and rollback. Do not retest every historical pair on each release.

From the repository root, compare the guide and Linux x86-64 digest with GitHub, then check both release feeds:

```bash
(
  set -o pipefail
  status=0
  curl -qfsS --retry 2 --max-time 20 https://api.github.com/repos/anomalyco/blood/releases/latest | ruby ci/release.rb || status=1
  ruby ci/watch.rb || status=1
  exit "$status"
)
```

Every six hours, GitHub Actions checks the latest compiler and lists all published [Blood](https://github.com/anomalyco/blood/releases) and [Bloodshot](https://github.com/anomalyco/bloodshot/releases) releases except drafts and prereleases. New or changed releases fail the run until reviewed. **Freshness unknown** means the lookup failed or the inventory was incomplete. Keep the previous evidence and retry. A match says nothing about compatibility.

For each release, aim to record **verified**, **blocked** (with the reason), or **superseded** (by which tag) within 24 hours. Include the date and evidence in the change. If several releases arrive between checks, account for each one.

Use one maintenance record for each distinct change, whether it comes from
the scheduled watch, passive research, or a milestone replay. Match the
upstream repository, tag or commit, and affected behavior against existing
records before opening another. Record whether the finding is released,
development-only, community-reported, or locally reproduced. Link the pinned
source and a regression check before changing the guide. A failed lookup is
unknown freshness, not a reason to change a pin or start a second watcher.

1. For a new compiler, read `UPGRADE.md`, the tagged guide, and `skills/blood`. Check new idioms against source. Verify the archive against the publisher's checksums. Update the [manifest](examples/hello/package.blood), replays, guide, and references together. Rerun both exercises and the [upgrade and rollback checks](tests/upgrade.md).
2. When either project releases, read Bloodshot's tagged `workspace.blood` and package manifests. Test the declared pin unchanged. In a separate scratch copy, try latest Blood if it differs. Isolate the stores and check `blood --version` inside each build directory before building. Record the actual compiler and store. Never downgrade the guide to make Bloodshot build.
3. Update the [compatibility table](references/bloodshot.md#compiler-compatibility) from the verified workspace and local results. Keep the previous table under a historical heading when changing the supported Bloodshot release. Record the platform, package revision, compiler role, source result, still, store and UTC date. The offline check parses this table directly. It checks consistency, not whether a build ran. Report the packaged CLI separately.
4. Review the release IDs, asset names, and digests before editing [ci/releases.json](ci/releases.json). Each tag maps to the pair printed by the watcher: release ID and SHA-256 of the sorted JSON rows `[name, asset ID, digest]`. Keep older entries. Investigate replacements before accepting them. Update `compiler` and `linux_x86_64_sha256` only after replay. The watcher never edits the file.

If the latest compiler is blocked, record its reviewed fingerprint and explain the blocker without advancing the active pin. The scheduled latest check stays red until the guide catches up. With no new releases, that failure alone does not start another trial or wake the worker, even after a merge. Keep the failed evidence. To retry before another release, run the [upgrade and rollback checks](tests/upgrade.md) with the new version in a disposable copy.

Pull requests to `main` and pushes to `main` run only the [offline checks](CONTRIBUTING.md#check-a-change). They compare the active guide and replay commands with the reviewed pins, not the network.

### Prepare a release update locally

On the [tested Linux setup](references/toolchain.md#replay-on-arch-linux), use a clean checkout, Ruby, `bsdtar` and GNU `timeout`. The Bloodshot probes also need the [tagged native dependencies](https://github.com/anomalyco/bloodshot/blob/v0.1.2/docs/setup.md#linux-headless) and ImageMagick. Nothing installs these for you. For the [isolated Arch setup](references/bloodshot.md), set `BLOOD_MEDIA_ROOT` to a private directory with `ff/usr/lib`, `wgpu/include` and `wgpu/lib`. Verify the Linux x86-64 release ZIP for wgpu-native v29.0.1.1 against SHA-256 `95a4d90c071005a98d03eab348beaa6b07e16eb00d1dcdb9f8348f75eb97ec5a` before extraction. Keep only the verified dependencies there. A new package snapshot requires a reviewed SHA-256 in `package_snapshots`. To reuse downloaded release archives, set `BLOOD_ARCHIVES` to a directory of files named by SHA-256. The runner still checks publisher checksums and hashes the copies.

```sh
state="${XDG_STATE_HOME:-$HOME/.local/state}/blood-lang-reviews"
ruby ci/maintenance.rb --manual "$state"
```

With no pending release, the command returns `wakeAgent: false`. Otherwise it checks the release checksums, runs the native probes offline in Bubblewrap, and prints a private review directory. Read `draft.md`, `batch.json`, `results.json` and, when available, `compatibility.json`, `UPGRADE.txt`, `api-diff.txt` and the frame previews there. The compatibility record groups results by compiler and marks new stills uninspected. A successful command means it prepared evidence, **not** that every trial passed.

For a compiler change, the runner previews `blood rewrite` on hello with its original pin. It proposes edits in `candidate/` only if the preview changes just that pin, the dependency update is unchanged, and the native replay and rollback pass. Missing migration files, notes or unfamiliar output require investigation. A clean hello preview does not prove a [project migration](references/toolchain.md#upgrade-an-existing-project). Finish the guide and inventory in the copy. Diff against `original/` before requesting review. Never publish raw diagnostics.

The same batch reuses its draft. To retry after fixing a dependency, use a new private output directory and compare results. A missing or replaced reviewed release stops automatic trials. Investigate the discrepancy before trusting another download.

```mermaid
flowchart LR
  A[Scheduled read-only check] -->|Failure on current main| B[Local release check]
  B -->|New stable releases| C[Isolated previews, native trials and private draft]
  C --> D[Guide edits and independent agent review]
  D -->|Passed and delivery enabled| E[Release update PR]
  E -->|CI passes on reviewed head| F[Merge and pull-only sync]
```

**Optional Hermes integration.** Use [the pre-run script](ci/maintenance-gate.sh) under the profile's `scripts/` directory with the clean `main` checkout as the working directory and [the worker instructions](ci/maintenance.md) as the prompt. Use one hourly consumer with a pre-run timeout of at least 1,200 seconds. Keep research separate. Place the optional media prefix under `$state/media`. On a green scheduled run, `--gate` does not query upstream. Otherwise it prepares evidence before waking the model on a new batch, with a 1,100-second limit around the Ruby command. `--prepare` rechecks the failure and returns the existing directory. A failed download leaves no completed draft, so the next run retries.

The local commands never publish. A maintainer can separately authorize a delivery worker to open a PR after independent agent review and merge only after CI passes on that exact revision. The worker preserves the private draft across interruptions. A final `outcome.md` stops repeat work. Pause the consumer to stop future intake.

The hourly consumer never starts trials from a scheduled result older than 12 hours. If an otherwise valid result is late, the next tick checks again without waking the worker. At 24 hours the gate reports a stale watch. Invalid workflow identity and protection checks still fail immediately.

After the existing pull-only sync runs, `ruby ci/maintenance.rb --compare "$BLOOD_INSTALLED_DIR"` compares the skill and references without overwriting local edits. Set `BLOOD_INSTALLED_DIR` to the installed skill directory to include that check in the pre-run script. A mismatch goes to stderr and does not block release intake. Run the comparison directly after delivery and inspect differences before claiming a match. A matching copy proves file identity only.

## Acknowledgments

Thanks to forgoneops for [BloodCraft Anything](https://github.com/forgoneops/blood-craft-anything).
Its [evidence model](https://github.com/forgoneops/blood-craft-anything/blob/v4.3.0/evidence.blood#L3-L12)
inspired us to distinguish what we observed in a test, what we calculated
from the results, and what we inferred.

Thanks to vincentkoc for [Blood Anything](https://github.com/vincentkoc/blood-anything).
It inspired our [porting checks](PORTING.md): run the original and the Blood
version on the same inputs, then compare the results before switching.
Neither tool is required to use this guide.

## Community

[Contributing](CONTRIBUTING.md) · [Contributors](CONTRIBUTORS.md) · [Private security reports](SECURITY.md) · [Changelog](CHANGELOG.md)

This is an independent project, not an official Anomaly publication. The original guide and examples use the [MIT license](LICENSE). Third-party tools, fonts, and media keep their own terms.
