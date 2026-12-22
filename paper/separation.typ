#import "style.typ": *
#let title = "A separable fidelity beyond the closure of LOCC"
#set document(title: title, date: datetime(year: 2026, month: 12, day: 22))
#set page(paper: "a4", margin: (x: 18mm, top: 19mm, bottom: 19mm),
  header: context [
    #set text(size: 8.6pt, fill: gray)
    #if counter(page).get().first() == 1 [#label[QUANTUM INFORMATION   /   NETWORKS]] else [#title]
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
#set text(font: "Libertinus Serif", size: 11.25pt, fill: ink, lang: "en")
#set par(justify: true, leading: .61em, spacing: .82em)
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
#align(center,text(size:20.1pt,weight:"bold",title))
#block(width:100%, inset:(y:7pt), above: 9pt, below: 7pt,
  stroke:(top:.65pt+teal,bottom:.65pt+teal))[
  #set text(size:10.95pt)
  A source distributes eight qubits to four laboratories. They want three Bell pairs. We compute the best deterministic squared fidelity of a separable channel, $0.62644451356 dots$, and prove that no sequence of protocols using only local operations and classical communication (#locc) can approach it. The upper bound uses a four-vertex inequality and an integer certificate. At equality certain local effects determine one another. A separately convex function turns this rigidity into an obstruction for arbitrarily many rounds. The argument reduces the separation to an optimization over at most five weighted product records.
]
#image("figures/deterministic-gap.svg",width:100%,alt:"Four laboratories, an eight-qubit input and a half-open interval for the LOCC supremum ending at the separable optimum.")
#cap[*Figure 1.* (a) Each vertical solid link is a Bell pair. A controlled sign between the two dark links prepares the cluster $P$. (b) The interval locates the unknown #locc supremum. Its left endpoint is achievable. The right endpoint is excluded even in the closure. The length of the interval is not a lower bound on the gap.]

= The price of requiring a local protocol
For bits $i,j,a,b$ take the two pure stabilizer states
$
 |Psi⟩ = 1/4 sum_(i,j,a,b) (-1)^(i j) |i a⟩_A |i b⟩_B |j⟩_C |j a b⟩_D ,
 quad |Omega⟩ = |Phi_4⟩_(A B) |Phi_2⟩_(C D) ,
$
where $|Phi_d⟩=sum_(k=0)^(d-1)|k k⟩/sqrt(d)$. We score a channel by $F=⟨Omega|rho_"out"|Omega⟩$ on this input. There is no postselection or additional shared entanglement. All parties may keep memory.

#frame[
*Theorem 1.* Let #sep consist of trace-preserving channels with product Kraus maps and let #barL be the closure of finite-round #locc. For the single input above,
$
 3sqrt(3)/2-2 <= F^*_(#barL) < F^*_("SEP") = (1+3c)/2 ,
 quad c=sqrt((7sqrt(105)-69)/384) .
$
]

#wide[
The lower bound is $0.598076 dots$. It is optimal if the order is $A B -> C D -> A B$ with arbitrary operations within the rules of the individual laboratories. The #source("paper/gap.pdf")[companion paper, S9–S10] proves this and gives a circuit. A1 below recalls the construction. The strict upper inequality imposes no order and gives no numerical margin.

#colbreak()
A separable channel can specify product Kraus maps without arranging them in a tree of local decisions. To see the difference, we first maximize over all such channels. We then compress a tree to two matrix variables, only one of which changes at a time. A constraint at optimal leaves limits how this tree can split, even very close to optimality.
]

#pagebreak()
#label[THE LOCAL OBSTRUCTION]
= When two effects determine each other
Think of a protocol as a tree. A leaf specifies one cumulative Kraus map at each laboratory. Sum the effects of the children of any node to recover the parent effect. The following test works with much smaller variables. It handles both an unbounded number of branches in a sequence and vanishingly small steps.

#frame[
*Lemma 2.* Let $x,r$ range over compact convex sets in finite-dimensional real affine spaces. At a node only one entry changes and its parent value is the weighted average of its children. For a separately affine vector $L(x,r)$ define $f(x)$ to be the Gram determinant of its linear part in $r$, and $g(r)$ that of its linear part in $x$, in fixed orthonormal bases. If $f g=0$ at the root, there is a finite constant $K$, independent of the tree, such that at the leaves
$
  EE[f(x) g(r)] <= K EE[norm(L(x,r))^2] .
$
]

#wide[
== Proof
Take the function $K norm(L)^2-f g$. With $r$ fixed its second derivative in a direction $h$ of $x$ is
$
  2 K norm(L_x h)^2 - g(r) f''(x)[h,h] .
$
All eigenvalues of $L_x^T L_x$ are bounded on the compact domain. Their product is at most a constant times the smallest eigenvalue. Hence $g(r) norm(h)^2 <= C norm(L_x h)^2$ uniformly, including at singular points. The polynomial $f$ has bounded second derivatives there. A large enough $K$ makes the display nonnegative. The same argument applies in $r$. Now apply Jensen's inequality at every split. The root value is nonnegative. $square.stroked$

If $L$ vanishes at every optimal leaf, the left side must go to zero along an optimizing sequence, provided we can take limits with these weights. But at a zero where either input uniquely fixes the other in the full affine spaces, the product of the two Gram determinants is positive.

== Compressing the eight-qubit problem
Keep the input blocks $X_i=A_i^dagger A_i$ obtained by fixing $i$ in the cumulative map at $A$. The other three laboratories contribute a pair $R_i$ of positive two-by-two matrices on the same space (A2). Take $x,r$ to be $X,R$ divided by their respective total traces. With weight equal to the product of those traces, divided by its root value, the hypothesis on each split holds.

#colbreak()
== What the upper bound forces
Write $q_(i j)=tr(X_i R_j)$ and $a_i=tr(Adj(X_i)R_i)$, with $Adj(X)=tr(X)I-X$. Put $t^2=(9+sqrt(105))/6$, $t>0$, and $gamma=2t/(1+t^2)$. The components of $L$ before trace normalization are
$
  q_(0 1)-q_(1 0), quad a_0+a_1-q_(0 1)-q_(1 0),
$
$
  a_0-a_1-gamma(q_(0 0)-q_(1 1)), quad
  [X_i,R_j] quad (i,j=0,1) .
$
Use real and imaginary parts. The last four components are commutators.

We prove that equality in the separable bound makes all components zero. Moreover, records carrying $q_(0 1)+q_(1 0)>0$ have, up to scales, basis and label choices, diagonal entries given by
$
 X=mat(t,1;0,t), quad
 R=mat(t,t^2+1;t^2,t) .
$
The rows index the two blocks. Here the commutators reduce either partial kernel to diagonal variations. The scalar equations leave only scaling. Thus $f g>0$ after normalization.

Completeness requires a fixed positive total of $q_(0 1)+q_(1 0)$. Both partial maps are singular at the root. Lemma 2 therefore excludes equality and, by compactness, convergence to equality. Sections A2–A8 give the details, including leaves invisible on the source.
]

#pagebreak()
#label[THE SEPARABLE OPTIMUM]
= Why three mismatch tests give a sharp bound
For each terminal product record let $q$ be its contribution to the squared fidelity, including its probability. To see how large $q$ could be, consider first the state made by dephasing $i,j$ in $|Psi⟩$. Its three remaining correlations are a common classical letter $i$ and two stock Bell pairs on $A D$ and $B D$. Evaluate the record on this state and on three variations which each break one correlation.

#wide[
== A bound per record
For the common letter reverse one copy of $i$. For each stock, send its local effect at A or B through $Adj$ before computing the expectation. This map is positive and unital on two-by-two matrices. The variation need only assign nonnegative weights to product records, since completeness makes all the weights sum to one for each test.

Write $b$ for the original weight and $b_1,b_2,b_3$ for the variations. We prove
$
   2 q <= b+c(b_1+b_2+b_3) .
$
Summation gives the upper bound in Theorem 1. If some outcome in a separable instrument lacks a separable completion, the unital argument might fail. A different bound for such subchannels is given on page 4.

== How to attain the bound
Use two types of product records. For the first, give the weights
$
 mat(t,1;0,t), quad mat(t,1;0,t), quad mat(0,t;t,1)
$
to the pairs of letters $(i,a),(i,b),(a,b)$ at A, B and D respectively, where weights are squared amplitudes. Three of the four surviving words can be made to contribute coherently to the target. For the second type keep just the equal pairs in each table. It contributes on two coherent words. Randomize over symmetries of the source and complete the unused input diagonals. The latter records annihilate the source. A1 gives the exact coefficients.

#colbreak()
== The obstruction to a rotation
For commuting stock effects the proof is a four-vertex inequality (A3). After a weighted Cauchy–Schwarz inequality each of two labels prefers a pairing of the stock indices. If the pairings disagree, the four preferred words form one parity class of the cube. Their weights are products of incoming edges on a tetrahedron. The mismatch terms run over its transitive triangles. The arithmetic–geometric mean inequality controls all the preferred terms at once.

In general the two effects at A may have different eigenbases, as may those at B. The pairing maximization now gives the largest roots of two quadratics. To make the sum cross two, a polynomial in both rotation angles and the spectra has to vanish. The crucial bound is
$
 cal(R)(alpha,beta) >= sum_(u,v) w_(u v) cal(R)(u,v),
$
where $u,v$ run over $0,pi/2$ and the weights are nonnegative, positive at every corner for interior angles. The four corners are commuting cases. At least one contributing corner is strict when an eigenbasis genuinely rotates and there is a full matched pair of blocks.

A4–A6 give the reduction and an integer proof of the polynomial inequality. It does not use a grid of sampled angles. Two independent expansions of the small determinants agree term for term. The remaining coefficient check uses outward rounding with integers. Singular cases and equality are essential for the local obstruction on page 2 and are analyzed in A2, A3 and A7.
]

#pagebreak()
#label[INTERPRETATION]
= What the gap implies about local protocols
#frame[
*Corollary 3.* There is a positive $eta$ defined by the minimum of a finite semialgebraic problem on five normalized product records and their weights (A8). Every local protocol has squared fidelity at most $F^*_("SEP")-8 eta$. The strict separation persists for sufficiently small changes to the input density matrix and the target test.
]
#wide[
== A test that does not depend on tree depth
The optimum requires some records that use the first table on page 3. At each such record knowing one normalized matrix pair determines the other. Lemma 2 says that a local tree cannot acquire this property at a positive fraction of its leaves while keeping the mean square of the constraint near zero. To translate this into a fidelity loss one needs to retain the normalization of record weights. A8 does so with four scalar statistics. Only five records are needed to match their averages, regardless of how many classical messages were used.

This gives an exact finite specification of a positive lower bound on the loss. We have no useful decimal estimate of this bound. In particular the difference $0.62644 dots -0.59808 dots$ is an _upper_ bound on the loss relative to the local supremum. Improving the protocol or computing that supremum remains open.

== Deterministic and conditional scores
If records with total probability $p$ are accepted and the other outputs ignored, write $F$ for the conditional squared fidelity. A complete separable channel obeys $p F <= F^*_("SEP")$ since omitted records contribute nonnegative scores. For product records with sum of effects at most identity and no separable completion requirement, #source("paper/gap.pdf")[the companion paper, S11] proves
$
  p F <= (1+(sqrt(6)-sqrt(2))/4)/2 .
$
That is $0.629410 dots$ to six decimals after rounding. The same paper gives conditional supremum $3/4$ with acceptance tending to zero. None of these statements implies deterministic local attainability.

#colbreak()
== Earlier separations
The difference between #locc and #sep has many witnesses. #arc("0811.3739")[Chitambar and Duan] consider mixed inputs and pure targets. #arc("1106.1208")[Chitambar, Cui and Lo] obtain probability gaps for EPR distillation from W states. #arc("1511.03158")[Hebenstreit, Spee and Kraus] study transformations of three-qutrit pure states. See #arc("1911.00004")[Hebenstreit et al.] on singular records, and our #source("paper/closure.pdf")[companion result] on the closure for targets of full local rank. Here the target at D has local rank two on an input of dimension eight. That full-rank argument does not apply.

For #locc and its closure see #arc("1210.4583")[Chitambar et al.], for geometric constraints on measurements see #arc("1912.02330")[Cohen], and for approximate multipartite transformations see #arc("2307.05192")[Gunn et al.]. The task here fixes a single pure input and a single pure target. We determine the best separable value strictly below one, then rule out approaching that value by local means.

== Relation to the joint extraction problem
The source, circuit, two seed tables and commuting inequality are from #source("paper/gap.pdf")[S9–S12 of the joint extraction paper] in this repository. We include their needed parts and derive the unrestricted separable optimum, classification of tight records and strict separation. The local symmetry of the input is useful for constructing the channel. The upper bounds hold without symmetry restrictions on competing protocols.
]
#sub[*Status.* AI-generated preprint by OpenAI Codex (GPT-6), pending independent review. No claim of established priority or hardware demonstration. #source("paper/priority.md")[Literature notes] · #link(repo)[Proofs and programs].]

#pagebreak()
#label[SUPPLEMENTARY MATERIAL]
= A1. Two achievable deterministic scores
== A local protocol
Put $d=2-sqrt(3)$, $r=(2-d)/(3-d)$, $u=2/sqrt(3-d)$, $v=sqrt(1-d^2)$ and $w=u^2/(u^2+v^2)$. At A, filter the common bit $i$ to probabilities $(w,1-w)$. Use two diagonal outcomes with amplitudes $(sqrt(w),sqrt(1-w))$ and the reverse. Correct the reversal with common flips of $i$ and a phase $(-1)^j$ at D. At A and B use the same trick on the stock bits with probabilities $(r,1-r)$ for $i=0$ and $(0,1)$ for $i=1$, coherently controlled on $i$. Correct each reversal by flipping both ends of that stock. All corrected states coincide.

At D multiply word $a b=11$ by $-d+(-1)^j upright(i) v$. Erase $a,b$ in the Fourier basis, correcting signs on A and B. Projecting onto $Phi_2$ on C and D leaves two blocks at A and B, weighted by $sqrt(w)$ and $sqrt(1-w)$,
$
 mat(r,sqrt(r(1-r));sqrt(r(1-r)),-d(1-r)), quad mat(0,0;0,upright(i) v).
$
Their unweighted nuclear norms are $u,v$ by direct calculation. Use a unitary at A conditioned on $i$ to align the trace with the sum of singular values in each block. This gives $(u^2+v^2)/4=3sqrt(3)/2-2$. See #source("circuits/eight.qasm")[eight.qasm] for a circuit and #source("paper/gap.pdf")[S10 of the companion paper] for optimality in the stated three-stage class.

== A complete separable channel
Use the three arrays on page 3 as $X,Y,Z'$ for the first seed and $X=Y=Z'=I_2$ (as arrays) for the second. Apply square roots entrywise as diagonal maps at A and B. For the first seed alone, then flip A's stock bit if $i=0$. At D use $|j a b⟩ mapsto (-1)^(j a b)sqrt(Z'_(a b))|j⟩$ and at C use identity.

Precompose with independent random common signs on the two ends of each stock and common bit flips of both occurrences of each of $i,a,b$, compensating the $i$ flip by $(-1)^j$ at D. These stabilize $Psi$. Average effects over signs to remove off-diagonals and over flips to depend only on the disagreements $e_i,e_a,e_b$ at the two ends of each letter. Scale the resulting effects by 8 and 4 respectively. The first now has entries $sum_(i,a,b) X_(i a) Y_(i xor e_i,b) Z'_(a xor e_a,b xor e_b)$ and the second half this expression with its own arrays. Here are the entries and scaled scores.
#smalltab[
#table(columns:(1.5fr,1.45fr,1.55fr,1fr,1fr,1fr),align:center,
 top([Disagreements],[0],[1],[2],[3],[Score]),
 [First],[$1+3t^2$],[$2t(1+t^2)$],[$3t^2$],[$2t^3$],[$9t^2/4$],
 [Second],[$1$],[$0$],[$1$],[$0$],[$1/2$])
]
Indeed $001,010,111$ contribute aligned amplitude $t$ each for the first table and $000,111$ unit amplitude for the second before normalization and summing $j$. Put $l=2t(1+t^2)$ and weight the rows by $1/l$ and $1-(1+3t^2)/l$. Both are positive since $t>3/2$. Every diagonal is at most one, with equality for zero or one disagreement. Complete the remaining diagonals with product maps from single input words to arbitrary product states. They vanish on $Psi$. The score is $1/2+(3t^2-2)/(8t(1+t^2))=(1+3c)/2$ by $3t^4-9t^2-2=0$.

#pagebreak()
#label[RECORD BOUND]
= A2. Reducing a product record to two quadratic forms
Fix one terminal product Kraus operator $A tensor B tensor C tensor D$. Use the input letter $i$ to split A and B into $4 times 2$ matrices $A_i,B_i$, and $j$ to split C into vectors $C_j$ and D into $2 times 4$ matrices $D_j$. Define
$
 X_i=A_i^dagger A_i , quad Y_i=B_i^dagger B_i , quad Z=sum_j norm(C_j)^2 D_j^T overline(D_j) ,
 quad R_i=tr_B ((I tensor Y_i) Z) .
$
Here $tr_B$ traces the second stock coordinate. The matrices $R_i$ are positive semidefinite by cyclicity on that coordinate. Use unnormalized $Vect(I_4)=sum_k |k k⟩$ and put
$
 v_i=(A_i^dagger tensor B_i^dagger) Vect(I_4) , quad r_j=D_j^T C_j ,
$
$
 H=sum_i (X_i tensor Y_i + c (X_i tensor Y_(1-i)+ Adj(X_i) tensor Y_i + X_i tensor Adj(Y_i))) ,
 quad c=t/(2(3t^2+1)) .
$
All summands of $H$ are positive semidefinite. Direct expansion gives
$
 128 q=abs(sum_j (v_0+(-1)^j v_1)^dagger r_j)^2, quad
 16(b+c(b_1+b_2+b_3))=tr(H Z) .
$
For clarity, $16 b=sum_i tr(X_i R_i)$, $16 b_1=sum_i tr(X_i R_(1-i))$, and $16 b_2,16 b_3$ replace $X_i$ or $Y_i$ in $16 b$ by its adjugate. Each expression is a linear functional of the full product effect, hence extends linearly to its sum. On identity each is 16. This verifies normalization of the tests without needing a physical channel for the adjugate.

== Cauchy–Schwarz and its equality conditions
Let $H^+$ be the inverse on the range and zero on the kernel, $lambda_i=v_i^dagger H^+ v_i$. Since $v_i$ is supported on the range of $X_i tensor Y_i$, it is in the range of $H$. Also $Z>=sum_j r_j r_j^dagger$ in positive order. Thus
$
 128 q <= 2(lambda_0+lambda_1) sum_j r_j^dagger H r_j <= 2(lambda_0+lambda_1) tr(H Z) .
$
The factor two comes from summing the two opposite signs. We prove $lambda_0+lambda_1<=2$, so that $S=tr(H Z)-32 q>=0$. When $H$ is positive definite and $q>0$, tightness forces $lambda_0+lambda_1=2$,
$
 Z=sum_j r_j r_j^dagger , quad r_j=k H^(-1)(v_0+(-1)^j v_1)
$
for a single nonzero complex $k$. Here equality of the two quadratic sums forces the positive difference in the bound for $Z$ to vanish.

== Which vectors are possible?
Write $v_i=sqrt(X_i tensor Y_i) Vect(U_i)$ with $U_i$ a two-by-two contraction. This follows by polar decomposition of $A_i,B_i$ using isometries on their two-dimensional inputs, extended on any kernels. The matrix of pairings is a contraction. Every contraction is a convex combination of unitaries by taking a singular value decomposition and expressing each diagonal singular value as a mean of signs. A positive quadratic form is convex, so it suffices to bound the sum for independent unitary choices. We handle the case of at least one positive definite $X_i tensor Y_i$ in A3–A6 and all remaining ranks in A7.

#pagebreak()
#label[COMMUTING EFFECTS]
= A3. The tetrahedron and its equality case
Take $X_0,X_1$ commuting and $Y_0,Y_1$ commuting, with at least one matched product $X_i tensor Y_i$ positive definite. Write their diagonal entries in separate common orthonormal bases as $x_(i a),y_(i b)>=0$. These are eigenvalues, not square roots. Let $H_(a b)$ denote the corresponding diagonal of $H$. The squared moduli of a two-by-two unitary matrix are a convex combination of the two permutation matrices, so it suffices to show
$
 sum_i sum_a (x_(i a) y_(i,pi_i(a)))/H_(a,pi_i(a)) <= 2
$
for each choice of permutations $pi_0,pi_1$. For equal permutations both combined fractions are strictly below one due to the adjugate terms of the full pair.

== Opposite permutations
One triple $(i,a,b)$ is selected at each $(a,b)$. They form one parity class. For nonnegative $z_(a b)$ let $alpha$ be the four selected products $sqrt(x_(i a) y_(i b)) z_(a b)$, and $beta$ the four remaining products. Let $K$ be the sum of squares of all 24 products obtained by changing one incidence of one bit, using a fixed convention for each bit. Then
$
 sum_(a,b) H_(a b) z_(a b)^2 = sum alpha^2 + sum beta^2+c K .
$
We claim $(sum alpha)^2<=2(sum alpha^2+sum beta^2+c K)$. Setting $z_(a b)=sqrt(x_(i a)y_(i b))/H_(a b)$ with the selected $i$ proves the desired result, since the squared sum of fractions is then at most twice that sum. This choice has some positive entries and $K>0$ by the full pair. If at most two $alpha$ are positive, the claim is immediate and strict for this choice of $z$.

== From the cube to a tetrahedron
Label the selected words by vertices $1,dots,4$, and each unselected word by the vertex of its bitwise complement. Each of the twelve factors $sqrt(x_(i a)),sqrt(y_(i b)),z_(a b)$ occurs at one selected vertex $v$ and one unselected vertex $u$, where $u!=v$. Assign its value to the directed edge $u -> v$. Two distinct selected words differ at exactly two positions, so this labels all twelve directed edges. Each $alpha_v$ is the product of the three edges entering $v$, each $beta_u$ the product of those leaving $u$.

The terms in $K$ are exactly the squares of $e_(i j) e_(i k) e_(j k)$ for distinct $i,j,k$. For example with even parity selected, change the first bit in $y$ at $000$. The edges are $110 -> 000$, $011 -> 110$, $011 -> 000$. The four even translations and the six coordinate permutations act faithfully on the four selected vertices, hence give all 24 vertex permutations. This gives all transitive triangles. A bit reversal handles the other parity.

== Two families of triangles
Order the $alpha$'s decreasingly. When at least three are positive, rescale all edges together so $alpha_1 alpha_2 alpha_3=1$. Set $z=alpha_4<=1$ and $b=beta_4>0$. The six edges internal to the first three vertices are positive and their product is $1/b$. Among the six triangles omitting vertex four, each such edge occurs three times. The geometric mean of their squared products is $1/b$. Among the six triangles starting at vertex four, each edge leaving four occurs four times and each internal edge once. The mean here is $b$. Consequently
$
 K>=6(1/b+b), quad sum beta^2>=b^2+3w^2 , quad b w^3=z, quad w>=0 ,
$
where the second estimate uses $product alpha=product beta$.

#pagebreak()
#label[EQUALITY]
= A3 continued. Sharpness forces the first seed
== The scalar inequality
At fixed product of the two largest $alpha$'s, replacing them by their geometric mean increases or preserves the excess $(sum alpha)^2-2sum alpha^2$. As a function of their sum $x$ the variable part is $-x^2+2x(alpha_3+z)$, decreasing for $x>=alpha_3+z$, strictly for unequal top entries up to equalization. The resulting list is $(s,s,s^(-2),z)$ with $s>=1$ and $z s^2<=1$. Subtract its excess from $3+6z-z^2$. This gives
$
 (s-1)^2/s^4 (3s^2+2s+1-2z s^2(2s+1))>=0 ,
$
since the parenthesis is at least $(s-1)(3s+1)$. For $C(b)=2b^2+12c(1/b+b)-3$, one has
$
 b C(b)=(b-1/t)^2(2 b+12 c t^2), quad 24c>=2 .
$
Both follow from the defining relations for $t,c$. Thus $C(b)>=6(z-w^2)$ if $z<=w^2$. Otherwise $w<1$ and $b>1$, so $z-w^2<=(b-1)w^3<=b-1$ while $C(b)>=2b^2-1>=6(b-1)$. We obtain
$
 (sum alpha)^2-2sum alpha^2 <= 3+6z-z^2 <= 2(sum beta^2+c K)-z^2 .
$
See #source("formal/Triangles.lean")[Triangles.lean] for the scalar estimates and #source("formal/Resultant.lean")[Resultant.lean] for the implication $z=0$ at equality.

== Recovering all the edges
At equality $z=w=0$, $C(b)=0$ and $b=1/t$. The top three products equal one. Both triangle means are attained and the other twelve triangles vanish. All $e_(i 4)$ with $i<=3$ must be zero, since a triangle with fourth vertex in the middle uses two other positive edges. Equality among the six internal triangles gives $e_(i j)=e_(j i)$ by exchanging the first two indices in an ordering. Write $p_i=e_(4 i)$. Equality among the triangles starting at four gives $p_i p_j e_(i j)=h$ independent of the distinct internal indices. Then $alpha_i=h^2/b=1$. Hence $e_(i j)=sqrt(t) p_k$ where $k$ is the third internal index.

For each pair of bit positions, the corresponding table consists of both orientations on each of two opposite edges of the tetrahedron. The pair $4,k$ contributes $0,p_k$ and the complementary pair contributes $sqrt(t)p_k,sqrt(t)p_k$. This also follows by listing the two entries specified by fixing those two bits and their simultaneous complements. Relabel bits to put the missing selected word at $100$. The selected words are then $100,001,010,111$. Up to a separate positive scale on each array this gives
$
 (x_(i a))=mat(t,1;0,t), quad (y_(i b))=mat(t,1;0,t), quad
 (z_(a b)^2)=mat(0,t;t,1) .
$
In particular the larger eigenvalues are on opposite coordinates at each of A and B. The optimal pairing is unique because the missing word is fixed by the zero row entries at the common label. The other pairing of either individual block would give equal permutations and a strict inequality. A7 recovers the matrices $R_i$, including the effect of any complex phases.

#pagebreak()
#label[ARBITRARY BASES]
= A4. Rotated blocks and the polynomial test
Continue to assume at least one positive definite matched product. Then $H$ stays positive definite at all rotations. Use decreasing eigenvalues $x_(i 0)>=x_(i 1)>=0$ and $y_(i 0)>=y_(i 1)>=0$. Put the first block of each pair in diagonal form. A diagonal phase can make the off-diagonal entry of the other block real nonnegative. Thus we can use rotation matrices with columns $(cos alpha,sin alpha)^T,(-sin alpha,cos alpha)^T$ for $X_1$ and likewise with $beta$ for $Y_1$, with $alpha,beta in [0,pi/2]$. This is a change of orthonormal bases. The independent choices of unitary pairings in A2 are unchanged as sets.

== Two real planes for a complex pairing
Write $J=mat(0,1;-1,0)$, $T=Diag(1,-1)$ and $W=mat(0,1;1,0)$. Up to phase any two-by-two unitary is
$
 a I+b J+upright(i)(d T+e W), quad a,b,d,e in RR, quad a^2+b^2+d^2+e^2=1 .
$
The weight $K_i H^(-1) K_i$, $K_i=sqrt(X_i tensor Y_i)$, is real symmetric. Thus the maximum over this sphere is the larger of the maxima on the two real unit circles. For the plane indexed by $epsilon_i=+1$ use columns $K_i Vect(I),K_i Vect(J)$ and for $epsilon_i=-1$ use $K_i Vect(T),K_i Vect(W)$. Call the column matrix $V_i$. Summing the two outer products gives
$
 E_i=V_i V_i^T=X_i tensor Y_i + epsilon_i sqrt(det X_i det Y_i) J tensor J ,
$
by $M J M^T=det(M) J$. Let $D_0=det H$ and expand
$
 det(H+z E_i)= D_0 +z N_i+z^2 M_i .
$
By the determinant lemma this is $D_0 det(I_2+z V_i^T H^(-1)V_i)$. The maximum is the larger root of $D_0 x^2-N_i x+M_i=0$. Let $a,b$ be the two roots for label zero, $u,v$ those for label one, including multiplicities. For each pair of signs put
$
 A=4D_0-N_0-N_1, quad B=4D_0-2N_1+M_1-M_0 ,
$
$
 cal(R)=D_0 B^2-N_0 A B+M_0 A^2=D_0^3 (2-a-u)(2-a-v)(2-b-u)(2-b-v) .
$
The last identity follows by expansion.

== Why an inequality at four corners is enough
Put $F_(r s)=cos^(12-2r) alpha sin^(2r) alpha cos^(12-2s) beta sin^(2s) beta$. In A5–A6 we prove
$
 cal(R)(alpha,beta)>=sum_(r,s in {0,6}) F_(r s) cal(R)(r pi/12,s pi/12) .
$
All four evaluations on the right are nonnegative by A3. For a noncommuting pair its angle is interior. Choose its corner at zero and any positive-weight endpoint for the other. At such a corner A3 excludes equality, since the larger eigenvalues of one pair are aligned. Thus $cal(R)>0$. Interpolate spectra linearly from all ones with fixed angles. The matched pair stays full and noncommutation persists after the start. Initially the largest-root sum is $2/(1+3c)<2$. A crossing by continuity would force $cal(R)=0$, impossible. Hence the bound is strict for noncommuting pairs. This also handles singularities of the remaining blocks.

#pagebreak()
#label[INTEGER CERTIFICATE]
= A5. Computing the polynomial without approximating the angles
The certificate proves a polynomial inequality on the whole nonnegative ordered spectral domain. The code is part of the proof. The following specifications fix the computations independently of the implementation.

== Two expansions of the five input polynomials
Use variables $sqrt(x_(i a)),sqrt(y_(j b))$, the cosine and sine of each angle and $c$. Start with both signs positive. Reversing the sign of one formal root, say $sqrt(x_(i 0))$, changes exactly $epsilon_i$. The determinant for each label is expanded in #source("verification/sep_polynomial.py")[sep_polynomial.py] as follows.

Write $H$ as a weighted sum of projectors on the 16 product eigenvectors indexed by $(i,a),(j,b)$, with weights
$
 cases(
 x_(i a)y_(i b) + c(x_(i,1-a)y_(i b)+x_(i a)y_(i,1-b)) & i=j,
 c x_(i a)y_(j b) & i!=j
 ) .
$
Add the two plane columns with weight $z$. The positive plane columns may be built in the corresponding eigenframes since rotations preserve $J$ and the outer-product sum. Cauchy–Binet gives the determinant as a sum of squared four-column minors times products of weights. Expand the two extra columns by linearity. For four product columns $u_l tensor v_l$, write $[i j]_u=det(u_i,u_j)$ and similarly for $v$. Up to the common ordering sign the minor is
$
 [1 3]_u [2 4]_u [1 2]_v [3 4]_v - [1 2]_u [3 4]_u [1 3]_v [2 4]_v .
$
Each bracket is zero, a sign or a signed cosine or sine. Homogenize the angular degrees to four separately using $cos^2+sin^2=1$. The five polynomials $D_0,N_0,N_1,M_0,M_1$ have respectively 15,272, 8,569, 8,569, 2,077 and 2,077 terms.

For an independent construction let $p=tan alpha$, $q=tan beta$ and $L=(1+p^2)(1+q^2)$. Expand the determinant of $L(H+z E_i)$ directly from the matrix entries. In the preceding homogeneous answer substitute $(1,p),(1,q)$ as the two cosine–sine pairs and multiply by $L^2$. The two computations agree on all 96,354 terms for each label, including every coefficient of $z$. Comparison at finite tangents certifies the homogeneous identity, including the endpoints by continuity.

== Convolution with signs retained
For bidegree $d=4,8,12$ in the two spectral lists, use four blocks indexed by $Q subset.eq {0,1}$. Each has a factor
$
 product_(i in Q) epsilon_i sqrt(x_(i 0)x_(i 1)y_(i 0)y_(i 1)) .
$
Remaining spectral degrees are $d-|Q|$ on each side. Both sine exponents have the parity of $|Q|$, with cosine exponents complementary to $d$. Verify these conditions in the primitive polynomials and add exponents under multiplication, combining the blocks by symmetric difference. Evaluate the formula in A4 as $(D_0 B-N_0 A) B + (A^2) M_0$. The final angular degrees are twelve. This keeps the two orientations of each plane in a single calculation.

#pagebreak()
#label[COEFFICIENT PROOF]
= A6. A finite check of every noncorner term
== Interval arithmetic
Bracket $c$ by consecutive multiples of $2^(-98)$ using $384c^4+138c^2=1$ and $c>0$. For $D_0,A,B,N_0,M_0$ group terms with the same other exponents and sum rational intervals. Enclose each in $(m plus.minus r)2^(-42)$ with integer center and $r=1$ for each stored coefficient. For multiplying integer balls use
$
 (m plus.minus r)(n plus.minus s) subset.eq m n plus.minus (abs(n) r+(abs(m)+r)s) .
$
Accumulate centers and add radii before rounding. Round the center to the nearest multiple of the next unit, add the absolute displacement to the radius and round this radius upward. The units for degrees 8 and 12 are $2^(-51)$ and $2^(-49)$. In each block pair, bound every partial sum by the product of the largest absolute ends times the smaller block's number of entries. Indeed, fixing one monomial fixes its partner for a given output exponent. Sum these bounds and verify the result is below $2^124$ before signed 128-bit arithmetic. Stored centers plus radii in absolute bound are below $2^62$.

== A lower polynomial in the ordinary eigenvalues
Keep the four corner terms of $8cal(R)$ exact. For the other terms use lower endpoints for the empty block. For a nonempty $Q$ use minus the absolute upper bound of each coefficient and replace each radical in absolute value by
$
 P_i/2 , quad P_i=x_(i 0)y_(i 1)+x_(i 1)y_(i 0) .
$
This follows by the arithmetic–geometric mean inequality. Double radicals therefore incur the multiplier $-2 P_0 P_1$ on the absolute bounds, with no terms at the angular edges as checked by expansion.

For a single radical the angular powers of the sines are $2r+1,2s+1$. Its angular factor equals $sqrt(U V)$ for two adjacent diagonal cells. Use $(U,V)=(F_(r,s+1), F_(r+1,s))$, except for $(r,s)=(0,5),(5,0)$ where we use $(F_(r s),F_(r+1,s+1))$. These choices avoid all corners. Bound $4sqrt(U V)<=w U+w' V$ with $w w'=4$. Use $w=w'=2$ except at
$
 (5,0), (5,1), (0,5), (1,5) ,
$
where the cell with a 6 in its index takes weight one and the other weight four. Thus subtract $P_i$ times the coefficient's absolute bound times these respective weights. Check the signed 64-bit bound on the total using at most four incident odd cells with weights at most four and two terms in each $P_i$.

== Ordering the eigenvalues
There are six compatible total orders per side. In each order replace the variables by successive sums of nonnegative gaps, using the binomial theorem on adjacent pairs in turn. Each of the 45 noncorner polynomials has $455 times 455$ possible monomials since $binom(15,3)=455$. The substitution is by row additions, checked against the binomial coefficients. Bound all partial sums by $2^63$ times the product of maximal substitution row sums, checked below $2^126$.

Of $36 times 45$ cases, 150 contain 4,312 negative coefficients before refinement. In every such case all negative terms have exponent zero in one common gap index on both sides. Retain the whole polynomial on that face and set aside the remaining nonnegative terms. Order the three remaining gaps on each side in all six ways and repeat the substitution in Python integers. No negative coefficient remains. This proves the inequality in A4 including ties, zero eigenvalues and both signs. A8 gives the reproduction command.

#pagebreak()
#label[RIGIDITY]
= A7. All ranks and all tight records
Write $q_(i j)=tr(X_i R_j)$, $a_i=tr(Adj(X_i)R_i)$ and $E=q_(0 1)+q_(1 0)$. These quantities are nonnegative. We prove that $S=0$ forces all components of $L$ on page 2 to vanish, with both partial maps injective after trace normalization if $E>0$.

== At least one full matched pair
If $q>0$ and $S=0$, A2–A4 force commuting effects and the first table in A3. The two optimal permutations are exchange for label zero and identity for label one. This fixes the magnitudes of the entries of $v_i$ even for contractions. Indeed a convex decomposition into unitaries can attain the bound only when every contributing unitary is optimal. Their weighted vectors must agree because the $H^(-1)$ norm squared is strictly convex. Thus $v_0$ has support on $01,10$, and $v_1$ on $11$, with magnitudes $sqrt(x_(i a)y_(i b))$ at those positions.

The two opposite signs in A2 cancel the cross terms in $Z$. Its diagonal is proportional to the third table in A3, by the maximizing definition of $z_(a b)$. The only possible coherence is between $01$ and $10$. This disappears in both $R_i$ since the $Y_i$ are diagonal. Thus the row lists of diagonal entries of $X_i,R_i$ are, up to independent overall scales,
$
 X=mat(t,1;0,t) , quad R=mat(t,t^2+1;t^2,t) .
$
Their four $q_(i j)$ are $2t^2+1,t^3+t,t^3+t,t^2$ in row order, and $(a_0,a_1)=(t^3+2t,t^3)$. Substitution gives $L=0$. Commutators in either partial kernel force diagonal variations because each side includes a nonscalar diagonal matrix. The first three scalar equations have three-by-three minors on deleting the first column of $-2t^2/(1+t^2)$ in $X$ and $2t^2/(1+t^2)$ in $R$, before rescaling. This leaves only the scaling directions, excluded by fixing the traces. Simultaneous label exchange and common basis change preserve all these conclusions.

== Neither matched pair full
For $P_i=X_i tensor Y_i$ and $w=H^+ v_i$, we have $w^dagger H w=lambda_i$ and
$
 lambda_i^2=abs(v_i^dagger w)^2 <= norm(Pi_i Vect(U_i))^2 w^dagger P_i w <= lambda_i ,
$
where $Pi_i$ projects onto the range of $P_i$. The first factor is at most one since only one row or column of the contraction survives in eigenbases. Thus $lambda_i<=1$. For equality to one the pair is nonzero and $w^dagger (H-P_i) w=0$. If one factor is full then its adjugate is positive definite there and this equality contradicts $w^dagger P_i w=1$.

Tightness with $q>0$ requires both $lambda_i=1$. All four blocks have rank one. For label zero take the supported directions to be $0,0$. Then $w_(0 0)!=0$, while $w_(0 1)=w_(1 0)=0$ by the adjugate terms. The two cross-label terms force $X_1,Y_1$ to have supports orthogonal to $X_0,Y_0$ respectively. Now $H$ is positive definite and diagonal. The signs in A2 leave $Z$ diagonal on $00,11$, with entries proportional to the reciprocals of the corresponding matched weights. Thus $q_(0 0)=q_(1 1)$, $a_0=a_1=E=0$, and $L=0$.

Finally if $S=q=0$ then $tr(H Z)=0$. Every $q_(i j)$ and $a_i$ vanishes, and positivity gives $X_i R_j=0$ for all $i,j$. This covers the records invisible on the source.

#pagebreak()
#label[UNBOUNDED COMMUNICATION]
= A8. A finite obstruction for the closure
== Compressing a local tree
Refine local instruments to individual Kraus maps, including any decoding and discarding. Intermediate maps may have arbitrary output dimensions. Use $X_i,Y_i,Z,R_i$ as in A2 with the original input dimensions fixed. Set
$
 P=sum_i tr X_i, quad Q=sum_i tr R_i, quad s=P Q, quad x=X/P, quad r=R/Q .
$
Here $X,R$ denote pairs of matrices. At A, $X$ is additive over children while $R$ is unchanged. At any other site $R$ is additive and $X$ is unchanged. Indeed $R$ is linear in the cumulative local effect of each of B, C and D when the others are held fixed. This uses $D_j^T overline(D_j)=(D_j^dagger D_j)^T$. Hence $s$ is additive, zero-weight nodes may be dropped and $x$ or $r$ splits with weights $s_"child"/s_"parent"$. At the root $X_i=I$, $Y_i=I$, $Z=2I_4$, $R_i=4I$, $s=64$ and $E=16$. Both partial kernels include traceless variations.

For explicit constants use the Frobenius metric on the space of pairs of Hermitian matrices, restricted to variations whose traces sum to zero. Both domains are positive semidefinite pairs of total trace one and have affine dimension seven. Use the ordinary Euclidean norm of the three scalars and all real and imaginary matrix entries of $L$ together. Let $M$ be the maximum of one and the operator norms of both Gram matrices and both Hessians of $f,g$ over the domains. Take $K=M^7$ in Lemma 2, since the six larger Gram eigenvalues are bounded by $M$. We get
$
 sum_"leaves" U <= K sum_"leaves" V , quad U=s f(x) g(r), quad V=s norm(L(x,r))^2 .
$
Both $U,V$ extend continuously by zero at $s=0$, by compactness of the normalized domains.

== Five weighted records
Take as record domain the product of the four unit Frobenius spheres of terminal maps, of matrix sizes $4 times 4,4 times 4,2 times 2,2 times 8$. The four statistics $(S,E,U,V)$ scale by the product of the squared local norms. Over a complete instrument these products sum to the input dimension 256 by taking the trace. Thus all tree averages, after division by 256, lie in the convex hull of the compact image of these spheres in $RR^4$. By Carathéodory's theorem any such point is a probability mixture of five records, allowing zero weights.

Define $eta$ to be the minimum of $EE[S]$ over those mixtures subject to $EE[E]=1/16$ and $EE[U]<=K EE[V]$. This is a nonempty compact problem since completeness gives $sum E=16$ and a local channel exists. All functions and constraints are semialgebraic, including the constant defined by maxima above. If the minimum were zero every positive-weight record would be tight. A7 gives $V=0$ there. But at least one such record has $E>0$, hence $s>0$ and $U>0$ by injectivity, a contradiction. Finally $sum S=32(F^*_("SEP")-F)$, proving Corollary 3 by continuity. For input trace distance plus target-test operator norm change $delta$, each optimum moves by at most $delta$ for effects between zero and identity. Thus $delta<4 eta$ preserves the separation.

#sub[*Reproduction.* Run `python verification/sep_bound.py --cc clang` with NumPy and a C11 compiler supporting signed 128-bit integers. The #source("verification/sep_bound.py")[driver] compiles the #source("verification/sep_kernel.c")[integer kernel]. #source("verification/sep_split.py")[Exact checks] include the diagonal minors. #source("formal/Resultant.lean")[Resultant.lean] covers the scalar crossing argument. The coefficient computation, spectral reduction and compactness proof are outside Lean. The #source("verification/sep_audit.py")[NumPy audit] compares 1,152 direct state contractions with A2, including 128 tight records.]
