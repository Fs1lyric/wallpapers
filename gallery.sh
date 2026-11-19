#!/usr/bin/env bash
# Rebuild .thumbs/ and the README gallery from the images in this folder.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p .thumbs
shopt -s nullglob nocaseglob
imgs=(*.jpg *.jpeg *.png *.webp)
shopt -u nocaseglob
# drop thumbs whose image is gone
for t in .thumbs/*.jpg; do
  b="${t#.thumbs/}"; b="${b%.jpg}"
  compgen -G "$b.*" >/dev/null || rm -f "$t"
done
rows=() cell=()
for f in "${imgs[@]}"; do
  base="${f%.*}" thumb=".thumbs/${f%.*}.jpg"
  [[ -s $thumb && $thumb -nt $f ]] || magick "$f[0]" -auto-orient -thumbnail '640x640>' -strip -quality 82 "$thumb"
  size="$(magick identify -format '%wx%h' "$f[0]")"
  title="${base//[_-]/ }"
  cell+=("[<img src=\"$thumb\" width=\"400\">]($f)<br>**$title**<br><sub>$size</sub>")
  if (( ${#cell[@]} == 2 )); then rows+=("| ${cell[0]} | ${cell[1]} |"); cell=(); fi
done
(( ${#cell[@]} == 1 )) && rows+=("| ${cell[0]} | |")
{
  sed -n '1,/^## Gallery/p' README.md
  printf '\n| | |\n|---|---|\n'
  printf '%s\n' "${rows[@]}"
  printf '\n'
  sed -n '/^## Credits/,$p' README.md
} > README.md.new
mv README.md.new README.md
echo "${#imgs[@]} wallpapers"
