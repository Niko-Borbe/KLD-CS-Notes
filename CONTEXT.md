# Project context

A self-contained briefing on this project, written so it can be handed to
another AI assistant, conversation or account (or a new contributor) and work
can continue without the earlier chat. For the public-facing description see
`README.md`; this file adds the decisions, constraints, internals and open
items behind it.

*Last updated: 2026-11-18 (header/footer revision). Keep this file current: update it whenever a
decision, a file or the status changes (see "Maintaining this file").*

## 1. What this is

- **Goal:** a note system for Computer Science studies, written in LaTeX and
  supercharged with Git and GitHub. One repo holds all notes, with one
  directory per course.
- **Owner:** Niko Borbe (a CS student). Repo: `Niko-Borbe/KLD-CS-Notes`
  (https://github.com/Niko-Borbe/KLD-CS-Notes).
- **Requirements the owner stated:**
  - a custom document class (`kld.cls`) for their own format and templating;
  - an efficient workflow, tidy directories and good documentation;
  - clarity about the references, tools and processes used, so other
    students can understand and reuse the project.
- **Course-book sources** (kept as project documents, not in the repo):
  *Operating Systems: Three Easy Pieces* (Arpaci-Dusseau), *Computer System
  Architecture* (Mano), *Digital Design and Computer Architecture: RISC-V
  Edition* (Harris), *Modern Computer Architecture and Organization* (Ledin),
  *Code* 2nd ed. (Petzold).

## 2. Environment and constraints (important)

- The owner works **only on an Android phone**: Termux, Neovim (LazyVim
  distribution), Termux's native TeX Live, `git` and `gh`. There is no desktop,
  no GUI PDF viewer on the phone, and no Mason (it cannot run on Android).
- Engine: **LuaLaTeX** (needed for OpenType fonts via `fontspec`).
  Build on save: `lualatex` called directly from Neovim (see below). LSP: Termux's native **texlab** (installed with
  `pkg install texlab`, not Mason) with **chktex**. texlab does **not** build:
  an autocmd in `config/texlab.lua` runs `lualatex` on every `:w` (the texlab
  build was unreliable on the phone; `latexmk` was dropped from the Neovim build
  because it remembers a failed run in `.fdb_latexmk` and then reports "Nothing
  to do ... gave an error in previous invocation", even for manual builds). Formatter: latexindent.
- The owner's Termux has **TeX Live 2026** (seen in build logs). Testing in the
  cloud sandbox was on TeX Live 2023 (and Neovim 0.9.5 for the Lua), so
  anything version-dependent should be checked on the phone.
- Known on the phone's TeX Live 2026: LuaTeX prints `(cff): invalid real value
  to pack. Continuing, but the font looks wrong` for the three Ortica `.otf`
  files; the PDF is still produced. Not reproduced in the sandbox; if the Ortica
  glyphs look wrong in the PDF, the fonts may need re-saving (e.g. with
  fontTools) or converting to TTF.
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
├── kld.cls                  the notes format (document class)
├── fonts/                   Geist, Geist Mono, Ortica, Lete Sans Math + OFL licenses + README.md
├── computer-architecture/   one directory per course
│   ├── course.tex           \coursecode and \course (page header); auto-loaded by kld.cls
│   ├── README.md            course references
│   └── NN-topic.tex         notes (01-number-systems, 02-instruction-set-architecture)
├── operating-systems/       (course.tex, README.md, 01-processes.tex)
├── templates/note.tex       skeleton used by new-note.sh
├── scripts/
│   ├── setup-termux.sh      one-time setup: symlinks configs, checks the toolchain
│   ├── new-course.sh        scripts/new-course.sh "Course Name" [COURSECODE]
│   └── new-note.sh          scripts/new-note.sh <course-dir> "Topic title"
├── config/                  latexmkrc, texlab.lua, chktexrc, latexindent.yaml
├── CONTEXT.md               this file
├── README.md  .editorconfig  .gitattributes  .gitignore
```

Conventions: notes are `NN-topic.tex` and start with `\documentclass{kld}`;
build output (`*.pdf`, `*.aux`, ...) is gitignored, only sources are committed.
`.editorconfig`: UTF-8, LF, 2-space indent for `tex/cls/lua/yaml`.

## 4. Workflow

```sh
scripts/setup-termux.sh                                   # once
scripts/new-course.sh "Computer Architecture" BSCS203     # once per course
scripts/new-note.sh computer-architecture "Number Systems"
nvim computer-architecture/01-number-systems.tex          # :w builds the PDF (lualatex)
git add -A && git commit -m "computer-architecture: number systems" && git push
```

By hand, from the note's directory: `lualatex <file>.tex` (twice) or
`latexmk <file>.tex`. In Neovim: `<leader>cb` builds, `<leader>cc` cleans.

How the pieces find each other (this is where bugs were):

- `setup-termux.sh` symlinks `kld.cls` into `~/texmf/tex/latex/kld/` (TEXMFHOME)
  so plain `lualatex` finds the class, and symlinks the `config/` files to
  `~/.config/latexmk/latexmkrc`, `~/.chktexrc`,
  `~/.config/nvim/lua/plugins/texlab.lua`, and registers
  `config/latexindent.yaml` in `~/.indentconfig.yaml`.
- `config/latexmkrc` sets `$pdf_mode = 4` (lualatex) and walks up from the
  current directory / the file given until it finds `kld.cls`, adding that
  directory to `TEXINPUTS`.
- Building on `:w`: `config/texlab.lua` defines a `BufWritePost *.tex` autocmd
  that runs `lualatex -interaction=nonstopmode -synctex=1 -file-line-error
  <file>` in the note's directory as a background job (a newer save restarts
  it). It reruns lualatex (max 3 passes) while the `.aux` changes or the log asks
  for a rerun (this fills in "page of N"). It sets `TEXINPUTS` to the directory
  holding `kld.cls` (found by walking up from the note), so it needs neither the
  `~/texmf` symlink nor `latexmkrc`. It builds only files containing
  `\documentclass` (so not `course.tex`), reports success or failure as a
  message, and puts errors from the `.log` into the quickfix list. Commands:
  `:KldBuild`, `:KldClean` (removes build files, keeps the PDF),
  `:KldBuildToggle` (`vim.g.kld_autobuild`); keys `<leader>cb`, `<leader>cc`.
  `latexmk` and `config/latexmkrc` remain for command-line use.
- `kld.cls` locates `fonts/` from its own location: it uses `kpse.find_file`
  and follows the symlink (`lfs.symlinkattributes`) back into the repo, in a
  `\directlua` block. Avoid `~` and `#` inside `\directlua`.

## 5. Design decisions (owner's choices)

### Fonts (all SIL OFL 1.1, files in `fonts/`)

| Role | Font |
| --- | --- |
| Body text, `\textbf`, `\textit`, `\textsf` | Geist (Regular/Italic/Bold/BoldItalic, static TTFs) |
| `\emph` = the "key idea" (the only inline Ortica) | Ortica Linear Regular, upright |
| Headings (`\section`...), title uses Ortica Angular Bold | Ortica Linear Bold / Ortica Angular Bold |
| Code (`\texttt`, `verbatim`, listings, `\mathtt`) | Geist Mono (static TTFs) |
| Math | Lete Sans Math (recommended to pair with Geist and Ortica; chosen by owner) |

Rules the owner set: Geist handles bold and italic (important words, italics),
because Ortica has no italic and looked wrong in the specimen; Ortica is used
only for `\emph`, headings and the title. Variable Geist fonts are not used
(LuaLaTeX handles static files reliably). If any font file is missing, the class
warns and falls back to Latin Modern.

### Page layout (printed notes are filed in a folder with a fastener at the top)

- A4, 10 pt body. `geometry` with `includeall` and `showframe` (frames are on
  while the layout is tuned; class option `noframe` hides them).
- Margins: 2 cm top (fastener), 0.5 cm left, right and bottom. Margin-note
  column (`\marginpar`) 3.5 cm wide, 0.5 cm from the text. Text block is
  16 cm wide. Notes go on the right (`\reversemarginpar` for the left).
  0.5 cm is inside many printers' unprintable zone.
- `fancyhdr` header at 10 pt, left: class section code (Geist Mono italic;
  `\coursecode`, alias `\classsection`) + course name (Geist bold, `\large`: one size above the class section); second line
  `Section N: full title` (Ortica). Right: author, then date. A rule under the
  header. A long section title **wraps onto more lines (it is not shrunk)**; the
  header has `headheight` 52pt, room for four lines (a three-line title), and the
  date stays level with the last left line.
- Footer (8 pt), left: copyright notice (Geist Mono), and under it *A work from
  the KLD CS Notes series* in `\emph` (Ortica); right: `page of pages` on the
  copyright line. The boxes are bottom-aligned so the second line stays inside
  the 0.5 cm bottom margin (`footskip` 19pt).
- Interpretations made where the request was ambiguous: "BSCS203" is the course
  code, which the owner calls the "class" section (`\coursecode`, alias
  `\classsection`), "Course" the course name (`\course`), "current date" is
  `\date` (defaults to `\today`), the section line follows `\section` only (and
  shows the note's `\title` on page 1), the copyright defaults to
  "Copyright © <year> <author>" (`\copyrightnotice{...}` overrides).

## 6. How `kld.cls` works (for maintainers)

- Loads `article` (10pt, a4paper), requires LuaLaTeX (`iftex`), `geometry`,
  `amsmath` (before `unicode-math`), `fontspec`, `unicode-math`, `fancyhdr`,
  and `hyperref` (`hidelinks,psdextra`).
- Fonts are loaded with `fontspec` using full file names and `Path=`; Ortica
  and Geist Mono use `Scale=MatchLowercase`; math is Lete Sans Math with
  `\setmathtt` to Geist Mono.
- Title, headings (`\section`..`\subparagraph`) and `\emph` are redefined for the
  font roles above.
- Metadata: `\coursecode`, `\course`, `\copyrightnotice`, plus private copies of
  `\title`, `\author`, `\date` (`\kld@title` etc.), because `\maketitle`
  empties the originals and the header is typeset later.
- `course.tex` in the note's directory is loaded with `\InputIfFileExists`, so
  every note in a course shares it and can override it in its own preamble.
- Total pages: written to the `.aux` file at the end of the run, read on the
  next run, so the first pass shows "of ?" (the Neovim build reruns
  automatically).
- Header and footer cells are `\parbox[b]` boxes (0.62 / 0.36 of `\headwidth` in the header, 0.7 / 0.28 in the footer), so text wraps inside them.

Gotchas already hit and fixed (do not reintroduce):

- `psdextra` is needed on `hyperref` or math in a heading is a fatal error with
  `unicode-math` (TL2023). A harmless "math shift" warning remains.
- `\maketitle` forces the `plain` page style and empties the metadata, so
  `plain` is redefined with the same header, and private copies are kept.
- fancyhdr overrides `\subsectionmark`; the class neutralises it so the header
  follows sections only.
- A box directly after `\\` inside a fancyhdr field opens an extra line (needs
  `\leavevmode`); the current header uses `\parbox`es and avoids this.
- Nested `\textit` inside `\emph` warned about a missing Ortica italic; Ortica's
  italic faces are mapped to its upright ones.
- `\headheight` (52pt) and `\footskip` (19pt) must cover the wrapped header and the two-line footer; fancyhdr warns if they are too small.

## 7. Status

Done:

- Repo scaffold, per-course directories, scripts (`setup-termux.sh`,
  `new-course.sh`, `new-note.sh`), configs, fonts and licenses, README.
- texlab (language server + chktex) and a direct lualatex build-on-save autocmd (with reruns) for Termux/LazyVim.
- Fonts and math font integrated; page layout, header and footer implemented and
  tested (multi-page, margin notes, long titles, plain `lualatex`, latexmk,
  missing-font fallback, note without `course.tex` or `\author`).

Open / next:

- **Real course codes:** `computer-architecture/course.tex` and
  `operating-systems/course.tex` use the placeholder `CODE000`. (`BSCS203` was
  the owner's example; which course it belongs to is unknown.)
- **Author:** sample notes use `\author{}`, so author and copyright holder are
  blank until set (per note or in `course.tex`).
- Callout and code environments for the format (`kld.cls` has a TODO).
- Optional GitHub Actions workflow to build PDFs and publish them as release
  assets.
- Choose a license for the notes (the fonts are OFL).
- Decide when to turn `showframe` off by default.

## 8. Working with the owner (preferences)

- Be clear about references, tooling and processes (the repo doubles as a guide
  for other students); explain what and why in the README.
- Everything must work on Termux (no GUI, no Mason, native packages).
- Deliver small, verified changes (patches that `git apply` cleanly) and state
  the interpretation choices made.

## 9. Maintaining this file

The owner asked for this file to be kept current from now on. Whenever a
change alters the decisions, layout, workflow, status or open items above, update
the relevant section in the same piece of work and bump the date. A copy is
also stored in the claude.ai Project "KLD-CS-Notes" so it travels with the
project; keep both in sync.
