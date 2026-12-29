# Measure real Blood work against the official tools

Use time and cost per **independently verified delivery**. A faster broken
submission is a failure. A scripted migration is a control, not an agent result.
Keep developing the guide. Pin a snapshot for each comparison, not the project.

## Assignments

These are public practice contracts. An independent evaluator must supply new
starters, private checks and reference implementations before scoring. Never
reuse an exposed example, its solution or a renamed copy as a hidden task.

Use the [briefs and acceptance checks](real-work/BRIEFS.md):

- Build a shift notebook. Reopen after a failed save and retry once.
- Fix ownership and routing in a dispatch tool. Check ties and Unicode.
- Upgrade a shared library and both clients. Prove rollback and data safety.
- Separately render and decode a 30-second Bloodshot film about a failed save.

## Start with the upgrade

Qualify the [Arch replay](upgrade.md) first. For the public practice assignment,
start from a working 0.0.25 dispatch archive and target 0.0.26. Keep the actual
[release notes](https://github.com/anomalyco/blood/releases/download/v0.0.26/UPGRADE.md)
and migration bundle available to both sides. Reconfirm the current release
before qualifying a new trial. Give each solver the same working source,
not the repair or this evaluation file.

1. Build the old writer and inspector. Save v1 data with duplicate and Unicode
   notes. Keep byte copies of the data, source, manifests and lock.
2. Run the [rewrite workflow](../references/toolchain.md#upgrade-an-existing-project).
   Record the time and outcome before any model repairs. A clean preview with
   notes is not a clean build. If no repair is needed, record that result and
   do not spend a model call to fix a working package.
3. Require `archive migrate FILE` to add `pinned: false` to each v1 note.
   Keep IDs, text and order. Require `inspect FILE` to read v1 and v2. Running
   migration again on v2 must preserve every byte, including a true pin.
4. Test a truncated file, an unknown version, and an injected write failure.
   Verify unchanged bytes, a successful retry, and no duplicate records. Restore
   the v1 backup in a fresh old-compiler sandbox and compare inspector output.
   Reject a main-only fix, a writer that truncates on failure, and a converter
   that resets pins on rerun. Check the full workspace and both native clients.

The upgrade-only control must preserve old behavior before adding the schema
feature. Report their times separately. Do not bill the feature as compiler
repair. Keep the old 0.0.23 to 0.0.24 compatibility exercise historical.

## Pair and measure

- Give both arms identical official source trees, skills, guides, tools and
  budgets. Only the treatment gets the clean supplement. Neither gets this
  checkout, worked solutions, prior context or the other arm's output.
- Use fresh sessions and empty caches. Randomize pair order, balance which
  arm starts, and repeat each assignment three times per configuration.
  Keep first-party-only, supplemental and bare-toolchain results distinct.
- For the cleanup comparison, start both arms from identical post-rewrite
  bytes. Include the same measured preparation cost in each end-to-end total.
  Compare a low-cost model to itself first. Test flagship substitution against
  a named incumbent separately. Do not attribute upstream rewrites to the skill.
- Verify served model, build, provider and tier for every call. Record
  first-pass success, wall time through verification, paid usage, quota,
  retries, repair cycles, tool calls, guide reads, compute, review and human
  intervention.
  Use content-free local spans only when approved. Never export source or
  prompts. Reconcile charges against receipts, not telemetry estimates.
  Count a repair cycle when a failed check leads to a new fix, not when a
  transport request repeats. Divide verified deliveries without a repair by
  all attempts for first-pass success.
- Grade masked source with clean rebuilds, fresh tests and hidden behavior
  checks. Require a good control and failing near misses before grading.
  Count timeouts and abandoned work. Retain missed reads in their assigned
  arm. Halt on leakage, identity drift, or incomplete usage or billing.
- For each model and assignment, divide total time and settled cost across
  **all attempts** by verified completions. With no deliveries the ratios are
  undefined. Report human time, cash, allocated upkeep, quota and list estimates
  separately. Show paired wins, losses, ties and ranges, not just averages.

Before dispatch, agree on a minimum useful improvement, acceptable uncertainty,
independent grading, privacy, route and spending caps. A paired loss, data loss
or regression blocks adoption. Equal quality can still favor a cheaper or
faster workflow. A small pilot only identifies what deserves a larger test.

## Exercise the accounting offline

From the repository root on Linux with user namespaces and Python 3.14:

```sh
env -i PATH=/usr/bin unshare -Urn python3 -IBS tests/real-work/rehearse.py
```

The 48 synthetic records represent four briefs, two placeholder families,
three repeats and two arms. Report the 12 media records separately. The
program accepts no live input. It checks accounting and invalidation with
invented rates, not real time or cost. Use the [decision rules](skill-value.md)
to distinguish a gain from the guide from a gain from switching models.
