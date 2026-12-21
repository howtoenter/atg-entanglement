"""Optional independent SDK check for the routing templates, including 20 qubits."""
from __future__ import annotations

from pathlib import Path
import re
import sys

import numpy as np
import qiskit
from qiskit import QuantumCircuit, qasm3
from qiskit.quantum_info import Statevector

ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT), str(ROOT/'verification')]
from routing import LINKS, STEPS, plan
from routing_circuit import circuit, period_circuit
from routing_exact import period_examples
from routing_rates import solve
import eight_experiment as experiment


def check(test, why):
    if not test:
        raise AssertionError(why)


def simulate(text):
    qc = qasm3.loads(text)
    prefix = QuantumCircuit(qc.num_qubits)
    wires = {f"{r.name}[{i}]": qc.find_bit(q).index for r in qc.qregs
             for i, q in enumerate(r)}
    pairs = [(wires[a], wires[b]) for a, b in re.findall(r"^// Bell \w+ (\S+) (\S+)$", text, re.M)]
    padding = [(wires[a], wires[b]) for a, b in
               re.findall(r"^// Product \w+ (\S+) (\S+)$", text, re.M)]
    outputs = pairs+padding
    flags, updates = {}, []
    for row in qc.data:
        op = row.operation
        qs = [qc.find_bit(q).index for q in row.qubits]
        if op.name == "measure":
            flags[qc.find_bit(row.clbits[0]).index] = qs[0]
        elif op.name == "if_else":
            c, val = op.condition
            check(len(op.blocks) == 1 and len(qs) == 1, "one-qubit true branch")
            updates.append((qc.find_bit(c).index, int(val), op.blocks[0], qs[0]))
        elif flags:
            check(op.name in ("x", "z") and len(qs) == 1, "constant correction")
            body = QuantumCircuit(1)
            body.append(op, [0])
            updates.append((-1, 1, body, qs[0]))
        else:
            prefix.append(op, qs)
    check(sorted(flags) == list(range(qc.num_clbits)), "read every flag once")
    check(sorted([i for pair in outputs for i in pair]+list(flags.values()))
          == list(range(qc.num_qubits)), "wire partition")
    state = Statevector.from_instruction(prefix)
    inds = np.arange(1 << qc.num_qubits)
    records = np.zeros_like(inds)
    for j, i in flags.items():
        records |= ((inds >> i) & 1) << j
    weights = np.bincount(records, weights=np.abs(state.data)**2,
                          minlength=1 << qc.num_clbits)
    check(abs(float(weights.sum())-1) < 1e-11, "normalization")
    fids = []
    # Slice away the measured wires before evolving the imported QASM bodies.
    # The remaining basis indices are in little-endian order.
    kept = sorted(q for pair in outputs for q in pair)
    good = np.ones(1 << len(kept), dtype=bool)
    logical = np.arange(len(good))
    for a, b in outputs:
        good &= (((logical >> kept.index(a)) ^ (logical >> kept.index(b))) & 1) == 0
    ideal = good.copy()
    for pair in padding:
        for q in pair:
            ideal &= ((logical >> kept.index(q)) & 1) == 0
    groups = np.argsort(records, kind="stable").reshape(len(weights), -1)
    for j, weight in enumerate(weights):
        if weight < 1e-15:
            continue
        data = state.data[groups[j]] / np.sqrt(weight)
        if kept:
            branch = Statevector(data)
            for c, val, body, q in updates:
                if c == -1 or (j >> c) & 1 == val:
                    branch = branch.evolve(body, qargs=[kept.index(q)])
            data = branch.data
        check(abs(abs(data[ideal].sum())**2 / (1 << len(pairs))-1) < 1e-11, "Bell and zero output")
        fids.append(float(abs(data[good].sum())**2 / (1 << len(outputs))))
    check(max(abs(f-2.**(-len(padding))) for f in fids) < 1e-11, "joint output fidelity")
    return len(fids), min(fids), weights


def measurements():
    for axis in "XYZ":
        qc = qasm3.loads(experiment.qasm(axis))
        check(qc.num_qubits == qc.num_clbits == 20, "measurement register")
        for i, step in enumerate(qc.data[-20:]):
            check(step.operation.name == "measure" and qc.find_bit(step.qubits[0]).index == i
                  and qc.find_bit(step.clbits[0]).index == i, "qubit to bit mapping")
        wave = Statevector.from_instruction(qc.remove_final_measurements(inplace=False))
        probs = np.abs(wave.data)**2
        words = np.flatnonzero(probs > 1e-14)
        check(len(words) == 4096 and np.max(np.abs(probs[words]-1/4096)) < 1e-12, "ideal readout")
        check(all(experiment.agrees(axis, int(w)) for w in words), "readout scoring")
        print(axis, len(words), "accepted measurement words", flush=True)


def main():
    n, worst, count = 0, 1.0, 0
    for key, v in STEPS.items():
        if key == "square":
            continue
        if key == "two_squares":
            v = STEPS["square"]  # The one-square request invokes the paired fallback.
        s = plan(v[:3], [max(0, x) for x in v[3:]], [max(0, -x) for x in v[3:]])
        check(len(s["schedule"]) == 1 and s["schedule"][0]["template"] == key, key)
        text = circuit(s)
        branches, fidelity, weights = simulate(text)
        if key == "eight":
            check(text == (ROOT/"circuits"/"eight_pairs.qasm").read_text(encoding="utf8"),
                  "checked-in example")
            check(len(weights) == 16 and np.max(abs(weights-1/16)) < 1e-12, "uniform flags")
        count += 1
        n += branches
        worst = min(worst, fidelity)
        print(f"{key:16s} {branches:3d} records, minimum F = {fidelity:.15g}", flush=True)
    for data in period_examples():
        r = solve(*data)
        branches, actual, _ = simulate(period_circuit(r))
        expected = 2.**(-sum(r["pad_with_product_zeros"].values()))
        check(abs(actual-expected) < 1e-11, "predicted attaining-period fidelity")
        print(f"period {r['period']}, {branches} records, minimum F = {actual:.15g}", flush=True)
    measurements()
    print(f"Qiskit {qiskit.__version__}, {count} circuits, {n} records, minimum F = {worst:.15g}")


if __name__ == "__main__":
    main()
