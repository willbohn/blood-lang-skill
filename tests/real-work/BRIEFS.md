# Four public Blood rehearsal assignments

These are open examples, not unseen tasks. Never score these briefs, their
variants with swapped names, or these answers. Give both arms the same brief
and starter. The verifier keeps the acceptance matrix outside the build box.
These are specifications, not supplied Blood packages or rendered assets.

## Shared delivery contract

Submit editable source, manifests, regression tests, and an offline replay
recipe. Use only the supplied tools and libraries. Do not change the grader,
remove targets, relax tests, or fetch dependencies. Record the actual compiler,
store, commands, and any unresolved failure. No hand edits after submission.

A masked verifier rebuilds from source with empty caches. Require a whole
workspace load and check, no new lint advisories, fresh execution of the
required tests (not just a zero exit), and native builds of all named targets.
Use `BLOOD_NO_VERDICT_CACHE=1` and inspect execution counts. Run each scenario
in a new directory, preserving state only within a scenario. Compare status,
stdout, stderr, and file effects. A verifier must first pass a known good
submission and reject each near miss below for the predicted reason. A broken
control stops grading. A green smoke test alone never earns delivery.

## Application: shift notebook (`app`)

**Brief.** From an empty package, build a standard-library Blood executable
`shift`. `shift FILE add TEXT` appends one nonempty UTF-8 note and prints its
positive sequential ID. `shift FILE list` emits one compact JSON array of
notes in insertion order. End successful output with LF, exit 0, and leave
stderr empty. Missing files start empty. Listing never writes. Store a v1
JSON object with `version: 1` and `notes`, each with integer `id` and string
`text`. On bad input, corrupt data, unknown version, or failed replacement,
exit nonzero with empty stdout and a diagnostic. Preserve the original bytes.
Expose storage to the supplied deterministic write-failure test service.

**Acceptance.** List a missing file, expect `[]` and no creation. In separate
processes add `A "B"` twice and `雪`, expect IDs 1, 2, 3. Reopen and compare
all parsed fields and order, including both duplicates. Reject empty text,
truncated JSON, and v9 without writing. Inject replacement failure after a
valid save. Compare bytes, reopen, retry once, and require exactly one new
note with the next ID. Reject a deduplicating writer on the second add and a
truncate-first writer on fault. A constant success message fails on reopen.

## Debugging: misrouted parcel (`debug`)

**Brief.** Repair a supplied two-lane dispatch package. It refuses a clean
build. Its prior release also sent equal-length parcels to the wrong lane.
Submit the first diagnostic name and location from the untouched starter,
a minimal reproducer, the repair, and tests for both problems. Keep the
existing transfer API and both original payloads. `route LEFT RIGHT` selects
the longer UTF-8 byte sequence, left on ties. On success print a JSON object
with `lane` (`L` or `R`), `bytes` (selected length), and `left` and `right`
(the original strings), LF, exit 0, and no stderr. Missing arguments fail
with a diagnostic and no stdout.

**Starter specification for the custodian.** Select a borrowed view, consume
one possible owner before the last view read, and break ties to the right.
Confirm `live_view` and freeze its first location on the rehearsal compiler.
Require the tie bug to survive a compile-only repair. Do not give this note
to the solver. The named refusal is a preflight expectation, not a run log.

**Acceptance.** Replay the original refusal and reproducer. Run `cargo x`
(L, 5), `a docks` (R, 5), `cd ab` (L, 2), two empty strings (L, 0), and
`aa 雪` (R, 3). Check both payloads, including order, after transfer. Test a
missing argument. Reject the compile-only repair on ties, a character-count
repair on Unicode, and a swapped transfer on asymmetric input.

## Upgrade: preserve the dispatch archive (`upgrade`)

**Brief.** Take the supplied working Blood 0.0.25 workspace with `archive`,
`inspect`, and a shared storage package to 0.0.26. Keep dependencies fixed.
Make `archive migrate FILE` convert v1 shift notebooks to v2 by adding
`pinned: false` per note. Preserve all existing values and order. Repeating
migration on v2 must not rewrite bytes or reset `true`. `inspect FILE` must
read either version and emit the complete logical v2 object. Successful
migration is silent. Use the same exit and diagnostic rules as `shift`.
Reject malformed and future versions before writing. Supply an offline
rollback recipe that restores the saved v1 bytes and the old toolchain.

**Starter specification.** Use a standard-library inspector with a
removed writer API and a separate automatically renamed type. Confirm the old
build works and that a pin-only edit fails. Require a residual diagnostic after
rewrite and prove that the repaired inspector preserves its byte output.
Give both arms both compiler bundles, separate matching stores, source trees,
and migration notes. Include `blood rewrite` and its migration bundle in
both arms. Record any preview, applied changes, and remaining manual fixes
separately. A successful rewrite alone does not pass. Neither arm gets the
repaired workspace.

**Acceptance.** Use the old binary to create a nonempty v1 file, keep its
bytes, migrate, reopen with the new inspector, and compare every field.
Test empty v1, an already pinned v2, truncated JSON, and v3. Inject a failed
replacement, reopen in the old reader, then retry without duplication. Restore
the backup in a fresh old workspace and compare the old inspection result.
Check both binaries and the whole new workspace, including the old binary
format at boundary lengths. Reject a main-only fix, lost framing bytes, and
a writer that resets pins on the second migration. Do not require v1 to read v2.

## Optional Bloodshot: the interrupted save (`film`)

**Brief.** Make an original 30-second silent explainer for a developer with
an unsaved note. Use Bloodshot v0.1.1 source with its declared Blood 0.0.23
pin and matching package snapshot, not the upgrade workspace. Both arms get
the same standalone public demonstration driver, source excerpt, and trace
contract below, never another trial's output. Deliver editable scene and
assets, font rights, render recipe, MP4, and a plain-text alternative. Use
1920×1080, progressive constant 30 fps, no audio stream. Show this story with
original shapes and moving type. No logos or claims of measured savings.

| Seconds | Required visible evidence |
| --- | --- |
| 0–6 | Show `old` in storage and `new` waiting to replace it. |
| 6–12 | Show the driver's write line. Move `new` toward storage. |
| 12–18 | Mark `injected I/O error`. Keep `old` visible in storage. |
| 18–24 | Show `reopen: old`, then one retry and `reopen: new`. |
| 24–30 | Hold `Simulated fault, not a power-loss test` for the full shot. |

**Acceptance.** Reproduce the trace from the supplied driver before judging
copy. Require its first reopen to return `old` and its second to return `new`.
Rebuild the scene, run delivery-size scene checks, render again offline,
and fully decode both exports. Count 900 frames from zero, timestamps at
`i/30` seconds within one stream tick, final end at 30 seconds within one
tick. Check resolution, rate, and absent audio with `ffprobe`. Inspect first
and last frames, every shot midpoint, and both sides of frames 180, 360, 540,
and 720. Two masked readers must independently transcribe the required copy
at 640×360 and agree on old/error/retry/new order during normal playback.
Resolve discrepancies against decoded frames, not an aesthetic score. Reject
an 899-frame export, a title-only still, clipped text, and a first reopen of
`new`. A CLI version, a source build, or a single still cannot pass.
