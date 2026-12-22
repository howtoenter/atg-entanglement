OPENQASM 3.0;
include "stdgates.inc";

// Static grid rows, a dot is unused.
// . 4 5
// 1 0 6
// 8 2 7
// . 9 3
// A 0,1,8   B 2,3,9   C 4   D 5,6,7.
// Count both t and tdg. Commit when f[5] = 0 before the verifier choices.
qubit[10] q;
bit[6] f;

// Route AD through clean data wire 0, uncomputing it before use in P.
h q[1];
cx q[1], q[0];
cx q[0], q[6];
cx q[1], q[0];
h q[3];
cx q[3], q[7];
h q[4];
cx q[4], q[5];
h q[0];
cx q[0], q[2];
cz q[0], q[4];
barrier q;

// A stores the parity in its final data wire and performs the weak filter.
h q[8];
t q[8];
h q[8];
s q[8];
x q[8];
cx q[0], q[1];
cx q[1], q[8];
f[0] = measure q[8];

// B prepares plus for b = 0 and zero for b = 1.
h q[9];
tdg q[9];
h q[9];
z q[9];
cz q[3], q[9];
h q[9];
t q[9];
h q[9];
s q[9];
cx q[2], q[9];
f[1] = measure q[9];
barrier q;
if (f[0]) { x q[1]; x q[6]; }
if (f[1]) { x q[0]; x q[2]; x q[6]; z q[5]; }
x q[1];

// D computes 1 xor a xor b and removes the sign.
cx q[7], q[6];
x q[6];
cz q[5], q[6];
// Test the stock with a controlled H. Outcome one can still be used.
sdg q[6];
h q[6];
tdg q[6];
h q[6];
z q[6];
cz q[7], q[6];
h q[6];
t q[6];
h q[6];
s q[6];
f[3] = measure q[6];
h q[7];
f[2] = measure q[7];
barrier q;
if (f[2]) { z q[3]; }
barrier q;
// On the other branch, expose the stored parity and b.
// If b is zero the remaining pair and CD can be aligned exactly.
// For f[3] = 0 the two unused flags retain their initial value zero.
if (f[3]) {
    f[4] = measure q[1];
    f[5] = measure q[3];
    z q[0];
}
if (f[4]) { x q[1]; z q[5]; }
barrier q;
// Commit the six outputs exactly when f[5] = 0.
