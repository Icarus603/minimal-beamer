#!/usr/bin/env bash
# variants.sh — build 3 style variants of a deck so the user can pick by
# looking, not by describing. ("Show, don't tell.")
#
# Usage:  variants.sh path/to/main.tex [pages]
#
# Builds the first `pages` (default 3) pages of each variant into
#   <tex_dir>/build/_variants/<name>/slide-N.png
# Source main.tex is NOT modified; each variant is a copy with a few
# preamble lines inserted before \begin{document}. Only options that are
# standard Beamer (color theme, navigation symbols, font theme) are varied,
# so every variant stays inside the template's rules.
#
# Variants:
#   classic  template as-is (blue, navigation symbols)
#   mono     dove color theme, no navigation symbols (black/white, quiet)
#   warm     beaver color theme, no navigation symbols, serif fonts
#
# Requires pdftoppm (Poppler). Uses build.sh for compilation.

set -u
here="$(cd "$(dirname "$0")" && pwd)"

[ $# -ge 1 ] || { echo "usage: $0 path/to/main.tex [pages]" >&2; exit 64; }
src="$1"; pages="${2:-3}"
[ -f "$src" ] || { echo "error: $src not found" >&2; exit 66; }
command -v pdftoppm >/dev/null 2>&1 || { echo "error: pdftoppm not found (install Poppler)" >&2; exit 127; }

tex_dir="$(cd "$(dirname "$src")" && pwd)"
out_root="$tex_dir/build/_variants"
rm -rf "$out_root"; mkdir -p "$out_root"

declare -a names=(classic mono warm)
declare -a snippets=(
''
'\usecolortheme{dove}\setbeamertemplate{navigation symbols}{}'
'\usecolortheme{beaver}\usefonttheme{serif}\setbeamertemplate{navigation symbols}{}'
)

ok=0
for i in "${!names[@]}"; do
    n="${names[$i]}"; snip="${snippets[$i]}"
    work="$out_root/$n"; mkdir -p "$work"
    # copy deck sources (figures/, tables/, bib) so relative paths resolve
    for item in "$tex_dir"/*; do
        [ "$(basename "$item")" = build ] && continue
        cp -R "$item" "$work"/
    done
    python3 - "$work/main_variant.tex" "$tex_dir/$(basename "$src")" "$snip" <<'PY'
import sys
out, src, snip = sys.argv[1:4]
s = open(src, encoding="utf-8").read()
if snip:
    s = s.replace("\\begin{document}", snip + "\n\\begin{document}", 1)
open(out, "w", encoding="utf-8").write(s)
PY
    if bash "$here/build.sh" "$work/main_variant.tex" >"$work/build.log" 2>&1; then
        pdftoppm -png -r 70 -f 1 -l "$pages" "$work/build/main_variant.pdf" "$work/slide"
        echo "[variants] $n -> $work/slide-*.png"
        ok=$((ok+1))
    else
        echo "[variants] $n FAILED (see $work/build.log)" >&2
    fi
done
[ "$ok" -gt 0 ] || exit 1
echo "[variants] Read the PNGs of each variant, show them to the user, then apply the chosen one to main.tex."
