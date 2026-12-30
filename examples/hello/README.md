# Replay the Blood toolchain check

Run this Bash block from the `blood-lang-skill` root on [the tested Arch Linux setup](../../references/toolchain.md#replay-on-arch-linux). Use a fresh scratch directory on a filesystem that allows execution. The download needs network access. The compiler and program run offline with a read-only toolchain, a private home and no access to the checkout. The block prints the scratch path so you can discard it after inspection.

```bash
(
set -euo pipefail
root=$PWD
tmp=$(mktemp -d)
printf 'Scratch: %s\n' "$tmp"
cd "$tmp"
url=https://github.com/anomalyco/blood/releases/download/v0.0.28
archive=blood-0.0.28-linux-x86_64.tar.gz
curl -qfsSL --proto '=https' -O "$url/$archive"
printf '%s  %s\n' 6722f48ec0407017595c0539682077132385607710f1657e3766884a6483365b "$archive" | sha256sum -c -
mkdir compiler work work/home work/cache work/hello
tar -xzf "$archive" -C compiler blood blood-dev std-store
cp "$root"/examples/hello/{main,package}.blood work/hello/

bwrap --unshare-all --die-with-parent --clearenv \
  --ro-bind /usr /usr --symlink usr/bin /bin --symlink usr/lib /lib --symlink usr/lib /lib64 \
  --dev /dev --proc /proc --tmpfs /tmp --ro-bind "$PWD/compiler" /compiler \
  --bind "$PWD/work" /work --setenv HOME /work/home --setenv PATH /usr/bin \
  --setenv BLOOD_CACHE_DIR /work/cache --setenv LC_ALL C --setenv BLOOD_OFFLINE 1 --setenv BLOOD_NO_VERDICT_CACHE 1 \
  --chdir /work/hello /bin/bash -euo pipefail <<'REPLAY'
b=/compiler/blood
"$b" --version | tee version
grep -Fxq 'blood 0.0.28 (#de7e0ab5, store vintage #b6a0044a)' version
"$b" pkg lock --offline
printf 'Hello, Blood!\n' >expected
verify() {
    "$b" check
    "$b" lint
    "$b" test | tee results
    grep -Fq 'picked=1 executed=1 passed=1 failed=0 skipped=0 refused=0' results
    "$b" build -o "./$1"
    "./$1" | tee actual
    cmp expected actual
    "$b" run | tee actual
    cmp expected actual
}
verify hello-bin

cp main.blood original
sed '5s/"Hello, Blood!\\n"/false/' original >main.blood
rc=0
"$b" build -o ./broken >out 2>err || rc=$?
cat err >&2
test "$rc" = 1
test ! -s out
test ! -e broken
grep -Fxq "[check] rejected type_mismatch: expected \`str\`, found \`bool\` (hello.greeting) at main.blood:5:5 (expr 0)" err

cp original main.blood
verify repaired
REPLAY
)
```

Expect the [recorded results](../../references/toolchain.md#results), including the diagnostic on stderr. The whole block should exit 0. Never use the first executable as proof of a successful repair.
