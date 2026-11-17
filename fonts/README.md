# Fonts

The `kld` class loads its fonts from this directory, so the notes build the
same on every machine without installing anything system-wide.

## Roles

| Role                                             | Family          | Files                                                                                             |
| ------------------------------------------------ | --------------- | ------------------------------------------------------------------------------------------------- |
| Body text, `\textbf`, `\textit`, `\textsf`       | Geist           | `Geist-Regular.ttf`, `Geist-Italic.ttf`, `Geist-Bold.ttf`, `Geist-BoldItalic.ttf`                 |
| `\emph`: the "key idea" (the only inline Ortica) | Ortica Linear   | `OrticaLinear-Regular.otf`                                                                        |
| Headings (`\section`, `\paragraph`, ...)         | Ortica Linear   | `OrticaLinear-Bold.otf`                                                                           |
| Document title (`\maketitle`)                    | Ortica Angular  | `OrticaAngular-Bold.otf`                                                                          |
| Code (`\texttt`, `\mathtt`, `verbatim`, listings) | Geist Mono     | `GeistMono-Regular.ttf`, `GeistMono-Italic.ttf`, `GeistMono-Bold.ttf`, `GeistMono-BoldItalic.ttf` |
| Math (`$...$`, equations)                        | Lete Sans Math  | `LeteSansMath.otf`, `LeteSansMath-Bold.otf`                                                       |

Ortica has no italic, so it never stands in for one: `\textit` is Geist Italic
and `\textbf` is Geist Bold, and Ortica appears inline only for `\emph`. An
italic or bold inside `\emph` or a heading keeps the Ortica face (bold gives
Ortica Bold; italic stays upright). Ortica is scaled up by about 5% so its
x-height matches Geist's. Math in headings is set bold, so it matches the
heading text.

Lete Sans Math is a sans-serif math font based on Lato. It was picked because
its weight, x-height and italic style blend with Geist; the class scales it to
Geist's x-height. Math is loaded through `unicode-math`, so use Unicode-style
commands (`\symbf`, `\symbb`, ...) or the classic ones (`\mathbf`, `\mathbb`).

The role mapping lives in the font block of `kld.cls`.

If any file listed above is missing, `kld.cls` warns and builds with Latin
Modern instead.

## Sources and licenses

All four families are published under the SIL Open Font License 1.1, which
allows redistribution as long as the license text travels with the fonts. Keep
the `OFL-*.txt` files in this directory.

| Family         | Source                                                                                                       | License file           |
| -------------- | ------------------------------------------------------------------------------------------------------------ | ---------------------- |
| Geist          | Geist download (static TTFs), https://github.com/vercel/geist-font                                           | `OFL-Geist.txt`        |
| Geist Mono     | Official `geist` npm package by Vercel, v1.9.2 (static TTFs); the Geist download does not include Geist Mono | `OFL-GeistMono.txt`    |
| Ortica         | Collletttivo, https://www.collletttivo.it/ (OTFs)                                                            | `OFL-Ortica.txt`       |
| Lete Sans Math | https://github.com/abccsss/LeteSansMath (also on CTAN as `lete-sans-math`), package version 0.63             | `OFL-LeteSansMath.txt` |

Only the static files the class uses are included. LuaLaTeX handles static
fonts reliably, whereas the variable Geist files are not used.
Ortica Linear Light was left out because nothing uses it.
