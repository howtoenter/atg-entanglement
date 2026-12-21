OPENQASM 3.0;
include "stdgates.inc";

// Input batches: 1, complete orders: 1
// At most 5 elementary inputs per group
// Expected output pairs, in the logical frame after all corrections.
// Bell AB a[0] b[0]
// Bell CD c[0] d[0]
// Bell AB a[1] b[1]
// Bell CD c[1] d[1]
// Bell AC a[2] c[2]

qubit[3] a;
qubit[4] b;
qubit[3] c;
qubit[4] d;
bit[4] flag;

// Sources and prior Bell stock
// bridge ABCD -> ABCD
h a[0];
cx a[0], b[0];
h c[0];
cx c[0], d[0];
cz a[0], c[0];
h a[1];
cx a[1], b[1];
h c[1];
cx c[1], d[1];
cz a[1], c[1];
h b[2];
cx b[2], d[2];
h a[2];
cx a[2], d[3];
h b[3];
cx b[3], c[2];
barrier a, b, c, d;

// Only local quantum gates from here on
// bridge ABCD -> ABCD
cz b[2], b[1];
cz d[2], d[0];
cx b[0], b[3];
cx b[2], b[3];
cx d[1], d[3];
cx d[2], d[3];
h b[2];
h d[2];
cz a[1], a[2];
cz c[0], c[2];
cx a[0], a[2];
cx c[1], c[2];

// Local measurements
flag[0] = measure b[2];
flag[1] = measure d[2];
flag[2] = measure d[3];
flag[3] = measure b[3];

// Broadcast all flags once, then update local frames
if (flag[0]) { z a[0]; }
if (flag[1]) { z a[0]; }
if (flag[3]) { z c[0]; }
if (flag[2]) { z a[1]; }
if (flag[0]) { z c[1]; }
if (flag[1]) { z c[1]; }
if (flag[2]) { x a[2]; }
if (flag[3]) { x a[2]; }
if (flag[0]) { z a[2]; }
if (flag[1]) { z a[2]; }
