#!/bin/bash
#
# promote.sh — promote the tested release of RigMaster to production on both stores.
#
#   tool/promote.sh --dry-run --notes-file notes.json   # check both stores, change nothing
#   tool/promote.sh --notes en="..." --notes sr="..."
#
#   --notes LANG=TEXT     What's New for one language (en, sr, de, es, fr); repeatable.
#   --notes-en / --notes-sr shorthands
#   --notes-file F        the same as JSON: {"en": "...", "de": "..."}
#   --android | --ios     only one store (default: both)
#   --rollout F           Play staged rollout, 0 < F < 1 (default: 1.0 everyone)
#   --manual-release      App Store: wait for "Release" after approval (default: live on approval)
#
set -euo pipefail

TOOL="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(dirname "$TOOL")"

ANDROID=true; IOS=true; OPTS=(); PLAY_OPTS=(); ASC_OPTS=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    --android)        IOS=false ;;
    --ios)            ANDROID=false ;;
    --dry-run)        OPTS+=(--dry-run) ;;
    --notes)          OPTS+=(--notes "$2"); shift ;;
    --notes-en)       OPTS+=(--notes "en=$2"); shift ;;
    --notes-sr)       OPTS+=(--notes "sr=$2"); shift ;;
    --notes-file)     OPTS+=(--notes-file "$(cd "$(dirname "$2")" && pwd)/$(basename "$2")"); shift ;;
    --rollout)        PLAY_OPTS+=(--rollout "$2"); shift ;;
    --manual-release) ASC_OPTS+=(--manual-release) ;;
    *) echo "Unknown argument: $1" >&2; exit 64 ;;
  esac
  shift
done

version="$(grep -m1 -E '^version:' "$ROOT/pubspec.yaml" | sed -E 's/^version:[[:space:]]*//' | tr -d '[:space:]')"
name="${version%%+*}"; code="${version#*+}"
[[ "$code" != "$version" ]] || { echo "No +build in version '$version'" >&2; exit 1; }
echo "== RigMaster $name ($code)"

if $ANDROID; then
  package="rs.antonijevic.rig_master"
  # shellcheck disable=SC1091
  if [[ -f "$ROOT/android/deploy.env" ]]; then
    source "$ROOT/android/deploy.env"
  fi
  echo "-- Google Play"
  PLAY_SERVICE_ACCOUNT_JSON="${PLAY_SERVICE_ACCOUNT_JSON:-}" python3 -u "$TOOL/play_promote.py" \
    "$package" "$code" ${PLAY_OPTS[@]+"${PLAY_OPTS[@]}"} ${OPTS[@]+"${OPTS[@]}"}
fi

if $IOS; then
  bundle="rs.antonijevic.rigMaster"
  # shellcheck disable=SC1091
  if [[ -f "$ROOT/ios/deploy.env" ]]; then
    source "$ROOT/ios/deploy.env"
  fi
  echo "-- App Store"
  ASC_KEY_ID="${ASC_KEY_ID:-}" ASC_ISSUER_ID="${ASC_ISSUER_ID:-}" ASC_KEY_PATH="${ASC_KEY_PATH:-}" \
    python3 -u "$TOOL/asc_submit.py" "$bundle" "$name" "$code" ${ASC_OPTS[@]+"${ASC_OPTS[@]}"} ${OPTS[@]+"${OPTS[@]}"}
fi
