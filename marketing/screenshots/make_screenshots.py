#!/usr/bin/env python3
"""Pravi store screenshot-ove sa natpisima od sirovih snimaka ekrana za RigMaster.

Natpisi su ranking signal, ne ukras: Apple OCR-uje tekst sa prva tri
screenshot-a. Zato je redosled fiksiran: potenciometri (ono što aplikaciju
čini jedinstvenom), pa dialer za pesme, pa garaža opreme.

Upotreba:
    python3 marketing/screenshots/make_screenshots.py                 # svi jezici, sve platforme
    python3 marketing/screenshots/make_screenshots.py --locale sr
    python3 marketing/screenshots/make_screenshots.py --platform play

Ulaz:  marketing/screenshots/raw/<locale>/<slug>.png
       (inače fallback na marketing/screenshots/raw/en/<slug>.png)
Izlaz: marketing/screenshots/out/<platform>/<locale>/<n>-<slug>.png

Slajd "privacy" generiše se direktno iz ikonice i brend podloge.
"""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parent
RAW = ROOT / "raw"
RAW_IPAD = ROOT / "raw_ipad"
OUT = ROOT / "out"
ICON = ROOT.parent.parent / "assets" / "icon" / "icon.png"

# --- Brend ---------------------------------------------------------------
# Pozadine inspirisane gitarskim pojačalima (Tolex / Dark Charcoal)
TOP = (0x1B, 0x1F, 0x2C)
BOTTOM = (0x0A, 0x0C, 0x10)
INK = (0xFF, 0xFF, 0xFF)
ACCENT = (0xF5, 0x9E, 0x0B)  # Tube Amber
MUTED = (0x9C, 0xA3, 0xAF)

# --- Dimenzije -----------------------------------------------------------
PLATFORMS = {
    "ios": (1320, 2868),
    "ipad": (2064, 2752),
    "play": (1080, 1920),
}

# --- Slajdovi ------------------------------------------------------------
SLIDES = [
    "knobs",
    "knobs2",
    "home",
    "garage",
    "catalog",
    "tuner",
    "metronome",
    "saved",
    "privacy",
]

CAPTIONS = {
    "en": {
        "knobs": "Visual Rotary Knobs for Any Rig",
        "knobs2": "Dial Every Pedal & Amp Parameter",
        "home": "Dial Legendary Guitar Tones",
        "garage": "Organize Your Gear Collection",
        "catalog": "120+ Classic Guitars, Amps & Pedals",
        "tuner": "Pro Strobe Tuner & Reference Tones",
        "metronome": "Studio Metronome & Visual Beat Tap",
        "saved": "Save & Recall Unlimited Presets",
        "privacy": "No account.\nNo cloud required.\n100% private.",
    },
    "sr": {
        "knobs": "Vizuelni potenciometri za svaku opremu",
        "knobs2": "Precizne kontrole pedala i pojačala",
        "home": "Podesi ton za svaku pesmu",
        "garage": "Tvoja lična garaža opreme",
        "catalog": "120+ legendarnih gitara, pojačala i pedala",
        "tuner": "Studijski štimer sa referentnim tonovima",
        "metronome": "Metronom sa podelom takta i tap tempom",
        "saved": "Sačuvaj omiljena podešavanja",
        "privacy": "Bez naloga.\nBez obaveznog oblaka.\n100% tvoj ton.",
    },
    "de": {
        "knobs": "Präzise Regler für jedes Setup",
        "knobs2": "Detaillierte Amp- & Pedal-Potentiometer",
        "home": "Legendäre Gitarrensounds auf Knopfdruck",
        "garage": "Dein persönliches Gitarren-Equipment",
        "catalog": "Über 120 legendäre Gitarren, Amps & Pedale",
        "tuner": "Studio-Stimmgerät mit Referenztönen",
        "metronome": "Präzises Metronom & Tap Tempo",
        "saved": "Unbegrenzt Presets speichern",
        "privacy": "Kein Konto.\nKeine Cloud-Pflicht.\n100% privat.",
    },
    "fr": {
        "knobs": "Boutons rotatifs pour tout matériel",
        "knobs2": "Contrôle précis des pédales et amplis",
        "home": "Trouvez le son de chaque morceau",
        "garage": "Votre collection de matériel",
        "catalog": "Plus de 120 guitares, amplis et pédales",
        "tuner": "Accordeur studio et sons de référence",
        "metronome": "Métronome studio avec tap tempo",
        "saved": "Sauvegardez vos presets favoris",
        "privacy": "Sans compte.\nSans cloud obligatoire.\n100% privé.",
    },
    "es": {
        "knobs": "Controles rotatorios para tu equipo",
        "knobs2": "Ajuste detallado de pedales y amplis",
        "home": "Consigue el tono de cualquier tema",
        "garage": "Tu garaje personal de equipo",
        "catalog": "Más de 120 guitarras, amplis y pedales",
        "tuner": "Afinador de estudio y tonos de referencia",
        "metronome": "Metrónomo de precisión y tap tempo",
        "saved": "Guarda tus presets favoritos",
        "privacy": "Sin cuenta.\nSin nube obligatoria.\n100% privado.",
    },
}

PRIVACY_BULLETS = {
    "en": [
        "✓ No Account or Sign-Up",
        "✓ No Mandatory Cloud Sync",
        "✓ 100% Private Gear & Tone Library",
    ],
    "sr": [
        "✓ Bez naloga i registracije",
        "✓ Bez nepotrebnog slanja u oblak",
        "✓ 100% lokalno čuvanje opreme i tona",
    ],
    "de": [
        "✓ Kein Konto erforderlich",
        "✓ Keine Cloud-Pflicht",
        "✓ 100% privat auf deinem Gerät",
    ],
    "fr": [
        "✓ Aucun compte obligatoire",
        "✓ Sans synchronisation cloud",
        "✓ 100% privé sur votre appareil",
    ],
    "es": [
        "✓ Sin cuenta ni registro",
        "✓ Sin sincronización en la nube",
        "✓ 100% privado en tu dispositivo",
    ],
}

FONT_CANDIDATES = [
    "/System/Library/Fonts/Supplemental/Arial Bold.ttf",
    "/System/Library/Fonts/Supplemental/Arial.ttf",
    "/System/Library/Fonts/Supplemental/Arial Unicode.ttf",
    "/Library/Fonts/Arial Bold.ttf",
]


def load_font(size: int) -> ImageFont.FreeTypeFont:
    for path in FONT_CANDIDATES:
        if Path(path).exists():
            return ImageFont.truetype(path, size)
    raise SystemExit(
        "Nije nađen nijedan font iz FONT_CANDIDATES — dopuni listu putanjom do .ttf fajla."
    )


def gradient(size: tuple[int, int]) -> Image.Image:
    """Vertikalni gradijent u brend bojama."""
    w, h = size
    base = Image.new("RGB", (1, h))
    px = base.load()
    for y in range(h):
        t = y / max(h - 1, 1)
        px[0, y] = tuple(
            round(TOP[i] + (BOTTOM[i] - TOP[i]) * t) for i in range(3)
        )
    return base.resize(size, Image.LANCZOS)


def wrap(draw: ImageDraw.ImageDraw, text: str, font, max_w: int) -> list[str]:
    lines: list[str] = []
    for paragraph in text.split("\n"):
        words, current = paragraph.split(), ""
        for word in words:
            trial = f"{current} {word}".strip()
            if draw.textlength(trial, font=font) <= max_w or not current:
                current = trial
            else:
                lines.append(current)
                current = word
        lines.append(current)
    return lines


def rounded(img: Image.Image, radius: int) -> Image.Image:
    mask = Image.new("L", img.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        [(0, 0), (img.size[0] - 1, img.size[1] - 1)], radius=radius, fill=255
    )
    out = img.convert("RGBA")
    out.putalpha(mask)
    return out


def shadow_behind(canvas: Image.Image, box: tuple[int, int, int, int], radius: int):
    x, y, w, h = box
    layer = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    ImageDraw.Draw(layer).rounded_rectangle(
        [(x, y + h // 60), (x + w, y + h + h // 60)], radius=radius, fill=(0, 0, 0, 110)
    )
    layer = layer.filter(ImageFilter.GaussianBlur(canvas.size[0] // 45))
    canvas.alpha_composite(layer)


def raw_shot(locale: str, slug: str, platform: str) -> Path:
    dirs = [RAW_IPAD, RAW] if platform == "ipad" else [RAW]
    for d in dirs:
        for loc in (locale, "en"):
            path = d / loc / f"{slug}.png"
            if path.exists():
                return path
    return RAW / "en" / f"{slug}.png"


def build_slide(locale: str, slug: str, caption: str, size: tuple[int, int], source: Path) -> Image.Image:
    w, h = size
    canvas = gradient(size).convert("RGBA")
    draw = ImageDraw.Draw(canvas)

    margin = round(w * 0.08)
    font = load_font(round(w * 0.058))
    line_h = round(font.size * 1.25)

    lines = wrap(draw, caption, font, w - 2 * margin)
    y = round(h * 0.06)
    for line in lines:
        tw = draw.textlength(line, font=font)
        draw.text(((w - tw) / 2, y), line, font=font, fill=INK)
        y += line_h

    top_of_device = y + round(h * 0.035)
    avail_h = h - top_of_device - round(h * 0.04)
    avail_w = w - 2 * margin

    if slug == "privacy" or not source.exists():
        if ICON.exists():
            icon = Image.open(ICON).convert("RGBA")
            side = round(min(avail_w, avail_h) * 0.52)
            icon = icon.resize((side, side), Image.LANCZOS)
            icon_mask = Image.new("L", (side, side), 0)
            radius = round(side * 0.22)
            ImageDraw.Draw(icon_mask).rounded_rectangle(
                [(0, 0), (side - 1, side - 1)], radius=radius, fill=255
            )
            icon_card = Image.new("RGBA", (side, side), (0, 0, 0, 0))
            icon_card.paste(icon, (0, 0), icon_mask)

            ix = (w - side) // 2
            iy = top_of_device + round(avail_h * 0.08)

            shadow_behind(canvas, (ix, iy, side, side), radius)
            canvas.alpha_composite(icon_card, (ix, iy))

            # Bullets below icon
            bullets = PRIVACY_BULLETS.get(locale, PRIVACY_BULLETS["en"])
            b_font = load_font(round(w * 0.042))
            by = iy + side + round(h * 0.055)
            for bullet in bullets:
                btw = draw.textlength(bullet, font=b_font)
                draw.text(((w - btw) / 2, by), bullet, font=b_font, fill=MUTED)
                by += round(b_font.size * 1.7)

        return canvas.convert("RGB")

    shot = Image.open(source).convert("RGB")
    scale = min(avail_w / shot.width, avail_h / shot.height)
    new = (round(shot.width * scale), round(shot.height * scale))
    shot = shot.resize(new, Image.LANCZOS)
    radius = round(new[0] * 0.055)
    x = (w - new[0]) // 2

    shadow_behind(canvas, (x, top_of_device, new[0], new[1]), radius)
    canvas.alpha_composite(rounded(shot, radius), (x, top_of_device))
    return canvas.convert("RGB")


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--locale", choices=sorted(CAPTIONS), action="append")
    ap.add_argument("--platform", choices=sorted(PLATFORMS), action="append")
    args = ap.parse_args()

    locales = args.locale or sorted(CAPTIONS)
    platforms = args.platform or sorted(PLATFORMS)

    if not RAW.exists() or not any(RAW.glob("*/*.png")):
        print(f"Nema sirovih snimaka u {RAW}", file=sys.stderr)
        print(
            "Pokreni capture_raw.sh za snimanje na simulatoru: "
            + ", ".join(f"{s}.png" for s in SLIDES if s != "privacy"),
            file=sys.stderr,
        )
        return 1

    total = 0
    for platform in platforms:
        size = PLATFORMS[platform]
        for locale in locales:
            dest = OUT / platform / locale
            dest.mkdir(parents=True, exist_ok=True)
            n = 0
            for slug in SLIDES:
                source = raw_shot(locale, slug, platform)
                if slug != "privacy" and not source.exists():
                    continue
                n += 1
                img = build_slide(locale, slug, CAPTIONS[locale][slug], size, source)
                path = dest / f"{n}-{slug}.png"
                img.save(path, "PNG", optimize=True)
                total += 1
            print(f"{platform}/{locale}: {n} slika → {dest}")

    print(f"\nUkupno {total} slika.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
