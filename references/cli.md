# Blood CLI compatibility

**Executed 2026-12-24 UTC.** Ten of twelve cases matched on stdout, stderr and exit status. `bdu -ab` omitted a file row. `bgrep -E` gave a different diagnostic for an unknown encoding. These comparisons cover only the commands and versions below.

**Release inventory, 2027-01-02 UTC.** The [Blood release feed](https://github.com/anomalyco/blood/releases) added 19 tool releases with checksum-list assets only. Their GitHub release IDs, asset metadata and checksum lists were checked for the inventory; no corresponding tool binaries were run. In particular, the newer `bdu`, `bgrep`, `bfd`, `bjq` and `bawk` tags do not supersede the replay results below.

## Environment and replay

Arch Linux x86-64 (AVX2), kernel `7.3.9-arch1-1`, Bubblewrap 0.13.1, Bash 5.3.20, Python 3.14.10 and gzip 1.15. The [replay block](https://github.com/willbohn/blood-lang-skill/blob/main/examples/cli/README.md) creates the fixtures on a fresh tmpfs with no network, `LC_ALL=C`, `HOME=/tmp` and `PATH=/usr/bin`. Both commands read the same files with stdin from `/dev/null` and separate files for stdout and stderr.

The link follows `main`. For the tested copy, check `sha256sum examples/cli/README.md` against `b6bb8d19c6f831fbc5c6ffb1883b4bfe92049413de7e9525fd20639ddcaf1d0e`. The original Arch packages were `ripgrep 16.0.0-1`, `fd 10.5.2-1`, `coreutils 9.12-3`, `jq 1.8.2-1` and `gawk 5.4.2-1`. Record version changes as a new comparison.

**Documented pairs** come from the [switcher table](https://github.com/anomalyco/blood/blob/2a40860b47b567df8b98337c42bf0cb6675340ac/apps/blood-tools/README.md#L41-L47). No switcher ran. Each formula link pins the official `linux-x64` archive URL and SHA-256 checked before extraction. Versions come from `--version` on the actual executables, not the source revision.

| Original in `/usr/bin` | Candidate in `/blood` (sandbox only) |
|---|---|
| `rg` 16.0.0 | [bgrep 0.1.9](https://github.com/anomalyco/homebrew-tap/blob/392de54222582b25e95ecdef20176a7cb8eee1f8/bgrep.rb#L28-L29) |
| `fd` 10.5.2 | [bfd 0.1.5](https://github.com/anomalyco/homebrew-tap/blob/392de54222582b25e95ecdef20176a7cb8eee1f8/bfd.rb#L28-L29) |
| GNU `du` 9.12 | [bdu 0.1.3](https://github.com/anomalyco/homebrew-tap/blob/392de54222582b25e95ecdef20176a7cb8eee1f8/bdu.rb#L28-L29) |
| `jq` 1.8.2 | [bjq 0.1.2](https://github.com/anomalyco/homebrew-tap/blob/392de54222582b25e95ecdef20176a7cb8eee1f8/bjq.rb#L28-L29) |
| `awk` (GNU Awk 5.4.2) | [bawk 0.1.3](https://github.com/anomalyco/homebrew-tap/blob/392de54222582b25e95ecdef20176a7cb8eee1f8/bawk.rb#L28-L29) |

## Results

Run each original command again with just the executable replaced. The original's observed `[stdout, stderr, exit]` is the expected result for exact compatibility. **Same** means all three matched, including final newlines. Compare decoded JSON strings: `\u00e9` and `é` represent the same character. The first case per pair is the normal case.

| Case | Original command | Expected (original) | Observed (Blood) |
|---|---|---|---|
| search | `rg -n TODO lines` | `["2:TODO next\n", "", 0]` | Same |
| encoded | `rg -z -E latin1 -r DONE TODO log.gz` | `["DONE café\n", "", 0]` | Same |
| encoding-error | `rg -E '^al' lines` | `["", "rg: error parsing flag -E: grep config error: unknown encoding: ^al\n", 2]` | `["", "bgrep: error parsing flag -E: unknown encoding '^al'\n", 2]` |
| visible | `fd -t f -e txt . tree` | `["tree/note.txt\n", "", 0]` | Same |
| hidden | `fd -q draft tree` | `["", "", 1]` | Same |
| hidden-control | `fd -H -q draft tree` | `["", "", 0]` | Same |
| bytes | `du -sb sizes/item` | `["3\tsizes/item\n", "", 0]` | Same |
| all | `du -ab sizes` | `["3\tsizes/item\n3\tsizes\n", "", 0]` | `["3\tsizes\n", "", 0]` |
| field | `jq -r .name good.json` | `["Ada\n", "", 0]` | Same |
| malformed | `jq -r .name bad.json` | `["", "jq: parse error: Unmatched ']' at line 1, column 9\n", 5]` | Same |
| sum | `awk -F, '{s += $2} END {print s}' rows` | `["7\n", "", 0]` | Same |
| stop | `awk -F, '$2 > 3 {print $1; exit 7} END {print NR}' rows` | `["b\n2\n", "", 7]` | Same |

## Migration limits

- **bgrep:** `-z` searched gzip data, `-E latin1` decoded byte `e9` as `é`, and `-r DONE` replaced `TODO` in output. [These are ripgrep flags](https://github.com/anomalyco/blood/blob/2a40860b47b567df8b98337c42bf0cb6675340ac/apps/bgrep/README.md#L35-L44), not GNU grep flags. Both rejected `^al` as an encoding. Match the error condition, not the wording. [Other compression formats](https://github.com/anomalyco/blood/blob/2a40860b47b567df8b98337c42bf0cb6675340ac/apps/bgrep/README.md#L83-L85) can require helpers and were not tested.
- **bfd:** `-H` made `.draft.txt` visible. Quiet mode signaled the change by status alone. No ignore files were present.
- **bdu:** [Its `-a` means apparent size](https://github.com/anomalyco/blood/blob/2a40860b47b567df8b98337c42bf0cb6675340ac/apps/bdu/README.md#L44-L55), not GNU `--all`. Keep GNU `du` for per-file listings even when totals agree.
- **bjq:** The malformed input produced the same `jq:` prefix from both binaries. That prefix cannot identify the executable. [Other errors and numeric results](https://github.com/anomalyco/blood/blob/2a40860b47b567df8b98337c42bf0cb6675340ac/apps/bjq/README.md#L13-L15) can differ.
- **bawk:** Both ran `END` after `exit 7` and preserved the status. These simple comma-separated records do not test quoted CSV or GNU extensions.
