# Build and repair a Blood package

The examples use [Blood 0.0.28](https://github.com/anomalyco/blood/releases/tag/v0.0.28), tagged at `c3b7430d145ebedb7248e0b92a86780d14c8c211`. This is the guide's tested baseline, not a requirement to migrate older projects.

The [migration notes](https://github.com/anomalyco/blood/releases/download/v0.0.28/UPGRADE.md) cover breaking changes. Cache format 47 arrived in 0.0.27 and stayed at 47 in 0.0.28. The [driver](https://github.com/anomalyco/blood/blob/c3b7430d145ebedb7248e0b92a86780d14c8c211/compiler/drive_core/toolchain/dispatch.blood#L42-L45) sets the floor independently. The minimum checkout pin is `0.0.26`. Isolate `BLOOD_CACHE_DIR` as well as `HOME`. See the [upgrade and rollback results](https://github.com/willbohn/blood-lang-skill/blob/main/tests/upgrade.md) for native regressions that a clean build alone missed.

## Choose the compiler

**New standalone project.** Check the
[latest published release](https://github.com/anomalyco/blood/releases/latest),
not the development branch. Verify the archive against the publisher's
checksums, read its matching guide and migration notes, and run the affected
examples before pinning it. If verification fails, report the blocker.
Offline, state the last verified version without claiming it is current.

**Existing project.** Start in the package you will build. Check parent
directories for the `workspace.blood` that lists it as a member. Use that
workspace's `toolchain:` or, for a standalone package, the one in
`package.blood`. A new file, feature or member does not make a new standalone
project. Use the matching compiler, `std-store`, locked dependencies and
version-specific docs. A new film inside a tagged Bloodshot checkout uses
its workspace pin and the package revision in `scripts/BLOOD_SHA`, not the
newest standalone compiler.

**Missing or conflicting pin.** Inspect the manifest at the exact source tag
or last known good commit. Cross-check the same revision's CI configuration,
build logs and release records. A package version, lockfile date, installed
default or driver refusal does not establish the intended compiler. If the
evidence is inconclusive, ask for the source revision or known working
toolchain. If the compiler is unavailable, report the missing version. Do not
silently substitute another or edit the manifest.

**Confirm the choice.** In an isolated copy with a fresh `HOME` and
`BLOOD_CACHE_DIR`, unset `BLOOD_TOOLCHAIN` and `BLOOD_DB`. Set
`BLOOD_OFFLINE=1` and run the matching driver's `--version` and `check`
from the package. For a workspace also run `blood load .` at its root.
Record the actual compiler and store. A newer driver's minimum pin applies
to that driver, not to the project's original compiler.

## Upgrade an existing project

**Only upgrade on explicit request.** Preserve the original source, local
edits, manifests, `package.lock`, data backup, compiler, matching `std-store`
and dependency snapshot. Leave the original stores untouched. Reproduce the
old behavior in isolation and record fresh test counts, native outputs and
expected failures. If the baseline fails, stop. Start the migration in a
clean, disposable Git copy of that baseline with its original pin. Never
rewrite the user's checkout or operate on live data.

**On Arch**, use verified release archives in separate, unprivileged,
network-isolated sandboxes. Mount the compiler, matching `std-store` and
`share/migrations` read-only. Give each phase an empty home and cache. Do not
run an installer, change the system compiler, alter library links or update
host packages. If isolation or a verified dependency is missing, stop.

**Example: 0.0.26 to 0.0.28.** Read the target's `share/migrations/UPGRADE.md`,
[API diff](https://github.com/anomalyco/blood/releases/download/v0.0.28/api-diff.txt)
and [tagged upgrade guide](https://github.com/anomalyco/blood/blob/v0.0.28/docs/guide/upgrading.md).
Check every intervening release. The [0.0.27 notes](https://github.com/anomalyco/blood/releases/download/v0.0.27/UPGRADE.md) describe a manifest prerequisite: add the verified `source:` to each existing root `Grant` in the copy before the target's package update. Match the dependency origin without expanding its capabilities. The 0.0.26 driver does not accept this new field; run the update and rewrite with the verified target and `BLOOD_TOOLCHAIN=local`. Keep the old pin until the rewrite.

For projects that used `crypto.openssl` or `tls.openssl`, the 0.0.28 notes document a manual provider and native archive migration. Do not expect the rewrite to replace those dependencies. Check the target archive and lock before proceeding offline. Upstream warns that its crypto and TLS packages are unaudited; do not use them in production.

With the verified target mounted at `/compiler/blood`:

```sh
BLOOD_TOOLCHAIN=local /compiler/blood pkg update --offline
BLOOD_TOOLCHAIN=local /compiler/blood rewrite --to 0.0.28 --from 0.0.26
```

Inspect `package.lock`, dependency origins, capabilities and grants. Verify
cached dependencies with `pkg fetch --offline` under the same target override
when needed. If the lock changed, review and checkpoint it in the disposable
Git copy first. Inspect the preview and notes. Stop for unexpected changes.
Only then, on a clean tree:

```sh
BLOOD_TOOLCHAIN=local /compiler/blood rewrite --to 0.0.28 --from 0.0.26 --apply
git diff
```

Check the resulting pin. A bridge release requires a separate verified step. A
deferred edit or unchanged pin needs investigation, not a forced pin bump.
Re-run the preview to distinguish pending edits from notes. Never use
`--allow-dirty` to bypass a real checkout's changes.

**Limit agent work to unresolved behavior.** With no override, run the target's
`check` and, for workspaces, `load .`. If anything remains, use the release
guide and matching diagnostics. A permitted low-cost model can propose a narrow
repair. Give it only approved files, remaining notes, failing checks and the
behavior to preserve. Require a diff and regression test. Never expand grants,
weaken assertions, discard data or request another model automatically. If
nothing remains, skip the model.

**Verify from clean source.** Clear overrides and use a fresh target store.
Run `blood check`, `blood lint` and `BLOOD_NO_VERDICT_CACHE=1 blood test`.
Confirm the expected tests executed. Rebuild and run every affected native
executable, including secondary readers. Compare success and error paths.
Reopen copies of old data and check their contents. If conversion is needed,
test a failed write and a second migration. Inspect silent changes such as
pattern bindings even if compilation succeeds.

**Prove rollback.** Restore the original source, manifests, lockfile and
untouched data backup in a fresh sandbox with the saved old toolchain and
dependencies. Rebuild, rerun the tests and native clients, and compare the
old reader's output with the baseline. Changing the pin back alone is not a
rollback. Report any unverified step before proposing the upgrade.

**Observed on Arch.** In the 0.0.26 → 0.0.28 hello control, the offline dependency update was unchanged. The preview and apply changed only the pin; there were no notes. A second preview found no work, and check, lint, one fresh test and the native greeting passed without the override. This does not verify a migration with external packages or data.

In the historical 0.0.25 → 0.0.26 byte encoder, the rewrite renamed
`std.sys.FileAdvice` and `std.MmapAdvice` to
`std.sys.AccessAdvice`. The next preview said `0 files would change, 1 note.`
Both check and build still rejected `std.bytes.Writer`. The fixture needed
`Vec.new<u8>()`, `push`, indexed replacement and a direct vector return. All
five native byte cases matched before, after repair and after rollback. This
was a scripted repair, not a model trial.

`--frozen` means locked and offline, not a read-only workspace store. Run `blood check` to establish a snapshot before using `--read-only-store`. **Documented in 0.0.28:** a read-only compiler store does not prevent `build` or `test` from fetching pinned `Ffi.archives` into the package cache. Use network isolation and `BLOOD_OFFLINE=1` for offline verification. If a required archive is missing, stop. Our hello replay has no native archive dependencies. For lint JSON, read `schema_version: 1` and `findings`, not `diagnostics`.

## Choose an installation

**Documented, not run.** The [host table and POSIX installer](https://github.com/anomalyco/blood/blob/41b020de0f8213cccfbd1d538d937ca0eb4b9c1a/README.md#L29-L66) cover macOS 15+ on Apple Silicon with Xcode Command Line Tools and Linux with glibc 2.27+ and Clang 16+. Linux x86-64 needs Intel Haswell or AMD Zen or newer. Linux arm64 needs Graviton2 or Raspberry Pi 5 or newer. The [Linux archive](https://github.com/anomalyco/blood/blob/41b020de0f8213cccfbd1d538d937ca0eb4b9c1a/docs/releasing.md#L103-L121) does not run on musl. The release has tarballs for those three hosts and an experimental [Windows 10/11 x86-64 ZIP](https://github.com/anomalyco/blood/blob/41b020de0f8213cccfbd1d538d937ca0eb4b9c1a/docs/windows-bootstrap.md#what-you-need).

For a non-Arch POSIX user installation, review `tools/install/install.sh` at the chosen revision before running it. The default command lives in `~/.blood/bin`. With an existing driver, `blood update` installs the latest release. `blood toolchain install 0.0.28` adds that exact version. On Windows, [install each version separately](https://github.com/anomalyco/blood/blob/v0.0.28/docs/releasing.md). The Arch replay below needs neither installer nor a PATH change.

## Read the manifest

**Documented.** Each [package](https://github.com/anomalyco/blood/blob/v0.0.28/docs/guide/packages.md) needs `package.blood`. `blood new hello` scaffolds a new package. For the replay, use the existing files instead. The manifest names `hello`, selects `hello.main` for `blood run` and pins `toolchain: "0.0.28"`. The package's own `version` is optional and does not select the compiler.

For multiple packages, list `members` in `workspace.blood` and put the [toolchain pin](https://github.com/anomalyco/blood/blob/v0.0.28/docs/guide/packages.md) there instead. `BLOOD_OFFLINE=1` prevents automatic downloads. Unset `BLOOD_TOOLCHAIN` before checking dispatch. In a historical trial with a 0.0.24 manifest and the 0.0.26 Linux driver, `blood --version` printed 0.0.26 but `blood check` refused the old pin (exit 2). Check both.

Use `deps` for normal dependencies and `test_deps` for test-only packages. `.Blood` follows the compiler release tag. `.Path` points to a workspace member and `.Git` selects a repository revision. Review direct `Dep.caps` and transitive `Grant` entries before running `blood pkg lock` to pin contents in `package.lock`. For upgrades, use the target driver as above. No external package was fetched in the encoder exercise.

### Verify locked packages offline

Before disconnecting, prepare a disposable cache with the pinned compiler and
`blood pkg fetch` on a trusted copy. Keep `package.lock` unchanged. In a fresh
copy with the same cache and no network, run `blood pkg fetch --offline`.
Stop if the fetch fails or the lock changes. Do not edit the lock to make it pass.

**Blood 0.0.23 only.** If the driver reports a missing Git mirror, check the
[mirror directory and its HEAD](https://github.com/anomalyco/blood/blob/f3fc22cb0beab5bef698feaf274a7d472deb61af/compiler/drive/pkg_git/mirror.blood#L182-L225)
and the [origin URL](https://github.com/anomalyco/blood/blob/f3fc22cb0beab5bef698feaf274a7d472deb61af/compiler/drive/pkg_git/mirror.blood#L356-L363).
A source archive is not a bare Git mirror. Restore the verified mirror with the
locked commit, not just a checkout of the same files. Keep the original cache
for rollback. For an [upgrade](#upgrade-an-existing-project), prepare the
target release's objects separately and review changes to tags and commits
even when the package contents match.

## Replay on Arch Linux

**Replayed 2026-12-30 UTC.** Arch Linux x86-64 with Clang 23.1.7. The mounts assume Arch's `/usr/lib` layout and permission to create user namespaces.

From the `blood-lang-skill` checkout, run the [Bash replay in examples/hello](https://github.com/willbohn/blood-lang-skill/tree/main/examples/hello). It verifies `blood-0.0.28-linux-x86_64.tar.gz` before extraction. The SHA-256 below matched the GitHub asset digest and the release's `SHA256SUMS.txt`. Keep the matching `std-store` beside `blood` and mount both read-only.

```text
6722f48ec0407017595c0539682077132385607710f1657e3766884a6483365b
```

**Formatting.** A historical `blood fmt` probe exited 2 with empty stdout. Stderr began `unknown command 'fmt'` then `formatting is not implemented yet`, followed by usage. Follow the [style guide](https://github.com/anomalyco/blood/blob/v0.0.28/docs/guide/style.md) manually. `blood lint` reports findings, not formatted output. `blood rewrite --pass` applies specific migrations, not general formatting.

## Results

**Executed.** These commands use `blood` as shorthand for `/compiler/blood` in `/work/hello`. Every row matched the expected stdout, with a trailing newline, empty stderr and exit 0. The lock contained `deps: []`.

| Command | Expected and observed stdout |
|---|---|
| `blood --version` | `blood 0.0.28 (#de7e0ab5, store vintage #b6a0044a)` |
| `blood pkg lock --offline` | `pkg: 0 verified dependencies` |
| `blood check` | `ok: check` |
| `blood lint` | `ok: 0 lint findings` |
| `blood test` | `ok listed=0 picked=1 executed=1 passed=1 failed=0 skipped=0 refused=0` |
| `blood build -o ./hello-bin` | `ok: built hello.main -> ./hello-bin` |
| `./hello-bin` and `blood run` | Both print “Hello, Blood!” |

**Deliberate failure.** Replace the string literal in `greeting()` on line 5 with `false`. Expect a `bool` where the function promises `str`. `blood build -o ./broken` exited 1 as expected, with empty stdout, no `broken` executable and this stderr:

```text
[check] rejected type_mismatch: expected `str`, found `bool` (hello.greeting) at main.blood:5:5 (expr 0)
 --> main.blood:5:5
  |
5 |     false
error: 1 definition(s) refused
```

**Repair.** Restore `"Hello, Blood!\n"`. The replay sets `BLOOD_NO_VERDICT_CACHE=1` as described by `blood test --help`. Check, lint and test matched the table before and after repair. `blood build -o ./repaired` printed `ok: built hello.main -> ./repaired`. Both `./repaired` and `blood run` printed the original greeting with one newline. On 0.0.23, two subsequent plain `blood test` runs exited 0 but reported `executed=0 passed=1 failed=0 skipped=0 refused=0 cached=1`.
