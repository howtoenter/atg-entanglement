"""Recompute the noncommuting separable bound with integer intervals.

Requires Python 3.10+, NumPy and a C11 compiler with signed __int128.
Example: python verification/sep_bound.py --cc clang

No precomputed coefficients, optimizer, random samples or floating point
arithmetic are used. The C kernel accelerates integer convolution and
binomial substitution. See paper/separation.pdf A2-A6 for the reduction.
"""
import argparse
from collections import defaultdict
from contextlib import contextmanager
import ctypes as C
from fractions import Fraction
from functools import lru_cache
from itertools import permutations, product
from math import comb
import os
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory

import numpy as np

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from sep_polynomial import UNIT, check, combine, powers, verify

P4, P8, P12 = 42, 51, 49


@contextmanager
def kernel(cc):
    with TemporaryDirectory(prefix="sep_bound_") as directory:
        dll = Path(directory)/("kernel.dll" if os.name == "nt" else "kernel.so")
        flags = [] if os.name == "nt" else ["-fPIC"]
        subprocess.run([cc, "-std=c11", "-O3", "-shared", *flags,
                        str(HERE/"sep_kernel.c"), "-o", str(dll)], check=True)
        lib = C.CDLL(str(dll))
        p, i = C.c_void_p, C.c_int
        lib.product.argtypes = [p, i, i, i, p, i, p, i, p, i]
        lib.product.restype = None
        lib.pack.argtypes = [p, p, i, i]
        lib.pack.restype = i
        lib.check_order.argtypes = [p, i, p, p, i, p, p, p]
        lib.check_order.restype = i
        try:
            yield lib
        finally:
            if os.name == "nt":
                import _ctypes
                _ctypes.FreeLibrary(lib._handle)


def ptr(x, alignment=None):
    check(x.flags.c_contiguous and x.ctypes.data % (alignment or x.itemsize) == 0,
          "unaligned or noncontiguous buffer")
    return C.c_void_p(x.ctypes.data)


@lru_cache(None)
def simplex(d, n=4):
    if n == 1:
        return [(d,)]
    return [(v, *rest) for v in range(d+1) for rest in simplex(d-v, n-1)]


@lru_cache(None)
def basis(d, q):
    # Axis order: spectral monomial first, sine exponent second. q has
    # one bit per unpaired square root of det(X_i)det(Y_i).
    k = q.bit_count()
    return [tuple(2*t + (q >> (j//2) & 1) for j, t in enumerate(m)) + (h,)
            for m in simplex(d-k) for h in range(k % 2, d+1, 2)]


@lru_cache(None)
def index(d, q):
    return {u: i for i, u in enumerate(basis(d, q))}


@lru_cache(None)
def sums(d, q, e, r):
    to = index(d+e, q^r)
    m = np.array([[to[tuple(x+y for x, y in zip(u, v))] for v in basis(e, r)]
                  for u in basis(d, q)], np.int32)
    check(0 <= m.min() and m.max() < len(to), "convolution map")
    # Translating exponent tuples is injective in either argument.
    check(np.all(np.diff(np.sort(m, axis=0), axis=0) > 0) and
          np.all(np.diff(np.sort(m, axis=1), axis=1) > 0), "multiplicity bound")
    return m


def bracket():
    n = 2**98

    def f(m):
        return 384*m**4 + 138*m*m*n*n - n**4

    a, b = 0, n
    while b-a > 1:
        m = (a+b)//2
        if f(m) < 0:
            a = m
        else:
            b = m
    check(f(a) < 0 < f(b), "positive root not bracketed")
    return Fraction(a, n), Fraction(b, n)


def enclose(poly):
    low, high = bracket()
    bounds = [(low**i * 2**P4, high**i * 2**P4) for i in range(5)]
    groups = defaultdict(lambda: [Fraction(0), Fraction(0)])
    for k, v in poly.items():
        d, key = divmod(k, UNIT[12])
        x, y = bounds[d]
        groups[key][0] += v*(x if v > 0 else y)
        groups[key][1] += v*(y if v > 0 else x)
    out = {}
    for key, (x, y) in groups.items():
        m = round((x+y)/2)
        check(m-1 <= x <= y <= m+1 and abs(m) < 2**48, "initial interval")
        a = powers(key)
        q = a[0] % 2 + 2*(a[2] % 2)
        if q not in out:
            out[q] = np.zeros((len(basis(4, q)),)*2 + (2,), np.int64)
        i = index(4, q)[a[:4]+(a[9],)]
        j = index(4, q)[a[4:8]+(a[11],)]
        check(a[8]+a[9] == a[10]+a[11] == 4 and not out[q][i, j, 1], "angle encoding")
        out[q][i, j] = m, 1
    return out


def size(a):
    # The constructor gives |m|+r < 2^49, and pack enforces < 2^62.
    check(a.dtype == np.int64 and a.shape == (len(a), len(a), 2)
          and a[:, :, 1].min() >= 0, "invalid interval block")
    return int((abs(a[:, :, 0])+a[:, :, 1]).max())


def convolution(lib, d, e, shift, *pairs):
    groups = defaultdict(list)
    for x, y, sign in pairs:
        for q, a in x.items():
            for r, b in y.items():
                m = sums(d, q, e, r)
                check(m.shape == (len(a), len(b)) and sign in (-1, 1), "convolution sizes")
                groups[q^r].append((a, b, m, sign))
    result = {}
    for h, blocks in groups.items():
        # At one target row and column, each smaller operand index
        # identifies at most one partner. Bound all partial sums as well.
        total = sum(size(a)*size(b)*min(len(a), len(b))**2 for a, b, _, _ in blocks)
        check(total < 2**124 and 0 < shift < 62, "accumulator bound")
        n = len(basis(d+e, h))
        check(n < 4096, "index range")
        z = np.empty((n, n, 2), np.int64)
        for start in range(0, n, 48):
            end = min(n, start+48)
            acc = np.zeros((end-start, n, 4), np.int64)
            for a, b, m, sign in blocks:
                lib.product(ptr(acc, 16), n, start, end, ptr(a), len(a), ptr(b), len(b), ptr(m), sign)
            check(lib.pack(ptr(acc, 16), ptr(z[start:end]), (end-start)*n, shift) == 0,
                  "repacking failed")
        print(f"degrees {d}+{e}, parity {h}, accumulator bound uses {total.bit_length()} bits",
              flush=True)
        result[h] = z
    return result


def resultant(lib):
    D, n0, n1, m0, m1 = verify()
    A = combine((4, D), (-1, n0), (-1, n1))
    B = combine((4, D), (-2, n1), (1, m1), (-1, m0))
    D, A, B, n, a = map(enclose, (D, A, B, n0, m0))
    p = convolution(lib, 4, 4, 2*P4-P8, (D, B, 1), (n, A, -1))
    q = convolution(lib, 4, 4, 2*P4-P8, (A, A, 1))
    return convolution(lib, 8, 4, P8+P4-P12, (p, B, 1), (q, a, 1))


@lru_cache(None)
def by_variable(d, k):
    ix = {m: i for i, m in enumerate(simplex(d+1))}
    return np.array([ix[tuple(t+(j == k) for j, t in enumerate(m))] for m in simplex(d)])


def cross(z, d, label):
    # Multiply by X_i0 Y_i1 + X_i1 Y_i0, with the eigenvalues as variables.
    n = len(simplex(d+1))
    out = np.zeros(z.shape[:2]+(n, n), np.int64)
    a, b = [by_variable(d, 2*label+i) for i in (0, 1)]
    for i, j in ((a, b), (b, a)):
        out[:, :, i[:, None], j[None, :]] += z
    return out


def lower(poly):
    """Lower coefficients of 8 times the resultant, in units of 2^-P12."""
    def grid(q):
        k = q.bit_count()
        d, n = 7-k % 2, len(simplex(12-k))
        m = poly[q]
        v = m[:, :, 0]-m[:, :, 1] if q == 0 else abs(m[:, :, 0])+m[:, :, 1]
        return v.reshape(n, d, n, d).transpose(1, 3, 0, 2)

    # At most 4 adjacent odd angular cells, weight <= 4, two spectral
    # monomials per single radical. Double radicals yield four monomials.
    limit = 8*size(poly[0]) + 32*(size(poly[1])+size(poly[2])) + 8*size(poly[3])
    check(limit < 2**63, "angular reduction overflow")
    out = 8*grid(0)
    both = cross(cross(grid(3), 10, 0), 11, 1)
    check(not np.any(both[[0, 6]]) and not np.any(both[:, [0, 6]]), "double radical at edge")
    out -= 2*both
    odd = cross(grid(1), 11, 0) + cross(grid(2), 11, 1)
    for r, s in product(range(6), repeat=2):
        cells = ((r, s), (r+1, s+1)) if (r, s) in ((0, 5), (5, 0)) else ((r, s+1), (r+1, s))
        weights = []
        for i, j in cells:
            w = 2
            if (r, s) in ((5, 0), (5, 1), (0, 5), (1, 5)):
                w = 1 if i == 6 or j == 6 else 4
            check(i not in (0, 6) or j not in (0, 6), "corner used")
            weights.append(w)
            out[i, j] -= w*odd[r, s]
        check(weights[0]*weights[1] == 4 and tuple(map(sum, zip(*cells))) == (2*r+1, 2*s+1),
              "geometric-mean split")
    return out


@lru_cache(None)
def substitution(order):
    """Return a nonnegative row-addition plan for descending ordered gaps."""
    monomials = simplex(12, len(order))
    ix = {u: i for i, u in enumerate(monomials)}
    steps = []
    sums = [1]*len(ix)
    for i, j in zip(order, order[1:]):
        # Replace variable i by i+j. For every fixed set of other powers,
        # check the full coefficient map independently against the binomial.
        rows = [[int(u[i] == a) for a in range(13)] for u in monomials]
        for b in range(12):
            for u in sorted(monomials, key=lambda a: -a[i]):
                if u[i] < b or not u[j]:
                    continue
                v = list(u)
                v[i] += 1
                v[j] -= 1
                target, source = ix[u], ix[tuple(v)]
                steps.append((target, source))
                sums[target] += sums[source]
                rows[target] = list(map(int.__add__, rows[target], rows[source]))
        for u, row in zip(monomials, rows):
            check(row == [comb(a, u[i]) if a <= u[i]+u[j] else 0 for a in range(13)],
                  "binomial map")
    check(max(sums)**2 * 2**63 < 2**126, "substitution overflow")
    return np.array(steps, np.int32)


def face(encoded, count):
    """All negative terms must lie in a common three-variable face."""
    m, r = encoded[:, :, 0], encoded[:, :, 1]
    left, right = np.where((m < 0) | ((m == 0) & (r < 0)))
    check(count == len(left), "negative coefficient count")
    basis4 = np.array(simplex(12))
    choices = [k for k in (1, 3) if not (basis4[left, k].any() or basis4[right, k].any())]
    check(choices, "no common zero exponent")
    drop = choices[0]
    ix = np.flatnonzero(basis4[:, drop] == 0)
    check([tuple(np.delete(basis4[j], drop)) for j in ix] == simplex(12, 3), "face indexing")
    sub = encoded[ix[:, None], ix[None, :]].astype(object)
    z = sub[:, :, 0]*2**55 + sub[:, :, 1]
    check(type(z[0, 0]) is int, "Python integer face arithmetic required")
    for x in permutations(range(3)):
        u = z.copy()
        for i, j in substitution(x):
            u[i] += u[j]
        if u.min() >= 0:
            continue  # All six right substitutions preserve nonnegativity.
        for y in permutations(range(3)):
            h = u.T.copy()
            for i, j in substitution(y):
                h[i] += h[j]
            check(h.min() >= 0, "unresolved coefficient on refined face")


def certify(lib, z):
    orders = [u for u in permutations(range(4))
              if u.index(0) < u.index(1) and u.index(2) < u.index(3)]
    n = len(simplex(12))
    check(len(orders) == 6 and z.shape == (7, 7, n, n) and n == 455, "grid dimension")
    a, b, encoded = [np.empty((n, n, 2), np.int64) for _ in range(3)]
    cells = [(r, s) for r, s in product(range(7), repeat=2)
             if r not in (0, 6) or s not in (0, 6)]
    stats = []
    for i, j in product(range(6), repeat=2):
        x, y = substitution(orders[i]), substitution(orders[j])
        check(len(x) == len(y), "plan length")
        bad = []
        for r, s in cells:
            f = z[r, s].copy()
            count = lib.check_order(ptr(f), n, ptr(x), ptr(y), len(x),
                                    ptr(a, 16), ptr(b, 16), ptr(encoded))
            check(count >= 0, "lossy encoding")
            if count:
                face(encoded, count)
                bad.append(count)
        stats.append((len(bad), sum(bad)))
        if bad:
            print(f"orders {i},{j}: {len(bad)} refined cells, {sum(bad)} negative before refinement",
                  flush=True)
    check(len(cells) == 45 and sorted(stats) == sorted(
        [(0, 0)]*24 + [(9, 25)]*4 + [(4, 96)]*2 + [(16, 743)]*4 + [(21, 524)]*2),
        "reference counts")
    print("Certified 36 x 45 noncorner polynomials, 150 refined cells, no negative remainder.")


def check_kernel(lib):
    """Cross-check both compiled operations with Python integer arithmetic."""
    # Dense signed inputs, rectangular operands, split output rows and
    # an accumulator wider than 64 bits. Injectivity holds in each slot.
    p, q = 6, 7
    n, shift = p+q-1, 48

    def block(t):
        return np.array([[[(-1)**(i+3*j)*(2**49+17*i-5*j), 2**29+i+2*j]
                          for j in range(t)] for i in range(t)], np.int64)

    a, b = block(p), block(q)
    where = np.add.outer(np.arange(p), np.arange(q)).astype(np.int32)
    rows = np.empty((n, n, 2), np.int64)
    for i in range(0, n, 3):
        buf = np.zeros((3, n, 4), np.int64)
        lib.product(ptr(buf, 16), n, i, i+3, ptr(a), p, ptr(b), q, ptr(where), -1)
        check(not lib.pack(ptr(buf, 16), ptr(rows[i:i+3]), n*3, shift), "packing cross-check")
    centers, radii = np.zeros((2, n, n), dtype=object)
    for i, j, k, l in product(range(p), range(p), range(q), range(q)):
        x, r = map(int, a[i, j])
        y, s = map(int, b[k, l])
        centers[i+k, j+l] -= x*y
        radii[i+k, j+l] += abs(y)*r+abs(x)*s+r*s
    unit = 2**shift
    for i, j in product(range(n), repeat=2):
        u, v = map(int, rows[i, j])
        check(2*abs(centers[i, j]-u*unit) <= unit
              and (radii[i, j]+abs(centers[i, j]-u*unit)+unit-1)//unit == v, "integer ball")

    n = len(simplex(12, 3))
    w = np.arange(n*n, dtype=np.int64).reshape(n, n)
    z = (w % 11-5)*(2**50+w)
    x, y = substitution((2, 0, 1)), substitution((1, 0, 2))
    a, b, out = [np.empty((n, n, 2), np.int64) for _ in range(3)]
    count = lib.check_order(ptr(z), n, ptr(x), ptr(y), len(x), ptr(a, 16), ptr(b, 16), ptr(out))
    expected = z.astype(object)
    for i, j in x:
        expected[i] += expected[j]
    for i, j in y:
        expected[:, i] += expected[:, j]
    check(count == np.count_nonzero(expected < 0) and count > 0
          and np.array_equal(out[:, :, 0].astype(object)*2**55+out[:, :, 1], expected),
          "integer substitution")
    print("Cross-checked convolution, packing and row operations in Python integers.", flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--cc", default="cc", help="C compiler executable")
    args = parser.parse_args()
    with kernel(args.cc) as lib:
        check_kernel(lib)
        certify(lib, lower(resultant(lib)))


if __name__ == "__main__":
    main()
