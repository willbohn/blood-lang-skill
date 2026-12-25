# Blood-style video sample

`render_sample.py` draws a 12-second, 1920×1080, 30 fps clip in the launch-video style described in the [design guide](../../references/design.md). It needs Pillow and ffmpeg and writes no frame files. It's an optional example, not a required step, and runs the same from any shell or agent. The guide lists other ways builders make demos.

## Fonts

- **Monospace:** `openmono-regular-latin.woff2` from the Blood repository at `site/vendor/landing-base/public/fonts/`. OpenMono is Anomaly's typeface under the SIL Open Font License, and the licence file is in the same folder. Fetch only that folder with a sparse checkout into an empty directory.
- **Serif:** any high-contrast Didone. Tested with Bodoni Moda from the AUR `ttf-google-fonts-git` package; Bodoni Moda is also OFL. The launch video's face is unidentified.

## Run

From this directory:

```sh
python render_sample.py --mono path/to/openmono-regular-latin.woff2 \
  --serif "/usr/share/fonts/bodoni-moda/BodoniModa[opsz,wght].ttf" --out sample.mp4
```

On 2026-12-26 this took about 70 s on a Framework 13 and produced a 12.0 s H.264 and AAC file. Check `ruff check render_sample.py` and `pyright render_sample.py` after changes.

## Result

A vision model compared four sample frames with the matching reference frames and rated them 3, 3, 3 and 4 out of 5. It found no layout bugs. The remaining gaps are liquid, particles, glowing diagrams and stronger bloom, which need real compositing. The red card's lower-left background measured rgb(214, 54, 39) against the reference's rgb(216, 47, 34).

The benchmark card uses the site's published regex result: 36.3 ms for Blood against 86.2 ms for ripgrep 14 on a 50 MB log. It keeps the caveat on screen. Don't present the sample as an official Anomaly video.
