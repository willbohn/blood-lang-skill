# Contributing to Blood Lang Skill

You can use the whole guide without contributing, signing up for anything, or sharing your work. If your employer owns what you write, keep it private unless you have permission to submit it.

## What helps

A short example that fails for the right reason is particularly useful. A clearer explanation, a broken link, or a result from another platform helps too. Search [issues](https://github.com/willbohn/blood-lang-skill/issues) and [pull requests](https://github.com/willbohn/blood-lang-skill/pulls) first. Discuss large changes here before building them.

For an ordinary guide or example bug, use the [bug report template](.github/ISSUE_TEMPLATE/bug_report.md). Include the guide revision, OS, tool versions, a minimal example, and expected and actual output. For a compiler refusal, include the diagnostic name and first source location. Remove private details before filing. [Report security concerns privately](SECURITY.md).

## Check a change

1. Start a branch from current `main`. Keep one purpose per pull request. Read [AGENTS.md](AGENTS.md) for repository conventions.
2. Check the [latest Blood release](README.md#updating-the-guide). Cite the release or source revision. Label what you read separately from what you ran. Research is passive: don't contact upstream developers on this project's behalf.
3. Update affected instructions and add user-visible changes under **Unreleased** in [CHANGELOG.md](CHANGELOG.md). Keep links inside the installed skill usable without the repository.
4. From the repository root, run the offline checks below with Ruby, Minitest and ShellCheck. Stage only the intended files before the whitespace check.

```sh
ruby ci/guide.rb
ruby ci/release.rb --offline
ruby tests/releases.rb
ruby tests/maintenance.rb
shellcheck ci/trial.sh ci/maintenance-gate.sh
git diff --cached --check
```

Use the smallest replay that covers the change:

| Change | Evidence to include |
| --- | --- |
| Package or language | [Hello](examples/hello/README.md), then [ten repairs](examples/language/README.md) on a supported host. Check fresh execution counts, not just the exit code. |
| Compiler upgrade | [Upgrade and rollback](tests/upgrade.md) with verified archives, isolated stores, and native results. |
| CLI comparison | [Identical inputs](examples/cli/README.md), versions, stdout, stderr, and exit status. |
| Demo renderer | Follow the [media instructions](examples/media/README.md) and [local checks](AGENTS.md). Keep rendered files out of Git. |

## Rights and AI assistance

Submit only work you have the right to share under the [MIT license](LICENSE). Credit sources and retain required notices. If rights are unclear, link to the original instead of copying it.

AI assistance is welcome. Read and understand the whole change before requesting review. Be ready to explain it, reproduce the results, and fix mistakes. In the PR, name the tools you used, what they did, and what you personally reviewed and tested. Disclose substantial generated analysis in issues or reviews too. Never send confidential material to an AI service or post raw transcripts.

Don't automate submissions without maintainer permission or mass-submit fixes to newcomer issues. Tool use alone is not grounds for rejection. Reviewers judge the work and its evidence, not an AI detector.

For [maintainer-authorized release updates](ci/maintenance.md#deliver-an-approved-update), independent agent review replaces the manual handoff. The PR must identify automated work and review. All branch protections still apply. This exception does not authorize other automated submissions.

## Review and conduct

Explain why the change helps, how to reproduce it, and what remains untested. A failing example should fail before the fix and pass afterward. Do not weaken the test to make it pass.

The **Validate Blood guide** job checks the installable file layout, guide metadata, links within the skill, and active replay pins against [the reviewed baseline](ci/releases.json). The [scheduled checks](README.md#updating-the-guide) look for upstream releases and changed assets separately. Neither runs Blood or establishes correctness, rights, or human understanding. Maintainers review those separately. Resolve discussions and wait for passing checks on the latest revision before merge.

Critique the change, not the person. Give specific feedback and a way to correct mistakes. Maintainers may close spam or restrict harassment and repeated unsafe behavior. Report conduct concerns privately to [github@willbohn.com](mailto:github@willbohn.com).
