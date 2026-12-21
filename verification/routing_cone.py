"""Exact integer certificate for the four-laboratory Bell demand theorem.

From 25 inequalities and coordinate signs, enumerate the extreme rays,
cover by simplicial cones, check the determinants and every possible
nonzero fundamental-parallelepiped remainder, and resolve square vectors.
Python 3.10+ standard library. No LP solver or floating point is used.
"""
from __future__ import annotations

from collections import Counter
from functools import lru_cache
from itertools import permutations, product
from math import gcd
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import routing as planner

EDGES = ((0, 1), (2, 3), (0, 2), (1, 3), (0, 3), (1, 2))
AXES = [tuple(int(i == j) for i in range(9)) for j in range(9)]
ZERO = (0,)*9


def require(cond, msg):
    if not cond:
        raise AssertionError(msg)


def charges(v):
    # Independent evaluation in the order used by the certificate.
    a, b, c, ab, cd, ac, bd, ad, bc = v
    m = a+b+c
    x = v[3:]
    t = sum(x)
    slack = [m-ab-ac-ad, m-ab-bd-bc, m-cd-ac-bc, m-cd-bd-ad]
    slack += [2*m-t-z for z in v]
    slack += [2*m-t+k-x[2*i]-x[2*i+1] for i, k in enumerate(v[:3])]
    slack += [2*m-t-k+x[2*i]+x[2*i+1] for i, k in enumerate(v[:3])]
    slack += [2*m-t-v[i//2]+z for i, z in enumerate(x)]
    return tuple(slack)


ROWS = tuple(zip(*(charges(v) for v in AXES)))


def permute(v, p):
    indices = [EDGES.index(tuple(sorted((p[a], p[b])))) for a, b in EDGES]
    return tuple(v[j//2] for j in indices[::2])+tuple(v[3+j] for j in indices)


def orbit(v):
    return {permute(v, p) for p in permutations(range(4))}


def dot(a, b):
    return sum(i*j for i, j in zip(a, b))


def sub(a, b):
    return tuple(i-j for i, j in zip(a, b))


def conform(v, h):
    return all(min(0, a) <= b <= max(0, a) for a, b in zip(v, h))


def feasible(v):
    return min(v[:3]+charges(v)) >= 0


def clip(sign):
    # Begin with the nine signed coordinate rays and their active rows.
    rays = {tuple(a*b for a, b in zip(e, sign)): 511 ^ (1 << i)
            for i, e in enumerate(AXES)}
    for k, row in enumerate(ROWS, 9):
        level = {v: dot(row, v) for v in rays}
        above = [v for v in rays if level[v] > 0]
        below = [v for v in rays if level[v] < 0]
        keep = {v: mask | ((1 << k) if level[v] == 0 else 0)
                for v, mask in rays.items() if level[v] >= 0}
        for u in above:
            for v in below:
                common = rays[u] & rays[v]
                if common.bit_count() < 7:
                    continue
                # A two-face contains exactly its two extreme rays.
                if any(common & mask == common for w, mask in rays.items() if w != u and w != v):
                    continue
                w = tuple(level[u]*b-level[v]*a for a, b in zip(u, v))
                g = gcd(*w)
                keep[tuple(a//g for a in w)] = common | (1 << k)
        rays = keep
    for v, mask in rays.items():
        slacks = tuple(x*y for x, y in zip(v, sign))+charges(v)
        require(min(slacks) >= 0 and gcd(*v) == 1, "feasible primitive ray")
        require(mask == sum(1 << i for i, a in enumerate(slacks) if a == 0), "active set")
    return rays


def cover(rays):
    vs = sorted(rays, key=lambda v: (sum(v[:3]), -sum(v[3:]), tuple(-i for i in v)))
    walls = [frozenset(j for j, v in enumerate(vs) if (rays[v] >> i) & 1)
             for i in range(9+len(ROWS))]

    @lru_cache(maxsize=None)
    def descend(face, dim):
        require(len(face) >= dim > 0, "dimension")
        if len(face) == dim:
            return (tuple(sorted(face)),)
        pivot = min(face)
        parts = {face & wall for wall in walls if pivot not in wall}
        facets = [p for p in parts if p and not any(p < q for q in parts)]
        require(facets, "no wall away from the pivot")
        return tuple((pivot,)+t for f in facets for t in descend(f, dim-1))

    for s in descend(frozenset(range(len(vs))), 9):
        yield tuple(vs[i] for i in s)


def absolute_det(rows):
    # Integer Euclidean row elimination. Row swaps only affect the sign.
    a = [list(row) for row in rows]
    det = 1
    for j in range(9):
        for i in range(j+1, 9):
            while a[i][j]:
                if not a[j][j] or abs(a[i][j]) < abs(a[j][j]):
                    a[i], a[j] = a[j], a[i]
                if a[i][j]:
                    q = a[i][j] // a[j][j]
                    for k in range(j, 9):
                        a[i][k] -= q*a[j][k]
        det *= a[j][j]
    return abs(det)


def remainder(rows):
    # An index-two basis has one nontrivial mod-two dependency.
    by_pivot, masks = {}, []
    for i, v in enumerate(rows):
        bits = sum((x % 2) << k for k, x in enumerate(v))
        mask = 1 << i
        while bits:
            key = bits.bit_length()
            if key not in by_pivot:
                by_pivot[key] = bits, mask
                break
            bits ^= by_pivot[key][0]
            mask ^= by_pivot[key][1]
        if not bits:
            masks.append(mask)
    require(len(masks) == 1, "unique dependence")
    twice = tuple(sum(a for j, a in enumerate(col) if (masks[0] >> j) & 1)
                  for col in zip(*rows))
    require(all(a % 2 == 0 for a in twice) and any(twice), "mod-two representative")
    return tuple(a//2 for a in twice)


def decompose(v, library):
    out = []
    while any(v):
        for h in library:
            if conform(v, h) and feasible(sub(v, h)):
                out.append(h)
                v = sub(v, h)
                break
        else:
            raise AssertionError(("missing remainder", v))
    return out


def verify_cone(verbose=False):
    require(len(ROWS) == 25 and len(set(ROWS)) == 25, "25 different tests")
    # Comparing all basis columns proves equality of the two linear maps.
    # Use the named ordering from limits(), then compare the sets of rows.
    public_rows = tuple(zip(*(tuple(b-a for _, a, b in planner.limits(v)) for v in AXES)))
    require(Counter(public_rows) == Counter(ROWS), "the planner tests the same inequalities")
    templates = tuple(v for key, v in planner.STEPS.items() if key != planner.DOUBLE)
    atoms = sorted(set().union(*(orbit(v) for v in templates)))
    require(len(templates) == 27 and len(atoms) == 267, "orbit counts")
    require(set(atoms) == {h for h, _ in planner.BASIS}, "planner coverage")
    require(all(feasible(v) and 1 <= 2*sum(v[:3])-sum(v[3:]) <= 2 for v in atoms),
            "primitive feasibility and height")
    for v in atoms:
        require(not any(v != h and conform(v, h) and feasible(sub(v, h)) for h in atoms),
                "conformal indecomposability")
    patterns = {max(orbit((0,)*3+t))[3:] for t in product((0, 1), repeat=6)}
    require(len(patterns) == 11, "all stock sign classes")
    table = []
    for neg in sorted(patterns, key=lambda a: (sum(a), tuple(-j for j in a))):
        sign = (1, 1, 1)+tuple(1-2*i for i in neg)
        rays = clip(sign)
        require(set(rays).issubset(atoms), "rays included")
        dets, residues = Counter(), set()
        for s in cover(rays):
            det = absolute_det(s)
            require(det in (1, 2), ("determinant", det))
            dets[det] += 1
            if det == 2:
                residues.add(remainder(s))
        for v in sorted(residues):
            require(feasible(v) and all(i*j >= 0 for i, j in zip(sign, v)),
                    "residue lies in the orthant")
            decompose(v, atoms)
        row = ["".join(map(str, neg)), len(rays), dets[1], dets[2], len(residues)]
        table.append(row)
        if verbose:
            print(*row)
    squares = orbit(planner.STEPS["square"])
    checks = 0
    for sq in squares:
        for h in atoms:
            if not sum(h[:3]) or any(i*j < 0 for i, j in zip(sq, h)):
                continue
            v = tuple(i+j for i, j in zip(sq, h))
            pieces = planner._without_square(v)
            require(pieces and all((w in atoms and w not in squares) or
                    (w in planner.LIBRARY and planner.LIBRARY[w][0] == planner.DOUBLE)
                    for w in pieces), "square resolution")
            require(all(conform(v, w) for w in pieces) and tuple(map(sum, zip(*pieces))) == v,
                    "costs in square resolution")
            checks += 1
    require(checks == 87, "all aligned square and nonempty-source cases")
    return {"sign_classes": table, "simplicial_cones": sum(t[2]+t[3] for t in table),
            "determinant_two": sum(t[3] for t in table), "primitive_vectors": len(atoms),
            "absorption_cases": checks}


if __name__ == "__main__":
    print(verify_cone(True))
