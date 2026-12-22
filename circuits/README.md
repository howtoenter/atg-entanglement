# Circuits and experimental assumptions

Start with a design that matches what can actually be trusted. The measurement versions consume the outputs. All commands run from the repository root. Every destination for generated files must be new.

| Intended question | Inputs and assumptions | Circuit | Study |
| --- | --- | --- | --- |
| Can a stabilizer task benefit from five T states? | Eight data qubits with trusted handoff, verified locality, independent settings and a fixed sampling rule | [Ten-wire grid](five_grid.qasm) | [Five-T threshold](../paper/gap.pdf), §§S6, S16 |
| Did both B and C need joint operations on their ports? | Six delivered qubits in an arbitrary state, with a trusted verifier and no additional quantum side information | [Ring](ring.qasm) or [line](line.qasm) | [Six-port paper](../paper/audit.pdf), §§1–6 |
| Were four-source groups enough if each record could use a different partition? | Fourteen ports, private control or trusted source and fresh independent settings | [Bridge](bridge.qasm) | [Group size](../paper/blocks.pdf), §§S7–S10 |
| Was processing in fixed groups of at most four sources enough? | Five independent clusters, trusted preparations or randomly interleaved input checks | [Eight pairs](eight_pairs.qasm) | [Routing](../paper/routing.pdf), §9 |
| Did more than two laboratories mix their sources? | Three different cluster assignments with a trusted preparation or input checks | [Five pairs](five_pairs.qasm) | [Distillation](../paper/activation.pdf), §7 |
| Can three identical assignments supply four pairs exactly on some records? | Three identically assigned clusters | [Postselected](cluster.qasm) | [LOCC](../paper/locc.pdf) |

The first row has both heralded and all-attempt variants. The final row uses postselection. The other four count every scheduled trial, including loss and failure. In all designs the processor must lock its output, port assignment and classical frame before the verifier chooses the output basis. A static circuit file does not enforce timing, trusted measurements, isolation or secrecy. A compiler with the entire circuit in view might change the common prefix or reveal later choices.

## Eight input ports and a magic budget

Read [the four-page letter and S16](../paper/gap.pdf) for the state definitions and sampling proof. The data wires at A, B, C, D are 0–1, 2–3, 4 and 5–7 respectively. All helper wires are local and start in zero. The first barrier marks handoff. Count both T and inverse T as one. Gate counts include preparation and exclude the verifier.

| Processor | Wires | Two-qubit gates | Ready event | Ideal conditional pass probability |
| --- | ---: | ---: | --- | ---: |
| [Five T gates on a grid](five_grid.qasm) | 10 | 14 | `f[3] = 0` | 0.773459 |
| [Five T with a second acceptance rule](five_reuse.qasm) | 10 | 14 | `f[5] = 0` | 0.726884 |
| [Five T with another parity check](five_split.qasm) | 11 | up to 14 | `f[7] = 0` | 0.691646 |
| [Five T with deterministic delivery](five_all.qasm) | 11 | up to 13 | Every attempt | 0.671198 |
| [Explicit injection of five states](five_t.qasm) | 13 | 16 | `f[5] = 0` | 0.773459 |
| [Heralded rotations](herald.qasm) | 12 | 19 | `f[5] = 0` | 0.795082 |
| [Deterministic rotations](eight.qasm) | 11 | 17 | Every attempt | 0.732051 |

![Ten active grid sites, including helpers 8 and 9](../paper/figures/five-grid.svg)

The three additional five-T files and the grid circuit are the four nonzero vertices of the optimal $(p,pF)$ boundary in S17–S22. Their placements appear as comments in the files. Branch flags that are never written keep their initial zero value. In the split circuit the extra parity uses a previously measured helper. The first barrier in each file ends the source preparation, which uses seven two-qubit gates in the ten-wire versions and five in the eleven-wire versions.

Run `python five_frontier.py --acceptance 3/4` or `python five_frontier.py --fidelity .60` to obtain the weights of two adjacent vertices, or a single vertex at a corner. Probabilities refer to choices **before** attempting delivery. Add `--draw` for one offline choice using fair bits. A declined attempt still counts in the denominator. The calculator assumes ideal gates. The three new circuits have exact branch and numerical state-vector checks. The noise simulations below refer only to the four original processors.

### Choose the claim and sampling rule

The default null allows four arbitrary additional local qubits, with arbitrary entanglement inside a laboratory, and otherwise local stabilizer processing with classical communication. The same pass ceiling of 2/3 applies if only two laboratories have access to operations beyond that class. The eight-port result also rules out a protocol in which at least one of A, B and D is stabilizer on every fine record, even if the choice depends on that record.

Use `--ceiling five-t` for a different null, allowing up to five standard T states. The ceiling before the margin is about 0.773459 for ready trials and 0.671198 when counting every attempt. The grid and explicit-injection processors attain the former and the deterministic five-T processor attains the latter in the ideal model. A valid test of their own null rejects these processors with probability at most the significance level. The rotation circuits have a different budget.

- Predeclare the ceiling, one-sided significance level of 1%, error allowance and number of trials. A heralded test also fixes an attempt cap. Take the first required ready trials. If the cap is reached first, return no rejection. The guarantee is unconditional, including incomplete runs. Do not condition on acquiring enough trials.
- Use independent fresh quantum inputs. Enforce isolation of the laboratories after handoff, including classical control and hidden ancillas. No other quantum access or retained entanglement or magic between trials is allowed. For an arbitrary source on the specified eight ports, apply the secret Pauli layer `eight.secret_layer(key)` with a fresh uniform eight-bit key before processing. Keep the control confidential. A trusted source prepared exactly as specified can omit the layer.
- Commit the flags, output identities, state and Pauli frame before drawing verifier choices. Independently choose X, Y or Z uniformly for each pair (0,2), (1,3), (4,5). Check equal signs for X and Z and opposite signs for Y. Draw an independent uniform integer from 0 to 3. For 0, 1, 2, 3 missed checks, pass if this integer is below 4, 0, 2, 1 respectively. The pass probability is $(1+2F)/3$. The verifier needs trusted local readout.
- Justify the allowance as an upper bound on any conditional pass inflation, given the earlier history and readiness. Calibration averaged over all attempts may fail to do this. Reserve independent calibration data, record every flag and log all attempts in order. A readiness announcement followed by any loss scores zero. The illustrative 0.01 below has no experimental certification.

### Reproduction and records

```sh
python eight.py --design --grid --attempts 6000 --trials 1800 --margin .01
python eight_noise.py --grid --attempts 6000 --trials 1800 --margin .01 --model .0002 .003 .005
python eight.py --design --five-t --attempts 1100 --trials 300 --margin .01
python eight_noise.py --attempts 2000 --trials 900 --margin .01 --model .0002 .003 .005
python eight.py --design --trials 1200 --margin .01 --ceiling five-t
python eight_noise.py --model .0002 .003 .005 --trials 1200 --margin .01 --ceiling five-t
python eight_noise.py --model .0001 .001 .002 --trials 2600 --margin .01 --ceiling five-t
python eight.py --sample offline.qasm --grid
```

The first design requires 1,265 passes and gives predicted power 0.91519 with the indicated noise. The third command uses ideal gates and needs 223 passes. The fourth gives the rotation example with power 0.92267. The sample in the last command includes private choices for offline checks. **Never give that complete sample to the processor under test.**

Commands five to seven compare **deterministic rotations with the five-T null**. With all 1,200 attempts counted, 856 passes suffice at 1% significance and margin 0.01. Power is 0.93197 for ideal rotations and 0.04338 under the first noise profile. With 2,600 attempts and the second, lower noise profile, the threshold is 1,827 and power is 0.93118. Under the first profile those same 2,600 attempts give power 0.08643. This sensitivity matters when deciding whether to run the test.

For a heralded log use `python eight.py --records attempts.csv --attempts 6000 --trials 1800 --margin .01` with the predeclared cap, count, allowance and null. Use neither `--grid` nor `--five-t` when scoring. The file uses six corrected bits in order q5 through q0. The following is a format example with a pre-readiness skip, a measurement and a post-readiness loss.

```csv
setting,record,coin
,skip,
ZZZ,000000,0
XYZ,lost,3
```

Stop logging for the test at the required count or cap, whichever comes first. For an all-attempt test omit `--attempts`, preassign fresh independent verifier choices after each commitment or failure, and enter failures as `lost`. Archive raw records separately from the scoring file. The software cannot verify a causal order or authenticate calibration.

![Modeled power at 2,000 attempts against the four-qubit ceiling](../paper/figures/five-power.svg)

The model includes independent, uniform nonidentity Pauli faults per gate, independent readout flips including feed-forward, and the private pulse layer averaged over all 256 masks by default. Use `--trusted` only for the trusted-source calculation without that layer. These numbers omit delays, coherent errors, leakage, crosstalk, extra routing and compilation. See [reverse propagation](../eight_noise.py), [forward density matrices](../verification/eight_density.py) and [Qiskit state-vector checks](../verification/qiskit_eight.py). There were no hardware runs.

## Six ports, arbitrary source

![Ring preparation, two local gates and two Bell outputs](../paper/figures/audit-ring.svg)

In logical order the qubits are A, B, b, c, C, D. A and D have one each, B and C have two each. The null permits at most one of B and C to apply a joint operation to its two ports on each refined branch. Arbitrary classical communication is allowed. A separated site can adaptively keep either output port. The test uses no assumption of independent preparation within the delivered six qubits. It excludes unlisted shared quantum systems, including side information retained by the source and accessible to the processor.

### Interleave input and output checks

The **optimized** design avoids a private quantum intervention. The source must relinquish all six qubits *before* the independent random decision to inspect or process them. The processor may know it has been invoked. The input inspection is destructive. Its results are never used for selecting output trials.

```sh
python audit.py 6 --optimized --circuits ring_checks
python audit.py 6 --optimized --line --circuits line_checks
python audit.py 6 --optimized --model .0002 .003 .005
python audit.py 6 --optimized --trials 500 --records trials.csv
```

1. Predeclare a design and trial count. For each trial independently draw a source check with probability 7/15. Otherwise process the state and then draw the measurement axis uniformly from X, Y, Z.
2. Conditional on a source check, draw one of S01 to S12. Give S03 and S04 two tickets each, and every other input setting one ticket, out of fourteen. Equivalently the marginal weights are six for S03 and S04, three for every other input setting and sixteen per output axis, out of ninety. Keep the output basis concealed through the locking step.
3. Measure the indicated bases. Enter all six bits, including flags. Use the setting ID printed in each file. The tool handles the sign of each parity and the output frame. A lost trial has its assigned setting and the word `lost`. Draw the setting even if a trial fails early.
4. Under the stated ideal assumptions the worst-case pass probability is below 0.889814. With 500 trials, at least 462 passes give a one-sided false-positive bound of 1%. This benchmark has 12 input settings and three output settings.

The simpler interleaved design drops `--optimized`. Choose L and R with probability 2/7 each, X, Y and Z with probability 1/7 each. This has ceiling 0.916317 and needs at least 473 passes in 500 trials. The same five-setting option is available for 12 or 20 wires through `audit.py 12` or `audit.py 20`, with the different null models and ceilings in Table 3 of the six-port paper.

### A trusted private layer

```sh
python audit.py 6 --private --circuits private_checks
python audit.py 6 --private --margin .0025 --trials 64 --records private.csv
```

A controller independent of the processor and the source secretly draws a fresh uniform integer in 0–7 on every trial. Apply the corresponding product Pauli between delivery and processing. The processor cannot know the integer through the filename, pulse schedule, timing, register labels or other side information. The delivered quantum state after randomization can be measured by the processor. After locking outputs, independently choose X, Y or Z with equal probability. The 24 files are **reference variants for simulation and separated control**. Submitting them as named jobs to the processor does not implement the secrecy requirement. Never reuse a key across trials or include it in the processor's record.

The ideal ceiling is 2/3. A declared additive allowance of 0.0025, if justified on each trial, gives a 52-of-64 threshold at 1%. An allowance of 0.01 gives 53-of-64. The allowance must cover deviations affecting the null, including possible information leakage. The program cannot estimate it from the experiment.

### Records and readout

Use a CSV with the exact header `setting,record`. A record is a bit string with the highest numbered output bit first. Keep leading zeros. In the six-wire case, a string is thus ordered D, C, c, b, B, A. Use the single axis letter on output trials and no key field. The fixed-sample calculations assume a conditional null bound on every trial given its history. They do not permit choosing the sample size or the analysis after seeing scores.

For the optional bit-flip averaging in the offline study, draw six independent fresh fair bits. In Python, `audit.qasm(6, setting, key=None, line=False, read_mask=mask)` inserts the corresponding X gates just before terminal measurement. Pass the secret variant only on private trials. XOR the measured word with the same mask **before** writing it to the CSV, retaining six bits. Never apply the mask twice. The default CLI export has no mask. The snapshot comparison assumes bit-flip averaging, single-pulse Hadamards with virtual Z rotations, ideal initial zeros and independent gate faults. It omits idle and correlated errors. See [§8](../paper/audit.pdf) for all assumptions.

### Reproduce the offline comparison

The optional calculation reads a fixed public wheel as an archive. It neither installs the package nor connects to a device. The [report](../verification/snapshots.json) includes the digest, all denominators, best physical-qubit orderings and design thresholds. The second program independently propagates individual faults on the selected layouts.

```sh
python -m pip download --only-binary=:all: --no-deps qiskit-ibm-runtime==0.53.0
python verification/snapshots.py qiskit_ibm_runtime-0.53.0-py3-none-any.whl --reference
python verification/snapshot_check.py qiskit_ibm_runtime-0.53.0-py3-none-any.whl
```

The wheel is available directly from [PyPI](https://pypi.org/project/qiskit-ibm-runtime/0.53.0/). These [backend snapshots](https://quantum.cloud.ibm.com/docs/en/api/qiskit-ibm-runtime/fake-provider) are historical parameters. No trials on the physical devices are reported.

## Fourteen ports, five sources

The [bridge](bridge.qasm) converts two P clusters and stock BD, AD and BC into two AB pairs, two CD pairs and one AC pair. Qubits 0–2, 3–6, 7–9 and 10–13 belong to A, B, C and D in delivery order. The [letter](../paper/blocks.pdf) explains the filters and score in §§S7–S10. In the first protocol each trial is one batch. For a joint trial, use the separate procedure below. Keep quantum memories from carrying inputs into later trials.

```sh
python processing.py 2 0 0 --stock BD=1 AD=1 BC=1 --target AB=2 CD=2 AC=1 --limit 5 --qasm bridge_check.qasm
python audit.py 14 --private --model .0002 .003 .005 --margin .01
python pair_test.py 14 --model .0002 .003 .005 --margin .01
python pair_test.py 14 --sample diagnostic.qasm --grid 4x4
```

The first command emits the deterministic preparation and processing example. The middle commands compare logical, unrouted error models. The last command writes one offline example. Choose `5x3` for the second grid or omit `--grid` for the logical circuit. Never publish a run's control files or submit the complete private circuit to the processor under test.

### Choose the null before taking data

Both 14-wire command lines default to a partition that can depend on the complete measurement record. The restricted processor has product maps by laboratory and by groups of at most four designated sources. Classical coordination, variable output assignments and arbitrary preparation at the input of the private layer are allowed. The processor has no extra shared quantum systems or quantum side information correlated with the inputs.

| Null | Ceiling before margin | Zero margin, 500 | Extra 0.01, 500 | Extra 0.01, 2,000 |
| --- | --- | --- | --- | --- |
| Varying groups | 0.804738 rounded up | 424 | 428 | 1,670 |
| Fixed partition chosen before measuring inputs, add `--fixed` | 0.804738 rounded up | 424 | 428 | 1,670 |

Each entry is the minimum count for a one-sided 1% test, using either output score below. The new bound in §S7 uses the same comparison state on every record and allows the partition to vary. Both flags now give the same conservative ceiling. The `audit.py` Python functions take `adaptive=True` for the varying-group bridge. The `pair_test.py` functions take `fixed=False`. The CLI explicitly chooses varying groups by default on 14 wires.

1. Fix the sample size, score, alternative, error allowance and treatment of all losses. The 0.01 allowance is illustrative. Justify any additional conditional probability of a false pass. Account for testing several devices or placements.
2. After relinquishment of the 14 input ports, an independent trusted controller applies a fresh secret uniform 12-bit layer. Keep the choice hidden throughout processing, including pulse timing and compiler logs. The logical circuit uses nine two-qubit gates before the handoff and ten within the laboratories. Each routed circuit has 15 and 13 CZ gates respectively. Use `--trusted` in place of `--private` in `audit.py`, or add `--trusted` to `pair_test.py`, only when the ideal input itself can be trusted.
3. Lock the endpoints, outputs and correction frame before choosing bases. Four flags go to positions 5, 12, 6 and 13. The common-basis test uses one uniform axis for all pairs. In the independent-basis test draw five independent uniform X, Y or Z letters in order (0,3), (7,10), (1,4), (8,11), (2,9). Both ends of each pair take the same axis.
4. If bit-flip averaging is used, apply a fresh independent 14-bit mask at readout and undo it once in software. Write the unmasked logical word, bit 13 first, with leading zeros. The grid QASM already permutes the classical destinations into logical order. Record every trial chronologically, including `lost`. Keep the internal raw log and all verifier randomness for audit.

### Two scores with the same ceiling

For **one common basis**, require every corrected parity. Use the header `setting,record` with a single axis per row. For **independent bases**, use `setting,record,coin` with five letters. The verifier draws an independent uniform integer from 0 to 15 on every trial, including losses. For 0, 1, 2, 3, 4 or 5 wrong parities, accept when the coin is strictly below 16, 0, 8, 4, 6 or 5 respectively. These probabilities give the same mean of 1/3 for every orthogonal output. A loss always fails. Example rows show only the format.

```csv
setting,record,coin
ZZZZZ,00000000000000,15
YXYYZ,lost,4
```

```sh
python audit.py 14 --private --margin .01 --trials 500 --records common.csv
python pair_test.py 14 --margin .01 --trials 500 --records independent.csv
```

The files must cover all 500 scheduled trials for these commands. Neither parser can establish timing or random sampling. Running `audit.py 14` without either `--private` or `--trusted` instead interleaves L and R source inspections with the three output settings, in proportions 2:2:1:1:1. Its ceilings are higher and the table does not apply.

For the private version of the 6, 12 and 20-wire problems use `pair_test.py` with one independent letter per output pair in [audit.layout](../audit.py) order, and a uniform coin from 0 through $2^{m-1}-1$ for $m$ pairs. The key lengths are 3, 10 and 18 bits. The original restricted processor models still apply. In particular the 20-wire test uses fixed groups. This scorer always uses a predetermined sample size.

### Joint trials on several bridge batches

For a single test on $s$ batches, allow the groups of size at most four to mix any sources from all $s$ batches on the current trial. The no-side-information condition and all timing and loss rules apply to the *whole* trial, conditional on the earlier classical history. Predeclare the number of joint trials and the error allowance per joint trial. Do not pair earlier single-batch observations retrospectively.

1. Relinquish all $14s$ ports at once. The private controller uses $14s-2$ fresh uniform secret bits. Only the BD link in copy zero is left untouched. Apply the full stabilizer average on each remaining source. Using a 12-bit layer on every batch would leave multiple links untouched. Use `--trusted` only for a trusted ideal joint input.
2. Commit every output, endpoint, frame and flag before any basis is chosen. Draw $5s$ independent letters, copy zero first, using the order above within each copy. Record one word with the highest bit first. The rightmost 14 bits encode copy zero. A loss anywhere gives the single word `lost` for the entire trial.
3. Use the CSV header `setting,record,coin`. With $m=5s$, draw one fresh independent uniform integer from 0 through $2^{m-1}-1$ after the measurements. Log the setting and coin even on losses. Count all wrong parities $j$ across the block. A nonlost trial passes if the coin is smaller than [`tickets(m, j)`](../pair_test.py).

```sh
python bridge_blocks.py 2 --model .0002 .003 .005 --margin .01 --trials 250
python bridge_blocks.py 2 --sample offline_joint.qasm
python bridge_blocks.py 2 --records joint.csv --trials 250 --margin .01
```

For two batches the exact ideal null ceiling is 2/3. At the illustrative allowance of 0.01 and a one-sided level of 1%, 187 passes in 250 joint trials suffice. This consumes the same number of inputs as 500 single trials. Under the stated logical noise model, single trials have slightly higher predicted power. The generated QASM includes private information for offline diagnosis only.

### Offline reproduction

Use the data wheel above and Qiskit 2.6.3 with OpenQASM 3 support for the optional circuit checks.

```sh
python verification/bridge_layouts.py qiskit_ibm_runtime-0.53.0-py3-none-any.whl --reference
python verification/qiskit_grid.py
python verification/qiskit_audit.py
python verification/adaptive_bridge.py
python verification/bridge_moment.py
python verification/pair_measurements.py
python verification/qiskit_blocks.py
```

The [placement archive](../verification/bridge_layouts.json) has counts for the common basis and a nested `homogeneous` record for independent bases. Only 2,102 of 4,000 placements have admissible parameters. In the varying-group test the number with at least 90% predicted power changes from 15 to 61 at 500 single trials and from 75 to 254 at 2,000. Inflating all effective errors by 10% gives 5 and 39 at 500. These placements overlap. The estimates assume a noise law, trusted control, fresh randomness and no penalty for switching bases. No hardware trials have been run.

## Five clusters on twenty ports

```sh
python routing.py 2 2 1 --target AB=2 CD=2 AC=2 BD=2 --qasm my_eight.qasm
python eight_experiment.py --circuits eight_checks
python eight_experiment.py --model .0001 .002 .002
python eight_experiment.py --records twenty.csv
```

Use a fixed partition of the inputs for the restricted alternative. The bound allows arbitrary communication, local processing within each laboratory–group cell and record-dependent output assignment. Exclude quantum memory connecting cells, data-dependent regrouping and extra entanglement. Preparing the circuit on a single device requires a trusted implementation of this boundary.

The output-only test requires the prescribed independent sources, allowing Pauli errors as specified in the paper. Sample X, Y or Z independently and uniformly per trial. All eight corrected pair parities must pass. Report 20 bits including the flags, highest index first, in the chronological CSV format above. This design uses an anytime test with null ceiling 0.862468 and fixed alternative 0.91. The program checks its proposed crossing with integer arithmetic. An optional `--read-floor` requires an independently justified, predeclared **minimum** setting-independent symmetric error on every data readout and independence of the errors. An average or an upper bound cannot justify that option.

If the source preparation cannot be trusted, the interleaved 20-wire test uses a different ceiling of 0.968829. None of the three illustrative 20-wire noise scenarios in the six-port paper exceeds this higher threshold.

## Three-source experiments

The experiment tests a restriction on how the inputs are processed under trusted assumptions. It requires a prepared state equivalent to three specified four-qubit clusters, trusted local Pauli measurements, and no extra entanglement. The record-dependent upper bound also allows mixtures of local Pauli errors on the inputs. See [Section 7 of the distillation paper](../paper/activation.pdf) for the proof.

### Two different source layouts

| Input assignments | Circuit | Successful output |
| --- | --- | --- |
| All three AB versus CD | [cluster.qasm](cluster.qasm) | Keep even parity only. Two Bell pairs on each of AB and CD. Ideal success probability 1/4. |
| AB versus CD, AC versus BD, AD versus BC | [five_pairs.qasm](five_pairs.qasm) | Retain every run. Correct the phases according to the two flags. Five Bell pairs in the ideal model. |

The first section of each file prepares the input state. Only operations after its barrier are charged to the distillation protocol. Cluster phases are in the repeated-letter basis of the papers. The layouts are different even though all three individual states are four-qubit linear clusters up to labelling and local basis changes.

### Pre-specify a measurement test

From the repository root, the following command writes OpenQASM 3 files to a *new* directory. The single-letter labels refer to Pauli observables. The two ends of each pair are measured on the same axis.

```sh
python experiment.py --settings three --circuits measurement_files
```

| Setting | AB | CD | AC | BD | BC |
| --- | --- | --- | --- | --- | --- |
| XZXZZ | X | Z | X | Z | Z |
| ZXZXX | Z | X | Z | X | X |
| YYYYY | Y | Y | Y | Y | Y |

1. Fix the trial count and decision rule. Use the same state preparation and quantum processing for every setting, through the second barrier. All runs count.
2. Pick one row independently and uniformly each trial after the output is fixed. If using separately compiled circuits, ensure the common prefix cannot depend on the setting, including through optimization. The test assumes this independence. Static circuit files alone cannot enforce it.
3. Measure all 12 bits, including the two flags. These circuits implement the final conditional Z gates in software. Do not apply those corrections twice.
4. Keep a chronological CSV with header `setting,record`. Each record is a 12-character bit string with `outcome[11]` first and `outcome[0]` last. Enter `lost` in the second field for a trial with no output. The scoring script applies the frame rule using bits 2 and 11. For every X and Z pair the corrected readings must agree. For every Y pair they must differ.

```sh
python experiment.py --settings three --records trials.csv
```

An alternative uses only XZXZZ and ZXZXX with equal probabilities (`--settings two`). The `uniform` mode uses XXXXX and ZZZZZ. Choose the mode and sample size before observing results. The one-sided p-values apply only to their stated designs.

#### Reading the result

A laboratory mixes inputs if it can process registers from different sources coherently. Among the three incoming qubits, combining two into one quantum block counts as one join. A block using all three counts as two. Classical communication is free. These restrictions may be chosen adaptively subject to the indicated bound on every refined record.

| Hypothesis | Pass ceiling for three settings | Example fixed test | False-positive probability at most |
| --- | --- | --- | --- |
| At most one lab mixes | 1/2 | At least 40 passes in 60 trials | 0.00675 |
| At most two labs mix or at most four joins occur | 2/3 | At least 289 passes in 400 trials | 0.00952 |

The two rows are separate study designs. The tail calculation requires the corresponding conditional pass bound to hold given all past trials. If only the total counts are available, the second row's threshold can be checked with `python witness.py --settings three --score 289 400`. These counts illustrate the decision rule. They do not represent a measurement.

### Noise and rate calculations

```sh
python witness.py --noise 1/100
python witness.py --thresholds
python verification/noise.py
python verification/design.py
```

The error model has a single probability per one- or two-qubit gate, per flag flip, and per final readout flip. Conditional on a gate error the nonidentity Pauli is uniform. Basis changes, classical processing and the change of Pauli frame are ideal. Faults occur independently. The final readouts are omitted for the Bell fidelity and distillation rate.

For an error probability of 1% the calculated three-setting pass rate is 0.76403615. On independent trials this gives power above 0.976 for the 400-trial design. The measured systems are consumed by this test. On **separate runs** retaining the output and assuming independent blocks and ideal further processing, sequential distillation using the recovered error strings as side information gives over 3.074 Bell pairs per input block asymptotically.

These are model calculations. No device has been run. The programs cannot verify calibration, basis independence, lack of postselection or the absence of extra shared resources.
