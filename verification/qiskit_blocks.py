"""Import multi-batch QASM and check corrected parities by stabilizer simulation.

The two-batch state has 28 qubits. No sampling or full state vector is needed.
"""
from pathlib import Path
import sys

import qiskit
from qiskit import qasm3
from qiskit.quantum_info import Pauli, StabilizerState

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import audit
import bridge_blocks as b


def verify(n, basis, key):
    size = 14*n
    qc = qasm3.loads(b.qasm(n, basis, key))
    if qc.num_qubits != size or qc.num_clbits != size:
        raise AssertionError("wrong sizes")
    for j, op in enumerate(qc.data[-size:]):
        if (op.operation.name != "measure" or qc.find_bit(op.qubits[0]).index != j
                or qc.find_bit(op.clbits[0]).index != j):
            raise AssertionError("measurement order")
    state = StabilizerState(qc.remove_final_measurements(inplace=False))
    for i in range(n):
        for mask, sign in audit.layout(14, basis[5*i:5*i+5])[1]:
            word = "".join("Z" if mask << (14*i) >> j & 1 else "I" for j in range(size-1, -1, -1))
            if state.expectation_value(Pauli(word)) != (-1)**sign:
                raise AssertionError((i, mask, sign))


if __name__ == "__main__":
    cases = 0
    for n in (1, 2, 3):
        bits = 14*n-2
        keys = [None, 0, (1 << bits)-1]+[1 << j for j in range(bits)]
        for i, key in enumerate(keys):
            setting = "".join("XYZ"[(j+i) % 3] for j in range(5*n))
            verify(n, setting, key)
            cases += 1
    print("Passed", cases, "block circuits on 14, 28 and 42 qubits with Qiskit", qiskit.__version__)
