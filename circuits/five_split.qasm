OPENQASM 3.0;
include "stdgates.inc";

// Reject only f[7] = 1. Returning this branch as well is optimal at p = 1.
// Static nearest-neighbor placement in a 3 by 4 grid.
// 10  1  6  8
//  4  0  5  7
//  .  2  9  3
// A 0,1,10   B 2,3,9   C 4   D 5,6,7,8
// The flags f[5] through f[7] start at zero and are written only on the second path.
qubit[11] q;
bit[8] f;

// Prepare the repeated labels j and i in sequence using q[0] twice.
h q[0];
cx q[0], q[4];
cx q[0], q[5];
h q[0];
cx q[0], q[2];
h q[1];
cx q[1], q[6];
h q[3];
cx q[3], q[7];
barrier q;

// D prepares one for a = 0 and plus for a = 1. Relabel b after reading.
h q[8];
tdg q[8];
h q[8];
cz q[6], q[8];
h q[8];
t q[8];
h q[8];
s q[8];
x q[8];
cx q[7], q[8];
f[0] = measure q[8];
if (f[0]) { x q[3]; x q[7]; }

// B prepares zero for b = 0 and plus for b = 1. Relabel i and remove the phase.
h q[9];
tdg q[9];
h q[9];
cz q[3], q[9];
h q[9];
t q[9];
h q[9];
s q[9];
cx q[2], q[9];
f[1] = measure q[9];
if (f[1]) { x q[0]; x q[2]; z q[5]; }

// A stores r = i xor a and weakly measures it.
cx q[0], q[1];
h q[10];
t q[10];
h q[10];
s q[10];
cx q[1], q[10];
f[2] = measure q[10];
barrier q;

// First path. Keep both data qubits and align the odd words.
if (!f[2]) { x q[1]; z q[5]; cz q[5], q[7]; }

// Second path. Reveal r, erase b in X and reset both measured outputs to zero.
if (f[2]) {
    f[5] = measure q[1];
}
// For r = 1, reuse the measured helper at B for the parity i xor b.
// The rare odd outcome has fidelity one quarter on its own.
if (f[5]) {
    if (f[1]) { x q[9]; }
    cx q[2], q[9];
    cx q[3], q[9];
    f[7] = measure q[9];
}
if (f[2]) {
    h q[3];
    f[6] = measure q[3];
}
if (f[5]) { x q[1]; z q[5]; }
if (f[6]) { x q[3]; z q[7]; }

// D completes the phase and erases both stock qubits.
cz q[5], q[6];
h q[6];
h q[7];
f[3] = measure q[6];
f[4] = measure q[7];
barrier q;
if (f[3]) { z q[0]; z q[1]; }
if (f[4]) {
    z q[3];
    if (f[5]) { z q[0]; }
}
barrier q;
// Commit the six outputs and frame when f[7] = 0.
