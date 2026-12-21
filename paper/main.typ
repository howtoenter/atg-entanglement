
#import "style.typ": *
#show: paper.with([A fidelity bound for stabilizer states], "A fidelity bound for stabilizer states from arithmetic tensor geometry")

#front([A fidelity bound for stabilizer states from arithmetic tensor geometry],
  [Complementary flags, coherent sums and two simultaneous errors],
)[
  A Gaussian average of logarithmic Schmidt ranks gives the Euclidean spectral
  value of a pure stabilizer state. We show that it also controls squared
  overlap with an arbitrary complex tensor. The loss is the mean width of the
  sites times the logarithm of the inverse fidelity, with sharp coefficient.
  Our main construction splits each finite abelian alphabet along a flag
  of prime indices. A reversed flag on the annihilator gives complementary
  information at every step, even when the alphabet has no compatible vector
  space structure. An averaged contraction identity handles errors without any
  causality assumption on the approximating tensor. We obtain a two-error
  inequality for signed subgroup indicators, a strong converse for coherent
  sums of network states, and a sharp link threshold for two families of
  four-party targets. The results depend on named preprint theorems, including
  the boundary-flux lemma of OpenAI.
]

= A converse for coherent sums

Consider preparing an entangled state by adding amplitudes produced by several
networks. Each network may have a different bottleneck. A cut can certify that
a single network is too small, yet fail to certify any lower bound on the
number of networks. Cancellation makes small but nonzero overlap a further
problem. Our bound first combines the cuts of the *target*, then charges each
branch against the same geometric quantity.

All logarithms are in base two. Place the parties at points $x_j in RR^k$,
$k >= 1$, grouping coincident sites. Write $S = {x_j}$ and let $g$ be a
standard Gaussian in $RR^k$. Define
$
  Delta = sqrt(2 pi) EE_g max_j g dot x_j, quad
  gauss_x (T) = sqrt(2 pi)/2 EE_g integral_RR log r_(T)({j : g dot x_j > u}) dif u ,
$ <gauss>
where $r_(T)(A)$ is the matrix rank of a nonzero tensor flattened across
$A | A^c$. A trivial cut has rank one. The normalization assigns a segment
its length and a planar polygon half its perimeter. Write
$fid(X,T) = abs(⟨X,T⟩)^2 / (norm(X)^2 norm(T)^2)$ for squared fidelity, using
the Frobenius inner product. A pure stabilizer state here is defined by a
maximal Pauli stabilizer on finite abelian group registers, including registers
of composite order.

#frame[
  *Theorem 1 (network form).* Let $T$ be a pure stabilizer state on these
  parties and $X != 0$ a sum of $L$ complex tensor networks. In branch $l$
  an edge $e$ between positions $u_e,v_e$ has dimension $d_e$. Auxiliary sites
  and arbitrary local tensors are allowed. Put
  $b_l = sum_e norm(u_e-v_e) log d_e$. If $Delta>0$, then
  $ fid(X,T) <= sum_(l=1)^L 2^((b_l - gauss_(x)(T))/Delta). $ <branches>
  The same statement holds for a branch prepared from a pure stabilizer
  resource by local linear maps, with its Gaussian value as $b_l$.
]

#pagebreak()
== Interpretation and related results

For $T^(⊗ n)$ the Gaussian value is $n gauss_(x)(T)$. If the cost of every
branch falls short by $n delta$, the fidelity is at most
$L 2^(-n delta/Delta)$. This remains informative when coefficients
are unbounded and a sum involves nearly complete cancellation. Normalization
is applied once to the final sum. In a probabilistic preparation the same
bound applies to a mixture of normalized outputs whenever it holds uniformly
for the pure records, by linearity of fidelity to a pure target. It places no
lower bound on success probability.

For a binary label shared by all sites, take $n$ copies and retain $r$
of the $2^n$ diagonal entries. Each surviving entry is one product
branch of cost zero. The squared fidelity is $r/2^n$, exactly the bound
of Theorem 1. Different placements can give very different bounds, so
one may minimize the right side over placements.

#result[Prior work][
  OpenAI #link("https://github.com/openai/math/tree/main/preprints/Arithmetic-tensor-geometry-December-11-2026")[\[ATG\]]
  establishes the two-error and correlation bounds for products of
  shared indices (Theorems 8.1 and 8.3) and computes the exact spectral
  value of finite abelian subgroup indicators (Appendix A).
  #link("https://hexagonmath.org/pdf/2612.01744v1")[Diao] obtains the
  exact value of stabilizer states and a bound for exact sums.
  #link("https://hexagonmath.org/2612.02102v2")[Zhan] proves an overlap
  inequality for four-party additive erasure resources.
  #link("https://hexagonmath.org/pdf/2612.04691v1")[Wang] proves a
  related inequality for half-rate linear MDS codes. These last two
  works already use dual checks. Their codes can read any designated
  half of the coordinates as the inputs of a tile.
]

Here the input coordinates depend on the direction, and a single cyclic
coordinate can be partly determined. We split coordinates along prime-index
flags and give separate heights to the resulting digits. An identity for
averaged inner products avoids running arbitrary errors as reversible circuits.
An orthogonal decomposition, followed by a tensor-power argument, removes
the need for a group action transitive on the target coefficients. This last
point permits arbitrary phases in the routing example.

== The spectral version

Let $H$ range over ordinary complex spectral systems on the *whole* Euclidean
$k$-flat, normalized to give a binary wire its length. Write
$price(X) = sup_H H(X)$ at the given placement. These are the systems of
\[ATG, Sections 3–5\], with no assumption of uniqueness. We prove the
following strengthening of the network bound.

#result[Theorem 2 (overlap)][
  For a pure stabilizer state $T$ and any $X$ with $f=fid(X,T)>0$,
  $
    price(X) + Delta log(1/f) >= gauss_(x)(T).
  $ <overlap>
  This holds in every positive finite Euclidean dimension. The case
  $Delta=0$ is trivial.
]

The coefficient $Delta$ is optimal even for a single shared label of
dimension two and a one-entry truncation. The proof uses a relation between
two finite sets of words. We give the relation first, so the discrete part
of the argument can be checked independently of the spectral inputs.

#pagebreak()
= Complementary readings of a finite relation

Let $I$ be a finite list of ports. Port $i$ has alphabet $A_i$ of size
$d_i >= 2$ and location $x_i$. Several ports can occupy the same site.
Two nonempty relations $C,D subset.eq product_(i in I) A_i$ form a
*complementary pair at $x$* if the following property holds. For each
chamber of a fixed finite central hyperplane arrangement, choose one order
of the ports and a subset $B$ of them. The order refines decreasing
$g dot x_i$ throughout the chamber. Require both rules below.

+ Read $C$ in that order. At every feasible prefix the next letter is
  unrestricted if its port belongs to $B$, and is uniquely determined
  otherwise.
+ Read $D$ in the reverse order. The same rule holds with $I without B$
  as the unrestricted ports.

The order and $B$ may change with the chamber. Only ties of coincident
locations persist on a chamber. A prefix is feasible if it extends to a word
of the indicated relation. Thus arbitrary letters on $B$ give exactly
one word of $C$. The analogous assertion holds for $D$. In particular
$abs(C) abs(D)= product_i d_i$. Define the flux per tile by
$
  w = sqrt(2 pi) EE_g sum_(i in B(g)) (g dot x_i) log d_i .
$ <flux>
For $eta : C -> CC$ of unit modulus define
$ Y = sum_(c in C) eta(c) ⨂_(i in I) e_(c_i) $ in the standard
bases. The flux depends only on the support and placement. We do not presume
that it equals the spectral value for arbitrary phases.

== Prime indices remove partial branching

#result[Lemma 3 (complementary flags)][
  For $C$ a subgroup of any product $A= product_j A_j$ of finite abelian
  groups, there are local basis permutations and splittings into colocated
  ports making $C$ complementary to its annihilator
  $D=C^perp subset.eq hat(A)$. For the unsigned code tensor $T_C$,
  the flux is $gauss_(x)(T_C)$.
]

#proof[
  Omit trivial factors. In coordinate $j$ choose a chain from $A_j$
  down to zero with successive prime indices. A digit specifies which
  coset of the next subgroup lies inside the current coset, using any
  fixed numbering of its children. This gives a bijective labeling,
  irrespective of whether an extension splits. Use the reverse chain
  of annihilators on the character group, assigning dual digits to the
  corresponding ports. Read whole coordinates in decreasing projection,
  with a fixed tie rule, and read their digits in chain order. The dual
  reading reverses both orders.

  Before one digit the primal prefix specifies a coset of a product
  subgroup $K$ in $A$. After the digit this becomes a coset of
  $K' subset K$ with $[K:K']=p$ prime. Each nonempty intersection with
  $C$ is a coset of its intersection subgroup. Thus the branching
  number is independent of the feasible prefix and equals
  $a=abs(C ∩ K)/abs(C ∩ K')$. Its image in $K/K'$ has size $1$
  or $p$. On the dual side the prefix subgroups before and after the
  corresponding digit are $(K')^perp$ and $K^perp$, respectively.

  #pagebreak()
  The dual branching number is complementary because
  $abs(C^perp ∩ K^perp)=abs(A)/abs(C+K)$ and
  $abs(C+K)=abs(C) abs(K)/abs(C ∩ K)$. Explicitly,
  $
    b = abs(C^perp ∩ (K')^perp) / abs(C^perp ∩ K^perp)
      = abs(C+K) / abs(C+K') = p/a .
  $ <complement>
  Exactly one of the two readings has a free digit. The alphabet
  identifications between the two sides may be arbitrary bijections.

  For a coordinate set $U$ write $l(U)=log abs(pi_U C)$, with $pi_U$
  denoting projection. At each coordinate the sum of the free digit
  lengths equals the increment of $l$ in this order. For
  $u_j=g dot x_j$ and $S_t={j:u_j>t}$, summation by parts gives
  $
    sum_(i in B(g)) (g dot x_i) log d_i
    = min_j u_j dot l(J) + integral_(min u)^(max u) l(S_t) dif t ,
  $
  where $J$ indexes the original coordinates. Pair directions $g$ and
  $-g$. The sum of the two integrands, with the endpoint terms included,
  is $l(S_t)+l(J without S_t)-l(J)$. This equals $log r_(T_C)(S_t)$.
  Indeed, nonempty rows of the cut matrix have identical or disjoint
  column supports, each of size $abs(C)/abs(pi_(S_t) C)$. Counting the
  disjoint blocks gives the claimed rank. Gaussian symmetry proves the
  flux identity. Ties do not affect the threshold integral.
]

#frame[
  *A nonsplit example.* In $ZZ/4 times ZZ/2$ let
  $C={(x,x mod 2): x in ZZ/4}$. Use digits $(l,h,y)$, with $x=l+2h$,
  for the first register and the parity register. For a dual letter
  $(z,t)$, the annihilator relation is $z+2t=0 mod 4$. Its matched
  port labels are $(floor(z/2),z mod 2,t)=(t,0,t)$.
  #v(3pt)
  #align(center, table(
    columns: (1fr,1fr,1fr,1fr),align:center,
    table.header([*Primal order*],[*Free in $C$*],[*Dual order*],[*Free in $D$*]),
    [$l,h,y$], [$l,h$], [$y,h,l$], [$y$],
    [$y,l,h$], [$y,h$], [$h,l,y$], [$l$],
  ))
  In the second row a quaternary symbol has only two continuations.
  Splitting it makes one port forced and the other free. This example
  illustrates why checking only whole symbols misses some cases.
]

== From local rules to a boundary tensor

Take one independent integer lattice direction $e_i$ per port, including
ports at the same physical point. Write $r=abs(I)$ and $pi(e_i)=x_i$,
extended linearly. For each $o in {1,...,R}^r$ put a copy of $Y$ at
centre $o$. Its port $i$ meets a check at $y=o+e_i$. Put one copy of
the indicator of $D$ at every reached junction $y$. Match port $i$
of this check to the tile $y-e_i$ if present, otherwise keep it as an
external leg. Each internal edge identifies equal letters, with an optional
signed permutation. Place every check port at $pi(y)/R$.

#pagebreak()
#result[Lemma 4 (sweep)][
  For any choice of the signed permutations, the boundary tensor has unit
  modulus on its support. In every chamber that support projects bijectively
  onto the full set of external letters at ports in $I without B$. The
  logarithm of its size is
  $A=(M-R^r) log abs(D)$ where $M$ counts the junctions. Its flux is
  $R^(r-1)w$.
]

#proof[
  Fix a chamber. Give each port a distinct integer height $h_i$, decreasing
  in the chosen order, and write $h(o)=sum_i o_i h_i$. This height is
  an ordering device. We keep the physical positions $pi(o+e_i)/R$,
  even for colocated digits. Process tiles in decreasing $h(o)$.

  A tile at $o$ needs its input at $i in B$ from the check at $y=o+e_i$.
  That output is determined by earlier free digits of the *reverse*
  reading. These have indices $j in I without B$ with $h_j<h_i$. If
  one is internal, its producer has centre
  $
      o'=o+e_i-e_j, quad h(o')=h(o)+h_i-h_j > h(o).
  $
  The other required letters are external inputs. Forced digits in between
  can be computed recursively from the earlier free digits. This explains
  why one need not wait until every input of a check is available.
  Edge permutations simply translate between the two endpoint bases.

  All tile inputs are now known. Decode their outputs, then finish the
  checks after the last tile. No choices remain, and all prefixes used by
  the local rules are feasible. Every external input therefore gives a
  unique full assignment. Each boundary coefficient on the support is a
  single product of phases and signs. This also proves the claim for
  real signs. Each check has $log abs(D)$ bits of free input capacity,
  and each present tile supplies exactly that many, proving the count.

  For flux, sum the projected input positions of *all* checks, weighting
  by digit lengths. Each junction's contribution is linear in $g$ because
  its input length is constant. Subtract the check inputs supplied from
  the interior. For one tile the negative of this sum is
  $
    -1/R sum_(j in I without B) (g dot (pi(o)+x_j)) log d_j .
  $
  Up to terms linear in $g$ it equals
  $R^(-1) sum_(i in B) (g dot x_i) log d_i$. Gaussian integration with the
  normalization above kills the linear terms. Summing over tiles yields
  the assertion.
]

Only a boundary layer of thickness one has missing neighbours. Thus the
number of external bits is $O(R^(r-1))$, with constants depending on the
fixed tile. Products of complementary pairs are complementary after
refining the chambers and interleaving the orders by projection.
The fluxes add. This allows us to include auxiliary binary equality wires
in the same construction.

#pagebreak()
= Averaging and spectral comparison

We next separate the combinatorics of the ideal support from the error
analysis. The latter must apply to arbitrary complex tensors, including
those with full support.

#result[Lemma 5 (averaged contraction)][
  Fix any finite tensor network with open legs. Independently on each
  internal edge $e$, insert a uniformly random signed permutation matrix
  of size $d_e$. Write $cal(N)(U)$ for the result of contraction when
  the local tensors are $U_v$. For a second family $V_v$ use the same
  matrices. Then
  $
    EE ⟨cal(N)(U),cal(N)(V)⟩
      = (product_v ⟨U_v,V_v⟩) / (product_(e " internal") d_e).
  $ <isometry>
]

#proof[
  A signed permutation matrix $Q$ with independent fair signs satisfies
  $EE overline(Q_(a b)) Q_(c d) = ([a=c][b=d]) / d_e$.
  Expand the two contractions and sum over the matching external
  indices. Independence and the entry identity match the two assignments
  at each half-edge, leaving an independent inner product at each vertex.
  No acyclicity or normalization of the local tensors is needed.
]

Take $t=R^3$ independent parallel boxes, $N=t R^(r-1)$ and
$n=t R^r=R N$. Here and below all tile data are fixed while $R$ grows.
Let $A_*$ be the total boundary input length in bits. By Lemma 4 this is
$O(N)$, and the squared norm of the ideal boundary is $2^(A_*)$ for
every realization. Replace the primary tensor $Y$ at each tile by
one of several tensors $U_i$ while keeping all checks and auxiliary wires.
Divide Lemma 5 by its ideal instance. The resulting expected squared norm is
$
    2^(A_*) product_(o,a)
      norm(U_(i(o,a)))^2 / norm(Y)^2 ,
$
where the product ranges over all $n$ choices of centre and parallel copy.
For a pair of expansions with orthogonal choices at even one tile, the
expected inner product vanishes. This is orthogonality *in expectation*.
Individual contracted terms need not be orthogonal.

== Imported spectral input

For clarity we specify the preprint results used below. All spectral prices
are logarithmic. A nonzero product tensor has price zero, local linear maps
cannot increase price, tensor products add prices before the supremum, and
for a direct sum with distinct blocks at each site the quantities
$2^(H/Delta)$ add. Passing to a sum by adding the blocks at each site
therefore gives, for $Delta>0$,
$
       2^(price(sum_i X_i)/Delta) <= sum_i 2^(price(X_i)/Delta).
$ <sum>
We use $price(0)=-infinity$. In particular $price(U^(⊗ j))=j price(U)$.
These properties follow from \[ATG, Sections 3–4\].

#pagebreak()
#result[Uniform bounds and probes][
  Following \[ATG, Section 7\], a uniform bound controls the price after
  any nonexpansive map of the sites into a complete ordinary spectral
  space. Such bounds add under contraction of networks because the terminal
  map can be extended to the interior after passing to a complete geodesic
  spectral extension. Translation and dilation by a positive factor
  $lambda$ scale a bound by $lambda$. By \[ATG, Lemma 8.2\], given finitely
  many nonzero tensors $U_i$ and $delta>0$ one can adjoin a common finite
  product $W$ of binary wires so that $U_i⊗W$ has uniform bound
  $price(U_i)+ w(W)+delta$. Here $w(W)$ is total length, including
  multiplicities. A product of the separate probes works, since extra
  wires cost at most their original lengths.
]

#result[Boundary flux][
  We use \[ATG, Lemma 7.1, Theorems 5.8 and 6.1\]. On a fixed finite set
  of locations, consider a signed boundary tensor with $O(N)$ total
  external bits. Its support projects bijectively to a set of free legs in
  each chamber of a fixed finite arrangement. If a tensor with uniform
  bound $M_N$ approximates it to entrywise accuracy $2^(-omega(N))$,
  then
  $
    M_N >= sqrt(2 pi) EE_g sum_(j in I_g) (g dot x_j) log d_j - o(N),
  $
  where $I_g$ is the set of free legs. The same holds for an error that is
  a sum of an entrywise $D_0^(Omega(n))$-divisible integer tensor and
  a tensor of entrywise size $D_0^(-Omega(n))$ cleared by $D_0^(O(n))$,
  with fixed even $D_0 >= 2$ and $n=R N$ as above. Indeed $n/N -> infinity$
  and $log(2+O(n))=o(N)$. The symbol $omega(N)$ in exponents denotes a
  positive quantity whose ratio to $N$ tends to infinity.
]

#result[Phase variant, norm case only][
  We spell out a small extension of the signed lemma. The support may
  instead carry arbitrary complex numbers of modulus one in the norm
  case. In the proof of \[ATG, Section 7.2\] the initial diagonal at the
  remote sites enumerates the support. One site inserts the desired
  coefficient. Insert its phase by a diagonal unitary. At the final
  decoding, one site has the whole decoded support word, so use its
  inverse phase in place of the cancelling sign. The intermediate
  endpoint interpolation and copying use only the leg dimensions,
  identical labels and the support bijections. The two diagonal matrices
  have entrywise operator norm one in the maximum norm. Thus the
  $2^(O(N))$ bound for amplification of absolute errors is unchanged,
  and the terminal diagonal is again unweighted. All other steps of the
  signed proof apply. This argument would not preserve an integer grid,
  so the arithmetic statement below uses signs.
]

The ordinary systems on the Euclidean flat and the uniform bounds serve
different purposes. Probes bridge them. In particular, the proof below
does not replace an arbitrary nonexpansive image by a flat of the same
dimension.

#pagebreak()
#block[
#set text(size: 11.15pt)
#set par(spacing: .73em)
#set par(leading: .59em)
== The cost of a restricted set of expansions

Write $h(p)=-sum_i p_i log p_i$ with $0 log 0=0$. Suppose
$Y = sum_(i=1)^s U_i$ is a decomposition into fixed nonzero tensors.
Expand the primary tensors in the boxes, leaving the auxiliary wires
untouched. Retain terms by their global proportions $p$ of the $s$
choices. The following lemma isolates the counting argument adapted
from \[ATG, proof of Theorem 8.1\].

#result[Lemma 6 (retained proportions)][
  Let $K$ be a closed subset of the probability simplex. Suppose that,
  for every fixed additional product of probe wires and all large $R$,
  some signed edge permutations make the discarded sum meet one of
  the boundary error conditions above, retaining all terms with $p in K$.
  In the grid case the target signs must be real. Then
  $
      w <= max_(p in K) (sum_i p_i price(U_i) + Delta h(p)).
  $ <type>
]

#proof[
  Suppose the asserted upper expression is strictly below $w$.
  Choose probes $W$ for the $U_i$ with slack $delta>0$ and separate
  probes $W_0$ for the binary selector $J$ shared on the original sites,
  so $J⊗W_0$ has uniform bound $Delta+w(W_0)+delta$.
  Take $m=max(1,ceil(log s))$ copies of $W_0$ per tile. Equality wires
  have complementary readings in either direction, so the enlarged tile
  has flux
  $w_* = w + w(W)+ m w(W_0)$. Fix the enlarged tile before taking $R$
  large. Use the dimension $r$ of its port lattice in all counts.
  Only the original sites are involved in the selector.

  First keep the individual multiplicities at each centre $o$ fixed.
  Of the $t$ parallel choices let fractions $p_(i)(o)$ have type $i$.
  Summing over their distinct orders costs at most the price of a
  common selector on the original sites with $M_o$ letters, where
  $b_o = (log M_o) slash t <= h(p(o)) <= m$. Indeed one can choose
  the order independently at each centre before contracting the checks.
  Tensor the selector with a fixed order of the factors, then permute
  registers locally as controlled by its label and erase the label.
  Edge signs and permutations are fixed local operations, and the
  probes factor out. At every nonexpansive image, the selector and its
  $m t$ probe copies have total price
  $
    t ( b_o (H(J)+H(W_0)) + (m-b_o) H(W_0) )
    <= t (m w(W_0) + h(p(o)) Delta + m delta).
  $
  The expression uses real coefficients only to bound prices. There
  are always integer numbers of tensor factors. The other probes
  contribute at most $t(w(W)+delta)$ beyond the primary prices.

  For one table of centre multiplicities, sum these estimates and scale
  all lengths by $1 slash R$. Concavity of entropy and
  $p=R^(-r) sum_o p(o)$ give the uniform bound
  $
    N (w_* - w + sum_i p_i price(U_i) + Delta h(p) + (m+1) delta).
  $

  Choose $delta$ sufficiently small. The bound is below $N w_*$ by
  $c N$ for a fixed $c>0$, uniformly for retained tables. The number of
  tables is at most $(t+1)^(s R^r)$. All boundary locations lie in a
  bounded region, so move the external legs to a fixed sufficiently fine
  mesh. Their total bit length is $O(N)$. Moving them changes the
  uniform bound and the flux by less than $c N/4$ each, by the wire
  transport estimate and the finite Gaussian first moment. Use the
  original directional chambers, grouping only legs on the same mesh
  point with the same input status in every chamber.

  On the fixed mesh, a spanning tree can supply a common selector for
  summing over tables at cost $O(R^r log(t+1))=o(N)$. This final bound
  remains valid at nonexpansive images. The movement preserves all entries
  and both error conditions. By Lemma 4 the original boundary flux was
  $N w_*$. The retained tensor now contradicts the boundary-flux lower
  bound. This proves the claim.
]
]

#pagebreak()
= Orthogonality and the fidelity exponent

#result[Theorem 7 (orthogonal splitting)][
  For the phased tensor of a complementary pair, let
  $Y=sum_i U_i$ be any finite orthogonal decomposition into nonzero
  summands. Put $p_i=norm(U_i)^2 slash norm(Y)^2$. Then
  $
    w <= sum_i p_i price(U_i) + Delta h(p).
  $ <ortho>
]

#proof[
  For each $delta>0$ retain precisely the empirical distributions within
  maximum distance $delta$ of $p$. Distinct terms before contraction
  differ by orthogonal choices somewhere. By Lemma 5 the expected
  squared norm of their discarded sum is $2^(A_*)$ times the probability
  of the discarded empirical distributions in $n$ independent draws from
  $p$. The union bound and Hoeffding's inequality bound this probability
  by $2 s exp(-2n delta^2)$. For some fixed signed permutations the
  discarded sum has Frobenius norm $2^(-Omega(n))$ since $A_*=O(N)$
  and $n/N -> infinity$. Apply Lemma 6 and let $delta$ decrease to zero
  by continuity.
]

#result[Theorem 8 (overlap without a symmetry assumption)][
  Suppose the target $Y$ of a complementary pair has $price(Y) = w$.
  Then every nonzero $X$ of its format with $f=fid(X,Y)>0$ satisfies
  $
     price(X) + Delta log(1/f) >= w .
  $ <paired>
  No invariance of the phases under translations is required.
]

#proof[
  Discard the trivial cases $f=1$, $Delta=0$ and $price(X)>=w$. Write
  $d=w-price(X)>0$. For each integer $j>=1$ project $Y^(⊗ j)$
  orthogonally onto the line spanned by $X^(⊗ j)$, writing the result
  and the residual as $Z_j$ and $L_j$. They have squared mass fractions
  $f^j$ and $1-f^j$. Apply Theorem 7 to the $j$-fold *product pair*
  with flux $j w$. Thus
  $
    f^j j d <= (1-f^j) (price(L_j)-j w) + Delta h(f^j,1-f^j).
  $
  Since $L_j=Y^(⊗ j)-Z_j$, the ordinary sum bound gives
  $price(L_j)-j w <= Delta log(1+2^(-j d/Delta))$.
  Suppose $f>2^(-d/Delta)$. After division by $j f^j$ the first term
  on the right has limsup at most zero. The entropy term tends to
  $Delta log(1/f)$ since $h(p,1-p) <= p log(1/p) + p log e$.
  This gives $d<=Delta log(1/f)$, a contradiction.

  Each application of Theorem 7 takes the box limit for *fixed* $j$
  first. Thus no uniformity of the probes, mesh or concentration rate
  in the outer power $j$ is needed.
]

The hypothesis $price(Y)=w$ holds for unsigned abelian code tensors by
\[ATG, Theorem A.1\] and Lemma 3. It holds for affine translates by local
permutations. It is also enough to have an upper bound $price(Y)<=w$,
since a single summand in Theorem 7 gives the reverse inequality.

#pagebreak()
= Passing from codes to quantum states

For a finite abelian group $A=product_j A_j$ write
$X(a)e_z=e_(a+z)$, $Z(chi)e_z=chi(z)e_z$, with $chi in hat(A)$. Include
scalar phases when defining Pauli operators. Let $T$ be a normalized
state fixed by an abelian stabilizer group $cal(S)$ of size $abs(A)$
containing no nonidentity scalar. Erasing the scalar phases gives an
injective label map to $A times hat(A)$ with subgroup image $C_T$.
The Pauli operators without scalar phase form an orthogonal operator
basis of squared Frobenius norm $abs(A)$, a product of the local bases.

#result[Proposition 9 (the labelled projector)][
  Up to a unitary at each site, $T⊗overline(T)$ is a unit-modulus
  weighting of the code $C_T$, times $abs(A)^(-1/2)$. With the flag
  readings of Lemma 3 its flux and price both equal $2 gauss_(x)(T)$.
]

#proof[
  Grouping local ket and bra registers is vectorization. The stabilizer
  average is an orthogonal projection with trace one, hence
  $
      T T^dagger = 1/abs(A) sum_(P in cal(S)) P .
  $
  Express this operator in the normalized local Pauli bases. Its
  nonzero coordinates are exactly the scalar phases of the stabilizers
  divided by $sqrt(abs(A))$, with no cancellations because the labels
  are distinct.

  For completeness consider any cut $U | U^c$. Let $s_U$ be the size
  of the subgroup of labels supported within $U$. Partial trace of the
  average keeps precisely these terms, so the reduced state is a
  normalized projector of rank $abs(A_U)/s_U$, where
  $A_U=product_(j in U) A_j$. The corresponding rank on the other
  side is equal. The unsigned code has cut rank
  $
    abs(pi_U C_T) abs(pi_(U^c) C_T) / abs(C_T)
      = abs(A)/(s_U s_(U^c)) = r_(T)(U)^2 .
  $
  Lemma 3 gives the flux. For the price we use Diao's
  \[D, Theorem 4.2\] on both $T$ and $overline(T)$. Each has value
  $gauss_(x)(T)$ in each ordinary Euclidean system. Their product
  therefore has that value doubled. Equivalently one can use
  \[D, Theorem 3.1\] to identify the product price with that of the
  unsigned code by cancelling the *price* of the returned register.
]

#result[Proof of Theorems 1 and 2][
  Apply the same local change of basis to $X⊗overline(X)$.
  Its squared fidelity to the labelled projector is $fid(X,T)^2$.
  Complex conjugation permutes the ordinary systems by precomposition
  with coefficient conjugation, preserving all real wire values. Hence
  $price(overline(X))=price(X)$ and
  $price(X⊗overline(X))<=2 price(X)$. Theorem 8 and Proposition 9 give
  Theorem 2 upon division by two. For a wire network the price is bounded
  by the sum of edge prices, and for a stabilizer resource by \[D\].
  Apply the exponential sum bound of Section 3 to obtain Theorem 1.
  #box[$square.stroked$]
]

#pagebreak()
= Small norm and a simultaneous congruence

The sign-restricted version also transfers to a grid. The statement keeps
the two error budgets separate to allow very large divisible entries.

#result[Theorem 10 (two errors)][
  Suppose $Y$ is the signed indicator of the first relation in a
  complementary pair, with signs $plus.minus 1$. Write
  $
     Y=Z+L+G, quad Z in D_0^(-B) ZZ, quad G in D_0^Q ZZ
     quad "entrywise",
  $
  for a fixed even integer $D_0 >= 2$, integers $B>=0$, $Q>=1$.
  Put $epsilon=norm(L) slash norm(Y)$,
  $alpha=log(1+3 epsilon)$, $beta=B slash (B+Q)$.
  If $L perp (Y-L)$ one may instead take $alpha=epsilon^2$.
  For $alpha+beta<1$,
  $
    w <= max_(p in K) (sum_(U in {Z,L,G}) p_U price(U) + Delta h(p)),
  $ <grid>
  where $K$ consists of probability triples with $p_L<=alpha$,
  $p_G<=beta$. Require zero mass for absent terms, interpreting the
  three labels separately even if their tensors coincide. In particular,
  an integral tensor $Z$ congruent to $Y$ modulo two has $price(Z)>=w$.
  For an unsigned abelian code this is its full Gaussian value.
]

#proof[
  The condition implies $Z != 0$. Otherwise the error on each occupied
  entry has absolute value at least one. Choose cutoffs $a>alpha$,
  $b>beta$ with $a+b<1$. First expand into $L$ and $Y-L$, without
  separating $Z$ from $G$. The triangle inequality in mean square
  and Lemma 5 bound the root mean square Frobenius norm of the sum
  with more than $a n$ copies of $L$ by
  $
    2^(A_* / 2) sum_(j>a n) binom(n,j) epsilon^j (1+epsilon)^(n-j)
      <= 2^(A_* / 2) ((1+3 epsilon) 2^(-a))^n.
  $
  Here insertion of $2^(j-a n)$ only increases the sum. With the
  orthogonality hypothesis use the binomial upper tail with success
  probability $epsilon^2$ as in Theorem 7. In both cases some signed
  permutations give a discarded error of size $2^(-Omega(n))$.
  Its denominators divide $D_0^(B n)$ because $L$ and $Y-L$ have this
  per-tile grid with exponent $B$, and every check and permutation
  is integral.

  Now expand each remaining $Y-L=Z+G$. Terms with more than $b n$
  occurrences of $G$ are divisible by $D_0^(ceil((b Q-(1-b) B)n))$,
  with strictly positive linear exponent. No norm estimate on these
  terms is needed. The retained triples satisfy the hypotheses of
  Lemma 6 with the enlarged cutoffs. Decrease both cutoffs to their
  prescribed values and use continuity on the compact simplex with
  absent terms removed. For the last assertion take $D_0=2$, $B=0$,
  $Q=1$, $L=0$.
]

#pagebreak()
= Two competing routes

Let parties $A,B,C,D$ in cyclic order have dimensions $d,e,d,e$ with
$d,e>=2$, and put $a=log d$, $b=log e$, $s=a+b$ and $c=sqrt(2(a^2+b^2))$.
A routed tensor is a sum $X_+ + X_-$, where the rank of $X_+$ on
$A B | C D$ is at most $R_+$ and that of $X_-$ on $A D | B C$ is at
most $R_-$. Either summand may vanish. A budget $(r_+,r_-)$ means
$log R_± <= n r_± + o(n)$ on $n$ copies. The branches are added as
complex amplitudes and we allow arbitrary conditioning. This is an
algebraic model of the coherent routes of Zhan \[Z\].

#result[Theorem 11 (sharp two-route region)][
  Consider either of the following targets.
  + A tensor supported on a set of words projecting bijectively onto
    every adjacent pair, with arbitrary unit phases on its support.
  + A pure stabilizer state of full Schmidt rank $d e$ across both
    route cuts.

  For nonnegative budgets, the exact region and the region with any
  fixed required squared fidelity in $(0,1]$ both equal
  #frame[
    $ r_+ >= s quad "or" quad r_- >= s quad "or" quad
       r_+^2 + r_-^2 >= c^2 . $ <threshold>
  ]
  Strictly outside this feasible region, fidelity decreases exponentially
  with $n$. Achievability holds for every fixed four-party tensor of
  these dimensions.
]

A concrete target in the first class is
$sum_(i,j) eta_(i j) e_i ⊗ e_j ⊗ e_i ⊗ e_j$ with arbitrary phases.
A more general example replaces the last two symbols by the outputs
of a permutation of the input pairs, provided the other adjacent
projections are also bijective. No linearity or transitive symmetry is
assumed. With $d=e$ the shape agrees with \[Z, Theorem 1.1\] for the
erasure codes considered there. For unequal dimensions the two single-route
pieces are essential since $s<c$.

== Converse and a finite estimate

Place the sites at $u,v,-u,-v$ for nonparallel unit vectors in the plane.
For a generic direction the first two sites are adjacent and the last two
are their opposites. The first class thus has complementary readings with
$D$ in the definition of the check taken to be the support itself. The flux
is $2s$ since the largest projection in each opposite pair contributes
its absolute projection, weighted by $a$ or $b$. The star centred at zero
has this same cost. Theorem 8 applies. In the second class each singleton
rank is full by the two full-rank hypotheses. Every swept nontrivial cut
then has the rank of the corresponding cut of the two opposite wires.
Its Gaussian price is again $2s$, and Theorem 2 applies.

#pagebreak()
Define $lambda_±=norm(a u ± b v)$ and $z_±=(a u ± b v) slash lambda_±$.
The width is $Delta=norm(u+v)+norm(u-v)$. Factor each route matrix
across its own cut. The factors can be placed at $t z_±$ and $-t z_±$,
using an internal wire of dimension $R_±$. The four terminal wires
then give the following bound with $rho_±= (log R_±) slash n$,
$
    L_±(t)= 2 a norm(u-t z_±) + 2 b norm(±v-t z_±) + 2 t rho_± .
$
Thus the branch price is at most $n L_±(t)$. For arbitrary
$t_+,t_- >=0$ the exponential sum bound gives
$
   fid(X_+ + X_-,T^(⊗ n)) <=
   sum_(sigma in {+,-}) 2^((n (L_(sigma)(t_sigma)-2s))/Delta) .
$ <finite>
The derivative at zero is $2(rho_± - lambda_±)$. The squared loads
sum to $c^2$ and $lambda_+^2$ runs through
$((a-b)^2,s^2)$. If $r_+, r_- < s$ and $r_+^2+r_-^2<c^2$, choose
$
  max((a-b)^2,r_+^2) < lambda_+^2 < min(s^2,c^2-r_-^2).
$
This interval is nonempty since $c^2-s^2=(a-b)^2$. Both derivatives
are strictly negative for all sufficiently large $n$, with a uniform
margin. More explicitly $norm(x-t z)<=1-t(x dot z)+t^2/2$ for unit
$x,z$. Taking $t_±=max(0,lambda_±-rho_±) slash s$ bounds the corresponding
summand by
$2^(-n max(0,lambda_±-rho_±)^2 slash (s Delta))$.

== Achievability

The proof adapts Zhan's midpoint and direct-sum construction. Fix any
ordinary four-party spectral point $phi$, and use $H=log phi$.
Its wire distances admit a complete CAT(0) spectral extension
\[ATG, Section 3\]. Use $A B$ for the distance between $A$ and $B$.
Let $M_1,M_2$ be the midpoints of $A C,B D$ and $O$ their midpoint.
The squared midpoint inequality gives
$
  sum_(V in {A,B,C,D}) O V^2
  <= 1/2 (A B^2+B C^2+C D^2+D A^2) - M_1 M_2^2.
$
Indeed, apply the inequality at $O$ to each vertex. Then bound distances
from $M_1$ to $B,D$ and from $M_2$ to $A,C$ by the same inequality.
The two diagonal squared distances cancel. Write
$ell_+=max(A D,B C)$, $ell_-=max(A B,C D)$. A star at $O$ and
Cauchy–Schwarz yield for every tensor $T$ of the specified format
$
   H(T) <= a (O A + O C)+b(O B+O D) <= c sqrt(ell_+^2 + ell_-^2).
$ <star>
The argument handles vanishing distances by identifying sites.

#pagebreak()
If one budget reaches $s$, use that route alone. Otherwise first take
strictly positive rates $q_± < r_±$ with $q=sqrt(q_+^2+q_-^2)>c$.
Choose $c q < tau < q^2$. For a large fixed block length $m$ make a
four-party direct sum $B_m$ of four wires, one on each side of the
quadrilateral. Edge $A D$ or $B C$ has $floor(m tau slash q_+)$ bits
and crosses only the plus cut. Edge $A B$ or $C D$ has
$floor(m tau slash q_-)$ bits and crosses only the minus cut.

For $L=max(ell_+ slash q_+,ell_- slash q_-)>0$ the star estimate gives
$
  H(T^(⊗ m)) <= m c q L
    < (m tau - max(q_+,q_-)) L <= H(B_m)
$
when $m$ is large enough, independently of the spectral point. At
$L=0$ the target has price zero and the direct sum has value $phi(B_m)=4$.
By strict spectral comparison \[ATG, Proposition 3.1\] a fixed integer
$K$ suffices for every $k$ to obtain $T^(⊗ (m k))$ by local linear maps
from a direct sum of $K$ copies of $B_m^(⊗ k)$.

Expand into at most $K 4^k$ branches. If a branch contains $v_+$ bits
on plus edges and $v_-$ bits on minus edges, then
$q_+ v_+ + q_- v_- <= m k tau < m k q^2$. Thus for at least one sign
$v_± <= m k q_±$ and the branch can be assigned to that route. The
local maps do not increase either cut rank. Adding the assigned terms
on a route increases its logarithmic rank bound by at most $2 k+log K$.
Choose $m$ large enough to absorb $2 slash m$ into each slack
$r_± - q_±$. Fewer than $m$ remaining copies cost a bounded amount
for fixed $m$. Finally approach a boundary point by a sequence of
strictly feasible budgets and increase the starting block length at each
accuracy so that the excess per copy tends to zero. This proves Theorem 11.
#box[$square.stroked$]

#frame[
  *Example with different port sizes.* For $d=4$ and $e=2$, either
  route alone needs three bits per copy. At equal budgets each needs
  $sqrt(5)$ bits. At two bits each choose $u perp v$. Both loads are
  $sqrt(5)$ and $Delta=2 sqrt(2)$. The quadratic estimate gives
  $
    fid <= min(1, 2 dot 2^(-n (sqrt(5)-2)^2 slash (6 sqrt(2)))) .
  $
  This is a bound on conditional fidelity. The construction does not
  estimate the probability of a successful preparation or the cost of
  maintaining coherence.
]

#v(10pt)
#image("figures/routes.svg",width:100%,alt:"For local dimensions four and two the two-route threshold has a central circular arc and two straight ends.")
#pagebreak()
= The five-cycle matching problem

We now give a quantitative improvement to the interval in Diao
\[D, Appendix F.5, (F.13)\]. The converse here allows imperfect output.
The lower bound, for exact output, uses a separate geometric estimate.

Number the five parties modulo five. Write $Gamma_q$ for the graph state
with coefficients proportional to
$exp((2 pi upright(i) slash q) sum_j x_j x_(j+1))$, with $x_j in ZZ slash q ZZ$,
$q>=2$. The symbol $upright(i)$ denotes the imaginary unit. Let $Y_i$ be
the tensor product of two $q$-dimensional wires on the sides indexed by
$i$ and $i+2$, where side $i$ joins $i$ to $i+1$. Let $Z_q$ be the
direct sum of these five tensors with separate blocks at *all* parties.
A source copy therefore offers a coherent choice of matchings.

#image("figures/matchings.svg",width:100%,alt:"Five copies of a pentagon, each with two disjoint sides highlighted. The unmatched vertex visits every site.")

Write $R_0$ for the supremal exact asymptotic output rate from $Z_q$ to
$Gamma_q$ under party-local linear maps. Let $R_f$ allow normalized
squared fidelity at least a fixed $0<f<=1$. More precisely the rate is
the supremum of $liminf_(n->infinity) m_n slash n$ for $n$ source and
$m_n$ target copies. A subexponential number of extra direct-sum copies
of the whole source is harmless in both bounds below.

#result[Theorem 12 (matching rates)][
  Put $tau=(1+sqrt(5)) slash 2$, $kappa=4 sin(pi/5) slash 5$.
  For $0<=t<=1$ set $p_t=1/5 + t(4/5-kappa)$,
  $v_t=(p_t,(1-p_t)/4,(1-p_t)/4,(1-p_t)/4,(1-p_t)/4)$.
  Then
  $
    max_(0<=t<=1) ( (1-t) 2/5 + t kappa + (2 h(v_t))/(5 log q) )
      <= R_0 <= R_f <= (4/5+log_q 5)/tau .
  $ <pentagon>
  In the large-alphabet limit the lower and upper bounds approach
  $0.47022820...$ and $0.49442719...$. The previous exact lower
  bound from selecting one copy of each matching was $2 slash 5$.
  The interval remains open.
]

#align(center, table(
  columns: (1fr,1fr,1fr,1fr,1fr,1fr),align:center,
  table.header([*Local $q$*], [$2$], [$8$], [$16$], [$256$], [$2^16$]),
  [Lower], [1.3355], [0.7324], [0.6640], [0.5671], [0.5186],
  [Upper], [1.9295], [0.9728], [0.8532], [0.6739], [0.5842],
))
#text(size:9.4pt,fill:gray)[Bounds in copies per source, rounded outward. The direct sum adds
local dimensions, so a rate greater than one is possible.]

== A geometric median inequality

#result[Lemma 13][
  For five cyclically ordered points $x_i$ in any complete CAT(0)
  space, put $s_i=d(x_i,x_(i+1))$, $L=sum_i s_i$,
  $M=max_i (s_i+s_(i+2))$ and $K=1 slash kappa$.
  Some point $o$ satisfies
  $
    sum_i d(o,x_i) <= L/2 + (K-5/4) M <= K M .
  $ <median>
]

#pagebreak()
#proof[
  Reshetnyak majorization \[AKP, Theorem 9.56\] gives a convex planar
  polygon with vertices $y_i$ and a short map of the filled polygon
  to the space, tracing the given closed geodesic polygon in arclength.
  Each lifted side is straight because its image is minimizing and the
  map is nonexpansive. Its length is $s_i$. Repeated vertices and
  degenerate segments are allowed. The case $M=0$ is immediate.
  The image of a planar geometric median suffices, since a median can
  be taken in the convex hull.

  Translate the median to the origin. There are vectors $u_i$ of norm
  at most one with $sum_i u_i=0$ and $u_i dot y_i=norm(y_i)$. Indeed
  take unit vectors toward each nonzero $y_i$. If there are $l$ zero
  vertices, minimality along the sum of the unit vectors bounds the norm
  of that sum by $l$, so it can be cancelled by the remaining vectors.
  Choose vectors $v_i$ with $v_i-v_(i-1)=u_i$ and $sum_i v_i=0$.
  Summation by parts gives
  $
    sum_i norm(y_i) = sum_i v_i dot (y_i-y_(i+1)) <= sum_i s_i norm(v_i) .
  $

  Normalize $z_i=s_i slash M$. The polytope $z_i>=0$,
  $z_i+z_(i+2)<=1$ has just the following vertices. If one coordinate
  is zero, the remaining constraint graph is a path. At a vertex with
  a fractional coordinate, alternating small positive and negative
  perturbations along its component of tight fractional edges preserve
  feasibility in both directions, a contradiction. Integral support is
  empty, a singleton, or two consecutive indices in the original order.
  If all coordinates are positive, all five edge constraints must be
  tight for extremality, giving $z_i=1/2$.

  Bound $sum_i z_i (norm(v_i)-1/2)$ at these vertices. For the half
  vector, discrete Fourier expansion on the five-cycle gives
  $
    4 sin^2 (pi/5) sum_i norm(v_i)^2
     <= sum_i norm(v_i-v_(i-1))^2 <= 5 ,
  $
  since the mean vanishes and the four nonconstant modes have
  multipliers of modulus at least $2sin(pi/5)$. By Cauchy–Schwarz
  $sum_i norm(v_i)<=2 K$, as needed. A singleton has
  $norm(v_i)<= (0+1+2+2+1)/5=6/5$ by the zero mean.

  For consecutive indices take $v_0,v_1$. Write $m=(v_0+v_1)/2$,
  $d=norm(v_0-v_1)<=1$. Since $v_3$ is at distance at most two
  from both, $norm(v_3-m)<=sqrt(4-d^2/4)$. Also
  $-5m=(v_2-v_1)+(v_4-v_0)+(v_3-m)$. Therefore
  $
    (norm(v_0)+norm(v_1))^2 <= d^2 + 4 norm(m)^2
       <= d^2 + 4/25 (2+sqrt(4-d^2/4))^2 .
  $
  The last expression increases on $[0,1]$ by differentiation.
  At one it is $(56+8 sqrt(15))/25 < (15/8)^2$.
  As $K>17/8$ by the exact sine value, every vertex gives at
  most $K-5/4$. Multiply by $M$ and use $2L<=5M$.
]

#pagebreak()
== Proof of the rate bounds

Fix an ordinary spectral point $phi$ on the five parties, set
$H=log phi$ and take its complete CAT(0) extension. Now $s_i$ denotes
the wire distance of the two endpoints of side $i$ in this extension.
Write $m_i=s_i+s_(i+2)$, $u=log_q phi(Gamma_q)$. We have
$
   u <= 5/2, quad u <= L, quad u <= L/2+(K-5/4) M .
$
The first inequality follows from \[D, Theorem 4.1\]. The label code
of $Gamma_q$ has $q^5$ terms, so $phi(Gamma_q)^2<=q^5$. For the
second, one $q$-wire per cycle edge suffices. Fourier transform one
endpoint of each wire and identify the two incident indices at each
vertex. This gives the graph phase. The last bound follows from
Lemma 13 and the star at its point $o$.

Let $v_0$ be uniform on the matchings. Put the exceptional weight of
$v_1$ at an index attaining $M$. Then
$
  v_0 dot m = 2 L/5 >= 2 u/5, quad
  v_1 dot m = kappa (L/2 + (K-5/4) M) >= kappa u .
$
The same ordering gives $v_t=(1-t)v_0+t v_1$. By the weighted
arithmetic-geometric mean inequality,
$
  log_q phi(Z_q) = log_q sum_i q^(m_i)
       >= v_t dot m + h(v_t)/(log q)
       >= u ( (1-t) 2/5+t kappa + (2h(v_t))/(5 log q) ).
$
For $u=0$ the left side is strictly positive. Thus every strictly
smaller positive rational rate satisfies the strict comparison of
powers in \[ATG, Proposition 3.1\]. A fixed direct-sum overhead can
be supplied by constantly many extra $Z_q$ copies because each copy
restricts to a five-letter diagonal. Taking the supremum proves
the lower bound. The maximizing $p_t$ is
$
   min(1-kappa, q^lambda /(4+q^lambda)),
   quad lambda = (5(kappa-2/5))/(2(4/5-kappa)),
$
by differentiating the concave expression in Theorem 12.

For the upper bound use a regular pentagon of side one. The width
is $5/2$. The five-cycle graph state has ranks $q$ on singleton
and $q^2$ on two-party cuts \[D, (F.3)\]. The two largest projections
are at adjacent sites, and the adjacent vertex sums form a rotated
pentagon scaled by $tau$. Consequently $gauss_(x)(Gamma_q)=(5 tau/2) log q$
as in \[D, (F.12)\]. Expanding $n$ copies of the direct sum gives
$5^n$ branches of cost $2 n log q$. Theorem 1 therefore gives
$
  fid(X,Gamma_q^(⊗ m)) <= 5^n q^(4 n/5 - tau m) .
$ <pentfid>
This proves the upper bound including output fidelities $2^(-o(n))$.
#box[$square.stroked$]

#pagebreak()
= Verification and references

The finite checks in #raw("verification/") enumerate subgroups and prefix
rules, compare the sweep against direct contraction, and compute mixed
moments using integer pairs for complex numbers. Other checks compare graph
ranks with explicit amplitudes, test the pentagon constants and enumerate
the vertices used in Lemma 13. The planar calculator evaluates an analytic
sector integral in floating point. Its numerical answers are estimates.

The Lean file #raw("formal/Sweep.lean") checks local statements used in
the index counts and scheduling arguments. The limit arguments, spectral
inputs and their applications in this note are mathematical proofs in
prose. In particular, the spectral conclusions depend on the cited results
with their stated hypotheses.

This is an AI-generated manuscript. It has not received independent human
peer review. The recent preprints below are identified by their specific
versions. No exhaustive priority search is claimed.

== Sources

#result[\[ATG\]][
  OpenAI. #link("https://github.com/openai/math/tree/main/preprints/Arithmetic-tensor-geometry-December-11-2026")[*Arithmetic tensor geometry.*]
  Release of 11 December 2026.
  #link("https://github.com/openai/math/blob/2c4c41bc28c6b9ea621a8ca587988cfff55c269c/preprints/Arithmetic-tensor-geometry-December-11-2026/build/main.tex")[Source used for the proof comparison.]
  See Propositions 3.1 and 3.3, Theorems 3.4, 4.2, 5.8 and 6.1,
  Lemmas 7.1 and 8.2, Theorems 8.1 and 8.3 and Appendix A.
]

#result[\[D\]][
  ZiBo Diao.
  #link("https://hexagonmath.org/pdf/2612.01744v1")[*The Tensor Spectrum of Stabilizer States and the Failure of Cancellation.*]
  Hexagon 2612.01744v1. See Theorems 3.1, 4.1, 4.2 and Appendix F,
  especially (F.12) and (F.13). We use the exact price and the geometry
  of the five-cycle from this source.
]

#result[\[Z\]][
  Xiarui Zhan.
  #link("https://hexagonmath.org/pdf/2612.02102v2")[*Sharp link-dimension thresholds for coherent routing of quantum erasure codes.*]
  Hexagon 2612.02102v2. Theorem 1.1 and its proof give the equal-size
  erasure-code comparison underlying Section 7.
]

#result[\[W\]][
  Zhonghan Wang.
  #link("https://hexagonmath.org/pdf/2612.04691v1")[*Coherent sums of pairwise resources for half-rate linear MDS tensors.*]
  Hexagon 2612.04691v1. The earlier dual check for codes with a fixed
  number of unrestricted symbols is particularly relevant to Lemma 4.
]

#result[\[AKP\]][
  Stephanie Alexander, Vitali Kapovitch and Anton Petrunin.
  #link("https://anton-petrunin.github.io/book/arXiv.pdf#page=137")[*Alexandrov Geometry. Foundations.*]
  §9L, Theorem 9.56, Reshetnyak majorization. We use the flat comparison
  case for a closed polygonal curve in a CAT(0) space.
]
