"""Exact allocation for two simultaneous EPR links from complex Hadamard states.

Rates and communication use the input alphabet d as logarithm base.
Use decimal strings or fractions such as 4/5. No external packages.
"""
from __future__ import annotations

import argparse
from fractions import Fraction as Q
import json


def nonnegative(*values):
    if min(values) < 0:
        raise ValueError("negative rate, dimension exponent or budget")


def fidelity_exponent(a, b, gamma, ca, cb, length=1):
    """Theorem 10. This is asymptotic for nonzero success exponent.

    length rescales all quantities by the same number of input units.
    At gamma = 0 integer inputs also give the exact finite deterministic law.
    """
    nonnegative(a, b, gamma, ca, cb, length)
    return max(0, a-length, b-length, a+b-2*length, a+b-length-gamma,
               a-ca-gamma, b-cb-gamma)


def plan(a, b, gamma, ca, cb, length=1):
    """Construct disjoint input blocks. All sizes refer to log-base-d units."""
    delta = fidelity_exponent(a, b, gamma, ca, cb, length)
    u, v = min(length, a), min(length, b)
    need = max(0, u+v-length, u-ca, v-cb)
    joint = min(gamma, need)
    x, y = max(0, u-joint), max(0, v-joint)
    uncorrected = max(0, x+y-(length-joint), x-ca, y-cb)
    left, right = max(0, x-uncorrected), max(0, y-uncorrected)
    pad = a+b-u-v
    unused = length-joint-uncorrected-left-right
    if min(unused, ca-left, cb-right) < 0 or delta != uncorrected+pad:
        raise ArithmeticError("inconsistent allocation")
    if min(u, joint)+left+min(x, uncorrected) != u or min(v, joint)+right+min(y, uncorrected) != v:
        raise ArithmeticError("inconsistent delivered symbols")
    return {
        "fidelity_exponent": delta, "exact_output_possible": not delta,
        "min_success_exponent_for_exact_output": need if pad == 0 else None,
        "allocation": {
            "postselected_joint": joint,
            "deterministic_A": left, "deterministic_B": right,
            "uncorrected_both": min(uncorrected, x, y),
            "uncorrected_A_only": max(0, uncorrected-y),
            "uncorrected_B_only": max(0, uncorrected-x),
            "unused": unused,
        },
        "unused_joint_outputs": [max(0, joint-u), max(0, joint-v)],
        "extra_output_padding": [a-u, b-v],
        "incoming_symbols_used": [left, right],
    }


def main():
    p = argparse.ArgumentParser(description=__doc__)
    modes = p.add_mutually_exclusive_group(required=True)
    modes.add_argument("--rates", type=Q, nargs=2, metavar=("A", "B"),
                       help="requested output rates per input, with sublinear losses allowed")
    modes.add_argument("--deterministic", type=int, nargs=4, metavar=("D", "N", "U", "V"),
                       help="alphabet d, n inputs and desired dimensions d^u and d^v")
    p.add_argument("--incoming", type=Q, nargs=2, metavar=("TO_A", "TO_B"),
                   help="symbols received from the opposite link, per input for --rates")
    p.add_argument("--success-exponent", type=Q, default=Q(0), metavar="GAMMA",
                   help="only for --rates, default 0")
    args = p.parse_args()
    try:
        if args.rates is not None:
            a, b = args.rates
            ca, cb = args.incoming or [1, 1]
            result = plan(a, b, args.success_exponent, ca, cb)
            result["regime"] = "asymptotic; the exponent is -log_d(F)/n in the limit"
        else:
            d, n, u, v = args.deterministic
            if d < 2 or n < 1 or args.success_exponent:
                raise ValueError("finite deterministic mode needs d >= 2, n >= 1 and gamma = 0")
            if args.incoming and any(t.denominator != 1 for t in args.incoming):
                raise ValueError("finite budgets count whole d-ary symbols")
            ca, cb = map(int, args.incoming or [n, n])
            result = plan(u, v, 0, ca, cb, n)
            result.pop("min_success_exponent_for_exact_output")
            result["regime"] = "finite and deterministic; the exponent is -log_d(F)"
            result["optimal_squared_fidelity"] = f"{d}^(-{result['fidelity_exponent']})"
        print(json.dumps(result, indent=2, default=str))
    except (ArithmeticError, ValueError) as error:
        p.error(str(error))


if __name__ == "__main__":
    main()
