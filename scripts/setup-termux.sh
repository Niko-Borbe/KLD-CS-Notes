#!/usr/bin/env bash
# One-time setup: link the shared configs in config/ into $HOME and check the
# toolchain. Safe to re-run. Existing non-symlink files are backed up as *.bak.
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)

link() { # link <source> <target>
  local src=$1 dst=$2
  mkdir -p "$(dirname "$dst")"
  if [ -L "$dst" ]; then
    rm "$dst"
  elif [ -e "$dst" ]; then
    mv "$dst" "$dst.bak"
    echo "backed up $dst -> $dst.bak"
  fi
  ln -s "$src" "$dst"
  echo "linked   $dst"
}

# Install kld-cs-notes.cls where TeX itself looks (TEXMFHOME), so a plain
# `lualatex` finds it too, not only latexmk. The class follows the symlink to
# find fonts/.
texmfhome=$( (kpsewhich -var-value TEXMFHOME 2>/dev/null || true) | head -n1 )
case "$texmfhome" in
  ""|*"{"*|*","*|*":"*) texmfhome="$HOME/texmf" ;;
esac
texmfhome=${texmfhome/#\~/$HOME}
link "$root/kld-cs-notes.cls" "$texmfhome/tex/latex/kld-cs-notes/kld-cs-notes.cls"
# remove the link of the class's old name (kld.cls), if an earlier setup made it
old="$texmfhome/tex/latex/kld/kld.cls"
if [ -L "$old" ]; then
  rm "$old"
  rmdir "$(dirname "$old")" 2>/dev/null || true
  echo "removed  $old (old class name)"
fi

link "$root/config/latexmkrc" "${XDG_CONFIG_HOME:-$HOME/.config}/latexmk/latexmkrc"
link "$root/config/chktexrc"  "$HOME/.chktexrc"
link "$root/config/texlab.lua" "${XDG_CONFIG_HOME:-$HOME/.config}/nvim/lua/plugins/texlab.lua"

# latexindent has no per-repo lookup from subdirectories, so register our
# settings in ~/.indentconfig.yaml.
indent="$HOME/.indentconfig.yaml"
if [ ! -e "$indent" ]; then
  printf 'paths:\n  - %s/config/latexindent.yaml\n' "$root" > "$indent"
  echo "created  $indent"
elif grep -qF "$root/config/latexindent.yaml" "$indent"; then
  echo "ok       $indent already lists this repo"
else
  echo "note: $indent exists; add this line under 'paths:' yourself:"
  echo "  - $root/config/latexindent.yaml"
fi

echo
echo "Toolchain check:"
for tool in lualatex latexmk texlab chktex latexindent git gh nvim; do
  if command -v "$tool" >/dev/null 2>&1; then
    printf '  ok       %s\n' "$tool"
  else
    printf '  MISSING  %s\n' "$tool"
  fi
done
