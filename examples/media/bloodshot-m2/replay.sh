#!/usr/bin/env bash
# Build the wheel offline and render its captured stdout, not a reenactment.
set -euo pipefail
if [[ $# != 3 ]]; then
    printf 'Usage: bash replay.sh BLOOD_ARCHIVE DEJAVU_MONO_TTF NEW_OUTPUT_DIR\n' >&2
    exit 2
fi
src=$(cd -- "$(dirname -- "$0")" && pwd)
archive=$(realpath -e -- "$1")
font=$(realpath -e -- "$2")
output=$(realpath -m -- "$3")
[[ -f $archive && -f $font ]]
printf '%s\n' '22bc7b4896607dfc0d69dab91db54416b94367b81646e77d12054f682866ec9a' |
    diff - <(sha256sum <"$archive" | cut -d' ' -f1)
mkdir -- "$output"
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
mkdir -p "$work"/{compiler,home,cache,wheel}
tar -xzf "$archive" -C "$work/compiler" blood blood-dev std-store
cp -- "$src"/{main,package}.blood "$work/wheel/"
cp -- "$font" "$work/font.ttf"
cd -- "$work"

bwrap --unshare-all --die-with-parent --clearenv \
    --ro-bind /usr /usr --symlink usr/bin /bin --symlink usr/lib /lib --symlink usr/lib /lib64 \
    --dev /dev --proc /proc --tmpfs /tmp --ro-bind "$work/compiler" /compiler \
    --bind "$work" /work --setenv HOME /work/home --setenv PATH /usr/bin \
    --setenv BLOOD_CACHE_DIR /work/cache --setenv LC_ALL C --setenv BLOOD_OFFLINE 1 \
    --setenv BLOOD_NO_VERDICT_CACHE 1 --chdir /work/wheel \
    /bin/bash -euo pipefail -s <<'BUILD' | tee "$output/build.txt"
b=/compiler/blood
"$b" --version
"$b" pkg lock --offline
"$b" check
"$b" lint
"$b" test | tee /work/tests.txt
grep -Fxq 'ok listed=0 picked=1 executed=1 passed=1 failed=0 skipped=0 refused=0' /work/tests.txt
"$b" build --release -o wheel
./wheel > /work/stdout.txt 2> /work/stderr.txt
test ! -s /work/stderr.txt
BUILD

printf '%s\n' '5 -> 5' '6 -> 0' '7 -> 1' | diff - stdout.txt
cp stdout.txt "$output/"
# Show the verbatim function; the check above is independent of what gets drawn.
sed -n '/^fn slot(/,/^}/p' wheel/main.blood > code.txt
test -s code.txt
ffmpeg -hide_banner -loglevel error -f lavfi -i 'color=c=0x0a0909:s=1080x1920:r=30:d=12' \
    -vf "drawtext=fontfile=font.ttf:text='UNOFFICIAL BLOOD DEMO':fontsize=52:fontcolor=0xff6679:x=90:y=120,
         drawtext=fontfile=font.ttf:text='Six-slot wheel':fontsize=88:fontcolor=0xf6f1ef:x=90:y=223,
         drawtext=fontfile=font.ttf:text='Tick 6 wraps to slot 0':fontsize=58:fontcolor=0xf6f1ef:x=90:y=352,
         drawbox=x=90:y=476:w=900:h=4:color=0xff6679:t=fill,
         drawtext=fontfile=font.ttf:text='PROGRAM EXCERPT':fontsize=52:fontcolor=0xff6679:x=90:y=546,
         drawtext=fontfile=font.ttf:textfile=code.txt:expansion=none:fontsize=56:line_spacing=22:fontcolor=0xf6f1ef:x=90:y=646,
         drawtext=fontfile=font.ttf:text='NATIVE STDOUT':fontsize=52:fontcolor=0xff6679:x=90:y=1010,
         drawtext=fontfile=font.ttf:textfile=stdout.txt:expansion=none:fontsize=104:line_spacing=28:fontcolor=0xf6f1ef:x=90:y=1120,
         drawbox=x=90:y=1550:w=900:h=4:color=0xff6679:t=fill,
         drawtext=fontfile=font.ttf:text='BLOOD 0.0.23 IS PRE-ALPHA':fontsize=52:fontcolor=0xff6679:x=90:y=1620,
         drawtext=fontfile=font.ttf:text='Fixed ticks. No user input.':fontsize=54:fontcolor=0xf6f1ef:x=90:y=1720" \
    -an -c:v libx264 -crf 18 -pix_fmt yuv420p -movflags +faststart "$output/six-slot-wheel.mp4"
ffprobe -v error -count_frames -show_entries \
    'format=duration:stream=codec_type,codec_name,width,height,r_frame_rate,nb_read_frames' \
    -of json "$output/six-slot-wheel.mp4" | tee "$output/ffprobe.json"
