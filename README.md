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
│   ├── course.tex           course code and name (page header)
│   ├── README.md            course references
│   └── 01-number-systems.tex
├── operating-systems/
│   ├── course.tex
│   └── 01-processes.tex
├── templates/note.tex       skeleton for new notes
├── scripts/
│   ├── setup-termux.sh      one-time setup: links config, checks tools
│   ├── new-course.sh        create a course directory
│   └── new-note.sh          create the next numbered note in a course
├── config/                  shared tool configs (latexmk, texlab, chktex, latexindent)
├── CONTEXT.md               project briefing (decisions, internals, status) for handing over
├── .editorconfig  .gitattributes  .gitignore
└── README.md
```

Conventions:

- One directory per course, in lowercase kebab-case with no spaces
  (`computer-architecture`, not `Computer Architecture`); spaces in paths cause
  trouble for TeX and shell tools.
- Notes are numbered `NN-topic.tex` and start with `\documentclass{kld}`.
- Each course directory has a `course.tex` with the course code and name; the
  class loads it for every note in that directory.
- Build output (`*.pdf`, `*.aux`, ...) is gitignored. Only sources are committed.

## Tooling

| Tool                  | Purpose                                                     |
| --------------------- | ----------------------------------------------------------- |
| LuaLaTeX (TeX Live)   | Engine; needed for OpenType fonts through `fontspec`        |
| latexmk (optional)    | Command-line build driver (reruns LuaLaTeX as needed)       |
| texlab                | LaTeX language server (diagnostics, completion, formatting) |
| chktex                | Linter for common LaTeX mistakes                            |
| latexindent           | Formatter                                                   |
| Neovim (LazyVim)      | Editor; LSP and build-on-save are in `config/texlab.lua`    |
| Git and `gh`          | Version control and GitHub                                  |
| Geist, Ortica, Geist Mono, Lete Sans Math | Body text, headings and emphasis, code, math (see `fonts/README.md`) |

## Quick start (Termux)

1. Install the tools: `pkg install git gh neovim texlab`, plus a TeX Live
   installation that includes `lualatex`, `latexmk`, `chktex`, `latexindent`
   and the `unicode-math` package (check with `kpsewhich unicode-math.sty`). Termux's `texlive-installer` package provides the installer.
2. Clone and run the setup script:

   ```sh
   git clone https://github.com/Niko-Borbe/KLD-CS-Notes.git
   cd KLD-CS-Notes
   scripts/setup-termux.sh
   ```

   It symlinks `kld.cls` into `~/texmf/tex/latex/kld/` (so any LaTeX run can
   find the class) and the files in `config/` to where each tool looks for them
   (`~/.config/latexmk/latexmkrc`, `~/.chktexrc`,
   `~/.config/nvim/lua/plugins/texlab.lua`, and an entry in
   `~/.indentconfig.yaml`). It then lists any missing tools. The script is a
   convenience, not a requirement: it only creates those links, and you can
   make them by hand with `ln -s`.
3. Put the font files in `fonts/` (see `fonts/README.md`).

## Daily workflow

```sh
scripts/new-course.sh "Computer Architecture" BSCS203          # once per course
scripts/new-note.sh computer-architecture "Number Systems"     # one per topic
nvim computer-architecture/01-number-systems.tex               # :w builds the PDF
git add -A && git commit -m "computer-architecture: number systems" && git push
```

Build by hand with `lualatex <file>.tex` (run it twice for the "page of N"
count) or `latexmk <file>.tex`, from the note's directory. If `latexmk` ever says
"Nothing to do ... gave an error in previous invocation", it is remembering an
earlier failed run: `latexmk -C <file>.tex` clears that state.

In Neovim, every `:w` of a note runs `lualatex` directly in the background (an
autocmd in `config/texlab.lua`; texlab itself does not build, and latexmk is not
involved). It reruns lualatex, up to three passes, until the `.aux` file stops
changing, which fills in "page of N". The result shows as a message
(`Built 01-number-systems.pdf (2 passes)`); on failure the errors go to the
quickfix list (`:copen`). It finds `kld.cls` by walking up from the note, so it
does not depend on the setup script's links. Files without `\documentclass`,
such as `course.tex`, are not built. Commands: `:KldBuild` builds now,
`:KldClean` removes the build files (keeps the PDF), `:KldBuildToggle` turns
auto-build on or off; keys `<leader>cb` builds and `<leader>cc` cleans.

## The `kld` class

`kld.cls` is the custom format for these notes. It is a starter: callouts and
code environments are still to be defined. It finds the `fonts/` directory from
its own location, so the same `\documentclass{kld}` works from every course
directory.

**Page.** A4 at 10 pt, set up for printing and filing in a folder with the
fastener at the top: 2 cm top margin, 0.5 cm margins at the sides and bottom.
The margins are set with `geometry` using `includeall`, so they apply to the
whole body (header, text, footer and margin notes). That leaves a 16 cm text
block and, 0.5 cm to its right, a 3.5 cm column for short margin notes
(`\marginpar{...}`; add `\reversemarginpar` to put them on the left). The
geometry frames are drawn (`showframe`) while the layout is being worked out;
use `\documentclass[noframe]{kld}` to hide them. Note that 0.5 cm is inside the
unprintable area of many printers.

**Header and footer** (`fancyhdr`):

| | Left | Right |
| --- | --- | --- |
| Header, line 1 | class section (Geist Mono italic), course name (Geist bold, one size larger) | author |
| Header, line 2 | `Section N: section title` (Ortica); the note's title on the first page | date |
| Footer, line 1 | copyright notice (Geist Mono) | `page of pages` |
| Footer, line 2 | *A work from the KLD CS Notes series* (`\emph`, Ortica) | |

A rule runs under the header. The header is set at 10 pt and has room for four
lines: a long section title wraps onto further lines instead of shrinking, and
the date stays level with the last one. The values come from:

- `course.tex` in the course directory: `\coursecode{BSCS203}` (the class
  section; `\classsection` is the same command) and
  `\course{Computer Architecture}` (optionally `\author{...}` or
  `\copyrightnotice{...}` for the whole course);
- the note itself: `\title`, `\author` and `\date` (which defaults to today);
- the copyright notice defaults to `Copyright © <year> <author>`; override it
  with `\copyrightnotice{...}`.

The "of N" page count is written on the first run and read on the next, so the
first pass shows `of ?` (the Neovim build and `latexmk` rerun by themselves).

**Fonts and math.** Geist is the body font, including `\textbf` and `\textit`.
Ortica sets the title, the headings and `\emph` (the "key idea"). Geist Mono sets
code (`\texttt`, `verbatim`, listings). Math is set in Lete Sans Math through
`unicode-math`, and the class loads `amsmath`, so `align`, `pmatrix` and friends
work out of the box. Math symbols in headings work too (the class loads
`hyperref` with `psdextra`).

## References

- Remzi H. Arpaci-Dusseau and Andrea C. Arpaci-Dusseau, *Operating Systems:
  Three Easy Pieces*
- M. Morris Mano, *Computer System Architecture*
- Sarah Harris and David Harris, *Digital Design and Computer Architecture:
  RISC-V Edition*
- Jim Ledin, *Modern Computer Architecture and Organization*
- Charles Petzold, *Code: The Hidden Language of Computer Hardware and Software*

## Roadmap

- Finish the `kld` format (callouts, code listings)
- Build PDFs on GitHub Actions and publish them as release assets
- Add a license (notes and fonts)
