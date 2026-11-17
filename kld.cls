% kld.cls -- KLD CS Notes class (starter; format details still to be defined)
\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{kld}[2026/11/16 KLD CS Notes]

\LoadClass[11pt,a4paper]{article}

\RequirePackage{iftex}
\RequireLuaTeX

% --- Locate the repo root from wherever this class was found, so the same
% --- \documentclass{kld} works from any course subdirectory.
\edef\kld@root{\directlua{%
  local p = kpse.find_file("kld.cls", "tex") or "./kld.cls"
  tex.sprint(-2, p:match("^(.*)/[^/]*$") or ".")}}
\edef\kld@fonts{\kld@root/fonts}

\RequirePackage[margin=2.5cm]{geometry}
\RequirePackage{fontspec}

% --- Fonts (files live in <repo>/fonts/). Adjust the file-name patterns to
% --- match the real files. Falls back to Latin Modern until they exist.
\IfFileExists{\kld@fonts/Ortica-Regular.otf}{%
  \defaultfontfeatures{Path=\kld@fonts/, Extension=.otf}
  \setmainfont{Ortica}[
    UprightFont    = *-Regular,
    BoldFont       = *-Bold,
    ItalicFont     = *-Italic,
    BoldItalicFont = *-BoldItalic]
  \setsansfont{Geist}[
    UprightFont = *-Regular,
    BoldFont    = *-Bold]
  \setmonofont{GeistMono}[
    UprightFont = *-Regular,
    BoldFont    = *-Bold,
    Scale       = MatchLowercase]
}{%
  \ClassWarning{kld}{Fonts not found in \kld@fonts; using Latin Modern}%
}

\RequirePackage[hidelinks]{hyperref}

% TODO: headings, headers/footers, callout and code environments.

\endinput
