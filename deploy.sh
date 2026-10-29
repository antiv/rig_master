#!/usr/bin/env bash
#
# deploy.sh — podiže verziju, bilduje release artefakt i kopira ga u root projekta.
# Opciono otprema AAB direktno na Google Play (test ili public/production track).
#
# Podrazumevano: AAB (za Play Store), uz bump verzije (patch + build broj).
#   pubspec  version: X.Y.Z+N  ->  X.Y.(Z+1)+(N+1)
# Izlaz: rig-master-<versionName>.aab (ili .apk) u root-u projekta.
#
# Upotreba:
#   ./deploy.sh                          # AAB, sa bump-om verzije (lokalni build)
#   ./deploy.sh --upload                 # AAB sa bump-om i upload-om na test (internal track)
#   ./deploy.sh --upload --track production # AAB sa upload-om na Google Play za javno objavljivanje (public)
#   ./deploy.sh --upload --track internal   # AAB sa upload-om na interni test track
#   ./deploy.sh apk                      # APK umesto AAB (za lokalno testiranje)
#   ./deploy.sh --no-bump                # bez podizanja verzije
#   ./deploy.sh --upload --no-bump       # AAB sa upload-om, bez podizanja verzije
#
set -euo pipefail

# --- Lokacija projekta (skript radi i ako se pozove iz drugog dir-a) ---
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

PUBSPEC="pubspec.yaml"
ARTIFACT="rig-master"
PLAY_UPLOAD="tool/play_upload.py"
ENV_FILE="android/deploy.env"

# --- Parsiranje argumenata ---
FORMAT="aab"
BUMP=true
UPLOAD=false
TRACK_ARG=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    apk)
      FORMAT="apk"
      shift
      ;;
    aab)
      FORMAT="aab"
      shift
      ;;
    --upload)
      UPLOAD=true
      shift
      ;;
    --test)
      UPLOAD=true
      TRACK_ARG="internal"
      shift
      ;;
    --public)
      UPLOAD=true
      TRACK_ARG="production"
      shift
      ;;
    --track)
      if [[ -z "${2:-}" ]]; then
        echo "Greška: --track zahteva naziv staze (internal | alpha | beta | production)" >&2
        exit 1
      fi
      TRACK_ARG="$2"
      shift 2
      ;;
    --no-bump)
      BUMP=false
      shift
      ;;
    -h|--help)
      sed -n '11,18p' "$0" | sed 's/^#[[:space:]]\{0,1\}//'
      exit 0
      ;;
    *)
      echo "Nepoznat argument: $1" >&2
      echo "Dozvoljeno: apk | aab | --upload | --test | --public | --track <name> | --no-bump | --help" >&2
      exit 64
      ;;
  esac
done

if [ "$UPLOAD" = true ] && [ "$FORMAT" = "apk" ]; then
  echo "Greška: --upload podržava samo AAB format (App Bundle), ne APK." >&2
  exit 1
fi

# --- Provere za Google Play upload pre build-a i bump-a ---
if [ "$UPLOAD" = true ]; then
  if [ ! -f "$ENV_FILE" ]; then
    echo "Nedostaje $ENV_FILE — kopiraj android/deploy.env.example i popuni." >&2
    exit 1
  fi
  # shellcheck disable=SC1090
  source "$ENV_FILE"
  if [ -z "${PLAY_SERVICE_ACCOUNT_JSON:-}" ]; then
    echo "PLAY_SERVICE_ACCOUNT_JSON nije postavljen u $ENV_FILE" >&2
    exit 1
  fi
  if [ ! -f "$PLAY_SERVICE_ACCOUNT_JSON" ]; then
    echo "JSON ključ servisnog naloga nije pronađen: PLAY_SERVICE_ACCOUNT_JSON=$PLAY_SERVICE_ACCOUNT_JSON" >&2
    exit 1
  fi
  if ! python3 -c 'import googleapiclient, google.oauth2' 2>/dev/null; then
    echo "python3 nema Play API biblioteke: pip3 install google-api-python-client google-auth" >&2
    exit 1
  fi
  if [ ! -f "$PLAY_UPLOAD" ]; then
    echo "Nedostaje skripta $PLAY_UPLOAD" >&2
    exit 1
  fi

  # applicationId je Play naziv paketa
  PACKAGE="$(grep -E 'applicationId[[:space:]]*=' android/app/build.gradle.kts | head -1 | sed -E 's/.*"([^"]+)".*/\1/')"
  if [ -z "$PACKAGE" ]; then
    echo "Ne mogu da pročitam applicationId iz android/app/build.gradle.kts" >&2
    exit 1
  fi
fi

# --- FVM Flutter (sve komande kroz FVM, po konvenciji projekta) ---
export PATH="$PATH:/opt/homebrew/bin"
FLUTTER="fvm flutter"

# --- Pročitaj trenutnu verziju iz pubspec: "version: X.Y.Z+N" ---
version_line="$(grep -E '^version:[[:space:]]*[0-9]' "$PUBSPEC" | head -1)"
if [[ -z "$version_line" ]]; then
  echo "Ne mogu da nađem 'version:' u $PUBSPEC" >&2
  exit 1
fi
current="$(echo "$version_line" | sed -E 's/^version:[[:space:]]*//' | tr -d '[:space:]')"
name="${current%%+*}"            # X.Y.Z
build="${current#*+}"            # N
if [[ "$build" == "$current" ]]; then build=0; fi

IFS='.' read -r major minor patch <<< "$name"

if $BUMP; then
  patch=$((patch + 1))
  build=$((build + 1))
  new_name="${major}.${minor}.${patch}"
  new_version="${new_name}+${build}"
  # Zameni version liniju u pubspec-u (in-place, BSD/sed kompatibilno).
  sed -i.bak -E "s/^version:[[:space:]]*.*/version: ${new_version}/" "$PUBSPEC"
  rm -f "${PUBSPEC}.bak"
  echo "Verzija: ${current}  ->  ${new_version}"
else
  new_name="$name"
  new_version="$current"
  echo "Verzija (bez promene): ${new_version}"
fi

# --- Build ---
# Dart obfuskacija + native debug simboli (čitljivi crash izveštaji na Play
# Console; rešava upozorenje "no deobfuscation file").
SYMBOLS_DIR="build/debug-symbols/${new_name}"
mkdir -p "$SYMBOLS_DIR"
OBFUSCATE_ARGS=(--obfuscate --split-debug-info="$SYMBOLS_DIR")

BUILD_ARGS=("${OBFUSCATE_ARGS[@]}")
if [[ -f ".env" ]]; then
  echo "Učitavam promenljive iz .env fajla (MATE / Gemini)..."
  BUILD_ARGS+=(--dart-define-from-file=.env)
fi

echo "Bildujem ${FORMAT} (release, sa debug simbolima)..."
if [[ "$FORMAT" == "apk" ]]; then
  $FLUTTER build apk --release "${BUILD_ARGS[@]}"
  src="build/app/outputs/flutter-apk/app-release.apk"
  ext="apk"
else
  $FLUTTER build appbundle --release "${BUILD_ARGS[@]}"
  src="build/app/outputs/bundle/release/app-release.aab"
  ext="aab"
fi

if [[ ! -f "$src" ]]; then
  echo "Build nije proizveo očekivani fajl: $src" >&2
  exit 1
fi

# --- Kopiraj u root kao rig-master-<verzija>.<ext> ---
dest="${ARTIFACT}-${new_name}.${ext}"
cp "$src" "$dest"

size="$(du -h "$dest" | cut -f1)"
echo ""
echo "✓ Gotovo: ${dest} (${size})"
echo "  Izvor:  ${src}"
echo "  Debug simboli: ${SYMBOLS_DIR}/"

if [ "$UPLOAD" = true ]; then
  # Prioritet staze: argument komandne linije > env fajl > podrazumevano 'internal'
  TARGET_TRACK="${TRACK_ARG:-${PLAY_TRACK:-internal}}"
  echo ""
  echo "Otpremam ${dest} na Google Play (${PACKAGE}, track: ${TARGET_TRACK})..."
  python3 "$PLAY_UPLOAD" "$dest" "$PACKAGE" --track "$TARGET_TRACK" --key "$PLAY_SERVICE_ACCOUNT_JSON"
  echo "✓ Uspešno otpremljeno na Google Play (${TARGET_TRACK})."
  if [[ "$TARGET_TRACK" == "internal" ]]; then
    echo "  Bundle se obrađuje u Play Console pod: Testing → Internal testing."
  elif [[ "$TARGET_TRACK" == "production" ]]; then
    echo "  Bundle se obrađuje u Play Console pod: Production (Javno izdanje)."
  fi
else
  if [[ "$FORMAT" == "aab" ]]; then
    echo ""
    echo "  Play Console: ako vidiš upozorenje za simbole, otpremi native debug"
    echo "  simbole (App bundle explorer → Downloads → Upload). Sadržaj: ${SYMBOLS_DIR}"
  fi
fi
