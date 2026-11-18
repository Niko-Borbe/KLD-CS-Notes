#!/usr/bin/env bash
# Create a course directory (kebab-case, no spaces) with a README and a
# course.tex that holds the course code and name shown in the page header.
# Usage: scripts/new-course.sh "Course Name" [COURSECODE]
#   e.g. scripts/new-course.sh "Computer Architecture" BSCS203
# Without a code, a placeholder (CODE000) is written; edit course.tex later.
set -euo pipefail

if [ $# -lt 1 ] || [ $# -gt 2 ]; then
  echo "usage: $0 \"Course Name\" [COURSECODE]" >&2
  exit 1
fi

root=$(cd "$(dirname "$0")/.." && pwd)
name="$1"
code="${2:-CODE000}"
slug=$(printf '%s' "$name" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9]+/-/g; s/^-+|-+$//g')
[ -n "$slug" ] || { echo "error: course name has no usable characters" >&2; exit 1; }

dir="$root/$slug"
[ ! -e "$dir" ] || { echo "error: $slug/ already exists" >&2; exit 1; }
mkdir -p "$dir"

cat > "$dir/course.tex" <<EOF
% Course settings, loaded automatically by kld.cls for every note in this
% directory. A note can override any of them in its own preamble.
\\coursecode{$code}        % page header, top line (Geist Mono italic)
\\course{$name}            % page header, top line (Geist bold)
% \\author{Your Name}      % page header, right; also the copyright holder
% \\copyrightnotice{Copyright \\copyright\\ 2026 Your Name}   % page footer, left
EOF

cat > "$dir/README.md" <<EOF
# $name

## Notes

Add a note with:

    scripts/new-note.sh $slug "Topic title"

The course code and name in the page header come from \`course.tex\`.

## References

- (list the books, lectures and papers these notes are based on)
EOF

echo "created $slug/ (README.md, course.tex)"
