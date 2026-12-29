# Build Bloodshot 0.1.1 on Linux

Use the [packaged CLI](https://github.com/anomalyco/bloodshot/releases/tag/v0.1.1) to check startup. To build a film, use the source archive and its [workspace](https://github.com/anomalyco/bloodshot/blob/v0.1.1/workspace.blood). Neither is required for ordinary Blood work.

## Separate the two compilers

**Executed 2026-12-26 UTC, Arch Linux x86-64.** The release archive pins Blood 0.0.23. Keep this pin for the control. Use a new copy for [Blood 0.0.24](toolchain.md). Never lower a project's pin to fix a media build. Give each copy its own empty `HOME`, `BLOOD_CACHE_DIR`, compiler and matching `std-store`. Unset `BLOOD_TOOLCHAIN` and `BLOOD_DB`. Run `blood --version` and `blood load .` in the workspace root. Inspect the actual store under `BLOOD_CACHE_DIR/v1/ws/<key>`.

| Trial | Driver and store | Result |
|---|---|---|
| Declared pin | `blood 0.0.23 (#304e45c1, store vintage #ce5d0f30)`, `f36` | Loaded without Blood language edits. Built the CLI and Copper Relay. |
| Only the pin raised | `blood 0.0.24 (store vintage #e480e909)`, `f37` | Load refused two incomplete matches and an escaping view. |
| Same 0.0.24 copy after the repairs below | `f37` | Loaded and built both targets. |

**Linux dependencies.** Follow the [tagged setup notes](https://github.com/anomalyco/bloodshot/blob/v0.1.1/docs/setup.md#linux-headless). The [isolated replay](https://github.com/willbohn/blood-lang-skill/blob/main/ci/trial.sh) restores the 15 library packages from [the revision in scripts/BLOOD_SHA](https://github.com/anomalyco/blood/tree/f3fc22cb0beab5bef698feaf274a7d472deb61af), not the latest package tree. It doesn't run the installer. Both builds used the host's FFmpeg 9.1 headers and libraries, read-only overlays for [wgpu-native v29.0.1.1](https://github.com/gfx-rs/wgpu-native/releases/tag/v29.0.1.1) under `/usr/include` and `/usr/lib`, and Lavapipe via `VK_DRIVER_FILES=/usr/share/vulkan/icd.d/lvp_icd.json`. For Clang 23.1.7 both scratch copies retained `-Werror` but added `-Wno-error=deprecated-builtins` in the Linux `c_flags` in `src/package.blood`. This is a host workaround, not a change to the film.

**Standalone CLI.** The binary needs `libswscale.so.9`, not the host's `.10`. Following the [Linux dependency record](https://github.com/willbohn/blood-lang-skill/pull/17), verify the signatures of the archived Arch packages `ffmpeg 2:8.1.2-11`, `libbluray 1.4.0-2`, `libjxl 0.12.0-1` and `x265 4.2-2`. Extract them into a private prefix. Set `LD_LIBRARY_PATH` to its `usr/lib` only for this binary. `bloodshot --version` printed `bloodshot 0.1.1`. Don't symlink incompatible library versions.

## Repair the latest trial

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
