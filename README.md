# Blood Lang Skill

Start with [the Blood guide](SKILL.md) or ask Hermes to use `blood-lang`. This private project tracks what we learn from the [upstream repository](https://github.com/anomalyco/blood) and [language examples](https://blood-lang.org/).

Version 0.1.0 is based on documentation. We have not compiled the examples, tested CLI compatibility or reproduced the benchmarks. The first practical exercise is to run a small program with a recorded compiler version and compare `race` with `race_ok` when the first task fails.

See the [development roadmap](ROADMAP.md) for the next task and acceptance criteria.

## Updating the guide

Review upstream releases weekly during pre-alpha and revisit affected sections after breaking changes. This is a suggested cadence, not a scheduled job. Record the source revision or date, distinguish published claims from local results, and include the command and result for any tested example.

Use a pull request to update [SKILL.md](SKILL.md) and the [changelog](CHANGELOG.md). The Hermes installation is a separate copy. After merging, reconcile any local edits before applying the merged text through `skill_manage`. Confirm the installed version with `skill_view(name="blood-lang")` and the [comparison check](AGENTS.md).
