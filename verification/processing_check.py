"""Exact cone and branch checks for the bounds in paper/blocks.pdf.

The program uses no LP package. It enumerates the indicated finite cases,
checking the hypotheses of the rank arguments, not arbitrary complex maps.
"""
from collections import Counter
from fractions import Fraction as Q
from itertools import combinations, combinations_with_replacement, permutations
from math import gcd
from pathlib import Path
import sys

sys.path[:0] = [str(p) for p in Path(__file__).resolve().parents[:2]]
import processing as p
from routing import vector

EDGES = ((0, 1), (2, 3), (0, 2), (1, 3), (0, 3), (1, 2))
SHARED = EDGES + tuple(combinations(range(4), 3)) + ((0, 1, 2, 3),)


def check(condition, reason):
    if not condition:
        raise AssertionError(reason)


def axes(d):
    return tuple(tuple(int(i == j) for i in range(d)) for j in range(d))


def extreme(rows, d):
    """Clip the orthant. Rays on a shared two-face are adjacent.

    Strict feasibility survives every cut (large positive supplies, small
    positive orders). A redundant row can be skipped. For each generated
    ray the active mask is the common tight rows plus the clipping plane.
    """
    ones = axes(d)
    rays = {u: (1 << d)-1-(1 << i) for i, u in enumerate(ones)}
    for no, row in enumerate(rows, d):
        sparse = [(i, v) for i, v in enumerate(row) if v]
        levels = {v: sum(v[j]*a for j, a in sparse) for v in rays}
        plus = [(k, rays[v], v, t) for k, (v, t) in enumerate(levels.items()) if t > 0]
        minus = [(k, rays[v], v, t) for k, (v, t) in enumerate(levels.items()) if t < 0]
        if not minus:
            continue
        new = {v: rays[v] | ((1 << no) if t == 0 else 0) for v, t in levels.items() if t >= 0}
        tight = [0]*no
        for i, active in enumerate(rays.values()):
            while active:
                k = active.bit_length()-1
                tight[k] |= 1 << i
                active -= 1 << k
        allmask = (1 << len(rays))-1
        for i, x, u, s in plus:
            for j, y, v, t in minus:
                common = x & y
                if common.bit_count() < d-2:
                    continue
                other = allmask ^ (1 << i) ^ (1 << j)
                active = common
                while active and other:
                    k = active.bit_length()-1
                    other &= tight[k]
                    active -= 1 << k
                if other:
                    continue
                w = tuple(s*b-t*a for a, b in zip(u, v))
                g = gcd(*w)
                new[tuple(a//g for a in w)] = common | (1 << no)
        rays = new
    return set(rays)


def columns():
    """Check the interpretation of all inputs, including every shared label."""
    table = p.recipes()
    check(len(table) == 323, "recipe count")
    sizes = Counter()
    for v, (name, order, steps) in table.items():
        n, y, b, g = v[:3], v[3:9], list(v[9:15]), v[15:]
        sizes[p.size(v)] += 1
        check(p.counts(p.GROUPS, [z for z, _ in steps]) == g, "readers")
        for group, edge in steps:
            check(set(edge) < set(group), "illegal link from a GHZ")
            b[p.LINKS.index(edge)] += 1
        if steps:
            check(not sum(n) and p.size(v) <= 2, "shared factor in a large group")
        if name == "keep":
            check(not sum(n) and tuple(b) == y and sum(y) == 1, "direct transfer")
        else:
            z = vector((name, order))
            check(z[:3] == n and tuple(max(0, t) for t in z[3:]) == y and
                  tuple(max(0, -t) for t in z[3:]) == tuple(b), "physical supply")
        check(1 <= p.size(v) <= 5 and name not in ("square", "two_squares"), "group size")
    return [sizes[k] for k in range(1, 6)]


def cone(k):
    rows = p.prices(k)
    old = set(p.prices(5))
    check(len(p.extensions(3)) == 15 and len(p.extensions(2)) == 67, "additional prices")
    check(len(set(rows)) == len(rows), "distinct tests")
    interior = (100,)*3+(1,)*6+(100,)*11
    check(all(p.dot(r, interior) > 0 for r in rows), "interior")
    vs = {v for v in p.recipes() if p.size(v) <= k}
    check(all(p.dot(v, r) >= 0 for v in vs for r in rows), "all recipe inequalities")
    rays = extreme(sorted(rows, key=lambda t: (t not in old, sum(map(abs, t)), t)), 20)
    check(rays <= vs, "missing recipe ray")
    return len(vs), len(rays)


def cuts(resource):
    """The four single-site and three balanced log Schmidt ranks."""
    m = sum(resource[:3])
    out = []
    for subset in [(t,) for t in range(4)]+list(EDGES[::2]):
        h = m if len(subset) == 1 else 2*m-resource[EDGES.index(subset)//2]
        out.append(h+sum(t for v, t in zip(SHARED, resource[3:])
                         if set(subset) & set(v) and not set(v) <= set(subset)))
    return tuple(out)


def permutation(order):
    def locate(seq, values):
        return seq.index(tuple(sorted(order[i] for i in values)))

    ei = [locate(EDGES, e) for e in EDGES]
    return (tuple(i//2 for i in ei[::2])
            + tuple(3+locate(SHARED, span) for span in SHARED))


def image(source, order):
    return tuple(source[i] for i in order)


def dest(y, order):
    return tuple(y[i-3] for i in order[3:9])


def vectors(d, k):
    for items in combinations_with_replacement(range(d), k):
        yield tuple(items.count(j) for j in range(d))


def obstruction(n, y, single):
    # All saturated-pair tests are checked in the original labels.
    for i, j in combinations(single, 2):
        k = EDGES.index((i, j)) ^ 1
        if y[k] > n[3+k]:
            return "two full sites"
    for i in single:
        for j in range(4):
            if i == j:
                continue
            e = EDGES.index(tuple(sorted((i, j))))
            remaining = cuts(n)[j]-n[e//2]
            remaining -= sum(b for g, b in zip(SHARED, n[3:]) if i in g and j in g)
            required = sum(w for s, w in zip(EDGES, y) if j in s and i not in s)
            if remaining < required:
                return "one full site"
    if sum(n[9:]):
        # Undo the first full site. The second site can now have full
        # conditional rank even when it was not initially saturated.
        for a in single:
            for b in range(4):
                if a == b:
                    continue
                o = permutation((a, b) + tuple(t for t in range(4) if t not in (a, b)))
                first, q, r, _, cd, _, bd, _, bc, _, _, _, bcd, _ = image(n, o)
                _, k, _, m, _, s = dest(y, o)
                if m+s == q+r+bd+bc+bcd and k+max(q, r) > first+cd:
                    return "conditional rank"
        if n == (1, 0, 0)+(0,)*10+(2,):
            if y == (2, 2, 0, 0, 0, 0):
                return "reverse cut"
            if y == (1, 1, 1, 1, 0, 0):
                return "qubit pencils"
        check(sum(n) == 4, ("unclassified small group", n, y))
        return "reference test needed"
    check(len(single) == 2, ("saturation case", n, y, single))
    order = permutation(single+tuple(i for i in range(4) if i not in single))
    a, b, c, s, t, l, j, f, g = image(n, order)[:9]
    x, w, u1, u2, v1, v2 = dest(y, order)
    h = x-s
    u, v = u1-l, v1-f
    check(w == t+h-1 and u == u2-j and v == v2-g and
          u+v == a+b+c-h and 0 <= a <= h <= 1, ("block parameters", n, y))
    if a == h:
        if b > 1 or c > 1:
            return "Fourier rank"
        if u != b or v != c:
            return "wire rank"
    if h == 1 and a == 0 and max(b, c) > 1:
        return "restricted Fourier matrix"
    raise AssertionError(("missing obstruction", n, y))


def forbidden(k):
    """Enumerate rank-compatible violations with GHZ, up to site permutations."""
    perms = tuple(permutation(o) for o in permutations(range(4)))
    rows = p.extensions(min(k, 3))
    supplies = [r[:3]+r[9:] for r in rows]
    outputs = []
    for y in (v for t in range(1, 2*k+1) for v in vectors(6, t)):
        yc = cuts((0,)*3+y+(0,)*5)
        weights = tuple(-p.dot(r[3:9], y) for r in rows)
        outputs.append((y, yc, weights))
    result = Counter()
    for m in range(1, k+1):
        for n in vectors(14, m):
            if max(image(n, order) for order in perms) != n:
                continue
            stabilizer = [o for o in perms if image(n, o) == n]
            cap = tuple(p.dot(v, n) for v in supplies)
            original = cuts(n)
            for y, yc, weights in outputs:
                if any(t > b for t, b in zip(yc, original)):
                    continue
                if not any(t > b for t, b in zip(weights, cap)):
                    continue
                if max(dest(y, order) for order in stabilizer) != y:
                    continue
                full = tuple(i for i in range(4) if yc[i] == original[i])
                kind = obstruction(n, y, full)
                result[kind] += 1
    return dict(sorted(result.items()))


def guarantees():
    """Price the unrestricted recipe rays and exhibit matching orders."""
    out = []
    for k in range(1, 6):
        rows = p.prices(k)
        all_inputs, cluster_inputs = Q(1), Q(1)
        for v in p.recipes():
            if not any(v[3:9]):
                continue
            rate, _ = p.limiting(rows, v[:3]+(0,)*6+v[9:], v[3:9])
            all_inputs = min(all_inputs, rate)
            if not any(v[9:]):
                cluster_inputs = min(cluster_inputs, rate)
        out.append([str(all_inputs), str(cluster_inputs)])
    check(out == [["0", "3/5"], ["0", "3/4"], ["9/10", "15/16"],
                  ["9/10", "15/16"], ["1", "1"]], out)
    for i, names in enumerate((("chain", "chain", "bridge", "bridge", "bridge"),
                               ("five", "balanced", "eight", "eight", "eight"))):
        from routing import STEPS
        for j, name in enumerate(names):
            v = STEPS[name]
            y = tuple(max(0, a) for a in v[3:])
            b = tuple(max(0, -a) for a in v[3:])
            r = p.solve(j+1, v[:3], y, b)
            check(r["upper"] == r["achieved"] == out[j][i] and r["unrestricted"] == "1",
                  "ratio witness")
    return out


def schedule(k, n, y, b, g, emit=False, d=2):
    r = p.solve(k, n, y, b, g, dimension=d)
    t = r["period"]
    a, z, u = (Q(r[field]) for field in ("achieved", "upper", "unrestricted"))
    check(0 <= a <= z <= u and (a == z) == r["exact_rate"], "interval")
    check(a == z and r["converse"] == r["recipe_limit"], "complete rate formula")
    check(a*t == r["orders_in_period"], "orders")
    inputs, outputs = Counter(), Counter()
    for item in r["groups"]:
        count = item["repeat"]
        check(type(count) is int and count > 0 and sum(item["inputs"].values()) <= k, "width")
        inputs.update({s: count*v for s, v in item["inputs"].items()})
        outputs.update({s: count*v for s, v in item["outputs"].items()})
    check(inputs == r["total_inputs"] == p.labels(p.SOURCE_NAMES, tuple(t*w for w in n+b+g)), "input balance")
    check(outputs == r["total_outputs"] == p.labels(p.LINKS, tuple(t*a*w for w in y)), "delivery")
    if emit:
        data = p.circuit(r)
        check(data.count("// Bell ") == sum(outputs.values()) and "OPENQASM 3.0" in data, "QASM")
    return r


def bridge_ceiling():
    # (P, BD, AD, BC) for the finite fixed-partition result.
    rows = Counter()
    for length in range(1, 5):
        for n, b, a, c in vectors(4, length):
            if n >= b+a+c:
                check(2*(n+b+a+c) <= 3*n+b+a+c, "P total")
                rows["total"] += 1
            elif b >= n+a+c:
                check(2*(2*n+a+c) <= 3*n+b+a+c, "ignore BD")
                rows["ignore BD"] += 1
            elif a+c >= n+b:
                check(2*(2*n+b) <= 3*n+b+a+c, "balanced cut")
                rows["cut"] += 1
            else:
                check(n == b == a+c == 1, "exceptional group")
                w = (2, 2, 2, 1, 1, 2) if a else (2, 2, 2, 1, 2, 1)
                # U_AB plus degree C, or U_CD plus degree A.
                check(((3, 3, 3), w, (2,)*5) in p.PRICES, "mixed price")
                check(3*n+w[3]*b+w[4]*a+w[5]*c == 5, "mixed cost")
                rows["mixed"] += 1
    return dict(rows)


def verify_processing(full=False):
    from price_tests import verify_tests
    tests = verify_tests()
    sizes = columns()
    coverage = {str(k): list(cone(k)) for k in ((1, 2, 3, 4, 5) if full else (4,))}
    cases = {str(k): forbidden(k) for k in (2, 3, 4)}
    check([sum(d.values()) for d in cases.values()] == [24, 176, 1660], "orbit counts")
    ratios = guarantees()
    test = schedule(4, (2, 0, 0), (2, 2, 1, 0, 0, 0), (0, 0, 0, 1, 1, 1), (0,)*5, True)
    check(test["period"] == 10 and test["orders_in_period"] == 9, "bridge period")
    primitive = 0
    if full:
        for v in p.recipes():
            if not any(v[3:9]):
                continue
            a = schedule(p.size(v), v[:3], v[3:9], v[9:15], v[15:], True)
            check(Q(a["achieved"]) >= 1, "generator rate")
            primitive += 1
    from random import Random
    rng = Random(1729)
    trials = 40 if full else 5
    for _ in range(trials):
        k = rng.randrange(1, 6)
        values = tuple(rng.randrange(3) for _ in range(20))
        schedule(k, values[:3], values[3:9] if any(values[3:9]) else (1,)*6,
                 values[9:15], values[15:])
        if k == 3:
            schedule(k, values[:3], values[3:9] if any(values[3:9]) else (1,)*6,
                     values[9:15], values[15:], d=3)
    # Both extra families can be active on inventories containing GHZ sources.
    for d in (2, 3, 4, 6, 17):
        for k in (3, 4):
            path = schedule(k, (2, 0, 0), (3, 2, 1, 0, 0, 0), (0, 0, 0, 1, 1, 1),
                            (1, 0, 0, 0, 0), emit=d == 2, d=d)
            matching = schedule(k, (2, 2, 1), (3, 2, 2, 2, 0, 0), (0,)*6,
                                (0, 0, 0, 0, 1), emit=d == 2, d=d)
            check(path["achieved"] == "11/12" and matching["achieved"] == "17/18"
                  and path["unrestricted"] == matching["unrestricted"] == "1", "GHZ witnesses")
    return {"reference_tests": tests, "recipe_sizes": sizes, "columns_and_rays": coverage, "obstruction_orbits": cases,
            "mixed_and_cluster_guarantees": ratios, "fixed_group_bounds": bridge_ceiling(),
            "generator_schedules": primitive, "random_periods": trials}


if __name__ == "__main__":
    print(verify_processing(True))
