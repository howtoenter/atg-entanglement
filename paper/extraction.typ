#import "style.typ": *
#show: paper.with([Full-rate extraction from weighted shared indices], "Full-rate extraction from weighted shared indices by exact local maps")

#let diag = $Delta$
#let qp = $bb(Q)$
#let fld = $bb(F)$
#let wt = math.op("wt")
#let vect = math.op("vec")
#let wire = math.op("EPR")
#let entry = $upright(C)$
#let CZ = $T_(-1)$

#front([Full-rate extraction from weighted shared indices by exact local maps],
  [A four-party cluster tensor and the three-copy optimum],
)[
  Can a coefficient coupling two maximally entangled pairs be removed by
  linear maps acting at the four separate parties? We answer the asymptotic
  extraction question in Eto's version 2. The sum rate is two for every
  nonzero rational parameter, including the four-qubit cluster state, even
  without an auxiliary diagonal. For three copies of the cluster tensor the
  maximum product of the two output dimensions is exactly 16. More generally,
  over any field, arbitrary nonzero joint weights on a fixed product of shared
  indices can be erased with a loss of $O(n^(2/3))$ copies out of $n$.
  The construction uses an integer sphere to enforce equality, followed by
  interpolation and reuse of the resulting shared register. A Lean proof
  checks the rational maps and their finite resource count for the binary
  family. The results concern exact tensor restriction, with no guarantee on
  the success probability of physical filters.
]

= Two pairs on four parties

Fix a field $fld$. Write $U <= T$ if separate linear maps at the parties
send $T$ to $U$ exactly. The symbol $⊗$ groups registers of the same party,
including in powers. We do not allow a joint map at distinct parties.
With $a,a',b,b'$ in this order, consider
$
 T_C = sum_(x=0)^(q-1) sum_(y=0)^(m-1)
 C_(x y) e_x ⊗ e_x ⊗ e_y ⊗ e_y, quad
 X_(q,m) = sum_(x,y) e_x ⊗ e_x ⊗ e_y ⊗ e_y .
$
The ranges for $X_(q,m)$ are the same. It is the product of a $q$-dimensional
EPR pair on $a,a'$ and an $m$-dimensional one on $b,b'$. We omit nonzero
normalization factors, which a single party can absorb. For $q=m=2$ abbreviate
$X=X_(2,2)$, take $C_kappa = mat(kappa,1; 1,1)$ and write
$T_kappa=T_(C_kappa)$. Up to basis changes, $CZ$ is a four-qubit cluster state.

#frame[
  *Theorem 1 (binary family).* Over $qp$, for $kappa != 0,1$ and every
  integer $s>=2$, exact local linear maps give
  $ X^(⊗ s^3) <= T_kappa^(⊗ (s^3+7s^2+8s)). $ <pure>
  Consequently the extraction rate $r(kappa)$ of
  #link("https://hexagonmath.org/pdf/2612.04265v2#page=36")[Eto, §7.6],
  equals $2$ for every $kappa != 0$. At $kappa=1$ the tensors already agree.
]

#pagebreak()
== Rate and the finite question

Write $Delta_(S)(L)=sum_(l=1)^L ⨂_(v in S) e_l$ with a trivial factor elsewhere.
It is a common $L$-letter label on $S$. Let $V$ be the full set of parties.
Tensoring with $Delta_(V)(J)$ gives a direct sum of $J$ copies. The rate in
\[E, §7.6\] is
$
 r(kappa) = lim_(eta arrow.r 0^+) sup
 { (log (p q))/n : X_(p,q) <= Delta_(V)(J) ⊗ T_kappa^(⊗ n),
   1<=J<=2^(eta n) } ,
$
where integers $p,q,n>=1$ vary and logarithms are binary. Flattening at $a$
and $b$ gives $p,q<=2^n J$, so $r(kappa)<=2$. In Theorem 1 one can
take $J=1$. Its rates tend to two. Alternately, for each input length $n$
choose the largest $s$ fitting the budget. The unused copies can be evaluated
to a nonzero scalar, and the gap between consecutive budgets is $O(s^2)$.
Thus both target dimensions have logarithm $n-O(n^(2/3))$.

#result[Theorem 2 (three copies)][
  Over either $qp$ or $CC$,
  $ max {p q : X_(p,q) <= T_(-1)^(⊗ 3)} = 16 . $ <three>
  The maximum is attained with $(p,q)=(4,4)$. In particular the pair
  $(4,5)$ asked about in \[E, following Corollary C.6\] is impossible,
  even allowing arbitrary complex local matrices.
]

The restriction in Theorem 2 has no additional input. It is a question about
one block length. For example $log(16)/3=4/3$ is less than
$log(44)/4$, the four-copy lower bound of \[E, Remark C.10\]. There is
no conflict with the limit in Theorem 1. In particular, the limiting rate
does not mean that one cluster tensor can be mapped to two full EPR pairs.

== Relation to arithmetic tensor geometry

There is a short spectral reason to expect the answer. For any logarithmic
spectral price $H$, the first index $x$ is readable at both $a,a'$.
Each block at fixed $x$ is a rank-$m$ matrix on $b,b'$ when all entries
of $C$ are nonzero. Applying the readable-label entropy inequality
\[ATG, Corollary 4.1\] to the uniform distribution gives
$
 H(T_C) >= H(Delta_({a,a'})(q)) + H(Delta_({b,b'})(m)) = H(X_(q,m)).
$
This applies at every spectral point on these parties. It requires no square
placement. Strassen's asymptotic spectral theorem then gives the rate statement
with subexponential direct sums. The same argument by induction applies
to more than two independent labels. This observation uses an existing
inequality, also related to the block estimate in \[Ch, §2.3\].

The next sections give a finite construction and a separate three-copy
argument. Neither proof needs spectral comparison. The integer equation
in the construction is adapted from \[EUC, Proposition 5.2\]. Its equality
cases will be forced by the choice of finite alphabets.

#pagebreak()
= A finite way to share a control

We first treat two readers and one additional party. The two readers hold
the same row index $h$. We need to let a third party learn $h$ coherently
while producing a new, independent index shared by the two readers. The
input to the operation also contains a common label $l$ on all three.
The fourth party will be untouched.

== A sphere and its slices

#result[Lemma 3 (integer labels)][
  Let $D,k,N$ be positive integers with $D>=2$ and put
  $B=1+k(D-1)^2$. If $B N <= D^k$, there is a set $H$ of $N$
  vectors of the same squared length in the integer box
  $cal(B)={0,...,D-1}^k$. For each $h in H$ there is a set
  $V_h subset.eq cal(B)$ of $N$ vectors with $h dot v$ constant
  for $v in V_h$. For these sets,
  $
    g-h+v-w=0 quad <==> quad g=h " and " v=w,
    quad h,g in H, quad v,w in V_h .
  $ <eqcase>
]

#proof[
  Squared lengths in the box take at most $B$ integer values, as do
  dot products with any one of its elements. Choose a sufficiently large
  class each time and trim to size $N$. Taking the dot product of the
  equation with $h$ yields $h dot g=h dot h$. Consequently
  $norm(g-h)^2=0$. These computations are over the integers, regardless
  of the field of the tensors.
]

Fix a numbering $v_(h)(i)$ of $V_h$ for each $h$. The private output
symbol is $i$, so the alphabet is the same for every row. The proof
only requires a common value of $h dot v$ within one row.

#frame[
  *The smallest example used in the checks.* For $D=k=N=2$ take
  $H={(0,1),(1,0)}$, with
  $V_((0,1))={(0,0),(1,0)}$ and $V_((1,0))={(0,0),(0,1)}$.
  In the first row both private letters have second coordinate zero,
  so the equation forces the second coordinate of $g$ to be one.
  The other row works by exchanging the coordinates. This works
  even though the sufficient counting bound $B N<=D^k$ fails here.
]

== Separating the three local factors

#result[Lemma 4 (local maps)][
  Suppose the labels of Lemma 3 exist and the field has at least $4D-3$
  elements. With $L=(4D-3)^k$, there are three arrays $A,A',G$ satisfying
  $
    sum_(l=1)^L A(h,i,l) A'(h,j,l) G(g,l)
       = [h=g] [i=j].
  $ <kernel>
  All entries can be chosen rational over $qp$.
]

#pagebreak()
#proof[
  Write $d=D-1$. For each of $k$ coordinates we need the local
  exponents
  $
    a=d-h+v_(h)(i), quad b=d-v_(h)(j), quad c=g
  $
  to sum to $2d$, where this line denotes scalar coordinates.
  Their sum lies between $0$ and $4d$. On any $4d+1$ distinct
  field elements $z$ there are weights $lambda_z$ with
  $
     sum_z lambda_z z^e = [e=2d] quad (0<=e<=4d).
  $
  Indeed take the coefficient of degree $2d$ in each Lagrange basis
  polynomial, using $0^0=1$. For one coordinate give the three
  sites $lambda_z z^a$, $z^b$ and $z^c$. The full common label $l$
  is the tuple of evaluation points. Multiply the factors within each
  site. The sum over $l$ imposes the vector equation of Lemma 3,
  proving the identity. The only inversion uses differences of
  distinct interpolation nodes.
]

== One exact step

Let $C$ be a matrix with $N$ rows, indexed by $H$, and $m$ columns.
Assume that every entry is nonzero. Write $S={a,a',b}$. The arrays
give the restriction
$
  Delta_(S)(N) ⊗ X_(N,m) <= Delta_(S)(L) ⊗ T_C .
$ <step>
Here and below a displayed input is on the *right*. On basis vectors
use the following maps, linear across all summands.
$
  a &: e_((h,l)) mapsto sum_i A(h,i,l) e_((h,i)), \
  a' &: e_((h,l)) mapsto sum_j A'(h,j,l) e_((h,j)), \
  b &: e_((y,l)) mapsto sum_(g in H) (G(g,l))/(C_(g y)) e_((g,y)), \
  b' &: e_y mapsto e_y .
$
For an output with common row $h$ at the first two parties, the sum
over $l$ gives $[g=h][i=j]$. The remaining weight $C_(h y)/C_(g y)$
is one on these terms. All other output entries vanish. The label $h$
can now be used again at the three sites, independent of the output
pairs.

The same step works for $sum_h e_h ⊗ e_h ⊗ U_h$ where $U_h$ is an
invertible $m times m$ matrix on $b,b'$. At $b$ replace the reciprocal
factor by the matrix $U_g^(-1)$ acting on the first factor of $U_h$.
The identity selects $g=h$, so the remaining matrix is the identity.
This extension requires no simultaneous diagonalization.

#v(8pt)
#image("figures/control.svg",width:100%,alt:"One block receives coupled pairs and a shared label and returns two independent pairs and a smaller shared label for reuse.")
#pagebreak()
= Counting every resource

#result[Proposition 5 (repeated steps)][
  Put $R=ceil(L/N)$. The preceding step gives, for every positive integer $t$,
  $
    X_(N,m)^(⊗ t) ⊗ Delta_(S)(N)
       <= T_C^(⊗ t) ⊗ Delta_(S)(N R^t).
  $ <repeat>
]

#proof[
  Split the common register into one label of size $N$ and $t$ labels
  of size $R$ by a fixed bijection. In the first step the $N$ label
  and a single $R$ label give $N R>=L$ choices. Project onto $L$ of
  them at all three sites. After the step there is again a common
  label of size $N$ independent of the output. Repeat on a fresh
  tensor with a fresh $R$ label. Each site composes its own linear
  maps. This is an exact equality of tensors after every step, so
  internal cancellations do not require a measurement.
]

The initial $N$ label is paid once. An auxiliary full diagonal of the
same size as the total input label would suffice, since a party can
erase a shared index by summing its basis coefficients. Next we pay
for this label with copies of the original tensor.

#result[Proof of Theorem 1][
  Use blocks of $s^2$ binary tensors. The matrix $C=C_kappa^(⊗ s^2)$
  has $N=2^(s^2)$ rows and columns and full support. Set $D=2^s$ and
  $k=s+4$. Since $s+5<=2^(2s)$ for $s>=2$,
  $
    B <= (s+5) 2^(2s) <= 2^(4s) = D^k / N.
  $
  Lemmas 3 and 4 apply. Moreover
  $
    L=(4D-3)^k <= 2^((s+2)(s+4)), quad R <= 2^(6s+8).
  $
  For $t=s$ the initial cost is therefore at most $7s^2+8s$ bits.
  Every additional copy of $T_kappa$ supplies a common binary label
  on $S$. Erase $b'$ by the functional with both entries one.
  At $b$ the two conditional vectors are the rows of $C_kappa$.
  They are linearly independent because $kappa != 1$, so one rational
  linear map sends them to their corresponding basis vectors.

  Supply $7s^2+8s$ copies this way, trimming surplus labels, and apply
  Proposition 5 to the $s^3$ main copies. Evaluate the last common
  label on one basis word and regroup the private pairs. The output
  is $X^(⊗ s^3)$. This also proves the rate assertion by Section 1.1.
  #box[$square.stroked$]
]

The block length above was chosen to make the integers in the Lean
proof small to describe. The Python calculator can use different block
sizes. For example, with $100$ rounds of $10 thin 000$ main copies, its
sufficient budget is $1 thin 060 thin 600$ input copies for $1 thin 000 thin 000$ output
copies of $X$. These are dimension counts. They give no bound on the
runtime of a dense implementation.

#pagebreak()
= More than two independent indices

Let $V$ be a finite set of parties. Fix alphabets $Q_i$ of sizes
$q_i>=2$ and nonempty sets of readers $S_i subset.eq V$ for $1<=i<=l$.
A basis vector at $v$ lists all $x_i$ with $v in S_i$, in a fixed order.
Let $c$ be a function from $product_i Q_i$ to the nonzero elements of
$fld$. Define
$
  Y_c = sum_x c(x) ⨂_(v in V) e_((x_i : v in S_i)),
  quad Y_1 = ⨂_i Delta_(S_i)(q_i).
$
The sets $S_i$ can overlap arbitrarily. The input need not be a product.

#frame[
  *Theorem 6 (erasing nonzero weights).* Over every field and for
  these fixed data, there is a constant $K$ such that for all large $n$,
  $ Y_1^(⊗ floor(n-K n^(2/3))) <= Y_c^(⊗ n) . $ <erase>
  There are no extra input registers shared between parties.
]

Fixing a label with only one reader leaves all remaining weights nonzero.
Such factors in the target can be supplied locally. We therefore assume
each label has at least two readers. The claim concerns attainable
output and does not require an upper bound on the best conversion rate.

== Making one label available everywhere

Consider a label with $r>=2$ readers, $u>=1$ other parties and size
$N$. Keep the old label $h$ at the readers. At each other site output
a guess $g_z$ for $h$. Each reader $j$ additionally outputs a private
letter encoded by $v_j in V_h$. The single vector equation is
$
   sum_(z=1)^u g_z - u h = sum_(j=2)^r v_j - (r-1) v_1 .
$ <multi>
Take $h$ and the $g_z$ in the same integer sphere $H$ as before.
Choose $V_h$ with both $h dot v$ and $norm(v)^2$ constant. This is
possible under $N B^2<=D^k$ by pigeonholing the two integers jointly.

The dot product with $h$ gives $sum_z norm(g_z-h)^2=0$, so every guess
is correct. We now have $sum_(j=2)^r v_j=(r-1)v_1$. Expanding squares
using the common radius gives $sum_(j=2)^r norm(v_j-v_1)^2=0$.
The converse holds for every choice of the common private letter.

For each coordinate the local exponents are $u(D-1-h)+(r-1)v_1$
at the first reader, $D-1-v_j$ at the remaining readers and $g_z$ at
the other sites. Extract the coefficient of degree
$M=(u+r-1)(D-1)$ from their product of monomials. The total degree
is at most $2M$. The field must supply $2M+1$ evaluation nodes to use
this argument directly.

#pagebreak()
== Scalar fields and repeated use

Over a sufficiently large field one shared label of size
$L=(2M+1)^k$ implements the equation by interpolation as in Lemma 4.
For a smaller finite field, take a finite extension of degree $e$ with
at least $2M+1$ elements. One can choose $e=O(1+log M)$. Use a basis
containing $1$ over the original field. The indicator of the vector
equation has values in the original field. Apply the coefficient
functional of the first basis vector to its expression as a sum of $L$
products over the extension. Expanding each local factor in the basis
gives at most $L e^abs(V)$ products of local functions over the original
field. The projected product of basis elements in each term is a scalar
absorbed at one party. Thus one may replace $L$ by this larger bound
without extending any physical register's scalar field.

Take $s^2$ input copies as one block. For label $i$ use
$N_i=q_i^(s^2)$, $D_i=q_i^s$ and $k=s+8$. For $s>=2$ we have
$s+9<=2^(2s)$, hence
$
   B_i^2 <= (s+9)^2 D_i^4 <= q_i^(8s) = D_i^k/N_i .
$
The length $L_i$ just obtained satisfies $log L_i <= log N_i + O(s)$,
also with the extension factor. If a label already has all parties as
readers, keep it unchanged without a separate operation.

Apply the operations simultaneously to the proper reader sets.
All original labels are now available at every party. At one party
multiply by the inverse of the joint weight on the entire block. This is
possible exactly where the full-support hypothesis is used. The private
letters give the unweighted target labels, and the original letters from
the proper reader sets give back a common label of size
$N_* = product_(i:S_i != V) N_i$. The already global labels serve as
their own target factors. The required input common label has size
$L_* = product_(i:S_i != V) L_i$.

As in Proposition 5 one needs a common label of size at most
$
  N_* ceil(L_* / N_*)^s = 2^(O(s^2))
$
for $s$ successive blocks. It suffices to produce $O(s^2)$ shared bits.
When there are no proper reader sets, the scalar correction at one party
already suffices.

== Paying for the common label

Construct an undirected graph on the parties. Join readers of a common
label. Also connect the readers of two distinct labels $i,j$ if some
two-by-two minor in those coordinates of $c$, with all other coordinates
fixed, is nonzero. The next argument applies to each connected component
separately.

#pagebreak()
For labels in distinct components, every such minor vanishes. The ratio
of the weights when just one letter changes is therefore independent
of any letter outside its component, since no denominator vanishes.
Choose a reference word and change one letter at a time. The resulting
telescoping product shows that the weight, up to a scalar, factors over
the components. Thus the original tensor already factors over them.

Every edge permits a restriction to a binary pair from one input copy.
For two readers of the same label, fix all other coordinates, retain
two values and sum out the extra copies of the label. The two nonzero
weights can be removed at one end. For an edge from a nonzero minor
between two disjoint reader sets, select that minor, erase extra readers
and invert the resulting matrix at one endpoint. Overlapping reader sets
are already connected, so such additional edges need not be included.

One copy per edge of a spanning tree supplies a common binary label:
at each vertex retain equality of all incident bits and keep their
common value. An isolated vertex requires no shared resource. Applying
this independently in each component and trimming surplus labels
pays for the whole construction from $s^3+O(s^2)$ original copies.
Choose a fixed integer constant bounding the overhead and round $s$
down as in Section 1.1. This proves Theorem 6. #box[$square.stroked$]

#frame[
  *Why the hypothesis matters.* With two binary pairs, choose a
  coefficient matrix supported only at $(0,0)$ and $(1,1)$, with
  entries one. The input is then one common four-party bit. Across
  $a b | a' b'$ its rank is two, whereas the target has rank four.
  Exact extraction of unweighted outputs is limited to half a copy
  per input. This example prevents dropping the support assumption
  in the general theorem.
]

== Scope of the construction

Theorem 6 uses arbitrary linear maps. Even over the complex numbers,
an exact nonzero output of such maps gives no numerical probability until
their operator norms have been controlled. In the companion note
#link("https://github.com/howtoenter/atg-entanglement/blob/main/paper/locc.pdf")[on the four-party probability trade-off] the sphere
construction is implemented by partial Fourier matrices. In the cluster
case, the resulting success exponent at full asymptotic rate is one bit
per input copy, which is optimal. The rational maps above do not need
those Fourier matrices.

For a two-pair tensor $T_C$, the rank across $a b | a' b'$ equals
the number of nonzero coefficients $C_(x y)$. In particular, in this
case full support is both necessary and sufficient for recovering the
entire pair of alphabets at unit asymptotic rate.

#pagebreak()
= What three copies can do

Complementing both binary letters gives the order-two Walsh matrix in
place of $C_(-1)$. For three copies the matrix is $H_(x y)=(-1)^(x dot y)$
with $x,y in {0,1}^3$. Use integers $0,...,7$ for these words, with the
same bit convention for rows and columns. All further claims in this
section are over $qp$ or $CC$.

== A rational restriction to two pairs of dimension four

Let $P,Q$ be the following matrices with columns in integer order.
$
  P=mat(
   1,0,0,0,0,0,0,0;
   0,1,0,0,0,0,0,0;
   0,0,1/2,0,1,0,-1/2,0;
   0,0,0,2,0,1,0,-2
  ),
$
$
  Q=mat(
   1,0,0,0,0,0,0,0;
   0,0,1,0,0,0,0,0;
   0,1/3,0,0,1,0,0,-1/3;
   0,0,0,3,0,-3,1,0
  ).
$
Multiplication gives $P H Q^top = J_(4,4)$, the all-ones matrix.
Each column of either matrix has one nonzero entry. Use $P$ at $a$
and its zero-one support matrix at $a'$. Similarly use $Q$ and its
support matrix at $b,b'$. The two outputs on each pair agree,
with the above product as their coefficients. This gives $X_(4,4)$.

== Why arbitrary local matrices reduce to groups at equality

#result[Lemma 7 (rigidity at the rank bound)][
  If $C$ is invertible of order $N$ and $X_(p,q) <= T_C$, then
  $p+q<=N+1$ as in \[E, Proposition C.3\]. If equality holds, there
  are $p times N$ and $q times N$ matrices $P,Q$ with pairwise
  disjoint nonempty row supports within each matrix, satisfying
  $P C Q^top=J_(p,q)$. Unused columns are allowed.
]

#proof[
  Under arbitrary local maps the two copies of $e_x$ on the left
  become a matrix $M_x$ of rank at most one, and those of $e_y$ on
  the right a matrix $N_y$ of rank at most one. Collect their
  vectorizations as columns of $U,W$. Then
  $
     U C W^top = vect(I_p) vect(I_q)^top .
  $
  Expressing $I_p$ in a basis of columns of $U$ requires at least $p$
  rank-one terms. Similarly $rank W>=q$. Restricting $U C$ to the
  image of $W^top$ gives rank at least $rank U+rank W-N$.
  This proves the bound and forces both lower ranks at equality.

  #pagebreak()
  Choose a basis of $p$ columns from $U$, giving
  $I_p=sum_i c_i u_i v_i^top$. Each coefficient is nonzero and both
  lists of vectors are bases. Separate invertible maps on the two
  factors can send $u_i$ to $e_i$ and $v_i$ to $c_i^(-1)e_i$.
  Their joint action preserves $I_p$ and sends the column space into
  the diagonal matrices. A diagonal matrix of rank at most one has
  at most one nonzero entry. Reading off the diagonals gives $P$.
  The same argument on the other side gives $Q$, and the surviving
  coordinates of the product give the asserted identity.
]

Call the supports of the rows of $P$ row groups and those of $Q$
column groups. We refer to a support of size one as a singleton.
The count of groups is a count of output dimensions, independent
of their weights.

== Excluding four by five

The following argument works for any real Hadamard matrix of order $2p$
for $p>=3$, with $p$ row groups and $p+1$ column groups. These group
counts attain equality in Lemma 7. At least two column groups are
singletons. Change signs of the rows of the Hadamard matrix to make
the first selected column all ones and absorb the changes in $P$.
The second selected column is a sign vector $sigma$ with exactly $p$
entries of each sign. The identity with $J$ implies that each row
group has a common nonzero sum of weights and a common nonzero signed
sum against $sigma$. Rescale all of $P$ and inversely rescale $Q$ to
make the first sum one. Call the second sum $beta$.

If $beta != plus.minus 1$, each row group needs at least one index
of each sign. Hence each has exactly one of each. The corresponding
weights are $(1+beta)/2$ and $(1-beta)/2$. The sum of all rows of
$P$ therefore lies in the span of the two selected columns,
viewed as row vectors. It pairs to zero with all other columns,
contradicting the required column sums $p$ of $J$.

If $beta=plus.minus 1$ we can flip the second column and its weight
to arrange $beta=1$. Each row group requires one positive-sign index,
so exactly one is used in each. The negative-sign weights within
a group sum to zero, so if present they need at least two indices.
At least $ceil(p/2)>=2$ row groups are singletons.

Take two such rows. Make the first all ones by column sign changes.
The second has $p$ of each sign. As before, each column group has
the same nonzero total and the same signed total. At least one sign
class has nonzero prescribed weight in every group. That class has
only $p$ indices for $p+1$ disjoint groups, a contradiction.
This excludes $(4,5)$.

#pagebreak()
== An affine fact about the cube

#result[Lemma 8][
  The affine spans of three pairwise disjoint, nonempty subsets of
  $ {-1,1}^3$ have no common point in $CC^3$ with all coordinates
  nonzero.
]

#proof[
  We use two elementary facts about the cube. A line contains at most
  two vertices, since any nonconstant coordinate on the line determines
  its parameter. A plane through three vertices is a face, a diagonal
  plane $z_i=plus.minus z_j$, or a plane $a dot z=1$ with
  $a in {-1,1}^3$. Indeed, by reflecting coordinates put one vertex
  at $(1,1,1)$. After scaling, the two edge differences from it are
  zero-one vectors, so a cross product has coordinates in
  $ {-1,0,1}$. With two nonzero coefficients only a diagonal can
  contain three vertices. With three, a right side of absolute value
  three gives only one vertex. The planes of the last type contain
  exactly the three neighbours of $a$.

  Suppose $z$ is a common point with no zero coordinate. If $z$ is
  one of the vertices of a group, shrink that group to the singleton
  $ {z}$. Each other group has at least three vertices, and one has
  exactly three. Its plane contains four vertices including $z$,
  so it is a face or a diagonal. The four remaining vertices lie
  in the opposite face or the other diagonal plane. Neither contains
  $z$. This rules out singleton groups and also allows us to assume
  that $z$ is never an endpoint used in a pair.

  Two disjoint pairs cannot both span $z$. On the line of one pair
  the constant coordinates are signs and the other coordinates are
  $plus.minus t$ for a common parameter $t$ different from $0,1,-1$.
  Hence $z$ determines exactly which coordinates vary. Their relative
  signs determine the two endpoints up to interchanging them. There
  cannot be two different pairs.

  Only the group sizes $2,3,3$ remain. The plane of either triple
  cannot contain an endpoint of the pair. Otherwise it also contains
  the other endpoint since $z$ lies on the line, giving five vertices.
  A face omitting both endpoints misses the line. For a diagonal
  plane omitting both endpoints, its defining linear form takes
  values $plus.minus 2$ there, so it either misses the line or meets
  it at the midpoint, which has a zero coordinate.

  Both triples must therefore be neighbour sets of cube vertices.
  Centres at distance two in the cube graph have common neighbours,
  and identical centres give identical triples. Opposite centres give
  incompatible equations. The remaining centres differ in just one
  coordinate. Subtracting their plane equations forces that coordinate
  of $z$ to vanish. No positivity of the affine coefficients was used.
]

#pagebreak()
== Excluding three by six

Six column groups in eight positions include at least four singletons.
Translate the column indices by one selected index. This only multiplies
each Walsh row by a sign, which can be absorbed in $P$. Denote the four
selected indices by $0,y_1,y_2,y_3$. Rescale so that every row group
has sum one. Each of the three sign columns $chi_(y_j)(x)=(-1)^(x dot y_j)$
then has a prescribed nonzero weighted sum $z_j$ on every row group,
by the singleton columns of $Q$.

If the three nonzero words are linearly dependent over the binary
field, they and zero form a plane. The four characters on this plane
determine the projection of the row weights to the four fibres of its
dual map. Explicitly, choose a basis $y_1,y_2$ of the plane and use
$x mapsto (x dot y_1,x dot y_2)$. The four sums are the invertible
order-four Walsh transform of the aggregate weights on these fibres.
All three row groups must have the same aggregate weights. At least
one fibre then has nonzero aggregate in every group, although each
fibre has just two indices. This contradicts disjointness.

Otherwise the map
$
   x mapsto (chi_(y_1)(x),chi_(y_2)(x),chi_(y_3)(x))
$
is a bijection onto the sign cube. The three disjoint row groups have
a common point $z$ of their affine spans, with all coordinates nonzero.
This contradicts Lemma 8.

After interchanging the pairs if needed, the only positive integer
pairs with $p+q<=9$ and $p q>16$ were $(3,6)$ and $(4,5)$.
This completes the proof of Theorem 2. #box[$square.stroked$]

#frame[
  *A reproducible independent check of Lemma 8.* Place each unused
  vertex into any of the three groups. This only enlarges the affine
  spans, so one need only examine the 966 partitions into three
  nonempty unlabelled groups. For each partition write eight scalar
  weights and the three coordinates of a common point as unknowns.
  Require each group to have weight one and weighted vector sum $z$.
  Exact rational row reduction finds 936 inconsistent systems.
  Each of the remaining 30 forces a zero coordinate. Every row
  operation remains valid over $CC$. This check is independent of the
  plane classification. The short proof above needs no enumeration.
]

#pagebreak()
= Verification and sources

The text and code were generated by an AI assistant. No independent
human review or exhaustive priority search is claimed. The finite proofs
above can be checked without assuming the correctness of any recent
spectral preprint.

#result[Formal calculation][
  #raw("formal/Extraction.lean") uses Lean 4.28.0 and Mathlib v4.28.0.
  The statements use sums of matrix entries over the rationals. The
  theorem #raw("kernel") proves the local identity including existence
  of both codebooks and of the interpolation coefficients.
  #raw("prepend") composes the linear maps, and #raw("repeat_blocks")
  proves the iteration by induction. #raw("binary_extraction") and
  #raw("bit_counts") give the assisted transformation and its dimensions.
  Finally #raw("pure_binary") substitutes the extra copies for the
  shared input using the inverse of $C_kappa$. These theorems report
  only the standard axioms of propositional extensionality, classical
  choice and quotient soundness.
]

The Lean statements give the coefficient identities in the indicated
bases. The interpretation as tensor restriction, the limit, the general
field and many-reader version, Theorem 2 and the literature comparison
are in prose. The file #raw("verification/exact.py") checks the rational
maps on finite examples, including two composed steps without assuming
agreement on the intermediate labels, and the cube calculation.
#raw("extraction.py") supplies a small downloadable example of the
maps and an integer resource calculator.

== References

#result[\[E\]][
  Tokuhiro Eto.
  #link("https://hexagonmath.org/pdf/2612.04265v2")[*The Integers We Thought We Knew. Arithmetic Tensor Geometry through the Proofs of Alpöge and OpenAI.*]
  Hexagon 2612.04265v2, 20 December 2026. See §§7.6, C.2–C.4,
  especially the paragraph after Corollary C.6 and Proposition C.11.
  Theorem 7.8 concerns prices on a square. Its conclusion alone does
  not give the four-party restriction.
]
#result[\[ATG\]][
  OpenAI. #link("https://github.com/openai/math/tree/main/preprints/Arithmetic-tensor-geometry-December-11-2026")[*Arithmetic tensor geometry.*]
  Release of 11 December 2026, Corollary 4.1.
]
#result[\[EUC\]][
  OpenAI. #link("https://github.com/openai/math/tree/main/preprints/Euclidean-geometry-in-the-asymptotic-spectrum-of-tensors-November-24-2026")[*Euclidean geometry in the asymptotic spectrum of tensors.*]
  Release of 24 November 2026, Proposition 5.2.
]
#result[\[Ch\]][
  Giulio Chessa.
  #link("https://hexagonmath.org/2612.04680v1")[*Hidden permutations and free copies in the asymptotic spectrum of tensors.*]
  Hexagon 2612.04680v1, 20 December 2026, §2.3.
]
#result[\[S\]][
  Volker Strassen.
  #link("https://doi.org/10.1515/crll.1988.384.102")[*The asymptotic spectrum of tensors.*]
  J. Reine Angew. Math. 384 (1988), 102–152. For the convention with
  rational tensor powers see also \[E, Theorem 2.10\].
]
