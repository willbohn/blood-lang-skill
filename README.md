# Blood Lang Skill

Start with [the Blood guide](SKILL.md) or ask Hermes to use `blood-lang`. This private project tracks what we learn from the [upstream repository](https://github.com/anomalyco/blood) and [language examples](https://blood-lang.org/).

Use the [latest published Blood release](https://github.com/anomalyco/blood/releases/latest). The [toolchain guide](references/toolchain.md) and [hello](examples/hello/) pin Blood 0.0.23 on Linux x86-64. The replay breaks and repairs a copy of the package, leaving the checkout untouched.

Use the [language guide](references/language.md) to distinguish a live borrow from a use after move, or a bad literal from invalid runtime input. [Replay the ten repairs](examples/language/README.md) with the archive from hello.

The [source baseline](references/sources.md) compares the 0.1.0 guide with upstream documentation, code and site examples. The local exercises test selected rules, not the site's full examples or benchmarks. The [CLI results](references/cli.md) cover five tool pairs on Linux. [Replay the cases](examples/cli/README.md) before replacing a command.

See the [development roadmap](ROADMAP.md) for the next task and acceptance criteria.

## Updating the guide

Before new work, check the release from the repository root:

```bash
curl -qfsS --retry 2 --max-time 20 https://api.github.com/repos/anomalyco/blood/releases/latest | ruby ci/release.rb
```

GitHub Actions runs this check every six hours, on pull requests to `main` and on pushes to `main`. It fails on a stale pin or mismatched Linux archive digest. It never installs or promotes an untested compiler. If the lookup fails, report that freshness is unknown.

When Blood ships, read `UPGRADE.md`, the tagged guide and `skills/blood` at that release. Check changed idioms and APIs against source. Update the [manifest](examples/hello/package.blood), both replays, the guide and affected references together. Verify the archive against the release checksums. Run hello, the ten repairs and the [upgrade and rollback checks](tests/upgrade.md) with the new version against the previous pin. Record the revision, commands, outcomes and any blockers before calling it supported. Keep old results dated and separate from current instructions. Never fall back to an older compiler for [optional media](ROADMAP.md#optional-media-track) or [porting](PORTING.md) without explicitly identifying a compatibility test.

Use a pull request to update [SKILL.md](SKILL.md), affected references and the [changelog](CHANGELOG.md). GitHub Actions checks the installable guide, local links and reference index. It does not prove language behavior or replace the roadmap reviews.

The maintainer device shares local edits immediately. Only locally generated learning proposals limited to `SKILL.md` and indexed Markdown references qualify for automatic merging after CI and automated review of the same revision. Other PRs follow the normal review process. The device updates clean `main` checkouts and the shared installation separately. It never switches branches or discards edits. If blocked, inspect `journalctl --user -u hermes-skill-sync.service` and compare both copies before reconciling.
