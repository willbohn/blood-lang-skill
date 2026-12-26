# Replay the language examples

Run the [hello replay](../hello/README.md) first. From the checkout root in Bash, set `scratch` to the absolute directory printed after `Scratch:`. Keep the archive there. This block verifies it again and extracts a fresh toolchain. The sandbox changes only a scratch copy of [main.blood](main.blood). The package name stays `hello` to reuse its pinned manifest.

Each `pair` applies one GNU sed edit to the original, checks the diagnostic, then restores and tests the package. The numbers refer to this exact source. If you edit it, inspect the new diagnostics before changing the expectations. The last two cases target the helper so a changed signature cannot cause an unrelated failure at a caller.

```bash
(
set -euo pipefail
root=$PWD
archive=${scratch:?Set scratch to the absolute hello scratch path}/blood-0.0.23-linux-x86_64.tar.gz
tmp=$(mktemp -d)
printf 'Language scratch: %s\n' "$tmp"
cd "$tmp"
printf '%s  %s\n' 22bc7b4896607dfc0d69dab91db54416b94367b81646e77d12054f682866ec9a "$archive" | sha256sum -c -
mkdir compiler work work/home work/cache work/hello
tar -xzf "$archive" -C compiler blood blood-dev std-store
cp "$root"/examples/hello/package.blood work/hello/
cp "$root"/examples/language/main.blood work/hello/original

bwrap --unshare-all --die-with-parent --clearenv \
  --ro-bind /usr /usr --symlink usr/bin /bin --symlink usr/lib /lib --symlink usr/lib /lib64 \
  --dev /dev --proc /proc --tmpfs /tmp --ro-bind "$PWD/compiler" /compiler \
  --bind "$PWD/work" /work --setenv HOME /work/home --setenv PATH /usr/bin \
  --setenv BLOOD_CACHE_DIR /work/cache --setenv LC_ALL C --setenv BLOOD_OFFLINE 1 --setenv BLOOD_NO_VERDICT_CACHE 1 \
  --chdir /work/hello /bin/bash -euo pipefail <<'REPLAY'
b=/compiler/blood
"$b" --version | tee version
grep -Fxq 'blood 0.0.23 (#304e45c1, store vintage #ce5d0f30)' version
cp original main.blood
"$b" pkg lock --offline

verify() {
    "$b" check
    "$b" lint
    "$b" test | tee results
    grep -Fxq 'ok listed=0 picked=3 executed=3 passed=3 failed=0 skipped=0 refused=0' results
}

# Match the primary header, not a hint or a secondary span.
matches() {
    local header
    IFS= read -r header <err || return 2
    [[ $header =~ ^\[[a-z]+\]\ rejected\ $1(:|\ ) && $header == *"$3"* ]] || return 1
    # Match the first file span and require it to end the header.
    [[ $header =~ \ at\ ([^[:space:]]+:[0-9]+:[0-9]+) ]] || return 1
    [[ ${BASH_REMATCH[1]} == "main.blood:$2" ]] || return 1
    [[ ${header#* at main.blood:} =~ ^$2(\ \(expr\ [0-9]+\))?$ ]]
}

reject() {
    local edit=$1 rc=0
    shift
    sed "$edit" original >main.blood
    "$b" check "$@" >out 2>err || rc=$?
    cat err >&2
    test "$rc" = 1
    test ! -s out
    test "$(grep -c '^\[[a-z]*\] rejected ' err)" = 1
}

pair() {
    local edit=$1 diagnostic=$2 location=$3 detail=$4
    shift 4
    reject "$edit" "$@"
    matches "$diagnostic" "$location" "$detail"
    cp original main.blood
    verify
}

verify
# Same location as the bad literal, but the wrong reason.
reject '19s/12/false/'
matches type_mismatch 19:36 'found `bool`'
rc=0
matches contract_violation_static 19:36 'found `bool`' || rc=$?
test "$rc" = 1
rc=0
matches type_mismatch 19:37 'found `bool`' || rc=$?
test "$rc" = 1
# Synthetic header: a matching secondary span must not hide a wrong file.
printf '%s\n' '[check] rejected type_mismatch: found `bool` at std/core.blood:1:1; also at main.blood:19:36' >err
rc=0
matches type_mismatch 19:36 'found `bool`' || rc=$?
test "$rc" = 1
printf 'Controls: rejected the wrong diagnostic, column and primary file\n'

pair '4s/n: u8/n u8/' syntax_error 4:21 'expected `:`'
pair '6s/: Eq//' trait_impl 6:39 'no impl of `std.Eq` for `T`'
pair '11d' non_exhaustive_match 9:5 'no arm matches `None`'
pair '19s/12/13/' contract_violation_static 19:36 hello.december
pair '25i\    let _ = quarter(n)' type_mismatch 25:21 'cannot prove this value is in 1..=12'
# Hold the read (and for right, the left transfer) until after the move.
pair '38{h;d};39G' use_after_move 39:16 'moved value `name`'
pair '49{h;d};50G' live_view 49:23 'move `left` while view `chosen`'
pair '49{h;d};50{H;d};51G' live_view 49:23 'move `right` while view `chosen`'
pair '57s/ fails { Closed }//' unhandled_failure 58:16 '`hello.Closed`' hello.read_clock
pair '57s/ needs { std[.]sys[.]Clock }//' service_wiring 59:5 'needs `std.sys.Clock`' hello.read_clock

"$b" build -o ./months
month() {
    printf '%b' "$1" | ./months >actual
    printf '%s\n' "$2" >expected
    cmp expected actual
    cat actual
}
month '\000' None
month '\001' 'Some(1) Q1'
month '\014' 'Some(12) Q4'
month '\015' None
REPLAY
)
```

Expect exit 0 and the [recorded results](../../references/language.md#replay-results). To test the harness itself, change only `19s/12/13/` to `19s/12/false/` in a copy of the block. Expect exit 1 at that pair. The earlier control should still pass. Discard both scratch directories after inspection.
