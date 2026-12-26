#!/usr/bin/env python3
# /// script
# requires-python = ">=3.11"
# dependencies = ["pillow", "numpy"]
# ///
"""Paints the logo, the banner and the pictures for the project page.

    uv run scripts/store_images.py            renew the pictures that look different now
    uv run scripts/store_images.py --check    only say which ones would change
    uv run scripts/store_images.py --logo     draw logo.png and media/Icon.tga again

The scenes are single frames of the addon's own choreography, recorded with tests/client.lua and rendered with models
exported from the game. They lie in build/frames (ignored by git), see docs/curseforge.md.
"""
import sys

from PIL import Image, ImageChops, ImageDraw, ImageFilter

import kit

kit.use_store()
import gallery  # noqa: E402
import paint  # noqa: E402

FRAMES = paint.BUILD / "frames"


class Frame:
    """One moment of a show, with the texts the addon puts over it."""

    def __init__(self, name, down=0, big=None, small=None, color=(1, 1, 1)):
        self.name, self.down, self.big, self.small = name, down, big, small
        self.color = tuple(int(c * 255) for c in color)

    def render(self, base):
        # The stage dims the game world behind it.
        base.paste(Image.blend(base.convert("RGB"), Image.new("RGB", base.size, (3, 3, 8)), 0.45))
        frame = Image.open(FRAMES / f"{self.name}.png").convert("RGBA").resize(base.size, Image.LANCZOS)
        base.paste(frame, (0, round(self.down * paint.SCALE)), frame)
        draw, k = ImageDraw.Draw(base), paint.SCALE
        x, bottom = base.width // 2, base.height
        if self.big:
            size, up = (64, 150) if self.small else (76, 140)
            draw.text((x, bottom - up * k), self.big, self.color, gallery.text_font(size * k), "ms", stroke_width=3 * k, stroke_fill=(0, 0, 0))
        if self.small:
            draw.text((x, bottom - 116 * k), self.small, (255, 255, 255), gallery.text_font(28 * k), "ms", stroke_width=2 * k, stroke_fill=(0, 0, 0))


BLUE = (0.2, 0.5, 1.0)
MOON = (0.86, 0.3, 0.2)


def banner():
    lines = ["Level up, and a wrestler of your race makes", "an entrance and finishes off the other faction"]
    return gallery.banner("RING ENTRANCE", lines, Image.open(paint.ROOT / "logo.png"), 29, (0.9, 0.36, 0.25), size=88)


def finisher():
    return gallery.picture("Every level up ends with a finisher", "A full-screen match between two 3D figures, right over the game world", 11, MOON, [Frame("press", 60)])


def entrance():
    f = Frame("entrance", 85, "DIZZY DELGADO", "The Human Top", (1.0, 0.6, 0.1))
    return gallery.picture("Twenty wrestlers with an entrance", "Each has a name, a tune, a ring color and a finisher. Which one shows up is a surprise", 19, MOON, [f])


def impact():
    f = Frame("slam", 40, "ANCHOR DROP!", color=BLUE)
    return gallery.picture("Slams with an impact", "Chokeslam, piledriver, suplex, spear and seven more, with a moving camera", 37, MOON, [f])


def dive():
    return gallery.picture("Off the top rope", "The figures jump, fly, flip and land in a ring in the color of the wrestler", 43, MOON, [Frame("dive", 60)])


def rivals():
    f = Frame("gnomewin", 0, "ANCHOR DROP!", color=BLUE)
    return gallery.picture("Your race against the other faction", "The winner has the race of your character, whatever its size. The loser never does", 61, MOON, [f])


def logo():
    """The press slam as a silhouette in the spotlight, in a bronze frame."""
    n = 1024
    img = Image.new("RGB", (n, n), (16, 12, 30))
    glow = Image.new("L", (n, n), 0)
    d = ImageDraw.Draw(glow)
    d.ellipse((130, 90, n - 130, n - 170), fill=255)
    glow = glow.filter(ImageFilter.GaussianBlur(120))
    img.paste(Image.new("RGB", (n, n), (240, 96, 40)), (0, 0), glow)
    core = Image.new("L", (n, n), 0)
    ImageDraw.Draw(core).ellipse((330, 250, n - 330, n - 390), fill=235)
    img.paste(Image.new("RGB", (n, n), (255, 214, 110)), (0, 0), core.filter(ImageFilter.GaussianBlur(90)))
    beams = Image.new("L", (n, n), 0)
    d = ImageDraw.Draw(beams)
    for x in (120, 512, 904):
        d.polygon([(x - 14, 0), (x + 14, 0), (512 + (x - 512) * 0.1 + 190, 860), (512 + (x - 512) * 0.1 - 190, 860)], fill=60)
    img.paste(Image.new("RGB", (n, n), (255, 236, 190)), (0, 0), beams.filter(ImageFilter.GaussianBlur(14)))
    d = ImageDraw.Draw(img)
    for y in (560, 640, 720):
        d.line((60, y, n - 60, y), fill=(255, 205, 80), width=13)
    d.polygon([(0, 850), (n, 850), (n, n), (0, n)], fill=(20, 15, 34))
    d.line((0, 850, n, 850), fill=(255, 205, 80), width=8)
    shape = Image.open(FRAMES / "logo_a.png").convert("RGBA")
    shape = shape.crop(shape.getchannel("A").getbbox())
    scale = min(760 / shape.width, 740 / shape.height)
    shape = shape.resize((round(shape.width * scale), round(shape.height * scale)), Image.LANCZOS)
    x, y = (n - shape.width) // 2, 872 - shape.height
    alpha = Image.new("L", (n, n), 0)
    alpha.paste(shape.getchannel("A"), (x, y))
    rim = alpha.filter(ImageFilter.MaxFilter(9)).filter(ImageFilter.GaussianBlur(2))
    img.paste(Image.new("RGB", (n, n), (255, 226, 140)), (0, 0), rim)
    dark = Image.new("RGB", (n, n), (12, 9, 22))
    figure = Image.new("RGB", (n, n))
    figure.paste(shape.convert("RGB"), (x, y))
    img.paste(Image.blend(dark, figure, 0.5), (0, 0), alpha)
    # Frame
    mask = Image.new("L", (n, n), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, n - 1, n - 1), radius=130, fill=255)
    inner = Image.new("L", (n, n), 0)
    ImageDraw.Draw(inner).rounded_rectangle((46, 46, n - 47, n - 47), radius=92, fill=255)
    metal = Image.linear_gradient("L").resize((n, n)).point(lambda v: 255 - v // 2)
    bronze = Image.merge("RGB", [metal.point(lambda v, m=m: int(v * m)) for m in (0.78, 0.55, 0.33)])
    edge = ImageChops.subtract(mask, inner)
    img.paste(bronze, (0, 0), edge)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle((44, 44, n - 45, n - 45), radius=94, outline=(28, 18, 14), width=8)
    d.rounded_rectangle((8, 8, n - 9, n - 9), radius=124, outline=(244, 206, 140), width=5)
    img.putalpha(mask)
    img.resize((512, 512), Image.LANCZOS).save(paint.ROOT / "logo.png", optimize=True)
    img.resize((64, 64), Image.LANCZOS).save(paint.ROOT / "media/Icon.tga")


if __name__ == "__main__":
    if "--logo" in sys.argv:
        logo()
    else:
        gallery.main({"banner": banner, "1-finisher": finisher, "2-entrance": entrance, "3-impact": impact, "4-dive": dive, "5-rivals": rivals})
