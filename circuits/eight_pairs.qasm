OPENQASM 3.0;
include "stdgates.inc";

// Number of input and output batches: 1
// Expected output pairs, in the logical frame after all corrections.
// Bell AB a[0] b[0]
// Bell CD c[0] d[0]
// Bell AB a[1] b[1]
// Bell CD c[1] d[1]
// Bell AC a[2] c[2]
// Bell BD b[2] d[2]
// Bell AC a[3] c[3]
// Bell BD b[3] d[3]

qubit[5] a;
qubit[5] b;
qubit[5] c;
qubit[5] d;
bit[4] flag;

// Sources and prior Bell stock
// eight ABCD -> ABCD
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
h a[2];
cx a[2], c[2];
h b[2];
cx b[2], d[2];
cz a[2], b[2];
h a[3];
cx a[3], c[3];
h b[3];
cx b[3], d[3];
cz a[3], b[3];
h a[4];
cx a[4], d[4];
h b[4];
cx b[4], c[4];
cz a[4], b[4];
barrier a, b, c, d;

// Only local quantum gates from here on
// eight ABCD -> ABCD
cz a[0], a[4];
cz d[1], d[4];
cz a[2], a[4];
cz d[3], d[4];
cz c[0], c[4];
cz b[1], b[4];
cz b[2], b[4];
cz c[3], c[4];
cz a[0], a[1];
cz b[0], b[2];
cz a[0], a[3];
cz c[1], c[0];
cz d[1], d[2];
cz c[1], c[3];
cz c[2], c[0];
cz a[2], a[1];
cz a[2], a[3];
cz d[3], d[0];
cz b[3], b[1];
cz b[3], b[2];
h a[4];
h d[4];
h b[4];
h c[4];

// Local measurements
flag[0] = measure a[4];
flag[1] = measure d[4];
flag[2] = measure b[4];
flag[3] = measure c[4];

// Broadcast all flags once, then update local frames
if (flag[2]) { z a[0]; }
if (flag[3]) { z a[0]; }
if (flag[0]) { z c[0]; }
if (flag[1]) { z c[0]; }
if (flag[0]) { z a[1]; }
if (flag[1]) { z a[1]; }
if (flag[2]) { z c[1]; }
if (flag[3]) { z c[1]; }
if (flag[2]) { z a[2]; }
if (flag[3]) { z a[2]; }
if (flag[0]) { z b[2]; }
if (flag[1]) { z b[2]; }
if (flag[0]) { z a[3]; }
if (flag[1]) { z a[3]; }
if (flag[2]) { z b[3]; }
if (flag[3]) { z b[3]; }
