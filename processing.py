"""Four-laboratory Bell throughput with a bound on sources processed together.

A group uses elementary independent cluster, Bell and GHZ factors. Prices are
exact, as are the time-sharing schedules. See paper/blocks.pdf for scope.
Python 3.10+, no external packages.
"""
from __future__ import annotations

import argparse
from collections import Counter
from fractions import Fraction as Q
from functools import lru_cache
from itertools import combinations, permutations, product
import json
from math import lcm
from pathlib import Path

from routing import LABS, LIBRARY, LINKS, SPLITS, parse_links, relabel
from routing_rates import GROUPS, PRICES, dot

# Each row is (cluster, output, Bell stock). The cost of a GHZ source
# is the largest stock coefficient on an edge between its readers.
THREE = (("333", "112222", "222222"), ("333", "111222", "111222"))
TWO = (
    ("111", "000011", "111111"), ("111", "000001", "110001"),
    ("211", "110001", "111101"), ("211", "110000", "111100"),
    ("333", "222222", "222222"), ("333", "122222", "122222"),
    ("333", "112222", "112222"), ("333", "111222", "111222"),
    ("432", "221211", "221211"),
)
SOURCE_NAMES = SPLITS + LINKS + GROUPS


def covered(group):
    return tuple(e for e in LINKS if set(e) <= set(group))


def label_cost(s):
    return tuple(max(s[LINKS.index(e)] for e in covered(t)) for t in GROUPS)


def cost_row(a, w, s, c):
    """Coordinates are cluster counts, outputs, stock and GHZ counts."""
    return a + tuple(-t for t in w) + s + c


@lru_cache(maxsize=2)
def extensions(k):
    if k not in (2, 3):
        raise ValueError("extension table must be 2 or 3")
    rows = set()
    for a, w, s in (TWO if k == 2 else THREE):
        for p in permutations(LABS):
            order = "".join(p)
            z = relabel(tuple(map(int, a+w)), order)
            b = relabel(tuple(map(int, a+s)), order)[3:]
            rows.add(cost_row(z[:3], z[3:], b, label_cost(b)))
    return tuple(sorted(rows))


@lru_cache(maxsize=5)
def prices(k):
    if type(k) is not int or k < 1:
        raise ValueError("group size must be a positive integer")
    if k == 1:
        return tuple(cost_row((1,)*3, w, w, label_cost(w))
                     for w in product((0, 1), repeat=6) if any(w))
    base = tuple(cost_row(a, w, w, c) for a, w, c in PRICES)
    return base + (() if k >= 5 else extensions(min(k, 3)))


def unit(size, i):
    return tuple(int(j == i) for j in range(size))


def counts(names, items):
    tally = Counter(items)
    if any(key not in names for key in tally):
        raise ValueError("unknown resource")
    return tuple(tally[t] for t in names)


def labels(names, v):
    return {key: n for key, n in zip(names, v) if n}


def size(v):
    return sum(v[:3])+sum(v[9:])


def _swap(target, x, y):
    # x and y meet at the relay, their unshared ends make target.
    return LIBRARY[(0,)*3+tuple(int(t == target)-int(t in (x, y)) for t in LINKS)]


@lru_cache(maxsize=1)
def recipes():
    """The two unassisted square copies are four ordinary swaps.

    Each dictionary value is a physical template, a site permutation and
    the list of assignments (GHZ factor, Bell edge) made inside this group.
    """
    table = {}
    for v, (name, order) in LIBRARY.items():
        if name in ("square", "two_squares"):
            continue
        row = v[:3]+tuple(max(0, t) for t in v[3:])+tuple(max(0, -t) for t in v[3:])+(0,)*5
        table[row] = (name, order, ())
    for e in LINKS:
        vec = unit(6, LINKS.index(e))
        table[(0,)*3+vec+vec+(0,)*5] = ("keep", "ABCD", ())

    def add(target, stock, steps, assignments):
        ys = () if target is None else (target,)
        col = (0,)*3 + counts(LINKS, ys) + counts(LINKS, stock)
        col += counts(GROUPS, [g for g, _ in assignments])
        table[col] = (*steps, assignments)

    for g in GROUPS:
        first = covered(g)[0]
        drop = LIBRARY[(0,)*3+tuple(-int(t == first) for t in LINKS)]
        add(None, (), drop, ((g, first),))
        for e in covered(g):
            add(e, (), ("keep", "ABCD"), ((g, e),))
        for outside in sorted(set(LABS)-set(g)):
            for u, v in permutations(g, 2):
                e, x, y = (''.join(sorted(s)) for s in (u+outside, u+v, v+outside))
                add(e, (y,), _swap(e, x, y), ((g, x),))
    for g, h in combinations(GROUPS[:4], 2):
        u, = sorted(set(g)-set(h))
        v, = sorted(set(h)-set(g))
        mid = min(set(g) & set(h))
        e, x, y = (''.join(sorted(s)) for s in (u+v, u+mid, v+mid))
        add(e, (), _swap(e, x, y), ((g, x), (h, y)))
    return table


def _integer(xs, length):
    xs = tuple(xs)
    if len(xs) != length or any(type(x) is not int or x < 0 for x in xs):
        raise ValueError("use nonnegative integer counts")
    return xs


def limiting(rows, inventory, order):
    candidates = ((Q(dot(r, inventory), -dot(r[3:9], order)), r)
                  for r in rows if dot(r[3:9], order) < 0)
    return min(candidates)


def price_details(row):
    return {"cluster_costs": labels(SPLITS, row[:3]),
            "link_prices": labels(LINKS, [-v for v in row[3:9]]),
            "stock_costs": labels(LINKS, row[9:15]),
            "ghz_costs": labels(GROUPS, row[15:])}


def _split(k, point):
    # Every subtraction reaches a proper face. A feasible point lies in
    # a cone spanned by the listed recipes. All arithmetic is rational.
    rows = prices(k)
    pri = sorted((v for v in recipes() if size(v) <= k),
                 key=lambda v: (-sum(v[3:9]), size(v), v))
    left = list(map(Q, point))
    slacks = [dot(r, left) for r in rows]
    if min(left+slacks) < 0:
        raise ValueError("point outside the recipe cone")
    answer = []
    while any(left):
        for v in pri:
            if any(a and not b for a, b in zip(v, left)):
                continue
            weights = [dot(r, v) for r in rows]
            if any(w and not t for w, t in zip(weights, slacks)):
                continue
            a = min(x/y for x, y in zip(left+slacks, list(v)+weights) if y)
            left = [x-a*y for x, y in zip(left, v)]
            slacks = [x-a*y for x, y in zip(slacks, weights)]
            if a <= 0 or min(left+slacks) < 0 or len(answer) >= 20:
                raise ArithmeticError("failed to reach a smaller face")
            answer.append((a, v))
            break
        else:
            raise ArithmeticError("incomplete recipe cone")
    return answer


def upper_prices(k, dimension=2):
    """Finite outer bounds. The schedule cone itself is dimension independent."""
    if type(dimension) is not int or dimension < 2:
        raise ValueError("choose an integer dimension of at least two")
    if k not in (3, 4) or (k == 3 and dimension == 2):
        return prices(k)
    rows = list(prices(5))
    for row in extensions(3):
        if k == 4:
            # One unit per shared label covers every unresolved excess.
            row = row[:15] + tuple(x+1 for x in row[15:])
        elif sum(row[3:9]) == -10:
            # A possible excess of one needs two four-reader factors.
            row = tuple(2*x for x in row[:-1]) + (2*row[-1]+1,)
        rows.append(row)
    return tuple(rows)


def solve(k, clusters, demand, stock=(0,)*6, ghz=(0,)*5, *, dimension=2):
    """Produce a rate interval and a schedule attaining its lower endpoint."""
    n = _integer(clusters, 3)
    y = _integer(demand, 6)
    b = _integer(stock, 6)
    g = _integer(ghz, 5)
    if not any(y):
        raise ValueError("positive demand required for a throughput calculation")
    inv = n+(0,)*6+b+g
    rate, row = limiting(prices(k), inv, y)
    free, unrestricted = limiting(prices(5), inv, y)
    outer, bound = limiting(upper_prices(k, dimension), inv, y)
    point = n+tuple(rate*t for t in y)+b+g
    pieces = _split(k, point)
    period = lcm(rate.denominator, *(t.denominator for t, _ in pieces))
    target = tuple(int(t*rate*period) for t in y)
    steps = []
    for scale, v in pieces:
        name, order, assignment = recipes()[v]
        steps.append({"template": name, "ABCD_to": order, "repeat": int(scale*period),
                      "inputs": labels(SOURCE_NAMES, v[:3]+v[9:]),
                      "outputs": labels(LINKS, v[3:9]),
                      "ghz_to_bell": [{"from": h, "to": e} for h, e in assignment]})
    return {"group_limit": k, "dimension": dimension, "achieved": str(rate), "upper": str(outer),
            "exact_rate": rate == outer, "unrestricted": str(free),
            "recipe_limit": price_details(row), "converse": price_details(bound),
            "period": period, "orders_in_period": int(period*rate),
            "total_inputs": labels(SOURCE_NAMES, tuple(period*x for x in n+b+g)),
            "total_outputs": labels(LINKS, target), "groups": steps}


def circuit(result):
    """Emit a qubit circuit. Equivalent copies of the same edge are fungible.

    Keep, drop and swap precede larger groups. This ensures that all GHZ
    labels go to groups with at most two inputs, even when several need
    the same edge and the compiler chooses a different ordering.
    """
    from routing_circuit import circuit as emit
    if result["dimension"] != 2:
        raise ValueError("OpenQASM export requires qubits")
    totals = result["total_inputs"]
    pool = Counter({e: totals.get(e, 0) for e in LINKS})
    labels_in = []
    untouched = Counter()
    order = sorted(result["groups"], key=lambda row: row["template"] not in ("keep", "drop", "swap"))
    schedule = []
    for row in order:
        copies = row["repeat"]
        for item in row["ghz_to_bell"]:
            pool[item["to"]] += copies
            labels_in.append(dict(item, count=copies))
        if row["template"] == "keep":
            edge, = row["outputs"]
            untouched[edge] += copies
        else:
            schedule.append(row)
    tasks = {"status": "feasible", "batches": 1, "clusters": totals,
             "untouched": untouched, "stock": pool, "target": result["total_outputs"],
             "schedule": schedule}
    data = emit(tasks, assignments=labels_in, period=result["period"])
    label = (f"// Input batches: {result['period']}, complete orders: {result['orders_in_period']}\n"
             f"// At most {result['group_limit']} elementary inputs per group")
    return data.replace(f"// Number of input and output batches: {result['period']}", label)


def main():
    from routing_rates import parse_groups
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("counts", nargs=3, type=int, metavar="N")
    p.add_argument("--limit", required=True, type=int, help="maximum number of sources per group")
    p.add_argument("--target", nargs="+", required=True, metavar="AB=2")
    p.add_argument("--stock", nargs="*", default=[], metavar="AC=1")
    p.add_argument("--ghz", nargs="*", default=[], metavar="ABC=1")
    p.add_argument("--dimension", type=int, default=2, help="common local dimension (default 2)")
    p.add_argument("--qasm", type=Path, help="new file for the constructed period")
    args = p.parse_args()
    try:
        result = solve(args.limit, args.counts, parse_links(args.target),
                       parse_links(args.stock), parse_groups(args.ghz), dimension=args.dimension)
        if args.qasm:
            source = circuit(result)
            with args.qasm.open("x", encoding="utf8", newline="\n") as stream:
                stream.write(source)
            result["circuit"] = str(args.qasm)
    except (OSError, ValueError) as exc:
        p.error(str(exc))
    print(json.dumps(result, indent=2))


if __name__ == "__main__":
    main()
