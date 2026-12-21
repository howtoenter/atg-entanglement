"""Tests for joint processing with an arbitrary initial state.

Sample checks L and R with probability 2/7 each, and output settings X, Y, Z
with probability 1/7 each. Lock the source before choosing check vs output.
Lock the processor and Pauli frame before revealing the output basis.
The fixed-horizon scorer requires the predeclared number of complete records.
In --optimized mode draw the six-wire settings from OPTIMIZED (90 tickets).
For the private six-wire mode secretly sample one of eight Pauli layers
before processing and use only X,Y,Z uniformly. Never log the key with
the processor. See paper/audit.pdf and circuits/README.md for assumptions.
"""
from __future__ import annotations

import argparse
from collections import Counter
import csv
from fractions import Fraction as Q
from functools import lru_cache
import json
from pathlib import Path
import re

import eight_experiment
import experiment
from witness import tail, rounded

BASE = Path(__file__).resolve().parent/"circuits"
FILES = {6: "ring.qasm", 12: "five_pairs.qasm", 20: "eight_pairs.qasm"}
WEIGHTS = {"L": 2, "R": 2, "X": 1, "Y": 1, "Z": 1}
# Input checks in A,B,b,c,C,D order. Each integer pair is a parity
# mask and desired parity. The last entry counts tickets out of fourteen.
CHECKS = {
    "S01": ("XYXXXY", ((51, 0), (12, 0)), 1),
    "S02": ("XYYYXY", ((51, 0), (12, 1)), 1),
    "S03": ("ZZZZXX", ((3, 0), (49, 0), (12, 0)), 2),
    "S04": ("XXZZZZ", ((48, 0), (35, 0), (12, 0)), 2),
    "S05": ("ZZXXXX", ((3, 0), (49, 0), (12, 0)), 1),
    "S06": ("ZZXXYY", ((3, 0), (49, 1), (12, 0)), 1),
    "S07": ("XXXXZZ", ((48, 0), (35, 0), (12, 0)), 1),
    "S08": ("YYXXZZ", ((48, 0), (35, 1), (12, 0)), 1),
    "S09": ("ZZYYXX", ((3, 0), (49, 0), (12, 1)), 1),
    "S10": ("ZZYYYY", ((3, 0), (49, 1), (12, 1)), 1),
    "S11": ("XXYYZZ", ((48, 0), (35, 0), (12, 1)), 1),
    "S12": ("YYYYZZ", ((48, 0), (35, 1), (12, 1)), 1),
}
OPTIMIZED = {**{s: 3*w for s, (_, _, w) in CHECKS.items()}, "X": 16, "Y": 16, "Z": 16}
OPT_LIMIT = Q(889814, 1000000)


def settings(n, private=False, optimized=False):
    if private and optimized or (private or optimized) and n != 6:
        raise ValueError("private and optimized modes are separate six-wire designs")
    if private:
        return dict.fromkeys("XYZ", 1), Q(2, 3)
    return (OPTIMIZED, OPT_LIMIT) if optimized else (WEIGHTS, ceiling(n))


# Letters (site 1, site 2) and (site 3, site 4), the CZ acts on one reader
# of each letter. Any reader gives the same graph on a Bell-pair support.
CLUSTERS = {
    6: ((0, 1, 4, 5),),
    12: ((0, 3, 6, 9), (1, 7, 4, 10), (2, 11, 5, 8)),
    20: ((0, 5, 10, 15), (1, 6, 11, 16), (2, 12, 7, 17), (3, 13, 8, 18),
         (4, 19, 9, 14)),
}
# A parity check is a tuple (mask of the measured bits, desired parity).
# Each mask includes the frame flags whenever the test depends on them.


def ceiling(n):
    if n not in FILES:
        raise ValueError("expected 6, 12 or 20 wires")
    # Round (5 + 2*sqrt(F0))/7 up to a millionth by integer comparison.
    power = 6 if n == 20 else 2
    low, high = 800000, 1000000
    while high-low > 1:
        m = (low+high)//2
        if 2*(7*m-5000000)**power >= 2000000**power:
            high = m
        else:
            low = m
    return Q(high, 1000000)


def wire(n, q):
    return f"q[{q}]" if n == 6 else f"{'abcd'[4*q//n]}[{q%(n//4)}]"


def bits(*qs):
    return sum(1 << i for i in qs)


@lru_cache(maxsize=None)
def layout(n, setting):
    """Return bases in ascending wire order and the parity conditions."""
    if n == 6 and setting in CHECKS:
        return CHECKS[setting][:2]
    if n not in FILES or setting not in WEIGHTS:
        raise ValueError("unknown circuit")
    axes, checks = ["Z"]*n, []
    if setting in ("L", "R"):
        for a, b, c, d in CLUSTERS[n]:
            if setting == "R":
                a, b, c, d = c, d, a, b
            axes[a] = axes[b] = "X"
            checks.extend(((bits(a, b, c), 0), (bits(c, d), 0)))
        if n == 6:
            if setting == "L":
                axes[2] = axes[3] = "X"
            checks.append((bits(2, 3), 0))
    else:
        if n == 6:
            pairs, flags = ((0, 1), (4, 5)), (bits(3), bits(2))
        elif n == 12:
            pairs = experiment.PAIRS
            flags = tuple(sum(1 << f for f, qs in experiment.CORRECTIONS.items() if set(pair) & set(qs))
                          for pair in pairs)
        else:
            pairs, flags = eight_experiment.PAIRS, eight_experiment.FRAMES
        for (u, v), frame in zip(pairs, flags):
            axes[u] = axes[v] = setting
            checks.append((bits(u, v) | (frame if setting != "Z" else 0), int(setting == "Y")))
    return "".join(axes), tuple(checks)


def hidden_gates(key):
    """Products of X_b X_c, Z_b Z_c and X_A X_B Z_D, modulo global phase."""
    if type(key) is not int or not 0 <= key < 8:
        raise ValueError("expected a ring key from 0 to 7")
    gates = []
    if key & 3:
        op = ("i", "x", "z", "y")[key & 3]
        gates.extend((op, q) for q in (2, 3))
    if key & 4:
        gates.extend((("x", 0), ("x", 1), ("z", 5)))
    return gates


def prefix(n, setting, key=None, line=False):
    if line and n != 6:
        raise ValueError("linear source preparation requires six wires")
    start = (BASE/("line.qasm" if line else FILES[n])).read_text(encoding="utf8")
    head, sep, rest = start.partition("\nbarrier ")
    if not sep:
        raise ValueError("missing source boundary")
    sep, _, rest = rest.partition(";")
    pre = re.sub(r"bit\[\d+\] flag;", f"bit[{n}] outcome;", head)
    pre += "\nbarrier "+sep+";\n"
    if key is not None:
        if n != 6 or setting not in ("X", "Y", "Z"):
            raise ValueError("private gates require the six-wire output test")
        pre += "\n// A trusted independent layer. Keep the selected variant private.\n"
        for op, q in hidden_gates(key):
            pre += f"{op} q[{q}];\n"
        pre += "barrier q;\n"
    if setting in ("X", "Y", "Z"):
        local, marker, _ = rest.partition("flag[0] = measure")
        if not marker:
            raise ValueError("missing flags")
        pre += local.rstrip()+"\nbarrier "+sep+";\n"
    return pre


def qasm(n, setting, key=None, line=False, read_mask=0):
    if type(read_mask) is not int or not 0 <= read_mask < 1 << n:
        raise ValueError("invalid measurement mask")
    axes, _ = layout(n, setting)
    lines = [prefix(n, setting, key, line).rstrip(), "", f"// Audit {n} wires, setting {setting}.",
             "// Report all bits in outcome. Correct signs in software."]
    for q, a in enumerate(axes):
        if a == "Y":
            lines.append(f"sdg {wire(n, q)};")
        if a in "XY":
            lines.append(f"h {wire(n, q)};")
    if read_mask:
        lines.append(f"// XOR the measured word with {read_mask} before scoring.")
        lines.extend(f"x {wire(n, q)};" for q in range(n) if read_mask >> q & 1)
    for q in range(n):
        lines.append(f"outcome[{q}] = measure {wire(n, q)};")
    return "\n".join(lines+[""])


def passes(n, setting, word):
    _, checks = layout(n, setting)
    return all((word & m).bit_count() % 2 == b for m, b in checks)


def evaluate(n, rows, trials, private=False, margin=0, optimized=False):
    if type(trials) is not int or trials < 1:
        raise ValueError("supply the positive predeclared trial count")
    weights, base = settings(n, private, optimized)
    margin = Q(margin)
    limit = base+margin
    if margin < 0 or limit >= 1:
        raise ValueError("need a nonnegative margin with total ceiling below one")
    totals = {s: {"trials": 0, "passed": 0, "lost": 0} for s in weights}
    count = 0
    for count, row in enumerate(rows, start=1):
        if count > trials or len(row) != 2 or row[0] not in totals:
            raise ValueError(f"unexpected record at row {count+1}")
        s, r = row
        totals[s]["trials"] += 1
        if r == "lost":
            totals[s]["lost"] += 1
        elif len(r) != n or set(r)-set("01"):
            raise ValueError(f"row {count+1} must contain a {n}-bit word or lost")
        elif passes(n, s, int(r, 2)):
            totals[s]["passed"] += 1
    if count != trials:
        raise ValueError("do not omit unsuccessful trials or stop early")
    wins = sum(v["passed"] for v in totals.values())
    p_upper = tail(wins, trials, limit)
    return {"trials": trials, "passed": wins, "rate": wins/trials, "null_ceiling": str(limit),
            "private": private, "optimized": optimized, "margin": str(margin),
            "p_upper": rounded(p_upper, up=True), "at_one_percent": p_upper <= Q(1, 100),
            "by_setting": totals}


@lru_cache(maxsize=None)
def operations(n, setting, key=None, line=False):
    idx = {wire(n, j): j for j in range(n)}
    out = []
    for row in prefix(n, setting, key, line).splitlines():
        if row.startswith(("h ", "cx ", "cz ", "x ", "z ", "y ")):
            op, rest = row[:-1].split(" ", 1)
            out.append((op, tuple(idx[t] for t in rest.split(", "))))
    return tuple(out)


@lru_cache(maxsize=None)
def histogram(n, setting, key=None, line=False):
    """Exact support enumerator for the Walsh sum, including phase checks."""
    bases, checks = layout(n, setting)
    xm = bits(*(j for j, a in enumerate(bases) if a != "Z"))
    zm = bits(*(j for j, a in enumerate(bases) if a != "X"))
    out = Counter()
    for subset in range(1 << len(checks)):
        read, sign = 0, 0
        for j, (m, b) in enumerate(checks):
            if subset >> j & 1:
                read ^= m
                sign ^= b
        x, z = read & xm, read & zm
        ys = (x & z).bit_count()
        if ys % 2:
            raise ArithmeticError("imaginary Pauli coefficient")
        sign ^= (ys//2) % 2
        one, two = 0, 0
        for name, qs in reversed(operations(n, setting, key, line)):
            u, v = 1 << qs[0], 1 << qs[-1]
            if not ((u | v) & (x | z)):
                continue
            if name == "h":
                one += 1
                sign ^= int(bool(x & z & u))
                if (x ^ z) & u:
                    x ^= u
                    z ^= u
            elif name in ("x", "y", "z"):
                one += 1
                sign ^= int(name in ("x", "y") and bool(z & u))
                sign ^= int(name in ("z", "y") and bool(x & u))
            elif name == "cz":
                two += 1
                sign ^= int(bool(x & u) and bool(x & v))
                if x & u:
                    z ^= v
                if x & v:
                    z ^= u
            elif name == "cx":
                two += 1
                if x & u:
                    x ^= v
                if z & v:
                    z ^= u
        if sign or x:
            raise ArithmeticError((n, setting, subset, "incorrect ideal sign"))
        out[one, two, read.bit_count()] += 1
    return out


def predict(n, p1, p2, read, private=False, line=False, optimized=False):
    """Logical Pauli errors on gates before basis selection. Readout includes basis changes."""
    p1, p2, read = map(Q, (p1, p2, read))
    if min(p1, p2, read) < 0 or max(p1, p2, read) > 1:
        raise ValueError("expected probabilities")
    f, g, h = 1-4*p1/3, 1-16*p2/15, 1-2*read
    results = {}
    weights, _ = settings(n, private, optimized)
    for s in weights:
        hist = Counter()
        for key in (range(8) if private else (None,)):
            hist.update(histogram(n, s, key, line))
        results[s] = sum(k*f**u*g**v*h**w for (u, v, w), k in hist.items())/sum(hist.values())
    results["mean"] = sum(results[s]*k for s, k in weights.items())/sum(weights.values())
    return results


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("wires", type=int, choices=tuple(FILES))
    modes = p.add_mutually_exclusive_group(required=True)
    modes.add_argument("--circuits", type=Path, help="new directory for the measurement circuits")
    modes.add_argument("--model", nargs=3, metavar=("ONE", "TWO", "READ"))
    modes.add_argument("--records", type=Path, help="CSV with header setting,record")
    p.add_argument("--optimized", action="store_true", help="twelve source checks and three output settings, six wires")
    p.add_argument("--private", action="store_true", help="three hidden uniform bits, six wires only")
    p.add_argument("--line", action="store_true", help="prepare the six-wire source on a line")
    p.add_argument("--margin", default="0", help="predeclared additive soundness allowance, e.g. 0.0025")
    p.add_argument("--trials", type=int, help="fixed in advance, required with --records")
    args = p.parse_args()
    try:
        n = args.wires
        if args.line and n != 6:
            p.error("--line requires six wires")
        weights, base = settings(n, args.private, args.optimized)
        if args.circuits:
            if args.private:
                data = {f"{s}_{key}": qasm(n, s, key, args.line) for key in range(8) for s in "XYZ"}
            else:
                data = {s: qasm(n, s, line=args.line) for s in weights}
            args.circuits.mkdir(exist_ok=False)
            for s, code in data.items():
                (args.circuits/(s+".qasm")).write_text(code, encoding="utf8", newline="\n")
            if args.private:
                print("Choose a fresh secret variant 0..7 uniformly. Choose X,Y,Z independently and uniformly.")
            elif args.optimized:
                print("Independent draws. Weights out of 90:", json.dumps(weights))
            else:
                print("Two source checks L,R at 2/7 each. Three output settings X,Y,Z at 1/7 each.")
        elif args.records:
            with args.records.open("r", encoding="utf-8-sig", newline="") as f:
                reader = csv.reader(f, strict=True)
                if next(reader, []) != ["setting", "record"]:
                    raise ValueError("expected header setting,record")
                print(json.dumps(evaluate(n, reader, args.trials, args.private, args.margin, args.optimized), indent=2))
        else:
            data = predict(n, *args.model, private=args.private, line=args.line, optimized=args.optimized)
            margin = Q(args.margin)
            limit = base+margin
            if margin < 0 or limit >= 1:
                raise ValueError("need a nonnegative margin with total ceiling below one")
            print(json.dumps({"model_only": True, "pass": {s: float(v) for s, v in data.items()},
                              "ceiling": str(limit), "above": data["mean"] > limit}, indent=2))
    except (OSError, ValueError, ZeroDivisionError, csv.Error) as err:
        p.error(str(err))


if __name__ == "__main__":
    main()
