#!/usr/bin/env bash
# Add a section to a course: creates sections/<letter>-<title>.tex from
# templates/section.tex and adds its \input line to the course's main.tex.
# The first section of a course is "A", then B, C, ... (the letters in the PDF
# follow the \input order in main.tex; the file letters just keep files sorted).
# Usage: scripts/new-section.sh <course-dir> "Section title"
#   e.g. scripts/new-section.sh computer-architecture "Number Systems"
#   -> computer-architecture/sections/a-number-systems.tex
set -euo pipefail

[ $# -ge 2 ] || { echo "usage: $0 <course-dir> \"Section title\"" >&2; exit 1; }

root=$(cd "$(dirname "$0")/.." && pwd)
course="${1%/}"
shift
title="$*"
dir="$root/$course"
[ -d "$dir" ] || { echo "error: no course directory '$course' (create it with scripts/new-course.sh)" >&2; exit 1; }
[ -f "$dir/main.tex" ] || { echo "error: $course/main.tex is missing" >&2; exit 1; }
grep -q '^%% sections end' "$dir/main.tex" ||
  { echo "error: $course/main.tex has no '%% sections end' line (see templates/main.tex)" >&2; exit 1; }

slug=$(printf '%s' "$title" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9]+/-/g; s/^-+|-+$//g')
[ -n "$slug" ] || { echo "error: title has no usable characters" >&2; exit 1; }

# next letter = the one after the last existing sections/<letter>-*.tex
letters=abcdefghijklmnopqrstuvwxyz
last=""
for f in "$dir"/sections/[a-z]-*.tex; do
  [ -e "$f" ] || continue
  last=$(basename "$f" | cut -c1)
done
if [ -z "$last" ]; then
  letter=a
else
  idx=$(expr index "$letters" "$last")
  [ "$idx" -lt 26 ] || { echo "error: already 26 sections (a-z)" >&2; exit 1; }
  letter=${letters:$idx:1}
fi

mkdir -p "$dir/sections"
base="$letter-$slug"
file="$dir/sections/$base.tex"
[ ! -e "$file" ] || { echo "error: sections/$base.tex already exists" >&2; exit 1; }

content=$(cat "$root/templates/section.tex")
content=${content//__TITLE__/$title}
printf '%s\n' "$content" > "$file"

# add \input{sections/<base>} above the marker line in main.tex
tmp=$(mktemp)
LINE="\\input{sections/$base}" awk '/^%% sections end/ { print ENVIRON["LINE"] } { print }' "$dir/main.tex" > "$tmp"
cat "$tmp" > "$dir/main.tex"
rm -f "$tmp"

echo "created $course/sections/$base.tex and added it to $course/main.tex"
