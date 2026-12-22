"""Single-delivery fidelity for a Fourier cluster network.

Resources: n P clusters, a AD pairs, b BD pairs. Request x AB and y CD
pairs. All five counts refer to the entire instance. We report success
probability times conditional *squared* fidelity. See paper/gap.pdf.
"""
from __future__ import annotations

import argparse
from fractions import Fraction as Q
from math import isqrt
import json


def is_prime(d):
    if d <= 1:
        return False
    if d % 2 == 0:
        return d == 2
    return all(d % j for j in range(3, isqrt(d)+1, 2))


def loss_twice(n, a, b, x, y):
    """Twice the continuous loss. No rounding in the price calculation."""
    if any(type(c) is not int or c < 0 for c in (n, a, b, x, y)):
        raise ValueError("nonnegative integer source and target counts required")
    t = min(n, y)
    f2 = 2*n + min(2*a, 2*b, 2*(a+b-t), a+b-t)
    return 2*(y-t)+max(0, 2*x-f2)


def plan(n, a, b, x, y, fractional):
    """A finite schedule. The optional core consumes P, AD, BD and 2 AB, CD."""
    twice = loss_twice(n, a, b, x, y)
    core = int(bool(fractional) and twice % 2)
    n, a, b, x, y = n-core, a-core, b-core, x-2*core, y-core
    if min(n, a, b, x, y) < 0:
        raise ArithmeticError("infeasible residual core")
    t = min(n, y)
    used = min(t, a+b)
    swaps = min(a, b, (a+b-used)//2)
    via_a = min(a-swaps, used)
    via_b = used-via_a
    if via_b+swaps > b:
        raise ArithmeticError("stock overrun")
    nab = n-t+used+swaps
    pad_ab, pad_cd = max(0, x-nab), y-t
    if pad_ab+pad_cd != (twice+1)//2-core:
        raise ArithmeticError("fractional accounting")
    return {"three_source_core": core, "P_AD_to_AB_CD": via_a,
            "P_BD_to_AB_CD": via_b, "P_to_AB": n-t, "P_to_CD": t-used,
            "AD_BD_to_AB": swaps, "discard_excess_AB": max(0, nab-x),
            "unused_AD": a-swaps-via_a, "unused_BD": b-swaps-via_b,
            "product_AB": pad_ab, "product_CD": pad_cd}


def rectangles(d):
    """Disjoint squares of stock indices. Rows and columns in cyclic order."""
    if type(d) is not int or d < 2:
        raise ValueError("integer local dimension at least two required")
    if d == 3:
        return [((0, 1), (0, 1)), ((2,), (0,)), ((2,), (1,))]
    h = isqrt(d)
    return [(tuple((i+j) % d for j in range(h)),
             tuple((h*i+j) % d for j in range(h))) for i in range(d)]


def part_bound(n, a, b, x, y, d):
    """Rational upper bound from effective rank and the two single-site cuts."""
    m2 = loss_twice(n, a, b, x, y)
    if not m2 % 2:
        return Q(1, d**(m2//2))
    t = min(n, y)
    D = d**(2*n+a+b-t)
    k = isqrt(D)
    return Q(k*(k+1)+D, (2*k+1)*d**(x+y-t))


def solve(n, a, b, x, y, d=2):
    if type(d) is not int or d < 2:
        raise ValueError("integer local dimension at least two required")
    m2 = loss_twice(n, a, b, x, y)
    cliff = Q(1, d**((m2+1)//2))
    base = Q(1, d**(m2//2))
    lower = str(base)
    upper = str(part_bound(n, a, b, x, y, d))
    technique = "product replacements"
    if m2 % 2:
        if d == 2:
            lower = f"({base}) * (3*sqrt(3)/2 - 2)"
            technique = "biased measurement on the three-source core"
        else:
            result = Q(4, 9) if d == 3 else Q(isqrt(d), d)
            lower = str(base*result)
            technique = "disjoint stock rectangles"
    if d == 2 and (n, a, b, x, y) == (1, 1, 1, 2, 1):
        upper = "1/2 + (sqrt(6) - sqrt(2))/8"
    out = {"local_dimension": d, "P_AD_BD": [n, a, b], "AB_CD": [x, y],
            "price_loss": str(Q(m2, 2)),
            "Clifford_optimum_in_prime_dimension": str(cliff) if is_prime(d) else None,
            "two_source_construction": str(cliff),
            "LOCC_achieved": lower, "separable_upper": upper, "exact": lower == upper,
            "construction": technique,
            "two_source_plan": plan(n, a, b, x, y, False),
            "LOCC_plan": plan(n, a, b, x, y, True)}
    if d == 2 and (n, a, b, x, y) == (1, 1, 1, 2, 1):
        # The earlier bound applies even when no separable completion is given.
        out["separable_upper_scope"] = "joint score, product Kraus maps with total effect <= I"
        out["complete_separable_optimum"] = "(1+3*sqrt((7*sqrt(105)-69)/384))/2"
        out["LOCC_strictly_below_complete_separable"] = True
    if d == 2:
        out["deterministic_improvement_possible"] = bool(m2 % 2)
        out["minimum_T_count_for_deterministic_improvement"] = 5 if m2 % 2 else None
        out["five_T_deterministic_achieved"] = (f"({base}) * 19*(2+sqrt(2))/128"
                                                if m2 % 2 else str(cliff))
        out["five_T_deterministic_exact"] = (not m2 % 2 or (n, a, b, x, y) == (1, 1, 1, 2, 1))
        if m2 % 2:
            out["five_T_optimal_ratio_through_p=(6-sqrt(2))/8"] = (
                "min((5+3*sqrt(2))/7, 1+(sqrt(2)-1)/(4*p)), p>0")
    return out


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    for c in ("n", "a", "b", "x", "y"):
        cli.add_argument(c, type=int)
    cli.add_argument("--dimension", "-d", type=int, default=2)
    args = cli.parse_args()
    try:
        print(json.dumps(solve(args.n, args.a, args.b, args.x, args.y, args.dimension), indent=2))
    except ValueError as exc:
        cli.error(str(exc))


if __name__ == "__main__":
    main()
