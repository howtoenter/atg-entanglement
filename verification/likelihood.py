"""Exact checks of the two transcript laws in paper/closure.pdf.

Measure GHZ in the X basis by diagonal filters. Only even parity has
source mass. At each step continue on the outcome favoring one odd
word, with a less likely letter suppressed by a factor of four in
squared amplitude. All other outcomes stop. Even if every leaf has
full local ranks, the likelihood on this path can be arbitrarily small.
"""
from dataclasses import dataclass
from fractions import Fraction as F
from itertools import product
from math import prod

WORDS = tuple(product((0, 1), repeat=3))
EVEN = tuple(w for w in WORDS if sum(w) % 2 == 0)
BETA = F(1, 32)
MU, RHO = BETA/2, BETA/8
D = len(WORDS)
KAPPA = (BETA/(4*D))**3/4


def check(ok, name):
    if not ok:
        raise AssertionError(name)


def weight(effect, word):
    return prod(x[a] for x, a in zip(effect, word))


@dataclass
class Node:
    effect: tuple
    children: tuple

    def __post_init__(self):
        self.p = sum(weight(self.effect, w) for w in EVEN)/4
        self.q = sum(weight(self.effect, w) for w in WORDS)/D
        self.z = self.p/self.q
        # A single-site marginal is diagonal, since any two letters fix
        # the third on the source support.
        self.tail = min(sum(weight(self.effect, w) for w in EVEN if w[i] == a)/4
                        for i, a in product(range(3), range(2)))
        if self.children:
            check(sum(v.p for v in self.children) == self.p, "source normalization")
            check(sum(v.q for v in self.children) == self.q, "reference normalization")
            check(sum(v.tail for v in self.children) <= self.tail, "minimum of three tails")
            self.bad = sum(v.bad for v in self.children)
        else:
            self.bad = self.p if self.tail < BETA*self.p else F(0)
        self.live = self.p > 0 and 4*self.bad <= self.p
        if self.live:
            check(self.tail >= MU*self.p, "live rank")
            for v in self.children:
                check(v.z >= MU*self.z, "live likelihood jump")

    def leaves(self):
        if not self.children:
            yield self
        for child in self.children:
            yield from child.leaves()

    def live_hit(self, x):
        if not self.live:
            return F(0)
        if self.z <= x:
            return self.q
        return sum((w.live_hit(x) for w in self.children), F(0))

    def audit(self):
        if self.live:
            leaves = list(self.leaves())
            total = F(0)
            for leaf in leaves:
                # Trace of the continuation, restricted to the current ranges.
                t = prod(sum(y/x for x, y in zip(u, v)) for u, v in zip(self.effect, leaf.effect))
                total += t
                if leaf.p > 0 and leaf.bad == 0:
                    check(leaf.q/self.q >= 4*KAPPA*(leaf.p/self.p-t/(4*D)),
                          "leaf comparison")
            check(total == D, "conditional trace budget")
        for child in self.children:
            child.audit()


def modify(e, i, pair):
    return e[:i]+(tuple(x*y for x, y in zip(e[i], pair)),)+e[i+1:]


def protocol(cycles, project):
    def read(e, j):
        if j == 3:
            return Node(e, ())
        return Node(e, tuple(read(modify(e, j, pair), j+1) for pair in ((0, 1), (1, 0))))

    def descend(e, j):
        if j == 3*cycles:
            return read(e, 0) if project else Node(e, ())
        i = j % 3
        keep = (F(1, 8), F(1, 2)) if i == 0 else (F(1, 2), F(1, 8))
        stop = tuple(1-x for x in keep)
        return Node(e, (descend(modify(e, i, keep), j+1), Node(modify(e, i, stop), ())))

    return descend(((F(1), F(1)),)*3, 0)


def audit_tree(cycles, project):
    root = protocol(cycles, project)
    check(root.p == root.q == 1, "root probabilities")
    root.audit()
    leaves = list(root.leaves())
    zero = sum((v.q for v in leaves if v.p == 0), F(0))
    if project:
        check(0 < zero and 0 < root.bad < F(1, 4), "rare rank loss")
    else:
        check(root.bad == zero == 0, "all leaves good")
    x, k = F(1), 0
    while k <= cycles:
        z = root.live_hit(x)
        tail = sum(v.q for v in leaves if v.z <= x)
        check(tail <= z+4*root.bad/(MU*x), "non-live charge")
        check(tail <= (1-KAPPA)**k+4*root.bad/(MU*x), "terminal likelihood")
        check(root.live_hit(RHO*x) <= (1-KAPPA)*z, "live recursion")
        x *= RHO
        k += 1
    return min(v.z for v in leaves), zero


def ghz_sep():
    # H = (I+sX)^tensor 3/(1+s^3) is diagonal in this basis.
    # Even Z shifts permute words within each parity class. The
    # orthogonal complement requires extra product records.
    for s in (F(1, 4), F(1, 2), F(3, 4)):
        extra = 2*s**3/(1+s**3)

        def effect(w):
            return prod(1+(-1)**i*s for i in w)/(1+s**3)
        for a in EVEN:
            check(sum(effect(tuple(x^y for x, y in zip(w, a))) for w in EVEN) == 4,
                  "target normalization")
        for w in WORDS:
            avg = sum(effect(tuple(x^y for x, y in zip(w, a))) for a in EVEN)/4
            check(avg+extra*(sum(w) % 2) == 1, "separable resolution")
        check(sum((-1)**sum(w)*effect(w) for w in WORDS)/8 == extra/2, "off-diagonal")
        check(sum(extra*(sum(w) % 2) for w in EVEN) == 0, "source annihilation")


def verify(full):
    n = 16 if full else 6
    z, _ = audit_tree(n, False)
    _, q = audit_tree(n, True)
    y = F(1, 4**n)
    check(z == 2*(3*y+y**3)/(1+y)**3 and z < RHO**(n//5), "rare full-rank transcript")
    ghz_sep()
    return {"cycles": n, "minimum_all_good": str(z), "null_reference_mass": str(q),
            "ghz_separable_parameters": 3}


if __name__ == "__main__":
    print(verify(True))
