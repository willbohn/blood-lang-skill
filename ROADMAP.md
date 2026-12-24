# Blood skill roadmap

**Goal:** A fresh Hermes session can build, debug and maintain a small Blood application from the guide, and can distinguish verified behavior from upstream claims. Version numbers below are skill targets, not Blood releases.

## 0.2 · Establish the source baseline

- [x] **A. Reconcile upstream.** [Source comparison and corrections](references/sources.md). Start at [this revision](https://github.com/anomalyco/blood/tree/2a40860b47b567df8b98337c42bf0cb6675340ac), check for newer releases, and compare `skills/blood`, `docs`, `examples`, `compiler` and `std` with [our guide](SKILL.md) and [the site](https://blood-lang.org/). In `references/sources.md`, link pinned evidence for each existing topic, flag conflicts or unknowns and correct outdated guidance. Identify which workflows our skill adds. Do not copy upstream instructions or install their skill.
- [x] **B. Check CLI compatibility.** [Versions, results and gaps](references/cli.md) for bgrep, bfd, bdu, bjq and bawk against their documented counterparts. [Replay the normal and edge cases](examples/cli/README.md) to compare output, diagnostics and exit status, including bgrep flag semantics.

## 0.3 · Prove the toolchain

- [x] Document supported installation, project manifests, dependencies, formatting, build, run and test in [the toolchain guide](references/toolchain.md). In an isolated workspace, reproduce a minimal package from [examples/hello/](examples/hello/) with a pinned toolchain. [Passing run, deliberate compile failure and repair](references/toolchain.md#results).
- [x] Add a [language guide](references/language.md) with [runnable pairs](examples/language/README.md) for syntax, generics, matching, refinements, ownership, views and typed errors. Show why moving a borrowed owner fails and when a runtime check is needed. [Check the diagnostic and location](references/language.md#replay-results), not just any failure.

## 0.4 · Independent verification and skill hardening

- [ ] After 0.3, give at least two different model families the same unseen programming and debugging tasks in separate fresh sessions. Provide only the task, the installed skill and the pinned Blood toolchain. Withhold worked solutions and other reviewers’ answers.
- [ ] Record the actual models, prompts, expected and observed results in `tests/independent-review.md`. Identify missing steps, misleading explanations and invented APIs. Resolve disagreements by running minimal cases against the pinned compiler and checking the matching upstream sources, not by voting.
- [ ] Correct each confirmed gap, add a regression test and rerun the failed task in a fresh session without hints. Link the before-and-after evidence here.

## 0.5 · Build and test an application

- [ ] Build a small JSON note CLI under `examples/notes/`. Trace standard library calls and generated serialization in `references/applications.md`. Test valid input, malformed input and failed atomic replacement with a fixed clock and simulated storage. Confirm original data survives.
- [ ] In `references/verification.md`, reproduce a failing property with a saved seed and a model counterexample, then verify the repairs. Test `all`, `race` and `race_ok` with controlled completion order, early errors and cleanup. Avoid timing-only assertions.

## 0.7 · Explain performance and portability

- [ ] Trace an example through compiler sources in `references/compiler.md`. Compare body and signature edits, recording which checks and tests rerun where observable. Compare scalar and SIMD byte searches at lengths 0, 31, 32 and 33 before timing either. Record hardware, flags and workload.
- [ ] Build a minimal UI interaction and a browser WebAssembly example. In `references/targets.md`, separate build success from observed behavior on each tested target. Document unsupported hosts explicitly.

## 1.0 · Validate the installed skill

- [ ] Keep `SKILL.md` short and index every reference for on-demand loading. Follow the [update process](README.md#updating-the-guide). Verify all installed files against merged sources and open each reference through `skill_view`.
- [ ] From a clean checkout in a fresh session, use the installed guide to build a new CLI, repair a borrow error, handle a failed write, choose the correct race policy and assess a CLI migration. Save prompts, expected outcomes and actual results in `tests/acceptance.md`. Require all to pass without invented APIs or manual corrections.
- [ ] Before tagging 1.0, repeat the independent review from 0.4 across the full acceptance suite above. Record each model’s results in `tests/acceptance.md`. Fix gaps and rerun failed cases in fresh sessions until every model passes every case.

## Working rules

B and toolchain work can proceed independently after A. Application and target tests require a working compiler. If blocked, record the missing prerequisite and leave the item open. Never infer test results from documentation.

For each change, cite a revision or access date, label evidence as documented, source-inspected or executed, and record reproducible commands, environment and expected versus actual outcomes for executed cases. Link the evidence beside each completed checkbox. Review releases weekly during pre-alpha and rerun affected cases after breaking changes. Follow the [sync rules](README.md#updating-the-guide) and preserve local edits.
