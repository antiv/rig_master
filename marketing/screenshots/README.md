# Store screenshot-ovi sa natpisima — RigMaster

Automatizovan proces generisanja screenshot-ova za App Store i Google Play.
Sirovi snimci ekrana sa demo podacima se prave na iOS simulatoru, a potom `make_screenshots.py` dodaje brend podlogu (Tube Amber / Vintage Charcoal Tolex), tipografske natpise na odgovarajućem jeziku, i zaobljeni okvir sa blagom senkom uređaja.

Apple OCR-uje tekst sa **prva tri** screenshot-a i koristi ga za rangiranje u pretrazi (ASO), pa su natpisi ključni faktor vidljivosti.

## Postupak

```sh
# 1) Snimanje ekrana na svakom jeziku (iPhone 16 Pro Max simulator, 1320×2868)
marketing/screenshots/capture_raw.sh en sr de fr es

# 1b) Snimanje iPad ekrana (iPad Pro 13-inch, 2064×2752)
DEVICE_NAME="iPad Pro 13-inch (M4)" RAW_DIR=marketing/screenshots/raw_ipad \
  marketing/screenshots/capture_raw.sh en sr de fr es

# 2) Generisanje finalnih slika za App Store (iPhone i iPad) i Google Play
python3 marketing/screenshots/make_screenshots.py

# 3) Generisanje Google Play Feature Graphic banera (1024×500)
python3 marketing/screenshots/make_feature_graphic.py

# 4) Slanje tekstova, screenshot-ova i feature grafike na oba store-a preko API-ja
tool/upload_listings.sh --dry-run   # provera plana bez izmena
tool/upload_listings.sh             # automatski upload na Google Play i App Store
```

Ekrane postavlja `integration_test/store_screenshots_test.dart` (puni demo podatke: Stratocaster, Les Paul, Marshall JCM800, Tube Screamer, Pink Floyd / Metallica preseti); `capture_raw.sh` snima simulator kada test pošalje signal (`.req`), sa čistim status barom (9:41, puna baterija, bez operatera).

Rezultat se kreira u `marketing/screenshots/out/<platform>/<locale>/`:

```
out/ios/en/1-knobs.png       1320 × 2868   (iPhone 6.9")
out/ipad/en/1-knobs.png      2064 × 2752   (iPad 13")
out/play/sr/1-knobs.png      1080 × 1920   (9:16)
out/play/feature_graphic.png 1024 × 500    (Google Play)
```

## Slajdovi i redosled

1. **knobs** — Detaljan prikaz podešavanja potenciometara pojačala i gitare (Gain, EQ, Presence, Master, Pickup selektor).
2. **knobs2** — Prikaz dela sa potenciometrima pedala u signalnom lancu (Overdrive, Distortion, Fuzz, Delay kontrole).
3. **home** — Dialer ekran sa pretragom tonova, izborom akustičnog okruženja (soba/bina/studio) i brzim pesmama.
4. **garage** — Garaža opreme: kolekcija gitara, pojačala i pedala.
5. **catalog** — Katalog sa 78+ modela poznate opreme spremnih za dodavanje jednim dodirom.
6. **saved** — Biblioteka sačuvanih preseta i podešavanja za pesme.
7. **privacy** — Tekstualni slajd sa ikonicom na brend podlozi: 100% lokalno čuvanje opreme i biblioteke, bez obaveznih naloga i cloud-a.

## Napomene

- Preporučeni fontovi: Arial Bold / Supplemental na macOS-u pokrivaju sva naša slova (č, ć, đ, š, ž, nemačke umlaute, francuske i španske akcente).
- Zavisnost: Pillow (`pip3 install Pillow`).
- Folder `out/` je privremen i ignorisan u gitu; `raw/` i `raw_ipad/` se čuvaju u verzionisanju.
