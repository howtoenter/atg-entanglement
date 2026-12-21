OPENQASM 3.0;
include "stdgates.inc";

// Fixed line order A B b c C D. The source can act across adjacent sites.
// Eight nearest-neighbor entangling gates in four source layers.
qubit[6] q;
bit[2] flag;

h q[1];
h q[4];
cx q[1], q[2];
cx q[4], q[3];

cx q[1], q[0];
cz q[2], q[3];
cx q[4], q[5];

cx q[1], q[2];
cx q[4], q[3];

h q[2];
cx q[2], q[3];
barrier q;

// From this point the two joining gates act inside B and C.
cx q[1], q[2];
cz q[4], q[3];
h q[3];
flag[0] = measure q[2];
flag[1] = measure q[3];
if (flag[0]) { z q[4]; }
if (flag[1]) { z q[1]; }
