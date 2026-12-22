# Simultaneous entanglement extraction and arithmetic tensor geometry

[中文说明](README.zh-CN.md) · [Papers and sources](paper/README.md) · [Lean checks](formal/README.md) · [Full test report](verification/report.json)

[Literature comparison](paper/priority.md) · [Experiment guide](circuits/README.md) · [Snapshot study](verification/snapshots.json)

Fourteen AI-generated research manuscripts, updated 22 December 2026. They are open for independent review. The circuit studies combine exact checks, ideal simulation and stated error models. No priority claim has been established.

## How much accuracy can one more broadcast buy?

[Converting a pure state by a deadline](paper/accuracy.pdf) proposes a sharp order of error for one fixed pair of three-party states of local dimension twelve. If every run must deliver by broadcast $r$, the optimal deficit in squared fidelity is $\Theta(2^{-r}/(r+1))$. Equivalently the minimum deadline for deficit $\epsilon$ is $b-\log_2 b+O(1)$ with $b=\log_2(1/\epsilon)$.

The protocol distributes small errors over early exits and finishes the rarest branch exactly. With 17 broadcasts its simulated deficit is $2.293\times10^{-8}$, about **49 times smaller** than returning the state unchanged after 16 consecutive continuations of the [exact protocol](paper/infinite.pdf). This comparison is between two specified protocols. The optimal multiplicative constant remains open.

![Balanced quadratic costs and error reduction for even and odd numbers of pairs](paper/figures/accuracy.svg)

[Exact checks](verification/deadline_exact.py) use the standard library. [Full-vector replay and archive export](deadline.py) require NumPy. The archive layout is in S10.

```sh
python verification/deadline_exact.py --full
python deadline.py --pairs 8 --verify
python deadline.py --pairs 8 --export deadline-17.npz
```

## Can every arbitrarily accurate conversion be approached by one protocol?

[Pure-state conversion at the boundary of LOCC](paper/limits.pdf) proposes a three-party counterexample. The two specified pure states have full local ranks. For every positive error tolerance a finite local protocol works. The paper shows that no single sequence of linked local instruments converges to the required output on this input. A compatible history matters because the next instrument must extend what has already happened.

Even the mean number of broadcasts grows as $\log(1/\epsilon)$ when every run must deliver and squared fidelity is at least $1-\epsilon$. If the deadline grows without bound but more slowly than this logarithm, the optimal probability of still running tends to **9/16**. This is an asymptotic result. The proof gives no practical accuracy threshold.

![A dyadic sequence and the exact probability of following its central path](paper/figures/limits-mass.svg)

The [generator](limits.py) describes the two states via sparse local matrices of dimension 363,588. S4 and S10 explain the file format. The construction is theoretical. The numerical replays with NumPy use smaller instances of the encoding.

```sh
python limits.py --export limits.json.gz
python verification/limit_game.py --full
python verification/limit_net.py --full
python verification/limit_physical.py
```

## Can a fixed pure-state conversion require unbounded communication?

**Yes, in the [12-level GHZ construction](paper/infinite.pdf).** Three parties have one specified pure input and want one fixed pure output, both with full local ranks. The exact protocol finishes almost surely after **three broadcasts on average**. No fixed number suffices. For an exact protocol with stopping time $R$, the best possible tail is $\Pr(R>r)=2^{1-r}$ for every positive integer $r$. Thus after eight broadcasts at least one run in 128 must still be going, and the protocol meets this bound. This counts public broadcasts of arbitrary finite length, including the last label. It does not optimize postselection with no obligation to finish.

![Six phase blocks, a cycle of fair splits and optimal termination probabilities](paper/figures/infinite-cycle.svg)

The two speakers alternate fair binary outcomes until an exit, then one trit specifies the final correction. Four continuations return the input. The unique exact separable channel has Kraus rank twelve. If infidelity $\epsilon$ is allowed on every-run delivery, the minimum worst-case round count has order $\log(1/\epsilon)$.

```sh
python infinite.py --rounds 8
python verification/cycle_exact.py
python infinite.py --verify
python infinite.py --export cycle.npz
```

The last two commands use NumPy. They replay every local branch. The export creates a new file with both state vectors and all instruments needed for a cycle. See [S4](paper/infinite.pdf) for the array layout.

The twelve-level construction and [the channel result](paper/closure.pdf) address the two questions in [Hebenstreit et al., Fig. 1 and Sec. V](https://arxiv.org/abs/1911.00004). For deterministic transformations of full pure states at matching dimensions, the proposed relations are

$\mathrm{LOCC}_{N} \subsetneq_T \mathrm{LOCC} \subsetneq_T \overline{\mathrm{LOCC}} \subsetneq_T \mathrm{SEP}_1 \subsetneq_T \mathrm{SEP}$.

Here $N$ denotes the union over finite round bounds, the bar allows arbitrary approximation, and the subscript 1 requires invertible product Kraus operators. The last strict inclusion was already known. The new claim about the second inclusion uses [LOCC-linked instruments](https://arxiv.org/abs/1210.4583). The three new strictness arguments use different pairs of states.

## What can arbitrarily long local protocols do?

**Zero-probability outcomes.** A separable transformation can need product operators that vanish on the chosen input. [The closure paper](paper/closure.pdf) proposes an answer to the question in [Hebenstreit et al., Sec. V](https://arxiv.org/abs/1911.00004). Suppose a limiting channel of local operations and classical communication (LOCC) maps a pure state to a pure state of full local ranks, with the same input and output dimensions at every site. The entire limiting channel then has a finite Kraus representation by products of invertible local maps. The proof compares the transcript probabilities on the specified input and the maximally mixed input. It allows both the number and size of broadcasts to grow.

**Exact round counts.** [The communication paper](paper/rounds.pdf) constructs transformations between pure states of three parties that require exactly $m$ broadcasts. Each party holds $m$ qutrits. The optimal protocol alternates between A and B, sending one trit each time. Even the best approximation with fewer broadcasts has squared fidelity strictly below one for each fixed $m$.

![Alternating three-party protocol and the labels that force the order](paper/figures/alternating-trits.svg)

```sh
python rounds.py --chain 4
python rounds.py --input examples/ternary-rounds.json
python rounds.py --qutrit
```

The first two return A, B, A, B and A, B, A. The third detects the obstruction in a three-qutrit example. For other inputs the [calculator](rounds.py) needs the full nontrivial character supports of the normalized target effects. Check the source symmetry and normalization assumptions in the paper first. A successful search gives the fewest broadcasts and a schedule. Failure excludes even arbitrarily accurate deterministic approximation under those hypotheses.

**A strict separation at imperfect fidelity.** The [separable-channel paper](paper/separation.pdf) computes the optimum for the eight-qubit task below over complete separable channels. It is $(1+3\sqrt{(7\sqrt{105}-69)/384})/2$, or approximately **0.626444514**. The LOCC supremum is at least 0.598076 and strictly smaller than the separable value, even allowing unbounded communication. The actual margin is unknown. This case reduces local dimension at D, so a different argument is needed.

## Can five T gates help if both endpoints are stabilizer states?

[The five-T letter and proofs](paper/gap.pdf) consider arbitrary distributed pure stabilizer inputs and targets. The baseline permits local Clifford gates, stabilizer ancillas, Pauli measurements and adaptive classical messages. Let $F_0$ be its best deterministic squared fidelity. Even after selecting measurement records, four extra qubits in arbitrary local states cannot beat $F_0$. The qubits may be entangled within a laboratory. Shared magic or additional shared entanglement is excluded.

![Eight input qubits, three requested pairs and the five-T gain as a function of delivery probability](paper/figures/five-gain.svg)

With at most five standard T states, the ratio of conditional fidelity to $F_0$ is at most $(5+3\sqrt{2})/7$. At this gain the delivery probability cannot exceed $(4-\sqrt{2})/8$. A cluster and two stock pairs attain both bounds. The four laboratories seek two AB pairs and one CD pair.

| Budget on this input | Conditional squared fidelity | Delivery probability |
| --- | ---: | ---: |
| Stabilizer processing | 0.500000 | 1 |
| Five T gates, best selected outputs | 0.660189 | 0.323223 at most, attained |
| Five T gates, [recover another quarter](circuits/five_reuse.qasm) | 0.590326 | 0.573223 |
| Five T gates, [select by a further parity](circuits/five_split.qasm) | 0.537469 | 0.893306 |
| Five T gates, [all attempts](circuits/five_all.qasm) | 0.506797 | 1 |
| Continuous rotations, three stages | 0.598076 | 1 |
| Arbitrary local filters | supremum 0.750000 | the exhibited sequence tends to zero |

**The four five-T rows determine the entire optimum for these eight qubits.** Interpolate $(p,pF)$ between neighboring rows and the origin, then divide by the delivery probability $p$. At $p=1$ the exact value is $19(2+\sqrt{2})/128$. The [calculator](five_frontier.py) returns the probabilities for choosing complete circuits before a run. For example, requiring $F\ge 0.60$ permits at most $5(\sqrt{2}-1)/4\approx 51.78\%$ delivery. The threshold for *any* improvement extends to the inventory family in S14, with the first two segments exact in every improvable qubit instance.

Any improvement in this example needs nonstabilizer maps at A, B and D on the same refined record. For **any** pure stabilizer conversion in prime dimension, granting arbitrary operations to only two laboratories gives no improvement. The [ten-wire grid circuit](circuits/five_grid.qasm) uses five phase gates and fourteen nearest-neighbor two-qubit gates, including preparation.

```sh
python stabilizer_gap.py 1 1 1 2 1
python five_frontier.py --acceptance 3/4
python five_frontier.py --fidelity 0.60
python eight.py --design --grid --trials 1800 --attempts 6000 --margin .01
python eight_noise.py --grid --model .0002 .003 .005 --trials 1800 --attempts 6000 --margin .01
```

The last two commands test the **four-qubit** ceiling with a five-T circuit. In this design the first 1,800 ready trials must give at least 1,265 passes. Fewer ready trials within 6,000 attempts give no rejection. The model predicts 91.5% power. The one-percentage-point allowance is illustrative and requires independent justification. See the [experimental protocol](circuits/README.md) for timing, privacy and calibration.

## How many sources have to interact?

[Five sources suffice for four-party Bell routing](paper/blocks.pdf) gives a four-page letter followed by proofs and experimental details. A source is a Fourier cluster, Bell link or shared GHZ label. Each resolved measurement record must factor by laboratory and groups of at most $k$ sources. Gates can still be elementary. Group size counts the inputs combined, even via quantum memory.

![Two Fourier clusters and three Bell links supply five requested pairs](paper/figures/bridge-order.svg)

In the figure, full order means two AB, two CD and one AC link. The [14-qubit circuit](circuits/bridge.qasm) achieves it deterministically. Groups of at most four attain exactly nine orders per ten batches in the reliable limit. This remains true if the grouping can change with the measurement record. With clusters alone, the sharp worst-case ratio at four is 15/16. The [calculator](processing.py) gives the exact reliable rate for every allowed inventory, including coherent GHZ sources. Groups of three and four always give the same rate.

```sh
python processing.py 2 0 0 --stock BD=1 AD=1 BC=1 --target AB=2 CD=2 AC=1 --limit 4
python processing.py 2 0 0 --stock BD=1 AD=1 BC=1 --target AB=2 CD=2 AC=1 --limit 5
python audit.py 14 --adaptive --private --model .0002 .003 .005 --margin .01
python pair_test.py 14 --model .0002 .003 .005 --margin .01
```

The first two commands give 9/10 and 1. The last two compare a common output basis with independent bases per pair. At these logical fault probabilities, with a private controller and an illustrative margin, the first fixed sample size reaching 90% predicted power drops from 276 to 186 trials against varying groups. This is a model calculation. See the [test protocol](circuits/README.md), [archived layouts](verification/bridge_layouts.json) and [limitations](paper/priority.md).

Two more examples reproduce the rate 17/18 for a qutrit inventory with a four-party GHZ state, and a 28-qubit test. With two batches the restricted strategy can deliver nine of ten pairs exactly and pad the last with a product state. Its squared fidelity of 1/2 is optimal even if the grouping changes with the record and mixes sources across batches.

```sh
python processing.py 2 2 1 --limit 3 --dimension 3 --ghz ABCD=1 --target AB=3 CD=2 AC=2 BD=2
python bridge_blocks.py 2 --model .0002 .003 .005 --margin .01 --trials 250
```

## Can the pairs go to the requested clients?

Three different cluster assignments can supply five different links. Moving just one pair may make the order infeasible. For example, asking for two AB and one each of CD, AC and BD still passes all seven bipartition tests and the total-yield bound. Yet with qubits the squared fidelity on $N$ batches is at most $2^{-N/2}$, attained at every even $N$. The same target has limiting fidelity $6/7$ if a finite catalyst can be returned **in its marginal**, with vanishing correlations. Exact product return preserves the exponential bound.

[Exact Bell routing on four-party networks](paper/routing.pdf) gives an answer for independent Fourier clusters of any common dimension, arbitrary initial Bell links and GHZ states on subsets. The 96 inequalities decide deterministic single-batch feasibility whenever at least one cluster is present. With no clusters they still give the rate region, and doubling a zero-loss order suffices. Every product of independent pure stabilizer sources of at most four qubits **per source** reduces to this model.

![Five clusters of three assignments give eight pairs on a prescribed cycle](paper/figures/eight.svg)

```sh
python routing.py 2 2 1 --target AB=2 CD=2 AC=2 BD=2 --qasm my_eight.qasm
python routing_rates.py 1 1 1 --target AB=2 CD=1 AC=1 BD=1
python routing_rates.py 1 1 1 --target AB=2 CD=1 AC=1 BD=1 --catalytic
python routing_rates.py 0 0 0 --stock AC=1 BC=1 --ghz ABD=1 --target AB=1 CD=1 --qasm my_period.qasm
```

The three counts use AB|CD, AC|BD and AD|BC in that order. The first program plans an exact order from clusters and Bell stock. The second computes the best fidelity exponent, a violating price when applicable, and a finite period attaining the bound. The final example gives loss 1/3, with a 23-qubit circuit on three batches. A `Product` slot is filled by two local zeros. The `--qasm` option is for qubits and requires a new filename. In catalytic mode the program describes the exact wrap conversion and the fraction of full blocks in the limiting construction.

### A smaller experiment with arbitrary input

[Three hidden bits for a six-qubit test](paper/audit.pdf) asks whether two laboratories both had to combine their two ports. It gives two designs for untrusted input with trusted interventions and readout. One uses a secret product layer. Its eight unitaries attain a sharp lower bound on the rank of the intervention's Choi state. The other interleaves input checks with a fixed three-setting output test. Theorem 5 optimizes the worst-case pass rate over separable, perfectly accepting input checks in that design.

```sh
python audit.py 6 --optimized --line --circuits line_checks
python audit.py 6 --optimized --model .0002 .003 .005
python audit.py 6 --private --circuits private_variants
```

See the [experiment guide](circuits/README.md) for timing and trust requirements. Passing files to a processor that can read the secret variant would invalidate the private test. In an [offline model](verification/snapshots.json) of eight archived device graphs, the optimized interleaved design increases the number of placements reaching 90% power from 1,359 to 3,595 out of 10,740 valid placements at 500 trials. No measurements on hardware are claimed.

![Comparison of the two interleaved tests on historical device graphs under the specified noise model](paper/figures/input-power.svg)

## The original three-cluster example

**Three four-qubit cluster states can give five perfect Bell pairs with certainty.** The assignment of qubits to the four laboratories matters. Give them one cluster of each type as in the diagram. Two measurements and local phase corrections give the same five links on every run.

![Three differently assigned clusters yield five independent Bell pairs, on every link except AD](paper/figures/packing.svg)

In the [distillation paper](paper/activation.pdf) the optimal deterministic total is $2m-M$ pairs for $m$ inputs, where $M$ is the largest of the three multiplicities. The receivers can be chosen freely. Processing the three types separately yields at most $m$ pairs even asymptotically. The proof includes a fidelity bound for all separable protocols, including a choice of output graph based on the measurement record.

**What if all three assignments are identical?** The deterministic limit then drops to three. A different protocol produces four perfect pairs on two prescribed links with probability **1/4**. The [12-qubit circuit](circuits/cluster.qasm) uses local gates after preparation, then four measurements. Keep runs of even parity. The two links receive two Bell pairs each. No gate depends on a measurement result.

This probability is optimal if classical messages between the two links are restricted to one fixed direction, including if neither direction is used. The final acceptance test takes place after the quantum outputs have been fixed. Unrestricted interactive LOCC remains open.

## What the papers establish

| Question | Result in the draft | Where to look |
| --- | --- | --- |
| Can arbitrarily accurate conversion require changing the protocol? | A fixed full-rank pair separating linked instruments from the closure, with a sharp limiting unfinished fraction. | [Limits, Theorems 1–2](paper/limits.pdf) |
| Can a fixed pure conversion require an unbounded number of broadcasts? | Two filtered GHZ states with minimum expected count three, an exact geometric tail and a unique implementing separable channel. | [Unbounded rounds, Theorems 1–3](paper/infinite.pdf) |
| Can singular records be needed in the limit of local protocols? | They can be eliminated for a deterministic pure conversion to a full target at the same local dimensions. | [Closure, Theorems 1 and 4](paper/closure.pdf) |
| How much interaction can a pure transformation require? | A shortest schedule rule under commuting symmetry actions and examples requiring any prescribed number of broadcasts. | [Rounds, Theorems 1–2](paper/rounds.pdf) |
| Can a local protocol approach the best complete separable fidelity? | A strict gap for a fixed eight-qubit input and three Bell pairs, with an exact separable optimum. | [Separation, Theorem 1](paper/separation.pdf) |
| Can local magic help between pure stabilizer states? | The first advantage needs five local resource qubits and three active laboratories. Five standard T states achieve the sharp gain and optimal probability at that gain. | [Five-T threshold, Theorems 1–2](paper/gap.pdf) |
| What does limiting group size cost? | Five sources always suffice. At four, the sharp worst-case loss is 10% in general and 6.25% with clusters alone. For a 14-qubit example the decay exponent is exact at every output rate, even for varying groups. | [Group size, Theorems 1–5](paper/blocks.pdf) |
| Which links are achievable? | Sharp fidelity exponent and finite attaining schedules. Cuts can overstate throughput by a factor of two. With the best total-yield constraint the worst factor is still 3/2. | [Routing, Theorems 1–3 and 8](paper/routing.pdf) |
| Can one certify joint processing without trusting the input? | A sharp three-bit intervention cost and an optimal input inspection strategy for the stated six-port test. | [Audit, Theorems 1–5](paper/audit.pdf) |
| How many Bell pairs are available in total? | Joint processing gives a finite optimum of $2m-M$. A family of many-party examples approaches twice the separate yield. For fixed scalar exponent $1/2\le\alpha<1$ and prescribed weighted-label values, the three cluster coordinates of the LOCC spectrum fill a tetrahedron. | [Distillation, Theorems 1, 3 and 5](paper/activation.pdf) |
| How much success probability buys two simultaneous entangled links? | For a complex Hadamard source of order $d$, the maximum exact sum rate is $\min(2,1+\gamma)$ in base $d$. The optimal fidelity exponent also has a closed form with limits on messages in each direction. | [LOCC, Theorems 1 and 10–11](paper/locc.pdf) |
| Do all bipartition spectra determine attainable fidelity? | Two inputs with the same spectra on all seven cuts have different optimum fidelities at every block length. A semidefinite optimization computes the exponential base for arbitrary coefficient matrices. | [LOCC, §§4–8](paper/locc.pdf) |
| How much can unrestricted local linear maps extract? | The binary rate in [Eto §7.6](https://hexagonmath.org/pdf/2612.04265v2#page=36) equals two for every nonzero rational parameter. For three cluster tensors the largest product of output dimensions is 16, even over the complex numbers. | [Exact local maps, Theorems 1–2 and 6](paper/extraction.pdf) |
| How well can a coherent sum of networks approximate a stabilizer state? | A sharp fidelity penalty gives a strong converse even when different branches have different bottlenecks. In the five-cycle problem the large-alphabet lower bound improves from 0.4 to about 0.47023. The upper bound approaches 0.49443. | [Stabilizer overlap, Theorems 1, 11 and 12](paper/main.pdf) |

### Compile a deterministic protocol

```sh
python packing.py 1 1 1 --qasm my_five_pairs.qasm
python packing.py 5 3 2 --summary
```

The arguments count the assignments AB|CD, AC|BD and AD|BC. The [example circuit](circuits/five_pairs.qasm) keeps AB, AC, BC, BD and CD. In the second example ten inputs yield fifteen pairs. Read a column as one group processed together.

![Groups of sizes three, three, two, one and one give 5, 5, 3, 1 and 1 Bell pairs](paper/figures/schedule.svg)

### Test the role of joint processing

The [measurement guide](circuits/README.md) includes OpenQASM generation, scoring from a CSV and exact binomial calculations. With a trusted input and readout model, three randomized Pauli settings test whether more than two laboratories need to process different sources together. The relevant pass ceiling is 2/3. The protocol allows arbitrary classical communication and counts every trial.

![Three-setting pass probability in the example Pauli model, crossing two thirds near 1.51 percent error per location](paper/figures/test.svg)

At 1% independent errors per modeled location the predicted pass probability is 76.40%. In a separate use of the output, prior to measurement, the model permits an asymptotic rate above 3.074 Bell pairs per group of three inputs, assuming ideal further distillation. These are theoretical predictions. [Section 7](paper/activation.pdf) gives assumptions, calculations and the proof of optimality for the choice of settings within the stated class.

```sh
python witness.py --noise 1/100
python witness.py --thresholds
python experiment.py --settings three --circuits measurement_files
```

### The role of arithmetic tensor geometry

[Arithmetic tensor geometry, Corollary 4.1](https://github.com/openai/math/tree/main/preprints/Arithmetic-tensor-geometry-December-11-2026) already gives a short spectral route to the algebraic rate with subexponential direct sums. The finite construction removes the auxiliary input and bounds the overhead. For example, $s^3+7s^2+8s$ copies of the binary source suffice for $s^3$ copies of both pairs, for any integer $s\ge 2$. The more general construction erases arbitrary nonzero weights on a product of shared labels over any field with a loss of $O(n^{2/3})$ copies.

The probability of a physical filter is a separate constraint. The LOCC paper computes it for a Fourier construction and proves a matching asymptotic converse. The stabilizer paper uses the boundary-flux result of [arithmetic tensor geometry](https://github.com/openai/math/tree/main/preprints/Arithmetic-tensor-geometry-December-11-2026), extending the argument to overlap and to two simultaneous errors. The five-cycle comparison uses [Diao, Appendix F.5](https://hexagonmath.org/pdf/2612.01744v1).

### Reading the rate diagram

Four labs share $\sum_{x,y} C_{xy}|x,x,y,y\rangle$ with $C=W/d$ for a complex Hadamard matrix $W$. Write $a,b$ for the two log-dimension rates on $AA'$ and $BB'$, and $\gamma$ for the allowed success exponent. Thus success probability may decay as $d^{-n\gamma+o(n)}$. With budgets $c_A,c_B$ on incoming symbols per copy, the exact-output region consists of nonnegative rates satisfying

$$
a,b\le 1,\qquad a+b\le 1+\gamma,\qquad a\le c_A+\gamma,\qquad b\le c_B+\gamma .
$$

![Feasible regions for unrestricted, one-way and absent communication between links at success exponent 0.4](paper/figures/communication.svg)

At $\gamma=0.4$ the red point $(0.8,0.6)$ is attainable with unrestricted communication. Removing all messages into the first link forces $a\le 0.4$. The rate convention permits sublinear losses in the output log-dimensions. Attaining a rate of one on both links does not assert a nonzero probability of producing both *full dimensions* on a finite block.

## Reproduce the results

Use Python 3.10 or later from the repository root. The main suite uses only the standard library. The full command recomputes the report and exits with an error on mismatch.

```sh
python verification/run.py
python verification/run.py --full --reference
python verification/activation.py
python verification/circuit.py
python verification/cluster.py
```

- The [deterministic circuit test](verification/activation.py) checks all 4,096 basis coordinates after classical correction. Four records each have probability 1/4 and each supplies five pairs. It also checks the phase identity in 140,683 cases, including composite alphabets, and tests the scheduler on 15,625 triples.
- For the **identically assigned** inputs the [circuit check](verification/circuit.py) simulates the supplied OpenQASM gates using exact eighth-root arithmetic, checks the locality after the barrier and inspects all 4,096 basis coordinates. The [direct calculation](verification/cluster.py) checks all 16 records. Each of the eight accepted records has probability 1/32.
- For a second implementation, install `qiskit[qasm3-import]==2.6.3` and run `python verification/qiskit_check.py` and `python verification/qiskit_five.py`. The former compares the statevector with the exact calculation. The latter simulates each measurement outcome and the conditional gates for all seven nonempty group types in the compiler.
- The [witness tests](verification/noise.py) check 625 local partitions, 278 single faults, 192 compound examples, five complete error distributions, 2,108 binomial tails and the measurement scorer. The [setting certificate](verification/design.py) checks 486 polynomial inequalities in integers.
- The [algebraic check](verification/exact.py) contracts small maps and exhausts the 966 partitions used in the three-copy obstruction. The [communication check](verification/budgets.py) compares the formula to independent discrete optimization on 57,967 inputs.
- The [geometry tests](verification/geometry.py) include 33,864 cut-rank comparisons, explicit Pauli projectors and finite sweeps. Some planar geometry checks use floating point. Exact checks and numerical comparisons are identified in the code.
- The [integer generator check](verification/routing_pairs.py) tests 32,233 opposite pairs. A [second computation](verification/routing_cone.py) uses 12,901 simplicial cones. The [price check](verification/routing_prices.py) generates the 96 constraints and checks the exceptional reader and repair cases.
- The [routing simulator](verification/routing_exact.py) checks 3,492 nonzero records across 267 template vectors and 13,133 more in 93 tests involving expanded inputs and padding. The [source-check test](verification/optimal_audit.py) enumerates all 64 stabilizer labels and checks the seven adverse directions.
- Optional numerical checks use Qiskit 2.6.3 with the QASM importer and SciPy 1.18.1. Run `python verification/qiskit_routing.py`, `python verification/qiskit_audit.py` and `python verification/scipy_routing.py`. The last script compares 4,400 independently formulated linear programs against the rational results.
- The [group-size calculation](verification/processing_check.py) checks 323 physical columns and the finite obstruction lists. Run [Normaliz](verification/normaliz_check.py) independently from the starting inequalities. The [price checks](verification/price_tests.py) reduce two finite lists to their analytic cases. See the [bridge estimates](verification/bridge_moment.py), [one-branch examples](verification/adaptive_bridge.py) and [measurement checks](verification/pair_measurements.py). Run `python verification/qiskit_grid.py` for both grids and `python verification/qiskit_blocks.py` for the joint test.
- [Two exact enumerations](paper/gap.pdf) compare stabilizer codes and rays on five resource qubits. [Pauli enumeration](verification/magic.py) is in the main suite. Run `python verification/five_basis.py` with NumPy to recompute the 31,990,464 cases in the graph eigenbasis. [Inventory and readout checks](verification/gap.py) include 32,768 order vectors and 1,728 basis and word combinations. Also run `python verification/eight_density.py` and `python verification/qiskit_eight.py` for forward noise and state-vector comparisons.
- The [five-T frontier](verification/five_optimum.py) uses a physical lift census, a recovery recursion and first-sign comparisons. The main suite recomputes the census, checks the support lines using the [stored recovery and comparison results](verification/five_bounds.json), and checks 368 circuit records in [exact arithmetic](verification/five_exact.py). **Run `python verification/five_optimum.py` with NumPy to recompute both large integer bounds.** Run `python verification/qiskit_all.py` for the three new circuits.
- The optional [numerical audit](verification/five_audit.py) imports no proof routines. Run `python verification/five_audit.py` with NumPy. It reconstructs the 150 recovery bounds from the listed inputs, generates 36,720 affine stabilizer rays on four qubits and checks both coherent Gram tests on all 1,080 directions without orbit reduction. Use one BLAS thread for small matrix products if available.
- [Classical splits](verification/limit_game.py) check 13,824 dyadic steps at 32 scales. [Encoding tests](verification/limit_net.py) exercise 210 accepted and 210 rejected records, then check 695,124 entries across three phase corrections. The optional [physical replay](verification/limit_physical.py) tests small instances with NumPy, using complete vectors for dimension 106 and inner products for dimension 319.
- [The 12-level protocol](verification/cycle_exact.py) checks all 64 label assignments in fifth-root arithmetic, all 20,736 joint effect entries, a nonzero twelve-dimensional minor and the first 256 tail terms. Run `python infinite.py --verify` separately for full-vector replay.
- [Likelihood checks](verification/likelihood.py) use rational weights on 48 successive filters and a variant with null records. [Round tests](verification/rounds_exact.py) compare subgroup enumeration on 20,544 families and propagate the full four-triple circuit over 81 transcripts.
- The [separable sign proof](verification/sep_bound.py) is a **separate required computation for the noncommuting upper bound**. Run `python verification/sep_bound.py --cc clang` with NumPy and a C11 compiler supporting signed 128-bit integers. This recomputes both determinant expansions and the integer interval check on 36 orders of spectra and 45 noncorner angular terms. The standard-library suite verifies the [primitive expansions](verification/sep_polynomial.py), [minors and qutrit example](verification/sep_split.py).
- A [numerical check of the separable derivation](verification/sep_audit.py) uses full state vectors and complex rotations of both equality cases. Run `python verification/sep_audit.py` with NumPy. The sign checker separately cross-checks its compiled routines on signed test inputs using Python integers.
- [46 Lean files](formal/README.md) cover selected mathematical statements, including polynomial interpolation. See the file-level descriptions for the many parts that remain written proofs.

## Calculators

```sh
python tradeoff.py --deterministic 2 3 2 2 --incoming 0 0
python tradeoff.py --rates 4/5 3/5 --success-exponent 2/5 --incoming 1/10 1/5
python locc_bound.py --check examples/phase.cert.json
python extraction.py --demo
python extraction.py --budget 10000 100
python atg_bound.py --graph examples/pentagon.json
```

**Communication.** The first command gives optimal deterministic squared fidelity 1/4. For this target the circuit instead produces exact output on 1/4 of runs. In the second command, the best asymptotic fidelity exponent is 3/10. Exact output would require a success exponent of at least 7/10.

**Matrix certificates.** With NumPy, run `python locc_bound.py --matrix examples/phase.json --save trial.json`, then `python locc_bound.py --check trial.json`. A JSON matrix may contain rational numbers, fraction strings and pairs of real and imaginary parts. A numerical search proposes witnesses. Rational primal and dual checks validate bounds on $w$ for the normalized input. At full dimensions the optimal deterministic fidelity lies between $(\pi/4)w^n$ and $w^n$. The search can yield a wide interval. The certificate embeds the matrix, which should be compared with the intended input.

**Exact restriction.** The [example maps](examples/cz-maps.json) illustrate one assisted step. The budget calculator counts how many source copies suffice to supply the initial shared register and refill it between steps.

**Network overlap.** The [pentagon example](examples/pentagon.json) has five branches. Each repeats its fixed matching twelve times. The target consists of twelve qubit five-cycle states. The squared fidelity bound is about 0.00554545. The planar calculator returns binary64 estimates.

## Open questions

Does arbitrary approximation imply a composable infinite-round protocol for every full pure-state conversion? What are the smallest local dimensions permitting the [unbounded-round phenomenon](paper/infinite.pdf)? What is the exact deterministic LOCC fidelity for the [eight-qubit task](paper/separation.pdf)?

Can one resolve all single-batch orders without clusters? How large can the deterministic five-T advantage be across all pure stabilizer conversions? The eight-port instance is solved in [S17–S22](paper/gap.pdf). For groups of three or four, what is the sharp bridge overlap for an odd number of batches at nonsquare dimension above the reliable rate? For groups of two, [S15](paper/gap.pdf) gives the exact value at every dimension. Do the other prices give optimal decay exponents for varying groups? Can the six-port test be realized with independently controlled timing and characterized imperfections? See the [scope assessment](paper/priority.md).

Can interactive LOCC improve on 1/4 for the small circuit task? The draft bounds the optimum for complete separable instruments between $168/361$ and $7/15$. The lower bound uses a separable instrument whose LOCC implementation is unknown. The five-cycle rate and the best finite overhead for removing arbitrary nonzero weights are also open.
