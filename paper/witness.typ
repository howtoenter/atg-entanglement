#import "style.typ": *

= Testing joint processing in the laboratory

Consider the five-pair experiment of Section 2. The following
question has an observable answer under a trusted-source and
trusted-measurement assumption. Can the five links be explained
by a protocol in which at most two laboratories process different
source copies together? The answer can be tested without reconstructing
the ten-qubit output state. We allow classical communication between
all laboratories and all local registers.

== A cut chosen separately on each record

Regard each of the three input qubits at each laboratory as a
separate port. On a refined record $l$, suppose the Kraus operator is
a product over blocks of ports. Each block belongs to a single
laboratory, with possibly several local output qubits. A laboratory
*mixes* sources on this record if one of its blocks contains more
than one port. Count a block of size $r$ as $r-1$ joins. Thus a
laboratory using a two-port block and a singleton costs one join,
and one using all three together costs two. A local quantum memory
connecting two ports counts as connecting those ports. Ancillas are
initially uncorrelated across blocks. Local operations described by
separate quantum circuits with arbitrary classical feedforward have
this product form on each refined branch. The partition can vary
with the branch.

Colour the blocks with two colours. A source is *aligned* if both
readers of its first letter have one colour and both readers of its
other letter the opposite colour. The orientation can differ between
sources. Let $b_l$ be the largest number simultaneously aligned on
record $l$.

#frame[
  *Theorem 8 (record-dependent blocks).* For $m$ copies of the
  Fourier sources in @source, on any set of assignments and with
  the analogous partition of the ports, one has
  $
       sum_l p_l F_l D_l d^(b_l-2m) <= 1 .
  $ <adaptive>
  For the three qubit inputs of the five-pair experiment, the mean
  squared fidelity to the five pairs is at most $1/4$ if at most one
  laboratory mixes on each record. It is at most $1/2$ if on every
  record at most two laboratories mix or at most four joins occur.
]

#pagebreak()
#proof[
  Fix one record, and orient and order its $b_l$ aligned sources
  according to a maximizing colouring. In Section 3.2 take
  $N=d^(b_l)$ and $R=d^(2(m-b_l))$. With blocks in place of
  laboratories the local columns on the first side depend only
  on $x$ and $t$, and those on the second side only on $y$ and $t$.
  A block need not read every coordinate of its side's word.
  The two readers of each target pair are in different laboratories
  and therefore in different blocks. The same argument covers any
  target labels with readers at different laboratories.

  Use Cauchy–Schwarz over $t$ *before* summing the records. The
  single-record estimate above @converse yields
  $
    p_l F_l D_l
      <= 1/N sum_(t,x,y) norm(K_l |t x y⟩)^2
      = d^(2m-b_l) EE_w norm(K_l |w⟩)^2.
  $ <wordbound>
  Here $w$ is uniform over the same $d^(2m)$ product words of the
  original input on every record. Each colouring merely reindexes
  them. Multiply by $d^(b_l-2m)$ and sum over $l$. Kraus
  completeness on each product word proves @adaptive.

  In the three-source case $m=3,D_l=32,d=2$. Each laboratory has
  one port from each assignment. With at most one mixing
  laboratory orient every assignment so that this laboratory has
  the first colour. This gives $b_l=3$. The bound $1/4$ follows.
  It is tight even with all ports separate. Distil $A B,A C,B C$,
  one from each source, and fill $C D,B D$ with product zeros.

  With at most two mixing laboratories, orient two assignments
  that put these laboratories on opposite sides. There are two
  such assignments for any two laboratories. Orient both so that
  the first laboratory has the first colour. All constraints at the
  two mixing laboratories agree, so $b_l>=2$.

  Finally suppose $b_l=1$. For every pair of assignments, there must
  be two laboratories that group those ports together and demand
  opposite relative orientations. Otherwise we could align that pair.
  Thus at least six incidences of grouped pairs are needed. A join
  of two ports contributes one incidence. A three-port block costs
  two joins and contributes three. With at most four joins the only
  possibility is two three-port blocks, already excluded.
  Hence in either case $b_l>=2$, proving the bound $1/2$.
]

#pagebreak()
== A test with three settings

The proof extends to any classical mixture of local Pauli errors
on the input. Condition on the errors and absorb them into the
product operators on the ports. In particular a preparation circuit
of Clifford gates followed at specified locations by stochastic
Pauli errors has this property, by propagating the errors to the end
of preparation.

Use the link order
$
   A B, quad C D, quad A C, quad B D, quad B C .
$
A setting is a string of five Pauli axes. Measure both ends of
each link on its specified axis and require equal bits for $X,Z$
and opposite bits for $Y$. A trial passes if all five requirements
hold. Correct the bits using the flags, or do the Pauli corrections
before measurement. Choose the setting independently of the
committed output. Include all trials, with a missing output scored
as a failure.

#frame[
  *Three-setting test.* Draw uniformly from the following rows.
  #align(center, table(
    columns:(1.5fr,1fr,1fr,1fr,1fr,1fr),align:center,
    table.header([*Setting*],[*AB*],[*CD*],[*AC*],[*BD*],[*BC*]),
    [$U$],[$X$],[$Z$],[$X$],[$Z$],[$Z$],
    [$V$],[$Z$],[$X$],[$Z$],[$X$],[$X$],
    [$W$],[$Y$],[$Y$],[$Y$],[$Y$],[$Y$],
  ))
  The pass probability is at most $1/2$ with at most one mixing
  laboratory per record, and at most $2/3$ with at most two or with
  at most four joins.
]

For any distribution over settings let $eta$ be the largest
marginal probability of any axis at any link. The average pass
probability is at most
$
      eta+(1-eta)F,
$ <witness>
where $F$ is the mean squared fidelity. Indeed all tests are diagonal
in the product Bell basis. The target passes them all. At any site
of a wrong Bell label exactly one axis gives the desired sign. Its
marginal probability bounds the pass probability of the entire
wrong word. This proves @witness, including on states with coherence
in the Bell basis. For the three rows above $eta=1/3$. For any two
equiprobable rows differing everywhere $eta=1/2$, giving ceilings
$5/8$ and $3/4$. This step uses standard stabilizer verification
ideas \[TG, DHZ\].

#pagebreak()
== Statistical use

Fix the number of trials and the criterion in advance. If each trial
under the null has conditional pass probability at most $q$, then the
probability of at least $k$ passes in $n$ trials is at most
$
    B(n,k,q)=sum_(j=k)^n binom(n,j) q^j (1-q)^(n-j) .
$ <binomial>
For example couple the next pass indicator to a fresh uniform variable
with threshold equal to its conditional probability. Raising every
threshold to $q$ can only increase the resulting count. This argument
allows classical dependence on earlier trials provided the conditional
null still holds. In particular the laboratories cannot bring in extra
shared quantum resources from earlier trials. A postselected data set
or a setting revealed before the output is fixed does not give this
guarantee.

#align(center, table(
  columns:(2fr,1fr,1.1fr,1.25fr,1.25fr),align:center,
  table.header([*Null bound*],[*Trials*],[*Passes*],[*Size*],[*Power*]),
  [$q<=1/2$],[60],[$>=40$],[$<0.00675$],[$>0.969$],
  [$q<=2/3$],[400],[$>=289$],[$<0.00952$],[$>0.976$],
))
#text(size:10pt,fill:gray)[Two separate pre-specified designs using $U,V,W$ uniformly.
Size bounds follow under the respective null hypotheses. Power bounds use
independent trials with pass probability at least 0.76403, justified only
under the example model below. No experimental samples were collected.]

These are tests of the permitted processing under the stated source and
measurement assumptions. A rejection does not identify a gate sequence.
Unmodelled entanglement in the sources or biased readout can invalidate
the interpretation. In particular, when the settings are compiled as
different circuits, the implementation must ensure a common prefix
independent of the setting.

== An explicit noise model

Use the circuit #raw("circuits/five_pairs.qasm"). After each of
its seven one-qubit and seventeen two-qubit gates, including preparation,
apply the identity with probability $1-p$, otherwise a uniform
nonidentity Pauli on the gate's wires. Ignore global phase. Independently
flip each of the two measured flag bits with probability $p$.
Implement the five conditional $Z$ corrections by classical changes
of the Pauli frame. For the test, use ideal basis changes and flip
each of the ten final readout bits independently with probability $p$.
All locations are independent, with $0<=p<=1/2$.
A uniform readout flip probability for all three bases is equivalent
here to a local Pauli channel before the basis choice, with total
nonidentity probability $3p/2$.

#pagebreak()
The output before the ten final measurements is a mixture of products
of five Bell states. The ideal output conditioned on the true flags
is known. Each Pauli fault propagates as a Pauli through the Clifford
prefix. A bit error on a flag changes the frame update by a further
Pauli. Thus the ten signs of $Z Z$ and $X X$ on the links are linear
functions of the binary Pauli labels of all the faults.

For a setting $a$ write $s_(a)(p)$ for its pass probability. To compute
it, average the products of the desired signs over the 32 subsets of
links, including the empty product. For a sign product let $i,j,k$
count respectively the one-qubit locations, two-qubit locations and
classical bit locations on which the sign is a nontrivial character of
the error. The corresponding expectation is
$
  u^i v^j w^k, quad
  u=1-4p/3, quad v=1-16p/15, quad w=1-2p .
$ <characters>
Indeed a nontrivial binary character sums to zero on the full
Pauli alphabet, so its sum on nonidentity errors is $-1$.
A $Y$-axis test uses the product of the two Bell stabilizers on that
link, namely $-Y Y$. To obtain the joint state fidelity omit the ten
readouts and average over all 1,024 products of the ten stabilizers.

#image("figures/test.svg",width:100%,alt:"The predicted three-setting pass probability declines with noise, crossing two thirds at about 1.51 percent, and one half at about 2.62 percent.")
#text(size:10pt,fill:gray)[Illustrative model. At $p=0.01$ the pass probability is
$0.76403614967...$ and the joint squared fidelity before output readout
is $0.79960495657...$. The two horizontal lines are the respective
null ceilings. The intersections in the plot are rounded.]

Every factor in @characters is nonnegative and nonincreasing on
$[0,1/2]$. The pass probability decreases strictly. Exact evaluation
with rational bisection brackets the two crossings in
$[0.01514885,0.01514886]$ and $[0.02624266,0.02624267]$.
The common rate $p$ is a parameter of this model. It is not an
estimate for a particular device.

#pagebreak()
== Optimizing the choice of settings

The three rows were chosen with the propagation of errors in mind.
One can optimize over a continuum of setting distributions by checking
a finite polynomial certificate. Let $Z_0$ denote the all-$Z$ setting.
Here $U,V,W$ are the rows of the three-setting test.

#result[Theorem 9 (optimal pass probability at fixed marginal cap)][
  In the stated model, for $0<=p<=1/36$, the maximum pass probability
  over all distributions on the $3^5$ settings with each link-axis
  marginal at most $eta$ is
  $
   cases(
    eta(s_U+s_V)+(1-2eta)s_W & quad "if" quad 1/3<=eta<=1/2,
    (1-eta)(s_U+s_V)+(2eta-1)s_(Z_0) & quad "if" quad 1/2<=eta<=1 .
   )
  $ <optimaldesign>
  The coefficients are the probabilities of a maximizing distribution.
  For either fidelity ceiling $F_0=1/4,1/2$, the three-setting test
  maximizes the excess of the predicted pass rate over
  $eta+(1-eta) F_0$. This concerns that particular upper bound and
  class of tests. It makes no claim of minimum sample size.
]

#result[Proof][
  The proposed distributions obey the marginal caps. Each link uses
  $Z$ with probability $eta$. For the upper bounds we give two
  polynomial certificates, one for each interval. Substitute
  $p=t/(36(1+t))$, $t>=0$, and put
  $
     D=32 (540(1+t))^36, quad H_a=D s_(a)(p).
  $
  The endpoint $p=1/36$ follows by continuity. A term of @characters
  contributes to $H_a$ the polynomial
  $
    (540+520t)^i (540+524t)^j (540+510t)^k
    (540+540t)^(36-i-j-k).
  $
  The total number of locations is 36, so every exponent here is
  nonnegative. For each interval we construct a polynomial $c$ and
  five polynomials $h_e$ such that, coefficient by coefficient,
  $
     h_e>=0, quad H_a <= c + sum_(e:a_e=Z) h_e,
     quad 2 sum_e h_e <= D .
  $ <dualdesign>
  The middle inequalities are tight for all settings with positive
  chosen probability. Averaging then proves the upper bound
  $(c+eta sum_e h_e)/D$. The last inequality bounds its slope by
  $1/2$, which proves the claim about excess.
]

#pagebreak()
#result[Integer certificate for @dualdesign][
  For $1/2<=eta<=1$ set
  $
    h_1 &= H_"ZZXZZ" - H_U, &
    h_2 &= H_"ZZZXX" - H_V, \
    h_4 &= H_"ZZZZX" - H_"ZZZXX", &
    h_5 &= H_(Z_0) - H_"ZZZZX", \
    c &= H_U-h_2-h_4-h_5, &
    h_3 &= H_V-h_1-c .
  $
  For $1/3<=eta<=1/2$ set
  $
    c &= H_"XXXXX", quad h_2 = H_"XZXXX" - c, \
    h_1 &= H_"ZZXXX" - H_"XZXXX", quad h_3= H_V-h_1-c .
  $
  Take $h_4$ to be the coefficientwise maximum, separately for
  powers $0,...,36$, of
  $
    H_"XZXZX"-H_"XZXXX", quad H_"ZZXZX"-H_"ZZXXX", \
    H_"ZZZZX"-c-h_1-h_2-h_3 .
  $
  Take $h_5=H_U-c-h_2-h_4$. The following is the finite calculation
  of the inequalities, with their implementation in
  #raw("verification/design.py").
]

+ Track the two binary Pauli generators at each one-qubit location
  and four at each two-qubit location. Propagate through the remaining
  gates. A Hadamard exchanges $x,z$. A controlled addition adds the
  control's $x$ to the target's and the target's $z$ to the control's.
  A controlled sign adds each $x$ to the other wire's $z$.
+ Turn flips on measured wires into the conditional $Z$ changes shown
  in the circuit. Record the two error parities on each output pair.
  For a chosen product of signs, count a gate if the product flips
  on at least one of its generators. Count sensitive flags the same
  way. Add two readouts per tested pair in the product.
+ For each of 243 settings sum 32 resulting polynomials by multiplying
  the displayed linear factors. Form the two sets of prices. Subtract
  the left side from the right in each of the 486 setting comparisons
  and check all 37 coefficients. They are nonnegative with zeros
  throughout on the designated rows. The same checks give nonnegativity
  of all prices and of $D-2 sum_e h_e$ in both cases.

Independent checks inject all 278 possible single-location faults
before final readout into a computational-basis simulation, compare
multiple faults and reproduce the complete Bell probability table at
five rational rates by convolution. #box[$square.stroked$]

#pagebreak()
== Retaining the pairs for distillation

For a different use of the output, leave the ten data qubits
unmeasured. Consider many independent runs at $p=1/100$ with ideal
subsequent local gates and classical communication. The dependence
between errors on different links is useful. Let $E_i$ be the
two-bit Bell error on the $i$th link in the stated order and $E$ the
joint word. The conditional entropies in bits are as follows.

#align(center,table(
  columns:(1fr,1fr,1fr,1fr,1fr), align:center,
  table.header([*AB*],[*CD*],[*AC*],[*BD*],[*BC*]),
  [0.57513],[0.43665],[0.38541],[0.29388],[0.23483],
))
#text(size:10pt,fill:gray)[Values of $H(E_i | E_1,...,E_(i-1))$, rounded to the nearest
$10^(-5)$. The first link requires no side information.]

#result[Corollary 10 (a rate under the example noise model)][
  More than 3.074 Bell pairs per three-source input block can be
  distilled asymptotically with fidelity tending to one. The upper
  bound for processing each assignment separately remains three,
  even with ideal copies of the three inputs.
]

#result[Proof][
  Use standard Bell-state hashing \[BDSW\] successively on the five
  links, passing decoded classical information forward. See also
  \[HDM\] for multipartite hashing. On link $i$ of $n$ runs, the
  earlier error strings serve as classical side information.
  With probability tending to one the current string lies in a
  conditional typical set of size at most $2^(n(H_i+epsilon))$
  for the appropriate conditional entropy $H_i$. This follows
  directly from the law of large numbers for the negative conditional
  log probability.

  For clarity, on one link use a uniform random Clifford on $n$ qubits
  and its conjugate at the opposite end. The perfect state is
  invariant, and any fixed nonidentity Pauli difference becomes a
  uniform nonidentity Pauli, ignoring sign. Transitivity follows by
  single-qubit Clifford changes, controlled additions and swaps.
  Measure $s=ceil(n(H_i+2epsilon))$ corresponding pairs in the
  computational basis. Two different error strings have the same
  parity record with probability
  $
       (2^(2n-s)-1)/(2^(2n)-1) <= 2^(-s).
  $
  The count fixes $s$ bit-flip coordinates of the transformed
  Pauli difference. Both endpoints of the link may communicate
  their results.
]

#pagebreak()
A union bound makes the probability of a competing typical string
vanish. The original error string, including the errors affecting
the measured systems, is then recovered with high probability.
Correct the unmeasured pairs and use the full string as side
information for the next link. To bound the overall error, first
analyze each step given true earlier strings and take a union bound
over the first failed step. Each fixed Pauli error pattern gives
a product of Bell states, so the measurements on one link do not
disturb the other links when conditioned on that pattern. The
conditional entropies are below one. Taking $epsilon$ small and
using the chain rule gives the achievable asymptotic rate
$
   sum_i (1-H_i)=5-H(E).
$

The values in the table are obtained from the full distribution
by Fourier inversion on ten binary coordinates. With $p=1/100$
the location probabilities are rational. Interval evaluation gives
$
    1.9259049257 <= H(E) <= 1.9259049262 .
$
Here is a reproducible error bound on the logarithms. Write each
positive reciprocal probability as $2^j x$ with $1<=x<2$.
For $z=(x-1)/(x+1)<=1/3$ evaluate
$
       ln x = 2 sum_(i>=0) z^(2i+1)/(2i+1).
$
Use twelve terms, rounding $z$ and each term including its factor
two down to multiples of $2^(-36)$. The tail is smaller than one
unit. Rounding $z$ costs less than three units by the derivative bound
$9/4$, and the twelve term floors together cost less than twelve units.
Use the resulting enclosure of width sixteen units also for $ln 2$,
then divide and sum with rational weights. The script
#raw("witness.py") performs these operations. This proves the lower
bound of Corollary 10.

If every assignment is processed separately, even across repeated
runs, colour all its first-letter ports on one side and all its
second-letter ports on the other. All $3 n$ inputs are aligned.
Theorem 8 bounds the yield by three per block, allowing classical
coordination and input Pauli errors. #box[$square.stroked$]

These statements compare rates with ideal subsequent processing.
They do not include a fault-tolerant implementation of the hashing
steps. The destructive measurements of the preceding test would be
performed on separate runs.
