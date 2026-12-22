"""Reference checks for stabilizer_gap.py and the four circuits with eight data qubits."""
from __future__ import annotations

from fractions import Fraction as Q
from functools import lru_cache
from itertools import combinations_with_replacement, permutations, product
from math import comb, isqrt, sqrt
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT), str(ROOT/"verification")]
import eight
import eight_noise
from four_ports import verify_ports
import five_frontier as trade
import stabilizer_gap as net


def check(ok, name):
    if not ok:
        raise ArithmeticError(name)


@lru_cache(None)
def deliveries(n, a, b):
    # Enumerate all compositions of the five elementary routes.
    built = {(0, 0)}
    for dn, da, db, x, y in [(1, 0, 0, 1, 0), (1, 0, 0, 0, 1), (1, 1, 0, 1, 1),
                            (1, 0, 1, 1, 1), (0, 1, 1, 1, 0)]:
        if dn <= n and da <= a and db <= b:
            built.update((i+x, j+y) for i, j in deliveries(n-dn, a-da, b-db))
    return built


def check_plan(args, fractional):
    n, a, b, x, y = args
    output = net.plan(*args, fractional)
    c, u, v, p, q, w, discard, ra, rb, pad_x, pad_y = output.values()
    check(all(z >= 0 for z in output.values()) and
          (c+u+v+p+q, c+u+w+ra, c+v+w+rb, 2*c+u+v+p+w-discard+pad_x, c+u+v+q+pad_y)
          == (n, a, b, x, y), "integer plan balance")
    return c+2*(pad_x+pad_y)


def schedules(limit):
    total = half = 0
    for args in product(range(limit+1), repeat=5):
        n, a, b, x, y = args
        m = net.loss_twice(*args)
        discrete = min(max(0, x-u)+max(0, y-v) for u, v in deliveries(n, a, b))
        check((m+1)//2 == discrete and check_plan(args, False) == 2*discrete
              and check_plan(args, True) == m, "integer and fractional prices")
        total += 1
        half += m % 2
        if m % 2:
            d = (2, 3, 4, 5, 7)[total % 5]
            val = net.part_bound(*args, d)
            check(Q(1, d**discrete) < val and val**2 <= Q(1, d**m)
                  and (val**2 == Q(1, d**m)) == (d == 4), "integer rank correction")
    for d in range(2, 7):
        for n in range(1, 101):
            a = net.solve(n, n, n, 2*n, n, d)
            if d == 2:
                check(a["deterministic_improvement_possible"] == bool(n % 2)
                      and a["minimum_T_count_for_deterministic_improvement"] == (5 if n % 2 else None)
                      and a["five_T_deterministic_exact"] == (n == 1 or not n % 2), "magic price")
            check(a["exact"] == (n % 2 == 0 or d == 4), "unit deliveries")
    check(net.is_prime(2) and net.is_prime(97) and not net.is_prime(1) and not net.is_prime(25),
          "prime dimensions")
    return {"inventories_and_orders": total, "half_integer": half}


def packing(limit):
    for d in range(2, limit+1):
        cells = net.rectangles(d)
        used = set()
        sizes = []
        for x, y in cells:
            check(len(x) == len(y) == len(set(x)) == len(set(y)), "square")
            square = set(product(x, y))
            check(not used.intersection(square) and min(x+y) >= 0 and max(x+y) < d, "overlap")
            used.update(square)
            sizes.append(len(x))
        check(len(cells) == d and sum(sizes) == (4 if d == 3 else d*isqrt(d)), "packing gain")
    return limit-1


def integer_bound(limit):
    count = 0
    for u in combinations_with_replacement(range(6), limit):
        if not any(u):
            continue
        for k in range(1, limit+1):
            x = sum(v*v for v in u)
            cubic = sum(v*v*(x-k*v*v)*(x-(k+1)*v*v) for v in u)
            check(cubic >= 0 and (2*k+1)*sum(v**3 for v in u)**2
                  <= k*(k+1)*sum(v**6 for v in u)+x**3, "cubic interpolation")
            count += 1
    return count


def completion():
    """Check all diagonal entries and the matched output of both SEP seeds.

    Entries are lists of exponents of t. There is no root rounding in
    this part of the trace-preservation check.
    """
    seeds = [((1, 0, None, 1), (None, 1, 1, 0), 1),
             ((0, None, None, 0), (0, None, None, 0), 0)]
    expected = [[(1, 0, 3, 0), (0, 2, 0, 2), (0, 0, 3, 0), (0, 0, 0, 2)],
                [(2, 0, 0, 0), (0, 0, 0, 0), (2, 0, 0, 0), (0, 0, 0, 0)]]
    for index, (x, z, flip) in enumerate(seeds):
        for mismatches in product(range(2), repeat=3):
            di, da, db = mismatches
            powers = [0]*4
            matched = []
            for i, a, b in product(range(2), repeat=3):
                terms = (x[2*i+a], x[2*(i ^ di)+b], z[2*(a ^ da)+(b ^ db)])
                if None in terms:
                    continue
                degree = sum(terms)
                powers[degree] += 1
                if i == (a & b) and b == (a ^ (flip*(1-i))):
                    matched.append(degree)
            check(tuple(powers) == expected[index][sum(mismatches)], "twirled filter weights")
            if not sum(mismatches):
                check(matched == ([2]*3 if index == 0 else [0]*2), "aligned words")
    t = sqrt((9+sqrt(105))/6)
    scale = 2*t*(1+t*t)
    rem = 1-(1+3*t*t)/scale
    scores = [sum(q*t**j for j, q in enumerate(v))/scale+rem*w[0]/2
              for v, w in zip(*expected)]
    check(min(scores) >= 0 and max(scores) <= 1+1e-13 and abs(scores[0]-1) < 1e-13,
          "completion")
    fidelity = 9*t*t/(4*scale)+rem/2
    check(abs(fidelity-.62644451356) < 1e-10 and fidelity < .5+(sqrt(6)-sqrt(2))/8,
          "separable fidelity")
    core = net.solve(1, 1, 1, 2, 1)
    check(core["complete_separable_optimum"] == "(1+3*sqrt((7*sqrt(105)-69)/384))/2"
          and abs((1+3*sqrt((7*sqrt(105)-69)/384))/2-fidelity) < 1e-13
          and core["LOCC_strictly_below_complete_separable"] and not core["exact"]
          and "complete_separable_optimum" not in net.solve(3, 3, 3, 6, 3),
          "scope of exact separable optimum")
    return {"seeds": 2, "mismatch_classes_checked": 16}


def triangles():
    """Enumerate the S12 mismatch products, with no weights assigned."""
    vertices = [w for w in product(range(2), repeat=3) if not sum(w) % 2]
    assignment = {}
    for i, a, b in vertices:
        for kind, key, missing in [(0, (i, a), 2), (1, (i, b), 1), (2, (a, b), 0)]:
            u = tuple(bit ^ (s != missing) for s, bit in enumerate((i, a, b)))
            assignment[kind, key] = (u, (i, a, b))
    check(set(assignment.values()) == set(permutations(vertices, 2)), "directed edges")
    products = []
    for i, a, b in product(range(2), repeat=3):
        for di, da, db in [(1, 0, 0), (0, 1, 0), (0, 0, 1)]:
            products.append(frozenset([assignment[0, (i, a)], assignment[1, (i ^ di, b)],
                                       assignment[2, (a ^ da, b ^ db)]]))
    target = {frozenset([(i, j), (i, k), (j, k)]) for i, j, k in permutations(vertices, 3)}
    check(set(products) == target and len(target) == len(products) == 24, "transitive triples")
    for v in vertices:
        for avoid in (True, False):
            group = [t for t in target if all(v not in edge for edge in t)] if avoid else [
                t for t in target if sum(i == v for i, j in t) == 2]
            check(len(group) == 6, "triangle family")
            for edge in assignment.values():
                expected = (0 if v in edge else 3) if avoid else (
                    4 if edge[0] == v else int(edge[1] != v))
                check(sum(edge in t for t in group) == expected, "triangle incidences")
    return len(target)


def gates_and_scores(full):
    rounded = re.compile(r"\b(r[yz])\(([-+.0-9e]+)\)")
    cases = [(False, False, "eight", 17, 1, sqrt(3)-1),
             (True, False, "herald", 19, .488, 97/122),
             (True, True, "five_t", 16, (4-sqrt(2))/8, (4+sqrt(2))/7),
             (True, True, "five_grid", 14, (4-sqrt(2))/8, (4+sqrt(2))/7)]
    for heralded, five, name, gates, p, s in cases:
        text = (ROOT/"circuits"/(name+".qasm")).read_text(encoding="utf8")
        grid = name == "five_grid"
        emitted = eight.qasm(heralded=heralded, five_t=five, grid=grid)
        replace = lambda m: m[1]+f"({float(m[2]):.12f})"
        check(rounded.sub(replace, text) == rounded.sub(replace, emitted), "circuit changed")
        check(text.count("cx ")+text.count("cz ") == gates and
              text.count("\nt q[")+text.count("\ntdg q[") == 5*five, "logical gate counts")
        if grid:
            pos = [(1, 1), (1, 0), (2, 1), (3, 2), (0, 1), (0, 2), (1, 2), (2, 2), (2, 0), (3, 1)]
            labs = "AABBCDDDAB"
            for phase, count in zip(text.split("barrier q;", 1), [7, 7]):
                edges = re.findall(r"c[xz] q\[(\d)\], q\[(\d)\]", phase)
                check(len(edges) == count, "grid schedule")
                for s1, s2 in edges:
                    u, v = int(s1), int(s2)
                    check(sum(abs(a-b) for a, b in zip(pos[u], pos[v])) == 1, "grid edge")
                    if "OPENQASM" not in phase:
                        check(labs[u] == labs[v], "post-delivery interaction")
        value = eight_noise.predict(0, 0, 0, heralded=heralded, five_t=five, grid=grid)
        a, b = value if heralded else (1, value)
        check(max(abs(a-p), abs(b-s)) < 1e-12, "reverse propagation")
    check(len({eight.secret_layer(k) for k in range(256)}) == 256, "mask independence")
    check(eight.SQRT2_LO**2 < 2 < eight.SQRT2_HI**2 and
          (1+eight.IDEAL)**2 < 3 < (1+eight.IDEAL+Q(1, 10**12))**2, "radical brackets")
    # Test exact scoring on all 64 words in all 27 settings.
    words = 0
    for setting in map("".join, product("XYZ", repeat=3)):
        for word in range(64):
            bits = f"{word:06b}"[::-1]
            n = sum((bits[u] != bits[v]) != (s == "Y")
                    for (u, v), s in zip(((0, 2), (1, 3), (4, 5)), setting))
            check(eight.missing(setting, word) == n and eight.tickets(3, n) == (4, 0, 2, 1)[n],
                  "reader parity")
            words += 1
    trial = ["ZZZ", "000000", "0"]
    skip = ["", "skip", ""]
    lost = ["XXX", "lost", "3"]
    a = eight.evaluate([skip, trial, trial, skip, lost, trial], 4, attempts=7)
    check(a["complete"] and a["passed"] == 3 and a["lost"] == 1 and not a["at_one_percent"],
          "readiness ordering")
    a = eight.evaluate([trial]*40+[skip]*2, 41, attempts=42)
    check(not a["complete"] and not a["at_one_percent"] and Q(a["p_upper"]) == 1,
          "missing data")
    for rows, r, t in [([skip], 1, None), ([trial]*2, 1, 2), ([skip], 1, 2),
                       ([["ZZZ", "skip", "1"]], 1, 1), ([["ZZZ", "000000", "4"]], 1, 1)]:
        try:
            eight.evaluate(rows, r, attempts=t)
        except ValueError:
            continue
        raise ArithmeticError("malformed log accepted")
    counts = [(16, None, "four"), (24, 50, "five-t"), (40, None, "five-t")]
    if full:
        counts += [(1200, None, "five-t"), (2000, None, "five-t"), (200, 500, "four"), (300, 1100, "four"), (900, 2000, "four"),
                   (2000, None, "four"), (600, 2000, "four"), (1800, 6000, "four")]
    thresholds = []
    for r, t, null in counts:
        cap = eight.cap(".01", null, t is not None)
        k = eight.critical(r, cap)
        if r <= 40:
            values = [comb(r, i)*cap**i*(1-cap)**(r-i) for i in range(r+1)]
            expected = next((j for j in range(r+1) if sum(values[j:]) <= Q(1, 100)), None)
            check(expected == k, "exact binomial tail")
        thresholds.append(k)
    if full:
        check(thresholds[-8:] == [856, 1412, 151, 223, 642, 1403, 433, 1265], "critical values")
    return {"circuits": len(cases), "settings_times_words": words, "thresholds": thresholds}


def frontier():
    pts = trade.VERTICES
    Q2 = trade.Quad
    for k, (p, q) in enumerate(pts[1:], 1):
        check(trade.acceptance(p) == (q, {k: Q2(1)}) and trade.max_acceptance(q/p) == p,
              "exact vertex and inverse")
        check((ROOT/trade.protocol(k)["file"]).is_file(), "circuit path")
    check(trade.max_acceptance(0) == 1 and trade.max_acceptance(1) == 0
          and trade.max_acceptance("0.6") == Q2(-5, 5, 4), "extremes and inverse")
    check(trade.exact(eight.cap(0, "five-t", False)) > (1+2*pts[-1][1])/3
          and trade.exact(eight.cap(0, "five-t", True)) > (1+2*pts[1][1]/pts[1][0])/3,
          "safe ceiling rounding")
    for i in range(1, 101):
        p = Q2(i, 0, 100)
        q, weights = trade.acceptance(p)
        check(1 <= len(weights) <= 2 and min(weights.values()) > 0 and sum(weights.values()) == 1
              and sum(w*pts[k][0] for k, w in weights.items()) == p
              and sum(w*pts[k][1] for k, w in weights.items()) == q
              and trade.max_acceptance(q/p) == max(p, pts[1][0]), "attaining mixtures")
    for fn, value in [(trade.acceptance, 0), (trade.acceptance, -1), (trade.acceptance, 2),
                      (trade.max_acceptance, -1), (trade.max_acceptance, 2)]:
        try:
            fn(value)
        except ValueError:
            continue
        raise ArithmeticError("invalid requested operating point")
    return {"vertices": 4, "mixtures_and_inverse": 100}


def verify_gap(full=False):
    return {"five_T_frontier": frontier(), "prices": schedules(7 if full else 4), "rectangle_dimensions": packing(160 if full else 30),
            "integer_effective_rank": integer_bound(9 if full else 5), "completion": completion(),
            "triangles": triangles(), "D_classification": verify_ports(), "readout": gates_and_scores(full)}


if __name__ == "__main__":
    print(verify_gap(True))
