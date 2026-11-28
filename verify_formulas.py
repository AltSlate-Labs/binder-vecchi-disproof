#!/usr/bin/env python3
"""
Self-contained exact verification script for:
  "Refined Hodge-Poincare Polynomials of Matroids Are Not Log-Concave"
  (Disproof of Conjecture 1.5 of Binder-Vecchi, arXiv:2609.15946)

Zero external dependencies (Python 3 standard library only).
Checks:
  1. Direct Koszul homology verification of Binder's parallel-extension
     factorization (HPoin(M^(p)) = (1 + wx)^p * HPoin(M)) over exact Q
     on U_{2,3}, U_{2,3}^(1), U_{2,3}^(2), and (U_{2,3} + U_{1,1})^(1).
  2. Direct Koszul homology verification of Theorem 2 (the exact direct-sum
     and M + U_{2,m} Hodge-Poincare formulas) on U_{2,3} + U_{1,1},
     U_{2,3} + U_{2,3}, and U_{2,3} + U_{2,4}.
  3. Exact integer / Fraction cross-check of BCEL26 (arXiv:2610.17135)
     Example 1.4 (H(M_97 + M_97)) and exact log-concavity failure ratios for:
       - Connected rank-r matroids Y_{r,q} = Tr_r(M_q + M_q + U_{1,1}^{r-6})
         for r = 7, 8, 9, 10;
       - Limit polynomials Q_M(x, 0) (governing i = 0) and L_M(x) (governing
         every i >= 1) of simple rank-9 matroids Y_{7,q} + U_{2,m} at
         q = 97, 101, 109, 113, 127, 251.
"""

from fractions import Fraction
from itertools import combinations
from math import comb
import time


# =============================================================================
# Part 1: Exact Koszul homology of Bergman fans
# =============================================================================

def sparse_rank_Q(rows):
    """Exact rank over Q using sparse Gaussian elimination with Fraction."""
    pivots = {}
    rank = 0
    for row in rows:
        cur = {c: Fraction(v) for c, v in row.items() if v != 0}
        while cur:
            c = min(cur)
            if c in pivots:
                piv = pivots[c]
                fac = cur[c]
                for pc, pv in piv.items():
                    nv = cur.get(pc, Fraction(0)) - fac * pv
                    if nv:
                        cur[pc] = nv
                    elif pc in cur:
                        del cur[pc]
            else:
                inv = Fraction(1) / cur[c]
                pivots[c] = {pc: pv * inv for pc, pv in cur.items()}
                rank += 1
                break
    return rank


def sparse_rank_mod(rows, p=1000000007):
    """Exact rank over F_p (checked at two large primes when used on larger complexes)."""
    pivots = {}
    rank = 0
    for row in rows:
        cur = {c: v % p for c, v in row.items() if v % p != 0}
        while cur:
            c = min(cur)
            if c in pivots:
                piv = pivots[c]
                fac = cur[c]
                for pc, pv in piv.items():
                    nv = (cur.get(pc, 0) - fac * pv) % p
                    if nv:
                        cur[pc] = nv
                    elif pc in cur:
                        del cur[pc]
            else:
                inv = pow(cur[c], p - 2, p)
                pivots[c] = {pc: (pv * inv) % p for pc, pv in cur.items()}
                rank += 1
                break
    return rank


def hpoin_koszul(n, proper_nonempty_flats, max_j=None, exact_Q=True):
    """
    Compute HPoin(X_{Sigma_M}) = sum_{i,d} dim H_i(K(Q[Sigma_M]))_{i+d} (wx)^i x^d
    directly from the Koszul complex of the Stanley-Reisner ring Q[Sigma_M].
    Returns dict {(i, d): coeff}.
    """
    flats = sorted(proper_nonempty_flats, key=lambda s: (len(s), sorted(s)))
    m = len(flats)
    if max_j is None:
        max_j = n

    def gen_monomials(d):
        if d == 0:
            return [()]
        res = []
        def bt(start, last_f, cur):
            if len(cur) == d:
                res.append(tuple(cur))
                return
            for idx in range(start, m):
                f = flats[idx]
                if last_f is None or last_f.issubset(f):
                    cur.append(idx)
                    bt(idx, f, cur)
                    cur.pop()
        bt(0, None, [])
        return res

    # Basis of N_Q^v: l_a - l_{n-1} for a = 0, ..., n - 2
    dg = []
    for a in range(n - 1):
        coeffs = {}
        for idx, f in enumerate(flats):
            val = (1 if a in f else 0) - (1 if (n - 1) in f else 0)
            if val != 0:
                coeffs[idx] = val
        dg.append(coeffs)

    mon_cache = {d: gen_monomials(d) for d in range(max_j + 1)}
    mon_idx = {d: {mon: k for k, mon in enumerate(mons)} for d, mons in mon_cache.items()}

    poly = {}
    for j in range(max_j + 1):
        dims = {}
        wedges = {}
        w_idx = {}
        for i in range(0, min(j, n - 1) + 1):
            d = j - i
            ws = list(combinations(range(n - 1), i))
            wedges[i] = ws
            w_idx[i] = {w: k for k, w in enumerate(ws)}
            dims[i] = len(mon_cache[d]) * len(ws)
        ranks = {}
        for i in range(1, min(j, n - 1) + 1):
            d_src = j - i
            d_dst = j - i + 1
            if dims[i] == 0 or dims[i - 1] == 0:
                ranks[i] = 0
                continue
            ws_src = wedges[i]
            len_w_dst = len(wedges[i - 1])
            rows = []
            for mon in mon_cache[d_src]:
                for w in ws_src:
                    row = {}
                    for pos, a in enumerate(w):
                        sign = 1 if pos % 2 == 0 else -1
                        w_rem = w[:pos] + w[pos + 1:]
                        w_rem_id = w_idx[i - 1][w_rem]
                        for f_id, c in dg[a].items():
                            f = flats[f_id]
                            ok = True
                            for existing in mon:
                                ef = flats[existing]
                                if not (f.issubset(ef) or ef.issubset(f)):
                                    ok = False
                                    break
                            if not ok:
                                continue
                            new_mon = tuple(sorted(mon + (f_id,)))
                            col = mon_idx[d_dst][new_mon] * len_w_dst + w_rem_id
                            row[col] = row.get(col, 0) + sign * c
                    row = {k: v for k, v in row.items() if v != 0}
                    if row:
                        rows.append(row)
            if exact_Q:
                ranks[i] = sparse_rank_Q(rows)
            else:
                r1 = sparse_rank_mod(rows, 1000000007)
                r2 = sparse_rank_mod(rows, 1000000009)
                assert r1 == r2
                ranks[i] = r1
        for i in range(0, min(j, n - 1) + 1):
            h = dims[i] - ranks.get(i, 0) - ranks.get(i + 1, 0)
            if h != 0:
                poly[(i, j - i)] = h
    return poly


def flats_uniform(r, n):
    return [frozenset(comb) for k in range(1, r) for comb in combinations(range(n), k)]


def parallel_extend_flats(n, flats, k):
    """Add k elements parallel to element 0."""
    extra = frozenset(range(n, n + k))
    out = [f | extra if 0 in f else f for f in flats]
    return n + k, out


def direct_sum_flats(n1, flats1, n2, flats2):
    all1 = [frozenset()] + list(flats1) + [frozenset(range(n1))]
    all2 = [frozenset()] + list(flats2) + [frozenset(range(n2))]
    res = []
    for f1 in all1:
        for f2 in all2:
            f = f1 | frozenset(x + n1 for x in f2)
            if 0 < len(f) < n1 + n2:
                res.append(f)
    return n1 + n2, res


def bivar_mul(A, B):
    res = {}
    for (i1, d1), c1 in A.items():
        for (i2, d2), c2 in B.items():
            k = (i1 + i2, d1 + d2)
            res[k] = res.get(k, 0) + c1 * c2
    return {k: v for k, v in res.items() if v != 0}


def bivar_add(A, B):
    res = dict(A)
    for k, v in B.items():
        res[k] = res.get(k, 0) + v
    return {k: v for k, v in res.items() if v != 0}


def bivar_scale(A, s):
    return {k: v * s for k, v in A.items() if v * s != 0}


def bivar_pow(A, e):
    res = {(0, 0): 1}
    for _ in range(e):
        res = bivar_mul(res, A)
    return res


def fmt_bivar(P):
    by_i = {}
    for (i, d), c in sorted(P.items()):
        by_i.setdefault(i, {})[d] = c
    return by_i


# =============================================================================
# Part 2: Exact flag f-vectors and Chow polynomials for M_q and Y_{r,q}
# =============================================================================

def flag_f_Mq(q):
    """Exact flag f-vector of the affine Klein matroid M_q (BCEL26 Corollary 4.11)."""
    m = (q**2 + 1) // 2
    N1 = q**4
    N2 = q**3 * (q**3 + q**2 + q + 1)
    N3 = q**2 * (q**2 + 1) * (q**2 + q + 1)
    return {
        (): 1,
        (1,): N1 + m,
        (2,): N2 + N1 * m + comb(m, 2),
        (3,): N3 + N1 * comb(m, 2) + comb(m, 3),
        (1, 2): q * N2 + 2 * N1 * m + 2 * comb(m, 2),
        (1, 3): q**2 * N3 + m * q**2 * (q**2 + 1) + 3 * N1 * comb(m, 2) + 3 * comb(m, 3),
        (2, 3): (q**2 + q) * N3 + m * q**4 * (q**2 + 1) + 3 * N1 * comb(m, 2) + 3 * comb(m, 3),
        (1, 2, 3): q * (q**2 + q) * N3 + 2 * m * q**4 * (q**2 + 1) + 6 * N1 * comb(m, 2) + 6 * comb(m, 3),
    }


def poly_mul(p, q):
    res = [0] * (len(p) + len(q) - 1)
    for i, a in enumerate(p):
        for j, b in enumerate(q):
            res[i + j] += a * b
    return res


def poly_add(p, q, sign=1):
    n = max(len(p), len(q))
    res = [0] * n
    for i in range(len(p)):
        res[i] += p[i]
    for i in range(len(q)):
        res[i] += sign * q[i]
    return res


def trim(p):
    while len(p) > 1 and p[-1] == 0:
        p = p[:-1]
    return p


def tau_weight(steps):
    p = [1]
    for d in steps[:-1]:
        if d <= 1:
            return []
        p = poly_mul(p, [0] + [1] * (d - 1))
    return poly_mul(p, [1] * steps[-1])


def chow_from_flag_f(af, r):
    """Exact Chow polynomial H(M; x) from flag f-vector (FMSV24 Prop. 3.6 / BCEL26 Eq. 6)."""
    res = [0]
    for S, val in af.items():
        pts = (0,) + S + (r,)
        steps = tuple(pts[i + 1] - pts[i] for i in range(len(pts) - 1))
        w = tau_weight(steps)
        if w:
            res = poly_add(res, [val * c for c in w])
    return res


def prod_flag_f(a1, r1, a2, r2):
    """Exact flag f-vector of L1 x L2 from flag f-vectors of L1 and L2."""
    res = {}
    for S1, v1 in a1.items():
        P1 = [0] + list(S1) + [r1]
        n1 = len(P1)
        for S2, v2 in a2.items():
            P2 = [0] + list(S2) + [r2]
            n2 = len(P2)
            v = v1 * v2
            def dfs(i, j, cur):
                if i == n1 - 1 and j == n2 - 1:
                    T = tuple(cur[:-1])
                    res[T] = res.get(T, 0) + v
                    return
                if i + 1 < n1:
                    cur.append(P1[i + 1] + P2[j])
                    dfs(i + 1, j, cur)
                    cur.pop()
                if j + 1 < n2:
                    cur.append(P1[i] + P2[j + 1])
                    dfs(i, j + 1, cur)
                    cur.pop()
                if i + 1 < n1 and j + 1 < n2:
                    cur.append(P1[i + 1] + P2[j + 1])
                    dfs(i + 1, j + 1, cur)
                    cur.pop()
            dfs(0, 0, [])
    return res


def compute_Q_L(af, r):
    """Compute exact limit polynomials Q_M(x, 0) and L_M(x) for M + U_{2,m}."""
    a_b1 = {(): 1}
    a1 = prod_flag_f(af, r, a_b1, 1)
    a2 = prod_flag_f(a1, r + 1, a_b1, 1)
    H1 = chow_from_flag_f(a1, r + 1)
    H2 = chow_from_flag_f(a2, r + 2)
    diff_Q = poly_add(H2, poly_mul([1, 1], H1), sign=-1)
    diff_L = poly_add(H2, poly_mul([1, -1], H1), sign=-1)
    assert diff_Q[0] == 0 and all(c % 2 == 0 for c in diff_Q)
    assert diff_L[0] == 0 and all(c % 2 == 0 for c in diff_L)
    Q = trim([c // 2 for c in diff_Q[1:]])
    L = trim([c // 2 for c in diff_L[1:]])
    return Q, L


def lc_ratios(p):
    return [Fraction(p[i]**2, p[i - 1] * p[i + 1]) for i in range(1, len(p) - 1)]


def main():
    t0 = time.time()
    print("=== 1. Exact Q Koszul verification of parallel-extension factorization ===")
    H_U23 = hpoin_koszul(3, flats_uniform(2, 3), exact_Q=True)
    assert H_U23 == {(0, 0): 1, (0, 1): 1, (1, 1): 2}
    one_plus_wx = {(0, 0): 1, (1, 0): 1}

    for k in [1, 2]:
        nk, fk = parallel_extend_flats(3, flats_uniform(2, 3), k)
        actual = hpoin_koszul(nk, fk, exact_Q=True)
        pred = bivar_mul(bivar_pow(one_plus_wx, k), H_U23)
        assert actual == pred, f"Mismatch for U_{{2,3}}^({k})"
        print(f"  [PASS] U_{{2,3}}^({k}): {fmt_bivar(actual)}")

    n31, f31 = direct_sum_flats(3, flats_uniform(2, 3), 1, [])
    H_U23_11 = hpoin_koszul(n31, f31, exact_Q=True)
    n32, f32 = parallel_extend_flats(n31, f31, 1)
    actual_32 = hpoin_koszul(n32, f32, exact_Q=True)
    assert actual_32 == bivar_mul(one_plus_wx, H_U23_11)
    print(f"  [PASS] (U_{{2,3}} + U_{{1,1}})^(1): {fmt_bivar(actual_32)}")

    print("\n=== 2. Koszul verification of Theorem 2 (direct-sum & M + U_{2,m} formula) ===")
    # Check U_{2,3} + U_{1,1} against direct-sum formula:
    # (1+x)*HPoin(U_{2,3}) + 3*x*(1+wx)
    pred_31 = bivar_add(
        bivar_mul({(0, 0): 1, (0, 1): 1}, H_U23),
        bivar_mul({(0, 1): 3}, one_plus_wx),
    )
    assert H_U23_11 == pred_31
    print(f"  [PASS] U_{{2,3}} + U_{{1,1}}: {fmt_bivar(H_U23_11)}")

    H_U24 = hpoin_koszul(4, flats_uniform(2, 4), exact_Q=True)
    H_U12_11 = bivar_mul(one_plus_wx, {(0, 0): 1, (0, 1): 1})
    Q_U23 = bivar_add(H_U23, bivar_scale(H_U12_11, 3))

    for m, H_U2m in [(3, H_U23), (4, H_U24)]:
        pred = bivar_add(
            bivar_mul(H_U2m, H_U23_11),
            bivar_mul(bivar_mul({(0, 1): m}, bivar_pow(one_plus_wx, m - 2)), Q_U23),
        )
        nm, fm = direct_sum_flats(3, flats_uniform(2, 3), m, flats_uniform(2, m))
        actual = hpoin_koszul(nm, fm, exact_Q=(m == 3))
        assert actual == pred, f"Mismatch for U_{{2,3}} + U_{{2,{m}}}"
        print(f"  [PASS] U_{{2,3}} + U_{{2,{m}}}: {fmt_bivar(actual)}")

    print("\n=== 3. Exact BCEL26 cross-check & Y_{r,q} / simple rank-9 thresholds ===")
    a_b1 = {(): 1}
    a97 = flag_f_Mq(97)
    a97_2 = prod_flag_f(a97, 4, a97, 4)
    H_M97_2 = chow_from_flag_f(a97_2, 8)
    assert H_M97_2[1] == 963924470032260016646795095676
    assert H_M97_2[2] == 772700986375783620699737483420137
    assert H_M97_2[3] == 668902642263664767416856175849115238
    print("  [PASS] H(M_97 + M_97) matches BCEL26 Example 1.4 to all 36 digits.")

    print("\n  Connected rank-r counterexamples Y_{r,q} = Tr_r(M_q + M_q + U_{1,1}^{r-6}):")
    for q in [97, 127, 251]:
        aq = flag_f_Mq(q)
        cur = prod_flag_f(aq, 4, aq, 4)
        cur_r = 8
        row_str = []
        for r in [7, 8, 9, 10]:
            cur = prod_flag_f(cur, cur_r, a_b1, 1)
            cur_r += 1
            atr = {S: v for S, v in cur.items() if all(x <= r - 1 for x in S)}
            H = chow_from_flag_f(atr, r)
            rat = float(Fraction(H[2]**2, H[1] * H[3]))
            row_str.append(f"r={r}: {rat:.6f}")
        print(f"    q={q:3d} -> " + ",  ".join(row_str))

    # H^i of U_{2,m} for i >= 1: x * (i*C(m-1,i+1) + C(m-2,i)), checked against Koszul homology.
    # (An earlier draft stated i*C(m,i+1) + C(m-1,i+1), which is wrong; see README "Correction".)
    for m in (3, 4, 5):
        P = hpoin_koszul(m, flats_uniform(2, m))
        for i in range(1, m - 1):
            assert P[(i, 1)] == i * comb(m - 1, i + 1) + comb(m - 2, i)
    print("  [PASS] H^i(U_{2,m}) = x (i C(m-1,i+1) + C(m-2,i)) for m = 3, 4, 5 (Koszul).")

    # Corrected limit: (i!/m^(i+1)) H^i(M + U_{2,m}) -> x [Q + (i/(i+1)) H^0(M + U_{1,1})],
    # a convex combination of Q (c = 0) and L = Q + H^0(M + U_{1,1}) (c = 1, the i -> oo case).
    print("\n  Simple rank-9 limit polynomials for M = Y_{7,q}: Q (i=0), Q + (i/(i+1))(L-Q) (i>=1), L (i->oo):")
    for q in [97, 101, 109, 113, 127, 251]:
        aq = flag_f_Mq(q)
        a2 = prod_flag_f(aq, 4, aq, 4)
        a21 = prod_flag_f(a2, 8, a_b1, 1)
        a_Y7 = {S: v for S, v in a21.items() if all(x <= 6 for x in S)}
        H_Y7 = chow_from_flag_f(a_Y7, 7)
        rH = Fraction(H_Y7[2]**2, H_Y7[1] * H_Y7[3])
        Q, L = compute_Q_L(a_Y7, 7)
        rQ = lc_ratios(Q)
        rL = lc_ratios(L)
        # Verify both index 1 and index 5 (min)
        mQ = min(rQ)
        mL = min(rL)
        n_ = max(len(Q), len(L))
        Qp, Lp = Q + [0] * (n_ - len(Q)), L + [0] * (n_ - len(L))
        m_i = {i: min(lc_ratios(trim([(i + 1) * c + i * (l - c) for c, l in zip(Qp, Lp)]))) for i in range(1, 51)}
        if q == 97:
            assert all(v >= 1 for v in m_i.values()) and mL >= 1
        if q == 101:
            assert m_i[1] >= 1 and all(m_i[i] < 1 for i in range(2, 51)) and mL < 1
        if q >= 109:
            assert all(v < 1 for v in m_i.values()) and mL < 1
        if q >= 113:
            assert mQ < 1
        print(
            f"    q={q:3d}: H(Y7)={float(rH):.6f} | min(Q)={float(mQ):.6f} | i=1: {float(m_i[1]):.6f} | "
            f"i=2: {float(m_i[2]):.6f} | min(L)={float(mL):.6f}"
        )

    print(f"\nALL CHECKS PASSED in {time.time() - t0:.2f} s.")


if __name__ == "__main__":
    main()
