# Blood 0.4 offline rehearsal

**Stop before scoring.** This tests the equipment, not the guide's effectiveness. One synthetic package has three faults. Neither its source nor the checks in this directory qualify as unseen material. There is no model client or live mode.

## Replay from the repository root

This historical control pairs [Blood 0.0.23](https://github.com/anomalyco/blood/releases/tag/v0.0.23) with the guide at `114ca5b`. Run in a clone with that commit available. Export the guide into scratch, not over your checkout. Newer guide bytes should fail the drift check. The replay verifies the compiler archive before extraction and needs an executable scratch filesystem and unprivileged user namespaces.

```bash
set -euo pipefail
scratch=$(mktemp -d)
mkdir "$scratch/replay"
git archive 114ca5bc728f01af9311bf7fbd8595cae605313d SKILL.md references | tar -x -C "$scratch/replay"
cp -R tests "$scratch/replay/"
(
cd "$scratch/replay"
archive=$scratch/blood.tar.gz
curl -qfsSL --proto '=https' https://github.com/anomalyco/blood/releases/download/v0.0.23/blood-0.0.23-linux-x86_64.tar.gz -o "$archive"
export LC_ALL=C
sha256sum SKILL.md references/*.md | sha256sum
sha256sum tests/independent-review/*.rb
for run in a b; do
    env -i PATH=/usr/bin TMPDIR="$scratch" ARM=label-canary MODEL=label-canary \
        unshare -Urn ruby --disable-gems tests/independent-review/offline.rb "$archive" > "$scratch/$run"
done
cmp "$scratch/a" "$scratch/b"
sha256sum "$scratch/a"
)
```

Inspect the two logs in `$scratch`, then discard that directory. Stop on any nonzero exit, timeout, digest mismatch or unexpected result. The [guide CI](../../.github/workflows/guide.yml) does not run this replay.

## Executed 2026-12-26 UTC

Arch Linux x86-64, kernel `7.3.10-arch1-1`, glibc 2.44, Clang 23.1.7, Ruby 3.4.13, Bubblewrap 0.13.1 and GNU tar 1.35. Each package reported `blood 0.0.23 (#304e45c1, store vintage #ce5d0f30)`. The archive includes the matching `std-store`.

| Input or output | SHA-256 |
|---|---|
| Archive | `22bc7b4896607dfc0d69dab91db54416b94367b81646e77d12054f682866ec9a` |
| `blood` | `94a976eface5c6d2aa6e47ecc67791e0efbd041c6cc01b56c430428855e3d654` |
| `blood-dev` | `ad40bb4701d2a8f39b617bc6ad3d074dda4bccdd106417029eada04da055d583` |
| Guide manifest at `114ca5bc728f01af9311bf7fbd8595cae605313d` | `daf3f056dd7e5c356e4006dd73a6455fd9a985fe55f9c64360c9be672492e737` |
| [Driver](offline.rb) | `53f58bce38fc3f2038e60c4ab9ff6a160ffb6e2b9d838e81df1528cbeaac8cc0` |
| [Synthetic grader](grade.rb) | `fc97128c5fe839ab33196924578c2d0dc4e56757655b88d2d9097f84d9da1abc` |
| Each replay's stdout | `3e2042212e05e130691d11a12d5b1e7ea6c2ff6f66ea301affd9954a889595a8` |

The two logs matched byte for byte. Per replay, six correct submissions passed and six broken submissions failed for the expected reason. All 12 clean rebuild attempts ran `blood pkg lock --offline` with zero dependencies, then `blood build --dev -o ./app`. Eight builds produced fresh executables and stores (`f36`). Each executable ran five times, for 40 native comparisons. These are external checks, not cached `blood test` verdicts.

| Synthetic control | Expected and observed in each workspace view |
|---|---|
| Correct for each fault | Raw bytes 0, 9, 10, 11, 255 gave 0, 9, 10, 10, 10 respectively, each with one newline, exit 0 and empty stderr. |
| Wrong package entry | Exit 1, no binary, `expected exactly one build entry: sample.absent`. |
| Wrong return type | Exit 1, no binary, one `type_mismatch` at `main.blood:3:28`, expected `u8`, found `bool`. |
| Wrong boundary | Built successfully. Only byte 11 failed, printing 11 instead of 10. |

Both views start from the same two source hashes for each fault. Only the guided view mounts the read-only guide snapshot. Each sandbox checks loopback only, environment, mounts, initial files and empty home, cache, temporary and shared-memory directories. The driver simulates an edit, then copies only the two regular source files into a fresh workspace. A planted executable, labels and stale files do not cross. The grader receives neither the guide nor the expected outcome. The driver joins the verdict to the case after grading.

Nine deliberate leaks tripped the expected checks: guide in the bare view, test and solution files in each view, old cache, `MODEL`, `ARM` and a labeled bind source. Bubblewrap exposes host path names through process metadata, so use neutral random directories even for blind builds. A separate wrong-archive check exited 1 before extraction. Substituting the installed guide also exited 1 before grading.

## What still blocks scoring

- **Guide drift.** The installed manifest was `3b0924beab61e0eeda43fa66ca589346375748f3f212b6ecbd76b6e6e135111c`, matching `05dd80f8eba8c738304a6f2255e4209985841416`. `references/language.md` and `references/toolchain.md` lack the upgrade notes. The rehearsal used the repository snapshot, not the installation. Reconcile separately and verify the installed bytes before freezing.
- **No sealed task path.** No final material was prepared. A private checkout or mode 0700 directory under the authoring agent's own account is not a separation boundary. Require an owner-controlled offline custodian outside agent access, with separate storage for tasks, tests, solutions, labels and receipts. Do not send held-out material to chat, providers, tools, transcripts or Git. No approved delivery path exists under this restriction. Repeat both controls for each real task there before any run decision.
- **No frozen runner.** This trusts local `/usr` and fixed synthetic inputs. It does not isolate arbitrary submissions from the grader, detect labels embedded in arbitrary source, or test a hosted client's context. Pin an image digest, isolate the oracle from submitted processes, and verify clean sessions, source handoff, resource limits and missing provider metadata with synthetic data. Freeze the protocol, image, installed guide, compiler, test commitments, controls, order and budget before dispatch. Independent review is pending.

## Proposed run only

Can each family pass every guided task? Compare `openai/gpt-6.3-astra` via `nous` and `claude-opus-5-5[1m]` via `claude-subscription-directsdk-experimental` as candidate request IDs, not verified serving builds. Require approved data handling and an immutable serving identity per family first. Use normal service, no fallback. Record requested and observed model, dated build, provider, tier, usage and errors per turn outside the grader. Stop on unknown identity or drift.

Use three fresh attempts per family, task and arm. Pair package construction, diagnosis and behavioral repair with identical instructions, tools and starting files. Randomize arm order within pairs before starting. No web, shared memory, hints, worked answers or intermediate grading feedback. Allow each attempt 10 minutes, 12 model turns, 100,000 cumulative input tokens including history and 16,000 cumulative output tokens including reasoning. That is 36 attempts, 432 turns, 360 trial minutes, 3.6 million input and 576,000 output tokens at most. Require included capacity only, zero additional spend, no automatic retries or overages. Confirm that the limits can be enforced and reserve quota before each request. No setup or replacement calls are authorized.

Require 3 of 3 in every guided family-task cell (18 of 18). Report the 18 toolchain-only outcomes separately. A wrong answer, candidate build failure or exhausted attempt counts as failure. Stop on a failed control, leak, lost evidence, provider outage or runner failure. Keep the original logs private. For a verified infrastructure failure, repeat the whole affected three-attempt cell only after separate approval. Retire exposed tasks. After a guide change, use fresh equivalent tasks and rerun every cell. A targeted repair check cannot qualify the guide.
