# Research notes

| Manuscript | Source | Main dependency |
| --- | --- | --- |
| [Converting a pure state by a deadline](accuracy.pdf) | [Typst](accuracy.typ) | Uses the same pair as [the exact conversion](infinite.pdf). S1–S2 give a finite protocol. S3–S5 prove mean-square stability for unit-diagonal filtered GHZ pairs. S6–S9 give a matching converse up to a constant factor. |
| [Pure-state conversion at the boundary of LOCC](limits.pdf) | [Typst](limits.typ) | S1–S3 convert the curves of Aumann and Hart into a finite set of terminal records. S4–S7 realize the test with filtered GHZ states and distinguish two kinds of limits. S8–S9 prove a deadline bound. S10 gives the sparse file layout. |
| [A pure-state conversion with no finite round bound](infinite.pdf) | [Typst](infinite.typ) | Two filtered three-party GHZ vectors. The letter proves a sharp termination law. S1–S2 treat private memory and uniqueness of the separable channel. The logarithmic cost in S3 uses a compact semialgebraic inequality. |
| [Zero-probability outcomes in the closure of LOCC](closure.pdf) | [Typst](closure.typ) | The letter compares source and reference transcript laws for pure-state conversion. A1 treats the limiting channel. A2–A4 give the finite-orbit obstruction, three-qutrit example and constructive decision procedure under commuting actions. |
| [How many broadcasts does a pure-state conversion need?](rounds.pdf) | [Typst](rounds.typ) | The adaptive lower bound, reverse protocol and three-party family use the complete symmetry group and character supports. The claim excluding approximation for a stuck family uses closure Theorem 4. |
| [A separable fidelity beyond the closure of LOCC](separation.pdf) | [Typst](separation.typ) | This builds on gap S9–S12. The proof is self-contained with the [integer sign check](../verification/sep_bound.py) in A4–A6. A7–A8 treat equality and unbounded rounds. |
| [A sharp five-T threshold for distributed stabilizer conversion](gap.pdf) | [Typst](gap.typ) | Four-page letter and technical supplement. S1–S5 give the network-independent bounds. S6–S8 analyze eight input qubits. S9–S12 study unrestricted operations and S13–S15 give the inventory formula and an exact two-source bound for the bridge. S16 specifies the test. S17–S22 give the complete five-T delivery versus fidelity curve for the eight-qubit task. S23 lists checks and related work. |
| [Five sources suffice for four-party Bell routing](blocks.pdf) | [Typst](blocks.typ) | The four-page letter uses the unrestricted theorem below. Sections S1–S6 classify rates with bounded groups. S7 gives a record-dependent test on one 14-qubit batch. S8–S10 cover secret control, optimal homogeneous verification and two routed circuits. |
| [Exact Bell routing on four-party networks](routing.pdf) | [Typst](routing.typ) | Sections 4–6 give finite constructions and two integer certificates. Section 7 gives a separable converse with an elementary Fourier alternative to analytic interpolation. Sections 8–10 treat catalysts, group size and sharp throughput comparisons. |
| [Three hidden bits for a six-qubit test of joint processing](audit.pdf) | [Typst](audit.typ) | The spin form, explicit restricted decoders, and a Choi eigenvalue bound give a sharp intervention cost. Section 6 optimizes interleaved source checks. Sections 7–8 include the assumptions underlying all power predictions. |
| [Optimal Bell-pair distillation from differently assigned cluster states](activation.pdf) | [Typst](activation.typ) and [Section 7](witness.typ) | The yield formula uses a finite phase identity and Cauchy–Schwarz. The separate simplex result uses semidefinite duality, complex interpolation and spectral extension. The experimental section provides a record-dependent bound, a test and an explicit Pauli model. |
| [Simultaneous EPR extraction under LOCC from four-party states](locc.pdf) | [Typst](locc.typ) | The elementary probability converse and the small circuit can be read directly. Other results use semidefinite duality, Grothendieck's inequality, unitary scaling and, for the two spectral points, an extension theorem. |
| [Full-rate extraction from weighted shared indices by exact local maps](extraction.pdf) | [Typst](extraction.typ) | The finite construction and the three-copy obstruction have direct proofs. The shorter spectral explanation uses arithmetic tensor geometry. |
| [A fidelity bound for stabilizer states from arithmetic tensor geometry](main.pdf) | [Typst](main.typ) | This uses recent preprint results. Section 3 specifies the imported spectral input and the changes to the argument. |

All fourteen are AI-generated research drafts, open for independent checking. Each contains its own definitions, version-specific references and a statement of what is machine checked.

See the [claim-by-claim literature comparison](priority.md) and the [Chinese impact assessment](impact.zh-CN.md) for comparisons and a review plan.

## Rebuild

Run these commands from the repository root. The generator for accuracy uses NumPy to replay the quantum protocol. Other SVG figures use standard-library generators. One uses the checked-in [offline study](../verification/snapshots.json). The documents use Libertinus Serif and were built with Typst 0.15.1 via the Python package `typst==0.15.2`.

```sh
python paper/figures.py
python paper/accuracy_figures.py
python paper/limits_figures.py
python paper/infinite_figures.py
python paper/closure_figures.py
python paper/separation_figures.py
python paper/rounds_figures.py
python paper/gap_figures.py
typst compile paper/accuracy.typ paper/accuracy.pdf
typst compile paper/limits.typ paper/limits.pdf
typst compile paper/infinite.typ paper/infinite.pdf
typst compile paper/closure.typ paper/closure.pdf
typst compile paper/rounds.typ paper/rounds.pdf
typst compile paper/separation.typ paper/separation.pdf
typst compile paper/gap.typ paper/gap.pdf
typst compile paper/blocks.typ paper/blocks.pdf
typst compile paper/routing.typ paper/routing.pdf
typst compile paper/audit.typ paper/audit.pdf
typst compile paper/activation.typ paper/activation.pdf
typst compile paper/locc.typ paper/locc.pdf
typst compile paper/extraction.typ paper/extraction.pdf
typst compile paper/main.typ paper/main.pdf
```

An alternative with the Python binding is `python -c "import typst; typst.compile('paper/locc.typ', output='paper/locc.pdf')"`, and likewise for the other manuscripts. Fonts and compiler versions can affect page breaks.
