# Formal checks

The files use Lean 4.28.0. They encode selected finite mathematical statements. The scope of each statement is important for interpreting a successful run.

| File | Main results | Scope |
| --- | --- | --- |
| [Sweep](Sweep.lean) | `index_product`, `one_free`, `score_strict`, `unique_sweep` | Index arithmetic, complementary choices and a finite ordered sweep. |
| [Allocation](Allocation.lean) | `lower`, `attain`, `deterministic` | The integer allocation problem behind the deterministic fidelity formula, including the construction at equality. |
| [Extraction](Extraction.lean) | `kernel`, `prepend`, `binary_extraction`, `bit_counts`, `pure_binary` | The rational interpolation identity, codebook sizes, composition, resource counts and the binary extraction after supplying the seed from source copies. |
| [Endpoint](Endpoint.lean) | `fourier_block`, `normalization`, `parameters` | A complex Fourier block with orthogonality of the filter rows, output coefficients, the probability calculation and codebook parameters. This imports Extraction. |
| [Probability](Probability.lean) | `success_times_fidelity`, `tensor_converse` | The finite product-Kraus inequality on tensor powers, given column orthogonality and a bound on the diagonal of the sum of the effects. |
| [Activation](Activation.lean) | `local_mass`, `mixed_bound`, `phase` | The two-laboratory contraction on each side, the mixed-assignment converse from the contracted diagonal constraint, and phase cancellation for arbitrary finite groups of assignments over any commutative ring. The record-dependent estimate and summation are `record_bound` and `adaptive_sum`. This imports Probability. |

The interpretation of coefficient identities as protocols, asymptotic limits, classification of three-copy maps, matrix optimization, comparison of spectra and the general stabilizer theorem are mathematical arguments in the [papers](../paper/README.md). None of these files asserts that an entire manuscript has been formalized.

## Reproduce the checks

Run from the repository root. With [elan](https://github.com/leanprover/elan) on the path, Lean selects the version in [lean-toolchain](lean-toolchain) when run inside `formal/`. You can also give `--lean` an absolute path to a Lean 4.28.0 executable.

```sh
python formal/check.py --std
```

The first two files need only the standard library. For all six, use [Mathlib v4.28.0](https://github.com/leanprover-community/mathlib4/tree/8f9d9cff6bd728b17a24e163c9402775d9e6a365) with its dependencies and compiled modules. A full cache works. To fetch just the required modules in a fresh sibling directory, use the following commands in a POSIX shell.

```sh
git clone --depth 1 --branch v4.28.0 https://github.com/leanprover-community/mathlib4.git ../mathlib4
(
  cd ../mathlib4 &&
  lake exe cache get Mathlib.LinearAlgebra.Vandermonde Mathlib.Combinatorics.Pigeonhole \
    Mathlib.Data.Fintype.BigOperators Mathlib.Tactic.Linarith Mathlib.Tactic.Positivity \
    Mathlib.Tactic.FieldSimp Mathlib.Tactic.NormNum Mathlib.Analysis.Complex.Basic \
    Mathlib.RingTheory.RootsOfUnity.Complex
)
python formal/check.py --mathlib ../mathlib4
```

The checker uses a temporary output directory and treats warnings as errors. It compiles every file, prints the results of the `#print axioms` commands and fails on `sorryAx`. The named results in the tested build used only `propext`, `Classical.choice` and `Quot.sound`, or a subset of those axioms.
