"""A 14-qubit bridge experiment on two square-grid patches.

OpenQASM 3 output is for a functional test, with one setting and one key.
A trusted controller must enforce the timing, confidentiality and isolation
conditions in paper/blocks.pdf. Do not upload keys or masks to the processor.
"""
from __future__ import annotations

import argparse
from collections import Counter
from itertools import chain
from pathlib import Path
import secrets

import audit

# Coordinates in delivery order, i.e. A[0..2], B[0..3], C[0..2], D[0..3].
PATCHES = {
    "4x4": ((1, 2), (1, 1), (1, 0), (0, 3), (0, 1), (0, 2), (1, 3),
            (3, 3), (3, 1), (3, 2), (2, 3), (2, 1), (2, 2), (2, 0)),
    "5x3": ((2, 1), (1, 1), (0, 1), (3, 0), (1, 0), (2, 0), (4, 0),
            (4, 2), (3, 1), (4, 1), (3, 2), (1, 2), (2, 2), (0, 2)),
}
VIA = {"4x4": 6, "5x3": 8}
FUSED = ((3, 6), (11, 13), (1, 2))
PAIRS = ((0, 3), (7, 10), (1, 4), (8, 11), (5, 12), (2, 13), (6, 9))
PRIVATE = tuple(j for j in range(14) if j not in (5, 12))


def cx(i, j):
    return [("h", (j,)), ("cz", (i, j)), ("h", (j,))]


def reduce_h(ops):
    """Cancel adjacent Hadamards within a single stage on each wire."""
    out, last = [], {}
    for name, sites in ops:
        if name == "h" and sites[0] in last:
            out[last.pop(sites[0])] = None
            continue
        for i in sites:
            last.pop(i, None)
        if name == "h":
            last[sites[0]] = len(out)
        out.append((name, sites))
    return [op for op in out if op is not None]


def prepare(patch):
    via = VIA[patch]
    # Indices of qubits holding the three moving states at preparation.
    at = {0: via, via: 12, 12: 0}
    ops = []
    for i, j in PAIRS:
        i, j = at.get(i, i), at.get(j, j)
        ops.extend([("h", (i,)), ("h", (j,)), ("cz", (i, j)), ("h", (j,))])
    # Either reader of a repeated letter can carry the controlled phase.
    ops += [("cz", (via, 10)), ("cz", (1, 11))]
    for j in (12, via):
        ops.extend(cx(0, j) + cx(j, 0) + cx(0, j))
    return reduce_h(ops)


def protect(key):
    """Exactly two SX gates at each masked port. Z rotations are virtual."""
    x, z = audit.protected_word(14, key)
    ops = []
    for i in PRIVATE:
        gap = 1 ^ ((x >> i) & 1)
        ops.append(("sx", (i,)))
        if gap:
            ops.append(("z", (i,)))
        ops.append(("sx", (i,)))
        if gap ^ ((z >> i) & 1):
            ops.append(("z", (i,)))
    return ops


def process():
    """Return gates on physical slots and a logical-to-slot output permutation."""
    shift = list(range(14))
    ops = []
    parent = audit.operations(14, "X")
    for op, q in parent[len(audit.operations(14, "L")):]:
        mapped = tuple(shift[j] for j in q)
        if q in FUSED:
            a, b = q
            i, j = mapped
            if op == "cz":
                ops.append(("h", (j,)))
            ops.extend(cx(j, i) + cx(i, j))
            if op == "cz":
                ops.append(("h", (i,)))
            shift[a], shift[b] = j, i
        elif op == "cx":
            ops.extend(cx(*mapped))
        else:
            ops.append((op, mapped))
    return reduce_h(ops), tuple(shift)


def rotate(setting, shift):
    axes, _ = audit.layout(14, setting)
    ops = []
    for i, axis in enumerate(axes):
        if axis == "Y":
            ops.append(("sdg", (shift[i],)))
        if axis != "Z":
            ops.append(("h", (shift[i],)))
    return ops


def validate(patch):
    xy = PATCHES[patch]
    if len(set(xy)) != 14:
        raise ValueError("patch overlaps itself")
    ops, shift = process()
    ns = [Counter(g for g, _ in stage)["cz"] for stage in (prepare(patch), ops)]
    if ns != [15, 13] or sorted(shift) != list(range(14)):
        raise ValueError("CZ count or output order changed")
    for _, w in chain(prepare(patch), ops):
        if len(w) == 2 and sum(abs(i-j) for i, j in zip(xy[w[0]], xy[w[1]])) != 1:
            raise ValueError(("non-neighbor interaction", patch, w))
    labs = "AAABBBBCCCDDDD"
    if any(len({labs[i] for i in q}) != 1 for _, q in ops):
        raise ValueError("nonlocal processing")
    if any(labs[i] != labs[j] for i, j in enumerate(shift)):
        raise ValueError("output has moved to a different laboratory")
    return ns


def qasm(patch, setting, key, read_mask):
    if not audit.output_basis(14, setting) or type(read_mask) is not int or not 0 <= read_mask < 2**14:
        raise ValueError("invalid output setting or read mask")
    validate(patch)
    local, shift = process()
    code = ["OPENQASM 3.0;", 'include "stdgates.inc";', "", "qubit[14] q;", "bit[14] outcome;",
            "", "// Diagnostic circuit only. Protect all controls during a live trial.",
            "// Physical slots 0..13 at (column, row) in the grid patch",
            "// " + " ".join(f"({x},{y})" for x, y in PATCHES[patch])]
    for text, stage in (("Source preparation and routing", prepare(patch)),
                        ("Independent private control after delivery", protect(key)),
                        ("Local processing and flag extraction", local),
                        ("Output basis after frame commitment", rotate(setting, shift))):
        code.extend(("", "// "+text))
        for name, sites in stage:
            code.append(name+" "+", ".join(f"q[{i}]" for i in sites)+";")
        code.append("barrier q;")
    code.extend(("", f"// XOR outcome with {read_mask} before scoring in logical order."))
    for j, i in enumerate(shift):
        if read_mask >> j & 1:
            code.append(f"x q[{i}];")
    code.extend(f"outcome[{j}] = measure q[{i}];" for j, i in enumerate(shift))
    return "\n".join(code)+"\n"


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("patch", choices=PATCHES)
    cli.add_argument("directory", type=Path, help="new local directory for three diagnostic circuits")
    args = cli.parse_args()
    args.directory.mkdir(parents=True, exist_ok=False)
    key, mask = secrets.randbits(12), secrets.randbits(14)
    for basis in "XYZ":
        (args.directory/f"{basis}.qasm").write_text(qasm(args.patch, basis, key, mask), encoding="utf8")
    print("One diagnostic set written. Do not reuse the same key across trials.")
