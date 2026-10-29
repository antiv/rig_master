#!/usr/bin/env python3
"""Google Play feature graphic (1024x500, obavezan za produkciju na Google Play).

Brend gradijent, ikonica levo, naziv aplikacije i slogan desno.
Izlaz: marketing/screenshots/out/play/feature_graphic.png
"""

from pathlib import Path
from PIL import Image, ImageDraw

from make_screenshots import ACCENT, BOTTOM, ICON, INK, MUTED, OUT, TOP, load_font

W, H = 1024, 500


def main() -> None:
    # Dijagonalni gradijent: TOP gore levo, BOTTOM dole desno
    canvas = Image.new("RGB", (W, H))
    px = canvas.load()
    for y in range(H):
        for x in range(W):
            t = (x / W) * 0.55 + (y / H) * 0.45
            px[x, y] = tuple(round(TOP[i] + (BOTTOM[i] - TOP[i]) * t) for i in range(3))
    canvas = canvas.convert("RGBA")

    side = 280
    if ICON.exists():
        icon = Image.open(ICON).convert("RGBA").resize((side, side), Image.LANCZOS)
        mask = Image.new("L", (side, side), 0)
        ImageDraw.Draw(mask).rounded_rectangle(
            (0, 0, side - 1, side - 1), radius=round(side * 0.22), fill=255
        )
        canvas.paste(icon, (80, (H - side) // 2), mask)

    draw = ImageDraw.Draw(canvas)
    x = 80 + side + 50
    title_font = load_font(66)
    sub_font = load_font(30)
    tagline_font = load_font(24)

    draw.text((x, 130), "RigMaster", font=title_font, fill=INK)
    draw.text((x, 212), "Guitar Tone Dialer", font=sub_font, fill=ACCENT)

    draw.text((x, 280), "• Exact amp & pedal rotary settings", font=tagline_font, fill=MUTED)
    draw.text((x, 320), "• 78+ classic guitars, amps & pedals", font=tagline_font, fill=MUTED)
    draw.text((x, 360), "• 100% private, offline algorithmic dialer", font=tagline_font, fill=MUTED)

    dest = OUT / "play"
    dest.mkdir(parents=True, exist_ok=True)
    canvas.convert("RGB").save(dest / "feature_graphic.png", "PNG", optimize=True)
    print(f"✓ Feature graphic spreman: {dest / 'feature_graphic.png'}")


if __name__ == "__main__":
    main()
