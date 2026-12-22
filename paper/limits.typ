#import "style.typ": *
#let title = "Pure-state conversion at the boundary of LOCC"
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
#set text(font: "Libertinus Serif", size: 11.75pt, fill: ink, lang: "en")
#set par(justify: true, leading: .70em, spacing: .9em)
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


#let ah = link("https://doi.org/10.1007/BF02764940")[Aumann and Hart]
#let ghz = math.op("GHZ")
#let diag = math.op("diag")
#let dist = math.op("dist")
#let conv = math.op("conv")
#let LO = $"LOCC"$
#let clo = $overline("LOCC")$
#let dsize = [363,588]
#align(center,text(size:18.3pt,weight:"bold",title))
#block(width:100%, inset:(y:7pt), above: 9pt, below: 7pt,
  stroke:(top:.65pt+teal,bottom:.65pt+teal))[
  #set text(size:11pt)
  Three laboratories can convert one specified pure state to another with arbitrarily high fidelity, yet no single local protocol converges to the target, even with infinitely many rounds. All local ranks are full. We give both states as filters of a finite GHZ state. With infidelity at most $epsilon$, the least mean and worst-case numbers of broadcasts both grow as $log(1/epsilon)$. The optimal fraction of runs exceeding any diverging sublogarithmic deadline tends to $9/16$. The proof embeds a finite set of classical outcomes in a quantum conversion.
]
#image("figures/limits-mass.svg",width:100%,alt:"Two conditional splits decrease t by half. The probability of taking this central route through N pairs tends to nine sixteenths.")
#cap[*Figure 1.* At each downward branch a finite exact procedure is available. On the horizontal path the remaining state approaches a point O with its own finite procedure. Applying that procedure early causes a small error. The plot shows the mass on this path, before counting the messages needed to finish.]

#wide[
= Which protocol converges?
Local operations and classical communication (#LO) can approximate some measurements that they cannot implement. A state conversion allows a much wider choice. Any channel will do if it gives the right output on just one input. Does the distinction survive for two fixed pure vectors?

#result[Theorem 1][For three parties of local dimension #dsize there are full-local-rank pure states $psi,phi$ with deterministic conversion in #clo and no conversion in #LO.]

We use the instrument definition of #arc("1210.4583")[Chitambar et al.] An unbounded protocol extends one sequence of instruments. After each extension its classical record can be forgotten when assessing the output. In the closure one may choose an entirely new tree for each accuracy. Theorem 1 even rules out convergence on the specified input alone along one such tree. No extra entanglement is supplied.

== Three parties are necessary
For two parties, near-unit fidelity forces fine outputs close to the pure target in probability. The bounded continuous #arc("quant-ph/9902033")[Schmidt tails] obey the usual inequalities on average, hence also at the limit. #arc("quant-ph/9811053")[Nielsen's theorem] then gives a single-message implementation.

#colbreak()
= How long must one wait?
Count a local instrument with a public outcome as one broadcast. Allow local memory, adaptive speakers and arbitrary finite alphabets. For a protocol reporting completion almost surely, let $R$ count its broadcasts. Infidelity means $1-⟨phi|rho_"out"|phi⟩$ with every run delivered.

#result[Theorem 2][At infidelity at most $epsilon$, the infima of $EE R$ and of the worst-case round bound are both $Theta(log(1/epsilon))$. For every integer deadline $n=n(epsilon)$ tending to infinity with $n=o(log(1/epsilon))$,
$
 lim_(epsilon -> 0) inf_"protocols" Pr(R>n) = 9/16 .
$
The infimum uses the same accuracy constraint.]

Thus even a diverging allowance of messages can leave most runs unfinished. The dimension is an explicit upper bound for an example. No claim of experimental practicality is intended.

== Relation to earlier separations
The tasks of realizing an instrument or distributing entanglement to a random destination allow other obstructions (S10). Our #source("paper/infinite.pdf")[twelve-level example] has a single exact protocol taking three messages on average. Here every sequence approaching the target requires unbounded mean cost.
]

#pagebreak()
#set par(leading: .73em, spacing: .96em)
#label[THE CLASSICAL OBSTRUCTION]
= Approaching a point that one cannot reach in time
Take three vector-valued registers X, Y and W. In a split only one register can change. Its value is the mean of the children. Thus the registers on a random path are bounded martingales. So is every function affine in each register separately. We will give a finite set $S$ of rational terminal tuples. The key to Theorem 1 is a difference between approaching $S$ with many finite trees and converging to $S$ in one tree.

#wide[
== A pair of plane curves
Use the following four coordinates, two in X and two in Y, all in $[0,1]$,
$
 z=(x,u; y,v).
$
Define $E$ to consist of the origin $O$ and the points
$
 B(t)&=(1,(3t-t^2)/2; t,t^2),\
 C(t)&=(t,t^2; 1,3t-2t^2)
$
in the box. The curves and the following splits are from #ah, Example 5.1, with a parameter change and a harmless enlargement of the allowed set. Start at $D(1/4)$ with
$
 D(t)&=(t,t^2; t,t^2),\
 L(t)&=(t/2,t^2/4; t,t^2).
$
With $p=t/(2-t)$ one checks
$
 D(t)&=p B(t)+(1-p)L(t),\
 L(t)&=p C(t/2)+(1-p)D(t/2).
$
These are legal splits of X and Y in turn. After $N$ pairs the probability still on the central path is
$
 product_(j=0)^(N-1) ( (1-t_j)/(1-t_(j+1)) )^2
 = ( (3/4)/(1-t_N) )^2,
$
where $t_j=2^(-2-j)$. On this event the state of the registers at the cut is $D(t_N)$, tending to $O$. Thus a single path of positive limiting mass can approach $O$ without ever attaining it.

#colbreak()
== The finite stopping obstruction
Suppose a stopping time is finite almost surely and $z$ belongs to $E$ then. On $E$ the nonnegative numbers $u,v$ vanish together. Hence at every stopped prefix their conditional means vanish together. These means are their current values by bounded optional stopping. Initially both are positive. A single split cannot make them both zero, since one stays fixed. Consequently $O$ has probability zero at the stopping time. All the remaining points have $x+y>=1$, contradicting its initial mean $1/2$.

== Forcing a finite stop
The curves alone would permit convergence to $O$. We add coordinates so that in order to converge, the protocol must visit $E$ at a finite time. All added coordinates start at zero.

#result[Finite construction (S1–S3)][There is a finite integer set $S$ of triples of registers with these properties.

1. In any one-register martingale converging almost surely to $S$, the first nonzero W occurs in finite time and forces $z in E$ then.
2. From each $B(t_j)$, $C(t_j/2)$ and $O$ with extra registers at zero, a finite tree ends exactly in $S$. Its depth is $O(j+1)$ for the curved exits and constant at $O$.]

Part 1 and the stopping argument exclude even convergence without a last message. Part 2 will let us finish a high-accuracy approximation on the residual event by using the procedure for $O$.
]

#pagebreak()
#label[QUANTUM REALIZATION]
= How a pure output enforces a finite set of classical records
Take three parties with the normalized shared vector $Delta=d^(-1/2) sum_(j=0)^(d-1) |j j j⟩$. Both states are specified by positive definite product matrices. The source is $psi=sqrt(G) Delta$ and the target $phi=sqrt(H) Delta$. Each local matrix has diagonal one. No off-diagonal entry is present at all three sites, so both states are normalized. All one-site ranks are $d$. The #source("limits.py")[sparse generator] and S4–S6 specify every entry.

#wide[
== Classical splits as local measurements
At each laboratory its positive matrix is affine in its register. A split $A=sum_i p_i A_i$ is implemented with local Kraus maps
$
 sqrt(p_i) sqrt(A_i) A^(-1/2) .
$
These maps are complete and yield the claimed probabilities by the same normalization. At any terminal tuple in $S$ a bounded number of further splits and local phase corrections produce $phi$.

A small algebraic construction makes this possible. Some matrix blocks encode bits by two choices of phase. Others encode auxiliary bits by three phases with fixed individual distributions. Their sum determines the bit. Linear equations on phase changes implement the Boolean test for membership in $S$. The equations are imposed by the requirement that the three correcting phases at each basis index multiply to one.

== Why the encoding is compulsory
For an exact product record $K$ with positive probability $p$, purity and full ranks give
$
 K sqrt(G)=lambda sqrt(H) T, quad T Delta=Delta,
$
with $abs(lambda)^2=p$. The GHZ symmetries are common permutations and local diagonal maps. Product completeness tested on words with two equal letters bounds the mean squared ratio of any two diagonal entries at a site by one. Its reciprocal has the same bound. Thus each ratio has modulus one. This argument also excludes extra nonzero records invisible on the input.

#colbreak()
The largest entries fix the permutation. On each variable block the support of a mean of rank-one matrices restricts each vector to a specified span. The only flat vectors there are the listed phases. Hence every record must satisfy the equations, and linear readings of the local matrices give a tuple in $S$. S4 proves this also for probability measures on product maps.

== From one protocol to one martingale
At a prefix take the cumulative map at site $i$ and absorb the initial factor $sqrt(G_i)$. Normalize its squared modulus to trace $d$. Weight the prefix by the product of the three original traces divided by $d^3$. The normalized matrices form a martingale, with only one site changing at each elementary operation. For a composable protocol they converge almost surely.

If the outputs tend to $phi$, the limiting matrices project almost surely into $S$. This follows by compactness and the preceding exact-record argument (S7). Page 2 rules it out, regardless of the induced channel on other inputs.

== Taking a different tree for each accuracy
Run $N$ pairs as on page 2. Finish exactly on every exit and run the finite procedure for $O$ on the central remainder. The state there is within $O(2^(-N))$ in trace norm of the one at $O$ by smoothness of the positive square roots. Contractivity bounds the output error by the same order. A subsequence of the channels converges, establishing membership in #clo.
]

#pagebreak()
#label[COMMUNICATION COST]
= A positive fraction of the runs must remain unfinished
The construction costs $O(N+1)$ broadcasts. Every branch exiting at a fixed pair has a completion cost independent of $N$. Thus for any diverging deadline the limiting upper bound on the unfinished fraction is $9/16$. We explain why no protocol can do better at deadlines sufficiently short compared with $log(1/epsilon)$.

#wide[
== Two readings that cannot fall too quickly
Call $z$ admissible if
$
 J(z) in conv J(E), quad
 J(z)=(1,x,u) tensor (1,y,v) .
$
This is the necessary condition at each prefix of a process stopped in $E$. Define
$
 f(x,u)=min(x,u/x) quad (x>0),
$
with value zero at $x=0$ on the box, and set
$
 D_* = min(f(x,u),f(y,v)), \
 H_* = (1-x)(1-y) .
$
Initially $D_*=1/4$ and $H_*=9/16$. At a point of $E$ their product is zero.

The two $f$ readings at an admissible point are within a factor of 100 of each other (S8). The reason is that on $E$ one has $2u+v=3x y$, and averaging each curve separately yields
$
 v(1-x) &<=3 y sqrt(u),\
 u(1-y) &<=3/2 x sqrt(v).
$
One reading is unchanged at each move. Thus $D_*$ can decrease by at most a factor 100 in a single step. At the same time the expected $H_*$ is exactly conserved.

== Small errors
Use the martingale weights of page 3. Stop at the first time a particular coordinate $w$ in W has $abs(w)>=1/2$, or at the last fine record if this never happens. At a terminal point in $S$ one has $abs(w)=1$.

#colbreak()
For small infidelity S7–S9 show the following, with losses bounded by fixed positive powers of $epsilon$.

- These weights approximate the physical probabilities in total variation.
- Outside a set of small probability, every stopped prefix is close to admissible. The stop occurs at a crossing with $z$ close to $E$.
- Private operations cost at most three extra mathematical steps in the tree, independent of how many private labels occur.

It follows that $D_*$ after $m$ stopped steps is at least $100^(-m)/4$ up to an additive power error on the good paths. Choose $m$ at most a sufficiently small constant times $log(1/epsilon)$. On good paths that have already stopped the product $D_* H_*$ is small enough to force $H_*=o(1)$. On the other good paths $H_*<=1+o(1)$. All readings are uniformly bounded. Conservation of the mean therefore leaves at least $9/16-o(1)$ probability on paths still running. Subtract the three extra steps to obtain the physical deadline bound.

This proves the second claim of Theorem 2. It also proves the lower bound on the expected cost by using a small positive multiple of $log(1/epsilon)$ as the deadline. The construction gives the matching order even for the worst case.

== What the dimension measures
The number of parties is minimal. The individual systems are large because they encode a finite test and its auxiliary variables. The example concerns the topology of deterministic state conversion. It gives no estimate of hardware feasibility.
]
#sub[*Status.* AI-generated preprint by OpenAI Codex (GPT-6) for independent review. No priority or experimental claim. #source("paper/priority.md")[Comparison with the literature] · #source("verification/limit_game.py")[Classical checks] · #source("verification/limit_net.py")[Quantum encoding checks] · #link(repo)[Repository].]

#pagebreak()
#set par(leading: .70em, spacing: .89em)
#label[SUPPLEMENTARY MATERIAL]
= S1. A finite set of integer triples
The role of W is to require an actual finite visit to the curves or the origin. Once W has moved, the two other registers can each specify which one of a list of equations must survive until the end. This makes a finite grid possible.

== Registers and selectors
X holds $(x,u,h)$ and a selector for a Y equation. Y holds $(y,v,k)$ and a selector for an X equation. Use $x,u,y,v in [0,1]$ and $h,k in [-1,2]$. Register W holds $w$ and two lists $L,R$, each with the eight entries
$
 (b,c,g,r,s,P,Q,q).
$
Use $w in [-1,1]$ and list entries in $[-100,100]$. A selector for $m$ rows consists of two real vectors $Z^-, Z^+$ in $[-1,m-1]^m$. The initial values were given on page 2.

At a terminal point require integers throughout, $w in {-1,1}$ and, in each selector, $Z^w=m e_j-bold(1)$, $Z^(-w)=0$ for some index $j$, where $e_j$ is a basis vector and $bold(1)$ is all ones. Number from zero. Only the selected equation from each column must hold. This defines $S$ completely.

#smalltab[
#table(columns:(.32fr,1.35fr,1.16fr), align:(center,left,left),
 top([Row],[X equations, selected at Y],[Y equations, selected at X]),
 [0],[$q=0$],[$q=0$],
 [1],[$(1-x)b=0$],[$(1-y)c=0$],
 [2],[$(x+u)g=0$],[$(y+v)g=0$],
 [3],[$s=x c+h q$],[$r=y b+k q$],
 [4],[$Q=x s+h q$],[$P=y r+k q$],
 [5],[$Q=u c+h q$],[$P=v b+k q$],
 [6],[$3r-P=2(u b+h q)$],[$3s-2Q=v c+k q$],
 [7–13],[$L_(j-7)=R_(j-7)$], [No such rows],
 [14],[$b+c+g=w$], [No such row])
]
Use $L$ in X equations and $R$ in Y equations, except for the explicit equalities between the two lists. The column lengths are 15 and 7.

== Identities inherited by every prefix
Let $F_j$ be left side minus right side in one column, and take the selector held at the opposite site. At terminal points,
$
 (1-w) Z^+=0, quad (1+w) Z^-=0, quad
 (1+Z_j^+ + Z_j^-) F_j=0 .
$
Each expression is affine separately in X, Y and W. This is why selectors sit at the opposite site. For a bounded martingale changing one site at a time and converging to $S$, these expressions vanish throughout, by taking conditional means of the limits. The coordinate bounds also hold throughout.

At the first nonzero W both selectors are zero, since they were so immediately before. All equations hold. In particular $q=0$ in both lists and $b,c,g$ cannot all vanish. Otherwise the two lists and $w$ would be zero. If $b!=0$, then $x=1$, $r=y b$, $P=y r=v b$ and $2u b=3r-P$, giving $B(y)$. If $c!=0$ we get $C(x)$ in the same way. If $g!=0$, nonnegativity forces $O$. This proves part 1 on page 2. The same reasoning works at the first crossing of $abs(w)>=1/2$, since the selectors remain zero while $abs(w)<1$.

#pagebreak()
#label[FINITE REFINEMENT]
= S2. Reducing the number of active equations
The following rules construct finite trees for part 2 on page 2. All unspecified coordinates are held constant during a split. Rounding a free real coordinate in an interval with integer endpoints means splitting it between the endpoints with its present mean. Free coordinates at the same site can be rounded together.

== Choose a sign, then two indices
At the desired exit take the corresponding row below. First split W equally between this tuple and its negative.
#smalltab[
#table(columns:(.6fr,.38fr,2.2fr),align:(left,center,left),
 top([Exit],[$w$],[$L=R$ before multiplying by the sign]),
 [$B(t)$],[1],[$(1,0,0,t,0,t^2,0,0)$],
 [$C(t)$],[1],[$(0,1,0,0,t,0,t^2,0)$],
 [$O$],[1],[$(0,0,1,0,0,0,0,0)$])
]
All equations hold for either sign. Now X and Y, one at a time, choose the corresponding selectors of S1 with uniform indices. For either sign their respective vector means are zero. There is just one active row per column. Keep the sign and selectors fixed for the remainder.

== One active row on each side
For two rows in the range 0–6, work separately on $(x,u,h;L)$ and $(y,v,k;R)$. They use disjoint coordinates of W. For row 0 hold $q=0$. For row 1 or 2 either the multiplier in W is zero and can be held there, or the local scalar coordinates in that row are fixed at integers and can be kept fixed. For X row 14 keep $b,c,g$ as chosen, since they are already integral. Any entries left free can be rounded independently within $[-1,1]$.

If an X row from 7 to 13 was selected, there is just one equality between the lists. Carry out the Y prescription, copying the relevant R entry into L at each W step. This preserves all means because the two entries start equal. All remaining X variables are free. These cases cover every pairing with the nonlinear rows discussed next.

== Each remaining row has a simple bilinear form
Rows 3–6 become $a=z b' + h' q$, with $z$ a scalar in $[0,1]$, $h'$ the corresponding auxiliary scalar $h$ or $k$, and $a,b',q$ independent linear coordinates of the list at W. The initial conditions are $a=z b'$, $abs(b')<=1$, $q=h'=0$. For rows 3–5 take $a$ to be the left side. For X row 6 take $a=(3r-P)/2$, $b'=b$ and keep $r$ as another coordinate. For Y row 6 use $a=3s-2Q$, $b'=c$ and a free coordinate $f=s-Q$.

S3 ends at integers with $abs(a)<=48$ and $abs(b'),abs(q)<=16$. In X row 6 round $r$ in $[-1,1]$ and set $P=3r-2a$, of modulus at most 99. In Y row 6 round $f$ in $[-2,2]$ and set $s=a-2f$, $Q=a-3f$, of moduli at most 54. All these changes are within one site and affine. The initial values of the free coordinates lie in the stated intervals. Because the endpoints of each refinement lie in the boxes, their intermediate means do also.

#pagebreak()
#label[DYADIC STEPS]
= S3. Reaching a fixed integer grid from infinitely many dyadics
Drop the primes from S2 in this section. One register holds $(z,h)$ and the other $(b,q,a)$. Maintain
$
 a=z b+h q.
$
At fixed $(z,h)$, each split of $(b,q)$ updates $a$ by this formula. At fixed $(b,q,a)$ we must move along the displayed line. Both restrictions matter for preserving the means.

== A bound independent of the denominator
At entry $z$ is dyadic. It is a sum of at most five signed powers of $1/2$, with repetitions allowed. This follows directly from the two curves, including $3t-2t^2$. Hence
$
 sum_(j>=0) dist(2^j z,ZZ) <=5 .
$
Indeed each such power contributes less than one by a geometric series and distance modulo integers is subadditive.

== One iteration
If $b=0$, $z$ is free and may be rounded. If $z$ is already integral, skip to the end. Otherwise initially $h in {0,1}$ and $q=0$. Choose a closest $z_0 in {0,1}$, and put
$
 K=16, quad delta=abs(z-z_0), quad rho=(z-z_0)/(2h-1), quad p=delta abs(b)/K .
$

1. Split $(b,0)$ at W. With probability $p$ exit to $(0,-K sigma)$, where $sigma$ is the sign of $rho b$. Otherwise take $(B,Q)$ with $B=b/(1-p)$ and $Q=rho B$. The mean of $q$ is zero.
2. Split $(z,h)$ equally to $(z_0,3h-1)$ and $(2z-z_0,1-h)$. Both have the same value of $z B+h Q$ since $(z-z_0)B=(2h-1)Q$. Exit on the first outcome, whose two entries are integers.
3. On the second outcome, split $(B,Q)$ at W to $(0,K sigma)$ with probability $p'=abs(Q)/K$ and to $(b',0)$ otherwise, where $b'=B/(1-p')$. Exit on the first outcome.

Each continuation gives the same problem with the denominator exponent reduced by one. The two splits at W cost exactly
$
 1/abs(B) = 1/abs(b)-delta/K, quad
 1/abs(b') = 1/abs(b)-2delta/K .
$
Thus at every stage the reciprocal magnitude on continuing branches is at least $1-10/16=3/8$, including the intermediate $B$. These formulas apply inductively since the entire budget is smaller than one, so both probabilities are below one whenever used.

== Finishing on an exit
When $b=0$, first round $z$ with $h$ fixed. Now $z,h$ are integers in $[0,1]$ and $[-1,2]$ respectively. Round $b,q$ to endpoints of $[-16,16]$, determining $a$ as above. Then $abs(a)<=48$. An initial denominator dividing $2^l$ costs at most $3l$ iterative steps plus a constant number of rounding steps. At pair $j$ on page 2 one can take $l=2(j+3)$, proving the claimed linear depth.

#pagebreak()
#label[GHZ RIGIDITY]
= S4. Exact limits of product maps
We describe the filters and the reduction from a pure output to phase constraints. See #arc("2007.06256")[Neven et al., Lemma 3] for the GHZ symmetry group. The diagonal argument also appears in our #source("paper/infinite.pdf")[twelve-dimensional construction]. Here we need arbitrary finite constraint sets and arbitrary probability laws.

== Local matrices
Set $alpha=1/(4d)$. All diagonal entries are one. Blocks for phase variables use $m=2$ or $3$ allowed angles $t$ in turns. Put $l=1+m(m-1)$ and
$
 v(t)_a= exp(2 pi upright(i) a t) quad (a=0,dots,l-1).
$
In a block on $l$ private basis indices the terminal matrix is $(1-alpha)I+alpha v(t)v(t)^dagger$. Use convex combinations of these blocks for intermediate matrices and the source. The target uses a single allowed choice in each block, called its reference. In addition we use fixed real entries in $(2alpha,3alpha)$ at designated pairs and their transposes, all distinct across unordered pairs. These form stars with at least two edges each. Every index is on at least one star. Each star edge has a new private endpoint and no edge lies inside a block. Unspecified off-diagonal entries are zero. S5 gives the layout. The matrices are positive definite by strict diagonal dominance. The support condition on page 3 holds.

== Equality for product records
Let $M=M_X tensor M_Y tensor M_W$ have squared local Frobenius norms $d$. Suppose a probability law satisfies
$
 EE[M^dagger M]=G, quad EE norm((I-|phi⟩⟨phi|)M Delta)^2=0.
$
Almost surely, $M Delta=lambda phi$, where $EE abs(lambda)^2=1$. On $lambda!=0$ the three factors are invertible, and $M=lambda sqrt(H) T$ with $T Delta=Delta$. The product lines in the span of $|j j⟩$ are the individual coordinate lines. Invariance of that span at two sites, then coefficient comparison at the third, gives $T_i=P D_i$ with a common permutation $P$ and diagonal entries whose product across sites is one at each index.

With the tilted probability law $abs(lambda)^2$ we have $EE_"tilt" T^dagger H T <= G$. On a word having $a$ at two sites and $b$ at the remaining site $i$, this bounds the expected $abs(D_(i,b)/D_(i,a))^2$ by one. Exchange $a,b$ to bound the reciprocal. Their sum is at least two, so both ratios of moduli are one almost surely. Cancel the scalar moduli across sites. Now $T$ is unitary. Taking traces shows that the missing positive part vanishes. Since $tr(M^dagger M)=d^3$, there are no null records of positive measure and $abs(lambda)=1$ almost surely. Taking partial traces gives $M_i^dagger M_i=T_i^dagger H_i T_i$ and their means $G_i$.

== Pinning the indices and the alphabet
In decreasing order of the fixed entries, the mean at that pair has maximal possible modulus among unused pairs of that site. The pair is fixed and the two phases there agree. Every star therefore fixes its center and leaves, so $P=I$. In each block, subtract $(1-alpha)I$. The rank-one terms have a mean supported on the span of the listed vectors. Every flat vector in that span is proportional to a listed vector. Indeed if $sum_t b_t v(t)$ has constant modulus, expand its squared modulus in the $l$ positions. The constant and all ordered nontrivial ratios are distinct frequencies by S5. The Vandermonde matrix is invertible, forcing $b_t overline(b_s)=0$ for $t!=s$. Thus each block makes one allowed choice.

#pagebreak()
#label[ENCODING]
= S5. Turning affine equations into phase corrections
All arithmetic on phase angles in this section is in $RR/ZZ$. Each wire is the change of a value from a fixed satisfying reference assignment. This subtraction removes affine constants. For example, a bit taking values 0 and 1 is represented by angles $0,1/3$. An affine constraint modulo three becomes a homogeneous sum of signed changes equal to zero in turns.

== Revealed and auxiliary bits
A visible bit uses one block with the two angles just given. Its mean block is affine in the probability of one. Its value is also an affine reading of that block, for example from the real part of an entry with index difference one. All other bits used in a test are auxiliary. Each has three blocks at W. Read the columns below as separate alphabets, in units of $1/21$ of a turn.
#smalltab[
#table(columns:(1fr,1fr,1fr,1fr),align:center,
 top([Label],[First],[Second],[Third]),
 [0],[1],[16],[4],
 [1],[3],[6],[12],
 [2],[0],[0],[0])
]
The six ordered differences in each column are distinct and nonzero modulo 21. Require the sum of the three angles to equal a wire with three times its angle zero, including the reference in this description. Among the 27 choices, the only ones with sum a multiple of $1/3$ have labels
$
 (r,r+b,r+2b) mod 3, quad r in {0,1,2}, quad b in {0,1} .
$
Their sum is $b/3$ in turns. Thus a bit can be prescribed with all three individual blocks uniform in the mean. Choose $r$ uniformly after the bit is known. This makes arbitrary Boolean tests possible. For instance, with binary $a,b,h$, requiring $a+b-h$ and $a+b-2h$ to be bits modulo three sets $h=a b$. Complement is affine.

== Realizing the equations
Write $T_i$ at each index as a negative phase exponential and subtract its angle at a common base index. These local changes still sum to zero at each index. A rigid edge equates the changes at its endpoints. A block starts at local change zero. At position one require the wire for the angle change of that block. Conjugation by $T_i$ then gives the chosen block when the other positions are set as follows. At higher positions the required change is the corresponding multiple. These higher values are free to be set locally.

To impose a sum of at most three signed wires, allocate one index and bind its three local changes to the summands, padded with zeros. Longer sums use partial sums. Each wire has six names, one per site and sign. To identify their signs, the following five additional triples sum to zero for each wire. Here $+$ and $-$ refer to that wire with the indicated sign.
$
 (+,-,0), quad (0,-,+), quad (-,0,+), quad (-,+,0), quad (0,+,-).
$
They connect all six names, so one angle determines the others. A name at one site, including its zero name, is imposed by a star connecting all its occurrences to a new center. For a singleton add one fresh leaf. Each new index is unrestricted at the other sites. On each higher block position fix a spectator's value to zero, leaving the third site free. All indices are now covered, and every assignment satisfying the equations admits a completion since each free third value can cancel the other two. At a completed tuple the effects are $T^dagger H T$. Apply $T$ as correction since $T sqrt(T^dagger H T)Delta=phi$.

#pagebreak()
#label[READING THE REGISTERS]
= S6. The finite test in the generator
Every site must lift its current register to a matrix affine in that register. At an integral terminal tuple there must be local refinements with exactly these mean matrices and only valid words. The following encodings meet both requirements. Only the stated bit means enter the matrices, since the blocks are disjoint. Individual bit readings are the affine functionals from S5.

== Scalar variables and lists
A unit coordinate is a bit of that mean. Use a sign bit of mean $(1+w)/2$ for $w$. A scalar $h$ in $[-1,2]$ has three bits of common mean $(1+h)/3$, decoded as their sum minus one. At integer $h$, choose a uniform word of weight $1+h$. Use the same convention for $k$.

A list entry $a$ has eight pairs of bits with differences $d_j=p_j-m_j$. Decode $a=sum_(j=0)^7 2^j d_j$. Use means $1/2$ in the first seven pairs. In the top pair use $(1+a/128)/2$ and $(1-a/128)/2$. For integer $a$ set $a_0=a$. At $j<7$ choose $d_j=0$ if $a_j$ is even, otherwise choose $plus.minus 1$ equally, and put $a_(j+1)=(a_j-d_j)/2$. Take $d_7=a_7$, in $[-1,1]$ since $abs(a_j)<=ceil(100/2^j)$. Each zero difference uses 00 or 11 equally. This realizes all means, including $EE d_7=a/128$.

== Selectors
For either sign vector $Z$ of length $m$, take $m$ more bit pairs with differences $d_i$. Their prescribed mean differences are $(Z_i-Z_(i-1))/m$ cyclically, with pair means $(1 plus.minus EE d_i)/2$. Each selector vector used by the construction has sum zero. Decode by setting $a_i=sum_(j=0)^i d_j$ and reading $Z_i=m a_i-sum_j a_j$. At a terminal vector the differences are integral in $[-1,1]$, so the same pairing rule works. To check a sign vector introduce auxiliary flags $f_i$ with sum one for the indicated sign of $w$ and zero for the other sign. Require $d_i=f_i-f_(i-1)$ modulo three. Both sides are in $[-1,1]$, so this is equality. Require every partial flag sum to be binary modulo three. Starting at zero, this prevents a second one. Thus decoding gives exactly the S1 selector.

== Arithmetic and dimensions
The circuit tests each selected row in S1. It uses 12-bit arithmetic modulo 4096. Require each signed list entry to be in $[-100,100]$ by testing whether the unsigned residue of $a+100$ is below 201. The input magnitude before this test is at most 255. Every row residual on the boxes has magnitude below 4096, so testing for zero is exact. For three input bits $a,b,c$ the adder introduces carry $h$ and low bit $s$ by requiring $s=a+b+c-2h$ and $a+b-h$ binary modulo three. For totals 1 and 2 the first condition fixes the carry. For totals 0 and 3 the second fixes it. Require the sum of a residual bit and its row flag to be binary modulo three. This forces the bit to vanish exactly when imposed by an active flag.

The #source("limits.py")[generator] uses 355 visible bits and 3,661 auxiliary bits. Its 11,338 blocks, 126,799 equation indices, base and additional star indices give $d=363588$. A reference is the origin with positive sign and the S2 lists, both selectors choosing row zero. At any terminal tuple the sites broadcast refined local words, then W samples the auxiliary triples for the test. The remaining corrections are local. This adds at most four broadcasts.

#pagebreak()
#label[FROM CHANNELS TO TREES]
= S7. One tree and two probability laws
Let $J_i$ be the cumulative local map at a fine prefix, with any retained local memory included. Define
$
 A_i=J_i sqrt(G_i), quad t_i=tr(A_i^dagger A_i)/d, quad
 X_i=A_i^dagger A_i/t_i, quad Q=product_i t_i .
$
Drop zero maps. At a local instrument, the children's unnormalized effects at the active site sum to the parent's. The other effects are unchanged. Thus the weights $Q$ on prefixes are additive and define a probability law. The matrices $X_i$ form bounded martingales of trace $d$, initially $G_i$. Their affine readings in S6 give a bounded process $Z$ of three registers changing one at a time. Away from the exact setting these readings need only lie in a fixed compact box, possibly wider than the one in S1.

== Composable instruments
Use a sequence linked as in #arc("1210.4583")[Chitambar et al., Sec. II]. Refine local maps, retain every previous label and let the original coarse label control future operations. This gives one tree. The independent local channels of nonspeakers can be refined sequentially. Each finite cut used to evaluate the channel has maps to the specified output spaces. A product record there, with its input filters absorbed, is $sqrt(Q) M$ with $M_i=A_i/sqrt(t_i)$. These square matrices lie in a fixed compact set. The physical record probability is $Q norm(M Delta)^2$. Completeness and squared infidelity give
$
 EE_Q[M^dagger M]=G, quad EE_Q e(M)=1-F, quad
 e(M)=norm((I-|phi⟩⟨phi|)M Delta)^2 .
$
If $F$ tends to one, a subsequential weak limit of the laws of $M$ satisfies S4. Bounded martingale convergence identifies the law of the limiting $X_i$ with the image of this subsequential law under $M_i mapsto M_i^dagger M_i$. Therefore $Z$ converges almost surely to $S$. This argument does not assume that an infinite tree announces termination. The linkage is at the instrument level, so a compatible refinement of the entire sequence exists.

== Finite protocols, retaining private memory
For a bound in terms of public messages, keep each local environment until the end. Group all private alternatives for public label $a$ into the map $sum_j |j⟩ tensor K_(a j)$, with a private copy of the label if needed to keep later controls incoherent. A local isometry preserves the effect. Thus there is one changing effect per broadcast. At the end refine the three local decoders sequentially without counting their labels as messages. On each path the mathematical depth is at most $R+3$. This preserves the output, the timing and the physical probabilities. Independent initial classical randomness can be conditioned upon and then integrated, with no change in the initial readings.

== A law uniform in the number of leaves
Write $Z(M)$ for the readings of the three local squared moduli. On the compact domain of normalized triples form the statistics
$
 M^dagger M, quad e(M), quad dist(Z(M),S), quad abs(norm(M Delta)^2-1).
$
Their joint convex hull is compact and semialgebraic by Carathéodory and real quantifier elimination. On the slice with first entry $G$, if the second entry vanishes so do the last two by S4–S6. The compact semialgebraic Łojasiewicz inequality (#arc("2211.10034")[Basu and Mohammad-Nezhad]) implies that for $1-F<=epsilon$ both means are $O(epsilon^a)$ for some fixed $a>0$. The final mean equals twice the total variation distance between the physical and reference laws on fine leaves.

#pagebreak()
#label[GEOMETRIC ESTIMATE]
= S8. Comparing two local readings
We show that for each admissible $z$ from page 4,
$
 f(x,u) >= 1/100 f(y,v), quad f(y,v) >= 1/100 f(x,u) .
$
The factor 100 is convenient. Sharper constants would affect the range of finite deadlines, but the limiting mass will come entirely from $H_*$.

== What the mixed moments imply
Represent $J(z)$ by a finite mixture of $J(z')$ with $z' in E$. On $E$, $0<=u'<=x'<=1$, $0<=v'<=y'<=1$ and $2u'+v'=3x' y'$. Thus
$
 0<=u<=x<=1, quad 0<=v<=y<=1, quad 2u+v=3x y .
$
Partition the mixture among the origin, B and C, assigning any shared point arbitrarily. In this paragraph $EE_C$ means the sum with the original weights over the C part, without renormalizing. Only C can contribute to the mean of $v'(1-x')$. On it $v'<=3x'$, $y'=1$ and $u'=(x')^2$. Hence by Cauchy–Schwarz
$
 v(1-x) <= 3 EE_C x' <=3 sqrt(Pr(C) EE_C (x')^2)
 <=3 sqrt(y dot u y)=3 y sqrt(u).
$
Here $EE_C (x')^2<=EE[u'y']=u y$. On B, $x'=1$, $v'=(y')^2$ and $u'<=(3/2)y'$. Applying the same argument to $u'(1-y')$ gives
$
 u(1-y) <=3/2 x sqrt(v) .
$

== Bounding the X reading from below
Suppose $f(y,v)>0$. Write $q=v/y$, so $x>=q/3$. If $x>=1/2$, then $u/x=(3y-v/x)/2>=y/2$, since $v<=y$. Otherwise $u>=q^2/36$ by the first square-root inequality. If $2u>=v$, then $u/x>=3y/4$. In the remaining case $x<=2q/3$, hence $u/x>=q/24$. Both $x$ and $u/x$ are therefore at least $min(y,q)/24$.

== Bounding the Y reading from below
Suppose $f(x,u)>0$ and write $p=u/x$. Now $y>=2p/3$. If $y>=4/5$, then $v/y=3x-2u/y>=x/2$. Otherwise $v>=(2p/15)^2$ by the second square-root inequality. If $v>=2u$, we get $v/y>=3x/2$. In the remaining case $y<=4p/3$ and therefore $v/y>=p/75$. This proves both estimates including all zero cases.

== Extending the readings to approximate records
Set $f(s,t)=0$ for $s<=0$ and $f(s,t)=min(s,max(t,0)/s)$ otherwise. This is continuous, including at $s=0$, and semialgebraic. Both $D_*,H_*$ are now continuous on the entire bounded region used by S7. For a child close to the admissible set, the negative parts of the two comparison inequalities are small by a power of the distance. This is another application of the compact semialgebraic inequality to functions vanishing on the admissible set.

#pagebreak()
#label[UNIFORMITY IN THE PROTOCOL]
= S9. From small infidelity to a deadline bound
All constants below are for this fixed pair of states. A power bound means $O(epsilon^a)$ for some $a>0$ uniform in the tree and its depth. Taking finitely many smaller positive exponents is allowed. For two nonnegative continuous semialgebraic functions on a fixed compact semialgebraic set, if the first vanishes where the second does, the first is bounded by a constant times a positive power of the second. We specify the zero sets at every use.

== First stop
Work with the finite tree of S7, padded by identities at leaves, and the reference law $Q$. For a nonnegative terminal error with mean at most $C epsilon^a$, its conditional means at all prefixes are at most $epsilon^(a/2)$ outside a set of probability at most $C epsilon^(a/2)$. Sum over the first prefixes exceeding the threshold, or apply the maximal inequality. Apply this to the distance from the final readings to $S$. All S1 identities are separately affine and Lipschitz on the fixed box, so their current residuals have power bounds on these paths. The coordinate bounds hold up to power errors by conditional averaging.

Stop at the first $abs(w)>=1/2$, falling back to the final record. On the good paths a crossing occurs since the terminal $w$ is close to a sign. The selectors are small just before the crossing by the first two S1 identities. They stay fixed at the crossing. Every row residual is therefore small there, including the list equalities. The distance from the stopped $z$ to $E$ has a power bound. Indeed on the compact box with $abs(w)>=1/2$, take as error the sum of absolute row residuals and coordinate-bound violations. At zero error S1 implies $z in E$. The distance to $E$ is continuous and semialgebraic. Since the exceptional mass also has a power bound, so does the mean distance.

== Second maximal estimate
Apply the maximal estimate to this stopped distance. At every prefix of the stopped process outside a further exceptional set, $J(z)$ is within a power error of $conv J(E)$. Indeed $J(z)$ is the conditional mean of the stopped lifted point. Distance to the convex hull is convex and $J$ is Lipschitz on the box. Applying the zero-set estimate with error $dist(J(z),conv J(E))$ bounds the error in each S8 comparison and the excess of $H_*$ above one. Both vanish on the admissible set. The convex hull is compact and semialgebraic. At the stop, $abs(H_* D_*)$ also has a power bound by its vanishing on $E$.

== Reading the physical time
Choose a common power bound $eta=C epsilon^a$ for these errors, for the exceptional probability and for the total variation distance. On the remaining paths, one side stays fixed, so
$
 D_*(m+1)>=D_*(m)/100-eta, quad D_*(m)>=100^(-m)/4-2eta .
$
For $m<=(a/(2 log 100))log(1/epsilon)$ this is at least $epsilon^(a/2)/8$ for small enough $epsilon$. Good paths stopped by $m$ have $abs(H_*)<=8C epsilon^(a/2)$ there. On all other good paths $H_*<=1+eta$. Its mean is $9/16$ by the martingale property. Boundedness on the exceptional paths now gives $Q("stop">m)>=9/16-O(epsilon^(a/2))$. Transfer to the physical law and take $m=n+3$. A later stop forces $R>n$. For almost surely terminating protocols truncate at a finite depth above $n$ with source tail at most $epsilon$. This leaves the event $R>n$ unchanged and at most doubles the infidelity. Reducing the logarithmic constant if needed proves Theorem 2.

#pagebreak()
#label[CONTEXT AND REPRODUCTION]
= S10. Related questions and checks
== Where the claims differ
#ah, #emph[Bi-convexity and bi-martingales], Israel Journal of Mathematics 54, 159–180 (1986), Example 5.1 and Proposition 5.2, give the two curves and distinguish finite stopping almost surely from asymptotic convergence. They also give other separations, including Example 5.3. The extra issue here is to force a finite visit using a _finite_ terminal set, realize it as a deterministic pure-state problem and control approximate stopping probabilities.

#arc("1210.4583")[Chitambar, Leung, Mančinska, Ozols and Winter] distinguish the closure from actual protocols for instruments. See also #arc("2204.00781")[Liu, George and Chitambar] on random-party distillation and #arc("2310.05362")[Cohen] on channel approximation. A conversion to a specified pure vector allows any channel agreeing on that source. We must exclude every such channel in the linked class. The existence of a nonlocal measurement alone does not do this.

#arc("1911.00004")[Hebenstreit et al., Fig. 1] compare deterministic pure-state transformations. Our #source("paper/infinite.pdf")[companion construction] separates a fixed finite round bound from one unbounded protocol. Our #source("paper/closure.pdf")[channel result] restricts what can be approximated. This paper separates two notions between those extremes. Theorem 1 concerns a single sequence of linked instruments. We make no claim about a rule that could replace the entire earlier decomposition of a channel between extensions.

== A tunable mass
One may start at $D(t_0)$ for any fixed $t_0=2^(-k)$, $k>=2$, with the same target and grid. The argument gives limiting unfinished mass $(1-t_0)^2$, as close to one as desired. In the generator only the visible means of the first two coordinates of X and Y need changing. Constants in the round bound are for a fixed input. At $t_0=0$ the origin has a finite exact procedure.

== Reproduction
#block(width:100%,inset:8pt,fill:soft)[
  #set text(size:9.8pt)
  ```sh
  python limits.py --export limits.json.gz
  python verification/limit_game.py --full
  python verification/limit_net.py --full
  ```
]
Use Python 3.10 or later, standard library only. In the compressed JSON a register is the site, first index, alphabet in units of $1/21$, relative source weights and target label. Indices start at zero. Form S4 blocks on consecutive indices. Use the phase indexed by the label for the target. Link $j$ in a list of length $n$ gives the site and endpoints of the symmetric entry $alpha(2+(j+1)/(n+1))$ in both matrices. Unspecified entries follow S4.

The #source("verification/limit_game.py")[classical check] uses fractions at 32 scales. The #source("verification/limit_net.py")[encoding check] tests the phase alphabet, signed digits, arithmetic, signed copies, rigid stars, example records for every row pair and conjugation of three assignments. These are component checks. The #source("formal/Stopping.lean")[Lean proof] verifies the exit classification and the contradiction for stopped histories given the prefix means. #source("formal/Deadline.lean")[Deadline] checks the two comparisons given the squared bounds, the scalar recursion and a finite mass estimate. #source("formal/PhaseLogic.lean")[PhaseLogic] and #source("formal/FlatBlock.lean")[FlatBlock] verify the finite alphabet tests and Vandermonde implication. These checks leave the probabilistic and quantum reductions external.

The optional #source("verification/limit_physical.py")[NumPy replay] uses two smaller Boolean tests. It propagates 1,191,016 amplitudes per branch for a 106-level system, then checks Gram matrices for a 319-level instance. Neither run simulates the large state pair.
