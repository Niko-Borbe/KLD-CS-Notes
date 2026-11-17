% kld.cls -- KLD CS Notes class (starter; format details still to be defined)
\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{kld}[2026/11/16 KLD CS Notes]

\LoadClass[11pt,a4paper]{article}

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

\RequirePackage[margin=2.5cm]{geometry}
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

% psdextra lets math symbols (\alpha, \leq, \sum, ...) appear in headings:
% without it, hyperref fails to build the PDF bookmark when unicode-math is used.
\RequirePackage[hidelinks,psdextra]{hyperref}

% TODO: headings, headers/footers, callout and code environments.

\endinput
