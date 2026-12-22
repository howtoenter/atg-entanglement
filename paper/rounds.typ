#import "style.typ": *
#let title = "How many broadcasts does a pure-state conversion need?"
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
#set text(font: "Libertinus Serif", size: 11.4pt, fill: ink, lang: "en")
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


#let dual = math.op("Hom")
#let cyc = math.op("cyc")
#align(center,text(size:19.35pt,weight:"bold",title))
#block(width:100%, inset:(y:7pt), above: 9pt, below: 7pt,
  stroke:(top:.65pt+teal,bottom:.65pt+teal))[
  #set text(size:11pt)
  We give three-party conversions from one pure state to another that require exactly $m$ broadcasts, for every positive integer $m$. Each party holds $m$ qutrits. A and B alternate single trits, while C only receives. The transcript entropy is also optimal. Fewer rounds preclude arbitrarily accurate deterministic conversion. More generally, for a source with a finite unitary product symmetry group acting by commuting conjugations, we derive the minimum round count from the character supports of the target filters. The lower bound follows a single transcript of any successful protocol. The matching protocol uses a predetermined order of speakers.
]
#image("figures/alternating-trits.svg",width:100%,alt:"The alternating local labels and six trit broadcasts for six copies with different parameters.")
#cap[*Figure 1.* (a) Each circle gives a ternary label visible at A or B. Each edge sum appears at the laboratory holding the later label. (b) A filled circle broadcasts a trit to the two open circles in its column. The lower bound allows the next speaker to depend on earlier outcomes.]

#wide[
= A question about interaction
A single round suffices for deterministic bipartite pure-state conversion whenever conversion is possible (#arc("quant-ph/9707038")[Lo and Popescu], #arc("quant-ph/9811053")[Nielsen]). Can one fixed multipartite source and one fixed pure target force a long conversation?

We count one local instrument and a public broadcast of its outcome as one round. The other sites may make conditional local corrections. A message may have any finite alphabet. Local memories are unrestricted and initially uncorrelated except for classical randomness and the specified source. The cost is the largest number of broadcasts on a branch.

The source of hardness here is an order constraint. Suppose a complete transcript determines trits $u_1,dots,u_m$. At one site the protocol must determine $u_1,u_3,dots$, at another $u_2,u_4,dots$ in the precise sense given below. Each site must also determine the sums in Fig. 1. Once a label is fixed, the sum with its predecessor restricts what can still vary at a different site.

#colbreak()
= A strict hierarchy
#result[Theorem 1][For every $m>=1$, there are explicit three-party source and target vectors with all local ranks $3^m$ for which deterministic conversion is possible with $m$ trits in $m$ rounds. Every exact protocol requires at least $m$ broadcasts on every positive-probability path and transcript entropy at least $m log_2 3$ bits (S4). Even the supremum of the squared fidelity with fewer rounds is less than one.]

The local dimensions grow with $m$. This is a one-copy problem. The target is the same for every outcome and the parties may act jointly on all their local registers. We do not assume blockwise processing or restrict the possible filters.

== Why a trit?
A product symmetry of the source cannot be observed on the source. After a filter, different choices of this symmetry give different input effects. A measurement transcript picks one of those choices. The local effects of a partly completed protocol reveal conditional means of roots of unity. A mean can reach modulus one only once that phase is fixed for every continuation.
]

#pagebreak()
#label[THE ROUND COUNT]
= Reading a schedule from one transcript
Let $psi$ have full local ranks. Suppose its invertible product symmetries $S psi=psi$ form a finite group $G$ of product unitaries. At each site suppose the conjugation actions commute. Factor out their common kernel to get a finite Abelian group $G_0$. We are given a normalized target $h psi$ with invertible product $h$. By free final unitaries take $h=sqrt(H)$, $H=⨂_j H_j$. Input and output dimensions are equal at each site.

#wide[
== Possible final effects
Every nonzero fine Kraus map of an exact finite protocol must be invertible (S1). It is $lambda h S$ for some $S in G$, and $sum abs(lambda)^2=1$. Taking the trace of completeness forces $tr H=D$, the global dimension. Rescale factors without changing $H$ so that $tr H_j=d_j$, the local dimensions.

Give each branch the probability it would have on the maximally mixed input. Normalize local cumulative effects to trace $d_j$. They start at identity and end at the tuple $S_j^dagger H_j S_j$. At any broadcast only the speaker's normalized effect can change. The weighted mean of its children is the parent effect. S1 explains how local memory and discarded registers fit this rule.

== Visible characters
Write the effect at site $j$ as a sum of simultaneous eigencomponents for the conjugations,
$
 S_j^dagger H_j S_j = sum_(chi) chi(S) H_(j,chi) .
$
Each $chi$ is a character of $G_0$, regarded as a function on $G$. Averaging the root over the group forces $H_(j,1)=I$. For each site record the set $C_j$ of nontrivial characters with $H_(j,chi)!=0$.

A reverse step at site $i$ deletes from $C_i$ all characters outside the subgroup generated by the current sets at the _other_ sites. Leave the other sets unchanged. Each use of this rule below must delete at least one character.
#colbreak()
#result[Theorem 2][Assuming the two normalization tests pass, the minimum number of broadcasts equals the shortest number of reverse steps clearing all sets. Failure to clear them excludes exact finite-round conversion.]

== Necessity
Choose one symmetry representative at each leaf. Conditional on a prefix, call a character fixed if it is constant on the remaining leaves of positive weight. Fixed characters form a subgroup, and they stay fixed along every continuation. At the root no visible character is fixed. At a leaf all are fixed.

A visible character at site $j$ becomes fixed precisely when the modulus of its conditional mean reaches one. This mean can be read off from the site's cumulative effect by projection onto its character space. Therefore only a speaker can acquire a new fixed character among the labels visible there. No label visible elsewhere can first become fixed in that step.

Follow any path backward. Suppose every remaining label is fixed at the current node. When reversing the last broadcast at site $i$, all remaining labels at other sites were already fixed at the parent. So was the subgroup they generate. Applying the reverse step leaves only labels fixed at the parent. Skip empty steps. At the root none remain. This proves the lower bound even when speakers and measurements are chosen adaptively.

#cap[In the special case of Fig. 1, write $a,b,c$ for the times when $u_j,u_(j+1),u_j+u_(j+1)$ first become fixed. The maximum is attained at least twice since any two determine the third. Only $b,c$ have the same speaker. Hence $a<b=c$.]
]

#pagebreak()
#label[PROTOCOL SYNTHESIS]
= Turning the reverse steps into measurements
#wide[
== Averaging exactly the required labels
At a reverse step on site $i$, take the subgroup $T subset.eq G$ whose conjugations fix every other current factor. In character coordinates its image is the common kernel of all labels at those other sites. Average the conjugates of $H_i$ under $T$ to obtain $H'_i$.

Every retained character is trivial on $T$. Conversely, a character outside the subgroup generated by the other sites is nontrivial somewhere on $T$, by finite Abelian duality. Thus averaging implements the deletion rule exactly. This keeps all factors positive definite and preserves the unit norm of the filtered source, since it averages conjugates of the whole product effect under symmetries.

== One round in the forward direction
Given $sqrt(H') psi$, let site $i$ measure with maps indexed by $S in T$,
$
 |T|^(-1/2) sqrt(H_i) S_i (H'_i)^(-1/2) .
$
Their effects sum to identity. After the broadcast, site $j!=i$ applies $S_j$. These unitaries commute with the corresponding filters. Each outcome now gives $sqrt(H) psi/sqrt(|T|)$. Reversing an entire clearing schedule starts at the unfiltered source and proves sufficiency in Theorem 2. Local unitary factors omitted earlier can be restored at the end.

== Search size
Every nonempty deletion strictly decreases the size of the subgroup generated by all surviving labels. Indeed after a step the combined span is the subgroup previously generated by the other sites. Thus the schedule length is at most $floor(log_2 |G_0|)$. Breadth-first search gives the minimum. The number of possible intermediate sets can still be large.

#colbreak()
== What if the search gets stuck?
A nonempty fixed point survives inside every schedule. If a family contains it, deleting at any site cannot erase those fixed-point characters because the other sites still span them. A stuck family therefore proves impossibility. The #source("rounds.py")[calculator] implements the search given the character sets, including all nonzero product components.

This obstruction also excludes convergence in fidelity with unboundedly many rounds. This stronger statement uses the #source("paper/closure.pdf")[companion paper, Theorem 4]. It follows by applying the same local averaging to every node of the approximating trees. A fixed point leaves an orbit in which no two tuples differ at only one site. The crossing argument in that paper excludes such an orbit as the limit. Neither the finite-round minimum nor the construction below needs this result.

== A blocked pair of supports
In the three-qutrit example of #arc("1511.03158")[Hebenstreit, Spee and Kraus], one party sees two independent directions of $FF_3^2$, another the two remaining directions. Each includes both signs. The third sees none. The two nonempty sets each generate the entire character group. No reverse step is possible, even though the whole effect averages to identity and gives an exact separable operation.

== Known criteria
The requirement that a final measurement change just one factor is the finite-round reachability condition of #arc("1606.04418")[Spee et al.]. The local synthesis uses the same principle. The extra information here is how the order of all earlier broadcasts is constrained for a given symmetric source. See also #arc("1607.05145")[de Vicente et al.] on the structure of deterministic protocols and their Lemma 4 on commuting conjugations.
]

#sub[*Data needed by the calculator.* The group must account for every invertible product symmetry of the source. The target is specified through an invertible filter on this source. The trace and invariant-component tests precede the character calculation. A list of known symmetries alone does not certify a lower bound.]

#pagebreak()
#label[THREE PARTIES]
= A family requiring exactly one broadcast per triple
Write $omega=exp(2 pi upright(i)/3)$, $X|j⟩=|j+1⟩$ and $Z|j⟩=omega^j |j⟩$ with arithmetic modulo three. Use triples of the form
$
 |gamma(t)⟩=(sum_(j,e in FF_3) a_e |j,j+e,j-e⟩)/sqrt(3(1+t^2+t^4)),
 quad a=(1,t,upright(i)t^2) , quad 0<t<1/4 .
$
For $m$ triples take $psi=⨂_(j=1)^m gamma(t_j)$, with one port of every triple at each party. The rational parameters in S2 separate the spectra of different triples. S2–S3 prove that all product symmetries are independent choices of $(X^(u_j) Z^(v_j))^(tensor 3)$ at each triple. Each party may mix its ports in the symmetry calculation.

#wide[
== The two target filters
Write $Z_j$ for a phase on local port $j$. At A multiply the following effects for odd $j$ and at B those for even $j$. At C use identity.
$
 H_1=I+1/8 (Z_1+Z_1^dagger) ,
$
$
 H_j = I+1/8 (Z_j+ Z_j Z_(j-1) + "h.c.") ,
$
where the second display applies for $j>=2$ and the adjoints are of both terms. Each effect is at least $I/2$. The factors at a single site act on disjoint sets of ports. The target is $sqrt(H) psi$ for the resulting product $H$.

At step $j$ in increasing order the indicated party measures with
$
 1/sqrt(3) sqrt(H_j) X_j^u , quad u=0,1,2 .
$
It broadcasts $u$ and the other two parties apply $X_j^u$. The three effects sum to identity because every nonconstant term contains a nonzero phase exponent on port $j$. Previous filters act only on earlier ports. The simultaneous shift therefore cancels against the symmetry of triple $j$. All three outcomes have equal probability and produce the same next state. This proves normalization and the upper bound.

#colbreak()
== Why a joint operation cannot save a round
Conjugation reads $u_j$ through the component $Z_j$, and $u_(j-1)+u_j$ through $Z_(j-1) Z_j$. Each listed term occurs with nonzero coefficient in its full local effect because the same site's factors have disjoint supports. Thus the times in the argument on page 2 strictly increase along the chain. This gives $m$ required broadcasts on every path. It applies to arbitrary alphabets and even to protocols with access to independent shared randomness, by conditioning on it.

For any fixed smaller number of rounds the channel set is compact #arc("1210.4583")[(Chitambar et al., Corollary 3)]. The supremum of the squared fidelity is therefore strictly below one. This is for each fixed $m$. No dimension-independent gap is claimed.

== Comparisons
#arc("1610.01998")[Chitambar and Hsieh] give arbitrarily high round complexity for bipartite mixed-to-pure transformations. #arc("2204.00781")[Liu, George and Chitambar] analyze random-party distillation and bounds for instruments. The family here specifies a pure input, a unique pure output and three fixed parties. The need to alternate comes from jointly visible characters. For an unbounded stopping time at fixed dimensions see our #source("paper/infinite.pdf")[filtered GHZ example].
]

#sub[*Status.* AI-generated preprint by OpenAI Codex (GPT-6), with no human validation, editorial assessment or claim of established priority. S1–S4 give the reductions and reproducibility checks. #source("paper/priority.md")[Literature comparison] · #link(repo)[Source and verification materials].]

#pagebreak()
#label[SUPPLEMENTARY MATERIAL]
= S1. Turning broadcasts into convex combinations
== Private outcomes and public transcripts
Use pure initial local ancillas. A shared random seed can be fixed since a pure exact output is an extreme point. A local instrument with several Kraus maps under one public label can retain a purification of that label's operation in private memory. In detail, replace the maps $K_l$ for this label by the single map $sum_l |l⟩ tensor K_l$. Tracing out this register gives the original operation. Private control can read a local copy of the label, and a retained copy prevents unwanted interference. Include all discarded systems in memory until the end.

Any other party's conditional channel at this step is then an isometry. Such channels can also be deferred to that party's next broadcast or to the final decoding. A local step needing no public communication is not counted. Thus at an internal node the cumulative maps $B_j$ have input dimension $d_j$ and any finite output dimension. Write $E_j=B_j^dagger B_j$. At a split only the speaker's $E_i$ changes, with sum over children equal to its current value. Remove zero effects.

At a terminal public transcript the final decoding is a product of local channels with no further broadcasts. Refine these channels into individual outcomes. Since each nonzero source state must ultimately yield the same full-rank pure target, every source-positive prefix has full Schmidt rank $d_j$ at every cut $j$ versus the rest. Rank cannot increase on a refined branch. Thus its local source support equals the range of $B_j$. Any local refinement with nonzero cumulative map has positive conditional probability. Starting at the root, this excludes all nonzero source-annihilating records, including those of the terminal decoding.

== No information is lost by ending at the last broadcast
Every nonzero final product map has invertible factors. Fix one such map. Vary only one final decoder Kraus label, keeping all other factors fixed. Both maps give multiples of the target. By full Schmidt rank of the source and invertibility of the other factors, the two cumulative maps at this party are proportional. The choices at a fixed public transcript form a Cartesian product. It follows that the normalized local effects of the refined outcomes are the same as at this public transcript. Uncommunicated outcomes therefore need no extra split in the argument on page 2.

The probability of a node on the maximally mixed source is $product_j (tr(E_j)/d_j)$. Conditional on a split by site $i$ the probability of a child is $tr(E'_i)/tr(E_i)$. Thus $d_j E_j/tr(E_j)$ is the conditional mean of its normalized final effect. In particular the visible character components are conditional means even if a movement of the effective local state would be hidden by a coarse transcript. The tuple at each final public leaf lies on the orbit claimed in the text.

#sub[*Number of rounds.* Orthogonal record refinements and changes of local memory size here preserve the public round count. The argument also applies to padded trees, since a deterministic one-child step leaves the tuple unchanged.]

#pagebreak()
#label[THE SOURCE]
= S2. Separating operator spectra with rational parameters
Use $W_(u v)=X^u Z^v$, where $u,v in FF_3$. Each triple of page 4 is fixed by $W_(u v)^(tensor 3)$. Its support consists of all nine triples of sum zero. The three singles are maximally mixed because the two other letters determine the first and the weights are invariant under common shifts. Cyclic permutation of the three sites preserves the state.

== One pair of sites
For $N=1+t^2+t^4$, define
$
 b_(u v)=⟨gamma(t)|W_(u v) tensor W_(u v)^dagger tensor I|gamma(t)⟩ .
$
The two-site density matrix is diagonal in paired operator coordinates. Indeed, conjugation invariance under $X tensor X,Z tensor Z$ permits only opposite Weyl labels. The matrices $W_(u v)/sqrt(3)$ form an orthonormal operator basis. The singular values of the coefficient matrix in this basis, also called operator Schmidt coefficients, are $abs(b_(u v))/3$. The left singular directions are the corresponding Weyl lines, grouped by equal modulus.

For $u=0$, $N b_(0 v)=sum_e abs(a_e)^2 omega^(-v e)$. For $u=1$, the first index increases by one, the second decreases by one and their difference becomes $e+1$ modulo three. Hence
$
 N b_(1 v)=sum_e a_e overline(a_(e+1)) omega^(v(1-e))
 = omega^v t-upright(i)t^3+omega^(-v) upright(i)t^2 .
$
Opposite labels give the same modulus. With $f=t^2+t^4+t^6$, the five polynomials for $N^2 abs(b_(u v))^2$ are
#smalltab[
#table(columns:(1.25fr,2.3fr),align:left,
 top([Label up to sign],[Polynomial]),
 [$(0,0)$],[$(1+t^2+t^4)^2$],
 [$(0,1)$],[$1-t^2-t^6+t^8$],
 [$(1,0)$],[$f-2t^5$],
 [$(1,1)$],[$f+t^5-sqrt(3)(t^3+t^4)$],
 [$(1,2)$],[$f+t^5+sqrt(3)(t^3+t^4)$])
]

== The parameter rule
Start with the singleton list of products $1$. For each new triple try $t=1/l$ in order $l=5,6,dots$. Keep the first value for which multiplying the list by the five displayed values gives five times as many distinct nonzero products. Use the new list at the next step. This terminates. The polynomials are nonzero and pairwise nonproportional, so at each stage only finitely many choices can give a zero or an equality between distinct products. All comparisons take place in $QQ(sqrt(3))$.

The common denominators are irrelevant. The two-site reduction of the total source is a tensor product, so its operator singular values multiply. Their only coincidences come from independent reversals of the signs of the single-triple labels.

#pagebreak()
#label[SYMMETRY CLASSIFICATION]
= S3. Why joint local matrices give no extra symmetries
== Unitary symmetries
Preserving a pair reduction by unitaries $U,V$ preserves the left and right singular spaces of its operator coefficient matrix. To see this, the matrix transforms by left and right unitary factors induced by conjugation, so multiplying by its adjoint intertwines the corresponding left actions, and likewise on the right. Use the reductions on $A B$ and $B C$. By S2, for each individual port, the two-dimensional spaces
$
 Span(X_j,X_j^dagger) , quad Span(Z_j,Z_j^dagger)
$
are invariant under conjugation by the unitary of that laboratory. Other ports have identity factors.

For $W=X_j$ or $Z_j$, a unitary $a W+b W^dagger$ must have $a b=0$. In its squared norm matrix, the cross coefficients multiply $W$ and $W^dagger$ because $W^3=I$. These coefficients must vanish. The scalar on the surviving term is a cube root of unity since conjugation preserves the cube. The relation $Z X=omega X Z$ forces the two signs on each port to be equal. Thus the action on its generators comes from a Weyl operator, possibly composed with the inversion $|j⟩ mapsto |-j⟩$. Taking the tensor product of these implementations reproduces the action on all generators. They generate the full matrix algebra, so the original unitary differs only by a scalar phase.

The symmetry must now preserve each pure triple up to a scalar. Its three index maps are $k mapsto epsilon_L k+u_L$ at laboratories $L=A,B,C$. Preserving the sum-zero support forces common sign $epsilon$ and $sum_L u_L=0$. The three values of $abs(a_e)$ are distinct. Hence $e mapsto epsilon e+u_B-u_A$ fixes all three letters. This forces the positive sign and equal shifts. The phase $omega^(v_A x+v_B y+v_C z)$ is constant on $x+y+z=0$ only for equal phase exponents. Each common Weyl fixes the triple exactly. Any residual global phase must be one.

== Invertible symmetries
Let $U exp(L)$ be the polar decomposition of an arbitrary product symmetry with $L$ a sum of local Hermitian matrices, acting on distinct sites. Then $exp(L) psi=U^dagger psi$. Both vectors are normalized and have maximally mixed one-site marginals. Consequently
$
 f(x)=log norm(exp(x L) psi)^2
$
has equal derivatives at zero and one, both $2 tr(L)/D$. Its second derivative is four times the variance of $L$ in the normalized tilted vector, as follows by differentiating in an eigenbasis. Thus the derivative is constant, the variance at zero vanishes and $L psi$ is proportional to $psi$. Equality of the endpoint norms gives $L psi=0$.

Now $exp(upright(i)y L)$ is a continuous family of unitary product symmetries. The classification above gives only finitely many global matrices. The family is constant, so $L=0$. This proves the required classification, including nonunitary candidates.

#pagebreak()
#label[COMMUNICATION AND VERIFICATION]
= S4. The entropy bound and finite checks
== Exact communication cost
Fix any shared random seed for which conversion is exact, as holds almost surely. Choose a public leaf $l$. Its full effect after summing the final decoding refinements has the form
$
 E_l=p_l S_l^dagger H S_l , quad sum_l E_l=I .
$
Here $p_l$ is both the source and the maximally mixed probability, by S1 and $tr H=D$. Since each port appears with its own $Z_j$ term at the specified laboratory, the final tuple determines the shift vector $u(l) in FF_3^m$. Phase exponents need not be determined.

For any $a in FF_3^m$ select at each factor $H_j$ the term $Z_j^(a_j)$ or identity if $a_j=0$. Their product, with each term at its prescribed laboratory, has strictly positive coefficient in $H$. Indeed all coefficients are nonnegative and distinct phase monomials are orthogonal on the full space. Its conjugation phase is $omega^(a dot u(l))$. For $a!=0$, read off that component in the completeness equation to obtain
$
 sum_l p_l omega^(a dot u(l))=0 .
$
Fourier inversion gives $Pr[u(l)=u]=3^(-m)$ for every $u$. Thus even conditional on the seed there are at least $3^m$ transcripts and their Shannon entropy is at least $m log_2 3$ bits. The protocol on page 4 attains both bounds simultaneously with the minimum number of rounds. This concerns the entropy of the public transcript. Rounding to whole bits and coding overhead depend on the communication model.

== The duality step on page 3
If the other sites generate a subgroup $B$ of the dual group, their common kernel $T_0$ has size $|G_0|/|B|$. Sum $chi(g)$ over $chi in B$ and $g in G_0$ in both orders to obtain this identity. By the same count the characters trivial on $T_0$ number $|B|$, since the dual has size $|G_0|$ and separates points by the cyclic decomposition. They therefore coincide with $B$. This proves the deletion rule even for nonprime orders.

== Reproducing the calculations
The #source("rounds.py")[Python calculator] accepts products of cyclic character groups. Give each party all nontrivial local components in `supports` as vectors of residues modulo `orders`. Invisible directions may be suppressed by working in a subgroup containing every label. For example, `python rounds.py --chain 4` returns A, B, A, B. The #source("examples/ternary-rounds.json")[three-step JSON input] includes the product terms. Option `--qutrit` returns the nonempty obstruction on page 3.

The #source("verification/rounds_exact.py")[integer tests] compare the shortest schedule against independent subgroup enumeration for 20,544 input families. They check $t_j=1/(4+j)$ through seven triples, giving $5^7=78,125$ distinct products. S2 supplies the general rule. For four triples the tests propagate all 6,561 nonzero amplitudes on each of 81 terminal paths, tracking integer squared magnitudes and exact phases. #source("formal/Broadcast.lean")[Lean] verifies the abstract backward induction, persistence of a stuck family and the ordering argument. The physical and spectral reductions are analytic.
