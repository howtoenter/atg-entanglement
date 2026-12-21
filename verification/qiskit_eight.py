"""Check the dynamic eight-port circuit by exhaustive measurement branching.

No provider, sampling, or network access. Requires Qiskit with OpenQASM 3.
"""
from itertools import product
from pathlib import Path
import sys

import numpy as np
import qiskit
from qiskit import qasm3
from qiskit.quantum_info import Statevector

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
import eight
from pair_test import tickets


def require(test, note):
    if not test:
        raise ArithmeticError(note)


def execute(qc, heralded, five_t=False, grid=False):
    """Keep amplitudes unnormalized. Conditionals act on the actual subregister."""
    nf = 4 if grid else 7 if five_t else 6 if heralded else 5
    size = 2**(6+nf)
    require(qc.num_qubits == 6+nf and qc.num_clbits in (nf, nf+6), "register sizes")
    outcomes = {(-1,)*nf: Statevector.from_int(0, size)}
    measured = []
    final = []
    local = "AABBCDDDABBDD" if five_t else "AABBCDDDAABD"
    positions = [(1, 1), (1, 0), (2, 1), (3, 2), (0, 1), (0, 2), (1, 2), (2, 2), (2, 0), (3, 1)]
    boundary = False
    for step in qc.data:
        op = step.operation
        wires = [qc.find_bit(z).index for z in step.qubits]
        if op.name == "barrier":
            boundary = True
            continue
        if grid and op.name in ("cx", "cz"):
            (x, y), (a, b) = [positions[i] for i in wires]
            require(abs(x-a)+abs(y-b) == 1, "nonlocal grid gate")
        if five_t:
            require(op.name in {"h", "s", "z", "x", "y", "t", "tdg", "cx", "cz", "sdg", "measure", "if_else"},
                    "outside the gate set")
        if op.name == "measure":
            bit = qc.find_bit(step.clbits[0]).index
            if bit >= nf:
                require(bit == len(final)+nf and wires == [len(final)], "output order")
                final.append(wires[0])
                continue
            require((bit, wires[0]) not in measured, "flag order")
            measured.append((bit, wires[0]))
            nxt = {}
            selector = np.arange(size) >> wires[0] & 1
            for flags, v in outcomes.items():
                for m in [0, 1]:
                    nxt[flags[:bit]+(m,)+flags[bit+1:]] = Statevector(v.data*(selector == m))
            outcomes = nxt
        elif op.name == "if_else":
            bit = qc.find_bit(op.condition[0]).index
            require(not final and len(op.blocks) == 1 and bit in dict(measured), "conditional order")
            require(all(len(g.qubits) == 1 for g in op.blocks[0].data), "nonlocal correction")
            for flags, v in outcomes.items():
                if flags[bit] == int(op.condition[1]):
                    outcomes[flags] = v.evolve(op.blocks[0], qargs=wires)
        else:
            require(not final, "operation after readout")
            if boundary:
                require(len({local[j] for j in wires}) == 1, "nonlocal gate after delivery")
            outcomes = {w: v.evolve(op, qargs=wires) for w, v in outcomes.items()}
    order = [8, 9, 7, 6] if grid else [8, 9, 10, 6, 7, 11, 12][:nf]
    require(sorted(measured) == list(enumerate(order)) and
            len(outcomes) == 2**nf, "measurement coverage")
    require(len(final) == qc.num_clbits-nf, "readout coverage")
    for w, v in outcomes.items():
        code = sum(w[k] << (i-6) for k, i in measured)
        out = v.data.reshape(2**nf, 64)[code]
        flag = 3 if grid else 5
        weight = (61/125 if w[flag] == 0 else 64/125) if heralded else 1
        if five_t:
            weight = (4+(-1 if w[flag] == 0 else 1)*np.sqrt(2))/(2 if grid else 16)
        require(abs(np.vdot(out, out)-weight/32) < 1e-13, "unnormalized record")
        yield w, out


def check_program(heralded, five_t=False, grid=False):
    flag = 3 if grid else 5
    name = "five_grid.qasm" if grid else "five_t.qasm" if five_t else "herald.qasm" if heralded else "eight.qasm"
    qc = qasm3.loads((ROOT/"circuits"/name).read_text(encoding="utf8"))
    require(qc.count_ops()["cx"]+qc.count_ops()["cz"] == (14 if grid else 16 if five_t else 19 if heralded else 17),
            "gate count")
    require(qc.count_ops().get("t", 0)+qc.count_ops().get("tdg", 0) == (5 if five_t else 0), "T count")
    idx = [j for j in range(64) if eight.missing("ZZZ", j) == 0]
    target = np.isin(np.arange(64), idx)/np.sqrt(8)
    hit = 0.0
    ready = 61/125 if heralded else 1
    expected = 169/244 if heralded else 1.5*np.sqrt(3)-2
    if five_t:
        ready = (4-np.sqrt(2))/8
        expected = (5+3*np.sqrt(2))/14
    bare = {}
    for w, out in execute(qc, heralded, five_t, grid):
        bare[w] = out
        if heralded and w[flag]:
            continue
        q = abs(np.vdot(target, out))**2
        if five_t:
            direct = np.zeros(64, complex)
            v = np.sqrt(2)-1
            for (i, a, b), amp in zip(product(range(2), repeat=3), [v, 2*v, 1, 0, 1, 0, v, 0]):
                for j in range(2):
                    bits = [i, a ^ i ^ 1, i, b, j, j]
                    index = sum(bit << k for k, bit in enumerate(bits))
                    direct[index] = amp*(-1)**(j*(i+1+a+b))
            direct /= np.linalg.norm(direct)
            require(abs(abs(np.vdot(direct, out))-np.linalg.norm(out)) < 1e-12, "five-T output state")
        mult = 8 if grid else 64 if five_t else 32
        require(abs(mult*q-ready*expected) < 1e-12, "fidelity on each record")
        hit += q
    require(abs(hit-ready*expected) < 1e-12, "total overlap")
    total = 0.0
    for k, basis in enumerate(map("".join, product("XYZ", repeat=3))):
        qc = qasm3.loads(eight.qasm(basis, (k*83+201) % 256, heralded, five_t, grid=grid))
        weights = np.array([tickets(3, eight.missing(basis, word))/4 for word in range(64)])
        for w, out in execute(qc, heralded, five_t, grid):
            v = Statevector(bare[w])
            for letter, pair in zip(basis, eight.PAIRS):
                for j in pair:
                    if letter == "Y":
                        v = v.evolve(qiskit.circuit.library.SdgGate(), [j])
                    if letter != "Z":
                        v = v.evolve(qiskit.circuit.library.HGate(), [j])
            require(abs(abs(np.vdot(v.data, out))-np.vdot(out, out)) < 1e-13, "private layer and readout")
            if not heralded or not w[flag]:
                total += np.dot(abs(out)**2, weights)/(27*ready)
    require(abs(total-(1+2*expected)/3) < 1e-12, "mean score")
    print("Qiskit", qiskit.__version__, name, 28*len(bare), "branch vectors")
    print("Readiness", ready, "conditional squared fidelity", hit/ready, "pass probability", total)


if __name__ == "__main__":
    check_program(False)
    check_program(True)
    check_program(True, True)
    check_program(True, True, True)
