#!/bin/bash
# Converts every .html / .zip (or html-inside-zip) in the given folder to PDF in <folder>/PDFs
DIR="$1"
OUT="$DIR/PDFs"
RES="$(cd "$(dirname "$0")" && pwd)"
HELPER="$RES/html2pdf"
# macOS older than 11 (e.g. 10.14 Mojave) needs the legacy web engine helper
[ "$(sw_vers -productVersion | cut -d. -f1)" -lt 11 ] && HELPER="$RES/html2pdf_legacy"
mkdir -p "$OUT"
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
ok=0; fail=0; skip=0

LOG="$OUT/log.txt"
{ echo "run: $(date)"; echo "macOS: $(sw_vers -productVersion 2>&1) $(uname -m)"; echo "helper: $(ls -l "$HELPER" 2>&1)"; } > "$LOG"

topdf() { # $1 html file, $2 output pdf
  "$HELPER" "$1" "$2" >>"$LOG" 2>&1
  rc=$?
  echo "html2pdf rc=$rc for: $1" >> "$LOG"
  [ -s "$2" ]
}

shopt -s nullglob nocaseglob
for f in "$DIR"/*.html "$DIR"/*.htm "$DIR"/*.zip; do
  base=$(basename "$f"); name="${base%.*}"
  echo "file: $f" >> "$LOG"
  if unzip -tq "$f" >>"$LOG" 2>&1; then
    d="$WORK/x_$name"; mkdir -p "$d"; unzip -qo "$f" -d "$d" 2>/dev/null
    list=$(find "$d" -type f \( -iname '*.html' -o -iname '*.htm' \) -not -path '*/__MACOSX/*')
    [ -z "$list" ] && { fail=$((fail+1)); continue; }
    # PDF is named exactly after the HTML file inside the zip (x.html -> x.pdf)
    while IFS= read -r h; do
      hb=$(basename "$h"); target="$OUT/${hb%.*}.pdf"
      if [ -e "$target" ]; then skip=$((skip+1)); continue; fi
      if topdf "$h" "$target"; then ok=$((ok+1)); else fail=$((fail+1)); fi
    done <<< "$list"
  else
    case "$f" in *.zip|*.ZIP) fail=$((fail+1)); continue;; esac
    if [ -e "$OUT/$name.pdf" ]; then skip=$((skip+1)); continue; fi
    if topdf "$f" "$OUT/$name.pdf"; then ok=$((ok+1)); else fail=$((fail+1)); fi
  fi
done
echo "$ok|$fail|$skip"
