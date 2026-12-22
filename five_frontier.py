"""Exact ideal acceptance/fidelity tradeoff for the eight-qubit task.

The four nonzero vertices are physical five-T circuits in circuits/.
Mixture probabilities choose whole protocols before an attempt. No device
access or network calls. Run with --acceptance 3/4 or --fidelity 0.60.
"""
from __future__ import annotations

import argparse
from decimal import Decimal, localcontext
from fractions import Fraction
import json
from pathlib import Path
import secrets
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent/"verification"))
from five_labs import Quad, VERTICES

PLANS = (("decline", 0, None), ("five_grid", 10, 3), ("five_reuse", 10, 5),
         ("five_split", 11, 7), ("five_all", 11, None))


def exact(x):
    if isinstance(x, Quad):
        return x
    x = Fraction(x)
    return Quad(x.numerator, 0, x.denominator)


def show(q):
    # Decimals are for display only. Preserve the defining integers.
    q = exact(q)
    with localcontext() as ctx:
        ctx.prec = 35+max(len(str(abs(z))) for z in q.coeffs())
        x = (Decimal(q.a)+Decimal(2).sqrt()*q.b)/q.d
    return {"coefficients": q.coeffs(), "decimal": format(x, ".12f")}


def segments():
    for j, ((p, q), (r, s)) in enumerate(zip(VERTICES, VERTICES[1:])):
        m = (s-q)/(r-p)
        yield j, m, q-m*p


def acceptance(p):
    """Return q=pF and the weights of an attaining randomized protocol."""
    p = exact(p)
    if not 0 < p <= 1:
        raise ValueError("acceptance must be in (0,1]")
    for j, m, b in segments():
        x, y = VERTICES[j][0], VERTICES[j+1][0]
        if p <= y:
            v = (p-x)/(y-x)
            return m*p+b, {k: u for k, u in ((j, 1-v), (j+1, v)) if u > 0}
    raise ArithmeticError("uncovered acceptance")


def max_acceptance(f):
    """Largest acceptance for a required minimum conditional fidelity."""
    f = exact(f)
    if not 0 <= f <= 1:
        raise ValueError("fidelity must be in [0,1]")
    ceiling = Quad(1)
    for _, m, b in segments():
        if f > m:
            ceiling = min(ceiling, b/(f-m))
    return ceiling


def choose(weights):
    """One draw with the specified exact probabilities, using fair bits."""
    if len(weights) == 1:
        return next(iter(weights))
    a, b = weights
    lo, d = 0, 1
    while True:
        lo = 2*lo+secrets.randbits(1)
        d *= 2
        if Quad(lo+1, 0, d) <= weights[a]:
            return a
        if Quad(lo, 0, d) >= weights[a]:
            return b


def protocol(j):
    name, n, flag = PLANS[j]
    if j == 0:
        return {"action": "decline this attempt"}
    return {"file": "circuits/"+name+".qasm", "wires": n,
            "accept": "always" if flag is None else f"f[{flag}] = 0"}


def report(p, draw=False):
    p = exact(p)
    score, weights = acceptance(p)
    out = {"acceptance": show(p), "joint_score": show(score),
           "best_conditional_fidelity": show(score/p),
           "pass_given_ready": show((1+2*score/p)/3),
           "choose_before_attempt": [dict(protocol(j), probability=show(x))
                                     for j, x in weights.items()]}
    if draw:
        out["single_draw"] = protocol(choose(weights))
    return out


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    opt = parser.add_mutually_exclusive_group()
    opt.add_argument("--acceptance", help="required acceptance probability")
    opt.add_argument("--fidelity", help="minimum conditional fidelity")
    parser.add_argument("--draw", action="store_true", help="sample a protocol once, without running it")
    args = parser.parse_args()
    result = {"model": "Theorem 2b, ideal eight-qubit task, at most five T states per path",
              "coefficients": "[a,b,d] means (a+b sqrt(2))/d"}
    try:
        if args.acceptance is not None:
            result.update(report(exact(args.acceptance), args.draw))
        elif args.fidelity is not None:
            p = max_acceptance(args.fidelity)
            result["maximum_acceptance"] = show(p)
            if p > 0:
                result.update(report(p, args.draw))
            else:
                result["feasible_at_positive_acceptance"] = False
        elif args.draw:
            parser.error("one requested acceptance or fidelity is needed for a draw")
        else:
            result["vertices"] = [report(x) for x, _ in VERTICES[1:]]
    except (ValueError, ZeroDivisionError) as exc:
        parser.error(str(exc))
    print(json.dumps(result, indent=2))


if __name__ == "__main__":
    main()
