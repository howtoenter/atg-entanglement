OPENQASM 3.0;
include "stdgates.inc";

// Six ports in cyclic order A B B' C' C D. Labs B and C own primed ports too.
// Resources are one P cluster on A B C D and one B'C' Bell pair.
// Outputs are Bell pairs AB and CD. All entangling gates use ring edges.
qubit[6] q;
bit[2] flag;

h q[0];
h q[2];
h q[4];
cx q[0], q[1];
cx q[2], q[3];
cx q[4], q[5];
cz q[0], q[5];
barrier q;

// Only local gates, one at each of B and C.
cx q[1], q[2];
cz q[4], q[3];
h q[3];
flag[0] = measure q[2];
flag[1] = measure q[3];
if (flag[0]) { z q[4]; }
if (flag[1]) { z q[1]; }
