% kld-cs-notes.cls -- document class of the KLD CS Notes project: a student's
% personal note format. Independent project, not an official or approved KLD template.
\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{kld-cs-notes}[2026/11/27 KLD CS Notes class (personal, unofficial)]

% Class options: `noframe` hides the geometry frames that are shown while the
% layout is being worked out. Anything else is passed on to article.
\newif\ifcsn@frame
\csn@frametrue
\DeclareOption{noframe}{\csn@framefalse}
\DeclareOption*{\PassOptionsToClass{\CurrentOption}{article}}
\ProcessOptions\relax

\LoadClass[10pt,a4paper]{article}

\RequirePackage{iftex}
\RequireLuaTeX

% --- Locate the repo root from wherever this class was found, so the same
% --- \documentclass{kld-cs-notes} works from any course subdirectory. If the class file was
% --- found through a symlink (scripts/setup-termux.sh links it into
% --- ~/texmf), follow the link back into the repo. No tilde or hash
% --- characters here: they are special inside \directlua.
\edef\csn@root{\directlua{%
  local p = kpse.find_file("kld-cs-notes.cls", "tex") or "./kld-cs-notes.cls"
  local t = lfs.symlinkattributes(p, "target")
  if t then
    if not t:find("^/") then t = p:gsub("[^/]*$", "") .. t end
    p = t
  end
  tex.sprint(-2, p:match("^(.*)/[^/]*$") or ".")}}
\edef\csn@fonts{\csn@root/fonts}

% --- Page layout. The printed notes are filed in a folder with the fastener at
% --- the top, hence the 2 cm top margin. `includeall` makes the margins apply
% --- to the whole body (header, text, footer and the margin-note column), so
% --- the text block is 21 - 0.5 - 0.5 - 0.5 - 3.5 = 16 cm wide, with a 3.5 cm
% --- column for \marginpar notes, 0.5 cm to its left. Notes go on the right
% --- (use \reversemarginpar for the left). `footskip` (34pt) is the distance
% --- from the bottom of the text to the footer's last baseline: the two-line
% --- footer needs about 19pt, the rest is the gap above the footer rule.
\ifcsn@frame\PassOptionsToPackage{showframe}{geometry}\fi
\RequirePackage[a4paper, includeall,
  top=2cm, bottom=0.5cm, left=0.5cm, right=0.5cm,
  marginparwidth=3.5cm, marginparsep=0.5cm,
  headheight=32pt, headsep=8pt, footskip=34pt]{geometry}
\RequirePackage{amsmath}   % before unicode-math, which is loaded with the fonts
\RequirePackage{fontspec}

% --- Fonts (files live in <repo>/fonts/, see fonts/README.md)
% ---   body text, \textbf, \textit ... Geist (regular, bold, italic)
% ---   \emph (the "key idea") ........ Ortica Linear Regular, upright
% ---   headings ...................... Ortica Linear Bold
% ---   \texttt, verbatim, code ....... Geist Mono
% ---   math (unicode-math) ........... Lete Sans Math
% --- Ortica has no italic, so inline it is used for \emph only.
% --- If any file is missing, the class warns and uses Latin Modern instead.
\newif\ifcsn@fonts
\csn@fontstrue
\@for\csn@f:=%
  Geist-Regular.ttf,Geist-Italic.ttf,Geist-Bold.ttf,Geist-BoldItalic.ttf,%
  GeistMono-Regular.ttf,GeistMono-Italic.ttf,GeistMono-Bold.ttf,%
  GeistMono-BoldItalic.ttf,%
  OrticaLinear-Regular.otf,OrticaLinear-Bold.otf,%
  LeteSansMath.otf,LeteSansMath-Bold.otf%
  \do{%
  \IfFileExists{\csn@fonts/\csn@f}{}{%
    \csn@fontsfalse
    \ClassWarning{kld-cs-notes}{Font file \csn@f\space not found in \csn@fonts}}}
\ifcsn@fonts
  % Body: Geist with its real bold and italic.
  \setmainfont{Geist-Regular.ttf}[
    Path           = \csn@fonts/,
    ItalicFont     = Geist-Italic.ttf,
    BoldFont       = Geist-Bold.ttf,
    BoldItalicFont = Geist-BoldItalic.ttf]
  % \textsf is the same Geist family.
  \setsansfont{Geist-Regular.ttf}[
    Path           = \csn@fonts/,
    ItalicFont     = Geist-Italic.ttf,
    BoldFont       = Geist-Bold.ttf,
    BoldItalicFont = Geist-BoldItalic.ttf]
  \setmonofont{GeistMono-Regular.ttf}[
    Path           = \csn@fonts/,
    ItalicFont     = GeistMono-Italic.ttf,
    BoldFont       = GeistMono-Bold.ttf,
    BoldItalicFont = GeistMono-BoldItalic.ttf,
    Scale          = MatchLowercase]
  % Ortica Linear as a switch: Regular for \emph, Bold for headings.
  % (Ortica has no italic, so an italic inside it stays upright, without a
  % font warning.)
  \newfontfamily\csn@ortica{OrticaLinear-Regular.otf}[
    Path           = \csn@fonts/,
    Scale          = MatchLowercase,
    ItalicFont     = OrticaLinear-Regular.otf,
    BoldFont       = OrticaLinear-Bold.otf,
    BoldItalicFont = OrticaLinear-Bold.otf]
  % (\boldmath: math inside a heading is as heavy as the heading text.)
  \newcommand\csn@headfont{\csn@ortica\bfseries\boldmath}
  % \emph (which uses \em) is the one inline place Ortica appears.
  \DeclareRobustCommand\em{\@nomath\em \upshape\csn@ortica}
  % Math: Lete Sans Math (a sans math font based on Lato), at a fixed scale so
  % its capitals match Geist's capital height (0.71 / 0.662 = 1.07). The earlier
  % MatchLowercase enlarged it about 18% (its x-height is small), which made math
  % capitals and digits stand out from the text.
  \RequirePackage{unicode-math}
  \setmathfont{LeteSansMath.otf}[
    Path     = \csn@fonts/,
    BoldFont = LeteSansMath-Bold.otf,
    Scale    = 1.07]
  % \mathtt (code inside math) in Geist Mono, like \texttt.
  \setmathtt{GeistMono-Regular.ttf}[
    Path     = \csn@fonts/,
    BoldFont = GeistMono-Bold.ttf,
    Scale    = MatchLowercase]
\else
  \ClassWarning{kld-cs-notes}{Using Latin Modern instead of Geist, Ortica, Geist Mono and Lete Sans Math}
  \let\csn@headfont\bfseries
  \let\csn@ortica\itshape
\fi

% No title block: a note starts directly with its first \section, which is set
% large (see below) and also appears in the page header.
\renewcommand\maketitle{\ClassWarning{kld-cs-notes}{%
  There is no title block; start the document with \string\section}}

% --- Headings, set in Ortica Linear Bold.
% ---   \section ......... the main parts: lettered (A, B, C ...), very large; the
% ---                       current one is shown in the page header
% ---   \subsection ...... the specific topics, numbered A.1, A.2, B.1 ...
% ---   \subsubsection ... A.1.1, ...
% --- Several files can be \input into one main file (see the README); the
% --- letters and numbers then run on across them.
\renewcommand\thesection{\Alph{section}}
% In the heading itself the section letter gets a parenthesis ("A)  Title"); the
% subsections keep "A.1".
% (This runs inside an \edef, so it must stay expandable: no \def here.)
\@namedef{csn@paren@section}{}
\renewcommand\@seccntformat[1]{%
  \csname the#1\endcsname
  \ifcsname csn@paren@#1\endcsname)\fi
  \quad}
\renewcommand\section{\@startsection{section}{1}{\z@}%
  {-4ex \@plus -1ex \@minus -.2ex}%
  {2.5ex \@plus.2ex}%
  {\normalfont\raggedright\Huge\csn@headfont}}
\renewcommand\subsection{\@startsection{subsection}{2}{\z@}%
  {-3.5ex\@plus -1ex \@minus -.2ex}%
  {1.8ex \@plus .2ex}%
  {\normalfont\raggedright\Large\csn@headfont}}
\renewcommand\subsubsection{\@startsection{subsubsection}{3}{\z@}%
  {-3.25ex\@plus -1ex \@minus -.2ex}%
  {1.5ex \@plus .2ex}%
  {\normalfont\raggedright\large\csn@headfont}}
\renewcommand\paragraph{\@startsection{paragraph}{4}{\z@}%
  {3.25ex \@plus1ex \@minus.2ex}%
  {-1em}%
  {\normalfont\normalsize\csn@headfont}}
\renewcommand\subparagraph{\@startsection{subparagraph}{5}{\parindent}%
  {3.25ex \@plus1ex \@minus .2ex}%
  {-1em}%
  {\normalfont\normalsize\csn@headfont}}

% --- Course metadata, shown in the page header. Set it once per course in
% --- <course-dir>/course.tex, which is loaded automatically (see the end).
\gdef\csn@classsection{}
\gdef\csn@coursename{}
% The class section is the student group that made the notes, e.g. BSCS203.
\newcommand\classsection[1]{\gdef\csn@classsection{#1}}  % e.g. \classsection{BSCS203}
\let\coursecode\classsection                              % old name, same thing
\newcommand\course[1]{\gdef\csn@coursename{#1}}      % e.g. \course{Computer Architecture}
\gdef\csn@copyright{Copyright \copyright\ \the\year\ \csn@author}
\newcommand\copyrightnotice[1]{\gdef\csn@copyright{#1}}
\gdef\csn@series{KLD CS Notes}   % the footer's second line: "A work from the ... series"
\newcommand\seriesname[1]{\gdef\csn@series{#1}}

% Author and date are kept in our own macros for the header and footer.
\gdef\csn@author{}
\gdef\csn@date{\today}
\let\csn@setauthor\author
\let\csn@setdate\date
\renewcommand\author[1]{\csn@setauthor{#1}\gdef\csn@author{#1}}
\renewcommand\date[1]{\csn@setdate{#1}\gdef\csn@date{#1}}
\author{}   % so a note without \author does not stop with an error

% --- "page of pages" for the footer: the last page number is written to the
% --- .aux file at the end of the run, so a first run shows "?" (latexmk reruns).
\gdef\csn@totalpages{?}
\AtEndDocument{\clearpage
  \immediate\write\@mainaux{\string\gdef\string\csn@totalpages
    {\the\numexpr\value{page}-1\relax}}}

% --- Running header and footer (fancyhdr)
% ---   (a thin rule under the header and another above the footer)
% ---   header, left:  <class section> (Geist Mono italic) <course> (Geist bold)
% ---                  Section A: <section title> (Ortica)
% ---          right:  author, date; a rule underneath
% ---   footer, left:  copyright notice (Geist Mono), then "A work from the <series>
% ---                  series" (\emph); right: page of pages
% --- The header is two lines. The boxes are \smash[t]ed, so a section title
% --- that is too long for one line wraps upwards into the top margin instead of
% --- pushing the text down or making fancyhdr complain about \headheight.
\RequirePackage{fancyhdr}
\newcommand\csn@codefont{\ttfamily\itshape}
\newcommand\csn@pagestyle{%
  \fancyhf{}%
  \renewcommand\headrulewidth{0.4pt}%
  \renewcommand\footrulewidth{0.4pt}%
  \fancyhead[L]{\smash[t]{\parbox[b]{0.66\headwidth}{\raggedright\normalsize
    \strut{\csn@codefont\csn@classsection}\ {\large\bfseries\csn@coursename}\\
    \csn@ortica\rightmark}}}%
  \fancyhead[R]{\smash[t]{\parbox[b]{0.32\headwidth}{\raggedleft\normalsize
    \strut\csn@author\\  % \strut: the line exists even without an \author
    \csn@date}}}%
  % Bottom-aligned boxes: the last footer line sits on the footer baseline, so
  % the second line stays inside the 0.5 cm bottom margin.
  \fancyfoot[L]{\parbox[b]{0.7\headwidth}{\raggedright\footnotesize
    {\ttfamily\csn@copyright}\\
    \emph{A work from the \csn@series\ series}}}%
  \fancyfoot[R]{\parbox[b]{0.28\headwidth}{\raggedleft\footnotesize
    \thepage\ of \csn@totalpages\\ \strut}}}
\pagestyle{fancy}
\csn@pagestyle
\fancypagestyle{plain}{\csn@pagestyle}  % same header and footer on `plain` pages

% The mark shown in the header: "Section A: Registers and memory".
\renewcommand\sectionmark[1]{\markright{Section \thesection: #1}}
\def\subsectionmark#1{}  % fancyhdr would replace the mark with the subsection's

% psdextra lets math symbols (\alpha, \leq, \sum, ...) appear in headings:
% without it, hyperref fails to build the PDF bookmark when unicode-math is used.
\RequirePackage[hidelinks,psdextra]{hyperref}

% Per-course settings (\classsection, \course, and optionally \author,
% \copyrightnotice or \seriesname) live in course.tex next to main.tex. It is
% loaded here if it exists; the main file can override any of it in its
% preamble.
\InputIfFileExists{course.tex}{}{}

% --- Margin notes (the 3.5 cm column to the right of the text)
% ---   \marginnote{text}          a textual note on a grey background
% ---   \marginref{Figure 2.9}{Truth table with multiple TRUE minterms}
% ---                              a reference to a figure, table, equation ...
% ---                              with no background; the caption is optional:
% ---                              \marginref{Table 3.1}
% --- COLOUR RULE: the notes are printed, so the whole class stays in grayscale
% --- to keep printing cheap. Colour is allowed only in code blocks and
% --- illustrations, unless the author explicitly says otherwise.
% --- Colour (change it with \definecolor in main.tex or course.tex):
% ---   csn-note-bg  grey of the \marginnote box
\RequirePackage{xcolor}
\definecolor{csn-note-bg}{gray}{0.85}
\newcommand\marginnote[1]{%
  \marginpar{%
    \setlength\fboxsep{4pt}%
    \colorbox{csn-note-bg}{%
      \parbox{\dimexpr\marginparwidth-2\fboxsep\relax}{%
        \raggedright\footnotesize\strut #1\strut}}}}
\NewDocumentCommand\marginref{m g}{%
  \marginpar{%
    \raggedright\footnotesize\bfseries
    #1%
    \IfValueT{#2}{\ #2}}}

% TODO: code blocks (coloured syntax highlighting is allowed there) and
% illustrations/pictures (coloured allowed). See CONTEXT.md, "Open / next".

\endinput
