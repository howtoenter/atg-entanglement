# Simultaneous entanglement extraction and arithmetic tensor geometry

[中文说明](README.zh-CN.md) · [Papers and sources](paper/README.md) · [Lean checks](formal/README.md) · [Full test report](verification/report.json)

**Three four-qubit cluster states can give five perfect Bell pairs with certainty.** The assignment of qubits to the four laboratories matters. Give them one cluster of each type as in the diagram. Two measurements and local phase corrections give the same five links on every run.

![Three differently assigned clusters yield five independent Bell pairs, on every link except AD](paper/figures/packing.svg)

In the [distillation paper](paper/activation.pdf) the optimal deterministic total is $2m-M$ pairs for $m$ inputs, where $M$ is the largest of the three multiplicities. The receivers can be chosen freely. Processing the three types separately yields at most $m$ pairs even asymptotically. The proof includes a fidelity bound for all separable protocols, including a choice of output graph based on the measurement record.

**What if all three assignments are identical?** The deterministic limit then drops to three. A different protocol produces four perfect pairs on two prescribed links with probability **1/4**. The [12-qubit circuit](circuits/cluster.qasm) uses local gates after preparation, then four measurements. Keep runs of even parity. The two links receive two Bell pairs each. No gate depends on a measurement result.

This probability is optimal if classical messages between the two links are restricted to one fixed direction, including if neither direction is used. The final acceptance test takes place after the quantum outputs have been fixed. Unrestricted interactive LOCC remains open.

These are AI-generated research drafts with reproducible checks, dated 21 December 2026. They have not undergone independent human peer review. Both circuits were checked in ideal simulation. We also evaluated a specified noise model for the five-pair circuit. No hardware data are claimed. The literature comparison is version-specific and no priority claim is made.

## What the papers establish

| Question | Result in the draft | Where to look |
| --- | --- | --- |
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
- [Six Lean files](formal/README.md) cover selected finite statements. The limiting arguments and the use of preprint theorems are written proofs.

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

Can interactive LOCC improve on 1/4 for the small circuit task? The draft bounds the optimum for complete separable instruments between $168/361$ and $7/15$. The lower bound uses a separable instrument whose LOCC implementation is unknown. The five-cycle rate and the best finite overhead for removing arbitrary nonzero weights are also open.
