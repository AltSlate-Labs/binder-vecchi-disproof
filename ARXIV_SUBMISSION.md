# arXiv Submission — Disproof of Binder–Vecchi Conjecture 1.5

The self-contained LaTeX source lives in `arxiv/`. The ready-to-upload bundle is
`binder-vecchi-disproof-arxiv.tar.gz` at the repo root.

## What's in the bundle
```
main.tex     # self-contained article (article class; geometry, amsmath, amssymb, amsthm, booktabs, natbib, hyperref)
main.bbl     # pre-built bibliography (so arXiv need not run bibtex)
refs.bib     # bib source (for reference / re-builds)
```

## Build locally
```bash
cd arxiv
pdflatex main && bibtex main && pdflatex main && pdflatex main
```

## Rebuild the tarball
```bash
cd arxiv && tar czf ../binder-vecchi-disproof-arxiv.tar.gz main.tex main.bbl refs.bib
```

## Upload metadata
- **Primary category:** `math.CO` (Combinatorics)
- **Optional cross-list:** `math.AG` (Algebraic Geometry)
- **Comments:** 9 pages; disproves Conjecture 1.5 of arXiv:2609.15946 for every i >= 0 (connected loopless matroids of every rank r >= 7, and simple matroids of every rank r >= 9). Accompanying exact verification script available at https://github.com/AltSlate-Labs/binder-vecchi-disproof.
