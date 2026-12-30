# Bloodshot M1: Copper Relay on Linux

Executed 2026-12-26 UTC on Arch Linux x86-64 with glibc 2.44, Clang 23.1.7, FFmpeg 9.1 and Mesa 26.3.3 software Vulkan (Lavapipe). The standalone Bloodshot 0.1.1 CLI started with a private FFmpeg 8.1 library set. The source launcher verified Copper Relay and rendered its contact frames with Blood 0.0.23. Neither path required a system install.

## Release inputs

| Input | SHA-256 checked |
| --- | --- |
| [Bloodshot Linux x64 CLI](https://github.com/anomalyco/bloodshot/releases/tag/v0.1.1) `bloodshot-0.1.1-linux-x64.tar.gz` | `81e318b5fcd81b150e132d4a982801979933cabb27cb2b17d537fe5045decb1f` |
| Bloodshot `bloodshot-source-0.1.1.tar.gz` | `07a71dce12b05cf6eaecdfd7b53761c0291294b045ffbea80108f553305e95ff` |
| [Blood Linux x86-64](https://github.com/anomalyco/blood/releases/tag/v0.0.23) `blood-0.0.23-linux-x86_64.tar.gz` | `22bc7b4896607dfc0d69dab91db54416b94367b81646e77d12054f682866ec9a` |
| [Blood package snapshot](https://github.com/anomalyco/blood/tree/f3fc22cb0beab5bef698feaf274a7d472deb61af) `f3fc22cb0beab5bef698feaf274a7d472deb61af.tar.gz` | `c60354962c04f70e8a442c07977edf244d5383e2d626469df023f9e4fc55b4f9` |
| [wgpu-native v29.0.1.1](https://github.com/gfx-rs/wgpu-native/releases/tag/v29.0.1.1) `wgpu-linux-x86_64-release.zip` | `95a4d90c071005a98d03eab348beaa6b07e16eb00d1dcdb9f8348f75eb97ec5a` |

Bloodshot tag `v0.1.1` resolves to `ff7732d4d40683674059ffa9d87e336167136947`. The release checksums matched. The CLI's detached signature also verified with OpenSSL `pkeyutl -verify -rawin -pubin`, using the key from the checksum-verified release `install.sh` and the payload `anomaly.bloodshot.linux-artifact.v1\n<SHA-256>\n`. The installer was read, not run. The Blood `v0.0.23` tag resolves to the package snapshot above, which matches Bloodshot's `scripts/BLOOD_SHA`. The compiler identifies itself as `blood 0.0.23 (#304e45c1, store vintage #ce5d0f30)`.

## Standalone CLI versus source launcher

**Standalone, executed.** `readelf -d` showed a dynamic dependency on `libswscale.so.9`, `libavformat.so.62`, `libavcodec.so.62` and `libavutil.so.60`, among other system libraries. On this host `bloodshot --version` initially exited 127 because FFmpeg 9.1 provides `libswscale.so.10`, not `.9`. For the replay, unpack these signed [Arch Linux Archive packages](https://archive.archlinux.org/packages/) into a scratch prefix and set `LD_LIBRARY_PATH` to the prefix's `usr/lib` only for the CLI:

- `ffmpeg` `2:8.1.2-11`
- `libbluray` `1.4.0-2`
- `libjxl` `0.12.0-1`
- `x265` `4.2-2`

The package signatures checked against keys imported from the host's Arch keyring into a temporary GnuPG home. With that library path, `bloodshot --version` printed `bloodshot 0.1.1` and `bloodshot --help` listed a built-in `demo` alongside the viewer and media commands. Both exited 0. `bloodshot verify copper_relay` exited 2 and explicitly asked for Blood 0.0.23 and a project. The packaged demo is not the source build and verifier. The desktop viewer and standalone demo rendering were not tested.

**Source, documented and executed.** The tagged [Linux setup](https://github.com/anomalyco/bloodshot/blob/v0.1.1/docs/setup.md#linux-headless) calls for x86-64-v3 and glibc 2.27+ for the compiler, Clang with C23 `#embed`, Vulkan, wgpu-native, `glslc`, rsync, util-linux, FFmpeg 8.1+ with headers and zscale, and the listed UI, font and image libraries. `./scripts/bloodshot setup` in the extracted release staged the compiler, sealed standard library and 15 workspace packages in the scratch checkout. Skipping setup failed at `pkg/abi`.

Setup had network access for the pinned downloads. All subsequent runs used Bubblewrap 0.13.1 with `--unshare-all --die-with-parent --clearenv`, a scratch mount at `/work`, an isolated `HOME`, read-only system inputs and no host GPU devices. `WGPU_HOME=/work/wgpu` alone left `webgpu/webgpu.h` unavailable to the native build. Read-only overlays of the verified `wgpu/include` and `wgpu/lib` onto the sandbox's `/usr/include` and `/usr/lib` resolved that. Set `VK_DRIVER_FILES=/usr/share/vulkan/icd.d/lvp_icd.json` for software Vulkan. At that point the unmodified source still failed because Clang 23 treats the vector min/max builtins as deprecated and the Linux target uses `-Werror`. Adding `"-Wno-error=deprecated-builtins"` to the Linux `c_flags` in the disposable copy of `src/package.blood` let the build proceed without changing any film code. The built film linked `libswscale.so.10` and `libwgpu_native.so`. For direct film commands, keep the Vulkan and wgpu sandbox inputs mounted.

## Contact evidence

From the source workspace, with the setup above, the [tagged first-film lesson](https://github.com/anomalyco/bloodshot/blob/v0.1.1/skills/bloodshot/references/first-film.md) ran as follows:

```sh
./scripts/bloodshot verify copper_relay
./target/copper_relay --stills target/hit --at f30,f60,f89,f90,f91,f94 --json
./target/copper_relay --still target/pose.png --at f90
./scripts/bloodshot render copper_relay target/hit.mp4 --from f60 --to f120
ffprobe -v error -count_frames -show_entries stream=codec_name,width,height,nb_read_frames,r_frame_rate,duration -of compact target/hit.mp4
```

The CPU verifier returned `CLEAN (150 frames, 0 findings, 35 ms)`. The stills command reported all six requested frames. ImageMagick confirmed the three contact stills and the single-pose control were 1920×1080 PNGs. Visual inspection of a montage showed:

| Frame | Observation |
| --- | --- |
| f89 | A visible gap separates the orange pin and the dim receiver rim. |
| f90 | The apparent gap closes. The shuttered pin edge is softer and the rim slightly warmer than in the single-pose f90. |
| f91 | The pin stays beside the rim. The receiver's rim and center are visibly brighter. |

The guide's 52 pt center spacing is a geometry claim, not a measurement from the images. The clip had 60 H.264 frames at 60 fps and a one-second AAC stream. In the decoded audio, the 20 ms window starting at clip time 0.50 s had higher RMS than the window immediately before and after it. That places the transient near contact at clip frame 30, but it is not a listening or sample-accurate sync test.

The separate `./scripts/bloodshot frames target/hit.mp4 --around f30 --out target/landing.png --json` helper did not build on this host because `wand/MagickWand.h` was missing. The contact inspection instead used the PNGs exported directly by the film.

**Rechecked December 30, 2026.** The [tagged Linux manifest](https://github.com/anomalyco/bloodshot/blob/ff7732d4d40683674059ffa9d87e336167136947/tools/frames/package.blood) expects ImageMagick 6 headers and `MagickWand-6.Q16`. A Clang preprocessing probe with this host's ImageMagick 7.1.2 flags found `MagickWand/MagickWand.h`, not the legacy header. The helper was not rebuilt. Do not replace host libraries just for contact inspection. Use exported stills for source poses. To inspect the encoded clip instead, decode frame 30 directly with FFmpeg:

```sh
ffmpeg -n -v error -i target/hit.mp4 -vf 'select=eq(n\,30)' -frames:v 1 target/contact.png
```

Direct extraction was checked on the separate [wheel clip](../bloodshot-m2/README.md), not on a new Copper Relay render. The installed standalone CLI still does not substitute for the source workspace when building or verifying Copper Relay. Keep generated media and binaries out of Git.
