"""Classify improving leaves for the eight-qubit example in gap.pdf.

Three independent pieces: group the five resource slots, lift the two
checks to the physical source, and enumerate positive arrays with a marked
first check. All arithmetic is integral, including comparisons in Q(sqrt(2)).
Python 3.10+, standard library only.
"""
from __future__ import annotations

from collections import Counter
from dataclasses import dataclass
from functools import lru_cache, total_ordering
from itertools import combinations, permutations, product
from math import gcd
from operator import index

from magic import characters, gaps, graphs, positive, record, require, subspaces, words


@total_ordering
@dataclass(frozen=True, eq=False)
class Quad:
    """(a + b sqrt(2))/d, d positive. No floating point in decisions."""
    a: int
    b: int = 0
    d: int = 1

    def __post_init__(self):
        a, b, d = map(index, (self.a, self.b, self.d))
        require(d, "zero denominator")
        f = gcd(a, b, d)*(1 if d > 0 else -1)
        for k, v in zip("abd", (a, b, d)):
            object.__setattr__(self, k, v//f)

    @staticmethod
    def of(t):
        return t if isinstance(t, Quad) else Quad(t)

    def __add__(self, t):
        t = Quad.of(t)
        return Quad(self.a*t.d+self.d*t.a, self.b*t.d+self.d*t.b, self.d*t.d)

    __radd__ = __add__

    def __neg__(self):
        return Quad(-self.a, -self.b, self.d)

    def __sub__(self, t):
        return self + (-Quad.of(t))

    def __rsub__(self, t):
        return (-self) + t

    def __mul__(self, t):
        t = Quad.of(t)
        return Quad(self.a*t.a+2*self.b*t.b, self.a*t.b+self.b*t.a, self.d*t.d)

    __rmul__ = __mul__

    def __truediv__(self, t):
        t = Quad.of(t)
        return self*Quad(t.d*t.a, -t.d*t.b, t.a*t.a-2*t.b*t.b)

    def __rtruediv__(self, t):
        return Quad.of(t)/self

    def __eq__(self, t):
        if not isinstance(t, (Quad, int)):
            return NotImplemented
        t = Quad.of(t)
        return (self.a, self.b, self.d) == (t.a, t.b, t.d)

    def __hash__(self):
        return hash(self.a) if not self.b and self.d == 1 else hash((self.a, self.b, self.d))

    def __lt__(self, t):
        z = Quad.of(t)-self
        return positive(z.a, z.b)

    def coeffs(self):
        return [self.a, self.b, self.d]


RT = Quad(0, 1)
V = RT-1
OPTIMUM = 19*(2+RT)/128
HALF = Quad(1, 0, 2)
PRICES = (Quad(0), Quad(1, 0, 4), (4*RT-3)/6)
VERTICES = ((Quad(0), Quad(0)), ((4-RT)/8, (2+RT)/16),
            ((6-RT)/8, (4+RT)/16), ((30-RT)/32, 9*(2+RT)/64), (Quad(1), OPTIMUM))


def points(z):
    return tuple(j for j in range(32) if z >> j & 1)


def partitions(n):
    if not n:
        yield ()
        return
    bit = 1 << (n-1)
    for p in partitions(n-1):
        yield (*p, bit)
        for i, part in enumerate(p):
            yield p[:i]+(part | bit,)+p[i+1:]


def clash(w, i, j):
    """Bit mask of the sites where the two Pauli factors anticommute."""
    return sum(1 << k for k, (a, b) in enumerate(zip(w[i][2], w[j][2]))
               if a and b and a != b)


def lab_partitions(w, s):
    possible = {p for p in partitions(5) if len(p) in (3, 4)}
    for u in subspaces(5, 3):
        if u & s != 1:
            continue
        masks = {clash(w, i, j) for i, j in combinations(points(u), 2)}
        # Such a complement could be completed at each lab to a stabilizer
        # basis. Projecting that product onto S would give the target ray.
        ok = {x for x in range(1, 32) if all((m & x).bit_count() % 2 == 0 for m in masks)}
        possible = {p for p in possible if not ok.issuperset(p)}
    return sorted(possible)


def inspect_partition(w, s, p, missing):
    u = points(s)[1:]
    anti = clash(w, u[0], u[1])
    bad = [j for j in p if (j & anti).bit_count() % 2]
    if bad:
        require(sum(j.bit_count() == 1 for j in bad) >= 2, "unexpected local pairing")
        return "excluded"
    kinds, missed = [], []
    for j in p:
        tags = []
        for x in u:
            size = (w[x][1] & j).bit_count()
            if size == 0:
                missed.append(x)
                continue
            visible = all(a != b for i, (a, b) in enumerate(zip(w[x][2], missing))
                          if j >> i & 1)
            tags.append(size if visible else -size)
        tag = tuple(sorted(tags))
        if j.bit_count() == 1:
            require(tag == (1, 1), "one-slot filter")
            kinds.append("S")
        else:
            require(j.bit_count() == 2 and tag in ((-2, 2, 2), (1, 1, 2)),
                    "two-slot filter")
            kinds.append("B" if min(tag) < 0 else "P")
    require(len(set(missed)) == len(missed), "coincident null restrictions")
    # These are exactly the ray checks diagonal in this product of bases.
    diag = [x for x in range(32) if all((clash(w, x, y) & j).bit_count() % 2 == 0
                                       for y in u for j in p)]
    require(len(diag) == 8 and all(w[x][1].bit_count() >= 3 for x in diag if x),
            "affine four-point support")
    return "".join(sorted(kinds))


def check_partitions():
    counts = Counter()
    total = 0
    for g, _ in graphs(5):
        w = list(words(g))
        flags = [s for s, r, h, k in gaps(w) if (r, h, k) == (2, 1, 0)]
        if not flags:
            continue
        tables = {}
        # characters yields 32 sign assignments per missing-axis tuple.
        for n, (ray, signed) in enumerate(characters(w)):
            for s in flags:
                if not record(s, 2, 1, ray, signed):
                    continue
                total += 1
                if s not in tables:
                    tables[s] = lab_partitions(w, s)
                missing = [1+(n//32)//3**j % 3 for j in reversed(range(5))]
                for p in tables[s]:
                    counts[inspect_partition(w, s, p, missing)] += 1
    require(total == 126, "positive two-check orientations")
    return dict(sorted(counts.items()))


# Unsigned Paulis on the physical source, in A,A,B,B,C,D,D,D order.
LABS = tuple(257*m for m in (3, 12, 16, 224))


def pauli(s):
    return sum((1 << i)*((p & 1)+256*(p >> 1))
               for i, p in enumerate(map("IXZY".index, s)))


def anti(x, y):
    return ((x & (y >> 8)).bit_count() + (y & (x >> 8)).bit_count()) % 2


def span(basis):
    v = [0]
    for x in basis:
        v.extend(a ^ x for a in v[:])
    return tuple(v)


SOURCE = span(map(pauli, ("ZIZIIIII", "XIXIZIII", "IIIIZZII", "ZIIIXXII",
                          "IZIIIIZI", "IXIIIIXI", "IIIZIIIZ", "IIIXIIIX")))
STAB = set(SOURCE)


def project(s, p):
    t = [x for x in s if not anti(x, p)]
    return s if len(t) == len(s) else set(t+[x ^ p for x in t])


def normal(a, b, p, h):
    return tuple(sorted((a, b, a ^ b))), h, min(p ^ v for v in span((a, b, h)))


def canonical_planes():
    # Two generators of K, the extra parity, the possible D-only check.
    models = (("ZZZIIIZI", "IIIZIIIZ", "ZZIZIIII", "IIIIIIII"),
              ("IZIIIIZI", "ZIZZIIIZ", "IZZZIIII", "IIIIIIII"),
              ("ZIZIIIII", "IZIZIIZZ", "ZZIZIIII", "IIIIIIII"),
              ("ZZZZIIZZ", "XXXXIZXX", "YYXXIIII", "IIIIIIZZ"))

    def rotate(s, x, y):
        letters = ("IXYZ", "I"+x, "IXYZ", "I"+y, "IXYZ", "IXYZ", "I"+x, "I"+y)
        return pauli("".join(a["IXYZ".index(l)] for l, a in zip(s, letters)))

    axes = ["".join(a) for a in permutations("XYZ")]
    out = {}
    for j, model in enumerate(models):
        for x, y in product(axes, repeat=2):
            key = normal(*(rotate(t, x, y) for t in model))
            require(out.setdefault(key, j) == j, "overlapping model types")
    return out


def abc_compatible(s):
    for x in s:
        if not x or x & LABS[3]:
            continue
        if x & LABS[2] or not x & LABS[0] or not x & LABS[1]:
            return False
    return True


def check_lifts():
    expected, found = canonical_planes(), set()
    planes = trials = 0
    for a, b in combinations(sorted(SOURCE[1:]), 2):
        if b > a ^ b:
            continue
        planes += 1
        if any(anti(a & m, b & m) for m in LABS):
            continue
        k = (a, b, a ^ b)
        factors = [{x & m for x in k} - {0} for m in LABS]
        r = tuple(len(f).bit_length() for f in factors)
        if not r[0]*r[1]*r[3] or sum(r) not in (5, 6):
            continue
        extra = sum(r) == 6
        if extra and r[3] != 2:
            continue
        readouts = span(x for f in factors for x in sorted(f)[:2])
        if len(STAB.intersection(readouts)) != 4:
            continue
        for h in sorted(factors[3]) if extra else (0,):
            slots = list(r)
            slots[3] -= int(extra)
            kernels = [next(i for i, x in enumerate(k) if x & LABS[l] in (0, h))
                       for l in range(4) if slots[l] == 1]
            if len(set(kernels)) != len(kernels):
                continue
            null = span((a, b, h))
            for p in readouts:
                if p == 0 or p != min(p ^ y for y in null):
                    continue
                if not anti(p, SOURCE[2]) or anti(p, SOURCE[1]):
                    continue
                trials += 1
                if abc_compatible(project(project(STAB, h), p)):
                    found.add(normal(a, b, p, h))
    require(planes == 10795 and found == set(expected), "physical plane census")
    counts = Counter(expected[x] for x in found)
    require(counts == {0: 9, 1: 9, 2: 9, 3: 36}, "physical plane types")
    return {"planes": planes, "parities_tested": trials,
            "survivors_A_B_D_Dextra": [counts[i] for i in range(4)]}

BITS = tuple(product(range(2), repeat=3))


def sq(x):
    return x*x


def mass(v):
    return sum(map(sq, v))


def flip(a, bit):
    return tuple(a[i ^ bit] for i in range(len(a)))


def sibling_key(w, i):
    """Order with i first. Translate the three bits or exchange A and B."""
    def ordered(j, k):
        out = [None]*8
        for z, a in zip(BITS, w):
            out[4*z[i]+2*z[j]+z[k]] = a
        return out
    j, k = [l for l in range(3) if l != i]
    return max(flip(u, b) for u in (ordered(j, k), ordered(k, j)) for b in range(8))


def weights(s, a, b):
    return tuple(s[x ^ y]*a[2*x+z]*b[2*y+z] for x, y, z in BITS)


def overlap(w):
    return max(sq(sum(t for t, bits in zip(w, BITS) if sum(bits) % 2 == p))
               for p in (0, 1))/4


def check_tag(expectation):
    tags = {Quad(0): 0, Quad(1, 0, 4): 4, Quad(-1, 0, 4): -4, -RT/8: -5}
    require(expectation in tags, "unexpected first-check expectation")
    return tags[expectation]


def arrangements():
    bell = sorted(set(permutations((Quad(0), Quad(1), Quad(1), RT))))
    split = sorted(set(permutations((V*V, V, V, Quad(1)))))
    # A simultaneous exchange of the pair tables is harmless, but we
    # include both orders so that the score also covers a marked first bit.
    for s in ((V, Quad(1)), (Quad(1), V)):
        for a, b in product(bell+split, repeat=2):
            if a in bell or b in bell:
                yield s, a, b


@lru_cache(None)
def marked():
    """(positive F ceiling, first check, tag, good share, opposite array).

    The three checks, in order, are equality of the z bits, agreement of
    the single bit with x+y, and their sum. The sign change at the second
    check is displayed on one or two local readouts, preserving the first.
    """
    out = set()
    counts = Counter()
    for s, a, b in arrangements():
        w = weights(s, a, b)
        good = mass(w)
        score = overlap(w)
        if 2*score <= good:
            continue
        gain = score/good
        counts[gain] += 1
        for h, (s1, b1) in enumerate(((flip(s, 1), b), (s, flip(b, 1)), (s, flip(b, 3)))):
            other = weights(s1, a, b1)
            both = good+mass(other)
            tag = check_tag(2*both/(mass(s)*mass(a)*mass(b))-1)
            for i in range(3):
                out.add((gain, h, tag, good/both, sibling_key(other, i)))
    expected = {(26+7*RT)/(8*(10-RT)): 16, (18+9*RT)/(8*(8-RT)): 32,
                (10+7*RT)/32: 48, (16+8*RT)/(8*(8-2*RT)): 8}
    require(counts == expected, "positive-array census")
    return tuple(sorted(out))


def census():
    parts = check_partitions()
    require(parts == {"BBS": 72, "BPS": 180, "BSSS": 60, "excluded": 324},
            "partition census")
    rows = marked()
    return {"partitions": parts, **check_lifts(), "arrays": 104,
            "marked_types": len(rows), "sibling_arrays": len({r[-1] for r in rows})}


if __name__ == "__main__":
    print(census())
