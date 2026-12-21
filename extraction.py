"""Exact rational maps and finite budgets for full-rate entanglement extraction.

No external dependencies. Use --demo to audit a four-party map, --export
to save it, or --budget to bound the cost without materializing large maps.
"""
from __future__ import annotations

import argparse
import json
from collections import defaultdict
from fractions import Fraction
from functools import lru_cache
from itertools import product
from math import isqrt, prod
from pathlib import Path

Word = tuple[int, ...]
CZ = ((-1, 1), (1, 1))


def require(test, message):
    if not test:
        raise AssertionError(message)


def dot(x, y):
    return sum(a*b for a, b in zip(x, y, strict=True))


def norm2(x):
    return dot(x, x)


def largest_class(words, key):
    buckets = defaultdict(list)
    for w in words:
        buckets[key(w)].append(w)
    return max(buckets.values(), key=len)


def codebooks(size: int, k: int, d: int, readers: int = 2):
    """Find a sphere and independent slices. Intended only for small examples."""
    if min(size, k, d, readers) < 1 or readers < 2:
        raise ValueError("positive parameters and at least two readers required")
    box = list(product(range(d), repeat=k))
    shell = largest_class(box, norm2)
    # When r = 2, equality of the two private vectors is automatic after g = h.
    chosen = {}
    for h in shell:
        def key(v):
            return (dot(h, v), norm2(v) if readers > 2 else 0)
        private = largest_class(box, key)
        if len(private) >= size:
            chosen[h] = tuple(private[:size])
        if len(chosen) == size:
            return chosen
    raise ValueError("box too small for this choice of shell and slice")


@lru_cache(None)
def moments(b: int):
    """Coefficient of degree b in each Lagrange polynomial on {-b,...,b}."""
    nodes = range(-b, b+1)
    result = []
    for l in nodes:
        poly = [1]
        denom = 1
        for m in nodes:
            if m == l:
                continue
            denom *= l-m
            poly = [-m*poly[0]] + [x-m*y for x, y in zip(poly, poly[1:])] + [poly[-1]]
        result.append((l, Fraction(poly[b], denom)))
    return tuple(result)


def monomial(nodes, exponents):
    return prod(x**e for x, e in zip(nodes, exponents, strict=True))


def local_exponents(h, private, guesses, d):
    """Each tuple uses only the local input and the local output at that site."""
    r = len(private)
    t = len(guesses)
    first = tuple(t*(d-1-x) + (r-1)*v for x, v in zip(h, private[0], strict=True))
    others = tuple(tuple(d-1-x for x in v) for v in private[1:])
    return (first, *others, *guesses)


def row_maps(c=CZ, k=2, d=2):
    """Four rational local maps, with shared diagonal on A, A' and B.

    Input basis indices at A,A',B,B' are (h,l), (h,l), (y,l), y.
    Output indices are (h,v), (h,v'), (g,y), y. The first coordinate
    of each pair is the slow index. Each matrix is stored by columns
    and each column is a sparse list of (row, rational coefficient).
    """
    q, m = len(c), len(c[0])
    if min(q,m) < 2 or not all(len(row) == m and all(row) for row in c):
        raise ValueError("need a full-support matrix with both dimensions at least two")
    codes = codebooks(q,k,d)
    shared = tuple(codes)
    b = 2*(d-1)
    points = list(product(moments(b), repeat=k))
    length = len(points)
    maps = [[[] for _ in range(dim)] for dim in (q*length, q*length, m*length, m)]

    def record(site, col, row, coeff):
        if coeff:
            maps[site][col].append((row, Fraction(coeff)))

    for l, point in enumerate(points):
        nodes, weights = zip(*point, strict=True)
        w = prod(weights)
        for i, h in enumerate(shared):
            for j, v in enumerate(codes[h]):
                a, ap, _ = local_exponents(h, (v, v), (h,), d)
                record(0, i*length+l, i*q+j, w*monomial(nodes,a))
                record(1, i*length+l, i*q+j, monomial(nodes,ap))
            for y in range(m):
                record(2, y*length+l, i*m+y, Fraction(monomial(nodes,h))/c[i][y])
    for y in range(m):
        record(3, y, y, 1)
    return length, maps


def contract_rows(c, length, maps):
    """Direct sparse contraction. Keep and compare every output coefficient."""
    m = len(c[0])
    q = len(c)
    result = defaultdict(Fraction)
    for h, y, l in product(range(q), range(m), range(length)):
        source = (h*length+l, h*length+l, y*length+l, y)
        columns = [a[z] for a,z in zip(maps,source,strict=True)]
        for target in product(*columns):
            indices, values = zip(*target, strict=True)
            result[indices] += c[h][y]*prod(values)
    expected = {(h*q+v,h*q+v,h*m+y,y) for h,v,y in product(range(q),range(q),range(m))}
    for index in product(range(q*q),range(q*q),range(q*m),range(m)):
        require(result[index] == int(index in expected), ("coefficient mismatch",index,result[index]))
    require(len(result) == q**5*m**2, "output dimension mismatch")
    return {"input_terms": q*m*length, "output_coordinates": len(result),
            "nonzero_output": len(expected)}


def demo(path=None):
    length, maps = row_maps()
    result = contract_rows(CZ,length,maps)
    result["diagonal_in"] = length
    result["diagonal_out"] = 2
    if path is not None:
        obj = {"matrix": CZ, "diagonal_in": length, "diagonal_out": 2,
               "site_order": ["A","A'","B","B'"],
               "shape_out": [4,4,4,2],
               "entries": "columns of [zero-based row, numerator, denominator] triples",
               "columns": [[[[i,a.numerator,a.denominator] for i,a in col] for col in site] for site in maps]}
        path.write_text(json.dumps(obj, separators=(",",":")) + "\n",encoding="utf8")
    return result


def ceil_log(n: int, q: int):
    """Smallest nonnegative integer e with q**e >= n. No floating point."""
    if n < 1 or q < 2:
        raise ValueError("expected n >= 1 and q >= 2")
    if q == 2:
        return (n-1).bit_length()
    lo, hi = -1, (n-1).bit_length()
    while hi > lo+1:
        mid = (lo+hi)//2
        if q**mid >= n:
            hi = mid
        else:
            lo = mid
    return hi


def block_bound(b: int, q: int = 2, r: int = 2, t: int = 1, k: int | None = None):
    """An integer-only bound on one block. Uses one slice condition for two readers."""
    if b < 1 or q < 2 or r < 2 or t < 1:
        raise ValueError("invalid block or alphabet parameters")
    power = 1 if r == 2 else 2
    if k is None:
        k = isqrt(b-1) + 1 + 2*power
    if k <= 2*power:
        raise ValueError("need more coordinates")
    shift = ceil_log((k+1)**power,q)
    digits = (b + shift + (k-2*power)-1)//(k-2*power)
    d = q**digits
    n = q**b
    bins = 1+k*(d-1)**2
    require(d**k >= n*bins**power, "pigeonhole bound")
    length = (2*(r+t-1)*(d-1)+1)**k
    ratio = (length+n-1)//n
    return {"block": b, "coordinates": k, "digits_base_q": digits,
            "seed_bits": ceil_log(n,2), "refill_bits": ceil_log(ratio,2)}


def budget(block: int, rounds: int):
    """Pure extraction of two EPR pairs from binary T_kappa, kappa not 0 or 1.

    Rounding the refill to whole bits gives a slightly conservative upper cost.
    Extra T copies each supply a three-site binary diagonal.
    """
    if rounds < 1:
        raise ValueError("positive number of rounds required")
    result = block_bound(block)
    out = block*rounds
    extra = result["seed_bits"] + rounds*result["refill_bits"]
    return result | {"rounds": rounds, "output_copies": out, "extra_input_copies_at_most": extra,
                     "total_input_copies_at_most": out+extra,
                     "sum_rate_lower": str(Fraction(2*out,out+extra))}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    modes = parser.add_mutually_exclusive_group(required=True)
    modes.add_argument("--demo",action="store_true",help="contract the small CZ example")
    modes.add_argument("--export",type=Path,help="verify and save the small rational maps")
    modes.add_argument("--budget",type=int,nargs=2,metavar=("BLOCK","ROUNDS"),
                       help="sufficient pure input budget for the binary case")
    args = parser.parse_args()
    try:
        result = budget(*args.budget) if args.budget else demo(args.export)
        print(json.dumps(result,indent=2))
    except (ValueError,OSError,ArithmeticError) as exc:
        parser.error(str(exc))


if __name__ == "__main__":
    main()
