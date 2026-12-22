"""Compare the all-attempt and two intermediate circuits with the interpreter.

Requires NumPy and Qiskit with the QASM 3 importer. Execute conditional
blocks recursively so mid-circuit measurements and nested branches use
their own wire maps. No sampler, external service or device is involved.
"""
from itertools import product
from pathlib import Path
import sys

import numpy as np
import qiskit
from qiskit import qasm3
from qiskit.circuit.library import HGate, SdgGate
from qiskit.quantum_info import Statevector

ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT/"verification"), str(ROOT)]
import eight
import five_exact
from pair_test import tickets


def check(ok, message):
    if not ok:
        raise ArithmeticError(message)


def evolve(circuit, qubits, clbits, state, flags):
    """Return all nonzero records with original, unnormalized amplitudes."""
    leaves = [(flags, state)]
    for step in circuit.data:
        op = step.operation
        wires = [qubits[circuit.find_bit(b).index] for b in step.qubits]
        bits = [clbits[circuit.find_bit(b).index] for b in step.clbits]
        if op.name == "barrier":
            continue
        new = []
        for flag, vec in leaves:
            if op.name == "measure":
                sel = np.arange(vec.dim) >> wires[0] & 1
                for val in (0, 1):
                    part = vec.data*(sel == val)
                    if np.linalg.norm(part) > 1e-12:
                        new.append((flag | val << bits[0], Statevector(part)))
            elif op.name == "if_else":
                bit, chosen = op.condition
                j = clbits[circuit.find_bit(bit).index]
                check(len(op.blocks) == 1, "unexpected else")
                if (flag >> j & 1) == int(chosen):
                    new.extend(evolve(op.blocks[0], wires, bits, vec, flag))
                else:
                    new.append((flag, vec))
            else:
                new.append((flag, vec.evolve(op, qargs=wires)))
        leaves = new
    return leaves


def formula(f, split):
    """An amplitude calculation from the two lists of weights in the paper."""
    m, x, y, r, t = (f >> j & 1 for j in (2, 3, 4, 5, 6))
    root = np.sqrt(2)
    v = root-1
    out = np.zeros(64, complex)
    if not m:
        # The 16 records on the first path are equivalent up to global phase.
        weights = [0, root, root*v, v, 0, root*v, 0, 1]
        for (i, a, b), amp in zip(product(range(2), repeat=3), weights):
            for j in (0, 1):
                bits = [i, a ^ i ^ 1, i, b, j, j]
                out[sum(u << k for k, u in enumerate(bits))] = amp*(-1)**(j*(i+1+a+b))
        return out/np.sqrt(2*8*(1+v*v)*16)
    pair = (root+(-1)**y, root) if r else (root*v, v)
    if split and r:
        pair = (1, 0) if f >> 7 & 1 else (root, root)
    for i, j in product(range(2), repeat=2):
        out[5*i+48*j] = pair[i]
    return out/np.sqrt(2*8*(1+v*v)*32)


def audit(name, nq, nf, records, probability, expected):
    src = (ROOT/"circuits"/(name+".qasm")).read_text(encoding="utf8")
    circuit = qasm3.loads(src)
    check(circuit.num_qubits == nq and circuit.num_clbits == nf, "registers")
    steps = evolve(circuit, list(range(nq)), list(range(nf)), Statevector.from_int(0, 2**nq), 0)
    exact = {}
    omega = np.exp(1j*np.pi/4)**np.arange(4)
    for f, path, h, state in five_exact.simulate(name):
        out = np.zeros(64, complex)
        for index, amp in state.items():
            out[index] = (omega @ amp)/np.sqrt(2**h)
        exact[f] = out
    check(len(steps) == len(exact) == records and set(exact) == {f for f, _ in steps}, "branch set")
    target = np.array([int(eight.missing("ZZZ", j) == 0) for j in range(64)])/np.sqrt(8)
    hit = score = error = p = 0
    for f, state in steps:
        # At B the helper is sometimes read twice. Use the last measurement.
        reuse = 7 if name == "five_split" and f & 32 else 1
        bits = (3, 2, 0, 1) if nq == 10 else (3, 4, 0, reuse, 2)
        key = sum((f >> bit & 1) << j for j, bit in enumerate(bits))
        buffer = state.data.reshape(-1, 64)
        out = buffer[key]
        check(np.linalg.norm(np.delete(buffer, key, axis=0)) < 1e-13, "residual ancillas")
        error = max(error, np.max(np.abs(out-exact[f])))
        if nq == 11:
            desired = formula(f, name == "five_split")
            ref = desired * (np.vdot(desired, out)/abs(np.vdot(desired, out)))
            error = max(error, np.max(np.abs(out-ref)))
        if not five_exact.accept(name, f):
            continue
        p += np.vdot(out, out).real
        hit += abs(np.vdot(target, out))**2
        for basis in map("".join, product("XYZ", repeat=3)):
            vec = Statevector(out)
            for axis, pair in zip(basis, eight.PAIRS):
                for wire in pair:
                    if axis == "Y":
                        vec = vec.evolve(SdgGate(), [wire])
                    if axis != "Z":
                        vec = vec.evolve(HGate(), [wire])
            prob = [tickets(3, eight.missing(basis, j))/4 for j in range(64)]
            score += np.dot(np.abs(vec.data)**2, prob)/27
    check(error < 2e-13, "state comparison")
    check(abs(p-probability) < 2e-13 and abs(hit-expected) < 2e-13, "vertex")
    check(abs(score-(p+2*hit)/3) < 2e-13, "Pauli readout")
    count = sum(five_exact.accept(name, f) for f in exact)
    print(name, "records", len(steps), "readout vectors", 27*count)
    print("maximum amplitude error", error, "p", p, "F", hit/p, "conditional pass", score/p)


def main():
    print("Qiskit", qiskit.__version__)
    t = np.sqrt(2)
    audit("five_reuse", 10, 6, 32, (6-t)/8, (4+t)/16)
    audit("five_split", 11, 8, 112, (30-t)/32, 9*(2+t)/64)
    audit("five_all", 11, 7, 80, 1, 19*(2+t)/128)


if __name__ == "__main__":
    main()
