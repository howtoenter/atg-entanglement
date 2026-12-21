"""Exact certificate for the choice of local Pauli measurements.

The pass function for each of the 243 settings is a degree <= 36
polynomial in a common error rate p. On 0 <= p <= 1/36, certify the
optimal distribution for every cap on the axis probabilities of every
link. All coefficient comparisons below are between integers.
"""
from functools import lru_cache
from itertools import product
import json
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from witness import U, V, W, Z, layout_histogram, check

DEGREE = 36
SCALE = 540


def add(*polys):
    return tuple(map(sum, zip(*polys, strict=True)))


def sub(x, y):
    return tuple(a-b for a, b in zip(x, y, strict=True))


def mul(x, n):
    return tuple(n*a for a in x)


def times_factor(poly, penalty):
    """Multiply by 540 + (540 - penalty)*t."""
    return add(mul(poly+(0,), SCALE), mul((0,)+poly, SCALE-penalty))


@lru_cache(maxsize=None)
def monomial(a, b, c):
    """Clear the denominator after p = t/(36*(1+t))."""
    check(min(a, b, c, DEGREE-a-b-c) >= 0, "degree")
    terms = (1,)
    for k, penalty in ((a, 20), (b, 16), (c, 30), (DEGREE-a-b-c, 0)):
        for _ in range(k):
            terms = times_factor(terms, penalty)
    return terms


@lru_cache(maxsize=None)
def probability_poly(word):
    return add(*(mul(monomial(*abc), n) for abc, n in layout_histogram(word).items()))


def potentials(size):
    """Dual prices for the five marginal Z-frequency constraints."""
    f = probability_poly
    if size == 2:
        first = sub(f("ZZXZZ"), f(U))
        second = sub(f("ZZZXX"), f(V))
        fourth = sub(f("ZZZZX"), f("ZZZXX"))
        fifth = sub(f(Z), f("ZZZZX"))
        base = sub(f(U), add(second, fourth, fifth))
        third = sub(f(V), add(first, base))
    elif size == 3:
        base = f("XXXXX")
        second = sub(f("XZXXX"), base)
        first = sub(f("ZZXXX"), f("XZXXX"))
        third = sub(f(V), add(first, base))
        # Take the maximum separately in each power of t.
        fourth = tuple(map(max, zip(sub(f("XZXZX"), f("XZXXX")),
                                    sub(f("ZZXZX"), f("ZZXXX")),
                                    sub(f("ZZZZX"), add(base, first, second, third)), strict=True)))
        fifth = sub(f(U), add(base, second, fourth))
    else:
        raise ValueError(size)
    return base, (first, second, third, fourth, fifth)


def verify_design():
    f = probability_poly
    one = mul(monomial(0, 0, 0), 32)
    passed = 0
    for size in (2, 3):
        base, weights = potentials(size)
        for w in weights:
            check(min(w) >= 0, "negative dual price")
        for axes in product("XYZ", repeat=5):
            layout = "".join(axes)
            bound = add(base, *(w for x, w in zip(axes, weights) if x == "Z"))
            check(min(sub(bound, f(layout))) >= 0, ("not an upper bound", size, layout))
            if layout in {U, V, Z if size == 2 else W}:
                check(bound == f(layout), ("missing tight setting", size, layout))
            passed += 1
        # The ideal null bound grows at least as fast in the cap as
        # the optimized pass probability at F0 = 1/4 or 1/2.
        check(min(sub(one, mul(add(*weights), 2))) >= 0, "slope")
    return {"degree": DEGREE, "layouts": 243, "dual_polynomial_comparisons": passed,
            "noise_interval": ["0", "1/36"], "marginal_cap_interval": ["1/3", "1"]}


if __name__ == "__main__":
    print(json.dumps(verify_design(), indent=2))
