# Blood skill roadmap

**Goal:** A developer or agent starting from the installed guide can build, debug and maintain a small Blood application. Milestones are skill targets, not compiler releases. Start at the first unchecked core item. [Optional media](#optional-media-track) and [porting](#optional-porting-trial) never block core work or a release.

## 0.2 · Establish the source baseline

- [x] **A. Reconcile upstream.** [Source comparison and corrections](references/sources.md). Start at [this revision](https://github.com/anomalyco/blood/tree/2a40860b47b567df8b98337c42bf0cb6675340ac), check for newer releases, and compare `skills/blood`, `docs`, `examples`, `compiler` and `std` with [our guide](SKILL.md) and [the site](https://blood-lang.org/). In `references/sources.md`, link pinned evidence for each existing topic, flag conflicts or unknowns and correct outdated guidance. Identify which workflows our skill adds. Do not copy upstream instructions or install their skill.
- [x] **B. Check CLI compatibility.** [Versions, results and gaps](references/cli.md) for bgrep, bfd, bdu, bjq and bawk against their documented counterparts. [Replay the normal and edge cases](examples/cli/README.md) to compare output, diagnostics and exit status, including bgrep flag semantics.

## 0.3 · Prove the toolchain

- [x] Document supported installation, project manifests, dependencies, formatting, build, run and test in [the toolchain guide](references/toolchain.md). In an isolated workspace, reproduce a minimal package from [examples/hello/](examples/hello/) with a pinned toolchain. [Passing run, deliberate compile failure and repair](references/toolchain.md#results).
- [x] Add a [language guide](references/language.md) with [runnable pairs](examples/language/README.md) for syntax, generics, matching, refinements, ownership, views and typed errors. Show why moving a borrowed owner fails and when a runtime check is needed. [Check the diagnostic and location](references/language.md#replay-results), not just any failure.

## 0.3.1 · Check the compiler upgrade before testing the guide

- [x] [Replay hello and all ten repairs](tests/upgrade.md#hello-and-ten-repairs) on 0.0.22 and 0.0.23. Compare native output, diagnostic names and positions, and fresh execution counts. Preserve the historical pin.
- [x] [Check the migration notes and isolate each archive, manifest, store and user cache](tests/upgrade.md#migration-and-isolation). Check scripts for repository-local stores and uncaught error payloads.
- [x] [Compare ordered pairs per round](tests/upgrade.md#growing-pair-loops) in native development and release builds. Carry the outer index across growing bounds, including empty and singleton inputs.
- [x] [Check conditional `mut` arguments](tests/upgrade.md#conditional-mutation) for `if` and `match`. Require `invalid_inout_argument` on 0.0.23 and verify that only the chosen vector changes after repair. [Select a pin and exercise rollback](tests/upgrade.md#rollback).

## 0.4 · Independent verification and skill hardening

The [offline rebuild rehearsal](tests/independent-review/README.md),
[decision controls](tests/skill-value.md), and [public practice assignments](tests/real-work.md)
are in place. They are not scored results. The offline rehearsal used Blood
0.0.23 and a historical guide; it does not qualify the current installation
or a hosted trial. Keep the remaining checks below open.

- [ ] Measure time and settled cost per verified delivery on an unseen
  two-client upgrade. Both arms get the same pinned official Blood and
  Bloodshot materials and identical post-rewrite files. Only one gets this
  guide. Keep this comparison separate from the bare-toolchain verification
  below. Qualify the private grader and secure a separate run decision first.
- [ ] Prepare the evaluation offline before running scored trials. Rebuild a correct control and reject a deliberately broken control for each task. Check that the toolchain-only workspace cannot read the guide, both arms cannot read hidden tests or shared memory, and grading receives no model or arm labels. Keep held-out materials out of the repository and stop for a separate run decision.
- [ ] Freeze the guide commit, compiler digest, container image, equal budgets, scoring and environment invalidation rules. Use three unseen tasks covering package construction, diagnosis and behavioral repair. Give at least two independent model families three fresh trials per task with the installed guide and matching toolchain-only controls. Record serving model and provider. No web, shared memory, worked solutions or hints.
- [ ] Grade outcomes only on clean rebuilds with hidden tests, blind to model identity. Check that a correct control passes and a deliberately broken one fails for the intended reason. Require all three guided trials per model and task to pass. Report controls separately. For a predefined environment failure, retain logs and repeat the entire affected cell. After a guide edit, use new equivalent tasks and rerun all cells. A targeted retest alone does not count.
- [ ] Record the actual models, prompts, expected and observed results in `tests/independent-review.md`. Identify missing steps, misleading explanations and invented APIs. Resolve disagreements by running minimal cases against the pinned compiler and checking the matching upstream sources, not by voting.
- [ ] Correct each confirmed gap, add a regression test and rerun the failed task in a fresh session without hints. Link the before-and-after evidence here.

## 0.5 · Build and test an application

- [ ] Build a standard-library-only JSON notes CLI in `examples/notes/` with `load`, `add`, `list` and `save`. Trace `@derive(std.Json)`, the schema version and `Fs` in `references/applications.md`. Test valid and malformed input. With a fixed clock and simulated storage, verify failed atomic replacement preserves the original bytes.
- [ ] In `references/verification.md`, reproduce a failing property with a saved seed and a model counterexample, then verify the repairs. Test `all`, `race` and `race_ok` with controlled completion order, early errors and cleanup. Avoid timing-only assertions.

## 0.6 · Maintain the notes CLI without losing data

- [ ] Add one optional or defaulted field to the JSON format. Read a v1 fixture, write v2 and reopen it. Keep all old values. Reject unsupported future schemas before writing. Do not promise that an older writer preserves unknown fields.
- [ ] Inject an error during migration. Verify the old file byte for byte, reopen it with the old reader and retry once without duplicate notes. Extract storage into a workspace member and replay the original CLI contract unchanged.

## 0.7 · Explain performance and portability

- [ ] Trace an example through compiler sources in `references/compiler.md`. Compare body and signature edits, recording which checks and tests rerun where observable. Compare scalar and SIMD byte searches at lengths 0, 31, 32 and 33 before timing either. Record hardware, flags and workload.
- [ ] Build a minimal UI interaction and a browser WebAssembly example. In `references/targets.md`, separate build success from observed behavior on each tested target. Document unsupported hosts explicitly.

## 0.8 · Keep guidance current

- [ ] Repeat the upgrade and rollback exercise for new releases. Classify each finding as released, development-only, community-reported or locally reproduced. Recheck CLI differences, including the missing file row and encoding diagnostic, before changing recommendations.
- [ ] Check that setup, debugging, storage and CLI questions reach the right reference in a fresh session. Do not change pins from a weekly digest alone.

## 0.9 · Rehearse a clean installation

- [ ] From a clean checkout, replay the core examples offline with the pinned archive. Publish tested hosts, known limits and rollback steps. Verify the complete reference index, installed bytes and access from a clean session without the development checkout. Freeze the candidate before acceptance.

## 1.0 · Validate the installed skill

- [ ] Follow the [update process](README.md#updating-the-guide). Use the frozen installation and the same independent grading rules as 0.4. Test maintenance by migrating an old fixture without losing data, in addition to the five tasks below.
- [ ] From a clean checkout in a fresh session, use the installed guide to build a new CLI, repair a borrow error, handle a failed write, choose the correct race policy and assess a CLI migration. Save prompts, expected outcomes and actual results in `tests/acceptance.md`. Require all to pass without invented APIs or manual corrections.
- [ ] Record every result in `tests/acceptance.md`. Hold the tag on any valid guided failure. After fixes, freeze a new candidate and repeat the full suite on fresh tasks.

## Optional media track

Run independently of 0.3.1 through 1.0. A README with real output is sufficient. No required editor, agent, generator, account or paid service.

- [x] **M1. Verify the tools.** The [Copper Relay record](examples/media/bloodshot/README.md) covers the signed Bloodshot 0.1.1 Linux CLI, its separate source build with Blood 0.0.23, and contact frames 89, 90 and 91. The [compatibility matrix](references/bloodshot.md#compiler-compatibility) distinguishes that result from newer compiler trials.
- [x] **M2. Render one original demo.** The [six-slot wheel](examples/media/bloodshot-m2/README.md) rendered native stdout in a silent, 12-second portrait clip. The record includes tool versions, rights, and phone-size OCR limits. It is not a benchmark or a Bloodshot render.
- [ ] **M3. Make it reusable.** Publish editable scene inputs and a short replay recipe. Check legibility at phone size, match displayed numbers to their source and give a still-image or terminal alternative. Keep generated binaries out of the installed guide.

Keep Linux compatibility work optional. Recheck the standalone CLI's FFmpeg library requirements when evaluating a new Bloodshot release. Use stills exported by the film if the separate contact-sheet helper cannot build. Fix or replace the helper only if a demo needs frames from an encoded clip and direct extraction is not enough.

## Optional porting trial

The [historical native trial](PORTING.md#native-trial) caught two deliberate
boundary errors on an older supported pair. It does not qualify the current
Blood compiler for this converter.

- [x] Decide whether to adopt the converter. The [historical trial](PORTING.md#native-trial) replayed both repairs. The [current decision](PORTING.md) is **do not adopt** because the converter does not list the active compiler. Recheck when a published converter release lists that compiler. Keep the worked examples out of blind evaluation.

## Delivery and distribution

The [contribution policy](CONTRIBUTING.md), [MIT license](LICENSE), and
[required guide checks](.github/workflows/guide.yml) are in place. The guide
checks do not run the compiler. Verify native behavior separately in isolated
CI, and rehearse a clean install and rollback from a pinned distribution
artifact before tagging a release. Keep private evidence and generated media
out of the installable skill.

## Working rules

Application and target tests require a working compiler. If blocked, record the missing prerequisite and leave the item open. Never infer test results from documentation.

For each change, cite a revision or access date, label evidence as documented, source-inspected or executed, and record reproducible commands, environment and expected versus actual outcomes for executed cases. Link the evidence beside each completed checkbox. Check the [latest published release](https://github.com/anomalyco/blood/releases/latest) before new work and rerun affected cases on each upgrade. Follow the [update and sync rules](README.md#updating-the-guide) and preserve local edits.
