"""Enumerate the four-qubit stabilizer Choi types for the eight-port test.

The wire order is j, s, a, b, least significant coordinate first. A Pauli
word has X bits in the low nibble and Z bits in the high nibble. We work
modulo signs. Each isotropic subspace has 16 stabilizer eigenstates, all
connected by products of single-site Paulis.
"""
from collections import Counter
from itertools import combinations
from math import prod


def commute(a, b):
    return ((a & (b >> 4)).bit_count()+(b & (a >> 4)).bit_count()) % 2 == 0


def span(rows):
    space = [0]
    for word in rows:
        space.extend([v ^ word for v in space])
    if len(set(space)) != 16:
        raise ArithmeticError("expected four independent generators")
    return tuple(sorted(space))


def all_spaces():
    # The unique reduced row echelon representative of each 4-plane.
    for pivots in combinations(range(8), 4):
        slots = [(i, j) for i, col in enumerate(pivots) for j in range(col+1, 8)
                 if j not in pivots]
        for mask in range(1 << len(slots)):
            rows = [1 << j for j in pivots]
            for k, (i, j) in enumerate(slots):
                rows[i] |= ((mask >> k) & 1) << j
            if all(commute(a, b) for a, b in combinations(rows, 2)):
                yield span(rows)


def transform(p, wire, gate):
    x = (p >> wire) & 1
    z = (p >> (wire+4)) & 1
    if gate == "h":
        return p ^ (((x ^ z)*17) << wire)
    return p ^ (x << (wire+4))


def orbit(rows):
    """Independent construction by local Hadamard and phase gates."""
    s = span(rows)
    found = {s}
    todo = [s]
    while todo:
        z = todo.pop()
        for wire in range(4):
            for gate in ("h", "s"):
                t = tuple(sorted(transform(p, wire, gate) for p in z))
                if t not in found:
                    todo.append(t)
                    found.add(t)
    return found


def inside(space, wires):
    m = 17*sum(1 << i for i in wires)
    return [p for p in space if (p & ~m) == 0]


def classify(space):
    if len(inside(space, [0, 2])) > 1 or len(inside(space, [1, 2])) > 1:
        return "cut"
    line = inside(space, [0, 1])
    if len(line) == 4:
        return "pairs"
    if len(line) == 2:
        if line[1] & 1:
            return "phase_x_or_y"
        if line[1] & 16:
            return "phase_z"
    raise ArithmeticError("unaccounted stabilizer type")


def verify_ports():
    universe = set(all_spaces())
    expected = prod((1 << i)+1 for i in range(1, 5))
    pairs = orbit([3, 3 << 4, 12, 12 << 4])
    phase = orbit([3 ^ (4 << 4), 3 << 4, 12 ^ (1 << 4), 12 << 4])
    if len(universe) != expected or not pairs.isdisjoint(phase):
        raise ArithmeticError("stabilizer count")
    classes = {s: classify(s) for s in universe}
    if (pairs != {s for s in universe if classes[s] == "pairs"} or
            phase != {s for s in universe if classes[s].startswith("phase_")}):
        raise ArithmeticError("rank test and local orbits disagree")
    totals = Counter(classes.values())
    return {"spaces": len(universe), "signed_states": 16*len(universe),
            "states_by_case": {k: 16*n for k, n in sorted(totals.items())}}


if __name__ == "__main__":
    print(verify_ports())
