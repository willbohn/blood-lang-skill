# Linux Desktop Apps (`pkg/ui`) and Electron-to-Blood Migrations

**Source-inspected 2027-01-02 UTC.** This guide summarizes verified Linux `pkg/ui` build, runtime, packaging, and coexistence invariants drawn from:

- [`anomalyco/blood` `v0.0.30` (`c28f0905`)](https://github.com/anomalyco/blood/tree/c28f09053cb2fdabfd3bd6ee6aa8222ad3614309) — [`pkg/ui/linux/AGENTS.md`](https://github.com/anomalyco/blood/blob/c28f09053cb2fdabfd3bd6ee6aa8222ad3614309/pkg/ui/linux/AGENTS.md) and [`pkg/ui/linux/shaders_wgsl.h`](https://github.com/anomalyco/blood/blob/c28f09053cb2fdabfd3bd6ee6aa8222ad3614309/pkg/ui/linux/shaders_wgsl.h)
- [`anomalyco/hex` `blood` branch (`47a06fa6`)](https://github.com/anomalyco/hex/tree/47a06fa6c42874e68e044fc0fa14aacce4c092a0) — [`docs/linux-and-windows.md`](https://github.com/anomalyco/hex/blob/47a06fa6c42874e68e044fc0fa14aacce4c092a0/docs/linux-and-windows.md) (Blood Hex `4.0.0-beta.45` release track)

Unless explicitly labeled **Executed**, entries here reflect upstream source inspection, not a live Wayland/X11 GUI replay from this repository. Do not treat a successful `--headless-render` PNG or Mesa Lavapipe run as proof of live compositor, microphone, hardware Vulkan, or global hotkey behavior.

## Linux `pkg/ui` toolchain and packaging invariants

### Compiler, `wgpu-native`, and `BLOOD_CC`

- **Clang 19+ required for C23 `#embed`.** `pkg/ui/linux/shaders_wgsl.h` embeds `shaders.wgsl.inc` directly with `#embed "shaders.wgsl.inc" suffix(,)`. Keep the `.inc` suffix so Blood's native object cache tracks it as a header dependency. On older distros, auto-detect `clang-19` through `clang-24` if unversioned `clang` predates 19.
- **Pinned `wgpu-native` v29.0.1.1.** `pkg/ui/linux` targets the `gfx-rs/wgpu-native` `v29.0.1.1` C ABI (`webgpu/webgpu.h`, `webgpu/wgpu.h`, `libwgpu_native.so`). Verify the Linux x86-64 release ZIP against SHA-256 `95a4d90c071005a98d03eab348beaa6b07e16eb00d1dcdb9f8348f75eb97ec5a` before extraction (see the [Bloodshot setup](bloodshot.md) for isolated staging).
- **Use a `BLOOD_CC` wrapper for vendored headers and link flags.** Blood strips `CPATH` and `C_INCLUDE_PATH` when compiling native packages. Wrap the C compiler via `BLOOD_CC` to inject `-DUI_LINUX_HAS_WGPU=1 -I<prefix>/include` on compile invocations and `-L<prefix>/lib -Wl,-rpath,$ORIGIN -Wl,-rpath,$ORIGIN/../lib` on link invocations only (plus optional `-lggml-vulkan -lvulkan` when linking a Vulkan static archive).
- **Never leak build-tree `.toolchain` paths into `RUNPATH`.** Verify with `readelf -d` / `ldd` that packaged binaries and shared objects resolve bundled libraries relative to `$ORIGIN` or `$ORIGIN/../lib`, contain no `.toolchain` or checkout paths, and have zero `not found` entries.
- **Never mark `$ORIGIN`-dependent binaries `setgid` (e.g., `setgid input`).** On Linux, glibc sets `AT_SECURE=1` for setuid/setgid executables, which disables `$ORIGIN` expansion in `RUNPATH` and breaks loading bundled `libwgpu_native.so` or helper `.so` files beside the binary. Grant Wayland `/dev/input/event*` access via user group membership or use a desktop portal instead.

### Runtime libraries and Wayland/KDE integration

- **Build/runtime libraries for `pkg/ui/linux`:** Wayland (`wayland`), XCB (`libxcb`, optional `libxcb-randr0`), `libxkbcommon`, FreeType (`freetype2`), HarfBuzz (`harfbuzz`), Fontconfig (`fontconfig`), and `vulkan-icd-loader` plus a Vulkan ICD (`vulkan-radeon`, `vulkan-intel`, `nvidia-utils`, or `vulkan-swrast` / Lavapipe for software rendering).
- **Window roles:** Standard windows use `xdg-shell`. `FloatingPanel` and `OverlayHud` use `zwlr_layer_shell_v1` when advertised (falling back to `xdg-shell` on GNOME or other compositors without layer-shell, and X11 if Wayland fails).
- **KDE Plasma focused-app detection:** On Plasma 6.7 and older, add `X-KDE-Wayland-Interfaces=org_kde_plasma_window_management` to the `.desktop` file so the compositor authorizes focused-window queries (`app_id`, falling back to X11 `WM_CLASS` for XWayland windows).
- **Global hotkeys and control sockets:** On X11, apps can use `libX11`/`libXtst` (`XRecord`). On Wayland, direct `evdev` (`/dev/input/event*`) requires `input` group membership and `inotify` hotplug watching; `xdg-desktop-portal` `GlobalShortcuts` removes that group requirement once wired. Expose a local Unix domain control socket (e.g., `$BLOOD_HEX_HOME/ctl.sock`) for scriptable actions (`toggle`, `state`, `history`, `quit`) and compositor-bound shortcuts without requiring `evdev` privileges.
- **Wayland clipboard and paste injection order:** Copy via `wl-copy` / `wl-paste` (failing closed on symlinked/oversized image payloads), then inject paste chords in order:
  1. `wtype`
  2. XDG `org.freedesktop.portal.RemoteDesktop` (via `dlopen("libdbus-1.so.3")`; persist v2 restore token `0600`, use `NotifyKeyboardKeycode` on KDE Plasma and `NotifyKeyboardKeysym` on GNOME/others, and do not fall back on ambiguous in-flight failures to avoid double-pasting)
  3. `ydotool`
  On X11, use `xclip` / `xsel` with `XTest` (`libXtst.so.6`) or `xdotool`.
- **Headless verification:** Prefer `--headless-render` (and `--headless-daemon` `ctl screenshot` when supported) under software Vulkan (Lavapipe) for deterministic CI and packaging checks. Live Wayland/X11 window readback is unsupported on `pkg/ui/linux` snapshots where `target_tex` is allocated only for headless surfaces.

## Electron-to-Blood assessment and security boundary

### Pre-alpha security boundary

Blood is pre-alpha with unaudited cryptography and TLS. Never replace security-critical software (password vaults such as Bitwarden, or OpenSSH key/crypto handling) or closed-protocol proprietary clients with pure-Blood cryptography or reverse-engineered TLS.

When building native Blood desktop utilities on Linux, keep crypto, authentication, and network trust boundaries inside audited OS components:

| Boundary | Preferred pattern | Avoid in pre-alpha Blood |
|---|---|---|
| SSH / remote shells | Spawn `/usr/bin/ssh` via `pkg/pty` + `pkg/vt`; parse `~/.ssh/config` only | Reimplementing SSH transport, key parsing, or agent crypto |
| HTTPS / API clients | Delegate TLS/HTTP to system `libcurl` FFI or OS `curl` | Unaudited pure-Blood TLS or custom cert validation |
| Local daemons / GPUs | Talk to local Unix sockets (e.g., rootless Podman `podman.sock`) or spawn audited local binaries (e.g., `ncnn-vulkan` subprocesses) | Bundling unmaintained Electron/Node runtimes for thin UIs |

Notable community patterns and caveats (ecosystem survey 2027-01-02 UTC, **not executed** in this repository):

- **Strong crypto delegation:** [`didntchooseaname/focus`](https://github.com/didntchooseaname/focus) verifies releases with `SHA256SUMS.txt` plus `.minisig` and delegates TLS to system `curl`; [`antonsxh/vena`](https://github.com/antonsxh/vena) delegates Matrix E2EE/TLS to `matrix-rust-sdk` via FFI; [`bontempa/hemodock`](https://github.com/bontempa/hemodock) uses OpenSSH and `curl`.
- **Reusable Linux UI references:** [`Steven-N/bmd`](https://github.com/Steven-N/bmd) builds offline GFM/Mermaid/LaTeX over `pkg/ui` (with a Linux icon stub); [`nathbns/hemopty`](https://github.com/nathbns/hemopty) exercises `pkg/ui` + `pkg/pty` + `pkg/vt` on Wayland/X11+Vulkan (release lacked `SHA256SUMS`).
- **Release-integrity, TLS, and ToS caveats:** [`anomalyco/switchblade`](https://github.com/anomalyco/switchblade) `v0.1.45` published `.sha256` files for macOS/Windows while omitting them for Linux assets; [`binoverfl0w/bludcord`](https://github.com/binoverfl0w/bludcord) uses pure-Blood `http`/`tls` and documents Discord third-party client ToS ban risk; [`root-daemon/blood-slack`](https://github.com/root-daemon/blood-slack) is currently a macOS-only `native/mac.m` seed using pure-Blood `http`/`tls` (and unofficial Slack session-token clients carry workspace/ToS enforcement risk).
- **Measure before rewriting:** Verify whether slowness comes from the renderer or a backend/gateway queue before replacing an Electron shell—a native UI will not fix backend stalls. Also check whether an Electron package bundles the underlying CLI binary or model weights before uninstalling it.

### Side-by-side coexistence and instant rollback

When migrating a daily-driver desktop app (such as Rust Hex to Blood Hex), keep both installs disjoint until live desktop behavior is proven:

1. **Disjoint install paths:** Install under `/opt/<app>/{bin,lib,share}` with a `/usr/bin/<app>` symlink and its own `.desktop` entry and icon—no `conflicts=` against the existing package.
2. **Separate state home:** Store new state in its own directory (e.g., `~/.blood-hex` vs `~/.local/share/hex`), leaving legacy data read-only for rollback.
3. **One-way non-destructive import:** Import legacy settings explicitly (e.g., `--import-hex`) without mutating the source directory.
4. **Shared heavy assets:** Reuse immutable/large model directories (e.g., `~/.local/share/hex/models`) rather than duplicating multi-gigabyte weights.
5. **Service-level switch & rollback:** Use systemd user unit `Conflicts=` (e.g., `Conflicts=hex.service`) so starting the new service stops the old one cleanly and reverting is a single `systemctl --user` disable/enable cycle.

## Arch Linux `pacman` and manifest-driven updates

For signed or manifest-driven vendor releases (e.g., `https://anoma.ly/release/<app>/desktop/<channel>.json`):

1. **Gate every candidate before building:** Verify expected `schema`, `app`, `artifact`, and `channel`; require `rollout_percent == 100`; reject any version listed in `revoked_versions`; enforce HTTPS origin, exact byte size, and SHA-256 (plus Ed25519 signature verification via `openssl pkeyutl -verify` whenever a signature target is published). Refuse downgrades and same-version binary byte mismatches.
2. **Transform prerelease versions carefully for `vercmp`.** In Arch Linux's `vercmp`, an underscore sorts **after** the final release:
   - Wrong: `vercmp 4.0.0_beta.45 4.0.0` returns `1` (`4.0.0_beta.45 > 4.0.0`) — blocks upgrading to `4.0.0`!
   - Right: drop the hyphen before `alpha`, `beta`, or `rc`: `4.0.0-beta.45` → `4.0.0beta.45`, so `vercmp 4.0.0beta.9 4.0.0beta.45` is `-1` and `vercmp 4.0.0beta.45 4.0.0` is `-1`.
3. **Automatic beta-to-stable graduation:** In `auto` channel mode, fetch both `beta.json` and `stable.json`. Ignore `stable.json` while it publishes an older major generation (e.g., Rust `3.x`); once `stable.json` ships a non-revoked, `rollout_percent == 100` Blood release whose `vercmp`-normalized version is `>=` the beta candidate, graduate automatically to `stable`.
4. **Update tooling safety:** Build `.pkg.tar.zst` unprivileged, run `namcap`, verify `RUNPATH` and `ldd` before installing, and serialize `--apply` invocations with a per-user `flock` (e.g., `/run/user/$UID/<app>-update.lock`). In Topgrade or similar maintenance hooks, invoke the updater under `/usr/bin/python -I` so user-site packages cannot shadow stdlib verification code.

## Unknowns and verification limits

- Live hardware Vulkan, PipeWire/PulseAudio capture, `evdev` global hotkeys, and desktop `RemoteDesktop` portal consent flows on Arch Linux were **not** exercised during this guide update.
- `pkg/ui/linux` live-window readback, AT-SPI accessibility (off by default: `UI_LINUX_A11Y_ENABLED = 0`), and `xdg-desktop-portal` `GlobalShortcuts` remain upstream parity items as documented in [`anomalyco/hex` `docs/linux-and-windows.md`](https://github.com/anomalyco/hex/blob/47a06fa6c42874e68e044fc0fa14aacce4c092a0/docs/linux-and-windows.md).
- Electron replacement candidates beyond officially supported Blood Hex and standalone CLI tools require per-app evaluation of license, protocol stability, Linux `pkg/ui` readiness, and Terms of Service before migrating.
