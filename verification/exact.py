"""Independent finite checks for the extraction manuscript.

Run directly from any directory. All tests use rational or integer arithmetic.
The search for a counterexample to the cube lemma over arbitrary coefficients
is an exact consistency test for affine linear systems, over characteristic zero.
"""
from __future__ import annotations

from fractions import Fraction as F
from itertools import combinations, product
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from extraction import (CZ, block_bound, codebooks, contract_rows, dot, local_exponents,
                        moments, norm2, require, row_maps)


def verify_walsh():
    # Each item is a coefficient of a source word in its group.
    p = ({0: 1}, {1: 1}, {2: F(1,2), 4: 1, 6: F(-1,2)}, {3: 2, 5: 1, 7: -2})
    q = ({0: 1}, {2: 1}, {1: F(1,3), 4: 1, 7: F(-1,3)}, {3: 3, 5: -3, 6: 1})
    for alpha in (p, q):
        require(sorted(x for row in alpha for x in row) == list(range(8)), "bad partition")
    # Directly multiply three copies of the CZ coefficient and complement both
    # letters at each bit, as opposed to using a precomputed Hadamard matrix.
    def source(x, y):
        val = 1
        for i in range(3):
            val *= CZ[1-((x>>i)&1)][1-((y>>i)&1)]
        return val

    checked = 0
    for i,j,k,l in product(range(4), repeat=4):
        a = sum(source(x,y)*p[i].get(x,0)*(x in p[j])*q[k].get(y,0)*(y in q[l])
                for x,y in product(range(8), repeat=2))
        require(a == int(i == j and k == l), ("Walsh", i,j,k,l,a))
        checked += 1
    return checked


def partitions(items, n):
    """Unlabelled partitions, canonically ordered by the smallest element."""
    if n == 1:
        if items:
            yield (items,)
        return
    for k in range(len(items)-n+1):
        for added in combinations(items[1:],k):
            first = (items[0],) + added
            rest = tuple(u for u in items if u not in first)
            for tail in partitions(rest,n-1):
                yield (first,*tail)


def affine_obstruction(groups):
    # Unknowns are eight barycentric coefficients and the three coordinates
    # of an intersection. Unused cube vertices can be given zero coefficient.
    # A free variable may be complex. RREF over Q still detects forced zeros.
    mat = []
    for group in groups:
        mat.append([int(i in group) for i in range(8)] + [0,0,0,1])
        for j in range(3):
            mat.append([(1-2*((i>>j)&1))*int(i in group) for i in range(8)]
                       + [-int(i == j) for i in range(3)] + [0])
    mat = [[F(x) for x in row] for row in mat]
    pivots = {}
    for col in range(11):
        nxt = len(pivots)
        chosen = next((i for i in range(nxt,len(mat)) if mat[i][col]),None)
        if chosen is None:
            continue
        p = mat[chosen]
        mat[chosen], mat[nxt] = mat[nxt], [x/p[col] for x in p]
        row = mat[nxt]
        for i,v in enumerate(mat):
            if i != nxt and v[col]:
                mat[i] = [x-v[col]*y for x,y in zip(v,row,strict=True)]
        pivots[col] = nxt
    if any(row[-1] for row in mat[len(pivots):]):
        return "inconsistent"
    for col in (8,9,10):
        if col in pivots:
            v = mat[pivots[col]]
            if not v[-1] and all(j == col or not x for j,x in enumerate(v[:-1])):
                return "zero_coordinate"
    raise AssertionError(("possible common point",groups,mat))


def verify_cube():
    counts = {"inconsistent": 0, "zero_coordinate": 0}
    # It suffices to partition the entire cube. Assigning unused points to
    # any group can only enlarge its affine span.
    for parts in partitions(tuple(range(8)),3):
        counts[affine_obstruction(parts)] += 1
    require(sum(counts.values()) == 966, "Stirling number S(8,3)")
    return counts


def verify_moments():
    tests = 0
    for b in range(1,16):
        for degree in range(2*b+1):
            result = sum(w*x**degree for x,w in moments(b))
            require(result == (degree == b), ("Lagrange moment", b,degree,result))
            tests += 1
    return tests


def verify_slices():
    configs = ((2,2,2,2,1), (3,3,2,2,2), (2,3,2,3,2),
               (3,4,2,4,3), (2,3,3,3,1), (4,4,3,3,2))
    result = []
    for size,k,d,r,t in configs:
        book = codebooks(size,k,d,r)
        per = (r+t-1)*(d-1)
        require(len({norm2(h) for h in book}) == 1, "unspherical public code")
        good = seen = 0
        for h, data in book.items():
            require(len(set(data)) == size and len({dot(h,v) for v in data}) == 1,
                    "bad private slice")
            if r>2:
                require(len({norm2(v) for v in data}) == 1,"bad radius")
            for private in product(data,repeat=r):
                for guesses in product(book,repeat=t):
                    exps = local_exponents(h,private,guesses,d)
                    totals = [sum(values) for values in zip(*exps,strict=True)]
                    require(all(0 <= x <= 2*per for x in totals), "degree")
                    keep = all(x == per for x in totals)
                    target = len(set(guesses+(h,))) == 1 and len(set(private)) == 1
                    require(keep == target, ("slice",h,private,guesses))
                    good += keep
                    seen += 1
        require(good == size**2 and seen == size**(1+r+t),"count")
        result.append({"q":size,"k":k,"D":d,"readers":r,"others":t,"cases":seen})
    return result


def verify_recycling():
    """Two linked CZ conversions. Sum over the *original* seed exactly once.

    Test all external output coordinates. Even a branch with a mismatched
    incoming label is allowed to run, so this also checks cancellations at
    the interface. No conditional alignment is assumed.
    """
    length, matrices = row_maps()
    q = len(CZ)
    refill = (length+q-1)//q
    initial = q*refill**2
    # For each party, compute the two successive maps on the basis state
    # (first letter, second letter, original seed). Output (a1,a2,final code).
    def local(site,x1,x2,seed):
        mat = matrices[site]
        s,d2 = divmod(seed,refill)
        if s >= length:
            return []
        out = {}
        for i,p in mat[x1*length+s]:
            h1,v1 = divmod(i,q)
            l2 = h1*refill+d2
            if l2 >= length:
                continue
            for j,u in mat[x2*length+l2]:
                h2,v2 = divmod(j,q)
                out[v1,v2,h2] = out.get((v1,v2,h2),0) + p*u
        return [(idx,wt) for idx,wt in out.items() if wt]

    # Sum over the shared row pair on the left before using the right leg.
    from collections import defaultdict
    actual = defaultdict(F)
    for seed in range(initial):
        tables = [{w:local(site,*w,seed) for w in product(range(q),repeat=2)}
                  for site in range(3)]
        for x1,x2,y1,y2 in product(range(q),repeat=4):
            a,b,c = tables
            base = CZ[x1][y1]*CZ[x2][y2]
            for (i,wi),(j,wj),(u,wu) in product(a[x1,x2],b[x1,x2],c[y1,y2]):
                actual[i,j,u,(y1,y2)] += base*wi*wj*wu
    checked = 0
    vals = list(product(range(q),repeat=3))
    for i,j,u in product(vals,repeat=3):
        for y in product(range(q),repeat=2):
            require(actual[i,j,u,y] == int(i == j and i[-1] == u[-1] and u[:2] == y),
                    ("recycling", i,j,u,y))
            checked += 1
    require(len(actual)==checked,"range error")
    return {"initial":initial,"refill":refill,"returned":q,"coordinates":checked}


def verify_all(full=False):
    matrices = [(CZ,2,2), (((2,3,7),(1,1,-5)),2,2),
                (((F(1,9),F(-3,4)),(F(4,7),F(1,2))),2,2)]
    if full:
        matrices.append((((1,3),(5,1),(3,1)),3,2))
    maps = []
    for c,k,d in matrices:
        length, ms = row_maps(c,k,d)
        maps.append(contract_rows(c,length,ms))
    n = 0
    for q,r,t in product((2,3,5,7,12),(2,3,6),(1,2,5)):
        for b in (*range(1,40),64,257,1024,10000):
            block_bound(b,q,r,t)
            n += 1
    return {"small_maps":maps,"moments":verify_moments(),"slices":verify_slices(),
            "budget_checks":n,"walsh_output_coefficients":verify_walsh(),
            "cube_partitions":verify_cube(),"two_rounds":verify_recycling()}


if __name__ == "__main__":
    import json
    print(json.dumps(verify_all("--full" in sys.argv),indent=2))
