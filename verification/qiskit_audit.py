"""Optional statevector test of every static audit and private-layer circuit."""
from pathlib import Path
import sys

import numpy as np
import qiskit
from qiskit import qasm3
from qiskit.quantum_info import Statevector

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import audit as a


def check(n, setting, key=None, line=False, mask=0):
    qc = qasm3.loads(a.qasm(n, setting, key, line, mask))
    if qc.num_qubits != n or qc.num_clbits != n:
        raise AssertionError("wire dimensions")
    for i, row in enumerate(qc.data[-n:]):
        if (row.operation.name != "measure" or qc.find_bit(row.qubits[0]).index != i
                or qc.find_bit(row.clbits[0]).index != i):
            raise AssertionError("readout order")
    probs = Statevector.from_instruction(qc.remove_final_measurements(inplace=False)).probabilities()
    words = np.flatnonzero(probs > 1e-14)
    if abs(probs[words].sum()-1) > 1e-10:
        raise AssertionError("unit mass")
    if not all(a.passes(n, setting, int(word) ^ mask) for word in words):
        raise AssertionError((n, setting, key, "failed ideal test"))
    return len(words)


if __name__ == "__main__":
    for n in a.FILES:
        print(n, {s: check(n, s) for s in a.WEIGHTS}, flush=True)
    print("Private ring", {s: [check(6, s, k) for k in range(8)] for s in "XYZ"})
    print("Line", {s: check(6, s, line=True) for s in a.WEIGHTS})
    print("Private line", {s: [check(6, s, k, True) for k in range(8)] for s in "XYZ"})
    for line in (False, True):
        print("Optimized input checks, linear" if line else "Optimized input checks, ring",
              {s: check(6, s, line=line) for s in a.CHECKS})
        for s in a.WEIGHTS:
            for mask in range(1, 64):
                check(6, s, line=line, mask=mask)
    for n in (12, 14, 20):
        keys = (1, (1 << (n-2))-1, 0x5296B % (1 << (n-2)))
        print("Protected", n, {s: [check(n, s, k) for k in keys] for s in "XYZ"}, flush=True)
    for n, example in ((6, "XY"), (12, "XYXZZ"), (14, "YXZYX"), (20, "ZZXYYZXY")):
        print("Independent bases", n, example, check(n, example, 7), flush=True)
    print("Passed 128 measurement circuits and 630 extra masks with Qiskit", qiskit.__version__)
