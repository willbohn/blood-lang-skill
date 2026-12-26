# Blood Lang Skill

Start with [the Blood guide](SKILL.md) or ask Hermes to use `blood-lang`. This private project tracks what we learn from the [upstream repository](https://github.com/anomalyco/blood) and [language examples](https://blood-lang.org/).

Use the [toolchain guide](references/toolchain.md) to build and test [hello](examples/hello/) with Blood 0.0.22 on Linux x86-64. The replay breaks and repairs a copy of the package, leaving the checkout untouched.

Use the [language guide](references/language.md) to distinguish a live borrow from a use after move, or a bad literal from invalid runtime input. [Replay the ten repairs](examples/language/README.md) with the archive from hello.

The [source baseline](references/sources.md) compares the 0.1.0 guide with upstream documentation, code and site examples. The local exercises test selected rules, not the site's full examples or benchmarks. The [CLI results](references/cli.md) cover five tool pairs on Linux. [Replay the cases](examples/cli/README.md) before replacing a command.

See the [development roadmap](ROADMAP.md) for the next task and acceptance criteria.

## Updating the guide

Review upstream releases weekly during pre-alpha and revisit affected sections after breaking changes. Compare findings with the tested baseline, not just the previous announcement. Record the source revision or date, distinguish published claims from local results, and include the command and result for any tested example. See the [optional media track](ROADMAP.md#optional-media-track) and [porting assessment](PORTING.md).

Use a pull request to update [SKILL.md](SKILL.md), affected references and the [changelog](CHANGELOG.md). GitHub Actions checks the installable guide, local links and reference index. It does not prove language behavior or replace the roadmap reviews.

The maintainer device shares local edits immediately. Only locally generated learning proposals limited to `SKILL.md` and indexed Markdown references qualify for automatic merging after CI and automated review of the same revision. Other PRs follow the normal review process. The device updates clean `main` checkouts and the shared installation separately. It never switches branches or discards edits. If blocked, inspect `journalctl --user -u hermes-skill-sync.service` and compare both copies before reconciling.
