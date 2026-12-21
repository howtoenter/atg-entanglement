# Simultaneous entanglement extraction and arithmetic tensor geometry

[中文说明](README.zh-CN.md) · [Papers and sources](paper/README.md) · [Lean checks](formal/README.md) · [Full test report](verification/report.json)

**Can four separate laboratories turn three four-qubit cluster states into four perfect Bell pairs?** In the ideal model they can, with probability **1/4**. The [12-qubit circuit](circuits/cluster.qasm) uses local gates after preparation, then four measurements. Keep runs of even parity. The two links receive two Bell pairs each. No gate depends on a measurement result.

This probability is optimal if classical messages between the two links are restricted to one fixed direction, including if neither direction is used. The final acceptance test takes place after the quantum outputs have been fixed. Unrestricted interactive LOCC remains open.

These are AI-generated research drafts with reproducible checks, dated 21 December 2026. They have not undergone independent human peer review. The circuit has been checked in ideal simulation only. The literature comparison is version-specific and no priority claim is made.

## What the papers establish

| Question | Result in the draft | Where to look |
| --- | --- | --- |
| How much success probability buys two simultaneous entangled links? | For a complex Hadamard source of order $d$, the maximum exact sum rate is $\min(2,1+\gamma)$ in base $d$. The optimal fidelity exponent also has a closed form with limits on messages in each direction. | [LOCC, Theorems 1 and 10–11](paper/locc.pdf) |
| Do all bipartition spectra determine attainable fidelity? | Two inputs with the same spectra on all seven cuts have different optimum fidelities at every block length. A semidefinite optimization computes the exponential base for arbitrary coefficient matrices. | [LOCC, §§4–8](paper/locc.pdf) |
| How much can unrestricted local linear maps extract? | The binary rate in [Eto §7.6](https://hexagonmath.org/pdf/2612.04265v2#page=36) equals two for every nonzero rational parameter. For three cluster tensors the largest product of output dimensions is 16, even over the complex numbers. | [Exact local maps, Theorems 1–2 and 6](paper/extraction.pdf) |
| How well can a coherent sum of networks approximate a stabilizer state? | A sharp fidelity penalty gives a strong converse even when different branches have different bottlenecks. In the five-cycle problem the large-alphabet lower bound improves from 0.4 to about 0.47023. The upper bound approaches 0.49443. | [Stabilizer overlap, Theorems 1, 11 and 12](paper/main.pdf) |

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
python verification/circuit.py
python verification/cluster.py
```

- The [circuit check](verification/circuit.py) simulates the supplied OpenQASM gates using exact eighth-root arithmetic, checks the locality after the barrier and inspects all 4,096 basis coordinates. The [direct calculation](verification/cluster.py) checks all 16 records. Each of the eight accepted records has probability 1/32.
- For a second implementation, install `qiskit[qasm3-import]==2.6.3` and run `python verification/qiskit_check.py`. This compares Qiskit's simulated statevector to the integer calculation and checks the accepted outputs.
- The [algebraic check](verification/exact.py) contracts small maps and exhausts the 966 partitions used in the three-copy obstruction. The [communication check](verification/budgets.py) compares the formula to independent discrete optimization on 57,967 inputs.
- The [geometry tests](verification/geometry.py) include 33,864 cut-rank comparisons, explicit Pauli projectors and finite sweeps. Some planar geometry checks use floating point. Exact checks and numerical comparisons are identified in the code.
- [Five Lean files](formal/README.md) cover selected finite statements. The limiting arguments and the use of preprint theorems are written proofs.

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
