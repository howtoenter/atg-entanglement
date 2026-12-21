"""One test on a joint block of N bridge batches (14N qubits).

All batches must be committed before measuring. Draw a basis independently
for each pair. A single fresh verifier coin scores the WHOLE block. Keep
any private source layer hidden. See circuits/README.md before use.
"""
from __future__ import annotations

import argparse
from collections import Counter
import csv
from fractions import Fraction as Q
from functools import lru_cache
import json
from pathlib import Path
import secrets

import audit
import pair_test
from witness import rounded, tail


def ceiling(copies, margin=0):
    if type(copies) is not int or copies < 1:
        raise ValueError("positive number of bridge batches required")
    # F <= 2^(-N/2), exact for even N, round 1/sqrt(2) upward for odd N.
    fidelity = (Q(707107, 10**6) if copies % 2 else Q(1))/(1 << (copies//2))
    result = (1+2*fidelity)/3+Q(margin)
    if Q(margin) < 0 or result >= 1:
        raise ValueError("use a nonnegative allowance per joint trial and total ceiling below one")
    return result


def generator_list(full):
    return tuple(g for group in audit.protection(14, full) for g in group)


def qasm(copies, basis, key=None):
    """Offline diagnostic. Bit 0 is wire 0 of the FIRST copy."""
    ceiling(copies)
    if len(basis) != 5*copies or set(basis)-set("XYZ"):
        raise ValueError("one basis per pair is required")
    if key is not None and (type(key) is not int or not 0 <= key < 1 << (14*copies-2)):
        raise ValueError("incorrect block key length")
    size = 14*copies
    lines = ["OPENQASM 3.0;", 'include "stdgates.inc";', "",
             "// Private diagnostic only. Do not send to the processor.",
             f"qubit[{size}] q;", f"bit[{size}] outcome;"]
    gates = audit.operations(14, "X")
    at = len(audit.operations(14, "L"))

    def stage(rows):
        for i in range(copies):
            for gate, wires in rows:
                lines.append(gate+" "+", ".join(f"q[{14*i+j}]" for j in wires)+";")
        lines.append("barrier q;")

    stage(gates[:at])
    if key is not None:
        lines.append("// Trusted layer. Only BD of copy zero has no mask.")
        for i in range(copies):
            generators = generator_list(i > 0)
            x, z = audit._multiply(generators, key & ((1 << len(generators))-1))
            key >>= len(generators)
            for j in range(14):
                op = "ixzy"[((x >> j) & 1)+2*((z >> j) & 1)]
                if op != "i":
                    lines.append(f"{op} q[{14*i+j}];")
        lines.append("barrier q;")
    stage(gates[at:])
    lines.append("// The entire block and all Pauli frames must be locked now.")
    for i in range(copies):
        axes, _ = audit.layout(14, basis[5*i:5*i+5])
        for j, axis in enumerate(axes):
            if axis == "Y":
                lines.append(f"sdg q[{14*i+j}];")
            if axis != "Z":
                lines.append(f"h q[{14*i+j}];")
    for j in range(size):
        lines.append(f"outcome[{j}] = measure q[{j}];")
    return "\n".join(lines)+"\n"


def sample(copies, trusted=False):
    ceiling(copies)
    m = 5*copies
    key = None if trusted else secrets.randbits(14*copies-2)
    basis = "".join(secrets.choice("XYZ") for _ in range(m))
    snippet = qasm(copies, basis, key)
    return f"// One offline example. Setting {basis}, coin {secrets.randbits(m-1)}.\n"+snippet


@lru_cache(maxsize=None)
def full_counts():
    hist = Counter()
    for basis, mask in pair_test.paulis(5):
        hist.update(audit.histogram(14, basis, average_layer=True, only=mask, full_bridge=True))
    if sum(hist.values()) != 4**5*2**14:
        raise ArithmeticError("joint key average")
    return hist


def predict(copies, one, two, read, trusted=False):
    """Independent logical fault model. No independence under the null is assumed."""
    ceiling(copies)
    base = pair_test.predict(14, one, two, read, trusted)
    fidelity = (3*base-1)/2
    other = fidelity
    if not trusted and copies > 1:
        f, g, h = 1-4*Q(one)/3, 1-16*Q(two)/15, 1-2*Q(read)
        counts = full_counts()
        other = sum(c*f**i*g**j*h**k for (i, j, k), c in counts.items())/sum(counts.values())
    return (1+2*fidelity*other**(copies-1))/3


def size_check(trials):
    if type(trials) is not int or trials < 1:
        raise ValueError("predeclare a positive number of joint trials")


def critical(trials, limit):
    size_check(trials)
    if tail(trials, trials, limit) > Q(1, 100):
        return None
    lo, hi = 0, trials
    while hi-lo > 1:
        mid = (lo+hi)//2
        if tail(mid, trials, limit) <= Q(1, 100):
            hi = mid
        else:
            lo = mid
    return hi


def evaluate(copies, rows, trials, margin=0, trusted=False):
    size_check(trials)
    null = ceiling(copies, margin)
    m = copies*5
    count = lost = wins = 0
    hist = [0]*(m+1)
    for count, row in enumerate(rows, start=1):
        if count > trials or len(row) != 3:
            raise ValueError(f"unexpected row {count+1}")
        basis, record, coin = row
        if len(basis) != m or set(basis)-set("XYZ"):
            raise ValueError(f"invalid basis at row {count+1}")
        if not coin.isascii() or not coin.isdecimal() or coin != str(int(coin)) or int(coin) >= 1 << (m-1):
            raise ValueError(f"invalid coin at row {count+1}")
        if record == "lost":
            lost += 1
            continue
        if len(record) != copies*14 or set(record)-set("01"):
            raise ValueError(f"invalid block record at row {count+1}")
        # A QASM word is written most-significant bit first. A setting lists
        # the first copy first, matching ascending wire and source indices.
        word = int(record, 2)
        misses = sum(pair_test.parity_misses(14, basis[5*i:5*i+5], (word >> (14*i)) & 16383)
                     for i in range(copies))
        hist[misses] += 1
        wins += int(int(coin) < pair_test.tickets(m, misses))
    if count != trials:
        raise ValueError("include every scheduled joint trial")
    pv = tail(wins, trials, null)
    return {"copies": copies, "wires": copies*14, "trusted_source": trusted, "trials": trials,
            "passed": wins, "lost": lost, "failed_parity_histogram": hist, "margin": str(Q(margin)),
            "null_ceiling": str(null), "p_upper": rounded(pv, up=True), "at_one_percent": pv <= Q(1, 100)}


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("copies", type=int, help="number of bridge batches in ONE joint trial")
    mode = cli.add_mutually_exclusive_group(required=True)
    mode.add_argument("--sample", type=Path, help="new file for one offline QASM example")
    mode.add_argument("--records", type=Path, help="CSV with header setting,record,coin")
    mode.add_argument("--model", nargs=3, metavar=("ONE", "TWO", "READ"))
    cli.add_argument("--trials", type=int, help="predeclared joint trial count")
    cli.add_argument("--trusted", action="store_true", help="trusted ideal input, no private layer")
    cli.add_argument("--margin", default="0", help="predeclared allowance per whole block")
    args = cli.parse_args()
    try:
        n = args.copies
        limit = ceiling(n, args.margin)
        if args.records:
            with args.records.open("r", encoding="utf-8-sig", newline="") as f:
                rows = csv.reader(f, strict=True)
                if next(rows, []) != ["setting", "record", "coin"]:
                    raise ValueError("expected header setting,record,coin")
                info = evaluate(n, rows, args.trials, args.margin, args.trusted)
        elif args.model:
            rate = predict(n, *args.model, args.trusted)
            info = {"model_only": True, "copies": n, "wires": 14*n,
                    "hidden_bits": 0 if args.trusted else 14*n-2, "ceiling": str(limit),
                    "mean": rounded(rate), "above": rate > limit}
            if args.trials is not None:
                k = critical(args.trials, limit)
                ppm = int(rate*10**6)
                power = (Q(0) if k is None or ppm == 0 else Q(1) if ppm == 10**6
                         else tail(k, args.trials, Q(ppm, 10**6)))
                info.update({"trials": args.trials, "batches_consumed": n*args.trials,
                             "required": k, "power_lower": rounded(power)})
        else:
            code = sample(n, args.trusted)
            with args.sample.open("x", encoding="utf8", newline="\n") as f:
                f.write(code)
            print("Wrote one offline example. Do not reuse the choices or reveal a mask.")
            return
        print(json.dumps(info, indent=2))
    except (OSError, ValueError, ZeroDivisionError, csv.Error) as e:
        cli.error(str(e))


if __name__ == "__main__":
    main()
