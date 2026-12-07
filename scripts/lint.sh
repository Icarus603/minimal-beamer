#!/usr/bin/env bash
# lint.sh — enforce the skill's hard rules on a deck, mechanically.
#
# Usage:  lint.sh path/to/main.tex
#
# Checks (comment lines are ignored):
#   ERROR  colored blocks: block / alertblock / exampleblock / tcolorbox /
#          \setbeamercolor{block...}
#   ERROR  leftover template placeholders (title, author, institute)
#   ERROR  \cite without any \bibliography, or \bibliography without .bib
#   WARN   font shrinking: \footnotesize \small \scriptsize \tiny \tiny
#          (allowed inside lstlisting / verbatim; flagged elsewhere)
#   WARN   AI placeholder headings (关键洞见 / 直觉 / 核心想法 ...)
#   WARN   \usetheme changed from `default`; extra \usepackage vs template
#   WARN   Overfull/Underfull boxes and "Missing character" (tofu) in the
#          last build log, if build/<job>.log exists
#
# Exit: 1 if any ERROR, else 0. WARNs are printed but do not fail; the
# agent must either fix each one or tell the user why it stays.

set -u
[ $# -ge 1 ] || { echo "usage: $0 path/to/main.tex" >&2; exit 64; }
tex="$1"; [ -f "$tex" ] || { echo "error: $tex not found" >&2; exit 66; }
dir="$(cd "$(dirname "$tex")" && pwd)"; job="$(basename "$tex" .tex)"
here="$(cd "$(dirname "$0")" && pwd)"
template="$here/../assets/template/main.tex"

errs=0; warns=0
err()  { echo "ERROR  $*"; errs=$((errs+1)); }
warn() { echo "WARN   $*"; warns=$((warns+1)); }

# numbered, comment-stripped lines: "NN:content"
body="$(awk '{ l=$0; sub(/(^|[^\\])%.*/, "", l); print NR ":" l }' "$tex")"
hits() { printf '%s\n' "$body" | grep -E -- "$1" || true; }

report() { # level pattern message
    local out; out="$(hits "$2")"
    [ -z "$out" ] && return
    while IFS= read -r line; do $1 "$3 (line ${line%%:*}): $(echo "${line#*:}" | sed 's/^[[:space:]]*//' | cut -c1-70)"; done <<<"$out"
}

report err '\\begin\{(block|alertblock|exampleblock|tcolorbox)\}|\\setbeamercolor\{block|\\usepackage(\[[^]]*\])?\{[^}]*tcolorbox' "colored block"
report err 'Title for a minimal beamer presentation|Author One|Name of institution' "template placeholder left"

# font shrinking, excluding listing/verbatim regions
shrink="$(awk '
  /\\begin\{(lstlisting|verbatim|minted)/ {skip=1}
  { l=$0; sub(/(^|[^\\])%.*/, "", l);
    if (!skip && l ~ /\\(footnotesize|small|scriptsize|tiny)([^a-zA-Z]|$)/) print NR ":" l }
  /\\end\{(lstlisting|verbatim|minted)/ {skip=0}' "$tex")"
if [ -n "$shrink" ]; then
    while IFS= read -r line; do warn "font shrinking (line ${line%%:*}): split/trim the frame instead"; done <<<"$shrink"
fi

report warn '关键洞见|關鍵洞見|核心想法|反直觉的结论|反直覺的結論|重要观察|重要觀察|\{直觉\}|\{直覺\}' "AI placeholder heading"

if hits '\\usetheme[{]' | grep -vqF 'usetheme{default}'; then warn "\\usetheme is not 'default' (only allowed if the user asked)"; fi
if [ -f "$template" ]; then
    extra="$(comm -13 <(grep -ohE '\\usepackage(\[[^]]*\])?\{[^}]*\}' "$template" | sort -u) \
                      <(printf '%s\n' "$body" | cut -d: -f2- | grep -ohE '\\usepackage(\[[^]]*\])?\{[^}]*\}' | sort -u))"
    if [ -n "$extra" ]; then
        while IFS= read -r p; do warn "package not in template: $p (ask the user first; xeCJK is expected for CJK)"; done <<<"$extra"
    fi
fi

if [ -n "$(hits '\\(cite|citep|citet)\{')" ] && [ -z "$(hits '\\bibliography\{')" ]; then
    err "\\cite used but no \\bibliography"
fi
if [ -n "$(hits '\\bibliography\{')" ]; then
    ls "$dir"/*.bib >/dev/null 2>&1 || err "\\bibliography used but no .bib file next to $tex"
fi

log="$dir/build/$job.log"
if [ -f "$log" ]; then
    n=$(grep -cE '^(Overfull|Underfull) \\[hv]box' "$log")
    [ "$n" -gt 0 ] && warn "$n Overfull/Underfull box(es) in build log — a frame likely overflows: $(grep -m3 -E '^Overfull \\[hv]box' "$log" | cut -c1-60 | tr '\n' ';')"
    m=$(grep -c 'Missing character' "$log")
    [ "$m" -gt 0 ] && warn "$m 'Missing character' (tofu) in build log — wrong font/engine for CJK"
else
    echo "NOTE   no build log at $log; run build.sh first for overflow/tofu checks"
fi

echo "[lint] $errs error(s), $warns warning(s)"
[ "$errs" -eq 0 ]
