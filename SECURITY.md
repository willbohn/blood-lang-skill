# Security policy

Report a security concern privately to [github@willbohn.com](mailto:github@willbohn.com) with the subject `blood-lang-skill security`. Do not put sensitive details in an issue, pull request, discussion, or CI log.

## What to send

- The affected guide revision, example, or workflow and your operating system.
- The Blood version, if relevant, and the smallest safe reproduction using synthetic data.
- What you expected, what happened, and what data or permissions were at risk.

Omit credentials, private code, personal data, and raw agent transcripts. If a secret was exposed, revoke or rotate it first. If the report needs sensitive attachments, ask for a secure transfer method before sending them.

## Scope and response

This project maintains the guide, examples, replay instructions, and CI on `main`. Historical comparisons document earlier behavior. They are not maintained releases. Please report concerns even if you are unsure which component caused the problem.

The maintainer will assess the impact, check the affected revision, and coordinate a fix and disclosure privately. For a problem confined to an external tool, follow that project's security policy. Do not forward a confidential report without permission.

## Running examples

Review downloaded instructions before executing them. Verify the compiler archive against the pinned digest and keep its matching `std-store`. Use disposable workspaces without credentials or personal files. The hello and language replays isolate the compiler with Bubblewrap. Reading the guide does not sandbox other commands or grant an agent permission to run them.
