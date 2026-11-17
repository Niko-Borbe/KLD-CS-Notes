# Fonts

The `kld` class loads its fonts from this directory, so the notes build the
same on every machine without installing anything system-wide.

| Role      | Family     | Files expected here                                                              |
| --------- | ---------- | -------------------------------------------------------------------------------- |
| Body text | Ortica     | `Ortica-Regular.otf`, `Ortica-Bold.otf`, `Ortica-Italic.otf`, `Ortica-BoldItalic.otf` |
| Sans      | Geist      | `Geist-Regular.otf`, `Geist-Bold.otf`                                            |
| Monospace | Geist Mono | `GeistMono-Regular.otf`, `GeistMono-Bold.otf`                                    |

Until `Ortica-Regular.otf` is present, the class falls back to Latin Modern and
prints a warning, so the repo still compiles without the fonts.

The file names above are what `kld.cls` currently expects. If your downloads are
named differently, rename the files or adjust the patterns in `kld.cls`.

## Licenses

Check each family's license before committing the font files to a public repo.
Geist and Geist Mono are published under the SIL Open Font License; check
Ortica's license yourself.
