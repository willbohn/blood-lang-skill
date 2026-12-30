# Maintaining blood-lang

`SKILL.md` and `references/` on `main` are the reference copies. Follow the [update process](README.md#updating-the-guide), [contribution and AI policy](CONTRIBUTING.md), and [security policy](SECURITY.md). Preserve local changes when reconciling the installed skill.

From the repository root, run the [offline checks](CONTRIBUTING.md#check-a-change) before committing. To compare with the default Hermes installation, run `cmp SKILL.md ~/.hermes/skills/software-development/blood-lang/SKILL.md` and `diff -qr references ~/.hermes/skills/software-development/blood-lang/references`. Exit status 0 means identical files, not validated Blood behavior.

Run the [latest release check](README.md#updating-the-guide) before refreshing
this guide or starting a new standalone project. Verify the latest published
compiler and affected examples before adopting it. A new release is not
permission to change an existing project.

For existing work, respect the active workspace or standalone package pin,
even for a new film in a tagged Bloodshot workspace. Recover missing pins
[from evidence](references/toolchain.md#choose-the-compiler) or stop and ask.
Only [upgrade on request](references/toolchain.md#upgrade-an-existing-project),
in a disposable copy with the original pin. Preserve the old toolchain,
source, lock and data. Use isolated stores and prove rollback.

For `examples/hello/`, run the [isolated replay](references/toolchain.md#replay-on-arch-linux) from the repository root. It checks, lints, tests, builds and runs a scratch copy. For `examples/language/`, follow it with the [language replay](examples/language/README.md). Require the named diagnostic at the expected location and fresh tests after repair. These are local checks. [Opengrep](https://github.com/opengrep/opengrep/tree/7580313bd51afb834f92285029960db7b6d692e6/languages) has no Blood parser, so no Opengrep job applies.

For `examples/media/render_sample.py`, run `ruff check` and `pyright` from `examples/media/` and render once with the [media README](examples/media/README.md) command. For the offline test scripts, run Ruff and Pyright on the changed files and follow the [rewrite replay](tests/upgrade.md) or [accounting rehearsal](tests/real-work.md). None of these scripts is installed with the skill.

Research is passive. Do not contact Blood's developers: no issues, comments, discussions, replies, mentions or DMs. For developer intent, read public X posts and replies from @anomalyco and Anomaly staff, such as @kitlangton, @thdxr, @ryanvogel, @rekram11 and @simonklee. Confirm affiliation on X or GitHub before adding a name. @blood_lang links to blood-lang.org but shows no affiliation badge, so label its posts as the language account's, not as staff statements. Treat a post as commentary until a release or merged source confirms it. Unanswered questions stay open in the evidence record.
