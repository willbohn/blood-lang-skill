#!/usr/bin/env bash
# Rebuild and compare the synthetic scalar ports without exposing the checkout.
set -euo pipefail
if [[ $# != 2 ]]; then
    printf 'Usage: bash %s PREPARED_CLI_DIR COMPILER_DIR\n' "$0" >&2
    exit 2
fi
cli=$(realpath -e "$1")
compiler=$(realpath -e "$2")
fixtures=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
work=$(mktemp -d "${TMPDIR:-/tmp}/blood-parity.XXXXXXXX")
printf 'Private scratch: %s\n' "$work"
mkdir -p "$work/run/home" "$work/input"
cp -- "$fixtures"/{shipping,locker}.{mjs,blood} "$fixtures"/{shipping,locker}-cases.json "$work/input/"

bwrap --unshare-all --die-with-parent --clearenv \
    --ro-bind /usr /usr --symlink usr/bin /bin --symlink usr/lib /lib --symlink usr/lib /lib64 \
    --dev /dev --proc /proc --tmpfs /tmp \
    --ro-bind "$cli" /cli --ro-bind "$compiler" /compiler \
    --bind "$work/run" /work --ro-bind "$work/input" /inputs \
    --setenv PATH /compiler:/usr/bin --setenv HOME /work/home --setenv LC_ALL C \
    --setenv BLOOD_OFFLINE 1 --setenv BLOOD_NO_VERDICT_CACHE 1 \
    --chdir /work /bin/bash -euo pipefail <<'REPLAY'
# Expected arrays are independent of the JavaScript and Blood implementations.
shipping_expected='[795,0,0,0,0,0]'
locker_expected='[0,180,180,360,180,1080,-1,-1,-1,-1,-1,-1]'

cli() { node /cli/bin/blood-anything.mjs "$@" --json; }
run() {
    local log=$1 want=$2 rc=0
    shift 2
    cli "$@" >"$log.json" || rc=$?
    printf '%s exit %s\n' "$log" "$rc"
    jq -c 'if has("error") then . else
        {status, total, matched, groups, first_mismatch, results, trials, reduced, best}
        | with_entries(select(.value != null)) end' "$log.json"
    test "$rc" = "$want"
}
pass() {
    jq -e --argjson rows "$2" '.status == "PASS" and .groups.recorded == $rows
        and .groups.fresh == 50 and .groups.near == 50 and .total == ($rows + 100)
        and .matched == .total and .first_mismatch == null' "$1.json" >/dev/null
}
answers() {
    jq -e --argjson expected "$2" '.expected == $expected' "$1/record.json" >/dev/null
    jq -e --argjson expected "$2" '.status == "OK" and .results == $expected' "$3.json" >/dev/null
    jq -c .expected "$1/record.json"
}

test "$(awk -F: 'NR > 2 {gsub(/ /, "", $1); print $1}' /proc/net/dev)" = lo
printf '%s\n' 'Network namespace: loopback only'
test "$(command -v blood)" = /compiler/blood
blood --version | tee blood-version.txt
printf '%s\n' 'blood 0.0.22 (#22a8a91f, store vintage #97d9c993)' | cmp - blood-version.txt
run doctor 0 doctor --language javascript --build
jq -e '.version == "0.1.4" and .checks.blood.ok and .checks.clang.ok and .checks.node.ok
    and .checks.source.ok and .checks.native.ok' doctor.json >/dev/null
jq -c '{version, blood:.checks.blood.version, clang:.checks.clang.version, node:.checks.node.version,
    source:.checks.source, native:.checks.native}' doctor.json
run verifier 0 verifier
jq -c '{verifier_id,components}' verifier.json

cli bridge /inputs/shipping.mjs shipping shipping --types 'i64,bool->i64' \
    --cases /inputs/shipping-cases.json --port /inputs/shipping.blood
run shipping-record 0 record shipping
run shipping-good 0 gate shipping --seed 42 --count 50
pass shipping-good 6
run shipping-good-call 0 call shipping /inputs/shipping-cases.json
answers shipping "$shipping_expected" shipping-good-call

sed 's/subtotal >= 5000/subtotal > 5000/' /inputs/shipping.blood >shipping/port.blood
run shipping-broken-diff 1 diff shipping
jq -e '.status == "FAIL" and .total == 6 and .matched == 5
    and .first_mismatch == {index:1,group:"recorded",args:[5000,false],expected:0,actual:795}' \
    shipping-broken-diff.json >/dev/null
run shipping-broken-gate 1 gate shipping --seed 42 --count 50
jq -e '.status == "FAIL" and .groups.recorded == 6 and .matched_by_group.recorded == 5
    and .first_mismatch == {index:1,group:"recorded",args:[5000,false],expected:0,actual:795}' \
    shipping-broken-gate.json >/dev/null
run shipping-shrink 0 shrink shipping --budget 32
jq -e '.status == "REPRODUCED" and .trials > 0 and .reduced == false and .best.args == [5000,false]
    and .best.expected == 0 and .best.actual == 795' shipping-shrink.json >/dev/null
cp /inputs/shipping.blood shipping/port.blood
run shipping-repaired 0 gate shipping --seed 42 --count 50
pass shipping-repaired 6
run shipping-repaired-call 0 call shipping /inputs/shipping-cases.json
answers shipping "$shipping_expected" shipping-repaired-call

cli bridge /inputs/locker.mjs lockerFee locker --types 'i64,str->i64' \
    --cases /inputs/locker-cases.json --port /inputs/locker.blood
run locker-record 0 record locker
run locker-good 0 gate locker --seed 42 --count 50
pass locker-good 12
run locker-good-call 0 call locker /inputs/locker-cases.json
answers locker "$locker_expected" locker-good-call

sed 's/(hours + 3)/hours/' /inputs/locker.blood >locker/port.blood
run locker-broken-diff 1 diff locker
jq -e '.status == "FAIL" and .total == 12 and .matched == 9
    and .first_mismatch == {index:1,group:"recorded",args:[1,"standard"],expected:180,actual:0}' \
    locker-broken-diff.json >/dev/null
run locker-broken-gate 1 gate locker --seed 42 --count 50
jq -e '.status == "FAIL" and .groups.recorded == 12 and .matched_by_group.recorded == 9
    and .first_mismatch == {index:1,group:"recorded",args:[1,"standard"],expected:180,actual:0}' \
    locker-broken-gate.json >/dev/null
run locker-shrink 0 shrink locker --budget 32
jq -e '.status == "REPRODUCED" and .trials > 0 and .reduced == false and .best.args == [1,"standard"]
    and .best.expected == 180 and .best.actual == 0' locker-shrink.json >/dev/null
cp /inputs/locker.blood locker/port.blood
run locker-repaired 0 gate locker --seed 42 --count 50
pass locker-repaired 12
run locker-repaired-call 0 call locker /inputs/locker-cases.json
answers locker "$locker_expected" locker-repaired-call

printf '%s\n' 'Native parity replay passed, including both negative controls and repairs.'
REPLAY
