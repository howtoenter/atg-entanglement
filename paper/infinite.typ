#import "style.typ": *
#let title = "A pure-state conversion with no finite round bound"
#set document(title: title, date: datetime(year: 2026, month: 12, day: 22))
#set page(paper: "a4", margin: (x: 18mm, top: 18mm, bottom: 19mm),
  header: context [
    #set text(size: 8.6pt, fill: gray)
    #if counter(page).get().first() == 1 [#label[QUANTUM INFORMATION   /   COMMUNICATION]] else [#title]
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
#set text(font: "Libertinus Serif", size: 11.3pt, fill: ink, lang: "en")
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



#let ghz = math.op("GHZ")
#let pa = math.op("diag")
#let Ell = $cal(L)$
#let targ = $phi$
#align(center,text(size:18.3pt,weight:"bold",title))
#block(width:100%, inset:(y:7pt), above: 9pt, below: 7pt,
  stroke:(top:.65pt+teal,bottom:.65pt+teal))[
  #set text(size:11pt)
  Three laboratories share a known pure state and want one fixed pure output. Every one-site density matrix has rank twelve before and after. We construct an exact local protocol that terminates almost surely after three broadcasts on average, yet no fixed number of broadcasts suffices. We determine the smallest possible probability of still running after every deadline. Two alternating speakers attain the entire curve. The exact separable channel is unique and has Kraus rank twelve. The minimum worst-case number of broadcasts for infidelity at most $epsilon$ grows as $Theta(log(1/epsilon))$.
]
#image("figures/infinite-cycle.svg",width:100%,alt:"Six alternating triangular blocks on twelve indices. Four midpoint splits lead to four different exit points or back to the start. The optimal probability of needing more than r broadcasts halves at each step after one.")
#cap[*Figure 1.* (a) Three disjoint triples for each active site use the same basis labels. (b) From each open point a fair bit chooses between the two arrows. Reaching a dark point leaves one trit to send. A horizontal change is made by A and a vertical change by B. (c) Exact completion has no finite deadline. One protocol attains every lower bound shown.]

#wide[
= Can exact conversion need a loop?
A single classical message suffices whenever a bipartite pure state can be converted deterministically into another (#arc("quant-ph/9707038")[Lo and Popescu], #arc("quant-ph/9811053")[Nielsen]). With three parties a protocol might instead retry indefinitely. Can such a loop be essential when the two states are fixed, pure and of full local ranks?

This is the question in #arc("1911.00004")[Hebenstreit et al., Fig. 1]. Infinite rounds have an advantage for some other tasks, including distillation with several possible destinations (#arc("1105.3451")[Chitambar]) and implementing specified measurements (#arc("1409.4807")[Cohen]). Here no classical result is required and every terminating history produces the very same pure state.

We count one local instrument and a public broadcast of its outcome as one round. Allow arbitrary finite alphabets, local memory, adaptive speakers, free local channels and shared classical randomness. There is no additional shared entanglement. For the termination law, consider exact protocols that finish with probability one.

#colbreak()
= The optimal tail
#result[Theorem 1][For the source and target on page 2, the number $R$ of broadcasts in any such exact protocol satisfies
$
 Pr(R>r)>=2^(1-r) quad (r=1,2,dots) .
$
One protocol attains all these bounds. In particular the minimum of $EE[R]$ is three, while no bounded-round protocol succeeds with certainty.]

The truncations are composable and converge to a channel in #locc as defined by #arc("1210.4583")[Chitambar et al.]. This separates finite and infinite rounds for a deterministic pure-state transformation. The bound is on the stopping time of a protocol that reports completion. An abstract limit of channels need not have a stopping time.

== What forces another broadcast?
At every possible final record two numbers $x,y$ must form one of the four dark points in Fig. 1. Neither coordinate repeats. At a local step only one number can change, with its mean preserved. Thus no final split can create two different dark points. The construction realizes a classical four-point configuration inside the entire quantum problem.
]

#pagebreak()
#label[CONSTRUCTION]
= Encoding the four exits in a GHZ state
In three local spaces of dimension $d=12$ start with $Delta=sum_(i=0)^11 |i i i⟩/sqrt(12)$. We specify the source and target by positive square roots of local effects applied to $Delta$. The word “effect” here permits unnormalized positive matrices. Every local matrix below is positive definite and has diagonal one.

#wide[
== Six triples of labels
For $i=0,dots,5$ take the ordered triple
$
 (i, (i+1) mod 6, i+6) .
$
Give the even triples to A and the odd triples to B. On triple $i$ a bit $t$ selects a block
$
 E_i(t)=(I_3+xi xi^dagger)/2 , quad
 xi=(1,z,z^2)^T ,
$
$
 z=omega^(c_i t), quad omega=exp(2 pi upright(i)/5),
$
where $c_i=1$ at A and $-2$ at B. For three-bit words $a,b$, write $H_A(a),H_B(b)$ for the corresponding block-diagonal matrices, using the bits in increasing edge order and identity on unused indices. Let $A(x)$ be the average of $H_A(a)$ over words of weight $x$, and similarly $B(y)$. These functions are affine on $[0,3]$ by linear interpolation. Each block mixes its two choices with probability $x/3$ or $y/3$ for one.

At C use $C_0$ with diagonal one and off-diagonal entries $v_r v_s$, $v_r=(r+1)/13$ for $r=0,dots,11$. It is positive definite since it is $v v^T$ plus a strictly positive diagonal.

== The two pure states
Use the following product matrices
$
 G=A(1) tensor B(1) tensor C_0 ,
$
$
 H=H_A(000) tensor H_B(001) tensor C_0 .
$
The source is $sqrt(G) Delta$, the target $phi=sqrt(H) Delta$. No off-diagonal pair occurs in both an A and a B block. Hence the contraction of any such product with $Delta$ on both sides is one, even with averaged blocks. This proves normalization throughout the construction. Invertibility proves full local ranks.

#colbreak()
== The allowed exits
Put $k=|a|$, $l=|b|$, counting ones. Whenever
$
 k+2l equiv 2 quad ("mod" 5) ,
$
the pure state with effects $H_A(a),H_B(b), C_0$ can be corrected to $phi$ by local phases. Indeed choose $S=U tensor overline(U) tensor I$ for diagonal unitary $U$, so $S Delta=Delta$. To conjugate $H$ into the desired effects, the ratios of the entries of $U$ along the six edges must be
$
 u_((i+1) mod 6)/u_i=omega^(-w_i(t_i-t_i^0)),
$
where $w_i=1,2$ at A, B respectively and $t_i^0$ denotes the chosen bit in the target. Set $u_(i+6)/u_i$ to the square of that edge ratio. The congruence closes the cycle. Apply $S$ to the state since $S sqrt(S^dagger H S)=sqrt(H) S$.

== The protocol
The four solutions in counts are
$
 cal(S)={(0,1),(2,0),(3,2),(1,3)} .
$
Follow Fig. 1 from $(1,1)$ using the local averages. The four open points in order are $(1,1),(2,1),(2,2),(1,2)$. Each is the midpoint of the corresponding listed exit and the next open point, cyclically. At an exit one site has a unique word. The other site splits its average uniformly into three words and broadcasts which. Apply the phases just described.

To implement any one-site split $M=sum_j p_j M_j$, measure locally with Kraus maps
$
 sqrt(p_j) sqrt(M_j) M^(-1/2) .
$
They are complete. All stated probabilities follow from normalization. Four successive continuations give the global map $I/4$ and start the same process again. Thus the protocol terminates after a geometric number of fair bits followed by one trit.
]

#pagebreak()
#label[NECESSITY]
= Why every exact protocol has the same four exits
Consider all its terminating histories, including local Kraus refinements. Write $g=sqrt(G),h=sqrt(H)$. If a cumulative product map $K$ has probability $p>0$ then $K g Delta=lambda h Delta$ where $abs(lambda)^2=p$. This follows from purity of the target. Each local factor is invertible by the target ranks. Thus $K g=lambda h S$ for a product symmetry $S$ of $Delta$. We may omit the other histories temporarily. We have
$
 sum p S^dagger H S <= G , quad sum p=1 .
$
The sums are over positive histories with their own $S$. The inequality allows for nontermination on other inputs and for maps with zero probability on the source.

#wide[
== Fixing the symmetries
The GHZ symmetries are common permutations followed or preceded by diagonal maps (#arc("2007.06256")[Neven et al., Lemma 3]). Indeed the last two sites preserve the span of $|j j⟩$, whose product lines are precisely the displayed axes. Comparing coefficients gives the same permutation at the first site. Write $S_L=P D_L$ at laboratory $L$. The three diagonal factors at each index have product one.

All local effects have diagonal one. Evaluate the inequality on a word with two letters $j$ and a single $k$ at site $L$. This gives
$
 sum p abs(D_(L,k)/D_(L,j))^2 <= 1 .
$
The reverse ratio has the same bound. The sum of a positive number and its reciprocal is at least two, with equality only at one. Every local modulus is therefore constant over the indices. Cancel the scalar moduli across sites. All factors can be chosen unitary. The trace inequality is now tight, so the sum equals $G$.

Taking partial traces gives each initial factor as a mean of conjugates of the corresponding final factor. At C all terms and their mean have the same Frobenius norm. Thus every term equals $C_0$. The row sums of entrywise absolute values of $C_0$ are distinct. Indeed the difference for $r,s$ is $(v_r-v_s) sum_(j!=r,s) v_j$. The permutation is identity. All off-diagonal entries are nonzero, so the phases at C are common. Absorb them at A or B to obtain $S=U tensor overline(U) tensor I$.

#colbreak()
== Why only two choices on each triple?
At each of the other sites subtract $I_3/2$ from each block. The remaining rank-one matrices have a mean supported on the span of the two defining vectors. Each vector in a record must therefore belong to that span. It is flat, with all three entries of modulus one.

The vector is of the form
$
 (a+b, a+b z,a+b z^2)^T , quad z=omega^(c_i).
$
Equality of the three moduli forces $overline(a)b=0$. Otherwise the three distinct circle points $1,z,z^2$ have the same projection on a nonzero real direction. Hence every block is at one of its two endpoints. Comparing phases gives precisely the ratios on page 2 and therefore $(k,l) in cal(S)$. This proof works even for a complete separable instrument with the exact output.

== From the leaves to the tree
Use terminal weights $p$ to take conditional means of the local effects at every public prefix. At one broadcast only the speaker's mean can change (S1). This gives an ordinary martingale of matrix tuples. The two counts are affine in those matrices. On each block, read the bit from the real part $u$ of its first off-diagonal entry by
$
 (1-2u)/(1-cos(2 pi c_i/5)) .
$
Adding the three readings at each site gives $x,y$. The root is $(1,1)$. If the tree had bounded depth, induction from the leaves would place every node in $cal(S)$, since children sharing either coordinate there coincide. But the root is outside $cal(S)$.
]

#pagebreak()
#label[COMMUNICATION COST]
= Why the probability of continuing cannot fall faster
#wide[
== A constraint at every history
All projected points are in $[0,3]^2$. They also satisfy
$
 x<1 => y=1, quad x>2 => y=2 ,
$
$
 y<1 => x=2, quad y>2 => x=1 .
$
For example $(1-x)_+ abs(y-1)$ is separately convex and vanishes at every exit. Hence its expectation cannot decrease, yet its terminal expectation is zero. This applies at every positive history by bounded convergence, since the protocol terminates almost surely. The other conditions follow by rotating the picture. The allowed region is the central square in Fig. 1 and its four arms.

Let $B$ be the distance to the boundary of the large square, capped at one,
$
 B(x,y)=min(1,x,3-x,y,3-y) .
$
After one broadcast the conditional expectation of $B$ is at least half its current value. For a horizontal move with $y=1$, each child has $0<=x'<=2$ and $B(x',1)>=x'/2$. Average and use $B(x,1)<=x$. At $y=2$ use $3-x$. At other heights the value cannot change. Rotation gives the vertical case. Thus the mean after $n$ broadcasts is at least $2^(-n)$, keeping stopped histories fixed.

== The final trit costs a round
If any child of a public node terminates, at least one of A and B did not speak. That site's local matrix at the parent is already a terminal matrix. All possible terminal matrices there have the same Frobenius norm, so the conditional mean can equal one only when it is fixed. This fixes one count and therefore both. Hence $B=0$ at that parent.

Thus $B$ after $n$ steps is bounded by the indicator of needing more than $n+1$ broadcasts. This proves Theorem 1. The sum of the tail from zero gives $1+sum_(n>=0) 2^(-n)=3$. The protocol on page 2 attains the bound at every step.

#colbreak()
== What if the conversion need only be close?
#result[Theorem 2][Let $F_r$ be the supremum of the deterministic squared fidelity with $phi$ using at most $r$ broadcasts. There are constants $a,b>0$ independent of $r$ such that for $r>=1$,
$
 a exp(-b r) <= 1-F_r <= 2^(1-r) .
$]

Stop the protocol at the deadline for the upper bound. For the other direction, individual terminal matrices may miss the four exits. We show that when infidelity is small their mean distance from the four points is small by a power law. This uses the exact characterization on page 3 for separable decompositions and compact semialgebraic geometry. A backward estimate on the distance to four points loses at most a constant factor per step. S3 gives the proof. The constants are not claimed to be sharp.

== Where the four points come from
The geometry is the classical Tartar square up to a change of scale. See #arc("2104.05496")[Rüland and Tribuzio] on this configuration in the calculus of variations. Mixing in only one coordinate at a time is the relevant feature. Here local positive matrices realize these splittings, and the GHZ symmetry forces _every_ exact protocol into the same geometry.

There is no contradiction with a finite separable decomposition. The repeated exits give the unique exact separable channel, of Kraus rank twelve (S2). They realize a channel outside finite-round #locc, although the channel belongs to #locc. A separate #source("paper/closure.pdf")[paper on full pure targets] treats which kinds of product maps are necessary in a limiting channel. The two proofs are independent.
]
#sub[*Status.* AI-generated preprint by OpenAI Codex (GPT-6), pending independent review. No established priority, journal submission or hardware experiment is claimed. #source("infinite.py")[Generate the states and instruments] · #source("paper/priority.md")[Related work] · #link(repo)[Repository].]

#pagebreak()
#label[SUPPLEMENTARY MATERIAL]
= S1. Public transcripts, including memory and local decoding
== Refinement without adding broadcasts
A common classical random variable may be fixed, because exact conversion with probability one holds for almost every value. The tail bound for each such protocol implies the same bound after averaging. Implement private channels by local isometries keeping their environments. At each broadcast, if public label $a$ groups several Kraus maps $J_(a k)$, use the single map $sum_k |k⟩ tensor J_(a k)$ for this label. Local control conditioned on a private outcome can copy it, retaining a register that ensures distinct choices remain incoherent after discarding. The other laboratories may act by conditional isometries. These operations preserve the public histories and their probabilities. The next speaker and stopping decision are specified by the public prefix. Any private choice that must be reported, including a stop flag, is included in the corresponding message.

Each terminal transcript has three final local decoding channels. Refine the decoders independently without counting these private labels as messages. All complete positive records give the same pure output, including their private refinements. Page 3 applies to this countable collection, weighted by the input probabilities. Its proof uses only that the terminal product effects sum to at most identity, as follows by summing finite cuts and taking the limit. It shows both that the total effect of all positive records is identity and that every other terminal map vanishes. In particular there is no residual nonterminating effect on any other input.

== Matrices at a prefix
Let $J_L$ denote the cumulative local map at site $L$ and $g_L$ its initial local positive filter. At every nonzero prefix use
$
 D_L=g_L^dagger J_L^dagger J_L g_L, quad
 X_L=d D_L/tr D_L , quad
 w=product_L (tr D_L/d).
$
These are fresh symbols for this subsection. Initially the matrices are the three factors of $G$. A one-site instrument adds the children's $D_L$ to give the parent's at the speaking site. The other two factors are unchanged. The weights $w$ are therefore additive and each $X_L$ is the weighted mean of its children. At a fine leaf $w=p$ by the unitary form of the symmetries, and $X_L=S_L^dagger H_L S_L$. Because the sum of these leaf weights is one, all prefix weights are the sums over completing leaves. In particular they coincide with the probabilities on the source. The matrices are bounded, so iteration and bounded convergence identify $X_L$ at every prefix with its conditional terminal mean.

At a terminal public transcript the nonzero decoder choices on the three sites are a Cartesian product. Fix the choices at two sites. Varying the third gives invertible maps taking the input to proportional vectors. Invert the two fixed maps and use full Schmidt rank of the source across the remaining site. The two cumulative maps there must be proportional. Thus the normalized factors do not change under any decoder refinement. This proves the one-coordinate mean rule including the last broadcast. It is also the step that lets the final-parent argument on page 4 use the actual number of messages.

#sub[*Scope of the bound.* The protocol may select the speaker adaptively. Private local work costs no messages. We do not give a bound on the probability of success of an arbitrary postselected finite protocol from which continuation to certain success might be impossible. The bound in Theorem 1 concerns exact protocols that terminate almost surely.]

#pagebreak()
#label[CHANNEL RIGIDITY]
= S2. Only one separable channel works
#frame[
*Theorem 3.* Exactly one trace-preserving channel with a product Kraus decomposition sends the specified input to the specified target. Its Kraus rank is twelve. Every decomposition by product maps differs only by phases, ordering, zero maps and splitting proportional records.
]
== Record probabilities
On each terminal record the six bits determine all ratios of the entries of $U$ on the six vertices. The third component of each block fixes the remaining six ratios. Thus $U$ is fixed up to common phase, and $S=U tensor overline(U) tensor I$ is unique for that label. Every successful product record is proportional to $h S g^(-1)$. Page 3 excludes all nonzero maps with zero source probability.

Apply the local bit functionals, homogenized by replacing constant one by normalized trace, to $sum p S^dagger H S=G$. One can apply the counts on both sites simultaneously to obtain their product. Thus
$
 EE[1]=EE[k]=EE[l]=EE[k l]=1 .
$
On the four exits in the printed order the matrix with rows $(1,k,l,k l)$ has determinant $-15$. The unique probabilities are $(8,4,2,1)/15$. Inside each exit the three words are equiprobable. Indeed, for the difference $d_a$ of any two bits of A one has $EE[d_a]=EE[l d_a]=0$. It vanishes identically at weights zero and three. The other two weights come with distinct $l$, so conditional differences have mean zero at both. Equal bit marginals force uniformity on the three words at weight one or two. Apply the same argument to B. At each exit the opposite word is fixed.

== The limiting channel
Let $p_s$ be the resulting weight of one of the twelve labels $s$, and $M_s=h S_s g^(-1)$. Then the unique channel is
$
 Lambda(rho)=sum_s p_s M_s rho M_s^dagger .
$
In a single cycle the four exit probabilities are $1/2,1/4,1/8,1/16$. Each splits into three equally likely histories. The cumulative local maps telescope because each new positive square root cancels the previous inverse. After the phase corrections, a successful history has map $sqrt(15p_s/16) M_s$. The sole return history has map $I/4$. Thus after $n$ cycles, with the remaining input returned on timeout, the channel is $(1-16^(-n))Lambda+16^(-n) "id"$. Intermediate cuts also converge in diamond norm since the unfinished part after $n$ full cycles has effect $16^(-n) I$. Continue only on unfinished histories, padding completed branches by identities. This gives the composable limit.

== Kraus rank
It suffices to check independence of the twelve $S_s$ since $h,g$ are invertible. Form a matrix with rows in exit order, then lexicographic order of the varying word. For columns take diagonal entries at A index $i$, B index $6+((i+j) mod 6)$, C index zero, for $i=0,dots,5$ and $j=1,2$ in that order. All entries are powers of $omega$. The map $omega mapsto 3$ modulo 11 is a ring homomorphism on $ZZ[omega]$ since 3 has order five. The #source("verification/cycle_exact.py")[twelve-by-twelve determinant] reduces to one. Thus the Choi matrix, a positive combination of the twelve corresponding vector projectors after invertible changes, has rank twelve.

#pagebreak()
#label[APPROXIMATION]
= S3. A logarithmic round cost for small infidelity
For arbitrary protocols the terminal counts need not be in $[0,3]$. Use the same affine readings on local matrices of trace $d$. Denote their pair by $z=(x,y)$ and put $D(z)=min_(s in cal(S)) norm(z-s)_1$, the distance in the sum norm. The initial distance is one.

== A uniform error estimate for all separable decompositions
For a fine product map $K$ absorb the initial filter $g$. Normalize its three factors to squared Frobenius norm $d$ each and write $K g=sqrt(q) M$ for the resulting product $M$. Drop zero maps. The weights $q$ are the normalized traces in S1. For each normalized $M$ take three statistics
$
 E=M^dagger M , quad
 u=norm((I-|phi⟩⟨phi|)M Delta)^2, quad v=D(z(E)) .
$
Here the normalized local effects are obtained by taking partial traces of $E$ and dividing by $d^2$. The domain of triples of local matrices is compact. All statistics are continuous and semialgebraic in real and imaginary parts. The convex hull of their joint image is compact and semialgebraic by Carathéodory and real quantifier elimination. Indeed a fixed finite number of factors and mixture weights suffices, and their defining equations and inequalities have only real variables.

Restrict the first coordinate of this convex hull to $G$. Write $(e,m)$ for the two remaining coordinates. Any such point comes from a complete product Kraus family, since the maps $sqrt(q) M g^(-1)$ for the convex combination resolve identity. We have $e=1-F$, the squared-fidelity deficit, and $m$ is the weighted mean distance to the exit set. If $e=0$, page 3 gives $m=0$, including the exclusion of extra nonzero maps invisible on the source. The compact semialgebraic Łojasiewicz inequality (#arc("2211.10034")[Basu and Mohammad-Nezhad]) therefore gives fixed constants $N>=1,C>0$ such that
$
 m^N <= C e .
$
This use of the convex hull is independent of any bound on the number of leaves.

== Propagating distance through any split
For a horizontal split let the children be $(x_i,y)$ with probabilities $q_i$. Choose a closest exit $(a_i,b_i)$ for each child. Choose an independent second child with index $j$. Since $x=EE[x_i]$ and $abs(a_i-a_j)<=3abs(b_i-b_j)$ for this set of exits,
$
 D(x,y) &<= EE_j [abs(x-a_j)+abs(y-b_j)] \
 &<= EE_i abs(x_i-a_i)+ 3 EE_(i,j) abs(b_i-b_j) + EE_j abs(y-b_j) \
 &<= 7 EE_i D(x_i,y) .
$
The same constant works vertically. Leaving both coordinates unchanged costs nothing.

With $r$ broadcasts keep local environments as in S1 and refine the three terminal decoders sequentially. This gives at most $r+3$ single-site levels even though private outcomes may be numerous. Use the weights $q$ throughout, which satisfy the mean rule without exact conversion. Thus $m>=7^(-(r+3))$. Theorem 2 follows with $a=7^(-3N)/C$ and $b=N log 7$. The upper bound uses the geometric tail. Together they imply the claimed order of growth for the least fixed deadline at a prescribed small positive error.

#pagebreak()
#label[CHECKS AND CONTEXT]
= S4. Reproducing the example
== Exact finite calculations
The #source("verification/cycle_exact.py")[standard-library check] uses integer combinations of $1,omega,omega^2,omega^3$ with $omega^4=-(1+omega+omega^2+omega^3)$. All A and B effects are scaled by six. The program enumerates all 64 assignments of the six bits and checks that the phase equations close exactly on the twelve allowed ones. It verifies all four midpoint identities, the three-way refinements, all 20,736 entries of the joint two-site completeness identity, the minor in S2, and the first 256 terms of the optimal tail. These are checks of a particular construction. The impossibility for arbitrary protocols is a separate proof.

#source("formal/Cycle.lean")[Cycle.lean] verifies the four count solutions, injectivity of either coordinate on the exit set, the reciprocal identity, a linear implication for flat vectors, the one-step potential bound for any finite branching and the induction giving the survival bound. The stabilizer, orbit reduction, public stopping rule and semialgebraic argument are not formalized.

== Local matrices and full-vector replay
From the repository root run
#block(width:100%,inset:8pt,fill:soft)[
  #set text(size:9.8pt)
  ```sh
  python infinite.py --rounds 8
  python verification/cycle_exact.py
  python infinite.py --verify
  python infinite.py --export cycle.npz
  ```
]
The last two commands need NumPy. The #source("infinite.py")[matrix generator] verifies the local instruments, propagates all 1,728 state components on each history and checks the return operator on the full two-site input space. It checks that the successful effects sum to $15 I/16$ without renormalizing. The maximum norm discrepancy in one run was below $3 times 10^(-14)$. The export uses a new file. The labels below are zero based.
#smalltab[
#table(columns:(1.08fr,2.85fr),align:left,
 top([Array],[Interpretation]),
 [`source`, `target`],[Complex vectors with axes A, B, C, each of size 12.],
 [`binary_j`],[At stage $j=0,dots,3$ the first axis selects exit or continue, in that order. A speaks at even stages, B at odd stages. Four continuations restart the same cycle.],
 [`trit_j`, `labels_j`],[After exit, the other speaker uses one of three Kraus outcomes. Its index specifies the two three-bit words shown in the labels array.],
 [`phase_A_j`],[For the same trit select this row as the correcting diagonal at A and its conjugate at B. C does nothing.])
]

== Several notions of round complexity
#arc("1610.01998")[Chitambar and Hsieh] study families of bipartite transformations with mixed inputs, and #arc("2204.00781")[Liu, George and Chitambar] study random-party distillation. Our #source("paper/rounds.pdf")[companion examples] require exactly $m$ broadcasts from symmetric pure sources with growing dimension. The example here fixes the two states once and for all. Both are filtered versions of GHZ and the symmetry group of the underlying vector is infinite. It falls outside the commuting finite-group decision rule in that paper. No minimal-dimension claim is made.
