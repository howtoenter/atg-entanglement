"""Optional independent SDK check of the shipped OpenQASM circuit.

Requires NumPy, Qiskit and its qasm3-import extra. This test also compares
the full state before final measurements with the integer simulator.
"""
from pathlib import Path

import numpy as np
import qiskit
from qiskit import qasm3
from qiskit.quantum_info import Statevector

from circuit import amplitudes, require


def main():
    path = Path(__file__).resolve().parents[1]/"circuits"/"cluster.qasm"
    qc = qasm3.load(str(path))
    require([r.name for r in qc.qregs] == ["a", "ap", "b", "bp"], "wire order")
    require(qc.num_qubits == 12 and qc.num_clbits == 4, "format")
    bare = qc.remove_final_measurements(inplace=False)
    state = Statevector.from_instruction(bare)
    psi = np.asarray(state.data)
    flags = [0, 3, 6, 9]
    prob = sum(p for i, p in enumerate(state.probabilities(flags)) if i.bit_count() % 2 == 0)
    require(abs(prob-0.25) < 1e-12, "acceptance")
    ideal = np.zeros(256, dtype=complex)
    for x in range(4):
        for y in range(4):
            ideal[x+4*x+16*y+64*y] = 1/4
    # The SDK places the least significant qubit on the last array axis.
    branch = psi.reshape((4, 2)*4).transpose(1, 3, 5, 7, 0, 2, 4, 6).reshape(16, 256)
    f = []
    for i, vec in enumerate(branch):
        if i.bit_count() % 2 == 0:
            f.append(abs(np.vdot(ideal, vec))**2 / np.vdot(vec, vec).real)
    require(len(f) == 8 and min(f) > 1-1e-12, "Bell fidelity")
    integers, h, _, _ = amplitudes(path)
    model = np.zeros_like(psi)
    z = np.exp(1j*np.pi/4)
    for k, coefficients in integers.items():
        model[k] = sum(t*z**i for i, t in enumerate(coefficients))*2**(-h/2)
    err = np.max(np.abs(model-psi))
    require(err < 1e-12, "statevector mismatch")
    print(f"Qiskit {qiskit.__version__}, P = {prob:.12g}, minimum accepted F = {min(f):.12g}, "
          f"maximum amplitude difference = {err:.3g}")


if __name__ == "__main__":
    main()
