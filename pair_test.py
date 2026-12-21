"""A homogeneous test of Bell pairs with independent single-qubit bases.

For each trial, after commitment, sample one uniform X, Y or Z per pair.
Both ends take the same basis. After the measurement draw a fresh verifier
coin uniformly in range(2**(pairs-1)). Log setting,record,coin, including
lost trials. See circuits/README.md for the causal and null assumptions.
The default trusts a private layer and allows varying groups for 14 wires.
"""
from __future__ import annotations

import argparse
from collections import Counter
import csv
from fractions import Fraction as Q
from functools import lru_cache
from itertools import product
import json
from pathlib import Path
import secrets

import audit
from witness import rounded, tail


def pairs(n):
    return len(audit.layout(n, "X")[1])


def settings(n, trusted=False, fixed=False):
    if fixed and n != 14:
        raise ValueError("--fixed selects the stronger fixed-group assumption for 14 wires only")
    return audit.settings(n, private=not trusted, trusted=trusted, adaptive=n == 14 and not fixed)[1]


def tickets(m, missed):
    """Acceptance numerator with denominator 2**(m-1)."""
    if not 0 <= missed <= m or m < 1:
        raise ValueError("invalid failed parity count")
    return ((1 << (m-1))+(-1)**missed*(1 << (m-missed)))//3


def parity_misses(n, setting, word):
    if len(setting) != pairs(n) or not audit.output_basis(n, setting):
        raise ValueError("supply one basis per pair")
    return sum(((word & mask).bit_count() % 2) != sign for mask, sign in audit.layout(n, setting)[1])


def evaluate(n, rows, trials, margin=0, trusted=False, fixed=False):
    if type(trials) is not int or trials < 1:
        raise ValueError("predeclare a positive trial count")
    limit = settings(n, trusted, fixed)+Q(margin)
    if Q(margin) < 0 or limit >= 1:
        raise ValueError("allow a nonnegative margin with total ceiling below one")
    m = pairs(n)
    outcomes = [0]*(m+1)
    coins = {str(t): t for t in range(1 << (m-1))}
    count = wins = lost = 0
    for count, row in enumerate(rows, start=1):
        if count > trials or len(row) != 3:
            raise ValueError(f"unexpected row {count+1}")
        s, value, coin = row
        if len(s) != m or not audit.output_basis(n, s) or coin not in coins:
            raise ValueError(f"invalid basis or coin at row {count+1}")
        if value == "lost":
            lost += 1
        elif len(value) != n or set(value)-set("01"):
            raise ValueError(f"expected a {n}-bit word or lost at row {count+1}")
        else:
            missed = parity_misses(n, s, int(value, 2))
            outcomes[missed] += 1
            wins += int(coins[coin] < tickets(m, missed))
    if count != trials:
        raise ValueError("include all scheduled trials")
    p = tail(wins, trials, limit)
    return {"trials": trials, "passed": wins, "lost": lost, "failed_parity_histogram": outcomes,
            "wires": n, "trusted_source": trusted, "fixed_bridge": fixed, "margin": str(Q(margin)),
            "null_ceiling": str(limit), "p_upper": rounded(p, up=True), "at_one_percent": p <= Q(1, 100)}


def paulis(m):
    # One representative of each of the 4**m signed Bell stabilizers.
    # Unmeasured identity slots can have any axis when evaluating a term.
    for word in product("IXYZ", repeat=m):
        yield "".join(word).replace("I", "Z"), sum((c != "I") << i for i, c in enumerate(word))


@lru_cache(maxsize=None)
def enumerator(n, trusted=False, line=False):
    if line and n != 6:
        raise ValueError("--line requires six wires")
    settings(n, trusted)
    m = pairs(n)
    hist = Counter()
    keys = range(8) if n == 6 else (None,)
    for basis, mask in paulis(m):
        for key in keys:
            hist.update(audit.histogram(n, basis, key, line, average_layer=not trusted and n != 6, only=mask))
    if sum(hist.values()) != 4**m*(1 if trusted else 8 if n == 6 else 2**(n-2)):
        raise ArithmeticError("basis sum")
    return hist


def predict(n, p1, p2, read, trusted=False, line=False):
    """Exact logical pass probability, including private controls unless trusted."""
    p1, p2, read = map(Q, (p1, p2, read))
    if min(p1, p2, read) < 0 or max(p1, p2, read) > 1:
        raise ValueError("expected probabilities")
    f, g, h = 1-4*p1/3, 1-16*p2/15, 1-2*read
    hist = enumerator(n, trusted, line)
    fidelity = sum(c*f**i*g**j*h**k for (i, j, k), c in hist.items())/sum(hist.values())
    return (1+2*fidelity)/3


def sample(n, trusted=False, line=False, patch=None):
    """Single offline example. A live trial needs a split controller."""
    settings(n, trusted)
    if line and n != 6:
        raise ValueError("--line requires six wires")
    m = pairs(n)
    key = None if trusted else secrets.randbits(3 if n == 6 else n-2)
    s = "".join(secrets.choice("XYZ") for _ in range(m))
    if patch:
        if n != 14 or trusted:
            raise ValueError("grid examples require 14 wires and private control")
        import bridge_grid
        code = bridge_grid.qasm(patch, s, key, secrets.randbits(14))
    else:
        code = audit.qasm(n, s, key, line)
    return f"// One offline example only. Setting {s}, coin {secrets.randbits(m-1)}.\n"+code


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("wires", type=int, choices=tuple(audit.FILES))
    mode = cli.add_mutually_exclusive_group(required=True)
    mode.add_argument("--model", nargs=3, metavar=("ONE", "TWO", "READ"))
    mode.add_argument("--sample", type=Path, help="one new private diagnostic QASM file")
    mode.add_argument("--records", type=Path, help="CSV with header setting,record,coin")
    cli.add_argument("--margin", default="0", help="predeclared allowance on null pass probability")
    cli.add_argument("--trials", type=int, help="predeclared number of trials for --records")
    cli.add_argument("--line", action="store_true", help="linear six-wire circuit")
    cli.add_argument("--grid", choices=("4x4", "5x3"), help="routed 14-wire circuit for --sample")
    cli.add_argument("--trusted", action="store_true", help="use a trusted 14-wire source")
    cli.add_argument("--fixed", action="store_true", help="assume fixed groups in the 14-wire bridge")
    args = cli.parse_args()
    try:
        n = args.wires
        m = pairs(n)
        limit = settings(n, args.trusted, args.fixed)+Q(args.margin)
        if Q(args.margin) < 0 or limit >= 1:
            raise ValueError("allow a nonnegative margin with total ceiling below one")
        if args.grid and not args.sample or args.line and n != 6:
            raise ValueError("use --grid with --sample and --line with 6 wires")
        if args.model:
            mean = predict(n, *args.model, args.trusted, args.line)
            print(json.dumps({"model_only": True, "pass": float(mean), "ceiling": str(limit),
                              "above": mean > limit, "settings": 3**m,
                              "tickets": [tickets(m, j) for j in range(m+1)]}, indent=2))
        elif args.sample:
            text = sample(n, args.trusted, args.line, args.grid)
            with args.sample.open("x", encoding="utf8", newline="\n") as f:
                f.write(text)
            print("Written one diagnostic example. Keep private. Do not reuse choices.")
        else:
            with args.records.open("r", encoding="utf-8-sig", newline="") as f:
                rows = csv.reader(f, strict=True)
                if next(rows, []) != ["setting", "record", "coin"]:
                    raise ValueError("expected header setting,record,coin")
                print(json.dumps(evaluate(n, rows, args.trials, args.margin,
                                          args.trusted, args.fixed), indent=2))
    except (OSError, ValueError, ZeroDivisionError, csv.Error) as err:
        cli.error(str(err))


if __name__ == "__main__":
    main()
