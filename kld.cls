% kld.cls -- KLD CS Notes class (starter; format details still to be defined)
\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{kld}[2026/11/18 KLD CS Notes]

% Class options: `noframe` hides the geometry frames that are shown while the
% layout is being worked out. Anything else is passed on to article.
\newif\ifkld@frame
\kld@frametrue
\DeclareOption{noframe}{\kld@framefalse}
\DeclareOption*{\PassOptionsToClass{\CurrentOption}{article}}
\ProcessOptions\relax

\LoadClass[10pt,a4paper]{article}

\RequirePackage{iftex}
\RequireLuaTeX

% --- Locate the repo root from wherever this class was found, so the same
% --- \documentclass{kld} works from any course subdirectory. If kld.cls was
% --- found through a symlink (scripts/setup-termux.sh links it into
% --- ~/texmf), follow the link back into the repo. No tilde or hash
% --- characters here: they are special inside \directlua.
\edef\kld@root{\directlua{%
  local p = kpse.find_file("kld.cls", "tex") or "./kld.cls"
  local t = lfs.symlinkattributes(p, "target")
  if t then
    if not t:find("^/") then t = p:gsub("[^/]*$", "") .. t end
    p = t
  end
  tex.sprint(-2, p:match("^(.*)/[^/]*$") or ".")}}
\edef\kld@fonts{\kld@root/fonts}

% --- Page layout. The printed notes are filed in a folder with the fastener at
% --- the top, hence the 2 cm top margin. `includeall` makes the margins apply
% --- to the whole body (header, text, footer and the margin-note column), so
% --- the text block is 21 - 0.5 - 0.5 - 0.5 - 3.5 = 16 cm wide, with a 3.5 cm
% --- column for \marginpar notes, 0.5 cm to its left. Notes go on the right
% --- (use \reversemarginpar for the left).
\ifkld@frame\PassOptionsToPackage{showframe}{geometry}\fi
\RequirePackage[a4paper, includeall,
  top=2cm, bottom=0.5cm, left=0.5cm, right=0.5cm,
  marginparwidth=3.5cm, marginparsep=0.5cm,
  headheight=52pt, headsep=8pt, footskip=19pt]{geometry}
\RequirePackage{amsmath}   % before unicode-math, which is loaded with the fonts
\RequirePackage{fontspec}

% --- Fonts (files live in <repo>/fonts/, see fonts/README.md)
% ---   body text, \textbf, \textit ... Geist (regular, bold, italic)
% ---   \emph (the "key idea") ........ Ortica Linear Regular, upright
% ---   headings ...................... Ortica Linear Bold
% ---   document title ................ Ortica Angular Bold
% ---   \texttt, verbatim, code ....... Geist Mono
% ---   math (unicode-math) ........... Lete Sans Math
% --- Ortica has no italic, so inline it is used for \emph only.
% --- If any file is missing, the class warns and uses Latin Modern instead.
\newif\ifkld@fonts
\kld@fontstrue
\@for\kld@f:=%
  Geist-Regular.ttf,Geist-Italic.ttf,Geist-Bold.ttf,Geist-BoldItalic.ttf,%
  GeistMono-Regular.ttf,GeistMono-Italic.ttf,GeistMono-Bold.ttf,%
  GeistMono-BoldItalic.ttf,%
  OrticaLinear-Regular.otf,OrticaLinear-Bold.otf,OrticaAngular-Bold.otf,%
  LeteSansMath.otf,LeteSansMath-Bold.otf%
  \do{%
  \IfFileExists{\kld@fonts/\kld@f}{}{%
    \kld@fontsfalse
    \ClassWarning{kld}{Font file \kld@f\space not found in \kld@fonts}}}
\ifkld@fonts
  % Body: Geist with its real bold and italic.
  \setmainfont{Geist-Regular.ttf}[
    Path           = \kld@fonts/,
    ItalicFont     = Geist-Italic.ttf,
    BoldFont       = Geist-Bold.ttf,
    BoldItalicFont = Geist-BoldItalic.ttf]
  % \textsf is the same Geist family.
  \setsansfont{Geist-Regular.ttf}[
    Path           = \kld@fonts/,
    ItalicFont     = Geist-Italic.ttf,
    BoldFont       = Geist-Bold.ttf,
    BoldItalicFont = Geist-BoldItalic.ttf]
  \setmonofont{GeistMono-Regular.ttf}[
    Path           = \kld@fonts/,
    ItalicFont     = GeistMono-Italic.ttf,
    BoldFont       = GeistMono-Bold.ttf,
    BoldItalicFont = GeistMono-BoldItalic.ttf,
    Scale          = MatchLowercase]
  \newfontfamily\kld@titlefont{OrticaAngular-Bold.otf}[Path=\kld@fonts/]
  % Ortica Linear as a switch: Regular for \emph, Bold for headings.
  % (Ortica has no italic, so an italic inside it stays upright, without a
  % font warning.)
  \newfontfamily\kld@ortica{OrticaLinear-Regular.otf}[
    Path           = \kld@fonts/,
    Scale          = MatchLowercase,
    ItalicFont     = OrticaLinear-Regular.otf,
    BoldFont       = OrticaLinear-Bold.otf,
    BoldItalicFont = OrticaLinear-Bold.otf]
  % (\boldmath: math inside a heading is as heavy as the heading text.)
  \newcommand\kld@headfont{\kld@ortica\bfseries\boldmath}
  % \emph (which uses \em) is the one inline place Ortica appears.
  \DeclareRobustCommand\em{\@nomath\em \upshape\kld@ortica}
  % Math: Lete Sans Math (a sans math font based on Lato), scaled to Geist's
  % x-height. Loaded after the text fonts so the scaling has something to match.
  \RequirePackage{unicode-math}
  \setmathfont{LeteSansMath.otf}[
    Path     = \kld@fonts/,
    BoldFont = LeteSansMath-Bold.otf,
    Scale    = MatchLowercase]
  % \mathtt (code inside math) in Geist Mono, like \texttt.
  \setmathtt{GeistMono-Regular.ttf}[
    Path     = \kld@fonts/,
    BoldFont = GeistMono-Bold.ttf,
    Scale    = MatchLowercase]
\else
  \ClassWarning{kld}{Using Latin Modern instead of Geist, Ortica, Geist Mono and Lete Sans Math}
  \let\kld@titlefont\bfseries
  \let\kld@headfont\bfseries
  \let\kld@ortica\itshape
\fi

% Same as article's title block (centred), with the title set in Ortica Angular.
\renewcommand\@maketitle{%
  \newpage
  \null
  \vskip 2em%
  \begin{center}%
    \let\footnote\thanks
    {\kld@titlefont\LARGE \@title \par}%
    \vskip 1.5em%
    {\large
      \lineskip .5em%
      \begin{tabular}[t]{c}%
        \@author
      \end{tabular}\par}%
    \vskip 1em%
    {\large \@date}%
  \end{center}%
  \par
  \vskip 1.5em}

% Headings: article's spacing and sizes, set in Ortica Linear Bold.
\renewcommand\section{\@startsection{section}{1}{\z@}%
  {-3.5ex \@plus -1ex \@minus -.2ex}%
  {2.3ex \@plus.2ex}%
  {\normalfont\Large\kld@headfont}}
\renewcommand\subsection{\@startsection{subsection}{2}{\z@}%
  {-3.25ex\@plus -1ex \@minus -.2ex}%
  {1.5ex \@plus .2ex}%
  {\normalfont\large\kld@headfont}}
\renewcommand\subsubsection{\@startsection{subsubsection}{3}{\z@}%
  {-3.25ex\@plus -1ex \@minus -.2ex}%
  {1.5ex \@plus .2ex}%
  {\normalfont\normalsize\kld@headfont}}
\renewcommand\paragraph{\@startsection{paragraph}{4}{\z@}%
  {3.25ex \@plus1ex \@minus.2ex}%
  {-1em}%
  {\normalfont\normalsize\kld@headfont}}
\renewcommand\subparagraph{\@startsection{subparagraph}{5}{\parindent}%
  {3.25ex \@plus1ex \@minus .2ex}%
  {-1em}%
  {\normalfont\normalsize\kld@headfont}}

% --- Course metadata, shown in the page header. Set it once per course in
% --- <course-dir>/course.tex, which is loaded automatically (see the end).
\gdef\kld@coursecode{}
\gdef\kld@coursename{}
\newcommand\coursecode[1]{\gdef\kld@coursecode{#1}}  % e.g. \coursecode{BSCS203}
\let\classsection\coursecode                          % same thing: the class section
\newcommand\course[1]{\gdef\kld@coursename{#1}}      % e.g. \course{Computer Architecture}
\gdef\kld@copyright{Copyright \copyright\ \the\year\ \kld@author}
\newcommand\copyrightnotice[1]{\gdef\kld@copyright{#1}}

% \maketitle empties \@title, \@author and \@date once it has run, so keep our
% own copies for the header and footer, which are typeset later.
\gdef\kld@title{}
\gdef\kld@author{}
\gdef\kld@date{\today}
\let\kld@settitle\title
\let\kld@setauthor\author
\let\kld@setdate\date
\renewcommand\title[1]{\kld@settitle{#1}\gdef\kld@title{#1}}
\renewcommand\author[1]{\kld@setauthor{#1}\gdef\kld@author{#1}}
\renewcommand\date[1]{\kld@setdate{#1}\gdef\kld@date{#1}}
\author{}   % so a note without \author does not stop with an error

% --- "page of pages" for the footer: the last page number is written to the
% --- .aux file at the end of the run, so a first run shows "?" (latexmk reruns).
\gdef\kld@totalpages{?}
\AtEndDocument{\clearpage
  \immediate\write\@mainaux{\string\gdef\string\kld@totalpages
    {\the\numexpr\value{page}-1\relax}}}

% --- Running header and footer (fancyhdr)
% ---   header, left:  <class section> (Geist Mono italic) <course> (Geist bold)
% ---                  Section N: <section title> (Ortica; wraps, never shrinks)
% ---          right:  author, date; a rule underneath
% ---   footer, left:  copyright notice (Geist Mono), then "A work from the KLD CS
% ---                  Notes series" (\emph); right: page of pages
% --- The header has room for four lines (headheight): a section title may wrap
% --- onto three lines.
% --- Before the first \section the second header line shows the \title.
\RequirePackage{fancyhdr}
\newcommand\kld@codefont{\ttfamily\itshape}
\newcommand\kld@pagestyle{%
  \fancyhf{}%
  \renewcommand\headrulewidth{0.4pt}%
  \renewcommand\footrulewidth{0pt}%
  \fancyhead[L]{\parbox[b]{0.62\headwidth}{\raggedright\normalsize
    \strut{\kld@codefont\kld@coursecode}\ {\large\bfseries\kld@coursename}\\
    \kld@ortica\rightmark}}%
  \fancyhead[R]{\parbox[b]{0.36\headwidth}{\raggedleft\normalsize
    \strut\kld@author\\  % \strut: the line exists even without an \author
    \kld@date}}%
  % Bottom-aligned boxes: the last footer line sits on the footer baseline, so
  % the second line stays inside the 0.5 cm bottom margin.
  \fancyfoot[L]{\parbox[b]{0.7\headwidth}{\raggedright\footnotesize
    {\ttfamily\kld@copyright}\\
    \emph{A work from the KLD CS Notes series}}}%
  \fancyfoot[R]{\parbox[b]{0.28\headwidth}{\raggedleft\footnotesize
    \thepage\ of \kld@totalpages\\ \strut}}}
\pagestyle{fancy}
\kld@pagestyle
\fancypagestyle{plain}{\kld@pagestyle}  % \maketitle switches page 1 to `plain`

% The mark shown in the header: "Section 2: Registers and memory".
\renewcommand\sectionmark[1]{\markright{Section \thesection: #1}}
\def\subsectionmark#1{}  % fancyhdr would replace the mark with the subsection's
\AtBeginDocument{\markright{\kld@title}}

% psdextra lets math symbols (\alpha, \leq, \sum, ...) appear in headings:
% without it, hyperref fails to build the PDF bookmark when unicode-math is used.
\RequirePackage[hidelinks,psdextra]{hyperref}

% Per-course settings (\coursecode, \course, and optionally \author or
% \copyrightnotice) live in course.tex next to the notes. It is loaded here if
% it exists, so every note in the directory shares it; a note can override any
% of it in its own preamble.
\InputIfFileExists{course.tex}{}{}

% TODO: callout and code environments.

\endinput
