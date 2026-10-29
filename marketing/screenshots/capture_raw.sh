#!/usr/bin/env bash
# Snima sirove store screenshot-ove na iOS simulatoru, sa UI-jem na tom
# jeziku: raw/<locale>/{knobs,home,garage,catalog,saved}.png
#
# Ekrane postavlja integration_test/store_screenshots_test.dart (demo podaci,
# svaki jezik); ova skripta snima simulator kad test zatraži (<ime>.req).
# iPhone 16 Pro Max daje tačno 1320×2868, format koji App Store traži.
# iPad (13", 2064×2752) u poseban folder:
#   DEVICE_NAME="iPad Pro 13-inch (M4)" RAW_DIR=marketing/screenshots/raw_ipad capture_raw.sh en de
#
#   marketing/screenshots/capture_raw.sh en sr de fr es
#   python3 marketing/screenshots/make_screenshots.py
#
set -euo pipefail

DEVICE_NAME="${DEVICE_NAME:-iPhone 16 Pro Max}"
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
RAW="$(cd "$ROOT" && mkdir -p "${RAW_DIR:-marketing/screenshots/raw}" && cd "${RAW_DIR:-marketing/screenshots/raw}" && pwd)"
[ $# -gt 0 ] || { echo "Upotreba: $0 <locale>... (npr. en sr de fr es)" >&2; exit 1; }
LOCALES=$(IFS=,; echo "$*")

UDID=$(xcrun simctl list devices available -j | python3 -c "
import json,sys
for rt,devs in json.load(sys.stdin)['devices'].items():
    for d in devs:
        if d['name']=='$DEVICE_NAME': print(d['udid']); sys.exit()
sys.exit('Nema simulatora: $DEVICE_NAME')")

xcrun simctl boot "$UDID" 2>/dev/null || true
xcrun simctl bootstatus "$UDID" -b >/dev/null
# Čist status bar: 9:41, puna baterija, bez operatera.
xcrun simctl status_bar "$UDID" override --time 9:41 --batteryState charged \
  --batteryLevel 100 --wifiBars 3 --cellularMode notSupported --operatorName ''

# Snima na svaki zahtev testa, dok test radi.
(
  while true; do
    find "$RAW" -name '*.req' 2>/dev/null | while read -r req; do
      xcrun simctl io "$UDID" screenshot "${req%.req}.png" >/dev/null 2>&1
      rm -f "$req"
      echo "  ✓ ${req#"$RAW"/}" | sed 's/\.req$//'
    done
    sleep 0.2
  done
) &
WATCHER=$!
trap 'kill $WATCHER 2>/dev/null; xcrun simctl status_bar "$UDID" clear' EXIT

cd "$ROOT"
export PATH="$PATH:/opt/homebrew/bin"
fvm flutter test integration_test/store_screenshots_test.dart -d "$UDID" \
  --dart-define=SHOT_DIR="$RAW" --dart-define=LOCALES="$LOCALES"
