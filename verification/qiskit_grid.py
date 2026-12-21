"""Optional Qiskit checks of both nearest-neighbor bridge layouts.

Use an environment with Qiskit and qiskit-qasm3-import, as in qiskit_audit.py.
All simulation is offline.
"""
from itertools import product
from pathlib import Path
import sys

import numpy as np
import qiskit
from qiskit import QuantumCircuit, qasm3
from qiskit.quantum_info import Clifford, Statevector

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import audit
import bridge_grid as grid


def circuit(ops):
    qc = QuantumCircuit(14)
    for op, w in ops:
        getattr(qc, op)(*w)
    return qc


def check(patch):
    grid.validate(patch)
    source = audit.operations(14, "L")
    src = Statevector.from_instruction(circuit(source))
    prepared = Statevector.from_instruction(circuit(grid.prepare(patch)))
    if not src.equiv(prepared):
        raise AssertionError("input at boundary")
    logical = Clifford(circuit(audit.operations(14, "X")[len(source):]))
    ops, shift = grid.process()
    phys = circuit(ops)
    for i, j in enumerate(shift):
        if i < j:
            phys.swap(i, j)
    if logical != Clifford(phys):
        raise AssertionError("local circuit as a channel on all inputs")
    support = 0
    for key in [0, 1549, 4095]+[1 << i for i in range(12)]:
        a = Clifford(circuit(grid.protect(key)))
        b = Clifford(circuit([(op, (q,)) for op, q in audit.protected_gates(14, key)]))
        if a != b:
            raise AssertionError("SX realization")
    for s in list("XYZ")+["".join(t) for t in product("XYZ", repeat=5)]:
        choices = ((0, 0), (4095, 0x3FFF), (734, 0x152D)) if len(s) == 1 else ((1367, 0x613),)
        for key, mask in choices:
            qc = qasm3.loads(grid.qasm(patch, s, key, mask))
            if qc.count_ops()["cz"] != 28 or qc.count_ops()["sx"] != 24:
                raise AssertionError("gate counts")
            for i, op in enumerate(qc.data[-14:]):
                if (op.operation.name != "measure" or qc.find_bit(op.qubits[0]).index != shift[i]
                        or qc.find_bit(op.clbits[0]).index != i):
                    raise AssertionError("readout permutation")
            prob = Statevector.from_instruction(qc.remove_final_measurements(inplace=False)).probabilities()
            keep = np.flatnonzero(prob > 1e-13)
            if abs(prob[keep].sum()-1) > 1e-10 or len(keep) != 512:
                raise AssertionError("outcome support")
            for raw in keep:
                logical_word = sum(((int(raw) >> wire) & 1) << i for i, wire in enumerate(shift))
                if not audit.passes(14, s, logical_word ^ mask):
                    raise AssertionError("wrong sign")
            support += len(keep)
    return support


if __name__ == "__main__":
    for name in grid.PATCHES:
        print(name, check(name), "ideal words in 252 diagnostic circuits", flush=True)
    print("Passed delivery, Clifford and OpenQASM checks with Qiskit", qiskit.__version__)
