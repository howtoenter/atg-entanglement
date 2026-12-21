"""A second integer proof. Only addition and halfspace tests are needed.

The separate Lean lemma RoutingCone.halfspace proves that the checked
replacement condition implies generation on the retained side. This file
constructs and checks that finite hypothesis without any triangulation.
"""
from itertools import product, permutations
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from routing import LABS, LIBRARY, limits, relabel

AXES = tuple(tuple(int(i == j) for i in range(9)) for j in range(9))
FORMS = tuple(zip(*(tuple(cap-val for _, val, cap in limits(v)) for v in AXES)))


def require(valid, what):
    if not valid:
        raise AssertionError(what)


def add(v, w):
    return tuple(x+y for x, y in zip(v, w))


def charge(row, v):
    return sum(x*y for x, y in zip(row, v))


def fits(u, v):
    return (min(0, v[-1]) <= u[-1] <= max(0, v[-1])
            and all(a <= b for a, b in zip(u[:-1], v[:-1])))


def intersect(sign, initial, before, form):
    def values(v):
        return tuple(i*j for i, j in zip(sign, v))+tuple(charge(f, v) for f in before)+(charge(form, v),)

    def height(v):
        return sum(abs(x) for x in v)

    # Find a finite candidate closure. The proof only uses the checks below.
    table = {v: values(v) for v in initial}
    fresh = set(initial)
    while fresh:
        plus = [v for v, a in table.items() if a[-1] > 0]
        minus = [v for v, a in table.items() if a[-1] < 0]
        sums = {add(u, v) for u in plus for v in minus if u in fresh or v in fresh}
        fresh = set()
        for v in sorted(sums, key=lambda t: (height(t), t)):
            scores = values(v)
            if not any(fits(a, scores) for a in table.values()):
                table[v] = scores
                fresh.add(v)
    require(set(initial) <= set(table), "old generators retained")
    require(all(min(t[:-1]) >= 0 and any(v) for v, t in table.items()), "old cone membership")
    checked = 0
    for u, v in product(plus, minus):
        wanted = add(u, v)
        rest, terms, scores = wanted, [], add(table[u], table[v])
        while any(rest):
            for h, cost in table.items():
                if fits(cost, scores):
                    rest = tuple(i-j for i, j in zip(rest, h))
                    scores = tuple(i-j for i, j in zip(scores, cost))
                    terms.append(h)
                    break
            else:
                raise AssertionError(("no replacement", u, v))
        require(all(t in table for t in terms), "replacement membership")
        require(tuple(map(sum, zip(*terms))) == wanted, "same vector")
        require(sum(max(0, -table[t][-1]) for t in terms) == max(0, -charge(form, wanted)),
                "exact negative cost")
        checked += 1
    return {v for v, t in table.items() if t[-1] >= 0}, checked


def verify_pairing():
    require(len(FORMS) == 25 and len(set(FORMS)) == 25, "all constraints")
    signs = {max(relabel((0, 0, 0)+v, "".join(p))[3:] for p in permutations(LABS))
             for v in product((0, 1), repeat=6)}
    require(len(signs) == 11, "all sign classes")
    counts = []
    for neg in sorted(signs, key=lambda t: (sum(t), tuple(-a for a in t))):
        sign = (1, 1, 1)+tuple(1-2*i for i in neg)
        basis = {tuple(i*j for i, j in zip(sign, v)) for v in AXES}
        pairs = 0
        for j, f in enumerate(FORMS):
            basis, size = intersect(sign, basis, FORMS[:j], f)
            pairs += size
        expected = {v for v in LIBRARY if v != (0,)*9 and all(a*b >= 0 for a, b in zip(v, sign))
                    and LIBRARY[v][0] != "two_squares"}
        require(basis == expected, "agreement with the template library")
        counts.append((len(basis), pairs))
    return {"pairs": sum(t for _, t in counts), "class_sizes": [i for i, _ in counts]}


if __name__ == "__main__":
    print(verify_pairing())
