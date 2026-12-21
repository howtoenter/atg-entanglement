"""Reconstruct the normalized converse prices from the integer demand cone."""
from __future__ import annotations

from collections import Counter
from fractions import Fraction as Q
from itertools import product
from math import gcd
from pathlib import Path
from random import Random
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT), str(ROOT/"verification")]
import routing as rt
import routing_rates as rates
from routing_cone import AXES, ROWS, EDGES, dot, feasible, orbit, permute, require, sub

TRIPLES = ((0, 1, 2), (0, 1, 3), (0, 2, 3), (1, 2, 3), (0, 1, 2, 3))
FIVE = [tuple(int(i == j) for i in range(5)) for j in range(5)]


def rank(rows):
    pivots = {}
    for v in rows:
        for j in range(len(v)):
            if not v[j]:
                continue
            if j not in pivots:
                pivots[j] = v
                break
            p = pivots[j]
            v = tuple(a*p[j]-b*v[j] for a, b in zip(v, p))
    return len(pivots)


def intersection(rays, tests, h):
    # An opposite-sign pair spans a 2-face iff the active normals in
    # common have rank 14-2. This check does not depend on the ray order.
    height = {v: dot(v, h) for v in rays}
    active = {v: {i for i, f in enumerate(tests) if not dot(v, f)} for v in rays}
    out = {v for v in rays if height[v] >= 0}
    for u, v in product((v for v in rays if height[v] > 0),
                        (v for v in rays if height[v] < 0)):
        shared = active[u] & active[v]
        if len(shared) < 12 or rank(tests[i] for i in sorted(shared)) != 12:
            continue
        z = tuple(height[u]*b-height[v]*a for a, b in zip(u, v))
        d = gcd(*z)
        out.add(tuple(a//d for a in z))
    return out


def rebuild():
    atoms = sorted(set().union(*(orbit(v) for name, v in rt.STEPS.items()
                                  if name != "two_squares")))
    base = AXES[:3]+list(ROWS)
    require(all(rank(v for v in atoms if not dot(h, v)) == 8 for h in base),
            "every base facet has rank eight")
    # The fifth coordinate for an all-party label can also buy one
    # arbitrary padding link. These two resources have identical prices.
    unit5 = {(0,)*9+v for v in FIVE}
    rays = {h+(0,)*5 for h in base} | unit5
    tests = [v+(0,)*5 for v in atoms]+sorted(unit5)
    counts = []
    for triple, unit in zip(TRIPLES, FIVE):
        for j, e in enumerate(EDGES):
            if not set(e).issubset(triple):
                continue
            h = AXES[3+j]+unit
            rays = intersection(rays, tests, h)
            tests.append(h)
        counts.append(len(rays))
    rays -= unit5 | {e+(0,)*5 for e in AXES[:3]}
    result = {(r[:3], tuple(-t for t in r[3:9]), r[9:]) for r in rays}
    require(result == set(rates.PRICES) and len(result) == 96, "complete price list")
    return counts


def peeling():
    """Check all enumerated cases in the integral label proof."""
    a9 = set().union(*(orbit(v) for name, v in rt.STEPS.items() if name != "two_squares"))
    points = {v+(0,)*5 for v in a9}
    for t, v in enumerate(FIVE):
        points.update(AXES[3+j]+v for j, edge in enumerate(EDGES) if set(edge) <= set(TRIPLES[t]))
    require(len(points) == 285, "lifted generators")
    rows = [a+tuple(-x for x in w)+c for a, w, c in rates.PRICES]
    require(all(0 <= dot(h, v) <= 2 for h in rows for v in points if any(v[-5:])),
            "label charge range")
    # Fix ABC with the largest allocation on AB. A blocker of this
    # allocation has cost zero on AC after possibly interchanging A and B.
    letters = (0, 2, 5)
    costs = [(h, tuple(h[9]+h[3+j] for j in letters)) for h in rows]
    require(all(sorted(w) == [0, 1, 2] for _, w in costs if max(w) == 2), "triple charges")
    options = [[h for h, w in costs if w[j] == 2] for j in range(3)]
    mutual = [[h for h, w in costs if w[j] == 2 and w[1-j] == 0] for j in range(2)]
    tests = []
    for groups in (mutual, options):
        count = 0
        for subset in product(*groups):
            for v in points:
                if all(not dot(h, v) for h in subset):
                    require(v[3] == v[0], "common zero implies AB equals the P count")
            count += 1
        tests.append(count)
    require(tests == [4, 64], "all triple cases")
    # Drop the triple coordinates, so the H+D constraints are redundant.
    reduced = {h[:9]+h[-1:] for h in rows}
    def degree(q):
        return (1,)*3+tuple(-int(q in e) for e in EDGES)+(1,)
    def matching(i):
        return tuple(2+int(i == k) for k in range(3))+tuple(
            -1-int(j//2 == i) for j in range(6))+(2,)
    def plus(*args):
        return tuple(map(sum, zip(*args)))
    require(all(degree(v) in reduced for v in range(4)), "single sites")
    require(all(matching(i) in reduced for i in range(3)), "matchings")
    reduced -= {plus(degree(v), matching(i)) for v, i in product(range(4), range(3))}
    blockers = 0
    for row in reduced:
        cost = [row[-1]+x for x in row[3:9]]
        for j in range(6):
            if cost[j] != 2:
                continue
            u, v = EDGES[j ^ 1]
            require(any(i != j//2 and row == plus(matching(i), degree(u), degree(v), (0,)*9+(-1,))
                        and cost == [2*int(l == j)+int(l//2 not in (i, j//2)) for l in range(6)]
                        for i in range(3)), "four-party blocker")
            blockers += 1
    require(blockers == 12, "all four-party cases")
    return tests+[blockers]


def deletion():
    # Erasing one consumed link never costs more than one output.
    count = 0
    for v in rt.STEPS.values():
        if v == rt.STEPS["two_squares"]:
            continue
        for i, t in enumerate(v[3:]):
            if t >= 0:
                continue
            z = tuple(a+b for a, b in zip(v, AXES[i+3]))
            require(feasible(z) or any(w > 0 and feasible(sub(z, AXES[3+j]))
                                        for j, w in enumerate(v[3:])), "missing stock repair")
            count += 1
    return count


def typed_rows():
    # Verify the decomposition of every representative into the estimates
    # used in the proof, including the price of each partial GHZ label.
    def one(kind, i):
        if kind == "D":
            return (1, 1, 1), tuple(int(i in e) for e in EDGES), tuple(int(i in t) for t in TRIPLES)
        if kind == "U":
            return (2,)*3, tuple(1+int(i == j) for j in range(6)), tuple(
                len(set(EDGES[i]) & set(t)) for t in TRIPLES)
        if kind == "H":
            return (3, 2, 2) if not i else (2, 3, 2), tuple(
                1+int(j//2 == i) for j in range(6)), tuple(len(t)-1 for t in TRIPLES)
        require(kind == "B", "unknown inequality")
        return (2, 2, 1), (1, 1, 1, 1, int(i == 0), int(i < 2)), (1,)*5

    pieces = [("D3",), ("B0",), ("B1",), ("B2",), ("U5",), ("H0",),
              ("D3", "U5"), ("D1", "D2", "D3"), ("D3", "H0"),
              ("U3", "U5"), ("H0", "U5"), ("H0", "D1", "D3"),
              ("H0", "H1"), ("U1", "U3", "U5")]
    require(len(pieces) == len(rates.REPRESENTATIVES), "price patterns")
    for group, (caps, weights) in zip(pieces, rates.REPRESENTATIVES):
        parts = [one(k, int(i)) for k, i in group]
        a, w, c = [tuple(map(sum, zip(*cols))) for cols in zip(*parts)]
        require((a, w) == (tuple(map(int, caps)), tuple(map(int, weights))), group)
        for j, t in enumerate(TRIPLES):
            real = max(cost for cost, edge in zip(w, EDGES) if set(edge).issubset(t))
            charge = min(max(w), c[j])
            if group == ("D3", "H0") and t == (0, 1, 3):
                charge -= 1  # the conditional-label estimate
            require(charge == real, (group, t, real, charge))


def inspect(n, y, b, g):
    data = rates.solve(n, y, b, g)
    k, loss = data["period"], Q(data["loss_per_batch"])
    require(k > 0 and loss >= 0, "period and loss")
    if all(type(t) is int for seq in (n, y, b, g) for t in seq):
        require(k == loss.denominator or (not sum(n) and k == 2*loss.denominator),
                "period bound")
    # Use net inputs, then verify all inputs paid by separate primitives.
    stock = Counter({e: k*v for e, v in zip(rt.LINKS, b)})
    shared = Counter({e: k*v for e, v in zip(rates.GROUPS, g)})
    for a in data["ghz_to_bell"]:
        require(set(a["to"]) <= set(a["from"]) and a["count"] > 0, "two GHZ readers")
        shared[a["from"]] -= a["count"]
        stock[a["to"]] += a["count"]
    require(all(t == 0 for t in shared.values()), "all GHZ counts")
    supplied = Counter(data["untouched"])
    spent = supplied.copy()
    used = [0]*3
    for op in data["schedule"]:
        p = tuple(op["ABCD_to"].index(a) for a in "ABCD")
        v = permute(rt.STEPS[op["template"]], p)
        num = op["repeat"]
        require(num > 0 and op["template"] != "square", "implemented primitive")
        used = [a+num*z for a, z in zip(used, v)]
        for e, z in zip(rt.LINKS, v[3:]):
            supplied[e] += num*max(z, 0)
            spent[e] += num*max(-z, 0)
    require(list(used) == [k*t for t in n] and spent == stock, "resource accounting")
    require(supplied == Counter(data["perfect_pairs"]), "perfect links")
    pad = Counter(data["pad_with_product_zeros"])
    require(sum(pad.values()) == loss*k and min(pad.values(), default=0) >= 0, "padding")
    require(supplied+pad == Counter({e: k*t for e, t in zip(rt.LINKS, y)}), "every target")
    if loss:
        witness = data["price_certificate"]
        a = tuple(witness["cluster_costs"])
        w = tuple(witness["edge_weights"].get(e, 0) for e in rt.LINKS)
        c = tuple(witness["ghz_costs"].get(h, 0) for h in rates.GROUPS)
        require((a, w, c) in rates.PRICES, "dual price")
        require(dot(w, sub(y, b))-dot(a, n)-dot(c, g) == loss*max(w), "dual equality")
    return loss


def catalytic_cycle(total, payments, buffer):
    """Count flags, including forgotten random shifts, before and after one use."""
    initial, returned, perfect = Counter(), Counter(), Counter()
    for offset, shift in product(range(buffer), range(total)):
        stored = payments+offset
        for phase in range(total):
            initial[phase, stored] += 1
            deliver = (phase+shift) % total < payments
            stored -= int(deliver)
            require(stored >= 0, "catalytic reserve")
            if phase+1 == total:
                stored += payments
            flag = (phase+1) % total, stored
            returned[flag] += 1
            if deliver:
                perfect[flag] += 1
        require(stored == offset+payments, "cyclic restoration")
    require(initial == returned, "exact marginal return")
    require(sum(perfect.values())*total == sum(initial.values())*payments, "delivery rate")
    boundary = 0
    for flag, count in returned.items():
        if payments <= flag[1] < buffer:
            require(perfect[flag]*total == count*payments, "interior independence")
        else:
            boundary += count
    require(boundary*buffer == payments*sum(returned.values()), "edge probability")


def inspect_cycle(n, y, b, g):
    r = rates.catalytic(n, y, b, g)
    t, k = r["cycle_batches"], r["perfect_batches"]
    f = Q(r["limiting_catalytic_fidelity"])
    require(t > 0 and k >= 0 and k <= t and Q(k, t) == f, "cycle")
    require(inspect([t*v for v in n], [k*v for v in y], [t*v for v in b],
                    [t*v for v in g]) == 0, "exact wraparound")
    schedule = r["wrap_plan"]
    require(schedule["period"]*r["wrap_repetitions"] == t, "wraparound length")
    for link, v in zip(rt.LINKS, y):
        require(schedule["perfect_pairs"].get(link, 0)*r["wrap_repetitions"] == k*v,
                "wraparound deliveries")
    if f < 1:
        cert = r["upper_certificate"]
        a = tuple(cert["cluster_costs"])
        w = tuple(cert["edge_weights"].get(e, 0) for e in rt.LINKS)
        c = tuple(cert["ghz_costs"].get(h, 0) for h in rates.GROUPS)
        require((a, w, c) in rates.PRICES and dot(w, y) > 0 and
                dot(a, n)+dot(w, b)+dot(c, g) == f*dot(w, y), "fidelity ceiling")
    return f


def verify_prices(full):
    counts = rebuild()
    repairs = deletion()
    peel_cases = peeling()
    typed_rows()
    require(inspect((1, 1, 1), (2, 1, 1, 1, 0, 0), (0,)*6, (0,)*5) == Q(1, 2),
            "five requests on four links")
    require(inspect((0,)*3, (1, 1, 0, 0, 0, 0), (0, 0, 1, 0, 0, 1),
                    (0, 1, 0, 0, 0)) == Q(1, 3), "GHZ and two links")
    require(inspect((Q(1, 3),)*3, (Q(1, 2),)*6, (0,)*6, (Q(1, 4),)*5) >= 0,
            "rational scaling")
    require(inspect((0,)*3, (0,)*6, (0,)*6, (0,)*5) == 0, "empty input")
    require(inspect_cycle((1, 1, 1), (2, 1, 1, 1, 0, 0), (0,)*6, (0,)*5) == Q(6, 7),
            "catalytic plateau")
    require(inspect_cycle((0,)*3, (0,)*6, (0,)*6, (0,)*5) == 1, "empty request")
    require(inspect_cycle((0,)*3, (1,)*6, (0,)*6, (0,)*5) == 0, "empty supply")
    cycles = 0
    for total in range(1, 13 if full else 6):
        for pay in range(total+1):
            catalytic_cycle(total, pay, total+3)
            cycles += 1
    rng = Random(1774)
    trials = 120 if full else 12
    for _ in range(trials):
        args = [tuple(rng.randrange(m) for _ in range(k))
                for m, k in ((4, 3), (12, 6), (5, 6), (4, 5))]
        inspect(*args)
        inspect_cycle(*args)
    return {"dual_ray_counts": counts, "prices": len(rates.PRICES),
            "catalytic_allocations": trials+3, "stationary_cycle_checks": cycles,
            "stock_repairs": repairs, "allocation_tests": trials+4, "peeling_cases": peel_cases}


if __name__ == "__main__":
    print(verify_prices(True))
