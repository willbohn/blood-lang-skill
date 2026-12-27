# Maintaining blood-lang

`SKILL.md` and `references/` on `main` are the reference copies. Follow the [update process](README.md#updating-the-guide), [contribution and AI policy](CONTRIBUTING.md), and [security policy](SECURITY.md). Preserve local changes when reconciling the installed skill.

From the repository root, run the [offline checks](CONTRIBUTING.md#check-a-change) before committing. To compare with the default Hermes installation, run `cmp SKILL.md ~/.hermes/skills/software-development/blood-lang/SKILL.md` and `diff -qr references ~/.hermes/skills/software-development/blood-lang/references`. Exit status 0 means identical files, not validated Blood behavior.

Run the [latest release check](README.md#updating-the-guide) before Blood work. If the pin is stale, update the examples and guidance against the new release first. Keep older versions only for historical evidence and explicit comparisons.

For `examples/hello/`, run the [isolated replay](references/toolchain.md#replay-on-arch-linux) from the repository root. It checks, lints, tests, builds and runs a scratch copy. For `examples/language/`, follow it with the [language replay](examples/language/README.md). Require the named diagnostic at the expected location and fresh tests after repair. These are local checks. [Opengrep](https://github.com/opengrep/opengrep/tree/7580313bd51afb834f92285029960db7b6d692e6/languages) has no Blood parser, so no Opengrep job applies.

`examples/media/render_sample.py` is the only Python. After changing it, run `ruff check` and `pyright` from `examples/media/` and render once with the [media README](examples/media/README.md) command. It is not installed with the skill.

Research is passive. Do not contact Blood's developers: no issues, comments, discussions, replies, mentions or DMs. For developer intent, read public X posts and replies from @anomalyco and Anomaly staff, such as @kitlangton, @thdxr, @ryanvogel, @rekram11 and @simonklee. Confirm affiliation on X or GitHub before adding a name. @blood_lang links to blood-lang.org but shows no affiliation badge, so label its posts as the language account's, not as staff statements. Treat a post as commentary until a release or merged source confirms it. Unanswered questions stay open in the evidence record.
