"""Two reference states for four-source groups, Secs. S5a-S6 of blocks.pdf.

No test restricts a filter to a discrete coefficient set. We certify the
arithmetic hypotheses of the analytic arguments, including nonpositive
excesses. The distinct orbits here keep a price fixed.
"""
from collections import Counter
from itertools import permutations
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from processing_check import check, cuts, dest, image, permutation, vectors, EDGES, SHARED, obstruction

PERMS = tuple(permutation(pi) for pi in permutations(range(4)))


def local_failure(n, y, delta):
    # Single and double saturation, followed by conditional equality.
    for i, j in permutations(range(4), 2):
        if delta[i]:
            continue
        edge = EDGES.index(tuple(sorted((i, j))))
        left = n[edge//2] + sum(t for g, t in zip(SHARED, n[3:]) if i in g and j in g)
        if delta[j]+y[edge] < left:
            return "single"
        if not delta[j] and y[edge ^ 1] > n[3+(edge ^ 1)]:
            return "double"
        if delta[j]+y[edge] == left:
            others = [n[jj] for jj in range(3) if jj != edge//2]
            if y[edge ^ 1]+max(others) > n[edge//2]+n[3+(edge ^ 1)]:
                return "conditional"


def reverse(n, y, delta):
    for i in range(3):
        if delta[4+i]:
            continue
        # Columns on either side span exactly that target support.
        if any(y[j] > n[3+j] for j in (2*i, 2*i+1)):
            return "column rank"
        # We only need the simple reversal with no internal target pairs.
        if y[2*i]+y[2*i+1]:
            continue
        forward = list(n[:9]) + [0]*5
        forward[i] = forward[3+2*i] = forward[4+2*i] = 0
        source = list(y)
        source[2*i:2*i+2] = n[3+2*i:5+2*i]
        start = cuts((0,)*3+tuple(source)+(0,)*5)
        if any(x > z for x, z in zip(cuts(forward), start)):
            return "reverse rank"


def enumerate_rows(path):
    # One representative per supply/order orbit under the chosen price.
    w = (2, 2, 2, 1 if path else 2, 1, 1)
    sym = [o for o in PERMS if dest(w, o) == w]
    orders = [(y, cuts((0,)*3+y+(0,)*5), sum(y), sum(x*t for x, t in zip(y, w)))
              for size in range(9) for y in vectors(6, size)]
    check(len(sym) == (2 if path else 8), "price stabilizer")
    counts = Counter()
    tail = []
    for size in range(1, 5):
        for n in vectors(14, size):
            if n != max(image(n, o) for o in sym):
                continue
            stab = [o for o in sym if image(n, o) == n]
            cap = cuts(n)
            p, q, r = n[:3]
            a, c = n[7:9]
            cost = 2*size + p+q+r - (a+c+n[6] if path else 0)
            for y, demand, total, price in orders:
                if total > 2*size or any(z > x for x, z in zip(cap, demand)):
                    continue
                if any(y < dest(y, o) for o in stab):
                    continue
                e = price-cost
                gain = max(p, q, r)
                if path:
                    gain = r + max(0, a-y[4]) + max(0, c-y[5])
                    if min(a, c) == 0:
                        gain = max(gain, p)
                bound = total - size - p-q-r + gain
                sign = "positive" if e > 0 else "negative" if e < 0 else "zero"
                if e <= bound:
                    counts[("word", sign)] += 1
                    continue
                delta = tuple(x-z for x,z in zip(cap, demand))
                if e > 0 and not any(n[9:]):
                    obstruction(n, y, tuple(i for i in range(4) if not delta[i]))
                    label = "no GHZ"
                else:
                    label = local_failure(n, y, delta) or reverse(n, y, delta)
                if not label:
                    tail.append((n, y, e, bound, delta))
                counts[(label or "tail", sign)] += 1
    return counts, tail


def final_case(path, n, y, e, bound, delta):
    """Match the exact hypotheses of the small matrix problems in S5c-d."""
    p, q, r, ab, cd, ac, bd, ad, bc, abc, abd, acd, bcd, all4 = n
    check(ab == cd == ac == abd == acd == bcd == 0, ("extra links", n))
    check(e == bound+1 and e in (0, 1), ("excess", e, bound))
    shared = abc+all4
    if not path:
        check((p, q, r, shared) == (1, 1, 1, 1) and delta[0] == delta[6] == 0
              and y == (2, 1, 2, 1, 0, 0) and e == 1, "matching")
        return "slice spaces"
    if p == 2:
        check((q, r, bd, ad, bc, shared) == (0, 0, 0, 1, 1, 0)
              and y == (1, 1, 1, 0, 1, 1) and delta[0] == delta[2] == e == 0, "phase mask")
        return "phase masks"
    check(p == 1 and y[3] == 0, "path shape")
    if e == 1:
        check(shared == 1 and r == bc == 0 and q+bd == ad == 1
              and y == (2, 1, q+1, 0, 0, 0) and delta[0] == delta[2] == 0, "one letter")
        return "phase contradiction"
    check(not shared, "zero excess")
    if ad == bc == 1:
        check(r == 0 and q+bd == 1 and y == (1, 1, q, 0, 1, 1)
              and delta[0] == delta[2] == 0, "two retained stocks")
        return "block determinant"
    check(r+ad == 1 and bc == 0 and q+bd == 2 and y[4:] == (0, 0), "two letters")
    if y[2] == q:
        check(y[:2] == (2, 1+r) and delta[0] == delta[2] == 0, "full AC")
    else:
        check(q == 2 and ((r == 1 and y[:3] == (3, 2, 1) and delta[0] == 0)
                          or (ad == 1 and y[:3] == (2, 2, 1) and delta[2] == 0)), "one full")
        check(delta[0]+delta[2]+y[2] == q, "conditional equality")
    if r:
        return "Fourier blocks"
    return "short span" if y[2] < q else "dual Gram"


def verify_tests():
    result = {}
    from processing import extensions
    for path in (False, True):
        w = (2, 2, 2, 1 if path else 2, 1, 1)
        stock = w if path else (2,)*6
        check((3,)*3+tuple(-a for a in w)+stock+(2,)*5 in extensions(3), "price")
        counts, tail = enumerate_rows(path)
        analytic = Counter(final_case(path, *case) for case in tail)
        check(len(tail) == (14 if path else 2), "terminal cases")
        check(sum(counts.values()) == (175433 if path else 47930), "rank-compatible orbits")
        result["path" if path else "matching"] = {
            "orbits": sum(counts.values()),
            "excess_order": ["negative", "zero", "positive"],
            "first_test": {key: [counts[key, s] for s in ("negative", "zero", "positive")]
                           for key in sorted({name for name, _ in counts})},
            "tail": dict(sorted(analytic.items())),
        }
    return result


if __name__ == "__main__":
    print(verify_tests())
