"""Exact syndrome table, witness and decision checks for the stronger audit."""
from collections import Counter
from fractions import Fraction as Q
from pathlib import Path
import sys

sys.path[:0] = [str(p) for p in Path(__file__).resolve().parents[:2]]
import audit as a
from hidden_ring import (ideal, partner, pauli, decoded_pairs, require,
                         verify_pairing, MEASURE, CHANNEL)
from witness import tail


def verify_optimal():
    # Independently evaluate each measured Pauli on every basis state.
    high = (1, 2, 4, 5, 6, 8, 9, 14, 16, 32, 48)
    dangers = {12: MEASURE[12], 20: CHANNEL[20], 24: CHANNEL[24],
               36: ("IY", "YZ"), 40: ("ZY", "IX"), 52: MEASURE[52], 56: MEASURE[56]}
    states = [partner(i) for i in range(64)]
    counts = Counter()
    for s, (axes, checks, w) in a.CHECKS.items():
        require(a.layout(6, s) == (axes, checks), "layout")
        group = []
        for mask, sign in checks:
            x = sum(1 << i for i, basis in enumerate(axes) if basis in "XY" and mask >> i & 1)
            z = sum(1 << i for i, basis in enumerate(axes) if basis in "ZY" and mask >> i & 1)
            require(mask == (x | z), "measured positions")
            ys = (x & z).bit_count()
            require(ys % 2 == 0, "real parity")
            group.append((x, z, (-1)**(sign+ys//2)))
        for j, v in enumerate(states):
            if all(pauli(v, x, z) == [r*t for t in v] for x, z, r in group):
                counts[j] += w
    require(counts[0] == 14 and all(counts[t] == 2 for t in dangers), "sharp span")
    require(tuple(i for i in range(1, 64) if counts[i] > 2) == high, "high modes")
    require(all(counts[i] <= 6 for i in high), "upper count")
    cover = [[j for j in high if j < 16 and (j & mask).bit_count()%2 == 0]
             for mask in (6, 8)]+[[16, 32, 48]]
    require(set().union(*map(set, cover)) == set(high), "three subspaces")
    require(sum(a.OPTIMIZED.values()) == 90 and
            sum(a.OPTIMIZED[s] for s in a.CHECKS) == 42, "trial weights")
    # A separate restricted decoder saturates the bound on each of seven
    # directions. The two signs give one perfect and one erroneous Bell word.
    for t, axes in dangers.items():
        v = states[t]
        signs = [decoded_pairs([x+sign*(1j if t == 12 else 1)*y for x, y in zip(ideal(), v)], axes)
                 for sign in (1, -1)]
        require(any("I" in m for m in axes) and min(verify_pairing(*signs)) >= 1, "bad direction")
    q = a.OPT_LIMIT
    require((45*(q-Q(1, 10**6))-28)**2 < 145 < (45*q-28)**2, "outward rounding")
    require(tail(462, 500, q) <= Q(1, 100) < tail(461, 500, q), "critical value")
    for line in (False, True):
        require(a.predict(6, 0, 0, 0, line=line, optimized=True)["mean"] == 1, "perfect test")
    legal = [["S01", "lost"], ["X", "lost"]]
    require(a.evaluate(6, legal, 2, optimized=True)["passed"] == 0, "complete records")
    for bad in ("L", "R", "S00"):
        try:
            a.evaluate(6, [[bad, "lost"]], 1, optimized=True)
        except ValueError:
            continue
        raise AssertionError("incompatible input check")
    return {"input_counts": [counts[t] for t in range(64)], "cover": cover,
            "worst_directions": sorted(dangers), "critical": 462}


if __name__ == "__main__":
    print(verify_optimal())
