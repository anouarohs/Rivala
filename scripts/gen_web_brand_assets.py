#!/usr/bin/env python3
"""Generate canonical web/public/ brand PNG/ICO assets from SVG masters.

Sources:
  - web/public/favicon.svg            (64×64 master)
  - web/public/apple-touch-icon.svg   (180×180 master)
  - app/assets/fonts/Anton-Regular.ttf (display font for OG)

Outputs:
  - web/public/favicon.ico            (multi-res: 16, 32, 48)
  - web/public/apple-touch-icon.png   (180×180, rasterized)
  - web/public/og-image.png           (1200×630, static brand card)

Rebuild after any change to favicon.svg, apple-touch-icon.svg, or the
shared brand palette in shared/tokens.json. No external network calls.
"""
from __future__ import annotations

import io
import os
from pathlib import Path

import cairosvg
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
WEB_PUBLIC = ROOT / "web" / "public"
FONTS = ROOT / "app" / "assets" / "fonts"

# ── Brand palette (mirrors shared/tokens.json + app_colors.dart) ──
BG_DARK = (5, 14, 18)        # #050E12
BG_MID = (7, 16, 24)         # #071018
BG_HI = (13, 25, 36)         # #0D1924
TEAL = (20, 231, 184)        # #14E7B8
CYAN = (31, 213, 255)        # #1FD5FF
FG = (230, 234, 238)         # #E6EAEE
MUTED = (90, 100, 112)       # #5A6470
SUB = (184, 194, 204)        # #B8C2CC


def svg_to_png(svg_path: Path, out_path: Path, size: int) -> None:
    """Rasterize an SVG to a square PNG at the given pixel size."""
    cairosvg.svg2png(
        url=str(svg_path),
        write_to=str(out_path),
        output_width=size,
        output_height=size,
    )


def gen_favicon_ico() -> None:
    """Bundle 16/32/48 PNG renders of favicon.svg into a multi-res ICO."""
    svg = WEB_PUBLIC / "favicon.svg"
    tmp_png_48 = io.BytesIO()
    cairosvg.svg2png(
        url=str(svg), write_to=tmp_png_48, output_width=48, output_height=48
    )
    tmp_png_48.seek(0)
    img = Image.open(tmp_png_48).convert("RGBA")
    out = WEB_PUBLIC / "favicon.ico"
    img.save(out, format="ICO", sizes=[(16, 16), (32, 32), (48, 48)])
    print(f"  [ok] {out.relative_to(ROOT)} (16/32/48 multi-res)")


def gen_apple_touch_icon() -> None:
    svg = WEB_PUBLIC / "apple-touch-icon.svg"
    out = WEB_PUBLIC / "apple-touch-icon.png"
    svg_to_png(svg, out, 180)
    print(f"  [ok] {out.relative_to(ROOT)} (180x180)")


def linear_gradient(
    img: Image.Image, start: tuple, end: tuple, direction: str = "diagonal"
) -> None:
    """Paint a linear gradient onto img (in place). direction: 'diagonal' | 'horizontal'."""
    w, h = img.size
    pixels = img.load()
    if direction == "diagonal":
        max_d = w + h
        for x in range(w):
            for y in range(h):
                t = (x + y) / max_d
                r = int(start[0] * (1 - t) + end[0] * t)
                g = int(start[1] * (1 - t) + end[1] * t)
                b = int(start[2] * (1 - t) + end[2] * t)
                pixels[x, y] = (r, g, b, 255)
    elif direction == "horizontal":
        for x in range(w):
            t = x / w
            r = int(start[0] * (1 - t) + end[0] * t)
            g = int(start[1] * (1 - t) + end[1] * t)
            b = int(start[2] * (1 - t) + end[2] * t)
            for y in range(h):
                pixels[x, y] = (r, g, b, 255)


def gen_og_image() -> None:
    """1200×630 static brand card mirroring opengraph-image.tsx visual language."""
    W, H = 1200, 630
    img = Image.new("RGBA", (W, H), BG_DARK + (255,))

    # 3-stop background: dark → mid → highlight, diagonal
    bg = Image.new("RGBA", (W, H))
    bg_px = bg.load()
    for x in range(W):
        for y in range(H):
            t = (x * 0.5 + y * 0.5) / (W * 0.5 + H * 0.5)  # ≈ 135° diagonal
            if t < 0.6:
                u = t / 0.6
                r = int(BG_DARK[0] * (1 - u) + BG_MID[0] * u)
                g = int(BG_DARK[1] * (1 - u) + BG_MID[1] * u)
                b = int(BG_DARK[2] * (1 - u) + BG_MID[2] * u)
            else:
                u = (t - 0.6) / 0.4
                r = int(BG_MID[0] * (1 - u) + BG_HI[0] * u)
                g = int(BG_MID[1] * (1 - u) + BG_HI[1] * u)
                b = int(BG_MID[2] * (1 - u) + BG_HI[2] * u)
            bg_px[x, y] = (r, g, b, 255)
    img.alpha_composite(bg)

    # Top accent strip 8px: teal → cyan → teal horizontal gradient
    strip = Image.new("RGBA", (W, 8))
    strip_px = strip.load()
    for x in range(W):
        t = x / W
        # piecewise: 0→0.5 = teal→cyan ; 0.5→1 = cyan→teal
        if t < 0.5:
            u = t * 2
            r = int(TEAL[0] * (1 - u) + CYAN[0] * u)
            g = int(TEAL[1] * (1 - u) + CYAN[1] * u)
            b = int(TEAL[2] * (1 - u) + CYAN[2] * u)
        else:
            u = (t - 0.5) * 2
            r = int(CYAN[0] * (1 - u) + TEAL[0] * u)
            g = int(CYAN[1] * (1 - u) + TEAL[1] * u)
            b = int(CYAN[2] * (1 - u) + TEAL[2] * u)
        for y in range(8):
            strip_px[x, y] = (r, g, b, 255)
    img.alpha_composite(strip, (0, 0))

    draw = ImageDraw.Draw(img)

    # RIVALA wordmark — Anton 168pt centered, teal with simple glow
    anton = ImageFont.truetype(str(FONTS / "Anton-Regular.ttf"), 168)
    wm = "RIVALA"
    wm_bbox = draw.textbbox((0, 0), wm, font=anton)
    wm_w = wm_bbox[2] - wm_bbox[0]
    wm_h = wm_bbox[3] - wm_bbox[1]
    wm_x = (W - wm_w) // 2 - wm_bbox[0]
    wm_y = (H - wm_h) // 2 - wm_bbox[1] - 40

    # Soft glow: draw the word offset multiple times with low alpha
    glow_layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    glow_draw = ImageDraw.Draw(glow_layer)
    for offset in range(8, 0, -2):
        alpha = max(8, 36 - offset * 3)
        glow_draw.text(
            (wm_x, wm_y), wm, font=anton, fill=TEAL + (alpha,)
        )
    glow_layer = glow_layer.filter(__import__("PIL.ImageFilter").ImageFilter.GaussianBlur(radius=12))
    img.alpha_composite(glow_layer)

    # Main wordmark
    draw.text((wm_x, wm_y), wm, font=anton, fill=TEAL + (255,))

    # Subtitle: PREDICT · CHAT · CLIMB — Inter SemiBold
    inter_sb = ImageFont.truetype(str(FONTS / "Inter-SemiBold.ttf"), 36)
    sub = "PREDICT · CHAT · CLIMB"
    sub_bbox = draw.textbbox((0, 0), sub, font=inter_sb)
    sub_w = sub_bbox[2] - sub_bbox[0]
    draw.text(
        ((W - sub_w) // 2 - sub_bbox[0], wm_y + wm_h + 40),
        sub,
        font=inter_sb,
        fill=FG + (230,),
    )

    # Bottom strip: "JOIN THE RIVALRY"
    inter_med = ImageFont.truetype(str(FONTS / "Inter-Medium.ttf"), 22)
    tagline = "J O I N   T H E   R I V A L R Y"
    tag_bbox = draw.textbbox((0, 0), tagline, font=inter_med)
    tag_w = tag_bbox[2] - tag_bbox[0]
    draw.text(
        ((W - tag_w) // 2 - tag_bbox[0], H - 60),
        tagline,
        font=inter_med,
        fill=MUTED + (255,),
    )

    out = WEB_PUBLIC / "og-image.png"
    img.convert("RGB").save(out, format="PNG", optimize=True)
    print(f"  [ok] {out.relative_to(ROOT)} (1200x630)")


def main() -> None:
    if not WEB_PUBLIC.exists():
        raise SystemExit(f"missing: {WEB_PUBLIC}")
    print("Generating web brand assets:")
    gen_favicon_ico()
    gen_apple_touch_icon()
    gen_og_image()
    print("Done.")


if __name__ == "__main__":
    main()
