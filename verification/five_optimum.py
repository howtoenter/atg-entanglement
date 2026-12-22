"""Rebuild the five-T success versus fidelity frontier for the eight-qubit input.

Run "python verification/five_optimum.py" with NumPy installed to compare
the full calculation with five_bounds.json. The standard-library suite
checks the small census and the final assembly using the stored table.
The latter does not rerun either of the two large integer calculations.
"""
from __future__ import annotations

import argparse
from collections import Counter
import json
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from five_labs import HALF, OPTIMUM, PRICES, Quad, RT, V, VERTICES, census, marked, sq
from magic import require

REFERENCE = HERE/"five_bounds.json"


def choose_cap(price, caps):
    # cap is one quarter of the total comparison mass. Its restriction
    # to the rejected records is at least c/4 times rejected probability.
    values = []
    for cap, c in zip(caps, (HALF, Quad(2, 0, 3))):
        p = (cap-c/4)/(HALF-c/4)
        require(0 <= p <= 1, "intersection")
        values.append(max(Quad(0), cap-price, (HALF-price)*p))
    return max(values)


def envelope(j, bounds, caps):
    price = PRICES[j]
    rows = marked()
    counts = Counter()
    maxima = {}
    ties = 0
    target = max(q-price*p for p, q in VERTICES)
    for f, h, tag, p, w in rows:
        k = h, tag
        counts[k] += 1
        require(0 < p < 1 and 0 <= bounds[w][j] <= 1, "conditional range")
        candidate = p*(f-price)+(1-p)*bounds[w][j]
        maxima[k] = max(maxima.get(k, Quad(0)), candidate)
        if candidate == target:
            ties += 1
            if j == 0:
                require(k == (0, 0) and p == (8-RT)/16 and f == (81+45*RT)/248
                        and bounds[w][0] == (35+15*RT)/124, "deterministic equality")
    ordinary = max(v for (_, tag), v in maxima.items() if tag != -5)
    require(ordinary == target and HALF-price < target, "unexceptional second check")
    # Negative first sign, visible on all five slots. If type 1 occurs
    # anywhere in its subtree, use the comparison at the opposite sign.
    # Otherwise type 2 suffices, even with the trivial ceiling opposite.
    prob = (8-RT)/16
    negative = max(maxima[1, -5], maxima[2, -5], HALF-price)
    positive = choose_cap(price, caps)
    mixed = prob*negative+(1-prob)*positive
    other = prob*max(HALF-price, maxima[2, -5])+(1-prob)*(HALF-price)
    require(max(mixed, other) < target, "visible first sign")
    return {"price": price.coeffs(), "support": target.coeffs(),
            "classes": [{"first": h, "tag": tag, "count": counts[h, tag],
                         "conditional_ceiling": maxima[h, tag].coeffs()}
                        for h, tag in sorted(maxima)],
            "opposite_ceiling": positive.coeffs(), "type_1_possible": mixed.coeffs(),
            "type_2_only": other.coeffs(), "ties": ties}


def assemble(bounds, compare):
    require(set(bounds) == {t[-1] for t in marked()} and len(bounds) == 50, "all recoveries")
    caps = [Quad(*compare[k]) for k in ("lone_A_or_B", "lone_D")]
    require(caps == [t/(4*(10+6*sq(V))) for t in (Quad(20756, 0, 1000), Quad(2082, 0, 100))],
            "comparison normalization")
    slopes = [(b-a)/(t-s) for (s, a), (t, b) in zip(VERTICES, VERTICES[1:])]
    require(slopes == [(5+3*RT)/14, HALF, PRICES[2], PRICES[1]]
            and all(u > v for u, v in zip(slopes, slopes[1:])), "upper hull slopes")
    require(all(min((5+3*RT)*p/14, (p+V/4)/2) >= q for p, q in VERTICES)
            and VERTICES[-1] == (1, OPTIMUM), "universal slopes")
    return [envelope(j, bounds, caps) for j in range(len(PRICES))]


def calculate():
    from five_compare import verify
    from five_recovery import solve
    compare = verify()
    arrays = sorted({t[-1] for t in marked()})
    bounds = {w: solve(w) for w in arrays}
    return {"interpretation": "Each [a,b,d] represents (a + b sqrt(2))/d.",
            "census": census(), "comparison": compare,
            "envelope": assemble(bounds, compare),
            "recoveries": [{"weights": [[x.a, x.b] for x in w],
                            "upper_by_price": [z.coeffs() for z in v]} for w, v in bounds.items()]}


def stored():
    data = json.loads(REFERENCE.read_text(encoding="utf8"))
    bounds = {tuple(Quad(a, b) for a, b in row["weights"]): [Quad(*q) for q in row["upper_by_price"]]
              for row in data["recoveries"]}
    report = assemble(bounds, data["comparison"])
    info = census()
    require(info == data["census"] and report == data["envelope"], "recorded ceilings")
    return {"census": info, "from_stored_recoveries_and_comparison": report}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--save", type=Path, help="write a fresh result instead of comparing")
    args = parser.parse_args()
    result = calculate()
    if args.save:
        args.save.write_text(json.dumps(result, indent=2)+"\n", encoding="utf8")
    else:
        require(json.loads(REFERENCE.read_text(encoding="utf8")) == result,
                "different from five_bounds.json")
    for k in ("census", "comparison", "envelope"):
        print(k, result[k])
