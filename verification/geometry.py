"""Finite checks for the stabilizer note. No external dependencies.

Only the last two functions below use floating point for geometric quantities.
All combinatorial, phase and polytope tests use integers or fractions.
"""
from __future__ import annotations

from fractions import Fraction as Q
from itertools import combinations, permutations, product
import json
from math import dist, isclose, log2, pi, sin, sqrt
from pathlib import Path
from random import Random
import sys

BASE = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(BASE))
from atg_bound import adjacency, evaluate, graph_logrank, pentagon_rates, planar_value, two_routes
from flags import check, decision_tables, subgroups, verify_flags, verify_patch
from moments import verify_moments


def test_groups(full):
    moduli = [(4, 2), (4, 4), (2,)*3, (2,)*4, (4, 2, 2), (6, 4)]
    if full:
        moduli += [(2,)*5, (8, 4), (6, 6), (12, 2)]
    report = {}
    for mod in moduli:
        codes = list(subgroups(mod))
        tested = sum(verify_flags(mod, c, rev) for c in codes
                     for rev in ((False, True) if 6 in mod or 12 in mod else (False,)))
        report["x".join(map(str, mod))] = [len(codes), tested]
    check(report["2x2x2x2"][0] == 67, "subspaces of the binary 4-space")
    if full:
        check(report["2x2x2x2x2"][0] == 374, "subspaces of the binary 5-space")
    cases = [
        ((4, 2), ((1, 1),), ((0, 0, 0), (1, 0, -1)), 4),
        ((2, 2, 2), ((1, 0, 1), (0, 1, 1)), ((0, 0, 0), (1, -1, 0), (1, 0, -1)), 12),
    ]
    if full:
        cases.append(((4, 4, 2), ((1, 1, 0), (0, 2, 1)), ((0,)*5, (0, 1, 0, 0, -1)), 4))
    return {"groups_and_orders": report,
            "sweep_orders_and_boundary_sizes": [list(verify_patch(*case)) for case in cases]}


def graph_ranks(max_n):
    """Compare GF(2) ranks with literal +/-1 rows of each flattening.

    Divide each row entry by its first entry. The distinct resulting rows
    are orthogonal. This tests the graph rule without a binary rank routine.
    """
    count = 0
    for n in range(2, max_n+1):
        pairs = list(combinations(range(n), 2))
        for g in range(1 << len(pairs)):
            edges = [pair for j, pair in enumerate(pairs) if (g >> j) & 1]
            rows = adjacency(n, edges)
            data = [(-1)**sum((x >> i) & (x >> j) & 1 for i, j in edges) for x in range(1 << n)]
            for mask in range(1 << (n-1)):
                right = [y for y in range(1 << n) if not (y & mask)]
                left = [x for x in range(1 << n) if not (x & ~mask)]
                different = {tuple(data[x ^ y]*data[x] for y in right) for x in left}
                check(all(sum(x*y for x, y in zip(a, b)) == 0
                          for a, b in combinations(different, 2)), "nonorthogonal rows")
                for side in (mask, (1 << n)-1-mask):
                    check(len(different) == 1 << graph_logrank(rows, side), (n, edges, side))
                    count += 1
    return count


def pauli_expansion(d, n, edges, linear):
    """Expand |psi><psi| in X^a Z^b for quadratic phases of order 2d.

    The input amplitude at x is zeta_(2d)^phase(x) up to normalization.
    For d=2 or 4, 1,zeta,...,zeta^(d-1) is an integral basis. The raw
    character sums below are therefore exact, including nonreal phases.
    """
    letters = list(product(range(d), repeat=n))
    size = len(letters)

    def phase(x):
        return (sum(c*t*t for c, t in zip(linear, x))
                + 2*sum(c*x[i]*x[j] for i, j, c in edges)) % (2*d)

    def restriction(x, mask):
        return tuple(t for i, t in enumerate(x) if (mask >> i) & 1)

    dot2 = [[2*sum(u*v for u, v in zip(x, b)) for x in letters] for b in letters]
    phi = {x: phase(x) for x in letters}
    code = []
    for a in letters:
        deltas = [phi[tuple((t+u) % d for t, u in zip(x, a))]-phi[x] for x in letters]
        expected = [u*c for u, c in zip(a, linear)]
        for i, j, c in edges:
            expected[i] += c*a[j]
            expected[j] += c*a[i]
        for b, z in zip(letters, dot2):
            coeff = [0]*d
            for h, k in zip(deltas, z):
                t = (h-k) % (2*d)
                coeff[t % d] += 1 if t < d else -1
            wanted = [0]*d
            if b == tuple(u % d for u in expected):
                code.append(tuple(zip(a, b)))
                wanted[phi[a] % d] = size*(1 if phi[a] < d else -1)
            check(coeff == wanted, ("Pauli coefficient", a, b))
    check(len(code) == size, "Pauli expansion size")
    for mask in range(1 << n):
        # Detect proportional rows of the original cut from the phases.
        left = [x for x in letters if not any(restriction(x, ~mask))]
        right = [y for y in letters if not any(restriction(y, mask))]
        normalized = {tuple((phi[tuple(t+u for t, u in zip(x, y))]-phi[x]) % (2*d)
                            for y in right) for x in left}
        for a, b in combinations(normalized, 2):
            coeff = [0]*d
            for h, k in zip(a, b):
                t = (h-k) % (2*d)
                coeff[t % d] += 1 if t < d else -1
            check(not any(coeff), "orthogonality of normalized rows")
        r1, r2 = (len({restriction(x, side) for x in code}) for side in (mask, ~mask))
        check(r1*r2 == size*len(normalized)**2, ("Pauli rank", mask))
    return size*size


def adjacent_readings(d, e):
    """For every reversible table check both readings in all projection orders."""
    letters = list(product(range(d), range(e)))
    sizes = (d, e, d, e)
    orders = [order for order in permutations(range(4))
              if (order[0]+2) % 4 == order[3] and (order[1]+2) % 4 == order[2]]
    count = 0
    for outputs in permutations(letters):
        code = frozenset(x+y for x, y in zip(letters, outputs))
        if any(len({(w[j], w[(j+1) % 4]) for w in code}) != d*e for j in range(4)):
            continue
        for order in orders:
            p, _ = decision_tables(code, sizes, order)
            q, _ = decision_tables(code, sizes, order[::-1])
            check(p == set(order[:2]) and q == set(order[2:]), "complementary adjacent pairs")
        count += 1
    return count


def solve(eqs):
    """Solve five independent rational equations by elimination."""
    a = [list(map(Q, row)) for row in eqs]
    for i in range(5):
        pivot = next((j for j in range(i, 5) if a[j][i]), None)
        if pivot is None:
            return None
        a[i], a[pivot] = a[pivot], a[i]
        p = a[i][i]
        a[i] = [x/p for x in a[i]]
        for j in range(5):
            if i != j:
                a[j] = [x-a[j][i]*y for x, y in zip(a[j], a[i])]
    return tuple(row[5] for row in a)


def median_polytope():
    constraints = [tuple(int(j == i) for j in range(5))+(0,) for i in range(5)]
    constraints += [tuple(int((j-i) % 5 in (0, 2)) for j in range(5))+(1,) for i in range(5)]
    vertices = set()
    for active in combinations(constraints, 5):
        x = solve(active)
        if x and min(x) >= 0 and max(x[i]+x[(i+2) % 5] for i in range(5)) <= 1:
            vertices.add(x)
    integral = set()
    for size in range(3):
        for i in range(5):
            integral.add(tuple(int((j-i) % 5 < size) for j in range(5)))
    check(vertices == integral | {(Q(1, 2),)*5}, "odd-cycle polytope")
    # K^2 = 25/(10-2 sqrt(5)). Isolate the positive radical and square.
    check(0 < 10-25/Q(17, 8)**2 and (10-25/Q(17, 8)**2)**2 < 20, "K > 17/8")
    z = 25*Q(15, 8)**2-56
    check(z > 0 and z*z > 64*15, "consecutive vertex norm inequality")
    return len(vertices)


def check_planar():
    """Independently compute widths by convex hull and test known wire values."""
    def cross(a, b, c):
        return (b[0]-a[0])*(c[1]-a[1])-(b[1]-a[1])*(c[0]-a[0])

    def chain(seq):
        h = []
        for p in seq:
            while len(h) >= 2 and cross(h[-2], h[-1], p) <= 0:
                h.pop()
            h.append(p)
        return h[:-1]

    r = Random(8601)
    count = 0
    for n in range(2, 12):
        for _ in range(16):
            pts = [(r.randrange(-5, 6), r.randrange(-5, 6)) for _ in range(n)]
            s = sorted(set(pts))
            hull = chain(s) + chain(s[::-1])
            width = sum(dist(p, hull[i-1]) for i, p in enumerate(hull))/2
            actual = planar_value(pts, lambda _: 1)
            check(isclose(actual, width, abs_tol=2e-12, rel_tol=1e-12), "convex hull")
            wire = planar_value(pts, lambda m: ((m & 1) ^ ((m >> (n-1)) & 1)))
            check(isclose(wire, dist(pts[0], pts[-1]), abs_tol=2e-12, rel_tol=1e-12), "wire")
            count += 1
    model = json.loads((BASE/"examples"/"pentagon.json").read_text(encoding="utf-8"))
    ans = evaluate(model)
    tau = (1+sqrt(5))/2
    check(isclose(ans["width"], 2.5, rel_tol=1e-12), "width")
    check(isclose(ans["target_bits_per_copy"], 2.5*tau, rel_tol=1e-12), "Gaussian value")
    check(isclose(ans["fidelity_upper"], 5*2**(12*(.8-tau)), rel_tol=1e-12), "five branches")
    rows = adjacency(5, model["graph_edges"])
    for m in range(1, 31):
        cuts = [sum(w for i, j, w in b["wires"] if ((m >> i) ^ (m >> j)) & 1)
                for b in model["branches"]]
        check(max(cuts) >= 12*graph_logrank(rows, m), ("cut test", m))
    return count


def check_rates():
    k = 4*sin(pi/5)/5
    for n, lower, upper in ((1, 1.3355, 1.9295), (3, .7324, .9728), (4, .6640, .8532),
                            (8, .5671, .6739), (16, .5186, .5842)):
        values = pentagon_rates(n)
        check(0 < values["lower"]-lower < .0001 and 0 < upper-values["upper"] < .0001,
              "outward rounding in table")
        for step in range(1001):
            t = step/1000
            p = .2+t*(.8-k)
            h = -p*log2(p)-(1-p)*log2((1-p)/4)
            check(.4+t*(k-.4)+.4*h/n <= values["lower"]+1e-12, "entropy optimum")
    count = 0
    for a, b in product(range(1, 6), repeat=2):
        for i, j in product(range(2*(a+b)+1), repeat=2):
            v = two_routes(a, b, i/2, j/2)
            feasible = max(i, j) >= 2*(a+b) or i*i+j*j >= 8*(a*a+b*b)
            check(v["feasible"] == feasible, "two-route dichotomy")
            if not feasible:
                mu = v["cos_angle"]
                loads = [sqrt(a*a+b*b+t*2*a*b*mu) for t in (1, -1)]
                check(v["exponent"] > 0 and loads[0] > i/2 and loads[1] > j/2, "strict witness")
            count += 1
    return count


def verify_geometry(full=False):
    return {**test_groups(full), "moments": verify_moments(), "cut_rank_comparisons": graph_ranks(5 if full else 4),
            "pauli_coefficients": [pauli_expansion(2, 5, [(i, (i+1) % 5, 1) for i in range(5)],
                                                    (1, 0, 1, 0, 1)),
                                   pauli_expansion(4, 3, [(0, 1, 1), (1, 2, 2)], (1, 3, 2))],
            "adjacent_bijections_2_by_2_and_2_by_3": [adjacent_readings(2, d) for d in (2, 3)],
            "median_polytope_vertices": median_polytope(),
            "binary64_hulls_and_wires": check_planar(), "two_route_budget_checks": check_rates()}


if __name__ == "__main__":
    print(json.dumps(verify_geometry("--full" in sys.argv), indent=2))
