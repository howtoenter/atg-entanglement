#import "style.typ": *
#let title = "Converting a pure state by a deadline"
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
#set text(font: "Libertinus Serif", size: 11.45pt, fill: ink, lang: "en")
#set par(justify: true, leading: .62em, spacing: .82em)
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


#let dist = math.op("dist")
#let diag = math.op("diag")
#let fro = $upright("F")$
#let law = $Q$
#let oldpaper = source("paper/infinite.pdf")[our companion paper]
#align(center,text(size:19.6pt,weight:"bold",title))
#block(width:100%, inset:(y:7pt), above: 9pt, below: 7pt,
  stroke:(top:.65pt+teal,bottom:.65pt+teal))[
  #set text(size:11.2pt)
  Three laboratories can convert a fixed pure state exactly using three broadcasts on average. When they must deliver by the $r$th broadcast, the best squared-fidelity deficit is of order $2^(-r)/r$. Stopping the fastest exact protocol and returning the current state on timeout loses a factor of order $r$. A different protocol spreads small errors over many early exits and completes the rarest branch exactly. We prove a matching converse for arbitrary adaptive protocols using a quantitative stability theorem for filtered GHZ states and a change of probability law that accounts for the last speaker.
]
#image("figures/accuracy.svg",width:100%,alt:"Four equally costly exits have probabilities decreasing by a factor four and shifts increasing by a factor two. At eight pairs the error is 49 times smaller than for truncation.")
#cap[*Figure 1.* (a) Each imperfect exit contributes the same amount to a quadratic upper bound. (b) Ratio of the two actual infidelities in full-vector replay, with $r=2m+1$. The timeout state alternates with parity. Both curves compare concrete protocols. The optimal multiplicative constant is unknown.]

#wide[
= An accuracy question
For a specified pure target $phi$ let $F_r$ be the supremum of $⟨phi|rho|phi⟩$ over deterministic protocols using at most $r$ public broadcasts, where $rho$ is the average output. Every run delivers a state. Allow arbitrary finite message alphabets, adaptive speakers, shared randomness, local memory and free local operations. The input is one copy. There is no extra shared entanglement.

#result[Theorem 1][For the three-party pair of local dimension twelve on page 2,
$
 1-F_r = Theta(2^(-r)/(r+1)).
$
For $epsilon$ tending to zero let $b=log_2 (1/epsilon)$. The minimum deadline in broadcasts for infidelity at most $epsilon$ is
$
 b-log_2 b+O(1).
$]

#colbreak()
= Why a correction of this size?
The exact protocol in #oldpaper alternates fair splits. Exiting leaves a single message to send. After $2m$ consecutive continuations the remaining mass is $4^(-m)$. Simply returning this state on timeout costs a constant times that mass.

Instead, a small change to the first split can double in size at each subsequent turn of the same speaker. There are $m$ such turns. Equalizing their quadratic costs buys the factor $1/m$. The last split can then be completed with zero loss.

The converse has to explain why a protocol with very uneven probabilities or a different order of speakers cannot do better. It uses a second-moment bound on how far local operations can move from the exact symmetry conditions. The same sum of $m$ costs reappears through Cauchy–Schwarz.
]

= What is the baseline?
In bipartite pure-state conversion one message suffices whenever an exact deterministic conversion is possible (#arc("quant-ph/9707038")[Lo and Popescu], #arc("quant-ph/9811053")[Nielsen]). With several possible destinations, round bounds are known for distillation (#arc("2204.00781")[Liu, George and Chitambar]). The present task has a fixed pure destination and all three parties keep their full dimension. It asks how the best approximation depends on a hard deadline for a single input pair. The exact stopping law in #oldpaper does not settle this question, because errors may occur even on paths that finish early.
#sub[*Example.* With 17 broadcasts, direct truncation gives an infidelity of $1.124 times 10^(-6)$ and our protocol gives $2.293 times 10^(-8)$. These are simulated values for ideal local operations. #source("deadline.py")[Reproduce the calculation] · #source("paper/priority.md")[Related work].]

#pagebreak()
#label[THE PROTOCOL]
= Spreading the error across the tree
Let $d=12$, $Delta=sum_(j=0)^11 |j j j⟩/sqrt(d)$. Define the states by applying positive local filters to $Delta$. Their squared moduli, called effects here, have unit diagonal. At A and B use triples $(i,(i+1) mod 6,i+6)$, with even $i$ from 0 to 5 at A, odd at B. A word assigns a symbol $a in ZZ/5$ to each triple at one site in increasing order of $i$. Write $H_A,H_B$ for the effects specified by words. Each has three disjoint blocks
$
 E(c a)=(I_3+v(c a)v(c a)^dagger)/2, quad v(l)=(1,omega^l,omega^(2l))^T, quad omega=exp(2 pi upright(i)/5),
$
with $c=1$ at A and $-2$ at B. Unused indices carry identity. Let $A(k),B(k)$ average the respective effects over binary words of weight $k$. At C use $C_0$ with off-diagonal entries $((i+1)(j+1))/169$. It is positive definite by subtracting the corresponding rank-one matrix. Put
$
 G=A(1) tensor B(1) tensor C_0, quad H=H_A(000) tensor H_B(001) tensor C_0, quad
 psi=sqrt(G) Delta, quad phi=sqrt(H) Delta.
$
Since the A and B off-diagonal supports are disjoint, the two states and all conditional states below have norm one. The filters are invertible, giving full local ranks.

#wide[
== Two ways to finish
A pair of words $a,b$ can be corrected by local phases if their sums obey
$
 sum a_i +2 sum b_i equiv 2 quad ("mod" 5).
$
S1 gives the phases. A one-site split into matrices of prescribed mean is a local instrument.

Let $V$ be zero except on A's triples, with identical blocks $(2E(3)-E(0)-E(1))/15$. For $k=1,2$, the matrix $A(k)+t V$ has a decomposition into words of residue $k$ for $0<=t<=1$. At $t=1$ there is a second choice with residue 0 or 3 respectively. In each row permute the chosen word uniformly.
#smalltab[
#table(columns:(.5fr,.74fr,.82fr,1.4fr),align:center,
 top([$k$],[Residue],[Words],[Probabilities]),
 [1],[1],[001, 033],[$1-t/5, t/5$],
 [2],[2],[011, 133],[$1-t/5, t/5$],
 [1],[0],[000, 113],[$3/5,2/5$],
 [2],[3],[111, 003],[$3/5,2/5$])
]
At $t=1$ the two rows for a given $k$ have the same mean counts of 0, 1 and 3. This proves the identities since every triple sees the same marginal.

#colbreak()
== The $m$ pairs of broadcasts
At pair $j=0,dots,m-1$ set $k=1+(j mod 2)$ and
$
 t_j=(j 2^(j-m))/m, quad s_j=2^(j+1-m)/m.
$
Start at $A(k)+t_j V,B(k)$. Put $e=3(k-1)$. A splits equally into
$
 A(e)-s_j V, quad A(3-k)+t_(j+1)V .
$
On the first outcome B refines into weight-$k$ words and the sites correct as if A had $A(e)$. This is the only imperfect case.

On the second outcome B splits equally into $B(e)$ and $B(3-k)$. At $B(e)$, A refines using residue $3-k$ and the sites correct exactly. Otherwise start the next pair. At the last continuation B sends a weight-$(3-k)$ word with its bit, and A uses the alternate row. This gives an exact correction within $2m+1$ broadcasts.

The imperfect branch in pair $j$ has mass $1/(2 dot 4^j)$ and loses at most $s_j^2/100$ conditionally. Thus by S2,
$
 1-F_(2m+1)<=1/(50m dot 4^m).
$
]

== Direct truncation at the same deadline
With zero displacements, a continuation cycles through $(1,1),(2,1),(2,2),(1,2)$ in the two counts. The nominal exit, followed by one trit from the other party, gives exact delivery. Thus the number of fair broadcasts has mean two, followed by exactly one more message. After $2m$ fair continuations the pair is $(k,k)$ with $k=1+(m mod 2)$. Returning its state instead of trying to exit again gives the comparison in Fig. 1. The new protocol permits an error on half the runs already at the first split, but its magnitude there is exponentially small.

#pagebreak()
#label[THE CONVERSE]
= What an accurate protocol must preserve
Take any protocol of infidelity $epsilon$ and refine its local operations. We describe the reduction here and prove it in S3–S6. The constants in $O(dot)$ can depend on the fixed pair, never on the depth or branching. Theorem 2 concerns a general filtered GHZ pair. For the remaining arguments we specialize again to page 2.

#wide[
== Two probability laws
Run the protocol on $psi$, giving law $P$, or on the product density $G/d^3$, giving law $Q$. At each prefix keep the cumulative local maps $J_i$ with initial filters absorbed, so $J_i=sqrt(G_i)$ initially. Normalize each $J_i$ by a positive scalar to $M_i$ of squared Frobenius norm $d$. Under $Q$ the local matrices
$
 X_i = M_i^dagger M_i
$
are martingales. One changes at each step. Keeping private memory and refining the final decoders adds at most three mathematical steps. Write $n=r+3$ and pad by identities.

#result[Theorem 2 (stability)][Use any fixed three-party dimension $d>=2$ and any positive definite local effects of diagonal one giving normalized input and target vectors as on page 2. Write $Z=P/Q$ at a fine leaf. Choose a nearest tuple
$
 Y_i=U_i^dagger H_i U_i,
$
where $U=U_A tensor U_B tensor U_C$ fixes $Delta$ and has unitary local factors. Then
$
 EE_Q [(Z-1)^2+ sum_i norm(X_i-Y_i)_fro^2]
 = O(epsilon).
$]

The law of $P$ can give little weight to an outcome that is frequent under $Q$. To control such records compare $Z$ with the likelihood of each individual GHZ column. At an accurate leaf these quantities nearly agree. Whenever the conditional error is sufficiently small they agree up to a small relative error, by a uniform comparison of the future experiments. A stopped second-moment estimate turns this qualitative comparison into Theorem 2.

#colbreak()
== Four possible exits
In dimension twelve the following affine readings turn the effects at A and B into numbers $x,y$. On each triple take the real part $u$ of the first off-diagonal entry and sum the three values
$
 (1-2u)/(1-cos(2 pi c/5)).
$
Initially $(x,y)=(1,1)$. Write $D$ for the Euclidean distance to
$
 cal(S)={(0,1),(2,0),(3,2),(1,3)}.
$

For each site there is a real affine functional $ell_i$ of $X_i$ with initial value zero. On a symmetry tuple $Y$ they are nonnegative. The one at C detects a permutation or nonconstant phases there. The others detect block vectors leaving the span of their two allowed directions. A flat vector in that span must be one of those directions, up to scale. Quantitatively,
$
 dist((x(Y),y(Y)),cal(S))^2
 <= C sum_i ell_i(Y_i).
$
For the actual final readings, Theorem 2 therefore gives a nonnegative variable $W$ with $EE_Q W^2<=C epsilon$ and
$
 D_n^2 <= C (sum_i ell_(i,n) + W), quad
 ell_(i,n)^- <= W.
$
We use positive and negative parts $z^+=max(z,0)$ and $z^-=max(-z,0)$.

== Why keep three functionals?
Each $ell_i$ is a martingale. A positive value can be paid for by a negative value on other outcomes. The important restriction is that the payments for a given site can be rearranged only on that site's turns. Simply bounding $EE_Q D_n^2$ loses this information.
]

#sub[*An exact reference point.* If $epsilon=0$ then all final readings are exits almost surely. In a finite tree, siblings sharing either coordinate there coincide. Applying this from the leaves to the root contradicts the initial readings. Quantifying the same obstruction requires controlling many small errors.]

#pagebreak()
#label[THE CONVERSE]
= Following the runs on which accuracy is hardest
A density $L_t$ changes the probabilities on prefixes of length $t$. We build it under $Q$ with $L_0=1$ and write $EE$ for expectation under $Q$. A large $L_t$ puts more weight on a rare path. All three martingales $ell_i$ continue to be evaluated under the original law.

#wide[
== A change of probability
Let $beta(s)=max(0,min(1,s,3-s))$. When A moves, favor the outcomes with larger $x$ if $y$ is near 1, and smaller $x$ if $y$ is near 2. Use a rotated rule when B moves. When the readings violate certain relaxed constraints, freeze the density and charge that event to $D_n^2$.

The factors defining this change are given in S7. We obtain $L_t<=C 2^t$. The useful bound on the weight that a _single_ site can accumulate grows like $2^(t/2)$. To see the reason, imagine a run of consecutive A moves with $y$ near 1. A tilt proportional to $x$ telescopes over the run since $x$ is a martingale. There can be at most $ceil(t/2)$ such runs of a given speaker. S8 accounts also for changes of direction and for the ends of the interval.

== Paying for the local errors
For each site this gives nonnegative variables $X'_t$ and the estimate
$
 EE[L_m ell_(i,m)^+] <=
 C 2^(m/2) EE[W sum_(t<m) 2^(-t/2) X'_t].
$
Here $m$ is any cut up to $n$. The compensated density $X'_t$ is $L_t$ divided by the site's $beta$ reading on active paths. If this denominator is small, $X'_t$ cannot grow further while the path stays in that arm.

#colbreak()
S8 turns the last observation into
$
 EE[X'_t X'_u]<= C (1+u-t)2^t quad (t<=u).
$
Consequently the sum paired with $W$ has second moment $O(m)$, since $sum_(k>=0) (1+k)2^(-k/2)$ converges. By Cauchy–Schwarz and the final estimates on page 3,
$
 EE[L_m D_n^2]<=C sqrt((m+1) 2^m epsilon) .
$
The single factor $sqrt(m+1)$ here accounts for the correction to the leading logarithm in Theorem 1.

== Accounting for total probability
On paths still in the central region at time $n$ the final distance is bounded below. Paths leaving it for the last time at $m<n$ may have tiny final distance, but their last density is bounded by $2L_m$ times the smaller final $beta$ reading. Thus we can discard a fraction proportional to a threshold $delta_m$ and charge the rest using $EE[L_m D_n^2]$.

Choose $delta_m=(24/25)^(n-m)/200$. Invalid paths first detected at $m$ cost at most a constant times $delta_m^(-4) EE[L_m D_n^2]$ in probability. S9 sums both bounds to give
$
 1 <= 1/4+C sqrt((n+1) 2^n epsilon).
$
With $n=r+3$ this proves the converse. Taking the largest odd deadline at most $r$ in the construction proves the upper bound. Inverting the two bounds proves the second assertion of Theorem 1.
]
== What the rate leaves open
The constants in the converse may be very small. At any given deadline, a better set of phases or a different instrument might still improve the construction. The order estimate determines the coefficient of the double logarithm without determining the optimal prefactor, the smallest dimension with this behavior or the best protocol at a particular finite deadline. A message can contain more than one bit. The theorem counts public broadcasts.

#sub[*Status.* AI-generated preprint by OpenAI Codex (GPT-6) for independent review. No priority, journal acceptance or device experiment is claimed. #source("formal/README.md")[Formal checks] · #source("verification/deadline_exact.py")[Exact arithmetic] · #source("deadline.py")[Protocol and replay] · #link(repo)[Repository].]

#pagebreak()
#set text(size: 12.15pt)
#set par(leading: .72em, spacing: .94em)
#label[SUPPLEMENTARY MATERIAL]
= S1. Implementing every branch
== Phase correction, including the symbol 3
Call the words at A and B $a,b$ and their interleaving $p_0,dots,p_5$. For the target let $p^0=(0,0,0,0,0,1)$. We choose $T=U tensor overline(U) tensor I$, with $U$ diagonal unitary and entries $u_j$. Start at $u_0=1$. Set
$
 u_((i+1) mod 6)/u_i=omega^(-(1+(i mod 2))(p_i-p_i^0)), quad
 u_(6+i)/u_i=(u_((i+1) mod 6)/u_i)^2 .
$
The closing condition is the congruence on page 2. This construction gives $T Delta=Delta$ and
$
 H_A(a) tensor H_B(b) tensor C_0 = T^dagger H T .
$
Thus applying $T$ to the vector with these positive filters gives $phi$. No assumption that the symbols are binary is needed here. Binary symbols are forced by a separate mean constraint in the exact converse.

== The positive filters and their probabilities
For a change at one site from $R$ to the children $R_l$ with $R=sum_l p_l R_l$, use Kraus operators
$
 K_l=sqrt(p_l) sqrt(R_l) R^(-1/2), quad sum_l K_l^dagger K_l=I .
$
Each child actually has probability $p_l$ since the new vector is normalized before the scalar. This holds also after merging a split and a subsequent refinement at the same laboratory. The construction uses only the paired off-diagonal supports from page 2, including in the perturbed matrices. All other sites retain their previous filters.

On a triple write $v_a=v(a)$. The block of $V$ is
$
 V_0=(2v_3 v_3^dagger-v_0 v_0^dagger-v_1 v_1^dagger)/30 .
$
The two positive semidefinite terms in this difference each have operator norm at most $1/5$. Hence $-I/5<=V_0<=I/5$. Its diagonal vanishes. All the displayed effects at A and B have smallest eigenvalue at least $3/10$ because $0<=s_j<=1$ and the unperturbed minimum is $1/2$.

== Mean identities and final messages
On the three A blocks the affine mixture at $A(k)+t V$ has respective coefficients of $E(0),E(1),E(3)$ given by the common row
$
 1/3 (3-k-t/5, k-t/5, 2t/5).
$
These are exactly the symbol frequencies in the table. For an A broadcast the mean count is $(e+3-k)/2=k$ and $t_(j+1)-s_j=2t_j$. For B the mean count is again $k$. On an immediate A exit the correction uses counts $(e,k)$. On a B exit it uses $(3-k,e)$. On the very last continuation it uses $(3,2)$ if the pair started at $k=1$, and $(0,1)$ if it started at $k=2$.

More explicitly the last B instrument following an A continuation has four outcomes. One of probability $1/2$ gives the constant word of count $e$. Each of the other three has probability $1/6$ and gives a binary word of count $3-k$. A then knows which decomposition to use and sends the chosen word. Every run has ended by the stated deadline.

#pagebreak()
#label[THE ACHIEVABLE ERROR]
= S2. The size and allocation of the perturbation
== One imperfect exit
Suppose the A exit is nominally $R=A(e)$ and actually $R-s V$, with $0<=s<=1$. Choose a final B word and use the correcting phases for $R$. For two unit vectors the squared-fidelity deficit is at most their squared distance. Here the latter equals $norm(D)_fro^2/12$ for $D=sqrt(R-s V)-sqrt(R)$. Indeed $D^dagger D$ and the B effect have disjoint off-diagonal supports, and both B and C have diagonal one.

The identity $sqrt(R-s V)D+D sqrt(R)=-s V$ bounds $norm(D)_fro$ by $s norm(V)_fro/(sqrt(3/10)+sqrt(1/2))$. To see this, use the left eigenbasis of the first square root and the right eigenbasis of the second. Each entry of $D$ is multiplied by a sum of eigenvalues. Using $norm(V_0)_fro^2=(45+5sqrt(5))/900$ gives
$
 norm(D)_fro^2/12 <= (45+5sqrt(5))/(3600 (4/5+sqrt(3/5))) s^2 < s^2/100 .
$
The block formula follows by expanding the nine entries with $1+omega+omega^2+omega^3+omega^4=0$. The last bound also follows from $sqrt(5)<9/4$ and $sqrt(3/5)>77/100$.

== Why the costs are equal
For any schedule with $t_0=0,t_m=1$ and $t_(j+1)=2t_j+s_j$ we have
$
 sum_(j=0)^(m-1) s_j/2^(j+1)=2^(-m), quad
 sum_(j=0)^(m-1) s_j^2/(2 dot 4^j) >= 2/(m dot 4^m) .
$
The first identity telescopes. The second follows by Cauchy–Schwarz. Equality holds for our schedule, giving the bound on page 2 after division by 100. This minimizes a quadratic estimate within the indicated family. The lower bound of Theorem 1 will apply to all protocols.

== A prefactor for this protocol
Write $e_m$ for its actual average infidelity. There is a closed expression for its scaled limit,
$
 lim_(m->infinity) m dot 4^m e_m=(1381+215sqrt(5))/155520 approx 0.01197116 .
$
For one block take $a=e/3$, $P=v_a v_a^dagger/3$ and $Q_0=I-P$. The first variation of its square root, up to sign, is $Y$ satisfying $sqrt(E(a))Y+Y sqrt(E(a))=V_0$. The variation is orthogonal to the unit vector of the nominal exit since $2tr(sqrt(E(a))Y)=tr(V_0)=0$. Thus the conditional infidelity is $s^2 norm(Y)_fro^2/4+O(s^3)$ by smoothness, with the factor $3/12$ from the blocks. Put $f=norm(V_0)_fro^2$, $p=tr(P V_0)$ and $q=norm(Q_0 V_0 P)_fro^2$. For either $a$,
$
 p=-(5+sqrt(5))/60, quad q=(4-sqrt(5))/540, quad
 norm(Y)_fro^2=p^2/8+4q/9+(f-2q-p^2)/2 .
$
The first two identities are finite fifth-root calculations. The last uses the eigenvalues $sqrt(2),1/sqrt(2)$ of the square root. Since $max s_j=1/m$, the scaled limit is $norm(Y)_fro^2/2$. This computation makes no assumption about optimal phases in an approximate protocol.

#pagebreak()
#label[THE TWO EXPERIMENTS]
= S3. A uniform estimate for histories rare on the input
== Refining a protocol
Condition on shared randomness. All estimates are uniform, so one can integrate the final bound. For a public outcome $a$ with several Kraus maps $K_(a,j)$, retain a local register and take the single map $sum_j |j⟩ tensor K_(a,j)$. Local channels can be dilated to isometries. Private controls can keep a copy of their labels to prevent interference on tracing out the memories. Isometries preserve the cumulative effect. Thus each broadcast changes one effect. Refine the three final local decoders successively, keeping these private labels in the mathematical tree. This changes neither the public cost nor the output state. The result has depth at most $r+3$. It is enough to treat finite trees with finite local alphabets and finite-dimensional memories. For fixed finite rounds and finite input and output dimensions see also #arc("1210.4583")[Chitambar et al., Theorem 2].

For a prefix write $J_i$ for the local map with $sqrt(G_i)$ absorbed, $b_i=tr(J_i^dagger J_i)/d$ and $M_i=J_i/sqrt(b_i)$. Omit zero maps. Under the reference law the prefix probability is $Q=product_i b_i$. Under the source law it is $P=Q Z$, with
$
 Z=norm(M Delta)^2, quad M=M_A tensor M_B tensor M_C, quad X_i=M_i^dagger M_i .
$
Additivity gives the martingales in the text, including $Z$. At a leaf let $e=norm((I-|phi⟩⟨phi|)M Delta)^2$. Then $EE_Q e=epsilon$. The leaf maps are square, though intermediate maps can be rectangular.

== A conditional comparison lemma
We give the needed part of #source("paper/closure.pdf")[our channel argument] for clarity. From any full pure state of three local dimensions $d$, suppose a set of good leaves has source probability $1-b$ and all normalized marginal eigenvalues there are at least $alpha>0$. As $b->0$, the probability of the complement on _any_ alternative input goes to zero uniformly in the state and tree. It suffices to use the maximally mixed alternative, which dominates any density divided by $D=d^3$.

Let $z$ be the local likelihood ratio of the pure to the mixed experiment in this tree. Call a prefix live here if it has positive source probability and conditional good probability at least $3/4$. At a live prefix the smallest of the $d$ Schmidt weights across each cut is at least $3alpha/4$, by the #arc("quant-ph/9902033")[Schmidt tail monotone]. Indeed the tail beyond rank $d-1$ is concave in a reduced matrix and the unmeasured side is unchanged in the mean. The current source support at each site therefore equals the range of the local prefix map. Its marginal dominates $mu=alpha/2$ times the alternative marginal. Every child has $z' >= mu z$.

A second bound concerns good descendants of conditional source mass at least $1/2$. On the current local ranges let a continuation have product map $B$, source probability $p$ and $t=tr(B^dagger B)$. Terms with $p<t/(4D)$ account for at most $1/4$ source mass since $sum t<=D$. On a remaining good term the squared ratio of smallest to largest singular value of each factor is at least $alpha p/norm(B)_op^2>=alpha/(4D)$. Test its least left singular vector against the output marginal to see this. The least eigenvalue of $B^dagger B$ is at least $p(alpha/(4D))^3$. Thus the set has conditional alternative mass at least $kappa=(alpha/(4D))^3/4$.

#pagebreak()
#label[NEARBY PRODUCT MAPS]
= S4. Recovering a GHZ symmetry from one record
== Finishing the conditional comparison
Let $rho=mu/4$. Take the first hit of $z<=rho^k$ through live nodes only, including the hit. There $z>=mu rho^k$ by S3. The conditional source probability of reaching the next level $rho^(k+1)$ is at most $1/4$ by summing over first hits using the likelihood ratio. Good descendants avoiding this next level therefore have conditional source probability at least $1/2$. S3 bounds their alternative probability below by $kappa$. Inductively the alternative probability of hitting level $k$ along live nodes is at most $(1-kappa)^k$.

The first nonlive prefixes have total source probability at most $4b$. If such a prefix is reached before a live hit at level $k$, its likelihood is at least $mu rho^k$, again by the one-step estimate. Bad leaves for the mixed experiment consequently have probability at most
$
 (1-kappa)^k+4b/(mu rho^k).
$
First fix large $k$ and then take $b$ small. This proves the uniform assertion of S3, including $b=0$. We will need no numerical rate for it.

== Good records
Write $h_i=sqrt(H_i)$. For a leaf of positive $Z$ put $lambda=⟨phi|M Delta⟩$. Call it good if $e/Z$ is at most a sufficiently small fixed $tau>0$. Choose $tau$ so its normalized output has least marginal eigenvalues bounded below uniformly by half the least one of $phi$. This follows from pure-state trace distance. Set $a=sqrt(e)/abs(lambda)$ and $B_i=h_i^(-1)M_i$. Then
$
 norm((B_A tensor B_B tensor B_C)Delta/lambda-Delta)<= C a.
$
All three factors are invertible by the ranks. For clarity the next estimates are uniform even when individual columns are small.

== The two-site subspace
Flatten the last display with row space indexed by two sites, say A and B, and columns by the remaining site. The projection of the resulting matrix onto the diagonal subspace $cal(D)=Span{|j j⟩}$ is $I/sqrt(d)+O(a)$ in the indicated bases. The complementary projection has norm $O(a)$. Thus its image is the graph over $cal(D)$ of a linear operator of norm $O(a)$. The image contains each line through $B_A |j⟩ tensor B_B |j⟩$ by invertibility at C.

For a unit product vector $u tensor v$ in this graph the norm of the off-diagonal part is $O(a)$. Choose $l$ with $abs(u_l)>=1/sqrt(d)$. The row $l$ then implies $norm(v_(!= l))=O(a)$ and column $l$ gives the same for $u$. Two distinct product lines cannot pick this same $l$. Normalize both factors on each line to have $l$th entry one. In the difference of the two products the off-diagonal norm dominates the maximum of the two tail differences. The diagonal norm is at most $C a$ times that maximum, by expanding the differences of tail products. The graph bound forces both differences to vanish when $tau$ is small. This contradicts invertibility.

Consequently the selected axes form a permutation. Repeating with the other two pairs gives the same permutation since the shared column at a site has a unique dominant axis.

#pagebreak()
#label[PROBABILITIES OF INDIVIDUAL COLUMNS]
= S5. Controlling changes in the diagonals
== Products at a leaf
Use the diagonal entries $s_(i j)=(X_i)_(j j)$ and $q_j=product_i s_(i j)$. These are martingales under $Q$, initially one. The product uses that only one site changes at a step. By S4, on a good leaf,
$
 B_i=R (I+O(a)) diag(b_(i j)),
$
where $R$ is the common permutation and $b_(i j)$ is the selected nonzero entry of each column. Invert the near-permutation matrices $R (I+O(a))$ in the display in S4. Comparing diagonal coefficients gives $product_i b_(i j)=lambda (1+O(a))$ uniformly in $j$. Because $H_i$ has unit diagonal, $sqrt(s_(i j))=abs(b_(i j))(1+O(a))$. It follows that
$
 abs(q_j-Z)<=C sqrt(e Z) .
$
Here $Z=abs(lambda)^2+e$. Bad leaves, including those of $Z=0$, satisfy $Z<=e/tau$.

For later use, if $Z$ is bounded below by a fixed positive constant on such a good leaf, the local matrices obey
$
 sum_i norm(X_i-Y_i)_fro^2 <= C (e+sum_(i,j) (s_(i j)-1)^2) .
$
Indeed replace $b_(i j)$ by its phase. Its modulus differs from one by at most $C(a+abs(s_(i j)-1))$ since the column sizes are bounded. At one site remove the common phase of $lambda$, which leaves the effect unchanged, and adjust that site's phases by $O(a)$ to make the three phases multiply to one for each column. This produces a product unitary symmetry and proves the bound by the triangle inequality.

== At any accurate prefix
Write $e_t=EE_Q[e mid cal(F)_t]$ where $cal(F)_t$ is the prefix information. Call a prefix accurate if $Z>0$ and $e_t<=eta Z$, for a small constant $eta<tau$. Conditioned on it, the physical probability of a bad descendant is at most $eta/tau$. The current local ranks must be $d$ since a good descendant is possible. Restrict to the current local ranges. They each have dimension $d$, so S3 applies. In particular no current column can vanish.

Use the pure alternative input on these ranges proportional to $M_A |j⟩ tensor M_B |j⟩ tensor M_C |j⟩$ at this prefix. Its probability on any descendant leaf is the conditional $Q$ probability multiplied by the ratio of the leaf $q_j$ to its current value. This follows by canceling the column norms and the local trace factors. Hence
$
 EE_Q[q_(j,n) bold(1)_"bad" mid cal(F)_t] <= o_eta (1) q_(j,t).
$
The little-oh tends to zero uniformly as $eta$ decreases. On the good portion the conditional mean difference between $q_(j,n)$ and $Z_n$ is bounded in absolute value by $C sqrt(e_t Z_t)$ by Cauchy–Schwarz. Together with the bound on bad physical mass and the martingale identities this gives
$
 abs(q_(j,t)-Z_t)<=xi(eta) Z_t, quad lim_(eta->0) xi(eta)=0 .
$
In detail, the left side is at most $o_eta(1)q_(j,t)+(C sqrt(eta)+eta/tau)Z_t$. Move the first error to the left in the upper estimate for $q_(j,t)$ and substitute the resulting bound.

#pagebreak()
#label[THE STOPPING ARGUMENT]
= S5 continued. From a relative estimate to a mean-square bound
== Two ways to stop
For $epsilon>eta$ the theorem follows by enlarging the constant, since $X_i$ has trace $d$ and $Z<=d^3$. Otherwise stop at the first inaccurate prefix, or the first prefix with any $s_(i j)$ outside $[1/2,3/2]$, falling back on the leaf. If both occur at once use inaccuracy. Denote the time by $sigma$. Choose $eta$ so small that $xi(eta)<=1/2$ and $eta/tau<=1/4$. At every strictly preceding prefix the likelihood is bounded below by $1/12$ from S5, since each $q_j>=1/8$.

Let $N$ denote an inaccurate stop. Such a stop has a preceding accurate parent. Its conditional good probability at that parent is at least $3/4$. The one-step argument of S3 applies also to the current reference marginal, which is supported on the local range. It gives $Z_sigma>=mu/12$. In particular no such child has zero likelihood. Thus
$
 Q(N)<=12 epsilon/(eta mu),
$
by taking the expectation of the stopped conditional mean $e_sigma$.

Let $A$ denote an accurate stop with a diagonal outside the interval. At this stop S5 bounds each $abs(q_j-Z)$ by $d^3 xi(eta)$. At a remaining leaf we have the good-leaf bound $abs(q_j-Z)<=C sqrt(e Z)$. At $N$ use boundedness. Writing
$
 U=EE_Q sum_(i,j) (s_(i j,sigma)-1)^2, quad
 V'=EE_Q sum_j (q_(j,sigma)-Z_sigma)^2 ,
$
we have $Q(A)<=4U$ and $V'<=C_eta epsilon+d^7 xi(eta)^2 Q(A)$.

== Why only one moving site matters
On each step until the stop, let $x_j$ be the increment of the moving diagonal at index $j$, $a_j$ the product of the two fixed diagonals there, and $l$ the increment of $Z$. The increment of $q_j-Z$ is $y_j=a_j x_j-l$. The parent is inside the interval, so $a_j>=1/4$. Since the traces are fixed, $sum_j x_j=0$. Thus
$
 1/4 sum_j x_j^2 <= sum_j a_j x_j^2 = sum_j x_j y_j,
 quad sum_j x_j^2<=16 sum_j y_j^2 .
$
The last step is Cauchy–Schwarz. Sum over steps and take expectations. For a martingale the cross term between its current value and its next increment has mean zero. Applied to the stopped martingales, initially centered, this gives $U<=16V'$.

Fix $eta$ still smaller if necessary so $d^7 xi(eta)^2<=1/128$. Absorbing the term involving $Q(A)$ proves $U<=32C_eta epsilon$ and $Q(A union N)=O(epsilon)$. On the other leaves $Z$ has a uniform positive lower bound and each $q_j-1$ is bounded by a constant times the sum of the diagonal deviations. The good-leaf estimates of S5 now give the conclusion of Theorem 2. All quantities there are bounded on the exceptional set. The distance is to the compact set of tuples of symmetry effects with the sum of squared Frobenius norms as squared distance.

#sub[*Use of uniformity.* The conditional comparison of S3 only has to make a fixed absorption possible. Its small exponent, which may depend poorly on the dimension, does not enter the final error exponent.]

#pagebreak()
#label[LOCAL MARTINGALES]
= S6. Detecting four exits with local affine functionals
We now specialize again to the twelve-dimensional example. Constants denoted by $C$ may change between lines. Use $Y_i=U_i^dagger H_i U_i$ as in Theorem 2. The unitary symmetries of $Delta$ are common permutations followed by diagonal phases with product one at each index. This follows also from S4 with zero error, or #arc("2007.06256")[Neven et al., Lemma 3].

== Fixing the permutation
Set $ell_C(X)=tr(C_0(C_0-X))$. It vanishes on the initial effect. On a symmetry tuple
$
 ell_C(Y_C)=1/2 norm(C_0-Y_C)_fro^2.
$
The row sums of entrywise magnitudes of $C_0$ are distinct. For $r_i=(i+1)/13$ the difference for $i,j$ is $(r_i-r_j)sum_(k!=i,j) r_k$. Thus a nonidentity permutation costs a fixed positive amount by finiteness and compactness. When the permutation is identity all C phases are within $O(sqrt(ell_C))$ of the phase at index zero, since no off-diagonal entry is zero.

== The two moving sites
For each of A and B take $P$ the projector in a triple onto the orthogonal complement of $Span{v(0),v(c)}$ for that site. Let $X[b]$ be the principal submatrix for triple $b$. Use
$
 ell_i(X)=sum_b tr(P (X[b]-I_3/2)).
$
The initial value is zero. At _every_ symmetry tuple it is nonnegative, even before fixing the permutation, since $H_i>= I/2$. With the permutation fixed to identity the contribution of a triple is $norm(P w)^2/2$, with $w$ its phase vector of unit-modulus entries.

Suppose $eta=norm(P w)$ is small. Write $w=a v(0)+b v(c)+P w$ with bounded $a,b$. The three squared moduli of the first two terms together are $1+O(eta)$. Expanding gives a linear system on frequencies $1,omega^c,omega^(-c)$, which are distinct. The inverse three-by-three Vandermonde matrix gives $abs(a b)=O(eta)$ and $abs(a)^2+abs(b)^2=1+O(eta)$. Thus $w$ lies within $O(eta)$ of a unit scalar times one of the listed vectors.

== Closing the cycle
Write $S=sum_i ell_i(Y_i)$. For small enough $S$ the common permutation is identity. After the nearest choice in each block, the phase ratios along the six edges satisfy the formulas of S1 up to $O(sqrt(S))$. Indeed the actual ratios at B are the conjugates of those at A up to this error, by the product condition and the estimate at C. Multiplying around the cycle makes the prescribed fifth root within $O(sqrt(S))$ of one. A fixed gap between distinct fifth roots forces exact equality. Thus the chosen bits give an exit. The affine readings differ from it by $O(sqrt(S))$. For larger $S$ the same bound follows by compactness.

This proves the squared-distance estimate on page 3. On actual leaves take $W=C sum_i norm(X_i-Y_i)_fro$ with sufficiently large fixed $C$. The functionals and squared distance are Lipschitz on the compact box. This proves both pointwise estimates there and $EE W^2=O(epsilon)$ by Theorem 2. We may use $ell_(i,t)^-<=EE[W mid cal(F)_t]$ at every prefix by conditional Jensen.

#pagebreak()
#label[CHANGING THE PROBABILITIES]
= S7. Favoring the paths that still need work
From now on $EE$ and all conditional means use $Q$. At time $t$ define
$
 delta_t=1/200 (24/25)^(n-t), quad beta(s)=max(0,min(1,s,3-s)).
$
For A use coordinates $(s,y')=(x,y)$ and for B use $(s,y')=(y,3-x)$. Call a point valid if for _both_ orientations
$
 s<1-delta_t => abs(y'-1)<=delta_t, quad
 s>2+delta_t => abs(y'-2)<=delta_t .
$
At a first invalid point freeze the density process introduced below. The other processes continue as before. The initial point is valid. At an invalid point, one of the four functions
$
 (1-s)^+ abs(y'-1), quad (s-2)^+ abs(y'-2)
$
in the two orientations exceeds $delta_t^2$. Each is separately convex, Lipschitz on the fixed box, and zero on the exits. Its square is separately convex as well. Thus at the first invalid prefix
$
 EE[D_n^2 mid cal(F)_t]>= c delta_t^4
$
for a constant $c>0$. Indeed each single-site step preserves the other coordinate and is a mean split in the moving one.

== The density
For a site with these coordinates set
$
 h(s,y')=cases(s^+ & abs(y'-1)<=1/8, (3-s)^+ & abs(y'-2)<=1/8, 1 & "otherwise").
$
At a valid point
$
 beta(s)<=h(s,y')<=(2+4delta_t) beta(s).
$
In the first band $s<=2+delta_t$ and $(2+delta_t)/(1-delta_t)<=2+4delta_t$. The second band is reflected. Else $s$ is between $1-delta_t$ and $2+delta_t$. If $beta(s)<1/2$, then $h=beta(s)$, the other site's score is identically one for its next move and its $beta$ is at least $1/2$. Call this a deep arm.

Start with $L_0=1$. At an active A or B step let $h'$ be the child's score for this same speaker, even if the child is invalid. Use
$
 M=h'/EE[h' mid cal(F)_t], quad L_(t+1)=L_t M .
$
The denominator is at least the current score by convexity in $s$. On positive-density unfrozen paths both $beta$ values are positive inductively by the comparison above. Use $M=1$ at C, on frozen paths and on zero-density paths. This defines a nonnegative martingale of mean one. In these sections $M$ denotes only the density multiplier.

== A uniform upper bound
Write $beta_(i,t)$ for the respective readings and use one at C. On and after the first invalid prefix reset all three to one. Put $B_t=beta_(A,t) beta_(B,t)$. On paths valid through the next step we have $M <= (2+4delta_(t+1)) B_(t+1)/B_t$ whenever $L_t>0$. At a first invalid transition the numerator score is bounded by a fixed $K>=3$ by compactness, so the same bound holds with $K$ replacing the first factor. This can happen only once. Since $sum_t delta_t<=1/8$, multiplying the inequalities gives $L_t<=C 2^t B_t<=C 2^t$.

#pagebreak()
#label[REMEMBERING THE LAST SPEAKER]
= S8. Controlling the contribution of each laboratory
Fix a site $i$ and abbreviate $ell_t=ell_(i,t)$, $b_t=beta_(i,t)$, $X'_t=L_t/b_t$, with zero for the latter when $L_t=0$. The process $L_t$ is a density. The division defining $X'_t$ compensates for a small score on entry to a deep arm.

== One previous speaker is enough
On a positive-density path that has stayed valid, use a weight $z_t$ for this site. At C it is always one while valid. At A or B take $z_t=sqrt(2)/h_i$ if the last speaker was $i$, and $z_t=1/b_t$ otherwise, including initially. After a first invalid prefix, starting there, use $z_t=1/K$ for every site. Set it to $1/K$ also on zero-density paths. Then $z_t>=1/K$ and $L_t z_t<=sqrt(2) X'_t$. With $g_t=sqrt(2)(1+2delta_t)$ the one-step inequalities on a positive-density parent are
$
 M z_(t+1)<= g_t z_t quad ("site " i " acts"), quad
 z_(t+1)<=g_t z_t quad ("any other site acts").
$
For an active step at $i$ the next weight cancels the child's score. If that child is invalid use $h'<=K$. Either way $M z_(t+1)<=sqrt(2)/h_i<=g_t z_t$ at a valid A or B parent. When a different site acts, a valid child's weight for $i$ is $1/b_t$. If $i$ acted last, the bound follows from $h_i<=(2+4delta_t)b_t$. The C and frozen cases are immediate.

Put $Y_t=EE[L_t z_t ell_t^+]$. When another site acts, $ell_t$ stays fixed and $EE[M mid cal(F)_t]=1$. On $i$'s own step use
$
 EE[ell_(t+1)^+ mid cal(F)_t]<=ell_t^+ + EE[W mid cal(F)_t]
$
by S6 and the martingale identity. Thus $Y_(t+1)<=g_t(Y_t+sqrt(2)EE[X'_t W])$. Iterating from zero, using $product_t (1+2delta_t)<=2$, gives
$
 EE[L_m ell_m^+]<= C 2^(m/2) EE[W sum_(t<m) 2^(-t/2) X'_t].
$

== Why the second moment is linear after summation
Always $X'_(t+1)<=X'_t$ or $X'_(t+1)<=2L_(t+1)$. Only $b_(t+1)<1/2$ needs explanation. For a step at $i$ the numerator score is then $b_(t+1)$ and the denominator is at least $b_t$. For a step elsewhere, $b_t$ was already this small and the multiplier is one.

Since $EE L_t^2<=C 2^t$, squaring the dichotomy and summing gives $EE (X'_t)^2<=C 2^t$. For $u>=t$ we have $X'_u<=X'_t+2 sum_(j=t+1)^u L_j$. For each such $j$, $EE[X'_t L_j]=EE[X'_t L_t]<=EE[(X'_t)^2]$. These give the cross estimate on page 4. After normalization, each pair costs at most $C(1+u-t)2^(-(u-t)/2)$. Sum by differences to obtain
$
 EE[(sum_(t<m) 2^(-t/2) X'_t)^2]<=C m .
$
Apply Cauchy–Schwarz, with $EE W^2<=C epsilon$. S6 now gives $EE[L_m D_n^2]<=C sqrt((m+1) 2^m epsilon)$, using $EE[L_m ell_(i,n)] = EE[L_m ell_(i,m)]$ and $EE[L_m W]<=C sqrt(2^m epsilon)$.

#pagebreak()
#label[COMPLETING THE CONVERSE]
= S9. Covering the entire tilted probability mass
Let $tilde(Q)$ have density $L_n$ with respect to $Q$. Its marginal at time $m$ has density $L_m$. By the charge in S7 and conditioning, the probability under $tilde(Q)$ of a first invalid point at $m$ is at most
$
 C delta_m^(-4) EE[L_m D_n^2].
$
For the remaining paths use the last time $m$ with both $beta$ readings at least $1/2$. Such a time exists since it includes time zero among the candidates. Let $b$ be the smaller final reading. On a valid path of positive density,
$
 L_n<=2 L_m b, quad b<= D_n.
$
The second inequality holds since each exit has one coordinate either 0 or 3. For the first inequality the case $m=n$ is immediate. If $m<n$, one reading falls below $1/2$ at $m+1$ and stays below it through $n$. Indeed the other reading must be at least $1/2$ by S7, and changing which site is below would need a simultaneous change or a return to the central region. For this site each subsequent step, including the transition out of the central region, satisfies $X'_(t+1)<=X'_t$ by the proof in S8. Thus $L_n/b<=2L_m$.

On these paths with $b<=delta_m$ the tilted mass is at most $2delta_m EE L_m=2delta_m$. On those with $b>delta_m$ it is at most $2delta_m^(-2) EE[L_m D_n^2]$. This use of a last visit is pointwise. We have not conditioned on it as a stopping time.

== Summation over all possible times
The preceding events cover the tilted law up to null sets. Put $U=sqrt((n+1) 2^n epsilon)$ and write $k=n-m$. S8 bounds $EE[L_m D_n^2]$ by $C 2^(-k/2) U$. Moreover
$
 2^(-k/2) delta_m^(-4)<= 200^4 (9/10)^k ,
$
since $1/sqrt(2)<=3/4$ and $(3/4)(25/24)^4<9/10$. Hence
$
 1 <= sum_(m=0)^n 2delta_m+C U sum_(k=0)^n (9/10)^k <= 1/4+C' U.
$
The constants are finite and independent of the tree. This proves $epsilon>=c 2^(-n)/(n+1)$ for some $c>0$. Substitution of $n=r+3$ and monotonicity in $r$ give the claimed order including even deadlines.

== Inverting the estimate
If $b=log_2(1/epsilon)$, a necessary condition is $r+log_2(r+1)>=b-O(1)$, and $r+log_2(r+1)>=b+O(1)$ with a suitable positive constant is sufficient by the explicit protocol. Substituting $r=b-log_2 b+a$ for fixed $a$ gives $r+log_2(r+1)=b+a+o(1)$. Rounding costs at most one additional broadcast. This proves the second part of Theorem 1 without needing attainment of the defining suprema.

#sub[*Role of the input pair.* The argument through S5 only requires the two unit-diagonal filtered GHZ vectors. The restrictions that give the four exits and the two alternating directions are specific to this example. The law $2^(-r)/r$ is not asserted for all multipartite conversions.]

#pagebreak()
#label[CONTEXT AND REPRODUCTION]
= S10. What has been checked
== Relation to other work
#arc("1911.00004")[Hebenstreit et al., Fig. 1] motivate the question of finite versus infinite rounds for fully entangled pure states. #arc("1610.01998")[Chitambar and Hsieh] exhibit communication hierarchies with mixed inputs. #arc("2204.00781")[Liu, George and Chitambar] obtain tight round bounds in random-party distillation. #arc("2307.05192")[Gunn et al.] analyze several notions of approximate conversion. Our error is one minus the expectation of a single specified pure-state projector in the delivered output. Every outcome counts, including those on which the target cannot be made exactly.

The states and the optimal exact stopping tail come from #oldpaper. Its logarithmic-order approximation bound leaves both the leading rate and any correction undetermined. The proposed additions here are the finite phase mixtures, stability in mean square under the reference experiment and a converse tight up to a constant factor in infidelity. The source, target and phase orbit are fixed while the protocol changes with the deadline. The comparisons in our #source("paper/priority.md")[literature notes] are prompts for independent comparison. We do not claim priority.

== Running the checks
From the repository root use Python 3.10 or later. The first command uses the standard library only. The next three require NumPy.
#block(width:100%,inset:8pt,fill:soft)[
  #set text(size:9.8pt)
  ```sh
  python verification/deadline_exact.py --full
  python deadline.py --pairs 8 --verify
  python deadline.py --pairs 8 --export deadline-17.npz
  python paper/accuracy_figures.py
  ```
]
The #source("verification/deadline_exact.py")[exact check] traverses 19,488 records over $m=1,dots,64$, including 6,240 imperfect exits. It checks 8,512 local mean splits, all 36 distinct phase corrections in the fifth-root ring and the derivative constant. The #source("deadline.py")[numerical replay] applies all operations to the 1,728-component vector. Across 5,136 records for $m=1,dots,32$ the largest norm discrepancy in the checks was below $10^(-13)$. Infidelity is measured by squared orthogonal residuals to avoid subtracting nearly equal numbers. These are ideal matrix calculations.

== Executable archive
The compressed file contains two complex state vectors with axes A, B, C, the pair count and a tree. Start at the last node. Node $i$ has local operations indexed by the half-open slice from #raw("offset[i]") to #raw("offset[i+1]"). Run #raw("kraus") there at #raw("speaker[i]") (A is zero and B is one). The #raw("probability") entries are conditional on the given source. Follow #raw("next") for that outcome. At $-1$ apply the corresponding row of #raw("phase_A") as a diagonal at A and its conjugate at B. C is idle.

== Proof scope
#source("formal/Spread.lean")[Spread] checks the allocation calculation. #source("formal/DiagonalControl.lean")[DiagonalControl] proves the increment inequality and sums the stopped energies assuming orthogonality. #source("formal/TiltGeometry.lean")[TiltGeometry], #source("formal/TiltFlow.lean")[TiltFlow], #source("formal/TiltEnergy.lean")[TiltEnergy] and #source("formal/DeadlineSum.lean")[DeadlineSum] address the geometry, compensation, covariance sum and final aggregation with their stated assumptions. The quantum reduction, stopping hypotheses and assembly of the tree argument remain written proofs. Tests and partial formal checks do not constitute independent review.
