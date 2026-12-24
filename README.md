# Blood Lang Skill

Start with [the Blood guide](SKILL.md) or ask Hermes to use `blood-lang`. This private project tracks what we learn from the [upstream repository](https://github.com/anomalyco/blood) and [language examples](https://blood-lang.org/).

Use the [toolchain guide](references/toolchain.md) to build and test [hello](examples/hello/) with Blood 0.0.22 on Linux x86-64. The replay breaks and repairs a copy of the package, leaving the checkout untouched.

Use the [language guide](references/language.md) to distinguish a live borrow from a use after move, or a bad literal from invalid runtime input. [Replay the ten repairs](examples/language/README.md) with the archive from hello.

The [source baseline](references/sources.md) compares the 0.1.0 guide with upstream documentation, code and site examples. The local exercises test selected rules, not the site's full examples or benchmarks. The [CLI results](references/cli.md) cover five tool pairs on Linux. [Replay the cases](examples/cli/README.md) before replacing a command.

See the [development roadmap](ROADMAP.md) for the next task and acceptance criteria.

## Updating the guide

Review upstream releases weekly during pre-alpha and revisit affected sections after breaking changes. This is a suggested cadence, not a scheduled job. Record the source revision or date, distinguish published claims from local results, and include the command and result for any tested example.

Use a pull request to update [SKILL.md](SKILL.md), affected references and the [changelog](CHANGELOG.md). The Hermes installation is a separate copy. After merging, compare installed files with the previous baseline. Reconcile local edits before applying merged text through `skill_manage`. Confirm the guide and each changed reference with `skill_view` and the [comparison checks](AGENTS.md).
