OPENQASM 3.0;
include "stdgates.inc";

// Three copies of the cluster state to four Bell pairs.
// The shared input preparation ends at the barrier.
// Below the barrier every gate acts within a single three-qubit lab.
// Accept if the four flag bits have even parity. No adaptive gates.
// The Bell pairs are (a[i], ap[i]) and (b[i], bp[i]) for i = 1, 2.
// In each register bit 0 is the least significant bit.
qubit[3] a;
qubit[3] ap;
qubit[3] b;
qubit[3] bp;
bit[4] flag;

// Source. First create six individual pairs, then couple their phases.
h a[0];
h a[1];
h a[2];
h b[0];
h b[1];
h b[2];
cx a[0], ap[0];
cx a[1], ap[1];
cx a[2], ap[2];
cx b[0], bp[0];
cx b[1], bp[1];
cx b[2], bp[2];
cz a[0], b[0];
cz a[1], b[1];
cz a[2], b[2];
barrier a, ap, b, bp;

// A applies the eighth-root phases and computes the group and parity.
s a[0];
s a[1];
s a[2];
cx a[1], a[0];
tdg a[0];
cz a[0], a[2];
ccx a[2], a[0], a[1];
h a[0];

// A prime computes just the group and parity.
cx ap[1], ap[0];
ccx ap[2], ap[0], ap[1];
h ap[0];

// B uses the conjugate phases.
sdg b[0];
sdg b[1];
sdg b[2];
cx b[1], b[0];
t b[0];
cz b[0], b[2];
ccx b[2], b[0], b[1];
h b[0];

// B prime.
cx bp[1], bp[0];
ccx bp[2], bp[0], bp[1];
h bp[0];

// Postselect classically. Never measure the eight output qubits here.
flag[0] = measure a[0];
flag[1] = measure ap[0];
flag[2] = measure b[0];
flag[3] = measure bp[0];
