// Disproof of Binder–Vecchi Conjecture 1.5 (arXiv:2609.15946) for every i >= 0.
// Compile: typst compile paper.typ
// Exact verifier: verify_formulas.py (pure Python, no dependencies, ~2 s).
#import "@preview/arkheion:0.1.0": arkheion

#show: arkheion.with(
  title: "Refined Hodge–Poincaré Polynomials of Matroids Are Not Log-Concave",
  authors: (
    (name: "Dushyant Rajput", email: "dushyant@altslate.com", affiliation: "AltSlate Labs LLP"),
  ),
  abstract: [
    Binder and Vecchi (arXiv:2609.15946, Conjecture 1.5) conjectured that for every loopless matroid
    $sans(M)$ of rank $r$ on $[n]$ and every $0 <= i <= n - r$, the $i$-th refined Hodge–Poincaré polynomial
    $underline(sans(H))^i_sans(M)(x)$ of the singular cohomology ring $H^bullet(X_(underline(Sigma)_sans(M)))$
    has only real zeros. Recently, Bérczi, Coron, Eur, and Li (arXiv:2610.17135) disproved the $i = 0$ case
    (the Chow polynomial) by constructing matroids whose Chow polynomials fail log-concavity from the minimal
    possible rank $r = 7$. We disprove Conjecture 1.5 for every $i >= 0$—and in fact show that
    $underline(sans(H))^i_sans(M)(x)$ fails log-concavity for every $i >= 0$, both for connected loopless
    matroids and for simple matroids. First, combining Binder's parallel-extension factorization
    $"HPoin"(X_(underline(Sigma)_sans(M))) = (1 + w x)^p "HPoin"(X_(underline(Sigma)_(sans(M)^s)))$ with
    truncations $sans(Y)_(r, q) = "Tr"_r (sans(M)_q plus.o sans(M)_q plus.o sans(U)_(1, 1)^(plus.o (r - 6)))$
    of the affine Klein family $sans(M)_q$, we obtain for every rank $r >= 7$ and every $I >= 0$ a single
    connected loopless matroid of rank $r$ whose refined Hodge–Poincaré polynomial fails log-concavity
    simultaneously for all $0 <= i <= I$. Second, to show that the failure is not merely an artifact of parallel
    elements, we derive an exact recursive formula for $"HPoin"(X_(underline(Sigma)_(sans(M)_1 plus.o sans(M)_2)))$
    from Binder's building-set blow-up theorem and specialize it to $sans(M) plus.o sans(U)_(2, m)$.
    Its $m -> oo$ asymptotics express the normalized limit of $underline(sans(H))^i_(sans(M) plus.o sans(U)_(2, m))(x)$
    for every $i >= 0$ purely in terms of the Chow polynomials of $sans(M) plus.o sans(U)_(1, 1)$ and
    $sans(M) plus.o sans(U)_(1, 1)^(plus.o 2)$. Applying this mechanism yields simple matroids of
    every rank $r >= 9$ (starting explicitly with $sans(Y)_(7, 113) plus.o sans(U)_(2, m)$) that fail
    log-concavity simultaneously for all $0 <= i <= I$.
  ],
  keywords: ("matroids", "Bergman fan", "singular cohomology", "Hodge–Poincaré polynomial", "Chow polynomial", "log-concavity", "real-rootedness"),
  date: "November 2026",
)

#show table: set par(justify: false)

#let thm(label-text, body) = block(
  width: 100%,
  inset: (left: 8pt, top: 4pt, bottom: 4pt),
  stroke: (left: 1.5pt + luma(120)),
  [
    *#label-text.* #emph(body)
  ]
)

#let proof(body) = block(
  width: 100%,
  inset: (top: 2pt, bottom: 4pt),
  [
    _Proof._ #body #h(1fr) $square$
  ]
)

= Introduction <sec-intro>

For a loopless matroid $sans(M)$ of rank $r >= 1$ on the ground set $[n] = {1, dots, n}$, let
$underline(Sigma)_sans(M) subset.eq N_(underline(sans(M)), RR) = RR^n \/ RR bold(1)_([n])$ denote the
Bergman fan of $sans(M)$ (associated with the maximal building set on the lattice of flats $cal(L)(sans(M))$),
and let $X_(underline(Sigma)_sans(M))$ be the corresponding smooth quasi-projective toric variety over $CC$
@fy2004 @ahk2018. The _Chow ring_ $A^bullet(sans(M))$ of $sans(M)$ embeds via the cycle class map into the
even-degree singular cohomology of $X_(underline(Sigma)_sans(M))$, and its Hilbert–Poincaré series is the
_Chow polynomial_ $underline(sans(H))_sans(M)(x) = sum_(j=0)^(r-1) dim_QQ A^j(sans(M)) x^j$ @fmsv2024.

Binder @binder2026matroid initiated the study of the full _singular cohomology ring_
$H^bullet(X_(underline(Sigma)_sans(M)); QQ)$, presenting it via Franz's theorem @franz2021 as the Koszul
homology $H_bullet(K(QQ[underline(Sigma)_sans(M)]))$ of the Stanley–Reisner ring $QQ[underline(Sigma)_sans(M)]$
over $"Sym"(N_(underline(sans(M)), QQ)^or)$. Its mixed Hodge structure carries a weight filtration whose
associated graded pieces satisfy
$ "Gr"_(2 j)^W H^(2 j - i)(X_(underline(Sigma)_sans(M)); QQ) tilde.equiv H_i (K(QQ[underline(Sigma)_sans(M)]))_j $
and vanish outside $0 <= i <= n - r$ (@binder2026matroid, Theorem 6.6). Binder and Vecchi @bv2026aug encode
these Hodge numbers in the _refined Hodge–Poincaré polynomials_
$ underline(sans(H))^i_sans(M)(x) := sum_j dim_QQ H_i (K(QQ[underline(Sigma)_sans(M)]))_j dot x^(j - i) quad (0 <= i <= n - r), $
so that $underline(sans(H))^0_sans(M)(x) = underline(sans(H))_sans(M)(x)$ recovers the Chow polynomial, and
the two-variable Hodge–Poincaré polynomial of @binder2026matroid is
$ "HPoin"(X_(underline(Sigma)_sans(M)); x, w) := sum_(i, j) dim_QQ "Gr"_(2 j)^W H^(2 j - i)(X_(underline(Sigma)_sans(M))) w^i x^j = sum_(i=0)^(n - r) (w x)^i underline(sans(H))^i_sans(M)(x). $

Extending Brändén and Vecchi's real-rootedness theorem for Chow polynomials of uniform matroids
@bv2026uniform, Binder and Vecchi proved that $underline(sans(H))^i_(sans(U)_(r, n))(x)$ is real-rooted for
all $1 <= r <= n$ and all $0 <= i <= n - r$ (@bv2026aug, Theorem 1.4, settling @binder2026uniform, Conjecture
5.8), and proposed the following general conjecture (@bv2026aug, Conjecture 1.5):

#thm("Conjecture (Binder–Vecchi, Conjecture 1.5)")[
  For every loopless matroid $sans(M)$ of rank $r$ on the ground set $[n]$ and for every $0 <= i <= n - r$,
  the refined Hodge–Poincaré polynomial $underline(sans(H))^i_sans(M)(x)$ has only real zeros.
]

Since a polynomial with nonnegative coefficients and only real zeros is log-concave by Newton's inequalities,
a failure of log-concavity immediately refutes real-rootedness. For $i = 0$, the real-rootedness of Chow
polynomials was recently disproved by Bérczi, Coron, Eur, and Li @bcel2026, who constructed explicit
families of matroids whose Chow polynomials fail log-concavity starting at the minimal possible rank $r = 7$
(every matroid of rank at most $6$ has a real-rooted Chow polynomial @cfl2026gal).

In this note, we show that Conjecture 1.5 fails for *every* $i >= 0$—already at the level of
log-concavity—both for connected loopless matroids (starting at rank $r = 7$, the smallest rank possible for $i = 0$) and when restricted
to *simple* matroids (starting at rank $r = 9$).

#thm("Theorem 1 (Connected loopless matroids, every rank r ≥ 7 and all i ≥ 0)")[
  For every integer $r >= 7$ and every integer $I >= 0$, there exists a connected loopless matroid $sans(M)$
  of rank $r$ such that the refined Hodge–Poincaré polynomial $underline(sans(H))^i_sans(M)(x)$ fails
  log-concavity (and hence is not real-rooted) simultaneously for all $0 <= i <= I$.
]

Because Theorem 1 relies on parallel extensions of a simple base matroid, it is natural to ask whether
Conjecture 1.5 can be rescued for $i >= 1$ by restricting to *simple* matroids (no parallel elements). To
answer this in the negative, we establish an exact direct-sum recursion for the Hodge–Poincaré polynomial of
a Bergman fan and apply it to $sans(M) plus.o sans(U)_(2, m)$.

#thm("Theorem 2 (Exact direct-sum and M ⊕ U_{2, m} formulas)")[
  Let $sans(M)_1, sans(M)_2$ be loopless matroids on ground sets $E_1, E_2$. Writing
  $P(sans(M)) := "HPoin"(X_(underline(Sigma)_sans(M)); x, w)$ (with $P(sans(U)_(0, 0)) = 1$), we have
  $ P(sans(M)_1 plus.o sans(M)_2) = (1 + x) P(sans(M)_1) P(sans(M)_2) + x sum_(emptyset < F_1 <= E_1 \ emptyset < F_2 <= E_2 \ (F_1, F_2) != (E_1, E_2)) P(sans(M)_1|_(F_1)) P(sans(M)_2|_(F_2)) P((sans(M)_1 \/ F_1) plus.o (sans(M)_2 \/ F_2)). $
  In particular, for any loopless matroid $sans(M)$ on $E$ and every $m >= 2$,
  $ P(sans(M) plus.o sans(U)_(2, m)) = P(sans(U)_(2, m)) P(sans(M) plus.o sans(U)_(1, 1)) + m x (1 + w x)^(m - 2) Q_sans(M)(x, w), $
  where $Q_sans(M)(x, w) := P(sans(M)) + sum_(emptyset < F < E) P(sans(M)|_F) P((sans(M) \/ F) plus.o sans(U)_(1, 1))$.
  Consequently, the $m -> oo$ limits of the refined Hodge–Poincaré polynomials depend solely on Chow polynomials:
  $ lim_(m -> oo) 1 / m underline(sans(H))^0_(sans(M) plus.o sans(U)_(2, m))(x) = x Q_sans(M)(x, 0) = 1 / 2 (underline(sans(H))^0_(sans(M) plus.o sans(U)_(1, 1)^(plus.o 2))(x) - (1 + x) underline(sans(H))^0_(sans(M) plus.o sans(U)_(1, 1))(x)), $
  and, for every $i >= 1$,
  $ lim_(m -> oo) (i!) / (m^(i + 1)) underline(sans(H))^i_(sans(M) plus.o sans(U)_(2, m))(x) = x L^((i))_sans(M)(x) = 1 / 2 (underline(sans(H))^0_(sans(M) plus.o sans(U)_(1, 1)^(plus.o 2))(x) - (1 - (i - 1) / (i + 1) x) underline(sans(H))^0_(sans(M) plus.o sans(U)_(1, 1))(x)), $
  where $L^((i))_sans(M)(x) := Q_sans(M)(x, 0) + i / (i + 1) underline(sans(H))^0_(sans(M) plus.o sans(U)_(1, 1))(x) = 1 / (i + 1) Q_sans(M)(x, 0) + i / (i + 1) L_sans(M)(x)$,
  and $L_sans(M)(x) := underline(sans(H))^0_(sans(M) plus.o sans(U)_(1, 1))(x) + Q_sans(M)(x, 0)$ is the coefficientwise limit of $L^((i))_sans(M)$ as $i -> oo$.
]

#thm("Theorem 3 (Simple matroids, every rank r ≥ 9 and all i ≥ 0)")[
  For every integer $r >= 9$ and every integer $I >= 0$, there exists a simple loopless matroid $sans(N)$ of
  rank $r$ such that $underline(sans(H))^i_sans(N)(x)$ fails log-concavity (and hence is not real-rooted)
  simultaneously for all $0 <= i <= I$. Explicitly, for $r = 9$ and any odd prime power $q >= 113$, the
  simple matroid $sans(Y)_(7, q) plus.o sans(U)_(2, m)$ has this property for all sufficiently large $m$
  (and $q >= 109$ already breaks log-concavity for all $1 <= i <= I$).
]

The exact identities of Lemma 1 and Theorem 2 are checked on small cases, and every finite-field threshold
in Theorem 3 is recomputed, by exact rational Koszul homology and exact flag $f$-vector arithmetic in the accompanying
dependency-free Python script `verify_formulas.py` (runtime under 2 seconds), available at
#link("https://github.com/AltSlate-Labs/binder-vecchi-disproof")[`https://github.com/AltSlate-Labs/binder-vecchi-disproof`].

= Parallel Extensions and Proof of Theorem 1 <sec-parallel>

We first recall how parallel elements act on the singular cohomology ring of a Bergman fan (@binder2026matroid,
Proposition 3.6). For any loopless matroid $sans(M)_0$ on $[n]$ of rank $r$ and any integer $p >= 0$, let
$sans(M)_0^((p))$ be the loopless matroid on $[n + p]$ obtained by adjoining $p$ elements $n + 1, dots, n + p$
parallel to a fixed element $1 in [n]$. Note that $sans(M)_0^((p))$ has the same rank $r$ as $sans(M)_0$, and
is connected whenever $sans(M)_0$ is connected.

#thm("Lemma 1 (Parallel-extension factorization)")[
  For every loopless matroid $sans(M)_0$ and every $p >= 0$, there is an isomorphism of smooth toric varieties
  $X_(underline(Sigma)_(sans(M)_0^((p)))) tilde.equiv X_(underline(Sigma)_(sans(M)_0)) times (CC^*)^p$, and hence
  $ "HPoin"(X_(underline(Sigma)_(sans(M)_0^((p)))); x, w) = (1 + w x)^p "HPoin"(X_(underline(Sigma)_(sans(M)_0)); x, w). $
  Equivalently, for every $0 <= i <= n + p - r$,
  $ underline(sans(H))^i_(sans(M)_0^((p)))(x) = sum_(t=0)^(min(i, p)) binom(p, t) underline(sans(H))^(i - t)_(sans(M)_0)(x). $
]

#proof[
  The map $F mapsto tilde(F)$ (adjoining ${n + 1, dots, n + p}$ if and only if $1 in F$) is a poset
  isomorphism $cal(L)(sans(M)_0) tilde.equiv cal(L)(sans(M)_0^((p)))$. Define $ZZ$-linear maps
  $iota : ZZ^n -> ZZ^(n + p)$ by $iota(e_1) = e_1 + sum_(s=1)^p e_(n + s)$ and $iota(e_a) = e_a$ ($2 <= a <= n$),
  and $pi : ZZ^(n + p) -> ZZ^n$ by $pi(e_a) = e_a$ ($1 <= a <= n$) and $pi(e_(n + s)) = 0$ ($1 <= s <= p$).
  Since $iota(bold(1)_([n])) = bold(1)_([n + p])$ and $pi(bold(1)_([n + p])) = bold(1)_([n])$, they descend to
  $overline(iota) : N_(underline(sans(M)_0)) -> N_(underline(sans(M)_0^((p))))$ and
  $overline(pi) : N_(underline(sans(M)_0^((p)))) -> N_(underline(sans(M)_0))$ satisfying
  $overline(pi) compose overline(iota) = "id"$, yielding a split $ZZ$-lattice decomposition
  $N_(underline(sans(M)_0^((p)))) = overline(iota)(N_(underline(sans(M)_0))) plus.o plus.o.big_(s=1)^p ZZ overline(e)_(n + s) tilde.equiv N_(underline(sans(M)_0)) plus.o ZZ^p$.
  For every proper nonempty flat $F in cal(L)(sans(M)_0)$, one checks immediately that
  $overline(iota)(overline(e)_F) = overline(e)_(tilde(F))$, so
  $underline(Sigma)_(sans(M)_0^((p))) = underline(Sigma)_(sans(M)_0) times {0}$ as unimodular fans in
  $N_(underline(sans(M)_0), RR) plus.o RR^p$. By functoriality of toric varieties for product fans
  (@cls2011, Proposition 3.1.14),
  $X_(underline(Sigma)_(sans(M)_0^((p)))) tilde.equiv X_(underline(Sigma)_(sans(M)_0)) times (CC^*)^p$.
  Since $H^1(CC^*; QQ) tilde.equiv QQ$ is pure of weight $2$ (contributing $w x$ to $"HPoin"$), the Künneth
  formula yields $"HPoin"(X_(underline(Sigma)_(sans(M)_0^((p))))) = (1 + w x)^p "HPoin"(X_(underline(Sigma)_(sans(M)_0)))$,
  recovering @binder2026matroid, Proposition 3.6. Extracting the coefficient of $(w x)^i$ gives the displayed
  binomial identity.
]

#thm("Corollary 1 (Asymptotic transfer of non-log-concavity)")[
  If $sans(M)_0$ is a loopless matroid whose Chow polynomial $underline(sans(H))^0_(sans(M)_0)(x)$ is not
  log-concave, then for every fixed integer $I >= 0$ and all sufficiently large $p$, the polynomial
  $underline(sans(H))^i_(sans(M)_0^((p)))(x)$ fails log-concavity (and hence is not real-rooted)
  simultaneously for all $0 <= i <= I$.
]

#proof[
  For each fixed $0 <= i <= I$, dividing Lemma 1 by $binom(p, i)$ gives
  $ binom(p, i)^(-1) underline(sans(H))^i_(sans(M)_0^((p)))(x) = underline(sans(H))^0_(sans(M)_0)(x) + sum_(t=0)^(i - 1) binom(p, t) / binom(p, i) underline(sans(H))^(i - t)_(sans(M)_0)(x) ->_(p -> oo) underline(sans(H))^0_(sans(M)_0)(x) $
  coefficientwise, because $binom(p, t) \/ binom(p, i) = O(p^(t - i)) -> 0$ for $t < i$. Since
  $underline(sans(H))^0_(sans(M)_0)(x)$ has some interior index $m$ with $c_m^2 < c_(m - 1) c_(m + 1)$, this
  strict inequality persists for $underline(sans(H))^i_(sans(M)_0^((p)))(x)$ for all sufficiently large $p$,
  and taking the maximum threshold over $0 <= i <= I$ yields simultaneous failure.
]

To produce connected base matroids $sans(M)_0$ of *every* rank $r >= 7$, we use the rank-$4$ affine Klein
family $sans(M)_q$ of Bérczi, Coron, Eur, and Li (@bcel2026, Section 4.1), defined for every odd prime power
$q$. By @bcel2026, Corollary 4.11 (with $m = (q^2 + 1) \/ 2$ and $N_1 = q^4$,
$N_2 = q^3 (q^3 + q^2 + q + 1)$, $N_3 = q^2 (q^2 + 1)(q^2 + q + 1)$), the flag $f$-vector
$alpha_(sans(M)_q)(S)$ of $sans(M)_q$ has the following exact asymptotic degrees in $q$ as $q -> oo$:
$ alpha_(sans(M)_q)(emptyset) = 1, quad alpha_(sans(M)_q)({1}) = Theta(q^4), quad alpha_(sans(M)_q)({2}) = Theta(q^6), quad alpha_(sans(M)_q)({1, 2}) = Theta(q^7), $
$ alpha_(sans(M)_q)({3}) = 1 / 8 q^8 + O(q^7), quad alpha_(sans(M)_q)({1, 3}) = 3 / 8 q^8 + O(q^7), quad alpha_(sans(M)_q)({2, 3}) = 7 / 8 q^8 + O(q^7), $
$ alpha_(sans(M)_q)({1, 2, 3}) = q^9 + O(q^8). $

For every integer $r >= 7$ and every odd prime power $q$, define the rank-$r$ matroid
$ sans(Y)_(r, q) := "Tr"_r (sans(M)_q plus.o sans(M)_q plus.o sans(U)_(1, 1)^(plus.o (r - 6))), $
obtained by truncating the rank-$(r + 2)$ simple matroid $sans(M)_q plus.o sans(M)_q plus.o sans(U)_(1, 1)^(plus.o (r - 6))$
twice to rank $r$. At $r = 7$, this is precisely the 3-connected matroid of @bcel2026, Theorem C(1).

#thm("Lemma 2 (Connected simple non-log-concave matroids in every rank r ≥ 7)")[
  For every integer $r >= 7$ and every odd prime power $q$, the matroid $sans(Y)_(r, q)$ is simple and
  connected of rank $r$. Moreover, writing $underline(sans(H))^0_(sans(Y)_(r, q))(x) = sum_(j=0)^(r - 1) H_j x^j$,
  we have $H_2^2 \/ (H_1 H_3) = O(q^(-2)) -> 0$ as $q -> oo$. In particular, for every $r >= 7$ and all
  sufficiently large odd prime powers $q$, the Chow polynomial $underline(sans(H))^0_(sans(Y)_(r, q))(x)$ is
  not log-concave.
]

#proof[
  Let $sans(N) := sans(M)_q plus.o sans(M)_q plus.o sans(U)_(1, 1)^(plus.o (r - 6))$, which is
  simple of rank $r + 2 >= 9$. Truncating any simple matroid of rank $R >= 4$ to rank $r >= 3$ preserves all
  flats of rank $< r$, so $sans(Y)_(r, q) = "Tr"_r(sans(N))$ is simple of rank $r$. Moreover, any nontrivial
  truncation $sans(T) = "Tr"_r(sans(N))$ ($1 <= r < "rk"(sans(N))$) of a loopless matroid $sans(N)$ is
  connected: if $E = A union.sq B$ were a separation with $A, B != emptyset$, then
  $"rk"_sans(T)(A) + "rk"_sans(T)(B) = r$ with $"rk"_sans(T)(A), "rk"_sans(T)(B) >= 1$, forcing both to be
  strictly less than $r$; hence $"rk"_sans(N)(A) = "rk"_sans(T)(A)$ and $"rk"_sans(N)(B) = "rk"_sans(T)(B)$,
  contradicting $"rk"_sans(N)(A) + "rk"_sans(N)(B) >= "rk"_sans(N)(E) > r$.

  By @fmsv2024, Proposition 3.6 (see also @bcel2026, Equation (6)), the Chow polynomial of any rank-$r$
  matroid $sans(P)$ is
  $ underline(sans(H))^0_sans(P)(x) = sum_(S subset.eq [r - 1]) alpha_sans(P)(S) (product_(t=1)^(|S|) x [d_t - 1]_x) [d_(|S| + 1)]_x, $
  where for $S = {s_1 < dots < s_k}$ we set $s_0 = 0$, $s_(k + 1) = r$, $d_t = s_t - s_(t - 1)$, and
  $[d]_x = 1 + x + dots + x^(d - 1)$ (with $[0]_x = 0$). In particular, every chain $S$ contributing to
  $[x^j] underline(sans(H))^0_sans(P)(x)$ has length $|S| <= j$ and strictly positive gaps $d_t >= 2$ for
  $1 <= t <= |S|$.

  For $sans(P) = sans(Y)_(r, q)$, the proper flats of $sans(Y)_(r, q)$ are precisely the flats of $sans(N)$ of
  rank at most $r - 1$. A chain $C$ of length $k$ in $cal(L)(sans(Y)_(r, q))$ projects to chains of distinct
  proper flats of lengths $<= k$ in each $sans(M)_q$ factor, together with a multichain in the fixed Boolean
  lattice $B_(r - 6)$ (whose size depends only on $r$, not on $q$). From the $q$-degrees of
  $alpha_(sans(M)_q)$ recorded above:
  - Every proper chain of length $<= 2$ in $cal(L)(sans(M)_q)$ has count $O(q^8)$. Hence every chain
    contributing to $H_1$ or $H_2$ has count $O(q^8 dot q^8) = O(q^16)$, so $H_1 = O(q^16)$ and
    $H_2 = O(q^16)$.
  - For $H_1$: the single-element chain $S = {6} subset.eq [r - 1]$ (valid since $r >= 7$) has $d_1 = 6 >= 2$,
    so $H_1 >= alpha_(sans(Y)_(r, q))({6}) >= alpha_(sans(M)_q)({3})^2 = 1 / 64 q^16 + O(q^15)$.
  - For $H_3$: the length-$3$ chain $S = {2, 4, 6} subset.eq [r - 1]$ has gaps $d_1 = d_2 = d_3 = 2$ and
    $d_4 = r - 6 >= 1$, so its weight contributes $+1$ to $[x^3]$. Counting diagonal chains
    $(F_1, G_1, emptyset) < (F_2, G_2, emptyset) < (F_3, G_3, emptyset)$ with $"rk"(F_t) = "rk"(G_t) = t$ gives
    $H_3 >= alpha_(sans(Y)_(r, q))({2, 4, 6}) >= alpha_(sans(M)_q)({1, 2, 3})^2 = q^18 + O(q^17)$.

  Consequently, $H_2^2 \/ (H_1 H_3) = O(q^32 \/ (q^16 dot q^18)) = O(q^(-2)) -> 0$ as $q -> oo$.
]

#proof[*(Proof of Theorem 1.)*
  Given $r >= 7$ and $I >= 0$, choose an odd prime power $q$ large enough that $underline(sans(H))^0_(sans(Y)_(r, q))(x)$
  is not log-concave (Lemma 2). Applying Corollary 1 to $sans(M)_0 = sans(Y)_(r, q)$, the connected rank-$r$
  loopless matroid $sans(Y)_(r, q)^((p))$ fails log-concavity of $underline(sans(H))^i(x)$ simultaneously for
  all $0 <= i <= I$ for all sufficiently large $p$.
]

= Exact Direct-Sum Formula and Proof of Theorem 2 <sec-directsum>

To prove that non-log-concavity persists for *simple* matroids, we compute the Hodge–Poincaré polynomial of
a direct sum $sans(M)_1 plus.o sans(M)_2$ via building-set blow-ups @binder2026matroid. Recall that a
_building set_ $cal(G) subset.eq cal(L)(sans(M)) without {emptyset}$ containing $E = [n]$ defines a
unimodular Bergman fan $underline(Sigma)_(sans(M), cal(G))$, with the maximal building set
$cal(G)_max = cal(L)(sans(M)) without {emptyset}$ recovering $underline(Sigma)_sans(M)$. When two building
sets $cal(G) subset cal(H) = cal(G) union {Z}$ differ by a single flat $Z$ with factors
${F_1, dots, F_s} = max cal(G)_(<= Z)$, the toric variety $X_(underline(Sigma)_(sans(M), cal(H)))$ is the
blow-up of $X_(underline(Sigma)_(sans(M), cal(G)))$ along the torus-invariant subvariety $V(tau)$ of the
$s$-dimensional cone $tau = "cone"(rho_(F_1), dots, rho_(F_s))$. By @binder2026matroid, Theorem 9.2 and
Corollary A.10 (the quasi-isomorphism
$K_bullet(QQ[Sigma]) plus.o plus.o.big_(k=1)^(s - 1) x_(rho_tau)^k K_bullet(QQ["St"(tau)]) attach(->, t: tilde) K_bullet(QQ[Sigma^*(tau)])$),
each blow-up adds $sum_(k=1)^(s - 1) x^k = (x - x^s) \/ (1 - x)$ times the product Hodge–Poincaré polynomial
of the star (the statement of @binder2026matroid, Theorem 9.2 has numerator $1 - x^s$, which we believe is a
typographical slip for $x - x^s$: its proof via Corollary A.10 yields $(x - x^s) \/ (1 - x)$,
which equals $x$ when $s = 2$; this agrees with the factor $(x - x^i) \/ (1 - x)$ in @binder2026matroid,
Theorem 8.2, and with direct Koszul computation, where the factor $1 + x$ already fails for
$sans(U)_(2, 3) plus.o sans(U)_(1, 1)$):
$ P(sans(M), cal(H)) = P(sans(M), cal(G)) + (x - x^s) / (1 - x) (product_(t=1)^s P(sans(M)|_(F_t), cal(G)_(F_t))) P(sans(M) \/ Z, cal(G)^Z). $

#proof[*(Proof of Theorem 2.)*
  Let $sans(M) = sans(M)_1 plus.o sans(M)_2$ on $E = E_1 union.sq E_2$, so
  $cal(L)(sans(M)) = cal(L)(sans(M)_1) times cal(L)(sans(M)_2)$. Consider the _product building set_
  $ cal(G)_0 := (cal(L)(sans(M)_1) without {emptyset}) union (cal(L)(sans(M)_2) without {emptyset}) union {E}. $
  Its rays are $rho_(F_1)$ ($emptyset < F_1 < E_1$), $rho_(F_2)$ ($emptyset < F_2 < E_2$), together with
  $rho_(E_1)$ and $rho_(E_2)$ (which satisfy $overline(e)_(E_1) = -overline(e)_(E_2)$ in
  $N_(underline(sans(M))) = ZZ^(E_1 union.sq E_2) \/ ZZ bold(1)_E$). Choosing $a_1 in E_1$ and $a_2 in E_2$,
  the elements ${overline(e)_t : t in E_1 without {a_1}} union {overline(e)_s : s in E_2 without {a_2}} union {overline(e)_(E_1)}$
  form a $ZZ$-basis of $N_(underline(sans(M)))$, giving a unimodular isomorphism
  $N_(underline(sans(M))) tilde.equiv N_(underline(sans(M)_1)) plus.o N_(underline(sans(M)_2)) plus.o ZZ$.
  A set of rays is $cal(G)_0$-nested if and only if its $E_1$-proper flats form a chain, its $E_2$-proper
  flats form a chain, and it contains at most one of $E_1, E_2$ (since $E_1 or E_2 = E in cal(G)_0$). Hence
  $underline(Sigma)_(sans(M), cal(G)_0) tilde.equiv underline(Sigma)_(sans(M)_1) times underline(Sigma)_(sans(M)_2) times Sigma_(PP^1)$,
  so $X_(underline(Sigma)_(sans(M), cal(G)_0)) tilde.equiv X_(underline(Sigma)_(sans(M)_1)) times X_(underline(Sigma)_(sans(M)_2)) times PP^1$
  and $P(sans(M), cal(G)_0) = (1 + x) P(sans(M)_1) P(sans(M)_2)$.

  Now order all mixed proper flats $Z = F_1 union.sq F_2$ ($emptyset < F_1 <= E_1$, $emptyset < F_2 <= E_2$,
  $Z != E$) in non-increasing order of rank $"rk"(F_1) + "rk"(F_2)$, and adjoin them one by one from
  $cal(G)_0$ to $cal(G)_max$. At the step adding $Z = F_1 union.sq F_2$ to a current set $cal(G)$:
  1. Every flat strictly above $Z$ is either $E$ or a mixed flat of strictly larger rank, hence is already in
     $cal(G)$; thus $cal(G) union {Z}$ is a building set and $cal(G)^Z = cal(G)_max(sans(M) \/ Z)$, where
     $sans(M) \/ Z = (sans(M)_1 \/ F_1) plus.o (sans(M)_2 \/ F_2)$.
  2. No mixed flat strictly below $Z$ is in $cal(G)$ yet, so $max cal(G)_(<= Z) = {F_1, F_2}$ ($s = 2$,
     blow-up factor $(x - x^2) \/ (1 - x) = x$), with $cal(G)_(F_1) = cal(G)_max(sans(M)_1|_(F_1))$ and
     $cal(G)_(F_2) = cal(G)_max(sans(M)_2|_(F_2))$.

  Summing the blow-up contributions over all mixed proper flats $Z$ proves the general direct-sum identity.

  Now set $sans(M)_1 = sans(M)$ and $sans(M)_2 = sans(U)_(2, m)$ ($m >= 2$). The nonempty flats of
  $sans(U)_(2, m)$ are the full ground set $E_2$ (1 choice, with restriction $sans(U)_(2, m)$ and empty
  contraction $sans(U)_(0, 0)$) and the $m$ singletons ${e}$ (with restriction $sans(U)_(1, 1)$ and
  contraction $sans(U)_(1, m - 1)$). Grouping the mixed proper flats accordingly:
  - The base term $(1 + x) P(sans(M)) P(sans(U)_(2, m))$ plus the $F_2 = E_2$ terms give
    $ P(sans(U)_(2, m)) ((1 + x) P(sans(M)) + x sum_(emptyset < F < E) P(sans(M)|_F) P(sans(M) \/ F)) = P(sans(U)_(2, m)) P(sans(M) plus.o sans(U)_(1, 1)), $
    where the equality in parentheses is the general formula applied to $sans(M) plus.o sans(U)_(1, 1)$.
  - For each of the $m$ singletons $F_2 = {e}$, the contraction is
    $(sans(M) \/ F_1) plus.o sans(U)_(1, m - 1) = ((sans(M) \/ F_1) plus.o sans(U)_(1, 1))^((m - 2))$
    (and $sans(U)_(1, m - 1) = sans(U)_(1, 1)^((m - 2))$ when $F_1 = E$). By Lemma 1, every such contraction
    contributes a common factor $(1 + w x)^(m - 2)$, yielding
    $m x (1 + w x)^(m - 2) Q_sans(M)(x, w)$.

  This proves the exact $P(sans(M) plus.o sans(U)_(2, m))$ formula. Evaluating at $w = 0$ (where
  $P(sans(U)_(2, m))|_(w=0) = 1 + x$) gives
  $ underline(sans(H))^0_(sans(M) plus.o sans(U)_(2, m))(x) = (1 + x) underline(sans(H))^0_(sans(M) plus.o sans(U)_(1, 1))(x) + m x Q_sans(M)(x, 0). $
  Setting $m = 2$ (where $sans(U)_(2, 2) = sans(U)_(1, 1)^(plus.o 2)$) solves for $x Q_sans(M)(x, 0)$
  purely in terms of Chow polynomials:
  $ x Q_sans(M)(x, 0) = 1 / 2 (underline(sans(H))^0_(sans(M) plus.o sans(U)_(1, 1)^(plus.o 2))(x) - (1 + x) underline(sans(H))^0_(sans(M) plus.o sans(U)_(1, 1))(x)), $
  and adding $i / (i + 1) x underline(sans(H))^0_(sans(M) plus.o sans(U)_(1, 1))(x)$ gives the stated formula for
  $x L^((i))_sans(M)(x)$. Finally, for each fixed $i >= 1$, @bv2026aug, Lemma 6.2 gives
  $ underline(sans(H))^i_(sans(U)_(2, m))(x) = x sum_(ell=1)^(m - i - 1) (m - ell) binom(m - 2 - ell, i - 1) = x (i binom(m - 1, i + 1) + binom(m - 2, i)) = i / (i + 1) dot (m^(i + 1) / (i!)) x + O(m^i), $
  while $[(w x)^i](m x (1 + w x)^(m - 2)) = m binom(m - 2, i) x = (m^(i + 1) / (i!)) x + O(m^i)$. In the
  coefficient of $(w x)^i$ in the exact formula, every term pairing $[(w x)^s]$ of $P(sans(U)_(2, m))$ or of
  $m x (1 + w x)^(m - 2)$ with $s < i$ is $O(m^(s + 1)) = O(m^i)$. Dividing
  $underline(sans(H))^i_(sans(M) plus.o sans(U)_(2, m))(x)$ by $m^(i + 1) \/ i!$ and letting $m -> oo$
  therefore yields $x (Q_sans(M)(x, 0) + i / (i + 1) underline(sans(H))^0_(sans(M) plus.o sans(U)_(1, 1))(x)) = x L^((i))_sans(M)(x)$.
]

= Simple Matroid Counterexamples and Proof of Theorem 3 <sec-simple>

We now prove that for every $r >= 9$ (putting $r_0 := r - 2 >= 7$) and all sufficiently large odd prime powers
$q$, the simple matroid $sans(M) = sans(Y)_(r_0, q)$ has *both* $Q_sans(M)(x, 0)$ and $L_sans(M)(x)$ failing
log-concavity at index $1$.

#proof[*(Proof of Theorem 3.)*
  Fix $r >= 9$, set $r_0 := r - 2 >= 7$, and let $sans(M) := sans(Y)_(r_0, q)$ for an odd prime power $q$.
  Then $sans(N)_m := sans(M) plus.o sans(U)_(2, m)$ is a simple loopless matroid of rank $r_0 + 2 = r$
  for every $m >= 2$. Write $Q(x) := Q_sans(M)(x, 0) = sum_(j >= 0) q_j x^j$ and
  $L(x) := L_sans(M)(x) = sum_(j >= 0) ell_j x^j$. We estimate the first three coefficients of both
  polynomials as $q -> oo$:
  1. *Constant terms ($q_0, ell_0$).* Evaluating $Q_sans(M)(x, 0)$ directly from its definition at $x = 0$
     (since every Chow polynomial has constant term $1$) gives
     $ q_0 = 1 + sum_(emptyset < F < E) 1 = 1 + sum_(a=1)^(r_0 - 1) W_a(sans(M)), quad ell_0 = 1 + q_0. $
     Since $r_0 >= 7$, $W_6(sans(M)) >= alpha_(sans(M)_q)({3})^2 = 1 / 64 q^16 + O(q^15)$, so both
     $q_0$ and $ell_0$ are $Omega(q^16)$ (and in fact $Theta(q^16)$).
  2. *Linear terms ($q_1, ell_1$).* By Theorem 2, $q_1 <= ell_1 = [x^2](x L(x)) <= 1 / 2 ([x^2] underline(sans(H))^0_(sans(M) plus.o B_2) + [x^1] underline(sans(H))^0_(sans(M) plus.o B_1))$,
     where $B_d = sans(U)_(1, 1)^(plus.o d)$. Every chain in $cal(L)(sans(M)) times cal(L)(B_d)$
     contributing to $[x^1]$ or $[x^2]$ has length at most $2$, so its projections onto each $sans(M)_q$
     factor have length at most $2$ and count $O(q^8)$. Hence $q_1 <= ell_1 = O(q^16)$.
  3. *Quadratic terms ($q_2, ell_2$).* From the definitions of $L_sans(M)$ and $Q_sans(M)$, every summand has
     nonnegative coefficients, and $underline(sans(H))^0_(sans(P) plus.o sans(U)_(1, 1))(x) >= underline(sans(H))^0_sans(P)(x)$
     coefficientwise for every matroid $sans(P)$ (by Theorem 2 with $sans(M)_2 = sans(U)_(1, 1)$). Therefore,
     retaining only rank-$2$ flats $F = (F_1, G_1, emptyset)$ with $"rk"(F_1) = "rk"(G_1) = 1$ in $sans(M) = sans(Y)_(r_0, q)$
     (and noting $underline(sans(H))^0_(sans(M)|_F)(0) = 1$), we obtain
     $ ell_2 >= q_2 >= sum_(F = (F_1, G_1, emptyset) \ "rk"(F_1) = "rk"(G_1) = 1) [x^2] underline(sans(H))^0_(sans(M) \/ F)(x). $
     In the contraction $sans(M) \/ F$ (which has rank $r_0 - 2 >= 5$), every chain
     $F < (F_2, G_2, emptyset) < (F_3, G_3, emptyset)$ with $"rk"(F_t) = "rk"(G_t) = t$ ($t = 2, 3$) has rank
     set ${2, 4} subset.eq [r_0 - 3]$, gaps $d_1 = d_2 = 2$, and final gap $d_3 = r_0 - 6 >= 1$, contributing
     $+1$ to $[x^2] underline(sans(H))^0_(sans(M) \/ F)(x)$. Summing over all choices of
     $F_1 < F_2 < F_3$ and $G_1 < G_2 < G_3$ gives
     $ ell_2 >= q_2 >= alpha_(sans(M)_q)({1, 2, 3})^2 = q^18 + O(q^17). $

  Combining these three bounds yields
  $ q_1^2 / (q_0 q_2) = O(q^(-2)) -> 0, quad ell_1^2 / (ell_0 ell_2) = O(q^(-2)) -> 0 quad (q -> oo). $
  Choose an odd prime power $q$ large enough that both ratios are strictly less than $1$. By Theorem 2, for
  fixed $I >= 0$, as $m -> oo$ the normalized polynomial $m^(-1) underline(sans(H))^0_(sans(N)_m)(x)$ converges
  to $x Q(x)$ and $(i! \/ m^(i + 1)) underline(sans(H))^i_(sans(N)_m)(x)$ converges to
  $x L^((i))(x) = x (1 / (i + 1) Q(x) + i / (i + 1) L(x))$ for every $1 <= i <= I$. Since the geometric mean is
  concave, $q_1 < sqrt(q_0 q_2)$ and $ell_1 < sqrt(ell_0 ell_2)$ imply $c_1 < sqrt(c_0 c_2)$ for every convex
  combination $c = (1 - lambda) Q + lambda L$, so each $L^((i))$ also fails log-concavity at index $1$. Thus for all sufficiently large $m$, the simple rank-$r$ matroid $sans(N)_m$ violates
  log-concavity at $x^2$ (hence fails real-rootedness) simultaneously for all $0 <= i <= I$.

  For the explicit rank-$9$ thresholds, exact integer evaluation of $Q_(sans(Y)_(7, q))(x, 0)$ and
  $L_(sans(Y)_(7, q))(x)$ in `verify_formulas.py` (Table 1) shows that at $q = 113$ both
  $q_1^2 \/ (q_0 q_2) = 0.9793$ and $ell_1^2 \/ (ell_0 ell_2) = 0.9805$ are below $1$, so every $i >= 0$ fails.
  For $i >= 1$ alone the threshold is lower. At $q = 109$, $L^((1))$ and $L$ both fail at index $5$ (ratios
  $0.8810$ and $0.8343$), hence so does every $L^((i))$ with $i >= 1$, by the same convexity. At $q = 101$,
  $L^((2))$ and $L$ fail at index $5$ (ratios $0.9947$ and $0.9652$), so every $i >= 2$ fails, while $L^((1))$
  is log-concave (minimum ratio $1.0187$).
]

#figure(
  table(
    columns: 6,
    align: (center, right, right, right, right, left),
    stroke: none,
    table.hline(),
    [*$q$*], [*$H_2^2 / (H_1 H_3)$ ($sans(Y)_(7, q)$)*], [*min ratio, $Q$*], [*min ratio, $L^((1))$*], [*min ratio, $L$*], [*Status ($sans(Y)_(7, q) plus.o sans(U)_(2, m)$)*],
    table.hline(stroke: 0.5pt),
    [97], [*0.8764*], [1.3079], [1.1000], [1.0425], [connected rk 7 fails ($i >= 0$)],
    [*101*], [*0.8090*], [1.2118], [1.0187], [*0.9652*], [simple rk 9 fails ($i >= 2$)],
    [*109*], [*0.6955*], [1.0487], [*0.8810*], [*0.8343*], [simple rk 9 fails ($i >= 1$)],
    [*113*], [*0.6476*], [*0.9793*], [*0.8223*], [*0.7786*], [simple rk 9 fails (all $i >= 0$)],
    [*127*], [*0.5135*], [*0.7835*], [*0.6572*], [*0.6219*], [simple rk 9 fails (all $i >= 0$)],
    [*251*], [*0.1321*], [*0.2091*], [*0.1747*], [*0.1648*], [simple rk 9 fails (all $i >= 0$)],
    table.hline(),
  ),
  caption: [Exact minimum log-concavity ratios $min_j c_j^2 \/ (c_(j-1) c_(j+1))$ (computed in exact rational arithmetic by `verify_formulas.py`) for the Chow polynomial of $sans(Y)_(7, q)$ and the limit polynomials of the simple rank-$9$ matroid $sans(Y)_(7, q) plus.o sans(U)_(2, m)$: $Q$ (governing $i = 0$), $L^((1))$ (governing $i = 1$) and $L$ (the $i -> oo$ limit). Every $L^((i))$ with $i >= 1$ is a convex combination of $L^((1))$ and $L$.]
)

= Remarks and Open Questions <sec-remarks>

+ *Direct-sum transfer from arbitrary multichain-non-log-concave matroids.* We expect Theorem 2 to combine
  with the asymptotic machinery of @bcel2026, Proposition 2.6 as follows; that proposition is stated for
  $sans(M)^(plus.o N)$, and we have not written out its extension to
  $sans(M)^(plus.o N) plus.o sans(U)_(1, 1)^(plus.o s)$, so this remark is a sketch. For *any* simple loopless matroid $sans(M)$
  satisfying $Z_sans(M)(j)^2 < Z_sans(M)(j - 1) Z_sans(M)(j + 1)$ for some $j >= 3$ (e.g., any of the four
  families in @bcel2026, Theorem B), taking $sans(P)_(N, s) := sans(M)^(plus.o N) plus.o sans(U)_(1, 1)^(plus.o s)$
  gives $[x^k](x Q_(sans(P)_(N, s))) ~ [x^k](x L_(sans(P)_(N, s))) ~ 1 / 2 k (k + 1)^(s + 1) Z_sans(M)(k + 1)^N$
  as $N -> oo$. Thus for every fixed $s >= 0$ and all sufficiently large $N$, both $Q$ and $L$ (and hence every $L^((i))$) fail
  log-concavity at index $j - 2$, producing simple counterexamples $sans(P)_(N, s) plus.o sans(U)_(2, m)$
  without needing any specific flag $f$-vector computation.
+ *Exact Koszul homology checks.* As an independent check of Lemma 1 and Theorem 2 (including the exact
  blow-up factor $x$ from @binder2026matroid, Corollary A.10), `verify_formulas.py` computes
  $"HPoin"(X_(underline(Sigma)_sans(M)))$ directly from the Koszul complex of $QQ[underline(Sigma)_sans(M)]$
  and confirms exact agreement on $sans(U)_(2, 3)^((1))$, $sans(U)_(2, 3)^((2))$,
  $(sans(U)_(2, 3) plus.o sans(U)_(1, 1))^((1))$, $sans(U)_(2, 3) plus.o sans(U)_(1, 1)$,
  $sans(U)_(2, 3) plus.o sans(U)_(2, 3)$, and $sans(U)_(2, 3) plus.o sans(U)_(2, 4)$.
+ *What remains open.* Three sharper refinements of Binder–Vecchi Conjecture 1.5 remain open for $i >= 1$:
  (a) *Low rank ($r <= 6$):* Since Chow polynomials ($i = 0$) are real-rooted for all matroids of rank
  $r <= 6$ @cfl2026gal, neither Lemma 1 nor Theorem 2 can detect failures at $r <= 6$; whether
  $underline(sans(H))^i_sans(M)(x)$ is real-rooted for all $i >= 1$ when $r <= 6$ is open.
  (b) *Simple matroids of ranks $7$ and $8$:* Theorem 3 constructs simple counterexamples in every rank
  $r >= 9$, leaving simple matroids of ranks $7$ and $8$ open for $i >= 1$.
  (c) *3-connected simple matroids for $i >= 1$:* Theorem 1 yields connected (non-simple) counterexamples for
  all $r >= 7$, while Theorem 3 yields simple (disconnected) counterexamples for all $r >= 9$. Constructing
  3-connected simple counterexamples for $i >= 1$ remains open.

*Tool and Computational Disclosure.* Exploratory calculations, literature cross-checks, and manuscript
preparation used AI coding and reasoning assistants (Gemini 4 Neon and Claude). A second script, `independent_checks.py`, tests the general recursion of
Theorem 2 against Koszul homology on further small matroids and checks the cited flag counts against @bcel2026. The $i >= 1$ limit in Theorem 2
was corrected after an external review of an earlier draft; the proofs were rechecked afterwards, and all finite Koszul homology and flag $f$-vector checks are
reproduced by the standalone exact-arithmetic script `verify_formulas.py`.

#bibliography("refs.bib", style: "ieee")
