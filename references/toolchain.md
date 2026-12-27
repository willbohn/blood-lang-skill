# Build and repair a Blood package

Check the [latest published release](https://github.com/anomalyco/blood/releases/latest) before starting. The examples use [Blood 0.0.24](https://github.com/anomalyco/blood/releases/tag/v0.0.24), tagged at `41b020de0f8213cccfbd1d538d937ca0eb4b9c1a`. If the latest tag differs, read its migration notes and verify the new archive and examples before relying on these results.

The [migration notes](https://github.com/anomalyco/blood/releases/download/v0.0.24/UPGRADE.md) cover cache format 37 and stricter borrowing. The [driver](https://github.com/anomalyco/blood/blob/41b020de0f8213cccfbd1d538d937ca0eb4b9c1a/compiler/drive_core/toolchain/dispatch.blood#L38-L42) sets the floor independently. The minimum checkout pin is `0.0.24`. Isolate `BLOOD_CACHE_DIR` as well as `HOME`. The workspace store now lives under the user cache. Uncaught `main` failures print the type name without the payload. See the [upgrade and rollback results](https://github.com/willbohn/blood-lang-skill/blob/main/tests/upgrade.md) for the older compiler's extra loop iterations and lost vector writes.

## Migrate from 0.0.23

Read the [API diff](https://github.com/anomalyco/blood/releases/download/v0.0.24/api-diff.txt) and [upgrade guide](https://github.com/anomalyco/blood/blob/41b020de0f8213cccfbd1d538d937ca0eb4b9c1a/docs/guide/upgrading.md). In a trusted disposable copy, invoke the verified new driver directly. For `.Blood` dependencies update the lock first with `BLOOD_TOOLCHAIN=local blood pkg update`. Review the lock change. Preview `BLOOD_TOOLCHAIN=local blood rewrite --to 0.0.24 --from 0.0.23` with the archive's `share/migrations` in place. For hello the preview changed only the pin. Review notes and deferred edits before adding `--apply` on a clean tree. Drop the override for the build.

`--frozen` means locked and offline, not a read-only workspace store. Run `blood check` to establish a snapshot before using `--read-only-store`. For lint JSON, read `schema_version: 1` and `findings`, not `diagnostics`. Our hello run returned an empty findings array.

## Choose an installation

**Documented, not run.** The [host table and POSIX installer](https://github.com/anomalyco/blood/blob/41b020de0f8213cccfbd1d538d937ca0eb4b9c1a/README.md#L29-L66) cover macOS 15+ on Apple Silicon with Xcode Command Line Tools and Linux with glibc 2.27+ and Clang 16+. Linux x86-64 needs Intel Haswell or AMD Zen or newer. Linux arm64 needs Graviton2 or Raspberry Pi 5 or newer. The [Linux archive](https://github.com/anomalyco/blood/blob/41b020de0f8213cccfbd1d538d937ca0eb4b9c1a/docs/releasing.md#L103-L121) does not run on musl. The release has tarballs for those three hosts and an experimental [Windows 10/11 x86-64 ZIP](https://github.com/anomalyco/blood/blob/41b020de0f8213cccfbd1d538d937ca0eb4b9c1a/docs/windows-bootstrap.md#what-you-need).

For a user installation on macOS or Linux, review `tools/install/install.sh` at the chosen revision before running it. The default command lives in `~/.blood/bin`. With an existing driver, `blood update` installs the latest release. `blood toolchain install 0.0.24` adds that exact version. On Windows, [install each version separately](https://github.com/anomalyco/blood/blob/41b020de0f8213cccfbd1d538d937ca0eb4b9c1a/docs/releasing.md#L132-L142). The replay below needs neither installer nor a PATH change.

## Read the manifest

**Documented.** Each [package](https://github.com/anomalyco/blood/blob/41b020de0f8213cccfbd1d538d937ca0eb4b9c1a/docs/guide/packages.md#L3-L43) needs `package.blood`. `blood new hello` scaffolds a new package. For the replay, use the existing files instead. The manifest names `hello`, selects `hello.main` for `blood run` and pins `toolchain: "0.0.24"`. The package's own `version` is optional and does not select the compiler.

For multiple packages, list `members` in `workspace.blood` and put the [toolchain pin](https://github.com/anomalyco/blood/blob/41b020de0f8213cccfbd1d538d937ca0eb4b9c1a/docs/guide/packages.md#L65-L78) there instead. The driver checks parent folders. It asks before downloading missing versions and normally refuses unattended downloads. `BLOOD_OFFLINE=1` prevents that download. `BLOOD_TOOLCHAIN` can override the pin, so unset it before checking dispatch. With a 0.0.23 manifest and the 0.0.24 Linux driver, `blood --version` printed 0.0.24 but `blood check` refused the old pin (exit 2). Check both. For a historical replay use the matching driver and sealed store in a separate directory.

Use `deps` for normal dependencies and `test_deps` for test-only packages. For example, [blood pkg add csv](https://github.com/anomalyco/blood/blob/41b020de0f8213cccfbd1d538d937ca0eb4b9c1a/docs/guide/packages.md#L45-L61) uses `.Blood` at the compiler's release tag. `.Path` points to a workspace member and `.Git` selects a repository revision. Set `caps` in each local package you want to restrict. Review direct `Dep.caps` and transitive `Grant` entries before running `blood pkg lock` to pin contents in `package.lock`. Run `blood pkg update` after changing the compiler for `.Blood` dependencies. For this upgrade, run `blood pkg fetch` once for Git dependencies. No external package was fetched in this exercise.

## Replay on Arch Linux

**Executed 2026-12-26 UTC.** Arch Linux x86-64, kernel `7.3.10-arch1-1`, AMD Ryzen AI 9 HX 370, glibc 2.44, Clang 23.1.7, Bash 5.3.20, Bubblewrap 0.13.1, curl 8.24.0, GNU tar 1.35 and coreutils 9.12. The mounts assume Arch's `/usr/lib` layout and permission to create user namespaces.

From the `blood-lang-skill` checkout, run the [Bash replay in examples/hello](https://github.com/willbohn/blood-lang-skill/tree/main/examples/hello). It verifies `blood-0.0.24-linux-x86_64.tar.gz` before extraction. The SHA-256 below matched the GitHub asset digest and the release's `SHA256SUMS.txt`. Keep the matching `std-store` beside `blood` and mount both read-only.

```text
e17a873659d8efbc8b772a50fdfda5d4caa34918f03d69b7bbc519028aceda94
```

**Formatting.** In the package, `blood fmt` exited 2 with empty stdout. Stderr began `unknown command 'fmt'` then `formatting is not implemented yet`, followed by usage. Follow the [style guide](https://github.com/anomalyco/blood/blob/41b020de0f8213cccfbd1d538d937ca0eb4b9c1a/docs/guide/style.md) manually. `blood lint` reports findings, not formatted output. `blood rewrite --pass` applies specific migrations, not general formatting.

## Results

**Executed.** These commands use `blood` as shorthand for `/compiler/blood` in `/work/hello`. Every row matched the expected stdout, with a trailing newline, empty stderr and exit 0. The lock contained `deps: []`.

| Command | Expected and observed stdout |
|---|---|
| `blood --version` | `blood 0.0.24 (store vintage #e480e909)` |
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
