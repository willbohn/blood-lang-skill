# Maintaining blood-lang

`SKILL.md` and `references/` on `main` are the reference copies. Follow the [update process](README.md#updating-the-guide). Preserve local changes when reconciling the installed skill.

From the repository root, run `git diff --cached --check` before committing. To compare with the default Hermes installation, run `cmp SKILL.md ~/.hermes/skills/software-development/blood-lang/SKILL.md` and `diff -qr references ~/.hermes/skills/software-development/blood-lang/references`. Exit status 0 means identical files, not validated Blood behavior.

This repository contains only Markdown. No build or source-code scanning job applies yet.
