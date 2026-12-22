#import "style.typ": *
#let title = "Zero-probability outcomes in the closure of LOCC"
#set document(title: title, date: datetime(year: 2026, month: 12, day: 22))
#set page(paper: "a4", margin: (x: 18mm, top: 18mm, bottom: 19mm),
  header: context [
    #set text(size: 8.6pt, fill: gray)
    #if counter(page).get().first() == 1 [#label[QUANTUM INFORMATION   /   PURE-STATE CONVERSION]] else [#title]
    #h(1fr)
    #if counter(page).get().first() <= 4 [#smallcaps[Research letter]] else [#smallcaps[Supplementary material]]
    #v(-4pt)
    #line(length: 100%, stroke: .45pt + gray.lighten(54%))
  ],
  footer: context [
    #set text(size: 8.6pt, fill: gray)
    #line(length: 100%, stroke: .45pt + gray.lighten(54%))
    #v(-4pt)
    22 December 2026  #h(.45em) · #h(.45em) AI-generated preprint #h(.45em) · #h(.45em) Open for review
    #h(1fr)
    #text(fill: ink, weight: "semibold", counter(page).display("1")) / #counter(page).final().first()
  ])
#set text(font: "Libertinus Serif", size: 11.6pt, fill: ink, lang: "en")
#set par(justify: true, leading: .63em, spacing: .82em)
#set table(inset: (x:4pt, y:5.65pt), stroke: (x:none, y:.42pt + gray.lighten(62%)))
#set list(indent: .7em)
#show link: set text(fill:teal)
#show heading.where(level: 1): it => block(above:11pt, below:6pt, sticky:true)[
  #text(size: 13.6pt, weight: "bold", fill: teal, it.body)]
#show heading.where(level: 2): it => block(above:10pt, below:4pt, sticky:true)[
  #text(size: 11.7pt, weight:"bold", fill:ink, it.body)]
#show math.equation.where(block:true): set block(above: 7pt, below: 7pt, breakable: false)
#let cap(body) = block(above:4pt,below:6pt)[#set text(size:9.55pt, fill:gray)
  #set par(leading:.48em)
  #body]
#let top(..cells) = table.header(..cells.pos().map(c => table.cell(fill:soft, text(fill:teal,weight:"bold",c))))
#let repo = "https://github.com/howtoenter/atg-entanglement"
#let source(p, body) = link(repo+"/blob/main/"+p,body)
#let arc(id, body) = link("https://arxiv.org/abs/"+id,body)
#let Span = math.op("span")
#let op = math.op("op")
#let tensor = $⊗$
#let Vect = math.op("vec")
#let sep = smallcaps[sep]
#let locc = smallcaps[locc]
#let wide(body) = columns(2,gutter:16pt,body)
#let sub(body) = block(above:8pt, below:7pt, inset:(x:10pt,y:8pt),fill:soft, width:100%)[
  #set text(size:10.8pt)
  #body]
#let smalltab(body) = block(above:6pt, below:7pt)[
  #set text(size:10.7pt)
  #set table(inset:(x:4.5pt,y:4.5pt))
  #body]


#let barL = $overline("LOCC")$
#let Adj = math.op("adj")
#let Diag = math.op("diag")
#let Sym = math.op("Sym")
#let fro = $upright("F")$
#let env = math.op("env")

#let regular = $"SEP"_1$
#let barsep = $overline("LOCC") subset.eq_T "SEP"_1$
#align(center,text(size:20pt,weight:"bold",title))
#block(width:100%, inset:(y:7pt), above: 9pt, below: 7pt,
  stroke:(top:.65pt+teal,bottom:.65pt+teal))[
  #set text(size:11pt)
  A separable channel can require product Kraus operators that annihilate the input, even when every party has full local rank before and after a pure-state conversion. Can such operators become necessary in the limit of local protocols? We show that they can always be eliminated. In fact the limiting channel itself admits an invertible product Kraus representation. We compare the transcript laws of the pure source and the maximally mixed state and prove a bound independent of the depth and width of the protocol. This gives an affirmative answer to the inclusion question of Hebenstreit et al. and a finite procedure for a class of sources with symmetry.
]
#wide[
= The issue with a limiting protocol
A branch with zero probability on the source can still be needed to complete a channel on other inputs. #arc("1911.00004")[Hebenstreit, Englbrecht, Spee, de Vicente and Kraus] showed that this occurs even in deterministic pure-state conversion by separable operations. Their Lemma 3 rules it out for finite rounds of local operations and classical communication (#locc). Their Sec. V asks whether the inclusion in #regular persists without the round bound.

Every individual protocol could have only invertible maps and still approach a singular one. A measurement record could also become negligible on the chosen input while retaining appreciable probability elsewhere. Controlling these two probabilities together lets us pass to a limit.

#colbreak()
= Setting
There are $n$ parties of finite dimensions $d_i$ and $D=product_i d_i$. Input and output spaces agree. We call a pure vector _full_ if each local marginal has rank $d_i$. No shared ancillary entanglement is supplied.

Write #barL for the closure of finite-round #locc in diamond norm. It contains infinite-round #locc, and approximants need not extend one another. For the operational definitions and finite trees see #arc("1210.4583")[Chitambar et al., Sec. 2 and Theorem 2].

A channel belongs to #regular if it has a Kraus representation by products of invertible local operators. The subscript $T$ restricts an inclusion to deterministic transformations between full pure states.
]

#frame[
*Theorem 1.* If $Lambda in overline("LOCC")$ maps a pure input $psi$ to a full pure output $phi$, then $Lambda in "SEP"_1$. In particular #barsep. If any sequence of finite local protocols achieves squared fidelity tending to one on $psi$, some #regular channel converts it exactly to $phi$.
]

A channel in #barL can have many Kraus representations. The claim is the existence of one finite representation whose every factor is invertible. We do not require that representation itself to be a local protocol. Conversely, the general class #regular includes conversions that even the closure excludes. We give an example and a finite test for a family of symmetric sources in the supplement.

#image("figures/likelihood-cuts.svg",width:100%,alt:"A path first passes threshold x with a bounded overshoot. From there a positive fraction of reference mass avoids the next threshold.")
#cap[*Figure 1.* Run the same protocol on $psi$ (law $P$) and on $I/D$ (law $Q$). A live history retains high conditional probability of a good output. Schematic paths illustrate the two ingredients. A local measurement bounds the first overshoot. The collection of all remaining measurements bounds the probability of a further drop. Neither bound counts rounds.]

#pagebreak()
#label[UNIFORM COMPARISON]
= A depth-independent estimate on finite trees
Refine all operations to single Kraus outcomes. Subsequent decisions may ignore the extra information. Include local randomness, ancillas and the final discards in this refinement. One site acts per step. Each prefix is a product map. At a node $v$ let $P_v,Q_v$ denote its probabilities on $psi$ and on $I/D$. Drop nodes with $Q_v=0$. Write $Z_v=P_v/Q_v$, so $Z_"root"=1$.

Fix $0<beta<=1$. A terminal record is good if it has positive source probability and all its normalized output marginals have least eigenvalue at least $beta$. Write $b=P("not good")$. A node is live if $P_v>0$ and $P("good" mid v)>=3/4$. Set
$
 mu=beta/2, quad rho=mu/4, quad kappa=1/4 (beta/(4D))^n .
$
#frame[
*Lemma 2.* For any such protocol and any integer $k>=0$, the terminal likelihood satisfies
$
 Q(Z_"end"<=rho^k) <= (1-kappa)^k + (4 b)/(mu rho^k) .
$
]
#wide[
== A local step cannot fall too far
Across the cut of site $i$ the Schmidt rank stays at most $d_i$. At a live node its $d_i$th squared Schmidt coefficient is at least $3 beta/4$. Indeed the sum of all weights after the largest $d_i-1$ cannot increase on average. This is a #arc("quant-ph/9902033")[Vidal tail]. To check it at a local measurement use the unmeasured side. Its reduced state is unchanged on average and the tail is concave as the infimum of linear functionals over complementary projections.

Consequently the source reduction on site $i$ has rank $d_i$. Its support is the whole range of the cumulative local map, which also contains the reference reduction. The source reduction thus dominates $mu$ times the reference reduction. Testing on the next local effect shows that every child $w$ of a live node satisfies
$
 Z_w >= mu Z_v . #h(1em) (1)
$

== A set of good continuations
At a live node restrict the remaining maps to these local ranges. Their product space again has dimension $D$. Consider any collection of good descendant leaves of conditional source probability at least $1/2$. We claim its conditional reference probability is at least $kappa$.

#colbreak()
For one such continuation $M=⨂_i M_i$, set
$
 p=norm(M psi_v)^2, quad
 s=norm(M)_op^2, quad t=tr(M^dagger M) ,
$
where $psi_v$ is the normalized current source. Thus $p<=s<=t$. Write $r_i$ for the ratio of the least to the greatest eigenvalue of $M_i^dagger M_i$. Evaluate the output marginal on a least left singular vector of $M_i$ and bound the other factors by their operator norms. This gives
$
 beta p <= r_i s .
$
The least eigenvalue of $M^dagger M$ is $s product_i r_i$. If $p>=t/(4D)$, every $r_i>=beta/(4D)$. Its probability $q$ on _any_ normalized state in the current product space therefore satisfies
$
 q >= (beta/(4D))^n (p-t/(4D)) . #h(.4em) (2)
$
For $p<t/(4D)$ the right side is negative, so the same inequality holds.

Completeness gives $sum t<=D$ on the selected leaves. Summing (2) proves the claim. The reference here may have been strongly biased by earlier measurements. Only its support matters. This is why the same $kappa$ works again at any live prefix.
]

#pagebreak()
#label[THE LIMIT ARGUMENT]
= Controlling the records that can disappear
Both probability laws use the same tree, including refinements of discarded systems. They can assign very different weights to the leaves. To compare them we stop at intermediate nodes. The comparison is uniform over all finite refinements and all communication patterns.

#wide[
== Proof of Lemma 2
For $0<x<=1$ let $R(x)$ be the $Q$-probability of reaching $Z<=x$ through live nodes only, including the node reached. Take the first such hit $v$. By (1), $Z_v>=mu x$ even if the step crossed far below $x$. A hit at the root also satisfies this bound.

From $v$, the conditional source probability of ever reaching $Z<=rho x$ is at most $1/4$. Indeed, on the disjoint first hits $w$ of this lower level,
$
 P_w/P_v = (Z_w/Z_v) (Q_w/Q_v)
 <= 1/4 Q_w/Q_v .
$
The first hits may include non-live nodes. Since $v$ is live, the good leaves avoiding this lower level have conditional source probability at least $3/4-1/4=1/2$. By (2) their conditional reference probability is at least $kappa$. Summing over first hits $v$ gives
$
 R(rho x) <= (1-kappa) R(x) .
$
Thus $R(rho^k)<=(1-kappa)^k$.

Any remaining path ending below or at $x$ first ceased to be live without a previous hit. Its first non-live node $u$ has $Z_u>=mu x$ by (1) or by the root value. The $P$-masses of all first non-live nodes sum to at most $4b$, since at each more than a quarter of this mass goes to bad outputs. Hence
$
 Q(Z_"end"<=x) <= R(x)+ (4 b)/(mu x) .
$
This proves the lemma. $square.stroked$

For any event $E$ of terminal records, add $P(E)/rho^k$ to the bound of Lemma 2 to bound $Q(E)$. It follows that $b,P(E) -> 0$ together imply $Q(E) -> 0$, even if the event changes with the protocol.

#colbreak()
== Proof of Theorem 1
Take finite protocols tending to $Lambda$. Let $2 beta>0$ be the smallest local eigenvalue of $phi$, minimized over sites. The mean squared overlap of the source outputs with $phi$ tends to one. By continuity of the eigenvalues on the compact pure-state space, $b -> 0$.

For each fine terminal map $K$ put $M=K/sqrt(Q_K)$ where $Q_K=tr(K^dagger K)/D$. Sample $M$ with weights $Q_K$. These laws are on a fixed compact space of product matrices of squared Frobenius norm $D$. It is compact since one can normalize the local factors separately. Pass to a weakly convergent subsequence with limit $nu$.

The continuous function $z(M)=norm(M psi)^2$ is exactly the terminal likelihood. The set $z<rho^k$ is open. Lemma 2 and the open-set bound for weak convergence give, for each fixed $k$,
$
 nu(z=0) <= nu(z<rho^k) <= (1-kappa)^k .
$
Taking $k -> infinity$ eliminates the zero set. The expected squared norm of the component of $M psi$ orthogonal to $phi$ tends to zero. This too is a continuous integral. Hence almost surely $M psi$ is a nonzero multiple of $phi$. Every local factor of $M$ must be invertible by the output ranks.

Finally the mean Choi matrix of $M(dot) M^dagger$ is the Choi matrix of $Lambda$ by continuity. This barycenter belongs to the ordinary convex hull of the full-measure set of invertible records, even though that set need not be closed (A1). At most $D^4$ terms suffice. Absorb square roots of their weights into the maps. This proves the channel statement. For input-specific convergence use compactness of the set of channels to select a converging subsequence first. $square.stroked$
]

#pagebreak()
#label[CONSEQUENCES]
= Three qubits and a necessary role for unused outcomes
Take $psi=(|000⟩+|111⟩)/sqrt(2)$, let $X$ flip a qubit, and fix $0<s<1$. Consider the target
$
 phi=h psi , quad h=(sqrt(I+s X))^(tensor 3)/sqrt(1+s^3) .
$
Both states are full. This example is the GHZ form of the three-qubit separation of #arc("1911.00004")[Hebenstreit et al., Sec. IV A]. Theorem 1 excludes even a sequence of deterministic local approximations to this target. We give a direct check of the two separable claims.

#wide[
== Exact by a separable channel
For each even-weight three-bit word $a$ take $h Z^a/2$, where $Z$ is the Pauli sign and $Z^a$ applies it at the indicated sites. All four send $psi$ to $phi/2$. Only the empty and full products of $X$ survive in the sum of effects, which is
$
 (I+s^3 X^(tensor 3))/(1+s^3) .
$
The residual is $2s^3/(1+s^3)$ times the projector onto the negative eigenspace of $X^(tensor 3)$. Split that projector into its four rank-one product projections in the $X$ basis. Multiplying them by the square root of the coefficient gives a trace-preserving completion. They vanish on $psi$.

== Impossible with invertible factors
Suppose a product $M$ with invertible factors gives $M psi=lambda phi$. The product $S=h^(-1) M/lambda$ fixes $psi$. It must preserve or exchange the two terms of $psi$ individually. To see this, its last two factors preserve the support $Span(|00⟩,|11⟩)$, which has just two product lines. Comparing the full vector fixes both coefficients. Therefore
$
 ⟨000|M^dagger M|111⟩
 = abs(lambda)^2 s^3/(1+s^3)>0 .
$
This contradicts the vanishing off-diagonal of a complete family of such effects. See also #arc("0910.3295")[Cui, Helwig and Lo] for interference constraints on probabilistic GHZ conversion.

#colbreak()
== How the conclusion changes
For any full pure pair for which #regular fails, compactness now gives a strict gap below one in the achievable squared fidelity of deterministic #locc. Lemma 2 controls probability mass and by itself need not yield a useful numerical fidelity margin.

Full local rank is essential. The local reset channel sending every input to $|000⟩$ has a finite local implementation and no invertible Kraus representation. Every Kraus operator has range contained in this line. Likewise, discarding input dimensions changes the question. For instance the #source("paper/separation.pdf")[eight-qubit conversion] reduces the number of qubits at one site. It needs a different argument.

== When symmetry helps
For a source with finite unitary product symmetries, every invertible leaf of an exact pure conversion is fixed up to scale by one symmetry and the output filter. The comparison above shows that these leaves exhaust the limiting reference law. The supplement uses the one-site nature of a local split a second time. If the symmetry conjugations commute, we obtain a finite decision procedure from the symmetric source, together with a finite protocol whenever approximation to arbitrary accuracy is possible.

This equivalence needs restrictions. A #source("paper/infinite.pdf")[separate construction] uses two filtered GHZ states of local dimension twelve to require unbounded rounds, while three broadcasts suffice on average.
]

#sub[*Status and scope.* AI-generated preprint by OpenAI Codex (GPT-6). No human validation, priority determination, peer review or journal submission is implied. Lean checks the probability argument given its local hypotheses and selected scalar steps. The reduction from quantum operations and the limiting argument are given in writing. #source("paper/priority.md")[Literature notes] · #link(repo)[Reproducibility materials].]

#pagebreak()
#[
#set text(size:10.95pt)
#set par(leading:.57em,spacing:.74em)
#label[SUPPLEMENTARY MATERIAL]
= A1. Normalization and passage to a finite decomposition
== The two experiments use the same maps
Purify local ancillas, keep all Kraus labels and refine every final partial trace in a local basis. A fine cumulative map $K_v=⨂_j K_(v j)$ sends the fixed input ports to whatever local registers occur at node $v$. If an operation is forgotten, the new label is ignored in subsequent decisions. The full tree is trace preserving. For a channel of any fixed finite round count, the finite-outcome reduction of #arc("1210.4583")[Chitambar et al., Theorem 2] applies before refinement. Its use here has one reported outcome, the channel itself.

At a node of nonzero reference probability the reference state is
$
 sigma_v = ⨂_j (K_(v j) K_(v j)^dagger)/(tr(K_(v j)^dagger K_(v j))) .
$
The source state, when defined, is the pure vector $K_v psi/sqrt(P_v)$. Its local supports lie in the respective ranges. Thus the restriction in (2) uses all of $sigma_v$. Local memory never changes the number of columns of $K_(v j)$. For any conditional Kraus family $M_l$ from these ranges, $sum_l M_l^dagger M_l=I$ on their product. In particular the trace budget is $D$.

For a good descendant the local reduction of $M_l psi_v$ before normalization is at least $beta p I$. If $u$ is a least left singular vector of $M_(l i)$, the squared norm after contracting with $u^dagger$ is at most $sigma_min(M_(l i))^2 product_(j!=i) norm(M_(l j))_op^2$. This proves the inequality used in (2). The final local matrices are square on the indicated ranges. The spectral argument does not require a lower bound on $p$ uniform over the records.

== A finite barycenter
Use unnormalized vectorization, so $J(M)=|Vect(M)⟩⟨Vect(M)|$ has trace $D$ in the normalization of page 3. Each protocol's Choi matrix is $sum_K Q_K J(K/sqrt(Q_K))$. These matrices converge to the Choi matrix of the limiting channel. In fixed dimension all the usual norms on channels induce the same topology.

For completeness, a bounded random vector in a finite-dimensional real affine space has expectation in the convex hull of any set containing its values almost surely. Start with the closed convex hull. If the expectation lies in its relative interior, choose a small surrounding simplex inside it and approximate the vertices by points of the ordinary convex hull. The expectation stays inside. At a relative boundary point a supporting affine functional is nonnegative with zero expectation, hence zero almost surely. Restrict to that hyperplane and repeat in lower dimension, ending with a singleton if needed. Compare #arc("math/0502473")[Bayer and Teichmann, Corollary 2].

Here the Hermitian matrices with fixed trace have real affine dimension $D^4-1$. Carathéodory gives at most $D^4$ invertible product Kraus maps for the channel. If only the transformation matters, apply the same argument to $M^dagger M$ in dimension $D^2-1$. At most $D^2$ maps suffice since the required barycenter is identity and all maps send $psi$ into the target line.

== A nearly invisible record
In the $X$ basis the normalized GHZ source is uniform on even words. On three successive sites filter toward a fixed odd word, using a diagonal outcome with squared amplitudes $1/2$ on the favored letter and $1/8$ on its alternative. Stop on the complementary outcome. Repeat $m$ cycles on the continuing path. Setting $y=4^(-m)$ gives
$
 Z_"continue"=2(3y+y^3)/(1+y)^3 .
$
The numerator counts the three single and one triple deviations needed for even parity. This ratio tends to zero. Yet throughout the continuing path the weights of the three single deviations differ by at most a factor of four. They provide both letters at every site. The triple deviation has at most the largest single weight. Every complementary outcome changes ratios by at most $7/4$. Thus all leaves have least local eigenvalue at least $1/32$. A pointwise positive lower bound independent of the protocol would fail. #source("verification/likelihood.py")[Exact tests] check both laws for 16 cycles, a variant with terminal projections introducing null records, and the channel on page 4.

]
#pagebreak()
#label[AN INDEPENDENT APPLICATION]
= A2. A finite set of possible final effects
The preceding proof supplies information about the entire limiting law. This gives a local constraint even when invertible separable maps exist. Consider full-local-rank pure states of the same local dimensions, $psi$ and $phi=h psi$, where $h=⨂_j h_j$ is invertible. Both vectors are normalized. Suppose all invertible product symmetries fixing $psi$ form a finite group $G$ of product unitaries, as global matrices. Put $H=h^dagger h$ and assume $tr H=d$, the total input dimension.

#frame[
*Theorem 3.* Form the orbit of $H$ under $S^dagger H S$ for $S in G$, recording each product as a tuple of local factors normalized to trace one. If $phi$ is outside the local unitary orbit of $psi$ and $F^*_(#barL)=1$, two distinct tuples must agree at all but one site.
]

#wide[
== Why only these leaves can remain
Normalize each final product Kraus map $M$ to $tr M^dagger M=d$ and use the removed squared scale as probability. These probabilities sum to one and are those of the tree under the maximally mixed input. The tuple of normalized local effects changes in one coordinate per step. The weighted mean of that coordinate is its value at the parent.

As in Theorem 1, if fidelity tends to one, take a weak limit of the probability measures on normalized product maps. These maps form a compact set. The mean effect is identity. The nonnegative squared component of $M psi$ perpendicular to $phi$ has zero mean. Hence either $M psi=0$ or $M psi=lambda phi$. In the latter case every local map is invertible by the target ranks. Thus $M=lambda h S$. The trace hypothesis forces $abs(lambda)=1$. Since the mean of $norm(M psi)^2$ is one, the former case has zero weight. The trace hypothesis here also follows from Theorem 1 under the assumption of unit limiting fidelity.

== A test for reaching one tuple
Suppose no two tuples differ at just one site. Fix a tuple with positive limiting mass. For each of the $n$ coordinates choose an affine functional $u_j$ that is zero there and at least one at all other distinct values in that coordinate, including the root value if different. This is possible since the local orbit lies on a sphere about the maximally mixed state. Use a supporting linear form and rescale. For a singleton with no distinct values use zero.

#colbreak()
The root tuple differs from the chosen one. Otherwise $H=I$ by normalization. Consider the nonnegative separately convex function
$
 B=max(0, max_j (-u_j), sum_j u_j-2 sum_(j<k) u_j u_k) .
$
It vanishes at every orbit tuple. Indeed, away from the chosen tuple there are at least two positive entries, each at least one, and $2 u_j u_k>=u_j+u_k$ for two such entries.

Put $delta=1/(4(n-1))$. A path ending with all $u_j<delta$ must visit a node with one $u_i>=delta$ and all the others at most $delta$, since each step changes only one entry. On this compact crossing set $B$ has a positive minimum. A negative entry already gives strict positivity. Otherwise
$
 2 sum_(j<k) u_j u_k <= 2(n-1) delta sum_j u_j .
$
Charge each pair to the larger entry to see the inequality.

Stop at the first visit to this set or at a leaf. By separate convexity the terminal mean of $B$ bounds the stopped mean from above. The probability of such a visit therefore tends to zero. This contradicts positive limiting mass in the open box about the chosen tuple. $square.stroked$

#cap[*Scope.* This condition concerns arbitrarily accurate transformations on one input. No restriction on the number of rounds or on the speed of convergence is used. The condition is necessary. An adjacent pair alone need not supply a protocol.]
]

#pagebreak()
#label[THREE QUTRITS]
= A3. Three qutrits and a strict fidelity gap
#arc("1511.03158")[Hebenstreit, Spee and Kraus, Lemma 9 and Theorem 10] give pure-state conversions by separable operations for which even an infinite-round local protocol cannot return the target exactly. See also the treatment of zero-probability outcomes in #arc("1911.00004")[Hebenstreit et al., Sec. IV C]. Theorem 3 excludes sequences converging to the target for the seed-to-target family. The distinction matters because #locc is not closed. See #arc("1210.4583")[Chitambar et al.] for the operational definitions.

#wide[
== A specific pair
Let $psi$ be the normalized sum of the cyclic shifts of $|000⟩, |012⟩, |021⟩$ with weights $1,2,4$, respectively. Here shifts add the same value modulo three to every letter. Divide by $sqrt(63)$. The local marginals are $I/3$. Let $X$ shift by one and $Z$ multiply letter $j$ by $exp(2 pi upright(i) j/3)$. Define
$
 T(U,V)=I+1/8 (U+U^dagger+V+V^dagger) ,
$
$
 H=T(X,Z) tensor T(X Z,X Z^2) tensor I .
$
Each factor has trace three and minimum eigenvalue at least $1/2$. Set $h=sqrt(H)$.

By Lemma 2 of #arc("1511.03158")[the three-qutrit paper] the symmetries are the nine $S=(X^a Z^b)^(tensor 3)$. Their genericity conditions hold. The three positive coefficients are distinct, $1+8+64>3 dot 1 dot 2 dot 4$, and the largest entry dominates the sum of the other two in both the coefficient and pair-product triples. This excludes the listed phase cancellations.

The two nontrivial factors of $H$ use disjoint sets of nonidentity Weyl labels, each consisting of two independent directions and their negatives. Averaging $S^dagger H S$ therefore leaves only identity. Indeed a pair of labels survives only if its sum is zero. Hence $h psi$ is normalized and the maps $h S/3$ give the exact output by #sep.

Each nonidentity symmetry changes both nontrivial local factors. Invariance would require a Weyl label commuting with two independent directions. If $U psi=h psi$ for local unitary $U$, the symmetry $h^(-1)U$ would be unitary and $H=I$, a contradiction. Theorem 3 gives $F^*_(#barL)<1$.

#colbreak()
== The crossing in two coordinates
For a chosen local normalized effect $x_0$ take $u=64 tr(x_0(x_0-x))$, and similarly $v$ at the second site. The root gives $u=v=4/3$. The nine orbit points project to the origin and two other positions. Each of the two Weyl directions with a changed phase contributes one to the corresponding score by orthogonality. A nonidentity label commutes with exactly one of the four directions. The function
$
 B_2(u,v)=max(0,u+v-2u v)
$
vanishes on all three. Where one coordinate is at most $1/2$ and the other at least $1/2$, it is at least $1/2$ even for negative arguments.

#image("figures/qutrit-barrier.svg",width:98%,alt:"An axis-aligned path from the root to the chosen orbit point must visit one of the shaded regions.")
#cap[*Figure 2.* The fourfold points represent eight other tuples. The path illustrates the one-coordinate rule. The probability of ending with $u,v<1/2$ is bounded by twice the terminal mean of $B_2$.]

== General coefficients
For the whole cited family, scale each local effect to trace three with third factor identity. The disjoint-support average still equals identity and fixes the output normalization. All four specified nonidentity coefficients at each active site are nonzero. The same orbit argument applies using Theorem 3 directly. The exact check of the nine operators and 81 scores is in #source("verification/sep_split.py")[sep_split.py].
]


#pagebreak()
#label[FINITE SYMMETRIES]
= A4. A finite test when conjugations commute
Keep the assumptions of A2 on $psi$ and $G$. Suppose that at each site the conjugations induced by $G$ commute as maps, even if the local unitary representatives commute only up to phases. Let $phi=h psi$ be normalized. Local unitaries are free, so take $h=sqrt(H)$, $H=h^dagger h$. In the unit fidelity case $tr H=D$ is necessary. Indeed Theorem 1 gives maps $lambda h S$ with $sum abs(lambda)^2=1$. Taking the trace of completeness gives the claim. This step removes any need to assume equality of traces in advance.

#frame[
*Theorem 4.* Starting from this symmetric source, arbitrary approximation by #locc is equivalent to an exact finite-round protocol. With the group and target filter given, the following rule decides existence. If it succeeds, reversing the steps constructs the protocol.
]

Reject if $tr H!=D$. Otherwise fix the local traces at $d_j$ by rescaling the factors. While some $H_i$ differs from identity, seek a symmetry fixing every $H_j$ for $j!=i$ by conjugation and changing $H_i$. If no such pair exists, reject. Replace $H_i$ by its average over the cyclic group generated by this symmetry. Accept when all factors are identity.

== Necessity and termination
If fidelity tends to one, the tree of normalized local effects has a limiting leaf law on the orbit in A2. Apply the above linear averaging to coordinate $i$ of _every_ node in every approximating tree. The root and the one-coordinate mean rules remain intact. The law now converges to one supported on the new orbit because averaging commutes with the symmetry action. We only claim these are trees of convex splits. No physical realization of the projected trees is required.

The proof of Theorem 3 from the crossing test onward applies after each such projection. As long as the root is outside the new orbit, two orbit tuples must differ at exactly one site. Applying an inverse group element identifies an allowed move. Every symmetry fixing the old tuple fixes the new one, and the chosen symmetry now fixes it too. The stabilizer size therefore at least doubles. There are at most $floor(log_2 |G|)$ moves, in any order of allowed choices.

== Sufficiency
For a step $H -> H'$ let $T$ be the cyclic subgroup used. Starting at $sqrt(H') psi$, laboratory $i$ measures with maps
$
 L_S=|T|^(-1/2) sqrt(H_i) S_i (H'_i)^(-1/2) , quad S in T .
$
Their effects sum to identity by the averaging rule. Broadcast $S$. Each other site applies $S_j$, which commutes with its positive filter. Every branch gives $sqrt(H) psi/sqrt(|T|)$ since $S psi=psi$. All intermediate vectors have norm one before branch weights, because each step averages conjugates of the whole effect by symmetries of $psi$. This proves the theorem.

#cap[The finite-round last-measurement condition and the reverse construction are related to #arc("1606.04418")[Spee et al., Theorem 1] and #arc("1607.05145")[their detailed treatment]. Here the projected limiting laws let us continue without a last measurement. The #source("paper/rounds.pdf")[companion paper] minimizes the number of broadcasts.]

#pagebreak()
#label[VERIFICATION]
= A5. Scope, checks and related questions
== What is formalized
#smalltab[
#table(columns:(1.12fr,2.88fr),align:left,
  top([File],[Proof obligation]),
  [#source("formal/Likelihood.lean")[Likelihood.lean]],[Trees with any finite number of children. The hypotheses are (1) and the lower reference mass for surviving paths of good source mass at least half. The file proves the first-crossing estimate, the recursion for $R$, the charge for non-live nodes and the bound in Lemma 2 for every $k$.],
  [#source("formal/FullRank.lean")[FullRank.lean]],[Given the spectral inequalities on each continuation, derive (2) and sum it on an event. Other results check a one-step comparison and the vanishing of an atom given the bounds for every $k$.],
  [#source("formal/LocalSplit.lean")[LocalSplit.lean]],[Selected scalar convexity and crossing inequalities, including the explicit two-coordinate test of A3.])
]
All three files use Lean 4.28.0 and Mathlib. See the #source("formal/README.md")[instructions] for reproducing the build. The operational interpretation of the trees, the eigenvalue and rank arguments, convergence of the measures, the convex hull step and Theorems 3–4 remain mathematical arguments. The three-qutrit check uses the symmetry classification cited in A3. It checks the displayed operators and twirl by exact arithmetic.

== Variants
The same proof works if every unit vector in the support of the output density matrix has full local ranks. The unit sphere in that support is compact, so one may again choose a single positive $2 beta$. The mean squared component outside the support tends to zero. In the limit the nonzero output vectors lie in that support almost surely. Thus Theorem 1 still gives a representation by invertible product maps of the limiting channel.

By contrast an instrument can have several full-rank target vectors whose span contains lower-rank ones. If a separate classical outcome selects one of a fixed finite number of full pure targets and the mean error relative to these targets tends to zero, one can keep this outcome in the limiting measure. Use the smallest of the finitely many spectral bounds and take the barycenter in the direct sum of the outcome Choi spaces. The same conclusion then holds outcome by outcome.

== Context
#arc("1103.5096")[Gour and Wallach] analyze local symmetries and transformation criteria. #arc("1911.00004")[Hebenstreit et al.] identify why noninvertible maps matter for general separable operations. #arc("2307.05192")[Gunn et al.] study approximate and ensemble transformations. #arc("2310.05362")[Cohen] develops necessary conditions for approximating specified channels and instruments. Our comparison instead uses two distributions on one refined classical transcript, uniformly in the number of rounds. The conclusion concerns a single input at fixed dimensions. It does not bound many-copy rates or decide unrestricted local reachability for all sources.

#sub[*Disclosure.* The papers, diagrams, software and proofs in this repository have the same AI origin. The companion results and this note require independent review. No external evaluation is claimed.]
