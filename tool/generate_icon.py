#!/usr/bin/env python3
"""Generates the official RigMaster app icon (1024x1024).

Features:
- Premium amplifier faceplate background (dark charcoal & brushed texture)
- Iconic vintage/modern rotary potentiometer knob with knurled edge
- Glowing indicator notch & numeric tick marks (0 to 10) in warm Tube Amber & Cyan
- Subtle electric guitar vacuum tube warm glow
"""

import math
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter

SIZE = 1024
CENTER = (SIZE // 2, SIZE // 2)

def create_icon() -> Image.Image:
    # 1. Base image with smooth radial gradient (Tolex / Amp faceplate dark theme)
    img = Image.new("RGBA", (SIZE, SIZE), (0x0D, 0x0F, 0x14, 255))
    draw = ImageDraw.Draw(img)

    # Ambient radial tube glow in background
    glow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    g_draw = ImageDraw.Draw(glow)
    
    # Warm amber / gold center-top aura
    g_draw.ellipse(
        [CENTER[0] - 380, CENTER[1] - 380, CENTER[0] + 380, CENTER[1] + 380],
        fill=(0xF5, 0x9E, 0x0B, 45)
    )
    g_draw.ellipse(
        [CENTER[0] - 250, CENTER[1] - 250, CENTER[0] + 250, CENTER[1] + 250],
        fill=(0xFB, 0xBF, 0x24, 40)
    )
    glow = glow.filter(ImageFilter.GaussianBlur(110))
    img.alpha_composite(glow)

    # 2. Outer decorative ring (Tick marks around dial: 0 to 10)
    # Angles from 135 deg (bottom left = 0) to 405 deg (bottom right = 10)
    start_angle = 135.0
    end_angle = 405.0
    num_ticks = 11  # 0, 1, 2, ... 10
    dial_r = 380

    for i in range(num_ticks):
        val = i
        t = i / (num_ticks - 1)
        ang_deg = start_angle + t * (end_angle - start_angle)
        ang_rad = math.radians(ang_deg)

        cos_a = math.cos(ang_rad)
        sin_a = math.sin(ang_rad)

        is_major = (i % 2 == 0) or (i == 10) or (i == 0)
        tick_len = 34 if is_major else 20
        tick_w = 8 if is_major else 5

        r_inner = dial_r
        r_outer = dial_r + tick_len

        x1 = CENTER[0] + r_inner * cos_a
        y1 = CENTER[1] + r_inner * sin_a
        x2 = CENTER[0] + r_outer * cos_a
        y2 = CENTER[1] + r_outer * sin_a

        # Active level up to ~7.5 (classic sweet spot)
        is_active = (i <= 7)
        color = (0xF5, 0x9E, 0x0B, 255) if is_active else (0x4A, 0x55, 0x68, 180)
        draw.line([(x1, y1), (x2, y2)], fill=color, width=tick_w)

    # 3. Outer Knurled Knob Ring (Brushed Gold / Brass Edge)
    knob_r = 310
    # Drop shadow below knob
    shadow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    s_draw = ImageDraw.Draw(shadow)
    s_draw.ellipse(
        [CENTER[0] - knob_r - 10, CENTER[1] - knob_r + 25,
         CENTER[0] + knob_r + 10, CENTER[1] + knob_r + 45],
        fill=(0, 0, 0, 180)
    )
    shadow = shadow.filter(ImageFilter.GaussianBlur(35))
    img.alpha_composite(shadow)

    # Gold metallic rim
    draw.ellipse(
        [CENTER[0] - knob_r, CENTER[1] - knob_r,
         CENTER[0] + knob_r, CENTER[1] + knob_r],
        fill=(0x2A, 0x24, 0x1E, 255),
        outline=(0xF5, 0x9E, 0x0B, 255),
        width=16
    )

    # Inner ribbed bezel
    bezel_r = 290
    draw.ellipse(
        [CENTER[0] - bezel_r, CENTER[1] - bezel_r,
         CENTER[0] + bezel_r, CENTER[1] + bezel_r],
        fill=(0x16, 0x19, 0x22, 255),
        outline=(0x4A, 0x3E, 0x28, 255),
        width=6
    )

    # Central knob body (Dark brushed metal with rich gradient)
    inner_r = 255
    inner_canvas = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    i_draw = ImageDraw.Draw(inner_canvas)
    i_draw.ellipse(
        [CENTER[0] - inner_r, CENTER[1] - inner_r,
         CENTER[0] + inner_r, CENTER[1] + inner_r],
        fill=(0x1A, 0x1D, 0x27, 255),
        outline=(0x2F, 0x36, 0x4A, 255),
        width=4
    )
    img.alpha_composite(inner_canvas)

    # Top highlight on inner knob (light from top-left)
    highlight = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    h_draw = ImageDraw.Draw(highlight)
    h_draw.ellipse(
        [CENTER[0] - inner_r + 15, CENTER[1] - inner_r + 10,
         CENTER[0] + inner_r - 15, CENTER[1] + inner_r - 40],
        fill=(0xFF, 0xFF, 0xFF, 25)
    )
    highlight = highlight.filter(ImageFilter.GaussianBlur(25))
    img.alpha_composite(highlight)

    # 4. Dial Pointer / Indicator Line (Set to ~7.2, 330 degrees)
    indicator_angle = math.radians(330.0)
    ind_cos = math.cos(indicator_angle)
    ind_sin = math.sin(indicator_angle)

    p_start = 55
    p_end = inner_r - 18
    px1 = CENTER[0] + p_start * ind_cos
    py1 = CENTER[1] + p_start * ind_sin
    px2 = CENTER[0] + p_end * ind_cos
    py2 = CENTER[1] + p_end * ind_sin

    # Pointer glow
    p_glow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    pg_draw = ImageDraw.Draw(p_glow)
    pg_draw.line([(px1, py1), (px2, py2)], fill=(0xFB, 0xBF, 0x24, 255), width=24)
    pg_draw.ellipse(
        [px2 - 18, py2 - 18, px2 + 18, py2 + 18],
        fill=(0xFF, 0xE0, 0x82, 255)
    )
    p_glow = p_glow.filter(ImageFilter.GaussianBlur(14))
    img.alpha_composite(p_glow)

    # Sharp pointer line
    draw.line([(px1, py1), (px2, py2)], fill=(0xFF, 0xF8, 0xE1, 255), width=12)
    draw.ellipse(
        [px2 - 9, py2 - 9, px2 + 9, py2 + 9],
        fill=(0xFF, 0xFF, 0xFF, 255)
    )

    # Center screw / cap with gold crest
    cap_r = 50
    draw.ellipse(
        [CENTER[0] - cap_r, CENTER[1] - cap_r,
         CENTER[0] + cap_r, CENTER[1] + cap_r],
        fill=(0x0D, 0x0F, 0x14, 255),
        outline=(0xF5, 0x9E, 0x0B, 255),
        width=6
    )
    draw.ellipse(
        [CENTER[0] - 20, CENTER[1] - 20,
         CENTER[0] + 20, CENTER[1] + 20],
        fill=(0xFB, 0xBF, 0x24, 255)
    )

    # Electric Cyan accent dot / LED indicator at bottom (like power on)
    led_y = CENTER[1] + dial_r + 48
    led_glow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    lg_draw = ImageDraw.Draw(led_glow)
    lg_draw.ellipse([CENTER[0] - 30, led_y - 30, CENTER[0] + 30, led_y + 30], fill=(0x06, 0xB6, 0xD4, 180))
    led_glow = led_glow.filter(ImageFilter.GaussianBlur(16))
    img.alpha_composite(led_glow)
    draw.ellipse([CENTER[0] - 12, led_y - 12, CENTER[0] + 12, led_y + 12], fill=(0x22, 0xD3, 0xEE, 255))
    draw.ellipse([CENTER[0] - 5, led_y - 5, CENTER[0] + 5, led_y + 5], fill=(0xFF, 0xFF, 0xFF, 255))

    return img

def main():
    icon = create_icon()
    out_dir = Path(__file__).resolve().parent.parent / "assets" / "icon"
    out_dir.mkdir(parents=True, exist_ok=True)
    
    icon_path = out_dir / "icon.png"
    icon.convert("RGB").save(icon_path, "PNG", optimize=True)
    print(f"✓ Saved 1024x1024 app icon to {icon_path}")

    # Generate iOS icon set
    ios_icons_dir = Path(__file__).resolve().parent.parent / "ios" / "Runner" / "Assets.xcassets" / "AppIcon.appiconset"
    if ios_icons_dir.exists():
        icon.convert("RGB").save(ios_icons_dir / "Icon-App-1024x1024@1x.png", "PNG", optimize=True)
        # Resize for common iOS sizes
        sizes = [
            ("Icon-App-20x20@1x.png", 20), ("Icon-App-20x20@2x.png", 40), ("Icon-App-20x20@3x.png", 60),
            ("Icon-App-29x29@1x.png", 29), ("Icon-App-29x29@2x.png", 58), ("Icon-App-29x29@3x.png", 87),
            ("Icon-App-40x40@1x.png", 40), ("Icon-App-40x40@2x.png", 80), ("Icon-App-40x40@3x.png", 120),
            ("Icon-App-60x60@2x.png", 120), ("Icon-App-60x60@3x.png", 180),
            ("Icon-App-76x76@1x.png", 76), ("Icon-App-76x76@2x.png", 152),
            ("Icon-App-83.5x83.5@2x.png", 167)
        ]
        for name, sz in sizes:
            resized = icon.convert("RGB").resize((sz, sz), Image.LANCZOS)
            resized.save(ios_icons_dir / name, "PNG", optimize=True)
        print("✓ Updated iOS AppIcon.appiconset with all sizes")

    # Generate Android mipmaps
    res_dir = Path(__file__).resolve().parent.parent / "android" / "app" / "src" / "main" / "res"
    android_sizes = {
        "mipmap-mdpi": 48,
        "mipmap-hdpi": 72,
        "mipmap-xhdpi": 96,
        "mipmap-xxhdpi": 144,
        "mipmap-xxxhdpi": 192,
    }
    for folder, sz in android_sizes.items():
        target_dir = res_dir / folder
        if target_dir.exists():
            resized = icon.convert("RGB").resize((sz, sz), Image.LANCZOS)
            resized.save(target_dir / "ic_launcher.png", "PNG", optimize=True)
    print("✓ Updated Android mipmap icons with all resolutions")

if __name__ == "__main__":
    main()
