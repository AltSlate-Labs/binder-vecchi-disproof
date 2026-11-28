# Refined Hodge–Poincaré Polynomials of Matroids Are Not Log-Concave

**Conjecture 1.5 of Binder–Vecchi ([arXiv:2609.15946](https://arxiv.org/abs/2609.15946)) fails for every $i \ge 1$ too** (the $i = 0$ case is due to Bérczi–Coron–Eur–Li, [arXiv:2610.17135](https://arxiv.org/abs/2610.17135))  
Dushyant Rajput · AltSlate Labs LLP

<p>
  <a href="paper.pdf"><img alt="Paper (PDF)" src="https://img.shields.io/badge/paper-PDF-b5341f?style=flat-square"></a>
  <img alt="Built with Typst" src="https://img.shields.io/badge/built%20with-Typst-157a86?style=flat-square">
  <img alt="Result" src="https://img.shields.io/badge/BV26%20Conj.%201.5-disproved%20(all%20i%20%E2%89%A5%200)-b5341f?style=flat-square">
  <img alt="Verification" src="https://img.shields.io/badge/exact%20Koszul%20verifier-~2s%20pure%20Python-2e7d32?style=flat-square">
</p>

**Intuitive explainer:** <https://altslate-labs.github.io/binder-vecchi-disproof/>  
**Companion result:** [b-parking magic-positivity disproof](https://github.com/AltSlate-Labs/b-parking-magic-disproof)

<p align="center"><img src="docs/card.png" alt="Result summary card" width="760"></p>

> **Correction (2026-11-28).** An earlier draft stated a wrong closed form for $\underline{\mathsf{H}}^i_{\mathsf{U}_{2,m}}$ and hence a single $i \ge 1$ limit in Theorem 2. The correct limit depends on $i$: $x\,[\,Q_{\mathsf{M}}(x,0) + \tfrac{i}{i+1}\,\underline{\mathsf{H}}^0_{\mathsf{M}\oplus\mathsf{U}_{1,1}}(x)\,]$. Theorems 1 and 3 are unchanged; at rank 9, every $i \ge 1$ fails from $q = 109$ (not $101$). The paper, arXiv source, verifier and explainer are all corrected. Thanks to an external review for catching this.

## Summary

Binder and Vecchi conjectured ([arXiv:2609.15946](https://arxiv.org/abs/2609.15946), Conjecture 1.5) that for every loopless matroid $\mathsf{M}$ of rank $r$ on $[n]$ and every $0 \le i \le n - r$, the $i$-th refined Hodge–Poincaré polynomial $\underline{\mathsf{H}}^i_{\mathsf{M}}(x)$ of the singular cohomology ring $H^\bullet(X_{\underline{\Sigma}_{\mathsf{M}}})$ has only real zeros.

Building on the $i = 0$ Chow-polynomial disproof of Bérczi, Coron, Eur, and Li ([arXiv:2610.17135](https://arxiv.org/abs/2610.17135)) and Binder's structural theory of matroid singular cohomology ([arXiv:2412.05732](https://arxiv.org/abs/2412.05732)), we disprove Conjecture 1.5 for **every $i \ge 0$**—showing failure already at the level of **log-concavity**—both for connected loopless matroids and for **simple** matroids:

- **Theorem 1 (Connected loopless matroids, every rank $r \ge 7$, all $i \ge 0$):** For every $r \ge 7$ and $I \ge 0$, parallel extensions $\mathsf{Y}_{r,q}^{(p)}$ of the truncated affine Klein matroid $\mathsf{Y}_{r,q} = \operatorname{Tr}_r(\mathsf{M}_q \oplus \mathsf{M}_q \oplus \mathsf{U}_{1,1}^{\oplus(r-6)})$ yield a single connected loopless matroid of rank $r$ whose refined Hodge–Poincaré polynomial fails log-concavity simultaneously for all $0 \le i \le I$.
- **Theorem 2 (Exact direct-sum and $\mathsf{M} \oplus \mathsf{U}_{2,m}$ formulas):** Derives an exact recursive formula for $\operatorname{HPoin}(X_{\underline{\Sigma}_{\mathsf{M}_1 \oplus \mathsf{M}_2}})$ from Binder's building-set blow-up theorem and specializes it to $\mathsf{M} \oplus \mathsf{U}_{2,m}$, expressing the $m \to \infty$ normalized limits of $\underline{\mathsf{H}}^i_{\mathsf{M} \oplus \mathsf{U}_{2,m}}(x)$ for every $i \ge 0$ purely in terms of the Chow polynomials of $\mathsf{M} \oplus \mathsf{U}_{1,1}$ and $\mathsf{M} \oplus \mathsf{U}_{1,1}^{\oplus 2}$.
- **Theorem 3 (Simple matroids, every rank $r \ge 9$, all $i \ge 0$):** For every $r \ge 9$ and $I \ge 0$, the **simple** matroid $\mathsf{Y}_{r-2,q} \oplus \mathsf{U}_{2,m}$ fails log-concavity simultaneously for all $0 \le i \le I$ for large $q$ and $m$ (explicitly at $r = 9$ for $q \ge 113$, and already for all $1 \le i \le I$ at $q \ge 109$).

## Verify Locally

```bash
python3 verify_formulas.py
```

Zero external dependencies; runs in ~2 seconds using exact rational Koszul homology and exact flag $f$-vector arithmetic.

## Independent checks

```bash
python3 independent_checks.py   # a few minutes, pure Python
```

A second script, written separately from the verifier. It tests Theorem 2's general direct-sum recursion against Koszul homology on further small matroids (including non-uniform summands), tests the corrected $i \ge 1$ limit numerically, and checks the flag counts and the $q \ge 97$ threshold against Bérczi–Coron–Eur–Li.

**Not machine-checked:** the reading of Binder's Theorem 9.2 as a typo (supported by his Theorem 8.2 and by the Koszul computations, but not confirmed by the author), and Remark 1, which is a sketch.

## Files

```
paper.typ / paper.pdf                paper source & compiled PDF (typst compile paper.typ)
refs.bib                             bibliography
verify_formulas.py                   self-contained exact Koszul & flag f-vector verifier
arxiv/                               LaTeX source for arXiv (main.tex, main.bbl, refs.bib, main.pdf)
binder-vecchi-disproof-arxiv.tar.gz  ready-to-upload arXiv tarball
ARXIV_SUBMISSION.md                  arXiv build & upload instructions
docs/index.html                      intuitive explainer (GitHub Pages)
```
