# Build Bloodshot 0.1.2 on Linux

Use the [packaged CLI](https://github.com/anomalyco/bloodshot/releases/tag/v0.1.2) to check startup. To build a film, use the source archive and its [workspace](https://github.com/anomalyco/bloodshot/blob/v0.1.2/workspace.blood). Neither is required for ordinary Blood work.

## Compiler compatibility

For a new film in Bloodshot 0.1.2, use the [tagged workspace](https://github.com/anomalyco/bloodshot/blob/v0.1.2/workspace.blood) and its declared Blood 0.0.23, not the guide's standalone compiler. Keep existing films on their recorded tools and assets. A successful repair in a copy does not change that default.

Package revision: `f3fc22cb0beab5bef698feaf274a7d472deb61af`. Platform: Arch Linux x86-64. Dates are UTC. The build covers the source CLI and Copper Relay. The still is one inspected frame, not playback, audio sync or full verification. The packaged CLI has a separate startup check. Missing combinations are untested.

| Bloodshot | Blood | Role | Source | Still | Store | Checked |
|---|---|---|---|---|---|---|
| 0.1.2 | 0.0.23 | declared | built | inspected | f36 | 2027-01-02 |
| 0.1.2 | 0.0.30 | trial | blocked | not run | f52 | 2027-01-02 |

**Declared pin.** Both source targets built with the Linux Clang warning exception below and no Blood language source edits. The source CLI printed `bloodshot 0.0.0-local`. The 1920×1080 `f90` still was rendered twice; the inspected preview had legible “Send” and “Receive” labels and an orange marker near the receiver. This does not establish motion, contact timing or audio behavior. The verified Linux CLI archive, extracted in full in a separate offline sandbox, printed `bloodshot 0.1.2` using its bundled FFmpeg libraries without a library-path override. Startup does not test project commands.

**Newer compiler trial.** Raising only the workspace pin to 0.0.30 stopped at `blood load .`: six definitions refused, with two immutable-borrow mutations in the pinned UI package, two missing `NotPermitted` cases, and escaping views in visual-text code and a review test. No build or still followed. Keep the working 0.0.23 compiler and package snapshot. This was not a migration and does not contradict the standalone 0.0.30 replay.

## Historical compatibility: Bloodshot 0.1.1

Same package revision, on Arch Linux x86-64. Keep the earlier setup for existing 0.1.1 films.

| Bloodshot | Blood | Role | Source | Still | Store | Checked |
|---|---|---|---|---|---|---|
| 0.1.1 | 0.0.23 | declared | built | inspected | f36 | 2026-12-30 |
| 0.1.1 | 0.0.24 | trial | repaired | inspected | f37 | 2026-12-26 |
| 0.1.1 | 0.0.25 | trial | repaired | inspected | f37 | 2026-12-27 |
| 0.1.1 | 0.0.26 | trial | blocked | not run | f43 | 2026-12-29 |
| 0.1.1 | 0.0.27 | trial | blocked | not run | f47 | 2026-12-30 |
| 0.1.1 | 0.0.28 | trial | blocked | not run | f47 | 2026-12-30 |

The 0.0.25 trial needed the same three source edits as 0.0.24. On 0.0.26 those edits still left `View.col_rev` and `View.row_rev` blocked in the pinned UI package. Do not replace the snapshot to make a trial pass.

**Rechecked 2026-12-30 UTC.** The declared compiler built both targets with the Linux Clang warning exception below and no Blood source repairs. The Copper Relay still at 1.500 s was 1920×1080 and matched the earlier digest. The inspected preview showed legible “Send” and “Receive” labels despite the Fontconfig warning. A separate packaged CLI startup printed `bloodshot 0.1.1`; it did not verify the film.

Both newer pin-only trials refused five definitions at `blood load .`: two mutable borrows in the pinned UI package (`View.col_rev` and `View.row_rev`), two missing `NotPermitted` cases and one escaping view in `record_word_collision`. Neither reached a build or still. Keep the declared pin and package revision; these probes do not establish a migration or a standalone compiler failure.

## Run the source launcher

For [Bloodshot 0.1.2](https://github.com/anomalyco/bloodshot/releases/tag/v0.1.2), verify `bloodshot-source-0.1.2.tar.gz` against its release checksum, then extract it in a disposable workspace. The [tagged setup](https://github.com/anomalyco/bloodshot/blob/v0.1.2/docs/setup.md#install-from-source) documents `./scripts/bloodshot setup`; review the [setup script](https://github.com/anomalyco/bloodshot/blob/v0.1.2/scripts/install-toolchain.sh) before using it to fetch pinned tools and packages. Use an isolated home and cache and switch to offline builds after setup. If `pkg/abi` is missing, repeat full setup in a fresh copy. `setup --no-pkg` skips the workspace packages. The local checks used the isolated archive replay below, not the installer or launcher setup.

Check the [launcher overrides](https://github.com/anomalyco/bloodshot/blob/v0.1.2/scripts/resolve-blood.sh) in that scratch shell:

```sh
unset BLOOD_TOOLCHAIN BLOOD_DB
export BLOOD_OFFLINE=1
export BLOOD_BIN="$PWD/.toolchain/blood-0.0.23-$(cut -c1-9 scripts/BLOOD_SHA)/bin/blood"
export BLOOD_STD_STORE="${BLOOD_BIN%/*}/std-store"
grep toolchain workspace.blood
test -s "$BLOOD_STD_STORE/sysroot.k2" && "$BLOOD_BIN" --version
```

Stop if the store is missing or the versions disagree. Use `./scripts/bloodshot` for a source film. The standalone CLI can start without being able to verify that film.

## Replay Copper Relay

Use the [first-film lesson](https://github.com/anomalyco/bloodshot/blob/v0.1.2/skills/bloodshot/references/first-film.md) and the [film source](https://github.com/anomalyco/bloodshot/blob/v0.1.2/src/examples/flagship/copper_relay.blood). Keep the Vulkan driver and wgpu libraries available to the film even when you bypass the launcher. The sequence below was exercised on 0.1.1; the 0.1.2 native replay checked only one still.

```sh
./scripts/bloodshot verify copper_relay
./target/copper_relay --stills target/hit --at f89,f90,f91 --json
./target/copper_relay --still target/pose.png --at f90
```

For project-wide checks, also run `./scripts/bloodshot check`. The film verifier alone does not check the whole workspace.

Require `CLEAN` and the expected frame count. For a finding, run `./scripts/bloodshot verify copper_relay --json`, locate the first failing rule and inspect the adjacent frames. A clean CPU check cannot tell you whether contact reads clearly. Compare `target/hit/f90.png` with the single pose in `target/pose.png` to distinguish motion blur from placement.

Once the stills look right, render a short range to a fresh path. The end frame is exclusive.

```sh
./scripts/bloodshot render copper_relay target/hit.mp4 --from f60 --to f120
ffprobe -v error -count_frames -show_entries stream=codec_name,width,height,nb_read_frames,r_frame_rate,duration -of compact target/hit.mp4
```

**Observed on Bloodshot 0.1.1, Arch Linux x86-64, 2026-12-26 UTC.** With software Vulkan and the Clang adjustment below, the source replay checked 150 frames with zero findings. The gap at f89 closed at f90. The shuttered pin had a softer edge than the single pose. The receiver brightened at f91. The clip contained 60 H.264 frames at 1920×1080 and 60 fps, plus one second of AAC. Contact falls at clip frame 30 (0.50 s). The decoded audio level rose there, but that doesn't establish perceived sync.

If the `frames` helper cannot find `wand/MagickWand.h`, inspect the film’s PNGs instead. They show source frames, not the decoded video.

## Check your own film

Start with [Anomaly's filmmaking guide](https://github.com/anomalyco/bloodshot/blob/v0.1.1/skills/bloodshot/SKILL.md) for direction, camera, sound and rendering. Pick one event you can test. Derive the pose and sound cue from the same clock so seeking back to a frame gives the same result.

Follow the [delivery QA guide](https://github.com/anomalyco/bloodshot/blob/v0.1.1/skills/bloodshot/references/qa.md) at the final size, frame rate and shutter settings. Check the full verifier report, inspect the decoded frames around cuts and fast motion, and watch and listen at delivery speed. Report what you actually saw and heard, including any skipped audio or flash checks. Keep generated media out of Git.

## Separate the two compilers

**Historical comparison, 2026-12-26 UTC, Arch Linux x86-64.** Keep the declared pin for the control. Use a new copy for each trial. Never lower a project's pin to fix a media build. Give each copy its own empty `HOME`, `BLOOD_CACHE_DIR`, compiler and matching `std-store`. Unset `BLOOD_TOOLCHAIN` and `BLOOD_DB`. Run `blood --version` and `blood load .` in the workspace root. Inspect the actual store under `BLOOD_CACHE_DIR/v1/ws/<key>`.

| Trial | Driver and store | Result |
|---|---|---|
| Declared pin | `blood 0.0.23 (#304e45c1, store vintage #ce5d0f30)`, `f36` | Loaded without Blood language edits. Built the CLI and Copper Relay. |
| Only the pin raised | `blood 0.0.24 (store vintage #e480e909)`, `f37` | Load refused two incomplete matches and an escaping view. |
| Same 0.0.24 copy after the repairs below | `f37` | Loaded and built both targets. |

**Linux dependencies.** Follow the [tagged setup notes](https://github.com/anomalyco/bloodshot/blob/v0.1.2/docs/setup.md#linux-headless). The [isolated replay](https://github.com/willbohn/blood-lang-skill/blob/main/ci/trial.sh) restores the 15 library packages from [the revision in scripts/BLOOD_SHA](https://github.com/anomalyco/blood/tree/f3fc22cb0beab5bef698feaf274a7d472deb61af), not the latest package tree. It doesn't run the installer. The Arch replay used the host's FFmpeg 9.1 headers and libraries, read-only overlays for [wgpu-native v29.0.1.1](https://github.com/gfx-rs/wgpu-native/releases/tag/v29.0.1.1) under `/usr/include` and `/usr/lib`, and Lavapipe via `VK_DRIVER_FILES=/usr/share/vulkan/icd.d/lvp_icd.json`. With Clang 23.1.7 the scratch copies retained `-Werror` but added `-Wno-error=deprecated-builtins` in the Linux `c_flags` in `src/package.blood`. This is a host workaround, not a change to the film.

**Standalone CLI, historical 0.1.1 setup.** The binary needs `libswscale.so.9`, not the host's `.10`. Following the [Linux dependency record](https://github.com/willbohn/blood-lang-skill/pull/17), verify the signatures of the archived Arch packages `ffmpeg 2:8.1.2-11`, `libbluray 1.4.0-2`, `libjxl 0.12.0-1` and `x265 4.2-2`. Extract them into a private prefix. Set `LD_LIBRARY_PATH` to its `usr/lib` only for this binary. `bloodshot --version` printed `bloodshot 0.1.1`. Don't symlink incompatible library versions.

## Compiler compatibility on 0.0.26

**Rechecked 2026-12-29 UTC.** Bloodshot 0.1.1 on its declared 0.0.23 compiler
loaded, built both source targets and produced the same Copper Relay frame at
1.5 seconds. The Linux warning exception above was active. Fontconfig warned,
but both labels were legible. The packaged CLI was not retested.

In a separate copy with the same libraries and the pin raised to 0.0.26
(`f43`), `blood load .` refused five definitions. Two UI helpers mutated a read
parameter, two matches lacked `NotPermitted` and a view escaped. This was a
pin-only compatibility probe, not a completed rewrite. Keep media on its
declared compiler. Do not apply the old workaround below as a general
migration.

## Repair the historical 0.0.24 trial

1. In `workspace.blood` set `toolchain: "0.0.24"`. Keep the tagged package snapshot. `non_exhaustive_match` at `src/project/doc/verify_package.blood:35:5` and `src/project/media/plate_wire.blood:94:5` means both error mappings lack `std.sys.IoKind.NotPermitted => std.os.EPERM,`. Add that arm in each. Keep `Denied` mapped to `EACCES`.
2. At `src/verify/visual_text.blood:174:24`, `..h` carries a borrow back into `hits`. To repair `view_escapes`, change the binding on line 168 to `let h = hits[hi].clone()`. This owns the record before replacing the element.
3. Repeat `blood load .`. Build and run from the workspace root in the isolated environment. Create `target` for the film's WAV file.

```sh
mkdir -p target
blood build bloodshot.cli.main -o ./target/shot --frozen
./target/shot --version
blood build bloodshot.copper_relay.main -o ./target/relay
./target/relay --still target/frame.png --at f90 --match-render
```

**Inspected output.** The unstamped source CLI printed `bloodshot 0.0.0-local` on both builds. Each frame at 1.500 seconds was 1920×1080 with 5,810 colors and SHA-256 `c7c0f6fad324cadf2e3fe53232060f05d923a5da8b4ff607cf628ec4450bbc69`. In both 640×360 previews the orange pin appears to touch the receiver rim. “Send” and “Receive” were legible despite a missing default Fontconfig configuration warning. This comparison covers one frame, not playback, audio sync, or the full verifier.
