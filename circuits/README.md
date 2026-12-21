# Five-link experiment

The experiment tests a restriction on how the inputs are processed under trusted assumptions. It requires a prepared state equivalent to three specified four-qubit clusters, trusted local Pauli measurements, and no extra entanglement. The record-dependent upper bound also allows mixtures of local Pauli errors on the inputs. See [Section 7 of the distillation paper](../paper/activation.pdf) for the proof.

## Two different source layouts

| Input assignments | Circuit | Successful output |
| --- | --- | --- |
| All three AB versus CD | [cluster.qasm](cluster.qasm) | Keep even parity only. Two Bell pairs on each of AB and CD. Ideal success probability 1/4. |
| AB versus CD, AC versus BD, AD versus BC | [five_pairs.qasm](five_pairs.qasm) | Retain every run. Correct the phases according to the two flags. Five Bell pairs in the ideal model. |

The first section of each file prepares the input state. Only operations after its barrier are charged to the distillation protocol. Cluster phases are in the repeated-letter basis of the papers. The layouts are different even though all three individual states are four-qubit linear clusters up to labelling and local basis changes.

## Pre-specify a measurement test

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

### Reading the result

A laboratory mixes inputs if it can process registers from different sources coherently. Among the three incoming qubits, combining two into one quantum block counts as one join. A block using all three counts as two. Classical communication is free. These restrictions may be chosen adaptively subject to the indicated bound on every refined record.

| Hypothesis | Pass ceiling for three settings | Example fixed test | False-positive probability at most |
| --- | --- | --- | --- |
| At most one lab mixes | 1/2 | At least 40 passes in 60 trials | 0.00675 |
| At most two labs mix or at most four joins occur | 2/3 | At least 289 passes in 400 trials | 0.00952 |

The two rows are separate study designs. The tail calculation requires the corresponding conditional pass bound to hold given all past trials. If only the total counts are available, the second row's threshold can be checked with `python witness.py --settings three --score 289 400`. These counts illustrate the decision rule. They do not represent a measurement.

## Noise and rate calculations

```sh
python witness.py --noise 1/100
python witness.py --thresholds
python verification/noise.py
python verification/design.py
```

The error model has a single probability per one- or two-qubit gate, per flag flip, and per final readout flip. Conditional on a gate error the nonidentity Pauli is uniform. Basis changes, classical processing and the change of Pauli frame are ideal. Faults occur independently. The final readouts are omitted for the Bell fidelity and distillation rate.

For an error probability of 1% the calculated three-setting pass rate is 0.76403615. On independent trials this gives power above 0.976 for the 400-trial design. The measured systems are consumed by this test. On **separate runs** retaining the output and assuming independent blocks and ideal further processing, sequential distillation using the recovered error strings as side information gives over 3.074 Bell pairs per input block asymptotically.

These are model calculations. No device has been run. The programs cannot verify calibration, basis independence, lack of postselection or the absence of extra shared resources.
