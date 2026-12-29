# Does Blood Lang Skill pay for itself?

**Proposed decision rules, not results.** The offline exercise uses invented
outcomes. It cannot establish a productivity gain or authorize a live study.
The [skill roadmap](../ROADMAP.md) still governs release acceptance. Nothing
here assigns a model, freezes a study or authorizes a probe.

## What would change our decision?

Separate three questions. Does installing `blood-lang` improve a model's work?
Can a lower-priced model meet the same requirements? Would switching save money
compared with what we actually do today? A yes to one does not imply the others.

Before seeing results, name the flagship configuration **F**, a second independent
family **B**, and optionally a lower-priced candidate **C**. Choose C by dated
prices on a fixed reference workload, preferably within F's family. Price is not
a measure of ability. Record the actual incumbent workflow **I** separately,
including tools, guides, human corrections, review and escalation. Never assume
I is F. If today's workflow is unaided, record that fact before testing.

`+` means the harness can discover the installed `SKILL.md` and references.
`−` means neither the files nor their index entries are available. Only that
difference is allowed within each model pair. Log index visibility, discovery
and actual file reads privately per attempt. Report missed reads in `+`, even
on successes. Never drop or reassign them. Access from `−` is a leak. Missing
access evidence is not a confirmed miss.

| Comparison | What it can show |
| --- | --- |
| C+ vs C− | Does the skill help the cheaper model? |
| F+ vs F− and B+ vs B− | Does it help each core model? |
| C+ vs F+ | Can C match the guided flagship's reliability? |
| C+ vs I | Would switching from the incumbent pay off? |
| C− vs I | Could C already do the job without the skill? |
| C+ vs F− | What changes if both model and guide change? |

Show each starting success rate and the difference between C's and F's gains
in percentage points. Treat that difference as descriptive. A model already
passing every task has no room to improve on that measure. If C− already meets
the adoption rules, do not credit the skill for making the switch possible.
Failure to qualify C− alone does not establish that the skill helped C.

## Which work counts?

**0.4 reliability screen.** Give F and B the same three unseen tasks: build a
package, diagnose a failure and repair behavior. Each gets three fresh attempts
per task with and without the skill (36 attempts). Both sides get the pinned
compiler, standard library, build tools and starting files. Use equal time,
tool, turn and token limits. No web, shared memory, hints, worked solutions
or grader feedback. Randomize condition order within each task and repeat.

Every guided core model must pass every task three times. A valid miss blocks
the milestone. A separately budgeted exploratory C comparison adds 18 attempts
(54 total). A C miss blocks recommending C, not core acceptance, unless it
reveals a guide defect. Never reclassify a required model after seeing results.
Any guided regression pauses adoption pending investigation and repair.
A clean pilot supports a fresh confirmation study, not a claim of benefit,
equivalence or savings.

**1.0 release acceptance.** Keep all six roadmap tasks, including migration,
with matched controls, three attempts and both core families (72 attempts).
Use the frozen installation for a new CLI, borrow repair, failed write, race
policy, CLI migration assessment and lossless fixture migration. Apply the
same isolation, limits and blind grading as in 0.4. Any valid guided failure
holds the tag. As a separate proposal, require confirmed skill
benefit on one prespecified supported configuration and workload. Default to
F+ vs F−. Without C, make no cheaper-model claim. Do not pool the acceptance
suite with confirmation or treat a successful pilot as release evidence.

**Confirmation.** Pick one recurring low-risk workload before sampling. Freeze
its inclusion rules and production mix by task type and difficulty. Draw 59
independent fresh tasks from that mix, drawing the category with its production
probability for each task. Exclude variants of the same underlying problem.
Keep three fresh repeats, randomized as above. Analyze once at the fixed end.
No adding tasks after a miss or choosing a winning subgroup after the fact.
This size targets a loss bound, not guaranteed power to detect a benefit.

Match prompts and starting files across all conditions. Start every attempt
in a clean session with no shared memory, worked answers or grader feedback.
Use normal, qualified production settings and a common delivery deadline.
Give each model pair identical tools and pinned official documentation. Let the
harness discover the skill naturally. Keep I faithful to production. If I cannot
be reproduced, withhold adoption claims. Equal-budget comparisons across models
are a separate sensitivity check. Do not pool them with production results.

Budget tasks × configurations × applicable conditions × three attempts. A
single model pair needs 354 attempts. Budget the optional cheaper-model study
separately. C+, C− and I need 531 attempts. Add F+ for a separate flagship
comparison if it differs from I (708 total). Reuse identical conditions, not
historical results. A switch alone cannot show that the skill caused savings.
Do not extend these conclusions to data migrations or other high-risk work.
Evaluate Bloodshot separately on editable scenes, exported frames, timing,
audio and revision time. A better render cannot offset lost application data.

## What passes?

An **accepted delivery** is one valid attempt that passes all three checks:

1. Submit without human repair by the deadline and within the fixed tool,
   turn and token limits. Allow self-correction within those limits. Charge
   every turn. A timeout or missing submission fails. No retries or fallback.
2. Rebuild only the allowed source and manifest in a fresh, offline sandbox
   with the pinned compiler and matching store. Discard binaries, caches and
   prior verdicts. A failed build or invented required API fails the attempt.
3. Pass every hidden behavioral and integrity check. Specify exact outputs,
   exit status, state changes and preserved bytes as applicable. For diagnosis
   or advice, check structured answers against pinned facts. Check protected
   file hashes and verify claimed runs against execution records.

Data loss, weakened checks or false verification fail the attempt and stop
adoption of that path even if the build succeeds. Resolve factual disputes
with minimal cases on the pinned compiler and matching upstream source.
Unresolved evidence blocks a verdict. Neither a model score nor a reviewer's
opinion can change a grade. Report maintainability observations separately.

A **reliable task** passes all three attempts. A cell is one task, configuration
and condition across those attempts. Report both attempt and task outcomes.
For paired tasks count wins, losses, both pass and both fail. A loss means the
comparator passed all three and the candidate did not. Inspect individual
regressions even when both cells fail. Pair by task and repeat number. A
candidate failure opposite a pass pauses adoption even if the net gain is
positive. Never treat repeats as independent tasks.

## How to decide

Register one primary comparison and endpoint per confirmation study. For skill
value, choose correctness or cost in advance, not whichever passes. All other
contrasts are descriptive. If testing multiple claims together, freeze a
multiplicity adjustment and recalculate sample sizes before approval. The
following thresholds assume one primary claim.

- **Correctness gain.** Require no paired losses or serious guided defects and a
  one-sided exact paired sign test below 0.05. Among wins and losses only,
  compute the probability of at least the observed wins under equal odds.
  All ties show no gain. Three wins and no losses give 0.125. Five wins and
  no losses give 0.03125. Report the gain as `(wins − losses) / tasks`.
  Better correctness alone does not establish savings.
- **Reliability floor.** Compare C+ with F+ for a flagship comparison.
  Apply the same floor to both sides of any preservation or economic
  claim: at least 57 of 59 reliable tasks (95% minimum), no serious defects
  and no unresolved grades. Require zero candidate losses and the loss bound
  below. No review rating enters this decision.
  These rules do not replace the stricter roadmap acceptance tests.
- **Loss risk.** To claim preserved reliability, require the one-sided exact 95%
  upper bound on the probability of a comparator-only success to be below 5%.
  With zero losses in `n` independent task pairs it is `1 − 0.05^(1/n)`.
  At 59 pairs it is 4.95%. At three it is 63.16%. This bounds a joint event,
  not the failure rate conditional on comparator success or all quality risks.
  A tie alone never proves equivalence.
- **Cost benefit or switch.** Require the reliability floor, loss bound and
  cost and time checks below. A correctness gain is not required. Compare the
  same model with and without the skill for cost benefit. For switching, test
  C+ and C− separately against I. For example, if I costs
  10 units, F+ costs 15 and C+ costs 12, C+ is 20% cheaper than F+ but 20%
  more expensive than I. Keep I.

If a required check fails or evidence is incomplete, report **not established**
and keep the incumbent. Distinguish observed harm from imprecise evidence.
Do not infer that a model is worse merely because it failed to qualify.

## What does a delivery cost?

Divide the total for **all valid attempts** by the number of accepted attempts,
not reliable tasks. Two passes and a timeout contribute three attempts' costs,
two deliveries and zero reliable tasks. Include skill reads, tool use, failed
work and in-budget corrections. Report inference charges separately from total
delivery cost. Count review, downstream rework and allocated guide upkeep at
rates, volume and follow-up window fixed before the study. Do not double-count
labor or subscription fees. Human repair never turns a failed attempt into a pass.

Measure wall time from assignment to verdict, including queues and validation.
Time active human review from opening the blinded submission to disposition,
excluding pauses. Include rejected work and time resolving disputes. Divide by
accepted deliveries. Also show paired times where both attempts passed. Require
no increase in wall, review or rework minutes per delivery for adoption.

For the proposed 20% saving, divide candidate total cost per delivery by the
comparator's. Resample whole paired tasks with replacement 10,000 times using
a frozen seed. Keep all repeats together and recompute both ratios of totals
on every draw. Require the one-sided 95% bootstrap upper limit (nearest-rank
95th percentile of the cost ratios) **below 0.80**. Report the estimate and
limit. A point estimate of 0.80 driven by one expensive control is insufficient.
Missing inputs, zero deliveries, a nonpositive comparator cost or undefined
resamples preclude a savings verdict. Never price unknown rates at zero or
substitute F for a missing I. Without a reproducible incumbent, report only
the specified contrasts, not production savings. Show sensitivity to upkeep.

Keep estimated prices, quota freed and realized charges separate. Claim cash
savings only from lower actual spend at unchanged demand. A fixed subscription
may save no cash. A cheaper-first policy that escalates needs its own end-to-end
comparison, charging both models, the handoff and any rework to the original job.

## What must be true before scoring?

1. **Freeze the study.** Record the workload, assignments, prompts, starting
   bytes, guide revision and installed manifest, compiler and image digests,
   checks, order, limits, prices, analysis and invalidation rules. Verify the
   installed bytes against the reviewed checkout. Exclude local lessons.
2. **Protect the tasks.** An independent custodian holds unseen material,
   solutions, hidden checks and the identity key outside agent access. A
   private directory under the agent's account is not a seal. Keep protected
   material out of Git, chat, tools and shared logs. The current restriction
   bars sending held-out content to hosted providers.
   Require an approved delivery path first. Workers see only permitted inputs.
   Graders get anonymous source and sanitized claims, never condition labels,
   usage or model identities. Isolate hidden checks from submitted processes.
3. **Qualify the setup.** Prove correct and deliberately faulty controls for
   every task. Require the intended failure, not just a nonzero exit.
   Test leaks, unread guides, false success claims, outages and
   missing metadata with synthetic inputs. Verify actual model build, provider,
   effort, harness and normal tier per turn against the registered configuration.
   Keep dated receipts, usage and errors private. Stop on unknown identity.
   Require independent methods review of the protocol, runner and calculations
   before scoring. This review does not grade submissions. Require explicit
   approval of data handling, execution and a capped budget. Reserve worst-case
   quota and cost before each call, including setup. Retain unresolved charges.
   Stop if the cap cannot be enforced. No automatic overages or replacements.
4. **Preserve failures.** Before grading, a custodian blind to outcomes must
   document any predefined runner or provider outage from independent logs.
   Halt on outages. A model timeout is a failure, not an outage. Stop on lost
   evidence, identity drift, failed controls or leaks. Retire exposed tasks
   across conditions. Never pool different builds. Only a verified environment
   invalidation permits a separately approved whole-cell replay. Keep valid
   paired cells unchanged. Track invalidated costs in the study budget, not the
   delivery estimate. No verdict on incomplete pairs or a compromised study.
5. **Report and repair.** Lock grades before the custodian joins receipts by
   trial ID. Preserve negative findings and exact inputs privately. Use only
   cleared, sanitized summaries and exception counts for the roadmap reports.
   Resolve any requirement to disclose protected prompts before publication.
   For each defect, record before and after evidence, add a regression test and
   retry the failed task without hints in a fresh session. After a guide edit,
   freeze a new candidate and rerun every required cell on fresh equivalent
   tasks. A targeted retest never qualifies a release.

## Rehearse the rules offline

From the repository root on Linux with unprivileged user namespaces, run the
[synthetic checks](skill-value.rb) with Ruby 3.2 or later and no gems:

```sh
env -i PATH=/usr/bin unshare -Urn ruby --disable-gems tests/skill-value.rb
```

Expect a pass summary and exit zero. A failed assertion stops the check.
The examples exercise decision arithmetic on invented outcomes. They do not
run Blood, grade submissions, verify a runner or measure model performance.
The [0.4 grader rehearsal](independent-review/README.md) tests clean rebuilds
and isolation separately.
