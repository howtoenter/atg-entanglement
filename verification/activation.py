"""Check deterministic distillation from different cluster assignments.

The exact circuit simulator handles the h, cx, cz gates and the two measured
bits controlling Pauli corrections in circuits/five_pairs.qasm. All nonzero
amplitudes are integers in units of 2^(-7/2). The general checks use phases in
Z/dZ, including composite d, and count every retained word in each record.
"""
from collections import defaultdict
from fractions import Fraction as Q
from itertools import combinations, product
import json
from pathlib import Path
import re
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from packing import plan, circuit, MATCH

LABS = "abcd"
SOURCE = Path(__file__).resolve().parents[1]/"circuits"/"five_pairs.qasm"
EDGES = ((0, 3), (6, 9), (1, 7), (4, 10), (5, 8))


def require(test, msg):
    if not test:
        raise AssertionError(msg)


def qubit(s):
    match = re.fullmatch(r"([abcd])\[([012])\]", s)
    require(match, ("qubit", s))
    return 3*LABS.index(match[1])+int(match[2])


def bit(word, i):
    return (word >> i) & 1


def five_pairs():
    def gates(text):
        return [s for line in text.splitlines() if (s := line.split("//")[0].strip())]

    source = SOURCE.read_text(encoding="utf8")
    require(gates(source) == gates(circuit(plan([1, 1, 1]))), "compiler and example disagree")
    decl, control, measured = [], None, []
    frame = [[], []]
    n_h = prep = local = 0
    barrier = False
    state = {0: 1}
    for line in source.splitlines():
        s = line.split("//")[0].strip()
        if not s:
            continue
        if s in ('OPENQASM 3.0;', 'include "stdgates.inc";', 'bit[2] flag;'):
            continue
        if s.startswith("qubit[3] "):
            decl.append(s.split()[1][0])
            continue
        if s == "barrier a, b, c, d;":
            require(not barrier and list(LABS) == decl and not measured, "preparation boundary")
            barrier = True
            continue
        m = re.fullmatch(r"flag\[([01])\] = measure (\w\[\d\]);", s)
        if m:
            require(int(m[1]) == len(measured) and control is None and barrier, "measurement")
            measured.append(qubit(m[2]))
            continue
        m = re.fullmatch(r"if \(flag\[([01])\]\) \{", s)
        if m:
            require(len(measured) == 2 and control is None, "condition")
            control = int(m[1])
            continue
        if s == "}":
            require(control is not None, "end condition")
            control = None
            continue
        require(s.endswith(";"), ("syntax", s))
        gate, operand = s[:-1].split(" ", 1)
        wires = [qubit(x.strip()) for x in operand.split(",")]
        if control is not None:
            require(gate == "z" and len(wires) == 1 and wires[0] not in measured, "correction")
            frame[control].append(wires[0])
            continue
        require(not measured and len(wires) == len(set(wires)) == {"cx": 2, "cz": 2, "h": 1}[gate], s)
        if barrier:
            require(len({x//3 for x in wires}) == 1, ("nonlocal gate", s))
            local += 1
        else:
            prep += 1
        n_h += gate == "h"
        w = wires[-1]
        new = defaultdict(int)
        for word, amp in state.items():
            x, y = bit(word, wires[0]), bit(word, w)
            if gate == "h":
                new[word & ~(1 << w)] += amp
                new[word | (1 << w)] += amp*(-1)**y
            elif gate == "cx":
                new[word ^ (x << w)] += amp
            else:
                new[word] += amp*(-1)**(x*y)
        state = {k: v for k, v in new.items() if v}
    require(control is None and measured == [2, 11] and n_h == 7, "complete circuit")
    require(sorted(measured + [q for edge in EDGES for q in edge]) == list(range(12)), "output qubits")
    masses = [Q(0)]*4
    for word in range(4096):
        t, s = [bit(word, i) for i in measured]
        correction = sum(bit(word, j)*bit(word, measured[i]) for i in range(2) for j in frame[i])
        amp = state.get(word, 0)*(-1)**correction
        ideal = (-1)**(t*s)*int(all(bit(word, i) == bit(word, j) for i, j in EDGES))
        require(amp == ideal, ("incorrect output", word, amp, ideal))
        masses[t+2*s] += Q(amp**2, 2**n_h)
    require(masses == [Q(1, 4)]*4, "unequal outcomes")
    return {"source_gates": prep, "local_gates_before_flags": local,
            "conditional_Z": sum(map(len, frame)), "basis_coordinates": 4096,
            "records": list(map(str, masses)), "pairs_per_record": len(EDGES)}


def words(d, r):
    """All words, output labels and Fourier records for a single group."""
    check = 0
    counts = defaultdict(int)
    for xy in product(range(d), repeat=2*r):
        x, y = xy[:r], xy[r:]
        t = sum(x) % d
        base = sum(a*b for a, b in zip(x, y))
        local = sum(x[j]*y[i] for i in range(r) for j in range(r) if i != j)
        for s in range(d):
            phase = base + local - t*sum(y) + s*x[-1] + s*sum(x[:-1])
            require((phase-s*t) % d == 0, ("uncorrected phase", d, x, y, s))
            key = (t, s, x[:-1], y)
            counts[key] += 1
            check += 1
    require(len(counts) == d**(2*r+1) and set(counts.values()) == {1}, "words at each record")
    return check


def subfamilies(n):
    """Balanced and unbalanced reader sets, all with distinguished party 0."""
    others = range(1, n)
    count = 0
    for size in range(2, n-1):
        sets = [{0, *S} for S in combinations(others, size-1)]
        for i, x in enumerate(sets):
            require(0 in x and min(len(x), n-len(x)) >= 2, "valid reader set")
            for j, y in enumerate(sets):
                if i != j:
                    require(x-y, "missing phase gate")
                    count += 1
    return count


def allocations(n):
    """Exhaust nonnegative counts of the three four-party assignments."""
    checked = 0
    for counts in product(range(n+1), repeat=3):
        m, big = sum(counts), max(counts)
        groups = [[i for i in range(3) if counts[i] > level] for level in range(big)]
        require(all(groups), "empty batch")
        for i in range(3):
            require(sum(i in g for g in groups) == counts[i], "incorrect multiplicity")
        schedule = plan(counts)
        require(sum(2*len(g)-1 for g in groups) == 2*m-big == schedule["optimal_total"], "incorrect yield")
        require(len(groups) == len(schedule["groups"]), "wrong number of batches")
        for expected, batch in zip(groups, schedule["groups"]):
            require([MATCH[i] for i in expected] == [(c["x"], c["y"]) for c in batch["copies"]],
                    "incorrect assignment")
        checked += 1
    return checked


def verify_activation(full=False):
    cases = [(2, 3), (3, 2), (4, 2)]
    if full:
        cases.extend([(2, 5), (3, 3), (4, 3), (5, 3), (6, 2), (8, 2)])
    return {"protocol": five_pairs(), "modular_phases": sum(words(d, r) for d, r in cases),
            "reader_incidences": sum(subfamilies(n) for n in range(4, 12 if full else 7)),
            "multiplicity_vectors": allocations(24 if full else 6)}


if __name__ == "__main__":
    print(json.dumps(verify_activation(True), indent=2))
