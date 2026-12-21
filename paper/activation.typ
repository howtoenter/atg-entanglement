#import "style.typ": *
#show: paper.with([Bell-pair distillation from cluster states], "Optimal Bell-pair distillation from differently assigned cluster states", version: "1.1")
#set par(leading: .83em, spacing: .96em)
#let gm = $Gamma$
#let diag = math.op("diag")
#let psi = $Psi$
#let fset = $cal(F)$

#front([Optimal Bell-pair distillation from differently assigned cluster states],
  [A finite yield formula and a simplex in the multipartite LOCC spectrum],
)[
  Three four-qubit cluster states can produce five perfect Bell pairs
  deterministically, if the three copies are assigned to the four
  laboratories in three different ways. For any multiset of the three
  assignments, with total size $m$ and largest multiplicity $M$, the
  maximum total yield is $2m-M$. A fidelity inequality proves optimality
  even with separable operations and a choice of receivers depending on
  the measurement record. In contrast, processing the three types
  separately gives at most $m$ pairs, even asymptotically.
  The argument extends to a family of multipartite Fourier states for
  which joint processing can almost double the yield. We also determine
  an exact projection of the asymptotic LOCC spectrum. After fixing the
  scalar exponent and all weighted shared-label values, the three
  cluster values in logarithmic coordinates fill a tetrahedron.
  Its vertices come from matrix norms and its interior from complex
  interpolation. A test with three local settings witnesses joint
  processing in the five-pair example. We optimize it in an explicit
  Pauli model and give a noise-dependent distillation rate.
]

= The assignment matters

Four laboratories $A,B,C,D$ receive one qubit each from each of several
sources. There is no extra entanglement. They may perform joint quantum
operations on qubits within one laboratory and exchange classical
messages. The task is to extract as many independent perfect Bell pairs
as possible, each between two different laboratories.

#image("figures/packing.svg",width:100%,alt:"Each input has a coupled pair of links, one of the three perfect matchings on four vertices. Joint processing leaves the five independent links other than AD.")

Each input is prepared by making two Bell pairs on the indicated matching
and applying a controlled sign between the two pairs. The controlled sign
is part of source preparation. Applying a Hadamard at the unused end of
each pair gives the path graph state. Reassigning the four registers
changes which laboratories have to cooperate.

#pagebreak()
== The yield formula

Use a general alphabet of size $d>=2$ with addition and multiplication
modulo $d$. Write $omega=exp(2 pi upright(i)/d)$. For a set $S$ of
laboratories write $|x⟩_S=⨂_(j in S)|x⟩_j$. A split
$P=X|Y$ is an unordered partition of all laboratories into two sets,
each of size at least two. Define
$
  psi_(P)(d) = 1/d sum_(x,y in ZZ slash d ZZ) omega^(x y) |x⟩_X |y⟩_Y .
$ <source>
A shared label is the normalized state
$G_(S,d)=d^(-1/2)sum_x |x⟩_S$ with $|S|>=2$ and trivial factors
elsewhere. For two readers this is an EPR pair of dimension $d$.
For four laboratories the splits are
$
   P_1=A B|C D, quad P_2=A C|B D, quad P_3=A D|B C.
$
They give exactly the inputs above for $d=2$.

#frame[
  *Theorem 1 (four laboratories).* Given $n_i$ copies of each
  $psi_(P_i)(d)$, put $m=sum_i n_i$ and $M=max_i n_i$.
  With freely chosen receivers the largest number of $d$-dimensional
  EPR pairs obtainable deterministically by LOCC is
  $
      K=2m-M .
  $ <yield>
  More generally, on record $l$, specify a product of shared labels
  with product of dimensions $D_l$. Let $p_l$ be the probability of
  this record and $F_l$ its squared fidelity to the specified target.
  For any trace-nonincreasing separable instrument,
  $
       sum_l p_l F_l D_l <= d^K .
  $ <moment>
  For a fixed total of $L$ requested $d$-dimensional pairs with a
  free choice of links, the optimal deterministic squared fidelity
  is $min(1,d^(K-L))$.
]

For the last assertion retain $L$ of the $K$ pairs if $L<=K$.
Otherwise append $L-K$ product states $|0,0⟩$, each with squared
overlap $1/d$. The upper bound follows from @moment.
The formula concerns the total yield. Requiring particular
multiplicities on individual links can give a different problem.

#pagebreak()
== Meaning of the bound

A product of shared labels may have several factors on the same
set or on overlapping sets. A target with no labels has $D_l=1$.
The instrument is a family of completely positive maps indexed by
$l$, each given by product Kraus operators. The sum of all effects
is at most the identity. Refining a record into its Kraus indices
preserves $p_l F_l$ after summation, since each target is pure.
We use the same target on all refinements of a given record.
Unused systems can be discarded locally. Thus it suffices to
work with a finite collection of product operators, one per record.
The bounds pass to limits of protocols with fixed finite outputs.
For countably many records the bound on all finite subsums suffices.

If the exact yield is random, say $L_l$ pairs, @moment implies
$
  EE d^(L_l) <= d^K, quad EE L_l <= K, quad
  pr[L_l>=K+j] <= d^(-j).
$ <tail>
Here all runs are accounted for, including failures with zero yield.
For imperfect outputs the total success probability times conditional
fidelity on records requesting at least $K+j$ pairs is at most $d^(-j)$.
The expected-yield inequality uses Jensen's inequality.

In particular, $n$ copies of any one assignment supply at most $n$
pairs deterministically, even allowing a choice of receivers on each
record. Taking many copies with fidelity tending to one does not
increase the rate. Grouping the three types together gives $5n$
pairs from counts $(n,n,n)$, versus $3n$ by independent distillation.
The increase persists after regularizing each of the individual
resources.

#result[Relation to previous tasks][
  Smolin, Verstraete and Winter \[SVW\] study entanglement of
  assistance. Yang and Eisert \[YE\] give a combing protocol with
  one distinguished party. Fortescue and Lo \[FL\] study distillation
  when the recipients may vary. Here we count all pairs on the
  output graph, including disjoint links. For example the five-pair
  output has maximum vertex degree three. The upper bound permits
  a record-dependent graph even though a fixed one attains it.
]

The proof of Theorem 1 uses only the finite protocol in Section 2
and the elementary Hilbert-space estimate in Section 3. The spectral
and interpolation arguments are separate.

#pagebreak()
= One lost label for a group of sources

Consider a family of distinct splits on $k$ laboratories. Choose an
orientation $P_i=X_i|Y_i$ of each so that

+ some laboratory $a$ belongs to every $X_i$, and
+ $X_j$ meets $Y_i$ for every $j!=i$.

Equivalently the sets $X_i$ have a common member and form an
antichain under inclusion. The three four-party splits have these
properties by taking the sides containing $A$. Any nonempty
subfamily inherits the properties.

#result[Lemma 2 (one group)][
  With one copy of each of $r>=1$ such sources and any chosen
  index $p$, a deterministic LOCC protocol gives
  $
    ⨂_i psi_(P_i)(d)
      arrow.r ⨂_(i != p) G_(X_i,d) ⊗ ⨂_i G_(Y_i,d).
  $ <group>
  All $2r-1$ surviving labels are independent.
]

#proof[
  Write $x_i,y_i$ for the letters on $X_i,Y_i$.
  For each ordered pair $j!=i$ choose one laboratory in
  $X_j ∩ Y_i$ and there apply the diagonal phase
  $omega^(x_j y_i)$. The original phase together with these gates is
  $
     omega^(sum_i x_i y_i + sum_(i != j) x_j y_i)
       = omega^((sum_j x_j)(sum_i y_i)).
  $ <phase>
  At $a$ replace its register $x_p$ by $t=sum_i x_i$
  reversibly, retaining the other letters. Measure $t$ and send it
  to one reader of each $y_i$. Apply the local phases
  $omega^(-t y_i)$ there. All coupling phases are gone.
  Conditioned on $t$, the remaining variable $x_p$ in the other
  laboratories equals $t-sum_(j != p) x_j$.

  Measure all remaining copies of $x_p$ in Fourier bases with
  entries $omega^(s_j x_p)/sqrt(d)$. Let $s$ be the sum of
  these outcomes. At $a$ apply $omega^(s x_j)$ to each retained
  $x_j$. The residual phase is $omega^(s t)$, constant on the record.
  Every assignment of the retained letters determines exactly one
  original word given $t$. The magnitudes are constant, proving
  @group after normalization.
]

#result[Three binary inputs][
  Take $X_1=A B$, $X_2=A C$, $X_3=A D$ and $p=3$.
  The six phase gates in @phase are two controlled signs per
  laboratory at $B,C,D$. Laboratory $A$ uses two controlled
  additions to compute $t$ on its third wire, and $D$ measures its
  third wire in the Hadamard basis. The two measured wires are the
  only ones consumed. Each of the four records has probability $1/4$.
]

#pagebreak()
== Multiple copies

Suppose now that the number of copies of type $i$ is $n_i$.
For $j=1,...,M$ form a group containing the $j$th copy of every
type for which $n_i>=j$. A group of size $r$ loses one label in
Lemma 2. The total is therefore $2m-M$. If a label has more than
two readers, any two can keep it as a pair. Each other reader
measures in the Fourier basis and communicates the outcome
for a phase correction at a remaining reader.

#image("figures/schedule.svg",width:100%,alt:"With multiplicities 5, 3, 2 the groups produce 5, 5, 3, 1 and 1 pairs. The rows list the surviving edges of each type.")

Here the last type in each column supplies the lost label.
The total is 15 pairs. The output multiplicities are
$3$ on $A B$, $5$ on $C D$, $2$ on $A C$, $3$ on $B D$ and $2$ on $B C$.
All are guaranteed, with no postselection.

#result[Theorem 3 (many laboratories)][
  Under the common-member and antichain assumptions, Theorem 1
  holds with any number of types and with $M=max_i n_i$. The
  inequality @moment holds for *every* collection of distinct splits
  with multiplicities, even without the two assumptions.
]

For instance, for fixed $k$ take all sets of a fixed size $u$
containing laboratory 1, with $2<=u<=k-2$. There are
$r=binom(k-1,u-1)$ such types. Each in isolation gives one pair
per copy. One of each together gives $2r-1$ pairs. The ratio
$2-1/r$ tends to two for growing $k$ with $u$ near $k/2$.
For these statements we still need the upper bound, proved next.

The local phase gates commute. The measurements of $t$ and of the
other copies of $x_p$ may be performed in parallel after all phase
gates and the reversible change at $a$. Only the final single-letter
corrections depend on the records.

#pagebreak()
= A finite converse with a choice of output graph

A basis word of the target lists one letter for each shared label.
The local word at a laboratory lists the letters it reads. Each label
is read at least twice and all combinations are allowed. With
$D$ combinations, the target is the uniform superposition of these
$D$ distinct product basis words.

== Contracting one side of a cut

Place the laboratories on two sides $U,V$. Call labels whose readers
meet both sides crossing labels. For an assignment $z$ of the crossing
letters and an assignment $i$ of all labels internal to $U$, write
$(z_j,i_j)$ for their restrictions to laboratory $j in U$.
Use the one-element alphabet for an empty list.

#result[Lemma 4 (one side)][
  For any array of local vectors $v_j$ on side $U$,
  $
    sum_z (sum_i product_(j in U) abs(v_(j)(z_j,i_j)))^2
        <= product_(j in U) norm(v_j)_2^2 .
  $ <side>
  In particular, the inner sum may use complex coefficients of
  modulus at most one multiplying the products before the absolute
  value of the sum is taken.
]

#proof[
  Hold $z$ fixed. Sum over a single internal letter with the others
  fixed. Apply Cauchy–Schwarz to two of its readers and bound the
  maximum of each additional reader's factor by its Euclidean norm
  on that letter. This replaces each incident vector by its norm on
  the eliminated coordinate. Iterating and squaring gives the bound
  $
      product_(j in U) sum_(i_j) abs(v_(j)(z_j,i_j))^2
  $
  for the summand at $z$. The map $z mapsto (z_j)_(j in U)$ is
  injective because every crossing label has a reader in $U$.
  Sum over independent local choices of all $z_j$ to obtain an
  upper bound which factors as the right side of @side.
]

We will also use the same inequality for a disjoint union of such
supports on disjoint local spaces at *every* laboratory. Regard the
summand index as an extra crossing label. At fixed index apply the
proof above inside that summand. The local block indices in the last
step can again be summed independently. No bound depends on the number
of labels or on the cardinalities of the two sides.

#pagebreak()
== The contribution of the most frequent assignment

Choose an assignment $P=U|V$ occurring $M$ times. Write $N=d^M$
and group its copies. The input on those registers has matrix $W/N$,
where $W$ is a tensor power of the Fourier matrix, with
$W^dagger W=N I$. The row word $x$ appears at all laboratories
on side $U$ and the column word $y$ at all laboratories on $V$.
Expand the rest of the input on product basis vectors labelled $t$.
There are $R=d^(2(m-M))$ such words, with coefficients $c_t$
satisfying $sum_t abs(c_t)^2=1$.

Fix a single word $t$ for now. For an operator
$K_l=⨂_j K_(l,j)$ define $v_(l,j,x)$ on side $U$ to be the column
of $K_(l,j)$ at the input word formed by $x$ and the local part
of $t$. Define $v_(l,j,y)$ on the other side likewise. Put
$
  A_(l)(x)=product_(j in U) norm(v_(l,j,x))_2, quad
  B_(l)(y)=product_(j in V) norm(v_(l,j,y))_2 .
$
Diagonal entries of $sum_l K_l^dagger K_l <= I$ give
$
     sum_l A_(l)(x)^2 B_(l)(y)^2 <= 1 quad "for every" x,y .
$ <diag>
The receivers, labels and dimensions may depend on $l$.

For each such record define
$
  a_(l)(z,x)=sum_i product_(j in U) v_(l,j,x)(z_j,i_j)
$
and define $b_(l)(z,y)$ using the internal letters on $V$.
Lemma 4 gives
$
  sum_z abs(a_(l)(z,x))^2 <= A_(l)(x)^2, quad
  sum_z abs(b_(l)(z,y))^2 <= B_(l)(y)^2 .
$ <vectors>
The overlap with the target, multiplied by $sqrt(D_l)$, is
$
    S_(l t)= 1/N sum_(z,x,y) a_(l)(z,x) W_(x y) b_(l)(z,y) .
$ <raw>
The factor $sqrt(D_l)$ removes the normalization of the target. Each
term in the sum is simply the product of the local matrix entries for
one input and one output word, times its source amplitude.

#pagebreak()
By Cauchy–Schwarz and the operator norm $sqrt(N)$ of $W$ acting
separately at each $z$,
$
 abs(S_(l t))^2
   &<= 1/N (sum_(z,x) abs(a_(l)(z,x))^2)
             (sum_(z,y) abs(b_(l)(z,y))^2) \
   &<= 1/N sum_(x,y) A_(l)(x)^2 B_(l)(y)^2 .
$
Sum over $l$ using @diag. There are $N^2$ pairs $x,y$, so
$sum_l abs(S_(l t))^2 <= N$. Finally restore the other sources.
$
  sum_l p_l F_l D_l
    &= sum_l abs(sum_t c_t S_(l t))^2 \
    &<= sum_(l,t) abs(S_(l t))^2
     <= R N = d^(2m-M) .
$ <converse>
This proves the upper bound for Theorems 1 and 3. The empty input
has the same proof with $N=R=1$ and any nontrivial cut. The
assumptions about orientations were needed only for Lemma 2.
#box[$square.stroked$]

== Checks and variations

The calculation uses column orthogonality only on the most frequent
assignment. Thus it applies there to any complex Hadamard matrix,
meaning a square matrix with entries of modulus one and orthogonal
columns. The other sources enter only through the number of product
words in their expansions and their normalization.

For a group of two assignments the construction also works with
arbitrary complex Hadamard phases. At the common laboratory measure
$t=x_1+x_2$ as above. Given $t$, the other letter determines $x_i$
at a site that reads $y_i$. It can cancel the entire phase for the
$i$th assignment. Remove the remaining copies of the discarded
letter as in Lemma 2. In groups of size three or more the product
identity @phase uses the character form of the phases.

For $n$ copies of a single assignment and *any* receiver graph we
obtain $P F<=d^n/D$ at target dimension product $D$. This strengthens
the two prescribed links version of the bound in \[L, Theorem 1\].
The finite proof above does not use a classification of LOCC protocols
or theorems about asymptotic spectra.

#pagebreak()
= What shared labels fail to determine

A spectral point assigns one nonnegative real number to each
unnormalized $k$-party pure state. We use the LOCC spectrum of
Jensen and Vrana \[JV\]. Addition is coherent direct sum, with
disjoint blocks at every party. Multiplication is tensor product
grouped by party. Equivalence is up to local isometries, allowing
unused dimensions. A spectral point is a monotone semiring
homomorphism preserving zero and one. If an LOCC conversion takes
the input to the stated pure output including its squared norm,
the output value cannot exceed the input value.

Fix $1/2<=alpha<1$ and put $beta=1-alpha$. Consider the set
$fset_alpha$ of all such points $f$ satisfying
$
 f(sqrt(t) phi) &= t^alpha f(phi) quad (t>0), \
 f(sum_i a_i |i⟩_S) &= sum_i abs(a_i)^(2 alpha)
           quad (abs(S)>=2).
$ <fixed>
The second constraint includes every finite list of complex amplitudes
and every eligible set of readers, with trivial factors elsewhere.
In particular $f(G_(S,d))=d^beta$. Single-reader states are product
vectors, whose values follow from the scalar law.

#frame[
  *Theorem 5 (exact projection).* Let $P_1,...,P_r$ satisfy the
  assumptions of Lemma 2, fix $d>=2$, and put
  $
     lambda_(i)(f)=2-1/beta log_d f(psi_(P_i)(d)).
  $ <coordinates>
  Then
  $
    { (lambda_(1)(f),...,lambda_(r)(f)) : f in fset_alpha }
      = {lambda in RR^r : lambda_i>=0, sum_i lambda_i<=1}.
  $ <simplex>
  For any chosen vector on the right there is a *single* spectral
  point with those coordinates simultaneously for every $d>=2$.
  In four parties the image for all three assignments is a solid
  tetrahedron.
]

We assert surjectivity of this evaluation map. A continuous choice
of extensions to all pure states is not required. At $alpha=1$
the logarithmic normalization degenerates, so that endpoint is
excluded.

#pagebreak()
== The necessary inequalities

One can make $psi_(P_i)(d)$ from a single common $d^2$-letter state
on all laboratories. Write the common letters as $(x,y)$, attach
the phase at one laboratory, and erase the unwanted copies of each
letter by Fourier measurements and corrections. Conversely, one
can deterministically obtain a single $d$-letter label from the
source. Thus
$
   d^beta <= f(psi_(P_i)(d)) <= d^(2 beta) .
$
Apply monotonicity to Lemma 2 with one of each source. The output
has value $d^((2r-1)beta)$, and the input has value
$d^((2r-sum_i lambda_i)beta)$. This proves all inequalities in
@simplex.

== Strategy for the converse inclusion

All our constructions are initially on a subsemiring. A *support*
in this section consists of a list of independent letters each read
at least twice, with the local word listing exactly the letters read
there. We also allow finite direct sums of these supports on
disjoint local blocks at every laboratory. The state coefficients on
the indicated support can be arbitrary, including zero. In particular
they need not factorize over the letters. Tensoring two supports pairs
their blocks and concatenates the lists. This defines a subsemiring
of the pure states, including scalar states.

We will assign a norm $N_E$ to each such coefficient space
$CC^E$. Call these norms compatible with instruments if, for every
input $c$ on $E$ and every collection of product Kraus operators
as in Section 1.2,
$
    sum_l N_(E_l)(T_l c)^2 <= N_(E)(c)^2 .
$ <contract>
Here $T_l$ applies the operator and selects the coordinates of
an arbitrary allowed output support $E_l$. This selection merely
reads entries for the estimate. The operation can have nonzero
coefficients outside $E_l$.

For a pure conversion to a nonzero state $b$, the refined successful
outputs are all multiples $s_l b$ with $sum_l abs(s_l)^2>=1$
when norms are included in the order. Hence @contract implies
$N(b)<=N(c)$. Local isometries in both directions prove that the
norm is independent of the chosen support representation, including
changes of basis, whenever @contract holds.

#pagebreak()
Suppose also that the norm is multiplicative on pure tensor
products, has the usual modulus on scalars, and satisfies
$
   N_(E ⊕ E')(c ⊕ c')^p=N_(E)(c)^p+N_(E')(c')^p,
   quad p=2 alpha.
$ <sumnorm>
Then $N^p$ defines a spectral point on the subsemiring. The LOCC
order on the whole semiring is a Strassen preorder by
\[JV, Propositions 2.14 and 2.15\]. The extension theorem
\[BV, Corollary 3.25\] extends the point to the whole spectrum.
The scalar exponent is fixed by the values on scalars.
We therefore need only produce the stated norms and calculate their
values on the desired test states.

= Norms for the vertices

We first work at $p=1$. The ordinary $ell_1$ norm of the
coefficient list satisfies @contract. Indeed the sum of the
absolute output coefficients from any one input word is bounded by
the product of the local column norms. This follows by eliminating
all letters as in Lemma 4, with the block index eliminated last.
The Euclidean norm over records of these products is at most one
by the diagonal Kraus constraint. Sum over the input words using
the triangle inequality in this Euclidean space. Multiplicativity
and the $ell_1$ direct sum rule are immediate.

== A norm from a split

Fix an arbitrary split $P=U|V$. In each block, fix the crossing
letters $z$ and write the coefficient matrix on the two lists of
internal letters as $C_z$, with internal letters of $U$ indexing
rows. Include the block index in $z$. We define
$
 N_(P)(c) = sum_z gm(C_z), quad
 gm(C) = max_(norm(u_i),norm(v_j)<=1)
            abs(sum_(i,j) C_(i j) ⟨u_i,v_j⟩) .
$ <norm>
The maximum is over vectors in a common complex Hilbert space.
Inner products are conjugate linear on the left. This is the dual
Schur multiplier norm, also written $gamma_2^*$. Unit-ball witnesses
can be taken in dimension equal to the total number of row and column
indices. For a single row or column this norm is the sum of absolute
entries.

#pagebreak()
#result[Lemma 6 (the split norm)][
  The norm $N_P$ satisfies @contract, the $ell_1$ direct sum rule
  and multiplicativity. Its dual norm is submultiplicative on pure
  products of coefficient functionals.
]

#proof[
  We first recall the required matrix facts, as in \[L, Lemma 3\].
  There are probability vectors $mu,nu$ such that, for all vector
  families,
  $
   abs(sum_(i,j) C_(i j) ⟨a_i,b_j⟩)
    <= gm(C) sqrt(sum_i mu_i norm(a_i)^2) sqrt(sum_j nu_j norm(b_j)^2).
  $ <scaling>
  For completeness, maximizing the real part in @norm over the
  Gram matrix of the two families is a semidefinite program with
  diagonal bounded by one. Its dual, after conjugation and changing
  sign on the second block, minimizes
  $
    (sum_i r_i + sum_j s_j)/2
     quad "subject to" quad
       mat(diag(r), C; C^dagger, diag(s)) ⪰ 0 .
  $
  The dual variables for the diagonal constraints are $r_i/2,s_j/2$.
  Both programs are strictly feasible, by a small multiple of the
  identity in the primal and large diagonals in the dual. The optimum
  is attained. For a nonzero matrix, inverse rescaling of $r,s$
  balances their sums to $gm(C)$. Zero diagonal entries correspond
  to zero rows or columns. On the remaining indices the Schur
  complement makes
  $diag(r)^(-1/2) C diag(s)^(-1/2)$ a contraction.
  Dividing each weight vector by $gm(C)$ gives @scaling by
  Cauchy–Schwarz. The zero case is immediate.

  Tensor products of these scaled contractions prove
  submultiplicativity of $gm$, and tensor products of vector
  witnesses give the reverse bound. The unit ball of its dual,
  with the bilinear coefficient pairing, consists of the matrices
  $(⟨u_i,v_j⟩)_(i j)$ from @norm. Indeed this set is compact,
  balanced and convex by taking orthogonal sums of scaled witnesses.
  Use finite-dimensional polarity. Tensoring the witnesses also
  gives submultiplicativity for the dual.

  The slices on a product support are the Kronecker products of the
  corresponding slices. The norm is their $ell_1$ sum and its dual
  uses a maximum. The product assertions follow. A direct sum gives
  separate slices by construction.

  #pagebreak()
  It remains to prove @contract. By the triangle inequality in the
  Euclidean space of record norms it suffices to take one input slice
  with matrix $C$. Its row and column assignments are denoted by
  $x,y$. At each record $l$ write $P_(l z)(i,x)$ for the product of
  local matrix entries on $U$, with output crossing word $z$ and
  internal word $i$ as in Lemma 4. Define $Q_(l z)(j,y)$ on $V$.
  The output slice on the selected support has matrix
  $
      P_(l z) C Q_(l z)^top .
  $
  Choose vector witnesses $u_(l z i),v_(l z j)$ independently for each
  slice with real nonnegative objective, and form the vectors
  $
    a_(l x) &= ⨁_z sum_i overline(P_(l z)(i,x)) u_(l z i), \
    b_(l y) &= ⨁_z sum_j Q_(l z)(j,y) v_(l z j).
  $
  The direct sums are over the crossing words of the *output*.
  Lemma 4 and the triangle inequality give
  $norm(a_(l x))<= A_(l)(x)$ and $norm(b_(l y))<= B_(l)(y)$ using
  the products of local column norms defined as in Section 3.2.
  Thus @diag holds for the squared vector norms as well.
  For each record the sum of the optimized objectives is exactly
  $sum_(x,y) C_(x y) ⟨a_(l x),b_(l y)⟩$. Square @scaling and sum
  over $l$, keeping the same weights for the input slice. The
  result is at most
  $
    gm(C)^2 sum_(x,y) mu_x nu_y sum_l A_(l)(x)^2 B_(l)(y)^2 <= gm(C)^2.
  $
  This proves @contract.
]

== Values on the test states

For a weighted label on any set of two or more readers, $N_P$ is
the $ell_1$ norm of its amplitudes. The label either crosses the
split or gives a matrix with a single row or column. For the
Fourier source on the same split, $N_(P)(psi_(P)(d))=sqrt(d)$.
Uniform weights in @scaling work by the Fourier norm, and one can
use standard basis vectors for rows and normalized conjugate columns
for the column witnesses. For a different split $Q$, at least one
of its two labels crosses $P$. Its slices have at most one varying
internal label. Consequently $N_(P)(psi_(Q)(d))=d$.

#pagebreak()
= Interpolation and the interior

For each support $E$ consider two norms $N_0,N_1$ on its coefficient
space. We suppress the subscript $E$ where convenient. We use
finite-dimensional complex interpolation with parameter $0<theta<1$.
For clarity, the interpolated norm $N_(theta)(c)$ is the infimum of
the maximum boundary norm of a bounded continuous vector function
on the strip $0<=Re z<=1$, holomorphic inside and taking value
$c$ at $theta$. Each line $Re z=j$ uses $N_j$.
The convention requiring decay at vertical infinity gives the same
infimum by multiplication by $exp(epsilon(z-theta)^2)$ with
$epsilon$ tending to zero.

We use isometric duality for complex interpolation in finite dimension
\[CI\]. The dual of $N_theta$ is the interpolation of the two dual
norms on the common dual space. The required spaces have the same
underlying vector space with equivalent norms, so are regular and
reflexive. Pairings with the dual here are complex bilinear.

#result[Lemma 7 (interpolation of coefficient norms)][
  Suppose both endpoint families satisfy @contract, multiplicativity,
  scalar normalization and dual submultiplicativity as in Lemma 6.
  Assume the direct sum rules are @sumnorm with exponents $p_0,p_1$
  respectively, $1<=p_j<=2$. The interpolated family has all the
  same properties, with exponent $p$ defined by
  $
      1/p = (1-theta)/p_0 + theta/p_1 .
  $ <exponent>
]

#proof[
  Apply the tensor product map to a pair of interpolating functions.
  Submultiplicativity at the endpoints gives the same upper bound
  at $theta$ by the definition. The same argument on dual functions
  gives dual submultiplicativity, using isometric duality. For the
  lower bound on a product take the product of norming functionals
  of the two factors. Its norm is at most one by this dual estimate.
  Thus the product norm is exact. Scalars keep their absolute value
  by the three-lines theorem.

  To see @contract, take a function for the input and apply the
  linear maps $T_l$ to it. For arbitrary dual test vectors on the
  output spaces take interpolating dual functions with boundary
  bounds arbitrarily close to their dual norms at $theta$.
  Sum the pairings with the $T_l$ images. At each boundary point
  @contract and Cauchy–Schwarz bound the modulus by the input
  boundary norm times the Euclidean norm of the dual bounds.

  #pagebreak()
  Apply the three-lines theorem, take infima and then optimize the
  tests over the Euclidean sum of the dual spaces. This gives
  @contract for $N_theta$.

  For the direct sum rule, the following argument works for any
  finite number of summands. Write $a_i=N_(theta)(c_i)$ and normalize
  $sum_i a_i^p=1$. Omit zero components. Take interpolating functions
  for $c_i/a_i$ of boundary norms at most $1+epsilon$ and multiply
  the $i$th one by
  $
     a_i^(p((1-z)/p_0+z/p_1)).
  $
  On the line $Re z=j$ the $ell_(p_j)$ norm of these factors is
  one. At $theta$ the values are $c_i$, giving the desired upper
  bound after $epsilon$ tends to zero. The same bound on the dual
  direct sum uses the conjugate exponents, with $1/infinity=0$.
  If both dual exponents are infinite just use the maximum boundary
  bound. Duality then gives the reverse primal inequality.
]

== Proof of Theorem 5

First interpolate the $ell_1$ norm and the norms $N_(P_i)$ to use
the barycentric weights
$
  1-sum_i lambda_i, quad lambda_1,...,lambda_r .
$
Omit zero weights. Combine the first two with their relative weights,
then interpolate the result with the next norm in the ratio of the
combined weight to the next weight, and so on. We need no independence
of the order for arbitrary coefficient lists.

On a Fourier test state $v=psi_(P_i)(d)$ the interpolation takes
exact geometric means of the endpoint values. To verify this, use
the common dual functional $h(c)=⟨v,c⟩$ in its two-letter support.
It satisfies $h(v)=1$ and
$
    N^ast (h) = 1/N(v)
$ <norming>
at each of the initial norms. For $ell_1$ this follows from the
constant modulus $1/d$ of the entries. For $N_(P_i)$ the conjugate
Fourier matrix divided by $sqrt(d)$ is a vector witness, giving the
required upper bound, with equality on $v$. For the other split
norms the entire two-letter space has the $ell_1$ norm.

#pagebreak()
For any two endpoints, the interpolated value on a fixed vector is
at most the weighted geometric mean of the two norms. Multiply the
constant function by $(N_(0)(v)/N_(1)(v))^(z-theta)$ to see this for
$v!=0$. The dual geometric upper bound on $h$ then gives the
matching lower bound on $v$ and preserves @norming. Induction yields
the value $d^(1-lambda_i/2)$ after the first interpolations.

Finally interpolate this norm with the ordinary coefficient
$ell_2$ norm, which satisfies @contract by the Kraus constraint
and has the required product properties on both sides of duality.
Take $theta=2-1/alpha$, omitting this step at $alpha=1/2$.
The identity @exponent gives $p=2 alpha$. The Hilbert norm of $v$ and
its dual norm on $h$ are both one. Therefore the resulting value
after taking the $p$th power is
$
    (d^((1-lambda_i/2)(1-theta)))^(2 alpha)
       = d^((2-lambda_i)(1-alpha)) .
$ <interpolated>
On the support of a single shared label the initial norms were
all $ell_1$. Interpolation with $ell_2$ gives $ell_p$ by the same
finite direct sum argument applied to single coordinates. Hence the
$p$th power has all the prescribed values in @fixed.

Apply the extension theorem as in Section 4.2. All test states, of
every alphabet size, already lie in the subsemiring before extension.
This proves Theorem 5. #box[$square.stroked$]

== Additional consequences

For $k$ parties there are $2^(k-1)-k-1$ unordered splits with both
sides of size at least two. The construction of the norms and their
interpolation works even for the entire list. Thus the image of the
fixed-value family on *all* these tests contains a simplex of that
dimension. The common-member antichain assumption is used to give
the reverse inclusion for the designated subfamilies.

The same constructed points work on sources obtained by replacing
the Fourier matrix by any complex Hadamard matrix. Indeed the two
norm and dual norm evaluations use only orthogonality and constant
moduli. The exact simplex upper bound for three or more test states
has only been shown here under the phase and incidence assumptions
of Lemma 2.

#pagebreak()
#include "witness.typ"

#pagebreak()
= Scope and reproducibility

The total number of pairs in Theorem 1 is optimized over the
receiver graph. With three equal assignments one can deterministically
get three Bell pairs. The probability of obtaining four on a
specified two-link graph is a separate question, studied in \[L\].
With three different assignments one can deterministically get five.
Theorems 1 and 3 are ideal statements. Section 7 studies noise
in the five-pair protocol under separately stated assumptions.

The examples give a finite violation of additivity of the *regularized
total EPR yield* in the sense of total rates discussed by Fortescue and
Lo \[FL\]. For qubits, on an input block $rho$ here define this yield
as the supremum of rates $R$ for which $n$ blocks give at least
$n R-o(n)$ Bell pairs with squared fidelity tending to one. The links
may be freely chosen. Each source alone has yield one. The same
converse applied to $n$ copies of the entire multiset gives yield
exactly $2m-M$ per block, including when the links may vary by
record but the requested number is guaranteed. This statement does
not address protocols that attach arbitrarily many low-fidelity
outputs to rare records and then average the raw number requested.

The algebraic copying question motivating \[L\] comes from
arithmetic tensor geometry \[ATG\]. The direct physical proof here
uses character cancellation and the repeated-label structure.
The extension in Theorem 5 uses a norm on coefficient slices.
Vrana and Zuiddam \[VZ\] interpolate spectral points for ordinary
tensor restriction. Here we interpolate concrete norm families
for the LOCC order, keeping the squared-sum instrument inequality.

#result[Machine checks][
  The file #raw("formal/Activation.lean") imports
  #raw("formal/Probability.lean"). It checks @phase including the
  Fourier correction, the local norm estimate for a pair of
  laboratories given the injective crossing description, and the
  estimate @converse from the contracted diagonal inequality and
  column orthogonality. It also checks the single-record estimate and
  the summation with different permutations of input words in
  Theorem 8. It does not formalize the general elimination
  argument, the operational model, complex interpolation or spectral
  extension.

  The [#link("https://github.com/howtoenter/atg-entanglement/blob/main/circuits/five_pairs.qasm")[OpenQASM circuit]]
  is checked by integer simulation and by an optional Qiskit
  statevector calculation including the conditional gates. The
  scripts test finite examples only. No hardware run is claimed.
]

This manuscript and its checks were generated by an AI assistant.
There has been no independent human peer review or exhaustive
priority verification.

#pagebreak()
= References

#result[\[FL\]][
  Ben Fortescue and Hoi-Kwong Lo.
  #link("https://arxiv.org/abs/quant-ph/0607126")[*Random bipartite entanglement from W and W-like states.*]
  See also
  #link("https://arxiv.org/abs/0709.4059")[*Random multiparty entanglement distillation*], §II, for the distinction between specifying the
  recipients and counting the total number of pairs.
]

#result[\[SVW\]][
  John A. Smolin, Frank Verstraete and Andreas Winter.
  #link("https://arxiv.org/abs/quant-ph/0505038")[*Entanglement of assistance and multipartite state distillation.*]
]

#result[\[YE\]][
  Dong Yang and Jens Eisert.
  #link("https://arxiv.org/abs/0907.4757")[*Entanglement combing.*]
]

#result[\[JV\]][
  Asger Kjærulff Jensen and Péter Vrana.
  #link("https://arxiv.org/abs/1807.05130")[*The asymptotic spectrum of LOCC transformations.*]
  See §2 for the semiring and the preorder, and §3 for scalar
  exponents.
]

#result[\[BV\]][
  Dávid Bugár and Péter Vrana.
  #link("https://arxiv.org/abs/2208.14438")[*Interpolating between Rényi entanglement entropies for arbitrary bipartitions via operator geometric means.*]
  Corollary 3.25 gives the extension theorem used in §4.2.
]

#result[\[CI\]][
  Jöran Bergh and Jörgen Löfström.
  #link("https://www.math.chalmers.se/~bergh/Interpolation.pdf#page=106")[*Interpolation Spaces. An Introduction.*]
  Springer, 1976, §4.5, especially Corollary 4.5.2.
  We use only the finite-dimensional case of duality for the
  complex interpolation method.
]

#result[\[VZ\]][
  Péter Vrana and Jeroen Zuiddam.
  #link("https://arxiv.org/abs/2611.34664")[*The asymptotic spectrum of tensors is connected.*]
  A related interpolation result for a different preorder.
]

#result[\[ATG\]][
  OpenAI. #link("https://github.com/openai/math/tree/main/preprints/Arithmetic-tensor-geometry-December-11-2026")[*Arithmetic tensor geometry.*]
  Release of 11 December 2026, especially Corollary 4.1.
]

#result[\[L\]][
  #link("https://github.com/howtoenter/atg-entanglement/blob/main/paper/locc.pdf")[*Simultaneous EPR extraction under LOCC from four-party states.*]
  Companion research note, 21 December 2026. See Theorems 1, 4,
  7, 10 and 11 for the results on prescribed links.
]

#result[\[TG\]][
  Géza Tóth and Otfried Gühne.
  #link("https://arxiv.org/abs/quant-ph/0501020")[*Entanglement detection in the stabilizer formalism.*]
]

#result[\[DHZ\]][
  Ninnat Dangniam, Yun-Guang Han and Huangjun Zhu.
  #link("https://arxiv.org/abs/2007.09713")[*Optimal verification of stabilizer states.*]
]

#result[\[BDSW\]][
  Charles H. Bennett, David P. DiVincenzo, John A. Smolin and
  William K. Wootters.
  #link("https://arxiv.org/abs/quant-ph/9604024")[*Mixed state entanglement and quantum error correction.*]
]

#result[\[HDM\]][
  Erik Hostens, Jeroen Dehaene and Bart De Moor.
  #link("https://arxiv.org/abs/quant-ph/0510096")[*Hashing protocol for distilling multipartite CSS states.*]
]
