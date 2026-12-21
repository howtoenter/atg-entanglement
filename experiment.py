"""Create measurement circuits or score an ordered CSV of all trials.

A trial uses one of the settings in witness.SETTINGS, sampled uniformly
after committing to the common quantum preparation. The CSV header must be
setting,record. The 12-bit string uses Qiskit's convention, high bit first.
Any failed trial with no readout should be entered as "lost". Do not omit it.
The program cannot check randomization or hardware calibration.
"""
import argparse
import csv
import json
from pathlib import Path

from witness import PAIRS, LINKS, QASM, SETTINGS, score

T, S = 2, 11                          # two flag wires
CORRECTIONS = {T: (6, 4, 5), S: (0, 1)}


def name(wire):
    return f"{'abcd'[wire//3]}[{wire%3}]"


def annotated_wires(setting):
    if len(setting) != len(PAIRS) or any(x not in "XYZ" for x in setting):
        raise ValueError("expected five Pauli axes")
    return [(q, x) for pair, x in zip(PAIRS, setting) for q in pair]


def qasm(setting):
    """Use a classical Pauli frame. No conditional gate is physically needed."""
    original = QASM.read_text(encoding="utf8")
    prefix, boundary, _ = original.partition("flag[0] = measure")
    if not boundary or prefix.count("bit[2] flag;") != 1:
        raise ValueError("unexpected five_pairs.qasm")
    start = prefix.replace("bit[2] flag;", "bit[12] outcome;")
    start = start.replace("after correction.", "after classical frame correction.")
    lines = [start.rstrip(), "barrier a, b, c, d;", "",
             f"// Test {setting} in link order {' '.join(LINKS)}.",
             "// Correct flags in software using experiment.py. Retain all shots."]
    for q, axis in annotated_wires(setting):
        if axis == "Y":
            lines.append(f"sdg {name(q)};")
        if axis != "Z":
            lines.append(f"h {name(q)};")
    for q in range(12):
        lines.append(f"outcome[{q}] = measure {name(q)};")
    return "\n".join(lines+[""])


def agrees(setting, word):
    """Check five parity signs after accounting for the two flag bits."""
    bits = [(word >> q) & 1 for q in range(12)]
    axes = dict(annotated_wires(setting))
    for flag, affected in CORRECTIONS.items():
        if bits[flag]:
            for q in affected:
                if axes[q] != "Z":
                    bits[q] ^= 1
    return all((bits[i]^bits[j]) == int(axis == "Y") for (i, j), axis in zip(PAIRS, setting))


def evaluate(rows, mode):
    choices = SETTINGS[mode]
    by_setting = {setting: {"trials": 0, "passed": 0, "lost": 0} for setting in choices}
    for i, row in enumerate(rows, start=2):
        if len(row) != 2 or row[0] not in choices:
            raise ValueError(f"row {i} has wrong setting or fields")
        setting, text = row
        counter = by_setting[setting]
        counter["trials"] += 1
        if text == "lost":
            counter["lost"] += 1
        elif len(text) != 12 or any(c not in "01" for c in text):
            raise ValueError(f"row {i} requires a 12-bit string or lost")
        elif agrees(setting, int(text, 2)):
            counter["passed"] += 1
    successes = sum(c["passed"] for c in by_setting.values())
    total = sum(c["trials"] for c in by_setting.values())
    return {**score(successes, total, mode), "by_setting": by_setting}


def main():
    args = argparse.ArgumentParser(description=__doc__)
    args.add_argument("--settings", choices=tuple(SETTINGS), required=True)
    modes = args.add_mutually_exclusive_group(required=True)
    modes.add_argument("--circuits", type=Path, help="create a new directory of OpenQASM 3 files")
    modes.add_argument("--records", type=Path, help="evaluate a chronological trial CSV")
    a = args.parse_args()
    try:
        if a.circuits:
            data = {choice: qasm(choice) for choice in SETTINGS[a.settings]}
            a.circuits.mkdir(exist_ok=False)
            for choice, text in data.items():
                (a.circuits/(choice+".qasm")).write_text(text, encoding="utf8", newline="\n")
            print("Created circuits. Sample one setting independently and uniformly per trial.")
        else:
            with a.records.open("r", encoding="utf-8-sig", newline="") as src:
                reader = csv.reader(src, strict=True)
                if next(reader, []) != ["setting", "record"]:
                    raise ValueError("expected the header setting,record")
                print(json.dumps(evaluate(reader, a.settings), indent=2))
    except (OSError, ValueError, csv.Error) as err:
        args.error(str(err))


if __name__ == "__main__":
    main()
