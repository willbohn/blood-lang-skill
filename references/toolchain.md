# Build and repair a Blood package

**New work on Linux x86-64:** pin `toolchain: "0.0.23"`. The [upgrade replay](https://github.com/willbohn/blood-lang-skill/blob/main/tests/upgrade.md) reproduced extra loop iterations and lost vector writes on 0.0.22. Both cases behaved correctly on 0.0.23. Its [migration notes](https://github.com/anomalyco/blood/releases/download/v0.0.23/UPGRADE.md) raise the minimum checkout pin to 0.0.23. Change the pin in a copy. Isolate `BLOOD_CACHE_DIR` as well as `HOME`. The workspace store now lives under the user cache. Uncaught `main` failures print the type name without the payload.

Use [Blood v0.0.22](https://github.com/anomalyco/blood/releases/tag/v0.0.22) for this exercise. Its release notes identify build commit `0d07ddcf89721ce27cff19f8a346029fc0f28937`. This is a pre-alpha compiler, not the development revision in the [source baseline](sources.md).

## Choose an installation

**Documented, not run.** The [host table and POSIX installer](https://github.com/anomalyco/blood/blob/0d07ddcf89721ce27cff19f8a346029fc0f28937/README.md#L29-L58) cover macOS 15+ on Apple Silicon with Xcode Command Line Tools and Linux with glibc 2.27+ and Clang 16+. Linux x86-64 needs Intel Haswell or AMD Zen or newer. Linux arm64 needs Graviton2 or Raspberry Pi 5 or newer. The [Linux archive](https://github.com/anomalyco/blood/blob/0d07ddcf89721ce27cff19f8a346029fc0f28937/docs/releasing.md#L103-L121) does not run on musl. The release has tarballs for those three hosts and an experimental [Windows 10/11 x86-64 ZIP](https://github.com/anomalyco/blood/blob/0d07ddcf89721ce27cff19f8a346029fc0f28937/docs/windows-bootstrap.md#what-you-need).

For a user installation on macOS or Linux, review `tools/install/install.sh` at the chosen revision before running it. The default command lives in `~/.blood/bin`. With an existing driver, `blood toolchain install 0.0.22` adds that version. On Windows, [install each version separately](https://github.com/anomalyco/blood/blob/0d07ddcf89721ce27cff19f8a346029fc0f28937/docs/releasing.md#L132-L142). The replay below needs neither installer nor a PATH change.

## Read the manifest

**Documented.** Each [package](https://github.com/anomalyco/blood/blob/0d07ddcf89721ce27cff19f8a346029fc0f28937/docs/guide/packages.md#L3-L42) needs `package.blood`. `blood new hello` scaffolds a new package. For the replay, use the existing files instead. The manifest names `hello`, selects `hello.main` for `blood run` and pins `toolchain: "0.0.22"`. The package's own `version` is optional and does not select the compiler.

For multiple packages, list `members` in `workspace.blood` and put the [toolchain pin](https://github.com/anomalyco/blood/blob/0d07ddcf89721ce27cff19f8a346029fc0f28937/docs/guide/packages.md#L64-L77) there instead. The driver checks parent folders and can download missing versions. `BLOOD_OFFLINE=1` prevents that download. `BLOOD_TOOLCHAIN` can override the pin, so check `blood --version` inside the package.

Use `deps` for normal dependencies and `test_deps` for test-only packages. For example, [blood pkg add csv](https://github.com/anomalyco/blood/blob/0d07ddcf89721ce27cff19f8a346029fc0f28937/docs/guide/packages.md#L44-L60) uses `.Blood` at the compiler's release tag. `.Path` points to a workspace member and `.Git` selects a repository revision. External dependencies get no capabilities by default. Review direct `Dep.caps` and transitive `Grant` entries before running `blood pkg lock` to pin contents in `package.lock`. Run `blood pkg update` after changing the compiler for `.Blood` dependencies. No external package was fetched in this exercise.

## Replay on Arch Linux

**Executed 2026-12-24 UTC.** Arch Linux x86-64, kernel `7.3.9-arch1-1`, AMD Ryzen AI 9 HX 370, glibc 2.44, Clang 23.1.7, Bash 5.3.20, Bubblewrap 0.13.1, curl 8.24.0, GNU tar 1.35 and coreutils 9.12. The mounts assume Arch's `/usr/lib` layout and permission to create user namespaces.

From the private `blood-lang-skill` checkout, run the [Bash replay in examples/hello](https://github.com/willbohn/blood-lang-skill/tree/main/examples/hello). It verifies `blood-0.0.22-linux-x86_64.tar.gz` before extraction. The SHA-256 below matched the GitHub asset digest and the release's `SHA256SUMS.txt`. Keep the matching `std-store` beside `blood` and mount both read-only.

```text
f2189452575967f00d754e8a9c67dc6a915f9d8e8110b65514dcf52547e20b7b
```

**Formatting.** In the package, `blood fmt` exited 2 with empty stdout. Stderr began `unknown command 'fmt'` then `formatting is not implemented yet`, followed by usage. Follow the [style guide](https://github.com/anomalyco/blood/blob/0d07ddcf89721ce27cff19f8a346029fc0f28937/docs/guide/style.md) manually. `blood lint` reports findings, not formatted output.

## Results

**Executed.** These commands use `blood` as shorthand for `/compiler/blood` in `/work/hello`. Every row matched the expected stdout, with a trailing newline, empty stderr and exit 0. The lock contained `deps: []`.

| Command | Expected and observed stdout |
|---|---|
| `blood --version` | `blood 0.0.22 (#22a8a91f, store vintage #97d9c993)` |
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

**Repair.** Restore `"Hello, Blood!\n"`. On the first retry, plain `blood test` exited 0 but reported `executed=0 passed=1 failed=0 skipped=0 refused=0 cached=1`. The replay sets `BLOOD_NO_VERDICT_CACHE=1` as described by `blood test --help`. Check, lint and test then matched the table before and after repair. `blood build -o ./repaired` printed `ok: built hello.main -> ./repaired`. Both `./repaired` and `blood run` printed the original greeting with one newline. All repair commands exited 0 with empty stderr.
