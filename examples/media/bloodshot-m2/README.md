# M2: Six-slot wheel

Tick 6 wraps to slot 0. The portrait clip shows the `slot` function from [main.blood](main.blood) and the native executable’s stdout. The program uses three fixed ticks and takes no user input. Blood 0.0.23 is pre-alpha. This is an unofficial demo, not a benchmark or a Bloodshot render.

The earlier [landscape sample](../README.md) illustrates a published benchmark. This clip instead reads its result from a fresh local run. The separate [M1 Copper Relay verification](https://github.com/willbohn/blood-lang-skill/pull/17/commits/2c9e22645972b041824baeb37a920bedebbed881) established that Bloodshot 0.1.1 could render its own sample on Linux. M2 needs neither Bloodshot nor a GPU.

## Replay on Arch Linux x86-64

Run from this directory. Use existing Bash, Bubblewrap, Clang, FFmpeg with `drawtext` and `libx264`, and the DejaVu Sans Mono font. The script verifies the compiler archive before extracting it. The build and native run use a disposable directory with no network and isolated home and cache. Pass a new output directory outside Git.

```sh
work=$(mktemp -d)
curl -fLSs https://github.com/anomalyco/blood/releases/download/v0.0.23/blood-0.0.23-linux-x86_64.tar.gz \
    -o "$work/blood.tar.gz"
bash replay.sh "$work/blood.tar.gz" \
    /usr/share/fonts/TTF/DejaVuSansMono.ttf "$work/review"
```

Read `build.txt`, `stdout.txt`, and `ffprobe.json` next to `six-slot-wheel.mp4`. The replay refuses to encode if the native output differs from these three lines or writes to stderr:

```text
5 -> 5
6 -> 0
7 -> 1
```

## Editable inputs and terminal alternative

Edit the captions, sizes, and positions in [replay.sh](replay.sh). The script
reads the displayed function from [main.blood](main.blood) and the results
from the executable, so the film does not need a second copy of the code or
output. Rerun the replay after an edit. If you cannot watch the clip, read
the function and the terminal transcript above. They show the same result:
tick 6 wraps to slot 0.

## Executed evidence · 2026-12-26 and 2026-12-30 UTC

| Check | Observed |
| --- | --- |
| Compiler | `blood 0.0.23 (#304e45c1, store vintage #ce5d0f30)` |
| Build environment | Arch Linux x86-64, glibc 2.44, Clang 23.1.7, Bash 5.3.20, Bubblewrap 0.13.1 |
| Blood replay | Offline lock verified zero dependencies. Check and lint passed with zero findings. One test executed and passed with the verdict cache disabled. The release executable exited 0, matched stdout byte for byte, and wrote nothing to stderr. |
| Renderer and probe | FFmpeg and ffprobe `n9.1`. The single stream was H.264 video, 1080×1920, `30/1` fps, with 360 decoded frames. Container duration `12.000000` seconds. No audio stream, so sync does not apply. |
| Phone-size legibility | The Dec 30 replay enlarges the code and version and shortens the wrap caption. At 6 seconds, Tesseract 5.5.6 read the wrap caption, `0.0.23`, and all three output pairs on the 360×640 frame. It still misread one glyph in the return type. AI visual inspection read `u64` with no apparent clipping. A human phone check is pending. |

Repeat the size check with:

```sh
for w in 1080 360; do
    ffmpeg -v error -ss 6 -i "$work/review/six-slot-wheel.mp4" \
        -vf "scale=$w:-2" -frames:v 1 -update 1 "$work/frame-$w.png"
    tesseract "$work/frame-$w.png" stdout --psm 6
done
```

## Inputs and rights

- The program, fixed ticks, captions, and layout were created for this demo. FFmpeg generates the background. No third-party footage, logos, music, or endorsement.
- DejaVu Sans Mono came from Arch package `ttf-dejavu 2.37+18+g9b5d1b2f-8`. The [DejaVu license](https://dejavu-fonts.github.io/License.html) covers the Bitstream Vera base and public-domain DejaVu changes. The TTF is not redistributed. Tested TTF SHA-256: `b5babc084554ebdd142fe099d8b7c573ff161738bca913723d3e84f5c3df1c78`.
- The [Blood 0.0.23 release](https://github.com/anomalyco/blood/releases/tag/v0.0.23) supplied the compiler and standard library. The script checks the Linux x86-64 archive against SHA-256 `22bc7b4896607dfc0d69dab91db54416b94367b81646e77d12054f682866ec9a`. No compiler, fonts, or generated media are tracked here.
