"""Independent five-T census by amplitudes in the graph eigenbases.

Requires NumPy. No imports from the main enumeration. We use every
flag and do not prune by the cut bound. This also checks that the
representatives cover all 75,735 unsigned stabilizers under elementary
local Cliffords and wire permutations, without using a graph theorem.
"""
from collections import Counter
from itertools import product
from math import prod

import numpy as np


REPRESENTATIVES = [(0, 0, 0, 0, 0), (2, 1, 0, 0, 0), (6, 1, 1, 0, 0),
                   (14, 1, 1, 1, 0), (30, 1, 1, 1, 1), (8, 4, 2, 1, 0),
                   (10, 5, 2, 1, 0), (24, 4, 2, 1, 1), (26, 5, 2, 1, 1),
                   (20, 12, 3, 2, 1), (24, 20, 10, 5, 3)]


def check(ok, note):
    if not ok:
        raise ArithmeticError(note)


def basis(rows):
    """Canonical basis for a group of Pauli labels, modulo signs."""
    t = list(rows)
    j = 0
    for bit in (1, 2, 4, 8, 16, 32, 64, 128, 256, 512):
        for k in range(j, 5):
            if t[k] & bit:
                t[j], t[k] = t[k], t[j]
                for l in range(5):
                    if l != j and t[l] & bit:
                        t[l] ^= t[j]
                j += 1
                break
        if j == 5:
            break
    check(j == 5, "dependent generators")
    return tuple(t)


def generators():
    for k in range(5):
        yield [x ^ ((((x >> k) ^ (x >> (5+k))) & 1) * (33 << k)) for x in range(1024)]
        yield [x ^ ((x & (1 << k)) << 5) for x in range(1024)]
    for k in range(4):
        yield [x ^ (((x ^ (x >> 1)) & (33 << k))*3) for x in range(1024)]


def cover():
    tables = list(generators())
    seen = set()
    sizes = []
    for g in REPRESENTATIVES:
        t = basis((1 << j) | (z << 5) for j, z in enumerate(g))
        check(t not in seen, "duplicated class")
        n0 = len(seen)
        seen.add(t)
        todo = [t]
        while todo:
            a = todo.pop()
            for table in tables:
                t = basis(table[x] for x in a)
                if t not in seen:
                    seen.add(t)
                    todo.append(t)
        sizes.append(len(seen)-n0)
    check(len(seen) == prod((1 << i)+1 for i in range(1, 6)), "incomplete cover")
    return sizes


def subgroups():
    """Build the subgroups of graph syndrome shifts by adjoining one element."""
    current = {(0,)}
    while current:
        yield from sorted(current)
        current = {tuple(sorted(list(h)+[x ^ v for v in h]))
                   for h in current for x in range(1, 32) if x not in h}


def transform(g):
    # Rows are graph eigenvectors without 1/sqrt(32).
    w = np.array([[(-1)**((a & b).bit_count()) for a in range(32)] for b in range(32)],
                 dtype=np.int64)
    check(np.array_equal(w @ w.T, 32*np.eye(32)), "character orthogonality")
    for j, row in enumerate(g):
        for k in range(j):
            if row >> k & 1:
                v = (1 << j) | (1 << k)
                w[:, [x for x in range(32) if x & v == v]] *= -1
    return w


def pauli_products():
    # Pairs store real and imaginary coefficients.
    factors = [((1, 0), (1, 0)), ((1, 0), (0, 1)), ((1, 0), (0, 0))]
    states = []
    for axes in product(factors, repeat=5):
        v = [(1, 0)]
        for col in axes:
            v = [(a*c-b*d, b*c+a*d) for c, d in col for a, b in v]
        states.append(v)
    return np.array(states, dtype=np.int64).transpose(2, 0, 1)


def times(x, y):
    """Multiply in Z[w] with w^4 = -1."""
    a, b, c, d = x
    u, v, t, s = y
    return (a*u-b*s-c*t-d*v, a*v+b*u-c*s-d*t, a*t+b*v+c*u-d*s, a*s+b*t+c*v+d*u)


def magic_products():
    # SH|T>, H|T*>, |T>. All nonzero Bloch coordinates are positive.
    families = [((1, 1, 0, 0), (0, 0, 1, -1), 4),
                ((1, 0, 0, -1), (1, 0, 0, 1), 4),
                ((1, 0, 0, 0), (0, 1, 0, 0), 2)]
    states = []
    norms = []
    for axes in product(families, repeat=5):
        v = [(1, 0, 0, 0)]
        for col in axes:
            v = [times(a, c) for c in col[:2] for a in v]
        states.append(v)
        norms.append(prod(col[2] for col in axes))
    return np.array(states, dtype=np.int64).transpose(2, 0, 1), np.array(norms)[:, None]


def positive(a, b):
    return ((a >= 0) & ((b > 0) | ((b <= 0) & (a*a > 2*b*b)))) | (
        (a < 0) & (b > 0) & (a*a < 2*b*b))


def verify():
    print("Unsigned local Clifford orbit sizes", cover(), flush=True)
    all_h = list(subgroups())
    check(len(all_h) == 374, "missing syndrome subgroups")
    singles = pauli_products()
    magic, norm = magic_products()
    raw = Counter()
    tags = Counter()
    count = 0
    for g in REPRESENTATIVES:
        matrix = transform(g)
        u, v = singles @ matrix.T
        hits = u*u+v*v
        peak = hits.max(axis=1, keepdims=True)
        check(np.all((hits == 0) | (hits == peak)), "product support not flat")
        # Translate one support element to zero by a product of Z operators.
        offsets = np.argmax(hits, axis=1)
        support = np.take_along_axis(hits, offsets[:, None] ^ np.arange(32), 1) != 0
        a, b, c, d = magic @ matrix.T
        x = 8*(a*a+b*b+c*c+d*d)
        y = 8*(a*b+b*c+c*d-a*d)
        check(np.all(x % norm == 0) and np.all(y % norm == 0), "bad denominator")
        x, y = x//norm, y//norm
        check(np.all(x.sum(1) == 256) and np.all(y.sum(1) == 0), "normalization")
        check(not positive(-x, -y).any(), "negative mass")
        for group in all_h:
            base = int(support[:, group].sum(axis=1).min())
            r, h = 6-len(group).bit_length(), base.bit_length()-1
            check(base == 1 << h, "nonuniform stabilizer projection")
            # Sum the amplitudes squared over the entire syndrome coset.
            lookup = np.arange(32)[:, None] ^ group
            p, q = x[:, lookup].sum(2), y[:, lookup].sum(2)
            check(np.all(np.abs(base*x-p) <= 8192) and np.all(np.abs(base*y-q) <= 8192),
                  "64-bit comparison bound")
            better = positive(base*x-p, base*y-q)
            count += better.size
            for i, j in zip(*np.nonzero(better)):
                check(p[i, j] % len(group) == 0 and q[i, j] % len(group) == 0, "mass denominator")
                code = int(p[i, j]//len(group)), int(q[i, j]//len(group))
                raw[r, h, int(x[i, j]), int(y[i, j]), *code] += 1
                # Fourier transform of the syndrome probabilities.
                # Each nonzero check has two sign flips per supported
                # qubit among the single-site X, Y, Z product conjugations.
                pattern = []
                for mask in range(1, 32):
                    if any((mask & z).bit_count() % 2 for z in group):
                        continue
                    signs = [(-1)**((mask & (j ^ z)).bit_count()) for z in range(32)]
                    a, b = int(x[i] @ signs), int(y[i] @ signs)
                    if a or b:
                        flips = sum((mask & shift).bit_count() % 2 for loc, ngh in enumerate(g)
                                    for shift in (1 << loc, ngh, ngh ^ (1 << loc)))
                        wt = flips//2
                        check(flips == 2*wt and a*b == 0 and abs(a+b) == 256 >> ((wt+1)//2)
                              and (a == 0) == (wt % 2 == 1), "visible weight")
                        pattern.append(wt if a+b > 0 else -wt)
                tags[code, tuple(sorted(pattern))] += 1
    check(raw == {(2, 1, 16, 8, 8, -2): 2, (2, 1, 10, 7, 4, 0): 60,
                  (2, 1, 18, 9, 8, -1): 60, (1, 2, 18, 9, 8, -1): 12,
                  (2, 1, 26, 7, 10, -1): 4}, "unexpected rows")
    check(tags == {((8, -2), (-5, -5)): 2, ((4, 0), (-4, -4)): 60,
                   ((8, -1), (-5,)): 72, ((10, -1), (-5, 4)): 4}, "tag mismatch")
    print("All oriented flags", count, "positive", sum(raw.values()))
    print("r,h,ray real and radical,code real and radical", sorted(raw.items()))


if __name__ == "__main__":
    verify()
