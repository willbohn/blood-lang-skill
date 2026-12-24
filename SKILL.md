---
name: blood-lang
description: Explain Blood programs and choose compatible CLI tools.
version: 0.1.0
author: Hermes
metadata:
  hermes:
    tags: [Blood, Systems, Ownership, Verification, CLI]
---
# Blood Language and CLI Tools

Use Blood's ownership and effect contracts to explain code, design tests, or evaluate a CLI replacement. This guide covers the project README and interactive examples, not a full language specification. Reading requires no toolchain; running examples requires independently confirmed compiler access.

## When to Use

- “Why can't I move this string after returning a Blood view?”
- “Test a failed atomic write without touching disk.”
- “Should I use `race` or `race_ok`?”
- “Can we replace a JSON filter with `bjq`?”

## Prerequisites

No credentials or environment variables are needed for the public examples. For an authorized CLI installation with Homebrew on macOS or Linux, invoke `brew install anomalyco/tap/blood-tools` through `terminal`. For Windows, check the individual tool page. The bundle is not a compiler installation.

## How to Run

Use `web_extract` with `urls=["https://github.com/anomalyco/blood", "https://blood-lang.org/"]` and `char_limit=30000` to check release status and examples. For a local problem, locate the relevant declaration with `search_files` and inspect its callers and tests with `read_file`.

## Quick Reference

- Project: https://github.com/anomalyco/blood
- Language: https://blood-lang.org/
- Text search: https://blood-lang.org/bgrep
- File discovery: https://blood-lang.org/bfd
- Disk usage: https://blood-lang.org/bdu
- JSON filtering: https://blood-lang.org/bjq
- Record processing: https://blood-lang.org/bawk
- Measurements: https://github.com/anomalyco/blood-benchmarks
- Issue forms: https://github.com/anomalyco/blood/issues/new/choose

## Procedure

1. **Identify the contract.** Blood uses value semantics and lexical ownership without garbage collection. For `fn longer(x: str, y: str) -> view str`, the result borrows rather than copies. Trace both possible owners. Finish using the view before moving or mutating a borrowed owner; no explicit lifetime annotation is required. For refined values, `where` rejects invalid literals; use `.check` for runtime input. The Month example accepts 1–12 and rejects `quarter(13)`.
2. **Separate dependencies from failures.** In `save_note`, `needs { std.sys.Fs, std.sys.Clock }` specifies services; `fails { std.sys.IoError }` identifies errors. `std.sys.Fs.write_atomic(path, body)?` propagates failure. Use `provide` to change implementations without changing the function. Pair `std.sys.MemFs` with `std.sys.Clock.Fixed` to check a zero timestamp without disk access.
3. **Choose a test that can expose the defect.**
   - Atomicity: provide `std.sim.SimDisk`, `std.sys.SimFs` and `std.sys.Clock.Fixed`. Write an original note, simulate no free space, then use `try` on the replacement. Assert both `.Err` and unchanged original contents. Checking only the error misses data loss.
   - Action sequences: generate operations using `mut random: std.Tape`. Snapshot the vault before each action. If already locked, its balance must not decrease. Keep the seed and minimized failing sequence for regression testing.
   - Reachable states: define initial state, actions and invariant. For the airlock, start with both doors shut and forbid simultaneous opening. Use `verify.spec<Airlock, State, Action>(lock)` and `model.try_explore(.{ name: "airlock" })`. Inspect the shortest failing trace or `verify.Proof.Proved`; the verdict applies to the model, not arbitrary implementations.
4. **Choose concurrency by failure policy.** Use `all` with propagating calls when every result is required; failure cancels outstanding siblings. `race` accepts the first completion, even an error. `race_ok` waits for success despite earlier failures. Use scoped `fork` and `.join()` for explicit coordination. Scope exit waits for cleanup, so winner time is not return time.
5. **Check which work changes.** The self-hosting compiler tracks definitions. A body edit can reuse caller type checks; a signature edit rechecks direct callers. Either can rerun transitively affected tests. In the order example, changing the signature of `price` rechecks `subtotal` and `price_tag`, while receipt and shipping tests also rerun.
6. **Match the implementation to the target.**
   - `@derive` runs Blood code at compile time. Check field annotations before hand-writing adapters: `@std.Json(rename: "target")` changes the wire name; `@std.Json(omit_empty: true)` affects omission. CLI short options and HTTP routes also appear as annotations.
   - For native UI, separate message handling from platform rendering. The drum machine increments a generation on playback changes and ignores stale ticks. The UI demo targets macOS, Linux and browsers. The fluid demo runs simulation in WebAssembly and draws with WebGL2.
   - For byte search, prove 32 bytes remain before `std.simd.u8x32.load(data, pos)`, compare against a splatted byte, then scan the scalar tail. Check lengths 31, 32 and 33 with a final-byte match. The demonstrated release optimization removes a redundant check, not the bounds requirement.
7. **For CLI migration, start with the actual workload.** Select the tool above, check its page with `web_extract`, and install only if requested. For JSON alone, invoke `brew install anomalyco/tap/bjq` through `terminal`. Run the original and candidate on the same small fixture with the user's actual options. Compare output, diagnostics and exit status before switching. For a discrepancy, record OS, `--version` output, minimal input and expected versus observed behavior.

## Pitfalls

- The site describes early pre-alpha software. Do not use its unaudited cryptography or TLS in production. Zero `unsafe` blocks is not a security audit.
- Recheck compiler availability rather than converting a relative release announcement into a date. Interactive extracts can duplicate tokens, omit conditions or merge alternatives. Use `browser_exec` to inspect one selected example before quoting syntax. Do not invent build commands.
- `bgrep` follows ripgrep conventions for `-E` and `-r`, not GNU conventions. Its `-z` supports decompression. Compatibility claims are not guarantees of flag parity.
- Keep benchmark baselines and workloads attached to numbers. The site's 15× JSON result compares against jq on a 15 MB file; the README's 14.96× compares against jaq on NDJSON. Neither predicts a user's speedup.

## Verification

Check the chosen rule against one discriminating case: in the site's concurrency demo, an early error followed by a success must yield the error with `race` and the success with `race_ok`.