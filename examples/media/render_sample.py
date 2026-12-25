"""Render a 12-second, 1080p sample in the Blood launch-video style.

Usage: python render_sample.py --mono OPENMONO.woff2 --serif SERIF.ttf --out sample.mp4

Needs Pillow and ffmpeg. Frames stream to ffmpeg; nothing is written per frame.
The serif is an approximation: the launch video's display face is unidentified.
"""

import argparse
import math
import struct
import subprocess
import tempfile
import wave
from collections.abc import Callable
from dataclasses import dataclass
from functools import cache
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

W, H, FPS, SECONDS = 1920, 1080, 30, 12.0
CUTS = (2.6, 6.6, 10.2)
Colour = tuple[int, int, int]
RED: Colour = (236, 26, 26)
DIM: Colour = (90, 14, 14)
CAPTION: Colour = (168, 40, 34)
INK: Colour = (10, 4, 4)
MAROON: Colour = (44, 6, 6)
PUNCH: Colour = (250, 64, 46)


@dataclass(frozen=True)
class Fonts:
    mono: Path
    serif: Path

    def code(self, size: int) -> ImageFont.FreeTypeFont:
        return ImageFont.truetype(str(self.mono), size)

    def display(self, size: int) -> ImageFont.FreeTypeFont:
        font = ImageFont.truetype(str(self.serif), size)
        try:
            font.set_variation_by_name("Bold")
        except (OSError, ValueError):
            pass
        return font


def lut(fn: Callable[[int], float], bands: int = 1) -> list[int]:
    """A table for Image.point, clamped to 0-255; RGB images need bands=3."""
    return [max(0, min(255, int(fn(v)))) for v in range(256)] * bands


def ease_out(t: float) -> float:
    """Close to the site's cubic-bezier(0.22, 1, 0.36, 1): fast start, long settle."""
    t = min(max(t, 0.0), 1.0)
    return 1 - (1 - t) ** 4


def scaled(colour: Colour, k: float) -> Colour:
    return (int(colour[0] * k), int(colour[1] * k), int(colour[2] * k))


def condensed(text: str, font: ImageFont.FreeTypeFont, fill: Colour, squeeze: float = 0.72) -> Image.Image:
    """Uppercase serif squeezed horizontally, like the video's title cards."""
    left, top, right, bottom = (int(v) for v in font.getbbox(text))
    tile = Image.new("RGB", (right - left + 8, bottom - top + 8), (0, 0, 0))
    ImageDraw.Draw(tile).text((4 - left, 4 - top), text, font=font, fill=fill)
    return tile.resize((max(1, int(tile.width * squeeze)), tile.height), Image.Resampling.LANCZOS)


def fitted(text: str, f: Fonts, width: int, fill: Colour, squeeze: float) -> Image.Image:
    """Condensed text scaled to an exact width."""
    probe = condensed(text, f.display(200), fill, squeeze)
    return condensed(text, f.display(int(200 * width / probe.width)), fill, squeeze)


@cache
def ambient() -> Image.Image:
    """Near-black with a faint red centre, never a flat #000."""
    centre = Image.radial_gradient("L").resize((W, H)).point(lut(lambda v: 255 - v))
    red = centre.point(lut(lambda v: 3 + v // 14))
    rest = centre.point(lut(lambda v: 1 + v // 90))
    return Image.merge("RGB", (red, rest, rest))


@cache
def grain(n: int) -> Image.Image:
    return Image.effect_noise((W, H), 28 + n).convert("RGB")


def finish(frame: Image.Image, seconds: float, strength: float = 0.05) -> Image.Image:
    """Grain that changes every frame; it also hides banding in the glow."""
    textured = ImageChops.multiply(frame, grain(int(seconds * FPS) % 4))
    return Image.blend(frame, textured, strength * 4)


def glow(layer: Image.Image) -> Image.Image:
    """Halation: a weak wide halo, a near halo and a hot core over the crisp layer."""
    # A strong wide halo screened over red lifts it toward salmon, so keep it faint.
    wide = layer.filter(ImageFilter.GaussianBlur(44)).point(lut(lambda v: v * 0.55, 3))
    near = layer.filter(ImageFilter.GaussianBlur(12)).point(lut(lambda v: v * 0.8, 3))
    core = layer.filter(ImageFilter.GaussianBlur(2)).point(lut(lambda v: v * 0.25, 3))
    # Take the brightest layer per channel instead of screening, so red stays red.
    lit = ImageChops.lighter(ImageChops.lighter(wide, near), layer)
    return ImageChops.lighter(ImageChops.add(lit, core), ambient())


def paste_lighter(base: Image.Image, tile: Image.Image, xy: tuple[int, int]) -> None:
    region = base.crop((xy[0], xy[1], xy[0] + tile.width, xy[1] + tile.height))
    base.paste(ImageChops.lighter(region, tile), xy)


def title(t: float, f: Fonts) -> Image.Image:
    frame = Image.new("RGB", (W, H), (0, 0, 0))
    k = ease_out(t / 1.2)
    word = fitted("BLOOD", f, int(W * 0.62), scaled(RED, k), squeeze=0.62)
    x, y = (W - word.width) // 2, 150 - int(30 * (1 - k))
    paste_lighter(frame, word, (x, y))
    # A mirror on dark liquid: flipped, faded, rippled row by row.
    mirror = word.transpose(Image.Transpose.FLIP_TOP_BOTTOM).point(lut(lambda v: v // 3, 3))
    for row in range(min(mirror.height, H - y - word.height - 10)):
        keep = 1 - row / mirror.height
        shift = int(6 * math.sin(row / 9 + t * 5) * row / mirror.height)
        strip = mirror.crop((0, row, mirror.width, row + 1)).point(lut(lambda v, k=keep: v * k, 3))
        paste_lighter(frame, strip, (x + shift, y + word.height + 6 + row))
    return finish(glow(frame), t)


def benchmark(t: float, f: Fonts) -> Image.Image:
    frame = Image.new("RGB", (W, H), (0, 0, 0))
    d = ImageDraw.Draw(frame)
    d.text((140, 170), "REGEX SEARCH · 50 MB LOG", font=f.code(36), fill=CAPTION)
    stat = condensed("2.37×", f.display(420), RED, squeeze=0.66)
    paste_lighter(frame, stat, (130, 250))
    paste_lighter(frame, condensed("AS FAST", f.display(170), RED), (140, 290 + stat.height))
    left, right = 920, 1780
    stamp: tuple[int, int] | None = None
    for i, (name, ms, colour) in enumerate((("BLOOD", 36.3, RED), ("RIPGREP 14", 86.2, DIM))):
        y = 380 + i * 250
        tint = colour if i == 0 else CAPTION
        d.text((left, y - 60), name, font=f.code(40), fill=tint)
        grow = ease_out((t - 0.3) / (1.2 * ms / 36.3))
        length = int((right - left) * (ms / 86.2) * grow)
        d.rectangle((left, y, left + length, y + 64), fill=colour)
        if grow >= 1:
            label = f"{ms} ms"
            d.text((right - f.code(40).getlength(label), y - 60), label, font=f.code(40), fill=tint)
            if i == 0:
                stamp = (left + length + 24, y + 9)
    caveat = "BLOOD-LANG.ORG BENCHMARK · YOUR WORKLOAD WILL DIFFER"
    d.text((140, 980), caveat, font=f.code(30), fill=CAPTION)
    out = glow(frame)
    if stamp:
        ink = ImageDraw.Draw(out)
        ink.rectangle((stamp[0], stamp[1], stamp[0] + 136, stamp[1] + 46), fill=RED)
        ink.text((stamp[0] + 16, stamp[1] + 4), "DONE", font=f.code(34), fill=INK)
    return finish(out, t)


CODE = (
    "fn save_note(path: str, body: [u8]) -> u64",
    "    needs { std.sys.Fs, std.sys.Clock }",
    "    fails { std.sys.IoError } {",
    "    let ts = std.sys.Clock.now()",
    "    std.sys.Fs.write_atomic(path, body)?",
    "    ts",
    "}",
)


def code(t: float, f: Fonts) -> Image.Image:
    frame = Image.new("RGB", (W, H), (0, 0, 0))
    d = ImageDraw.Draw(frame)
    font = f.code(46)
    paste_lighter(frame, condensed("EFFECTS", f.display(200), RED), (200, 100))
    x0, y0, step = 220, 400, 72
    scan = y0 - 30 + int(ease_out(t / 2.4) * (len(CODE) * step + 40))
    d.rectangle((160, scan, W - 160, scan + 2), fill=(150, 24, 20))
    shown = int(ease_out(t / 1.6) * len(CODE) + 0.999)
    for i, line in enumerate(CODE[:shown]):
        d.text((x0, y0 + i * step), line, font=font, fill=RED)
    note = "THE SERVICES A FUNCTION USES ARE IN ITS SIGNATURE"
    d.text((220, 960), note, font=f.code(34), fill=CAPTION)
    out = glow(frame)
    if t > 1.8:
        start = font.getlength("    ")
        width = font.getlength("needs")
        box = (x0 + start - 10, y0 + step - 6, x0 + start + width + 10, y0 + step + 56)
        ink = ImageDraw.Draw(out)
        ink.rectangle(box, fill=RED)
        ink.text((x0 + start, y0 + step), "needs", font=font, fill=INK)
    return finish(out, t)


def inversion(t: float, f: Fonts) -> Image.Image:
    """The video's single full-screen red card: dark maroon serif, vignette, grain."""
    vignette = Image.radial_gradient("L").resize((W, H)).point(lut(lambda v: 255 - v // 10))
    frame = ImageChops.multiply(Image.new("RGB", (W, H), PUNCH), Image.merge("RGB", (vignette,) * 3))
    d = ImageDraw.Draw(frame)
    white: Colour = (255, 255, 255)
    top = fitted("PRE-", f, int(W * 0.3), white, squeeze=0.7).convert("L")
    bottom = fitted("ALPHA.", f, int(W * 0.76), white, squeeze=0.7).convert("L")
    gap, block = 30, top.height + bottom.height
    y = (H - 130 - block - gap) // 2 + 20
    frame.paste(MAROON, ((W - top.width) // 2, y), top)
    frame.paste(MAROON, ((W - bottom.width) // 2, y + top.height + gap), bottom)
    note = "the crypto is unaudited. do not ship it to users."
    d.text(((W - f.code(42).getlength(note)) // 2, H - 110), note, font=f.code(42), fill=MAROON)
    return finish(frame, t, 0.03)


Scene = Callable[[float, Fonts], Image.Image]
SCENES: tuple[tuple[float, Scene], ...] = (
    (0.0, title),
    (CUTS[0], benchmark),
    (CUTS[1], code),
    (CUTS[2], inversion),
)


def frame_at(seconds: float, f: Fonts) -> Image.Image:
    start, scene = max((s for s in SCENES if s[0] <= seconds), key=lambda s: s[0])
    return scene(seconds - start, f)


def audio(path: Path) -> None:
    """Sync accents only: a low hit on each cut, a tick and a thud on the stamps."""
    rate, total = 48000, int(48000 * SECONDS)
    samples = [0.0] * total

    def add(at: float, length: float, voice: Callable[[float], float]) -> None:
        begin = int(at * rate)
        for n in range(min(int(length * rate), total - begin)):
            samples[begin + n] += voice(n / rate)

    for at in (0.0, *CUTS):
        add(at, 0.9, lambda s: 0.55 * math.sin(2 * math.pi * 52 * s) * math.exp(-5 * s))
    add(CUTS[0] + 1.5, 0.08, lambda s: 0.3 * math.sin(2 * math.pi * 1800 * s) * math.exp(-60 * s))
    add(CUTS[1] + 1.8, 0.12, lambda s: 0.35 * math.sin(2 * math.pi * 220 * s) * math.exp(-30 * s))
    pcm = b"".join(struct.pack("<h", int(max(-1.0, min(1.0, v)) * 32000)) for v in samples)
    with wave.open(str(path), "wb") as out:
        out.setnchannels(1)
        out.setsampwidth(2)
        out.setframerate(rate)
        out.writeframes(pcm)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--mono", type=Path, required=True)
    parser.add_argument("--serif", type=Path, required=True)
    parser.add_argument("--out", type=Path, required=True)
    args = parser.parse_args()
    fonts = Fonts(args.mono, args.serif)
    with tempfile.TemporaryDirectory() as tmp:
        sound = Path(tmp) / "accents.wav"
        audio(sound)
        command = [
            "ffmpeg", "-v", "error", "-y",
            "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-",
            "-i", str(sound),
            "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "18",
            "-c:a", "aac", "-b:a", "128k", "-shortest", str(args.out),
        ]  # fmt: skip
        with subprocess.Popen(command, stdin=subprocess.PIPE) as encoder:
            assert encoder.stdin is not None
            for n in range(int(SECONDS * FPS)):
                encoder.stdin.write(frame_at(n / FPS, fonts).tobytes())
            encoder.stdin.close()
            if encoder.wait() != 0:
                raise SystemExit("ffmpeg failed")


if __name__ == "__main__":
    main()
