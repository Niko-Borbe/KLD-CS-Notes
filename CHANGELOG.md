# Changelog

What changed in this project, patch by patch, in plain language. Newest first.

The project grows in small patches (files in `patches/`). Each patch gets one
entry here, so the commit message can stay short: the details live in this
file.

**Tags** (same words as the commit messages):

- **MAJOR**: changes how the project is organised or how you work with it.
  Read the entry before applying.
- **Minor**: a visible tweak or a small addition.
- **QuickFix**: a tiny correction, often done by hand, not through a patch.

## Adding an entry (30 seconds)

1. Copy the template at the bottom of this file to the top of the list below
   and give it the next patch number.
2. Fill in the one-line summary, what you will notice, and the files touched.
3. Commit with a short message that points here, for example
   `Patch 14: tighten header spacing`. No long message needed.

## Naming patch files

Patch files in `patches/` are named `NN-what-it-does.patch`:

- `NN` is the patch number used in this file, so the file and its entry always
  match and the folder sorts in the order the patches were applied.
- The rest says what the patch does, in lowercase words joined by hyphens,
  starting with a verb: `07-restructure-courses-into-sections.patch`, not
  `structure.patch`.
- Keep the changelog heading and the patch name close in wording.

---

## Patches

### Patch 13: Grayscale rule, plain margin references
*2026-11-28 · Minor · `patches/13-add-grayscale-rule.patch`*

The notes are printed, so they stay grayscale. The blue label on `\marginref` is
gone, and the rule is written down for future work.

- `\marginref` labels are now black and bold, like the caption.
- New rule in `README.md`, `CONTEXT.md` and the class: unless the author says
  otherwise, everything is grayscale; colour is only for code blocks and
  illustrations.
- Code blocks and illustrations/pictures are added to the next objectives (both
  may use colour). The `csn-ref` colour no longer exists.

Files: `kld-cs-notes.cls`, `README.md`, `CONTEXT.md`, `CHANGELOG.md`

### Patch 12: Footer rule, footer gap and margin macros
*2026-11-28 · Minor · `patches/12-add-footer-rule-and-margin-macros.patch`*

The footer now has a rule like the header, more air above it, and there are two
new macros for the margin column.

- A thin rule above the footer, the same weight as the one under the header.
- More space between the text and the footer (`footskip` 19pt to 34pt). The
  text block on each page is about 15pt shorter because of it.
- `\marginnote{text}`: a textual note on a grey background, like the shaded
  asides in the books.
- `\marginref{Figure 2.9}{Caption}`: a reference to a figure, table or equation,
  no background; the label is blue and bold, the caption bold. The caption is
  optional: `\marginref{Table 3.1}`.
- Colours are `csn-note-bg` and `csn-ref`; override them with `\definecolor`.
- The "callout" TODO in the class is reduced to code environments only.

If the gap is too big or small, change `footskip=34pt` in `kld-cs-notes.cls`.

Files: `kld-cs-notes.cls`, `README.md`, `CONTEXT.md`, `CHANGELOG.md`

### Patch 11: Tune math font size
*2026-11-28 · Minor · `patches/11-tune-math-font-scale.patch`*

Math looked slightly too big next to the text. The math font (Lete Sans Math)
was scaled to match the *lowercase* height of Geist, which enlarged it about
18% and left math capitals and digits roughly 10% taller than the text's.

- The math font now has a fixed scale of 1.07, which makes its capitals the same
  height as Geist's capitals. Lowercase math letters come out a little smaller
  than before; digits and capitals sit closer to the surrounding text.
- Code inside math (`\mathtt`) is unchanged.
- If it still looks off to you, change `Scale = 1.07` in `kld-cs-notes.cls`
  (lower is smaller).

Files: `kld-cs-notes.cls`, `CONTEXT.md`, `CHANGELOG.md`

### Patch 10: Changelog and patch naming
*2026-11-28 · Minor · `patches/10-add-changelog-and-patch-naming.patch`*

Adds this file, with an entry for every patch so far, and a template for the
next ones. Also gives patch files meaningful names.

- New `CHANGELOG.md`.
- Patch files are now named `NN-what-it-does.patch` (see "Naming patch files"
  above). The nine existing patches were renamed to match, for example
  `structure.patch` is now `07-restructure-courses-into-sections.patch`. Only the
  names changed, not the contents. Older commit messages and changelog notes use
  the old names; the entries here list the new ones.
- README and `CONTEXT.md` now point to the changelog, and `CONTEXT.md` asks every
  future patch to come with its changelog entry and a patch name in this style.

Files: `CHANGELOG.md`, `README.md`, `CONTEXT.md`, and the renamed files in
`patches/`

### Patch 9: Sync docs
*2026-11-28 · Minor · `patches/09-sync-docs-with-github.patch`*

Documentation only. Records that the GitHub repo is the source of truth:
before changing anything, clone or pull and start from the latest commit.

Files: `CONTEXT.md`, `README.md`

### Patch 8: Class section
*2026-11-28 · Minor · `patches/08-rename-course-code-to-class-section.patch`*

"BSCS203" is your class section (your group), not a course code, so the class
now says so.

- You write `\classsection{BSCS203}` in `course.tex`. The old
  `\coursecode{...}` still works and does the same thing.
- Section headings now read `A)  Title`. Topics under them stay `A.1`, `A.2`.
- `scripts/new-course.sh "Course Name" [CLASS-SECTION]` uses the new name; with
  no class section it writes the placeholder `SECTION000`.
- Both existing courses are set to `BSCS203`.

Files: `kld-cs-notes.cls`, both `course.tex`, `scripts/new-course.sh`,
`README.md`, `CONTEXT.md`

### QuickFix: Remove the old number-systems file
*2026-11-28 · QuickFix · done by hand, no patch*

The structure patch (Patch 7) could not delete
`computer-architecture/01-number-systems.tex` itself, so it was removed
manually. Its content lives on in `sections/a-number-systems.tex`.

### Patch 7: Structure revision
*2026-11-28 · MAJOR · `patches/07-restructure-courses-into-sections.patch`*

The biggest change so far. The notes are now organised as one document per
course, made of lettered sections.

- **Class renamed** from `kld.cls` to `kld-cs-notes.cls`. Use
  `\documentclass{kld-cs-notes}`. The name avoids a bare "KLD", so the class
  does not look like an official school template.
- **One document per course.** Each course has a `main.tex` that pulls in one
  file per section from `sections/` (`a-number-systems.tex`,
  `b-instruction-set-architecture.tex`, ...). The old numbered files
  (`01-...`, `02-...`) are gone.
- **No title block.** A document starts straight on its first section.
- **Lettered sections.** Sections are A, B, C with huge headings; topics under
  them are A.1, A.2. The page header shows `Section A: Title`.
- **Two-line header.** If a section title is too long, it grows upward into the
  top margin instead of pushing the text down.
- **New script** `scripts/new-section.sh <course-dir> "Title"` adds the next
  lettered section and wires it into `main.tex`. It replaces `new-note.sh`.
- **New templates** `templates/main.tex` and `templates/section.tex`.
- **Neovim commands renamed**: `:NotesBuild`, `:NotesClean`,
  `:NotesBuildToggle`. Saving a section file builds the course's `main.tex`.
- README and `CONTEXT.md` rewritten to match, with an "Unofficial" notice at
  the top of the README.

**Action needed:** run `scripts/setup-termux.sh` again. It links the renamed
class into `~/texmf` and removes the old `kld.cls` link.

Files: 23, mainly `kld-cs-notes.cls` (was `kld.cls`), `config/texlab.lua`,
`config/latexmkrc`, `scripts/`, `templates/`, both course directories

### Patch 6: Build on save, take two (lualatex directly)
*2026-11-28 · Minor · `patches/06-build-on-save-with-direct-lualatex.patch` · "Build mechanic 2 of 2"*

Fixes a problem with Patch 5: after one failed build, `latexmk` refused to
build again ("Nothing to do... gave an error in previous invocation").

- Saving now runs `lualatex` directly. No `latexmk` in the editor any more
  (it is still fine on the command line).
- It reruns up to 3 times while page numbers or references change, so
  "page 1 of N" fills in by itself.
- New `:KldClean` command removes build files and keeps the PDF.

Files: `config/texlab.lua`, `README.md`, `CONTEXT.md`

### Patch 5: Build on save (latexmk)
*2026-11-28 · Minor · `patches/05-build-on-save-with-latexmk.patch` · "Build mechanic 1 of 2"*

Saving a `.tex` file in Neovim now builds the PDF in the background.

- Only main documents (files with `\documentclass`) are built, not helper files
  like `course.tex`.
- The editor never freezes, and a new save restarts a running build.
- LaTeX errors land in Neovim's quickfix list, pointing at the file and line.
- Commands `:KldBuild` and `:KldBuildToggle`, keys `<leader>cb` (build) and
  `<leader>cc` (clean).
- Notes the phone's TeX Live is 2026, and a harmless-so-far Ortica font warning
  (`(cff): invalid real value to pack`). If the Ortica glyphs ever look wrong in
  the PDF, the font files may need re-saving.

Files: `config/texlab.lua`, `README.md`, `CONTEXT.md`

### Patch 4: Bigger course name in the header
*2026-11-28 · Minor · `patches/04-bigger-course-name-in-header.patch`*

The course name in the page header is one size bigger than the class section
next to it. The header got 4 pt taller to make room.

Files: `kld.cls`, `README.md`, `CONTEXT.md`

### Patch 3: Header and footer
*2026-11-28 · Minor · `patches/03-header-footer-wrapping-and-series-line.patch` · "Start of heading"*

- A long section title in the header now wraps onto more lines. Before, it was
  shrunk to fit.
- The footer has a second line, *A work from the KLD CS Notes series*.
- `\classsection` appears as another name for `\coursecode`.
- The header and footer are taller to fit the extra lines.

Files: `kld.cls`, `README.md`, `CONTEXT.md`

### Patch 2: Project briefing
*2026-11-18 · Minor · `patches/02-add-project-context-briefing.patch`*

Adds `CONTEXT.md`: a briefing with the goals, decisions, constraints and open
items, so another assistant, account or contributor can continue without the
earlier chat. It is meant to be kept current.

Files: `CONTEXT.md`, `README.md`

### Patch 1: Page layout and course settings
*2026-11-18 · Minor · `patches/01-page-layout-and-course-settings.patch`*

The first real page design.

- A4 page, 10 pt text. Top margin 2 cm (room for the folder fastener), 0.5 cm on
  the other three sides.
- A 3.5 cm column on the right for margin notes. The text block is 16 cm wide.
- Layout frames are drawn while the layout is being tuned. The class option
  `noframe` hides them.
- Page header (course info, author, date) and footer (copyright, "page of N").
- Each course gets a `course.tex` with its class code and name.
  `scripts/new-course.sh "Course" [CODE]` creates it.

Files: `kld.cls`, both `course.tex`, `scripts/new-course.sh`, `README.md`

---

## Before patches

Commits from before changes were delivered as patches.

- **2026-11-18, Initial class format and context.** The first versions of
  Patch 1 and Patch 2 above.
- **2026-11-17, Complete font set-up.** Fonts added to `fonts/`: Geist (text),
  Geist Mono (code), Ortica (headings and emphasis) and Lete Sans Math (math),
  with their licences and a fonts README. `setup-termux.sh` and the class load
  them.
- **2026-11-17, First project structure.** Repo scaffold: one directory per
  course, scripts for setup and new courses and notes, configs for the editor
  and tools, templates, `.editorconfig`, `.gitattributes`, `.gitignore`.
- **2026-11-15, Initial commit.**

---

## Template

Copy this to the top of the Patches list.

```markdown
### Patch N: Short name
*YYYY-MM-DD · MAJOR / Minor / QuickFix · `patches/NN-what-it-does.patch`*

One or two sentences: what changed and why.

- What you will notice, in plain words.
- One point per visible change.

**Action needed:** only if you must do something after applying.

Files: `file1`, `file2`
```
