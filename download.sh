#!/bin/sh
# ColorOS 17 Full Hybrid ROM Downloader & Auto-Joiner
# Supports: macOS, Linux, and Android Termux (compatible with sh, bash, and zsh)
#
# Usage:
#   ./download.sh mayfly
#   ./download.sh mayfly -o /custom/dir
#   curl -fsSL https://raw.githubusercontent.com/dopaemon/ColorOS-OTA/main/download.sh | sh -s -- mayfly
#
# Destinations:
#   - Termux        : /sdcard/  (REQUIRES `termux-setup-storage` first!)
#   - macOS / Linux : ~/Downloads/

set -eu

OTA_REPO="${COLOROS_OTA_REPO:-dopaemon/ColorOS-OTA}"
DEVICE=""
TAG_OVERRIDE=""
OUT_OVERRIDE=""
KEEP_PARTS=0

usage() {
  printf 'Usage: %s <device> [-o <dir>] [--tag <release_tag>] [--keep-parts]\n' "$0"
  printf 'Example:\n'
  printf '  %s mayfly\n' "$0"
  printf '\nDefault destination:\n'
  printf '  Termux        : /sdcard/ (requires `termux-setup-storage` first)\n'
  printf '  macOS / Linux : ~/Downloads/\n'
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    -h|--help)
      usage
      exit 0
      ;;
    -o|--out|--dir)
      [ "$#" -ge 2 ] || { printf 'ERROR: %s requires a directory path\n' "$1" >&2; exit 2; }
      OUT_OVERRIDE="$2"
      shift 2
      ;;
    --tag)
      [ "$#" -ge 2 ] || { printf 'ERROR: --tag requires a value\n' >&2; exit 2; }
      TAG_OVERRIDE="$2"
      shift 2
      ;;
    --repo)
      [ "$#" -ge 2 ] || { printf 'ERROR: --repo requires owner/repo\n' >&2; exit 2; }
      OTA_REPO="$2"
      shift 2
      ;;
    --keep-parts)
      KEEP_PARTS=1
      shift
      ;;
    -*)
      printf 'ERROR: Unknown option: %s\n' "$1" >&2
      usage >&2
      exit 2
      ;;
    *)
      if [ -z "$DEVICE" ]; then
        DEVICE="$1"
      else
        printf 'ERROR: Unexpected extra argument: %s\n' "$1" >&2
        usage >&2
        exit 2
      fi
      shift
      ;;
  esac
done

if [ -z "$DEVICE" ]; then
  usage >&2
  exit 2
fi

TAG="${TAG_OVERRIDE:-base-$DEVICE}"
BASE_URL="${COLOROS_BASE_URL:-https://github.com/$OTA_REPO/releases/download/$TAG}"

# Detect Termux environment
IS_TERMUX=0
if [ -n "${TERMUX_VERSION:-}" ] || [ "${PREFIX:-}" = "/data/data/com.termux/files/usr" ]; then
  IS_TERMUX=1
fi

# Determine download destination (and enforce termux-setup-storage on Termux!)
if [ "$IS_TERMUX" = "1" ]; then
  TERMUX_STORAGE_LINK="${COLOROS_TERMUX_STORAGE_DIR:-$HOME/storage/shared}"
  DEST_DIR="${OUT_OVERRIDE:-${COLOROS_TERMUX_SDCARD:-/sdcard}}"
  if [ ! -d "$TERMUX_STORAGE_LINK" ]; then
    printf '================================================================\n' >&2
    printf '  [Termux] CHUA CAP QUYEN TRUY CAP BO NHO (/sdcard)!\n' >&2
    printf '  Storage permission is NOT set up yet in Termux.\n' >&2
    printf '================================================================\n' >&2
    printf 'Hay chay lenh sau, bam "Cho phep / Allow", roi chay lai:\n\n' >&2
    printf '    termux-setup-storage\n\n' >&2
    printf 'Sau do chay lai: %s %s\n' "$0" "$DEVICE" >&2
    exit 1
  fi
  PROBE="$DEST_DIR/.coloros_write_probe_$$"
  if ! ( : > "$PROBE" ) 2>/dev/null; then
    printf '================================================================\n' >&2
    printf '  [Termux] KHONG THE GHI VAO %s!\n' "$DEST_DIR" >&2
    printf '  Cannot write to %s — please grant storage permission.\n' "$DEST_DIR" >&2
    printf '================================================================\n' >&2
    printf 'Hay chay lai lenh sau va bam "Cho phep / Allow":\n\n' >&2
    printf '    termux-setup-storage\n\n' >&2
    exit 1
  fi
  rm -f "$PROBE"
else
  if [ -n "$OUT_OVERRIDE" ]; then
    DEST_DIR="$OUT_OVERRIDE"
  else
    DEST_DIR="$HOME/Downloads"
    if [ "$(uname -s 2>/dev/null || echo Linux)" != "Darwin" ]; then
      if [ -n "${XDG_DOWNLOAD_DIR:-}" ]; then
        DEST_DIR="$XDG_DOWNLOAD_DIR"
      elif [ -f "${XDG_CONFIG_HOME:-$HOME/.config}/user-dirs.dirs" ]; then
        XDG_VAL=$(awk -F= '/^XDG_DOWNLOAD_DIR=/{gsub(/^"|"$/, "", $2); print $2; exit}' "${XDG_CONFIG_HOME:-$HOME/.config}/user-dirs.dirs" 2>/dev/null || true)
        if [ -n "$XDG_VAL" ]; then
          DEST_DIR=$(printf '%s' "$XDG_VAL" | sed "s#^\$HOME#$HOME#")
        fi
      fi
    fi
  fi
  mkdir -p "$DEST_DIR"
fi

# Check required tools
DL_TOOL=""
if command -v curl >/dev/null 2>&1; then
  DL_TOOL="curl"
elif command -v wget >/dev/null 2>&1; then
  DL_TOOL="wget"
else
  printf 'ERROR: Need "curl" (or "wget") to download files.\n' >&2
  if [ "$IS_TERMUX" = "1" ]; then
    printf '  Install on Termux: pkg install curl\n' >&2
  else
    printf '  Install curl using your OS package manager.\n' >&2
  fi
  exit 1
fi

SHA_TOOL=""
if command -v sha256sum >/dev/null 2>&1; then
  SHA_TOOL="sha256sum"
elif command -v shasum >/dev/null 2>&1; then
  SHA_TOOL="shasum"
elif command -v openssl >/dev/null 2>&1; then
  SHA_TOOL="openssl"
else
  printf 'ERROR: Need sha256sum, shasum, or openssl to verify integrity.\n' >&2
  exit 1
fi

calc_sha256() {
  case "$SHA_TOOL" in
    sha256sum) sha256sum "$1" | awk '{print tolower($1)}' ;;
    shasum)    shasum -a 256 "$1" | awk '{print tolower($1)}' ;;
    openssl)   openssl dgst -sha256 "$1" | awk '{print tolower($NF)}' ;;
  esac
}

file_size() {
  if stat -c %s "$1" >/dev/null 2>&1; then
    stat -c %s "$1"
  else
    stat -f %z "$1"
  fi
}

fetch_text() {
  if [ "$DL_TOOL" = "curl" ]; then
    curl -fsSL --retry 3 --retry-delay 2 "$1" -o "$2"
  else
    wget -q -O "$2" "$1"
  fi
}

download_file() {
  # $1 = url, $2 = dest_file
  if [ "$DL_TOOL" = "curl" ]; then
    curl -fL --retry 5 --retry-delay 3 -C - --progress-bar -o "$2" "$1"
  else
    wget -c --tries=5 --waitretry=3 -O "$2" "$1"
  fi
}

STAGE_DIR="$DEST_DIR/.coloros-dl-$TAG"
mkdir -p "$STAGE_DIR"
MANIFEST_FILE="$STAGE_DIR/manifest.txt"

printf '================================================================\n'
printf '  ColorOS 17 Full Hybrid ROM Downloader\n'
printf '================================================================\n'
printf '  Device      : %s (release: %s)\n' "$DEVICE" "$TAG"
printf '  Repository  : %s\n' "$OTA_REPO"
printf '  Destination : %s\n' "$DEST_DIR"
printf '================================================================\n\n'

printf 'Fetching release manifest (%s/manifest.txt)...\n' "$BASE_URL"
if ! fetch_text "$BASE_URL/manifest.txt" "$MANIFEST_FILE"; then
  printf 'ERROR: Could not fetch manifest for device "%s" (tag "%s").\n' "$DEVICE" "$TAG" >&2
  printf 'Check that release "%s" exists in https://github.com/%s/releases\n' "$TAG" "$OTA_REPO" >&2
  rm -rf "$STAGE_DIR"
  exit 1
fi

# Strip CR if any
tr -d '\r' < "$MANIFEST_FILE" > "$MANIFEST_FILE.clean"
mv -f "$MANIFEST_FILE.clean" "$MANIFEST_FILE"

FILENAME=$(awk -F= '$1=="FILENAME"{print $2; exit}' "$MANIFEST_FILE")
TOTAL_SIZE=$(awk -F= '$1=="SIZE"{print $2; exit}' "$MANIFEST_FILE")
EXPECTED_SHA=$(awk -F= '$1=="SHA256"{print tolower($2); exit}' "$MANIFEST_FILE")
TOTAL_PARTS=$(awk -F= '$1=="PART"{n++} END{print n+0}' "$MANIFEST_FILE")

if [ -z "$FILENAME" ] || [ -z "$TOTAL_SIZE" ] || [ -z "$EXPECTED_SHA" ] || [ "$TOTAL_PARTS" -eq 0 ]; then
  printf 'ERROR: Invalid manifest.txt format.\n' >&2
  exit 1
fi

FINAL_PATH="$DEST_DIR/$FILENAME"
PARTIAL_ZIP="$STAGE_DIR/${FILENAME}.merging"
STATE_FILE="$STAGE_DIR/merged.state"

# Check if already downloaded and verified
if [ -f "$FINAL_PATH" ]; then
  CUR_SZ=$(file_size "$FINAL_PATH" || echo 0)
  if [ "$CUR_SZ" = "$TOTAL_SIZE" ]; then
    printf 'Existing file found at %s — verifying SHA-256...\n' "$FINAL_PATH"
    CUR_SHA=$(calc_sha256 "$FINAL_PATH")
    if [ "$CUR_SHA" = "$EXPECTED_SHA" ]; then
      printf '\nOK! File already downloaded and verified:\n  %s\n  SHA-256: %s\n' "$FINAL_PATH" "$CUR_SHA"
      rm -rf "$STAGE_DIR"
      exit 0
    else
      printf 'Existing file SHA-256 mismatch — re-downloading cleanly.\n'
      rm -f "$FINAL_PATH"
    fi
  fi
fi

# Check resume state of streaming merge
MERGED_COUNT=0
MERGED_BYTES=0
if [ -f "$STATE_FILE" ] && [ -f "$PARTIAL_ZIP" ]; then
  SAVED_COUNT=$(awk '{print $1}' "$STATE_FILE" 2>/dev/null || echo 0)
  SAVED_BYTES=$(awk '{print $2}' "$STATE_FILE" 2>/dev/null || echo 0)
  ACTUAL_BYTES=$(file_size "$PARTIAL_ZIP" || echo 0)
  if [ "$ACTUAL_BYTES" = "$SAVED_BYTES" ] && [ "$SAVED_COUNT" -gt 0 ]; then
    MERGED_COUNT="$SAVED_COUNT"
    MERGED_BYTES="$SAVED_BYTES"
    printf 'Resuming previous download (%s/%s parts already merged & verified).\n' "$MERGED_COUNT" "$TOTAL_PARTS"
  else
    rm -f "$PARTIAL_ZIP" "$STATE_FILE"
  fi
else
  rm -f "$PARTIAL_ZIP" "$STATE_FILE"
fi

# Check available free disk space (streaming merge needs remaining bytes + max 1 part + 256 MiB margin)
MAX_PART_SZ=$(awk -F= '$1=="PART"{split($2,a,"|"); if(a[2]+0>m) m=a[2]+0} END{print m+0}' "$MANIFEST_FILE")
REM_BYTES=$((TOTAL_SIZE - MERGED_BYTES))
if [ "$KEEP_PARTS" = "1" ]; then
  NEED_KB=$(( (REM_BYTES + TOTAL_SIZE) / 1024 + 262144 ))
else
  NEED_KB=$(( (REM_BYTES + MAX_PART_SZ) / 1024 + 262144 ))
fi
AVAIL_KB=$(df -Pk "$DEST_DIR" 2>/dev/null | awk 'NR==2 {print $4+0}')
if [ -n "$AVAIL_KB" ] && [ "$AVAIL_KB" -gt 0 ] && [ "$AVAIL_KB" -lt "$NEED_KB" ]; then
  printf 'ERROR: Insufficient free disk space in %s!\n' "$DEST_DIR" >&2
  printf '  Available: %s MiB | Required: ~%s MiB\n' "$((AVAIL_KB / 1024))" "$((NEED_KB / 1024))" >&2
  exit 1
fi

printf 'Target file : %s (%s MiB, %s parts)\n\n' "$FILENAME" "$((TOTAL_SIZE / 1048576))" "$TOTAL_PARTS"

# Extract PART lines into a temp list so we don't hold stdin inside the loop
PARTS_LIST="$STAGE_DIR/parts.list"
awk -F= '$1=="PART"{print $2}' "$MANIFEST_FILE" > "$PARTS_LIST"

IDX=0
while IFS='|' read -r PNAME PSIZE PSHA; do
  IDX=$((IDX + 1))
  PSHA=$(printf '%s' "$PSHA" | tr 'A-F' 'a-f')
  if [ "$IDX" -le "$MERGED_COUNT" ]; then
    printf '[%s/%s] %s — already merged, skipping.\n' "$IDX" "$TOTAL_PARTS" "$PNAME"
    continue
  fi

  PPATH="$STAGE_DIR/$PNAME"
  PURL="$BASE_URL/$PNAME"
  ATTEMPT=1
  VERIFIED=0

  while [ "$ATTEMPT" -le 3 ]; do
    printf '[%s/%s] Downloading %s (%s MiB)...\n' "$IDX" "$TOTAL_PARTS" "$PNAME" "$((PSIZE / 1048576))"
    if download_file "$PURL" "$PPATH"; then
      GOT_SZ=$(file_size "$PPATH" || echo 0)
      if [ "$GOT_SZ" = "$PSIZE" ]; then
        printf '[%s/%s] Verifying part SHA-256...\n' "$IDX" "$TOTAL_PARTS"
        GOT_SHA=$(calc_sha256 "$PPATH")
        if [ "$GOT_SHA" = "$PSHA" ]; then
          VERIFIED=1
          break
        fi
        printf 'WARNING: %s SHA-256 mismatch (attempt %s/3) — retrying fresh...\n' "$PNAME" "$ATTEMPT" >&2
      else
        printf 'WARNING: %s size mismatch (%s != %s, attempt %s/3) — retrying fresh...\n' "$PNAME" "$GOT_SZ" "$PSIZE" "$ATTEMPT" >&2
      fi
    else
      printf 'WARNING: Download failed for %s (attempt %s/3) — retrying...\n' "$PNAME" "$ATTEMPT" >&2
    fi
    rm -f "$PPATH"
    ATTEMPT=$((ATTEMPT + 1))
  done

  if [ "$VERIFIED" != "1" ]; then
    printf 'ERROR: Failed to download verified part %s after 3 attempts.\n' "$PNAME" >&2
    exit 1
  fi

  printf '[%s/%s] Merging %s...\n' "$IDX" "$TOTAL_PARTS" "$PNAME"
  cat "$PPATH" >> "$PARTIAL_ZIP"
  MERGED_BYTES=$((MERGED_BYTES + PSIZE))
  ACTUAL_BYTES=$(file_size "$PARTIAL_ZIP" || echo 0)
  if [ "$ACTUAL_BYTES" != "$MERGED_BYTES" ]; then
    printf 'ERROR: Merge size mismatch (%s != %s) — aborting.\n' "$ACTUAL_BYTES" "$MERGED_BYTES" >&2
    rm -f "$PARTIAL_ZIP" "$STATE_FILE"
    exit 1
  fi
  MERGED_COUNT="$IDX"
  printf '%s %s\n' "$MERGED_COUNT" "$MERGED_BYTES" > "$STATE_FILE"

  if [ "$KEEP_PARTS" != "1" ]; then
    rm -f "$PPATH"
  fi
done < "$PARTS_LIST"

printf '\nVerifying final joined archive SHA-256 (please wait)...\n'
FINAL_SZ=$(file_size "$PARTIAL_ZIP" || echo 0)
if [ "$FINAL_SZ" != "$TOTAL_SIZE" ]; then
  printf 'ERROR: Final file size mismatch (%s != %s)!\n' "$FINAL_SZ" "$TOTAL_SIZE" >&2
  exit 1
fi

FINAL_SHA=$(calc_sha256 "$PARTIAL_ZIP")
if [ "$FINAL_SHA" != "$EXPECTED_SHA" ]; then
  printf 'ERROR: Final SHA-256 mismatch!\n' >&2
  printf '  Expected: %s\n  Got     : %s\n' "$EXPECTED_SHA" "$FINAL_SHA" >&2
  exit 1
fi

mv -f "$PARTIAL_ZIP" "$FINAL_PATH"
if [ "$KEEP_PARTS" != "1" ]; then
  rm -rf "$STAGE_DIR"
else
  rm -f "$STATE_FILE" "$PARTS_LIST"
fi

printf '\n================================================================\n'
printf '  DOWNLOAD & MERGE COMPLETE (100%% VERIFIED)!\n'
printf '================================================================\n'
printf '  Saved to : %s\n' "$FINAL_PATH"
printf '  Size     : %s bytes (%s MiB)\n' "$FINAL_SZ" "$((FINAL_SZ / 1048576))"
printf '  SHA-256  : %s\n' "$FINAL_SHA"
printf '================================================================\n'
if [ "$IS_TERMUX" = "1" ]; then
  printf '  Next: Reboot to OrangeFox / TWRP -> Install -> select the ZIP in /sdcard/!\n'
else
  printf '  Mode 1 (TWRP)    : Copy ZIP to phone -> Install in OrangeFox/TWRP\n'
  printf '  Mode 2 (Fastboot): Extract ZIP -> run ./clean_flash.sh\n'
fi
printf '================================================================\n'
