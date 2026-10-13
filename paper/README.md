# Manuscript

`fin02_blind.tex` builds with `make paper` (pdflatex + bibtex). Figures come
from `../figures`, tables and the author list from `../tables`, all generated
by `scripts/run_all.py`.

The draft uses
`copernicus-lite.sty` on the standard article class (an old `copernicus.cls`
hangs on `\cite` with current TeX Live). Before submission switch
the first line to the current official Copernicus LaTeX package
(`\documentclass[amt, manuscript]{copernicus}`); the author/affiliation and
section macros are already in Copernicus syntax.

Items needing co-author input are marked in red with `\todo{...}`.
The bibliography was compiled from memory for this draft; please check every
entry (author lists, pages, DOIs) before submission.
