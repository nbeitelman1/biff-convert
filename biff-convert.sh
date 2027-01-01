#!/bin/bash
# biff-convert — convert legacy BIFF .xls files to .xlsx, preserving folder structure.
#
# Usage:
#   ./biff-convert.sh [INPUT_DIR] [OUTPUT_DIR]
#   ./biff-convert.sh --help
#
# Defaults: INPUT_DIR=./in  OUTPUT_DIR=./out
# Requires: LibreOffice (soffice) on PATH.
set -u

if [ "${1:-}" = "--help" ] || [ "${1:-}" = "-h" ]; then
  cat <<'EOF'
biff-convert — legacy BIFF .xls -> .xlsx converter

Usage:
  ./biff-convert.sh [INPUT_DIR] [OUTPUT_DIR]

Arguments:
  INPUT_DIR    Directory scanned recursively for .xls files (default: ./in)
  OUTPUT_DIR   Directory that receives .xlsx files, mirroring the input
               folder structure (default: ./out)

Environment:
  SOFFICE      Path to the LibreOffice binary (default: soffice)
  LOG_FILE     If set, progress lines are also appended to this file.

Example:
  ./biff-convert.sh ~/Downloads/old-spreadsheets ~/Downloads/converted
EOF
  exit 0
fi

IN="${1:-./in}"
OUT="${2:-./out}"
SOFFICE="${SOFFICE:-soffice}"
LOG_FILE="${LOG_FILE:-}"

log() {
  echo "$1"
  [ -n "$LOG_FILE" ] && echo "$1" >> "$LOG_FILE"
}

command -v "$SOFFICE" >/dev/null 2>&1 || { echo "error: LibreOffice (soffice) not found on PATH" >&2; exit 1; }
[ -d "$IN" ] || { echo "error: input directory not found: $IN" >&2; exit 1; }
mkdir -p "$OUT"

N=$(find "$IN" -iname "*.xls" | wc -l | tr -d ' ')
log "staged $N file(s) from $IN"

find "$IN" -iname "*.xls" -print0 | while IFS= read -r -d '' f; do
  rel="${f#$IN/}"
  dir="$(dirname "$rel")"
  mkdir -p "$OUT/$dir"
  "$SOFFICE" --headless --convert-to xlsx "$f" --outdir "$OUT/$dir" >/dev/null 2>&1
done

C=$(find "$OUT" -iname "*.xlsx" | wc -l | tr -d ' ')
log "converted $C of $N"
[ "$C" = "$N" ]
