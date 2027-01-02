# Blood CLI compatibility

**Executed 2026-12-24 UTC.** Ten of twelve cases matched on stdout, stderr and exit status. `bdu -ab` omitted a file row. `bgrep -E` gave a different diagnostic for an unknown encoding. These comparisons cover only the commands and versions below.

**Release inventory, 2027-01-02 UTC.** The [Blood release feed](https://github.com/anomalyco/blood/releases) added 19 tool releases with checksum-list assets only. In [`anomalyco/homebrew-tap` `9721f28b`](https://github.com/anomalyco/homebrew-tap/tree/9721f28b147f1f99ec3f7d1376d9061474552391), each formula pins official `https://anoma.ly/release/<tool>/files/<sha256>/<tool>-<version>-linux-x64.tar.gz` archives (plus baseline, `linux-arm64`, and `macos-arm64`). Only `bmd` 0.1.0 was downloaded and run in a sandbox on 2027-01-02 UTC; the other updated and new binaries below are **Documented / Source-inspected (not executed)** and do not supersede the 2026-12-24 replay results.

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

## `blood-tools` v0.3.0 and standalone CLI inventory (2027-01-02 UTC)

Source-inspected from [`apps/blood-tools/README.md` (`82cc5fdb`)](https://github.com/anomalyco/blood/blob/82cc5fdbaed4ac034bf10a5dd9c4ada852c8a670/apps/blood-tools/README.md) and [`anomalyco/homebrew-tap` (`9721f28b`)](https://github.com/anomalyco/homebrew-tap/tree/9721f28b147f1f99ec3f7d1376d9061474552391). The switcher ([`blood-tools.rb`](https://github.com/anomalyco/homebrew-tap/blob/9721f28b147f1f99ec3f7d1376d9061474552391/blood-tools.rb) 0.3.0, `linux-x64` SHA-256 `a375f5b5017a12d12e3465c1d4dc61c5853cf322dcd2b58ca4302d9759563173`) exposes 14 standard commands across 12 pure-Blood binaries via native `PATH` shims in `~/.blood/shims`. Five additional standalone CLI binaries appear in the same tap (17 tool binaries total). Only `bmd` 0.1.0 was executed on 2027-01-02 UTC; every other entry in this table is **Documented / Source-inspected (not executed)**.

| Binary | Tap version | Switcher role | Standard command(s) | `linux-x64` SHA-256 (`anoma.ly/release/...`) | Evidence |
|---|---|---|---|---|---|
| `bgrep` | 0.1.10 | `ready` (default) | `rg` | `b477dbabfda824286126ef0ed7a30c7c1de538077ebd3ce8fd22e9ad1c42a38d` | Documented / Source-inspected (0.1.9 executed 2026-12-24) |
| `bfd` | 0.1.6 | `ready` (default) | `fd` | `1401e57e6faffb45069f20724a7daac9d8eb24bc8f835cb4cb987085c53bce57` | Documented / Source-inspected (0.1.5 executed 2026-12-24) |
| `bjq` | 0.1.3 | `ready` (default) | `jq` | `d8bc76d277973e0d9cf15b3c65f3771820480a6422407b29c4d8afb5404dac4c` | Documented / Source-inspected (0.1.2 executed 2026-12-24) |
| `bsort` | 0.1.2 | `ready` (default) | `sort` | `b7431db192b3c63e08fe0b350a234cddd84a24acdcb7983de3ce0ec118d630b0` | Documented / Source-inspected |
| `bwc` | 0.1.0 | `ready` (default) | `wc` | `f85510136dc1498713808ae8ddc8da59928d5ce3e24a2c794e1c4d3d169cb389` | Documented / Source-inspected |
| `bbat` | 0.1.0 | `ready` (default) | `bat` | `bb66ba333e431b45270e6586204cd366a5003b733fd97f682f9c6a4b83d6cef8` | Documented / Source-inspected |
| `bbench` | 0.1.0 | `preview` (`--all`) | `hyperfine` | `9eefde73c0514ca774241f7934a8363bc79625dfabcfcc22e614e89db5ab8f7b` | Documented / Source-inspected |
| `bdu` | 0.1.4 | `preview` (`--all`) | `du`, `dust`, `dua` | `a5af7ca5ec5e1347796ebdaa43351e83d77c5bb2d2980473ba90ff8b1c577530` | Documented / Source-inspected (0.1.3 executed 2026-12-24) |
| `bawk` | 0.2.0 | `preview` (`--all`) | `awk` | `55768ff9d5d4cc376e48464ea220cecbe9779fd498882d4cc6124b1099cdb8fd` | Documented / Source-inspected (0.1.3 executed 2026-12-24) |
| `bdiff` | 0.2.4 | `preview` (`--all`) | `diff` | `3ff934a0b47b0dbdfcf104d7ffa6e2472489152f39ae23b7139d108ddb79675c` | Documented / Source-inspected |
| `bsed` | 0.1.0 | `preview` (`--all`) | `sed` | `814dbd953eb691e6fbeab74b8d1f4bbcfc748d78df3d7c716f0cee22c384efa7` | Documented / Source-inspected |
| `blood-sd` | 0.1.0 | `preview` (`--all`) | `sd` | `9c707306b345f15d45b45f68e47bc161d0822f25cc9dd53e1ce338910e24d2d4` | Documented / Source-inspected |
| `bmd` | 0.1.0 | standalone | — (Markdown/GFM) | `46ee98cc54d3dfa2ff97db523396d5a76f8f79a98e507a8a75e86d230a58d0e6` | **Executed 2027-01-02 UTC** |
| `btoml` | 0.2.1 | standalone | — (TOML) | `aeb6b228c4a8846b44c3a0924dff25ed182eed91ca158ba078aad6325fff8c58` | Documented / Source-inspected |
| `bcsv` | 0.1.4 | standalone | — (CSV) | `65ab830c1387baa7f7b12dc72f1608c9253b39de1130de6515dfd72840af5651` | Documented / Source-inspected |
| `blood-loc` | 0.1.0 | standalone | — (LOC counter) | `8cba4336091380178847c38fc34e449358b58afb2188db94c5d8d76df2555639` | Documented / Source-inspected |
| `bfzf` | 0.1.0 | standalone | — (fuzzy finder) | `8be76ee8a770ea572abcef4ea39451ef43be938d8e68ce15a2d690ef09ed0119` | Documented / Source-inspected |

Documented `blood-tools` 0.3.0 behaviors worth checking before enabling shims:

- **Locale collation:** `bsort` sorts in the C locale (byte order) and exits `0` under non-C locales, so no automatic fallback fires.
- **Ambiguous `bdu` selector:** passing `bdu` to `shim`, `setup`, `unshim`, or `init --only` fails with exit `2`; name `du`, `dust`, or `dua` explicitly. `bdu` also does not accept `dua` subcommands (`i`, `aggregate`).
- **Bypass and fallback:** `BLOOD_SHIM_OFF=1` bypasses all shims. Non-mutating shims fall back on pre-I/O exit `2` (`jq` also on exit `3`) only when stdout is empty, stderr fits in the 256 KiB park buffer, and stdin is untouched. `sed`, `sd`, and `hyperfine` skip post-exec replay. `diff` and macOS `sed` also apply pre-exec `reason=flag` fallback.

## `bmd` 0.1.0 sandbox run (Executed 2027-01-02 UTC)

Verified archive `bmd-0.1.0-linux-x64.tar.gz` from [`bmd.rb`](https://github.com/anomalyco/homebrew-tap/blob/9721f28b147f1f99ec3f7d1376d9061474552391/bmd.rb) against SHA-256 `46ee98cc54d3dfa2ff97db523396d5a76f8f79a98e507a8a75e86d230a58d0e6` (source tag [`bmd-v0.1.0` `a42be3f2`](https://github.com/anomalyco/blood/tree/a42be3f26a8428822a5b42f93619d1c394da244a/apps/bmd)). Executed inside an unprivileged Bubblewrap sandbox (`--unshare-net --unshare-pid --die-with-parent --clearenv`, `PATH=/usr/bin`, `HOME=/tmp`, `LC_ALL=C`, stdin `/dev/null`) with read-only mounts for `/usr`, `/blood`, and `/in`.

Fixture `/in/sample.md` (SHA-256 `2661e95a086ac6bea11fb025763bf4f5b2b98eaac8470f057c1bd0a6c62ee3a0`):

```markdown
# Title

- [x] Done
- [ ] Todo

| Key | Val |
| --- | --- |
| a | `1` |
```

Observed `[stdout, stderr, exit]`:

| Case | Command | Observed `[stdout, stderr, exit]` |
|---|---|---|
| `version` | `/blood/bmd --version` | `["bmd 0.1.0\n", "", 0]` |
| `ansi` | `/blood/bmd /in/sample.md` | `["\u001b[1m\u001b[4mTitle\u001b[0m\n\n\u001b[2m\u2022 \u001b[22m[x] Done\n\u001b[2m\u2022 \u001b[22m[ ] Todo\n\n\u001b[1mKey\u001b[22m \u2502 \u001b[1mVal\u001b[22m\n\u2500\u2500\u2500\u2500\u253c\u2500\u2500\u2500\u2500\na   \u2502 \u001b[36m1\u001b[39m  \n", "", 0]` |
| `gfm-html` | `/blood/bmd --gfm /in/sample.md` | `["<h1>Title</h1>\n<ul>\n<li><input checked=\"\" disabled=\"\" type=\"checkbox\"> Done</li>\n<li><input disabled=\"\" type=\"checkbox\"> Todo</li>\n</ul>\n<table>\n<thead>\n<tr>\n<th>Key</th>\n<th>Val</th>\n</tr>\n</thead>\n<tbody>\n<tr>\n<td>a</td>\n<td><code>1</code></td>\n</tr>\n</tbody>\n</table>\n", "", 0]` |
| `help` | `/blood/bmd --help` | `["Render Markdown and GFM for a terminal or a page.\n\nUsage: bmd [OPTIONS] [FILE]\n\nArguments:\n  [FILE]  Read FILE or stdin (omitted or -); -- - reads a file named -\n\nOptions:\n      --commonmark   CommonMark 0.31.2 (HTML unless --ansi)\n      --gfm          GitHub Flavored Markdown (HTML unless --ansi)\n      --html         Write semantic HTML5\n      --ansi         Write ANSI for a terminal (the default)\n      --unsafe-html  Trust raw HTML, and all URL schemes with --commonmark or --gfm\n      --width <N>    Wrap ANSI at N columns (default 80)\n  -V, --version      Print the version\n  -h, --help         Print help\n", "", 0]` |

No comparative Markdown renderer (`pandoc`, `cmark-gfm`, etc.) was run alongside `bmd`, and `--unsafe-html`, `--commonmark`, and `--completions` were not exercised.
