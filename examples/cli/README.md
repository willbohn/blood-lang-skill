# Replay the CLI comparisons

Use Arch Linux x86-64 with AVX2, Bubblewrap, Bash, Python 3.10+, gzip and the [recorded tools](../../references/cli.md). The mounts assume Arch's `/usr/lib` layout and permission to create user namespaces.

In a fresh scratch directory, download the `linux-x64` archives from the linked formulas. Verify each archive with `sha256sum` against its formula before extracting just the named executable into `bin/`. No switcher or shell profile changes are needed.

From that scratch directory, run this block in Bash. The sandbox mounts the executables read-only and discards the fixtures on exit. Check the version lines on stderr against the recorded versions before attributing any differences to Blood.

Expect 24 JSON lines on stdout. Each gives the case, executable, stdout, stderr and status. Compare the decoded values for both tools with the [results](../../references/cli.md#results). A stream with invalid UTF-8 appears as an object containing its full bytes in hex. A successful replay means the recorder finished, not that every command succeeded or matched.

```bash
bwrap --die-with-parent --unshare-all --ro-bind /usr /usr \
    --symlink usr/lib /lib64 --symlink usr/lib /lib --symlink usr/bin /bin \
    --ro-bind "$PWD/bin" /blood --proc /proc --dev /dev --tmpfs /tmp \
    --chdir /tmp --clearenv --setenv PATH /usr/bin --setenv HOME /tmp \
    --setenv LC_ALL C /usr/bin/bash --noprofile --norc <<'CASES'
set -euo pipefail
for tool in /usr/bin/{rg,fd,du,jq,awk,gzip} /blood/{bgrep,bfd,bdu,bjq,bawk}; do
    version=$("$tool" --version </dev/null)
    printf '%s: %s\n' "$tool" "${version%%$'\n'*}" >&2
done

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
def stream(path: str) -> str | dict[str, str]:
    data = pathlib.Path(path).read_bytes()
    try:
        return data.decode("utf-8")
    except UnicodeDecodeError:
        return {"hex": data.hex()}
print(json.dumps([sys.argv[1], sys.argv[2], stream("out"), stream("err"),
                  int(sys.argv[3])]))' "$id" "$bin" "$status"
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
