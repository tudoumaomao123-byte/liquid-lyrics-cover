#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Delegate to cross-platform Node WebGL2 engine when on non-macOS or explicitly requesting web/html/list
for _arg in "$@"; do
  if [[ "$_arg" == "--html" || "$_arg" == "web" || "$_arg" == "--list-styles" ]]; then
    exec node "$SCRIPT_DIR/render.mjs" "$@"
  fi
done
if [[ "$(uname -s)" != "Darwin" ]]; then
  exec node "$SCRIPT_DIR/render.mjs" "$@"
fi

SWIFT_SRC="$SCRIPT_DIR/liquid_lyrics_card.swift"
FETCH_SCRIPT="$SCRIPT_DIR/fetch_artwork.py"
CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/liquid-lyrics-cover"
mkdir -p "$CACHE_DIR"

# Locate a valid macOS SDK (prefer macOS 26+ SDK with valid SDKSettings.plist)
find_macos_sdk() {
  local candidates=(
    "/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX.sdk"
    /Applications/Xcode*.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX26*.sdk
    /Library/Developer/CommandLineTools/SDKs/MacOSX26*.sdk
    /Library/Developer/CommandLineTools/SDKs/MacOSX.sdk
  )
  for sdk in "${candidates[@]}"; do
    if [[ -d "$sdk" && -f "$sdk/SDKSettings.plist" ]]; then
      echo "$sdk"
      return 0
    fi
  done
  local xc_sdk
  xc_sdk="$(unset SDKROOT; xcrun --show-sdk-path 2>/dev/null || true)"
  if [[ -n "$xc_sdk" && -f "$xc_sdk/SDKSettings.plist" ]]; then
    echo "$xc_sdk"
    return 0
  fi
  return 1
}

SDK_PATH="$(find_macos_sdk || true)"
if [[ -z "$SDK_PATH" ]]; then
  echo "Error: Could not find a valid macOS SDK. Install Xcode or Command Line Tools." >&2
  exit 1
fi

ARCH="$(uname -m)"
MACOS_MAJOR="$(sw_vers -productVersion | awk -F. '{print $1}')"
if [[ "$MACOS_MAJOR" -ge 26 ]]; then
  TARGET="${ARCH}-apple-macosx26.0"
else
  TARGET="${ARCH}-apple-macosx14.0"
fi

SRC_HASH="$(shasum -a 256 "$SWIFT_SRC" | awk '{print substr($1, 1, 12)}')"
BIN_PATH="$CACHE_DIR/liquid-lyrics-card-${ARCH}-${MACOS_MAJOR}-${SRC_HASH}"

if [[ ! -x "$BIN_PATH" ]]; then
  TMP_BIN="${BIN_PATH}.tmp.$$"
  swiftc -O -sdk "$SDK_PATH" -target "$TARGET" \
    -framework AppKit -framework SwiftUI -framework CoreGraphics \
    "$SWIFT_SRC" -o "$TMP_BIN"
  mv "$TMP_BIN" "$BIN_PATH"
fi

# Intercept optional --auto-artwork flag to fetch official Apple Music cover automatically
ARGS=()
AUTO_ARTWORK=0
CONFIG_VAL=""
TITLE_VAL=""
ARTIST_VAL=""
ARTWORK_VAL=""
HAS_DURATION=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --auto-artwork)
      AUTO_ARTWORK=1
      shift
      ;;
    --config)
      CONFIG_VAL="${2:-}"
      ARGS+=("$1" "${2:-}")
      shift 2
      ;;
    --title)
      TITLE_VAL="${2:-}"
      ARGS+=("$1" "${2:-}")
      shift 2
      ;;
    --artist)
      ARTIST_VAL="${2:-}"
      ARGS+=("$1" "${2:-}")
      shift 2
      ;;
    --artwork)
      ARTWORK_VAL="${2:-}"
      ARGS+=("$1" "${2:-}")
      shift 2
      ;;
    --duration)
      HAS_DURATION=1
      ARGS+=("$1" "${2:-}")
      shift 2
      ;;
    *)
      ARGS+=("$1")
      shift
      ;;
  esac
done

# Fill missing title/artist/artwork/duration info from --config when --auto-artwork is enabled
if [[ "$AUTO_ARTWORK" -eq 1 && -n "$CONFIG_VAL" && -f "$CONFIG_VAL" ]]; then
  CFG_INFO="$(python3 -c '
import json, sys
d = json.load(open(sys.argv[1], encoding="utf-8"))
print(d.get("title") or "")
print(d.get("artist") or "")
print(d.get("artwork") or "")
print("1" if d.get("duration") is not None else "0")
' "$CONFIG_VAL" 2>/dev/null || true)"
  if [[ -n "$CFG_INFO" ]]; then
    CFG_TITLE="$(printf '%s\n' "$CFG_INFO" | sed -n '1p')"
    CFG_ARTIST="$(printf '%s\n' "$CFG_INFO" | sed -n '2p')"
    CFG_ARTWORK="$(printf '%s\n' "$CFG_INFO" | sed -n '3p')"
    CFG_HAS_DUR="$(printf '%s\n' "$CFG_INFO" | sed -n '4p')"
    [[ -z "$TITLE_VAL" ]] && TITLE_VAL="$CFG_TITLE"
    [[ -z "$ARTIST_VAL" ]] && ARTIST_VAL="$CFG_ARTIST"
    [[ -z "$ARTWORK_VAL" ]] && ARTWORK_VAL="$CFG_ARTWORK"
    [[ "$HAS_DURATION" -eq 0 && "$CFG_HAS_DUR" == "1" ]] && HAS_DURATION=1
  fi
fi

if [[ "$AUTO_ARTWORK" -eq 1 && -z "$ARTWORK_VAL" && -n "${TITLE_VAL}${ARTIST_VAL}" ]]; then
  ART_KEY="$(printf '%s|%s' "$TITLE_VAL" "$ARTIST_VAL" | shasum -a 256 | awk '{print substr($1, 1, 12)}')"
  FETCHED_ART="$CACHE_DIR/artwork-${ART_KEY}.jpg"
  META_JSON="$(python3 "$FETCH_SCRIPT" --title "$TITLE_VAL" --artist "$ARTIST_VAL" --out "$FETCHED_ART" 2>/dev/null || true)"
  if [[ -f "$FETCHED_ART" && -s "$FETCHED_ART" ]]; then
    ARGS+=("--artwork" "$FETCHED_ART")
    if [[ "$HAS_DURATION" -eq 0 && -n "$META_JSON" ]]; then
      DUR="$(python3 -c 'import json,sys; d=json.loads(sys.argv[1]); print(d.get("durationSeconds",""))' "$META_JSON" 2>/dev/null || true)"
      if [[ -n "$DUR" ]]; then
        ARGS+=("--duration" "$DUR")
      fi
    fi
  fi
fi

exec "$BIN_PATH" "${ARGS[@]}"
