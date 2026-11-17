#!/usr/bin/env bash
# Create a course directory (kebab-case, no spaces) with a README.
# Usage: scripts/new-course.sh "Computer Architecture"
set -euo pipefail

[ $# -ge 1 ] || { echo "usage: $0 \"Course Name\"" >&2; exit 1; }

root=$(cd "$(dirname "$0")/.." && pwd)
name="$*"
slug=$(printf '%s' "$name" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9]+/-/g; s/^-+|-+$//g')
[ -n "$slug" ] || { echo "error: course name has no usable characters" >&2; exit 1; }

dir="$root/$slug"
[ ! -e "$dir" ] || { echo "error: $slug/ already exists" >&2; exit 1; }
mkdir -p "$dir"

cat > "$dir/README.md" <<EOF
# $name

## Notes

Add a note with:

    scripts/new-note.sh $slug "Topic title"

## References

- (list the books, lectures and papers these notes are based on)
EOF

echo "created $slug/"
