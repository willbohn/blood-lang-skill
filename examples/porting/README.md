# Replay the native porting trial

This trial compares trusted synthetic JavaScript functions with hand-written Blood ports. It uses the **GitHub preview of Blood Anything 0.1.4** and **Blood 0.0.22 on PATH**, not the npm 0.1.3 planner or the preview's built-in 0.0.19 installer. Run from the repository root on Arch Linux x86-64 with Bash, curl, tar, sha256sum, Node, npm, Clang, jq, and Bubblewrap with user namespaces enabled.

## Prepare the tools

The [preview tag](https://github.com/vincentkoc/blood-anything/tree/92617a28f821b063fbd22bba974abef9116cff23) lists 0.0.22 in `cli/toolchain/release.mjs`. The archive digests below matched both GitHub release asset metadata and the published checksum lists. Fetch only these public artifacts and the npm tarballs named in the source release's integrity-pinned lockfile. No credentials, global install, or third-party skill setup are needed.

```bash
set -euo pipefail
scratch=$(mktemp -d "${TMPDIR:-/tmp}/blood-port-tools.XXXXXXXX")
printf 'Private tool scratch: %s\n' "$scratch"
mkdir "$scratch"/{cli,compiler,fetch-home,npm-cache}
(
cd "$scratch"
get() { env -i PATH=/usr/bin HOME="$PWD/fetch-home" curl -qfsSL --proto '=https' -O "$1"; }
a=https://github.com/vincentkoc/blood-anything/releases/download/v0.1.4
b=https://github.com/anomalyco/blood/releases/download/v0.0.22
get "$a/vincentkoc-blood-anything-0.1.4.tgz"
get "$a/blood-anything-0.1.4-source.tar.gz"
get "$b/blood-0.0.22-linux-x86_64.tar.gz"
printf '%s\n' \
    'a874cc9a5041710899299215da0c39ca92d678fcc2c6497f851bd3ea4881e970  vincentkoc-blood-anything-0.1.4.tgz' \
    '74d8e339707bf1c087ab344b5c1e7749d0e9dc6e6a2d8493f9524030460f80a5  blood-anything-0.1.4-source.tar.gz' \
    'f2189452575967f00d754e8a9c67dc6a915f9d8e8110b65514dcf52547e20b7b  blood-0.0.22-linux-x86_64.tar.gz' \
    | sha256sum -c
tar --no-same-owner --no-same-permissions --strip-components=1 -xf vincentkoc-blood-anything-0.1.4.tgz -C cli
tar --no-same-owner --no-same-permissions --strip-components=1 -xf blood-anything-0.1.4-source.tar.gz \
    -C cli blood-anything-0.1.4/package-lock.json
tar --no-same-owner --no-same-permissions -xf blood-0.0.22-linux-x86_64.tar.gz -C compiler blood blood-dev std-store
printf '%s\n' 'bc69fec29ec843b072f93ab5f2db7457f2dccc676a95b2c55ff9c5618847215f  cli/package-lock.json' \
    | sha256sum -c
jq -er '.packages[] | .resolved // empty' cli/package-lock.json > npm-urls.txt
flags=(--allow-remote=all --ignore-scripts --no-audit --no-fund)
while IFS= read -r url; do
    case "$url" in https://registry.npmjs.org/*) ;; *) exit 2 ;; esac
    env -i PATH=/usr/bin HOME="$PWD/fetch-home" npm cache add "$url" "${flags[@]}" \
        --cache "$PWD/npm-cache" --userconfig "$PWD/fetch-home/user.npmrc" \
        --globalconfig "$PWD/fetch-home/global.npmrc"
done < npm-urls.txt
bwrap --unshare-all --die-with-parent --clearenv \
    --ro-bind /usr /usr --symlink usr/bin /bin --symlink usr/lib /lib --symlink usr/lib /lib64 \
    --dev /dev --proc /proc --tmpfs /tmp --dir /home \
    --bind "$PWD/cli" /cli --bind "$PWD/npm-cache" /npm-cache \
    --setenv PATH /usr/bin --setenv HOME /home --setenv LC_ALL C --chdir /cli \
    /usr/bin/npm ci --offline --cache /npm-cache --omit=dev "${flags[@]}" \
    --userconfig /home/user.npmrc --globalconfig /home/global.npmrc
)
bash examples/porting/replay.sh "$scratch/cli" "$scratch/compiler"
```

The replay starts a fresh Bubblewrap sandbox with an empty home, loopback only, and read-only tool and fixture mounts. It does not mount the checkout. It prints a second scratch path with the JSON receipts. Keep these local. Discard both scratch directories after inspection.

## Fixture contracts

- **Shipping.** Use signed 32-bit integer cents and a boolean membership flag. Return zero for members or subtotals of at least 5000 cents, otherwise 795. No rounding, text, or exception semantics apply. The [six recorded inputs](shipping-cases.json) cover 4999, 5000, and 5001 cents for both membership states.
- **Locker.** Use signed 32-bit integer hours and a UTF-8 tier string without NULs. Accept 0–48 hours. Charge 180 cents per started four-hour block for `standard` or 90 cents for `réduit`. Round hours up to whole blocks before multiplying. Tier names are exact and case-sensitive, with no trimming or Unicode normalization. Return `-1` for invalid hours or unknown tiers rather than throwing. The [12 recorded inputs](locker-cases.json) include decomposed text, a different case, and trailing whitespace.

## Observed results

**Executed 2026-12-26 UTC.** Arch Linux x86-64, kernel `7.3.10-arch1-1`, glibc 2.44, Node 26.15.1, npm 12.2.3, Clang 23.1.7, Bubblewrap 0.13.1, and jq 1.8.2. `blood --version` reported `blood 0.0.22 (#22a8a91f, store vintage #97d9c993)`. `doctor --language javascript --build --json` exited 0 with three source driver calls, one native smoke test and two native calls passing. `verifier --json` reported `c04350178c8eca90a229b84b7425980a9c039eda0ff4cfab58b99e0a4c202ead`.

| Command or check | Shipping | Independent locker |
| --- | --- | --- |
| `bridge --port` then `record` | Exit 0, six JavaScript answers | Exit 0, 12 JavaScript answers |
| `gate --seed 42 --count 50`, known-good | Exit 0, 106/106 | Exit 0, 112/112 |
| `diff`, deliberate error | Exit 1, 5/6. `>` rejected `[5000,false]`: expected 0, native 795. | Exit 1, 9/12. Rounding down rejected `[1,"standard"]`: expected 180, native 0. |
| `gate --seed 42 --count 50`, deliberate error | Exit 1, 105/106, same first mismatch | Exit 1, 106/112, same first mismatch |
| `shrink --budget 32` | Exit 0, reproduced after 14 reduction attempts, no smaller witness found | Exit 0, reproduced after 16 reduction attempts, no smaller witness found |
| `gate --seed 42 --count 50`, restored port | Exit 0, 106/106 | Exit 0, 112/112 |

For each good and repaired port, `call` exited 0 and returned the full ordered vector from the native runner. Both vectors also matched the JavaScript recordings and the replay's literal expectations.

| Fixture | JavaScript recording | Native runner, good and repaired |
| --- | --- | --- |
| Shipping | `[795,0,0,0,0,0]` | `[795,0,0,0,0,0]` |
| Locker | `[0,180,180,360,180,1080,-1,-1,-1,-1,-1,-1]` | `[0,180,180,360,180,1080,-1,-1,-1,-1,-1,-1]` |

Each gate included 50 fresh and 50 nearby inputs in addition to the recorded rows. An exit 1 with the exact return-value mismatch proves the broken candidate ran. Exit 2 or a build failure would not count. The replay does not test automatic translation or establish behavior beyond these samples.
