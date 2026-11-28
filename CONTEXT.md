# Project context

A self-contained briefing on this project, written so it can be handed to
another AI assistant, conversation or account (or a new contributor) and work
can continue without the earlier chat. For the public-facing description see
`README.md`; this file adds the decisions, constraints, internals and open
items behind it.

*Last updated: 2026-11-28 (footer rule and gap, \marginnote and \marginref; changelog added; synced with the GitHub repo; class renamed, two-line header, no title, lettered
sections `A)`, class-section label, main file + imported sections). Keep this file current: update it
whenever a decision, a file or the status changes (see "Maintaining this
file").*

## 1. What this is

- **Goal:** a note system for Computer Science studies, written in LaTeX and
  supercharged with Git and GitHub. One repo holds all notes, with one
  directory per course.
- **Owner:** Niko Borbe (a CS student). Repo: `Niko-Borbe/KLD-CS-Notes`
  (https://github.com/Niko-Borbe/KLD-CS-Notes).
- **Requirements the owner stated:**
  - a custom document class (`kld-cs-notes.cls`) for their own format and templating;
  - an efficient workflow, tidy directories and good documentation;
  - clarity about the references, tools and processes used, so other
    students can understand and reuse the project.
- **Course-book sources** (kept as project documents, not in the repo):
  *Operating Systems: Three Easy Pieces* (Arpaci-Dusseau), *Computer System
  Architecture* (Mano), *Digital Design and Computer Architecture: RISC-V
  Edition* (Harris), *Modern Computer Architecture and Organization* (Ledin),
  *Code* 2nd ed. (Petzold).

### Naming and attribution (owner's rule)

This is a **personal student project, not official and not approved by any
school** (including the one whose abbreviation is in the project name). Using
"KLD" on its own could suggest an official or university-wide template, which
could cause the owner problems. So:

- do not name things plain `kld` (class, commands, docs); the class is
  `kld-cs-notes` (file `kld-cs-notes.cls`, `\documentclass{kld-cs-notes}`);
- internal macros use the prefix `\csn@` (CS Notes), Neovim commands are
  `Notes*`, and the Lua variable is `vim.g.notes_autobuild`;
- "KLD CS Notes" appears only as the name of this project/series (repo name,
  README title, and the footer line, which is changeable with `\seriesname`);
- the README opens with an "Unofficial" notice; keep it, and do not describe
  the class as a KLD or school format.

## 2. Environment and constraints (important)

- The owner works **only on an Android phone**: Termux, Neovim (LazyVim
  distribution), Termux's native TeX Live, `git` and `gh`. There is no desktop,
  no GUI PDF viewer on the phone, and no Mason (it cannot run on Android).
- Engine: **LuaLaTeX** (needed for OpenType fonts via `fontspec`).
  LSP: Termux's native **texlab** (installed with `pkg install texlab`, not
  Mason) with **chktex**. texlab does **not** build: an autocmd in
  `config/texlab.lua` runs `lualatex` on every `:w` (the texlab build was
  unreliable on the phone; `latexmk` was dropped from the Neovim build because
  it remembers a failed run in `.fdb_latexmk` and then reports "Nothing to do
  ... gave an error in previous invocation", even for manual builds).
  Formatter: latexindent.
- The owner's Termux has **TeX Live 2026** (seen in build logs). Testing in the
  cloud sandbox was on TeX Live 2023 (and Neovim 0.9.5 for the Lua), so
  anything version-dependent should be checked on the phone.
- Known on the phone's TeX Live 2026: LuaTeX printed `(cff): invalid real value
  to pack. Continuing, but the font looks wrong` for the Ortica `.otf` files;
  the PDF was still produced. Not reproduced in the sandbox; if the Ortica
  glyphs look wrong in the PDF, the fonts may need re-saving (e.g. with
  fontTools) or converting to TTF. (`OrticaAngular-Bold.otf` is no longer
  loaded, so it no longer triggers it.)
- The **GitHub repo is the source of truth**: before changing anything, clone or
  pull it (`git clone` works from the sandbox) and base work on its latest
  commit. Applied patches are stored in `patches/` (the owner commits each one
  with a message such as "MAJOR! ..." or "Minor! ..."). Every patch has an entry
  in `CHANGELOG.md`, so the commit message can be short and point there).
- Assistants working in a cloud sandbox cannot reach the owner's phone or push
  to the repo (GitHub API calls were blocked; `git clone` works). Changes have
  been delivered as **text patches** (`git apply`, verified with
  `git apply --check`) and tarballs for binary files (fonts). Keep that in mind
  when proposing changes: small, verifiable patches that apply from the repo
  root.
- Shell conventions: spaces in paths are avoided; course directories are
  lowercase kebab-case.

## 3. Repository layout

```
KLD-CS-Notes/
├── kld-cs-notes.cls         the document class (this project's notes format)
├── fonts/                   Geist, Geist Mono, Ortica, Lete Sans Math + OFL licenses + README.md
├── computer-architecture/   one directory per course = one document
│   ├── course.tex           \classsection and \course (page header); auto-loaded by the class
│   ├── main.tex             \documentclass, \author, \input of the sections
│   ├── README.md            course references
│   └── sections/            one file per \section: a-number-systems.tex, b-...
├── operating-systems/       (course.tex, main.tex, README.md, sections/a-processes.tex)
├── templates/               main.tex and section.tex skeletons (placeholders __AUTHOR__, __TITLE__)
├── scripts/
│   ├── setup-termux.sh      one-time setup: symlinks configs, checks the toolchain
│   ├── new-course.sh        scripts/new-course.sh "Course Name" [COURSECODE]
│   └── new-section.sh       scripts/new-section.sh <course-dir> "Section title"
├── config/                  latexmkrc, texlab.lua, chktexrc, latexindent.yaml
├── CHANGELOG.md             human-readable history, one entry per patch
├── CONTEXT.md               this file
├── patches/                 the patches delivered so far, NN-what-it-does.patch, in the order applied
├── LICENSE                  MIT, "Copyright (c) 2026 Niko Roel A. Borbe"
├── README.md  .editorconfig  .gitattributes  .gitignore
```

Conventions: a course is one document (`main.tex`, `\documentclass{kld-cs-notes}`)
that `\input`s `sections/<letter>-<slug>.tex`; each section file starts with
`% !TeX root = ../main.tex` and `\section{...}`. Build output (`*.pdf`,
`*.aux`, ...) is gitignored, only sources are committed. `.editorconfig`:
UTF-8, LF, 2-space indent for `tex/cls/lua/yaml`.

`new-section.sh` picks the letter after the highest existing file letter, writes
the file from `templates/section.tex`, and inserts `\input{sections/<name>}`
above the marker line `%% sections end` in `main.tex`. The PDF's section letters
follow the `\input` order, not the file letters.

## 4. Workflow

```sh
scripts/setup-termux.sh                                    # once
scripts/new-course.sh "Computer Architecture" BSCS203      # once per course
scripts/new-section.sh computer-architecture "Number Systems"
nvim computer-architecture/sections/a-number-systems.tex   # :w builds main.pdf (lualatex)
git add -A && git commit -m "computer-architecture: number systems" && git push
```

By hand, from the course directory: `lualatex main.tex` (twice) or
`latexmk main.tex`. In Neovim: `<leader>cb` builds, `<leader>cc` cleans.

How the pieces find each other (this is where bugs were):

- `setup-termux.sh` symlinks `kld-cs-notes.cls` into
  `~/texmf/tex/latex/kld-cs-notes/` (TEXMFHOME) so plain `lualatex` finds the
  class (and removes the link of the old name `kld.cls`), and symlinks the
  `config/` files to `~/.config/latexmk/latexmkrc`, `~/.chktexrc`,
  `~/.config/nvim/lua/plugins/texlab.lua`, and registers
  `config/latexindent.yaml` in `~/.indentconfig.yaml`.
- `config/latexmkrc` sets `$pdf_mode = 4` (lualatex) and walks up from the
  current directory / the file given until it finds `kld-cs-notes.cls`, adding
  that directory to `TEXINPUTS`.
- Building on `:w`: `config/texlab.lua` defines a `BufWritePost *.tex` autocmd.
  It finds the main file of the document the saved file belongs to: the file
  itself if it has `\documentclass`; else the file named by a
  `% !TeX root = ...` comment in its first 20 lines; else `main.tex` in the same
  or the parent directory (so saving a section file or `course.tex` builds
  `main.tex`). It runs `lualatex -interaction=nonstopmode -synctex=1
  -file-line-error main.tex` in the main file's directory as a background job (a
  newer save restarts it), reruns (max 3 passes) while the `.aux` changes or the
  log asks for a rerun (this fills in "page of N"), sets `TEXINPUTS` to the
  directory holding the class file (found by walking up), so it needs neither
  the `~/texmf` symlink nor `latexmkrc`, reports success or failure as a
  message, and puts errors from the `.log` into the quickfix list (they point at
  the section file and line). Commands: `:NotesBuild`, `:NotesClean` (removes
  build files, keeps the PDF), `:NotesBuildToggle` (`vim.g.notes_autobuild`);
  keys `<leader>cb`, `<leader>cc`. `latexmk` and `config/latexmkrc` remain for
  command-line use.
- The class locates `fonts/` from its own location: it uses `kpse.find_file`
  and follows the symlink (`lfs.symlinkattributes`) back into the repo, in a
  `\directlua` block. Avoid `~` and `#` inside `\directlua`.

## 5. Design decisions (owner's choices)

### Fonts (all SIL OFL 1.1, files in `fonts/`)

| Role | Font |
| --- | --- |
| Body text, `\textbf`, `\textit`, `\textsf` | Geist (Regular/Italic/Bold/BoldItalic, static TTFs) |
| `\emph` = the "key idea" (the only inline Ortica) | Ortica Linear Regular, upright |
| Headings (`\section`...) | Ortica Linear Bold |
| Code (`\texttt`, `verbatim`, listings, `\mathtt`) | Geist Mono (static TTFs) |
| Math | Lete Sans Math (recommended to pair with Geist and Ortica; chosen by owner) |

Rules the owner set: Geist handles bold and italic (important words, italics),
because Ortica has no italic and looked wrong in the specimen; Ortica is used
only for `\emph` and headings. Variable Geist fonts are not used (LuaLaTeX
handles static files reliably). If any font file is missing, the class warns and
falls back to Latin Modern. Ortica Angular Bold (the former title font) is kept
in `fonts/` but not loaded.

### Structure of the notes

- **No title block.** A document starts directly with its first `\section`;
  `\maketitle` only warns. (`\title` is not used.)
- `\section` = a main part of the course: **lettered** (A, B, C...), very large
  (`\Huge`, Ortica Bold, ragged right); the heading prints `A)  Title` (the
  parenthesis only in the heading, via `\@seccntformat`; subsections stay `A.1`);
  the header shows `Section A: Title`.
- `\subsection` = a specific topic: **Arabic** under the letter (A.1, A.2, B.1),
  `\Large`; `\subsubsection` A.1.1 (`\large`).
- Because letters/numbers are automatic, separate files per section would
  misnumber if built alone. So all sections of a course are one document:
  `main.tex` `\input`s the section files (the owner prefers this to one big
  file). Unified single files also work.

### Page layout (printed notes are filed in a folder with a fastener at the top)

- A4, 10 pt body. `geometry` with `includeall` and `showframe` (frames are on
  while the layout is tuned; class option `noframe` hides them).
- Margins: 2 cm top (fastener), 0.5 cm left, right and bottom. Margin-note
  column (`\marginpar`) 3.5 cm wide, 0.5 cm from the text. Text block is
  16 cm wide. Notes go on the right (`\reversemarginpar` for the left).
  0.5 cm is inside many printers' unprintable zone.
- `fancyhdr` header, **two lines**, 10 pt. Left: class section code (Geist Mono
  italic; `\classsection`, old alias `\coursecode`) + course name (Geist bold,
  `\large`: one size above the code); second line `Section A: full title`
  (Ortica). Right: author, then date. A rule under the header, and a rule above the footer. `headheight` is
  32pt (two lines). The header boxes are `\smash[t]`ed, so a section title too
  long for one line wraps **upwards into the top margin** (no shrinking, no
  pushing the text down, no fancyhdr `\headheight` warning).
- Footer (8 pt), left: copyright notice (Geist Mono), and under it *A work from
  the KLD CS Notes series* in `\emph` (Ortica; the series name is `\seriesname`);
  right: `page of pages` on the copyright line. The boxes are bottom-aligned so
  the second line stays inside the 0.5 cm bottom margin. `footskip` is 34pt: the
  footer needs about 19pt, the rest is the gap between the text and the footer
  rule (the text block gets shorter by the same amount).
- "BSCS203" is the owner's **class section** (their student group), shown to
  mark which group made the notes (a proud "our section is the best" label); it
  is not a course code (`\classsection`, old alias `\coursecode`). The other
  interpretations: "Course" is the course name (`\course`), "current date" is
  `\date` (defaults to `\today`), the header's section line follows `\section`
  only, the copyright defaults to "Copyright © <year> <author>"
  (`\copyrightnotice{...}` overrides).

## 6. How `kld-cs-notes.cls` works (for maintainers)

- Loads `article` (10pt, a4paper), requires LuaLaTeX (`iftex`), `geometry`,
  `amsmath` (before `unicode-math`), `fontspec`, `unicode-math`, `fancyhdr`,
  and `hyperref` (`hidelinks,psdextra`).
- Fonts are loaded with `fontspec` using full file names and `Path=`; Ortica
  and Geist Mono use `Scale=MatchLowercase`; math is Lete Sans Math at a fixed
  `Scale=1.07` (its capitals then match Geist's; `MatchLowercase` made math
  capitals and digits about 10% too tall), with `\setmathtt` to Geist Mono.
- **Grayscale rule (owner's choice):** the class is printed, so everything stays
  in grayscale to keep printing cost low. Unless the author explicitly says
  otherwise, colour appears **only in code blocks and illustrations**. Do not
  add coloured text, headings, links (`hidelinks` is on), rules or boxes.
- Margin macros (the 3.5 cm column): `\marginnote{text}` wraps `\marginpar` in a
  `\colorbox` (grey, colour `csn-note-bg`, `\fboxsep` 4pt, `\parbox` of
  `\marginparwidth` minus the padding, footnotesize); `\marginref{label}{caption}`
  is a plain bold footnotesize `\marginpar` with a bold label and
  an optional caption (`\NewDocumentCommand`, argument type `g`). `xcolor` is
  loaded for this.
- Headings (`\section`..`\subparagraph`) and `\emph` are redefined for the
  font roles above; `\thesection` is `\Alph{section}`.
- Metadata: `\classsection`, `\course`, `\copyrightnotice`, `\seriesname`, plus
  private copies of `\author` and `\date` (`\csn@author`, `\csn@date`) for the
  header and footer.
- `course.tex` next to `main.tex` is loaded with `\InputIfFileExists`; `main.tex`
  can override it in its preamble.
- Total pages: written to the `.aux` file at the end of the run, read on the
  next run, so the first pass shows "of ?" (the Neovim build reruns
  automatically).
- Header and footer cells are `\parbox[b]` boxes (0.66 / 0.32 of `\headwidth` in
  the header, 0.7 / 0.28 in the footer), so text wraps inside them.

Gotchas already hit and fixed (do not reintroduce):

- `psdextra` is needed on `hyperref` or math in a heading is a fatal error with
  `unicode-math` (TL2023). A harmless "math shift" warning remains.
- fancyhdr overrides `\subsectionmark`; the class neutralises it so the header
  follows sections only. `plain` is redefined with the same header/footer.
- A box directly after `\\` inside a fancyhdr field opens an extra line (needs
  `\leavevmode`); the header uses `\parbox`es and avoids this. An empty first
  line before `\\` errors, hence the `\strut`s.
- Nested `\textit` inside `\emph` warned about a missing Ortica italic; Ortica's
  italic faces are mapped to its upright ones.
- `\footskip` (19pt) must cover the two-line footer; fancyhdr warns if too small.
- Huge headings must be `\raggedright`, or a long title overruns the text block.

## 7. Status

Done:

- Repo scaffold, per-course directories (main file + `sections/`), scripts
  (`setup-termux.sh`, `new-course.sh`, `new-section.sh`), configs, fonts and
  licenses, README, MIT license, `patches/` history, `CHANGELOG.md` (one entry
  per patch so far, plus a template).
- texlab (language server + chktex) and a direct lualatex build-on-save autocmd
  (with reruns, main-file detection) for Termux/LazyVim.
- Fonts and math font integrated; page layout, two-line header, footer, lettered
  sections and A.1 topics implemented and tested (multi-page, margin notes, long
  titles, plain `lualatex`, section-file saves in Neovim, setup migration).

Open / next:

- **Class section:** both `course.tex` files use `\classsection{BSCS203}` (the
  owner's group); correct it if another course is taught to a different section.
- **Author:** `main.tex` files use `\author{}`, so author and copyright holder
  are blank until set (in `main.tex` or `course.tex`).
- **Code blocks** for the format (the class has a TODO): colour (syntax
  highlighting) is allowed here.
- **Illustrations and pictures** (figures with captions, with `\marginref`
  pointers): colour is allowed here. The owner will likely continue this in a
  different Claude account, so everything needed is in this file.
- Margin callouts are done: `\marginnote` and `\marginref` (see section 6).
- Optional GitHub Actions workflow to build PDFs and publish them as release
  assets.
- Decide when to turn `showframe` off by default.
- The Ortica `(cff)` font warning on TeX Live 2026 (see section 2) is unverified.

## 8. Working with the owner (preferences)

- Be clear about references, tooling and processes (the repo doubles as a guide
  for other students); explain what and why in the README.
- Everything must work on Termux (no GUI, no Mason, native packages).
- Deliver small, verified changes (patches that `git apply` cleanly) and state
  the interpretation choices made.
- Keep the project unofficial in wording: no bare "KLD" for the class or
  commands (see "Naming and attribution").
- Writing a commit message for every small change is tiring for the owner, so
  the changelog carries the detail. Every patch must include its own
  `CHANGELOG.md` entry (newest first, next patch number, template at the bottom
  of that file, plain language) and be delivered with a one-line suggested commit
  message such as `Patch 12: tighten header spacing`.
- Patch files are named `NN-what-it-does.patch` (number from the changelog,
  lowercase hyphenated words, starting with a verb), e.g.
  `12-tighten-header-spacing.patch`, so the name says what the patch does.

## 9. Maintaining this file

The owner asked for this file to be kept current from now on. Whenever a
change alters the decisions, layout, workflow, status or open items above, update
the relevant section in the same piece of work and bump the date. A copy is
also stored in the claude.ai Project "KLD-CS-Notes" so it travels with the
project; keep both in sync. The same goes for `CHANGELOG.md`: add its entry in
the same patch as the change.
