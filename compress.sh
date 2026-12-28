#!/bin/sh
# Compress main.pdf into CV_EDY_Antoine.pdf (text stays vector, images capped at 600 dpi).
# Usage: ./compress.sh      Requires Ghostscript (gs).
set -eu
cd "$(dirname "$0")"

IN=main.pdf
OUT=CV_EDY_Antoine.pdf
DPI=600
TMP=$(mktemp "${TMPDIR:-/tmp}/cv.XXXXXX")
trap 'rm -f "$TMP"' EXIT

# QFactor sets JPEG quality: lower is better (0.15 = Ghostscript's "maximum quality" level).
gs -q -dSAFER -dBATCH -dNOPAUSE -sDEVICE=pdfwrite \
  -dCompatibilityLevel=1.7 -dDetectDuplicateImages=true \
  -dDownsampleColorImages=true -dColorImageDownsampleType=/Bicubic \
  -dColorImageResolution=$DPI -dColorImageDownsampleThreshold=1.1 \
  -dDownsampleGrayImages=true -dGrayImageDownsampleType=/Bicubic \
  -dGrayImageResolution=$DPI -dGrayImageDownsampleThreshold=1.1 \
  -sOutputFile="$TMP" \
  -c "<< /ColorACSImageDict << /QFactor 0.15 /Blend 1 /HSamples [1 1 1 1] /VSamples [1 1 1 1] >>
         /GrayACSImageDict  << /QFactor 0.15 /Blend 1 /HSamples [1 1 1 1] /VSamples [1 1 1 1] >> >> setdistillerparams" \
  -f "$IN"

cat "$TMP" > "$OUT"
echo "$IN: $(($(wc -c < "$IN") / 1024)) KB -> $OUT: $(($(wc -c < "$OUT") / 1024)) KB"
