#!/bin/bash
#
# upload_listings.sh — Upload store listings (texts, screenshots, feature graphic)
# to Google Play and Apple App Store Connect via official APIs.
#
# Usage:
#   tool/upload_listings.sh [--dry-run]
#   tool/upload_listings.sh --android [--dry-run] [--send-for-review]
#   tool/upload_listings.sh --ios [--dry-run]
#
set -euo pipefail

TOOL="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(dirname "$TOOL")"

ANDROID=true
IOS=true
DRY_RUN=""
SEND_REVIEW=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --android)
      IOS=false
      ;;
    --ios)
      ANDROID=false
      ;;
    --dry-run)
      DRY_RUN="--dry-run"
      ;;
    --send-for-review)
      SEND_REVIEW="--send-for-review"
      ;;
    *)
      echo "Unknown flag: $1"
      echo "Usage: $0 [--android | --ios] [--dry-run] [--send-for-review]"
      exit 1
      ;;
  esac
  shift
done

version="$(grep -m1 -E '^version:' "$ROOT/pubspec.yaml" | sed -E 's/^version:[[:space:]]*//' | cut -d'+' -f1 | tr -d '[:space:]')"

echo "============================================================"
echo " RigMaster Store Assets Uploader"
echo " Version: $version"
echo " Mode:    $([ -n "$DRY_RUN" ] && echo "DRY RUN (no changes)" || echo "LIVE UPLOAD")"
echo "============================================================"

# --- 1. Google Play ---
if $ANDROID; then
  echo ""
  echo "--> [Google Play] Uploading listings & media..."
  if [[ -f "$ROOT/android/deploy.env" ]]; then
    set -a
    # shellcheck disable=SC1091
    source "$ROOT/android/deploy.env"
    set +a
  fi

  PLAY_CMD=(python3 "$TOOL/play_listing.py" "rs.antonijevic.rig_master" \
    --texts "$ROOT/marketing/store-listing.json" \
    --shots-dir "$ROOT/marketing/screenshots/out/play" \
    --feature-graphic "$ROOT/marketing/screenshots/out/play/feature_graphic.png")

  if [[ -n "$DRY_RUN" ]]; then
    PLAY_CMD+=("$DRY_RUN")
  fi
  if [[ -n "$SEND_REVIEW" ]]; then
    PLAY_CMD+=("$SEND_REVIEW")
  fi

  "${PLAY_CMD[@]}"
fi

# --- 2. Apple App Store ---
if $IOS; then
  echo ""
  echo "--> [Apple App Store] Uploading listings & screenshots..."
  if [[ -f "$ROOT/ios/deploy.env" ]]; then
    set -a
    # shellcheck disable=SC1091
    source "$ROOT/ios/deploy.env"
    set +a
  fi

  ASC_CMD=(python3 "$TOOL/asc_listing.py" "rs.antonijevic.rigMaster" "$version" \
    --texts "$ROOT/marketing/store-listing.json" \
    --auto-shots "$ROOT/marketing/screenshots/out")

  if [[ -n "$DRY_RUN" ]]; then
    ASC_CMD+=("$DRY_RUN")
  fi

  "${ASC_CMD[@]}"
fi

echo ""
echo "============================================================"
echo " Done!"
echo "============================================================"
