# Blood design and media style

Checked 2026-12-26 UTC. Blood has two official looks: the website and the launch video. Bloodshot is Anomaly's media tool, not a style. Community work borrows from both looks. Treat this file as observation, not a published brand guide.

## Sources and authority

| Source | Status | What it settles |
| --- | --- | --- |
| [Site source](https://github.com/anomalyco/blood/tree/ed2389c69164bd5570c3afa6f908b45bb836d06f/site) | Official, MIT | Colours, fonts, spacing, easing, code colouring |
| [Launch video](https://x.com/kitlangton/status/2135472599459320165), Kit Langton, 2026-12-22, 3:44 | Official | Video register. Frames checked every 7 s |
| [dax on media tools](https://x.com/thdxr/status/2135473786283495887) | Staff commentary | Anomaly plans to write its media production tools in Blood |
| [Made with Bloodshot](https://x.com/ryanvogel/status/2136279464778563726), [Bloodshot breakdown](https://x.com/ryanvogel/status/2134985137825759532) | Staff demos | Bloodshot output is a VFX reel and a colourful 3D diorama, unlike the launch video |
| [buildwithblood.com](https://buildwithblood.com/) | Independent community directory | Community variants. Its metrics are self-reported |
| [Blood Oath](https://x.com/baronunread/status/2136420709869990100), [Bone Native](https://x.com/TunaCookie_/status/2136409884098969951), [directory promo](https://x.com/idleshubh/status/2136136128998830164) | Community | What imitators borrow and add |

Bloodshot was unreleased on 2026-12-26. Ryan Vogel posted ["bloodshot is coming"](https://x.com/ryanvogel/status/2135037575601717626) on 2026-12-21, and dax [replied](https://x.com/thdxr/status/2135809247195844742) "we'll get bloodshot out today" on 2026-12-23. That day Anomaly added a [Thorn registry entry](https://github.com/anomalyco/thorn-packages/blob/main/bloodshot/package.json): "Deterministic GPU motion graphics and film studio CLI", proprietary licence, Linux x86-64 and Apple Silicon. Its source, `github.com/anomalyco/bloodshot`, still returned 404. Several unrelated community tools also use the name.

## Web and docs register

| Token | Value from `site/` |
| --- | --- |
| Ground | `#090909` page, `#0a0a0a` sections |
| Red | `#dc1f3a`. Kicker red `#e8324c` |
| Ink | Headings `#f2f2f2`, secondary `#8a8a8a`, tertiary `#686868` |
| Rule | `#262626`, 1 px |
| Body and code | `OpenMono Kinky`, about 15–16 px, line height 1.65 |
| Section headings | `OpenMono Cond` 500, uppercase, tracking 0.005–0.04 em |
| Wordmark | `Anton`, red, with a red drop glyph |
| Spacing | 8, 16, 32, 48 and 128 px. Content width 1200 px plus `clamp(16px, 4vw, 48px)` gutters |
| Easing | `cubic-bezier(0.22, 1, 0.36, 1)` and `cubic-bezier(0.2, 0.6, 0.3, 1)`. Colour changes take 0.12–0.2 s |
| Springs | `ui.motion.sample`: omega is 2π divided by duration; zeta is 1 minus bounce |

OpenMono is Anomaly's typeface, built on Iosevka, under the SIL Open Font License. The font folder also ships Anton and IBM Plex Mono under the same licence. The source includes a pink, rounded "hemo" theme. Don't use it as the default.

Layout patterns:

- Prose is lowercase with full stops. Section headings are uppercase.
- Code sits directly on the ground with no panel. Keywords are red, identifiers near white, types grey, punctuation dark grey. Strings stay white.
- Use red only for the thing to look at: keywords, active-tab underline, links, warning text, speedups and highlighted tokens.
- Highlighted terms get rough-edged red stamp labels. The active tab gets a slightly uneven red underline.
- Diagrams use thin red curves from a dot on a code line to a ringed node, with a white label over a grey identifier.
- No cards, rounded corners or drop shadows. Use rules and whitespace, not boxes.
- The hero states the pre-alpha warning in red. Benchmark figures link to their measurements.

## Launch-video register

Confirmed from frames:

- **Canvas.** Black, sometimes with a faint dark-red cast. About half of each frame is empty.
- **Red.** Bright red with halation for Blood and active elements. Dim maroon for rivals and wireframes.
- **Titles.** Condensed, high-contrast, uppercase serif, Didone-like. The exact face is unidentified. Bodoni Moda narrowed by about 0.62–0.72 is a usable approximation.
- **Code.** Monochrome red monospace in natural case. Emphasise a token with a solid red box and dark text, or sweep a scanline across the code. There is no multi-colour syntax highlighting.
- **One full-screen inversion.** "NO MISTAKES." at about 3:08. Dark maroon serif on red-orange with a vignette and grain. The background measured about rgb(216, 47, 34) near the lower left.
- **Rebuilt interfaces.** Terminals, the OpenCode TUI and the editor are redrawn as red graphics, not screen recordings.
- **Physical metaphors.** Presses for compression, a falling cube that bends "NUMBERS", a sphere bouncing across platform ledges. The `'a` lifetime marks turn into spiders before the `view str` version appears.
- **Text.** Cards hold one to four words or one number. Display text is uppercase. Full stops only for deadpan finality.
- **Bookends.** A 3D *Shining*-style cold open with the mascot, and a mech stinger after the credits.

Verified timeline, sampled every 7 s:

| Time | Content |
| --- | --- |
| 0:00–0:11 | Hallway cold open, mascot in a Santa hat, "BLOOD" title over liquid |
| 0:14–1:03 | Benchmarks: terminal engine vs libghostty-vt, compression vs libdeflate, JSON vs simdjson, 1.52× vs ripgrep, one billion rows 0.79 s vs 1.15 s, OpenCode TUI, opening 10 ms vs Bun, Game Boy Advance emulator |
| 1:10–1:24 | "NUMBERS", "APPS", "SMALL" |
| 1:31–2:06 | Blood's own compiler and standard library, 150 ms, no garbage collector, `view str`, `needs { Clock }` |
| 2:13–2:34 | Cached pure test, model checker, task scheduler model, "7 of 7 CAUGHT" |
| 2:41–2:55 | Bloodshot timeline, gallery, `bloodshot project render film.json -o film.mp4` |
| 3:02–3:30 | "POINT YOUR AGENT", "NO MISTAKES.", "ROUGH EDGES", fade to a single red dot |
| 3:37 | Mech stinger |

From the model analysis, not checked frame by frame: there is a continuous narrator over an upbeat synth bed. Typing, presses and stamps get sound effects timed to speech and beats. Tempo was not measured. The model's own timestamps were wrong by up to two minutes, so use the table above.

## Community variants

| Work | Borrows | Adds |
| --- | --- | --- |
| Blood Oath | Near-black, one red, monospace, red stamp banners, pre-alpha warning | Blackletter title, halftone 3D props, synth-pop, no voice |
| Bone Native | Near-black, red, condensed uppercase, monospace | Ivory bone theme, dripping 3D numerals, device bezels |
| Directory promo | Near-black, red, condensed display, monospace slugs | Pixel mascot, warm cream text, chiptune |
| buildwithblood.com | Dark ground, red accent, monospace, ↗ links | Condensed display headline, pixel bars, tilted cards, stat counters |

## Rules

- Pick one register per piece. Web register for docs and pages. Video register for launch-style clips.
- Keep one accent: red on near-black. Use brightness and fill versus outline for hierarchy, not new colours.
- Lead with a concrete, sourced result. Keep the comparator, workload and "your workload will differ".
- Keep the pre-alpha and unaudited-crypto warning wherever capabilities are claimed.
- Rebuild interfaces as graphics. Use a raw capture only when the point is real output.
- Don't imply Anomaly made or endorsed the work. Don't reuse their footage, music, mascot or logo. The site code is MIT and the fonts are OFL; videos have no stated licence.
- Avoid multi-colour syntax themes, gradient meshes, glass cards, slow cross-dissolves, captions burnt in word by word, and horror clichés such as dripping fonts or splatter.

## Demo videos are optional

A project doesn't need a video. A README with real output, a benchmark table and a pinned version is enough. If you want a video, pick the simplest method that shows real behaviour. Nothing below depends on a particular agent, editor or model provider.

### How Blood builders make them

Checked 2026-12-26 from builders' own posts and repositories. None of the projects found used an AI video generator. One builder said so outright, and an Anomaly engineer pointed out that the team's 3D shots weren't from a video model.

| Method | Example | Use it for |
| --- | --- | --- |
| Record the real program | [clot](https://github.com/isthisben/clot) and [bloodcast](https://github.com/alexeira/bloodcast) are macOS screen recorders written in Blood. Bone Native used simulator recordings | Apps, UIs and CLIs where real output is the point |
| Scripted terminal session | A [VHS-tape recorder](https://github.com/evalexpr/bloodshot) written in Blood. [VHS](https://github.com/charmbracelet/vhs) itself works too | CLI demos that must replay identically |
| Motion graphics from a file | [Arteria](https://github.com/regueiroangel/arteria): one JSON scene in, one MP4 out. MIT, Linux, macOS and Windows, includes its own agent guide. Used for the [blood-htop demo](https://x.com/tedin777/status/2136073985725276223) | Titles, benchmark cards and explainers |
| Render the film in Blood | A [61-shot film](https://x.com/johnaf/status/2135780728621195309) with simulated liquid, using FFmpeg only to pack frames. A [72-second launch film](https://x.com/DecruxR/status/2135791860195131480) drawn and scored in Blood | When the video itself shows off Blood |
| 3D pipeline | Anomaly staff used [OpenCode, image generation, Baku, Blender and Bloodshot](https://x.com/Gsimone/status/2135322282876662228). [Baku](https://github.com/anomalyco/baku) is Anomaly's agent-driven headless Blender (GPLv3). Bloodshot is unreleased | VFX shots and 3D props |

These tools are community or staff projects, not part of Blood. Check each one's platform support and licence before depending on it. None was installed or tested for this guide.

### Make one

1. Script proof first: a hook, three to five result cards, one language idea, one caveat and a call to action. One idea per card. Use real numbers with their comparator and workload.
2. Capture or render. Record the real program, or render cards. This repository's [render_sample.py](https://github.com/willbohn/blood-lang-skill/blob/main/examples/media/render_sample.py) is a small Python and FFmpeg example. It makes a 12 s, 1080p clip in the launch-video style. It has no liquid, particles, 3D or score.
3. Generated footage is optional. Any text-to-video service can add atmosphere or B-roll, but these models garble text. Keep code, numbers and titles as rendered text laid over the footage. Say in the post if footage is AI-generated.
4. Check before sharing. Extract frames at the cut points with FFmpeg and look at them, or ask any image-capable model to compare them with the reference. Fix clipped or overlapping text first.

### Analyse a reference video

1. Work in an empty folder. Download with `uvx yt-dlp -f 'best[ext=mp4]/best' URL`, or save the file manually.
2. Shrink it: `ffmpeg -i in.mp4 -vf "scale=960:-2,fps=30" -c:v libx264 -crf 30 -c:a aac -b:a 64k small.mp4`. A 3:44 video came to about 10 MB. Many model APIs cap request size, and base64 encoding adds a third, so trim long videos into parts.
3. Give it to a model that accepts video with audio, such as a recent Gemini model, through whatever agent or API you use. Ask for timestamped segments, palette, type, motion, audio and on-screen text.
4. Verify against frames, because timestamps from video models can be wrong by minutes. Sample with `ffmpeg -i small.mp4 -vf "fps=1/7,scale=480:-2" f%03d.png`, tile the frames into a contact sheet, and keep only claims the frames support. Without a video-capable model, the contact sheet and an image-capable model give the visual half.
