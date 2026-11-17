# KLD CS Notes

My Computer Science study notes, written in LaTeX, built with LuaLaTeX and
versioned with Git and GitHub. Everything is written and built on an Android
phone (Termux + Neovim), so the setup is deliberately small and scriptable.
It is documented so other students can reuse it.

## Repository layout

```
KLD-CS-Notes/
├── kld.cls                  custom document class (the notes format)
├── fonts/                   Ortica, Geist, Geist Mono (see fonts/README.md)
├── computer-architecture/   one directory per course
│   ├── README.md            course references
│   └── 01-number-systems.tex
├── operating-systems/
│   └── 01-processes.tex
├── templates/note.tex       skeleton for new notes
├── scripts/
│   ├── setup-termux.sh      one-time setup: links config, checks tools
│   ├── new-course.sh        create a course directory
│   └── new-note.sh          create the next numbered note in a course
├── config/                  shared tool configs (latexmk, texlab, chktex, latexindent)
├── .editorconfig  .gitattributes  .gitignore
└── README.md
```

Conventions:

- One directory per course, in lowercase kebab-case with no spaces
  (`computer-architecture`, not `Computer Architecture`); spaces in paths cause
  trouble for TeX and shell tools.
- Notes are numbered `NN-topic.tex` and start with `\documentclass{kld}`.
- Build output (`*.pdf`, `*.aux`, ...) is gitignored. Only sources are committed.

## Tooling

| Tool                  | Purpose                                                     |
| --------------------- | ----------------------------------------------------------- |
| LuaLaTeX (TeX Live)   | Engine; needed for OpenType fonts through `fontspec`        |
| latexmk               | Build driver (runs LuaLaTeX as often as needed)             |
| texlab                | LaTeX language server; also builds the PDF on every save    |
| chktex                | Linter for common LaTeX mistakes                            |
| latexindent           | Formatter                                                   |
| Neovim (LazyVim)      | Editor; the LSP setup is in `config/texlab.lua`             |
| Git and `gh`          | Version control and GitHub                                  |
| Ortica, Geist, Geist Mono | Body, sans and monospace fonts                          |

## Quick start (Termux)

1. Install the tools: `pkg install git gh neovim texlab`, plus a TeX Live
   installation that includes `lualatex`, `latexmk`, `chktex` and
   `latexindent`. Termux's `texlive-installer` package provides the installer.
2. Clone and run the setup script:

   ```sh
   git clone https://github.com/Niko-Borbe/KLD-CS-Notes.git
   cd KLD-CS-Notes
   scripts/setup-termux.sh
   ```

   It symlinks the files in `config/` to where each tool looks for them
   (`~/.config/latexmk/latexmkrc`, `~/.chktexrc`,
   `~/.config/nvim/lua/plugins/texlab.lua`, and an entry in
   `~/.indentconfig.yaml`) and lists any missing tools.
3. Put the font files in `fonts/` (see `fonts/README.md`).

## Daily workflow

```sh
scripts/new-course.sh "Computer Architecture"                  # once per course
scripts/new-note.sh computer-architecture "Number Systems"     # one per topic
nvim computer-architecture/01-number-systems.tex               # :w builds the PDF
git add -A && git commit -m "computer-architecture: number systems" && git push
```

Build by hand with `latexmk <file>.tex` from anywhere in the repo.
`latexmk -C <file>.tex` removes the build files. In Neovim, `<leader>cb` builds
and `<leader>cc` cleans.

## The `kld` class

`kld.cls` is the custom format for these notes: A4, 2.5 cm margins, Ortica for
text, Geist for sans-serif and Geist Mono for code, with `hyperref` links.
It is a starter. Headings, headers and footers, and the callout and code
environments are still to be defined. It finds the `fonts/` directory from its
own location, so the same `\documentclass{kld}` works from every course
directory.

## References

- Remzi H. Arpaci-Dusseau and Andrea C. Arpaci-Dusseau, *Operating Systems:
  Three Easy Pieces*
- M. Morris Mano, *Computer System Architecture*
- Sarah Harris and David Harris, *Digital Design and Computer Architecture:
  RISC-V Edition*
- Jim Ledin, *Modern Computer Architecture and Organization*
- Charles Petzold, *Code: The Hidden Language of Computer Hardware and Software*

## Roadmap

- Define the `kld` format (headings, headers and footers, callouts, code listings)
- Build PDFs on GitHub Actions and publish them as release assets
- Add a license (notes and fonts)
