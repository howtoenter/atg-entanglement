#import "style.typ": *
#show: paper.with([Exact Bell routing on four-party networks], "Exact Bell routing on four-party networks")
#set text(size: 12.0pt)
#set par(leading: .78em, spacing: .95em)
#set table(stroke: (x:none, y:.45pt+gray.lighten(55%)))
#let op = math.op("op")
#let Span = math.op("span")

#front([Exact Bell routing #linebreak() on four-party networks],
  [A single-batch criterion, a sharp fidelity exponent and a five-source test])[
  A network can have enough entanglement across every cut and still fail to supply a prescribed set of Bell pairs. We solve the routing problem for independent four-site Fourier clusters, pre-existing Bell links and shared GHZ states on any subsets of four laboratories. A list of 96 linear inequalities determines the full rate region. If at least one cluster is present, the same list decides exact deterministic conversion on a single integer batch. Outside the region, the largest normalized violation gives the optimal exponential decay of squared fidelity even for separable operations. Clifford protocols attain the bound at explicit periods. Five clusters yield eight pairs on a prescribed cycle. Every fixed grouping into smaller blocks pays an exponential penalty, even with adaptive output labels. We give a three-setting test and a reproducible noise analysis.
]

= A question about destinations
A source distributes two perfectly correlated letters on opposite links of a square, with a controlled phase between the letters. The phase stops the receivers from simply keeping two independent Bell pairs. A second source can help remove it. With many sources, which lists of clients can all be served at once?

#image("figures/eight.svg", width:100%, alt:"Two clusters on AB and CD, two on AC and BD, and one on AD and BC. Joint local operations yield two independent pairs on each of AB, CD, AC and BD.")
#text(size: 10.3pt, fill:gray)[*Figure 1.* Each input line denotes one of the two coupled letters. At right each line is a separate Bell pair. The two crossing lines of $R$ share no site.]

The distinction already matters with three sources. One each of $P,Q,R$ can supply five distinct links. Requesting two copies of $A B$ and one each of $C D,A C,B D$ still passes every ordinary cut test and has the same total. Its optimal qubit fidelity is at most $2^(-N/2)$ on $N$ batches, with equality for every even $N$. The location of just one pair changes the answer exponentially.

Our starting point is the arithmetic tensor geometry question of which tensor products of shared labels a local map can extract. The operational problem also requires normalized probabilities and a protocol with every branch accounted for. Here the tensor estimates and an integer decomposition of the demand cone give matching answers.

#pagebreak()
= The network and the price list

Use a common integer dimension $d>=2$, letters in $ZZ slash d ZZ$, and $chi(t)=exp(2 pi upright(i) t/d)$. All logarithms in resource counts have base $d$. For a set $T$ of sites let $|x⟩_T=⨂_(v in T)|x⟩_v$. Write
$
  G_T=d^(-1/2) sum_x |x⟩_T , quad
  C_(X|Y)=d^(-1) sum_(x,y) chi(x y)|x⟩_X |y⟩_Y .
$ <r-states>
$G_e$ on two sites is a Bell pair. $C_(X|Y)$ for $d=2$ is a four-qubit path graph state up to single-qubit basis changes. Index the resources in the following order.

#table(columns:(.9fr,2.7fr),align:left,
  [*Counts*],[*Sites or assignments*],
  [$n$ clusters],[$P=A B|C D$, #h(.4em) $Q=A C|B D$, #h(.4em) $R=A D|B C$],
  [$b$ input links],[$A B, C D, A C, B D, A D, B C$],
  [$g$ GHZ states],[$A B C, A B D, A C D, B C D, A B C D$],
  [$y$ target links],[Same order as $b$. All entries are prescribed.],
)
All inputs are tensor factors. A laboratory can act jointly on everything it holds, use free local ancillas and exchange classical messages (LOCC). The comparison class of separable operations (SEP) has product Kraus operators across laboratories. Success of an instrument is trace-nonincreasing, with probability $p$. For the normalized conditional output $rho$, fidelity here means $F=⟨Phi_y|rho|Phi_y⟩$, where $Phi_y$ is the entire requested product. Set $p F=0$ if $p=0$.

== A test by linear inequalities
A price consists of three cluster costs $a_i$ and six nonnegative link weights $w_e$. Compute a GHZ cost for each subset and a normalizer by
$
 c_T=max_(e subset.eq T) w_e , quad k=max_e w_e .
$
For one batch put
$
 C=a dot n+w dot b+c dot g, quad W=w dot y, quad
 lambda=max(0,max_((a,w)) (W-C)/k).
$ <r-loss>
The maximum uses Table 1 on the next page and every permutation of the four sites. The full rate region is $lambda=0$. In particular the computation is independent of the dimension, including composite $d$.

#result[Using a row][
  In the opening example the price $U_(A B)$ gives weight two to $A B$ and one to all other links. The request costs seven, the clusters pay six and $k=2$. The deficit per unit maximum weight is $1/2$. To attain it on two batches, use Figure 1 and turn the remaining $R$ into one $A B$ pair. Supply one more $A B$ slot with $|0,0⟩$. This meets the bound, so no other price can improve it.
]

#pagebreak()
== The fourteen patterns
Write $x=y-b$, $L=sum_e x_e$, $m=sum_i n_i$, $E_i=x_e+x_(bar(e))$ for the two links of matching $i$ and $d_v (x)=sum_(e : v in e) x_e$, where the sum runs over incident edges. A digit is one coordinate. The expressions on the right specify the proof for each representative.

#block[
#set text(size: 10.6pt)
#set table(inset:(x:5pt,y:3.2pt))
#table(columns:(.45fr,.74fr,1.08fr,.46fr,2.45fr),align:(center,center,center,center,left),
  table.header([*Row*],[$a$],[$w$],[$k$],[*Estimates combined*]),
  [1],[111],[010110],[1],[$D_D$],
  [2],[221],[111111],[1],[$B_(R,0)$],
  [3],[221],[111101],[1],[$B_(R,A D)$],
  [4],[221],[111100],[1],[$B_(R,R)$],
  [5],[222],[111112],[2],[$U_(B C)$],
  [6],[322],[221111],[2],[$H_P$],
  [7],[333],[121222],[2],[$D_D+U_(B C)$],
  [8],[333],[121212],[2],[$D_B+D_C+D_D$],
  [9],[433],[231221],[3],[$D_D+H_P$],
  [10],[444],[222323],[3],[$U_(B D)+U_(B C)$],
  [11],[544],[332223],[3],[$H_P+U_(B C)$],
  [12],[544],[331322],[3],[$H_P+D_B+D_D$],
  [13],[554],[333322],[3],[$H_P+H_Q$],
  [14],[666],[343434],[4],[$U_(C D)+U_(B D)+U_(B C)$],
)
#text(size:10pt,fill:gray)[*Table 1.* The first six rows generate 25 distinct constraints. All rows together generate 96. A sum combines the cluster and link entries. Always recompute $c_T$ from the combined weights.]
]
Without GHZ factors the first six families require
$
  D_v &: d_v (x) <= m, quad & U_e &: L+x_e <= 2m, \
  H_i &: L+E_i <= 2m+n_i, quad & B_(i,J) &: L-x(J) <= 2m-n_i.
$ <r-base>
Here $J$ is empty, one link of $i$, or both. Write $x(J)$ for their sum. We use the same names for deficits, left side minus right side. Rows 7–14 strengthen the normalized fidelity bound. With GHZ factors even the unnormalized inequalities can add information.

#result[A necessary mixed price][
  Take one $G_(A B D)$ and one pair each on $A C$ and $B C$. Request $A B$ and $C D$. The first six families with their GHZ costs pass. Row 9 prices this request at five, against four available. For three batches, turn the GHZ states into $A B,A D,B D$. Swap the latter two through $A$ and $B$ to give two $C D$ pairs. Swap the remaining $A C$ and $B C$ at $C$ twice. This gives all three $A B$ pairs, leaving one $C D$ slot for product padding. Thus $lambda=1/3$.
]

#pagebreak()
= Results

#frame[
  *Theorem 1 (routing and fidelity).* For integer inventories and demands, every trace-nonincreasing separable instrument on $N$ batches satisfies
  $
     p F <= d^(-N lambda).
  $ <r-converse>
  Let $h$ be the reduced denominator of $lambda$, taking $h=1$ at zero. If $m>0$, deterministic LOCC attains equality for every multiple of $h$. For $m=0$ it does so at every multiple of $2h$. The operations after distributing the sources need only local Clifford gates, simultaneous measurements, one broadcast and local Pauli corrections.
]

Consequently, for $m>0$, zero loss is equivalent to deterministic exact conversion on one batch. An integral number of missing pairs is handled by preparing the rest perfectly and filling each missing pair with $|0,0⟩$. The quantity $lambda$ is the minimum fractional number of such replacements. It does not generally specify the optimum of an indivisible one-shot approximation.

For arbitrary $N$ run full periods and use product states on a remainder of fewer than $2h$ batches. Thus the negative log of optimal deterministic fidelity is $N lambda+O(1)$, and any violation precludes even vanishing-error conversion at the stated rates. Rational rates use common denominators. Real rates follow by closure and continuity of the finite list. Unused entanglement can be discarded.

#result[Scope for stabilizer sources][
  For qubits this covers any product of independent pure stabilizer sources of at most four qubits *each*, in any placement. A source on at most three occupied sites splits by local Clifford gates into local factors, Bell pairs and three-party GHZ states \[BFG\]. On four occupied sites there is one qubit at each. Use the graph-state normal form \[V\]. Disconnected components reduce as above. Of the six connected unlabeled graphs, the star and complete graph are locally equivalent. A path becomes a triangle with a leaf by local complementation at an internal vertex. Complementing at the degree-three vertex gives a diamond, then complementing at a degree-two vertex gives the four-cycle. This exhausts the possibilities. We make no classification claim for a single larger four-party source.
]

#result[The zero-cluster exception][
  Four qubit Bell pairs on a cycle cannot yield the two diagonals even by stochastic local operations \[AM, MGM\]. They pass the prices. With two copies, route each diagonal once through each of the two possible intermediate sites. The factor two is sometimes necessary. We give a sufficient schedule in this case and leave a general one-batch classification without clusters open.
]

#pagebreak()
== Where joint processing helps

The price list makes a distinction between the two kinds of multipartite inputs. At optimal rates, each GHZ factor may be measured separately down to one Bell pair on a selected link between two readers. Which link to choose can depend on the whole inventory. The same reduction for all clusters would lose a finite fraction of the attainable yield.

#frame[
  *Theorem 2 (a five-source advantage).* One batch of $(2,2,1)$ clusters produces two perfect pairs on each of $A B,C D,A C,B D$. Suppose instead that the $5N$ sources of $N$ batches are partitioned in advance into groups of size at most four. Allow arbitrary classical communication, with each refined Kraus operator a product across laboratory–group cells. Even if output ports are assigned to the requested pairs on each record, the $8N$-pair target obeys
  $
      p F <= d^(-N/3).
  $ <r-five>
]
The restriction concerns the input partition. It permits collective operations within a group, adaptive instruments, local memory within each cell and a random partition independent of the sources. It excludes quantum memory connecting groups and choices of the partition based on quantum data. A bound for a fixed grouping does not certify an irreducible gate on five registers.

== Why five suffice

Give the two $P$ sources letters $(x,y),(p,q)$, the two $Q$ sources $(z,w),(r,s)$ and $R$ the letters $(a,b)$ on $A D,B C$. Set
$
 U=x+q+z+s, quad V=y+p+w+r .
$
Every term of $U$ meets $a$ at one laboratory and every term of $V$ meets $b$. Apply the phases $chi(a U+b V)$ locally, then measure all four copies of the two mediator letters in Fourier bases. At zero outcomes,
$
  sum_(a,b) chi(a b+a U+b V) = d chi(-U V).
$ <r-med>
The four nonlocal terms of $U V$ are precisely the input phases $x y+p q+z w+r s$. All other products have a common reader and can be canceled locally. Nonzero outcomes shift $U,V$ by known constants. The extra linear phases are single-site Pauli corrections. This leaves the eight letters independent. The bound for smaller groups is proved in Section 9.

#pagebreak()
== When correlations with a catalyst are allowed

Let $F_N^"cat"$ be the supremum of deterministic fidelity on $N$ batches with an arbitrary finite-dimensional shared catalyst. The catalyst may depend on $N$, and its marginal must be returned *exactly* on each use. Initial system and catalyst are independent. The final system may be correlated with it.

#frame[
  *Theorem 3 (two return conditions).* For both LOCC and SEP,
  $
     lim_(N -> infinity) F_N^"cat" = f_* = min(1,min_(W>0) C/W),
  $ <r-cat>
  with value one for empty demand. The same limit holds if the mutual information with the returned catalyst must tend to zero. If the returned state is required to be a product with the output at every $N$, the original bound $F<=d^(-N lambda)$ holds.
]

#image("figures/routing-fidelity.svg",width:100%,alt:"The unassisted fidelity bound decays exponentially with equality at even batch sizes. The separate asymptotic catalytic value is six sevenths.")
#text(size:10.3pt,fill:gray)[*Figure 2.* Five prescribed pairs from $(1,1,1)$, as on page 1. Dots are exact unassisted values. The dashed line denotes a limit, not a finite-size upper bound.]

The $U_(A B)$ price of this example gives $C/W=6/7$. Seven batches can fill six complete orders. Apply the eight-pair circuit three times, then use the four spare $R$ sources, the spare $P$ and the spare $Q$ for six individual $A B$ pairs. The result follows by cycling through a stock of resources. The mechanism has bipartite precedents in distillation \[MPS\] and dilution \[PG\]. The network-specific content here is the set of simultaneous prices, a finite exact exchange and the resulting value for any demand graph.

The next sections prove the three statements. Section 4 gives the protocols, Sections 5–6 their integer certificate, Section 7 the converse, Section 8 the catalyst construction and Section 9 the test.

#pagebreak()
= A finite library of local circuits

These 27 vectors and site permutations will generate every integer point we need. The three digits count $P,Q,R$. Superscripts count repeated links. Each row acts only on its listed inputs, so rows with disjoint resources run in parallel. The row called #raw("square") is a bookkeeping vector for which a special rule follows.

#block[
#set text(size:10.55pt)
#set table(inset:(x:6pt,y:4.15pt))
#table(columns:(1.13fr,.53fr,1.58fr,1.91fr), align:(left,center,left,left),
  table.header([*Name*],[$n$],[*Bell inputs*],[*Bell outputs*]),
  [#raw("drop")],[000],[$B C$],[—],
  [#raw("chain")],[000],[$C D quad A D quad B C$],[$A B$],
  [#raw("swap")],[000],[$B D quad A D$],[$A B$],
  [#raw("square")],[000],[$A C quad B D quad A D quad B C$],[$A B quad C D$],
  [#raw("unused")],[100],[—],[—],
  [#raw("cross")],[100],[—],[$A C$],
  [#raw("exchange")],[100],[$A D quad B C$],[$A C quad B D$],
  [#raw("parallel")],[100],[$B C^2$],[$A C quad B D$],
  [#raw("double_ac")],[100],[$A D quad B C$],[$A C^2$],
  [#raw("internal")],[100],[—],[$A B$],
  [#raw("move")],[100],[$A D$],[$A B quad A C$],
  [#raw("free")],[100],[$B C$],[$A B quad C D$],
  [#raw("double_ab")],[100],[$A D quad B C$],[$A B^2$],
  [#raw("replace")],[110],[$C D$],[$A B quad A D quad B C$],
  [#raw("triangle")],[110],[—],[$A B quad A C quad B C$],
  [#raw("bend")],[110],[—],[$A B quad C D quad A D$],
  [#raw("path")],[110],[—],[$A B quad C D quad A C$],
  [#raw("free_two")],[110],[$B C$],[$A B quad C D quad A C quad B D$],
  [#raw("weave")],[200],[$B C$],[$A C quad B D quad A D$],
  [#raw("exchange_plus")],[200],[$A D quad B C$],[$A B quad C D quad A C quad B D$],
  [#raw("bridge")],[200],[$B D quad A D quad B C$],[$A B^2 quad C D^2 quad A C$],
  [#raw("five")],[111],[—],[$A B quad C D quad A C quad B D quad A D$],
  [#raw("weave_plus")],[210],[—],[$A C^2 quad A D quad B C$],
  [#raw("shift")],[210],[—],[$A B^2 quad A D quad B C$],
  [#raw("balanced")],[210],[—],[$A B^2 quad C D^2$],
  [#raw("bridge_plus")],[210],[$A D quad B C$],[$A B^2 quad C D^2 quad A C^2$],
  [#raw("eight")],[221],[—],[$A B^2 quad C D^2 quad A C^2 quad B D^2$],
)
#text(size:10pt,fill:gray)[*Table 2.* Step names agree with #raw("routing.py"). Subtract inputs from outputs to obtain the signed link vector. Each qubit circuit has an open implementation with corrections derived from its stabilizers.]
]
Replay the qubit schedule in #raw("circuits/eight_pairs.qasm") for the largest step. For all dimensions we give constructions below. Measurements in the Fourier basis will be called erasures. A measured character contributes a known linear phase. Local invertible additions, negations, bilinear phases and Fourier transforms suffice throughout.

#pagebreak()
== Why the zero record is sufficient

All operations, including preparation, are Clifford gates followed by computational measurements of designated registers. Any early measurements used for teleportation or swapping can be deferred. Pauli byproducts propagate through later Clifford gates and change only the final frame and measurement labels. Thus one can first verify the nonzero vector on the all-zero record and then justify corrections on every possible record.

#result[Lemma 4 (outcomes)][
  Let $V$ be a Clifford unitary on a string of cyclic $d$-level registers. The actions on the computational strings by the conjugates of the diagonal Pauli generators are translations. They are transitive on the support of $V |0 ... 0⟩$. Any two nonzero conditional vectors from measuring a subset of the registers differ by a scalar phase and a product of Pauli operators on the remaining registers.
]

#proof[
  The original generators fix a one-dimensional joint eigenspace at eigenvalue one. The same holds after conjugation. Each conjugate is monomial, with a translation of basis labels and individual phase factors. Projection onto each translation orbit commutes with the conjugates. Two nonzero orbit projections of the state would give two independent fixed vectors. For any two possible measurement strings select full words in the support. The translation carrying one word to the other moves the whole first measurement slice onto the second. Its Pauli on the measured registers contributes only a scalar to the slice.
]
This proof needs neither a field nor a division by two. In particular cyclic Fourier character orthogonality holds at even and composite moduli.

== Elementary steps

Discard unused inputs. Swap two successive Bell links by measuring the difference of their letters and erasing the common letter at the intermediate site. The zero slice equates the two letters without an extra phase. Repeat for a chain. Two copies of the square are implemented by the four two-edge paths on the cycle, one through each intermediate vertex, using both copies of each edge. To keep $A B$ from a $P$ source $(x,y)$, measure both copies of $y$ in the standard basis. To keep $A C$, erase the letters at $B,D$, then undo the Fourier transform between $A$ and $C$. These choices give the internal and crossing rows.

== Moving and freeing coupled letters

A $P$ source always carries $(x,y)$ on $(A B,C D)$ and a $Q$ source $(z,w)$ on $(A C,B D)$ unless explicitly relabeled. An additional $P$ uses $(p,q)$. We write only the exponent of $chi$. Every unmeasured independent letter in the descriptions below has the same magnitude on all its values.

#result[Move and doubles][
  Teleport the $D$ endpoint of $y$ to $A$ using an $A D$ pair. The two letters now have a common reader, so undo $x y$ there. This gives $A B,A C$. Swapping either with a $B C$ pair gives two copies of the other. For the parallel row, send the $C$ endpoint to $B$ with $B C$, undo $x y$ at $B$, then swap $A B$ with a second $B C$.
]

#pagebreak()
#set text(size: 12.45pt)
#set par(leading: 1.02em, spacing: 1.08em)
#result[Free and free_two][
  Give $B,C$ an additional Bell label $t$. At $B$ measure $t+x+w$ and at $C$ apply $t(y+z)$, then erase $t$ there. Add the local phases $x z$ and $w y$. On the zero record
  $
     x y+z w-(x+w)(y+z)+x z+w y=0 .
  $
  Keep four letters. Setting $z=w=0$ and omitting the $Q$ source gives the shorter row.
]

#result[Path, triangle, bend and replace][
  For a path add $x z+y w$ at $A,D$. This gives $(x+w)(y+z)$. Measure $x+w$ at $B$ and erase $w$ at $D$. Keep $x,y,z$. For a triangle add $x w+y z$ at $B,C$ giving $(x+z)(y+w)$. At $D$ measure $y+w$ and erase $y$. The letters $x,z$ survive and $B,C$ share opposite copies of $y$, corrected by negation. A swap of $A C$ through an extra $C D$ gives the replacement row.

  To bend the same phase, erase $w$ at $B$ and $z$ at $C$. At $A,D$ change $z,w$ to $x+z,y+w$, keeping $x,y$. The new letters have Fourier phase equal to their product. Undo one Fourier transform to obtain the extra $A D$ link.
]

== Erasing a phase with a shared mediator

#result[Five][
  For $P,Q,R$, write $(x,y),(z,w),(a,b)$. The first letters share $A$. For each first letter and every second letter of a different source, add their product as a local phase at a common site. The phase becomes $(x+z+a)(y+w+b)$. Measure $x+z+a$ at $A$ and erase $a$ at $D$. This yields the five links other than $A D$. Exchanging $A,B$ and $C,D$ simultaneously yields the row in Table 2. This is the three-source operation in \[A\].
]

#result[Balanced and eight][
  With two $P$ sources use an additional $Q$ as mediator. Denote its letters by $a,b$ and set $U=x+q$, $V=y+p$. The controlled phases $a U+b V$ can be applied by the readers of $A C,B D$. After erasure @r-med leaves
  $
      x y+p q+x p+q y-(x+q)(y+p)=0
  $
  including two local corrections. The four surviving letters give two pairs on each of $A B,C D$. With two more $Q$ sources and an $R$ mediator the analogous eight-pair calculation was given in Section 3.2. In both cases summing over $a$ fixes $b=-U$ with coefficient $d$.
]

#pagebreak()
== Exchanging the ends of links

#result[Shift][
  Use two $P$ sources and one $Q$. Add $y w$ at $D$. At $C$ measure $y+z$ and erase $z$, and at $D$ measure $q+w$ and erase $w$. Add $x z$ at $A$ and $p w$ at $B$. With outcomes $a=y+z$, $b=q+w$ the identity is
  $
    x y+p q+z w+y w+x z+p w=x a+p b+a w .
  $
  The right side is linear in surviving letters. On the zero slice $D$ holds $y=-z$ and $C$ holds $q=-w$. Negate these copies. The independent $x,p,z,w$ now supply the two $A B$ links and the $A D,B C$ links.
]

For every erasure here, a nonzero computational record adds a known affine offset and a nonzero Fourier record a linear phase. Lemma 4 avoids any assumption that all *strings* of records have positive probability.

#result[Exchange and exchange_plus][
  Take $(x,y)$, optionally $(p,q)$, and two Bell letters $t,u$ on $A D,B C$. Set $p=q=0$ when the second source is absent. Add $x(t+u+p)-y q$ locally at $A,B,D$. Replace the $C$ copy of $u$ by $r=y+u$ and the $D$ copy of $t$ by $s=y+t$. Erase both copies of $x$ and $y$. The sum over $x$ imposes $y=-t-u-p$, so $r=-t-p$ and $s=-u-p$. Sites $A,B$ can form the matching copies using $t,p$ and $u,p$. The phase left is $p q-y q=-(r+s)q$, removable at $C,D$. Keep the two new links and both optional old letters.
]

#result[Weave and weave_plus][
  Start with two $P$ sources and one $Q$. Add $w(p+y)$ at $B,D$. At $B$ retain $r=x+w$, at $D$ retain $s=q+w$, and erase their other letters. The remaining phase is $y r+p s+z w$. Fourier transforms at $A,C$ on $p,y$ recover $s,r$, respectively, up to choice of sign. Compute $k=x+s=q+r$ in the registers for $x,q$. Then $w=r+s-k$ and $z w=z(s-k)+z r$ can be removed locally at $A,C$. The change from $(x,q,w)$ to $(r,s,k)$ is bijective. Keep $z,k$ on $A C$, $r$ on $B C$ and $s$ on $A D$. For the shorter row replace $Q$ by a $B D$ pair carrying $w$, omit $z$ and exchange the names $C,D$ throughout.
]

#result[Bridge and bridge_plus][
  Add to the long weave input two Bell letters $t,u$ on $A D,B C$. Again add $w(p+y)$. Measure $t-w-q$ at $D$ and $u-w-x$ at $B$ and erase both copies of $w$. Compute $k=x+t=q+u$ at $A,C$. Now $w=k-x-q$. The phase is
  $
      p(k-x)+y(k-q)+z(k-x)-z q ,
  $
  removable at $A,C$. Keep $x,y,p,q$ and both $k,z$ on $A C$. Replacing $Q$ by a $B D$ pair and omitting $z$ gives the short bridge.
]

#pagebreak()
= Integer generation for clusters and Bell links

Let $K$ be the real cone in nine coordinates $(n,x)$ given by $n>=0$ and @r-base. Its integer points are signed orders. Positive entries of $x$ produce pairs and negative entries consume them. A sum is *conformal* if every summand agrees with the signs of the sum, including zero coordinates. Conformality allows the simultaneous use of steps without borrowing any output from a later step.

#result[Lemma 5 (integer certificate)][
  Every integer point of $K$ is a conformal sum of the 267 distinct vectors obtained from Table 2 by permuting sites. If $m>0$ the entire sum can be realized by one batch of the listed operations. When $m=0$, doubling the order always suffices.
]

== Proof by successive halfspaces

There are 64 choices of weak signs for $x$, or 11 up to permutation of the sites. In one such orthant start with the nine signed coordinate generators. Impose the 25 tests one at a time. For a new integral halfspace $f>=0$, retain the old generators temporarily and adjoin some sums of generators lying on opposite sides. Call this finite enlarged set $G$. All its vectors satisfy the previous restrictions. Check the following finite condition for every $u,v in G$ with $f(u)<0<f(v)$.
$
 u+v=sum_j h_j , quad h_j in G, quad
 sum_j f(h_j)_- = f(u+v)_- ,
$ <r-pair>
where $t_-=max(0,-t)$. When the condition holds the vectors of $G$ with $f>=0$ generate all retained integer points.

Indeed take an expression for such a point with least total negative part. If positive, an offending summand has a partner with strictly positive value because the total is nonnegative. Replacement by @r-pair strictly lowers the negative part, a contradiction. This is induction on a natural number. The number of summands need not decrease. The lemma #raw("RoutingCone.halfspace") formalizes this inference for arbitrary additive commutative monoids. The finite verifications of its hypotheses use integer arithmetic.

#pagebreak()
== Reproducing the finite certificate

At each stage annotate vectors by their sign-corrected coordinates, the slacks of all previous rows, and the new value of $f$. For each opposite pair try to dominate the annotation of an existing vector by that of the sum. For the last coordinate require the same weak sign and smaller or equal magnitude. If no existing nonzero vector fits, adjoin the sum. Process new pairs until none is added. For each pair in the resulting set, repeatedly subtract fitting terms and explicitly check the vector equality and negative-part identity @r-pair. Only this final check is used in the inference.

The complete run of #raw("verification/routing_pairs.py") examines 32,233 final opposite pairs. Its eleven final set sizes are
$
   96, 68, 72, 43, 45, 27, 15, 38, 23, 19, 9 .
$
In each case the resulting set equals the sign-compatible portion of Table 2. This is a finite computer-assisted proof. Termination on arbitrary input cones is unnecessary. Independently, #raw("routing_cone.py") intersects the orthants with the rows and covers them by 12,901 simplicial cones on primitive rays. Of these, 151 have determinant two, and all others determinant one. Subtraction of integer parts leaves either zero or the unique nonzero residue of an index-two basis, checked by reduction modulo two. Each residue is explicitly decomposed into compatible vectors.

== Resolving the square

Two conformal square vectors must use the same diagonals. Implement pairs of them by the four swaps of Section 4.2. If one remains and $m>0$, choose any summand with a cluster. For all 87 compatible choices of a square and such a summand, their sum is a conformal combination of executable rows. The checker subtracts any matching executable vector leaving nonnegative slacks and recurses over the possibilities, verifying the resulting equality. The search is finite since the absolute coordinate sum strictly decreases. For $m=0$ doubling every summand pairs all squares. This proves Lemma 5.

For the original order, keep $min(b_e,y_e)$ copies of each link untouched. Only the signed residual is processed. Greedy subtraction of a fitting vector that leaves all slacks nonnegative never gets stuck by Lemma 5. A maximal multiple permanently removes this choice because all slacks and all coordinate magnitudes decrease weakly.

#pagebreak()
= Adding GHZ states and allowing missing links

In the coordinates $(n,x,g)$ define a 14-dimensional cone $K^+$ by adjoining to $K$ the 18 vectors
$
  h(T,e)=(0,bold(e)_e,bold(e)_T), quad e subset.eq T ,
$
using unit vectors for the edge and the reader set. It is a sum of cones. An added vector is realized by measuring all but two readers of $G_T$ in Fourier bases. The omitted copies produce a known linear phase on the retained pair. Arbitrary real decompositions are allowed for the moment.

#result[Lemma 6 (real cone)][
  $K^+$ is exactly the set $n,g>=0$ and $w dot x<=a dot n+c dot g$ for the 96 prices. In particular an extra all-party resource can specify either one GHZ state or one unit of product padding in an order.
]
#proof[
  Use dual coordinates $(a,-w,c)$. Start with the 28 defining normals of $K$ and the five nonnegative $c$ axes. This gives the dual of the product of $K$ with the nonnegative GHZ orthant. Those extra orthant rays already belong to $K^+$ since one can drop a supplied pair. The original 28 normals are facets, as checked by rank eight on their zeros among the 267 generators. These generate the real cone by Lemma 5 and rationality.

  Intersect the dual with $c_T>=w_e$ successively. Keep the rays in each closed halfspace. For every positive and negative pair spanning a two-face, add the primitive ray of their segment at equality. A new extreme ray comes from a two-face since cutting a face through its relative interior lowers its dimension by one. The two-face condition is rank 12 for the common active normals, using all 267 original generators, the five coordinate rays and the previous added vectors.

  The exact counts after the five reader sets in order are $53,70,87,104,104$. Removing eight coordinate axes leaves the 96 rows of Table 1, including the prescribed maxima for $c$. The computation is in #raw("verification/routing_prices.py"). This proves the equality by polyhedral duality.
]

#pagebreak()
== Removing an integer GHZ triple

#result[Lemma 7 (integral allocation)][
  Every integer point in $K^+$ is a sum of an integer point of $K$ and nonnegative integer multiples of the 18 reader vectors.
]

For a price call $a dot n+c dot g-w dot x$ its slack. Removing $h(T,e)$ reduces this slack by the *charge* $c_T-w_e$, always 0, 1 or 2. Choose any reader set $T$ with $g_T>0$, taking triples first, and a real decomposition into the listed vectors and the base cone. Denote the coefficients at $T$ by $alpha_e$, with $sum_e alpha_e=g_T$. If $alpha_e>0$ every price with strictly positive charge has positive integral slack. The only possible blocker of a full unit at this edge is therefore a row of charge two and slack one.

Suppose every eligible choice is blocked. First let $T=A B C$. In the order $A B,A C,B C$, every row having charge two has charges a permutation of $(2,1,0)$. Take $A B$ of maximum coefficient and, after swapping $A,B$ if needed, take the zero of its blocker at $A C$. Then
$
  1 >= 2 alpha_(A B)+alpha_(B C)
    = g_T+alpha_(A B)-alpha_(A C) >= 1.
$
Hence $g_T=1$, $A C$ is also maximal and every summand away from $T$ has zero slack for that blocker. Apply the argument to $A C$. If its blocker has zero at $B C$, apply the argument to $B C$ as well.

Here is the small finite observation used to finish. On the common zeros of the selected blockers outside $T$ one has $x_(A B)=n_P$. For reproducibility, form 285 vectors by adjoining the 18 new options to the 267 vectors of Lemma 5. Inspect each vector that is zero on both blockers with charges $(2,0,1),(0,2,1)$, or on any triple of blockers having charge two on the three respective links. The first test has $2 times 2$ row choices and the second $4^3$. Every surviving vector satisfies the identity. The routine #raw("peeling") checks these cases exactly. Thus $x_(A B)-n_P=alpha_(A B)$, impossible for integers since two positive coefficients share the maximum and sum with the third to one.

#pagebreak()
== Removing an integer four-party label

Now only $g=g_(A B C D)>0$ remains. Use $s(D_v)$ and $s(H_i)$ for the degree and matching slacks with these GHZ states included. Row 9 and its permutations are sums of these constraints, so delete them. Inspection of Table 1 leaves just the twelve permutations of row 12 as possible blockers. If such a row charges two on $e$, the opposite edge has endpoints $u,v$ and the row has slack
$
     s(H_i)+s(D_u)+s(D_v)-g
$ <r-blocker>
for a matching $i$ other than the matching of $e$. Its charges are two on $e$ and one on each link of the remaining third matching. Each of the three slacks in @r-blocker has charge one on $e$. For $alpha_e>0$ each is thus at least one. Blocking requires $g>=2$.

Let $t_1>=t_2>=t_3$ be the three matching totals of the $alpha$'s in decreasing order. In a nonempty matching take the larger coefficient. Its blocker implies $1>=2 alpha_e+t_j$ for one of the other two matchings. Hence $t_1+t_3<=1$ and $t_2+t_3<=1$. Together with $g>=2$ this forces
$
    g=2, quad (t_1,t_2,t_3)=(1,1,0).
$
Each of the four positive links now has coefficient $1/2$. Each of the three slacks in @r-blocker must be exactly one for the blocker at each positive edge. In particular every vertex has degree slack one, entirely supplied by the four half-units. The residual point of $K$ has every degree tight.

For this residual point summing degrees gives $L=2m$. The three total constraints imply $n=0$. The cut constraints give $E_i>=0$ with sum zero, hence each opposite sum is zero. Since the vertex degrees are also zero, all six entries vanish. The original $x$ must then have four half-integral entries, contradicting integrality. Some full unit can always be removed. Iterating proves Lemma 7. #box[$square.stroked$]

The argument proves existence for *any* triple chosen first. The software subtracts the largest integer multiple supported by the slacks, and permanently skips any option that can no longer be afforded.

#pagebreak()
== Nonnegative outputs and the period

By Lemma 6 the least extra all-party budget for an order is exactly $lambda$. Scale the instance by $h$ so the budget is integral. Use Lemma 7, labeling the last $h lambda$ four-party units as padding. Let $b'$ be the stock after the actual GHZ allocations, $z$ the proposed retained target and $l$ the padding vector. Initially
$
 z=h y-l, quad sum_e l_e=h lambda, quad (h n,z-b') in K.
$
The relaxation may have assigned too much padding to an edge. We show how to avoid any negative output.

#result[Repair][
  Suppose $z_e<0$. In a conformal decomposition of the base order choose a vector $u$ consuming $e$. With $i_e$ the positive unit on that link, one of $u+i_e$ or $u+i_e-i_f$ belongs to $K$, the latter for some link $f$ produced by $u$. Check this on the 29 negative positions of Table 2 by testing @r-base. Permutations preserve the result. The first possibility would lower the optimal budget by one and so cannot occur here. The second moves one unit of padding from $e$ to $f$. Since $(z-b')_f>0$ by conformality, the decrease at $f$ cannot make it negative.
]
The sum of negative parts strictly decreases and no additional stock is needed. Apply Lemma 5 to the final base order. Resolve squares by doubling the entire protocol if required when $m=0$. Each of the padded slots contributes squared fidelity $1/d$. This proves the constructive part of Theorem 1.

The same repair works with the least *integer* budget $ceil(lambda)$ on one batch, since saving a whole unit would again contradict minimality. In particular with at least one cluster the best number of simultaneously perfect requested pairs, allowing an arbitrary subset to be omitted, is $sum_e y_e-ceil(lambda)$. To see the upper bound, dropping any one pair reduces any normalized deficit by at most one. The converse below applies to the remaining exact order.

For example $n=(2,2,2)$, $y=(1,3,1,3,1,3)$ with no other inputs gives $lambda=9/4$ by row 14 and the feasible schedule. Thus the denominator four really occurs in the padding problem. This does not exclude other protocols attaining the same fidelity at a shorter length.

#pagebreak()
= Why no separable operation beats a price

We prove for every row, including permutations, that
$
   sum_l q_l d^((W_l-C)/k) <= 1 ,
$ <r-moment>
allowing the nonnegative integer order $y_l$ and hence $W_l$ to depend on the record. The input inventory is fixed. Refine to product Kraus operators $K_l=⨂_v K_(l,v)$ with $sum_l K_l^dagger K_l<=I$. Define
$
    p_l=norm(K_l Psi)^2, quad
    q_l=abs(⟨Phi_(y_l)| K_l |Psi⟩)^2
$
on the normalized input $Psi$. Refinement preserves sums of unnormalized overlaps for a pure target. Discarded systems can be measured into the refined record. We work with finite sums, which suffice for finite-dimensional separable maps with fixed output. Bounds for countable instruments follow from the finite subsums.

For any density matrix $tau$ on the input let $b_l (tau)=tr(K_l tau K_l^dagger)$. Call this a test. Its sum is at most one, even if $tau$ is entangled. In particular $p_l$ is a test. We obtain single-record estimates of the form
$
    q_l d^((W_l-C)/k) <= product_j b_l (tau_j)^(theta_j)
$ <r-tests>
where the $theta_j>=0$ sum to one and the tests are independent of the output order. Hölder gives @r-moment. In this section we usually suppress $l$. For a fixed target, use the maximizing row or $sum_l q_l<=1$ to obtain @r-converse.

== Shared letters that can be expanded

A product of GHZ factors with $G$ joint words can always be expanded at a cost $k log_d G$ in $C$. Indeed the normalized sum has coefficients $1/sqrt(G)$. Cauchy–Schwarz bounds its $q_l$ by the sum of $G$ squared overlaps for the fixed words. Each fixed word is locally preparable. Apply @r-moment to each and divide by $G$. This works with arbitrary record-dependent orders. We will keep a GHZ source coherent whenever the direct proof gives a lower cost.

#pagebreak()
== Total weight with some links ignored

For $B_(i,J)$ merge the two endpoints of every ignored edge in $J$ into a single party. They are disjoint and lie within their respective sides of split $i$. Internal input Bell pairs can then be prepared locally and ignored target pairs traced out. The resulting instrument is still separable across the enlarged parties. Let $Y'$ count the remaining target pairs and $B'$ the remaining input pairs. Expand all GHZ factors as above, at one unit each.

Write $N_0=d^(n_i)$. The $i$ clusters have coefficient matrix $M/N_0$ in the letters $u,v$ repeated on the two sides, with $M^dagger M=N_0 I$. The remaining input has $R_0=d^(2(m-n_i)+B')$ product words $t$ of equal amplitude magnitude. For a fixed word $t$ the local output column on the first side depends on $u$ and on the second on $v$.

For crossing target letters $z$, contract the columns on the first side by summing over all target letters internal to that side. Denote the result by $A(z,u)$, omitting Bell normalizations. Write $A_0(u)$ for the product of column norms. Then $sum_z abs(A(z,u))^2<=A_0(u)^2$. Indeed at fixed $z$ contract each internal letter by Cauchy–Schwarz at its two readers. After squaring, summing over independent local restrictions of $z$ bounds the common sum since the restrictions jointly determine $z$. The same holds for $B(z,v),B_0(v)$ on the opposite side.

Multiplying the fixed-word overlap by $d^(Y'/2)$ gives
$
 N_0^(-1) sum_(z,u,v) A(z,u) M_(u v) B(z,v).
$
By the operator norm of $M$ and Cauchy–Schwarz over $z$, its squared modulus is at most $N_0^(-1) sum_(u,v) A_0(u)^2 B_0(v)^2$. Cauchy–Schwarz over the normalized remaining word coefficients now gives
$
  q_l <= d^(-Y') N_0 R_0 b_l (tau_"word").
$ <r-word>
The test is uniform on the input product words, since the diagonal norms average over $N_0^2 R_0$ choices. If ignored output systems are traced out, sum this bound over the extra refinements. The original overlap is bounded by the retained one. This proves rows 2–4. It is the word argument of \[A\] applied after grouping.

#pagebreak()
== Local ranks and interpolation

Use $Y=sum_e y_e$. After any chosen word expansions, restrict each input to its local support, of dimension $d^(a_v)$ at site $v$. Write $s_i$ for the logarithm of the Schmidt rank across split $i$. The nonzero Schmidt coefficients across every cut are equal. Each cluster contributes one at each site and one on its own split, two on either other split. A shared letter contributes one at each reader and one across every cut it crosses. The cluster assertions follow by Fourier orthogonality on its own cut and by distinct equal-magnitude words on another cut.

We use the following deficits, now on the *unexpanded* input factors that remain:
$
 D_v &= d_v (y)-a_v , \
 H_P &= Y+y_(A B)+y_(C D)-sum_v a_v+s_P , \
 U_(A B) &= Y+y_(A B)-a_A-a_B-b_(C D) .
$ <r-indices>
Their cluster and link terms give Table 1. Their natural charges for a coherent $G_T$ are respectively $bold(1)_(v in T)$, $abs(T)-1$ and $abs(T inter {A,B})$. We will explain the full GHZ accounting after proving the estimates.

== A filter on a single output letter

Treat all copies on an edge as one letter of dimension $D_e=d^(y_e)$. Following the filter construction of \[Z, Section S7, Eqs. (S17)–(S18)\], for an endpoint $v$ of a selected link $e$ take
$
  R_(v,e)=D_e tr_("other outputs") (K_v K_v^dagger)/norm(K_v)_"F"^2 .
$
Here the denominator is the squared Frobenius norm. Omit zero operators. Act on that register of the output column by $R_(v,e)^(z/2)$, using powers on its support and zero on its kernel. The unfiltered column lies on that support. Purely imaginary powers therefore act as local unitaries after extension on the kernel.

We choose at most one endpoint on each selected link. At real part $+1$, moving a filter to the normalized target costs no norm because $tr(R_(v,e))=D_e$. This remains true simultaneously for all selected links. At real part $-1$ the reduced operator of the filtered column is bounded by $norm(K_v)_"F"^2 I / D_e$, directly by multiplication on the support.

#pagebreak()
== Combining estimates without dimension losses

Every amplitude so filtered is a finite sum of exponentials of linear functions in the complex parameters. If its squared modulus at each real vector $u_j$, with *arbitrary imaginary translates*, is bounded by $B_j$, its original squared modulus satisfies
$
   q <= product_j B_j^(theta_j)
   quad "if" quad sum_j theta_j u_j=0, quad
   sum_j theta_j=1, quad theta_j>=0 .
$ <r-lines>
Apply the Hadamard three-lines theorem on a segment, then induct on the number of points. The functions are bounded on each such vertical strip because the real vectors range over a compact segment. Use positive perturbations for zero bounds. This approach is related to the matching-price interpolation in \[Z\]. In one exceptional GHZ case we will need an ordered two-stage interpolation.

#result[Two estimates at positive powers][
  With a $+1$ on any set of selected links and zero real parts elsewhere the squared amplitude is at most $p_l$, by moving the filters to the target and using Cauchy–Schwarz. If the positive links are all nonincident to $v$, the stronger bound
  $
    p_l d^(-D_v)
  $
  holds. The modified target has unchanged equal Schmidt coefficients across $v$ of rank $d^(d_v (y))$. The unfiltered output has rank at most $d^(a_v)$. Projection of the target onto any local subspace of that dimension proves the bound, including for unnormalized vectors.
]

#result[Three degree deficits][
  For row 8 project each of $B,C,D$ onto the output support of its local Kraus operator, of rank at most $d^(a_v)$. Leave $A$ unchanged. The projected target squared norm is at most
  $
    product_v norm(Pi_v)_"F" / d^Y <= d^(-(D_B+D_C+D_D)/2).
  $
  Indeed the expectation of the tensor product of the projectors is a network sum with two indices per Bell edge and denominator $d^Y$. Eliminate each double index by Cauchy–Schwarz at the two readers, replacing each incident array by its norm on the eliminated index. This gives the product of Frobenius norms. The $A$ projector is the identity. Multiplication by $p_l$ proves the row with $k=2$.
]

#pagebreak()
== A Fourier proof of the interpolation used here

For these filters one can also bypass analytic continuation. Diagonalize each positive matrix on its support. On a boundary with fixed real parts, allow its individual eigenvalues to have *independent* phases. This is more freedom than a common imaginary translate. The norm estimates use only the moduli, since the phase factors are unitaries commuting with the respective filters. At a positive real part we can move them onto the target. At real part zero they may be retained on the output. These statements also apply to every boundary below, subject to the order of interpolation for the conditional filter.

The amplitude is a polynomial $P$ of degree at most one in each of $s$ variables, one per spectral value of each active filter. Use separate variables even for identical matrices on distinct registers. Slice-dependent filters can likewise use disjoint sets of variables, since the slices are added. Held-fixed parameters are absorbed into coefficients.

#result[Finite interpolation lemma][
  Suppose $r_(j v)>0$ are radii, $j=1,...,k$ and $v=1,...,s$, with $product_j r_(j v)=1$ at every coordinate. If $abs(P(r_j u))^2 <= B_j$ whenever all $abs(u_v)=1$, then $abs(P(bold(1)))^(2k)<=product_j B_j$. Multiplication of vectors is componentwise.
]
#proof[
  Expand $P^N=sum_t a_t X^t$ with $0<=t_v<=N$. Evaluate on $r_j$ times the full grid of $(N+1)$st roots of unity. The discrete Fourier coefficient at $t$ is $a_t r_j^t$, so $abs(a_t)^2 (r_j^t)^2 <= B_j^N$. Multiplying over $j$ cancels all radii. Summing coefficients and using the largest modulus gives
  $
    abs(P(bold(1)))^(2k N) <= (N+1)^(2 k s) (product_j B_j)^N .
  $
  Taking $N$th roots and passing to the limit proves the claim, including zero bounds.
]

The Lean theorem #raw("FilterInterpolation.interpolate") checks the complete finite-polynomial statement, from Fourier separation through removal of the polynomial loss. Repeated endpoints realize rational weights. To interpolate at a nonzero point, absorb its positive radii and any desired phases into the polynomial first. A slice-dependent parameter that has been restored to zero is held at the identity in the next step.

#pagebreak()
== The two negative-power estimates

#result[Matching estimate $H_P$][
  Place real part $-1$ on one endpoint of $A B$ and one of $C D$. With zero real parts elsewhere, the squared amplitude is at most
  $
     b_l (tau_0) d^(-H_P), quad tau_0=I / d^(sum_v a_v).
  $ <r-H>
  To see this, fix the crossing target letters $z$ on the split $P$. Apply the adjoints of the filtered operators on $A,B$ to the crossing basis vectors and the *unnormalized* internal Bell vector. Call the resulting input vector $u_z$. Write $M_A,M_B$ for the filtered output Gram operators reduced to the internal letters. By expanding the repeated internal index,
  $
    sum_z norm(u_z)^2 = tr(M_A^top M_B)
     <= norm(K_A)_"F"^2 norm(K_B)_"F"^2 / D_(A B) .
  $
  Use the filtered bound at one endpoint and the trace at the other. The same argument gives $v_z$ on $C,D$. The input coefficient matrix has operator norm $d^(-s_P/2)$. Thus the squared amplitude is bounded by $d^(-Y-s_P) (sum_z norm(u_z)^2)(sum_z norm(v_z)^2)$ by Cauchy–Schwarz over $z$. Inserting the two estimates gives @r-H.
]

#result[Single-link estimate $U_(A B)$][
  Give just the $A B$ filter real part $-1$ at $A$. With $rho_(C D)$ the reduced input on $C,D$, the bound is
  $
     b_l (tau_(A B)) d^(-U_(A B)), quad
     tau_(A B) = (I_(A B) / d^(a_A+a_B)) ⊗ rho_(C D).
  $ <r-U>
  Write each filtered local operator on $A,B$ as $sqrt(M_v^"full") V_v$ by polar decomposition, with $V_v$ a contraction. Moving both positive factors onto the target gives squared norm
  $
   d^(-d_A (y)-d_B (y)+y_(A B)) tr(M_A^top M_B)
     <= d^(-d_A (y)-d_B (y)) norm(K_A)_"F"^2 norm(K_B)_"F"^2 .
  $
  This follows by tracing out $C,D$ from the target before the two factors are applied. The untouched $C D$ Bell state is still required.
]

#pagebreak()
== Paying for the complementary link

Project onto that $C D$ Bell state before applying $V_A,V_B$ and drop these contractions in the upper bound. The input marginal $rho_(C D)$ is a mixture of states of Schmidt rank at most $d^(b_(C D))$. Indeed all two-site marginals of the clusters and coherent GHZ factors are separable. For a cluster, tracing two sites either kills both coherences or leaves a diagonal mixture by Fourier orthogonality. Only the pre-existing $C D$ pairs contribute rank. Local filtering, including imaginary powers and tracing other output registers, preserves this mixture bound. The probability weight of the projection is therefore at most
$
 d^(b_(C D)-y_(C D)) tr(K_(C D) rho_(C D) K_(C D)^dagger).
$
Here $K_(C D)=K_C ⊗ K_D$. Combine with the preceding norm estimate, using $d_A (y)+d_B (y)+y_(C D)=Y+y_(A B)$, to obtain @r-U.

== Bookkeeping of the interpolation points

Each line below uses equal weights on $k$ estimates, with one sign per filtered edge. All powers whose real parts are unspecified have real part zero.

+ For rows 5 and 6 add the $p_l$ estimate with plus signs on all the negative links of $U$ or $H$. For row 7 use $D_D$ instead, since $B C$ misses $D$.
+ For rows 10, 11, 13 and 14 the negative link sets of the component $H,U$ estimates are disjoint as sets of *links*. Add the $p_l$ estimate on their union. This yields respectively three, three, three and four points.
+ For row 12 use the $H_P$ estimate with negatives on $A B,C D$, then the $D_B$ estimate with a positive on $C D$ and the $D_D$ estimate with a positive on $A B$.
+ For row 9 use $H_P$, $D_D$ with a positive on $A B$, and $p_l$ with a positive on $C D$. A refinement for one shared label follows.

At each barycenter all real parts vanish. This proves @r-tests for the natural charges, with rows 1 and 8 already handled by rank and rows 2–4 by @r-word.

#pagebreak()
== A shared letter seen by only three sites

For each $T$ add the natural GHZ charges in @r-indices and take the minimum with $k$ using word expansion. For the $B$ rows use 1. Direct substitution gives $c_T$ for all 70 combinations of Table 1 and reader sets except one, up to the indicated site relabelings. For row 9 the letter on $A B D$ costs three by this rule, but the largest price on a link inside $A B D$ is only two.

Keep all such letters coherent as one label $s$ of dimension $G$. Expand the other types if the previous rule calls for it. In what follows $D_D,H_P,a_v,s_P$ include the coherent $s$. Use the notation $K_(A,s),K_(B,s),K_(D,s)$ for input slices, with Frobenius norms $A_s,B_s,J_s$. Use a filter on the output $A B$ at $A$ built *separately* from $K_(A,s)$, and the filter on $C D$ at $C$, independent of $s$. A zero slice contributes zero throughout. Write the overlap as the coherent sum of the slice amplitudes divided by $sqrt(G)$.

#result[First boundary][
  At real parts $(+1,0)$ for these two filters, let $p_(l,s)$ denote the unfiltered branch probability on input with the letter fixed at $s$. The input rank at $D$ has dropped by a factor $G$. Since $A B$ misses $D$, the squared slice amplitude is at most $p_(l,s) d^(-D_D)/G$. By Cauchy–Schwarz the squared coherent amplitude is bounded by
  $
     b_l (tau_"fix") d^(-D_D), quad b_l (tau_"fix")=G^(-1) sum_s p_(l,s).
  $
  This test corresponds to dephasing the shared letter.
]

#result[Second boundary][
  At $(-1,-1)$ apply the matching estimate before adding the amplitudes. The squared Schmidt norm factor for each fixed input is now $G d^(-s_P)$, canceling the $1/G$ in the squared coherent normalization. The squared overlap is at most
  $
     d^(-Y-s_P-y_(A B)-y_(C D)) norm(K_C)_"F"^2
       (sum_s A_s B_s J_s)^2 .
  $ <r-coherent>
]

#pagebreak()
== Restoring the coherent sum

Use Cauchy–Schwarz in the form
$
  (sum_s A_s B_s J_s)^2 <= (sum_s A_s^2 B_s^2) sum_s J_s^2 .
$
The right side times $norm(K_C)_"F"^2$ is the trace of the full effect against the projector requiring the input letters at $A$ and $B$ to agree. The $D$ copy is independent in this projector. Its trace is $d^(sum_v a_v)/G$. Normalize it to a test $tau_"agree"$. Thus @r-coherent is at most
$
     b_l (tau_"agree") d^(-H_P)/G .
$

The two estimates hold with arbitrary imaginary translates of both exponents. Interpolate halfway to obtain at $(0,-1/2)$
$
   (b_l (tau_"fix") b_l (tau_"agree") d^(-D_D-H_P)/G)^(1/2).
$
This is a squared-amplitude bound. At this stage set the first exponent *exactly* to zero, allowing all imaginary translations only on the second. The $s$-dependent operators have disappeared, so the original coherent input is restored. At $(0,+1)$ the ordinary probability bound $p_l$ applies. Interpolation with weights $2/3,1/3$ gives
$
   q_l^3 <= p_l b_l (tau_"fix") b_l (tau_"agree") d^(-D_D-H_P)/G .
$ <r-last>
The correction $1/G$ removes one unit of cost per $A B D$ label. Using the ordinary probability bound with imaginary powers still depending on $s$ would have been unjustified. The order of the two interpolations is essential.

This proves row 9. All estimates now give @r-moment, completing the proof of Theorem 1. #box[$square.stroked$]

#result[What is optimized][
  On the constructive periods these inequalities are tight for *unconditional* squared fidelity and therefore also for deterministic fidelity. The postselected product $p F$ never exceeds that optimum. Our proof does not determine the whole tradeoff curve between a prescribed success probability and conditional fidelity.
]

#pagebreak()
= Reusing an exactly returned catalyst

== An upper bound from simultaneous target tests

Fix $N$, a finite catalyst and a deterministic catalytic channel with squared fidelity $F$. Prepare the catalyst once with extra Bell pairs. A single laboratory can generate a purification and teleport the other shares in sufficiently large registers. For each price denote this fixed preparation cost by $J$. It may depend arbitrarily on $N$ and the catalyst.

Use the channel $t$ times with fresh inputs and the same catalyst, keeping all outputs out of future operations. Each output has the same marginal because the catalyst marginal is unchanged. Consider the commuting projectors onto the ideal targets of the $t$ output blocks. Their joint probability law is used only to analyze the state. If $M$ is the number of hits, $EE M=t F$.

For any subset of $j$ blocks the probability of simultaneous hits there is at most $d^((t N C+J-j N W)/k)$, by discarding the other outputs and applying Theorem 1 in its individual-price form. Expanding the generating function for any $s>0$, then applying Jensen, gives
$
 (1+s)^(t F) <= EE (1+s)^M
   <= d^((t N C+J)/k) (1+s d^(-N W/k))^t .
$
Take $t$th roots and send $t$ to infinity first. With $s=d^(N W/k)$, for $W>0$,
$
   F <= (N C+k log_d 2)/(N W).
$
This is uniform over finite catalysts at each $N$. It proves the asymptotic upper bound even without a restriction on correlations.

For product return use the repetition argument of \[Z, Section S2.A\]. If the returned catalyst and output factor exactly, the $t$ outputs are a product by induction, since the protocol touches only the next fresh input and the catalyst. Taking all $t$ targets together gives
$
    F^t <= d^((J+t N(C-W))/k).
$
The same root limit and maximization over prices recover the original finite bound. No dimension restriction as a function of $N$ was required.

#pagebreak()
== A finite stationary construction

The number $f_*$ is rational. There are integers $T>=1$ and $0<=K<=T$ such that $K/T=f_*$ and $T$ inputs yield $K$ complete orders exactly. Indeed all price inequalities for this scaled order hold, and Theorem 1 allows a common doubling. For blocklength $N$ use $N$ copies of this exchange. Below one input or order refers to an entire block of $N$ batches.

Take a uniform phase $r in {0,...,T-1}$, independent uniform shift $j$ on the same set and independent uniform offset $s in {0,...,L-1}$ for $L>K$. Set
$
 u_i (j)=bold(1){(i+j) mod T < K}, quad
 z=s+K-sum_(0<=i<r) u_i (j).
$
Store only the shared classical flag $(r,z)$, together with $r$ complete inputs and $z$ complete orders in fixed padded registers. Conditional on the flag the stored state is fixed. This mixture is the catalyst. The hidden shift and offset are *not* stored in additional registers.

On each use sample $j,s$ conditional on the flag with their stated law. Add the fresh input and deliver one stored order if $u_r (j)=1$. Otherwise deliver a product of zeros. If the phase wraps, use the $T$ accumulated inputs to restore $K$ orders. Advance the phase and update $z$. The reserve is never negative. For fixed sampled $j,s$ the flag rule is precisely that of the next phase since there are $K$ deliveries per cycle. Uniform phase proves exact stationarity. The marginal output has fidelity at least $K/T$.

Let $B$ be the binary delivery decision. It is independent of the new phase. Conditional on that phase and any new reserve in $[K,L-1]$, every shift is equally possible. The probability outside the interval is $K/L$, so the mutual information of $B$ with the new flag is at most $K/L$ bits. Given that flag the catalyst state is fixed, and the delivered state depends only on $B$. Data processing gives the same bound on the quantum mutual information. Take $L$ tending to infinity. This proves Theorem 3. #box[$square.stroked$]

At $f_*=1$ the delivery is certain and independent. In particular the two-copy square task admits an exact one-copy conversion with a mixed flagged catalyst.

#pagebreak()
= A test of five-source processing

== Proof of Theorem 2

Call $A B,C D,A C,B D$ the marked links. Consider a fixed input partition as in Theorem 2 and one refined record. It gives a product of unnormalized output vectors over input groups. Let $r$ of the requested pairs have ports in different groups. Within group $j$, contract the $Y_j$ entirely internal Bell pairs against their target and let $q_j$ be the squared norm of the vector left over. Then
$
    q_l <= d^(-r) product_j q_j .
$ <r-port>
Indeed contraction with the remaining Bell bras has a normalization $d^(-r/2)$. Eliminate each shared index by Cauchy–Schwarz on its two incident arrays as in the proof of row 8. The squared norms $q_j$ correspond to ignoring the exterior ports for that group's fidelity test.

For a group of $m_j$ clusters with largest multiplicity $M_j$, use @r-word with no ignored internal links. This gives $q_j <= d^(2m_j-M_j-Y_j) b_(l,j) (tau_"word")$. The cost $2m_j-M_j$ is at most $3m_j/2$ for $m_j<=4$, except for a triple with one of each assignment. On such a triple use row 13, whose weights on all marked links are three. Its two matching estimates and the probability estimate give
$
  q_j <= d^(14/3-Y_j) b_(l,j) (tau_0)^(2/3) p_(l,j)^(1/3) .
$ <r-triple>
Both statements hold after tracing out the exterior ports. Refine on those ports in product bases and sum by Hölder to see this explicitly.

There are at most $N$ exceptional triples because each needs an $R$. The total cost is at most $(3/2)5N+N/6=23N/3$. Also $r+sum_j Y_j=8N$. The remaining test factors in @r-port are the geometric mean with weights $2/3,1/3$ of two global tests. Each uses a fixed tensor product over the input partition, taking the same word test in both for ordinary groups. Branch completeness and Hölder now give $sum_l q_l<=d^(-N/3)$. This argument permits relabeling output ports separately on each record. Averaging over independently sampled input partitions is harmless. #box[$square.stroked$]

#pagebreak()
== A three-setting test without feedback gates

Use $N=1$ and $d=2$. Distribute five independent sources and lock the eight output slots and Pauli frame. Only then sample one of $X,Y,Z$ uniformly and independently of the production stage. Measure both ends of every link in that basis. After the announced frame correction, accept if all eight parity signs are positive for $X,Z$ and all negative for $Y$. Keep every trial. Loss counts as failure.

The three pass projectors commute and are diagonal in the product Bell basis. The target passes all three. A different basis word passes at most one, since a single wrong Bell label fails two of the three signs. Therefore for a four-or-fewer grouping as defined above, the pass probability is at most
$
   (1+2 F_0)/3 <= 0.862468, quad F_0=2^(-1/3).
$ <r-thresh>
For a success-only substate of trace $p$, the bound used here is $(p+2p F)/3$, so silent postselection would invalidate the test. The null also covers a classical mixture of product Pauli errors on the input ports by absorbing each error on its branch. Arbitrary untrusted sources, entangling preparation errors between groups, quantum memory from earlier trials and untrusted measurement devices are outside the guarantee.

#result[Static measurement circuits][
  The circuit has 20 qubits, with 15 two-qubit gates in source preparation and 20 local controlled signs. All four measured flags are in the last slot of their respective laboratories. The corrections are $Z$ signs on one end of each pair. In $X,Y$ settings flip the corresponding data parity if its two controlling flags differ. All measurements can be terminal. The generator #raw("eight_experiment.py") emits three OpenQASM 3 files and scores the complete records. A device executing all operations on one processor still requires a trusted implementation of the source boundary, the laboratory partition and the private setting choice.
]

Qiskit state-vector simulation gives 4,096 equiprobable accepted words per setting. An independent exact test checks the same 12,288 words, including all four flag bits, and detects a single incorrect data parity. These are ideal circuit checks. No physical device was run.

#pagebreak()
== Readout assumptions and statistical decisions

The default procedure uses @r-thresh. For an optional calibrated analysis assume each output bit independently flips with a setting-independent probability in $[r,1/2]$, where the minimum $r$ is fixed before data collection. The flag frame must be setting-independent. This is a lower bound on inevitable noise and cannot be inferred from an upper error bound or from a mean over qubits.

One may factor off an independent flip of rate $r$ on every data bit. The remaining symmetric flips amount to local depolarization before the ideal test and can be absorbed into the null strategy. Write $e=2r(1-r)$. The target passes with probability $a=(1-e)^8$. Every other product Bell word mismatches at least one link in at least two settings. Its score is bounded by $b=(1-e)^7(1+e)/3$, attained with one erroneous pair. Thus
$
    q_0 >= b+(a-b) F_0
$
is a valid predeclared null ceiling. The scorer takes $F_0<=0.793702$ and rounds the result upward to six decimal places. Uncertainty or drift that prevents use of this calibration calls for $r=0$. Estimating $r$ from additional trials would require a separate confidence budget.

#result[Sequential test][
  Let $S_n$ be the pass count after $n$ trials and fix an alternative $q_1>q_0$ before looking at the data. Set
  $
    M_n = (q_1/q_0)^(S_n) ((1-q_1)/(1-q_0))^(n-S_n).
  $
  If the conditional pass probability given all previous records is at most $q_0$, the expected multiplicative increment is at most one. Thus $M_n$ is a nonnegative supermartingale starting at one. Stopping at the first crossing of 100 or at a fixed horizon, then increasing the horizon, proves that the probability of ever crossing 100 is at most one percent. This permits classical adaptation between trials under the stated conditional null. Use the complete ordered stream and one predeclared analysis. The script checks crossing at the selected peak by integer products.
]

The default alternative is $q_1=0.91$. In calibrated mode with reduced ceiling the predeclared alternative is $q_1=q_0+0.027$. Both are fixed design choices for the following synthetic scenarios.

#pagebreak()
== A reproducible noise calculation

For each one- or two-qubit gate before basis selection, insert a uniform nonidentity Pauli on its support with respective probabilities $p_1,p_2$. Model basis rotations and readout by independent flips of rate $p_r$ on all twenty bits, including flags. There is no idle error, routing overhead, leakage, drift or loss in this calculation.

For a fixed setting, write the pass indicator as the product of eight factors $(1+S_j)/2$, where $S_j$ is the corrected sign with the desired value made positive. For each of the 256 subsets, propagate the product of its signs backwards through the Clifford gates. If the Pauli is nontrivial at $u$ one-qubit and $v$ two-qubit gate supports, and the measured parity has weight $w$, the subset contributes
$
  2^(-8)(1-4p_1/3)^u (1-16p_2/15)^v (1-2p_r)^w .
$
A uniform nonidentity fault on $h$ qubits has mean commutation sign $-1/(4^h-1)$ on any nonidentity Pauli, which proves the formula. The independent forward check propagates 587 single faults and convolves the resulting parity masks. It agrees in rational arithmetic for all three settings and all rows below.

#block[
#set text(size:10.75pt)
#table(columns:(1fr,1fr,1fr,1.2fr,1.35fr,1.3fr),align:center,
  table.header([$p_1$],[$p_2$],[$p_r$],[*Mean pass*],[*Default*],[*Calibrated*]),
  [0.01%],[0.20%],[0.20%],[91.059%],[above],[—],
  [0.02%],[0.30%],[0.50%],[83.719%],[below],[above],
  [0.05%],[0.50%],[1.00%],[72.107%],[below],[—],
)
#text(size:10pt,fill:gray)[*Table 3.* Model predictions compared with 86.2468% by default. Only row two additionally assumes a certified flip floor of 0.40%, giving a ceiling of 81.0037%.]
]

For independent trials, count the surviving binary histories by Pascal's recurrence, removing counts as soon as $M_n>=100$. Weight surviving histories by their Bernoulli probabilities. Rounding the pass probability down to a millionth gives a conservative crossing probability by monotonicity. For row one at 1,000 trials this gives at least 96.29%. For the calibrated row two at 4,000 trials it gives at least 94.24%. These are planning estimates under the explicit model. They are not hardware performance claims.

#pagebreak()
= How large are the routing errors?

Fix a nonempty demand direction $y$. Throughput means the largest real $t$ for which $t y$ is achievable per batch in the asymptotic closure. Denote the true throughput by $R_0$. Compare two outer estimates. $R_"cut"$ uses the four single-site and three two-versus-two cuts. $R_"sum"$ imposes those and also
$
    t sum_e y_e <= 2m-max_i n_i+sum_e b_e+sum_T g_T .
$
The right side is the best total yield with free choice of receivers. Apply the cluster grouping of \[A\] and keep one link from each shared label. A third, inner estimate $R_"link"$ replaces each cluster separately by one freely chosen Bell link, allowing the resulting links and all other resources to be processed together.

#frame[
  *Theorem 8 (sharp comparisons).* For all the inventories of Theorem 1,
  $
     R_"link" <= R_0 <= R_"sum" <= R_"cut", \
     R_"cut" <= 2 R_0, quad R_"sum" <= 3/2 R_0, quad R_0 <= 2 R_"link".
  $
  Each of the three factors is optimal.
]

#result[Three extremal networks][
  A single $P$ passes all ordinary cuts for $A B,C D$. The total bound gives $R_0=1/2$, attained by alternating the two links. Next take one $Q$ and one $R$ and demand two $A B$ pairs and one $C D$. Even the total bound passes but $H_P$ gives $R_0<=2/3$. Over three batches turn four sources into $A B$ and two into $C D$, attaining $2/3$.

  Finally take one $P$ and an additional $B C$ pair. The free step gives $A B,C D$ simultaneously, saturating the degrees at $A,D$. If the source is reduced first to one arbitrary pair, the row $B_(R,{B C})$ counts at most one unit towards the two requested links because it ignores the extra $B C$ pair. Alternating the two direct links attains half throughput. A stored link can therefore double the value of retaining the phase coherence of a single cluster.
]

#pagebreak()
== Fourteen short certificates

Write the seven cut capacities in order $A,B,C,D,P,Q,R$. Table 4 gives *twice* the multipliers used to add their inequalities. For each price, the combined cut weights cover $w$ componentwise, and the combined input capacities are at most $3C/2$ except for row 2, where they are at most $2C$. Check by multiplying the seven digits by the actual cut dimensions in logarithmic units for each of the 14 input types, and dividing by two. The link columns serve also as output checks. For row 2 use the total test directly when available.

#block[
#set text(size:11pt)
#table(columns:(1fr,1.3fr,1fr,1.3fr),align:center,
  table.header([*Price row*],[*Doubled weights*],[*Price row*],[*Doubled weights*]),
  [1],[0002000],[8],[0222000],
  [2],[1111000],[9],[0002022],
  [3],[0110001],[10],[0200222],
  [4],[0000002],[11],[0110132],
  [5],[0110110],[12],[0202022],
  [6],[0000022],[13],[0000224],
  [7],[0112110],[14],[0222222],
)
#text(size:10pt,fill:gray)[*Table 4.* For example the $H_P$ price uses one copy of each of the $Q,R$ cuts. The highest relative overcharge on any input is $3/2$, at a $Q$ or $R$ cluster.]
]

Theorem 1 implies the two claimed outer guarantees. To prove the inner guarantee, the throughput after separate reduction equals that with each cluster replaced by one four-reader GHZ state. Theorem 1 allocates such a state to one link, and both the GHZ and the cluster can supply any such link. Replacing cluster price $a_i$ by $k$ reduces the corresponding capacity by at most a factor two since $a_i<=2k$ for every row. This finishes Theorem 8. #box[$square.stroked$]

Without extra stock or GHZ factors the worst factor for separate reduction improves to $5/3$. It serves any distribution of $m$ pairs and full processing gives at most $2m-max_i n_i<=5m/3$. The five-link order from one of each type attains the factor.

#pagebreak()
== A finite benchmark

The ratios are worst-case statements about rates. An independent, finite comparison counts ordered pairs of a labeled inventory and a labeled nonempty demand. Use only clusters, with $m$ from 1 through 5. Enumerate all triples of nonnegative counts summing to $m$ and every six-tuple in ${0,...,m}^6$ other than zero. Larger entries cannot pass even the endpoint test. There is no quotient by permutations. Count each order once per inventory.

#block[
#table(columns:(.55fr,1.25fr,1.25fr,1.25fr),align:right,
  table.header([$m$],[*Seven cuts*],[*Cuts and total*],[*Feasible*]),
  [1],[21],[18],[18],
  [2],[282],[228],[198],
  [3],[1,851],[1,382],[1,235],
  [4],[8,460],[6,171],[5,445],
  [5],[30,207],[21,390],[18,933],
  [*All*],[*40,821*],[*29,189*],[*25,829*],
)
#text(size:10pt,fill:gray)[*Table 5.* Counts passing each test. The last column uses the 25 inequalities and Theorem 1. All calculations are reproducible with #raw("verification/routing_impact.py").]
]
The seven cuts accept 14,992 infeasible orders, or 36.73% of their acceptances. Adding the scalar yield reduces that to 3,360, or 11.51%. These percentages describe this exact finite enumeration. Application frequencies would require a distribution of requests and sources.

== Reading the results operationally

For a time-slotted ideal network the price test can reject a request before generating any states. A violating row specifies the weighted demand and available capacity. For accepted orders a table of multiplicities specifies the required groups of operations and consumes no unlisted links. For qubits, #raw("routing_rates.py --qasm") exports an attaining period with GHZ readers, a single flag broadcast and any required product slots. Gate errors, memories, latency and the probability of successfully distributing the input states must be supplied by a separate physical model. The theorem measures processing conditional on the stated input resources.

The examples also separate two design questions. A controller optimizing only the total count can miss a client bottleneck. A controller that first converts all multiparty resources to individual links can give up a factor two despite having exact knowledge of the intended demand.

#pagebreak()
= Relation to earlier work and scope

The question was motivated by the role of shared indices in arithmetic tensor geometry \[ATG\]. Here we work with actual normalized states and probabilities. No extension theorem about the asymptotic spectrum is assumed. The companion note \[A\] gives the best *total* number of pairs from these cluster assignments. Its word bound and its three-source protocol are used explicitly. They do not specify the possible destinations, as the order on page 1 illustrates.

#result[Closest overlap][
  Zhao \[Z\] studies four-party absolutely maximally entangled states, with a Bell distillation region involving $L+E_i$ and a sharp separable fidelity exponent by complex interpolation. The matching estimate and interpolation adapt that method. The product-return repetition argument is also present there. The two input classes differ even in their cut spectra. Our clusters have one low two-versus-two cut, the position of which varies with the source. Here it is essential to handle their mixture, signed inventories of existing links, partial GHZ labels and a finite integer schedule. The conditional estimate for row 9 and the integer removal of a reader are additional steps in this problem.
]

#result[Other comparisons][
  Entanglement combing \[YE\] designates a center. Random distillation \[FL\] permits choices of recipients. These tasks and general conversion rates \[SME\] provide context for the simultaneous order. The marginal entanglement constraints of \[LPSW\] motivate looking beyond cuts. The square obstruction in \[AM, MGM\] is the reason to distinguish the unassisted zero-cluster boundary. The catalyst limit uses an idea in the spirit of bipartite results \[MPS, PG\]. We make no optimal catalyst-size claim.
]

The proofs give a model of a small ideal switch. They do not solve general multipartite LOCC conversion, characterize noisy mixed inputs or establish experimental performance. Priority remains subject to independent checking, especially against recent preprints. The associated note \[S\] discusses how to audit the source assumption in Section 9, including a smaller ring experiment.

#pagebreak()
== Reproducibility and proof status

All paths below are relative to the
#link("https://github.com/howtoenter/atg-entanglement")[project repository]. The manuscript and implementation are AI-generated research drafts. They have not undergone independent human peer review.

#result[Exact computations][
  Run #raw("python verification/run.py --full --reference"). The finite claims about the generators, lifted prices, reader choices, repairs, schedules and coefficient tables can be checked with Python's standard library. The second integer certificate uses geometric subdivision. Both use the stated list of operations. A sparse integer circuit simulator checks 267 distinct executable vectors, including the three doubled squares, with 3,492 nonzero records. In the generation proof the count of 267 includes the three single squares. A separate 93 circuit tests cover GHZ substitutions and product padding on 13,133 nonzero records.
]

#result[Optional numerical comparisons][
  #raw("verification/qiskit_routing.py") imports the OpenQASM and simulates all 27 canonical executable circuits, including the paired-square realization. On Qiskit 2.6.3 the minimum fidelity over 524 records exceeded $1-10^(-12)$. Six period checks include the 23-qubit, 2,048-branch example of row 9 with squared fidelity $1/2$. #raw("verification/scipy_routing.py") solves the continuous padding and radial allocation problems independently by primal linear programming. On 2,200 seeded inventories with SciPy 1.18.1, all 4,400 numerical optima agreed with the exact values within $5 times 10^(-14)$. These comparisons check implementation, not completeness of the converse.
]

#result[Formal fragments][
  #raw("formal/Interpolation.lean") proves the finite filter lemma. #raw("Network.lean") checks the character sum and local phase identities. #raw("Cone.lean") proves the replacement induction and #raw("Labels.lean") the arithmetic in the tie, blocking and tight-degree arguments after clearing denominators. #raw("Prices.lean") checks finite contractions, the shared-letter Cauchy inequality and scalar cancellations in an alternative argument grouping eigenvalues into bins. #raw("Activation.lean") contains a word estimate. The Lean files do not encode the whole network model, instantiate the Python enumeration, or derive all filter boundary estimates, the catalyst limit or experimental soundness end to end.
]

The rate and allocation programs use rational arithmetic. Their running time can depend on integer bit lengths. Exporting individual gates or individual records requires space proportional to the explicit circuit or dataset.

#pagebreak()
= References

#set text(size: 10.9pt)
#set par(leading: .63em, spacing: .72em)
#result[\[ATG\]][OpenAI. #link("https://github.com/openai/math/tree/main/preprints/Arithmetic-tensor-geometry-December-11-2026")[*Arithmetic tensor geometry*], preprint release of 11 December 2026.]
#result[\[A\]][#link("https://github.com/howtoenter/atg-entanglement/blob/main/paper/activation.pdf")[*Optimal Bell-pair distillation from differently assigned cluster states*], companion note, Sections 1–3 and 7.]
#result[\[Z\]][X. Zhao. #link("https://www.alphaxiv.org/abs/2612.operationally-distinct-perfect-tensors")[*Operationally distinct perfect tensors with identical Bell and GHZ rates*], alphaXiv preprint dated 19 December 2026, Eq. (2), Sections S2.A, S7 and S8.]
#result[\[BFG\]][S. Bravyi, D. Fattal and D. Gottesman. #link("https://arxiv.org/abs/quant-ph/0504208")[*GHZ extraction yield for multipartite stabilizer states.*]]
#result[\[V\]][M. Van den Nest, J. Dehaene and B. De Moor. #link("https://arxiv.org/abs/quant-ph/0308151")[*Graphical description of the action of local Clifford transformations on graph states.*] See also M. Hein, J. Eisert and H. J. Briegel, #link("https://arxiv.org/abs/quant-ph/0307130")[*Multi-party entanglement in graph states.*]]
#result[\[AM\]][S. Akibue and M. Murao. #link("https://arxiv.org/abs/1503.07740")[*Network coding for distributed quantum computation over cluster and butterfly networks*], Section VII.]
#result[\[MGM\]][C. Meignant, F. Grosshans and D. Markham. #link("https://arxiv.org/abs/2104.04745")[*Classical-quantum network coding*], square communication problem in Section 3.]
#result[\[LPSW\]][N. Linden, S. Popescu, B. Schumacher and M. Westmoreland. #link("https://arxiv.org/abs/quant-ph/9912039")[*Reversibility of local transformations of multiparticle entanglement.*]]
#result[\[YE\]][D. Yang and J. Eisert. #link("https://arxiv.org/abs/0907.4757")[*Entanglement combing.*]]
#result[\[FL\]][B. Fortescue and H.-K. Lo. #link("https://arxiv.org/abs/0709.4059")[*Random multiparty entanglement distillation.*]]
#result[\[SME\]][A. Streltsov, C. Meignant and J. Eisert. #link("https://arxiv.org/abs/1709.09693")[*Rates of multi-partite entanglement transformations and applications in quantum networks.*]]
#result[\[MPS\]][P. Masajada, A. Philip and A. Streltsov. #link("https://arxiv.org/abs/2611.03148")[*Correlated catalysis removes the strong converse for entanglement distillation*], preprint, 2026.]
#result[\[PG\]][M. Parentin and R. Ganardi. #link("https://arxiv.org/abs/2612.27193")[*All about entanglement cost*], preprint, 2026.]
#result[\[S\]][#link("https://github.com/howtoenter/atg-entanglement/blob/main/paper/audit.pdf")[*Three hidden bits for a six-qubit test of joint processing*], companion note.]
