"""Three trusted measurements to test a fixed partition of five quantum sources.

Use all shots in order. Choose X, Y or Z independently and uniformly after
locking the production stage and the eight output links. The 20-bit records
are written highest bit first, matching the single classical register.
Before collecting data see circuits/README.md for assumptions and exclusions.
"""
from __future__ import annotations

import argparse
from collections import Counter
import csv
from fractions import Fraction as Q
from functools import lru_cache
import json
from math import exp, log
from pathlib import Path

SOURCE = Path(__file__).resolve().parent/"circuits"/"eight_pairs.qasm"
PAIRS = ((0, 5), (10, 15), (1, 6), (11, 16), (2, 12), (7, 17), (3, 13), (8, 18))
# Bit masks for Z-frame corrections on one end of each link.
FRAMES = tuple((1 << a) | (1 << b) for a, b in
               ((9, 14), (4, 19), (4, 19), (9, 14), (9, 14), (4, 19), (4, 19), (9, 14)))
NULL = Q(862468, 1000000)  # Strict outward rounding of (1+2*2^(-1/3))/3.
BET = Q(91, 100)  # Fixed before the first trial at read floor zero.
AXES = "XYZ"


def wire(q):
    return f"{'abcd'[q//5]}[{q%5}]"


def prefix():
    start, sep, _ = SOURCE.read_text(encoding="utf8").partition("flag[0] = measure")
    if not sep or start.count("bit[4] flag;") != 1:
        raise ValueError("unexpected eight_pairs.qasm")
    return start.replace("bit[4] flag;", "bit[20] outcome;")


def qasm(axis):
    if axis not in tuple(AXES):
        raise ValueError("expected one Pauli axis")
    lines = [prefix().rstrip(), "barrier a, b, c, d;", f"// Measure all eight pairs in {axis}.",
             "// Keep the four flag bits too. Use eight_experiment.py for the Pauli frame."]
    for pair in PAIRS:
        for q in pair:
            if axis == "Y":
                lines.append(f"sdg {wire(q)};")
            if axis != "Z":
                lines.append(f"h {wire(q)};")
    for q in range(20):
        lines.append(f"outcome[{q}] = measure {wire(q)};")
    return "\n".join(lines+[""])


def mask(axis, link):
    u, v = PAIRS[link]
    return (1 << u) | (1 << v) | (0 if axis == "Z" else FRAMES[link])


def agrees(axis, word):
    return all((mask(axis, j) & word).bit_count() % 2 == int(axis == "Y") for j in range(8))


def ceiling(read_floor=0):
    """Optional calibrated mode requires independent setting-invariant symmetric
    flips on each of the 16 output bits in [read_floor, 1/2]. See the paper.
    """
    r = Q(read_floor)
    if not 0 <= r <= Q(1, 2):
        raise ValueError("read floor must be between 0 and 1/2")
    e = 2*r*(1-r)
    good, bad = (1-e)**8, (1-e)**7*(1+e)/3
    f = (3*NULL-1)/2
    top = f*good+(1-f)*bad
    return Q(-((-top.numerator*10**6)//top.denominator), 10**6)


def alternative(limit):
    # Two predeclared designs, chosen for the two synthetic scenarios in the paper.
    return BET if limit == NULL else limit+Q(27, 1000)


def evaluate(rows, read_floor=0):
    counts = {a: {"trials": 0, "passed": 0, "lost": 0} for a in AXES}
    wins, n = 0, 0
    limit = ceiling(read_floor)
    bet = alternative(limit)
    up, down = log(float(bet/limit)), log(float((1-bet)/(1-limit)))
    peak, time, best_wins = 0., 0, 0
    for n, row in enumerate(rows, 1):
        if len(row) != 2 or row[0] not in counts:
            raise ValueError(f"row {n+1} requires an axis and record")
        a, txt = row
        counts[a]["trials"] += 1
        if txt == "lost":
            counts[a]["lost"] += 1
        elif len(txt) != 20 or set(txt)-set("01"):
            raise ValueError(f"row {n+1} requires a 20-bit string or lost")
        elif agrees(a, int(txt, 2)):
            counts[a]["passed"] += 1
            wins += 1
        now = wins*up+(n-wins)*down
        if now > peak:
            peak, time, best_wins = now, n, wins
    if not n:
        raise ValueError("empty dataset")
    # Rounding decisions use exact integer powers at the reported peak.
    checked = False
    if time:
        a, b = bet/limit, (1-bet)/(1-limit)
        checked = (pow(a.numerator, best_wins)*pow(b.numerator, time-best_wins)
                   >= 100*pow(a.denominator, best_wins)*pow(b.denominator, time-best_wins))
    return {"trials": n, "passed": wins, "rate": wins/n, "null_ceiling_used": float(limit),
            "read_floor_assumed": str(read_floor), "alternative": float(bet),
            "peak_after": time, "log10_peak_e": peak/log(10),
            "anytime_p_upper_approx": max(1e-300, exp(-peak)),
            "crossed_one_percent": bool(checked), "by_setting": counts}


def gates():
    idx = {wire(i): i for i in range(20)}
    for line in prefix().splitlines():
        if line.startswith(("h ", "cz ", "cx ")):
            name, tail = line[:-1].split(" ", 1)
            yield name, tuple(idx[x] for x in tail.split(", "))


@lru_cache(maxsize=3)
def histogram(axis):
    """Walsh coefficients. Noise acts after each gate before basis selection.

    The basis choices and readout together have a symmetric bit error rate.
    This model has no idle errors, loss, leakage or correlated gate faults.
    """
    actions = list(gates())
    hist = Counter()
    for subset in range(256):
        read = 0
        for j in range(8):
            if (subset >> j) & 1:
                read ^= mask(axis, j)
        flags = sum(1 << i for i in (4, 9, 14, 19))
        x = read & ~flags if axis != "Z" else 0
        z = read & flags if axis == "X" else read
        one, two = 0, 0
        for name, wires in reversed(actions):
            u, v = 1 << wires[0], 1 << wires[-1]
            if not ((x | z) & (u | v)):
                continue
            if name == "h":
                one += 1
                if (x ^ z) & u:
                    x ^= u
                    z ^= u
            elif name == "cx":
                two += 1
                if x & u:
                    x ^= v
                if z & v:
                    z ^= u
            else:
                two += 1
                if x & u:
                    z ^= v
                if x & v:
                    z ^= u
        if x:
            raise ArithmeticError("unexpected parity on zero input")
        hist[one, two, read.bit_count()] += 1
    return hist


def predict(p1, p2, read):
    """Exact predicted pass probability (rational inputs)."""
    p1, p2, read = map(Q, (p1, p2, read))
    if not (0 <= p1 <= 1 and 0 <= p2 <= 1 and 0 <= read <= 1):
        raise ValueError("expected probabilities")
    f, g, h = 1-4*p1/3, 1-16*p2/15, 1-2*read
    result = {a: sum(k*f**u*g**v*h**w for (u, v, w), k in histogram(a).items())/256 for a in AXES}
    result["mean"] = sum(result.values())/3
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--read-floor", default="0", help="predeclared calibrated minimum flip rate (see paper)")
    opt = parser.add_mutually_exclusive_group(required=True)
    opt.add_argument("--circuits", type=Path, help="new output directory")
    opt.add_argument("--records", type=Path, help="chronological CSV with header setting,record")
    opt.add_argument("--model", nargs=3, metavar=("ONE", "TWO", "READ"), help="gate and readout error rates")
    args = parser.parse_args()
    try:
        limit = ceiling(args.read_floor)
        if args.circuits:
            files = {a: qasm(a) for a in AXES}
            args.circuits.mkdir(exist_ok=False)
            for a, data in files.items():
                (args.circuits/(a+".qasm")).write_text(data, encoding="utf8", newline="\n")
            print("Use one independently sampled setting per shot. Keep the preparation identical.")
        elif args.records:
            with args.records.open("r", encoding="utf-8-sig", newline="") as f:
                reader = csv.reader(f, strict=True)
                if next(reader, []) != ["setting", "record"]:
                    raise ValueError("expected the header setting,record")
                print(json.dumps(evaluate(reader, args.read_floor), indent=2))
        else:
            if Q(args.read_floor) > Q(args.model[2]) or Q(args.model[2]) > Q(1, 2):
                raise ValueError("model read error must be in [read floor, 1/2]")
            data = predict(*args.model)
            print(json.dumps({"simulation_only": True, "expected_pass": {k: float(v) for k, v in data.items()},
                              "null_ceiling_used": float(limit), "above_rounded_ceiling": data["mean"] > limit}, indent=2))
    except (ValueError, ZeroDivisionError, OSError, csv.Error) as e:
        parser.error(str(e))


if __name__ == "__main__":
    main()
