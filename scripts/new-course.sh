#!/usr/bin/env bash
# Create a course directory (kebab-case, no spaces) with a README, a course.tex
# (course code and name shown in the page header) and a main.tex that the
# course's sections are \input into (add them with scripts/new-section.sh).
# Usage: scripts/new-course.sh "Course Name" [CLASS-SECTION]
#   e.g. scripts/new-course.sh "Computer Architecture" BSCS203
# Without a class section, a placeholder (SECTION000) is written; edit course.tex later.
set -euo pipefail

if [ $# -lt 1 ] || [ $# -gt 2 ]; then
  echo "usage: $0 \"Course Name\" [CLASS-SECTION]" >&2
  exit 1
fi

root=$(cd "$(dirname "$0")/.." && pwd)
name="$1"
code="${2:-SECTION000}"
slug=$(printf '%s' "$name" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9]+/-/g; s/^-+|-+$//g')
[ -n "$slug" ] || { echo "error: course name has no usable characters" >&2; exit 1; }

dir="$root/$slug"
[ ! -e "$dir" ] || { echo "error: $slug/ already exists" >&2; exit 1; }
mkdir -p "$dir"

cat > "$dir/course.tex" <<EOF
% Course settings, loaded automatically by the class for main.tex.
% main.tex can override any of them in its own preamble.
\\classsection{$code}   % your class section (group); page header, Geist Mono italic
\\course{$name}            % page header, top line (Geist bold)
% \\author{Your Name}      % page header, right; also the copyright holder
% \\copyrightnotice{Copyright \\copyright\\ 2026 Your Name}   % page footer, left
EOF

author=$(git config user.name 2>/dev/null || true)
main=$(cat "$root/templates/main.tex")
main=${main//__AUTHOR__/$author}
printf '%s\n' "$main" > "$dir/main.tex"

cat > "$dir/README.md" <<EOF
# $name

## Notes

\`main.tex\` is the document; each section is a file under \`sections/\`.
Add a section with:

    scripts/new-section.sh $slug "Section title"

The course code and name in the page header come from \`course.tex\`.

## References

- (list the books, lectures and papers these notes are based on)
EOF

echo "created $slug/ (README.md, course.tex, main.tex); next: scripts/new-section.sh $slug \"Section title\""
