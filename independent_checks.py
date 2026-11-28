#!/usr/bin/env python3
"""Independent checks for the Binder-Vecchi note (pure Python, a few minutes). Complements verify_formulas.py.

1. Theorem 2's general direct-sum recursion, implemented for arbitrary small matroids, against Koszul homology
   (including non-uniform summands), and the literal factor (1-x^s)/(1-x) of Binder's Theorem 9.2 failing.
2. The M + U_{2,m} closed formula against the recursion and Koszul homology.
3. The corrected i >= 1 limit, numerically at m = 200 and 2000.
4. Flag counts against Berczi-Coron-Eur-Li: Z_{M_97}(2,3,4) (Example 1.4) and the q >= 97 threshold (Theorem C(1)).
5. The q^{-2} scaling used in Lemma 2 and Theorem 3.
"""
import os, sys, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import time
from verify_formulas import *
from math import comb
from fractions import Fraction
from itertools import combinations
t0=time.time()
# ---- matroid = (n, frozenset of ALL flats incl. empty and full), ground set range(n)
def uniform(r,n):
    fl={frozenset(c) for k in range(r) for c in combinations(range(n),k)}|{frozenset(range(n))}
    return (n,frozenset(fl))
def relabel(els,flats):
    idx={e:i for i,e in enumerate(sorted(els))}
    return (len(els),frozenset(frozenset(idx[e] for e in f) for f in flats))
def restrict(M,F): return relabel(F,[f for f in M[1] if f<=F])
def contract(M,F): return relabel(set(range(M[0]))-F,[f-F for f in M[1] if f>=F])
def dsum(A,B):
    n1=A[0]; return (n1+B[0],frozenset(f1|frozenset(x+n1 for x in f2) for f1 in A[1] for f2 in B[1]))
memoK={}
def PK(M):                    # Koszul ground truth
    if M[0]==0: return {(0,0):1}
    if M not in memoK:
        full=frozenset(range(M[0]))
        memoK[M]=hpoin_koszul(M[0],[f for f in M[1] if f and f!=full],exact_Q=(M[0]<=6))
    return memoK[M]
memoD={}
def PD(A,B):                  # Theorem 2 recursion, base cases by Koszul on each factor
    if A[0]==0: return PK(B)
    if B[0]==0: return PK(A)
    key=(A,B)
    if key in memoD: return memoD[key]
    EA,EB=frozenset(range(A[0])),frozenset(range(B[0]))
    res=bivar_mul({(0,0):1,(0,1):1},bivar_mul(PK(A),PK(B)))
    for F1 in A[1]:
        if not F1: continue
        for F2 in B[1]:
            if not F2 or (F1==EA and F2==EB): continue
            term=bivar_mul(bivar_mul(PK(restrict(A,F1)),PK(restrict(B,F2))),PD(contract(A,F1),contract(B,F2)))
            res=bivar_add(res,bivar_mul({(0,1):1},term))
    memoD[key]=res; return res
def clean(P): return {k:v for k,v in P.items() if v}
U=uniform
tests=[("U23+U11",U(2,3),U(1,1)),("U22+U22 (=U11^4)",U(2,2),U(2,2)),("U34+U11",U(3,4),U(1,1)),("U23+U23",U(2,3),U(2,3)),
       ("(U23+U11)+U11",dsum(U(2,3),U(1,1)),U(1,1)),("U34+U23",U(3,4),U(2,3)),("(U23+U11)+U23",dsum(U(2,3),U(1,1)),U(2,3)),
       ("U23+U25",U(2,3),U(2,5)),("U34+U24",U(3,4),U(2,4))]
for name,A,B in tests:
    t=time.time(); ok=clean(PD(A,B))==clean(PK(dsum(A,B)))
    assert ok
    print("  Theorem 2 recursion vs Koszul  %-16s n=%d : %s  (%.1fs)"%(name,A[0]+B[0],"MATCH" if ok else "MISMATCH",time.time()-t),flush=True)
# what would the literal (1-x^s)/(1-x) = 1+x factor give?  (s=2)
def PDbad(A,B):
    if A[0]==0: return PK(B)
    if B[0]==0: return PK(A)
    EA,EB=frozenset(range(A[0])),frozenset(range(B[0]))
    res=bivar_mul({(0,0):1,(0,1):1},bivar_mul(PK(A),PK(B)))
    for F1 in A[1]:
        if not F1: continue
        for F2 in B[1]:
            if not F2 or (F1==EA and F2==EB): continue
            res=bivar_add(res,bivar_mul({(0,0):1,(0,1):1},bivar_mul(bivar_mul(PK(restrict(A,F1)),PK(restrict(B,F2))),PDbad(contract(A,F1),contract(B,F2)))))
    return res
assert clean(PDbad(U(2,3),U(1,1)))!=clean(PK(dsum(U(2,3),U(1,1))))
print("  literal factor (1-x^s)/(1-x) on U23+U11: MISMATCH, as expected (x is the right factor for s=2)")
# ---- corrected limit, numerically, M = U23 and M = U23+U11
def Hi(P,i):
    out={}
    for (a,d),v in P.items():
        if a==i: out[d]=out.get(d,0)+v
    return out
for name,M in (("U23",U(2,3)),("U23+U11",dsum(U(2,3),U(1,1)))):
    full=frozenset(range(M[0]))
    PM1=PD(M,U(1,1))
    Q=PK(M)
    for F in M[1]:
        if F and F!=full: Q=bivar_add(Q,bivar_mul(PK(restrict(M,F)),PD(contract(M,F),U(1,1))))
    H1=Hi(PM1,0); Q0=Hi(Q,0)
    for m in (200,2000):
        PU={(0,0):1,(0,1):1}
        for i in range(1,m-1): PU[(i,1)]=i*comb(m-1,i+1)+comb(m-2,i)
        worst=0
        for i in (1,2,3):
            # coefficient of (wx)^i in PU*PM1 + m x (1+wx)^(m-2) Q  -> dict in x^d
            tot={}
            for (a,d),v in PU.items():
                if a>i: continue
                for (b,e),u in PM1.items():
                    if a+b==i: tot[d+e]=tot.get(d+e,0)+v*u
            for a in range(0,i+1):
                c=m*comb(m-2,a)
                for (b,e),u in Q.items():
                    if a+b==i: tot[e+1]=tot.get(e+1,0)+c*u
            from math import factorial
            for d in tot:
                lim=Q0.get(d-1,0)+Fraction(i,i+1)*H1.get(d-1,0)
                val=Fraction(tot[d]*factorial(i),m**(i+1))
                if lim: worst=max(worst,abs(float(val/lim-1)))
        assert m<2000 or worst<0.01
        print("  limit check M=%-8s m=%-5d max relative gap to x[Q + i/(i+1) H0(M+U11)], i=1..3: %.4f"%(name,m,worst))
    for m in (2,3):
        pred=bivar_add(bivar_mul(PK(U(2,m)),PM1),bivar_mul(bivar_mul({(0,1):m},bivar_pow({(0,0):1,(1,0):1},m-2)),Q))
        ok=clean(pred)==clean(PD(M,U(2,m)))==clean(PK(dsum(M,U(2,m))))
        assert ok; print("  M+U_{2,%d} closed formula vs recursion and Koszul, M=%s: MATCH"%(m,name))
# ---- BCEL cross-checks
a=flag_f_Mq(97)
Z=lambda k: sum(v*comb(k,len(S)+1) for S,v in a.items())
print("  Z_M97(2,3,4) =",Z(2),Z(3),Z(4)," BCEL Ex 1.4: 981796552261343 28747469795558806 898967215589248050 ->",
      (Z(2),Z(3),Z(4))==(981796552261343,28747469795558806,898967215589248050))
a_b1={():1}
def Y(r,q):
    aq=flag_f_Mq(q); cur=prod_flag_f(aq,4,aq,4); cr=8
    for _ in range(r-6): cur=prod_flag_f(cur,cr,a_b1,1); cr+=1
    return {S:v for S,v in cur.items() if all(x<=r-1 for x in S)}
for q in (83,89,97):
    H=chow_from_flag_f(Y(7,q),7); assert (min(lc_ratios(H))<1)==(q>=97); print("  Tr^7(M_q+M_q+U11) q=%d min lc ratio %.4f (BCEL Thm C(1): fails exactly q>=97)"%(q,float(min(lc_ratios(H)))))
# ---- asymptotic scaling claims: ratio * q^2 should stay bounded
print("  scaling of ratio*q^2 (Lemma 2: H2^2/(H1H3); Thm 3: q1^2/(q0q2), l1^2/(l0l2)):")
for q in (101,1009,10007,100003):
    row=[]
    for r in (7,8,10):
        H=chow_from_flag_f(Y(r,q),r); row.append("r=%d: %.2f"%(r,float(Fraction(H[2]**2,H[1]*H[3]))*q*q))
    Qp,Lp=compute_Q_L(Y(7,q),7); rq=lc_ratios(Qp)[0]; rl=lc_ratios(Lp)[0]
    Qp8,Lp8=compute_Q_L(Y(8,q),8)
    print("    q=%-7d %s | rank9: Q %.2f L %.2f | rank10: Q %.2f L %.2f"%(q,"  ".join(row),float(rq)*q*q,float(rl)*q*q,float(lc_ratios(Qp8)[0])*q*q,float(lc_ratios(Lp8)[0])*q*q))
print("ALL INDEPENDENT CHECKS PASSED in %.0fs"%(time.time()-t0))
