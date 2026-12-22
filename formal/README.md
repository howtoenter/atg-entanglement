# Formal checks

The files use Lean 4.28.0. They encode selected mathematical statements, including countable sums for stopped histories. The scope of each statement is important for interpreting a successful run.

| File | Main results | Scope |
| --- | --- | --- |
| [DiagonalControl](DiagonalControl.lean) | `increment`, `agree`, `variance`, `stopped`, `absorb` | For accuracy S5, the pointwise control of a diagonal change, summation of stopped energies assuming orthogonal increments, and absorption of the exceptional term. The likelihood and near-product estimates are external. |
| [TiltGeometry](TiltGeometry.lean) | `charge`, `comparison`, `deep` | The pointwise score bounds, cost of violating the geometric constraints and the one-coordinate rule in the arms of the square. |
| [TiltFlow](TiltFlow.lean) | `speaker`, `spectator`, `active_factor`, `idle_factor`, `arm`, `inflation`, `accumulate` | The conditional sums for the positive part of a local martingale in accuracy S8, the two weight inequalities and iteration of the scaled recursion. |
| [TiltEnergy](TiltEnergy.lean) | `diagonal`, `cross`, `kernel`, `energy`, `charge` | On a finite path space, the dichotomy in S8 and the density moments give cross estimates. Normalization, summation and Cauchy–Schwarz give a linear second-moment cost. The density construction remains external. |
| [DeadlineSum](DeadlineSum.lean) | `small`, `fee`, `mass`, `rate` | The geometric costs and rate in S9 given the probability cover and individual estimates. |
| [Spread](Spread.lean) | `mixture`, `alternate`, `split`, `sizes`, `equal_cost`, `budget`, `best_schedule`, `derivative` | The explicit displacements and sharp quadratic allocation for the protocol of accuracy. The square-root differentiation and physical realization remain external. |
| [Stopping](Stopping.lean) | `classify`, `zero_pair`, `upper_region`, `zero_transfer`, `at_prefix`, `obstruction` | Classification when all rows hold and impossibility of stopping in the two curves or the origin in limits. The last result assumes the prefix mean identities as sums over stopped histories. |
| [Deadline](Deadline.lean) | `left_read`, `right_read`, `step`, `steps`, `split_x`, `split_y`, `mass_step`, `lower_fraction` | Positive-coordinate readout comparisons given the mixed-moment and squared Cauchy inequalities, the propagation of error, the two outer splits and a finite mass bound. The semialgebraic estimates and protocol reduction in limits remain external. |
| [FlatBlock](FlatBlock.lean) | `extract`, `expand`, `single` | A flat vector cannot have two nonzero coefficients at an ordered pair of distinct phases with a unique ratio in the stated frequency list. The support and permutation arguments in limits S4 remain external. |
| [PhaseLogic](PhaseLogic.lean) | `mask`, `ordered`, `add`, `selector`, `predicate` | All ternary phase choices, distinct ordered differences and the finite adder and selection identities of limits. This does not verify the whole compiler. |
| [Cycle](Cycle.lean) | `count`, `unique`, `ratio`, `flat`, `rotate`, `invariant`, `center`, `line`, `split`, `vertical`, `tail` | The four allowed count pairs, one-step potential estimates and survival bound in infinite. The reduction to two coordinates, classification of the channel and approximate error bound are external. |
| [Likelihood](Likelihood.lean) | `crossing`, `one_step`, `shrink`, `charge`, `estimate` | The bound in closure Lemma 2 on arbitrary finite trees, given the local step and continuation hypotheses. |
| [FullRank](FullRank.lean) | `jump`, `effect`, `half`, `no_atom` | Scalar comparison, event bound and elimination of a zero atom in closure. The spectral assumptions and weak convergence are external. |
| [Broadcast](Broadcast.lean) | `reverse`, `lower`, `stuck`, `before`, `chain` | Lower bound for adaptive paths, persistent obstruction and ordered chain in rounds. The character representation, physical protocol and symmetry proof are external. |
| [Resultant](Resultant.lean) | `factor`, `no_cross`, `parameter`, `radical`, `angular`, `least_zero` | Crossing and scalar estimates in separation A3–A6. The determinant reduction and integer sign certificate are external. |
| [LocalSplit](LocalSplit.lean) | `seed`, `minors`, `hessian`, `split`, `positive_part`, `barrier`, `others` | Scalar facts for the separately convex bounds in separation and closure. The Gram matrix and quantum-mechanical arguments are external. |
| [Frontier](Frontier.lean) | `order`, `lines`, `interpolate`, `circuits`, `crossing`, `comparisons`, `mix`, `charge` | Ordering, supporting lines, attainability by mixing, and scalar comparisons for the five-T frontier in gap S17–S22. The physical reductions and finite enumerations are external. |
| [Projection](Projection.lean) | `force`, `low`, `high` | Existence of a correction for a consistent sign character in S18 and the two crossed scalar bounds of S21. The stabilizer identification of the invisible subgroup is external. |
| [Comparator](Comparator.lean) | `supersolution`, `symmetric`, `nuclear` | Scalar tests for the eigenvalue and trace norm bounds in gap S21. The operator construction and the input polynomials are external. |
| [FiveT](FiveT.lean) | `rows`, `excess`, `visible`, `siblings`, `tree`, `sharp`, `knee` | Given the five-row list and its sign patterns in gap S4–S5, bounds the contributions from both sides of a logical measurement, proves the scalar adaptive bound and checks the equality constants. The census and circuit reduction are external. |
| [ParityNorm](ParityNorm.lean) | `identity`, `interior`, `quadratic`, `optimize`, `bound` | Parity tensor identity, scalar estimates and optimization used in gap S10 after reducing to the two cases. |
| [StockWeights](StockWeights.lean) | `coefficient`, `aligned`, `zeroEnd`, `infEnd`, `endpoint`, `crossed` | Scalar bound on two choices of permutations for gap S11. The operator reductions precede these estimates. |
| [Triangles](Triangles.lean) | `equalize`, `smooth`, `parameter`, `factor`, `lower`, `compensate`, `vertex` | Four-vertex estimate of gap S12 assuming the two geometric mean bounds and ordered normalization. The correspondence of directed edges with tensor indices is external. |
| [IntegerRank](IntegerRank.lean) | `pair`, `flat`, `cubic`, `rounded` | Finite-simplex argument and the integer improvement to the singular-value estimate in gap S13. |
| [Sweep](Sweep.lean) | `index_product`, `one_free`, `score_strict`, `unique_sweep` | Index arithmetic, complementary choices and a finite ordered sweep. |
| [Allocation](Allocation.lean) | `lower`, `attain`, `deterministic` | The integer allocation problem behind the deterministic fidelity formula, including the construction at equality. |
| [Extraction](Extraction.lean) | `kernel`, `prepend`, `binary_extraction`, `bit_counts`, `pure_binary` | The rational interpolation identity, codebook sizes, composition, resource counts and the binary extraction after supplying the seed from source copies. |
| [Endpoint](Endpoint.lean) | `fourier_block`, `normalization`, `parameters` | A complex Fourier block with orthogonality of the filter rows, output coefficients, the probability calculation and codebook parameters. This imports Extraction. |
| [Probability](Probability.lean) | `success_times_fidelity`, `tensor_converse` | The finite product-Kraus inequality on tensor powers, given column orthogonality and a bound on the diagonal of the sum of the effects. |
| [Activation](Activation.lean) | `local_mass`, `mixed_bound`, `phase` | The two-laboratory contraction on each side, the mixed-assignment converse from the contracted diagonal constraint, and phase cancellation for arbitrary finite groups of assignments over any commutative ring. The record-dependent estimate and summation are `record_bound` and `adaptive_sum`. This imports Probability. |
| [Labels](Labels.lean) | `triple`, `halves`, `tight` | Integer slack, tie and parity arguments in GHZ allocation, after clearing denominators. |
| [Network](Network.lean) | `orthogonal`, `mediator`, `eight`, `bridge`, `shift` | Character sums and algebraic identities for routing, with the stated character assumptions. |
| [Cone](Cone.lean) | `halfspace` | A replacement criterion for additive monoids. The concrete generator sets and finite pair conditions are checked separately by Python. |
| [Prices](Prices.lean) | `sliced`, `shared`, `conditional` | Matrix and shared-label contractions and scalar inequalities for a related eigenvalue grouping argument. |
| [Interpolation](Interpolation.lean) | `separate`, `remove_loss`, `interpolate` | The polynomial interpolation lemma of routing §7.6, including Fourier coefficient recovery and removal of polynomial overhead. It imports Endpoint. The boundary estimates in the physical application are inputs. |
| [Spin](Spin.lean) | `groupedLaw`, `odd`, `overlap`, `auditBound`, `threeBits` | Determinant covariance, vanishing and overlap implications of the spin form, a scalar block bound and the seven parity equations. |
| [Channel](Channel.lean) | `unflipped`, `phase`, `traceBound`, `eigenvalue`, `rigid` | Moment, row-sum, eigenvalue and equality steps of the channel cost bound. The decoder identities, the product form and the Choi–Gram relation remain written arguments or separate tests. |
| [Optimized](Optimized.lean) | `alternatives`, `cover`, `compress`, `resolvent`, `optimum` | Arithmetic of the seven alternatives, the three-subspace bound, the weighted sum and the best source weight. |
| [BridgeMoment](BridgeMoment.lean) | `columns`, `fourier`, `raw`, `normalized`, `summed` | Negative-power column and Fourier bounds, the raw power accounting, normalization and the final record sum for S7. Local operator bounds, interpolation and the singular-value factorization are hypotheses. |
| [BlockDet](BlockDet.lean) | `factor`, `identity` | The two matrix factorizations and the determinant identity of S5d over an arbitrary commutative ring, before taking absolute values. The tensor reduction and Gram inequalities remain written arguments. |
| [Reference](Reference.lean) | `uniform` | Compactness for the weighted comparison of S6, including vanishing success probabilities. With normalized maps and reciprocal integer slack, the eventual bound follows from continuity, support and an inequality on exact hits. |
| [Blocks](Blocks.lean) | `controls`, `combine`, `split`, `sumRecords`, `extend`, `supportLines` | Scalar steps for the special case where the reference is the actual input. The compactness and support dimension bounds are inputs. |
| [Pencils](Pencils.lean) | `collide`, `few`, `regular`, `propagate`, `cover` | Incidence arguments in §S5 after reduction to sets of lines. The reduction from qubit matrices remains a written proof. |
| [SourceLayer](SourceLayer.lean) | `plane`, `projector`, `trace`, `spectral`, `rankBound` | Plane intersection, parity, trace, spectral and rank implications of the channel theorem. The mean-zero and Choi identifications are external. |
| [Adaptive](Adaptive.lean) | `pair`, `assignment`, `mixture`, `ordered`, `weights`, `record`, `aggregate`, `score` | Paired projections, weights and record sum in the single-batch test. The simultaneous matrix reductions, split classification and quantum interpretation are external. |
| [PairTest](PairTest.lean) | `interval`, `productInterval`, `valid`, `unbias`, `accept`, `settings` | Probability range of the product rule and scalar consequences of the verification effect and correlation rank. The tensor product identity and rank estimates remain written proofs. |

The interpretation of coefficient identities as protocols, asymptotic limits, classification of three-copy maps, matrix optimization, comparison of spectra and the general stabilizer theorem are mathematical arguments in the [papers](../paper/README.md). None of these files asserts that an entire manuscript has been formalized.

## Reproduce the checks

Run from the repository root. With [elan](https://github.com/leanprover/elan) on the path, Lean selects the version in [lean-toolchain](lean-toolchain) when run inside `formal/`. You can also give `--lean` an absolute path to a Lean 4.28.0 executable.

```sh
python formal/check.py --std
```

Sweep, Allocation, Labels, Pencils and PhaseLogic need only the standard library. For all 46, use [Mathlib v4.28.0](https://github.com/leanprover-community/mathlib4/tree/8f9d9cff6bd728b17a24e163c9402775d9e6a365) with its dependencies and compiled modules. A full cache works. To fetch just the required modules in a fresh sibling directory, use the following commands in a POSIX shell.

```sh
git clone --depth 1 --branch v4.28.0 https://github.com/leanprover-community/mathlib4.git ../mathlib4
(
  cd ../mathlib4 &&
  lake exe cache get Mathlib.LinearAlgebra.Vandermonde Mathlib.Combinatorics.Pigeonhole \
    Mathlib.Data.Fintype.BigOperators Mathlib.Tactic.Linarith Mathlib.Tactic.Positivity \
    Mathlib.Tactic.FieldSimp Mathlib.Tactic.NormNum Mathlib.Analysis.Complex.Basic \
    Mathlib.RingTheory.RootsOfUnity.Complex Mathlib.Analysis.SpecificLimits.Normed \
    Mathlib.Data.Real.Sqrt Mathlib.Tactic.LinearCombination \
    Mathlib.Data.Finset.Max Mathlib.Tactic.Ring Mathlib.Data.Nat.Find \
    Mathlib.LinearAlgebra.Matrix.Kronecker Mathlib.Topology.Order.Compact \
    Mathlib.Topology.Order.IntermediateValue Mathlib.Topology.Order.Real \
    Mathlib.Topology.Algebra.InfiniteSum.Real \
    Mathlib.Data.Nat.Basic Mathlib.Data.Set.Basic Mathlib.Analysis.SpecificLimits.Basic
)
python formal/check.py --mathlib ../mathlib4
```

The checker uses a temporary output directory and treats warnings as errors. It compiles every file, prints the results of the `#print axioms` commands and fails on `sorryAx`. The named results in the tested build used only `propext`, `Classical.choice` and `Quot.sound`, or a subset of those axioms.
