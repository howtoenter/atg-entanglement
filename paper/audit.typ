#import "style.typ": *
#show: paper.with([Three hidden bits for a six-qubit test], "Three hidden bits for a six-qubit test of joint processing")
#set text(size:12.1pt)
#set par(leading:.83em, spacing:1em)
#set table(stroke: (x:none, y:.47pt+gray.lighten(55%)))
#let supp = math.op("supp")

#front([Three hidden bits for a six-qubit test #linebreak() of joint processing],
 [A sharp randomness bound and an alternative using input checks])[
  A Bell pair can help two laboratories uncouple a four-qubit cluster into two independent Bell pairs. How can one certify that *both* laboratories processed their two ports jointly, even if the initial six-qubit state was arbitrary? Three hidden random bits and three Pauli settings suffice. We prove a matching cost for every channel that is separable across the six ports and preserves the ideal state. Its normalized Choi eigenvalues are at most one eighth. The proof uses the four-qubit spin form and explicit pairs of states with restricted decoders. Without a private layer, we derive optimal source checks interleaved with the fixed output test. We give executable circuits, fixed-sample thresholds and model calculations. The tests use trusted interventions and measurements.
]

= The ring experiment
Laboratory $A$ receives one qubit, $B$ receives $B,b$, $C$ receives $C,c$ and $D$ one. The intended state, in wire order $A,B,b,c,C,D$, is
$
  |psi⟩= 1/sqrt(8) sum_(x,y,t in {0,1}) (-1)^(x y) |x x t t y y⟩.
$ <s-psi>
The goal is $Phi=Phi^+_(A B) ⊗ Phi^+_(C D)$, where $Phi^+=(|00⟩+|11⟩)/sqrt(2)$. This is the simplest use of stored entanglement in the routing problem \[R\].

#image("figures/audit-ring.svg", width:100%, alt:"A six-qubit ring. First prepare pairs AB, bc and CD and a controlled phase AD. Apply local gates between B and b and between C and c. Measure b,c and correct the output pairs.")
#text(size:10.3pt,fill:gray)[*Figure 1.* Green input edges are initial pairs. A controlled sign on $A D$ couples two of them. Lowercase ports belong to the same laboratories as their uppercase partners. All six two-qubit gates use nearest neighbors on the ring.]

#pagebreak()
== Honest processing

Apply a controlled addition from $B$ to $b$ and a controlled sign on $C,c$. Measure $b$ in $Z$ with bit $u$ and $c$ in $X$ with bit $v$. Then $t=x+u$ and the phase exponent is
$
    x y+t y+t v = u y+v x+u v quad ("mod" 2).
$
Apply $Z^v$ at $B$ and $Z^u$ at $C$. Only the global sign remains. For a test, implement the signs in software. After three initial parallel controlled additions and the $A D$ phase, the two local entangling gates form one additional layer. No conditional physical gate is needed in the measurement circuits.

== The null model

A joining laboratory can use a joint quantum operation on its two ports. A separated laboratory has a product Kraus operator on those ports on every refined record. The ports may receive classical messages or use initially independent local ancillas. At a separated site the single retained output must come from one port, with the other reduced to a linear functional after refining discarded systems. The selected port may depend on the record.

The null hypothesis permits at most one of $B,C$ to join on each record. The choice can depend on the branch. All maps factor across laboratories. This includes protocols with arbitrary classical communication. It excludes quantum side information connecting the processor to the source or connecting separate ports outside the six delivered registers. One can condition on shared classical information before any fresh random choice. The test does not certify the number or type of physical gates.

== Three output settings

After the output and classical correction frame are locked, sample $X,Y$ or $Z$ independently and uniformly. Measure both ends of both pairs in that basis. Accept only if both parity signs are positive for $X,Z$ or both negative for $Y$. The pass projectors $M_X,M_Y,M_Z$ are diagonal in the product Bell basis and satisfy
$
  M_X+M_Y+M_Z <= I+2 |Phi⟩⟨Phi| .
$ <s-three>
Only the target passes all three. Any other Bell word fails at least two settings on one link. Lost or aborted trials count as failures. Thus an upper bound $F_0$ on unconditional squared fidelity implies a pass ceiling $(1+2F_0)/3$.

#pagebreak()
= A private Pauli layer

A verifier receives six qubits in an arbitrary state and applies the product
$
  (X_b X_c)^i (Z_b Z_c)^j (X_A X_B Z_D)^k
$ <s-twirl>
with three independent uniform bits. This is one layer of single-qubit gates. Combine coincident $X,Z$ into $Y$ up to phase. The fresh key must be independent of the input and inaccessible to the processor, including through control metadata. The processor acts on the randomized state and may measure it however the null model permits. Every choice in @s-twirl fixes @s-psi.

#frame[
  *Theorem 1 (private test).* After this intervention the null implies squared fidelity at most $1/2$ on every nonzero processor branch, averaging over the hidden key. The test passes with probability at most $2/3$. Both bounds are attainable. Honest joint processing of @s-psi passes with certainty.
]

#block[
  #emph[Proof.] Averaging a binary involution conjugation projects onto its two eigenblocks. The three generators commute. The first two leave blocks on $b,c$ of dimension one, the four Bell states. The third restricts the remaining four-qubit state to an eigenspace of $S=X_A X_B Z_D$. It suffices by linearity to analyze pure components of the form $|eta⟩_(A B C D) ⊗ |beta⟩_(b c)$ where $S eta=plus.minus eta$ and $beta$ is a Bell state.

  Suppose $C$ is separated. If its output is from $c$, first contract $C$ to a functional. The remaining three-qubit component on $A,B,D$ has Schmidt rank at most two across $A D|B$. The auxiliary pair is wholly on the other side of $A D|B b c$. The final target has four equal Schmidt coefficients across this cut, so any normalized branch has squared overlap at most $1/2$.

  If the output is from $C$, contract $c$ into the auxiliary pair, yielding a local vector at $b$. Absorb it at $B$. There are now four ordinary two-by-two maps acting on $eta$. The next calculation bounds their joint output.
]

#pagebreak()
== The four-qubit spin form

Set $J=mat(0,1; -1,0)$ and $Q(u)=u^top J^(⊗4) u$, using transpose without complex conjugation. The spin-flip invariant for an even number of qubits is classical \[WC\]. Here we need only the elementary identity
$
  M^top J M=det(M) J, quad
  Q((⨂_v M_v) u)=(product_v det M_v)Q(u) .
$ <s-spin>
It applies to singular maps as well. Each nonidentity single-qubit Pauli has determinant $-1$. Since $S$ has odd weight and $eta$ is an eigenvector, $Q(eta)=-Q(eta)=0$. Hence the output also has zero spin form.

In the real product Bell basis $J^(⊗4)$ is diagonal with signs, and the target entry is $+1$. Write $t$ for the target coefficient and $u_i$ for all other coefficients of the branch. Then
$
      t^2+sum_i epsilon_i u_i^2=0
      quad ==> quad abs(t)^2<=sum_i abs(u_i)^2 .
$
This is exactly the asserted $1/2$ bound after normalization. The two cases are symmetric if $B$ is separated. Positive mixtures preserve the bound on unnormalized target weight relative to trace. Equation @s-three proves the score statement. One can measure $C,D$ of the honest state, correct the first pair and prepare $|0 0⟩$ on the other link. This attains both null bounds. #box[$square.stroked$]

== Why a shorter key is a real issue

A full stabilizer average would dephase all six-qubit inputs into a mixture of Pauli images of $psi$, as in graph-diagonal purification \[DB\]. The three-generator calculation keeps much larger eigenspaces. The argument exploits the distinction between keeping the principal output port and the ancillary one. It does not require that the source was close to a cluster or that the Bell supply was independently prepared.

In contrast, if the processor receives the random key before acting, it can undo the chosen Pauli by portwise operations. An arbitrary source could then simply provide the two requested pairs. Circuit barriers alone cannot enforce the required secrecy.

#pagebreak()
= Three bits are necessary

Consider *any* probability distribution on products of single-port Pauli operators, each preserving the honest input up to a global phase. Ignoring phases, these operators are precisely the 64 elements of its stabilizer. In order from bit zero to bit five, take the independent commuting generators
$
  Z_A Z_B, quad Z_C Z_D, quad X_A X_B Z_D, quad
  Z_A X_C X_D, quad X_b X_c, quad Z_b Z_c .
$ <s-gen>
They stabilize @s-psi directly. Independence follows also from the six independent syndrome changes below. A Pauli fixing the state must commute with all six generators, so it belongs to this maximal commuting Pauli subgroup. Write $K$ for the six-bit random key in these coordinates.

#frame[
  *Theorem 2 (minimum randomness).* Suppose that for every initial state and every null processor the private intervention guarantees either squared fidelity at most $1/2$, or three-setting pass probability at most $2/3$. The three binary parities of $K$ specified by masks $12,21,33$ in decimal must be jointly uniform. In particular every key has probability at most $1/8$, and both min-entropy and Shannon entropy are at least three bits. Equation @s-twirl attains these bounds.
]

#result[Seven witnesses][
  Let $t$ be any nonzero binary sum of these masks and write $t_i$ for bit $i$. Define
  $
    V_t=X_B^(t_0) X_C^(t_1) X_b^(t_5) Z_A^(t_2) Z_D^(t_3) Z_b^(t_4).
  $
  Its commutation signs with @s-gen are precisely the bits of $t$. The two orthogonal states
  $
    phi_± = (psi plus.minus upright(i)^r V_t psi)/sqrt(2)
  $ <s-state>
  are interchanged by a key exactly when $t dot K=1$ modulo two. Table 1 specifies $r$ and an allowed null processor. For each row the *same* processor gives the target on $phi_+$ and a product Bell word with one or two phase errors on $phi_-$. These claims involve only six-qubit vectors. We give a finite check on the next page.
]

#pagebreak()
== Decoding the seven pairs of states

#block[
#set text(size:11.4pt)
#table(columns:(.6fr,.5fr,1fr,1fr,1fr,1.2fr),align:center,
  table.header([$t$],[$r$],[$B,b$],[$c,C$],[*Flags*],[*Errors*]),
  [12],[1],[IZ],[ZI],[2],[2],
  [21],[0],[XI],[XZ],[4],[2],
  [25],[0],[ZI],[XI],[4],[1],
  [33],[1],[YI],[ZZ],[4],[2],
  [45],[0],[ZI],[ZI],[4],[1],
  [52],[0],[IZ],[ZZ],[4],[1],
  [56],[0],[ZZ],[ZI],[4],[1],
)
#text(size:10.2pt,fill:gray)[*Table 1.* Local Pauli measurements, count of nonzero flag words per sign and number of erroneous pairs on the minus sign. Every row has at least one weight-one measurement, so at most one laboratory joins.]
]

For each measurement rotate the active qubits to the $Z$ basis by $H$ for $X$, $S^dagger$ followed by $H$ for $Y$, and identity for $Z$. For a weight-two measurement first XOR the second rotated bit into the first. Measure the first active bit, keep the other qubit. If the kept qubit is a lowercase one, name it by its laboratory. This needs only the indicated local joins.

Here is a reproducible exact check. Suppress the common normalization in @s-state and in each Hadamard. For each flag make a $4 times 4$ matrix $M$ of the remaining amplitudes, with rows $A B$ and columns $C D$. Skip a zero matrix. Choose any $M_(i j)!=0$. Check
$
    M_(k l) M_(i j)=M_(k j) M_(i l)
    quad "for all" k,l.
$
Reshape the selected column and row to two-by-two matrices. Each has nonzero orthogonal rows of equal norm, giving two maximally entangled states. For each flag compare the corresponding normalized pair vectors for the two signs. Each comparison has absolute inner product one or zero, with the number of zeros as tabulated. The nonzero flags coincide for both signs. The short program #raw("verification/hidden_ring.py") checks the table by exact small Gaussian-integer operations. It searches over no input parameters.

#pagebreak()
== Completing the lower bound

For either link and each flag, map the plus vector to $Phi^+$ by local unitaries. An orthogonal maximally entangled vector then has the form $(I ⊗ U) Phi^+$ with $tr U=0$. Diagonalize $U$ by a change of bases preserving $Phi^+$, that is, conjugate bases at the two ends. A traceless two-by-two unitary has opposite eigenvalues, so the second vector becomes a phase-flipped Bell pair. Parallel vectors already coincide up to phase. These changes are fixed by the local flags and the row, independently of the unknown input sign.

Choose the input sign in @s-state so that the more probable key parity leaves $phi_+$ for the processor. With $b_t=EE (-1)^(t dot K)$ write $p_t=(1+abs(b_t))/2$. The resulting squared fidelity is $p_t$. In the other case there is at least one phase error, all wrong links pass $Z$, and the complete test fails $X$ and $Y$. The pass probability is exactly
$
   p_t+(1-p_t)/3 = (1+2p_t)/3.
$
Either promised ceiling forces $b_t=0$. The seven rows account for all nonzero linear forms on the three projected bits. Fourier inversion on three binary coordinates implies that their joint distribution is uniform. A single full key can therefore carry probability at most $1/8$. The uniform eight choices in @s-twirl suffice by Theorem 1. #box[$square.stroked$]

#result[Robust version][
  If a proposed key distribution promises a score ceiling of $2/3+delta$ for all inputs and null processors, every listed bias has magnitude at most $3delta$. Fourier inversion then gives an upper bound $(1+21delta)/8$ on the largest key probability. Conversely a distribution within total variation $delta$ of the uniform construction raises the score by at most $delta$. This latter guarantee needs independence from the input and any processor side information.
]

The seven parity constraints concern the Pauli stabilizer. The next theorem gives a bound that also applies outside this group. Throughout, the randomness for the independent choice of measurement basis is counted separately.

#pagebreak()
= The cost of an arbitrary separable intervention

Can continuous rotations or more general local channels reduce the cost? Consider a trace-preserving channel $cal(T)$ on the same six qubits. It is *separable across the six ports* if it has a Kraus decomposition into sixfold products. No extra output is passed to the processor. Assume $cal(T)$ preserves $|psi⟩⟨psi|$ exactly. For a channel on $D=64$ dimensions use the normalized Choi state
$
  J_(cal(T)) = (cal(T) ⊗ id)(|Omega⟩⟨Omega|),
  quad |Omega⟩= D^(-1/2) sum_i |i,i⟩ .
$ <s-choi>

#frame[
  *Theorem 3 (channel cost).* Suppose that for arbitrary delivered states and all null processors the channel guarantees squared fidelity at most $1/2$, or guarantees pass probability at most $2/3$. Then
  $
     J_(cal(T)) <= I/8 .
  $ <s-spectrum>
  Its rank is at least eight. At rank eight every product Kraus decomposition, after merging proportional terms, is a uniform mixture of eight pairwise Hilbert–Schmidt orthogonal product unitaries. The layer @s-twirl realizes equality in rank.
]

Consequently the minimum dimension of a pure Stinespring environment is eight. The Choi min-entropy and von Neumann entropy are at least three bits. In any discrete random-unitary implementation each probability is at most $1/8$, since each unitary contributes its probability times a rank-one density matrix. This is a channel statement. A coherent implementation with a discarded environment need not draw an external classical key.

The two ceilings in this theorem are unconditional. The private layer of Theorem 1 achieves the stronger conditional fidelity property. Other encodings, imperfect preservation and interventions joining two ports are outside the claim.

#pagebreak()
== From separable channels to stabilizing unitaries

Write $K$ for a product Kraus operator. Purity implies $K psi=c_K psi$, with $sum_K abs(c_K)^2=1$. Every one-port marginal of $psi$ is maximally mixed. This critical-state property makes a simple trace argument possible. General separable transformations require care about annihilating branches \[GW, HE\].

If $c_K != 0$ every local factor has full rank, as seen from the output marginals. For $M=K^dagger K$, a tensor product of positive matrices, $log M$ is a sum of local terms. By scalar Jensen in its eigenbasis,
$
  log abs(c_K)^2 >= ⟨psi|log M|psi⟩
      = D^(-1) tr log M .
$
Apply the same argument to $K^(-1)$, which acts by $c_K^(-1)$. Its corresponding determinant is the reciprocal, so equality holds. By arithmetic–geometric mean,
$
    D^(-1) tr M >= (det M)^(1/D) = abs(c_K)^2 .
$
For an annihilating branch the trace bound holds with zero on the right. Summing gives equality by trace preservation. Thus every nonzero Kraus operator is proportional to a product unitary fixing $psi$ up to phase. This also rules out nonzero annihilating terms. Absorb phases so that $U psi=psi$ and use $EE$ for the resulting probability average over $U$.

#result[Local form][
  The honest input is a tensor product of the four-qubit cluster and $Phi^+_(b c)$. Absorb reciprocal phases to make both factors fixed. On $b,c$ the unitary is $W ⊗ overline(W)$ for a two-by-two unitary $W$. The bar denotes entrywise conjugation.

  On $A,B$ the support of the reduced state is the span of $|00⟩, |11⟩$. Its only product rays are these two, so the product action there is diagonal up to a simultaneous bit flip $f$. The same holds for $C,D$ with flip $g$. On the four code words $|x x y y⟩$ the cluster amplitudes fix every phase, since each is nonzero. In particular with $f=g=0$ all four phases are one.
]

#pagebreak()
== Saturation forces seven zero vectors

Let $E$ be the effect of a chosen decoder and final target test on the six incoming qubits. We may use either the target projector or the averaged pass test as appropriate. In the two cases put $q=1/2$ or $2/3$ respectively. For each row of Table 1 and the following additional rows,
$
 E phi_+ = phi_+, quad E phi_- = (2q-1) phi_- .
$ <s-eigensigns>

#block[
#set text(size:11.3pt)
#table(columns:(.6fr,.5fr,1fr,1fr,1fr,1.2fr),align:center,
  table.header([$t$],[$r$],[$B,b$],[$c,C$],[*Flags*],[*Errors*]),
  [17],[1],[YI],[XZ],[4],[2],
  [20],[0],[IX],[XZ],[4],[1],
  [24],[0],[ZX],[XI],[4],[1],
  [29],[0],[ZI],[XI],[4],[1],
)
#text(size:10.2pt,fill:gray)[*Table 2.* Four more decoders in the conventions of Table 1. The same exact check applies.]
]

Indeed, on each flag the corrected outputs for the two signs are eigenvectors with the indicated eigenvalues. If $L_a$ is a corrected branch map and $M$ the final effect, apply $sum_a L_a^dagger M L_a$ to each vector and use $sum_a L_a^dagger L_a=I$. The decoder is trace preserving, including on inputs outside the span of the two vectors.

Now $E psi=q psi+(1-q) upright(i)^r V_t psi$. The operator $q I-EE U^dagger E U$ is positive by soundness and has zero expectation on $psi$. It therefore annihilates $psi$. This proves
$
      EE U^dagger V_t psi = 0
      quad (t=12,20,24,17,21,25,29).
$ <s-kill>
We may precompose the decoder with a product unitary fixing $psi$. Thus @s-kill also holds with $V_t psi$ replaced by any image of that vector under such a unitary. In particular we may rotate the auxiliary pair by $V ⊗ overline(V)$.

#pagebreak()
== Two moment identities and the trace bound

Write $EE_(i j) X=EE [bold(1)_(f=i,g=j) X]$ without normalizing, and $p_(i j)=EE_(i j) 1$. Mask 12 gives $EE (-1)^(f+g)=0$ by conjugating $Z_A Z_D$. Thus $p_(00)+p_(11)=1/2$. Put
$
   h=abs(W_(00))^2, quad w=W_(00) overline(W_(11)),
   quad r=2h-1 .
$
We have $abs(w)=h$. The diagonal coefficient of $W ⊗ overline(W)$ on $Z_b Phi^+$ is $r$, by taking $tr(Z W Z W^dagger)/2$. Taking the diagonal coefficients of @s-kill at masks 20 and 24 gives $EE (-1)^f r=EE (-1)^g r=0$. Hence
$
 EE_(00) r = EE_(11) r <= p_(11),
 quad EE_(00) h <= 1/4 .
$ <s-small>

The sum of the four directions with masks $17,21,25,29$ is proportional to $|0100⟩_(A B C D) ⊗ Z_b Phi^+$. Indeed the two varying signs project $A,D$ onto zero. Rotate $Z_b$ to $X_b$ and $Y_b$ as above and take linear combinations. This isolates the same core word with auxiliary words $|01⟩$ and $|10⟩$ separately. Only unflipped terms contribute to the diagonal on either word. Let $z$ be the phase on the core word in this case. Taking complex conjugates if necessary gives
$
    EE_(00) z w = EE_(00) z overline(w)=0 .
$ <s-zero>

A flip gives zero trace. With neither flip, the two diagonal factors on $A B$ and $C D$ can each be normalized to act trivially on their code words. Their other phases are reciprocal. The normalized trace on $A B$ is $(1+Re z)/2$ and on $C D$ at most one. The normalized trace on $b c$ is $(h+Re w)/2$. Consequently
$
 abs(tr U)/D <= (1+Re z)(h+Re w)/4 <= (h+Re z Re w)/2
$
on this event, since $(1-Re z)(h-Re w)>=0$. Averaging and applying @s-small and @s-zero yields $EE abs(tr U)/D <= 1/8$.

#pagebreak()
== From a trace bound to an eigenvalue bound

For any product unitary $V$ fixing $psi$, the ensemble $U V^dagger$ has the same guarantees. This is because the delivered state before the intervention was arbitrary. In particular
$
  sum_j p_j abs(tr (U_i^dagger U_j))/D <= 1/8
  quad "for every" i,
$ <s-row>
where $(p_i,U_i)$ is a product-unitary decomposition with positive probabilities. A finite one suffices in finite dimensions.

Let $u_i=(U_i ⊗ I) Omega$. The Choi state is $sum_i p_i |u_i⟩⟨u_i|$. Its nonzero eigenvalues agree with those of the Gram matrix with entries $sqrt(p_i p_j) ⟨u_i|u_j⟩$. Conjugating by the positive diagonal matrix of the $sqrt(p_i)$ gives a similar matrix with entries $p_j ⟨u_i|u_j⟩$. Its absolute row sums are bounded by @s-row, so every eigenvalue has modulus at most $1/8$. This proves @s-spectrum.

If the rank is eight, all nonzero eigenvalues equal $1/8$. Using @s-row,
$
  1/8 = tr (J_(cal(T))^2)
    &= sum_(i,j) p_i p_j abs(⟨u_i|u_j⟩)^2 \
    &<= sum_(i,j) p_i p_j abs(⟨u_i|u_j⟩) <= 1/8.
$
Thus every absolute overlap is zero or one. After merging proportional terms the vectors are orthogonal, with weights $1/8$. The eight Pauli products in @s-twirl are distinct modulo phase, hence orthogonal in this sense. #box[$square.stroked$]

#result[Why rank is useful][
  One might try to implement the intervention by coupling the six qubits to a small quantum memory and discarding that memory. A pure initial memory of dimension $s$ gives at most $s$ Kraus operators by projecting its final state onto an orthonormal basis. Conversely a spectral decomposition of the Choi state yields an isometry with environment dimension equal to its rank. Thus a two-qubit pure memory cannot suffice under the hypotheses, even when the key is never generated classically.
]

#pagebreak()
= An alternative without a private Pauli layer

One can instead test the source on a randomly selected fraction of rounds. The processor can know when it is called, but the source must finish delivery *before* the choice of a source check or processing. Record every scheduled trial and prohibit any other shared quantum registers. The measurements and classical control remain trusted.

#frame[
  *Theorem 4 (interleaved checks).* Let $P=|psi⟩⟨psi|$ be the desired pure input and $P_L,P_R$ two commuting source pass projectors with $P_L P_R=P$. Suppose an allowed processor on the ideal input has unconditional target overlap at most $F_0$. Suppose the three output tests satisfy @s-three. Sample either source test with probability $2/7$ each and each output test with probability $1/7$. For *arbitrary* delivered states the null pass probability is at most
  $
      q_0=(5+2 sqrt(F_0))/7 .
  $ <s-ceiling>
]

#proof[
  Commutativity gives $P_L+P_R<=I+P$. Pull the target projector back through the processor by its adjoint, obtaining an effect $0<=R<=I$ with $⟨psi|R|psi⟩<=F_0$. This can include record-dependent Pauli frames and a trace-decreasing success map. Since the output measurement is chosen after the processor locks its output, the full pass effect is bounded by $(3I+2P+2R)/7$.

  Stack $P$ and $sqrt(R)$ in a column operator $V$. Then $V^dagger V=P+R$. The two diagonal blocks of $V V^dagger$ are contractions, and the off-diagonal block $P sqrt(R)$ has operator norm at most $sqrt(F_0)$. Testing a vector with component norms $x,y$ gives at most $x^2+y^2+2 sqrt(F_0)x y<=(1+sqrt(F_0))(x^2+y^2)$. The two products have equal norm, proving @s-ceiling.
]

No independence between the delivered ports is required. The argument also works conditional on earlier classical records when the current input, processor and measurements still obey these hypotheses. It does not test for hidden quantum connections across trials.

#pagebreak()
== Which stabilizers are checked?

For the six-wire ring check $X_A X_B Z_C, Z_C Z_D, X_b X_c$ in setting $L$ and $Z_A Z_B, Z_A X_C X_D, Z_b Z_c$ in setting $R$. Require all signs to be positive. The first generator uses $C$ in place of $D$ in @s-gen, which is equivalent in the presence of $Z_C Z_D$. Every check in one setting is a parity of locally measured bits. The unique simultaneous passing state is @s-psi. Since that state is fixed under @s-twirl, Theorem 1 gives $F_0=1/2$ on the ideal input even with the intervention omitted.

For each additional coupled source use the corresponding two tests on its two pairs of readers. Check an $X X$ parity times $Z$ at one opposite reader, and a $Z Z$ parity at the two opposite readers. Reverse the roles for the other setting. Run these tests in parallel on all sources, requiring all signs. The checks are instances of stabilizer verification \[TG, DHZ\]. Each input has two commuting check groups with a unique common passing vector.

#table(columns:(.72fr,2.28fr,.7fr,1fr),align:(left,left,center,right),
  table.header([*Qubits*],[*Restricted processor*],[$F_0$],[*Ceiling*]),
  [6],[One or fewer joining labs],[$1/2$],[0.916317],
  [12],[At most two mixing labs or at most four joins per record \[A\]],[$1/2$],[0.916317],
  [20],[Fixed input groups of at most four sources \[R\]],[$2^(-1/3)$],[0.968829],
)
#text(size:10.3pt,fill:gray)[*Table 3.* The five-setting tests. Ceilings round up, and include the two source checks. The hypotheses in the last two rows differ from the six-wire null.]

For twelve qubits, use one cluster of each assignment and target the five distinct links other than $A D$. A mixing lab acts jointly on at least two ports. Count a block of $r$ ports as $r-1$ joins. For twenty qubits, take two $A B|C D$, two $A C|B D$ and one $A D|B C$ source and request two pairs on each of $A B,C D,A C,B D$. In that last row the input partition cannot depend on the observed quantum data.

#pagebreak()
== Readout errors and loss

The ideal source bound persists under independent symmetric bit flips at each readout with probabilities in $[0,1/2]$ that are the same for the two source settings. For the sum of the two noisy source effects the dependence on these probabilities is separately affine. Check corners of the box. If all are zero we have $P_L+P_R<=I+P$. Otherwise at least one bit is uniform independent noise. Every bit is used by a parity check in *each* setting. Conditional on all other bits, acceptance thus has probability at most $1/2$ in each. The sum is bounded by $I$. Convexity proves the assertion.

On the output data qubits independent symmetric flips with basis-independent probabilities in the same interval are equivalent, for these measurements, to local depolarization before choosing the basis. This can be absorbed into the null processor. Flag errors acting independently of the basis can be absorbed into the processor's classical channel. Missing trials are scored zero. Without these restrictions a basis-dependent readout bias or outcome-dependent exclusion can invalidate the test.

== Fixed-sample statistics

Predeclare the design, the sample size $n$ and a soundness allowance $delta>=0$. Use an upper bound $q$ equal to the rounded ceiling plus $delta$, or $2/3+delta$ in private mode. This allowance must bound any extra conditional pass probability under the null. For example, if ideal and realized private layers admit a coupling with probability of any discrepancy at most $delta$, this bounds the change of any binary score. If leakage includes the key itself, the small-error model may be inappropriate.

For $s$ passes the upper tail
$
    sum_(j=s)^n binom(n,j) q^j (1-q)^(n-j)
$ <s-p>
is a valid upper bound on the null probability of this many successes. A sequential coupling uses an independent uniform deviate on each trial for both the conditional pass probability and the larger fixed threshold $q$. This allows arbitrary classical drift under the stated conditional bound. The tail does not justify selecting a terminal sample size after inspecting the scores.

The accompanying program evaluates @s-p in exact rational arithmetic. It checks the declared record count and treats every #raw("lost") record as a failure. It cannot verify the timing of the choices or the physical isolation of the controller.

#pagebreak()
= An optimal input check for six qubits

A test of closeness to $psi$ treats every orthogonal direction as potentially harmful. A joint-processing test can give different weights to different deviations. For example, changing only the state of $b,c$ cannot let a restricted processor beat the ideal fidelity limit. We use this distinction to improve the ceiling without requiring a hidden layer.

As in Section 5, the input is delivered before the trial type is chosen. With probability $w$ test it using a pass effect $T$ with $T psi=psi$ and $0<=T<=I$. Require $T$ to be separable across the six individual ports, meaning a sum of positive product operators. Local measurements with classical processing qualify. On the remaining trials invoke the processor and perform the fixed uniform three-setting output test of Section 1.3. In particular the processor knows that it was invoked but cannot know the output basis in advance.

#frame[
  *Theorem 5 (optimal source check).* For $0<=w<=1$ set $a=6w/7$ and $b=2(1-w)/3$. The smallest possible worst-case pass probability over the stated source checks, against arbitrary delivered states and null processors, is
  $
    q(w)=1-(a+b-sqrt(a^2+b^2))/2 .
  $ <s-minimax>
  Twelve local Pauli settings attain it for every $w$. The minimum over $w$ is $1-3/(16+3 sqrt(14))$, about $0.88980705$.
]

The output test, perfect acceptance on the honest source and binary pass score are fixed in this optimality statement. For example it does not compare arbitrary joint measurements on the outputs or protocols with quantum information about the source. It differs from certifying a state in isolation \[DHZ\] and from verifying a specific entangled measurement using prepared probes \[WH\].

#result[Integer sampling rule][
  Take $w=7/15$. This gives $q(w)=(28+sqrt(145))/45$, less than $0.889814$ and within $0.000007$ of the minimum. At 500 trials, 462 passes reject the null at one percent under the ideal assumptions. Section 5's original test needs 473 passes.
]

#pagebreak()
== Seven alternatives force the lower bound

Write $|t⟩=V_t psi$ with $V_t$ from Section 3, so $|0⟩=psi$ in this notation. These 64 states are an orthonormal stabilizer basis. The low four bits $i$ of $t$ index the four-qubit core, and the high two bits $j$ index the Bell basis on $b,c$. Consider the seven directions
$
    cal(D)={12,20,24,36,40,52,56}.
$
These are $(i,j)=(12,0)$ and $i in {4,8}$ with $j != 0$.

#result[Every source test accepts some alternative][
  Decompose the separable $T$ into unnormalized rank-one product effects. For one such vector write $a_i,b_j$ for its squared component magnitudes in the respective bases. On $b,c$, the squared overlap with a Bell state is at most half the total norm squared, hence $b_0<=sum_(j!=0) b_j$.

  Project the core onto the span of $|x x y y⟩$. This factors across $A B | C D$. Its basis states indexed $0,4,8,12$ form a maximally entangled basis of the two encoded qubits, by the two-by-two Fourier matrix. Thus $a_0 <= a_4+a_8+a_12$. Combining gives
  $
    a_0 b_0 <= a_12 b_0+(a_4+a_8) sum_(j!=0) b_j .
  $
  Sum over the product effects. As $⟨0|T|0⟩=1$, some $t in cal(D)$ satisfies $⟨t|T|t⟩>=1/7$.
]

For each such $t$ a null decoder maps the two signs of @s-state to a perfect and an erroneous Bell word. Use Tables 1 and 2. For masks 36 and 40 use respectively #raw("IY,YZ") and #raw("ZY,IX") with $r=0$, or rotate the auxiliary basis in the corresponding rows 20 and 24. The signs can be exchanged by a product stabilizer.

In the basis $psi, upright(i)^r V_t psi$ the pulled-back output score on this plane has diagonal $2/3$ and off-diagonal $plus.minus 1/3$, by @s-eigensigns. Choose the sign to reinforce the real source cross term on a nonnegative real superposition. The maximum is at least the top eigenvalue of
$
   w mat(1,0;0,1/7) + (1-w)/3 mat(2,1;1,2),
$
which equals @s-minimax.

#pagebreak()
== A check that attains the bound

Measure the six Pauli axes in the order $A,B,b,c,C,D$. For each signed integer in the parity column, take the binary expansion of its magnitude as a mask, with $A$ the low bit. Require even parity for a positive integer and odd for a negative one. The weight column counts tickets out of 14 *conditional on a source check*.

#block[
#set text(size:11.3pt)
#set table(inset:(x:5pt,y:3.6pt))
#table(columns:(.8fr,1.3fr,1.55fr,.72fr),align:(left,center,center,center),
  table.header([*ID*],[*Axes*],[*Parities*],[*Weight*]),
  [S01],[#raw("XYXXXY")],[$51,12$],[1],
  [S02],[#raw("XYYYXY")],[$51,-12$],[1],
  [S03],[#raw("ZZZZXX")],[$3,49,12$],[2],
  [S04],[#raw("XXZZZZ")],[$48,35,12$],[2],
  [S05],[#raw("ZZXXXX")],[$3,49,12$],[1],
  [S06],[#raw("ZZXXYY")],[$3,-49,12$],[1],
  [S07],[#raw("XXXXZZ")],[$48,35,12$],[1],
  [S08],[#raw("YYXXZZ")],[$48,-35,12$],[1],
  [S09],[#raw("ZZYYXX")],[$3,49,-12$],[1],
  [S10],[#raw("ZZYYYY")],[$3,-49,-12$],[1],
  [S11],[#raw("XXYYZZ")],[$48,35,-12$],[1],
  [S12],[#raw("YYYYZZ")],[$48,-35,-12$],[1],
)
#text(size:10.3pt,fill:gray)[*Table 4.* For $w=7/15$ multiply these weights by three and give each output setting 16 tickets. Draw independently with replacement from the resulting 90 tickets.]
]

Every signed check belongs to the stabilizer of $psi$, so $T$ is diagonal in the basis $|t⟩$. Counting tickets on each basis vector gives eigenvalue 1 at zero, at most $3/7$ on
$
   H={1,2,4,5,6,8,9,14,16,32,48},
$
and at most $1/7$ everywhere else. On $cal(D)$ the eigenvalue is exactly $1/7$. These small integer checks can be reproduced by applying each signed Pauli word to each of the 64 vectors. The code in #raw("verification/optimal_audit.py") also verifies the seven alternative decoders and the subspace cover below.

#pagebreak()
== Only three subspaces are needed

Let $R$ be the target effect pulled back through any null processor as in Theorem 4. We need three coordinate subspaces in the stabilizer basis. Each contains $psi$. For the first two take the specified core eigenspace times the intended Bell state of $b,c$. The third allows that Bell state to change freely.
#table(columns:(2.2fr,1.7fr),align:left,
  table.header([*Subspace*],[*Indices in $H$ covered*]),
  [$X_A X_B Z_C=+1$ on the core],[$1,6,8,9,14$],
  [$Z_A X_C X_D=+1$ on the core],[$1,2,4,5,6$],
  [Intended core, arbitrary $b,c$],[$16,32,48$],
)
For each projector $P_i$, $P_i R P_i<=P_i/2$ by the proof of Theorem 1. The two core operators have odd weight. The last subspace uses the fact that contracting the separated auxiliary port yields a local vector even for an arbitrary auxiliary pair. When the separated site retains that port, the same rank-two obstruction applies. These are precisely the cases from Section 2.

For a unit vector $u$ put $v=sqrt(R) u$, $p=abs(⟨0|v⟩)^2$ and $r=sum_(t in H) abs(⟨t|v⟩)^2$. We have $norm(v)<=1$. Since $norm(P_i sqrt(R))^2<=1/2$, summing the three projection bounds gives
$
   p+r/3 <= 1/2 .
$ <s-cover>

#result[Resolvent estimate][
  Suppose $0<w<1$. Set $g=1-q(w)$ and $tau=w+b-g$. Then $0<2g<min(a,b)$ and $(a-2g)(b-2g)=2g^2$. Define $f(x)=1/(tau-w x)$. Direct substitution gives
  $
    b/2 (f(1)+f(1/7)) = 1 .
  $
  The function is positive, increasing and convex up to one. At $3/7$ use the chord between $1/7$ and one. Thus
  $
    ⟨v| f(T) |v⟩ <= f(1/7)+(p+r/3)(f(1)-f(1/7)) <= 1/b .
  $
]

#pagebreak()
== Finishing the minimax proof

We have $b sqrt(R) (tau I-w T)^(-1) sqrt(R) <= I$. Taking the two products of $sqrt(b)(tau I-w T)^(-1/2) sqrt(R)$ and its adjoint shows that $b R <= tau I-w T$. By the three-setting comparison @s-three the full pass effect is bounded by
$
   w T +(1-w)/3 I + b R <= q(w) I .
$
This proves the upper bound. The endpoint weights give the trivial value one and agree with the lower bound.

The relation $7a+9b=6$ and arithmetic–geometric mean give
$
   6-32g = 7(a-2g)+9(b-2g) >= 6 sqrt(14) g .
$
Equality holds at $w=(14+3 sqrt(14))/(32+6 sqrt(14))$, proving the stated optimum. #box[$square.stroked$]

#result[Noisy readout][
  For this design the source bound remains valid if the same mixture of product unitaries acts before any of the twelve source measurements. In fact for a term $U^dagger T U$ we can conjugate the entire upper-bound comparison by $U$. The transformed processor effect $U R U^dagger$ is still allowed, by precomposing the processor with product gates. Average the resulting inequalities. Independent symmetric bit flips with basis-independent rates in $[0,1/2]$ are one example by local depolarization. Independent extra flips only in $X,Y$ arise from dephasing before basis selection. Output readouts are treated as in Section 5.
]

#result[What is improved][
  A protocol designed to maximize a verification spectral gap might try to reduce the largest eigenvalue off the honest vector. Table 4 permits some of those eigenvalues to reach $3/7$. The three subspaces limit how much an admissible processor can exploit them. It is the seven alternatives in $cal(D)$ that determine the minimax value. The comparison concerns worst-case pass probability in the ideal model. The best setting distribution at a given physical noise level can depend on the device.
]

#pagebreak()
= Planning examples and limitations

Insert independent uniform nonidentity Pauli faults after each one- and two-qubit gate in the logical circuit before basis selection. Use rates $p_1,p_2$. The private version counts each nonidentity Pauli in the hidden layer as one gate. Independent symmetric flips at rate $p_r$ cover readout, including flags and basis choice rotations. The table gives *predicted* unconditional pass percentages for the honest circuits, including the audit choices where applicable.

#block[
#set text(size:11pt)
#table(columns:(1.88fr,1fr,1fr,1fr,1fr),align:(left,right,right,right,right),
  table.header([*Errors in percent*],[*6*],[*12*],[*20*],[*Private 6*]),
  [0.01, 0.20, 0.20],[98.23],[95.95],[92.90],[98.08],
  [0.02, 0.30, 0.50],[96.25],[91.81],[86.13],[96.10],
  [0.05, 0.50, 1.00],[92.94],[85.04],[75.49],[92.74],
)
#text(size:10.2pt,fill:gray)[*Table 5.* Error columns are $p_1,p_2,p_r$. The first three result columns include source checks. No twenty-qubit example clears the five-setting threshold. This is more stringent than the output-only test in \[R\].]
]

For each parity subset we propagate its Pauli backwards and accumulate the mean commutation signs as in \[R\]. Exact forward propagation of single faults and convolution of error masks give an independent six-wire check. The following power calculations additionally assume independent identically distributed trials. Model pass rates are rounded down to a millionth before evaluating the lower bounds on power.

#result[Five settings][
  With the second row, no hidden layer, 500 ring trials and $q=0.916317$, at least 473 passes reject at one percent. The model power is at least 97.52%.
]

#result[Private ring][
  With the third row a key uses at most five physical Pauli gates, so the probability of any private-layer fault is at most $5p_1=0.0025$. Charge the whole amount to soundness. At $q=2/3+0.0025$, 52 passes in 64 trials suffice for a one-percent test. Under this particular model power is at least 99.93%. These figures do not include unmodeled leakage, transport or idle errors.
]

#pagebreak()
== A hardware scale check

For a separate sensitivity exercise use the typical and maximum columns in Table 1 of Quantinuum's H2 product sheet, version 4.00 \[H2\]. That document describes an all-to-all device. These published specifications are a scale reference. They do not report a run of this protocol, nor do they imply a stochastic error law.

Assume for this exercise that a local error of average infidelity $r$ on dimension $D$ is a uniform nonidentity Pauli with probability $(D+1)r/D$. Indeed a traceless Pauli has average pure-state overlap $1/(D+1)$ under the uniform measure, by the second moment of a random pure state. Treat the combined preparation and measurement entry as one fault probability per wire and the memory entry as a qubit infidelity once per entangling layer.

Count at most six two-qubit $Z Z$ gates, 64 one-qubit operations, six combined preparation and readout locations and eighteen memory locations for the ring. The generous one-qubit budget allows two local phases per controlled sign, two Hadamards per controlled addition to convert it to a controlled sign, all remaining basis rotations and five private Paulis. A Hadamard needs at most two axis rotations up to phase. The three parallel two-qubit layers are a scheduling assumption. No additional memory cost is charged for secret control latency.

Using a union bound, the modeled probability of no fault is at least
$
  1-64 dot 3/2 r_1-6 dot 5/4 r_2-6 p_"SPAM"-18 dot 3/2 r_"mem".
$
Inserting the two columns gives respectively 97.822% and 88.18%. A fault-free run passes. This calculation is a lower bound within the chosen model. In particular the second number alone cannot establish that the source-audit threshold is surpassed. Actual calibration, a separate bound on unintended private information, and an implementation of the timing assumptions would be required for an experiment.

A processor that compiles the full circuit with access to the hidden label is useful for a functionality check. It cannot demonstrate the stated secrecy condition. Likewise a six-qubit demonstration on one chip need not imply spatial separation of laboratories.

#pagebreak()
= Ring and line layouts on archived device graphs

The ring uses six two-qubit gates in all. A line of six qubits also suffices with no relabeling. Use the fixed order $A,B,b,c,C,D$. Starting from zeros, apply Hadamards at $B,C$. The four successive source layers of two-qubit gates are
#table(columns:(.55fr,2.85fr),align:left,
  table.header([*Layer*],[*Operations in parallel*]),
  [1],[Copy $B$ to $b$ and $C$ to $c$ by controlled additions.],
  [2],[Copy $B$ to $A$ and $C$ to $D$. Apply a controlled sign on $b,c$.],
  [3],[Repeat layer 1 to return $b,c$ to zero.],
  [4],[Prepare a Bell pair on $b,c$ by a Hadamard and a controlled addition.],
)
The middle sign supplies $(-1)^(x y)$, so this prepares exactly @s-psi. Distribute the six ports. The original local circuit now uses the two disjoint nearest-neighbor edges $B b,C c$ in one more layer.

#result[Optimal preparation on this line][
  The base-two log Schmidt ranks of @s-psi at the five consecutive cuts are $1,2,2,2,1$. Across the middle cut the cluster and auxiliary Bell pair each contribute one. At the two neighboring cuts the crossing Bell pair and a single core reader again give two. A controlled addition or sign has operator Schmidt rank two and can add at most one across its own cut. Thus preparing the source from a product state needs at least eight such gates and at least four entangling layers, since the second and third edges share a qubit. The circuit attains both. This count allows local gates and uses the specified ordering, gate family and source boundary.
]

#result[Practical tradeoff][
  The path expands the range of possible placements at the cost of four extra two-qubit gates. Under the third homogeneous noise example in Table 5, the original five-setting pass prediction falls to about $91.69%$ on the line. This is only slightly above the decision ceiling. Physical placement and test choice can both matter.
]

#pagebreak()
== An offline sensitivity study

Use the archived backend properties in the published #link("https://pypi.org/project/qiskit-ibm-runtime/0.53.0/")[Qiskit IBM Runtime 0.53.0 wheel]. These snapshots describe past system parameters \[IBM\]. There are no circuit outcomes in the calculation. Select the eight named 120- or 156-qubit backends with controlled sign gates and a 2026 properties update. Enumerate every ordered simple six-cycle on the 120-qubit graphs and every ordered simple six-vertex path on the 156-qubit graphs. Rotations and reversals count separately because the port roles differ.

#result[Gate model][
  Take the archived gate error as an average infidelity $r$. Use independent uniform Pauli faults with probabilities $3r/2$ for single-qubit pulses and $5r/4$ for a controlled sign, as in Section 7.1. Expand each controlled addition into a controlled sign between two Hadamards on its target. Charge one #raw("sx") pulse per Hadamard including basis changes, one #raw("x") per $X$ or $Y$ gate, and no fault for virtual $Z$ rotations. Keep adjacent pulses distinct. Use ideal initial zeros and the two reported conditional readout rates, without an additional initialization penalty. Timing, crosstalk, leakage, control delays and idle errors are omitted.
]

#result[Asymmetric readout][
  Apply bit-flip averaging \[BF\]. After basis rotations, independently flip each measured bit with a fresh fair coin and undo that mask in software. If the two conditional error rates are $e_0,e_1$ and the extra physical $X$ has bit-flip fault probability $r_X$ in this model, either ideal bit now has error
  $
    (e_0+e_1+r_X(1-e_0-e_1))/2 .
  $
  This follows by conditioning on the coin and pulse error. No inverse of a readout matrix is used. The additional pulse before $X,Y$ basis readout has the effect of dephasing before the basis choice. This works also for the two-check protocol by absorbing this common dephasing into the input before the comparison of source and output effects, or by averaging over conjugations as in Section 6.4.
]

Discard a layout if any modeled fault probability is outside $[0,1]$ or any symmetrized error exceeds $1/2$. For private trials allow a fixed one percentage point of extra null pass probability. Count only placements for which every key has probability at most $0.01$ of a modeled fault on the private layer. This allowance does not cover a revealed key.

#pagebreak()
== How many placements reach useful power?

Use the independent-trials model and a one-percent one-sided test. For 500 trials with either source design, the thresholds in order are 473 and 462 passes. For 64 private trials with the new allowance the threshold is 53. The corresponding minimum pass probabilities for 90% power, rounded up to millionths, are $0.956821,0.937085,0.874407$. The pass calculations use a finite Pauli sum on each layout, rounded down to millionths. Forward propagation of individual faults checks the three best-layout predictions per snapshot.

#image("figures/input-power.svg",width:100%,alt:"Fraction of valid layouts above the 90 percent power threshold. The improved design gives an increase for six snapshots and both designs have zero qualifying placements on Berlin and Miami.")
#text(size:10.3pt,fill:gray)[*Figure 2.* The same physical layout and error model for both input checks. The two protocols use different source settings and decision thresholds. Model only.]

Of 12,832 enumerated placements, 10,740 met the probability conditions. With two input settings 1,359 reached the power threshold, compared to 3,595 with Table 4. This gain needs neither extra trials nor a private intervention. It still requires trusted measurements and timely random choices, including the random readout mask. With a private layer 7,236 of 10,472 eligible layouts qualified, using the separate 64-trial design.

The denominators count circuits sharing many qubits and edges. They are neither independent samples nor an estimate of how often real devices will meet a threshold. The hardware runs required to test these predictions have not been performed.

#pagebreak()
== Reading and checking the snapshot data

#block[
#set text(size:10.7pt)
#set table(inset:(x:4pt,y:4pt))
#table(columns:(1.25fr,1fr,.88fr,.75fr,.88fr,1.48fr), align:(left,center,right,right,right,right),
 table.header([*Snapshot*],[*Date*],[*Valid*],[*Two*],[*Twelve*],[*Private*]),
 [Aachen],[17 Apr],[1,026],[28],[380],[912 / 1,026],
 [Berlin],[17 Apr],[1,860],[0],[0],[497 / 1,836],
 [Boston],[17 Apr],[1,004],[293],[773],[924 / 952],
 [Chicago],[10 Nov],[1,728],[257],[748],[1,459 / 1,656],
 [Kingston],[15 Apr],[872],[0],[10],[556 / 872],
 [Miami],[17 Apr],[1,740],[0],[0],[668 / 1,718],
 [Phoenix],[22 Nov],[1,620],[485],[1,082],[1,426 / 1,524],
 [Pittsburgh],[17 Apr],[890],[296],[602],[794 / 888],
)
#text(size:10.3pt,fill:gray)[*Table 6.* Backend update dates in 2026. Individual properties can be older. Columns four and five count placements reaching 90% modeled power out of the third column. The private column includes its own denominator.]
]

#result[Example][
  On Phoenix one placement in logical order is $(85,95,105,106,96,86)$. Its predicted pass probability with Table 4 is about $0.974784$. Berlin's best predicted value for the same test is about $0.925801$. This exceeds the single-trial null ceiling but does not ensure 90% power at 500 trials.
]

#result[Reproduction][
  The file #raw("verification/snapshots.json") gives the archive digest, layout denominators, median and best probabilities and an explicit best placement for each design. Use #raw("verification/snapshots.py") and #raw("verification/snapshot_check.py") with the pinned wheel as a data file. No backend account or installation of that package is needed. The circuit guide gives the full commands.
]

A predeclared design should use contemporary characterization of the actual selected gates, including the private layer, and an explicit treatment of timing, correlated faults and readout asymmetries. A favorable calculation on a historical graph is only a planning aid.

#pagebreak()
= Verification and references

The #link("https://github.com/howtoenter/atg-entanglement")[repository] includes the six-wire #raw("circuits/ring.qasm"), the generator and scorer #raw("audit.py"), and the exact tests #raw("verification/audit_tests.py") and #raw("verification/hidden_ring.py"). The latter uses complex values with small integral components. Multiplications, sums and conjugations in the checks are exactly representable. No floating-point eigenvalue threshold enters Tables 1 and 2. It also verifies the two isolated computational basis directions used in the channel bound.

With Qiskit 2.6.3, #raw("verification/qiskit_audit.py") checks 92 static measurement circuits and 630 additional readout masks. All ideal records above the numerical cutoff passed. The Lean file #raw("formal/Spin.lean") proves a determinant identity on complementary slices, sign reversal, the coefficient inequality in the Bell basis, the scalar block-norm estimate and the seven-parity inference. #raw("formal/Channel.lean") checks saturation, moment and trace inequalities, the row-sum eigenvalue bound and equality of overlaps up to the zero-or-one choice. #raw("Optimized.lean") checks the scalar alternative, subspace, resolvent and optimum inequalities. The port model, finite witness table and statistics remain outside Lean.

This manuscript is an AI-generated proposal. It has no physical data or independent human validation. Graph-state randomization, two-setting stabilizer tests, spin invariants and binomial tests have prior literature. The restricted processor model, its randomness cost and the explicit circuits are the claims to scrutinize here.

#block[
#set text(size: 10.9pt)
#set par(leading:.68em,spacing:.8em)
#result[\[A\]][#link("https://github.com/howtoenter/atg-entanglement/blob/main/paper/activation.pdf")[*Optimal Bell-pair distillation from differently assigned cluster states*], Theorem 8.]
#result[\[R\]][#link("https://github.com/howtoenter/atg-entanglement/blob/main/paper/routing.pdf")[*Exact Bell routing on four-party networks*], Theorem 2 and Sections 4, 9–10.]
#result[\[WC\]][A. Wong and N. Christensen. #link("https://arxiv.org/abs/quant-ph/0010052")[Even-qubit concurrence and the $n$-tangle].]
#result[\[DB\]][W. Dür, H. Aschauer and H. J. Briegel. #link("https://arxiv.org/abs/quant-ph/0303087")[*Multiparticle entanglement purification for graph states.*] See also #link("https://arxiv.org/abs/quant-ph/0405045")[the treatment of two-colorable graph states].]
#result[\[TG\]][G. Tóth and O. Gühne. #link("https://arxiv.org/abs/quant-ph/0501020")[*Entanglement detection in the stabilizer formalism.*]]
#result[\[DHZ\]][N. Dangniam, Y.-G. Han and H. Zhu. #link("https://arxiv.org/abs/2007.09713")[*Optimal verification of stabilizer states.*]]
#result[\[GW\]][G. Gour and N. Wallach. #link("https://arxiv.org/abs/1103.5096")[Local manipulation of multipartite pure states].]
#result[\[HE\]][M. Hebenstreit et al. #link("https://arxiv.org/abs/1911.00004")[Measurement outcomes that do not occur and their role in entanglement transformations].]
#result[\[WH\]][K. Wang and M. Hayashi. #link("https://arxiv.org/abs/2606.21355")[Efficient verification of entangled measurements with local states].]
#result[\[BF\]][#link("https://arxiv.org/abs/2106.05800")[Qubit readout error mitigation with bit-flip averaging].]
#result[\[IBM\]][IBM Quantum. #link("https://quantum.cloud.ibm.com/docs/en/api/qiskit-ibm-runtime/fake-provider")[Fake provider and historical system snapshots].]
#result[\[H2\]][Quantinuum. #link("https://docs.quantinuum.com/systems/_static/assets/data_sheets/Quantinuum%20H2%20Product%20Data%20Sheet.pdf")[*System Model H2 product data sheet*], v4.00, 17 September 2025, Table 1.]
]
