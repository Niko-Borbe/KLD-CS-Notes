# KLD CS Notes

My Computer Science study notes, written in LaTeX, built with LuaLaTeX and
versioned with Git and GitHub. Everything is written and built on an Android
phone (Termux + Neovim), so the setup is deliberately small and scriptable.
It is documented so other students can reuse it.

> **Unofficial.** This is a personal student project. It is not made, approved
> or endorsed by any school or institution, including the one whose
> abbreviation appears in the project name, and the document class is not an
> official or required template of any school. "KLD CS Notes" is only the name
> of this note series. If you reuse the class, rename it and the footer line
> (`\seriesname{...}`) to your own.

## Repository layout

```
KLD-CS-Notes/
├── kld-cs-notes.cls         the document class (this project's notes format)
├── fonts/                   Geist, Geist Mono, Ortica, Lete Sans Math (see fonts/README.md)
├── computer-architecture/   one directory per course
│   ├── course.tex           course code and name (page header)
│   ├── main.tex             the document: \input's the sections below
│   ├── README.md            course references
│   └── sections/
│       ├── a-number-systems.tex
│       └── b-instruction-set-architecture.tex
├── operating-systems/
│   ├── course.tex  main.tex
│   └── sections/a-processes.tex
├── templates/               main.tex and section.tex skeletons
├── scripts/
│   ├── setup-termux.sh      one-time setup: links config, checks tools
│   ├── new-course.sh        create a course directory (course.tex, main.tex)
│   └── new-section.sh       add the next lettered section to a course
├── config/                  shared tool configs (latexmk, texlab, chktex, latexindent)
├── CHANGELOG.md             what changed, patch by patch, in plain language
├── CONTEXT.md               project briefing (decisions, internals, status) for handing over
├── patches/                 incoming change patches, named NN-what-it-does.patch (applied in order)
├── LICENSE                  MIT license for the repository's own files
├── .editorconfig  .gitattributes  .gitignore
└── README.md
```

Conventions:

- One directory per course, in lowercase kebab-case with no spaces
  (`computer-architecture`, not `Computer Architecture`); spaces in paths cause
  trouble for TeX and shell tools.
- A course is one document: `main.tex` starts with
  `\documentclass{kld-cs-notes}` and `\input`s one file per section from
  `sections/`. Because it is a single document, the section letters and topic
  numbers run on across the files (see "Structure of the notes" below).
- Each course directory has a `course.tex` with the course code and name; the
  class loads it automatically.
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

   It symlinks `kld-cs-notes.cls` into `~/texmf/tex/latex/kld-cs-notes/` (so
   any LaTeX run can find the class; an older `kld.cls` link is removed) and the
   files in `config/` to where each tool looks for them
   (`~/.config/latexmk/latexmkrc`, `~/.chktexrc`,
   `~/.config/nvim/lua/plugins/texlab.lua`, and an entry in
   `~/.indentconfig.yaml`). It then lists any missing tools. The script is a
   convenience, not a requirement: it only creates those links, and you can
   make them by hand with `ln -s`.
3. Put the font files in `fonts/` (see `fonts/README.md`).

## Daily workflow

```sh
scripts/new-course.sh "Computer Architecture" BSCS203          # course + your class section
scripts/new-section.sh computer-architecture "Number Systems"  # one per section
nvim computer-architecture/sections/a-number-systems.tex       # :w builds the PDF
git add -A && git commit -m "computer-architecture: number systems" && git push
```

`new-section.sh` creates `sections/a-number-systems.tex` (the next letter for
each new section) and adds `\input{sections/a-number-systems}` to the course's
`main.tex`. The order of the `\input` lines is the order in the PDF, so reorder
or insert lines there freely; the letters in the PDF follow that order, not the
file names.

Build by hand from the course directory with `lualatex main.tex` (run it twice
for the "page of N" count) or `latexmk main.tex`. If `latexmk` ever says
"Nothing to do ... gave an error in previous invocation", it is remembering an
earlier failed run: `latexmk -C main.tex` clears that state.

In Neovim, every `:w` of a `.tex` file runs `lualatex` directly in the
background (an autocmd in `config/texlab.lua`; texlab itself does not build,
and latexmk is not involved). Saving a section file (or `course.tex`) builds the
course's `main.tex`; the main file is found as the `main.tex` in the same or the
parent directory, or the file named in a `% !TeX root = ../main.tex` comment at
the top of the file (the section template has one, and texlab understands it
too). It reruns lualatex, up to three passes, until the `.aux` file stops
changing, which fills in "page of N". The result shows as a message
(`Built main.pdf (2 passes)`); on failure the errors go to the quickfix list
(`:copen`), pointing at the section file and line. It finds the class file by
walking up from the course directory, so it does not depend on the setup
script's links. Commands: `:NotesBuild` builds now, `:NotesClean` removes the
build files (keeps the PDF), `:NotesBuildToggle` turns auto-build on or off;
keys `<leader>cb` builds and `<leader>cc` cleans.

## Structure of the notes

There is no title block. A document starts directly with its first section, and
the headings are:

| Command | What it is | Numbering | Look |
| --- | --- | --- | --- |
| `\section` | a main part of the course | letters: `A)`, `B)`, `C)` ... in the heading | very large, Ortica bold |
| `\subsection` | a specific topic | A.1, A.2, B.1 ... | Ortica bold |
| `\subsubsection` | a part of a topic | A.1.1 ... | Ortica bold |

The current section appears in the page header as `Section A: Title`. Since the
numbering is automatic, keep all the sections of a course in one document
(`main.tex` with `\input`) so the letters stay in step. Do not build each
section file on its own: a section file has no `\documentclass`.

## The `kld-cs-notes` class

`kld-cs-notes.cls` is the format of these notes. It is a starter: callouts and
code environments are still to be defined. It finds the `fonts/` directory from
its own location, so the same `\documentclass{kld-cs-notes}` works from every
course directory.

**Page.** A4 at 10 pt, set up for printing and filing in a folder with the
fastener at the top: 2 cm top margin, 0.5 cm margins at the sides and bottom.
The margins are set with `geometry` using `includeall`, so they apply to the
whole body (header, text, footer and margin notes). That leaves a 16 cm text
block and, 0.5 cm to its right, a 3.5 cm column for short margin notes
(`\marginpar{...}`; add `\reversemarginpar` to put them on the left). The
geometry frames are drawn (`showframe`) while the layout is being worked out;
use `\documentclass[noframe]{kld-cs-notes}` to hide them. Note that 0.5 cm is
inside the unprintable area of many printers.

**Colour rule.** The notes are printed, so the whole class stays in grayscale
to keep printing cost low. Unless the author says otherwise, colour is only for
code blocks and illustrations; text, headings, rules, notes and references stay
black and grey.

**Margin notes.** Two macros put things in the margin column:

- `\marginnote{text}`: a textual note on a grey background, like the shaded
  asides in the books. Example: `\marginnote{Canonical form is just a fancy word
  for standard form.}`
- `\marginref{Figure 2.9}{Truth table with multiple TRUE minterms}`: a pointer
  to a figure, table or equation, with no background: the label and the caption
  are both bold. The caption is optional: `\marginref{Table 3.1}`.

The grey is `csn-note-bg`; change it with `\definecolor` in `main.tex` or
`course.tex`. Both macros wrap `\marginpar`, so they go in the
paragraph they belong to (not inside a heading).

**Header and footer** (`fancyhdr`):

| | Left | Right |
| --- | --- | --- |
| Header, line 1 | class section, e.g. BSCS203 (Geist Mono italic), course name (Geist bold, one size larger) | author |
| Header, line 2 | `Section A: section title` (Ortica) | date |
| Footer, line 1 | copyright notice (Geist Mono) | `page of pages` |
| Footer, line 2 | *A work from the KLD CS Notes series* (`\emph`, Ortica) | |

A thin rule runs under the header and another above the footer. The header is
two lines at 10 pt. A section title
too long for one line wraps upwards into the top margin, so it never pushes the
text down. The values come from:

- `course.tex` in the course directory: `\classsection{BSCS203}` (your class
  section, i.e. the group that wrote the notes; `\coursecode` is the old name
  of the same command) and
  `\course{Computer Architecture}` (optionally `\author{...}`,
  `\copyrightnotice{...}` or `\seriesname{...}` for the whole course);
- `main.tex`: `\author` and `\date` (which defaults to today);
- the copyright notice defaults to `Copyright © <year> <author>`; override it
  with `\copyrightnotice{...}`; the footer's second line is "A work from the
  `<series>` series", and `\seriesname{...}` changes the series name.

The "of N" page count is written on the first run and read on the next, so the
first pass shows `of ?` (the Neovim build and `latexmk` rerun by themselves).

**Fonts and math.** Geist is the body font, including `\textbf` and `\textit`.
Ortica sets the headings and `\emph` (the "key idea"). Geist Mono sets code
(`\texttt`, `verbatim`, listings). Math is set in Lete Sans Math through
`unicode-math`, and the class loads `amsmath`, so `align`, `pmatrix` and friends
work out of the box. Math symbols in headings work too (the class loads
`hyperref` with `psdextra`).

## Changelog

`CHANGELOG.md` lists every change, patch by patch, newest first, in plain
language, with a tag for how big the change is (MAJOR, Minor, QuickFix) and a
note when you have to do something after applying it. The project grows in
small patches (kept in `patches/`), so the changelog is the place to read what
happened and why; commit messages can stay short and point to it.

## License

The notes, class, scripts and configs are released under the MIT License (see
`LICENSE`). The fonts in `fonts/` keep their own SIL Open Font License; the
license texts travel with them. The books listed below are not included, and
all rights to them stay with their authors.

## References

- Remzi H. Arpaci-Dusseau and Andrea C. Arpaci-Dusseau, *Operating Systems:
  Three Easy Pieces*
- M. Morris Mano, *Computer System Architecture*
- Sarah Harris and David Harris, *Digital Design and Computer Architecture:
  RISC-V Edition*
- Jim Ledin, *Modern Computer Architecture and Organization*
- Charles Petzold, *Code: The Hidden Language of Computer Hardware and Software*

## Roadmap

- Finish the class: code blocks (colour allowed) and illustrations/pictures
  (colour allowed)
- Build PDFs on GitHub Actions and publish them as release assets
