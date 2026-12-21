#import "style.typ": *
#show: paper.with([Simultaneous EPR extraction under LOCC], "Simultaneous EPR extraction under LOCC from four-party states")
#let CL = $cal(L)$
#let gam = $Gamma$
#let uu = $Psi$
#let xx = $Phi$
#let sep = math.op("SEP")
#let locc = math.op("LOCC")
#let op = math.op("op")
#let diag = math.op("diag")
#let EPR = math.op("EPR")
#let spanop = math.op("span")
#let ip(x,y) = $⟨ #x,#y ⟩$
#let ket(x) = $|#x ⟩$

#front([Simultaneous EPR extraction under LOCC from four-party states],
  [Success probability, fidelity and the dual Schur multiplier norm],
)[
  We determine the trade-off between output rates, success probability
  and conditional fidelity for extracting two specified EPR pairs from
  a four-party state defined by a complex Hadamard matrix. In units of
  the local alphabet, the optimal sum rate for exact outputs with
  success exponent $gamma$ is $min(2,1+gamma)$. The converse holds for
  separable operations. A construction with partial Fourier matrices
  attains it under local operations and classical communication.
  We determine the cost of limiting messages in each direction. For
  three cluster states, four Bell pairs are obtainable with probability
  $1/4$, optimal with at most one-way communication across the links.
  For a general coefficient matrix we give a semidefinite formula for
  the asymptotic decay of the optimal fidelity at full local dimensions.
  Two examples with identical Schmidt spectra on every cut have different
  decay rates. We give finite-copy variational formulas and prove
  a strict constant loss on all powers of a rank-two example.
  Finally, we show that even the values on all shared labels
  and the scalar exponent together do not determine a point of the
  asymptotic LOCC spectrum.
]

= Two prescribed links

Four parties $A,A',B,B'$ share the unit vector
$
   uu(C) = sum_(x=1)^q sum_(y=1)^m C_(x y) |x ⟩ |x ⟩ |y ⟩ |y ⟩ ,
   quad norm(C)_"F" = 1 .
$
We seek a normalized maximally entangled state of dimension $p$ on
$A,A'$ and another of dimension $r$ on $B,B'$, simultaneously. Denote
their product by
$
   xx_(p,r) = 1/sqrt(p r) sum_(i=1)^p sum_(j=1)^r |i ⟩ |i ⟩ |j ⟩ |j ⟩ .
$
The parties can operate collectively on registers within their own labs.
They have no initial shared resource besides the specified input.
For a successful operation with subnormalized output $rho$, put
$P=tr rho$ and $F=⟨ xx_(p,r) | rho | xx_(p,r) ⟩ slash P$
for $P>0$. Fidelity here is squared. We use $P F=0$ if $P=0$.

#frame[
  *Example.* For a four-qubit cluster state, $n$ copies and a total of
  $l$ requested Bell pairs on the two links, we prove
  $ P F <= min(1,2^(n-l)). $ <cluster>
  Time sharing makes the deterministic fidelity bound exact.
  With postselection, $2n-o(n)$ perfect pairs are possible at success
  probability $2^(-n-o(n))$. No protocol at that rate can remove
  the leading exponential loss.
]

#pagebreak()
== Rates for complex Hadamard matrices

Let $W$ be a $d times d$ complex Hadamard matrix. Its entries have
modulus one and $W W^dagger = d I$, with $d>=2$. Use
$psi_W=uu(W/d)$ as the source and count rates in base $d$. A two-by-two
Walsh matrix gives the cluster state up to local bases. Indeed,
a controlled sign between one endpoint of each Bell pair gives these
coefficients, and applying Hadamards at the other endpoints gives
the path graph state.

#result[Theorem 1 (complete trade-off)][
  From $n$ copies of $psi_W$, any trace-nonincreasing separable
  operation with target $xx_(p,r)$ satisfies
  $
     P F <= d^n/(p r), quad
     F <= min(1,d^n/p,d^n/r,d^(2n)/(p r)).
  $ <hadbound>
  For $p=d^u,r=d^v$ with nonnegative integer $u,v$, the optimal
  deterministic fidelity under LOCC is $min(1,d^(n-u-v))$.

  Let $a,b,gamma>=0$. Suppose
  $log_d p_n=n a+o(n)$, $log_d r_n=n b+o(n)$
  and $limsup_n (-log_d P_n)/n <= gamma$. The rates allowing
  exact output throughout are precisely
  #frame[$ a<=1, quad b<=1, quad a+b<=1+gamma . $ <region>]
  This region is unchanged under the weaker requirement
  $-log_d F_n=o(n)$. More generally the smallest attainable
  limiting fidelity exponent for desired rates $a,b$ is
  $
     max(0,a-1,b-1,a+b-2,a+b-1-gamma).
  $ <trade>
  The expression lower bounds the liminf of $-log_d F_n slash n$
  for every such sequence. It is attained as a limit by LOCC.
  The exact-output region uses freely chosen sequences at the stated
  rates, so sublinear losses of output symbols are allowed.
]

Local operations and classical communication (LOCC) produce operations
with product Kraus operators upon refining transcripts. For the converse
we allow any collection of product operators $K_l$ satisfying
$sum_l K_l^dagger K_l <= I$. This includes discarding local environments
by taking further Kraus indices. The estimates extend to limits of these
operations by continuity of $P$ and $P F$.

== What is being optimized

The two output links are fixed in advance. The task differs from extracting
one pair of parties' choosing, and from making a common four-party label.
For instance, measuring one row symbol and broadcasting the result leaves
a correctable maximally entangled state on the column pair. This can
saturate the capacity of one link. It does not test the competition
between both links.

#pagebreak()
= Converse and deterministic output

For a branch $K_l=A_l⊗A'_l⊗B_l⊗B'_l$ define the two arrays
$
   u_(l x) = sum_i (A_l)_(i x) (A'_l)_(i x), quad
   v_(l y) = sum_j (B_l)_(j y) (B'_l)_(j y).
$
There is no conjugation in these two definitions. The target has real
coefficients. For a general coefficient matrix $C$ the contribution
of this branch to $P F$ is
$
  1/(p r) abs(sum_(x,y) C_(x y) u_(l x) v_(l y))^2 .
$ <amplitude>
By Cauchy–Schwarz,
$abs(u_(l x)) <= norm(A_l e_x) norm(A'_l e_x)$, and similarly on the
right. Evaluating the Kraus inequality on $|x x y y⟩$ gives
$
  sum_l abs(u_(l x))^2 abs(v_(l y))^2 <= 1 quad "for every" x,y .
$ <columns>

For $n$ copies, group the letters into words and set $N=d^n$.
Then $C=W^(⊗ n)/N$ has operator norm $1/sqrt(N)$. Summing the
amplitude bound gives
$
   P F <= 1/(p r N) sum_(x,y) sum_l abs(u_(l x))^2 abs(v_(l y))^2
     <= N/(p r) .
$
Here orthogonality of the rows of the coefficient matrix controls the
coherent sum within a branch. The trace bound controls the sum across
branches. In particular, a count of the number of accepted records
does not enter.

Across a singleton cut the input Schmidt rank is $N$, and across
$A B | A' B'$ it is $N^2$. Every pure record still obeys these rank
bounds. Overlap squared of a normalized rank-$k$ vector with a maximally
entangled state of rank $l$ across the same cut is at most $k/l$.
Indeed project the latter onto the former's local support and take
its squared norm. The target ranks on the three cuts are $p,r,p r$.
Averaging over accepted records proves the remaining inequalities.

== Exact finite deterministic fidelity

Measure $B$ in the standard basis. Conditional on its outcome, the state
on $A,A'$ has equal-modulus coefficients on the diagonal. A phase correction
gives a perfect pair of local dimension $d$. The other link can be chosen
by interchanging the roles. Allocate $min(n,u+v)$ input copies to the
two links, never allocating more than requested. If short, embed each
obtained state into the first coordinates of its target. The product of
the two dimension ratios is the resulting squared fidelity. It is
$min(1,d^(n-u-v))$, saturating the converse with $P=1$.

#pagebreak()
= A protocol attaining the exponent

The nontrivial endpoint is one output symbol per link per input, with
success exponent one. We give a finite construction. It adapts a
label-copying argument from arithmetic tensor geometry
\[EUC, Proposition 5.2\], using a sphere as in the
#link("https://github.com/howtoenter/atg-entanglement/blob/main/paper/extraction.pdf")[companion algebraic note]. Here operator norms
must be controlled, and we use normalized Fourier rows.

#result[Proposition 2 (endpoint)][
  For each integer $s>=2$, there is an LOCC protocol taking
  $s^3+6s^2+4s$ copies of $psi_W$ to $xx_(d,d)^(⊗ s^3)$ exactly
  on success. Its success probability is
  $ d^(-s^3-10s^2-8s) . $ <endpoint>
]

== A shared register from the input

Use the normalized state
$G_L=L^(-1/2) sum_(l=1)^L |l l l⟩$ on $A,A',B$.
One $psi_W$ deterministically supplies $G_d$. Party $B'$ measures
in a Fourier basis and sends the outcome to $B$. Party $B$ removes
the resulting known phases from the basis $|y⟩$. Conditional on
the row $x$ the normalized states at $B$ now have coefficients
$W_(x y)/sqrt(d)$ indexed by $y$. These $d$ states are orthonormal.
A unitary sends them to $|x⟩$ coherently. Shared registers of dimensions
$d^j$ are obtained by grouping $j$ such copies.

== Finite sets of labels

Put
$
 k=s+4, quad D=d^s, quad N=d^(s^2), quad
 M=d D, quad L=M^k=d^(s^2+5s+4) .
$
A block of $s^2$ copies has matrix $U/N$ with $U=W^(⊗ s^2)$ a
complex Hadamard matrix of order $N$. In the integer box
$ {0,...,D-1}^k$ choose a set $H$ of size $N$ on a common sphere
centred at zero. For each $h in H$ choose an ordered list $V_h$
of $N$ distinct vectors $v_(h)(i)$ from the box on a common level
set of $h dot v$. Both choices are possible by the pigeonhole
principle. Each statistic takes at most
$
  1+k(D-1)^2 <= (s+5)D^2 <= D^4 = D^k/N
$
values, since $s>=2$ and $d>=2$. Relabel the rows of $U$ by $H$.

For $g,h in H$ and $v,w in V_h$, the condition
$g-h+v-w = 0 mod M$ holds precisely when $g=h$ and $v=w$.
Each coordinate on the left has magnitude at most $2(D-1)<M$.
Thus equality holds over the integers. Dotting with $h$ gives
$h dot g=norm(h)^2$, so $norm(g-h)=0$ by equality of radii.

#pagebreak()
== The three local filters

Index the common label by $l in (ZZ slash M ZZ)^k$, and write
$chi_(z)(l)=exp(2 pi upright(i) z dot l / M)$, using $upright(i)$
for the imaginary unit. On the block and $G_L$, let the success
matrices be
$
 A &: |h,l⟩ mapsto 1/sqrt(L) sum_i chi_(v_(h)(i)-h)(l) |h,i⟩ , \
 A' &: |h,l⟩ mapsto 1/sqrt(L) sum_j chi_(-v_(h)(j))(l) |h,j⟩ , \
 B &: |y,l⟩ mapsto 1/sqrt(L) sum_(g in H) overline(U_(g y)) chi_(g)(l) |g,y⟩ .
$ <filters>
Party $B'$ does nothing. For a fixed $h$, distinct private letters give
distinct Fourier rows at each of $A,A'$. Different $h$ have disjoint
inputs. The same check at $B$ uses fixed $y$ and distinct $g$, with
unit-modulus row factors. All three matrices thus have orthonormal rows.
Each is a contraction and is one branch of a local measurement, completed
for instance with the square root of the complementary positive operator.

Broadcast success or failure. When all three succeed, an output coefficient
on $|h,i⟩ |h,j⟩ |g,y⟩ |y⟩$ equals
$
  (U_(h y) overline(U_(g y))) / (N L^2)
     sum_l chi_(g-h+v_(h)(i)-v_(h)(j))(l)
  = ([h=g][i=j]) / (N L) .
$ <output>
In the denominator $N$ comes from the normalized input block and $L^2$
from the three filters and the shared register. The character sum gives
$L$ on the allowed labels. The phase product equals one there.

There are exactly $N^3$ surviving coordinates. The squared norm is
therefore $N/L^2$. After normalization the output is
$G_N ⊗ xx_(N,N)$ with the indicated registers regrouped. Although the
private code depends on $h$, the output letter $i$ is its position in
the list and remains independent of $h$.

== Reusing the shared register

Initially allocate $s^2$ input copies to $G_N$. Each of $s$ rounds
requires $5s+4$ fresh copies for $G_(L/N)$ and $s^2$ fresh copies
for the main block. Combine the two shared registers into $G_L$ by
a basis permutation at the three parties. On success the normalized
$G_N$ is returned in a product with the pairs already obtained, so
the conditional probability of the next success remains $N/L^2$.
Discard the final shared state. The total cost is
$s^2+s(5s+4)+s^3$, and
$
  (N/L^2)^s = d^(-s^3-10s^2-8s) .
$
This proves Proposition 2. #box[$square.stroked$]

#pagebreak()
== Rate interpolation and fidelity loss

For any large block length $n$ take the largest $s$ whose input cost
in Proposition 2 fits within $n$. Consecutive costs differ by $O(s^2)$,
so $s^3=n-O(n^(2/3))$. Discard the remaining inputs.
This achieves rates $(1,1)$ and exponent one. The other three corners
$(0,0),(1,0),(0,1)$ are deterministic. If $a,b<=1$ and $a+b>=1$,
allocate fractions
$
   a+b-1, quad 1-b, quad 1-a
$
to $(1,1),(1,0),(0,1)$, respectively. The required exponent is
$a+b-1$. For $a+b<=1$ time sharing uses only deterministic corners.
Rounding down the subblock lengths leaves the rates unchanged.

To see the fidelity claim, set $a_0=min(a,1)$ and $b_0=min(b,1)$.
Choose feasible subrates $a'<=a_0$, $b'<=b_0$ maximizing their sum.
That sum is $min(a_0+b_0,1+gamma)$. The exact protocol supplies
$d^(n a'+o(n))$ and $d^(n b'+o(n))$ dimensions, with rounding
down as above. Pad each to the desired dimensions, so the squared
fidelity is the product of the dimension ratios. Its exponent is
$
  a+b-min(a_0+b_0,1+gamma)
   = max(0,a-1,b-1,a+b-2,a+b-1-gamma).
$
For any prescribed integer dimensions of the given rates one may trim
at sublinear cost before padding. A larger maximally entangled state
can be reduced deterministically to a smaller one by a uniform local
measurement on subsets of the desired size, followed by relabelling.
The inequalities in Section 2 give the reverse bound. This finishes
the proof of Theorem 1. #box[$square.stroked$]

#frame[
  *Reading the exponent.* Request $0.8$ pairs per link per four-qubit
  cluster state, in the limit. Perfect pairs cost an exponent of $0.6$.
  With an allowed exponent of $0.2$, the best fidelity exponent is
  $0.4$. Both quantities are measured in bits per input copy. For
  fixed dimensions and $P=1$, the finite bound of Section 2 is exact
  whenever both dimensions are powers of the local alphabet.
]

All ordinary single-cut entanglement tests for the conversion from
$psi_W$ to $xx_(d,d)$ at unit rate pass. The singleton spectra are
uniform of rank $d$. Both mixed two-party cuts have spectra uniform
of rank $d^2$. The remaining cut $A A' | B B'$ has input rank $d$
with uniform spectrum and output rank one. The probability loss
comes from requiring *separate* operations at the four parties.

#pagebreak()
= Arbitrary couplings between the two pairs

For a complex matrix $C$ of any size define
$
  gam(C) = max_(norm(u_x),norm(v_y)<=1)
     abs(sum_(x,y) C_(x y) ⟨u_x,v_y⟩).
$ <dual>
The vectors lie in a common complex Hilbert space. Its dimension need
not exceed the total number of vectors. Our inner product is conjugate
linear in the first argument. This is the Hilbert vector formulation
of the dual Schur multiplier norm, often denoted $gamma_2^*$.
We include the required facts to fix the complex and scaling conventions.

#result[Lemma 3 (diagonal scaling)][
  There are probability vectors $mu,nu$ on rows and columns such that,
  for all families of vectors $a_x,b_y$,
  $
    abs(sum_(x,y) C_(x y) ⟨a_x,b_y⟩)
      <= gam(C)
         sqrt(sum_x mu_x norm(a_x)^2)
         sqrt(sum_y nu_y norm(b_y)^2) .
  $ <bilinear>
  Moreover $gam$ is additive under matrix direct sum and
  multiplicative under Kronecker product.
]

#proof[
  The zero case is immediate. Optimize the real part in the definition,
  which has the same optimum by a common phase. For the Gram matrix of
  the concatenated vector family the constraints are positive
  semidefiniteness and diagonal entries at most one. The objective is
  the trace pairing with the Hermitian block matrix whose upper-right
  block is $overline(C)/2$, lower-left block its adjoint and diagonal
  blocks zero. Dualizing the diagonal constraints, conjugating the
  matrix and changing the sign of the second block gives the minimum
  $
    1/2 (sum_x r_x+sum_y s_y)
    quad "subject to" quad
    mat(diag(r),C; C^dagger,diag(s)) ⪰ 0 .
  $ <sdp>
  Indeed the diagonal multipliers before rescaling are $r_x/2,s_y/2$.
  Strict feasibility follows from half the identity in the primal
  and large constant diagonals in the dual. Finite-dimensional
  semidefinite duality gives equality and attainment.

  Rescaling $r$ and $s$ inversely by positive factors preserves the
  block condition, so both sums can be made equal to $gam(C)$.
  Coordinates with zero diagonal have zero corresponding rows or
  columns and can be omitted. Divide the diagonal vectors by
  $gam(C)$ to obtain $mu,nu$. By the Schur complement,
  $diag(r)^(-1/2) C diag(s)^(-1/2)$ has operator norm at most
  one on the remaining indices. Tensor the contraction with the
  identity on the vector space and apply Cauchy–Schwarz. This gives
  the claimed inequality.

  #pagebreak()
  Independent vector witnesses attain the sum on a direct sum, after
  choosing the phases. The triangle inequality gives the reverse bound.
  Tensoring optimal vector witnesses gives supermultiplicativity.
  Conversely tensor the two diagonal scalings. The scaled matrix is the
  tensor product of two contractions, giving the upper bound by the
  same calculation.
]

== A monotone for operations with product Kraus operators

Write $uu(C)$ also for unnormalized inputs. Define the matrix of
selected output entries by
$
  (D_l)_(i j) = ⟨i i j j | K_l uu(C)⟩ .
$
This definition makes no assumption on the coefficients outside those
positions.

#result[Theorem 4 (instrument inequality)][
  For any finite family of product Kraus operators with
  $sum_l K_l^dagger K_l <= I$,
  $
     sum_l gam(D_l)^2 <= gam(C)^2 .
  $ <instrument>
  In particular a normalized input with target $xx_(p,r)$ satisfies
  $P F<=gam(C)^2/(p r)$.
]

#proof[
  Choose unit-ball vector witnesses $u_i,v_j$ for $D_l$ separately
  at each branch. Their contraction against $D_l$ equals the vector
  expression for $C$ with the following vectors
  $
     a_(l x) = sum_i overline((A_l)_(i x)(A'_l)_(i x)) u_i ,
     quad b_(l y) = sum_j (B_l)_(j y)(B'_l)_(j y) v_j .
  $
  Their norms are bounded by the products of the corresponding
  column norms, by the triangle inequality and Cauchy–Schwarz.
  As in Section 2, for every $x,y$,
  $sum_l norm(a_(l x))^2 norm(b_(l y))^2<=1$.
  Apply Lemma 3 with the same $mu,nu$ in all branches. Squaring
  and summing gives an upper bound of
  $
    gam(C)^2 sum_(x,y) mu_x nu_y
       sum_l norm(a_(l x))^2 norm(b_(l y))^2 <= gam(C)^2 .
  $
  Choosing scalar witnesses all equal to one bounds the sum of
  coefficients in the target overlap, proving the last assertion.
]

For a Hadamard source, $gam(W/d)=sqrt(d)$. Uniform diagonal scaling
gives the upper bound and the standard row basis with normalized
conjugate columns gives equality. Thus Theorem 4 also recovers the
probability bound of Theorem 1, including on tensor powers.

#pagebreak()
== The fidelity exponent for every matrix

Let $F_"one"(C)$ be the supremal deterministic fidelity to
$xx_(q,m)$ with one classical message, and let $F_"sep"(C)$ allow
all trace-preserving separable operations. Here the target dimensions
are the full input alphabets. Put $w(C)=gam(C)^2/(q m)$ for a unit
input, so $0<w(C)<=1$ by the entrywise triangle inequality and
Cauchy–Schwarz.

#result[Theorem 5 (one message suffices for the exponent)][
  For every matrix $C$ of unit Frobenius norm and every integer $n>=1$,
  $
   pi/4 w(C)^n <= F_"one"(C^(⊗ n)) <= F_"sep"(C^(⊗ n)) <= w(C)^n .
  $ <rounding>
  In particular both fidelities have limit $-log w(C)$ after taking
  the negative logarithm and dividing by $n$.
]

#proof[
  The upper bound follows from Theorem 4 and multiplicativity.
  We prove the first inequality for a single arbitrary matrix, then
  use it once on the entire tensor power. Take optimal row vectors
  $u_x$ in the definition of $gam$. They may be taken to have norm
  one, for example by padding orthogonally to all column vectors.
  Put $w_y=sum_x overline(C_(x y)) u_x$. Optimizing independently
  over column vectors gives $gam(C)=sum_y norm(w_y)$.

  Choose an orthonormal basis $e_i$ of the span of the row vectors.
  Party $A$ measures with the diagonal Kraus operators whose diagonal
  entries are $⟨u_x,e_i⟩$ for outcome $i$. The columns satisfy the
  measurement identity by Parseval's formula. Send $i$ to $B$.
  For each column $y$, party $B$ removes the phase of
  $sum_x C_(x y) ⟨u_x,e_i⟩=⟨w_y,e_i⟩$, using one if the sum is zero.
  All outcomes are kept. Multiplying the resulting fidelity by $q m$
  gives
  $ sum_i (sum_y abs(⟨w_y,e_i⟩))^2 . $

  Average over Haar orthonormal bases. A standard complex Gaussian
  $g$ in this span has independent uniform direction and radius,
  with expected squared radius equal to the dimension. Thus the
  average of the last display is
  $
   EE (sum_y abs(⟨w_y,g⟩))^2
      >= (sum_y EE abs(⟨w_y,g⟩))^2
      = pi/4 (sum_y norm(w_y))^2 .
  $
  The scalar complex normal of density $exp(-abs(z)^2)/pi$ has mean
  modulus $sqrt(pi)/2$ by polar integration. Some fixed basis therefore
  attains the stated lower bound. It requires at most $q$ measurement
  outcomes for the single matrix.
]

#pagebreak()
= Equal cut spectra, different extraction fidelities

Take two matrices, normalized as follows, with $upright(i)^2=-1$.
$
   C_- = 1/sqrt(6) mat(1,1,1;1,1,-1), quad
   C_"i" = 1/sqrt(6) mat(1,1,1;1,upright(i),-upright(i)).
$
On a singleton cut, the reduced state of $uu(C)$ is diagonal with the
row or column masses. On a mixed pair cut, the squared Schmidt
coefficients are the squared moduli of all entries. On $A A' | B B'$
they are the eigenvalues of $C C^dagger$. Both matrices have
$C C^dagger=mat(3,1;1,3)/6$. This exhausts all nontrivial cuts.

#align(center, table(
  columns: (1.15fr,1fr,1fr), align: center,
  table.header([*One side of cut*],[$uu(C_-)$],[$uu(C_"i")$]),
  [$A$ or $A'$], [uniform on 2], [uniform on 2],
  [$B$ or $B'$], [uniform on 3], [uniform on 3],
  [$A B$ or $A B'$], [uniform on 6], [uniform on 6],
  [$A A'$], [$(2/3,1/3)$], [$(2/3,1/3)$],
))
#text(size:9.4pt, fill:gray)[Nonzero spectra of the reduced density matrices. Complements give
the same lists.]

#result[Proposition 6][
  For a target of $n$ copies of $xx_(2,3)$, the maximum deterministic
  LOCC fidelities from $n$ copies of these sources are respectively
  $
      (5/9)^n quad "and" quad ((3+2 sqrt(2))/9)^n .
  $
  These remain optimal for separable operations.
  Exact conversion of $n$ copies of $uu(C_-)$ to $n$ copies of
  $uu(C_"i")$ by such an operation succeeds with probability at most
  $(5/(3+2sqrt(2)))^n$.
]

#proof[
  Temporarily omit the factor $1/sqrt(6)$. For a matrix with first
  row all ones and second row $c_j$ of modulus one, optimizing the
  column vectors gives
  $
     gam = max_(abs(z)<=1) sum_j sqrt(2+2 Re(z c_j)) .
  $
  Indeed take $z$ to be the conjugate of the inner product of the
  first and second unit row vectors. For $C_-$ the expression is
  $2sqrt(2+2t)+sqrt(2-2t)$ with $t=Re z$. Its maximum is $sqrt(20)$
  at $t=3/5$. For $C_"i"$ the last two terms sum to at most $2sqrt(2)$
  by concavity and the first is at most two. All are attained at $z=1$.

  #v(10pt)
  #image("figures/fidelity.svg",width:100%,alt:"Fidelity loss on the two states grows at different rates, about 0.848 and 0.627 bits per copy.")
  #pagebreak()
  Both maxima have one-dimensional witnesses. Use $z=(3+4upright(i))/5$
  for the first and $z=1$ for the second, then align the column phases.
  These scalars are diagonal unitary corrections at $A$ and $B$.
  Restoring the normalization, the one-copy fidelities saturate the
  upper bound of Theorem 4. Their powers are optimal by Lemma 3.

  For exact conversion each accepted pure record is proportional
  to the specified pure output, even if the accepted records are
  combined. Apply Theorem 4 to their coefficient matrices. This gives
  $P gam(C_"i")^(2n)<=gam(C_-)^(2n)$ as claimed.
]

The conversion assertion is for exact accepted states. The decay of
the optimal deterministic fidelity to the *common pair target* is a
separate conclusion. In particular we have not used exact conversion
to infer a bound on approximate conversion between the two examples.

= Two points of the LOCC spectrum

For this section allow unnormalized pure states. Use the semiring of
four-party pure states up to local isometries from Jensen and Vrana
\[JV\]. Addition is a coherent direct sum with separate blocks at every
party. Multiplication groups registers under tensor product.
The order records pure LOCC conversion including the norm cost. A
spectral point is a monotone semiring homomorphism to the nonnegative
reals, preserving zero and one. The scalar exponent $alpha$ means
$f(sqrt(t) psi)=t^alpha f(psi)$ for $t>0$.

We use that this order is a Strassen preorder \[JV, §§2–3\] and that
a spectral point on a subsemiring containing the unit extends to the
whole semiring \[BV, Corollary 3.25\]. These facts will only be
needed for extension. They do not compute the values of an extension
on arbitrary other states.

#frame[
  *Theorem 7.* There are two four-party LOCC spectral points
  $f_g,f_1$ of scalar exponent $1/2$. For every rectangular complex
  matrix $C$, including zero, simultaneously
  $
    f_(g)(uu(C))=gam(C), quad f_(1)(uu(C))=sum_(x,y) abs(C_(x y)).
  $
  The two points agree on every shared label, including with
  nonuniform coefficients, on any subset of the parties. For a
  normalized Hadamard source they differ by
  $
     f_(g)(psi_W)=sqrt(d), quad f_(1)(psi_W)=d .
  $
]

#pagebreak()
== Two subsemirings

All states $uu(C)$, allowing rectangular matrices of any size, give
a subsemiring. Matrix direct sum and Kronecker product realize the
two semiring operations, up to inserting zero local dimensions and
permuting bases. A single scalar gives the multiplicative unit at
scalar one. Lemma 3 gives the arithmetic of $gam$ and Theorem 4
gives monotonicity. Indeed, if an unnormalized pure state is converted
to another, the successful records yield multiples of that target
with sum of squared multipliers at least one, counting the norm
of the target in the conversion convention. The instrument inequality
therefore bounds its value by the input value. This also proves
invariance if different matrices give locally isometric states, since
one can convert in both directions. The extension theorem gives $f_g$.

For $f_1$ start with a larger family of supports. In one block take
independent labels on arbitrary subsets of the four parties, each
label held by at least two parties. A local basis element lists all
the labels held there. Allow arbitrary coefficients, including zeros,
on these basis words. Permit any coherent direct sums of such blocks
on disjoint local spaces at every party. The family is closed under
both operations since tensor products of blocks put the lists side
by side. It contains the scalar states and every $uu(C)$.

#result[Product estimate][
  For such a support $E$ and arbitrary local vectors $v_j$,
  $
    sum_(x in E) product_j abs(v_(j)(x_j)) <= product_j norm(v_j)_2 .
  $ <finner>
]

#proof[
  Within one block sum first over one common label with all others
  fixed. The sum of the product of the incident absolute values is
  bounded by the product of their Euclidean norms on that letter.
  This is Cauchy–Schwarz for two readers, with every additional
  factor bounded by its Euclidean norm. Nonreaders are unchanged.
  Eliminate the remaining labels in the same way. Each final norm
  is the full Euclidean norm by repeated summation of squares. For
  a direct sum, sum over the common block index last, applying the
  same estimate to the local block norms. Missing words can only
  lower the left side.
]

On this subsemiring take the sum of absolute basis coefficients.
Additivity and multiplicativity hold in the displayed bases. For any
family of product Kraus operators, denote by $z_l$ the sum of absolute
output coefficients in a fixed allowed output support. If the input
coefficients are $c_x$, the triangle inequality and the product
estimate give
$
 z_l <= sum_x abs(c_x) product_j norm(K_(l,j) e_(x_j)).
$

#pagebreak()
Take the Euclidean norm over $l$ and use the triangle inequality again.
For each $x$ the vector with entries $product_j norm(K_(l,j) e_(x_j))$
has norm at most one by the Kraus inequality. We conclude that
$
   sqrt(sum_l z_l^2) <= sum_x abs(c_x).
$
This proves monotonicity and well-definedness in exactly the same
way as above. Extend this point to obtain $f_1$. Both extensions
have scalar exponent $1/2$ because they take the absolute value
on every scalar. Their Hadamard values follow by evaluation.

== Agreement on all shared labels

For $S$ with at least two parties, write $G_(S,d)$ for the normalized
common $d$-letter state on $S$, with product factors elsewhere.
The value of $f_1$ is $sqrt(d)$ by construction. This is also the
value of $f_g$ on a full common label and on either designated EPR link,
by evaluating respectively the normalized identity matrix or a single
constant column or row. Dropping readers is deterministic by a Fourier
measurement with a communicated phase correction. Hence every subset
has value at most $sqrt(d)$.

For a cross pair, say $A,B$, one extra $d$-dimensional EPR pair on
that link suffices to convert $psi_W$ deterministically to $xx_(d,d)$.
For clarity, start with the extra label $l$ at $A,B$. At $A$ subtract
the local word $x$ from the auxiliary label modulo $d$ and measure
the difference. Communicate the result so that $B$ can subtract
the difference from its own auxiliary label. The latter is now a
coherent copy of $x$. At $B$ multiply by $overline(W_(x y))$,
measure the copy in a Fourier basis, and communicate the outcome
to $A$ for a phase correction on $x$. This removes the coefficient
without measuring either data word. Either reader of each label
can perform these operations.

Thus $sqrt(d) f_(g)(G_({A,B},d))>=d$ and similarly on every cross
pair. All remaining subsets of size at least two lie between a pair
and the full set, giving equality throughout.

Finally consider an unnormalized label with amplitude list $a$.
The full four-party state has value $sum_i abs(a_i)$ at both points
by direct sum, hence gives an upper bound on the subset. For the
reverse bound take $n$ copies. Project locally at a reader onto a fixed
empirical distribution of the word. All surviving words have the
same amplitude, so the value is their number times its absolute value.
The largest such class by absolute mass gives at least
$(sum_i abs(a_i))^n/(n+1)^d$. Take $n$th roots. Single-reader states
are product states and both points give their Euclidean norm.
This proves Theorem 7. #box[$square.stroked$]

#pagebreak()

= Finite-copy optimization

For full local output dimensions the matrix formulation gives more than
an exponent. It converts the two finite optimization problems into
classical problems about mixtures. Write $u_q,u_m$ for the uniform
probability vectors. For row and column probability vectors $s,t$ put
$
  b_(C)(s,t)=max_(abs(z_x)=abs(w_y)=1)
    abs(sum_(x,y) C_(x y) z_x w_y sqrt(s_x t_y))^2 .
$
Assume $norm(C)_"F"=1$. By Cauchy–Schwarz, $0<=b_C<=1$. A row split
replaces $s$ by a random probability vector with mean $s$, leaving $t$
unchanged. A column split has the opposite roles.

#result[Theorem 8 (two exact variational formulas)][
  For one copy of $uu(C)$ with target $xx_(q,m)$, the optimal
  deterministic separable fidelity is
  $
    max sum_l lambda_l b_(C)(s_l,t_l)
    quad "subject to" quad
    sum_l lambda_l s_l ⊗ t_l = u_q ⊗ u_m ,
  $ <sepvalue>
  over probability mixtures. At most $q m+1$ terms suffice.
  The same value is the supremum of $P F$ for trace-nonincreasing
  product-Kraus operations.

  The supremal deterministic LOCC fidelity is the value at $(u_q,u_m)$
  of the least separately concave majorant of $b_C$. Equivalently, take
  the supremum of the expected terminal payoff over finite adaptive
  trees of row and column splits starting at this pair. Here we take the
  supremum over finite protocols, unchanged by taking their closure.
  Both optima can be pursued with diagonal filters on just $A$ and $B$,
  leaving $A'$ and $B'$ untouched.
]

#proof[
  For an arbitrary product record $l$ define
  $
   S_(l)(x)=norm(A_l e_x)^2 norm(A'_l e_x)^2, quad
   T_(l)(y)=norm(B_l e_y)^2 norm(B'_l e_y)^2 .
  $
  For a channel, $sum_l S_(l)(x) T_(l)(y)=1$ entrywise. Write $a_l,c_l$
  for the sums of the two arrays. Discard zero products and put
  $s_l=S_l/a_l$, $t_l=T_l/c_l$, $lambda_l=a_l c_l/(q m)$.
  They give an admissible mixture. The contribution to the fidelity
  is at most $lambda_l b_(C)(s_l,t_l)$ by Section 2. Indeed each
  normalized scalar factor ranges in a complex unit disk, and the
  maximum modulus of a linear expression is attained on the circle,
  one variable at a time. For a trace-nonincreasing operation one may
  fill every entrywise slack separately by a product of point masses,
  obtaining a mixture with at least as large a payoff.

  #pagebreak()
  Conversely any such mixture is implemented by diagonal product
  Kraus operators at $A,B$. Use entries
  $sqrt(q m lambda_l s_(l)(x)) z_(l x)$ and $sqrt(t_(l)(y)) w_(l y)$
  respectively, with the maximizing phases. The mixture constraint
  gives completeness on the entire input since the other two
  parties use identities. Each *product* is a contraction. Individual
  factors can also be rescaled inversely to be contractions. The
  direct overlap calculation attains the proposed value.
  Compactness of the convex hull of $(s⊗t,b_(C)(s,t))$ gives attainment.
  These points lie in an affine space of dimension at most $q m$.
  Carathéodory's theorem gives the stated count.

  In an LOCC tree, refine every local instrument into one Kraus
  operator per outcome and include any final discards. Define the
  same arrays at every partial record using the accumulated local
  maps. When a party on the first link acts, the array $T$ stays
  fixed and the child arrays $S_l$ sum pointwise to their parent's
  $S$ by local completeness. Hence the child weights sum to the
  parent weight and the conditional mean of the child row
  distributions is the parent row distribution. The other link
  gives column splits. The weights here come from a uniform test
  input. They need not equal the physical outcome probabilities
  on $uu(C)$. The leaf estimate is unchanged.

  Conversely a split $s=sum_l p_l s_l$ is implemented on $A$ with
  diagonal entries $sqrt(p_l s_(l)(x)/s(x))$ on positive coordinates.
  On a zero coordinate complete the measurement arbitrarily, since
  no positive-weight child then uses that coordinate. Announce the
  outcome. Use $B$ for column splits and the maximizing diagonal
  phases at the leaves. This implements the entire splitting tree.
  In particular no quantum memory beyond the original registers is
  needed for these filters.

  Every separately concave majorant bounds the tree value by repeated
  Jensen inequalities. The supremum over finite trees majorizes the
  payoff by allowing no split. It is separately concave by prepending
  a split to nearly optimal subtrees. This proves both assertions.
]

The distinction is between general mixtures of product distributions
with fixed product average and those built by splitting one factor
at a time. We do not assert that the two optima always differ or always
agree. Related separate concavity arguments occur in interactive source
coding, for instance in Ma and Ishwar \[MI\]. Here the initial reduction
from general local quantum operations uses the repeated letters.

== The exponent requires no messages

The complex Grothendieck inequality \[FLZ, (1)\] gives
$b_(C)(u_q,u_m)>=w(C)/(K_G^CC)^2$ with a universal finite constant
$K_G^CC$. Apply this once to an entire tensor power. Even local diagonal
unitaries with no communication achieve the exponent in Theorem 5.
The one-message proof there gives its own explicit factor $pi/4$.

#pagebreak()
= When the exponential upper bound is strict

The multiplicative quantity $w(C)$ need not be the finite optimum.
The following dichotomy concerns positive semidefinite matrices.
A phase choice means unit-modulus numbers indexed by the local alphabet.

#result[Theorem 9 (a uniform gap on tensor powers)][
  Suppose $C$ is positive semidefinite of size $q$ with
  $norm(C)_"F"=1$. If some phase vector $z$ satisfies
  $z^dagger C z=gam(C)$, local diagonal unitaries attain $w(C)^n$
  on every power. Otherwise there is a constant $epsilon(C)>0$ such
  that, for every $n>=1$ and every separable operation with target
  $xx_(q^n,q^n)$,
  $
      P F <= (1-epsilon(C)) w(C)^n .
  $ <gap>
  For an explicit rank-two matrix of size six one can take
  $epsilon=1/150$.
]

#proof[
  Attainment uses the row phases $overline(z)$ and the column phases
  $z$. For the other case let $G=gam(C)$. By symmetry in the dual of
  Lemma 3 we can average the two diagonal matrices, obtaining
  $D=G diag(mu)$ for a probability vector $mu$ and $D>=C$ in the
  positive semidefinite order. Indeed the equal-diagonal block test
  is equivalent to $D ± C ⪰ 0$. Remove any zero weight coordinates
  from the calculation. The corresponding rows and columns of $C$
  vanish. The original target dimension $q$ is unchanged.

  Set $T=D^(-1/2) C D^(-1/2)$. It is a positive contraction of norm
  one, by optimality of $D$. Let $E$ be its one-eigenspace.
  Let $g>0$ be one minus the largest eigenvalue on $E^perp$,
  taking $g=1$ for an empty complement. Put
  $
    rho = min_(z in E, norm(z)=1) min_(c>=0)
          sum_i abs(abs(z_i)^2 - c mu_i) .
  $
  The inner minimum can be restricted to $0<=c<=2$ by the triangle
  inequality, so it is attained. We have $rho>0$. Otherwise $c=1$
  and some vector in $E$ has moduli $sqrt(mu_i)$. Its phases attain
  the excluded value, since $C=D^(1/2) T D^(1/2)$.

  On the word alphabet put $nu=mu^(⊗ n)$, $S=T^(⊗ n)$, and let $Q$
  be orthogonal projection onto $E^(⊗ n)$. The gap of $S$ is at
  least $g$, since its eigenvalues are products in $[0,1]$.
  For any $r in E^(⊗ n)$ we have
  $
    sum_x abs(abs(r_x)^2-nu_x) >= rho norm(r)^2.
  $ <sliced>
  Indeed fix all but the first coordinate. Each slice lies in $E$.
  Apply the homogeneous form of the defining minimum with constant
  equal to the probability of the tail, then sum over tails.

  #pagebreak()
  For the records of Section 2 on the word alphabet write $u_l,v_l$
  for the scalar arrays. Fill the slack of the inequality
  $sum_l abs(u_(l x))^2 abs(v_(l y))^2<=1$ to equality by adding
  arrays supported on a single pair. The added objective terms are
  nonnegative. Define
  $
   a'_(l)(x) = sqrt(nu_x) overline(u_(l x)), quad
   b'_(l)(y) = sqrt(nu_y) v_(l y).
  $
  Normalize these vectors to unit vectors $a_l,b_l$ and assign weight
  $lambda_l=norm(a'_l)^2 norm(b'_l)^2$, omitting zero weights.
  These weights sum to one. With expectation over the records,
  $
    EE abs(a_x)^2 abs(b_y)^2 = nu_x nu_y, quad
    (P F) / w(C)^n <= EE s^2, quad s=abs(⟨a,S b⟩).
  $
  The first identity follows from the filled constraint and the
  inequality follows by inserting the diagonal scaling in the amplitude.

  Put $delta=1-EE s$. Change a global phase in each record so that
  $⟨a,S b⟩=s$. Let $t=(a+b)/2$, $e=(a-b)/2$ and $r=Q t$.
  Positivity and the gap give
  $
    s = ⟨t,S t⟩-⟨e,S e⟩ <= 1-norm(e)^2-g norm(t-r)^2 .
  $
  Thus $norm(a-r)^2+norm(b-r)^2=2(1-norm(r)^2)<=2(1-s)/g$.
  For $h_x=abs(a_x) abs(b_x)$, Cauchy–Schwarz first on the coordinates
  and then on the records yields
  $
    EE sum_x abs(abs(r_x)^2-h_x)
    <= EE (norm(a-r)+norm(b-r)) <= 2 sqrt(delta/g) .
  $
  Also $sum_x h_x >= Re ⟨a,b⟩ = 1-2norm(e)^2 >= 2s-1$.
  The diagonal entries of the filled constraint imply
  $EE sum_x h_x^2/nu_x=1$. Hence
  $
    EE norm(h-nu)_1 <= sqrt(EE sum_x (h_x-nu_x)^2/nu_x)
       <= 2sqrt(delta) .
  $
  Combining these estimates with the slice inequality gives
  $rho(1-delta/g)<=4 sqrt(delta/g)$. Since $EE s^2<=1-delta$,
  the asserted bound follows with
  $
    epsilon(C) = g (rho/(2+sqrt(4+rho^2)))^2 .
  $
]

#pagebreak()
== A six-letter example

With $i$ the imaginary unit, put
$
  V = mat(1+i,0;0,1+i;1,1;1,-1;1,i;1,-i), quad
  Q_0=1/6 V V^dagger, quad C=Q_0/sqrt(2).
$
We have $V^dagger V=6 I$. Thus $Q_0$ is a projection of rank two,
with all diagonal entries equal to $1/3$. The scaling $D=I$ gives
$gam(Q_0)<=6$. The Gram matrix $3 overline(Q_0)$ is feasible, with
value $3 sum_(x,y) abs((Q_0)_(x y))^2=6$. Therefore the scaling is
optimal. For the unit input $C$ we have $w(C)=1/2$, the uniform
$mu$, gap $g=1$, and $E$ the range of $V$.

For any unit vector in $E$ write $z=V (a,b)^top/sqrt(6)$, where
$abs(a)^2+abs(b)^2=1$. Subtract the squared moduli within each of
the three consecutive pairs of coordinates. The three differences are
$
  1/3 (abs(a)^2-abs(b)^2, 2 Re(overline(a)b), -2 Im(overline(a)b)) .
$
Their Euclidean norm is $1/3$ by expansion. The sum of their absolute
values is at least this large. Subtracting a constant from all six
probabilities does not affect the differences, so $rho>=1/3$.
Theorem 9 gives $epsilon >= 1/(6+sqrt(37))^2 > 1/150$.

#frame[
  *A gap that does not disappear on long blocks.* For this same source
  at every block length,
  $
    pi/4 dot 2^(-n) <= F_"one"(C^(⊗ n))
       <= F_"sep"(C^(⊗ n)) <= 149/150 dot 2^(-n).
  $
  The optimal exponent is exactly one bit per copy. Even arbitrary
  collective separable channels cannot make the ratio of the optimal
  fidelity to $2^(-n)$ tend to one.
]

== What the example rules out

It is tempting to use the single-matrix semidefinite program as a
formula for finite-copy fidelity. The gap shows why this would overstate
performance. The dual program supplies one common row weight and one
common column weight. At finite length, the product Kraus operators must
obey completeness simultaneously for *each* pair of input words.
The diagonal part of those constraints is what prevents saturation in
the example. The rank-two construction uses the eigenbases of the three
Pauli matrices, with row phases chosen so that the projector has rational
real and imaginary parts.

#pagebreak()


= How much classical communication is necessary?

Partition the labs into links $A A'$ and $B B'$. Operations at the two
labs of a link remain separate, but classical messages *within* a link
are free. Let $k_A$ count the maximum number of $d$-ary symbols received
by the first link from the second, $k_B$ the reverse. In a public protocol
tree, the next sender and termination are determined by the public
history. Any additional choices communicated through timing or sender
identity have to be encoded. A final predicate on the records may select
successful runs. Evaluating it after the outputs are fixed is free.
It cannot be used to correct a quantum output for free.

#frame[
  *Theorem 10 (directional communication budgets).* In Theorem 1,
  also require $k_A<=n c_A+o(n)$ and $k_B<=n c_B+o(n)$ for given
  $c_A,c_B>=0$. The exact rate region under LOCC is obtained by
  adjoining just two inequalities to the region of Theorem 1,
  $
      a<=gamma+c_A, quad b<=gamma+c_B .
  $
  It still coincides with the subexponential-fidelity region.
  The optimal fidelity exponent at arbitrary requested rates becomes
  $
    max(0,a-1,b-1,a+b-2,a+b-1-gamma,
            a-c_A-gamma,b-c_B-gamma) .
  $ <direction>
  At finite $n$, for deterministic protocols with nonnegative integer
  budgets $k_A,k_B$ and $p=d^u$, $r=d^v$ with nonnegative integers
  $u,v$, the optimum is exactly $d^(-D)$, where
  $
      D=max(0,u+v-n,u-k_A,v-k_B).
  $
]

== The effect of guessing a transcript

The initial marginal on either link is a separable state because
the rows and the columns of $W$ are orthogonal. If no messages enter
the first link, its average final state remains separable. Its overlap
with a $p$-dimensional maximally entangled state is at most $1/p$ by
the product-vector Cauchy–Schwarz bound and convexity. The overlap of
the full output with the two target pairs is no larger, even if we
keep only a subset of the records.

For a general protocol, simulate it on that link alone, replacing each
incoming symbol by an independent uniform guess. For each fixed local
path the remote operations consistent with it form a trace-nonincreasing
map. Tracing out the remote labs therefore gives a positive operator
bounded by the local path applied to the initial marginal. For example,
against a local positive test $M$, the remote effect enters as a factor
$E$ in $M⊗E<=M⊗I$ after pulling back the local operations.

#pagebreak()
A path with $j$ incoming symbols carries a factor $d^(-j)$ in the
simulation. Sum over the local paths, grouping all compatible remote
successes before using the trace bound. Testing the simulated state with
the local target gives $d^(-k_A) P F <= 1/p$. The same argument in the
other direction proves
$
   P F <= min(d^(k_A)/p,d^(k_B)/r) .
$ <guessing>
In particular, if communication across the partition is one-way,
the *sending* link supplies an upper bound even if each party can
act adaptively and communicate without limit on its own link.

== Optimal deterministic fidelity at finite length

Together with Theorem 1 this proves the upper bound $d^(-D)$.
One ingredient for the lower bound is a deterministic no-message
scheme with one input and both $d$-dimensional outputs, of fidelity
$1/d$. Idel and Wolf \[IW, Theorem 2\] show that one can multiply
the unitary $W/sqrt(d)$ on both sides by diagonal unitaries to give
it row and column sums one. Implement these phases at $A,B$.
The sum of the corrected entries of $W$ is $d sqrt(d)$, giving the
claimed squared overlap. This is the only use of \[IW\]. Asymptotically,
the constant-factor estimate after Theorem 8 would also suffice.

First let $u,v<=n$. For $D$ copies, run the no-message scheme if
both symbols are requested on a copy. If just one is requested,
a fixed product output has the same single-link fidelity $1/d$.
Place $min(u,D)$ and $min(v,D)$ symbols in these positions,
overlapping them as much as possible. Since $D<=max(u,v)$, all $D$
positions are used. The remaining symbols have counts
$
   (u-D)_+ <= k_A, quad (v-D)_+ <= k_B, quad
   D+(u-D)_+ + (v-D)_+ <= n .
$
Here $(z)_+=max(0,z)$. The last inequality follows by separating
the cases where both, one or neither count is positive. Obtain each
of these remaining symbols deterministically by Section 2, sending
one letter from the opposite link. This gives fidelity $d^(-D)$.

If either count exceeds $n$, first cap each at $n$, then pad the
output dimensions. The extra cost in the exponent is
$(u-n)_+ +(v-n)_+$. Adding it to the capped value gives the same
formula for $D$. For instance when $u>=n$ and $v<=n$ the total is
$u-n+max(v,n-k_A)$, since the $v-k_B$ term is redundant.
This proves the deterministic assertion.

#pagebreak()
== Postselection with a communication budget

The endpoint protocol of Proposition 2 needs no cross-link messages
for the quantum operations. The shared register uses a communication
from $B'$ to $B$ only. Each local filter can be performed on its
own schedule. If it fails, that lab may set its remaining registers
arbitrarily and set a failure flag. Testing all flags at the end has
the same accepted subchannel as early termination. Even the internal
messages for making shared registers can be dispensed with at exponent
level by keeping only one specified Fourier outcome each time.
There are only $O(s^2)$ such letters in the construction.

For $a,b<=1$ use fraction $t=min(gamma,1)$ for this endpoint and
retain rates $min(a,t)$, $min(b,t)$, dropping extra pairs. All these
outputs are perfect on success. The remaining demands are
$x=(a-t)_+$ and $y=(b-t)_+$. Apply the finite deterministic result
on the remaining fraction $1-t$ with the full two communication
budgets. The exponent relative to all $n$ inputs is
$
    max(0,x+y-(1-t),x-c_A,y-c_B).
$
If either demand vanishes, the sum term is nonpositive. If both
are positive, it is $a+b-1-t$. This is exactly the claimed formula
inside the unit square, including at $t=1$. Integer roundings and
the sublinear endpoint deficit have no effect on the exponent.
When it is zero, take the feasible integer counts rounded down,
reducing any sublinear excess before padding. This gives exact outputs
at the required rates in the rate convention of Theorem 1.

Beyond the square use the same cap and padding rule. For example,
when $a>=1$ and $b<=1$ the result is
$a-1+max(0,b-gamma,1-c_A-gamma)$,
since $b-c_B-gamma<=b-gamma$. With both rates at least one the
answer is $a+b-2+max(0,1-gamma)$. The converse follows by combining
the guessing bounds with Theorem 1. This proves Theorem 10.
#box[$square.stroked$]

#frame[
  *Three communication regimes.* For exact output rates $0.8$ and
  $0.6$ on the two links, the least success exponent with unrestricted
  communication is $0.4$. Allowing only messages from the first link
  to the second raises it to $0.8$. The reverse direction alone
  requires $0.6$. These are different costs for the same input,
  target rates and fidelity.
]

#v(8pt)
#image("figures/communication.svg", width:100%, alt:"Exact rate regions with success exponent 0.4. The point 0.8, 0.6 is only feasible in the unrestricted plot.")
#text(size:10.45pt,fill:gray)[Exact output regions at $gamma=0.4$ shaded in green. The dot marks the
same requested rates $(0.8,0.6)$ in all panels.]

#pagebreak()
= Three cluster states and four Bell pairs

The asymptotic construction has a large initial overhead. For three
qubit cluster states the companion paper shows that the largest product
of the two exact output dimensions is 16. We now give a small LOCC
experiment attaining this with known probability and compare it with
complete separable instruments.

#frame[
  *Theorem 11 (finite experiment).* Let $P_"loc"$ and $P_"sep"$ be
  the supremal probabilities of producing $xx_(4,4)$ exactly from
  three copies of the four-qubit cluster state, under LOCC and under
  separable instruments respectively. Require *both* success and
  failure to have product Kraus representations. Then
  $
    1/4 <= P_"loc" <= P_"sep" <= 7/15, quad
    168/361 <= P_"sep" .
  $
  If communication between the links is restricted to a fixed
  direction, the optimal success probability is exactly $1/4$. The
  achieving protocol uses no messages before the flag comparison.
  The last lower bound uses a complete separable instrument. We do
  not know if LOCC can achieve it. The two bounds for $P_"sep"$ differ
  by $7/5415$.
]

== Charging the failed outcomes

For any unit source $uu(C)$ and target $xx_(p,r)$, refine all failed
records to product bras by measuring their remaining outputs in product
bases. The selected coefficient matrix of each refined failure is a
scalar of squared modulus equal to its probability. Apply Theorem 4
to the whole collection, using a separate output format for each
record as permitted by its proof. The accepted records contribute
at least $p r P F$ and the rest contribute $1-P$. Hence
$
  1 + P (p r F-1) <= gam(C)^2 .
$ <complete>
This argument requires product structure also on the missing part
of the instrument. For three copies the right side is eight. Set
$p=r=4$ and $F=1$ to get $P<=7/15$.

== A two-outcome LOCC protocol

Index the words by $0,...,7$ in binary, using $+$ for bitwise addition
in $G=bb(F)_2^3$. Write $H_(x y)=chi_(x)(y)=(-1)^(x dot y)$. The state
is $uu(H/8)$. Let $z=exp(pi upright(i)/4)$ and define a grouping
$b(x)$ and phases $a_x=z^(c(x))$ in word order by
$
 b=(0,0,1,1,2,3,2,3), quad c=(0,1,1,4,2,7,7,6) .
$
For any array $u$ let $L_u |x⟩=u_x |b(x)⟩$. The key identities are
$
  L_a H L_a^dagger = sqrt(2) J_(4,4), quad
  sum_(t in {0,3}) 1/2 L_(u chi_t)^dagger L_(u chi_t) = I
    quad (abs(u_x)=1),
$
where $J$ is the all-ones matrix. For the first, sum the four signed
eighth roots in each corresponding block, using $z^4=-1$. For the
second, $chi_3$ has opposite signs on the two words in every group.

#pagebreak()
Use the normalized matrices $L_(u chi_t)/sqrt(2)$, $t in {0,3}$,
as a local two-outcome instrument. All four labs act in parallel.
Use $u=a,1,overline(a),1$ respectively. Add the four outcomes in
$G$ and accept exactly when the sum is zero, that is, even parity.

Indeed if the two outcomes at each link are equal, the coefficient
matrix on the repeated words is $L_a H L_a^dagger /32$. If they
differ at both links, the sum has extra characters $chi_(3)(x) chi_(3)(y)$.
Translate the summation variable $y$ by three. This absorbs $chi_(3)(x)$.
We have $a_(y+3)=-chi_(3)(y) a_y$ and $chi_(3)(3)=1$, and the translation
just permutes the four groups. Thus the result is the same matrix
up to a minus sign. Each accepted record has probability
$16 dot 2 /32^2=1/32$. The eight together give $1/4$.
Theorem 10's guessing bound with one empty direction proves
optimality for communication restricted to that direction.

For example the two-outcome measurement can
be implemented by attaching the phases, relabelling $x$ as the group
and the bit giving $chi_(3)(x)$, and measuring this bit in the Hadamard
basis. See #raw("circuits/cluster.qasm") for a twelve-qubit circuit.

== A complete separable construction

Here are three *unnormalized* product maps, one success and two
failures. All local columns have norm one. For the success take
$
    L_a ⊗ L_1 ⊗ L_(overline(a)) ⊗ L_1 .
$
Each failure is a tensor product of four linear functionals sending
basis vectors to $u_x,1,v_y,1$ respectively. For the first failure use
$u_x=v_x=upright(i)^("wt"(x))$ with Hamming weight $"wt"$.
For the second use $u_0=-1$, $u_x=1$ for $x!=0$ and $v=-u$.
One may append fixed product outputs to the failures.

Average each effect $K^dagger K$ over the input symmetries below.
An average means adding distinct Kraus records with amplitudes
multiplied by square roots of their mixing weights. Each acceptable
record still gives the target, up to an irrelevant global phase.

*First average.* On the first pair apply an arbitrary diagonal unitary
on $A$ with independent uniform fourth roots on the diagonal and its
conjugate on $A'$. Use an independent choice on the other pair.
On each pair, the resulting blocks are the repeated-letter space
$spanop { |x x⟩ }$ and a one-dimensional block for each $|x x'⟩$
with $x!=x'$. Indeed the exponent signatures $e_x-e_(x')$ modulo
four distinguish these blocks. The one-dimensional entries of each
pair effect equal one.

*Second average.* Translate both first letters by $h in G$ and put
phase $chi_h$ on one member of the other pair. Use also the analogous
operation with the roles interchanged, with independent uniform $h$.
These preserve the source up to phase. When either pair has unequal
letters its block is scalar, and the opposite character average kills
off-diagonal entries on the other pair. Thus outside the space with
both letters repeated the averaged effect is identity.

#pagebreak()
On the repeated-letter space an orthonormal basis is
$
  |s,t⟩_H= 1/8 sum_(x,y) H_(x y) chi_(s)(x) chi_(t)(y) |x x y y⟩ .
$
The two types of corrected translations act there by the characters
of $s$ and $t$. Thus the second average diagonalizes the effect in
this basis. Its diagonal entries are the squared norms of the outputs
of the original product map at these 64 vectors. The first average
acted trivially on this space.

*Third average.* Change the two words by inverse-transpose linear
permutations $x mapsto U x$, $y mapsto U^(-top) y$ over $bb(F)_2$.
Also average over the construction with the two links interchanged.
The latter just exchanges the recipes of the local operators.
It requires no quantum swap between parties. Both the input and
intended output are symmetric under exchanging the links.
On the mode indices this leaves four classes. Besides zero and exactly
one nonzero index, the two remaining classes are distinguished by
$s dot t=0$ or $1$. To see transitivity, choose a basis taking one
nonzero vector to the first coordinate. Its paired covector either
takes value one there or is nonzero on a complementary subspace.
Elementary changes of basis give the stated two possibilities.

#align(center,table(
  columns: (1.2fr,1fr,1fr,1fr,1fr),align:center,
  table.header([*Mode*],[$(0,0)$],[one nonzero],[both, dot 0],[both, dot 1]),
  [Count],[1],[14],[21],[28],
  [Success],[$1/2$],[$15/14$],[$41/42$],[$1$],
  [Failure 1],[$8$],[$0$],[$8/7$],[$8/7$],
  [Failure 2],[$25/4$],[$1/4$],[$9/4$],[$1/4$],
))
#text(size:9.4pt,fill:gray)[Means of squared norms before application of the three mixing weights.]

For an explicit way to reproduce this finite table, on each mode use
$
  1/64 sum_(i,j) abs(sum_(x in B_i,y in B_j)
          H_(x y) chi_(s)(x) chi_(t)(y) u_x v_y)^2 .
$
For success take $B_i=b^(-1)(i)$ and $(u,v)=(a,overline(a))$.
For failures take the single set $G$ and the specified $u,v$.
Expand $z^4=-1$ and average over the listed modes. The accompanying
#raw("verification/cluster.py") implements these sums over integers.

Weight the three rows by $336/361$, $21/361$, $4/361$. They sum to
one in each column, and the weights add to one off the repeated
space as well. Thus the averaged maps form a complete separable
instrument. Its success probability uses the zero mode and equals
$(336/361)(1/2)=168/361$. This proves Theorem 11.
#box[$square.stroked$]

#pagebreak()
= Consequences and scope

The two points in Theorem 7 give the same value on any tensor assembled
from individual shared labels by tensor product and direct sum. Their
disagreement on a cluster tensor therefore survives fixing all of those
values. This statement concerns the LOCC spectrum with its norm cost.
The spectrum of algebraic tensor restriction uses a different order.
For instance, the coefficient-erasing maps in the companion note give
the full two-pair rate when probability is unconstrained.

The examples in Proposition 6 show that even the complete lists of cut
spectra do not determine $f_g$. The conclusion does not rely on choosing
one preferred extension. Every extension of the point on the duplicated
matrices has the displayed values on those examples. The argument gives
no general evaluation algorithm outside that subsemiring.

== Relation to other results

Jensen and Vrana \[JV\] describe success exponents through spectral
points. Bugár and Vrana \[BV2\] study achievable exponents from
degenerations. Vrana \[V\] gives strong converse and error exponents
for a tripartite source and a single bipartite target. The simultaneous
two-link problem treated here also has a constraint invisible to all
of the individual cuts. The scalar part of our upper bound is a
coherent amplitude calculation. Its general version uses a classical
matrix norm, with the normalization fixed by Lemma 3.

The starting algebraic question comes from Eto \[E\]. The readable
label estimate in \[ATG\] directly predicts the asymptotic algebraic
extraction. The sphere and the partial Fourier maps make it possible
to compute the probability of a finite protocol. In particular, the
algebraic extraction rate alone would not specify a success exponent.

== Reproducibility

The finite checks in the repository verify character cancellation,
row orthogonality and the small example spectra using exact arithmetic.
The accompanying calculator checks rational bounds for the matrix
optimization. Its candidate witnesses may be found numerically. The
output certificates are checked independently of that search.
The Lean files verify the probability bound of Theorem 1 from
column orthogonality and diagonal Kraus completeness on all powers,
the Fourier row and coefficient identities and normalized mass of
one block, and the integer allocation in Theorem 10. The operational
interpretation, protocol iteration, spectral extensions and limiting
arguments are in prose. The small circuit is independently checked
in the eighth roots of unity and by an optional statevector simulation.

This is an AI-generated research manuscript. It has not received
independent human peer review. The literature comparison is specific
to the works and versions cited below, without a claim of exhaustive
priority verification.

#pagebreak()
= References

== Pure-state transformations and spectral comparison

#result[\[JV\]][
  Asger Kjærulff Jensen and Péter Vrana.
  #link("https://arxiv.org/abs/1807.05130")[*The asymptotic spectrum of LOCC transformations.*]
  arXiv:1807.05130. We use the semiring and its Strassen preorder in
  §2, including Propositions 2.14 and 2.15. See Theorems 2.16 and
  3.1 for the spectrum and the homogeneity convention.
]

#result[\[BV\]][
  Dávid Bugár and Péter Vrana.
  #link("https://arxiv.org/abs/2208.14438")[*Interpolating between Rényi entanglement entropies for arbitrary bipartitions via operator geometric means.*]
  arXiv:2208.14438. Corollary 3.25 gives the subsemiring extension
  used twice in Theorem 7. Its hypotheses apply to the ambient
  LOCC semiring.
]

#result[\[BV2\]][
  Dávid Bugár and Péter Vrana.
  #link("https://arxiv.org/abs/2409.01130")[*Error exponents for entanglement transformations from degenerations.*]
  arXiv:2409.01130. Related work on the probability cost of
  transforming algebraic constructions into protocols.
]

#result[\[V\]][
  Péter Vrana.
  #link("https://arxiv.org/abs/2507.13778")[*Error exponents for tripartite-to-bipartite entanglement transformations.*]
  arXiv:2507.13778. The source and target formats considered there
  are different from the four-party, two-link format here.
]

== Matrix norms and arithmetic tensor geometry

#result[\[IW\]][
  Martin Idel and Michael M. Wolf.
  #link("https://arxiv.org/abs/1408.5728")[*Sinkhorn normal form for unitary matrices.*]
  arXiv:1408.5728, Theorem 2. We apply their diagonal-unitary
  normalization to the no-message part of Theorem 10.
]

#result[\[FLZ\]][
  Shmuel Friedland, Lek-Heng Lim and Jinjie Zhang.
  #link("https://arxiv.org/abs/1711.10595")[*An elementary and unified proof of Grothendieck's inequality.*]
  arXiv:1711.10595, equation (1), complex case.
]

#result[\[MI\]][
  Nan Ma and Prakash Ishwar.
  #link("https://arxiv.org/abs/0908.3512")[*The Infinite-message Limit of Two-terminal Interactive Source Coding.*]
  arXiv:0908.3512. Related least-majorant arguments for interactive
  classical communication.
]

#result[\[C\]][
  Erik Christensen.
  #link("https://arxiv.org/abs/2505.24670v2")[*The Schur multiplier norm and its dual norm.*]
  arXiv:2505.24670v2. See the formula with diagonal majorants for
  the self-adjoint case. Lemma 3 gives the rectangular version
  directly from the vector optimization.
]

#result[\[EUC\]][
  OpenAI.
  #link("https://github.com/openai/math/tree/main/preprints/Euclidean-geometry-in-the-asymptotic-spectrum-of-tensors-November-24-2026")[*Euclidean geometry in the asymptotic spectrum of tensors.*]
  Release of 24 November 2026. Proposition 5.2 gives the copying
  construction inspiring the local equation used in Section 3.
]

#result[\[ATG\]][
  OpenAI.
  #link("https://github.com/openai/math/tree/main/preprints/Arithmetic-tensor-geometry-December-11-2026")[*Arithmetic tensor geometry.*]
  Release of 11 December 2026. See Corollary 4.1 for the inequality
  on readable labels in the ordinary spectrum.
]

#result[\[E\]][
  Tokuhiro Eto.
  #link("https://hexagonmath.org/pdf/2612.04265v2")[*The Integers We Thought We Knew. Arithmetic Tensor Geometry through the Proofs of Alpöge and OpenAI.*]
  Hexagon 2612.04265v2, 20 December 2026, §7.6 and Appendix C.
  The parameter there concerns algebraic extraction with
  subexponential direct sums.
]
