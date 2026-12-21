OPENQASM 3.0;
include "stdgates.inc";

// Three different assignments of a four-qubit cluster to A,B,C,D.
// After the barrier all quantum gates are local to one laboratory.
// Every outcome gives Bell pairs AB, CD, AC, BD and BC after correction.
// The unused edge AD carries the two measured bits.
qubit[3] a;
qubit[3] b;
qubit[3] c;
qubit[3] d;
bit[2] flag;

// x0 on AB, y0 on CD
h a[0];
h c[0];
cx a[0], b[0];
cx c[0], d[0];
cz a[0], c[0];

// x1 on AC, y1 on BD
h a[1];
h b[1];
cx a[1], c[1];
cx b[1], d[1];
cz a[1], b[1];

// x2 on AD, y2 on BC
h a[2];
h b[2];
cx a[2], d[2];
cx b[2], c[2];
cz a[2], b[2];
barrier a, b, c, d;

// A computes t = x0 + x1 + x2 modulo 2. D erases its copy of x2.
cx a[0], a[2];
cx a[1], a[2];

// Every x_j and y_i with i != j meet at a lab.
cz b[0], b[1];
cz b[0], b[2];
cz c[1], c[0];
cz c[1], c[2];
cz d[2], d[0];
cz d[2], d[1];
h d[2];

flag[0] = measure a[2];
flag[1] = measure d[2];
if (flag[0]) {
  z c[0];
  z b[1];
  z b[2];
}
if (flag[1]) {
  z a[0];
  z a[1];
}
