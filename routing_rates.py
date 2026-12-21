"""Exact optimal fidelity exponent and a finite period attaining it.

Units are pairs of a common dimension d. In the qubit case the optimal
squared fidelity of k identical batches is at most 2**(-k*loss), with
equality at every multiple of the reported period. All arithmetic is rational.
"""
from __future__ import annotations

import argparse
from collections import Counter
from fractions import Fraction as Q
from itertools import permutations
import json
from math import lcm
from pathlib import Path

from routing import LABS, LINKS, SPLITS, parse_links, plan, relabel

GROUPS = ("ABC", "ABD", "ACD", "BCD", "ABCD")
# (costs for the three cluster assignments, prices for the six links).
# All permutations of A,B,C,D are used. Entries are single decimal digits.
REPRESENTATIVES = (
    ("111", "010110"), ("221", "111111"), ("221", "111101"), ("221", "111100"),
    ("222", "111112"), ("322", "221111"), ("333", "121222"), ("333", "121212"),
    ("433", "231221"), ("444", "222323"), ("544", "332223"), ("544", "331322"),
    ("554", "333322"), ("666", "343434"),
)


def build_prices():
    rows = set()
    for a, w in REPRESENTATIVES:
        v = tuple(map(int, a+w))
        for order in permutations(LABS):
            z = relabel(v, "".join(order))
            vprices = z[3:]
            costs = tuple(max(p for link, p in zip(LINKS, vprices) if set(link) <= set(group))
                          for group in GROUPS)
            rows.add((z[:3], vprices, costs))
    return tuple(sorted(rows))


PRICES = build_prices()


def dot(a, b):
    return sum(x*y for x, y in zip(a, b))


def net(a, b):
    return tuple(x-y for x, y in zip(a, b))


def _rational(xs, size):
    xs = tuple(xs)
    if len(xs) != size or not all(type(x) in (Q, int) and x >= 0 for x in xs):
        raise ValueError(f"expected {size} nonnegative integers or fractions")
    return tuple(map(Q, xs))


def excess(row, n, x, g):
    a, w, c = row
    return dot(w, x)-dot(a, n)-dot(c, g)


def bound(n, y, b=(0,)*6, g=(0,)*5):
    """Return the loss and a maximizing price row."""
    n, y, b, g = (_rational(v, k) for v, k in ((n, 3), (y, 6), (b, 6), (g, 5)))
    x = net(y, b)
    gap, row = max((excess(row, n, x, g)/max(row[1]), row) for row in PRICES)
    return max(Q(0), gap), row


def _repair(n, kept, pool):
    """Move spurious padding to a kept output. Counts are integers.

    At least one of the six directions works by the missing-stock lemma.
    Use the largest admissible multiple to handle large inventories.
    """
    for i in range(6):
        while kept[i] < 0:
            x = net(kept, pool)
            slack = [-excess(r, n, x, (0,)*5) for r in PRICES]
            best = (0, None)
            for j in range(6):
                if x[j] <= 0:
                    continue
                step = min(-kept[i], x[j])
                for left, (_, w, _) in zip(slack, PRICES):
                    if w[i] > w[j]:
                        step = min(step, left//(w[i]-w[j]))
                if step > best[0]:
                    best = step, j
            step, j = best
            if not step:
                raise ArithmeticError("no repair for excess padding")
            kept[i] += step
            kept[j] -= step


def allocate(n, y, b, g, loss):
    """Peel integral labels. Use all triples before the four-reader labels.

    During peeling padding is an additional all-party budget with the
    same prices as a GHZ4. Repairs enforce nonnegative retained outputs.
    """
    if any(type(v) is not int for v in n+y+b+g+(loss,)):
        raise ValueError("allocate requires integer counts")
    slacks = [max(row[1])*loss-excess(row, n, net(y, b), g) for row in PRICES]
    if min(slacks) < 0:
        raise ValueError("loss is below the converse")
    kept, pool = list(y), list(b)
    distribution = {}
    for i, left in enumerate(g+(loss,)):
        label = min(i, 4)
        group = GROUPS[label]
        while left:
            for j, link in enumerate(LINKS):
                if not set(link) <= set(group):
                    continue
                weights = [c[label]-w[j] for _, w, c in PRICES]
                step = min([left]+[s//t for s, t in zip(slacks, weights) if t])
                if step:
                    slacks = [s-step*t for s, t in zip(slacks, weights)]
                    if i == 5:
                        kept[j] -= step
                    else:
                        pool[j] += step
                        distribution[group, link] = distribution.get((group, link), 0)+step
                    left -= step
                    break
            else:
                raise ArithmeticError("no integral label choice")
    _repair(n, kept, pool)
    if any(excess(r, n, net(kept, pool), (0,)*5) > 0 for r in PRICES):
        raise ArithmeticError("residual Bell demand is infeasible")
    return kept, pool, distribution


def _label(keys, values):
    return {name: value for name, value in zip(keys, values) if value}


def solve(counts, target, stock=(0,)*6, ghz=(0,)*5):
    """Give both a dual upper bound and an integer schedule attaining it."""
    n, y, b, g = (_rational(v, k) for v, k in
                  ((counts, 3), (target, 6), (stock, 6), (ghz, 5)))
    loss, row = bound(n, y, b, g)
    scale = lcm(loss.denominator, *(a.denominator for xs in (n, y, b, g) for a in xs))
    ns, ys, bs, gs = [tuple(int(t*scale) for t in xs) for xs in (n, y, b, g)]
    zs, supply, assigned = allocate(ns, ys, bs, gs, int(loss*scale))
    kept = tuple(Q(z, scale) for z in zs)
    dist = {link: Q(v, scale) for link, v in assigned.items()}
    schedule = plan(ns, zs, supply)
    if schedule["status"] == "impossible":
        raise ArithmeticError("integer period failed")
    # A Bell-only switch may require two copies. Fully expand its accounting
    # so that all user-visible quantities refer to the same period.
    period = scale*schedule["batches"]
    pad = net(y, kept)
    if sum(pad) != loss or min(pad) < 0 or any((v*period).denominator != 1 for v in pad):
        raise ArithmeticError("unattainable padding")
    a, w, c = row
    certificate = None
    if loss:
        certificate = {"cluster_costs": list(a), "edge_weights": _label(LINKS, w),
                       "ghz_costs": _label(GROUPS, c), "divide_by": max(w)}
    return {"loss_per_batch": str(loss), "price_certificate": certificate,
            "period": period,
            "clusters": _label(SPLITS, (int(t*period) for t in n)),
            "initial_bells": _label(LINKS, (int(t*period) for t in b)),
            "ghz_to_bell": [{"from": h, "to": e, "count": int(t*period)}
                            for (h, e), t in sorted(dist.items())],
            "untouched": schedule["untouched"], "schedule": schedule["schedule"],
            "perfect_pairs": _label(LINKS, (int(t*period) for t in kept)),
            "pad_with_product_zeros": _label(LINKS, (int(t*period) for t in pad)),
            "fidelity_on_period": f"d^(-{int(period*loss)})"}


def catalytic(counts, target, stock=(0,)*6, ghz=(0,)*5):
    """Compute the limiting squared fidelity with exact marginal catalyst return.

    The fraction of perfect blocks per cycle equals that limit. At phase r
    store r inputs and the number of pending outputs described in the paper.
    The conversion at the wrap is an ordinary exact LOCC schedule.
    """
    n, y, b, g = (_rational(v, k) for v, k in
                  ((counts, 3), (target, 6), (stock, 6), (ghz, 5)))
    prices = [(Q(dot(a, n)+dot(w, b)+dot(c, g), dot(w, y)), (a, w, c))
              for a, w, c in PRICES if dot(w, y)]
    ratio, row = min(prices, default=(Q(1), None))
    fraction = min(Q(1), ratio)
    conversion = solve(n, tuple(fraction*t for t in y), b, g)
    if Q(conversion["loss_per_batch"]):
        raise ArithmeticError("cycle not exact")
    repeat = lcm(fraction.denominator, *(t.denominator for t in y), conversion["period"])
    paid = repeat*fraction
    proof = None
    if ratio < 1:
        a, w, c = row
        proof = {"edge_weights": _label(LINKS, w), "cluster_costs": list(a),
                 "ghz_costs": _label(GROUPS, c), "capacity": str(dot(a, n)+dot(w, b)+dot(c, g)),
                 "target_price": str(dot(w, y))}
    return {"limiting_catalytic_fidelity": str(fraction), "upper_certificate": proof,
            "cycle_batches": repeat, "perfect_batches": int(paid),
            "wrap_repetitions": repeat//conversion["period"], "wrap_plan": conversion}


def parse_groups(items):
    result = Counter()
    for item in items:
        key, sep, count = item.partition("=")
        key = "".join(sorted(key.upper()))
        if key not in GROUPS or not sep or not count.isascii() or not count.isdigit():
            raise ValueError(f"expected a GHZ subset and a count, got {item!r}")
        result[key] += int(count)
    return tuple(result[k] for k in GROUPS)


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("counts", nargs=3, type=int, metavar="N")
    p.add_argument("--target", nargs="+", required=True, metavar="AB=2")
    p.add_argument("--stock", nargs="*", default=[], metavar="AC=1")
    p.add_argument("--ghz", nargs="*", default=[], metavar="ABC=1")
    mode = p.add_mutually_exclusive_group()
    mode.add_argument("--qasm", type=Path, help="write a new qubit circuit for the attaining period")
    mode.add_argument("--catalytic", action="store_true",
                      help="limiting fidelity and cycle for a catalyst returned in its marginal")
    args = p.parse_args()
    try:
        method = catalytic if args.catalytic else solve
        result = method(args.counts, parse_links(args.target), parse_links(args.stock), parse_groups(args.ghz))
        if args.qasm:
            from routing_circuit import period_circuit
            source = period_circuit(result)
            with args.qasm.open("x", encoding="utf8", newline="\n") as stream:
                stream.write(source)
            result["circuit"] = str(args.qasm)
    except (OSError, ValueError) as exc:
        p.error(str(exc))
    print(json.dumps(result, indent=2))


if __name__ == "__main__":
    main()
