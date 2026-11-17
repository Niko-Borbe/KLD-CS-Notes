#!/usr/bin/env bash
# Create the next numbered note in a course from templates/note.tex.
# Usage: scripts/new-note.sh <course-dir> "Topic title"
#   e.g. scripts/new-note.sh computer-architecture "Number Systems"
#   -> computer-architecture/01-number-systems.tex
set -euo pipefail

[ $# -ge 2 ] || { echo "usage: $0 <course-dir> \"Topic title\"" >&2; exit 1; }

root=$(cd "$(dirname "$0")/.." && pwd)
course="${1%/}"
shift
title="$*"
dir="$root/$course"
[ -d "$dir" ] || { echo "error: no course directory '$course' (create it with scripts/new-course.sh)" >&2; exit 1; }

slug=$(printf '%s' "$title" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9]+/-/g; s/^-+|-+$//g')
[ -n "$slug" ] || { echo "error: title has no usable characters" >&2; exit 1; }

# next number = highest existing NN-*.tex + 1
last=0
for f in "$dir"/[0-9][0-9]-*.tex; do
  [ -e "$f" ] || continue
  n=$(basename "$f" | cut -c1-2)
  n=$((10#$n))
  [ "$n" -gt "$last" ] && last=$n
done
file=$(printf '%s/%02d-%s.tex' "$dir" $((last + 1)) "$slug")
[ ! -e "$file" ] || { echo "error: $file already exists" >&2; exit 1; }

author=$(git config user.name 2>/dev/null || true)
content=$(cat "$root/templates/note.tex")
content=${content//__TITLE__/$title}
content=${content//__AUTHOR__/$author}
printf '%s\n' "$content" > "$file"

echo "created ${file#"$root"/}"
