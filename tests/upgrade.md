# Blood upgrades and rollback

## Blood 0.0.28 to 0.0.30

**Verified on Arch Linux x86-64, 2027-01-02 UTC.** Blood [0.0.29](https://github.com/anomalyco/blood/releases/tag/v0.0.29) was verified as an intermediate compiler and superseded by [0.0.30](https://github.com/anomalyco/blood/releases/tag/v0.0.30) for new standalone projects. The [0.0.29 API diff](https://github.com/anomalyco/blood/releases/download/v0.0.29/api-diff.txt) lists 193 removals, 182 changes and 545 additions; the [0.0.30 diff](https://github.com/anomalyco/blood/releases/download/v0.0.30/api-diff.txt) lists no signature changes relative to 0.0.29. Read both migration notes before moving a real package.

The isolated [replay](#replay) exercised 0.0.28 (`f47`), 0.0.29 (`f52`), 0.0.30 (`f52`) and a fresh 0.0.28 rollback (`f47`). All three Linux compiler archives matched the published checksums and asset digests. Each pass ran two hello and 33 language tests (140 fresh executions total) and checked all ten refusal and repair pairs. Native dev/release traces, conditional writes and uncaught failure matched. Rollback reproduced the original probe output; the two `f52` passes used separate stores.

In a disposable Git copy of the original 0.0.28 hello, the 0.0.30 toolchain's offline dependency update reported unchanged. Preview and apply changed only the toolchain pin, without notes. A second preview reported zero files; fresh check, lint, one test and the native greeting passed without the override. No external dependencies or user data were migrated. [Bloodshot](../references/bloodshot.md#compiler-compatibility) was a separate pin-only compatibility probe, not a source migration.

## Blood 0.0.26 to 0.0.28

**Verified on Arch Linux x86-64, 2026-12-30 UTC.** The [0.0.27 release](https://github.com/anomalyco/blood/releases/tag/v0.0.27) introduced cache format 47 and explicit root grant origins. It was superseded as the standalone target by [0.0.28](https://github.com/anomalyco/blood/releases/tag/v0.0.28), which kept that format. All three Linux archives matched the published checksums and asset digests.

The [replay](#replay) checked 0.0.26 (`f43`), 0.0.27 (`f47`), 0.0.28 (`f47`) and a fresh 0.0.26 rollback (`f43`). To repeat it, substitute these versions in the corresponding download and trial loops below. Each pass ran two hello and 33 language tests (140 fresh executions total), with all ten refusal and repair pairs. Native dev/release pair traces, conditional writes and the uncaught failure matched; rollback reproduced the baseline. The two `f47` runs used separate stores.

Separately, the 0.0.28 bundled rewrite on the original 0.0.26 hello package reported an unchanged offline dependency update. Preview and apply changed only the pin, without notes. A second preview reported no edits; check, lint, one more fresh test and the native greeting passed. This control does not migrate grants, native archives or a Bloodshot workspace.

## Blood 0.0.25 to 0.0.26

**Verified on Arch x86-64, 2026-12-29 UTC.** The
[0.0.25 patch](https://github.com/anomalyco/blood/releases/tag/v0.0.25) is the
baseline for the
[0.0.26 migration](https://github.com/anomalyco/blood/releases/tag/v0.0.26).
Both Linux archives matched the asset digests and published checksums. The
[replay](#replay) used separate stores (`f37`, `f43`, `f37`). Each pass ran two
hello tests and 33 language tests, including all ten refusal and repair pairs.
The native pair traces, conditional writes and uncaught failure matched. The
rollback report matched the baseline byte for byte.

**Test the rewrite separately.** A compatible package can pass after a pin
change without exercising any migration rule. Follow the
[upgrade workflow](../references/toolchain.md#upgrade-an-existing-project) with
the target archive's `share/migrations` intact. For hello, the preview changed
only the pin. For a byte encoder, the rewrite changed two advice types and the
pin, but left a note about `std.bytes.Writer.new`. A second preview found no
more edits. Check and build still failed with `unbound_name` at
`main.blood:20:13`. Replacing the removed writer with a vector restored all
five native cases. A scripted repair proves this control, not model
performance.

The [development assignments](real-work.md) compare time and cost per verified
delivery. Keep these public examples out of scored trials.

### Run the encoder migration

For this historical fixture, use `0.0.25 0.0.26` in the download loop in
[Replay](#replay). Then run this from the checkout root as a normal user with
Git, Python 3.14 and Bubblewrap on Arch x86-64:

```bash
/usr/bin/python3 -IBS tests/upgrade/rewrite/replay.py \
  "$scratch/blood-0.0.25-linux-x86_64.tar.gz" \
  "$scratch/blood-0.0.26-linux-x86_64.tar.gz"
```

The runner checks both archive digests, then uses a disposable Git repository
for the apply step. It never mounts the checkout. Expect a refusal for the
removed writer before the fixture-specific repair. Two fresh tests and five
native inputs must pass in each of the old, repaired and rollback phases.
No external dependencies, installed compiler, model or host upgrade are needed.

## Blood 0.0.23 to 0.0.24

**Verified 2026-12-26 UTC.** On the Arch host below, `ruby ci/maintenance.rb --manual` with a fresh private state directory detected [0.0.24](https://github.com/anomalyco/blood/releases/tag/v0.0.24) against the 0.0.23 inventory. The Linux archives matched both GitHub and `SHA256SUMS.txt`. See the [current digest and migration steps](../references/toolchain.md) and the 0.0.23 digest below. The package needed only a pin change. The driver now prints `blood 0.0.24 (store vintage #e480e909)` without the older build hash.

Each of the three passes used fresh offline sandboxes. The workspace store changed from `f36` to `f37` and back. Hello passed twice and the language package passed three tests eleven times per pass, 105 fresh executions in all. All refusal locations below held. Both native pair builds gave the expected trace and writes. Both conditional mutations were refused at 9:14, both repairs preserved the writes, and the uncaught error printed `blood failure: hello.Closed` with exit 1. The rollback logs for all three tasks matched the first pass byte for byte. [Bloodshot](../references/bloodshot.md) needed separate repairs.

To repeat this comparison with the blocks below, use `0.0.23 0.0.24` for the download loop and `0.0.23 0.0.24 0.0.23` for the trial loop. For the older comparison use `0.0.22 0.0.23` and `0.0.22 0.0.23 0.0.22`. The manual watcher does not replay a release already in the inventory.

## Blood 0.0.22 to 0.0.23

**Historical comparison.** Both releases passed the existing exercises, but 0.0.22 emitted extra pairs and silently lost vector writes. We selected 0.0.23. The [manifest](../examples/hello/package.blood) now tracks the latest release. Only scratch copies use the old pin.

## Migration and isolation

**Documented.** Read the [0.0.23 upgrade notes](https://github.com/anomalyco/blood/releases/download/v0.0.23/UPGRADE.md) before replay. The minimum checkout pin rose to 0.0.23 and the cache format changed from 34 to 36. Removing `.blood` no longer clears the workspace store. The examples have no Git dependencies to fetch. Neither replay nor the guide CI caches `.blood` or parses uncaught payloads. The replays match compiler refusals, not program failures.

**Executed 2026-12-26 UTC.** Arch Linux x86-64, kernel `7.3.10-arch1-1`, AMD Ryzen AI 9 HX 370, glibc 2.44, Clang 23.1.7, Bash 5.3.20, Bubblewrap 0.13.1, GNU sed 4.10, curl 8.24.0, tar 1.35 and coreutils 9.12. The SHA-256 pins in the [replay](#replay) matched both GitHub asset digests and `SHA256SUMS.txt` (`sha256sum --ignore-missing -c SHA256SUMS.txt` in each download directory).

| Release and build revision | `blood --version` in each package | Observed workspace store |
|---|---|---|
| [0.0.22](https://github.com/anomalyco/blood/releases/tag/v0.0.22) · [0d07ddc](https://github.com/anomalyco/blood/tree/0d07ddcf89721ce27cff19f8a346029fc0f28937) | `blood 0.0.22 (#22a8a91f, store vintage #97d9c993)` | `.blood/store-main` |
| [0.0.23](https://github.com/anomalyco/blood/releases/tag/v0.0.23) · [f3fc22c](https://github.com/anomalyco/blood/tree/f3fc22cb0beab5bef698feaf274a7d472deb61af) | `blood 0.0.23 (#304e45c1, store vintage #ce5d0f30)` | `/work/cache/v1/ws/<key>/f36`, no `.blood` |

Each pass extracted its own read-only compiler and matching `std-store`. Each task got an empty home, cache and package directory. No host checkout, network, `BLOOD_DB` or `BLOOD_TOOLCHAIN` override was available inside Bubblewrap. `blood pkg lock --offline` reported zero verified dependencies.

The [uncaught error](upgrade/uncaught.blood) built on both releases. `./uncaught` exited 1 with empty stdout. Stderr changed from `blood failure: { code: 7 }` to `blood failure: hello.Closed`, each with one newline, as documented. Handle the typed error in the program if a caller needs the code.

## Hello and ten repairs

**Executed.** Per pass, `blood check` and `blood lint` succeeded before and after each repair, with zero findings. With `BLOOD_NO_VERDICT_CACHE=1`, hello executed and passed one test twice. The language package executed and passed three tests initially and after each of ten repairs. That is 35 fresh executions per pass, none failed, skipped or refused. These counts exclude the native probes below.

On both releases, the initial and repaired binaries and `blood run` printed “Hello, Blood!” with one newline. The broken build exited 1 with `type_mismatch` at `main.blood:5:5`, no stdout and no executable. The `months` binary mapped raw bytes 0, 1, 12 and 13 to `None`, `Some(1) Q1`, `Some(12) Q4` and `None` respectively.

Each broken language check exited 1 with empty stdout and one refusal. Both releases matched these expected primary spans in `main.blood`.

| Edit | Diagnostic | Line:column |
|---|---|---|
| Omit colon | `syntax_error` | 4:21 |
| Drop `: Eq` | `trait_impl` | 6:39 |
| Omit `.None` | `non_exhaustive_match` | 9:5 |
| Pass 13 | `contract_violation_static` | 19:36 |
| Pass unchecked byte | `type_mismatch` | 25:21 |
| Read transferred `name` | `use_after_move` | 39:16 |
| Move `left` before last read | `live_view` naming `left` | 49:23 |
| Move `right` before last read | `live_view` naming `right` | 49:23 |
| Remove `fails` | `unhandled_failure` | 58:16 |
| Remove `needs` | `service_wiring` | 59:5 |

The first candidate replay stopped at 6:39. The generic message “no impl of the required trait for `T`” now names `std.Eq`. The active replay expects the new wording. Only the historical 0.0.22 scratch matcher restores the old detail. The literal refusal also explains that 13 exceeds 12. The wrong diagnostic, column and primary file controls still failed to match, as required.

## Growing pair loops

**Executed.** [The fixture](upgrade/pairs.blood) carries `i` across rounds. After each round `i` should equal the old bound, even when the last inner loop is empty. The trace appends two digits per visit, `i+1` then `j+1`, with `0` for no visits. For example, `454656` means `(3,4) (3,5) (4,5)` in zero-based order. Both `blood build --dev` and `blood build --release` gave the following native results. Each executable exited 0.

| Bound | Expected trace | 0.0.22 dev and release | 0.0.23 dev and release |
|---|---|---|---|
| 0 | `0` | `0` | `0` |
| 1 | `0` | `0` | `0` |
| 3 | `23` | `121323` | `23` |
| 6 | `454656` | `343536454656` | `454656` |

The last output field, `sums[0]`, should stay 1. It became 6 at bound 3 on 0.0.22. A read-only trace initially missed the defect. Keep the indexed write: the [old pass](https://github.com/anomalyco/blood/blob/0d07ddcf89721ce27cff19f8a346029fc0f28937/compiler/llvm/metadata/loops.blood#L1938) requires one. [Upstream #4872](https://github.com/anomalyco/blood/pull/4872) removed the bound trim that left `i` one short. The replay requires the exact wrong baseline as a control, not merely a difference from the candidate.

## Conditional mutation

**Executed.** In [the vector probe](upgrade/mut.blood), `fill` appends 7. Each binary prints `a.len():b.len()` for `left=true` then `false`. Expected `1:0` then `0:1`. The probe also checks the stored value in each nonempty vector.

| Argument to `fill` | 0.0.22 check and native dev | 0.0.23 check | Call inside each branch, both releases |
|---|---|---|---|
| `mut if left { a } else { b }` | Accepted, `0:0` then `0:0` | `invalid_inout_argument` at 9:14 | `1:0` then `0:1` |
| `mut match left { true => a, false => b }` | Accepted, `0:0` then `0:0` | `invalid_inout_argument` at 9:14 | `1:0` then `0:1` |

Both candidate checks exited 1 with one refusal in `main.blood` and no stdout. As [#4709](https://github.com/anomalyco/blood/pull/4709) explains, a conditional can select a copy. Call `fill(mut a)` or `fill(mut b)` directly in its branch. A temporary would still lose the write.

## Rollback

**Executed.** The third pass reverified the 0.0.22 archive and restored the original manifest in clean copies with fresh stores. Its output matched the first pass byte for byte, including 35 fresh passes and both old defects. For rollback, use the old driver with its own `std-store` and old pin, not a 0.0.22 manifest under the newer driver. Keep the branch-local mutation repair and avoid the affected loop on 0.0.22.

## Replay

Read the [0.0.29](https://github.com/anomalyco/blood/releases/download/v0.0.29/UPGRADE.md) and [0.0.30](https://github.com/anomalyco/blood/releases/download/v0.0.30/UPGRADE.md) migration notes first. From the checkout root on [Arch Linux](../references/toolchain.md#replay-on-arch-linux), run both blocks in one Bash shell. Use a private scratch filesystem that allows execution. Only the download needs network access. Keep the printed directory for inspection, then discard it.

```bash
scratch=$(mktemp -d) && printf 'Scratch: %s\n' "$scratch"
(
set -euo pipefail
cd "${scratch:?}"
for v in 0.0.28 0.0.29 0.0.30; do
    url=https://github.com/anomalyco/blood/releases/download/v$v
    curl -qfsSL --proto '=https' -O "$url/blood-$v-linux-x86_64.tar.gz"
done
)
```

The [hello](../examples/hello/README.md) and [language](../examples/language/README.md) replays already define the failures, controls, repairs and native comparisons. Reuse their sandbox commands from `pkg lock` onward, after checking the version here. Inspect those blocks before running. The final pass restores the baseline from scratch.

```bash
(
set -euo pipefail
root=$PWD
cd "${scratch:?}"
for v in 0.0.28 0.0.29 0.0.30 0.0.28; do
    case $v in
        0.0.22) sha=f2189452575967f00d754e8a9c67dc6a915f9d8e8110b65514dcf52547e20b7b
                version='blood 0.0.22 (#22a8a91f, store vintage #97d9c993)' ;;
        0.0.23) sha=22bc7b4896607dfc0d69dab91db54416b94367b81646e77d12054f682866ec9a
                version='blood 0.0.23 (#304e45c1, store vintage #ce5d0f30)' ;;
        0.0.24) sha=e17a873659d8efbc8b772a50fdfda5d4caa34918f03d69b7bbc519028aceda94
                version='blood 0.0.24 (store vintage #e480e909)' ;;
        0.0.25) sha=0c5e90877eda2a174500dbe02f37b35b0c5e771a7e60919b3eb42cb517fd7e84
                version='blood 0.0.25 (store vintage #e480e909)' ;;
        0.0.26) sha=48d8559540831112ae35d5699db990eec5176566eee8e3ac29505fd34e62c1e6
                version='blood 0.0.26 (#9278c48e, store vintage #33f2e756)' ;;
        0.0.27) sha=cf8ed8424b7a6bf28425c3464ba9f4d4c005bd0a3c424a14df612ece0e28878a
                version='blood 0.0.27 (#b574eb11, store vintage #b6a0044a)' ;;
        0.0.28) sha=6722f48ec0407017595c0539682077132385607710f1657e3766884a6483365b
                version='blood 0.0.28 (#de7e0ab5, store vintage #b6a0044a)' ;;
        0.0.29) sha=9b79537d6096747979ea1d63d92a14aacd4a041ab8e1b4c6e8e74329ab421083
                version='blood 0.0.29 (#60aab0c7, store vintage #0a10e4f8)' ;;
        0.0.30) sha=634709a5df3dcea0b6922ad6d48c426cfe92987f1457c4a13e678ab4915cf1ab
                version='blood 0.0.30 (#b47e811c, store vintage #0a10e4f8)' ;;
        *) exit 2 ;;
    esac
    archive=blood-$v-linux-x86_64.tar.gz
    printf '%s  %s\n' "$sha" "$archive" | sha256sum -c -
    dir=$(mktemp -d "$PWD/$v.XXXXXX")
    mkdir "$dir/compiler"
    tar -xzf "$archive" -C "$dir/compiler" blood blood-dev std-store
    for task in hello language regressions; do
        work=$dir/$task
        mkdir -p "$work"/{home,cache,hello}
        pkg=$work/hello
        cp "$root/examples/hello/package.blood" "$pkg/"
        sed -i "s/toolchain: \"[0-9.]*\"/toolchain: \"$v\"/" "$pkg/package.blood"
        grep -Fxq "    toolchain: \"$v\"" "$pkg/package.blood"
        if [[ $task != regressions ]]; then
            cp "$root/examples/$task/main.blood" "$pkg/main.blood"
            cp "$pkg/main.blood" "$pkg/original"
            sed -n '/ pkg lock --offline$/,/^REPLAY$/p' "$root/examples/$task/README.md" >"$work/block"
            grep -Fxq 'REPLAY' "$work/block"
            sed '/^REPLAY$/d' "$work/block" >"$work/replay"
            if [[ $task == language && $v == 0.0.22 ]]; then
                sed -i "s/no impl of \`std\.Eq\` for /required trait for /" "$work/replay"
            fi
        else
            cp "$root"/tests/upgrade/*.blood "$work/"
        fi
        printf '\n%s %s\n' "$v" "$task"
        bwrap --unshare-all --die-with-parent --clearenv \
          --ro-bind /usr /usr --symlink usr/bin /bin --symlink usr/lib /lib --symlink usr/lib /lib64 \
          --dev /dev --proc /proc --tmpfs /tmp --ro-bind "$dir/compiler" /compiler \
          --bind "$work" /work --setenv HOME /work/home --setenv PATH /usr/bin \
          --setenv BLOOD_CACHE_DIR /work/cache --setenv LC_ALL C --setenv BLOOD_OFFLINE 1 \
          --setenv BLOOD_NO_VERDICT_CACHE 1 --chdir /work/hello \
          /bin/bash -euo pipefail -s -- "$v" "$version" "$task" <<'CHECK'
b=/compiler/blood
v=$1
"$b" --version | tee version
grep -Fxq "$2" version
if [[ $3 != regressions ]]; then
    bash -euo pipefail -c 'b=/compiler/blood; source /work/replay' | tee log
    count=1 runs=2
    if [[ $3 == language ]]; then count=3 runs=11; fi
    test "$(grep -Fxc "ok listed=0 picked=$count executed=$count passed=$count failed=0 skipped=0 refused=0" log)" = "$runs"
    if [[ $v == 0.0.22 ]]; then
        test -d .blood/store-main
    else
        case $v in
            0.0.23) format=f36 ;;
            0.0.24|0.0.25) format=f37 ;;
            0.0.26) format=f43 ;;
            0.0.27|0.0.28) format=f47 ;;
            0.0.29|0.0.30) format=f52 ;;
            *) exit 2 ;;
        esac
        test -d /work/cache/v1/ws/*/"$format"
        test ! -e .blood
    fi
    exit 0
fi

cp /work/pairs.blood main.blood
"$b" pkg lock --offline
printf '%s\n' '0:0 1' '1:0 1' '3:23 1' '6:454656 1' >correct
printf '%s\n' '0:0 1' '1:0 1' '3:121323 6' '6:343536454656 6' >miscompiled
for mode in dev release; do
    "$b" build "--$mode" -o "./pairs-$mode"
    "./pairs-$mode" | tee "$mode.out"
    if [[ $v == 0.0.22 ]]; then
        cmp miscompiled "$mode.out"
    else
        cmp correct "$mode.out"
    fi
done

printf '1:0\n0:1\n' >selected
printf '0:0\n0:0\n' >lost
for kind in if match; do
    if [[ $kind == if ]]; then
        arg='if left { a } else { b }'
        fixed='if left { fill(mut a) } else { fill(mut b) }'
    else
        arg='match left { true => a, false => b }'
        fixed='match left { true => fill(mut a), false => fill(mut b) }'
    fi
    sed "9c\\    fill(mut $arg)" /work/mut.blood >main.blood
    if [[ $v == 0.0.22 ]]; then
        "$b" check
        "$b" build --dev -o "./bad-$kind"
        "./bad-$kind" | tee actual
        cmp lost actual
    else
        rc=0
        "$b" check >out 2>err || rc=$?
        cat err >&2
        test "$rc" = 1
        test ! -s out
        test "$(grep -c '^\[[a-z]*\] rejected ' err)" = 1
        IFS= read -r header <err
        [[ $header =~ ^\[check\]\ rejected\ invalid_inout_argument:.*\ \(hello\.probe\)\ at\ main\.blood:9:14\ \(expr\ [0-9]+\)$ ]]
    fi
    sed "9c\\    $fixed" /work/mut.blood >main.blood
    "$b" check
    "$b" build --dev -o "./fixed-$kind"
    "./fixed-$kind" | tee actual
    cmp selected actual
done

cp /work/uncaught.blood main.blood
"$b" build -o ./uncaught
rc=0
./uncaught >out 2>err || rc=$?
cat err >&2
test "$rc" = 1
test ! -s out
if [[ $v == 0.0.22 ]]; then
    printf 'blood failure: { code: 7 }\n' >expected
else
    printf 'blood failure: hello.Closed\n' >expected
fi
cmp expected err
CHECK
    done
done
)
```
