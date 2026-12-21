"""Checks of independent Pauli bases, homogeneous postprocessing and noise."""
from fractions import Fraction as Q
from itertools import product
from math import comb, prod
from pathlib import Path
import sys

sys.path[:0] = [str(Path(__file__).resolve().parents[1]), str(Path(__file__).resolve().parent)]
import audit as a
import pair_test as t
from audit_tests import SCENARIOS, convolve_ring, plan


def require(ok, reason):
    if not ok:
        raise AssertionError(reason)


def operator_check():
    # Independent single-pair pass in the three Pauli bases. A wrong
    # Bell word at one position has one success and two failures.
    for m in range(1, 13):
        den = 1 << (m-1)
        weights = [t.tickets(m, j) for j in range(m+1)]
        require(all(0 <= x <= den for x in weights), "coin range")
        for w in range(m+1):
            value = sum(comb(w, j)*2**j*weights[j] for j in range(w+1))
            require(3*value == (1 if w else 3)*3**w*den, "Hamming transform")
    basis = list(product("XYZ", repeat=5))
    dominated = equal = 0
    for word in product("IXYZ", repeat=5):
        count = 0
        for axes in basis:
            misses = sum(e not in ("I", s) for e, s in zip(word, axes))
            count += t.tickets(5, misses)
        new = Q(count, 16*243)
        old = Q(sum(all(e in ("I", b) for e in word) for b in "XYZ"), 3)
        require(new == (1 if word == ("I",)*5 else Q(1, 3)), "operator on Bell words")
        require(new >= old, "pointwise bound")
        dominated += int(new > old)
        equal += int(new == old)
    # Heterogeneous dimensions. An error at a position contributes
    # d failures per pass. The homogeneous ceiling uses the smallest d.
    for dims in ((2, 3, 4), (3, 3, 5), (2, 2, 3, 5), (4, 5, 7)):
        d = min(dims)
        for mask in range(1 << len(dims)):
            active = [v for k, v in enumerate(dims) if mask >> k & 1]
            score = Q(0)
            for y in product(range(2), repeat=len(active)):
                cost = prod(-v for v, bit in zip(active, y) if bit)
                coin = (1+Q(d, cost))/(1+d)
                require(0 <= coin <= 1, "heterogeneous coin")
                score += abs(cost)*coin
            require(score/prod(1+v for v in active) == (Q(1, d+1) if active else 1), "composition")
    return {"equal": equal, "strict": dominated}


def scoring():
    rows = []
    # Use Z where no flag correction is needed on the all-zero word.
    for j in range(6):
        word = sum(1 << k for k in (0, 7, 1, 8, 2)[:j])
        for coin in range(16):
            rows.append(["ZZZZZ", format(word, "014b"), str(coin)])
    rows += [["XYYZZ", "lost", "0"]]
    score = t.evaluate(14, rows, len(rows), "0.01")
    require(score["lost"] == 1 and score["passed"] == 39 and score["null_ceiling"] == "407369/500000",
            "coin boundaries")
    require(score["failed_parity_histogram"] == [16]*6, "parity failures")
    for passed in (427, 428):
        trial = [["ZZZZZ", "0"*14, "15"]]*passed+[["XYYZZ", "lost", "0"]]*(500-passed)
        require(t.evaluate(14, trial, 500, "0.01")["at_one_percent"] == (passed == 428),
                "same critical count")
    for data in ([["ZZZZZ", "0"*14, "16"]], [["Z", "0"*14, "0"]], [["ZZZZZ", "lost", ""]],
                 [["ZYXYY", "x"*14, "4"]], [], rows):
        try:
            t.evaluate(14, data, 1)
        except ValueError:
            continue
        raise AssertionError("invalid scored data")
    return score["passed"]


def sensitivity():
    """Exact 90% power designs for the two private bridge tests."""
    row = {}
    for name, null, target in (("varying", a.ADAPTIVE_LIMIT, 874158), ("fixed", a.BRIDGE_LIMIT, 874158)):
        for homogeneous in (False, True):
            def mean(e):
                rates = (".0002", Q(e, 10**6), ".005")
                return t.predict(14, *rates) if homogeneous else a.predict(14, *rates, private=True)["mean"]

            lo, hi = 0, 50000
            while hi-lo > 1:
                mid = (lo+hi)//2
                if int(mean(mid)*10**6) >= target:
                    lo = mid
                else:
                    hi = mid
            require(int(mean(lo)*10**6) >= target > int(mean(hi)*10**6), "noise boundary")
            require(plan(500, null+Q(".01"), Q(target, 10**6))[2] >= 900000
                    > plan(500, null+Q(".01"), Q(target-1, 10**6))[2], "pass boundary")
            p = Q(int(mean(3000)*10**6), 10**6)
            k = 1
            for n in range(1, 2001):
                # The smallest critical count increases by at most one.
                q0 = null+Q(".01")
                if a.tail(k, n, q0) > Q(".01"):
                    k += 1
                if k <= n and a.tail(k, n, p) >= Q(".9"):
                    require(plan(n, q0, p)[:2] == [n, k], "design count")
                    break
            else:
                raise AssertionError("missing sample size")
            row[name+("_independent" if homogeneous else "_common")] = {
                "two_gate_ppm_max": lo, "first_trials": n, "required": k}
    return row


def verify_pairs(full=False):
    result = {"words": operator_check(), "coin_wins": scoring(), "power_design": sensitivity()}
    for n in (6, 12, 14, 20) if full else (6, 14):
        require(t.predict(n, 0, 0, 0) == 1, "ideal parity signs")
        rates = [t.predict(n, *r) for r in SCENARIOS]
        for r, p in zip(SCENARIOS, rates):
            require(p >= a.predict(n, *r, private=True)["mean"], "noise domination")
        result[str(n)] = {"private_ppb_floor": [int(v*10**9) for v in rates],
                          "private_500": [plan(500, t.settings(n)+Q("0.01"), v) for v in rates]}
        if n == 14:
            result["14"]["fixed_500"] = [plan(500, t.settings(n, fixed=True)+Q("0.01"), v) for v in rates]
        if n == 6 or n == 14 and full:
            # All nine settings and eight layers on the small problem.
            # On the bridge use all 243 settings at trusted preparation.
            keys = range(8) if n == 6 else (None,)
            p = sum(convolve_ring("".join(s), key, SCENARIOS[1], n=n, homogeneous=True)
                    for s in product("XYZ", repeat=t.pairs(n)) for key in keys)
            require(p/(3**t.pairs(n)*len(keys)) == t.predict(n, *SCENARIOS[1], trusted=n == 14),
                    "independent forward noise law")
    return result


if __name__ == "__main__":
    print(verify_pairs(True))
