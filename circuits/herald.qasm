OPENQASM 3.0;
include "stdgates.inc";

// Inputs A 0,1   B 2,3   C 4   D 5,6,7. Ancillas A 8,9 and B 10.
qubit[12] q;
bit[6] f;
// D uses q[11] for readiness. Accept only f[5] = 0 before any basis choice.
// The offline example executes the remaining gates on every branch.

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

// A biases the repeated letter. B follows its public relabelling.
ry(0.9272952180016123) q[8];
cx q[0], q[8];
f[0] = measure q[8];
if (f[0]) { x q[0]; x q[2]; }

// A and B measure local filters. Each result controls both ends of a link.
ry(2.0344439357957027) q[9];
cx q[0], q[9];
ry(-1.1071487177940904) q[9];
cx q[0], q[9];
cx q[1], q[9];
f[1] = measure q[9];
if (f[1]) { x q[1]; }
ry(2.0344439357957027) q[10];
cx q[2], q[10];
ry(-1.1071487177940904) q[10];
cx q[2], q[10];
cx q[3], q[10];
f[2] = measure q[10];
if (f[2]) { x q[3]; }
barrier q;

// D updates the stock columns and cancels the relabelling sign.
if (f[0]) { z q[5]; }
if (f[1]) { x q[6]; }
if (f[2]) { x q[7]; }
// Flag precisely the stock word 00. The other three words retain coherence.
ry(0.78539816339744828) q[11];
cx q[6], q[11];
ry(0.78539816339744828) q[11];
cx q[7], q[11];
ry(0.78539816339744828) q[11];
cx q[6], q[11];
ry(0.78539816339744828) q[11];
cx q[7], q[11];
f[5] = measure q[11];
// On the accepted subspace 1 xor a xor b equals ab.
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
