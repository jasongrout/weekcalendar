#!/bin/sh
# Extract the upper-left test section of every page of a PDF, reading the
# page size from the PDF itself so it works for any paper size.
# Usage: croptest.sh file.pdf [width_in height_in]   (default: 8.5 11)
set -e
pdf=$1
width=${2:-8.5}
height=${3:-11}
# Clamp the crop box to the page (e.g. a landscape letter page is wider but
# shorter than a portrait test section)
bbox=$(pdfinfo "$pdf" | awk -v cw="$width" -v ch="$height" '/Page size/ {
  cw *= 72; ch *= 72
  w = $3 < cw ? $3 : cw
  b = $5 - ch; if (b < 0) b = 0
  print 0, b, w, $5
}')
pdfcrop --bbox "$bbox" "$pdf" "${pdf%.pdf}-test.pdf"
