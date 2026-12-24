# Maintaining blood-lang

`SKILL.md` and `references/` on `main` are the reference copies. Follow the [update process](README.md#updating-the-guide). Preserve local changes when reconciling the installed skill.

From the repository root, run `git diff --cached --check` before committing. To compare with the default Hermes installation, run `cmp SKILL.md ~/.hermes/skills/software-development/blood-lang/SKILL.md` and `diff -qr references ~/.hermes/skills/software-development/blood-lang/references`. Exit status 0 means identical files, not validated Blood behavior.

For `examples/hello/`, run the [isolated replay](references/toolchain.md#replay-on-arch-linux) from the repository root. It checks, lints, tests, builds and runs a scratch copy with Blood 0.0.22. Require the named diagnostic and a fresh test after repair. These are local checks. [Opengrep](https://github.com/opengrep/opengrep/tree/7580313bd51afb834f92285029960db7b6d692e6/languages) has no Blood parser, so no Opengrep job applies.
