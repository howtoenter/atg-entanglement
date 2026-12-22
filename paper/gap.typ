#import "style.typ": *
#let title = "A sharp five-T threshold for distributed stabilizer conversion"
#set document(title: title, date: datetime(year: 2026, month: 12, day: 22))
#set page(paper: "a4", margin: (x: 18mm, top: 19mm, bottom: 19mm),
  header: context [
    #set text(size: 8.6pt, fill: gray)
    #if counter(page).get().first() == 1 [#label[QUANTUM INFORMATION]] else [#title]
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
#let refz = "https://www.alphaxiv.org/abs/2612.operationally-distinct-perfect-tensors"
#let arc(id, body) = link("https://arxiv.org/abs/"+id,body)
#let Span = math.op("span")
#let op = math.op("op")
#let tensor = $⊗$
#let Vect = math.op("vec")
#let LS = smallcaps[lscc]
#let Tstate = $|T⟩$
#let sep = smallcaps[sep]
#let locc = smallcaps[locc]
#let Ref = math.op("ref")
#let Ket = math.op("vec")
#let wide(body) = columns(2,gutter:16pt,body)
#let sub(body) = block(above:8pt, below:7pt, inset:(x:10pt,y:8pt),fill:soft, width:100%)[
  #set text(size:10.8pt)
  #body]
#let smalltab(body) = block(above:6pt, below:7pt)[
  #set text(size:10.7pt)
  #set table(inset:(x:4.5pt,y:4.5pt))
  #body]

#align(center,text(size:18.3pt,weight:"bold",title))
#block(width:100%, inset:(y:7pt), above: 9pt, below: 7pt,
  stroke:(top:.65pt+teal,bottom:.65pt+teal))[
  #set text(size:10.9pt)
  How much magic can first improve a conversion between pure stabilizer states? Four extra qubits in arbitrary local states cannot help, even if one keeps only selected outcomes. Five standard $T$ states can help even when one must always deliver. We bound the gain and its probability for all qubit networks. For an eight-qubit input we determine the entire tradeoff, allowing adaptive measurements, feedback and a choice of where to spend the five states. The maximum squared fidelity rises from $1/2$ to $0.660189$ at acceptance $0.323223$, or to $0.506797$ at unit acceptance. The same five-state threshold governs every improvable member of an infinite family of Bell-link requests. In prime dimension, relaxing the stabilizer restriction at any two laboratories alone can never help.
]
#image("figures/five-gain.svg", width:100%,alt:"A four-laboratory conversion and the exact curve of conditional fidelity at each acceptance probability.")
#cap[*Figure 1.* (a) A controlled sign joins two Bell pairs to form $P$. Two more pairs end at $D$. Small numbers give one local $T$ allocation. (b) Each dot has a circuit. Mixing adjacent protocols linearly interpolates $p F$, giving the curved segments for $F$. The general bound is attained through $p=0.573223$ and continues as the dashed line.]

#wide[
= When does a network need magic?
In a four-laboratory network, $A$ and $B$ want two Bell pairs, $C$ and $D$ one more. A fully stabilizer protocol can deliver two and replace the third by a product. Can a small amount of magic raise the overlap with the complete request?

This question separates two issues. The stabilizer description makes many protocols efficiently simulable. It need not make those protocols optimal. #arc("2608.18440")[Li et al.] show a striking separation for asymptotic bipartite distillation of mixed states. #arc("2608.24299")[Yuan et al.] treat distributed entanglement and magic as joint resources. Here we ask how much magic can first change a _pure-state_ fidelity, on even one measurement record.

Why is this hard to infer from individual cuts? The input has sufficient Schmidt rank across every bipartition for the exact target. The obstruction lies in choosing the local maps simultaneously. Relaxing the restrictions at one or even two laboratories cannot remove it.

#colbreak()
= Operational convention
There is no additional shared quantum resource. Each laboratory can jointly process all its ports. The baseline allows local Clifford gates, local stabilizer ancillas, Pauli measurements, discards and adaptive classical communication (#LS). Let $F_0$ be the best deterministic squared fidelity in this class.

For a protocol with an acceptance flag, write $p$ for its probability and $F$ for the target projector expectation on accepted outputs. Random rejection can reduce $p$ at fixed $F$. All resource counts are worst-case counts along a record. A free classical choice of locations or of the final corrections is allowed.

== The size of the effect
For Fig. 1 the largest increase is 16.02 percentage points. Requiring delivery on every attempt leaves just 0.68 points. A protocol using arbitrary rotations gives $F=0.598076$ without discarding any outcomes.

Recovering poor outcomes matters even in an ideal circuit. At five $T$ states the circuit giving the best selected output and the one giving the best average use different filters.
]

#pagebreak()
#label[MAIN RESULTS]
= The first improvement and how often it can occur
#frame[
*Theorem 1.* For any distributed conversion between pure qubit stabilizer states, up to four extra qubits in arbitrary states local to their laboratories give $F<=F_0$ whenever $p>0$. Within each laboratory the extra state may be entangled. For at most five copies of $|T⟩=(|0⟩+e^(upright(i) pi/4)|1⟩)/sqrt(2)$,
$
  p F <= F_0 min(g p, p+delta), quad
  g=(5+3 sqrt(2))/7 , quad delta=(sqrt(2)-1)/4 .
$
The terms meet at $p_★=(4-sqrt(2))/8$. The network of Fig. 1 attains this bound for $0<p<=(6-sqrt(2))/8$. In every prime dimension even two laboratories with arbitrary local maps, with all remaining local maps stabilizer, give $F<=F_0$.
]

#wide[
The $T$ bound applies to Clifford circuits with up to five $T$ or $T^dagger$ gates by injection. The resource count refers to magic supplied in addition to the network. A local filter performed by another means need not have a small $T$ count. The four-qubit result allows classical mixtures of local resource preparations. Shared entangled auxiliaries are outside the model.

== A reduction independent of network size
Refine the classical record until a single pure map remains. Leave just the resource qubits open. The circuit now contracts to a linear map $M$ with stabilizer Choi vector, mapping the open inputs into the requested outputs. Its nonzero singular values coincide. Let $S$ denote the input code checks, $P_S$ their projector. Pulling the target back through $M^dagger$ gives zero or a stabilizer ray $t$ in the code. For resource vector $u$, the squared fidelity is
$
  eta abs(⟨t|u⟩)^2 / norm(P_S u)^2 ,
$
where $eta$ is the target weight in the image. This reduction also works if the open inputs are entire local Choi vectors.

A nonzero stabilizer record can always be forced on the known stabilizer input. For a random Pauli measurement, a stabilizer of the preceding state sends the observed branch to the wanted branch. Its factors are local Paulis. Thus a conditional stabilizer improvement would already be deterministic.

In particular $F_0$ is a power of $1/2$ for qubits. The step to five $T$ states permits an intermediate value between two consecutive powers, without requiring an entangled magic source.

#colbreak()
== Two complementary bounds
For two open laboratories put the input code in bipartite stabilizer form. It fixes local states, some Bell pairs and some equal classical labels. Each fixed Bell pair can increase the Schmidt rank of a projected product by one factor of the prime dimension. This rank bound is attainable by swapping Bell pairs and coherently copying the labels (S2).

With more laboratories, a pair of nested binary spaces suffices. Let $T_0$ specify the ray $t$ and $S subset.eq T_0$ the code. Intersections with local stabilizers give an attainable overlap $2^(-h)$. Schmidt ranks of the code projector across cuts give the upper bound $2^(-k)$. Both concern the ratio before multiplying by $eta$.

With four open qubits the bounds match except for two elementary conditional entanglement tests (S3). With five, we evaluate the remaining cases in $QQ(sqrt(2))$. Their possible gains above one form a list of four numbers. S4 gives the complete calculation.

== Why probability matters
The largest gain $g$ can occur on a sign choice of two commuting checks. Reversing one sign can rule out every gain on the sibling branch. Summing the allowed excess over the adaptive measurement tree gives the second term in Theorem 1 (S5). A bound on individual normalized records would miss this constraint.

#smalltab[
#table(columns:(1.6fr,1fr),align:(left,right),
  top([Extra local resources],[Bound on $F/F_0$]),
  [Four arbitrary qubits],[$1$],
  [Five $T$ states],[$1.320378$],
  [Five $T$, universal at $p=1$],[$1.103554$],
  [Any two active labs],[$1$],
)
]
#cap[Decimal bounds round up. In the last row only two laboratories may depart from #LS, with no restriction on the size of their local operations.]
]

#pagebreak()
#label[AN ATTAINING PROTOCOL]
= Three active laboratories and five phase gates
For bits $i,j,a,b$, take the normalized input and target
$
  |Psi⟩ = 1/4 sum_(i,j,a,b) (-1)^(i j) |i a⟩_A |i b⟩_B |j⟩_C |j a b⟩_D ,
  quad |Omega⟩ = |Phi_4⟩_(A B) |Phi_2⟩_(C D) .
$
Here $|Phi_m⟩=sum_(x=0)^(m-1) |x x⟩/sqrt(m)$. The bit $j$ controls a phase that must disappear from the $A B$ registers without measuring either shared letter. The two stock indices $a,b$ are available together at $D$.

#wide[
#result[Theorem 2][For these states, $F_0=1/2$. Any refined local product map with $F>1/2$ has a nonstabilizer Choi vector at _each_ of $A,B,D$. Over arbitrary nonzero product maps the supremum is $3/4$. Five $T$ states attain $F=g/2$ at $p=p_★$, with no operation at $C$.]

== Filtering the stock coherently
Write $v=sqrt(2)-1$. Relative amplitudes of the local resource states are $(v,1)$ at $A$, and $(1,sqrt(2),1,0)$ at both $B,D$. The latter is a Clifford image of two $T$ states. Laboratory $A$ filters the parity $i xor a$ and $B$ filters the pair $i,b$. Each copies the relevant bits by controlled addition into its resource state and measures that state. Translations correct all eight outcomes.

At $D$ use $b$ to read the second resource bit first. Its outcome tells $D$ whether the two column states on the remaining qubit have interchanged. One conditional Hadamard restores the ordered columns. Now read the first bit with $a$, accepting outcome zero.

#colbreak()
== The surviving words
For fixed $j$, the magnitudes in binary order $i,a,b$ are proportional to
$
  (v,2v,1,0,1,0,v,0) .
$
The word $a b=11$ is absent. Using local Clifford phase gates, $D$ adds the exponent $j(1+a+b)$ and erases $a,b$ in the Fourier basis. The senders correct the signs, and $A$ flips $a$ when $i=0$. The three odd words $001,010,100$ now contribute to the target. The two other terms are orthogonal to it. Thus
$
  p=(2+6v^2)/(8(1+v^2))=p_★ ,
  quad F=(2+2v)^2/(4(2+6v^2)) .
$
This proves the claimed attainability. Without the conditional Hadamard, retaining just column outcome zero would halve the probability.

S6–S8 prove the remaining claims. S16 gives an equivalent implementation with two helpers. In particular, if a fraction $w$ of accepted records has all three required nonstabilizer maps, then $F<=1/2+w/4$. A gain on an average therefore witnesses simultaneous use on a positive fraction of records.
]

== Keeping some of the other outcomes
#result[Theorem 2b. Exact tradeoff][With up to five $T$ states, the upper boundary in $(p,p F)$ consists of the segments from $(0,0)$ through the following vertices in order. Write $t=sqrt(2)$.]
#smalltab[
#table(columns:(1.1fr,1.2fr,.9fr,1.45fr),align:center,
  top([Acceptance $p$],[Joint score $p F$],[$F$ rounded],[Circuit]),
  [$(4-t)/8$],[$(2+t)/16$],[0.660189],[#source("circuits/five_grid.qasm")[five_grid]],
  [$(6-t)/8$],[$(4+t)/16$],[0.590326],[#source("circuits/five_reuse.qasm")[five_reuse]],
  [$(30-t)/32$],[$9(2+t)/64$],[0.537469],[#source("circuits/five_split.qasm")[five_split]],
  [$1$],[$19(2+t)/128$],[0.506797],[#source("circuits/five_all.qasm")[five_all]])
]
#cap[The second circuit recovers probability $1/4$ at $F=1/2$. The third isolates a rare record of fidelity $1/4$. See S17 for the operations.]

Theorem 1 gives the first two segments. For the other two, S18–S22 prove
$
  p F <= min( (4t-3)/6 p+(19-12t)/24, quad p/4+(6+19t)/128 ) .
$
The key is that a record beating $1/2$ restricts what can be done with the opposite measurement outcome. The improving record fixes five local readouts up to changes of basis. We bound how much entanglement can still be recovered from the state on the opposite branch, including protocols that change course there.

#pagebreak()
#label[IMPLICATIONS AND LIMITS]
= How a laboratory could distinguish the budgets
#wide[
A compressed five-$T$ circuit uses eight delivered qubits and two local helpers on a $3 times 4$ grid. It has fourteen nearest-neighbor two-qubit gates, seven in source preparation and seven within the laboratories. It reads four flags. The processor commits to acceptance and the six output qubits before the verifier chooses any setting.

== A readout with no joint measurements
Choose $X,Y,Z$ independently and uniformly for each target Bell pair, measuring both ends in the chosen basis. Opposite signs pass in $Y$, equal signs in $X,Z$. For zero through three failed checks, pass the entire trial with probabilities $1,0,1/2,1/4$, respectively. The mean is $(1+2F)/3$, even for correlated errors across pairs.

Thus the four-resource-qubit ceiling is $2/3$. Five $T$ states give $(4+sqrt(2))/7=0.773459$ at the optimum. For example, predeclare at most 1,100 attempts and take the first 300 ready outputs. With $0.01$ extra allowance on the mean and 1% significance, require at least 223 passes. Failure to acquire enough outputs fails the test. Ideal independent runs give power $0.9043$. These are design calculations. No device data enter this work.

== Trust assumptions
The verifier must control the readout and enforce laboratory isolation. With an untrusted input on the prescribed ports, a private stabilizer twirl reduces it to a mixture of Pauli translates. The argument assumes no leakage of the private choices and no additional quantum access to the processor. S16 gives the placement, trust assumptions and noise sensitivity.

#colbreak()
== More than five T gates
An unrestricted rotation protocol delivers $F=3sqrt(3)/2-2=0.598076$ on every run, exceeding the five-$T$ optimum of $0.506797$. The protocol is optimal for the order of operations $A B -> C D -> A B$, allowing arbitrary separable instruments within each stage. For general separable operations we obtain
$
   0.6264445 < F_"SEP"^* < 0.6294096 .
$
Whether classical interaction alone can reach even the lower endpoint is open. With heralding, a continuous family instead approaches the unrestricted conditional bound $3/4$. S9–S12 give the bounds and protocols.

== Beyond a single network
The same eight-qubit example resolves a rounding obstruction for the entire family $P^n, (A D)^a, (B D)^b$ with requests on $A B,C D$. In prime dimension $d$, the optimal stabilizer fidelity is $d^(-ceil(L))$ for an explicit half-integral loss $L$. For qubits, deterministic improvement is possible exactly when $L$ is half-integral but nonintegral. Each such instance needs and admits five $T$ states, independently of the inventory size (S13–S15, S17).

== Relation to earlier separations
#arc("0709.1266")[The failure of LU–LC] concerns exact local unitary equivalence. Here each laboratory can measure, condition, discard and broadcast. Even the best fully stabilizer approximation can be strictly suboptimal. #arc("1904.01124")[Magic-state lower bounds] for circuit synthesis address a different task. Our observable is a projector on a stabilizer target, and the conversion has a matching small example.

These features suggest two tests of generality. Can one determine the full cost curve at six or more $T$ states? Can one characterize when the first non-Clifford advantage also changes a rate? Neither follows from the five-state calculation.
]

#sub[*Evidence.* Two exact calculations agree on the universal bound. The network-specific proof also uses a finite recursion and integer matrix tests. Lean checks selected proof steps. All methods have the same origin. All text, arguments and software were produced by OpenAI Codex (GPT-6). This is an AI-generated draft for review, with no human validation, peer review, journal submission or assertion of established priority. #source("paper/priority.md")[Literature comparison] · #link(repo)[Code and reproducibility materials].]

#pagebreak()
#set text(size:11.85pt)
#set par(leading:.64em, spacing:.87em)
#show heading.where(level: 2): it => block(above:10pt, below:4pt, sticky:true)[
  #text(size:12.3pt, weight:"bold", fill:ink, it.body)]
#label[SUPPLEMENTARY MATERIAL]
= S1. From a network to a pair of stabilizer spaces
== Conventions and scope
Each party has finite-dimensional registers at fixed ports. Unless specified otherwise, a protocol uses finite local circuits and a classical transcript, with arbitrary communication and shared classical randomness. Initial extra registers are local. Any resource beyond the given state must be charged. A private reference that cannot be operated on is outside the optimization. We compare with the optimum that has the same input and target sites and gives all those sites access to local stabilizer circuits.

In the prime-dimensional statements all registers consist of qudits of one prime dimension $d$. Use the shift $X$ and the phase $Z$ with $Z |x⟩=exp(2 pi upright(i) x/d)|x⟩$. Modulo phases, Pauli labels form a symplectic space over $FF_d$. A rank-$r$ stabilizer group on $n$ qudits specifies $r$ independent commuting checks and a consistent choice of eigenvalues. Call its label space $S$. Write $P_S$ for the projector, retaining the eigenvalues in this notation. Its dimension is $d^(n-r)$, by averaging over the checks and taking a trace. A ray corresponds to $r=n$. For Pauli labels and Clifford changes of basis see #arc("quant-ph/0408190")[Hostens, Dehaene and De Moor].

Tracing a stabilizer projector over a set of sites removes all terms with nonidentity restriction there. The reduction is therefore proportional to a stabilizer projector. In particular, a pure stabilizer state has a flat Schmidt spectrum on every cut. The squared overlap of two stabilizer rays is zero if their eigenvalues disagree on the intersection. Otherwise it is $d^(dim(S_1 inter S_2)-n)$ by the same trace computation.

== Refinement and contraction
Record all local Kraus labels. For free protocols this can include computational measurements on locally discarded garbage, with the outcomes ignored by subsequent decisions. A fine record then has one pure map at each laboratory. With arbitrary extra states we may first condition on a product pure-state decomposition. The conclusions pass to mixtures by adding unnormalized scores. If an input is adaptively requested from a local supply, its location and the selected preparation may be fixed on the record under discussion.

Leave open $n$ input qudits representing the extra local states, and supply the original stabilizer source to the rest of the circuit. This gives a linear map $M$ to all output sites. Its Choi vector, obtained by inserting half Bell pairs in those $n$ slots, is zero or proportional to a pure stabilizer state. This follows by successively applying Clifford gates and the specified Pauli eigenprojections. Pauli measurements preserve pure stabilizer states on each nonzero outcome by replacing an anticommuting generator, or more generally one with nonzero symplectic pairing.

#sub[*The same contraction for entire laboratories.* Leave a normalized vectorization of each unrestricted local Kraus map as an open slot. Joining its input wires to the source by Bell bras gives the action of the original map up to a common scalar. The wires are grouped by laboratory. This allows arbitrary maps, even when the number of free parameters is large.]

#pagebreak()
== The two projectors
For a nonzero $M$ the two Choi reductions give
$
  M^dagger M=lambda P_S , quad M M^dagger=lambda Pi , quad lambda>0 .
$
The transpose on the Choi input is immaterial since complex conjugation preserves the stabilizer class. The common positive factor follows from the singular value decomposition. Let $phi$ be the unit target and $eta=norm(Pi phi)^2$. If $eta=0$ the branch contributes nothing. Otherwise applying $M^dagger$ to $phi$ is another stabilizer contraction. The vector
$
  t=M^dagger phi / sqrt(lambda eta)
$
is a unit stabilizer state in the range of $P_S$. Write $T_0$ for its signed checks, with $S subset.eq T_0$. A local product $u$ with positive record probability gives
$
  F_"record"=eta f , quad f=abs(⟨t|u⟩)^2 / ⟨u|P_S|u⟩ .
$
For qubits the symbols $T$ for a phase gate and $T_0$ for a label space have distinct meanings. The choice of phase for the normalized vector $t$ does not matter.

== Determinizing a record
Take any product of local stabilizer vectors for $u$. For an open Choi vector use a local preparation and a postselected Bell measurement. An arbitrary nonzero record can now be read as a single predetermined list of stabilizer preparations, gates and Pauli measurements. At each measurement, the preceding state is a known pure stabilizer state. Either the required result is certain or the measured Pauli pairs nontrivially with a stabilizer generator. A power of that generator maps the observed result to the required result on the state, up to phase. The power can be chosen for every result since $d$ is prime. Its tensor factors are local Paulis, so communicating the result suffices.

Iterating this argument reproduces the selected output deterministically, even when the original branch depended on classical feedback. It does not implement the selected Kraus operator on unknown inputs. In particular, for fixed input and target we have
$
  F_0 >= eta max_(u " local stabilizer") f .
$
Only nonzero projections are included. The same argument without open slots shows that the best conditional stabilizer fidelity is deterministic. There are finitely many stabilizer rays on the output, and a computational basis vector has nonzero overlap for some choice of string. Thus $F_0$ is a positive integral power of $1/d$, allowing exponent zero.

== Coarse outputs and limits
For accepted records $l$ let $p_l$ be their probabilities. The numerator used throughout is $p F=sum_l p_l F_l$, since the tested target projector is fixed. Conditional bounds therefore hold after forgetting labels or retaining any chosen subset. Bounds on $p F$ and $p$ pass to limits of the stated protocols with bounded resources. A postselection claim about $F$ alone always requires $p>0$.

#pagebreak()
= S2. Two unrestricted laboratories
#result[Bipartite projection lemma][Let $P_S$ be a prime-dimensional stabilizer code projector on two laboratories and $t$ a stabilizer ray in its range. Among product inputs the maximal normalized projection fidelity $f$ in S1 is attained by a product of stabilizer states.]

== Reducing the code
Restrict the symplectic pairing of check labels to the first laboratory. Its negative is the pairing on the other. Choose a symplectic basis on the nondegenerate part and a basis of the radical. The paired vectors give, after local symplectic changes of coordinates, the $X X$ and $Z Z^(-1)$ checks of $r$ Bell pairs. Indeed their restrictions realize symplectic bases with opposite pairings, extendible to local symplectic bases. Orthogonality of the remaining labels removes their support on these pairs.

The radical restricts to commuting labels at both laboratories. Put each local image into $Z$ coordinates. Separate the labels supported wholly on either side. After removing these fixed local coordinates, both projections of the remaining label space are injective. Choose the image basis on one side and its paired negative on the other. This gives $s$ equalities of computational letters. Local Paulis set all required eigenvalues to one. Such coordinate changes lift to Cliffords. This is the check-space decomposition behind bipartite stabilizer codes, compare #arc("0912.2150")[Wilde and Fattal].

We can drop the fixed local states and the $r$ fixed Bell factors from the description of $t$. Write what remains as
$
 sum_x c_x |x⟩|x⟩ |t_x⟩ , quad x in FF_d^s .
$
For each nonzero label amplitude the vector $t_x$ is normalized and stabilizer. Measuring the equal registers is a Pauli measurement. The possible labels form an affine space, have a uniform distribution there, and all $t_x$ differ by products of local Paulis and phases. A constructive justification follows on the next page.

== Conditional rank
Project an arbitrary product input on the code. At fixed $x$ the free registers are a sum of at most $d^r$ simple tensors, one per Bell contraction string. Suppose $t_x$ has Schmidt rank $d^h$, independent of $x$. If a unit vector has rank at most $R$, its squared overlap with a flat Schmidt vector of rank $D$ is at most $min(1,R/D)$. Project the first factor onto its left support and take the trace against the flat reduction to see this.

Writing the projected input as a family of unnormalized slices $z_x$, we obtain
$
 abs(sum_x overline(c_x) ⟨t_x|z_x⟩)^2
 <= min(1,d^(r-h)) (sum_x abs(c_x) norm(z_x))^2
 <= min(1,d^(r-h)) sum_x norm(z_x)^2 .
$
This bound permits coherent superpositions of the shared labels. The following construction attains it simultaneously on all nonzero slices.

#pagebreak()
== Coherent preparation of the slices
Consider the translations on the first shared register induced by stabilizers of the remaining target. They form a linear space $V$, and they induce the same translations on the second copy. The orthogonal complement of $V$ consists precisely of those exponents $w$ for which $Z^w$ on the first shared register alone commutes with every stabilizer. By maximality, each is a signed stabilizer. Thus the allowed labels are contained in one coset $x_0+V$. One occupied label and translation invariance give the entire coset and uniform probabilities.

Choose a basis $v_1,dots,v_m$ of $V$ and stabilizers $g_j$ inducing its basis translations. Start with the slice at $x_0$. The product of $g_j^(l_j)$ in a fixed order generates the slice at $x=x_0+sum_j l_j v_j$, with the correct relative phase. This gives a coherent local prescription once the equal registers have been projected. To see it directly, write each $g_j$ on the shared registers in shift-then-phase Pauli coordinates. On the input to that step the labels are affine functions of the preceding $l$'s. The scalar phase is obtained by a local controlled power of that Pauli acting on a temporary copy of those affine labels. Uncompute the translated labels using the known affine shift. The Pauli on the free registers is a product across the parties and its powers can be controlled separately from their local copies of $l$.

All these controls are Clifford. For odd prime dimension use controlled shifts and bilinear phases with the linear or quadratic phases of the power. For qubits, a controlled tensor Pauli is a product of controlled $X$ and $Z$ gates with a possible phase gate on the control. The global scalar of a stabilizer generator can be assigned to one laboratory. In either case the controls are diagonal on the label registers and can be applied before equality projection.

== Making the best slice
A bipartite pure stabilizer state is locally Clifford equivalent to Bell pairs and local fixed states by the same reduction applied to a maximal check space. Replace $h-min(h,r)$ Bell pairs of $t_(x_0)$ by $|0 0⟩$ in those coordinates. The squared fidelity is $min(1,d^(r-h))$. Prepare the kept pairs by entangling each free endpoint locally with a corresponding Bell-check register, so that the code projection swaps them. Any surplus Bell checks receive local zero states. The contractions are nonzero. Undo the local changes for this slice.

At the first laboratory prepare the uniform affine labels and at the second a flat superposition of all labels. Use a local reversible affine extension to define $l$ on the entire second register. Apply the controls just described, then project on the equalities. The amplitudes on the common support are equal in magnitude. All slice overlaps have the same phase relative to the target, and normalization gives equality in the rank bound.

#sub[*Conclusion.* Open the two unrestricted Choi vectors and use the lemma, then S1. Nothing requires the two exceptional laboratories to be fixed across records. With a single unrestricted laboratory the second one can be trivial. The proof applies to product-map records with arbitrary other stabilizer Choi vectors.]

#pagebreak()
= S3. Four extra qubits cannot improve fidelity
Up to two laboratories are covered by S2. Otherwise, padding with local zeroes if needed, the only partitions are four singles or a pair and two singles. A resource at one laboratory can be a joint state of its local qubits. Think of the bits as open inputs to the linear map in S1, independent of where the target lives.

== Lower and upper certificates
Here $n$ is the number of open qubits. Work modulo signs for dimensions. For a product stabilizer with label space $L$, choose eigenvalues to agree with $t$ on $L inter T_0$. The choices extend by completing a basis, and a full choice still gives a product across the designated laboratories. The numerator of $f$ is $2^(dim(L inter T_0)-n)$, its denominator $2^(dim(L inter S)-r)$ with $r=dim S$. Incompatible eigenvalues cannot help. Thus the best projected stabilizer fidelity is $2^(-h)$, with
$
 h=n-r-max_L (dim(L inter T_0)-dim(L inter S)) .
$
For a union $J$ of laboratories let $U_J$ consist of labels of $U$ supported in $J$. The target has logarithmic Schmidt rank $abs(J)-dim(T_(0,J))$, counting qubits in $J$. The projector $P_S$ has operator Schmidt rank at most
$
 2^(r-dim S_J-dim S_(J^c)) .
$
Indeed group its Pauli expansion by cosets of the two local check subgroups. Each coset is a single product of local projectors multiplied by a representative Pauli and a scalar. Acting on a product this bounds the resulting Schmidt rank. Hence $f<=2^(-k)$ for
$
 k=max(0,max_J (abs(J)-dim T_(0,J)-r+dim S_J+dim S_(J^c))) .
$
In particular $0<=k<=h$. The calculation uses a rank bound on a _projector acting on the resources_, even when the original source has full rank on all relevant cuts.

== Reproducible census
List maximal isotropic four-planes in eight binary coordinates by reduced row echelon form. Each of the 2,295 choices has $1+15+35+15+1=67$ subspaces. Intersect with the $3^4=81$ singles choices or $15 dot 3^2=135$ product choices for the second partition. #source("verification/magic.py")[The integer implementation] checks the following counts and the structure of each exception, including all label positions.

#smalltab[
#table(columns:(1.6fr,1fr,1fr,1fr),align:(left,center,center,center),
 top([Partition],[Flags $S subset.eq T_0$],[$h=k$],[Exceptions]),
 [Four singles],[153,765],[153,603],[162],
 [Pair and two singles],[153,765],[152,955],[810])
]
#cap[All exceptions have $(r,h,k)=(1,1,0)$. Signs are covered by Pauli translations, which preserve the product partition. The calculations are over unsigned spaces.]

#pagebreak()
== Four singles, the repetition case
For every exception, the sole nonzero check is a product $P_1 P_2 P_3 P_4$ with all factors nonidentity. The ray checks contain every pair $P_i P_j$ and no individual $P_i$. Therefore in local coordinates, after translations, the ray is the balanced superposition of $0000$ and $1111$ with a phase and the projector is even parity.

For a product input let $u,v$ be the magnitudes at those two strings. The product of the magnitudes at every complementary pair of strings is $u v$. There are four such pairs of even parity. The projected norm squared is at least $u^2+v^2+6u v$ by arithmetic-geometric mean. The target numerator is at most $(u+v)^2/2$. Thus $f<=1/2$, as required.

== A pair and two singles, the conditional case
Call the laboratories $R,B,D$ with two qubits at $R$. In every exception the nonzero check is $a b c$ for nonidentity Pauli factors at all three sites. The labels in $T_0$ supported wholly on $R$ are exactly $0,a$. The code verifies this equality directly for all 810 cases. Thus the target has a fixed $a$ eigenvalue and its reduced state at $R$ is half the projector onto that eigenspace. It has flat rank two across $R|B D$.

Put $a$ in the form $Z$ on one qubit at $R$ and rotate $b,c$ to $Z$. Only the sector of the fixed $a$ eigenvalue can contribute to the numerator. For a product resource, fixing $a$ leaves the remaining qubit at $R$ independent of the two singles, even after projection on their joint parity. This is a product across $R|B D$ in the sector. The squared overlap is at most $1/2$ by the flat Schmidt spectrum. The unused sector can only increase the denominator. This proves Theorem 1 for arbitrary local resource states of total size four.

#sub[*Sharpness without postselection for arbitrary local states.* For a known comparison, take a five-cycle graph state as target with one qubit per laboratory, starting with no entanglement. A product of pure states with Bloch vector $(1,1,1)/sqrt(3)$ gives fidelity $(1+1/sqrt(3))/12>1/8$. The signed stabilizer sums at weights $0,3,4,5$ are $1,10,15,-6$. The best product stabilizer gives $1/8$ by the same intersection test with $S=0$. Compare #arc("0909.1603")[Chen on graph-state entanglement]. This illustrates a five-qubit threshold for arbitrary local states. The five-$T$ result below involves a different resource and a nontrivial entangled input.]

#pagebreak()
= S4. The exact five-state calculation
== Representatives and the comparison quantity
Set $n=5$, $u=|T⟩^(tensor 5)$. Keep the letters $S,T_0,r,h,k$ of S3. For the lower certificate use five separate single-qubit Pauli eigenstates, even if a laboratory receives two or more resource inputs. This choice only restricts the proposed baseline circuit. For the upper certificate cuts of the five resource slots are valid because $u$ is a product on those slots.

Define $G=2^h f$. Then $F_"record"<=G F_0$. The cases with $h=k$ have $G<=1$. We specify a small exhaustive calculation for the rest. The graph of a stabilizer state gives generators $X_i product_(j in N(i)) Z_j$. Up to local Cliffords and permutations, there are eleven graphs on five vertices. We include all disconnected graphs. See #arc("quant-ph/0308151")[Van den Nest, Dehaene and De Moor] for the graph transformations. We also check coverage directly on Pauli subspaces.

Each integer in the first column below is a binary neighbor mask with vertex zero least significant. The two middle columns count labeled simple graphs and unsigned maximal isotropic spaces per class. The last column counts subspaces $S$ with $h>k$ for one representative.

#smalltab[
#table(columns:(1.85fr,1fr,1fr,1fr),align:(left,center,center,center),
 top([Neighbor masks],[Graphs],[Spaces],[Exceptions]),
 [0, 0, 0, 0, 0],[1],[243],[0],
 [2, 1, 0, 0, 0],[10],[1,620],[0],
 [6, 1, 1, 0, 0],[40],[4,860],[0],
 [14, 1, 1, 1, 0],[25],[2,430],[6],
 [30, 1, 1, 1, 1],[6],[486],[10],
 [8, 4, 2, 1, 0],[15],[1,620],[0],
 [10, 5, 2, 1, 0],[165],[14,580],[1],
 [24, 4, 2, 1, 1],[40],[3,240],[6],
 [26, 5, 2, 1, 1],[140],[9,720],[7],
 [20, 12, 3, 2, 1],[450],[29,160],[11],
 [24, 20, 10, 5, 3],[132],[7,776],[67],
 [*Total*],[*1,024*],[*75,735*],[*108*])
]
Every representative has $1+31+155+155+31+1=374$ subspaces. Among the 108 exceptions, the multiplicities at $(r,h,k)=(2,1,0),(1,1,0),(1,2,1),(0,3,2)$ are $83,2,22,1$. The placements of individual Pauli axes and their signs matter for the $T$ inputs. They are handled next.

#pagebreak()
== All orientations, including signs
Write a graph generator product by its binary selector $x$. Let $z$ be the binary adjacency matrix times $x$, $e$ the number of edges induced by its support and $m$ the number of positions with $x_i=z_i=1$. Its unsigned tensor Pauli has sign $(-1)^(e+m/2)$ in the graph state. This follows by moving every $Z$ to the right of the $X$ operators, using $X Z=-upright(i) Y$. The handshake identity makes $m$ even.

Each single-qubit $T$ state has two Bloch components $1/sqrt(2)$ and one zero. Local Cliffords permute the missing axis and can flip either visible sign. Fixing the missing axis leaves sign changes equivalent to Pauli conjugation. Restricted to the commuting graph group they multiply its signs by a character $(-1)^(l dot x)$. Conversely every character occurs, by conjugating with products of $Z$. Thus $3^5$ missing-axis choices and $2^5$ characters cover all orientations, including target eigenvalues. The change of coordinates acts simultaneously on $S$ and $T_0$.

Call a signed Pauli visible if its input expectation is nonzero. Its tag is the Pauli weight with the sign of its expectation, or zero for an invisible operator. A visible element of weight $w$ contributes $plus.minus 8 dot 2^(-w/2)$ to the following sums, with the identity contributing eight. Put
$
  A=8 sum_(P in T_0) ⟨P⟩_u , quad B=8 sum_(P in S) ⟨P⟩_u , quad
  b=⟨u|P_S|u⟩= B/(8 dot 2^r) .
$
Use the checks with positive stabilizing eigenvalue after incorporating their signs. For $B=0$ the record is impossible. Otherwise $G=A/(2^(5-r-h) B)$. All comparisons use pairs of integers. To compare $a+b sqrt(2)$ with zero when the terms have opposite signs compare $a^2$ with $2 b^2$ and use the sign of the larger term.

#smalltab[
#table(columns:(.45fr,.45fr,1.7fr,1.42fr,1.5fr,1fr),align:center,
 top([$r$],[$h$],[$A$],[$B$],[Visible tags in $S$],[Count]),
 [2],[1],[$16+8sqrt(2)$],[$8-2sqrt(2)$],[$-5,-5$],[2],
 [2],[1],[$10+7sqrt(2)$],[$4$],[$-4,-4$],[60],
 [2],[1],[$18+9sqrt(2)$],[$8-sqrt(2)$],[$-5$],[60],
 [1],[2],[$18+9sqrt(2)$],[$8-sqrt(2)$],[$-5$],[12],
 [2],[1],[$26+7sqrt(2)$],[$10-sqrt(2)$],[$4,-5$],[4])
]
#cap[*Complete list with $G>1$.* Omit the identity and all zero tags. The counts refer to representatives with orientations, without weighting by orbit size. The two rows with the same $A,B$ have different measurement probabilities. They have the same conditional gain.]

The exponent in the denominator is two in all five rows. The largest $A/(4B)$ is $(5+3sqrt(2))/7$, in the first row. The four distinct gains all lie below two. Since $F_0$ and nonzero $eta$ are powers of $1/2$, strict improvement requires $eta 2^(-h)=F_0$. In particular the improvement factor on a pure refined record must be one of these four numbers.

#pagebreak()
== Independent calculation in the graph eigenbasis
The first calculation, #source("verification/magic.py")[magic.py], constructs the graph orbits by local complementation and vertex permutations. A second program, #source("verification/five_basis.py")[five_basis.py], starts with the eleven listed masks, no imported enumeration and no pruning by the Schmidt bound. It uses two additional checks.

*Coverage.* Apply single-qubit Hadamard and phase gates and adjacent swaps directly to the five generating rows in ten binary coordinates, reducing after each operation. The disjoint orbits contain 75,735 distinct maximal isotropic spaces. This is the full count $product_(j=1)^5(2^j+1)$. For example, count incidence pairs of a maximal isotropic space and one of its nonzero elements. In dimension $2n$ every nonzero element occurs in as many spaces as there are maximal isotropic spaces in the symplectic quotient of dimension $2(n-1)$. This gives the recurrence factor $(2^(2n)-1)/(2^n-1)$.

*Amplitudes.* Let $|g_x⟩=Z^x |g⟩$ be the graph eigenbasis. A code corresponds to the span of the labels in a coset $l+U$ where $U$ is a binary space of dimension $5-r$. Generate all $U$ by adjoining one element at a time, deduplicating the resulting sets. For the target label $l$, the ratio uses
$
 f=abs(⟨g_l|u⟩)^2 / sum_(x in l+U) abs(⟨g_x|u⟩)^2 .
$
For product Pauli eigenstates, the nonzero probabilities have equal weight on an affine support. This is also checked in the program. Translate a chosen element to zero by Pauli signs. For each $U$, minimizing the intersection size with $U$ over these translated supports gives $2^h$. Translation by any element of an affine support gives the same linear support.

For the resource inputs use the local states $S_"ph" H |T⟩$, $H overline(|T⟩)$ and $|T⟩$, with the phase gate $S_"ph"="diag"(1,upright(i))$. These have the three possible missing axes and both other components positive. Expand their product, multiply by the graph signs in the computational basis, and apply a Walsh transform. Compute amplitudes over the integers in $omega=exp(upright(i) pi/4)$ using $omega^4=-1$, postponing normalization. In particular
$
 abs(a+b omega+c omega^2+d omega^3)^2
 =a^2+b^2+c^2+d^2+sqrt(2)(a b+b c+c d-a d).
$
The amplitude numerators before squaring are bounded in modulus by $32 dot 2^5$ by the triangle inequality. The signed integer operations fit in 64 bits. The code verifies normalizations, divisibility by the known denominators and the final comparison ranges.

#sub[Across $11 dot 374 dot 243 dot 32=31,990,464$ cases the second calculation reproduces all 138 positive rows, grouped by $r,h,A,B$. The second program recovers the tags independently. Transform the syndrome probabilities back by the binary characters of the checks. The sign is the sign of the recovered expectation, and each supported site contributes two sign flips among its three single-Pauli conjugations. This gives the same tags used in S5.]

#pagebreak()
= S5. An adaptive bound that charges for success
== Projective decisions on the open inputs
View the actual five resource states as a single abstract five-qubit input. Route each wire to its requested location at the time of use. This is only a description for the converse. Previously unused inputs can be measured in $Z$ at the end to refine shorter records. The original global stabilizer source and all stabilizer ancillas here are known. Conditioning on external classical randomness leaves an adaptive stabilizer circuit.

At every node the accumulated map is a scalar times a Clifford isometry from a stabilizer code on the five inputs onto a stabilizer code of the current registers. Initially the domain is unrestricted. Keep all discarded systems until a computational measurement or explicitly refine them. Clifford gates and fixed stabilizer preparations preserve the assertion. There are three kinds of Pauli measurements.

+ If the observable is fixed by the current image code, follow the unique outcome.
+ If it anticommutes with an image check, either projection on the image is a scaled isometry of norm $1/sqrt(2)$. The two results differ by a stabilizer correction. To see the Clifford lift, choose the anticommuting signed check $R$ and measured signed Pauli $Q$. The operator $(I+Q R)/sqrt(2)$ is a Clifford unitary and agrees with the normalized positive projection on the image. Replace $Q$ by $-Q$ for the other outcome. This is a fair bit independent of the input.
+ Otherwise it acts as a nontrivial logical Pauli. Pull it back through the Clifford isometry and adjoin its signed representative to the domain checks. It commutes with the existing checks and increases their rank by one. Both outcomes share an unsigned check space.

The induction can also be implemented by appending fresh wires, keeping the measured wires and using ordinary Clifford unitaries throughout. On a code with appended $|0⟩$ registers, pulled-back logical Paulis commute with the fixed $Z$ checks there and reduce to Paulis on the original five wires. This justifies the stated form of the isometries.

== Freezing a fair tape
Presample a tape for all input-independent choices, including the second case. At fixed tape, only nontrivial logical measurements remain as branchings. A leaf with rank $r$ has conditional probability $b= B/(8 dot 2^r)$ on the magic input. The tape describes probabilities and maps of this global analysis. The local implementability used in S1 holds for the original unaltered physical record assigned to each leaf, up to a scalar.

Write the excess of an accepted leaf over the proportional baseline as $b(F_"record"/F_0-1)$. It is at most $b(G-1)$. We may drop negative excesses. All positive ones lie at rank one or two by S4. In particular, after a second logical measurement any further nontrivial refinement leaves no positive excess in its subtree. The same holds for a ray with zero projected target weight.

#pagebreak()
== The sibling constraint
The entries in S4 give
$
 b(G-1)=(A-4B)/(8 dot 2^(5-h))
 <= cases(delta & "at rank one", delta/2 & "at rank two") .
$
For the first row the rank-two bound is equality. Let the signed first check have tag $a$. At a second measurement use tags $b_1,b_2$ for the chosen second check and its product with the first. These three tags cover all nonidentity checks. The sibling triple is $(a,-b_1,-b_2)$. The counts in S4 use ray-dependent Clifford coordinates, but the tags are physical expectations on the common input, invariant under a simultaneous coordinate change.

Every rank-two positive leaf has a permutation of one of the four triples
$
  (-5,-5,0), quad (-4,-4,0), quad (-5,0,0), quad (4,-5,0) .
$
No positive leaf can have tag $+5$ on the first check. If both siblings contribute positively the first tag must be $-5$. Indeed, if $a=0$, reversing both remaining signs cannot keep either a negative weight five or two negative weights four in the allowed patterns. In the mixed case the two signed weights must be $+4$ and $-5$. If $a=plus.minus 4$, the other visible sign is fixed by its weight. These cases exhaust the list.

If the first observable has visible weight five, its positive sign gives no gain. Its negative sign can contribute one rank-one gain or at most two rank-two gains, together at most $delta$. For every other first observable neither rank-one leaf gains, and there is at most one positive rank-two child on each side. This again gives $delta$, even if the second observable differs between sides. A tape without logical measurements has zero gain.

Summing accepted scores at fixed tape and averaging over tapes proves $p F<=F_0 (p+delta)$. Averaging the conditional bound gives $p F<=g p F_0$. This proves both universal upper bounds in Theorem 1. Their intersection satisfies
$
  (g-1) p_★=delta , quad p_★=(4-sqrt(2))/8 .
$
Thus at the largest conditional factor $g$ the total probability of acceptance cannot exceed $p_★$. No assumption that a single stabilizer measurement basis is used on all outcomes has entered the proof.

#sub[*Formal scope.* #source("formal/FiveT.lean")[FiveT.lean] verifies the scalar comparisons of the five rows, the disjunction for signed siblings, the bound on a two-level adaptive tree assuming that disjunction, and the equalities and optimal probability used here and in S6. The enumeration, the mapping from circuits to such trees, and determinization are separate parts of the proof.]

#pagebreak()
= S6. A circuit at the intersection of the bounds
The wire order at the four laboratories is $(0,1),(2,3),(4),(5,6,7)$. The eight data registers hold $i,a,i,b,j,j,a,b$. Indices on ancillas follow the #source("circuits/five_t.qasm")[OpenQASM program]. In this and the following qubit calculations all phases use bit arithmetic. The cluster consists of two Bell pairs with the phase $(-1)^(i j)$.

== Stabilizer value
First use the cluster for a $C D$ pair by measuring $i$ and correcting the sign. Entanglement swapping at $D$ gives one $A B$ pair from the two remaining links. Pad the other with $|0 0⟩$. This gives $F=1/2$. Section S8 proves $F<=3/4$ for every product record, so the stabilizer granularity of S1 gives $F_0=1/2$. Section S13 gives a separate general calculation.

== Injecting five phase states
Write $v=sqrt(2)-1$. Acting on $|T⟩$ by $H$, then the phase gate, then $X$, gives $(v,1)/sqrt(1+v^2)$ up to phase. The two-qubit preparation uses two $T$ states, a controlled addition from the first to the second, then $H$ and the phase gate on the first. Its result is
$
 W = 1/2 mat(1,sqrt(2);1,0) ,
$
displayed as an amplitude matrix. Just after the controlled addition the entries are proportional to $1,omega,omega^2,omega$ with $omega=e^(upright(i) pi/4)$. The Hadamard gives entries proportional to $1+upright(i),2omega,1-upright(i),0$ before the phase gate. All following operations are Clifford, conditioned where necessary on classical bits. A $T$ gate can itself be performed by adding the data bit into $|T⟩$, measuring the latter, and correcting result one by the phase gate. An extra inverse phase gate implements $T^dagger$ from $T$.

At $A$ add $i xor a$ into qubit 8 and measure it, obtaining $m$. At $B$ add $i,b$ into 9,10 in state $W$ and read $k,l$. Relabel both $i$ copies by $k$, both $a$ copies by $m xor k$, and both $b$ copies by $l$. These shifts absorb all three outcomes in the filtering factors. Apply $Z^k$ to the qubit with label $j$ at $D$. For each result, the amplitudes now have additional factors
$
  v^(1-(i xor a)) / sqrt(1+v^2) quad "and" quad W_(i b) .
$
Each of the eight records has the same probability by relabeling. The column index $b$ is still coherent.

#image("figures/five-feedback.svg",width:100%,alt:"A Hadamard corrects the second column order so both measurement results can contribute to acceptance.")
#cap[*Figure 2.* For each value of the column flag, the conditional gate restores the same order before the row test. The displayed accept and reject probabilities are joint weights including the probability of that flag. Keeping only the top row would halve the delivery probability.]

#pagebreak()
== The adaptive column interchange
At $D$ add $b$ into the second qubit of $W$ on 11,12. Measure qubit 12, obtaining $l'$. The two columns of $W$ have equal norm $1/sqrt(2)$ and normalized states $|+⟩,|0⟩$. The retained column is $b xor l'$. For $l'=1$, apply $H$ to qubit 11. This exchanges both normalized states with no relative phase. Thus for either outcome the conditional first-qubit vector, before normalization, is column $b$ of $W$.

Add $a$ into qubit 11 and measure. Accept result zero. The additional amplitude factor is $W_(a b)$ for either first result. The total probability of the accepted records, summing over the eight initial outcomes, the two column results and the original eight equiprobable triples $i,a,b$, is
$
 p= (2+6 v^2)/(8(1+v^2))=(4-sqrt(2))/8 .
$
The numerator comes from the squared magnitudes of the five nonzero entries in the letter. The protocol uses the column interaction before the row interaction. Conditioning on the row first with the same hardware would not give this argument.

== Output state
Since $a b=0$ on the accepted support, the three gates $Z_j$, $C Z_(j a)$ and $C Z_(j b)$ suffice to leave the phase $(-1)^(j(i+1+a+b))$. Measure the stock at $D$ in the $X$ basis, correcting each sign on its other copy. Laboratory $A$ adds $1+i$ to its copy of $a$. The result at each accepted fine record is the same normalized pure state. Its projection on the target has amplitude
$
 (2v+2)/(2 sqrt(2+6v^2)) .
$
The terms $001,010,100$ meet the output equalities and have no residual phase. The terms $000,110$ fail the second $A B$ equality. Hence
$
 F=1/(1+3v^2)=(5+3sqrt(2))/14=g/2 .
$
All gates between distinct laboratories in the file are in the initial source preparation. Replacing the five $T$ gates on fresh $|+⟩$ registers by five local copies of $|T⟩$ gives the resource-state implementation. The two classical bits read at $D$ are internal to its test. The final two erasure bits must be sent to $A,B$. The ready flag has to be committed before a verifier chooses its random settings.

#sub[*What is sharp.* Four extra local qubits are insufficient for any improvement. Five $T$ states give the optimal conditional fidelity for that budget. The probability above is maximal at this fidelity by S5. Random rejection also attains the constant conditional ceiling for any smaller positive probability. Section S17 recovers more outcomes with a different acceptance rule. Sections S18–S22 prove the remaining bounds for larger $p$.]

#pagebreak()
= S7. Which laboratories must act beyond stabilizers?
A local pure map is called stabilizer here when its nonzero Choi vector, after normalization, is a stabilizer ray. A channel with a stabilizer Kraus refinement can be analyzed on that refinement. Arbitrary local ancillas and discarded systems may be absorbed into the fine maps. We use the dimensions of the prescribed inputs and outputs, with no unused output registers. The statements below concern the eight-qubit task only.

== A useful involution
Let $S^2=I$ and the multiplicities of $+1,-1$ be equal. In an orthonormal basis $S$ is a direct sum of blocks
$
 mat(0,s;1/s,0) , quad s>0 .
$
Indeed $(S^dagger S) S=S(S^dagger S)^(-1)$. Pair the right singular spaces of reciprocal singular values by $S$. An orthonormal basis on one side gives an orthogonal basis on the other. Normalize and choose phases. In the remaining singular-value-one subspace $S$ is Hermitian unitary, and the remaining eigenvalue counts are equal. Balance each positive-negative pair by a Hadamard change of basis.

== A stabilizer map at A or B
Consider a stabilizer map at $A$. Choi flatness implies rank at most two or a multiple of a unitary on four dimensions. In the first case the target rank four at $A$ bounds $F$ by $1/2$. In the second, move the unitary to the other side of the target $A B$ pair by transposition and absorb it into the arbitrary $B$ map. Work with $A=I$. Write $C_j$ for column $j$ of $C$ and $D_(j a b)$ for the output vector at $D$ on that input. We can take $C$ invertible by continuity.

With $i$ fixed the part of the output on $a,C,D$ is in a subspace $R_i$ spanned by at most two vectors indexed by $b$,
$
  sum_(a,j)(-1)^(i j) |a⟩ tensor C_j tensor D_(j a b) .
$
Thus $R_1=(I tensor S tensor I) R_0$ for $S=C Z C^(-1)$. With $Q=I_a tensor |Phi_2⟩⟨Phi_2|_(C D)$, projecting the normalized target onto the allowed subspaces gives
$
  F <= (tr(P_(R_0) Q)+tr(P_(R_1) Q))/4 .
$
Here $B$ is unrestricted and is traced out of the target. Choose an orthonormal basis of $R_0$ whose images are orthogonal by diagonalizing the compression of $I tensor S^dagger S tensor I$. It suffices to show that each basis vector and its normalized image contribute at most one in total.

#pagebreak()
== Paired traces
Use the two-dimensional block form for $S$ and the conjugate basis on $D$. Suppressing the tensor reordering, write a vector as $|0⟩ u+|1⟩ w$, and let $u_0,u_1$ denote the two $D$ components, similarly for $w$. Its normalized $Q$ expectation is
$
 norm(u_0+w_1)^2 / (2(norm(u)^2+norm(w)^2))
 <= 1/2 (norm(u_0)^2/norm(u)^2 + norm(w_1)^2/norm(w)^2) .
$
Use zero for a missing term. This is weighted Cauchy–Schwarz. After applying $S$ the roles of $u,w$ interchange, and the two scale factors cancel on the right. The sum is at most one. There are at most two basis vectors, giving $F<=1/2$. Exchange $A,B$ and the stock links for the same conclusion at $B$.

== A stabilizer map at D
Its normalized Choi vector $d$ has four qubit indices $j,s,a,b$, where $s$ is its output. Before applying the other three maps, the state up to scale is
$
  sum_i |i i⟩ tensor Z_j^i |d⟩ .
$
In this expression the exposed indices $a,b,j$ go to $A,B,C$ respectively. Across $A C|B D$ and $A D|B C$ the ranks are twice the ranks of $d$ on $a j|b s$ and $a s|b j$, by the two diagonal blocks in $i$. The flat target rank is eight on each cut. Either a rank has dropped by a factor of at least two, or both displayed two-versus-two ranks of $d$ are four.

In the latter case $d$ has no weight-one check. It must have a check on $j s$. Otherwise all two-qubit marginals would be maximally mixed. The subgroup supported on any three qubits would have two independent checks by purity and the one-qubit rank. They would have to differ at all three sites to avoid making a shorter check. That would make them anticommute.

If the $j s$ subgroup has rank two, $d$ factors into Bell states on $j s$ and $a b$. Otherwise there is one check each on $j s$ and $a b$. By single-qubit Cliffords choose both as positive $Z Z$. The logical state in the two repetition spaces is maximally entangled because the $j s|a b$ rank is two and flat. All four computational magnitudes are equal by the other cuts. Stabilizer phases in these coordinates are fourth roots of unity relative to one nonzero amplitude, by translating with checks. Orthogonality of the two rows leaves the sign $(-1)^(t u)$ after removing local phases from the bits $t,u$. The resulting state is the cluster
$
  1/2 sum_(t,u) (-1)^(t u)|t t⟩_(a b)|u u⟩_(j s) .
$

#pagebreak()
== The two diagonal cases
Absorb the changes of coordinates at $a,b$ into the unrestricted $A,B$ maps. Move the unitary on $s$ through the target Bell state to the output of $C$, preserving the norm. At $j$ the controlled $Z$ becomes a Pauli in the new coordinates. Its sign is a correctable phase on $i$. In the Bell-product case choose the Bell coordinates to preserve $Z$, adjusting the partner by transposition.

For a Bell product, or for the cluster with controlled Pauli $Z$, the state reduces to a cluster and an extra $A B$ Bell pair. In the latter case simply relabel $t$ by $t xor i$ at both sites. Write $M_j=A (Z tensor I)^j B^T$ after reordering the two local bits if needed. The state is
$
  sum_(j=0)^1 Vect(M_j) tensor C_j tensor |j⟩ ,
$
where $Vect$ denotes the two-party vector of matrix entries. The orthogonal $D$ registers and Cauchy–Schwarz give
$
  8 F <= sum_j abs(tr M_j)^2 / norm(M_j)^2 .
$
All matrix norms without a subscript in these estimates are Frobenius norms. Assume $A$ invertible by approximation. Then $M_1=S M_0$ for $S=A(Z tensor I) A^(-1)$. Use the block form of $S$ in a unitary similarity of both $M_j$. For each matrix, bound the trace ratio by the sum over rows of the squared diagonal entry divided by the squared row norm, omitting zero rows. In $M_1$ the rows of $M_0$ are permuted without fixed points and rescaled. For each original row the two tests thus use different columns and contribute at most one. This gives $8F<=4$.

== A triangular projection estimate
We give a common step for the remaining case and S8. Take four terms $a_u tensor b_u tensor v_u$ with $a_u,b_u in CC^4$. Use Gram–Schmidt in forward order at the first laboratory and reverse order at the second. The $u$th vectors now have supports in rows $1,dots,u$ and columns $u,dots,4$, respectively. Partial orthonormal flags can be extended if the lists are dependent.

The actual vector is supported above and on the diagonal, with only the line of $v_u$ at entry $(u,u)$. For a target $Vect(I_4) tensor c$ with $c$ a unit vector, the first factor becomes a unitary matrix $W$ in these coordinates. Its squared projection on the larger space allowing every entry strictly above the diagonal and those four diagonal lines is
$
  sum_(a<b) abs(W_(a b))^2 + sum_u abs(W_(u u))^2 alpha_u ,
$
where $alpha_u$ is the squared projection of $c$ onto the line, zero for a missing vector. This is linear in a doubly stochastic matrix. For a permutation other than the identity, one entry below the diagonal is lost. The identity gives $sum_u alpha_u$. Therefore the bound is three whenever that sum is at most three.

#pagebreak()
== The cluster with an off-diagonal controlled Pauli
A controlled $X$ or $Y$ on $j$ instead gives, immediately before $C$, a sum
$
  sum_(u=1)^4 Vect(M_u) tensor Vect(P_u) .
$
Each $M_u$ is an outer product on $A B$ indexed by the two input labels $i,t$. The matrices $P_u$ on $C D$ run over a Pauli basis up to phases, since they are the products $R^i Z^t$ with $R=X$ or $Y$. Diagonalize the reduced matrix on $C$ by a unitary basis choice. For the two orthogonal rows of the unreduced vector at $C$, let $r_j$ be their squared norms, and $z_j$ the squared norms left on $D$ after further contracting each row with $Vect(I_4)$ on $A B$. The weights omit any common normalization.

Because these rows are orthogonal, Cauchy–Schwarz against the columns of $C$ gives
$
  8F <= z_0/r_0+z_1/r_1 .
$
Drop zero rows. For their sum, Pauli orthogonality gives
$
  sum_j z_j=2 sum_u abs(tr M_u)^2 <= 2 sum_u norm(M_u)^2=sum_j r_j ,
$
where the inequality uses rank one of each nonzero $M_u$. Thus at least one nonzero row has ratio at most one.

For either row the four vectors $v_u$ on $D$ are rows of Pauli matrices in a common left basis. They are unit vectors with $sum_u v_u v_u^dagger=2I$, by the Pauli average. Apply the triangular estimate to a maximizing unit direction $c$ for the trace vector. The sum of the four squared projections is two. Thus _each_ ratio is at most three, and their sum is at most four. This proves $F<=1/2$ in the last case.

#smalltab[
#table(columns:(1.8fr,1fr),align:(left,right),
 top([Four-qubit stabilizer Choi vector at $D$],[Signed count]),
 [Insufficient rank on a crossing cut],[30,960],
 [Product of two Bell states],[576],
 [Cluster, controlled Pauli diagonal],[1,728],
 [Cluster, controlled Pauli off-diagonal],[3,456],
 [*Total*],[*36,720*])
]
#cap[*Separate check.* #source("verification/four_ports.py")[four_ports.py] generates the isotropic spaces by row reduction and checks equality with local Clifford orbits of the two surviving forms. Each space has sixteen choices of eigenvalues.]

Consequently a refined product record above one half has nonstabilizer local Choi vectors at $A,B,D$ simultaneously. If a local operation admits a refinement into stabilizer maps, one can apply the statement to that refinement. It is a resource requirement in the stipulated model, with no inference about the microscopic gate implementation on an untrusted processor.

#pagebreak()
= S8. The conditional limit for arbitrary filters
This argument develops case II in S7b of the companion #source("paper/blocks.pdf")[bounded-group paper]. We give the proof for completeness. Write $A_i,B_i$ for the $4 times 2$ matrices with first input letter fixed at $i$, and $D_j$ for the $2 times 4$ matrix with first input letter fixed at $j$. The desired target without its normalization is $Vect(I_4) tensor Vect(I_2)$. Its squared norm is eight.

Take $C$ invertible and put $S=C Z C^(-1)$ in the off-diagonal basis of S7. For $c_±=(1,plus.minus upright(i))^T/sqrt(2)$ and any nonzero $v$, the expressions
$
  2 abs(c_±^dagger v)^2-norm(v)^2 , quad
  2 abs(c_±^dagger S v)^2-norm(S v)^2
$
are opposite. At least one normalized squared projection is at most half. The other is at most one. Thus the sum of squared projections of $c_±$ on the two lines is at most $3/2$.

Decompose the output along the two conjugate directions at $D$ so that the target on $C$ becomes $c_±$ on the corresponding slice. At fixed direction, taking the indicated row combination of $D_j$ and reshaping gives two $2 times 2$ matrices $M_0,M_1$. The slice, up to input normalization, is
$
  sum_(i,j) (-1)^(i j) Vect(A_i M_j B_i^T) tensor C_j .
$
For a dense set of pairs write $M_j=L Delta_j R^T$ with $Delta_j$ diagonal. Indeed choose $M_0$ invertible and $M_1 M_0^(-1)$ with simple spectrum, let $L$ be an eigenvector matrix, and put $R^T=L^(-1) M_0$. Absorb $L,R$ into the two stock column bases. Each diagonal entry then gives two product terms, whose lines on $C$ are
$
 v=(Delta_0)_(a a) C_0 + (Delta_1)_(a a) C_1 , quad S v .
$
Thus the four lines in each slice have total squared projection at most three. The triangular estimate of S7 gives at most three times the actual slice norm squared for the squared contraction. The two slice amplitudes add with Cauchy–Schwarz cost two. Hence $8F<=6$. This argument concerns the homogeneous inequality on unnormalized states, so it extends to singular $C$ and all pencils by continuity. The two row combinations are independent coordinates of the $D$ map.

#sub[*Consequence.* Every product record, including arbitrary nonzero postselection, satisfies $F<=3/4$. Section S9 gives a family approaching the limit. Together with S7, any mixture of accepted records with fraction $w$ of all three required nonstabilizer operations has $F<=1/2+w/4$.]

#pagebreak()
= S9. Two protocols with continuous rotations
Both protocols begin with the same preparations. Use a two-outcome diagonal filter at $A$ to make the common bit $i$ have probabilities $w,1-w$. Its Kraus diagonals are $(sqrt(w),sqrt(1-w))$ and the reverse. For the reversed result flip both $i$ copies and apply $Z$ at $D$ on the $j$ wire. At each of $A,B$, repeat this method on the local stock bit, with conditional probabilities
$
 x_0=(r,1-r), quad x_1=(0,1) .
$
Correct a reversal by flipping both ends of that stock. The choice of reversal is one bit communicated to $D$, even though the bias is coherent in $i$. Each corrected outcome has the same normalized state
$
 1/sqrt(2) sum_(i,j,a,b) (-1)^(i j)
 sqrt(w_i x_i(a) x_i(b)) |i a⟩ |i b⟩ |j⟩ |j a b⟩ ,
 quad (w_0,w_1)=(w,1-w) .
$
As CNOT controls, the data wires add into local helper qubits prepared with the required amplitudes. The two controlled rotations in the code implement the two biases by the sum and difference of the half angles.

== A heralded family
Put $w=r=s$ with $0<s<1$. At $D$ flag the stock word $00$ and reject it. A coherent test retaining the other three words is important. On acceptance $D$ applies $Z_j$ and controlled signs from $a,b$ to $j$. The phase is then $(-1)^(j(i+1+a+b))$. Erase the two stock copies at $D$ in the Fourier basis and correct the signs at the other ends. At $A$ flip $a$ if $i=0$.

Only four $(i,a,b)$ words survive. The target sees the two amplitudes $s sqrt(1-s)$ at $001,010$ and $sqrt(1-s)$ at $111$. At $011$ the amplitude $sqrt(s)(1-s)$ contributes to the norm only. Thus
$
  p=1-s^3 , quad F=(2s+1)^2/(4(1+s+s^2)) .
$
As $s$ tends to one the fidelity tends to $3/4$ while the probability tends to zero. This proves sharpness of the conditional supremum in S8. At $s=4/5$ the values are $61/125$ and $169/244$. See #source("circuits/herald.qasm")[herald.qasm].

#sub[*The flag circuit.* Four rotations by $pi/4$ interleaved with controlled additions from $a,b,a,b$ act on a zero helper. The accumulated rotation has coefficient $1+(-1)^a+(-1)^(a+b)+(-1)^b$ in units of $pi/4$ up to the order of summation. It is $pi$ exactly at $00$ and zero otherwise. The final net bit flip cancels.]

#pagebreak()
== A deterministic protocol
Define
$
 c=2-sqrt(3), quad r=(2-c)/(3-c), quad
 u=2/sqrt(3-c), quad v=sqrt(1-c^2), quad w=u^2/(u^2+v^2) .
$
After the initial filters $D$ multiplies the word $a b=11$ by $-c+(-1)^j upright(i) v$ and leaves the others unchanged. This is unitary. Erase both stock copies there as in the heralded protocol. The $X$-basis outcomes can always be corrected because both control bits remain at their other ends. Projecting onto $|Phi_2⟩_(C D)$ leaves two $A B$ blocks on the common letter $i$. Ignoring $sqrt(w_i)$, their matrices are
$
  H_0 = mat(r,sqrt(r(1-r));sqrt(r(1-r)),-(1-r)c) ,
  quad H_1 = mat(0,0;0,upright(i) v) .
$
The first block comes from the average of the two phases and the second from their difference. Their nuclear norms, defined as the sums of the singular values, are
$
  norm(H_0)_* = sqrt((r+(1-r)c)^2+4 r(1-r))=u ,
  quad norm(H_1)_* = v .
$
These are achieved as traces after applying, at $A$, the local unitaries controlled by $i$
$
 R_0=1/u mat(r+(1-r)c,2sqrt(r(1-r));2sqrt(r(1-r)),-r-(1-r)c),
 quad R_1=-upright(i) I .
$
No outcome is discarded. The two contributions to the trace have the same sign. Consequently
$
 F=1/4 (sqrt(w) u + sqrt(1-w) v)^2
   =(u^2+v^2)/4=3 sqrt(3)/2-2 .
$
This is the circuit in #source("circuits/eight.qasm")[eight.qasm]. It uses a doubly controlled rotation for the phase on the $j$ qubit, implemented by four alternating $Z$ rotations and four controlled additions. A conjugated controlled sign and a phase gate implement the last two blocks at $A$. The exact angles are specified by #source("eight.py")[eight.py].

#sub[*The processing order.* First $A,B$ act and report their outcomes. Next $C,D$ act, in this case only $D$. Finally $A,B$ act again. In S10 the sites within a given stage may perform arbitrary separable instruments on their individual registers. This includes arbitrary internal communication rounds and memory. The achieved value is optimal for this order.]

#pagebreak()
= S10. Exact optimality for three stages
Suppose that the refined first-stage maps on $A,B$ have fixed-bit matrices $A_i,B_i$ with arbitrary output dimensions. Denote the middle-stage product maps by $C_l,D_l$, with $C_l$ from a qubit to a qubit and $D_l$ from three qubits to one qubit. Their sum of effects is bounded by identity. All may depend on the first-stage record. The last-stage maps $E_(l k),G_(l k)$ on $A,B$ output four dimensions each and also satisfy the sum-of-effects bound per history. All messages between stages are classical. A site may keep memory within its stages. The middle sites have no further action after their stage.

== A two-outcome positive-operator constraint
Define stock vectors and their $2 times 2$ reshapes by
$
 m_(i l)=1/2 (D_(l,0)^T C_(l,0)+(-1)^i D_(l,1)^T C_(l,1)),
 quad M_(i l)="reshape"(m_(i l)), quad T_i=sum_l m_(i l) m_(i l)^dagger .
$
As in S8 the $D$ blocks have four columns. The $C$ blocks are columns. Transpose is bilinear in the target contraction. We have $T_0+T_1<=I_4$ with $T_i$ now denoting positive operators. For a fixed $j$ contract the middle-stage instrument on $|j⟩|j,z⟩$ for a stock vector $z$. Cauchy–Schwarz gives
$
 sum_l abs(C_(l,j)^T D_(l,j) z)^2 <=
 sum_l norm(C_(l,j))^2 norm(D_(l,j) z)^2 <= norm(z)^2 .
$
Sum the two signs and use this estimate for conjugate test vectors. The factors of two cancel.

== Final filters cannot increase the sum of squared nuclear norms
For a matrix $H=sum_j s_j x_j y_j^T$ in a singular decomposition, the triangle inequality and the triangle inequality in the space of record norms give
$
 (sum_k norm(E_k H G_k^T)_*^2)^(1/2)
 <= sum_j s_j (sum_k norm(E_k x_j)^2 norm(G_k y_j)^2)^(1/2)
 <= norm(H)_* .
$
The final bound uses the sum of effects on product vectors. Since the absolute trace is bounded by the nuclear norm, the accepted squared overlap including probability, summed over the two later stages for this one initial record, is at most
$
  1/32 ( sum_i sqrt(sum_l norm(A_i M_(i l) B_i^T)_*^2) )^2 .
$
The prefactor is the square of $2/(4 sqrt(8))$ from source, target and the half in $m_(i l)$. The estimate first sums over the last-stage outcomes and then applies the triangle inequality across the two $i$ blocks.

#pagebreak()
== Separating the first-stage weights
Put $X_i=A_i^dagger A_i$, $Y_i=B_i^dagger B_i$, $w_i=tr(X_i)tr(Y_i)$ and $rho_i=X_i/tr X_i$, $sigma_i=Y_i/tr Y_i$. Omit zero terms or take limits. Cauchy–Schwarz bounds the last display by
$
  (w_0+w_1)/32 (L_0+L_1), quad
  L_i=sum_l norm(sqrt(rho_i) M_(i l) sqrt(sigma_i)^T)_*^2 .
$
Over first-stage records, $sum (w_0+w_1)<=8$, by testing completeness on the eight computational strings with the same $i$ at $A,B$. It remains to show $L_0+L_1<=6sqrt(3)-8$.

For a two-by-two matrix the squared nuclear norm equals the squared Frobenius norm plus twice the absolute determinant. Hence
$
 L_i=tr((rho_i tensor sigma_i) T_i)+
  2 sqrt(det rho_i det sigma_i) sum_l abs(det M_(i l)) .
$
Take the separate eigenbases of $rho_i,sigma_i$ and let $t_(a b)$ be the four diagonal entries of $T_i$ in that product basis. The determinant sum is invariant under these unitary coordinate choices. By the triangle inequality and Cauchy–Schwarz it is at most $sqrt(t_(0 0)t_(1 1))+sqrt(t_(0 1)t_(1 0))$.

== A parity tensor
For an array $t>=0$ define
$
 m(t)=max_(x,y,z) (sum_(a,b) sqrt(t_(a b)) x_a y_b z_(a xor b))^2 ,
$
where each vector is real, nonnegative and unit. Optimizing $z$ gives a sum of two squares. Set $x_a,y_b$ to the square roots of the local eigenvalues. The display for the determinant bound then gives $L_i<=m(t)$. The bases for the two $i$ values need not agree.

We use a bound on the product norm of this parity tensor. Four-term product overlaps are also studied by #arc("0803.1040")[Tamaryan et al.]. The estimate needed here is
$
  m(t) <= max(max_(a,b) t_(a b), 4/7 sum_(a,b) t_(a b)) .
$
If a maximizing factor has a zero component, fixing it gives a diagonal or anti-diagonal matrix in the other two factors. Its squared norm is at most the largest entry of $t$. If all entries of $t$ vanish the statement is automatic. In the other case choose an interior maximizing triple and denote $m=m(t)>0$.

#pagebreak()
== Proof of the interior estimate
Index the four supported parity positions by $j=1,dots,4$. Write $p_j$ for the product of their three vector entries and $a_j=sqrt(t_j) p_j/sqrt(m)$. Then $sum_j a_j=1$. Optimizing each vector against the other two shows that the square of each vector component is the sum of the two $a$'s using it. Indeed the optimizing unit vector is proportional to the partial contraction, with proportionality $1/sqrt(m)$. The three partners of position $j$ are exactly the other three positions. Hence
$
  p_j^2=product_(l!=j)(a_j+a_l), quad t_j/m=a_j^2/p_j^2 .
$
Use $D=product_(j<l)(a_j+a_l)>0$ and $R=sum_j a_j^2 product_(k<l, k,l!=j)(a_k+a_l)$. The desired estimate follows from $4 R>=7 D$. For a remaining triple define $r(b,c,d)=b(c-d)^2+c(d-b)^2+d(b-c)^2$. Direct expansion gives
$
 4(sum_j a_j) R-7 D =
 sum_j a_j^3 r(a_"others") +4 (product_j a_j) sum_(j<l) a_j a_l
 +10 sum_(j<k<l)(a_j a_k a_l)^2 .
$
This proves the estimate. The identity and the scalar steps below are checked in #source("formal/ParityNorm.lean")[ParityNorm.lean].

== Combining the two branches in different bases
If both terms are bounded by the trace alternatives then $L_0+L_1<=16/7<6 sqrt(3)-8$. Otherwise, after interchanging them, $L_0<=e=⟨x y|T_0|x y⟩$ for some unit product vector. In a product basis containing this vector the corresponding diagonal of $T_1$ is at most $1-e$ and the others at most one. The determinant sum for $L_1$ is thus at most $1+sqrt(1-e)$, even if this basis does not diagonalize its local densities.

Let $a,b$ be the smaller eigenvalues of $rho_1,sigma_1$. The trace term for $L_1$ is at most $1-e a b$, since $rho_1 tensor sigma_1>=a b I$ and $I-T_1>=T_0$. Set $w=sqrt(a b)$ and $z=sqrt(1-e)$. Then $sqrt((1-a)(1-b))<=1-w$, so
$
 L_0+L_1 <= 1-z^2 + 1-(1-z^2) w^2 + 2 w (1-w)(1+z)
 <= 1-z^2+4/(3-z) <= 6 sqrt(3)-8 .
$
The first optimization completes the square at $w=1/(3-z)$. For the second, the gap times $3-z$ factors as $(z-2+sqrt(3))^2(2sqrt(3)-1-z)$. Multiplying by $8/32$ proves the deterministic and probability-weighted optimum in S9.

#pagebreak()
= S11. Bounds without the order restriction
A separable instrument has product Kraus maps with total effect at most identity. This class contains arbitrary protocols using local operations and classical communication. We first bound the sum of accepted squared overlaps in the larger class.

== Comparing matched and unequal labels
Dephase the two letters of the cluster and keep the two stock Bell pairs pure. Call this state $tau$. For $upsilon$ replace the repeated bit at $B$ by its complement. Let $b_0,b_1$ be the weights of a product record on $tau,upsilon$ and let $q$ be its squared overlap on the actual input, including probability. We prove
$
  2 q <= b_0+k b_1 , quad k=(sqrt(6)-sqrt(2))/4 .
$
Use the notation of S8 and set $X_i=A_i^dagger A_i$, $Y_i=B_i^dagger B_i$. Define
$
 H=sum_i X_i tensor (Y_i+k Y_(1-i)), quad
 h_j^T=Vect(I_4)^T sum_i (-1)^(i j) (A_i tensor B_i).
$
Retaining the common input normalization,
$
 16(b_0+k b_1)=sum_j norm(C_j)^2 norm(sqrt(H) D_j^T)^2 ,
 quad 128 q=abs(sum_j h_j^T D_j^T C_j)^2 .
$
Cauchy–Schwarz with $H$ gives $8q<=(b_0+k b_1) sum_j norm(h_j^T H^(-1/2))^2$. We work first with full column ranks. Reparameterize each stock letter at one end by an invertible matrix and at the other by the inverse transpose. This preserves every matched and unequal word contraction. Make $X_1=Y_1=I$ and $X_0,Y_0$ diagonal with positive entries $x_a,y_b$.

The pairings of normalized columns within each $i$ have squared moduli with row and column sums at most one, by orthonormality. Fill any deficits by the outer product of the row and column deficits divided by their common total. The resulting doubly stochastic matrix is a convex combination of permutations. All coefficients are nonnegative, and summing over $j$ cancels cross terms. We conclude
$
 4 q <= (b_0+k b_1) max_(pi,rho) sum_a (g(x_a,y_(pi(a)))+f(x_a,y_(rho(a)))) ,
$
where $D(x,y)=1+x y+k(x+y)$, $g(x,y)=x y/D(x,y)$ and $f(x,y)=1/D(x,y)$. This step has a factor of two from the two Fourier signs. The continuous original inequality extends to singular maps by density.

#pagebreak()
== Two permutation choices
If both permutations agree the sum is at most two. Otherwise the expression has the form
$
  g(x,y)+g(u,v)+f(x,v)+f(u,y) , quad 0<v<=y .
$
The two terms using $u$ sum to at most $max(v/(v+k), 1/(1+k y))$. Indeed divide these terms respectively by the two proposed endpoints. Their sum is at most one after clearing denominators, with nonnegative gap numerator $u(y-v)(1-k^2)$.

For the second endpoint use $f(x,v)<=1/(1+k x)$. It suffices to show
$
  g(x,y)+1/(1+k x)+1/(1+k y)<=2 .
$
At fixed $x y=z^2$, $g$ is largest at $x=y=z$. If $k^2 x y>=1$ the last two terms sum to at most one. Otherwise their sum decreases with $x+y$ and is largest at equality. After clearing denominators at equality the residual factor is $k(z-sqrt(2))^2$, using $1-4k^2=2 sqrt(2) k$. For the first endpoint use $g(x,y)<=x/(x+k)$ and apply the same result to $1/x,1/v$. These scalar bounds are formalized in #source("formal/StockWeights.lean")[StockWeights.lean].

Summing the record inequality on the two normalized comparison states gives $p F<=(1+k)/2=0.62940952 dots$.

== A complete separable channel
We now give a lower bound for separable operations. The maps below are seeds. Only their scaled and averaged effects together constitute an instrument. Let $t>1$ satisfy $t^2=(9+sqrt(105))/6$. Each of $A,B$ uses diagonal weights $X$ on its label and stock bit, meaning amplitudes equal the nonnegative square roots of the respective entries. Laboratory $C$ is idle. Laboratory $D$ maps $|j a b⟩$ to $(-1)^(j a b) sqrt(Z_(a b)) |j⟩$. The first seed has
$
  X=mat(t,1;0,t), quad Z=mat(0,t;t,1) .
$
Afterward $A$ flips its stock output if $i=0$. The second seed uses $X=Z=I_2$ as arrays of entries and makes no flip.

For both seeds average over independent stock signs, applying the same sign at the two endpoints of a stock. This dephases the input effect on the stock indices at $D$. Also average over independent simultaneous bit flips of both copies of $i,a,b$. Compensate a flip of $i$ by $Z$ on the $j$ input at $D$. All these pre-operations stabilize the source.

#pagebreak()
== Verifying completeness
Multiply the averaged effects by eight for the first seed and four for the second. Each is diagonal, with entries indexed by the number of disagreements among the three input comparisons $i_A=i_B$, $a_A=a_D$ and $b_B=b_D$. The value at $j$ has no effect and the $C$ wire is unconstrained.

#smalltab[
#table(columns:(1.6fr,1fr,1fr,1fr,1fr),align:center,
 top([Disagreements],[0],[1],[2],[3]),
 [First effect],[$1+3t^2$],[$2t(1+t^2)$],[$3t^2$],[$2t^3$],
 [Second effect],[$1$],[$0$],[$1$],[$0$])
]
For instance the first row is
$
 sum_(i,a,b) X_(i a) X_(i xor e_i,b) Z_(a xor e_a,b xor e_b) ,
$
with $e$ indicating disagreements. The second is half that sum for its own arrays. On the source, the first seed has three aligned terms, each of amplitude $t$ before the common factors, and one orthogonal term. The second seed has two aligned unit terms. With the same effect scaling the overlap contributions are $9t^2/4$ and $1/2$ respectively.

Put $L=2t(1+t^2)$, and combine the two scaled instruments with weights $1/L$ and $1-(1+3t^2)/L$. Both weights are nonnegative. Every diagonal is at most one and the entire matched sector has total weight one. Complete the channel by product Kraus maps for each remaining computational diagonal, outputting any fixed product state. These residual maps vanish on the source. Thus the achieved squared fidelity is
$
  F_"seed"=1/2+(3t^2-2)/(8 t(1+t^2))=0.62644451356 dots .
$
All diagonal entries are also recomputed as coefficient lists in #source("verification/gap.py")[gap.py]. The seed construction does not give an implementation by classical communication. In particular its improvement over S10 is not evidence that further rounds of classical messages can achieve the same gain.

#sub[*Where the gap stands.* In the three-stage class the optimum is $0.598076 dots$. The unrestricted deterministic #locc optimum lies between that value and $0.629410$. The complete separable optimum lies between $0.6264445$ and $0.629410$. S12 proves equality with the lower construction for an additional class of complete instruments.]

#pagebreak()
= S12. Exactness with commuting stock effects
We call a product Kraus family commuting on the stock inputs if, on each record, $X_0,X_1$ commute and $Y_0,Y_1$ commute, using the matrices of S11. The eigenbases can vary between records. We assume the whole family is trace preserving and satisfies these conditions. Both seeds and their diagonal completion qualify.

== Three mismatch terms
Put $c=t/(2(3t^2+1))$ for the $t$ of S11. Then $(1+3c)/2=F_"seed"$. In the comparison replace $H$ by
$
 sum_i (X_i tensor Y_i + c (X_i tensor Y_(1-i)
 + "adj"(X_i) tensor Y_i + X_i tensor "adj"(Y_i))) .
$
For two dimensions $"adj"(X)=tr(X) I-X$. The three added terms are positive on each product effect. Their total record weights, including the original factors of $C,D$ and $1/16$, each sum to one. To check this, the first is the comparison with $upsilon$. For the other two apply the linear map $X mapsto tr(X) I-X$ on the corresponding stock matrix of the input effect before evaluating on $tau$. It is unital, so the sum follows by applying it to the identity resolution. Its extension need not be positive on arbitrary entangled effects. We use trace preservation here.

Take common orthonormal eigenbases. Write the eigenvalues as $x_(i a)^2,y_(i b)^2$ with nonnegative roots. At each index $a,b$ the diagonal denominator $H_(a b)$ is the sum of the matched products $x_(i a)^2 y_(i b)^2$ over $i$ and $c$ times the three mismatches, flipping one incidence of $i$, $a$ or $b$. The two permutation argument of S11 still applies with these denominators and with numerator $x_(i a)^2 y_(i b)^2$ for a chosen position of permutation $i$.

If the permutations agree, the sum is at most two. Otherwise the selected triples have even parity after relabeling a stock bit. For arbitrary $z_(a b)>=0$ define $alpha_(i a b)=x_(i a)y_(i b)z_(a b)$ on the even triples and $beta$ by the same expression on odd triples. It suffices to show
$
  (sum alpha)^2 <= 2(sum alpha^2+sum beta^2+c K) ,
$
where $K$ is the sum of the squared products with one disagreement. Indeed the right side is $2 sum_(a,b) H_(a b) z_(a b)^2$. Maximizing the squared linear form over these weights gives the desired sum of fractions by Cauchy–Schwarz. One may first take all entries positive and then use continuity.

#pagebreak()
== A four-vertex inequality
Label the even words by vertices $1,dots,4$ and the odd words by the vertex of their bitwise complement. Each of the twelve entries of $x,y,z$ occurs in exactly one $alpha_v$ and one $beta_u$, where $u!=v$. Assign the entry to the directed edge $u -> v$. This is a bijection since distinct even words differ in two positions. Thus $alpha_v$ is the product of incoming edges and $beta_u$ the product of outgoing edges.

The 24 one-disagreement products are precisely the transitive triangles $e_(i j) e_(i k) e_(j k)$ on three distinct vertices, where $e$ denotes edge weight. For example starting from $000$ and changing the $i$ bit only in $y$ gives the edges $110 -> 000$, $011 -> 110$, $011 -> 000$. Simultaneous bit relabelings of even parity and permutations of the three coordinates act as all vertex permutations, giving the whole list.

Order the $alpha$'s decreasingly and scale so $alpha_1 alpha_2 alpha_3=1$. Write $z=alpha_4<=1$ and $b=beta_4$. Since $product alpha=product beta$ we have $sum beta^2 >= b^2+3(z/b)^(2/3)$. For the six triangles omitting vertex four, each internal directed edge appears three times. Their squared products thus have geometric mean equal to the product of all internal edges, namely $1/b$. In the six triangles with vertex four as source, each edge out of four occurs four times and each internal edge once. The analogous mean is $b$. Hence $K>=6(1/b+b)$.

At fixed product of the two largest $alpha$'s their equalization increases $(sum alpha)^2-2sum alpha^2$. As a function of their sum $x$ the variable part is $-x^2+2x(alpha_3+z)$, and even at equality $x>=alpha_3+z$. We now have $(s,s,s^(-2),z)$ with $s>=1$, $z s^2<=1$. Subtract the resulting expression from $3+6z-z^2$. The difference is
$
 (s-1)^2/s^4 (3s^2+2s+1-2z s^2(2s+1)) >= 0 ,
$
since the bracket is at least $(s-1)(3s+1)$.

Finally let $C(b)=2b^2+12c(1/b+b)-3$. Then
$
 b C(b)=(b-1/t)^2 (2b+12c t^2)>=0 .
$
Use $3t^4-9t^2-2=0$ for the identity and $24c>=2$. Write $b w^3=z$. If $z>w^2$ then $w<1$ and $b>1$, so $z-w^2<=(b-1)w^3<=b-1$. But $C(b)>=2b^2-1>=6(b-1)$ in this case. Thus always $C(b)>=6(z-w^2)$. This proves the required inequality. See #source("formal/Triangles.lean")[Triangles.lean] for the scalar steps. After summation of the three mismatch terms, the complete commuting optimum is exactly $F_"seed"$. A general change of basis by congruence, as used in S11, need not preserve these added terms. This is why the commuting hypothesis matters.

#pagebreak()
= S13. Finite inventories in every common dimension
For $d>=2$ put $chi(s)=exp(2 pi upright(i) s/d)$ and
$
  |P_d⟩=1/d sum_(i,j in ZZ_d) chi(i j) |i i j j⟩ .
$
The inputs are $n$ copies of $P_d$, $a$ Bell links $A D$ and $b$ links $B D$. The request is $x$ links $A B$ and $y$ links $C D$, all of local dimension $d$. All five counts are nonnegative integers. The sites can process all their own registers jointly. Define
$
  t=min(y,n), quad z=a+b-t, quad
  f=n+min(a,b,z,z/2), quad L=y-t+max(0,x-f) .
$
#result[Theorem 3][Every separable instrument satisfies $p F<=d^(-L)$. A deterministic two-source-at-a-time construction attains $d^(-ceil(L))$. This is the stabilizer optimum in prime dimension. The general bound is attained for integral loss and for all losses in square dimension. In every remaining case a deterministic local protocol strictly improves on the rounded value.]

== The C rank and the individual cuts
Set $I=d^n$, $U=d^a$, $V=d^b$, $X=d^x$, $J=d^t$, $e=y-t$. On a fine product record the $C$ output lies in a subspace of dimension at most $J$. Extend to dimension $J$ and choose coordinates on $C$ and their conjugates on the corresponding $D$ target register. Replace $C,D$ by the compressed maps, projecting $D$ also. The original squared overlap equals the compressed one times $d^(-e)$, and the compressed record probability can only decrease. This applies to the weight of every comparison state below as well. We may choose these subspaces separately on every record since they are output contractions.

Write $q$ for the compressed squared overlap including probability and $p_l$ for the original record probability. Across $A$ and $B$ the rank bound gives
$
 q<=p_l min(1, I U/X, I V/X) .
$
It remains to prove the two prices $I U V/(X J)$ and $I sqrt(U V/J)/X$ after summation over records. The first uses a Fourier contraction. The second uses three matrices in series and accounts for the half-integral loss.

== Fourier comparison
Use one normalized comparison state with the two cluster letters dephased in every copy, repeated as in the source. Replace all four ends of the two kinds of stock by completely mixed independent registers. Write $A_i,B_i,C_j,D_j$ for maps with the indicated cluster strings fixed. Here $i,j$ range over $ZZ_d^n$. The input normalization is $1/(I sqrt(U V))$.

#pagebreak()
For fixed $i$ the remaining columns of $A_i,B_i$ are indexed by stock letters $u,v$. Contract over the $A B$ target index with no normalization to obtain the array $R_i=A_i^T B_i$ on $u,v$. Likewise $W_j=C_j^T D_j$ reshaped on $u,v$ uses the $C D$ index. In these conventions the compressed overlap is
$
 q=abs(sum_(i,j) chi(i dot j) sum_(u,v) R_i(u,v) W_j(u,v))^2/(I^2 U V X J) .
$
The Fourier matrix has squared operator norm $I$ in any dimension, by character orthogonality. Thus the numerator is at most
$
 I (sum_i norm(A_i)^2 norm(B_i)^2) (sum_j norm(C_j)^2 norm(D_j)^2) .
$
The two sums multiplied and divided by $I^2 U^2 V^2$ give exactly the compressed record probability on the comparison state. The original effects sum to at most identity, so $sum_l q_l<=I U V/(X J)$.

== Three matrices in series
Contract the normalized input with the compressed $C,D$ maps and the normalized $C D$ target bra. The result before applying $A,B$ is a coefficient matrix $H$ on their input registers. The $C D$ input reduction $rho$ is separable. Indeed summing the repeated $i$ letter removes coherence between different $j$'s, and the two stock registers at $D$ are maximally mixed. Local filters preserve separability. The overlap of a product vector with a rank-$J$ Bell target gives
$
  norm(H)^2 <= tr(K_(C D) rho K_(C D)^dagger)/J .
$
Let $R=A H B^T$ with singular values $s_l$ on this record. Then $sum s_l^2<=p_l$ and $X q=abs(tr R)^2<=(sum s_l)^2$, where in this paragraph the singular-value index is local to the record. We claim
$
  (sum s_l^(2/3))^3 <= norm(A)^2 norm(H)^2 norm(B)^2 <= D b ,
  quad D=I^2 U V/J .
$
Here $b$ is the original record weight on a second common state, maximally mixed independently at $A,B$ and equal to $rho$ on $C D$. The last inequality is the preceding separability estimate and the two input dimensions $I U,I V$.

For the first inequality start with ordered right singular vectors of $R$ for positive singular values. Apply $B^T$, orthonormalizing in order, and then do the same for $H$ on the resulting list. Each list is independent because the final images are. Applying $A$ to the last list gives an upper triangular coefficient matrix in the left singular vectors, by equality of the successive spans. The three upper triangular factors have Frobenius norms bounded by the three full norms. Their diagonal entries multiply to the singular values. Hölder on those diagonals proves the claim.

#pagebreak()
== The half price and an integer correction
Interpolation on the nonnegative list gives
$
  (sum s_l)^4 <= (sum s_l^2)(sum s_l^(2/3))^3 .
$
Thus $X q<=sqrt(D p_l b)$. Summing by Cauchy–Schwarz gives $X sum q<=sqrt(D p)$, where $p$ is total acceptance. Combining with the previous bounds and restoring $d^(-e)$ proves the upper bound in Theorem 3. For the eight-qubit example $D=8$, $X=4$ and $L=1/2$.

There is a useful strengthening for any integer $k>=1$,
$
  (2k+1)(sum s_l)^2 <= k(k+1) sum s_l^2 + (sum s_l^(2/3))^3 .
$
To see it, the zero case is immediate. Normalize $z_l=s_l^(2/3)/sum s_l^(2/3)$. Cauchy–Schwarz gives $(sum z_l^(3/2))^2<=sum z_l^2$. The remaining statement is
$
  sum_l z_l (1-k z_l)(1-(k+1) z_l)>=0
$
on the simplex. Minimize the left side with smallest support among minimizers. Holding the sum of two positive entries fixed, their contribution is affine in their product. If they differ, their product lies strictly between zero and the maximum. A minimum there would force constancy and permit eliminating one entry. Thus the positive entries are all $1/m$ for some integer $m>=1$. The value then is $(1-k/m)(1-(k+1)/m)>=0$.

Summing this strengthened estimate and choosing $k=floor(sqrt(D))$ yields
$
 p F<=d^(-e) (k(k+1)p+D)/((2k+1) X) .
$
At $p=1$ the numerator after subtracting $(2k+1)sqrt(D)$ is $(sqrt(D)-k)(sqrt(D)-k-1)$, strictly negative for nonsquare $D$. For the eight-qubit example this gives $0.7$, superseded by S11. See #source("formal/IntegerRank.lean")[IntegerRank.lean] for the simplex and interpolation steps, with the substitution $s_l=u_l^3$.

== Prime dimensions
The network source and target are stabilizer in prime dimension. By S1, the unconditioned upper bound implies a ceiling of $d^(-ceil(L))$ for the conditional fidelity of every nonzero stabilizer record, regardless of its probability. It is important here that we first force that record. A bound on $p F$ alone would not justify rounding $F$.

#pagebreak()
= S14. Reaching the rounded value and beating it
== Integer schedule
A cluster gives either $A B$ or $C D$ by measuring the other repeated letter. A cluster together with one of $A D,B D$ gives both desired links. For instance at $A$ subtract the cluster letter $i$ from its stock half and measure the difference. After the announced shift $D$ holds $i$ coherently and can remove the cluster phase locally. Fourier measurement of this extra copy and a linear phase correction at $A$ finish the conversion. Two stock links $A D,B D$ also give $A B$ by swapping. All are stabilizer operations for prime $d$.

Use $t$ clusters to supply $C D$ and the rest to supply $A B$. Pair as many of the $t$ as possible with one stock each, reserving
$
  s=min(a,b,floor(max(z,0)/2))
$
pairs of opposite stock types for swaps. This reservation leaves at least $min(t,a+b)$ individual stocks. The $A B$ count is $n-t+min(t,a+b)+s=floor(f)$. Discard excesses, replacing missing requested pairs by $|0 0⟩$. The squared overlap is exactly $d^(-ceil(L))$.

== Isolating one three-source problem
A nonintegral loss requires $z>0$ odd, $abs(a-b)<t$ and $x>f$. In particular $a,b,t>=1$ and $x>=2$. Put aside one cluster, one of each stock and the request for two $A B$ and one $C D$ links. The remaining instance has $z'=z-1$, $t'=t-1$, $f'=f-3/2$ and $L'=L-1/2$. To check the active minimum use $abs(a-b)<=t-1$. The integer schedule on the rest is now tight. On the reserved problem the rounded baseline is $1/d$, while the bound from S13 is $1/sqrt(d)$.

For $d=2$ one can use the rotations in S9 or just five $T$ states as in S17. In particular the smallest sufficient supply of $T$ states for a deterministic improvement is exactly five, by S3. The gain at every $p<=(6-sqrt(2))/8$ is also exactly the universal one. Tensor the S17 protocol with the tight integer schedule. This multiplies both $F$ and its baseline by $2^(-L')$. For $d>=3$ we give a different construction. Let $R_i times C_i$ be pairwise disjoint squares of sides $h_i>=1$ in the $d times d$ grid of stock letters, one for each $i in ZZ_d$. The sets of rows and columns are ordered, but need not be intervals. Write $H=sum_i h_i$. The achieved squared fidelity will be $H/d^2$.

#sub[*Why the square is useful.* Both stock addresses are at $D$. Their joint value identifies $i$ without reading either copy at the other sites. Once the phase has been removed, the local coordinates within the square form two equal-size links. Their common dimension is the amount available for swapping.]

#pagebreak()
== Coherent packing and a common outcome space
First bias $i$ to probabilities $h_i/H$. Use the $d$ cyclic translates of the desired diagonal filter as a complete instrument. Correct a shift on the two copies and compensate the induced linear phase on $j$. Conditional on $i$, filter each stock half at $A,B$ into the indicated rows and columns. The Kraus diagonal for translation $s$ is the indicator of the translated subset divided by $sqrt(h_i)$. Summing squared entries over the $d$ translations gives one for every input coordinate. On a uniform Bell pair each result has probability $1/d$, independent of $i$. Undo the translation at both ends. This leaves normalized rank-$h_i$ links on each side, coherently controlled by $i$.

At $D$ change the two stock addresses reversibly on their support to $(i,u,v)$, where $u,v$ are the positions in the square. Disjointness makes this an isometry. Remove the phase $chi(i j)$. Swap the two rank-$h_i$ links by a Bell measurement on $u,v$. To avoid revealing the size, use a common pair of outcomes $m,n$ modulo $K$, a common multiple of the $h_i$. On block $i$ use the Bell bra indexed by $m,n$ modulo $h_i$, times $h_i/K$, keeping $i$ coherent. Each Bell bra occurs $(K/h_i)^2$ times, so the instrument is complete on the support. Each outcome has probability $1/K^2$ in every block.

Correct the local Bell coordinates at $A,B$ controlled by their copies of $i$, and erase the copy at $D$ by a Fourier measurement with phase correction. The $C D$ pair is exact. The resulting $A B$ state is
$
  1/sqrt(H) sum_i sum_(u=0)^(h_i-1) |i u⟩ |i u⟩ ,
$
in the requested coordinates, so its squared overlap with $|Phi_(d^2)⟩$ is $H/d^2$.

== Choosing the squares
For $d>=4$ set $h=floor(sqrt(d))$ and take $h_i=h$, starting the row interval at $i$ and the column interval at $h i$ modulo $d$. If two row intervals meet, the starting points have a nonzero signed cyclic difference of magnitude at most $h-1$. The corresponding column difference has magnitude between $h$ and $h(h-1)<=d-h$, so the column intervals are disjoint. This gives $h/d$, exact for square $d$. At $d=3$ use the square on rows and columns $0,1$ and the two singleton cells $(2,0),(2,1)$. This gives $4/9>1/3$. These constructions prove Theorem 3.

#sub[*Scaling.* At half-integral loss and prime $d>=5$, the deterministic gain factor lies between $floor(sqrt(d))$ and $sqrt(d)$. The ratio grows unboundedly with $d$. Both absolute fidelities can decrease. At fixed $d$ the improvement in the logarithm of fidelity is at most one half in base $d$, independently of the inventory. #source("stabilizer_gap.py")[Finite schedules and bounds].]

#pagebreak()
= S15. Rates and the two-source restriction
Take $n=a=b=N$, $x=2M$, $y=M$. For $M<=N$ the loss in S13 is $max(0,5M/2-2N)$, and for $M>N$ it is $3M-5N/2$. Thus the asymptotic delivery rate is $4/5$ orders per batch, already achievable by two-source operations. For prime dimension the unit-order stabilizer optimum is $d^(-ceil(N/2))$. It agrees with the unrestricted optimum for even $N$, and the odd case has the strict improvement of S14.

== A comparison that allows changes of partition
Consider also the fourteen-qubit bridge of the companion #source("paper/blocks.pdf")[paper], with common dimension $d$ allowed. One batch has $2P,A D,B D,B C$ and an order asks for $2 A B,2 C D,A C$. Let $V_2$ be the largest probability-weighted squared fidelity when each product record splits into cells containing at most two input sources. Each target port is assigned to a cell. The partition and the port assignments can depend on the record. Completeness is imposed globally.

#result[Two-source formula][For all $d>=2$ and $N,M>=0$ the bridge satisfies
$
 V_2(N,M)=d^(-max(0,5M-floor(9N/2))) .
$
For the eight-input network $P,A D,B D$, with $M>=N$ requests for $2 A B,C D$, the analogous formula is $d^(-(3M-floor(5N/2)))$.
]

The lower bounds follow from the bridge pairing schedule in S7 of the companion paper and from S14, respectively. For the upper bounds, dephase both repeated cluster letters on every cluster while retaining each stock pair pure. Call the record weight on this common normalized comparison state $b$. For a single cell having $n$ clusters, $s$ stocks and $Y$ internal requested pairs we prove
$
 q<=d^(floor((3n+s)/2)-Y) b ,
$
where $q$ is squared overlap including probability for that cell. First assume all cell ports are internal.

With no stock, the two strings $i,j$ give four output arrays $A_i,B_i,C_j,D_j$. Contract on the $A B$ target index for each $i$ leaving the $A C$ indices open. The squared norm of the resulting array is at most $norm(A_i)^2 norm(B_i)^2$. Use the analogous estimate at $C,D$ and Fourier orthogonality to obtain $d^Y q<=d^n b$. With no cluster $p=b$. A single stock cannot join any requested sites. Two stocks in these locations can have rank above one on at most a single useful link after taking the appropriate cut, as detailed next.

#pagebreak()
== Completing the cell estimate
With two stocks, $A D|B C$ separates all three requested link types. Unless both stocks are $B D$, at most one input link crosses this cut, giving $d^Y q<=d b$. With only $B D$ stocks, every target pair touches $A$ or $C$, neither supplied. The $A C|B D$ cut counts the $A B,C D$ requests and the single-site cuts count those touching each empty site. More directly, the output factors across $A$, $C$ and the joint system $B D$. To bound its overlap with the unnormalized target by its norm, contract the two empty-site output tensors on the $A C$ target index and apply Cauchy–Schwarz on the remaining indices. This last argument works for any number of $B D$ stocks. For one $A D$ or $B C$ use $A D|B C$.

With one cluster and a stock $A D$ or $B C$, fix both cluster letters in the input. Each resulting word factors across $A D|B C$, where all $Y$ targets cross. Its squared overlap is at most $d^(-Y)$ times its mass. Sum the $d^2$ word amplitudes by Cauchy–Schwarz. For a $B D$ stock the two active columns are at $B,D$. Let $A_i$ be an array with indices $x,z$ for $A B,A C$, $B_i$ a matrix on $x,u$ with stock letter $u$, $C_j$ an array on $y,z$ for $C D,A C$, and $D_j$ a matrix on $y,u$. Put
$
  H=sum_i norm(A_i)^2 B_i^dagger B_i .
$
Use an invertible stock change compensated by the inverse transpose at $D$ to make $H=I_d$. Work first on the dense set with positive definite $H$. The Fourier contraction now gives
$
 d^Y q <= d (sum_i norm(A_i^T B_i)^2)
             (sum_j norm(C_j^T D_j)^2)/d^3 <= d^2 b .
$
Indeed the first sum is at most $tr H=d$, and $d^3 b=sum_j norm(C_j)^2 norm(D_j)^2$ in these coordinates. Extend by continuity.

For an external target pair, slice its two ports in the computational basis, omitting the Bell normalization. Contract the remaining coefficients over the equal-index edge. An array contraction along a graph in which each index occurs at exactly two sites has absolute value at most the product of Frobenius norms, by successive Cauchy–Schwarz (or merge adjacent tensors over all their common indices). Apply the cell estimate on every slice and sum the comparison masses over those slices. Restoring normalization charges a factor $1/d$ per external pair. Empty input cells are allowed. The floors sum to at most the floor of the sum. Multiplying the cell bounds, then summing over records on the common state, proves both formulas.

#pagebreak()
= S16. A smaller circuit and an operational test
== Compressing the five-$T$ filter
The construction in S6 exposes every resource state explicitly. The #source("circuits/five_grid.qasm")[grid circuit] realizes the same accepted state using ten active wires. It counts $T^dagger$ as one $T$ gate. Qubits 8 and 9 are the only helpers and begin in zero. No additional shared resource enters at handoff.

#image("figures/five-grid.svg",width:100%,alt:"Ten occupied sites on a three-column four-row square lattice. Seven neighboring gates prepare the input and seven act within the four laboratories.")
#cap[*Figure 3.* Static placement. An outline denotes a helper. Edges marked twice are used by two operations, and the other dark edges once. Color indicates the laboratory at delivery. The preparation routes the stock between 1 and 6 through a clean data register 0, then restores 0 by the third controlled addition before building the cluster.]

At $A$ first store $i xor a$ in the final stock wire. Use a single helper prepared as in S6 to filter that bit, with result $m$. At $B$ prepare a clean helper in $|+⟩$ for $b=0$ and $|0⟩$ for $b=1$. Add $i$ into the helper and read it as $k$. This is the two-column filter of S6 with the equal column probabilities already normalized. Correct both $i$ copies by $k$, apply $Z_j^k$, correct the stored parity by $m$ and the $D$ copy of $a$ by $m xor k$. Finally invert the stored parity at $A$.

At $D$ overwrite $a$ by $z=1 xor a xor b$, multiply by $(-1)^(j z)$ and apply a Hadamard on $z$ if $b=0$. Accept computational result zero on this wire. At $b=0$ the amplitude is $1/sqrt(2)$ for either $a$, and at $b=1$ the acceptance condition is $a=0$. This is exactly the normalized column test at $D$. Measuring $b$ in the $X$ basis and correcting its remote half completes the protocol.

Each zero-controlled Hadamard costs two phase gates and one controlled sign. Indeed $H=R_y(pi/4) Z R_y(-pi/4)$, and one local $Z$ changes the control sense of a controlled sign. Conjugating $T$ by the phase gate times $H$ gives the required positive rotation up to global phase. The inverse uses $T^dagger$. S6 and this implementation have identical successful states, including the coherent terms orthogonal to the target.

#pagebreak()
== What has to be trusted
A hardware demonstration would test a resource restriction on the processor given a trusted interface. The processor must receive exactly the declared quantum resources, with enforced locality after handoff. It may send classical messages only between laboratories. Extra entanglement, leaked verifier controls, operations across laboratories and a hidden quantum channel to a preparation device invalidate the inference. Emulating the laboratories on one chip requires a trusted partition and gate audit.

For a trusted source the verifier can use the state directly. For an untrusted density matrix on precisely the eight designated data ports, apply a fresh secret uniform element of the stabilizer group of $Psi$. The eight independent signs in #source("eight.py")[eight.py] select a product of the eight generators. Averaging kills every off-diagonal matrix entry in their common eigenbasis, because distinct eigenvalue strings are separated by a generator. All basis states are products of local Paulis applied to $Psi$. Thus the bounds hold for the mixture by absorbing these Paulis into the processor. This step assumes no quantum side information at the processor beyond the declared resources. Untwirled coherent deviations need not obey the same bounds.

Each attempt starts fresh in the quantum sense, without stored nonlocal or magic resources from other attempts. Classical history dependence is allowed. Lock every flag and correction frame, the output port assignment and the complete quantum outputs before the verifier draws any setting. Ready events must be logged in sequence. A loss after readiness is a failure, never a new skip. Keep the private keys and an auditable complete attempt log. A CSV alone cannot establish that the timing and isolation assumptions held.

== Independent output bases
For each of $(0,2),(1,3),(4,5)$ the verifier draws an independent uniform Pauli axis. On a Bell state orthogonal to the target at a single position, one of the axes passes and two fail. All these effects are diagonal in the Bell basis. If $m$ of the three pairs fail, draw an independent uniform integer $c$ in $0,1,2,3$ and pass if $c$ is below the entry at $m$ of $(4,0,2,1)$. A tensor Bell word with $w$ wrong pairs therefore passes with probability
$
  1/(4 dot 3^w) sum_(m=0)^w binom(w,m) 2^m (4,0,2,1)_m
 = cases(1 & w=0, 1/3 & w>0).
$
Linearity gives the effect $(I+2|Omega⟩⟨Omega|)/3$ for any state. This specializes the independent-basis rule in the #source("paper/blocks.pdf")[companion paper]. It uses trusted Pauli measurements and no entangled readout. The ceiling $2/3$ applies separately to the four-resource-qubit restriction, to the two-arbitrary-laboratory restriction, and to the absence of simultaneous nonstabilizer maps at $A,B,D$.

#pagebreak()
== Statistical specification
For the five-$T$ null use $(4+sqrt(2))/7$ on ready outputs. Counting every attempt, including losses, gives the stronger ceiling $(1+2 dot 19(2+sqrt(2))/128)/3 approx 0.671198$ by Theorem 2b. In fact the unconditioned pass weight is bounded by $(p+2p F)/3$ even when a processor declines to deliver some outputs. These ceilings refer to $T$ states with otherwise stabilizer processing. The three-stage and general rotation protocols are outside that null.

Predeclare the null, a nonnegative error allowance $epsilon$, the number of trials $r$ and, for a heralded test, a maximum number of attempts $N$. The allowance must upper bound any increase in conditional pass probability due to verifier imperfections. For example a uniform total variation bound on the distribution of the complete readout and postprocessing, conditional on the committed state and history, suffices. In a heralded experiment an unconditioned calibration error alone need not justify the same allowance after conditioning. The values below are illustrative choices, not measured error budgets.

For a ceiling $c$ use the smallest $k$ with
$
 sum_(j=k)^r binom(r,j)(c+epsilon)^j(1-c-epsilon)^(r-j)<=1/100 .
$
If no $k<=r$ works there is no rejection. Use the first $r$ ready trials, stopping at the attempt cap and declaring no rejection if fewer are obtained. The type-I bound is unconditional. Conditional on earlier history, the chance of a pass at the next ready trial is bounded by $c+epsilon$ after summing over all possible intervening skips. Missing trials at the cap may be padded with zeroes for this domination argument. Sequential coupling to independent uniforms, or induction on the binomial recursion, bounds the upper tail by the expression above. Conditioning the final analysis on acquiring the full sample is not required and can invalidate the bound.

For independent identical attempts with readiness probability $a$ and true conditional pass probability $s$, the power is
$
  pr("Bin"(N,a)>=r) pr("Bin"(r,s)>=k) .
$
For all attempts take $a=1$ and $N=r$. The implemented tail uses integer arithmetic on rational inputs. Irrational ceilings are rounded up, and the ideal design powers use enclosing rationals. The power model is distinct from the validity argument.

#sub[*Example.* For the ten-wire circuit take $r=1800$, $N=6000$, null $2/3$ and $epsilon=0.01$. At least 1,265 passes are needed. Ideal power exceeds $0.99994$. At the illustrative noise point on the next page it falls to $0.91519$. Do not choose the sample, allowance or comparison after seeing outcomes.]

#pagebreak()
== Noise sensitivity
Model each single- and two-qubit gate, including preparation, by an independent nonidentity Pauli fault uniform on three or fifteen possibilities with rates $p_1,p_2$. Every reported measurement bit is independently flipped with probability $e$, including feed-forward and readiness. Include final basis-rotation error in the readout rate. No idle, routing beyond the specified gates, crosstalk, reset, leakage or coherent errors are inferred from this model. The private Pauli layer is included. It acts on the honest prepared stabilizer mixture with a random number of noisy pulses. We average over all 256 masks.

#image("figures/five-power.svg",width:100%,alt:"Power at fixed 2000 attempts declines with the two-qubit gate error. A rotational herald retains more power at the chosen noise point.")
#cap[*Figure 4.* Null $2/3$ plus $0.01$, significance $0.01$, $p_1=0.0002$ and $e=0.005$. Curves use independent attempts and probabilities rounded to parts per million. The marked slice at $p_2=0.003$ is tabulated below using probabilities truncated at parts per billion. These are predictions, with no hardware shots.]

#smalltab[
#table(columns:(2fr,.75fr,.75fr,.88fr,.88fr,.95fr,.95fr),align:(left,center,center,center,center,center,center),
 top([Processor],[$r$],[$k$],[$a$],[$s$],[Ideal power],[Model]),
 [All attempts],[2,000],[1,403],[1],[0.69016],[0.99896],[0.14163],
 [Five $T$, 13 wires],[600],[433],[0.33677],[0.71252],[0.98670],[0.32810],
 [Five $T$, grid],[600],[433],[0.33642],[0.71712],[0.98670],[0.42226],
 [Heralded rotations],[900],[642],[0.50172],[0.73383],[0.99969],[0.92267])
]
The table compares fixed designs at the same attempt cap. Only the middle two have the exact five-$T$ budget. The last row is useful when the objective is a violation with fewer attempts. It does not test the exact cost of a specified physical gate. The best design can change under different noise and timing budgets.

== A stronger null on the same ports
To test the five-$T$ budget itself, take deterministic rotations as the alternative. Theorem 2b lowers the all-attempt ceiling from the S5 estimate of $0.701184$ to $0.671198$. At 1% significance and $epsilon=0.01$, with 1,200 attempts the threshold drops from 891 to 856 passes. Ideal power rises from $0.21689$ to $0.93197$. At the noise point above, power with the new threshold is only $0.04338$. With 2,600 attempts the new threshold is 1,827. Power is then $0.08643$ at that point and $0.93118$ for $(p_1,p_2,e)=(0.0001,0.001,0.002)$. Both triples are illustrative. The power gain from the sharper theorem does not guarantee a feasible test on a particular device.

#pagebreak()
= S17. Circuits for the complete tradeoff
== What is optimized
Throughout S17–S22 the source and the order are the eight input and six output qubits of Theorem 2. Put $t=sqrt(2)$, $v=t-1$, $Z=8(1+v^2)$. Write $q=p F$ for the probability-weighted target overlap. Rejecting everything gives $(0,0)$. Number the four nonzero points in the table of Theorem 2b in order of increasing $p$. The endpoints of every segment are feasible. To obtain an intermediate point, choose the whole protocol by an independent coin before the run. If a segment starts at $p_i$ and ends at $p_(i+1)$, use its right endpoint with probability $(p-p_i)/(p_(i+1)-p_i)$.

There is no expectation-value budget. Even the least likely path may consume at most five copies of $|T⟩$. The locations can depend on the transcript. All branches return ordinary classical information, and an acceptance decision precedes any verifier choice.

== Recovering a further quarter of the runs
The first vertex uses #source("circuits/five_grid.qasm")[the grid circuit] of S16. Its first three flags set local frames. Write the six output labels as $|i alpha⟩_A |i b⟩_B |j⟩_C |j⟩_D$. For each of the eight frame choices the other value of the row flag gives, up to a common phase and scale,
$
 sum_(i,j) (-1)^i ( |i 0, i 0,j,j⟩ - v (-1)^j |i 1, i 0,j,j⟩ )
 + 2 sum_j (-1)^j |0 0, 0 1,j,j⟩ .
$
For a direct check, at the row test the $b=0$ amplitudes acquire opposite signs on the two row values. Their relative sign is $(-1)^(i+alpha)$. The earlier phase removal leaves $(-1)^(alpha j)$ on these terms. At $b=1$ the only surviving word has $i=alpha=0$. These expressions also follow by applying the gates in file order.

In #source("circuits/five_reuse.qasm")[five_reuse], measure $alpha$ and $b$ on this path and accept also when $b=0$. Apply $Z$ to the first qubit of $A$ and, when $alpha=1$, flip the measured $A$ output and apply $Z$ to the output of $D$. The first $A B$ pair and the $C D$ pair are perfect. The other two qubits are $|0 0⟩$. The contribution is
$
 Delta p=(2+2v^2)/Z=1/4, quad Delta q=1/8 .
$
The remaining weight $4/Z$ is rejected. No further entangling gates are needed. Since $Delta q=Delta p/2$, the full second segment attains the general bound of Theorem 1.

#pagebreak()
== A different pair of filters for frequent delivery
Use #source("circuits/five_all.qasm")[five_all] or #source("circuits/five_split.qasm")[five_split]. The layout has eleven occupied sites on three rows of four, with wire labels and local sites given by
$
 mat(10,1,6,8; 4,0,5,7; dot,2,9,3) quad
 mat(A,A,D,D; C,A,D,D; dot,B,B,B).
$
The preparation reuses wire 0 first for $j$ and then for $i$. A Hadamard between the two uses creates $(-1)^(i j)$. This costs five nearest-neighbor two-qubit gates before handoff. The new helpers at $D,B,A$ are wires 8, 9 and 10.

First $D$ prepares $|1⟩$ for $a=0$ or $|+⟩$ for $a=1$ on a helper, coherently. Add $b$ into the helper and measure. A one result is corrected by flipping both copies of $b$. Then $B$ prepares $|0⟩$ for $b=0$ or $|+⟩$ for $b=1$, adds $i$ into the helper and measures. A one result requires flipping both copies of $i$ and removing $(-1)^j$ at $D$. Each conditional preparation uses a $T^dagger$, a controlled sign and a $T$ with Clifford basis changes. Their amplitude tables, suppressing a factor $1/t$ at each, are
$
 D_(a b)=mat(0,t;1,1), quad B_(i b)=mat(t,1;0,1) .
$
At $A$ replace $a$ by $r=i xor a$ on the second output. Add $r$ to a helper prepared with one $T$ in the normalized state proportional to $(1,v)$ and measure, obtaining $m$. In the original order $i,a,b$ the resulting arrays are
#smalltab[
#table(columns:(1.25fr,1fr,1fr,1fr,1fr,1fr,1fr,1fr,1fr),align:center,
  top([$m$],[000],[001],[010],[011],[100],[101],[110],[111]),
  [0],[0],[$t$],[$t v$],[$v$],[0],[$t v$],[0],[1],
  [1],[0],[$t v$],[$t$],[1],[0],[$t$],[0],[$v$])
]
Each word still carries $(-1)^(i j)$. Summing over the two earlier flags, each squared array entry has probability equal to that entry squared divided by $Z$. The first path has probability $(3+5v^2)/Z=(8-t)/16$.

If $m=0$, flip $r$, add phase $(-1)^(j(1+a+b))$ at $D$, and measure its two stock qubits in $X$. Correct the signs on the other copies. This aligns precisely the odd words. Their sum is $t+t v+1=3$, so this path gives $9/(4Z)$ in joint score.

#pagebreak()
== Separating one low-fidelity outcome
If $m=1$, measure $r$ at $A$ and restore its wire to zero. Since $i=a xor r$, applying $(-1)^(j(a+r))$ at $D$ frees the $C D$ pair. Erase $b$ in $X$ at $B$ and reset its wire. Its sign can be removed at $D$. Erase the stocks at $D$ in $X$. The $a$ sign is known on $i$ up to the measured bit $r$. The last $b$ sign is considered below. Two qubits now carry the product $|0 0⟩$. For coherent amplitudes $(u_0,u_1)$ on the remaining $A B$ pair, the joint numerator in units of $1/(4 Z)$ is $|u_0+u_1|^2$, averaging any remaining Fourier signs with their original common scale.

*Return every output.* At $r=0$ the two amplitudes are $(t v,v)$ up to phase. The numerator is one. At $r=1$ the two possible signs give $(t+1,t)$ and $(t-1,t)$ after correction. The two unnormalized scores average to $((2t+1)^2+(2t-1)^2)/2=9$. The sum over all paths is
$
 q_4=(9+1+9)/(4 Z)=19(2+t)/128>1/2.
$
The two sign probabilities need not agree. The average just taken is of squared _unnormalized_ contractions including the Fourier factors.

*Split the last path.* When $r=1$, before erasing $b$, let $B$ measure $i xor b$ using its reset helper. The even outcome has equal weights $(t,t)$ and the odd one has only a unit entry for $i=0$. The same corrections work up to a global phase. Rejecting the latter removes probability $1/Z$ and score $1/(4 Z)$. Thus
$
 (p_3,q_3)=(1-1/Z,18/(4 Z)).
$
The last slope is $1/4$. The worst-case numbers of two-qubit gates after handoff are eight for the all-attempt circuit and nine for the split circuit. Each gate joins adjacent sites of one laboratory.

#sub[*Implication for the inventory in S13.* In dimension two an integral loss $L$ leaves no deterministic gap, even for separable operations. For nonintegral $L$, S14 isolates the eight-qubit order. Five $T$ states improve the deterministic value by a factor of at least $2 q_4$. Four arbitrary local qubits cannot help. For $0<p<=p_2$, multiplying this instance by the exact schedule on the remaining inventory attains the upper bound of Theorem 1. The two later slopes in Theorem 2b are specific to the stated eight-qubit input.]

#pagebreak()
= S18. Reducing an adaptive protocol to two checks
== Why a finite problem is possible
A coordinate useful for the converse is $q-l p$, for $0<=l<=1/2$. Rejecting an outcome sets its contribution to zero. A protocol in which no refined record has $F>1/2$ scores at most $1/2-l$. Call a nonzero refined record with $F>1/2$ _improving_. Location choices and later settings may depend on all earlier classical messages.

Apply the isometry description of S5 at each laboratory separately. Treat its original data as an open input, alongside any extra $T$ states supplied so far. Include the known local stabilizer ancillas in the isometry. A measurement either has a fixed outcome on its local code, gives an independent fair bit with a Clifford change of isometry, or adds one commuting Pauli check on the local inputs. Newly requested resource wires extend earlier checks by identities. Refine all discards. This is the local version of the stabilizer measurement normal form. Compare #arc("2011.11651")[Heimendahl et al., Theorem 4] and #arc("0908.0838")[Campbell and Browne].

This also gives a general finiteness observation. For fixed input and output dimensions and a fixed budget from a finite list of resource states, resample locally fair bits classically and absorb Clifford changes into later checks and terminal maps. Along a record, the number of checks added is at most the total number of original qubits plus supplied qubits. There are finitely many actions of this kind, including resource assignments. Terminal Clifford isometries between the finite codes and the prescribed outputs form a finite set up to scalar phase. Conversely these trees use local code measurements, Clifford decoding and classical communication. Thus the region of $(p,q)$ with free classical mixing is a polygon. For stabilizer endpoints and $T$ states its vertices lie in $QQ(sqrt(2))$. This observation alone gives an impractically large search.

== Structure on an improving record
Let $m_L$ denote the number of $T$ slots at laboratory $L$ along this record. All five slots must be used by S3, with $A,B,D$ nonempty by S7. Put
$
 d=(2,2,1,3), quad d'=(2,2,1,1).
$
The local output maps, with the slots open, must have full row rank. Otherwise stabilizer flatness and the target cut at that laboratory give $F<=1/2$. Thus their signed input checks $R_L$ have ranks $d_L+m_L-d'_L$. Work with binary Pauli labels except when choosing eigenvalues.

#pagebreak()
== Two restrictions and a way to force outcomes
No nonzero member of $R_L$ can be supported just on the resource slots. Such a check would project the local resource onto a nonzero code. Decoding that code and supplying its state on at most $m_L-1$ qubits, with a Clifford encoder, would reproduce the same refined output. One may fix the resource placement on this path and postselect the path. This contradicts S3. Consequently restriction of $R_L$ to its data labels is injective.

Let $R=⨁_L R_L$ and $G$ be the data stabilizer of $Psi$. For a prefix group $R'$ of the local checks define
$
 K(R')={u in R' : u_"data" in G}.
$
Project these labels onto the resource slots, taking signs from the known data state. The resulting checks are exactly the global logical checks of S5. Indeed expansion of the commuting projectors and expectation over $Psi$ kill every other Pauli. A pure data relation in $K(R')$ contributes an identity. Its sign must be consistent for a nonzero path. If the image is $S'$, the compressed effect is
$
 2^(dim K(R')-dim R') P_(S')
$
apart from the scalars of the fair outcomes. This gives the same rule when all unused slots are formally present with identity action.

At the end, S4 forces $eta=1$, $dim S=2$. In fact the rank-one row requires $h=2$ and cannot have $eta 2^(-h)=1/2$. For a rank-two improving row $h=1$. Thus the target belongs to the global image, and the preimage ray $t_0$ gives the target exactly on this record.

#sub[*Forcing lemma.* Suppose we first impose just a subspace $J$ of $R'$ containing $K(R')$. The remaining signs can be forced locally on the resulting state. In fact, modulo already imposed checks, any next independent check has data label outside $G$ plus the span of their data restrictions. Since $G=G^perp$ for the symplectic form, a member of $G$ commutes with all imposed checks and anticommutes with the new one. It fixes the preceding state and its Pauli factors are local. They exchange the two outcomes. The same argument, or the dual linear system, relates sign assignments on $J$ that agree on $K(R')$. This works on the actual input without any operation on an unrequested resource.]

Equivalently, write $f(g,u)$ for the commutation sign of $g in G$ with $u in R'$. It is multiplicative in each input. A desired change of signs is a character $chi$ on $R'$ trivial on $K(R')$. Sum $f(g,u) chi(u)$ over both inputs. Summing over $g$ first gives $|G| dot |K(R')|>0$. Summing over $u$ first would give zero if no $g$ implemented $chi$. See #source("formal/Projection.lean")[Projection.lean] for this argument.

#pagebreak()
== Retaining physical siblings
Consider a node immediately before the second global logical check, with an improving descendant. Pick a descendant of maximum refined fidelity, across both signs. Use the signed local groups on that path through the check. Lift the first logical check from its own prefix and a second independent check from this one. The lifts are elements of the corresponding $K(R')$. Their data labels $k_1,k_2$ are independent in $G$ by local injectivity. Write
$
 K=Span(k_1,k_2).
$
We show in S19 that, on $A,B,C$, the restrictions of these lifts to the slots span dimension $m_L$. This uses only the terminal two-check flag. There is then no kernel on these laboratories for the projection from local checks to slots. A pure data relation could be supported only on $D$. The data state is maximally mixed at $D$, so it has no such relation. The two lifts therefore span $K(R')$.

Form $J$ from the individual local factors of the two lifts. They are commuting elements of the local groups. All five slots must already be present, since the two checks together touch every slot. For either sign, impose only $J$ with the specified global signs. The forcing lemma lets us implement the rest of the original prefix at no cost on this state, followed by the local Clifford isometries. The sign probabilities at the split are proportional to the two projected squared norms. This follows from the compressed effect, since the two projectors at the measurement have the same prefactor. Neither this argument nor the bound on recovery requires the original protocol to have used a particular ordering of local measurements.

On the chosen sign, all further refined fidelities are bounded by the chosen maximum. We may credit that value on the whole sign since it exceeds $l$. On its sibling we allow an arbitrary free continuation on the state just constructed, including different local settings and rejection. S20 bounds this continuation.

At the *first* logical check we will use the same argument with just one lift if it is visible on all five slots. These statements concern actual subtrees. We average over earlier fair choices. We do not condition the recovery bound on any later favorable coin. Branches with no improving descendants cost at most $1/2-l$ per unit of probability. This convention also covers stopping before either check.

#pagebreak()
= S19. Which physical filters survive?
== Group the five slots before lifting
This section gives two small finite checks. #source("verification/five_labs.py")[five_labs.py] implements both using binary spaces. First take each of the 126 oriented rank-two improvements of S4, including multiplicity. Partition the five slots among three or four nonempty sites. The target ray in the slots has checks $T_0$.

+ If a three-dimensional complement of $S$ in $T_0$ has commuting restrictions at every site, exclude the partition. Indeed complete these restrictions locally to maximal commuting groups. Choose signs giving a product of local stabilizer rays with nonzero overlap with $t_0$ by taking a nonzero coefficient in that basis. Imposing $S$ leaves exactly $t_0$, contradicting $F_0=1/2$ by S1.
+ In the remaining 324 cases with some noncommuting restrictions of $S$, there are at least two sites with just one slot and a noncommuting pair. A site of $A,B,C$ with one slot has only one local check, so this is impossible.
+ In all other cases the restrictions of $S$ at each site span a commuting space of dimension $m_L$. For each of the three nonzero elements of $S$, record its weight on that site, negating the weight if the local expectation vanishes. Omit zero restrictions. The only lists are $(1,1)$, $(1,1,2)$ and $(-2,2,2)$. These correspond respectively to a single axis, two separate axes, and a Bell basis.

#smalltab[
#table(columns:(1.3fr,2.1fr,1fr),align:center,
 top([Slot sizes],[Bases at two-slot sites],[Count]),
 [$2,2,1$],[Bell, Bell],[72],
 [$2,2,1$],[Bell, separate],[180],
 [$2,1,1,1$],[Bell],[60])
]
For the last row, each of the three single sites has a different nonzero kernel in $S$. Write $L_0$ for the direct sum of the local commuting spaces. Checking all 32 members of $T_0$ gives $dim(T_0 inter L_0)=3$. Each nonidentity member of this intersection has weight at least three. Hence the ray has four terms of equal modulus on an affine plane in the local readout coordinates. Its projection onto any paired site is bijective. Otherwise a nonzero diagonal constraint would be supported on that pair alone.

#pagebreak()
== Lifting to the data
At laboratory $L$ let $U_L$ span the data restrictions of $K$ and put $U=⨁_L U_L$. Each $U_L$ is commuting because the factors including the slots commute and so do the slot restrictions. By injectivity, $dim U_L=m_L$ on $A,B,C$. At $D$ the dimension can be larger by one, in which case the local lifts contain a unique data-only check $h$. Otherwise write $h=0$ for the identity. We have $U inter G=K$ by the absence of pure data relations in S18.

In simultaneous local eigenbases, the checks of $J$ read out the slots coherently. With $h$ imposed when present, every assignment of the five data readouts satisfying the two relations in $K$ occurs with equal squared mass in the source. This is the projector expansion or, equivalently, the uniform stabilizer measurement rule. At a given data label, the joint checks fix a complete local basis vector in the slots. Copy its label back by a local Clifford to clear those slots. This leaves the original data weighted by the corresponding slot amplitudes.

Now use $t_0$ as the slot input. The two global relations agree with its signs. Its four terms impose just one more parity $pi in U$ modulo $K$ and $h$. The phases are removable by a diagonal Clifford on one paired site. In fact stabilizer amplitudes on two independent binary coordinates have phases $upright(i)^(c_0+c_1 x+c_2 y+2c_3 x y)$, as follows from two Pauli translations of the affine support. That site's readouts give both coordinates. This correction only changes the choice of subsequent Clifford isometries.

Thus $Psi$ projected by $h$ and $pi$ must admit the exact target on the chosen record. On $A,B,C$ the local checks already exhaust $R_L$. The remaining maps there are Clifford unitaries. Every nonidentity data stabilizer supported on $A B C$ after the projections must therefore be trivial on $C$ and nontrivial on both $A,B$. It survives any map at $D$. In particular $pi$ must anticommute with $X_(A i) X_(B i) Z_C$ and commute with $Z_(A i) Z_(B i)$, since both stabilizers involving $C$ from this pair and its product must disappear.

#sub[*Why use the preimage?* The code test gives a necessary exact conversion on a fictitious stabilizer input. The physical input need only beat fidelity $1/2$. The exact test removes configurations without assuming the protocol outputs a perfect state on any physical trial.]

#pagebreak()
== Reproducible plane census
Order the data wires as $i,a;i,b;j;j,a,b$. Use the eight generators
#align(center)[#text(font:"DejaVu Sans Mono",size:10pt)[
  ZIZIIIII   XIXIZIII   IIIIZZII   ZIIIXXII \
  IZIIIIZI   IXIIIIXI   IIIZIIIZ   IIIXIIIX
]]
Enumerate two-planes of their span by ordered nonzero labels $u<w<u xor w$ with a fixed binary encoding. Require local commutation. Form $U$ from the restrictions. Its dimension is five or six. Require nonzero restrictions at $A,B,D$ and $U inter G=K$. For dimension six require dimension two at $D$ and try every nonidentity $h$ in that local space. Compute the slot sizes by subtracting the possible extra dimension at $D$. Distinct single sites must have distinct kernels after quotient by $h$.

Try one representative of every nonzero coset for $pi$ and use the two commutation tests above. For an unsigned stabilizer space $G'$ and a measured label $v'$ the new space is $(G' inter (v')^perp)+Span(v')$. Apply this twice and test the restrictions of all elements supported on $A B C$. The census starts with 10,795 planes. It tests 1,548 parities after the two commutation rules and leaves exactly the following orbits.
#smalltab[
#table(columns:(.62fr,1.15fr,1.15fr,1.15fr,1.15fr,.57fr),align:center,
 top([Single],[First in $K$],[Second in $K$],[$pi$],[$h$],[Size]),
 [A],[ZZZIIIZI],[IIIZIIIZ],[ZZIZIIII],[I],[9],
 [B],[IZIIIIZI],[ZIZZIIIZ],[IZZZIIII],[I],[9],
 [D],[ZIZIIIII],[IZIZIIZZ],[ZZIZIIII],[I],[9],
 [D],[ZZZZIIZZ],[XXXXIZXX],[YYXXIIII],[IIIIIIZZ],[36])
]
Here strings are unsigned. The orbit check tries the six permutations of the three axes on each stock link, acting at both ends. A Clifford and its complex conjugate preserve that Bell pair. Signs are absorbed into readout labels. Compare the entire set of triples $(K,h,pi mod (K+Span(h)))$, not just its size.

For the first three rows write the data labels as $x,y,z$, a permutation of $i,a,b$. The single site reads $x xor y$. The paired sites read $(x,z)$ and $(y,z)$ up to invertible local coordinate changes. For example with single $A$ use $x=i,y=a,z=b$. The selected parity is $x xor y xor z$ up to a constant.

#pagebreak()
== The fourth row and its extra bit
This row needs care before the first check. Use Bell coordinates at $A$ and $B$. The first local bits are $r=i xor a$ and $beta=i xor b$. Fourier transform the remaining $i$ at each end with output bits $s,u$. At $D$ compute $e=a xor b$ and Fourier transform $a$. Its transformed label is fixed to $j xor s xor u$. Add $j$ to this label. After removing the local phases $(-1)^(r s+beta u)$ the result, up to normalization, is
$
 sum_(r,s,u,e,j) (-1)^(r j+e u)
 |r s⟩_A |(r xor e) u⟩_B |j⟩_C |j,(s xor u),e⟩_D .
$
Indeed substitute $i=a xor r$ and sum over $a$ in the three Fourier factors. The two local Pauli coordinates at the paired sites are $Z Z$ and $X X$. The data-only check reads $e$.

After both lifts we may fix $e=0$ by the sign rule of S18. The readouts have the previous form with $x=s,y=u,z=r$ and lone site $D$. The remaining state differs from the ordinary $D$ row by keeping just $s xor u$ at $D$ in place of both $s,u$. The ordinary row can simulate this after *any* weighting on $r,s,u$. Compute the parity at $D$, erase the extra copy of $s$ by measuring in $X$ and correct its sign at $A$. Consequently every recovery bound for the ordinary row applies. Before fixing the second lift one cannot assume that $e$ has been measured. S21 keeps its coherence.

== Amplitude lists
The three kinds of readout in the partition census give, up to a common factor for each list and permutations,
$
 (1,v), quad (1,v,v,v^2), quad (0,1,1,t).
$
A visible single axis can be taken to $Z$ with the other visible component along $X$, giving the first list. For a Bell basis take the two visible products to $X X,Y Y$ by local coordinate changes. The Bell coefficients of two $T$ states are proportional to $1,-upright(i),t,0$ after a common phase. The three nonzero phases can be cleared by a diagonal Clifford. All permutations of four labels are affine. The readouts are local linear functions of the data, so these phases can be removed on either sign without extra magic.

#pagebreak()
= S20. A bound on every second split
== Mark the first check
Use the three local lists $a,b,c$ of S19, with $a$ the single and at least one of $b,c$ from a Bell basis. Put
$
 w_(x y z)=a_(x xor y) b_(x z) c_(y z), quad
 n(w)=sum_(x,y,z) w_(x y z)^2 .
$
The slot ray has equal moduli on the four terms of the prescribed parity. Its overlap formula in S1 gives the following bound by the triangle inequality,
$
 f(w) = 1/(4 n(w)) max_(k=0,1) (sum_(x xor y xor z=k) w_(x y z))^2 .
$
We keep all permutations for which $f(w)>1/2$, even if some omitted phase condition would exclude them. The counts sorted by increasing $f(w)$ are $16,32,48,8$. These four values agree with the four improving fidelities of S4 for $F_0=1/2$.

Let $r,(x,z),(y,z')$ be the readouts before imposing the relations. Up to known offsets the two relations are $z=z'$ and $r=x xor y$. There are three possible nonzero first checks. Preserve its sign and reverse the other independent sign by a translation of local list indices as follows.
#smalltab[
#table(columns:(.45fr,1.6fr,1.8fr),align:center,
  top([Type],[First relation],[Translation for the sibling]),
  [0],[$z=z'$],[Flip $r$ in $a$],
  [1],[$r=x xor y$],[Flip $z'$ in $c$],
  [2],[$r=x xor y xor z xor z'$],[Flip both bits in $c$])
]
All choices giving those global signs are equivalent by S18. Write $w'$ for the resulting opposite array. The share of the chosen sign is $s=n(w)/(n(w)+n(w'))$. The expectation of the signed first check is
$
 (2(n(w)+n(w')))/(norm(a)^2 norm(b)^2 norm(c)^2)-1 .
$
Indeed the full slot basis has 32 labels, and the two eight-label slices exhaust the first sign. Translate the three bits and exchange $A,B$ when identifying opposite states. These changes preserve the task, with a $Z$ correction for a change of $i$. Trying all choices for which bit is $i$ gives 59 distinct marked cases with 50 different opposite arrays.

#pagebreak()
== The recovery problem
For an opposite array put the indices back in data order $i,a,b$ and write its entries as $u_(i a b)$. It suffices to start from
$
 |psi(u)⟩=sum_(i,a,b,j) (-1)^(i j) u_(i a b) |i a,i b,j,j a b⟩ ,
 quad N_0=2 n(u) .
$
Here and below we use unnormalized states. For each $l in {0,1/4,(4t-3)/6}$ compute an upper bound $U_l(u)$ on the best $q-l p$ after dividing by $N_0$. The second split contributes at most
$
 s (f(w)-l)+(1-s) U_l(w') .
$
The physical argument for this expression is S18. In particular the second term charges for the whole adaptive protocol on that sign. Assigning full credit on one sign does not give the other sign another resource budget.

== States of the recursion
Use local commuting input checks at each site as in S18. At $A,B$ keep the unmeasured code or one signed Pauli check. At $D$ keep zero, one or two checks. At $C$ initially keep the full qubit. Later rank losses are bounded below. At each state a next measurement may be any independent commuting Pauli at any of the three stored sites. Add its two signed descendant values. Maximize over all choices, including a terminal decision. Ignore deterministic outcomes. Locally fair outcomes give convex mixtures and cannot raise this maximum.

The table sizes are $31 times 31$ at each of $1+126+1260$ stored $D$ spaces. To construct the last group, for a signed first check use every commuting independent label modulo it. There are 15 choices with two signs. Each final group has three possible first checks. All choices are retained in the recursion. The common indexing gives no advantage to a preferred measurement order.

For a terminal record let $N$ be the squared norm after the stored projectors. The value of accepting with joint numerator $Q$ is $Q-l N$, and rejection gives zero. An accepted output on $D$ needs at least two checks since its output dimension is two. At two checks the free maps of full local rank just choose Clifford frames on the codes. The next two pages give the terminal rules including every possible loss of rank.

#pagebreak()
== Terminal frames
Suppose $C,D$ have full output rank and both $A,B$ are unmeasured or both have one check. In ket conventions, let $U$ and $V$ be the unnormalized input arrays obtained by pulling the two Bell targets back through their Clifford frames. The Bell normalization factors are separated. The score is the maximum of
$
 Q=1/8 abs(sum_(i,a,b,j) (-1)^(i j) u_(i a b) U_(i a,i b) V_(j,j a b))^2 .
$
Conjugating the entire scalar does not affect the answer. For $C D$ use an orthonormal pair of logical codewords at $D$ and any one-qubit relative Clifford, 24 choices. At full $A B$ rank $U$ ranges over the 11,520 two-qubit Cliffords modulo global phase. They can be enumerated as the maximally entangled four-qubit stabilizer rays.

For one check at each of $A,B$ insert a one-qubit relative Clifford between the two code isometries. To see sufficiency, examine the $2 times 2$ contraction of the two output embeddings on the unnormalized Bell bra. It has operator norm at most one and stabilizer vectorization when nonzero. At rank two it is proportional to a Clifford. At rank one it is proportional to an outer product of stabilizer vectors. The latter, with unit norm, is a Clifford on each side of $(I+Z)/2$ and hence an average of two Cliffords. The squared modulus of a linear functional cannot exceed its maximum on these alternatives. The projected mass $N$ is independent of the frames.

When only one of $A,B$ has made a check, measure the matching transposed output Pauli at the other end before scoring. Taking the matching outcome preserves the overlap and can only decrease the cost $l N$. The other outcome can be rejected. This option is already included in the recursion. The argument requires $l>=0$.

#sub[*Local code construction.* Choose a commuting logical $Z$ outside the checks. One of its eigenstates in the code and the result of applying an anticommuting logical $X$ form the two columns. All changes of logical Pauli coordinates and signs are included in the relative Clifford. #source("verification/five_codes.py")[five_codes.py] checks the column projectors and enumerates signed codes directly.]

#pagebreak()
== Rank losses and the last two sites
If either $A,B$ drops to rank one, the target overlap is at most $1/4$ times that record's mass. The same holds if at least one of $A,B$ has rank at most two and at least one of $C,D$ has rank one. To see the product of the two losses, project the target onto the corresponding local output spaces on the two disjoint Bell factors. Thus $(1/4-l)_+ N$ bounds any continuation after either loss. A constant times mass has the same sum after any complete measurement. It suffices to include this bound at the nodes with one check at each of $A,B$ and two at $D$.

If the $C D$ pair loses rank while both $A,B$ remain full, match the one-dimensional stabilizer output on the other end as in the preceding page. The two local input bras are stabilizer bras. On summing out $j$, the scalar multiplying $u_(i a b)$ is
$
 sum_j (-1)^(i j) c_j d_(j a b) .
$
This is a stabilizer tensor on $i,a,b$ up to scale, hence flat in modulus on an affine support $L$. If zero it contributes nothing. Otherwise the $A B$ labels are mutually orthogonal for distinct words. The triangle inequality and the Bell normalization give the ceiling
$
 c(u)=max(1/4, max_(L,U)
 (sum_((i,a,b) in L) u_(i a b) abs(U_(i a,i b)))^2 /
 (8 sum_((i,a,b) in L) u_(i a b)^2)) .
$
Skip zero denominators. There are 51 nonempty affine supports and 35 distinct restricted Clifford modulus patterns. Round $c(u)$ *up* to the next multiple of $1/2048$, allowing equality. Insert the corresponding $(c(u)-l)_+ N$ at the full $A B$, two-check $D$ nodes. It covers earlier rank loss at $C$ as well, by the same mass identity. This rule includes subsequent losses at $A,B$.

In particular the recursion need not enumerate further measurements on the lost subspaces, and imposes no deadline on classical communication. At a given price the result is a certified upper bound. Individual recovery entries need not be attainable. The four circuits establish tightness only after the aggregate comparison.

#sub[*A cross-check.* At price zero the cases attaining the claimed global ceiling all have first type 0, first tag zero, $s=(8-t)/16$, $f=(81+45t)/248$ and recovery bound $(35+15t)/124$. Their weighted average is $19(2+t)/128$. A separate bound is needed on one type of first check.]

#pagebreak()
= S21. The opposite sign of the first measurement
== When this estimate is needed
No improving leaf has first tag $+5$ by S5. Its opposite, of tag $-5$, can have improving descendants of first types 1 and 2. If type 1 occurs anywhere below this particular first split, use one such descendant to choose coordinates. Type 1 acts on all five slots in this case, so the placement is fixed already. The following estimate also covers a different choice of second check on another branch. If only type 2 occurs, the trivial ceiling on the positive sign will suffice in S22.

Choose the local slot axes of the first check to be $Z$, with positive expectation, and clear phases by Clifford changes. Each resource has coordinates $(1,v)$ up to scale. One slot is read against the single data bit $x xor y$. On each paired site only a parity of two slots is read, against $x$ or $y$. The forcing lemma allows the local signs on the global $+5$ branch to be chosen as all agreements. Decode the parity on two slots and factor out $v$. The unmeasured qubit is then in the unnormalized vector
$
 d_0=(1+t,t-1)^T, quad d_1=(1,1)^T, quad
 norm(d_0)^2=6, quad norm(d_1)^2=2 .
$
In particular the first readout leaves a coherent attachment at *each* paired site. The other weight is $w_(x y)=v^(x xor y)$. Put $T'=10+6v^2$, so $sum_(x,y) w_(x y)^2 norm(d_x)^2 norm(d_y)^2=4 T'$.

== A comparison for an arbitrary acceptance decision
Let $rho$ be this normalized state in the coordinates used below. For a positive comparison operator $tau$, let $b_tau$ denote the mass of a fine product record on $tau$. We prove that on the actual state the joint numerator $Q$ for this record is at most $b_tau/4$ and that $tau>=c rho$. With $b=tr(tau)/4$, summing on accepted records and charging for rejected mass gives
$
 q<=min(p/2, b-c(1-p)/4) .
$
Here $p,q$ are conditional on the first sign, and the first term uses S5 for the actual continuations. Include all discarded outputs in a trace-preserving completion. These comparisons need no fixed continuation or bound on the number of later rounds.

#pagebreak()
== A lone slot at A or B
By symmetry use $A$ and $x=i,y=a$. Give $B,D$ arbitrary local operations so they can recreate the normalized attachments from the data labels. It now suffices to use the original data words of $Psi$, with amplitudes $(-1)^(i j) u_(i a)/(2 sqrt(T'))$, where
$
 u=mat(3,s;s,1), quad s=sqrt(3) v.
$
In this representation dephase $i,j$ but retain the pure stock on $b$. In each block replace $u_i u_i^T$ on the repeated $a$ label by $M_i$, using the two rows of $u$ as column vectors. Use the same overall density factor $1/(4 T')$. Set
$
 R=12.730, quad H=2.306, quad W=3.414, quad
 M_0=mat(R,R s/3;R s/3,H), quad M_1=mat(H,W s;W s,W).
$
Both matrices are positive definite, with $u_0^T M_0^(-1) u_0=9/R$ and $u_1^T M_1^(-1) u_1=1/W$. The trace is $(R+2H+W)/T'=20.756/T'$. For the normalized source vector $psi$, $⟨psi|tau^(-1)|psi⟩=2(9/R+1/W)<2$ on the support. The factor two counts $j$. Hence $tau>=rho/2$.

Use the maps $A_i,B_i,C_j,D_j$ of S11, and write $X_i=A_i^dagger A_i$, $Y_i=B_i^dagger B_i$. With $∘$ denoting entrywise product put
$
 K=sum_i (M_i ∘ X_i) tensor Y_i, quad
 h_i=Vect(I_4)^T (A_i tensor B_i) "diag"(u_i tensor bold(1)_2) .
$
Here $h_i$ is a row. The definition of $tau$ gives
$
 4 T' b_tau=sum_j norm(C_j)^2 norm(sqrt(K) D_j^T)^2 , quad
 32 T' Q=abs(sum_(i,j) (-1)^(i j) h_i D_j^T C_j)^2.
$
Cauchy–Schwarz and the two Fourier signs yield
$
 Q<=b_tau/4 sum_i norm(h_i K^(-1/2))^2 .
$
Use inverses on supports. The terms of $K$ contain the corresponding rows in their supports, as is also seen in the two cases that follow.

#pagebreak()
== Two possibilities at the single site
The input effect at $A$ is proportional to a stabilizer projector. Fixing $i$ in both indices of that projector retains only group elements acting as $I,Z$ on this qubit and substitutes $(-1)^i$ for $Z$. The nonzero compressions have the same rank since only signs can change. Thus either both $X_i$ have rank at most one, or each is scalar times identity, possibly zero.

*Rank at most one.* For a given $i$ keep just its term in $K$, which can only increase the squared dual norm. Write $A_i$ as a unit column times a row. Its row entries act diagonally on $M_i$ in the retained term and occur also in $h_i$. Cancelling them bounds the dual norm squared by
$
 u_i^T M_i^(-1) u_i .
$
Indeed the remaining contraction on $b$ is the pairing of the unit column with the columns of $B_i Y_i^(-1/2)$, of norm at most one. Zero diagonal entries merely restrict the dual optimization to a subspace. Summing gives $9/R+1/W<1$.

*Scalar effects.* Absorb each positive scalar into $Y_i$ and normalize the $A_i$ columns. Diagonalize the two $Y_i$ by simultaneous congruence on the $b$ stock as in S11. Only the diagonal entries of $M_i$ survive. The squared column pairings are bounded using a permutation for each $i$, exactly as in S11. For the same permutation the bound is at most $9/R+1/W$, since each matched position gives a weighted average of the two corresponding ratios. For crossed permutations let $x,y$ be the two ratios of the eigenvalues at $i=0$ to those at $i=1$. The bound is at most
$
 underbrace((9x)/(R x+H)+1/(H x+W), <=0.7767)
 +underbrace(s^2 (y/(H y+W)+1/(R y+H)), <=0.2233) .
$
For the first inequality clear both denominators. The resulting quadratic has positive leading coefficient and negative discriminant. For the second all three coefficients are positive, using $s^2=3v^2$. Singular cases follow by continuity in the scalar effects and the $B_i$ maps in the original record inequality. These tests use exact decimal rationals. #source("formal/Projection.lean")[Projection.lean] also proves the two scalar bounds.

This proves the comparison at $A$ and $B$. The erasure of the normalized attachments in this argument is only a mathematical change of representation. To bound the $+5$ sign by $1/2$ per accepted record we still use S5 on the original protocol.

#pagebreak()
== A lone slot at D
Write $s,u$ for the paired labels and $r$ for the common bit (formerly $a,b,i$ in the ordinary row). On the ordinary row the source after the first sign is proportional to
$
 sum_(r,s,u,j) (-1)^(r j) w_(s u)
 |r s,d_s⟩_A |r u,d_u⟩_B |j⟩_C |j,s,u⟩_D .
$
On the fourth row of S19 use the analogous expression with an extra sum over $e$, second label $|beta u,d_u⟩_B$ with $beta=r xor e$, last label $|j,e,s xor u⟩_D$ and extra phase $(-1)^(e u)$. The squared normalization constants before division are $16 T'$ and $32 T'$, respectively.

Keep the attachments in both states. In their density operators replace $w w^T$ on the four labels $s u=00,01,10,11$ by
$
 M=1/100 mat(142,48,48,116;48,77,36,138;48,36,77,138;116,138,138,342).
$
In the ordinary case also dephase $r$. In the fourth case keep every coherence. In both cases $tr(tau)=20.82/T'$, since the relative trace weights of the four diagonal entries are $9,3,3,1$. The leading principal minors verify $M >= (4/3) w w^T$. For any positive operator, dephasing a binary label retains at least half that operator in positive order, by averaging with a sign conjugation. These comparisons give $tau>=(2/3)rho$.

== The last two output qubits
For a fixed product map define, with $a$ now the pair of remaining data labels at $D$,
$
 V_r(a)=sum_j (-1)^(r j) C_j tensor D_(j,a), quad
 g_r(a)=⟨Phi_2| V_r(a)⟩ .
$
The array $g$ is zero or proportional to a three-qubit stabilizer ray. It is a contraction of stabilizer maps and a binary Fourier transform. For full rank $C$, the change $r mapsto r xor 1$ is a traceless Pauli on the $C$ output since $C$ is proportional to a Clifford. Project $V$ onto the Bell vector and its orthogonal Pauli translate. Its Gram matrix therefore dominates the sum of the Gram matrices of $g_r(a)$ and $g_(r xor 1)(a)$, jointly on all indices. At rank one of $C$ the Bell bra has norm $1/sqrt(2)$ on the output support, so twice the Gram matrix of $g$ alone is a lower bound.

#pagebreak()
== Matrix comparison on the ordinary row
For fixed $r$ the columns of $A_r$ and $B_r$ include the attachments. For example column $s$ is $A|r s,d_s⟩$. Write $X=A_r^dagger A_r$ and $Y=B_r^dagger B_r$. Each is, up to scale, a two-qubit stabilizer projector compressed onto the two columns $|s,d_s⟩$. Fixing $r$ is a stabilizer contraction. Allow the two sites and both values of $r$ to choose independently.

For a matrix $N$ on the two output label sets put
$
 J(X,Y,N)=norm(A_r N B_r^T)_"tr"^2 .
$
Here the trace norm is the sum of singular values. This bounds $|tr(A_r N B_r^T)|^2$, the unnormalized $A B$ contraction. It depends only on $X,Y$, since the squared singular values are the eigenvalues of $X N Y^T N^dagger$. In dimension two this gives
$
 J=tr(X N Y^T N^dagger)+2 abs(det N) sqrt(det X det Y).
$
For $a=(s,u)$, $a'=(s',u')$, define
$
 E(X,Y;g)=sum_(a,a') M_(a a') X_(s s') Y_(u u')
 sum_(k=0)^1 overline(g_k(a)) g_k(a') .
$
By the Gram bound and positivity this is a lower bound on the comparison weight of the block, with the common normalization omitted.

For each $g$ find the smallest $alpha_r$ on the grid $0,1/1000,dots,1$ such that for *all* $X,Y$
$
 J(X,Y,w ∘ g_r) <= alpha_r E(X,Y;g).
$
There are 39 nonzero compressed matrices up to positive scale. The largest $alpha_0+alpha_1$ over the 1,080 joint rays is $998/1000$. No division by a possibly zero response is required. Clear the square root by testing the sign of the proposed remainder and then squaring. When $C$ has rank one use the single-slice test with the other slice zero. These rays also occur on the list. The factor of two in the Gram bound then allows $alpha_r=1/2$ for each slice.

Cauchy–Schwarz applied to the sum of the two contractions, with these $alpha_r$, gives $Q<=b_tau/4$. The factor $1/4$ is the squared Bell normalization at $A B$. Normalizations of $C D$ are already included in $g$.

#pagebreak()
== Matrix comparison with the extra bit
Now retain $e$ coherently. The two column indices of the local maps are $r s$ and $beta u$, with $e=r xor beta$. Their Gram matrices $X,Y$ are compressions of three-qubit stabilizer projectors onto $|r s,d_s⟩$ or its analogue. Keep all projector ranks up to four. Define two $4 times 4$ matrices
$
 (E_k)_(r s,beta u)=(-1)^(e u) g_(r xor k)(e,s xor u), quad k=0,1.
$
If $C$ has rank one replace $E_1$ by $E_0$. Put $N_(r s,beta u)=w_(s u) (E_0)_(r s,beta u)$. Use $J$ with these full column sets. The exact check is
$
 J(X,Y,N) <= sum_(a,a') M_(s u,s' u') X_(r s,r' s') Y_(beta u,beta' u')
 sum_(k=0)^1 overline(E_k(a)) E_k(a') ,
$
where $a=(r,s,beta,u)$ and likewise for $a'$. The right side follows from the Gram bound, now across *all* the labels. This one inequality gives $Q<=b_tau/4$. The trace norm bounds only the scalar contraction with the $A B$ Bell vector, so allowing arbitrary relative output frames here is valid.

The 1,173 distinct nonzero compressed effects up to scale have ranks one through four with counts $516,602,12,43$. We can omit rank one on either side. Then trace norm squared is Frobenius norm squared, which is bounded by the $E_0$ term since $M>=w w^T$.

== Reducing the 1,080 rays
For fixed $s,u$ write $(E_0)^(s u)$ as a matrix on $r,beta$. Flipping both fixed bits conjugates this matrix by $Z$. Thus we can act on $r$ by $U_s=Z^s U Z^s$, or on $beta$ by the corresponding $U_u$. This preserves the defining relation, and the full action is Clifford since $Z U Z U^dagger$ is a Pauli up to a power of $upright(i)$. It permutes the allowed compressed effects. For two distinct Gram components require $U X U^dagger=plus.minus X$ in single-qubit Pauli notation, since the second component simultaneously flips $r,beta$. The sign cancels. At rank one of $C$ this restriction is unnecessary.

#pagebreak()
== Orbit and trace-norm checks
Generate the restricted group using $X,Z,(I+upright(i) X)/sqrt(2)$ and the full group using the Hadamard and phase gates. We also allow interchange of $A,B$, common conjugation of all entries, and multiplication by $(-1)^(s+u)$. The comparison matrix has the required interchange symmetry. #source("verification/five_compare.py")[five_compare.py] maps back to the ray labels using the blocks with $u=0$ and checks closure on the 1,080 rays. This gives 38 orbits for two Gram components and 12 for the repeated component. In each orbit test all $657^2$ pairs of retained effects.

Let $z$ be the proposed right side for $J$. Write $p_0,q_0,r_0,d^2$ for the four elementary symmetric functions of the squared singular values, with $d>=0$. They can be obtained by contracting the corresponding minors of $X$ and $N Y^T N^dagger$, by Cauchy–Binet. Let $m$ be the minimum rank of $X,Y,N$. Test $z>=m p_0$ first. If this fails put $x=(z-p_0)/2$. Check $x>=0$. It suffices that $x^2 >= binom(m,2) q_0$ by Cauchy–Schwarz on pair products. Of the full table, 307,074 cases need this second test and 5,968 need the next step.

Write $y$ for the sum of all six pair products of the four nonnegative singular values, including zeros. The desired inequality is $y<=x$. The elementary identities give
$
 y^2=q_0-2d+2 sqrt((p_0+2y)(r_0+2d y)), quad q_0>=6d .
$
For example the radical is the product of the sum of the singular values and the sum of their triple products. Squaring that product gives the expression shown. If $q_0=0$ there is nothing to check. Otherwise the right side is nonnegative and concave for $y>=0$ and strictly positive at zero. Hence it suffices to test
$
 x^2-q_0+2d>=0, quad
 (x^2-q_0+2d)^2>=4 z (r_0+2d x).
$
Both are comparisons of $a+b d$ with zero in which $a,b,d^2 in QQ(sqrt(2))$. Resolve signs before squaring. All tests pass. #source("formal/Comparator.lean")[Comparator.lean] checks the scalar implication, including zero singular values.

#pagebreak()
= S22. Assembling the upper boundary
== Integer computation
The terminal Bell scores of S20 have denominator dividing 256 over $ZZ[sqrt(2)]$. To reproduce them, restrict the $A B$ arrays to $U_(i a,i b)$ and the $C D$ arrays to $V_(0,0a b)+(-1)^i V_(1,1a b)$. Each eight-entry pattern, with its common phase removed, consists of Gaussian units and zeros times one scalar. The squared entry moduli are integral multiples of $1/8$ and $1/4$, respectively. This follows also by flat support of the projected stabilizer tensors. There are 1,081 normalized patterns including zero on each side. The score uses the product of the squared entry scales divided by eight.

The mass has denominator dividing 16 from the three commuting projectors, and just four for unmeasured $A,B$. Thus the rounded support rule with denominator 2,048 fits a common scale of 8,192. Clear the denominator of $l$ separately. #source("verification/five_recovery.py")[five_recovery.py] uses only signed integer arrays for the Bell maximizations. The coefficient magnitudes of the eight input entries are at most ten. Before squaring, each of the real and imaginary parts of the phase-pattern dot product has both coefficients bounded by 80. The largest extra multiplier after forming a squared modulus is $(8192/256) dot 8 dot 16$.

For additions and comparisons encode $a+b sqrt(2)$ by $a D+b N$ with
$
 (N,D)=(768398401,543339720), quad N^2-2D^2=1 .
$
This order test is exact on the required range. At both embeddings the squared mass of every input is below 1,024. In either embedding a score before price subtraction lies between zero and the corresponding mass, by the same projector calculations with conjugated real weights. For the price $(4t-3)/6$, clearing the denominator gives a factor at most $6+3+4t<16$ in absolute value. The same bounds survive summation over disjoint outcomes and selection of a candidate, including the constant-times-mass rules.

Consequently each scaled coefficient has magnitude at most $16 dot 8192 dot 1024<D/2$. In a difference the error of the integer encoding relative to $D$ times the exact number is below $1/2$, since $|N-D sqrt(2)|=1/(N+D sqrt(2))$. Distinct pairs cannot tie by coprimality. The coefficients can be recovered by reducing modulo $D$. No floating-point maximum is used.

#pagebreak()
== Exact maxima for a marked second split
Use $[a,b,d]=(a+b t)/d$, $t=sqrt(2)$, $l_*=(4t-3)/6$. The table gives the maximum of the S20 bound over each type and signed tag. The counts are for distinct marked cases after the specified symmetries. Each entry conditions on the first sign.
#smalltab[
#table(columns:(.38fr,.38fr,.43fr,1.65fr,1.3fr),align:center,
 top([Type],[Tag],[No.],[$l=1/4$],[$l=l_*$]),
 [0],[$-4$],[6],[$[3729,1792,24576]$],[$[90,-53,192]$],
 [0],[0],[11],[$[6,19,128]$],[$[19,-12,24]$],
 [0],[$+4$],[4],[$[11702,4827,81920]$],[$[422,-279,480]$],
 [1],[$-5$],[7],[$[845,1055,7936]$],[$[34,-19,62]$],
 [1],[$-4$],[6],[$[3729,1792,24576]$],[$[90,-53,192]$],
 [1],[0],[8],[$[3718,3261,32768]$],[$[100,-61,192]$],
 [2],[$-5$],[7],[$[3763,8263,63488]$],[$[154,-97,186]$],
 [2],[$-4$],[3],[$[1101,1408,12288]$],[$[132,-79,288]$],
 [2],[0],[7],[$[2583,896,16384]$],[$[132,-85,192]$])
]
The type 0, tag zero row gives the two desired supporting values. All other rows with first tag different from $-5$, and the option $1/2-l$, lie below them. It remains to average the two signs of a visible weight-five first measurement. The negative sign has probability $P=(8-t)/16$.

If type 1 is possible, its row dominates the negative side. On the positive side maximize $min(p/2,b-c(1-p)/4)-l p$ as in S21. Both prices lie between $c/4$ and $1/2$. The maximum occurs at the intersection $p=(b-c/4)/(1/2-c/4)$. The larger of the two comparison bounds comes from lone $A$ or $B$. The two resulting averages over the signs are
$
 [52766,55633,512000] < [6,19,128], quad
 [7626,-4063,24000] < [19,-12,24] .
$
If only type 2 is possible on the negative side, combine the better of its row and $1/2-l$ with $1/2-l$ on the positive side. The averages are at most $1/4$ and $[43,-28,48]$, respectively. Thus the two supporting inequalities hold at every first split and after averaging. With S5 and S17 this proves Theorem 2b. At $p=1$ the last support gives $19(2+t)/128$ directly.

#pagebreak()
= S23. Reproducibility and relation to other work
== Checks that address different failure modes
#smalltab[
#table(columns:(1.1fr,2.65fr),align:left,
 top([Artifact],[Check and scope]),
 [#source("verification/magic.py")[Pauli census]],[All four-input flags in the two nontrivial partitions. On five inputs, the rank comparison and the oriented enumeration of every remaining case.],
 [#source("verification/five_basis.py")[Graph eigenbasis]],[Independent orbit traversal and amplitude calculation including all cases already resolved by cuts. The code also recomputes the signs used in S5.],
 [#source("verification/four_ports.py")[Local map at D]],[Compares row-reduced spaces with local Clifford orbits. This is a check on the classification in S7.],
 [#source("verification/gap.py")[Finite instances]],[32,768 small inventory and order vectors, 159 packing dimensions, 18,009 integer-rank tests, both separable seeds, the 24 triangles and the readout rules.],
 [#source("verification/qiskit_eight.py")[Qiskit branches]],[All recorded mid-circuit outcomes on the ideal source for each circuit and each of the 27 basis settings, including a predetermined mask per setting. Checks 6,720 unnormalized vectors across the four circuits.],
 [#source("verification/eight_density.py")[Forward densities]],[Full density-matrix propagation entered separately from the OpenQASM files. All masks and both true and recorded outcomes are integrated. Forty comparisons with #source("eight_noise.py")[reverse Pauli propagation] agreed to within $5 times 10^(-14)$.],
 [#source("formal/README.md")[Lean files]],[FiveT, ParityNorm, StockWeights, Triangles, IntegerRank, Frontier, Comparator and Projection address selected steps in S5, S10–S13 and S17–S22. No claim is made that all reductions or the full paper are formalized.])
]
The reference run requires only the Python standard library. State-vector and density comparisons, the separate graph basis calculation and Lean are additional runs. See the repository instructions for versions and commands. All artifacts share an AI origin. Agreement between methods is not an independent human review.

== How arithmetic enters
The method here treats a network contraction as a multilinear map on local tensors. In the small-resource regime, contracting all fixed stabilizer factors leaves an incident pair of binary subspaces and a short list of signed quadratic-field amplitudes. A second integer effect is visible in S13–S15. The continuous bound for a contraction can have a half-integer exponent, whereas a realizable stabilizer overlap has an integer exponent. The routing protocol exploits this gap. This is the connection with the arithmetic tensor geometry project. The original #link("https://github.com/openai/math/tree/main/preprints/Arithmetic-tensor-geometry-December-11-2026")[spectral results] enter other papers in the series. The proofs here use the specified contractions, standard symplectic methods and the inequalities given here directly.

#pagebreak()
== Rebuilding the five-state boundary
The four vertices provide both quantitative predictions and checks on normalizations. Use #source("five_frontier.py")[five_frontier.py] for the optimal conditional fidelity at a specified delivery rate or the largest delivery rate at a fidelity threshold. For instance, $F>=3/5$ gives $p<=5(sqrt(2)-1)/4$. The bound is attained by choosing the first two circuits before the run, with probability $(11sqrt(2)-14)/2$ on the second. Decisions use arithmetic in $QQ(sqrt(2))$. Decimal entries are for display.

#smalltab[
#table(columns:(1.1fr,2.65fr),align:left,
 top([Boundary check],[What to reproduce]),
 [#source("verification/five_exact.py")[Amplitudes]],[All 368 fine records from five programs, keeping the subnormalized vector of every nonzero result. Verify the masses, joint scores and resource counts.],
 [#source("verification/qiskit_all.py")[Separate simulation]],[Three new programs. Compare 224 ideal records, then 4,968 ready vectors over 27 measurement settings.],
 [#source("verification/five_labs.py")[Physical restrictions]],[Check the possible laboratory assignments and the two-dimensional subspaces in the source. Rebuild the marked arrays and the list of 50 recovery problems.],
 [#source("verification/five_codes.py")[Frames] and #source("verification/five_recovery.py")[recursion]],[Generate signed codes and Clifford frames. Check both sibling signs, all available local measurement orders and each price in S22.],
 [#source("verification/five_compare.py")[First measurement]],[Rebuild the comparisons at the positive sign. Check the compressed operators, orbit covers and polynomial tests of S21.],
 [#source("verification/five_optimum.py")[Final bounds]],[Combine the two sides at each node and compare the resulting supporting lines with the delivered scores.])
]
The default test suite requires only the standard library and uses the #source("verification/five_bounds.json")[stored table] for the two large computations. To reproduce the full upper bound run #raw("python verification/five_optimum.py") separately with NumPy. It regenerates those entries from the definitions and checks equality with the table. The separate #source("verification/five_audit.py")[numerical audit] derives frames from 36,720 affine four-qubit rays. Given the 50 input arrays, it reproduces all 150 recovery bounds within $3 times 10^(-15)$ and checks 932,361,840 coherent matrix inequalities without orbit reduction. It uses singular values directly in 10,826,800 cases. The Qiskit comparison also requires additional packages. The reductions that justify finiteness and the admissible histories in S18–S21 remain written proofs.

== Closely related optimizations
#arc("1803.10111")[Rozpędek et al.] study fidelity versus success probability in practical distillation. #arc("2111.12646")[Kondra, Datta and Streltsov] analyze stochastic approximate conversion, including pure bipartite entanglement. Our four-site optimization imposes a fixed local resource budget on each history. Its terminal recovery problem involves a second physical measurement outcome that cannot be chosen independently of the first.

#arc("0908.0838")[Campbell and Browne] study code projections in magic distillation. #arc("2011.11651")[Heimendahl, Heinrich and Gross] give a normal form for stabilizer operations. We use projections and Clifford frames to keep track of which codes can arise jointly at different laboratories, and which alternative outcomes are still available in the same adaptive protocol.

#pagebreak()
== Selected references and the boundary of the claims
*Stabilizer structure.* #arc("quant-ph/0406168")[Fattal et al.] analyze stabilizer entanglement using Pauli groups. #arc("quant-ph/0504208")[Bravyi, Fattal and Gottesman] study extraction of GHZ resources and multipartite stabilizer structure. #arc("0912.2150")[Wilde and Fattal] give bipartite code decompositions. #arc("quant-ph/0308151")[Van den Nest, Dehaene and De Moor] supply graph transformations. The code reductions and graph representatives in this paper build on those tools.

*Distributed operations.* #arc("2203.04202")[Englbrecht, Kraft and Kraus] treat transformations under party-local Clifford unitaries. #arc("1907.08019")[Dahlberg, Helsen and Wehner] study the complexity of extracting Bell pairs by graph-state operations. #arc("0709.1266")[Ji et al.] disprove the local unitary versus local Clifford conjecture. #arc("2603.25219")[Claudet] establishes minimality for that exact equivalence question. The eight input qubits here are used for approximate conversion with unequal dimensions at input and output. They are not a smaller counterexample to that conjecture.

*Magic in entanglement manipulation.* #arc("2608.24299")[Yuan, Zhang, Ding and Zhou] introduce a distributed resource theory of entanglement and magic and study resource teleportation under local stabilizer circuits and classical communication. #arc("2608.18440")[Li et al.] exhibit an asymptotic distillation separation for mixed inputs, and analyze formation, activation and reversibility. #arc("2403.19610")[Gu, Oliviero and Leone] study computational restrictions on entanglement manipulation. These results preclude a broad claim that magic had no prior operational role in entanglement theory. Our question is the smallest local supply that can change the conditional fidelity of a pure stabilizer conversion, and its attainable gain and probability.

*Measuring and counting magic.* #arc("1904.01124")[Beverland et al.] give bounds for adaptive synthesis with resource states. #arc("1901.03322")[Seddon and Campbell] use stabilizer properties of channel representations. #arc("2503.20873")[Hou, Cao and Yang] study the effect of entanglement on magic injection. #arc("2612.18989")[Bílek et al.] study estimation of the fidelity of a network of $T$ gates. Here the measured observable is a stabilizer output projector under a promise on local resources. The circuit test does not estimate a channel fidelity or authenticate a physical $T$ gate.

*Scope of the search.* The comparisons above identify related problems and techniques. The proposed sharp constants and the two-laboratory projection result require external scrutiny. #source("paper/priority.md")[The comparison log] records additional leads. No absence-of-prior-art assertion follows from a search. All numerical gate counts refer to the included logical circuits.

#sub[*Disclosure.* The manuscripts, arguments, tests and diagrams in this repository were produced by OpenAI Codex (GPT-6). No author, institutional affiliation, hardware execution, journal endorsement or peer review is implied. All results are open to correction.]
