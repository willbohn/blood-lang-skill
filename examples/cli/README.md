# Replay the CLI comparisons

Use an AVX2 Linux x86-64 host with Bubblewrap, Bash, Python 3, gzip and the [recorded tools](../../references/cli.md). In a fresh scratch directory, download the `linux-x64` archives from the linked formulas. Verify each archive with `sha256sum` against its formula before extracting just the named executable into `bin/`. No switcher or shell profile changes are needed.

From that scratch directory, run this block in Bash. The sandbox mounts the executables read-only and discards the fixtures on exit. Each JSON line gives the case, executable, stdout, stderr and status. Compare both lines per case with the [results](../../references/cli.md#results). The block records nonzero statuses rather than treating them as setup failures.

```bash
bwrap --die-with-parent --unshare-all --ro-bind /usr /usr \
    --symlink usr/lib /lib64 --symlink usr/lib /lib --symlink usr/bin /bin \
    --ro-bind "$PWD/bin" /blood --proc /proc --dev /dev --tmpfs /tmp \
    --chdir /tmp --clearenv --setenv PATH /usr/bin --setenv HOME /tmp \
    --setenv LC_ALL C /usr/bin/bash --noprofile --norc <<'CASES'
set -euo pipefail
mkdir tree sizes
printf 'one\nTODO next\n' > lines
printf 'TODO caf\351\n' | /usr/bin/gzip -n > log.gz
touch tree/note.txt tree/.draft.txt
printf 'abc' > sizes/item
printf '{"name":"Ada"}\n' > good.json
printf '{"name":]\n' > bad.json
printf 'a,3\nb,4\n' > rows

pair() {
    local id=$1 original=$2 candidate=$3 bin status
    shift 3
    for bin in "/usr/bin/$original" "/blood/$candidate"; do
        status=0
        "$bin" "$@" </dev/null >out 2>err || status=$?
        /usr/bin/python3 -c 'import json, pathlib, sys
print(json.dumps([sys.argv[1], sys.argv[2], pathlib.Path("out").read_bytes().decode(),
                  pathlib.Path("err").read_bytes().decode(), int(sys.argv[3])]))' "$id" "$bin" "$status"
    done
}

pair search rg bgrep -n TODO lines
pair encoded rg bgrep -z -E latin1 -r DONE TODO log.gz
pair encoding-error rg bgrep -E '^al' lines

pair visible fd bfd -t f -e txt . tree
pair hidden fd bfd -q draft tree
pair hidden-control fd bfd -H -q draft tree

pair bytes du bdu -sb sizes/item
pair all du bdu -ab sizes

pair field jq bjq -r .name good.json
pair malformed jq bjq -r .name bad.json

pair sum awk bawk -F, '{s += $2} END {print s}' rows
pair stop awk bawk -F, '$2 > 3 {print $1; exit 7} END {print NR}' rows
CASES
```
