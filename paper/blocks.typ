#import "style.typ": *
#let title = "Five sources suffice for four-party Bell routing"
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
#let full = $R_infinity$
#let wide(body) = columns(2,gutter:16pt,body)

#align(center,text(size:22pt,weight:"bold",title))
#block(width:100%, inset:(y:8pt), above: 10pt, below: 8pt,
  stroke:(top:.65pt+teal,bottom:.65pt+teal))[
  #set text(size:10.9pt)
  How many independent sources must a quantum network process together to route entanglement at full rate? For four laboratories supplied with Fourier clusters, Bell pairs and shared GHZ states, five always suffice and four can cost exactly one order in ten. With clusters alone the sharp loss falls to one order in sixteen. We determine the rate for every inventory and group size in every common dimension. Three sources always match four. The converse permits a different partition for each measurement record, and suppresses success times fidelity exponentially above capacity. A fourteen-qubit instance attains the largest loss. A private layer of single-qubit gates lets a verifier test even record-dependent grouping.
]
#image("figures/bridge-order.svg", width:100%,alt:"Five sources on the left, two P clusters with a phase and three ordinary links BD AD BC. The five independent outputs are two AB, one AC and two CD pairs.")
#cap[*Figure 1.* Each column is a source or a delivered pair. A dashed segment couples two repeated letters by a phase. The three green input links let the laboratories erase both phases and still keep an extra link. The order on the right requires joint processing of all five sources for full throughput.]

#wide[
= A limit on collective processing
Alice and Bob want two Bell pairs, Carol and Dan two more. Alice and Carol also need a pair. All five requests can be served in a single round of classical broadcast using the inputs in Fig. 1. Suppose each laboratory instead operates on small groups of sources. Can the same order be served on average by saving links for later, changing the groups or conditioning the destination of every output on the observed results?

With groups of at most four, the exact answer is nine orders in ten batches. Even a rare successful outcome with high conditional fidelity must pay an exponential probability penalty to exceed that rate by a fixed amount. A circuit using two-source groups already achieves nine in ten. What changes at five is the ability to keep all five links.

This is a resource question about collective quantum operations. Local gates can be elementary. Combining their inputs into connected groups is what counts. A classical record may be sent to all laboratories at any stage.

The distinction matters when a switch can retain many classical instructions but only a small number of coherent inputs. We will separate a sufficient batch size for quantum processing from the longer periods needed to schedule complete orders.

#colbreak()
== What counts as a source?
Use any common integer dimension $d>=2$, with $chi(t)=exp(2 pi upright(i) t/d)$ and letters modulo $d$. Each elementary source prepares one independent pure factor. A Bell pair on an edge $e$ is
$ Phi_e=d^(-1/2) sum_x |x⟩_e , $
where each reader in $e$ receives the same label. A GHZ state extends the label to any three or four sites. Our cluster of type $P$ is
$ P=1/d sum_(x,y) chi(x y)|x⟩_(A B)|y⟩_(C D). $
Types $Q,R$ use the matchings $A C,B D$ and $A D,B C$. Which matching carries the phase matters even when the local dimensions are the same.

Entanglement combing \[1\] fixes a hub. Pairability \[2,3\] asks for arbitrary disjoint clients. Here the order is a specified multigraph, clients may recur and a batch may contain different kinds of sources. We vary the number that can interact while keeping the inventory and order fixed.

Our starting point in arithmetic tensor geometry is the extraction of shared indices by product maps. The route to a capacity statement requires one more step. A filter that succeeds very rarely must be accounted for even if its normalized output is almost perfect.
]

#pagebreak()
#wide[
= The cost of small groups
For $N$ copies of a batch and $M$ copies of a nonempty order $y$, request the tensor product of all specified pairs. Write $p$ for the probability of success and $F$ for the conditional squared fidelity to that entire target. A reliable rate is a limit of $M/N$ with $p F$ tending to one.

Allow trace-nonincreasing separable operations. On each refined record the Kraus map must factor over groups of at most $k$ whole input factors and, within each group, over laboratories. Outputs belong to particular groups on that record. Opposite ends of a pair may even be assigned to different groups. No other shared quantum resource is supplied.

This includes classical coordination and changes of grouping between records. Quantum information passed between two groups joins them for this count. We prove upper bounds for the stated factorization even when no causal protocol realizing the full instrument is known.

#result[Theorem 1][Let $R_k$ be the supremum reliable rate and $R_infinity$ the unrestricted value. Then $R_5=R_infinity$ on every inventory. Over instances with $R_infinity>0$, the following minima of $R_k slash R_infinity$ are sharp in every $d$.]
#align(center)[
  #set text(size:10.5pt)
  #table(columns:(auto,1fr,1fr), align:center,
    top([$k$],[All inputs],[Clusters alone]),
    [1],[$0$],[$3/5$],
    [2],[$0$],[$3/4$],
    [3],[$9/10$],[$15/16$],
    [4],[$9/10$],[$15/16$],
    [5 or more],[$1$],[$1$])
]
Each guarantee has a deterministic construction using finite periods and local operations with classical communication (LOCC). Each matching upper bound holds for the larger record-dependent class. A fixed positive rate excess on a sharp example makes $p F$ exponentially small in $N$.

== Why the first two entries vanish
A chain of three stock links $A B,B C,C D$ can deliver one $A D$ pair by two entanglement swaps. No group of size two contains a connected path between the endpoints, however many chains are supplied. The first positive guarantee for general stock therefore occurs at three.

Here a group count is distinct from the number of qubits at one laboratory. In Fig. 1 the largest local register contains just four qubits, even when all five inputs are used together.

#colbreak()
== Computing the rate
A price is a nonnegative cost per source and a value per requested link. Write $C$ and $W$ for the respective totals on one batch and one order. Take the smallest $C/W$ over the rows with $W>0$.

#result[Theorem 2][For every inventory, order and group size, this minimum equals $R_k$. It is attained by deterministic LOCC with a finite period. A fixed rate excess makes $p F$ exponentially small. In particular $R_3=R_4$ even if shared GHZ labels can be used coherently.]

For $k=1$ the tests reduce to matching each request to a compatible single source. Otherwise begin with the 96 unrestricted prices of the companion routing theorem \[4\]. Add 67 rows at $k=2$, or just 15 at $k=3,4$. The latter prices have a simple form. Charge each cluster three and each shared GHZ label two.

+ For each perfect matching price its two links at one and every other link at two. Charge each stock pair two.
+ For each simple path through all four sites price its three links at two and the rest at one. Charge a stock pair its own link price.

These rules distinguish a bounded processor from a general one even when all cut capacities are known. With clusters alone, writing $Y$ for total order size, $m$ for total cluster supply and $E_i$ for the order on matching $i$, just three extra inequalities suffice at sizes three and four,
$ 2Y-E_i <= 3m . $

A second consequence concerns GHZ states. One may assign each to a single link before processing, or discard it, without losing throughput. Each still counts as one source.

== An instance without stock
Take two $P$, two $Q$ and one $R$. Order two pairs on each of $A B,C D,A C,B D$. With matching $R$ discounted the value is 16 and the cost is 15. Five inputs together achieve the whole order \[4\]. The general lower bound in Theorem 1 then pins down the rate for both smaller sizes to $15/16$. In particular relaxing a preassigned partition to a choice made on each record leaves this gap intact.

This example also makes five necessary even for networks supplied entirely with identical clusters delivered in different site orders.
]

#pagebreak()
#wide[
= Why the bound is five
The unrestricted rate cone from \[4\] is the starting input to the proof. We keep the supplies and outputs of a link as separate coordinates. This step is essential for counting how many sources a swap consumes. Three cluster counts, six outputs, six existing links and five GHZ counts give twenty coordinates.

We found a generating list of 323 physical conversions, of which 27 use five factors. Every generator is either a protocol of \[4\], direct delivery, or an elementary use of a shared label. Nonnegative rational combinations are realized by repetition and time sharing. In particular a formal conversion of a square of four stock pairs into the two diagonals need never be attempted on one copy. Two squares suffice by ordinary swaps \[5,6\].

Removing every recipe above a given group limit gives exactly the cone cut out by the stated prices. The verification is finite. Start with the orthant, intersect one halfspace at a time and check each final extreme ray against the protocols. We also recovered the list independently from the supply inequalities using Normaliz \[7\].

== The sharp loss
For a fraction $f$, check every unrestricted generator with its outputs multiplied by $f$ against the smaller cone. Summing these tests proves the guarantee for every order, including those on an intersection of faces.

For Fig. 1 the path $B,A,C,D$ prices each desired pair at two and each stock pair at one. The two clusters cost six. The bound is therefore $9/10$. An explicit ten-batch schedule is below. Each row is a collection of independent operations. Edge letters here stand for Bell pairs.

#align(center)[
  #set text(size:10.3pt)
  #table(columns:(auto,1fr,1fr), align:center,
   top([Uses],[Inputs],[Outputs]),
   [7],[$P+B C$],[$C D + A C$],
   [2],[$P+A D$],[$A B + A C$],
   [3],[$P+B C$],[$A B + C D$],
   [3],[$P+A D$],[$A B + C D$],
   [5],[$P+B D$],[$A B + C D$],
   [5],[$B D + A D$],[$A B$])
]
The outputs sum to 18 pairs on each of $A B,C D$ and nine on $A C$. The fifth source thus delivers one additional order in ten batches. The smallest period for the exact rate follows here from the denominator alone.

#colbreak()
= From filters to a rate
A rare measurement outcome might deliver pairs worth more than the sources in its group. It suffices to charge that outcome to a single comparison state chosen *before* the partition is known. The comparison must work also on groups with no excess. This last condition is essential when different groups share one record.

Write $e$ for the excess in one group, $p$ for its record weight, $q$ for its squared target overlap including that weight, and $b$ for its record weight on the comparison state. We prove on every exact hit that
$ d^e p <= b . $
Sometimes $b=p$ suffices. The two extra price families at sizes three and four use different states, both products over elementary sources. One leaves two kinds of links intact while completely mixing the ends of a third. Sections S3–S5d establish the comparison by rank, Fourier and determinant arguments.

== Very unlikely outcomes
Put $t=tr(K^dagger K)$ for a group map. For any $eta>0$ there is a finite $L$ giving
$ d^e q^L <= b p^(L-1-eta) t^eta . $
For bounded outputs, normalize $t=1$. Either $p$ is small enough for the last factor relative to $p^eta$ to pay the excess, or compactness transfers the exact comparison to near hits. Large orders have a rank deficit.

For every partition the $b$ weights multiply to the weight of that record on the *same* global input. Each pair between groups loses $1/d$ in squared overlap. With $L$ large enough this pays its price. On $N$ batches of dimension $D$ each,
$ sum_l b_l<=1, quad sum_l p_l<=1, quad sum_l t_l<=D^N . $
For total excess $epsilon N$, Hölder gives
$ p F <= d^(-(epsilon-eta log_d D)N/L) . $
Choose $eta$ small. No factor counts the partitions. The argument allows rare successes even when normalized outputs cease to be continuous at zero probability. For a useful small-sample test we next derive a separate bound.
]

#pagebreak()
#wide[
= A test on fourteen qubits
A five-source experiment can fit into fewer qubits than the cluster-only example. On Fig. 1 give the two clusters letters $(x,y),(u,v)$ and give $B D,A D,B C$ the labels $w,t,s$. The initial phase exponent is $x y+u v$. Add $w(u+y)$ at $B,D$. Measure $t-w-v$ and $s-w-x$ at $D,B$ and erase both copies of $w$ in the Fourier basis.

On the zero record $z=x+t=v+s$ is now shared by $A,C$. The phase becomes $u t+y s$, removable at those sites. Other outcomes contribute known shifts and local phases (Sec. S7). Thus the five letters $x,u,y,v,z$ give exactly the target. The qubit circuit has nine two-qubit gates in preparation and ten in processing.

#result[Theorem 3][For Fig. 1, groups of at most four and $M$ orders on $N$ batches, even record-dependent partitions satisfy
$ p F<=d^(9N/2-5M) sqrt(p) . $
For even $N$ the smaller of one and the prefactor is attained deterministically with groups of size two. The exponent is sharp for every rate.]

After locking outputs and flags, choose a common basis $X,Y$ or $Z$ uniformly. Require all five corrected parities. Every wrong Bell word fails at least two settings. On one batch the pass ceiling is $(1+sqrt(2))/3$. On two batches tested together it is exactly $2/3$.

== If the source is untrusted
A trusted controller can first randomize the delivered state using twelve secret bits. Every possible input is then a mixture of states that could be prepared from the stated sources using separate operations on each source. The ideal input is unchanged. The processor has no correlated quantum side information.

This protection has a sharp cost. For $n$ qubits in any nonempty product of Bell and cluster sources, the minimum Choi rank of a portwise separable channel with this guarantee is $2^(n-2)$. A discrete random-unitary realization needs at least $n-2$ bits of entropy. The same construction attains both bounds.

The cost refers to simulating the sources for every downstream use. A test of just one task can need fewer bits. For instance, three suffice for the six-qubit experiment in the companion audit \[8\], where the stronger guarantee would require four.

#colbreak()
= Feasibility and limits
For one batch per trial, predeclare 500 trials and allow an extra 0.01 on the pass ceiling. At a one-sided level of 1%, 428 passes reject the null even for groups that vary by record. Losses count as failures.

A second design draws an independent basis for each pair. Given $j$ wrong parities, pass with probability $(1+2(-1/2)^j)/3$. This equals one on the target and averages to $1/3$ on every orthogonal state. At the middle noise level in S9 this cuts the first trial count reaching 90% predicted power from 276 to 186.

Two routed circuits use 28 controlled-$Z$ gates each. Of 4,000 placements on eight archived graphs, 2,102 have usable parameters. The count reaching 90% predicted power at 500 trials rises from 15 to 61. These are independent-noise predictions. No hardware trials were run.

#block(above:9pt, inset:(top:7pt),stroke:(top:.5pt+gray.lighten(50%)))[
#set text(size:9.5pt)
#set par(leading:.5em, spacing:.56em, justify:false)
*References and materials*

\[1\] D. Yang and J. Eisert, #arc("0907.4757")[Entanglement Combing].

\[2\] S. Bravyi, Y. Sharma, M. Szegedy and R. de Wolf, #arc("2211.06497")[Generating $k$ EPR-pairs from an $n$-party resource state].

\[3\] N. Claudet, M. Mhalla and S. Perdrix, #arc("2309.09956")[Small $k$-pairable states].

\[4\] #source("paper/routing.pdf")[Exact Bell routing on four-party networks], companion preprint. For antecedents of the interpolation method see X. Zhao, #link(refz)[Operationally distinct perfect tensors with identical Bell and GHZ rates].

\[5\] S. Akibue and M. Murao, #arc("1503.07740")[Network coding for distributed quantum computation].

\[6\] C. Meignant, F. Grosshans and D. Markham, #arc("2104.04745")[Classical-quantum network coding].

\[7\] W. Bruns et al., #link("https://github.com/Normaliz/Normaliz/releases/tag/v3.11.1")[Normaliz 3.11.1].

\[8\] #source("paper/audit.pdf")[Three hidden bits for a six-qubit test of joint processing], companion preprint.

#link(repo)[Code, tests and disclosures] · Further sources and limits are given in the supplement.
]
]

#set page(margin:(x:27.7mm,top:22mm,bottom:22mm))
#set text(size:12.35pt)
#set par(leading:.81em, spacing:1em)
#set table(inset:(x:6pt,y:4pt))
#show heading.where(level: 1): it => block(above:14pt, below:8pt, sticky:true)[
  #text(size:16.5pt,weight:"bold",fill:teal,it.body)]
#show heading.where(level: 2): it => block(above:10pt, below:5pt, sticky:true)[
  #text(size:13pt,weight:"bold",fill:ink,it.body)]
#let sub(body) = block(above:8pt, below:7pt, inset:(x:10pt,y:8pt),fill:soft, width:100%)[
  #set text(size:10.8pt)
  #body]
#let smalltab(body) = block(above:6pt, below:7pt)[
  #set text(size:10.7pt)
  #set table(inset:(x:4.5pt,y:4.5pt))
  #body]
#label[SUPPLEMENTARY MATERIAL]
= S1. Exact specifications
A resource is a vector of counts $n,b,g$ of the three cluster types, six stocked Bell links and five shared labels. These are costs per input batch. An order $y$ specifies six nonnegative integer demands, at least one positive. Our coordinate order is
$
  n=(P,Q,R), quad y,b=(A B,C D,A C,B D,A D,B C), \
  g=(A B C,A B D,A C D,B C D,A B C D).
$
Letters on the right indicate positions for counts. Sums, dimensions and products below always count multiplicities. We use $N$ independent copies of this whole inventory. Grouping across different batches is allowed.

A refined success record $l$ has Kraus operator $K_l$. After reordering the input and output registers it has the form
$
 K_l=⨂_(J in pi_l) ⨂_(v in {A,B,C,D}) K_(l,J,v),
 quad sum_l K_l^dagger K_l<=I .
$
Each cell $J$ contains at most $k$ independently supplied factors. It takes the full set of their ports at each laboratory. A requested output port comes from a single cell at its own laboratory. Input and output permutations preserve laboratory ownership. Target Bell pairs may connect cells. Purely local ancillas and classical corrections may be absorbed in the maps. Trace out waste by local refinement. Local outputs from an empty input are allowed and can be included in an existing cell or treated as a zero-cost cell. There is no free quantum memory shared between cells.

The grouping may depend on the entire record. A protocol that first measures each input locally, chooses groups from the results and then processes each group obeys this relaxation. Passing a quantum register into successively larger joint operations can violate it even when every gate has just two inputs.

#sub[*Reading the results.* Section S2 constructs the achievable rates. Sections S3–S5d prove the single-group comparisons. Section S6 gives the exponential bound. Section S7 proves both finite bounds. Sections S8–S10 cover preparation, testing and implementation.]

#pagebreak()
== All row specifications
Each digit is a separate coordinate. Use all site permutations and remove duplicates. A row $(a,w,s)$ has cost and value
$
 C=a dot n + s dot b + sum_T g_T max_(e subset.eq T) s_e ,
 quad W=w dot y .
$
Define $r_k$ as the minimum of $C/W$ for $W>0$, using the applicable list. At size one take $a=111$ and $s=w$ for every nonzero binary six-vector $w$. At every larger size include the following 96 rows, with $s=w$.
#smalltab[
#table(columns:(1fr,1fr,.3fr,1fr,1fr),align:center,
 top([$a$],[$w$],[],[$a$],[$w$]),
 [111],[010110],[],[333],[121212],
 [221],[111111],[],[433],[231221],
 [221],[111101],[],[444],[222323],
 [221],[111100],[],[544],[332223],
 [222],[111112],[],[544],[331322],
 [322],[221111],[],[554],[333322],
 [333],[121222],[],[666],[343434])
]
For the applicable size add only the corresponding column below. The stock weights can differ from the delivery weights.
#smalltab[
#table(columns:(auto,1fr,1fr,.16fr,auto,1fr,1fr),align:center,
 table.cell(colspan:3,fill:soft)[*Size two, 67 rows*],[],table.cell(colspan:3,fill:soft)[*Sizes three and four, 15 rows*],
 [$a$],[$w$],[$s$],[],[$a$],[$w$],[$s$],
 [111],[000011],[111111],[],[333],[112222],[222222],
 [111],[000001],[110001],[],[333],[111222],[111222],
 [211],[110001],[111101],[],[],[],[],
 [211],[110000],[111100],[],[],[],[],
 [333],[222222],[222222],[],[],[],[],
 [333],[122222],[122222],[],[],[],[],
 [333],[112222],[112222],[],[],[],[],
 [333],[111222],[111222],[],[],[],[],
 [432],[221211],[221211],[],[],[],[])
]
Write $r_k$ for the minimum. We prove $R_k=r_k$ throughout. Two examples where the new prices are active even with coherent GHZ inputs are
$
 2P+B D+A D+B C+G_(A B C) &-> (3,2,1,0,0,0), \
 2P+2Q+R+G_(A B C D) &-> (3,2,2,2,0,0) .
$
Here an edge in the supply means one stock pair. At sizes three and four the respective rates are $11/12$ by the path price and $17/18$ by the matching price, with high links first. Both unrestricted rates are one. Section S2 gives constructions for arbitrary orders.

#pagebreak()
= S2. Constructions and the finite certificate
For nonnegative rational data define the cone $cal(C)_k$ by $W<=C$ in the original list for $k$. It contains the schedules below. We prove equality by finite enumeration and then compare rates. We use two results of \[4\] as inputs. Its Theorem 1 gives the unrestricted outer region and exponential converse for the 96 rows. The protocols in its Sections 4–6 implement the following integer columns in every dimension, including composite $d$. The order of columns here makes every stock cost visible.

#block[
#set text(size:10.3pt)
#set table(inset:(x:5pt,y:4pt))
#table(columns:(1fr,.65fr,1fr,1fr),align:(left,center,center,center),
 top([Recipe],[$n$],[$b$],[$y$]),
 [drop],[000],[000001],[000000],
 [chain],[000],[010011],[100000],
 [swap],[000],[000110],[100000],
 [unused],[100],[000000],[000000],
 [cross],[100],[000000],[001000],
 [exchange],[100],[000011],[001100],
 [parallel],[100],[000002],[001100],
 [double ac],[100],[000011],[002000],
 [internal],[100],[000000],[100000],
 [move],[100],[000010],[101000],
 [free],[100],[000001],[110000],
 [double ab],[100],[000011],[200000],
 [replace],[110],[010000],[100011],
 [triangle],[110],[000000],[101001],
 [bend],[110],[000000],[110010],
 [path],[110],[000000],[111000],
 [free two],[110],[000001],[111100],
 [weave],[200],[000001],[001110],
 [exchange plus],[200],[000011],[111100],
 [bridge],[200],[000111],[221000],
 [five],[111],[000000],[111110],
 [weave plus],[210],[000000],[002011],
 [shift],[210],[000000],[200011],
 [balanced],[210],[000000],[220000],
 [bridge plus],[210],[000011],[222000],
 [eight],[221],[000000],[222200])
]
Permute the sites and add the six one-link carryovers. The resulting 270 columns have no GHZ inputs. None uses a newly produced link as a free extra input. For rate calculations the three formal square atoms are redundant. On two copies, route each of the two diagonals once through each of the two intermediate vertices. This uses four two-source swaps.

#pagebreak()
== Incorporating shared labels
A shared label can be reduced to a Bell pair on any two of its readers by Fourier measurement of all other copies and a phase correction. Add five discards and 18 such direct deliveries. A three-reader factor can also supply one leg of a swap to an outside vertex. There are 24 distinct columns of this form. Two different three-reader factors can connect their two unshared vertices via either common vertex, giving six more columns. All shared-label columns have size at most two. The counts by exact size are $56,114,120,6,27$.

== Exact halfspace checks
In the 20 coordinates $(n,y,b,g)$ start with the nonnegative orthant. Insert the rows $C-W>=0$ one at a time. Keep every ray where the new form $f$ is nonnegative. For two old adjacent rays $u,v$ with $f(u)>0>f(v)$ insert the primitive vector on
$ f(u) v-f(v) u . $
This list is complete. A new ray that was not already extreme lies in the relative interior of an old face. Cutting through that point lowers its dimension by one, so the face has dimension two. Two distinct old extreme rays are adjacent precisely when their common tight rows contain no third extreme ray in the corresponding face. Indeed a pointed face is generated by its extreme rays. A row with no negative old ray changes nothing. Full dimension persists because there is a strictly feasible positive inventory for small positive demand.

#smalltab[
#table(columns:(auto,1fr,1fr,1fr,1fr),align:center,
 top([$k$],[Rows],[Columns],[Rays],[Facets]),
 [1],[63],[56],[56],[83],
 [2],[163],[170],[170],[164],
 [3],[111],[290],[272],[131],
 [4],[111],[296],[272],[131],
 [5],[96],[323],[299],[116])
]
#cap[The rows column omits coordinate inequalities and may include redundant tests. The facets column counts all distinct facets including coordinate faces.]

Each cumulative column set satisfies all tested inequalities and contains every final primitive ray. This proves the asserted equality. At the boundary, subtract a feasible column in the current face up to the first newly tight constraint. This reaches a smaller face each time. After at most twenty steps, clearing the rational coefficients gives a finite schedule with all supplies accounted for.

#pagebreak()
== Independent reconstruction and sharpness
The main certificate, #source("verification/processing_check.py")[processing_check.py], uses integer arithmetic and rational schedules. An optional reconstruction in #source("verification/normaliz_check.py")[normaliz_check.py] starts from the 25 unrestricted inequalities on signed net links before importing any proposed prices or recipes. In coordinates $x=y-b$, $L=sum_e x_e$, these inequalities are
$
 sum_(e : v in e) x_e &<= m, & L+x_e &<= 2m, \
 L+sum_(e in i) x_e &<= 2m+n_i, & L-sum_(e in J)x_e &<= 2m-n_i ,
$
where $i$ is any perfect matching and $J$ is any subset of that matching. Add nonnegative cluster counts. In the nine-dimensional signed cone, Normaliz returns 156 primitive rays and a Hilbert basis of size 183. Add the 18 direct GHZ delivery rays with their five new supply coordinates. Dualization recovers 96 prices plus eight nonnegative supply conditions. Restoring separate nonnegative $y,b$ gives a Hilbert basis of size 326. Removing the three square atoms yields exactly our 323 columns. Dualizing the five truncated lists gives the facet counts on the preceding page. This independently checks the polyhedral calculations given the starting inequalities. Correct physical modeling remains a mathematical question.

== Comparing the rates
For each nonzero output column of $cal(C)_5$, compute its feasible fraction in $cal(C)_k$ using the rows in S1. The minimum over columns gives a universal guarantee by linearity. Restrict to zero $b,g$ for the cluster-only guarantee, since a nonnegative combination with zero stock uses only such columns. The construction already suffices for the guarantee on arbitrary stock.

#smalltab[
#table(columns:(.7fr,1fr,1fr,1fr,1fr),align:center,
 top([$k$],[General],[Example],[Clusters],[Example]),
 [1],[$0$],[chain],[$3/5$],[five],
 [2],[$0$],[chain],[$3/4$],[balanced],
 [3, 4],[$9/10$],[bridge],[$15/16$],[eight],
 [$>=5$],[$1$],[bridge],[$1$],[eight])
]
Use exactly the inventory and order of the named column. Its unrestricted rate is one. At size two, the row $a=111,w=000011$, permuted to matching $P$ on the balanced example, gives three against four. All examples use zero GHZ supply so the converse below applies at every size.

#pagebreak()
= S3. The single-group problem
One way to prove a new price is to forbid any *exact* internal delivery of greater value by a nonzero product filter. This suffices through size two. A more general argument puts a probability cost on exact hits and will handle all coherent GHZ inventories at sizes three and four. Section S6 proves the passage to approximate instruments. The unrestricted prices use the global converse of \[4\] directly.

For one group let $Y=sum_e y_e$ count its internal pairs. The base-$d$ logarithm of the input Schmidt rank at a single site is the number of factors at that site. On a balanced cut $i$ it is $2m-n_i$ plus one per stock or GHZ factor intersecting both sides. Fourier orthogonality on a cluster's own matching and the distinct indices on either other cut give these ranks. Every target cut counts crossing pairs. None of the seven ranks can increase. In particular, for group size $k$, the sum over sites gives $2 Y<=4k$.

== One-source cells
A single Bell or GHZ source gives at most one pair between two readers. For two pairs sharing an endpoint use the single-site bound. For disjoint pairs separate both by a balanced cut. A single cluster giving two pairs would saturate all four sites, forcing invertible local maps. The three balanced log ranks would then have unchanged sum. This sum is five for a cluster and four for two disjoint pairs. Hence every binary subset price in S1 holds on each exact branch. Conversely a cluster can supply any one edge by measurement \[4\]. These prices are also the Hall conditions for assigning requests to distinct compatible factors.

== Undoing full sites
Call a site full if its target log rank equals its local input count. The exact target has full local support, so a full site's filter must be square and invertible.

#result[Two full sites][If $A,B$ are full, $y_(C D)<=b_(C D)$. Undo the filters at $A,B$ and take computational slices. Fix every label there except the repeated $A B$ cluster letters. Invert their Fourier matrix to isolate the opposite letters on $C D$. Every remaining shared index between $C,D$ is a stock pair on that edge. At least one resulting vector is nonzero. Its Schmidt rank is at most $d^(b_(C D))$, while every nonzero vector in the target support on $C,D$ contains all its $C D$ pairs.]

#pagebreak()
== Slicing at one site
Undo the filter at a full site $A$ and fix its computational input. Each such slice is nonzero. The log rank available at $B$ falls by $n_P$ and by one for every Bell or GHZ factor containing both $A,B$. Indeed the corresponding labels at $B$ are now fixed. The output still contains all of $B$'s pairs with $C,D$, giving a necessary inequality. We apply this test to every ordered pair of distinct sites with the first full.

Equality gives another obstruction. Write $p,q,r$ for the counts of $P,Q,R$ in this group. The remaining log rank bound at $B$ is
$ h=q+r+b_(B C)+b_(B D)+g_(B C D). $
If $y_(B C)+y_(B D)=h$, then
$ y_(C D)+max(q,r)<=p+b_(C D). $
Here and below relabeling applies to all subscripts, including the cluster matchings.

#proof[
Keep the labels common to $A,B$ fixed. On the target side each $A$ slice has a vector on the three former partner registers $B_A,C_A,D_A$ of $A$, tensored with the untouched pairs. At equality this vector factors at $B_A$, since the latter pairs already use all the available $B$ rank. The $B$ filter on its remaining $d^h$ columns spans a fixed space of precisely that dimension, independent of the nonshared $A$ labels. Thus the line on $B_A$ is fixed, and the filter can be undone on this space.

Vary the $Q$ labels $z$ at $A,C$ and $w$ at $B,D$. Fix every other index specified by these two sliced sites. On $C,D$ there remain just $p$ opposite cluster labels and $b_(C D)$ stock labels to sum over. All phases except $chi(z dot w)$ are constant in $z,w$ or can be absorbed into columns. The matrix at $C,D$ therefore has the form $chi(z dot w) U_z V_w^top$ with inner dimension $d^(p+b_(C D))$.

On the target side it is the product of a nonzero vector on $C_A,D_A$ depending on $z$, one on $C_B,D_B$ depending on $w$, and the $C D$ pairs. Contract the first four registers with generic product functionals nonzero on the finite list. Divide by the phase. As a matrix on $(z,C_D)$ against $(w,D_C)$ the target has rank $d^(q+y_(C D))$ by Fourier invertibility. Compare inner dimensions. Interchanging $C,D$ gives the other inequality.
]

#pagebreak()
== A finite list to check
We first check where rank arguments alone settle the question. A second enumeration in S5b keeps a comparison state fixed and also treats zero and negative excess.

+ For $k=2,3,4$, enumerate all multisets of one through $k$ factors on the fourteen input types. For each, enumerate all six-vectors of orders of total one through $2k$.
+ Retain a case only if it satisfies all seven rank bounds and violates some *additional* row for that $k$. Keep the lexicographically largest supply $(n,b,g)$ under site permutations, then the largest $y$ under the stabilizer of that supply.
+ Try the two-full-site test and then the one-full-site test, stopping at the first obstruction. For a group with GHZ factors, next use the conditional equality test. For groups without GHZ factors use S4. Two special four-reader cases use S5.
+ Retain the rest for the comparison argument. The qubit-pencil entry also needs that argument for $d>2$.

#smalltab[
#table(columns:(2.25fr,1fr,1fr,1fr),align:(left,center,center,center),
 top([First applicable test],[$k=2$],[$k=3$],[$k=4$]),
 [Two full sites],[14],[111],[879],
 [One full site],[7],[38],[450],
 [Conditional equality],[1],[19],[208],
 [Fourier rank],[0],[2],[20],
 [Wire rank],[2],[2],[10],
 [Restricted Fourier rank],[0],[2],[14],
 [Reverse cut],[0],[1],[1],
 [Qubit matrix pencils],[0],[1],[1],
 [Requiring comparison],[0],[0],[77],
 [*Total orbits*],[*24*],[*176*],[*1,660*])
]
The qubit-pencil entry is a stronger obstruction specific to $d=2$. At $k=4$ all 77 entries in the next row involve GHZ inputs. The functions #emph[forbidden] and #emph[obstruction] in #source("verification/processing_check.py")[the exact verifier] check the hypotheses of the analytic lemmas on finite integer data. The proof does not discretize complex filters.

#pagebreak()
= S4. Phase constraints without GHZ stock
For every residual case involving only clusters and links the verifier checks the following hypotheses. There are two full sites, relabeled $A,B$. Write $p,q,r$ for the three cluster counts and the six stocked links as $s,t,alpha,beta,gamma,delta$. For some integers $h,u,v$ the target counts are
$
  s+h, quad t+h-1, quad alpha+u, quad beta+u, quad gamma+v, quad delta+v ,
$
with $0<=p<=h<=1$ and $u+v=p+q+r-h$. Here $u,v$ may be signed. The parameters are checked on the finite list, so no structural assumption is needed outside these cases.

Undo the filters on $A,B$. Their shared input block index $I$ consists of the $s$ stock labels and the $p$ cluster letters $i$. Write the other input labels of $A$ as $z,a$ (shared with $C,D$ respectively), and those of $B$ as $w,b$ (shared with $D,C$ respectively). Their logarithmic lengths are $q+alpha,r+gamma,q+beta,r+delta$. A subscript 0 selects the cluster part. Write $j$ for the $p$ cluster letters on $C D$ and $ell$ for the $t$ stock labels there.

The $C,D$ tensor at fixed rows of $A,B$ is zero on distinct blocks. On equal blocks, up to a common nonzero normalization, it is
$
  chi(z_0 dot w_0+a_0 dot b_0)
   sum_(j,ell) chi(i dot j) C_(j ell z b) tensor D_(j ell w a) ,
$
where $C,D$ now denote output columns of the local filters.

== The same blocks in the target
Let $E$ be the $d^(s+h)$-dimensional virtual space of the $A B$ pairs. The undone $A$ rows give a basis of $E tensor C_A tensor D_A$, and the $B$ rows give a basis of $E^* tensor C_B tensor D_B$. Pair their $E$ coordinates bilinearly, retaining the other registers and the fixed $C D$ pairs. Each block spans a subspace of $E$ by taking all coordinate slices on the other registers. Subspaces from distinct blocks on opposite sides annihilate one another. Both families span their full virtual spaces. Hence each family is a direct sum and corresponding blocks pair nondegenerately.

#pagebreak()
== When the virtual space has dimension one
Each block must fill its virtual subspace tensored with all its other registers, since the full rows form a basis and the blocks are a direct sum. Counting rows gives virtual dimension $d^(h-p)$ per block. Fix one block from now on, and call the two row bases $L_(z a)$ and $R_(w b)$.

Suppose $h=p$. Then $L_(z a)$ is a basis on $C_A tensor D_A$, and $R_(w b)$ a basis on $C_B tensor D_B$. Multiply by the inverse phase in front of the sum in S4 and flatten with rows $(z,b,C)$ and columns $(w,a,D)$. The rank is at most $d^(p+t)$. The target's fixed $C D$ pairs contribute a factor $d^(t+h-1)$. Thus after removing them the following matrix has rank at most $d$,
$
 chi(-z_0 dot w_0-a_0 dot b_0) L_(z a) tensor R_(w b) .
$

#result[Fourier rank][Fix $a,b$ and take generic product functionals on the remaining output coordinates. None of the needed row or column scalars vanishes. A Fourier submatrix of rank $d^q$ remains by fixing stock labels. Thus $q<=1$ and similarly $r<=1$.]

#result[Wire rank][Fix $z,w$. The $d^(r+gamma)$ vectors $L_(z a)$ as $a$ varies are independent. Contracting them against the coordinate functionals on $D_A$ leaves a span on $C_A$ of dimension at least $d^(r-v)$ since $dim D_A=d^(gamma+v)$. Likewise, contracting $R_(w b)$ on $C_B$ gives at least that dimension on $D_B$.

If $r>v$, choose $d^(r-v)$ independent vectors of each kind. Use their labels $(a,D_A)$ and $(b,C_B)$, and apply the dual coordinates on $C_A,D_B$ respectively. Rows now have the second label and the first dual coordinate, columns the first label and the second dual coordinate. This is a permutation matrix times nonzero entries. Its rank is $d^(2(r-v))>d$, a contradiction. Thus $r<=v$. Interchanging $C,D$ gives $q<=u$. Their sums agree, so both inequalities are equalities.]

The two arguments apply to composite $d$. The indices on which a Fourier matrix acts range over whole copies of the underlying cyclic group.

#pagebreak()
== Restricted Fourier rank
The other case is $p=0,h=1$. The virtual dimension is $d$. We prove $q,r<=1$. For fixed $a$, let $A_a$ be the dimension of the virtual support of $L_(z a)$ as $z$ varies, meaning the span in the virtual space of all coordinate slices. Define $B_b$ from $R_(w b)$ similarly. Both numbers lie between one and $d$.

Apply generic product functionals on $C_A,D_A,C_B,D_B$. Preserve every nonzero tensor contraction from pairing the virtual indices of an $L,R$ pair. The remaining $C,D$ matrices $U_(z b),V_(w a)$ have $d^t$ rows and columns, since $y_(C D)=t$ and $p=0$. With projected virtual vectors $l_(z a),r_(w b)$, the identity reads
$
 U_(z b) V_(w a)^top =
 chi(-z_0 dot w_0-a_0 dot b_0)
 ⟨l_(z a), r_(w b)⟩ I .
$
We absorb any common scalar in one matrix. Some right side is nonzero, giving an invertible matrix of each kind. Pairing with these two matrices shows that *every* nonzero matrix is invertible.

Fix $a,b$ and put $Z_b={z:U_(z b)!=0}$, $W_a={w:V_(w a)!=0}$. For $z$ outside $Z_b$, the unprojected $L_(z a')$ for every $a'$ has virtual support annihilating the entire $B_b$-dimensional subspace. This uses the simultaneous generic choice above. These independent vectors occupy at most a fraction $(d-B_b)/d$ of their total space. Therefore
$
  abs(Z_b)>=B_b d^(q+alpha-1), quad
  abs(W_a)>=A_a d^(q+beta-1) .
$
On the indicated rectangle, factor each $U$ and $V$ as a nonzero scalar times one common matrix for its family by fixing one partner. Up to row and column scalings the matrix of virtual pairings is now the repeated Fourier matrix $chi(z_0 dot w_0)$ on that rectangle. Its rank is at most $min(A_a,B_b)$.

#pagebreak()
== Why equality is impossible at two
Before restriction the squared operator norm of this repeated Fourier matrix is $d^(q+alpha+beta)$. The stock coordinates contribute only repeated rows and columns. The squared Frobenius norm on the rectangle is its number of entries. Thus
$
 min(A_a,B_b) >= (abs(Z_b) abs(W_a))/d^(q+alpha+beta)
                 >= d^(q-2) A_a B_b .
$
If $q>=2$ this forces $q=2$ and $A_a=B_b=1$ for every $a,b$. But at any fixed $z$, every $L_(z a)$ is nonzero and its support is the line depending only on $a$. Those lines span the full virtual space since the rows form a basis. Hence for each fixed $b$ and any $w$ some $a$ gives a nonzero pairing with $R_(w b)$. This puts every $z$ in $Z_b$. The symmetric argument gives every $w$ in $W_a$. The full repeated Fourier matrix has rank $d^q>1$, a contradiction. Exchange $C,D$ for the assertion on $r$.

#sub[*Scope of the rank tests.* At $k=4$ the restricted argument rules out 14 orbits and the preceding two arguments rule out a further 30. There is no classification here of all stochastic conversions on four sources. Only price-violating orders are needed.]

== Example of an obstruction
Take three $P$ factors and request two $A B$, two $C D$ and one $A C$. The four single-site log ranks demanded are $(3,2,3,2)$ and the three balanced demands are $(1,4,5)$, all within the available ranks. A price with weights 222211 gives ten against nine.

Relabel the two full sites $A,C$ as the first two sites. The block parameters are now $p=0$, $h=1$ and $q=3$ up to interchange of the other two sites. The restricted Fourier argument rules out even one exact nonzero product branch. By itself this conclusion would not exclude high-fidelity approximations. That implication uses S6.

#pagebreak()
= S5. Two triples and a stronger qubit result
In both cases one $P$ and two four-reader GHZ factors are used. Combine the two GHZ indices into one label $t$ with $d^2$ values. The target is either two pairs each on $A B,C D$, or one each on $A B,C D,A C,B D$. Both targets are products of links across $A D|B C$.

== Reversing a saturated cut
Write the four output columns on input $(t,i)$ or $(t,l)$ as $A_t(i), B_t(i), C_t(l), D_t(l)$. Let $U$ have columns $A_t(i) tensor D_t(l)$ and $V$ columns $B_t(i) tensor C_t(l)$ in the same order. The claimed conversion gives, up to an overall nonzero scalar, the square matrix identity
$
  T=U Lambda V^top, quad Lambda_((t,i,l),(t,i,l))=chi(i l)
$
with $Lambda$ diagonal. Here $T$ is the unnormalized permutation matrix for the target. Dimension $d^4$ on both sides forces invertibility. Thus $V^top T^(-1) U=Lambda^(-1)$. In particular, contracting the four columns along the target edges, with $t$ at $A,D$ and $s$ at $B,C$, yields
$
  bold(1)_(s=t) bold(1)_(i=j) bold(1)_(l=k) chi(-i l) ,
$
for the four indices $i,j,k,l$ in site order. No conjugation is used here. On fixing $t=s$ this is a product filter on the target giving the conjugate cluster. For the first target the rank across $A B|C D$ would have to rise from one to $d$. This proves the reverse-cut obstruction in every dimension.

== The square target in dimension two
For the remaining target take $d=2$. Represent each local column by a two-by-two complex matrix, with row index on $A B$ or $C D$ and column index on $A C$ or $B D$. Use the same letters for these matrices. Write $A_t$ for the linear span of the two matrices $A_t(0),A_t(1)$ and similarly elsewhere. Each is two-dimensional, by the diagonal identity above. Such a two-dimensional matrix space is a pencil.

#pagebreak()
== Incidence conditions on matrix pencils
For fixed $t,s$ put
$
 L_(t s)=Span {a c^top : a in A_t,c in C_s}, quad
 R_(t s)=Span {b f^top : b in B_s,f in D_t}.
$
For $t=s$ both are the entire matrix space, since the contraction matrix on $(i,k)$ versus $(j,l)$ is invertible. For $t!=s$ the two spaces are orthogonal under the entrywise bilinear pairing.

A pencil containing an invertible matrix is called regular. A singular pencil must consist of matrices sharing one of their two factor lines. Otherwise the sum of two independent rank-one members with both factors independent is invertible. A fixed first factor cannot give a full diagonal product space. Thus a singular pencil is of the form $CC^2 tensor u$ for a fixed second factor. Call it fixed. Also $A_t,B_t$ cannot both be fixed. Then the contraction would factor across $A B|C D$, contrary to the diagonal phase matrix of rank two. Likewise $C_t,D_t$ cannot both be fixed.

Attach to $A_t,D_t$ the set of second-factor lines of nonzero rank-one members. For $C_t,B_t$ take the annihilators of those lines under the ordinary bilinear pairing. Every set is nonempty by the homogeneous quadratic determinant over $CC$. A fixed pencil gives a singleton. At the same index the $A,C$ sets are disjoint, and so are the $D,B$ sets. Otherwise the multiplication map from the tensor product of two pencils would kill a nonzero decomposable tensor, whereas its image has dimension four.

#result[Off-diagonal products][A zero product space requires two fixed pencils and matching lines. If both spaces are nonzero, each has dimension at least two. One regular pencil gives an invertible multiplier, and two fixed pencils with nonzero pairing give dimension four. By orthogonality the dimensions must both be two. In the two-regular case the product space contains an invertible element. For any rank-one element of the first pencil the products with the other pencil then span at most one dimension, since they have a common first factor. A nonzero rank-one member of the other pencil is therefore killed. The converse holds on interchanging the pencils. Their attached sets coincide.]

#pagebreak()
== Three indices force a collision
For a two-dimensional product space with just one fixed pencil, multiplication against its fixed line sends the other pencil to a one-dimensional output. A rank-one member lies in the kernel, so the line sets meet. The product space has one free factor and one fixed factor. Its orthogonal complement has the same free factor and the annihilator line in the other. In particular, when neither product is zero, $A_t$ is fixed exactly when $B_s$ is fixed, and $D_t$ is fixed exactly when $C_s$ is fixed. This includes the case of four regular pencils.

Consider a row $(A_t,D_t)$ and a column $(C_s,B_s)$ for $t!=s$. If the row is entirely regular the products are nonzero, forcing an entirely regular column. The converse holds too. With at least three indices, one such row or column therefore forces all pencils regular. Then the $A,C$ sets agree for unequal indices, which also forces agreement on the diagonal by passing through two other indices. This contradicts disjointness.

There must now be at least one fixed pencil per row and per column. The two restrictions on $A_t,B_t$ and $C_t,D_t$ show that exactly one of the following holds at each index.

+ Both $A_t,C_t$ are fixed.
+ Both $D_t,B_t$ are fixed.

When either of two different indices is of the first kind, its corresponding cross pair of $A,C$ sets meets. Indeed two fixed pencils must give the zero product on that side since the other two are regular, while just one fixed pencil gives the mixed case above.

If distinct $i,j$ are both of the first kind, the $C_i$ and $A_j$ singleton sets coincide. At any third index $k$ the $A_k$ set meets $C_i$ and the $C_k$ set meets $A_j$. Thus $A_k$ and $C_k$ have a common point. This is impossible. The same reasoning applies to the second kind. At most two indices exist, contradicting $d^2=4$.

#sub[The combinatorial implications are checked in #source("formal/Pencils.lean")[Pencils.lean]. The reduction to incidence conditions uses two-by-two matrices. For higher dimensions we will bound the square’s weight instead. The matching comparison already pays its excess of one. The capacity theorem is independent of the pencil argument.]

#pagebreak()
= S5a. Two input states for the fifteen prices
We now prove the comparison used in the letter. Fix one of the two rows
$
 (w,s)=(222211,222222) quad "or" quad (222111,222111).
$
These represent the matching and path families up to relabeling. Both charge three per cluster and two per GHZ factor. Let $p,q,r$ count the clusters $P,Q,R$, $m=p+q+r$, $B_0$ count stocked pairs and $G$ count GHZ factors. Write $a=b_(A D)$, $c=b_(B C)$ and $f=q+b_(B D)$. The excess is $e=w dot y-3m-s dot b-2G$.

Let $p_*$ be the weight of a product filter $K$ on the pure group input, $q_*$ its unnormalized squared overlap with the target, and $b_*=tr(K tau K^dagger)$ its weight on a comparison state $tau$. Choose the state as a product over elementary factors, before knowing the orders or groups.

#result[Comparison lemma][For every group of at most four sources and every order, $q_*=p_*$ implies $d^e p_*<=b_*$. In both families $b_*>=d^(-12)p_*$ holds even without exactness.]

For the matching family replace every shared computational letter by a uniform classical word, repeated identically at its readers. In particular both cluster letters are dephased. For the path family make only the following changes to this prescription.

+ Leave the $A D$ and $B C$ stock pairs in their original pure states.
+ For each $B D$ stock use two *independent* maximally mixed ends.
+ On each $Q$ cluster keep the common classical $A C$ word, but give $B,D$ independent maximally mixed ends, independent also of the $A C$ word.

Every pure source lies in the support of its replacement, whose nonzero eigenvalues are all equal and at least $d^(-3)$. This proves the unconditional part of the lemma. In S5a–d a word is a full tuple of the indicated letters.

#pagebreak()
== The estimates before imposing exactness
We will use the bounds $d^D q_*<=b_*$ with the following exponents. Put $D_0=Y-2m-B_0-G$ and $x_+=max(x,0)$. Then
$
 D_"matching" &= D_0+max(p,q,r), \
 D_"path" &= D_0+r+(a-y_(A D))_+ +(c-y_(B C))_+ .
$
For the path, when $min(a,c)=0$, also use $D_0+p$, taking the larger bound. The exponent can have either sign.

The matching estimate is the word argument of \[4, Sec. 7\]. Choose the split with largest count $h$ among $p,q,r$. Expand all other letters into $T=d^(2(m-h)+B_0+G)$ equally weighted words. For each fixed word the remaining coefficient matrix on the two sides is $F/N$, where $N=d^h$ and $F^dagger F=N I$. An internal target index is summed bilinearly at its two readers. By Cauchy–Schwarz the squared norm of the resulting array on crossing indices is at most the product of the two squared column norms. For each crossing word apply the operator bound for $F$, then Cauchy–Schwarz on the crossing words. With $A_u,B_v$ the products of column norms on the two sides, the squared overlap times $d^Y$ is at most
$
 N^(-1) sum_(u,v) A_u^2 B_v^2 .
$
This is $N$ times the corresponding test weight. Summing the original normalized superposition by Cauchy–Schwarz costs $T$ relative to the uniform test, which proves the estimate. Crucially, all three choices of split use the very same test.

== Path expansion
Expand the classical words except those of the cluster type on the split in use. The actual input at fixed $A C$ word $k$ from $Q$ contains normalized $B D$ pairs twisted by $chi(k dot ell_0)$, where $ell_0$ is the part of the $B D$ word $ell$ coming from $Q$. Absorb the twist at $B$. The independent mixed ends are invariant. Set $H=d^f$.

#pagebreak()
== Path estimate on the $R$ split
Here $N=d^r$. The number of expanded words is
$ T=d^(2p+q+B_0-a-c-b_(B D)+G) . $
At each fixed word, write $U_(z ell)$ for the joint $A,D$ column after application of the filters to their normalized retained $A D$ pairs. Likewise $V_(w ell)$ is the $B,C$ column using the $B C$ pairs. The $R$ letters $z,w$ index a Fourier matrix of order $N$. The remaining normalized coefficient is $chi(z dot w)/(N sqrt(H))$.

Contract the internal target pairs without their normalizations. At $A,D$ the squared norm can increase by at most $d^min(a,y_(A D))$. Indeed the contraction sums diagonal entries of the coefficient matrix on the internal registers, separately on each slice of the crossing outputs. Each matrix has rank at most $d^a$ from the retained stock and size $d^(y_(A D))$. Bound its trace by its nuclear norm and then by the Frobenius norm times the square root of the smaller rank bound. The same proof works at $B,C$.

Use the Fourier operator bound and Cauchy–Schwarz over both the crossing outputs and $ell$. With $u=min(a,y_(A D))+min(c,y_(B C))$ we obtain, at this fixed word,
$
 d^Y q_* &<= d^u/(N H)
    sum_(z,ell) norm(U_(z ell))^2 sum_(w,h) norm(V_(w h))^2 \
 &= d^u N H b_* .
$
In the last equality the two ends have independent indices $ell,h$, as required by the test. Summing the expanded words costs the factor $T$. The total multiplier is $d^u N H T$, giving precisely $D_"path"$.

#sub[The distinction between a duplicated classical word and independent maximally mixed ends is needed twice. It makes the two sums above a product, and it gives the Gram matrices in S5d.]

#pagebreak()
== Path estimate on the $P$ split
Suppose $c=0$. The reflection exchanging $A,C$ and $B,D$ gives the case $a=0$. Now $N=d^p$, $L=d^a$ and $T=d^(2r+q+B_0-a-b_(B D)+G)$. At a fixed expanded word the amplitude, apart from Bell target normalizations, is
$
 1/(N sqrt(L H)) sum_(u,v,h,ell) chi(u dot v)
   "contract"(A_(u h),B_(u ell),C_v,D_(v h ell)) .
$
Here $h$ runs over the retained $A D$ word. The contraction identifies every target letter at its two ends. The test weight at this word is
$
 b_* = 1/(N^2 L H^2) sum_(u,v,ell,s)
 norm(sum_h A_(u h) tensor B_(u ell) tensor C_v tensor D_(v h s))^2 .
$

Let $A_u$ be the matrix with columns $A_(u h)$. By an invertible change on $h$ with the inverse transpose at $D$ we can arrange
$
 sum_(u,ell) norm(B_(u ell))^2 A_u^dagger A_u = I_L .
$
The two displayed contractions are unchanged. For singular Gram matrices one may append zero output coordinates at $A$, perturb the columns to full rank there and then pass to the limit. Use a zero extension of the target on any extra coordinates. If all $B$ columns vanish the assertion is immediate.

Contract the pairs internal to each side separately at fixed $h,ell$. Use the Fourier bound in $u,v$ and Cauchy–Schwarz over $h,ell$ and the crossing outputs. The two squared norm sums are bounded by $L$ and $Z=sum_(v,h,ell) norm(C_v)^2 norm(D_(v h ell))^2$. The latter is exactly the numerator of the test after the change of basis. Therefore
$
 d^Y q_* <= (N L Z)/(N^2 L H) = N L H b_* .
$
Restoring $T$ gives $D_0+p$. All the estimates in S5a hold for arbitrary complex product filters.

#pagebreak()
= S5b. Checking the exceptional orders
When $e<=D$ the comparison follows immediately. For the other cases we need two consequences of saturating a balanced cut. Suppose that the input and output Schmidt ranks coincide there. Write the input coefficient matrix on its two local word bases as a nonsingular square matrix $H$. These bases exist in a simple form.

+ Crossing shared labels and letters of clusters of the other two matchings occur on both sides. They give a diagonal matrix of nonzero phases.
+ Each cluster of this matching has one repeated letter on each side. Its matrix is Fourier. Internal stocked pairs are fixed vectors inside the basis columns.

Each output support is spanned by the images of the corresponding input columns. This follows by equality of ranks. Every such image is nonzero, and its rank across the two sites on that side is bounded by the size of their internal stock. Yet every nonzero vector in the target support contains all internal target pairs. Thus on *each* side the internal demand cannot exceed the internal stock. Call this the column test.

== Reversing the cut
When there are no internal target pairs, write $T=U H V^top$ as in S5. Both $U,V$ are square and invertible. The identity $V^top T^(-1) U=H^(-1)$ now has an operational reading. Start with the target pairs and append the internal stocked pairs. Use the transposed local filters, contracting the internal stock inputs just as in the forward columns. Pin the GHZ letters consistently on the two sides and fix both letters of every cluster of this matching. Its inverse Fourier entry is nonzero. What remains, up to scalar, is exactly

+ the conjugate clusters on the other two matchings,
+ all the original crossing stock pairs.

Indeed $T$ is a permutation up to scale and the two-site columns only contain the internal entanglement just appended. No entangled projection across laboratories has been introduced. None of the seven ranks of this recovered tensor may exceed the starting ranks. This is the reverse rank test.

#pagebreak()
== Enumeration with a fixed price
The #source("verification/price_tests.py")[second verifier] uses the stabilizer of the price, of order eight or two, instead of all site permutations. Enumerate all 14-coordinate supplies of sizes one through four and all six-coordinate orders of total *zero* through twice that size. Retain those meeting all seven rank constraints. Within each orbit retain the lexicographically greatest supply, then greatest order. For each price the table counts orbits by sign of $e$.

#smalltab[
#table(columns:(1.52fr,1fr,.72fr,.72fr,1.1fr,.81fr,.75fr),align:(left,center,center,center,center,center,center),
 table.cell(fill:soft)[],table.cell(colspan:3,align:center,fill:soft)[*Matching*],table.cell(colspan:3,align:center,fill:soft)[*Path*],
 top([First test],[$-$],[$0$],[$+$],[$-$],[$0$],[$+$]),
 [Word estimate],[43,132],[3,097],[1,579],[163,147],[9,375],[2,134],
 [No GHZ, S3–4],[0],[0],[37],[0],[0],[120],
 [One full site],[0],[0],[26],[45],[140],[283],
 [Two full sites],[0],[0],[26],[1],[19],[92],
 [Conditional],[0],[0],[21],[0],[0],[17],
 [Column rank],[0],[0],[0],[4],[5],[4],
 [Reverse rank],[0],[0],[10],[0],[6],[27],
 [*S5c–d*],[*0*],[*0*],[*2*],[*0*],[*10*],[*4*])
]
The totals are 47,930 and 175,433. After testing $e<=D$ first, use S3–4 for positive excess without GHZ inputs. Otherwise at each ordered pair of sites in lexicographic order try single, double and conditional saturation in turn, then on each balanced cut in order try the column and reverse tests. The resulting sixteen cases all have $e-D=1$.

#result[Why test the cases of zero excess?][A weighted comparison can charge one cell's positive excess to a probability ratio. A second cell can contribute to that same ratio with the opposite sign. Declaring all zero-excess cells harmless without checking their weights would miss precisely this possibility. The enumeration also checks negative excess because the test need not dominate the original input with constant one.]

#pagebreak()
= S5c. The six positive cases and four zero cases
In this section omit nonzero overall scalars. Use the letters $i,j$ for $P$, $k,ell_0$ for $Q$, and $z,w$ for $R$, in the matching order of S1. Write $G$ for one factor on $A B C$ or $A B C D$. A six-digit string gives the internal demand.

== The two matching cases
Both have $P+Q+R+G$ and order 212100. The $A D|B C$ cut is saturated. Let $t$ be the GHZ letter. Use the inverse identity in S5b but keep the $R$ letters free. The $A$ filter is invertible. At fixed $t,z$, the $D$ columns indexed by $(j,ell_0)$ also form a basis since otherwise $U$ would have a kernel. Write $alpha_(t z)(i,k)$ for the corresponding members of the full dual basis at $A$ and $delta_(t z)(j,ell_0)$ for the dual basis at $D$ for this $t,z$. Duality here is bilinear.

For brevity write $ell=ell_0$. From $V^top=H^(-1) U^(-1) T$, after identification along the four target edge types,
$
 B_(t w)(i,ell) tensor C_(t w)(j,k)
  = chi(-i j-k ell) sum_z chi(-z w)
    alpha_(t z)(i,k) tensor delta_(t z)(j,ell).
$
A subscript at an absent GHZ reader is simply ignored. To see the duals explicitly, the $A D$ columns at fixed $t,z$ are all products of the indicated $A$ and $D$ basis members. The $A$ dual kills every other block. The $D$ dual then extracts $j,ell$.

Fix $t,w,i,k$ and treat $ell,j$ as two inputs. Slice the two $A$ output registers, the $A B$ and $A C$ bundles of dimension $d^2$ each, by all coordinate functionals. On the left the slice span is $X_i tensor Y_k$. Here $X_i$ consists of maps from $ell$ to the $B D$ register, obtained by spanning the slices of $B$, and $Y_k$ similarly maps $j$ to the $C D$ register.

#pagebreak()
== Invariance of the slice spaces
On the right the $alpha$ vectors indexed by $z$ are independent. Thus, with $Z_s$ the diagonal matrix of entries $chi(-s u)$ on letter $u$, the span identity is
$
 X_i tensor Y_k = cal(H) (Z_k tensor Z_i), quad
 cal(H)=Span_z {delta_(t z)} .
$
Each $delta_(t z)$ here is the invertible matrix from $(ell,j)$ to the two $D$ registers. In particular $cal(H)$ has dimension at most $d$ and contains an invertible matrix.

Set $i=k=0$, then vary $i$ with $k=0$. Taking all linear slices on the first factor proves $Y_0=Y_0 Z_i$ for every $i$. Likewise $X_0=X_0 Z_k$. The diagonal Fourier matrices span all coordinate projections. Neither space has a common kernel since $X_0 tensor Y_0$ contains an invertible operator. Hence each space has a nonzero element supported on each individual column, giving dimension at least $d$. Their product has dimension at least $d^2>d$, a contradiction.

== Four path cases of positive excess
The two choices of $G$ give four cases in
$
 P+Q+A D+G &-> 212000 , \
 P+B D+A D+G &-> 211000 .
$
Both $A,C$ are full, sharing $t$ and the optional $k$. The number of shared letters equals the $A C$ demand. By the direct-sum argument of S4 each block therefore has virtual dimension one. Fix the block and write $x$ for the $A D$ stock. The $B D$ letter $ell$ comes from $Q$ or stock, using $k=0$ in the stock case. We obtain
$
 chi(i j) sum_ell chi(k ell) B_(i ell) tensor D_(j x ell)
   = L_(i x) tensor R_j .
$
Here $L$ and $R$ are bases of the $A B$ and $C D$ outputs. For fixed $i$, the $d$ vectors $B_(i ell)$ span the $d$ independent $L_(i x)$. Write the latter in that basis with coefficients $X_(i x ell)$. Then $chi(k ell) D_(j x ell)=chi(-i j)X_(i x ell)R_j$. Taking $j=0$ makes $X$ independent of $i$, impossible at $j=1$.

#pagebreak()
== The ten path cases with zero excess
The remaining orders have no GHZ factors. They are listed here in full. In the table $n$ counts $P,Q,R$ and $b$ counts the stock links in S1 order.

#smalltab[
#table(columns:(.6fr,1fr,1fr,1fr,1.8fr),align:(center,center,center,center,left),
 top([$n$],[$b$],[$y$],[Full sites],[Argument]),
 [121],[000000],[321000],[$A$],[Fourier blocks],
 [121],[000000],[222000],[$A,C$],[Fourier blocks],
 [111],[000100],[221000],[$A,C$],[Fourier blocks],
 [120],[000010],[221000],[$C$],[Short span],
 [120],[000010],[212000],[$A,C$],[Dual Gram],
 [110],[000110],[211000],[$A,C$],[Dual Gram],
 [100],[000210],[210000],[$A,C$],[Dual Gram],
 [110],[000011],[111011],[$A,C$],[Block determinant],
 [100],[000111],[110011],[$A,C$],[Block determinant],
 [200],[000011],[111011],[$A,C$],[Phase masks])
]

For rows 2, 3 and 5–9 undo $A,C$. As before, each common $k$ has a one-dimensional virtual space because $y_(A C)=q$. In rows 1 and 4 undo only the indicated full site. At fixed $k$ the other site has conditional equality as in S3. In row 1, $C$ has two remaining letters and two $C D$ pairs. In row 4, $A$ has two remaining letters and two $A B$ pairs. Thus that site's image at fixed $k$ fills its two-pair space times a fixed line on its $A C$ register.

Consequently in each of these nine rows we can use independent lists $L^k,R^k$ of slices onto the remaining outputs from $A,C$ respectively. At a site full before conditioning this follows by independence of its undone rows, whose shared virtual coordinate is a fixed line at $k$. At a conditionally full site use the dual of the just-described basis. We suppress $k$ when it is fixed.

#pagebreak()
== Fourier blocks
For the first three rows, combine all $B D$ letters into $ell$ of length $f=2$, keeping its $Q$ part $ell_0$. The slice equation is
$
 sum_ell chi(k dot ell_0) B_(i w ell) tensor D_(j z ell)
  = chi(-i j-z w) L_(i z) tensor R_(j w).
$
Flatten with rows $(i,w,B)$ and columns $(j,z,D)$. The left side has rank at most $d^2$. On each row group at fixed $i,w$ take the coordinates on $B$ dual to the independent $L_(i z)$ as $z$ varies. On the columns at fixed $j,z$ use the analogous dual to $R_(j w)$. The resulting matrix has $d^2$ separate diagonal blocks indexed by $(w,z)$, each a Fourier matrix in $(i,j)$ up to a nonzero scalar. This demands rank $d^3$.

== A minimal factorization and the short span
In rows 4–7 write $x$ for the retained $A D$ letter. Now
$
 sum_ell chi(k dot ell_0) B_(i ell) tensor D_(j x ell)
  = chi(-i j) L^k_(i x) tensor R^k_j . $ <two-letters>
Flatten on $(i,B)$ against $(j,x,D)$. Taking dual coordinates on $B$ at each $i$ and on $D$ at each $j$ gives the Fourier matrix tensored with the identity on $x$. Thus the factorization through $d^2$ values of $ell$ has minimal size. Its two families span exactly the column and row spaces of the displayed matrix. In particular each $D_(j x ell)$ lies on the line of $R^k_j$, and for each $j$ those vectors together span that line. They are independent of $k$, so the line is also independent of $k$.

In row 4 this is impossible. All $d^3$ undone $C$ rows would lie in the $A C$ register of dimension $d$ times the span of just $d$ vectors $R_j$ on the $C D$ register. This gives at most $d^2$ dimensions. For rows 5–7 we instead use the factorization to bound the weight.

#pagebreak()
= S5d. Comparing weights at equality
We must prove $b_*>=p_*$ in rows 5–10 of the path table. Row 10 has a short argument. Dephasing the two $P$ factors averages independent phase masks applied entirely on the two full sites $A,C$. On the filtered output these become local matrices similar to unitaries, each with determinant of modulus one. They cannot reduce the norm of a Bell target. Indeed for the product of their positive squared magnitudes, the logarithm of its expectation is at least the expectation of its logarithm, by scalar Jensen in an eigenbasis. The latter is zero by the maximally mixed site marginals and the determinants. Average over the masks.

== Coordinates for rows 5–9
For these five rows put $J=d^q$. Use raw sums over input words with unit-modulus phases. Absorb a scalar into the filters so the exact output on that sum is the raw Bell target. Multiply *both* actual and comparison weights by the number of input words, the squared norm of the input sum. Denote the new weights by $P_0,B_0'$. The comparison weight is a sum over the $J$ shared $k$ values. In each summand replace the coherent $ell$ in the original amplitude by *independent* indices at $B,D$ and divide the resulting sum of squares by $d^f$. This factor is the ratio of the original $d^f$ possibilities to the new $d^(2f)$. Keep the other low-price stock pairs coherent.

Use hats for bilinear dual bases, so the dual matrix of $M$ is $M^(-top)$. Suppress $k$ within a summand. In the original, non-undone $A,C$ columns the virtual factors are $u_k,v_k$, dual bases on $A C$, and their remaining factors are the duals of $L^k,R^k$. This follows by inverting the direct-sum bases in S4, with one virtual coordinate per block. In particular $norm(u_k) norm(v_k)>=1$.

For any sublist $M$ of basis columns and the corresponding dual sublist $hat(M)$, the Gram matrix of $hat(M)$ dominates $(M^dagger M)^(-top)$. Project the conjugates of the dual columns orthogonally onto the span of $M$. The projected columns are $M(M^dagger M)^(-1)$. Removing the projection can only increase the Gram matrix.

#pagebreak()
== Rows 5–7. Dual Gram matrices
Here the target is a product of $q$ pairs on $A C$, two on $A B$ and one on $C D$. Thus $P_0=J d^3$. Write $A_(i x)=u_k tensor hat(L)_(i x)$ and $C_j=v_k tensor hat(R)_j$ at the fixed $k$. Put $L_i$ for the $d$ columns indexed by $x$ and $Y_i=L_i^dagger L_i$.

The minimal factorization on the preceding pages gives a nonsingular matrix $U$ with rows $(i,x)$, columns $ell$, and $W=U^(-top)$ such that
$
 B_(i ell) &= sum_x L_(i x) U_((i,x),ell), \
 chi(k dot ell_0) D_(j x ell) &= R_j sum_h chi(-h j) W_((h,x),ell).
$
Indeed these formulas use one change of basis on the middle dimension of a full-rank factorization and its inverse. Let $U_i,W_i$ be block rows and $X_i=U_i U_i^dagger$. The comparison summand is
$
 B_k = d^(-2) sum_(i,j,ell,s) norm(C_j)^2 norm(B_(i ell))^2
             norm(sum_x A_(i x) tensor D_(j x s))^2 .
$
Drop the factors $norm(u_k)^2 norm(v_k)^2$ and $norm(R_j)^2 norm(hat(R)_j)^2$, each at least one. The sum over $ell$ gives $tr(Y_i X_i)$. In the remaining squared norm the twist is scalar. Fourier orthogonality in $j$ gives $d$ times the sum of squares over $h$. Hence
$
 B_k &>= 1/d sum_(i,h) tr(Y_i X_i) tr(hat(L)_i^dagger hat(L)_i W_h W_h^dagger) \
 &>= 1/d sum_(i,h) tr(Y_i X_i) tr(Y_i^(-1) X_h^(-1)) >= d^3 .
$
The second line uses the dual Gram bound on $L$ and on the transposed rows of $U$, then transposes both matrices inside the trace. Each product of traces is at least $d^2 (det X_i slash det X_h)^(1/d)$ by arithmetic–geometric mean on the positive eigenvalues. The ratios have geometric mean one over $i,h$. Summing over $k$ proves the comparison.

#pagebreak()
== Rows 8–9. One retained link on each side
Now $f=1$, $P_0=J d^4$. Denote the $A D,B C$ stock letters by $x,y$ respectively. On the output use registers $U,V,X,Y$ for $A B,C D,A D,B C$. Absorb $chi(k dot ell_0)$ into $D$ at this fixed $k$. After undoing $A,C$,
$
 sum_ell B_(i y ell) tensor D_(j x ell)
    = chi(-i j) L_(i x) tensor R_(j y) .
$
Here $L$ is a basis on $U tensor X$ and $R$ on $V tensor Y$. Grouping the output as $B=(U,Y)$ and $D=(V,X)$ is understood. The flattening on $(i,y,U,Y)$ against $(j,x,V,X)$ has rank at most $d$.

For each $i$ regard all $L_(i x)$ as a matrix with rows $U$ and columns $(x,X)$. Contract $V$ and $(y,Y)$ with fixed generic functionals, preserving a nonzero scalar for each $R_j$. This is a row and a column operation on the indicated flattening. The rows at each $i$ are now the rows of that matrix tensored with the Fourier row $i$ times a common nonsingular diagonal. The spans for different $i$ are independent. Hence the sum of the $d$ nonzero ranks is at most $d$. Each is one, and the analogous conclusion holds for $R$. Write
$
 L_(i x)=rho_i tensor alpha_i[dot,x], quad
 R_(j y)=sigma_j tensor gamma_j[dot,y].
$
The bracket denotes a column. By the basis property $rho,sigma$ are bases and all $alpha_i,gamma_j$ are invertible $d$-square matrices. Since the flattening reaches rank $d$, its factorization is minimal. As in the previous case,
$
 B_(i y ell)=rho_i tensor b_(i ell)[dot,y], quad
 D_(j x ell)=sigma_j tensor h_(j ell)[dot,x].
$
Cancellation leaves a matrix identity
$
 sum_ell b_(i ell) tensor h_(j ell) = F_(i j) gamma_j tensor alpha_i ,
 quad F_(i j)=chi(-i j) .
$

#pagebreak()
== Determinants in two orders
Let $cal(B)$ have $(i,ell)$ block $b_(i ell)^top$, and $cal(E)$ have $(ell,j)$ block $h_(j ell)$. Define
$
 X_i=sum_ell b_(i ell)^dagger b_(i ell), quad
 Y_j=sum_ell h_(j ell)^dagger h_(j ell).
$
Consider the $d^3$-square matrix with entries
$
 M_((i,s,y),(j,x,t))=F_(i j) alpha_i[s,x] gamma_j^top[y,t].
$
It acts first by $gamma_j^top$ on $t$, then by $F$ on $j$, then by $alpha_i$ on $x$. By the matrix identity it also acts by $cal(E)$ on $(j,x)$ followed by $cal(B)$ on $(ell,t)$, leaving the other coordinate unchanged at each step. Taking absolute determinants and then the $d$th root gives
$
 abs(det cal(B) det cal(E))^2 =
 d^(d^2) product_i abs(det alpha_i)^2 product_j abs(det gamma_j)^2 .
$
The #source("formal/BlockDet.lean")[Lean proof] checks both factorizations and the determinant identity before absolute values. Apply the block Hadamard inequality to the row Gram matrix of $cal(B)$, whose diagonal blocks are $X_i^top$, and the column Gram matrix of $cal(E)$, whose diagonal blocks are $Y_j$. Thus $product_i det X_i product_j det Y_j$ is at least the right side. Equivalently, orthogonally removing earlier blocks cannot increase a block's Gram determinant.

For the mixed ends sum independently over $ell,s$. Contracting the coherent $A D,B C$ letters with the dual columns introduces the inverses of $alpha_i,gamma_j$. Dropping the virtual and $rho,sigma$ norm products as before gives, with Frobenius norms,
$
 B_k >= 1/d sum_(i,j)
   (sum_ell norm(b_(i ell) gamma_j^(-1))^2)
   (sum_s norm(h_(j s) alpha_i^(-1))^2) .
$
These two traces have product at least
$ d^2 ((det X_i det Y_j)/(abs(det gamma_j)^2 abs(det alpha_i)^2))^(1/d) . $
By the determinant bound the geometric mean of the powered ratios over $i,j$ is at least $d$. Hence $B_k>=d^4$. This proves $B_0'>=P_0$ and completes the comparison lemma.

#pagebreak()
= S6. An exponential converse with varying groups
Fix $d$, the size limit and a price with largest link value $w_*$. Let $psi$ be the normalized pure input of a group. For a product filter $K$ set
$
 p=norm(K psi)^2, quad q=abs(⟨Phi_y|K|psi⟩)^2, quad
 b=tr(K tau K^dagger), quad t=tr(K^dagger K).
$
Take the fixed sourcewise product state $tau$ of S5a at sizes three and four. At sizes one and two take the original state, so $b=p$. For the additional rows we have proved
$
 b>=d^(-12)p, quad q=p ==> d^e p<=b, quad e=W-C.
$
For a nonempty group $t>=d p$. In fact some site has largest squared Schmidt coefficient at most $1/d$. The positive product operator $K^dagger K/t$ is a mixture of product projectors when $t>0$, so its expectation is at most $1/d$.

#result[Transfer lemma][For any $eta>0$ there is one finite $L>1+eta$, at least $w_*$, such that every such group and order satisfy
$ d^e q^L <= b p^(L-1-eta) t^eta . $]

#proof[For positive $q$ the claim is
$ e <= log_d(b/p)+L log_d(p/q)+eta log_d(t/p) . $
If $Y>=4k$ some site needs degree at least $Y/2$ but has input log rank at most $k$. Projection onto its available support gives $q/p<=d^(k-Y/2)$. Taking $L>=4(w_*+12)$ suffices since $e<=w_* Y$. Empty groups need only this rank argument with available rank one for positive orders. For an empty order and group the bound is immediate.

On the remaining finite list normalize $t=1$. The set of product maps is compact by taking the continuous tensor product of the unit Frobenius spheres at the sites. For $eta log_d(1/p)>e+12$ the claim already holds. On the compact remainder $p$ is bounded away from zero. The closed set where $log_d(b/p)+eta log_d(1/p)<=e$ contains no exact hit, by $1/p>=d$. There $q/p$ has maximum strictly below one if the set is nonempty. Thus $L$ can be chosen uniformly. The strict margin here allows equality in the comparison lemma.]

#pagebreak()
#sub[*Formal version.* For $eta=1/m$ with $m$ a positive integer, #source("formal/Reference.lean")[Reference.lean] takes $t=1$, $B=(b/d^e)^m$ and $c=d^(-m(12+e))$. It proves $q^(m+1+n)<=B p^n$ for all sufficiently large integers $n$, i.e. $L=(m+1+n)/m$. The compact set, continuity and input inequalities are hypotheses.]

== Extra ports and summation
If a group supplies exterior ports, let $q$ now mean the squared norm after projection only on its internal target. Slice the exterior in a product basis. Each slice is again a local product map. Its $q,b,p,t$ sum separately to those for the unsliced map. Take the $L$th root of the transfer bound. The exponents on $b,p,t$ are nonnegative and sum to one. Hölder's inequality therefore gives the same bound with the internal $e$.

For a full record $l$ let $r$ count pairs connecting distinct cells. We have
$
 p_l=product_J p_J, quad b_l=product_J b_J, quad
 t_l=product_J t_J, quad q_l<=d^(-r) product_J q_J .
$
Indeed after all internal projections the residual tensor at each vertex of the group graph has squared norm $q_J$. Each repeated index appears at two different vertices. Take absolute values and apply Cauchy–Schwarz to its two incident tensors holding the other indices fixed. Replace the tensors by their partial Euclidean norms. Iteration leaves the product of their norms. The normalized Bell factors give the displayed power.

Let the total excess be at least $epsilon N$. Its exterior part is at most $r w_*$. Since $L>=w_*$ we obtain
$
 q_l <= d^(-epsilon N/L) b_l^(1/L) p_l^(1-(1+eta)/L) t_l^(eta/L).
$
Regardless of the partitions the $b_l$ refer to one and the same global input. Thus completeness gives $sum_l b_l<=1$ as well as $sum_l p_l<=1$ and $sum_l t_l<=D^N$, where $D$ is the Hilbert-space dimension of one batch. Summing by Hölder again yields
$
 p F=sum_l q_l <= d^(-(epsilon-eta log_d D) N/L).
$
This holds for countable instruments by finite subsums. Choose $eta$ small enough to keep the exponent positive.

All additional rows now have the exponential converse. The unrestricted rows have it by \[4\]. At any fixed rate above the minimum at least one row has a positive linear excess. Together with S2 this proves Theorems 1–2. This argument makes no optimality claim for the exponents of the extra prices.

#pagebreak()
= S7. The finite bridge experiment
The protocol in Fig. 1 is an instance of the bridge construction of \[4\]. Include its full record here to fix the convention of the scoring program. Add the phase $w(u+y)$ using the copies at $B,D$, and subtract $u t+y s$ locally at $A,C$ before replacing $t,s$ by $x+t,v+s$. At $B,D$ record
$
 beta=s-w-x, quad delta=t-w-v
$
on the respective copies of $s,t$. Erase both copies of $w$ with Fourier bras $d^(-1/2) chi(-h w)$. Denote the sum of the two frequency outcomes by $H$.

Set $z=x+w+v$. The two new registers at $A,C$ hold $z+delta,z+beta$ respectively. The full exponent on the retained letters is
$
 x y+u v+w (u+y)-u t-y s-H w
 = -u delta-y beta-H(z-x-v) .
$
After the broadcast one can remove both offsets and all linear phases locally. The surviving variables $x,u,y,v,z$ are free. Each of the $d^4$ records has probability $d^(-4)$, since the initial amplitude is $d^(-7/2)$, the two Fourier bras contribute $d^(-1)$ and there are $d^5$ surviving strings.

#sub[*The qubit instance.* The file #source("circuits/bridge.qasm")[bridge.qasm] reserves the three $A$ ports, four $B$, three $C$ and four $D$ ports in that order. The first two flags are the frequency outcomes. The next two are $delta,beta$. It uses two layers of two-qubit gates for preparation and two more for local processing when the required connections are available. These depths exclude one-qubit gates, measurement, communication and calibration overhead.]

== An exact exponent with record-dependent groups
For the inventory of Fig. 1, $N$ batches and $M$ orders, let $V_(N,M)$ be the supremum of $p F$ over the S1 class at a group limit $2<=k<=4$. We prove
$
 d^(-max(0,5M-floor(9N/2))) <= V_(N,M)
   <= d^(-max(0,5M-9N/2)) .
$
The bounds agree for even $N$ and whenever $10M<=9N$. At $k=2$ the lower bound is always exact (#source("paper/gap.pdf")[companion paper, S15]). For $k=3,4$ the upper bound is also attained for all $N$ in square dimensions. Thus for $M/N -> R$ the exact exponent $-log_d(V_(N,M))/N$ tends to $max(0,5R-9/2)$.

#pagebreak()
== One comparison state for every partition
Write $n,b,a,c$ for the counts in a cell of $P,B D,A D,B C$, and $Y$ for its total internal demand on $A B,C D,A C$. Use a comparison state $tau$ which is maximally mixed on *all individual ports* of the $P$ and $B D$ factors and pure on the retained $A D,B C$ pairs. In particular different cells always receive restrictions of the same product state.

Write $p_0$ for the record weight on the actual normalized input, $t_0$ on $tau$, and $q_0$ for the squared overlap with the normalized target, including probability. For every cell and product filter we claim
$
 d^(2Y) q_0^2 <= d^(3n+b+a+c) p_0 t_0 .
$
The product on the right permits a probability bound simultaneously with an overlap bound.

#result[When $n+b<=a+c$][Group the sites as $A D|B C$. Disregarding the locally held pure stock, the input is maximally entangled of rank $S=d^(2n+b)$, and the comparison state is maximally mixed on each side. All $Y$ target pairs cross. The usual rank estimate gives $d^Y q_0<=S p_0$. For the two effective matrices $U,V$ on the crossing registers, including the action on the retained pure pairs, the unnormalized target contraction is a sum over equal indices on both sides. Absorb all Fourier phases into one matrix. Cauchy–Schwarz gives
$
 d^Y q_0<=norm(U)^2 norm(V)^2/S=S t_0 .
$
These are Frobenius norms. Multiply the bounds and use $2(2n+b)<=3n+b+a+c$.]

The remaining case has $n+b>a+c$. Since the cell has size at most four, at least one of $a,c$ is zero. Reflect the network by exchanging $A,C$ and $B,D$ if needed, so $c=0$. The next argument works for any counts with this one-sided stock condition.

#pagebreak()
== Normalizations with one retained link type
Write $I=d^n$, $H=d^a$, $J=d^b$. Use $i,j$ for the two $P$ words and $h,t$ for the $A D,B D$ words. The target coordinates on $A B,C D,A C$ are $x,y,z$, each grouping all pairs of that type. Let $A,B,C,D$ denote the local matrices, displaying input and output indices separately. Drop all normalization constants to form the output vector
$
 O=sum_(i,j,h,t) chi(i dot j) A_(i h) tensor B_(i t) tensor C_j tensor D_(j h t).
$
Let $Z$ be its contraction with the raw target, using $x,y,z$ at their two readers. Define the matrix
$
 U_((i,x,z),(j,t,y))=sum_h A_(i h)[x,z] D_(j h t)[y].
$
We have
$
 p_0 = norm(O)^2/(I^2 H J), quad
 q_0 = abs(Z)^2/(d^Y I^2 H J), quad
 t_0 = (norm(U)^2 norm(B)^2 norm(C)^2)/(I^4 H J^2) .
$
For $t_0$ the $A D$ pair is still normalized, while the two copies of each other letter now range independently. The desired estimate becomes
$
 abs(Z)^4 <= I H norm(O)^2 norm(U)^2 norm(B)^2 norm(C)^2 .
$

Take a singular value factorization of $U$ through its at most $H$ nonzero singular values. Split their square roots equally between the two sides and pad with zero columns. This replaces $A,D$ in the displayed formula for $U$ without changing $O,Z$ or $t_0$. With the new matrices
$
 norm(A) norm(D) = sum_i sigma_i(U) <= sqrt(H) norm(U).
$
The change need not define a physical instrument. It is a factorization of one matrix in a one-record inequality. The distinction matters since a bound with the original separate Frobenius norms could depend on the partition.

#pagebreak()
== Filtering both output spaces
Suppose the local matrices are nonzero. Write $G_B=B B^dagger/norm(B)^2$ and $G_C=C C^dagger/norm(C)^2$. In the contraction for $Z$, multiply each of $B,C$ on its output by its corresponding $G^(s/2)$. Use powers on the support and zero elsewhere. At $s=0$ the amplitude is unchanged. The two boundary bounds below hold also under arbitrary phases on the nonzero eigenvalues.

At real part $+1$ move both filters to the raw target. The outputs at $B,C$ jointly contain exactly one end of every requested pair. The resulting target norm squared is $tr(G_B) tr(G_C)=1$. This bounds the amplitude by $norm(O)$.

At real part $-1$ the filtered maps $B',C'$ have operator norms at most $norm(B),norm(C)$ respectively, by singular value decomposition. Write
$
 X_(i h t)[z] &= sum_x A_(i h)[x,z] B'_(i t)[x], \
 Y_(j h t)[z] &= sum_y C'_j[y,z] D_(j h t)[y].
$
At each $i$ the transpose of the block of $B'$ indexed by $t$ has the same operator norm as that block, bounded by $norm(B)$. At each $j$ reshape the *single column* $C'_j$ as a matrix from $y$ to $z$. Its operator norm is at most its Frobenius norm, at most $norm(C)$. Here we need $c=0$. Therefore
$
 norm(X)<=norm(A) norm(B), quad norm(Y)<=norm(C) norm(D).
$
The contraction sums $chi(i dot j) X_(i h t)[z] Y_(j h t)[z]$. By the Fourier operator norm and Cauchy–Schwarz over $h,t,z$ its modulus is at most
$
 sqrt(I) norm(X) norm(Y) <= sqrt(I H) norm(U) norm(B) norm(C) .
$
Apply the finite interpolation lemma of \[4, Sec. 7\] with two points, or the three-lines theorem. The squared amplitude at zero is bounded by the product of the two boundary bounds. This proves the claim. A zero map is immediate.

#pagebreak()
== From cells to arbitrary batches
Exterior ports are sliced and summed by Cauchy–Schwarz as in S6. Each external pair loses $1/d$ in squared overlap, precisely its required factor. On record $l$, multiply the cell bounds and restore all $5M$ requested pairs. The exponent in the product is $3(2N)+3N=9N$. We obtain
$
 d^(10M) q_l^2 <= d^(9N) p_l t_l .
$
Here $t_l$ is the weight on *one* state, independent of how the record groups its inputs. Cauchy–Schwarz and completeness give the strengthened bound
$
 p F <= d^(9N/2-5M) sqrt(p) .
$
One may also choose the internal allocations on each record. The fixed total order is the only quantity used in the last step. The #source("formal/BridgeMoment.lean")[formal checks] include the Fourier contraction, normalization and summation. The #source("verification/bridge_moment.py")[finite verifier] checks all 69 nonempty inventory types up to size four. It includes sample integer filters in dimensions two, three and four.

== Attaining the exponent
Use the following two-source constructions from S2. Each ordered triple counts $A B,C D,A C$.
#smalltab[
#table(columns:(auto,1fr,1fr,.25fr,auto,1fr,1fr),align:center,
 top([Name],[Supply],[Output],[],[Name],[Supply],[Output]),
 [$S$],[$B D+A D$],[100],[],[$T$],[$B D+B C$],[010],
 [$X$],[$P+A D$],[101],[],[$Y$],[$P+B C$],[011],
 [$U$],[$P+B C$],[110],[],[$V$],[$P+B D$],[110],
 [$W$],[$P+A D$],[110],[],[],[],[])
]
On two batches, $T X Y V W$, $S X Y U V$ and $S Y U V W$ supply the full order less any chosen one of $A B,C D,A C$, respectively. On one batch $Y V$, $X U$ or $U V$ does the same with one unused stock pair. A string of names means independent uses. In particular, two batches can lose exactly one pair and still use groups of size two.

#pagebreak()
== Integer rounding and square dimensions
Take $floor(N/2)$ double batches and a single batch if needed. Relative to $N$ complete orders each part misses exactly one pair, freely chosen among the three edge types. First place these losses on unneeded pairs. If any losses remain, put them on requested slots and pad each missing pair with $|0 0⟩$. For $M>N$ pad the extra orders too. There are precisely $max(0,5M-floor(9N/2))$ padded pairs, each contributing $1/d$ to squared fidelity. This proves the lower bound even for fixed partitions.

For $d=h^2$ and $k>=3$, one can implement a half-pair loss on a single batch. Use $P+B C$ for $C D,A C$. In the other group $P+A D+B D$, write the $A B$ label $i$ of the cluster as two base-$h$ digits. Split each stock pair into two rank-$h$ Bell pairs by local relabeling.

+ Use one rank-$h$ link from each site $A,B$ to copy one digit of $i$ coherently to $D$. To copy a digit $u$, subtract it from the local half of a Bell pair and measure the difference $s$. Subtract $s$ from the remote half, leaving $u$ there. The outcome is uniform and does not reveal $u$.
+ At $D$ the two digits and the $C D$ label $j$ are available. Apply the diagonal phase $chi(-i j)$, measure the digits in Fourier bases and correct their linear phases on the original digits. The full $A B,C D$ pairs remain. This requires no factorization of the cyclic character.
+ Swap the two unused rank-$h$ links into one more $A B$ pair. Embed it in the first $h$ levels of a requested pair, contributing squared fidelity $h/d=1/sqrt(d)$.

When $N$ is odd and $10M>9N$, the $5 max(N-M,0)$ unneeded positions fit within the $floor(N/2)$ double-batch losses. Thus the half-pair can always be used on the remaining single batch. This attains the upper bound. For $k=3,4$ in nonsquare dimension the exact odd-batch value above the rate threshold is open. In this regime an unrestricted three-source protocol strictly improves on the integer lower bound by using the construction of #source("paper/gap.pdf")[the companion paper, S14] on $P+A D+B D$. In prime dimension the integer lower bound is optimal for stabilizer processing. Indeed S1 of that paper forces each nonzero stabilizer record into a deterministic protocol with the same partition, and its squared fidelity is a power of $1/d$.

#pagebreak()
= S7b. A bound using only cluster dephasing
== A single qubit batch with a different partition on each record
This separate calculation illustrates why normalized branch fidelity alone cannot yield Theorem 3. It uses $d=2$ and $N=1$. Its final instrument bound is weaker, but the individual branch estimate in case II has a matching limiting family. Write $p_l$ for the probability of a refined record and $q_l$ for its squared overlap including probability. As reference $tau$ take the mixture obtained by dephasing just the two clusters in their computational bases, keeping all three Bell links pure. Write $b_l=b_(K_l)(tau)$. We prove
$
  q_l <= p_l/2+b_l/4 .
$
Since $sum_l b_l<=1$, this implies $p F<=p/2+1/4$. In this proof drop the subscript and use $p,q,b$ also for individual parts of a split. All three quantities multiply over parts when no output crosses the split, since the reference factors too. Refinements of a local output from an empty input may be included in either part.

Coarsen the record to any two nonempty parts, taking the smaller part first. If any pair connects the parts, $q<=p/2$ by the squared largest Schmidt coefficient of the target. If an internal order violates any cut in either part, the source rank across that cut is at most half the flat target rank. This too gives $q<=p/2$.

#smalltab[
#table(columns:(.38fr,1fr,1fr,1.26fr,1.24fr),align:center,
 top([Case],[Inputs],[Order],[Other inputs],[Other order]),
 [I a],[$P$],[$A B,C D$],[$P,B D,A D,B C$],[$A B,C D,A C$],
 [I b],[$2P$],[$2A B,2C D$],[$B D,A D,B C$],[$A C$],
 [II],[$P,B C$],[$C D,A C$],[$P,B D,A D$],[$2A B,C D$],
 [III],[$B D,B C$],[$C D$],[$2P,A D$],[$2A B,C D,A C$])
]
#cap[*Surviving internal allocations.* Also reflect II and III by exchanging $A,C$ and $B,D$ simultaneously. Each laboratory letter in an order names a reader. A numeral counts identical pairs or clusters.]

To reproduce the enumeration assign one or two of five inputs to the first part and assign each of five pairs a part. On the four single-site cuts and $A B|C D,A C|B D,A D|B C$, add $(1,1,1,1,1,2,2)$ per cluster and one per crossing link. Require componentwise domination for each part. Of $15 times 32$ labelled choices, 21 pass, giving six types up to copies.

#pagebreak()
== Case I and the smaller part of II
In the first row one $P$ cannot have squared conditional fidelity above $1/2$ to $A B,C D$. Indeed for spin reversal use complex conjugation followed by $Y$ on each of the four qubits. The cluster is orthogonal to its reversal. Its bilinear self-pairing remains zero under local maps, by $M^T Y M=det(M)Y$. A product of two Bell pairs is invariant up to phase. Its squared projections on a normalized output and the reversed output are equal and sum to at most one. This proves $q<=p/2$ for the full record in I a.

In the second row write $i,j$ for the two-bit cluster letters, with signs $H_(i j)=(-1)^(i dot j)$. The four filtered site vectors are $A_i,B_i,C_j,D_j$. Use unnormalized target $T$ of squared norm 16. In both $q$ and $b$ omit the common squared normalization of the source. Then
$
 16q=abs(sum_(i,j) H_(i j) (A_i^T B_i)(C_j^T D_j))^2
 <= 4 (sum_i norm(A_i)^2 norm(B_i)^2)
 (sum_j norm(C_j)^2 norm(D_j)^2)=4b ,
$
using $H H^dagger=4 I$. On the other part the input equals its reference, so $q<=b/4$ for the whole record.

In the smaller part of II, fix the two bits $i,j$ of $P$. The input still contains the pure $B C$ link, and the filtered word factors across $A D|B C$. Both target pairs cross. Thus its squared projection on the normalized target is at most a quarter of its squared norm. Summing the four word amplitudes by Cauchy–Schwarz gives $q<=b$ on this part.

#result[Plan for the larger part of II][We prove *both* $4q<=3p$ and $4q<=3b$ on $P,B D,A D$ with order $2A B,C D$. Since on its complement $q<=min(p,b)$, combining the two bounds in proportions $2/3$ and $1/3$ proves the required record inequality. A bound on the normalized state alone would miss the contribution of the other cases.]

#pagebreak()
== Case II is controlled by two pairs of lines
The unnormalized target is $T=Vect(I_4) tensor Vect(I_2)$ on $A B,C D$ of squared norm eight. Here $vec$ lists matrix entries as a two-site vector. For the cluster bits $i,j$ the local columns are
$
 A_i,B_i in CC^(4 times 2), quad C_j in CC^2, quad
 D_j in CC^(2 times 4).
$
The extra indices at $A,B$ are the stock letters $a,b'$ read together at $D$. Denote by $C$ the matrix with columns $C_0,C_1$. Ignore the same source normalization throughout.

Assume first that $C$ is invertible. Define $S=C "diag"(1,-1) C^(-1)$. There is an orthonormal basis in which
$
  S=mat(0,s; s^(-1),0), quad s>0 .
$
Indeed $S^2=I$ gives $(S^dagger S) S=S(S^dagger S)^(-1)$. For distinct singular values, $S$ exchanges the two orthogonal right singular lines. Choose phases. For equal singular values it is a Hermitian unitary of trace zero, so rotate its eigenbasis.

In these coordinates consider $c_±=(1,±upright(i))^T/sqrt(2)$. For any nonzero $v$ the sum of the two squared projections of $c_+$ on the lines $v$ and $S v$ is at most $3/2$. Indeed the quantities
$
  2 abs(c_+^dagger v)^2-norm(v)^2 , quad
  2 abs(c_+^dagger S v)^2-norm(S v)^2
$
are opposite. At least one normalized projection is therefore at most $1/2$, while the other is at most one. The same holds for $c_-$.

Measure the $D$ index mathematically along the conjugate basis to $c_±$ in the target coordinates, so the target on $C$ becomes $c_±$. For either slice let $M_j$ be the two-by-two matrix obtained by contracting $D_j$ with this bra and reshaping its two stock indices. The slice of the actual vector is
$
  sum_(i,j) (-1)^(i j) Vect(A_i M_j B_i^T) tensor C_j .
$
The next step bounds its inner product with $Vect(I_4) tensor c_±$ using the two pairs of lines.

#pagebreak()
== The conditional estimate in II
For a dense set of matrix pairs write $M_j=L Delta_j R^T$ with $Delta_j$ diagonal. Indeed assume $M_0$ invertible and $M_1 M_0^(-1)$ has distinct eigenvalues. Take $L$ its eigenvector matrix and $R^T=L^(-1) M_0$. Absorb $L,R$ into the columns of $A_i,B_i$, respectively. For each of the two diagonal indices the associated $C$ lines for $i=0,1$ are
$
  v=(Delta_0)_(a a) C_0+(Delta_1)_(a a) C_1 , quad S v .
$
In total the slice is a sum of four product vectors. Keep the two lines from one index adjacent.

Choose independent orthonormal coordinates at $A,B$. By Gram–Schmidt in forward order, the $k$th vector at $A$ has support in coordinates $1,dots,k$. In reverse order the $k$th vector at $B$ has support in $k,dots,4$. This holds even for dependent lists, by extending partial flags. In these coordinates the $A B$ target is a unitary matrix $W$. Actual entries below its main diagonal vanish. At diagonal position $k$ only the $k$th $C$ line is available.

Let $alpha_k$ be the squared projection of $c_±$ onto this line. The squared norm of the target projected onto all allowed entries is
$
  sum_(u<v) abs(W_(u v))^2+ sum_k alpha_k abs(W_(k k))^2 <= 3 .
$
The expression is linear in a doubly stochastic matrix. By the Birkhoff theorem it suffices to check permutations. The identity uses the two line bounds of $3/2$. Every other permutation loses at least one entry below the diagonal.

Thus the squared contraction on a slice is at most three times its actual squared norm. Sum the two amplitudes by Cauchy–Schwarz. This gives $8q<=6p$. The coordinates at $A,B$ may depend on the slice. The estimate passes by continuity to all maps, first approximating the two matrix pairs for fixed invertible $C$, then approximating $C$. No lower bound on a success probability was used.

#pagebreak()
== The independent reference estimate in II
Put $U_i=A_i tensor B_i$, $G=sum_i U_i^dagger U_i$ and $h_j^T=Vect(I_4)^T (U_0+(-1)^j U_1)$. The transpose here is bilinear. In the same normalization
$
 b=sum_(i,j) norm(C_j)^2 norm(U_i D_j^T)_"F"^2 ,
 quad 8 q=abs(sum_j h_j^T D_j^T C_j)^2 .
$
Insert $G^(-1/2)G^(1/2)$ between the first two factors of each scalar product. Cauchy–Schwarz gives
$
 8 q <= b sum_j norm(h_j^T G^(-1/2))^2 .
$
We work with full column ranks, sufficient by continuity. Reparametrize each stock index by an invertible matrix and its inverse transpose at $D$. This leaves each filtered word unchanged. Make $A_0,B_0$ isometries, then use unitary changes to make the columns of $A_1,B_1$ orthogonal within each matrix. Write $x_a,y_r$ for their squared column norms. Now $G$ is diagonal with entries $1+x_a y_r$.

Let $L^i_(a r)$ be the bilinear pairing of the corresponding *unit* columns of $A_i,B_i$. Sum over both signs $j$. The cross terms cancel and we get
$
 4q <= b sum_(a,r) (w_(a r) abs(L^0_(a r))^2+
                (1-w_(a r)) abs(L^1_(a r))^2),
 quad w_(a r)=1/(1+x_a y_r).
$
Both arrays of squared moduli have row and column sums at most one by orthonormality. Complete each to a doubly stochastic matrix by adding the outer product of row and column deficits divided by their common sum when positive. All coefficients are nonnegative. Maximization on two permutations now gives at most
$
  2+abs(w_(0 0)+w_(1 1)-w_(0 1)-w_(1 0)) <= 3 .
$
Indeed order $y_0<=y_1$, so both row differences lie in $[0,1]$. This proves the second estimate independently of the slice argument.

#pagebreak()
== Case III and the common reference
The larger part uses $2P,A D$ to make $2A B,C D,A C$. Keep $A D$ pure. For two-bit cluster labels $i,j$ and stock bit $a$ write the four filters
$
 A_i[u,h,a], quad B_i[u], quad C_j[r,h], quad D_j[r,a] .
$
Here $u$ runs over four letters, and $r,h$ over two letters each. Repeated output symbols designate the contraction with the target. Its squared norm is 16. Reshape $A_i$ with row $(u,h)$ and $D_j$ with row $r$. As in II, change the stock coordinates so that $sum_i norm(B_i)^2 A_i^dagger A_i=I_2$. This holds on a dense set. Consequently
$
 b=sum_(i,j) norm(B_i)^2 norm(C_j)^2 norm(A_i D_j^T)_"F"^2
  = sum_j norm(C_j)^2 norm(D_j)^2 .
$
All array norms here are Euclidean. Define $X_i[h,a]=sum_u A_i[u,h,a] B_i[u]$ and $Z_j[h,a]=sum_r C_j[r,h] D_j[r,a]$. By the norm of the four-letter Fourier matrix,
$
 16 q=abs(sum_(i,j,h,a) H_(i j) X_i[h,a] Z_j[h,a])^2
 <= 4 (sum_i norm(X_i)^2)(sum_j norm(Z_j)^2) <= 8 b .
$
The first sum is bounded by the trace of the identity above, the second by $b$. Extend by continuity. The other part has $p=b$, so the full record has $q<=b/2$. Average with $q<=p$ to finish the alternative estimate.

== How tight is the local estimate?
In II take $A_0=(e_0,e_1)$, $B_0=(e_1,e_0)$, $A_1=B_1=(0,t e_2)$ and $C=I$. Set $D_j[s,a,r]$ to zero for $s!=j$. For $s=j$ set the two off-diagonal entries to $1+t^4$, the 11 entry to $(-1)^j t^2$ and the 00 entry to zero. Then $p=b$ and $q/p=3/4-1/(4(1+t^4))$. Rescale filters to contractions. The local ratio can approach $3/4$, which does not establish a matching instrument. See #source("verification/adaptive_bridge.py")[finite checks].

#pagebreak()
= S8. The exact cost of simulating the sources
Restrict now to qubits. Let $psi$ be a nonempty tensor product of Bell pairs and four-qubit clusters, with $n$ individual ports and $D=2^n$. Distinguish the ports even if the same laboratory holds several. A pure filter image of a source is the normalization of a nonzero output of one product of one-qubit linear maps. Consider a trace-preserving channel with the following properties.

+ Its Kraus representation can be chosen product over all individual ports.
+ It fixes $|psi⟩⟨psi|$.
+ For every input its output is a mixture of tensor products over the sources, each factor a pure filter image of its respective ideal source.

The last property allows transfer of pointwise filter obstructions. It does not by itself ensure that the pure images are available deterministically. We will give an achieving channel whose images *are* available deterministically, which is important for Theorem 3.

#result[Theorem 4][Under the three properties, the normalized Choi state has largest eigenvalue at most $4/D$. Hence the Choi rank is at least $D/4$. Any discrete random-unitary implementation has Shannon entropy at least $n-2$ bits. Simultaneous equality is possible with the stronger requirement that every pure factor in the mixture be obtainable deterministically by LOCC on that source.]

== Construction
Choose any port $v$. Take the uniform mixture of the stabilizer Paulis acting trivially at $v$. Its size is $D/4$. In fact the stabilizer has $D$ elements and its restriction to $v$ modulo phases is onto the four Paulis, as seen from the Bell and cluster generators below. The unitaries are Hilbert–Schmidt orthogonal, so the normalized Choi state is flat of rank $D/4$.

Averaging dephases between the joint eigenspaces of this subgroup. Its positive eigenspace has dimension four, by the trace of the group projector. It is spanned by the four Pauli translates at $v$ of $psi$, which are orthonormal since that port is maximally mixed. Every other eigenspace is a product Pauli translate of this one. For example, extend the subgroup generators to an independent stabilizer basis and use the usual dual Pauli labels. Equivalently, nondegeneracy of the binary commutator form realizes every sign assignment.

#pagebreak()
== Deterministic simulation
Each pure vector in a sector is a product Pauli translate of $M_v psi$, where $M_v$ acts on the one exceptional port and $tr(M_v^dagger M_v)=2$. The other factors are unchanged up to local Paulis. On the exceptional source measure at $v$ with four operators $M_v P/2$ indexed by the four Paulis $P$. The Pauli average of $M_v^dagger M_v$ is the identity, so these form a complete measurement. For the observed $P$ apply the other local factors of a stabilizer with restriction $P$ at $v$. Every branch produces $M_v psi$ up to normalization and phase. Mixtures over sectors and pure vectors can use shared randomness.

In the bridge choose $v$ on $B D$. Its whole Bell pair is then untouched. The other two pairs and two clusters are independently dephased in their stabilizer bases. This is a useful way to see why an arbitrary state on the unmasked pair is harmless. Each of its pure components is obtainable from one Bell pair. The randomization needs to hide the chosen operations, including their control metadata, from the subsequent processor.

== Reduction of the converse to unitaries
Here is the trace argument of \[8, Sec. 4\] for the present setting. For a product Kraus operator $K$, preservation of the pure state implies $K psi=c psi$ and $sum_K abs(c)^2=1$. If $c!=0$ every local factor is invertible by the single-port ranks. Put $M=K^dagger K$. Its logarithm is a sum of single-port terms. Jensen's inequality in its eigenbasis gives
$
 log abs(c)^2 >= ⟨psi|log M|psi⟩=tr(log M)/D .
$
Applying the same argument to $K^(-1)$ gives the opposite determinant inequality. Thus $tr M/D>=(det M)^(1/D)=abs(c)^2$. Even an annihilating branch satisfies $tr M/D>=abs(c)^2$. Summing forces equality termwise. There are no nonzero annihilating branches and each remaining $K$ is proportional to a product unitary. After phases we have a distribution of unitaries $U$ fixing $psi$. We can choose each source factor of $U$ to fix that individual source by moving scalar phases between factors.

#pagebreak()
== Four traces bound the spectrum
Every such $U$ has nonnegative real trace. On a Bell factor it is $W tensor overline(W)$, of trace $abs(tr W)^2$. On a cluster, each matched pair has reduced support spanned by $|00⟩, |11⟩$. Its only product rays are the two basis rays. Product unitaries preserving that support act diagonally up to paired flips. Any flip makes the trace zero. Without flips the phases on all four code strings must equal one. The diagonal factors on each matched pair can therefore be chosen conjugate up to phases which cancel between the pairs. Their joint trace is nonnegative.

Label the orthonormal stabilizer basis by binary strings. A one indicates a negative sign. On each Bell pair take $X X,Z Z$. On each cluster in its matching order take
$
 Z_A Z_B, quad Z_C Z_D, quad X_A X_B Z_D, quad Z_A X_C X_D .
$
For a cluster label $t=(t_0,t_1,t_2,t_3)$, with the first bit least significant, form $(t_0 ⊕ t_1,t_2 ⊕ t_3)$. For a Bell pair use its two bits directly. Add these two-bit values modulo two over all sources. Let $Pi$ project onto the kernel, including the ideal vector. It equals the average of four stabilizers from the two binary checks. We show that
$
 EE U |t⟩=0 quad "for every nonzero joint label in this kernel."
$
Here $EE$ denotes the channel's distribution. Call a factor active when its label is nonzero. If two or more factors are active, $U|t⟩$ lies in the tensor product of their respective orthogonal complements, with the inactive factors ideal. The channel on $(psi+|t⟩)/sqrt(2)$ has support in the sum of this sector and the ideal line.

Every pure component of a positive mixture lies in the support of the mixture. A source-product vector in this sum must be in just one sector. Indeed components in both would also give a nonzero component with only some of those factors active. Hence the output has no off-diagonal term from the ideal line to that sector. This gives the asserted mean-zero identity.

#pagebreak()
== A deviation on just one source
The only possibility is a cluster with label 3, 12 or 15. For 3 and 15 both pairs have odd parity. Paired flips preserve this property. A vector with a nonzero ideal part and a nonzero such deviation has rank greater than two across $A B|C D$, since disjoint row and column supports add ranks. Every filter image has rank at most two. As before, a mixture of allowed images must lose the coherence.

Label 12 has representative $phi=Z_A Z_D psi$ on the active cluster and remains on its line under every stabilizing product unitary, by the diagonal and flip description above. Put $J=mat(0,1;-1,0)$. The spin form $Q(x)=x^top J^(⊗4) x$ multiplies by the product of the four determinants under local filtering, since $M^top J M=(det M)J$. In particular
$
 Q(psi)=Q(phi)=0, quad Q(a psi+b phi)=-2a b .
$
Thus only the two axes can be filter images in this plane. Again the mean vanishes. This spin identity is the classical four-qubit invariant used also in \[8\].

== From the mean to a channel bound
The ideal vector contributes one, giving $EE tr(Pi U)=1$. Since each of the four shifted traces is nonnegative and one term is the identity shift, $EE tr(U)<=4$. Precomposing the channel with any stabilizing product unitary $V^dagger$ preserves the three hypotheses. Therefore
$ EE abs(tr(V^dagger U))<=4 . $
For a finite ensemble $(p_i,U_i)$ with nonzero probabilities the normalized Choi state has the nonzero spectrum of the Gram matrix
$
 G_(i j)=sqrt(p_i p_j) tr(U_i^dagger U_j)/D .
$
Conjugating by the diagonal matrix of square roots of probabilities gives a similar matrix with entries $p_j tr(U_i^dagger U_j)/D$. Its absolute row sums are at most $4/D$. This proves the spectral bound. Finite product representations suffice in finite dimensions by convexity. In any discrete unitary representation each probability is at most the largest Choi eigenvalue, by positivity of the other pure-state terms. This proves the entropy claim. A pure dilation needs environment dimension at least the Choi rank. A coherent implementation need not draw a classical key.

#pagebreak()
= S9. Testing the size of processing groups
This is a trusted-control test of operations. It has the following explicit null model on every trial, conditional on the earlier classical history.

+ There are fourteen designated input ports and no correlated quantum side information available to the processor. Condition on classical information available to it. Each group contains at most four of five sources. In the fixed test, choose groups before measuring the inputs. In the adaptive test, allow any partition per record. Both tests allow adaptive output assignments as in S1.
+ The trusted layer acts after the source has relinquished the ports. In private mode it draws a fresh, uniform, hidden twelve-bit key for S8. The processor receives the quantum system but has no extra record of the key. In trusted-source mode the stated pure input is assumed.
+ Before an independent uniform choice of $X,Y,Z$, the processor commits to its outputs, endpoint labels and correction frame. It has no subsequent access to the measurement apparatus. The verifier measures both ends of all five pairs in that basis. It scores one only if *every* corrected parity is right. Missing or rejected trials score zero.

Write $M_i$ for the pass projectors. They are simultaneously diagonal in the tensor Bell basis. Any wrong Bell word fails at least two global settings, so
$ M_X+M_Y+M_Z <= I+2|Phi⟩⟨Phi| . $
Theorems 3 and 4 give the ceiling $(1+2 F_0)/3$ with $F_0=1/sqrt(2)$ under either grouping assumption. Indeed for each pure component compose its deterministic preparation on separate sources with the processor. This preserves either factorization on the ideal state. The comparison is linear in the input, including losses.

== Timing matters
Full circuit simulation checks the intended measurements but cannot establish these causal conditions. In particular a physical Pauli correction must be hidden even in pulse timing and compiler logs. Nor can all the settings be announced to the processor before its output frame is locked. The fourteen-bit records in #source("audit.py")[audit.py] include four flags used for the frame. Keeping them in the raw record permits an independent recalculation of every corrected sign.

#pagebreak()
== A comparison using no private layer
Choose the two input checks $L,R$ with two tickets each and the three output settings with one ticket each. The choice between input inspection and processing is delayed until after delivery. In $L$ check the left pair of each cluster in $X$ and the right pair in $Z$, testing the corresponding two generators of S8. Exchange the bases in $R$. For the additional Bell pairs use $X$ throughout or $Z$ throughout. These commuting input projectors obey $P_L+P_R<=I+P$ where $P=|psi⟩⟨psi|$.

Let $E$ be the processor's input effect for successful delivery and projection on the whole desired output. Thus $0<=E<=I$ and $⟨psi|E|psi⟩<=F_0$. The summed output effects are at most $I+2 E$. Finally $norm(P+E)_op<=1+sqrt(F_0)$. For instance use the block Gram matrix of the row operator $(P,sqrt(E))$ with diagonal blocks bounded by the identity and off-diagonal norm at most $sqrt(F_0)$. This gives a mean no larger than
$ (5+2 sqrt(F_0))/7 <= 0.954542 . $

== Statistical rule
Predeclare the trial count, mode, margin and data handling. Let $q_0$ be a rounded upper ceiling plus an allowance for any additional conditional pass probability under the null. The probability of at least $s$ successes in $n$ trials is bounded by
$ sum_(i=s)^n binom(n,i) q_0^i (1-q_0)^(n-i) . $
Couple each conditional Bernoulli draw with a fresh uniform variable and use the larger threshold $q_0$ for the comparison draw. Independence of actual null trials is unnecessary. An honest power calculation below uses independent identically distributed trials.

At the 1% level on 500 trials a trusted source with zero margin requires 424 passes. With the private layer, adding 0.01 as an illustration gives a ceiling of 0.814738 and requires 428 passes. The interleaved input checks need 492 at the same margin. Justify the actual margin separately. Arbitrary key leakage is outside this model. Account for any selection among multiple live tests.

#pagebreak()
== Predicted power under a specified logical noise model
After each one- or two-qubit gate before basis selection place a uniform nonidentity Pauli with probabilities $p_1,p_2$ respectively. In the logical private layer combine coincident Paulis and count every nonidentity operation as one gate. Give each readout an independent symmetric flip of probability $r$, including the flags and effects of the final basis rotations. The first three columns below give single-trial pass probabilities to six decimals. The last two give private power for the common basis and for the independent bases below at 500 trials, rounding both pass rate and power down to six decimals.

#smalltab[
#table(columns:(1.65fr,1fr,1fr,1fr,1fr,1.28fr),align:center,
 top([$(p_1,p_2,r)$],[Inputs],[Trusted],[Private],[Common],[Independent]),
 [$(.0001,.002,.002)$],[.954433],[.944519],[.943784],[.999999],[.999999],
 [$(.0002,.003,.005)$],[.907216],[.893856],[.892474],[.995366],[.999919],
 [$(.0005,.005,.010)$],[.830976],[.811339],[.808246],[.003106],[.114554])
]
The input-check design never reaches its null ceiling in these scenarios. A drop in private pass probability of about eight percentage points from the middle to the last row almost eliminates power at this sample size. Assumptions about the source and trusted control change between the three columns.

== Independent evaluation of the noise law
The joint pass indicator is the product of five binary parity indicators in each output basis. Expand the product as an average over 32 subsets of checks. Propagate each Pauli backwards. A nonzero restriction to a noisy gate multiplies its signed expectation by $1-4 p_1/3$ or $1-16 p_2/15$. A readout bit included an odd number of times contributes $1-2r$. For input checks there are seven generators and 128 terms.

The 4,096 keys form 256 distinct masks of active one-qubit gates in this model. Their multiplicities matter. The verifier enumerates the keys and also propagates elementary faults forward, convolving their distributions on the five parity bits. The two calculations agree for every setting and scenario. This tests the noise calculation without validating a hardware noise model. The files #source("verification/source_layer.py")[source_layer.py] and #source("verification/report.json")[report.json] include corresponding private-layer tests for the 12- and 20-qubit tasks of \[8\]. Their null models are those of that paper.

#pagebreak()
== Independent bases and a homogeneous test
The previous test uses just three measurement configurations. A different choice increases power at the *same* null ceiling. In each trial, after all commitments, choose an independent uniform $X,Y$ or $Z$ for each of the five pairs. Let $j$ be the number of wrong corrected parities. Accept with probability
$
   t_j=(1+2(-1/2)^j)/3 .
$
The six numerators over 16 are $16,0,8,4,6,5$. Draw a fresh independent uniform integer from 0 to 15 and pass if it is strictly below the numerator. A lost trial always fails. This is a binary test on all trials, with no filtering of the data.

For one Bell pair the pass effect averaged over the three axes is $(I+2 Phi)/3$, using $Phi$ for the target projector. Indeed every other Bell state passes in exactly one basis. Assign temporary value $1$ on passing and $-1/2$ on failing. Its expectation operator is exactly $Phi$. With independent bases the product of these values has expectation operator $P$ for the full target projector. This operator identity applies even to entangled errors. Rescaling to a probability gives
$
  Omega = (I+2P)/3 .
$
It dominates the common-basis effect by the S9 operator inequality. Among all perfect-completeness tests with orthogonal-subspace operator norm at most $1/3$, it is the largest in positive semidefinite order. The condition on the orthogonal subspace is what is needed to use only a fidelity bound. A smaller soundness constant could in principle follow from more structure on the possible outputs.

#sub[*Why accept some incorrect parities?* A wrong Bell label passes one of three bases. The independent choices make each nonempty set of wrong labels give the same mean acceptance. By contrast, the common-basis test rejects with certainty when different wrong labels need different bases to pass. Equalizing those cases protects power under ordinary faults. Both tests assign the same worst-case probability to a single wrong label.]

#pagebreak()
== Composition and sharpness
Call a binary test homogeneous for a projector $P_i$ if its pass effect is $(r_i I+P_i)/(1+r_i)$. Suppose $0<=r_i<=1$ for each of a finite nonempty list of tests. Use each once, independently, on separate factors. On the $i$th result put $x_i=1$ for a pass and $-r_i$ otherwise.

#result[Theorem 5][Put $r=max_i r_i$. The conditional acceptance probability
$ (r+product_i x_i)/(1+r) $
implements the homogeneous test with parameter $r$ for $⨂_i P_i$. For maximally entangled pairs of dimensions $d_i$, the optimal orthogonal-subspace ceiling for portwise separable tests is $1/(1+min_i d_i)$. This value is attained homogeneously.]

Every product of the temporary values lies in $[-r,1]$. On each factor the weighted sum of the pass and fail effects is $P_i$. The result follows on taking tensor products. The single-pair construction with $r_i=1/d_i$ measures in a Haar-random basis and its conjugate, accepting equal labels. Equivalently use a basis 2-design when available. The standard second moment $EE[|v⟩⟨v|^(tensor 2)]=(I+"Swap")/(d_i(d_i+1))$ gives the required effect after transposing one side and multiplying by $d_i$. See #arc("1901.09772")[Zhu and Hayashi] for single-pair verification and basis designs.

For the lower bound assume perfect completeness. Contract every other pair with its target in a portwise separable pass effect. The result on the smallest pair, of dimension $d$, is separable and passes its target with certainty. A positive product operator has target expectation at most its trace divided by $d$, by the product-vector overlap bound. The trace must therefore be at least $d$, leaving mean at least $(d-1)/(d^2-1)=1/(d+1)$ on the orthogonal space. In Fig. 1 the bound holds even for tests separable across $A B|C D$, since only the $A C$ link crosses that cut. A verifier with prior shared entanglement across that cut is outside the argument.

#pagebreak()
== How many local basis configurations?
Here a setting chooses an orthonormal basis separately at each port before the outcomes are seen. Allow any classical randomization or acceptance function on those outcomes. To implement a nontrivial homogeneous test on the whole product of pairs requires at least
$
   product_i (d_i+1)
$
different settings. This bound concerns the exact effect, not the number of trials. Merely achieving the same worst-case ceiling can take far fewer settings.

To see the bound, restrict the coefficient array of the effect to traceless operators at *every* port. Put one endpoint of each pair on the left of a matrix flattening and its partner on the right. In orthonormal Hermitian operator bases with transpose bases on the partners, a Bell projector gives the identity coefficient matrix divided by $d_i$. Its traceless block has rank $d_i^2-1$. The multiple of the identity in the homogeneous effect contributes nothing on the restricted array. The rank is therefore $product_i (d_i^2-1)$.

A single product-basis measurement contributes rank at most $product_i (d_i-1)$. Indeed the traceless parts of all basis projectors at one left endpoint sum to zero. Whatever rule is used on the outcomes, the columns remain in the tensor product of these left spans. Rank subadditivity proves the claim.

When each dimension is a prime power, a complete set of mutually unbiased bases per pair attains the count by Theorem 5. For the qubit bridge it is 243. With independent uniform Pauli axes, the probabilities $t_j$ are also forced among rules depending only on the number of errors. A Bell string with $w>0$ wrong labels imposes
$
  sum_(j=0)^w binom(w,j) 2^j t_j=3^(w-1) .
$
Starting with $t_0=1$, each new equation has a nonzero last coefficient. The implementation in #source("pair_test.py")[pair_test.py] samples one configuration per trial.

#pagebreak()
== Logical sensitivity and test duration
#image("figures/bridge-power.svg", width:100%,alt:"Probability of rejecting the varying-group null in 500 trials as two-qubit gate noise increases. The independent-basis curve stays above the common-basis curve.")
#cap[*Figure S1.* Varying groups, private control, independent logical faults with $p_1=0.0002$, $r=0.005$ and varying $p_2$. The points mark $p_2=0.005$. The two curves share the same 428-pass threshold. The cost of switching settings or generating fresh randomness is excluded.]

In the three scenarios above, the independent-basis private pass probabilities are 0.952494, 0.907287 and 0.835151. The last column of the preceding noise table uses these probabilities. The two designs can be compared on a common noise scale by expanding $P$ in all $4^5$ signed Bell stabilizers and using the same backward propagation as before.

#smalltab[
#table(columns:(1.4fr,1.2fr,1fr,1.25fr,1.25fr),align:center,
 top([Bases],[Trials],[Critical],[Max. $p_2$],[Power at $p_2=.005$]),
 [Common],[276],[240],[0.004390],[0.772315],
 [Independent],[186],[164],[0.006453],[0.988031])
]
#cap[*Table S1.* The first trial count reaching 90% predicted power at the middle scenario, with its critical count. The last two columns hold the count at 500 and give the largest two-qubit fault probability on a millionth grid retaining that power, then power at the marked points of Fig. S1.]

Scan integer trial counts at one-sided level 1%, rounding the modeled pass probability down to a millionth. Power can dip as the critical count changes. Predeclare the count before collecting data. For the noise threshold the Pauli factors are nonnegative and nonincreasing over the tested range $0<=p_2<=0.05$, so bisection and an adjacent-value check suffice. See #source("verification/pair_measurements.py")[verification code].

#pagebreak()
== Joint trials and a sharp null
A single joint trial can instead include $s$ batches of Fig. 1. Accept only after locking all $5s$ output pairs, flags and labels. The null allows joint processing across these batches, including arbitrary choices of up to four inputs per cell on each record. Theorem 3 gives $F_0=2^(-s/2)$ for the probability-weighted squared overlap. The independent-basis rule with one coin for *all* pairs has pass ceiling
$
 (1+2^(1-s/2))/3 .
$
For even $s$ this ceiling is sharp. Achieve the S7 loss on each double batch, filling its one missing slot with $|0 0⟩$. The entire tensor product has squared fidelity $2^(-s/2)$ and Theorem 5 gives equality. At $s=2$ even the common-basis score attains the same bound. All nine ideal pairs pass, and the single padded pair passes in $Z$ with certainty and in either other basis with probability one half.

For an arbitrary joint input the private version uses $14s-2$ hidden bits in *one* application of S8. Leave just the first batch's $B D$ link untouched and dephase every other source in its stabilizer basis. Applying the twelve-bit prescription separately to every batch would leave several links unprotected against correlations. The proof does not justify that substitution. The same restrictions on side information, timing and fresh choices apply to the entire block. Predeclare a margin for a whole trial.

#result[Two batches][With 28 qubits, 26 hidden bits and a margin of 0.01 the ceiling is $203/300$. At level 1% one needs 187 passes in 250 joint trials. In the middle logical scenario, including the two additional masked ports, predicted acceptance is 0.827319 and power exceeds 99.94%. With the same 500 input batches used singly the prediction exceeds 99.99%. Joint trials offer a sharp benchmark for cross-batch processing. In this comparison single trials use fewer simultaneous qubits and have higher power.]

The #source("bridge_blocks.py")[joint scorer] implements the rule. The #source("verification/qiskit_blocks.py")[offline check] imports 87 diagnostic circuits on 14, 28 and 42 qubits and verifies all corrected output parities by stabilizer simulation. No joint layout or device performance is inferred from those simulations.

#pagebreak()
= S10. Two routed circuits
In the direct bridge circuit $0,2,1,4,5,6,3,0$ is a cycle of odd length in the two-qubit interaction graph, using zero-based delivery indices. Consequently it has no static embedding into a bipartite nearest-neighbor graph. The two designs in #source("bridge_grid.py")[bridge_grid.py] compile the circuit into square-grid patches with routing during preparation and only within-laboratory operations after delivery.

#image("figures/bridge-grid.svg",width:100%,alt:"Fourteen delivery ports in two grid patches with 20 distinct couplings in each.")
#cap[*Figure S2.* Letters denote laboratory ownership after delivery. Numbers are global wire indices. Dashed rust edges are used during preparation, solid green edges during processing. A double stroke means use in both stages. Every post-delivery edge joins equal letters.]

Each patch first prepares seven pairs and phases two pairs of letters to make the clusters. Either reader can enact a phase on a repeated letter. Restore the intended locations with two swaps, each costing three controlled-$Z$ gates. This makes 15 in preparation. During processing merge three gates with swaps on the same edge. A controlled-$X$ followed by a swap has the two-gate implementation with reversed control first and original control second. Conjugate by Hadamards as required, following the target wire through the swap. The resulting 13 controlled-$Z$ gates give a total of 28. We make no claim of optimal routing.

For the private layer let $S$ denote the square root of $X$ conventionally called SX. For a desired $X^x Z^z$ apply in time order $S,Z^(1-x),S,Z^((1-x) ⊕ z)$. The identity $S Z S$ proportional to $Z$ proves the rule up to global phase. This pads every one of the twelve covered slots to two SX pulses, with virtual $Z$ gates. Under the isotropic model below these extra errors are independent of the key after commuting them through the pulses. This reasoning requires the control choices to stay private.

#pagebreak()
== Historical calibration study
The input data are the eight archived CZ graphs of \[8, Sec. 8\], from #link("https://quantum.cloud.ibm.com/docs/en/api/qiskit-ibm-runtime/fake-provider")[IBM's fake provider]. Use the pinned #link("https://pypi.org/project/qiskit-ibm-runtime/0.53.0/")[Qiskit IBM Runtime 0.53.0] wheel as a data archive. For each design enumerate all injective placements of its twenty required edges, allowing extra physical couplers. Count different labeled placements separately. The snapshots are dated April to November 2026. Aachen, Boston, Kingston and Pittsburgh have no embedding of either circuit. Other compilations may fit them.

Use an independent uniform nonidentity Pauli model. For a gate of dimension $D$ take fault probability $(D+1)r/D$ from reported average infidelity $r$. The Pauli expectation factors are $1-2r$ for one qubit and $1-4r/3$ for a CZ. Count each Hadamard as one SX with noiseless phase rotations. Include each basis rotation and the 24 private SX pulses. Ignore idle errors, correlations, leakage, drift and timing penalties.

After basis rotation use a trusted independent fair flip on each measured bit, undone in software, as in #arc("2106.05800")[bit-flip averaging]. If conditional read errors are $e_0,e_1$ and the physical $X$ has modeled bit-flip probability $r_X$, the resulting error for either bit is
$ (e_0+e_1+r_X(1-e_0-e_1))/2 . $
Here $r_X$ equals the reported one-qubit $X$ infidelity under our model. In these data the $X$ and SX infidelities agree. Discard placements with any invalid modeled probability or with effective read error greater than one half.

Independent symmetric errors on output data bits can be folded into local depolarization before the basis choice. Additional independent flips in the $X,Y$ bases due to the noisy Hadamards can be realized by prior local dephasing. Basis-independent errors on the flags are classical. This is why these readout restrictions are compatible with the null bound. The extra allowance is retained for model deviations. The archive cannot validate such an allowance on a live processor.

#pagebreak()
== How many placements have useful power?
Round each mean pass probability down to a millionth before calculating power. With 500 trials the first such value reaching 90% power at the critical count 428 is 0.874158. The separate 2,000-trial design requires 1,670 passes and reaches the same power at 0.845153. Table S2 uses the common-basis private test, allowing all record-dependent partitions.

#smalltab[
#table(columns:(1.1fr,.8fr,.77fr,.7fr,.7fr,.7fr,.75fr,1fr),
       align:(left,center,center,center,center,center,center,right),
 top([Snapshot],[Grid],[All],[Valid],[500],[+10%],[2,000],[Best]),
 [Berlin],[$4 times 4$],[504],[326],[0],[0],[0],[.738974],
 [],[$5 times 3$],[496],[320],[0],[0],[0],[.777677],
 [Chicago],[$4 times 4$],[504],[208],[5],[1],[16],[.886407],
 [],[$5 times 3$],[496],[216],[1],[0],[11],[.874538],
 [Miami],[$4 times 4$],[504],[264],[0],[0],[0],[.720378],
 [],[$5 times 3$],[496],[251],[0],[0],[0],[.740466],
 [Phoenix],[$4 times 4$],[504],[256],[3],[3],[21],[.892285],
 [],[$5 times 3$],[496],[261],[6],[1],[27],[.887465],
 [*Total*],[],[4,000],[2,102],[15],[5],[75],[])
]
#cap[*Table S2.* Columns headed by a sample size count placements with at least 90% predicted power. The stress column counts which 500-trial successes remain above the cutoff if all effective read errors and both gate infidelities are multiplied by 1.10. Best is the highest modeled pass probability at the original error levels.]

For example, the best Phoenix $4 times 4$ placement in delivery order is
$
  (105,104,103,116,114,115,106,86,84,85,96,94,95,93) .
$
Its predicted power exceeds 99.5% even for varying groups. Placements overlap and cannot be treated as independent samples. The threshold applies to one preselected layout with fresh sources and private choices in every trial. Using live results to select among these layouts would require a different statistical analysis.

Both the per-setting Walsh calculation and a forward convolution are evaluated on the best placement of every nonempty row. The independent OpenQASM simulation checks all nine selected key, basis and mask combinations per patch, with 512 supported words each. It also compares the prepared state and compares the post-delivery Clifford on *every input* up to the documented output permutation. See #source("verification/bridge_layouts.json")[placement data] and #source("verification/qiskit_grid.py")[Qiskit checks].

#pagebreak()
== The same placements with independent bases
Repeat the study using the homogeneous test. The source, private layer, processing gates and null thresholds are identical. Only the final basis choices and classical score change. In the model after bit-flip averaging, a change in the basis choice distribution is precisely the change of verification effect in S9. Every valid layout passes the numerical check that the new probability is at least the old one.

#smalltab[
#table(columns:(1fr,.9fr,1fr,1fr,1fr,1fr),align:center,
 top([Snapshot],[Grid],[500],[+10%],[2,000],[Best]),
 [Berlin],[$4 times 4$],[0],[0],[0],[.773017],
 [],[$5 times 3$],[0],[0],[0],[.805504],
 [Chicago],[$4 times 4$],[15],[11],[47],[.901981],
 [],[$5 times 3$],[9],[6],[37],[.892955],
 [Miami],[$4 times 4$],[0],[0],[0],[.761142],
 [],[$5 times 3$],[0],[0],[0],[.774912],
 [Phoenix],[$4 times 4$],[15],[8],[87],[.909302],
 [],[$5 times 3$],[22],[14],[83],[.906898],
 [*Total*],[],[61],[39],[254],[],
 [Common],[],[15],[5],[75],[])
]
#cap[*Table S3.* Counts reaching 90% predicted power under the same perturbation and trial budgets as Table S2. Common gives the totals with one common axis for comparison. Best gives the highest single-trial pass estimate for independent bases.]

At 500 trials the 10% stress test retains 39 qualifying layouts with independent bases against five with the common basis. On the Phoenix layout above, power rises from 0.995170 to 0.999959. For each row winner the 1,024-term expansion is also checked by direct forward convolution over all 243 basis choices. A separate Qiskit run for every choice in both patches verifies the ideal signs on 248,832 supported output words.

The inverse Hamming weights are related to randomized overlap estimators such as #arc("1909.01282")[Elben et al.] For general homogeneous local verification see #arc("2208.01083")[Liu et al.] Here the normalization implements a binary test with the same conditional null bound on each trial. The model omits time for basis selection and the possibility of correlated errors in those controls.

#pagebreak()
= S11. Dependencies and independent review
#result[Physical inputs][The letter uses the unrestricted price theorem and protocol library of \[4\]. The finite upper bound in S7 also has a direct proof using two-point interpolation and the source amplitudes alone. Its lower bounds use only the swaps, moves and phase cancellations from S2. A smaller group limit is imposed on entire input factors. All size claims use exactly the grouping convention of S1.]

#result[Related objectives][Pairability \[2,3\] studies the flexibility of a resource for different sets of disjoint clients. Network coding \[5,6\] studies the possibility of conversion on a given graph. Our input restriction is on the size of groups in a product-Kraus description of a protocol. It differs from how many parties are entangled, how many ports can be measured in one gate or how many clients are served.]

#result[Channel and measurement methods][Graph-state randomization is standard, for example in #arc("quant-ph/0405045")[Aschauer, Dür and Briegel]. For stabilizer verification see #arc("2007.09713")[Dangniam, Han and Zhu]. For the spin form see #arc("quant-ph/0010052")[Wong and Christensen]. Product manipulation and zero-probability branches are discussed by #arc("1103.5096")[Gour and Wallach] and #arc("1911.00004")[Hebenstreit et al.] For a separate task of verifying a specified measurement using local probes see #arc("2606.21355")[Wang and Hayashi]. The S8 lower bound is tied to a particular universal simulation requirement. A protocol which protects only a specified final score may cost less.]

#result[Machine checks][The #source("formal/README.md")[formal inventory] lists exact statements. In particular #source("formal/Blocks.lean")[Blocks], #source("formal/Pencils.lean")[Pencils], #source("formal/SourceLayer.lean")[SourceLayer], #source("formal/Adaptive.lean")[Adaptive] and #source("formal/PairTest.lean")[PairTest] check scalar inequalities, line incidence, spectral bounds, record summation and test composition under explicit hypotheses. The continuous matrix-space arguments, physical reductions, compactness and use of the companion results still require mathematical review. The archived tests exercise a noise model and an implementation, with no hardware samples.]

#sub[*Disclosure.* OpenAI Codex (GPT-6) generated the arguments, text, diagrams, circuits and verification code. The companion manuscripts in this repository are also AI-generated. The results are offered for checking. No independent human validation, peer review, journal submission or claim of established priority is represented here.]
