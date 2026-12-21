OPENQASM 3.0;
include "stdgates.inc";

// Inputs A 0,1   B 2,3   C 4   D 5,6,7. Ancillas A 8, B 9,10 and D 11,12.
qubit[13] q;
bit[7] f;
// Accept f[5] = 0. Run all gates offline. No verifier basis until commitment.

// Source preparation. Relinquish the eight ports at the barrier.
h q[0];
cx q[0], q[2];
h q[4];
cx q[4], q[5];
cz q[0], q[4];
h q[1];
cx q[1], q[6];
h q[3];
cx q[3], q[7];
barrier q;

// Prepare five T states after handoff. All remaining gates are Clifford.
h q[8];
t q[8];
h q[9];
t q[9];
h q[10];
t q[10];
h q[11];
t q[11];
h q[12];
t q[12];
h q[8];
s q[8];
x q[8];
cx q[9], q[10];
h q[9];
s q[9];
cx q[11], q[12];
h q[11];
s q[11];

// Filter i xor a at A and the pair i,b at B.
cx q[0], q[8];
cx q[1], q[8];
f[0] = measure q[8];
cx q[2], q[9];
cx q[3], q[10];
f[1] = measure q[9];
f[2] = measure q[10];
barrier q;
if (f[0]) { x q[1]; x q[6]; }
if (f[1]) { x q[0]; x q[2]; z q[5]; x q[1]; x q[6]; }
if (f[2]) { x q[3]; x q[7]; }

// D first reads b. Conditional H exchanges the two normalized columns.
cx q[7], q[12];
f[6] = measure q[12];
if (f[6]) { h q[11]; }
cx q[6], q[11];
f[5] = measure q[11];
// On the accepted subspace the stock indices cannot both be one.
z q[5];
cz q[6], q[5];
cz q[7], q[5];
h q[6];
h q[7];
f[3] = measure q[6];
f[4] = measure q[7];
barrier q;

// Local corrections and the final controlled reflection at A.
if (f[3]) { z q[1]; }
if (f[4]) { z q[3]; }
x q[0];
cx q[0], q[1];
x q[0];
barrier q;
// Commit all outputs before choosing bases.
