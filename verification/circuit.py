"""Check every computational-basis coordinate of circuits/cluster.qasm.

This deliberately small interpreter accepts just the straight-line gates in
the file. It does not call the formulas in cluster.py or a quantum SDK.
We propagate integer coefficients of 1,z,z^2,z^3 and separately count
factors of 1/sqrt(2). z is an eighth root, so z^4 = -1.
"""
from __future__ import annotations

from collections import defaultdict
from fractions import Fraction as Q
import json
from pathlib import Path
import re

SOURCE = Path(__file__).resolve().parents[1]/"circuits"/"cluster.qasm"
ZERO = (0, 0, 0, 0)
LABS = ("a", "ap", "b", "bp")


def require(cond, message):
    if not cond:
        raise AssertionError(message)


def amplitudes(path):
    state = {0: (1, 0, 0, 0)}
    h = gates = local_gates = 0
    local = False
    measured = []
    declared = []
    for original in path.read_text(encoding="utf8").splitlines():
        line = original.split("//")[0].strip()
        if not line:
            continue
        if line in ('OPENQASM 3.0;', 'include "stdgates.inc";', 'bit[4] flag;'):
            continue
        if line.startswith("qubit[3] "):
            declared.append(line[9:-1])
            continue
        if line == "barrier a, ap, b, bp;":
            require(not local and gates == 15, "source boundary")
            local = True
            continue
        if "measure" in line:
            i = len(measured)
            require(local and line == f"flag[{i}] = measure {LABS[i]}[0];", line)
            measured.append(i)
            continue
        gate, operands = line.removesuffix(";").split(" ", 1)
        require(not measured and line.endswith(";"), line)
        args = []
        for arg in operands.split(", "):
            m = re.fullmatch(r"(a|ap|b|bp)\[([012])\]", arg)
            require(m, ("operand", arg))
            args.append(3*LABS.index(m[1])+int(m[2]))
        arity = {"h": 1, "s": 1, "sdg": 1, "t": 1, "tdg": 1, "cz": 2, "cx": 2, "ccx": 3}
        require(arity[gate] == len(args) == len(set(args)), line)
        if local:
            require(len({k//3 for k in args}) == 1, ("nonlocal gate after preparation", line))
            local_gates += 1
        gates += 1
        h += int(gate == "h")
        new = defaultdict(lambda: [0, 0, 0, 0])
        for key, amp in state.items():
            bits = [(key >> j) & 1 for j in args]
            mask = 1 << args[-1]
            if gate == "h":
                moves = [(key & ~mask, 0), (key | mask, 4*bits[0])]
            elif gate in ("cx", "ccx"):
                moves = [(key ^ (mask if all(bits[:-1]) else 0), 0)]
            else:
                phase = {"s": 2, "sdg": -2, "t": 1, "tdg": -1, "cz": 4}[gate]
                moves = [(key, phase if all(bits) else 0)]
            for target, shift in moves:
                for j, value in enumerate(amp):
                    degree = (j+shift) % 8
                    new[target][degree % 4] += value if degree < 4 else -value
        state = {k: tuple(a) for k, a in new.items() if any(a)}
    require(tuple(declared) == LABS and measured == [0, 1, 2, 3], "registers")
    return state, h, gates, local_gates


def verify_circuit():
    state, h, gates, local = amplitudes(SOURCE)
    require(h == 10, "normalization exponent")
    records = [[0]*4 for _ in range(16)]
    for key in range(4096):
        x, xp, y, yp = [(key >> (3*i)) & 7 for i in range(4)]
        flags = sum((t & 1) << i for i, t in enumerate((x, xp, y, yp)))
        amp = state.get(key, ZERO)
        # No unequal output pair should be present, even on rejected records.
        paired = x//2 == xp//2 and y//2 == yp//2
        if not paired:
            require(amp == ZERO, ("outside repeated support", key))
        if paired and flags.bit_count() % 2 == 0:
            s = (-1)**((flags & 3).bit_count())
            require(amp == (0, s, 0, -s), ("wrong Bell phase or magnitude", key))
        for j, a in enumerate(amp):
            for k, b in enumerate(amp):
                t = (j-k) % 8
                records[flags][t % 4] += a*b*(1 if t < 4 else -1)
    success = Q(0)
    for i, coeff in enumerate(records):
        require(coeff[1:] == [0]*3, "irrational probability")
        prob = Q(coeff[0], 2**h)
        ok = i.bit_count() % 2 == 0
        require(prob == (Q(1, 32) if ok else Q(3, 32)), ("record mass", i))
        success += prob if ok else 0
    require(success == Q(1, 4), "postselection probability")
    return {"qubits": 12, "source_gates": gates-local, "local_gates": local,
            "basis_coordinates": 4096, "flags": len(records), "success": str(success)}


if __name__ == "__main__":
    print(json.dumps(verify_circuit(), indent=2))
