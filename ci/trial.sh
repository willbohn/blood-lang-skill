#!/usr/bin/env bash
# Run one native probe in an empty, offline Bubblewrap filesystem. No host writes.
set -euo pipefail
export PATH=/usr/bin LC_ALL=C.UTF-8 HOME=/tmp/home BLOOD_CACHE_DIR=/tmp/cache
export BLOOD_OFFLINE=1 BLOOD_NO_VERDICT_CACHE=1
mkdir -p /tmp/home /tmp/cache /tmp/work
cd /tmp/work
if [[ $1 == metadata ]]; then
    # Read only the two declarations from the verified archive, never a mutable Git tag.
    bsdtar -xzf /in/source.tar.gz --strip-components 1 "bloodshot-$2/workspace.blood" "bloodshot-$2/scripts/BLOOD_SHA"
    ruby -e '
        paths = %w[workspace.blood scripts/BLOOD_SHA]
        abort unless paths.all? { |p| File.lstat(p).file? && File.size(p) <= 65_536 }
        versions = File.read(paths.first).scan(/^[ \t]*toolchain: "(\d+\.\d+\.\d+)"$/).flatten
        revision = File.read(paths.last).strip
        abort unless versions.one? && revision.match?(/\A[a-f0-9]{40}\z/)
        puts "#{versions.first} #{revision}"
    '
    exit
fi
if [[ $1 == cli ]]; then
    bsdtar -xzf /in/cli.tar.gz bloodshot
    if [[ -d /ff ]]; then export LD_LIBRARY_PATH=/ff; fi
    version=$(./bloodshot --version)
    printf '%s\n' "$version"
    test "$version" = "bloodshot $2"
    exit
fi
mkdir /tmp/compiler
bsdtar -xzf /in/compiler.tar.gz -C /tmp/compiler blood blood-dev std-store
b=/tmp/compiler/blood
if [[ $1 == rewrite ]]; then
    # Only a pin-only preview with no notes may seed the automatic proposal.
    bsdtar -xzf /in/compiler.tar.gz -C /tmp/compiler share/migrations
    cp /inputs/{main,package}.blood .
    grep -Fxq "    toolchain: \"$3\"" package.blood
    export BLOOD_TOOLCHAIN=local
    "$b" --version | tee /tmp/version
    grep -Fq "blood $2 (" /tmp/version
    "$b" pkg update --offline 2>&1 | tee /tmp/update
    printf 'pkg: update: unchanged\n' | cmp - /tmp/update
    "$b" rewrite --from "$3" --to "$2" 2>&1 | tee /tmp/preview
    cmp /inputs/main.blood main.blood
    cmp /inputs/package.blood package.blood
    sed "s/toolchain: \"$3\"/toolchain: \"$2\"/" package.blood >/tmp/target
    rc=0
    diff -u --label package.blood --label package.blood package.blood /tmp/target >/tmp/expected || rc=$?
    test "$rc" = 1
    printf '\n1 file would change. Nothing written (re-run with --apply).\n' >>/tmp/expected
    cmp /tmp/expected /tmp/preview
    exit 0
fi
if [[ $1 == source ]]; then
    bsdtar -xzf /in/source.tar.gz --strip-components 1 "bloodshot-$3"
    grep -Fxq "$4" scripts/BLOOD_SHA
    grep -Eq "^[[:space:]]*toolchain: \"${5//./\\.}\"$" workspace.blood
    if [[ $2 != "$5" ]]; then
        ruby -i -pe 'sub(/toolchain: "[0-9.]+"/, %(toolchain: "#{ENV.fetch("TRIAL_VERSION")}"))' workspace.blood
    fi
    # Match the tagged workspace's library-only snapshot, without running its installer.
    bsdtar -xzf /in/pkg.tar.gz --strip-components 1 --exclude '*/tests' --exclude '*_tests.blood' \
        --exclude '*/abi/export_tests' --exclude '*/math/tex' --exclude '*/ui/android' --exclude '*/ui/app' \
        --exclude '*/ui/desktop' --exclude '*/ui/examples' --exclude '*/ui/inbox' --exclude '*/ui/ios' \
        --exclude '*/ui/terminal' --exclude '*/ui/web' "blood-$4"/pkg/{abi,ui,audio,color,timeline,noise,math,materials,motion}
    ruby -i -ne '
        next if /^\s*(Batch \{ name: "tests"|test_deps:)/
        gsub(/"[^"]*_tests\.blood",?\s*/, "")
        gsub(/,\s*\]/, "]")
        gsub(/,\s*exclude:\s*\[\s*\]/, "")
        print
    ' pkg/*/package.blood pkg/*/*/package.blood
else
    cp /inputs/package.blood .
    cp /inputs/main.blood main.blood
    cp main.blood original
fi
version=$("$b" --version)
printf '%s\n' "$version"
[[ $version == "blood $2 ("*"store vintage #"*")" ]]
store() {
    local slots=(/tmp/cache/v1/ws/*/f[0-9]*)
    test -d "${slots[0]}"
    printf 'Workspace store: %s\n' "${slots[@]}"
}
case $1 in
    source)
        if [[ ${VK_DRIVER_FILES:-} && $(clang -dumpversion) == 23.* ]]; then
            printf 'Scratch Linux build: retain warnings for deprecated builtins on Clang 23\n'
            sed -i '/linux: Link {/,/^        }/s/"-Werror"/"-Werror", "-Wno-error=deprecated-builtins"/' src/package.blood
        fi
        rc=0
        "$b" load . || rc=$?
        store
        if (( rc )); then
            [[ $2 == 0.0.24 && $3 == 0.1.1 && $5 == 0.0.23 ]] || exit "$rc"
            printf 'Retry with Bloodshot 0.1.1 compatibility edits\n'
            sed -i '/std.sys.IoKind.Denied => std.os.EACCES,/a\        std.sys.IoKind.NotPermitted => std.os.EPERM,' \
                src/project/doc/verify_package.blood src/project/media/plate_wire.blood
            sed -i 's/let h = hits\[hi\]$/let h = hits[hi].clone()/' src/verify/visual_text.blood
            "$b" load .
        fi
        "$b" build bloodshot.cli.main -o /tmp/shot --frozen
        # The release packaging step stamps this field. A source build does not.
        /tmp/shot --version | grep -Fx 'bloodshot 0.0.0-local'
        "$b" build bloodshot.copper_relay.main -o /tmp/relay
        printf 'Source build passed\n'
        mkdir -p target
        /tmp/relay --still /tmp/frame.png --at f90 --match-render
        magick identify -format '%wx%h %k\n' /tmp/frame.png | awk 'NR == 1 && $1 ~ /^[1-9][0-9]*x[1-9][0-9]*$/ && $2 > 1 {print; ok=1} END {exit !ok}'
        sha256sum /tmp/frame.png
        printf 'Preview: '
        magick /tmp/frame.png -resize 640x360 -strip png:- | base64 -w0
        printf '\n' ;;
    hello|language)
        # Only the sandboxed part of the repository replay, never the host download block.
        bash -euo pipefail -c 'b=/tmp/compiler/blood; source /inputs/replay' | tee log
        count=1 runs=2
        if [[ $1 == language ]]; then count=3 runs=11; fi
        test "$(grep -Fxc "ok listed=0 picked=$count executed=$count passed=$count failed=0 skipped=0 refused=0" log)" = "$runs"
        if [[ $2 != 0.0.22 ]]; then store; fi ;;
    regressions)
        mkdir /work
        cp /inputs/*.blood /work/
        export v=$2
        # shellcheck disable=SC1091
        source /inputs/replay ;;
    *) exit 2 ;;
esac
