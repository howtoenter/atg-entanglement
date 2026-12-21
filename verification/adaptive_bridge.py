"""Finite checks for record-dependent splits of a single bridge batch.

The filter samples are diagnostics. They do not prove the matrix lemmas.
All entries are Gaussian integers small enough for exact arithmetic in
binary64, or plain Python integers in the family approaching 3/4.
"""
from fractions import Fraction as Q
from itertools import combinations, permutations, product
from pathlib import Path
from random import Random
import sys

sys.path[:0] = [str(Path(__file__).resolve().parents[1]), str(Path(__file__).resolve().parent)]
import audit as a
from audit_tests import SCENARIOS, plan


def require(ok, reason):
    if not ok:
        raise AssertionError(reason)


def cuts(word):
    # Four sites and the three distinct 2 by 2 cuts. Derive counts one
    # source at a time. P has one repeated link per side of the phase.
    return tuple(sum((1 if len(left) == 1 or left == "AB" else 2) if e == "P"
                     else int((e[0] in left) != (e[1] in left)) for e in word)
                 for left in ("A", "B", "C", "D", "AB", "AC", "AD"))


def splits():
    src = ("P", "P", "BD", "AD", "BC")
    out = ("AB", "AB", "CD", "CD", "AC")
    types = set()
    surviving = 0
    for width in (1, 2):
        for idx in combinations(range(5), width):
            parts = [tuple(e for j, e in enumerate(src) if (j in idx) == b) for b in (True, False)]
            for alloc in product((True, False), repeat=5):
                want = [tuple(e for e, flag in zip(out, alloc) if flag == b) for b in (True, False)]
                if all(all(i >= j for i, j in zip(cuts(s), cuts(w))) for s, w in zip(parts, want)):
                    types.add((parts[0], want[0]))
                    surviving += 1
    require(types == {(("P",), ("AB", "CD")), (("P", "P"), ("AB", "AB", "CD", "CD")),
                      (("P", "BC"), ("CD", "AC")), (("P", "AD"), ("AB", "AC")),
                      (("BD", "AD"), ("AB",)), (("BD", "BC"), ("CD",))}, "cut classification")
    return {"internal_labelled": 15*32, "passed_cuts": surviving, "types": len(types)}


def assignments():
    # v and Sv give two diagonal scores in the unit square with sum <= 3/2.
    # Check the vertices of that polygon for both pairs.
    vertices = [(0, 0), (0, 2), (1, 2), (2, 1), (2, 0)]
    count = 0
    for perm in permutations(range(4)):
        for u, v in product(vertices, repeat=2):
            diag = u+v
            score = sum(2 if i < j else diag[i] if i == j else 0 for i, j in enumerate(perm))
            require(score <= 6, "opposite triangular arrays")
            count += 1
    # Binary vertices of the rows of w sorted in the common y order.
    weights = 0
    for w in product(((0, 0), (1, 0), (1, 1)), repeat=2):
        for p, q in product(permutations(range(2)), repeat=2):
            require(sum(w[i][p[i]]+1-w[i][q[i]] for i in (0, 1)) <= 3, "dephased assignment")
            weights += 1
    return [count, weights]


def norm(t):
    return int(t.real)**2+int(t.imag)**2


def check_two(A, B, C, D):
    # A[i,u,a], B[i,v,b], C[j,r], D[j,s,a,b].
    # Omit common normalization. Accumulate all 4*4*2*2 output entries.
    p = test = overlap = 0
    for u, v, r, s in product(range(4), range(4), range(2), range(2)):
        total = 0
        for i, j in product(range(2), repeat=2):
            value = C[j, r]*sum(A[i, u, x]*B[i, v, y]*D[j, s, x, y] for x, y in product(range(2), repeat=2))
            total += (-1)**(i*j)*value
            test += norm(value)
        p += norm(total)
        if u == v and r == s:
            overlap += total
    q = Q(norm(overlap), 8)
    require(4*q <= 3*min(p, test), "two estimates in case II")
    return p, test, q


def check_three(A, B, C, D):
    # A[i,u,h,x], B[i,v], C[j,r,k], D[j,s,x] with common stock index x.
    p = test = overlap = 0
    for u, v, h, k, r, s in product(range(4), range(4), *(range(2),)*4):
        total = 0
        for i, j in product(range(4), repeat=2):
            value = B[i, v]*C[j, r, k]*sum(A[i, u, h, x]*D[j, s, x] for x in range(2))
            total += (-1)**((i & j).bit_count())*value
            test += norm(value)
        p += norm(total)
        if u == v and r == s and h == k:
            overlap += total
    q = Q(norm(overlap), 16)
    require(q <= p and 2*q <= test, "Fourier and stock estimate in case III")


def sharp(t):
    # Suppress the first column of A_1 and B_1. Only one entry leaks
    # off the target. The filters can all be rescaled to contractions.
    A = {(i, u, x): int(i == 0 and u == x) + t*int(i == 1 and x == 1 and u == 2)
         for i, u, x in product(range(2), range(4), range(2))}
    B = {(i, v, y): A[i, v, y if i else 1-y] for i, v, y in A}
    C = {(j, r): int(j == r) for j, r in product(range(2), repeat=2)}
    D = {(j, s, x, y): int(j == s)*((1+t**4)*int(x != y)+(-1)**j*t**2*x*y)
         for j, s, x, y in product(range(2), repeat=4)}
    p, test, q = check_two(A, B, C, D)
    require(p == test and q/p == Q(3, 4)-Q(1, 4*(1+t**4)), "limiting filter")
    return str(q/p)


def filters(samples):
    rng = Random(1827)

    def array(*shape):
        return {idx: complex(rng.randrange(-2, 3), rng.randrange(-2, 3))
                for idx in product(*(range(n) for n in shape))}

    for _ in range(samples):
        check_two(array(2, 4, 2), array(2, 4, 2), array(2, 2), array(2, 2, 2, 2))
        check_three(array(4, 4, 2, 2), array(4, 4), array(4, 2, 2), array(4, 2, 2))
    return samples


def critical_counts():
    q0 = a.ceiling(14, adaptive=True)
    require((7*q0-5)**4 >= 8 > (7*(q0-Q(1, 10**6))-5)**4, "interleaved ceiling")
    require((3*a.ADAPTIVE_LIMIT-1)**2 >= 2 > (3*(a.ADAPTIVE_LIMIT-Q(1, 10**6))-1)**2
            and a.ADAPTIVE_LIMIT == a.BRIDGE_LIMIT, "same rounded adaptive ceiling")
    for n in (6, 12, 20):
        try:
            a.settings(n, adaptive=True)
        except ValueError:
            continue
        raise AssertionError("adaptive ceiling applied outside the bridge")
    result = {}
    for mode, trials, threshold in (("private", 500, 428), ("private", 2000, 1670),
                                    ("trusted", 500, 424), ("interleaved", 500, 492)):
        margin = Q(0) if mode == "trusted" else Q(1, 100)
        options = dict(private=mode == "private", trusted=mode == "trusted", adaptive=True)
        base = a.settings(14, **options)[1]
        require(base == (q0 if mode == "interleaved" else a.BRIDGE_LIMIT), "design ceiling")
        for wins in (threshold-1, threshold):
            data = [["Z", "0"*14]]*wins+[["X", "lost"]]*(trials-wins)
            row = a.evaluate(14, data, trials, margin=margin, **options)
            require(row["at_one_percent"] == (wins == threshold), "record scorer")
        result[mode+"_"+str(trials)] = threshold
    power = [plan(500, a.ADAPTIVE_LIMIT+Q("0.01"),
                  a.predict(14, *rates, private=True, adaptive=True)["mean"])[2] for rates in SCENARIOS]
    return result, power


def verify_adaptive(full=False):
    counts, power = critical_counts()
    return {"splits": splits(), "assignment_vertices": assignments(),
            "filter_samples_per_case": filters(128 if full else 8),
            "limiting_fidelities": [sharp(t) for t in (1, 2, 8, 128)],
            "critical": counts, "private_500_power_ppm_floor": power}


if __name__ == "__main__":
    print(verify_adaptive(True))
