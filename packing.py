"""Optimal Bell-pair counts for the three assignments of a four-qubit cluster.

Specify the counts for AB|CD, AC|BD and AD|BC. A schedule describes a
deterministic output graph, with the receivers chosen by the protocol.
Use --qasm FILE for a complete OpenQASM 3 circuit with classical corrections.
"""
import argparse
from collections import Counter
import json
from pathlib import Path

MATCH = (("AB", "CD"), ("AC", "BD"), ("AD", "BC"))


def summary(counts):
    if len(counts) != 3 or any(not isinstance(c, int) or c < 0 for c in counts):
        raise ValueError("expected three nonnegative integer counts")
    total = {}
    for j, (x, y) in enumerate(MATCH):
        # In each group the last active assignment loses its first edge.
        kept = min(counts[j], max(counts[j+1:], default=0))
        if kept:
            total[x] = kept
        if counts[j]:
            total[y] = counts[j]
    return {"input_counts": dict(zip(("AB|CD", "AC|BD", "AD|BC"), counts)),
            "optimal_total": 2*sum(counts)-max(counts), "pairs_obtained": dict(sorted(total.items()))}


def plan(counts):
    output = summary(counts)
    position = 0
    groups = []
    total = Counter()
    for h in range(max(counts)):
        indices = [j for j, c in enumerate(counts) if c > h]
        pivot = indices[-1]
        copies = []
        for j in indices:
            x, y = MATCH[j]
            pairs = [y] if j == pivot else [x, y]
            total.update(pairs)
            copies.append({"register_index": position, "x": x, "y": y, "output": pairs})
            position += 1
        groups.append({"copies": copies, "measured_edge": MATCH[pivot][0], "flags": [2*h, 2*h+1]})
    bound = 2*sum(counts)-max(counts)
    if position != sum(counts) or sum(total.values()) != bound:
        raise ArithmeticError("schedule verification failed")
    if dict(total) != output["pairs_obtained"]:
        raise ArithmeticError("per-link counts disagree")
    return {**output, "groups": groups}


def circuit(schedule):
    m = sum(schedule["input_counts"].values())
    groups = schedule["groups"]
    if not m:
        raise ValueError("at least one input is needed to emit a circuit")

    def wire(c, site):
        return f"{site.lower()}[{c['register_index']}]"

    def label(c, key):
        return [wire(c, u) for u in c[key]]

    q = ["OPENQASM 3.0;", 'include "stdgates.inc";', "",
         "// Deterministic protocol using three possible cluster assignments.",
         "// Each comment gives the output links on the indicated register index."]
    q.extend(f"qubit[{m}] {lab};" for lab in "abcd")
    q.append(f"bit[{2*len(groups)}] flag;")
    for g in groups:
        for c in g["copies"]:
            u, v = label(c, "x")
            w, z = label(c, "y")
            q.extend(["", f"// Index {c['register_index']} gives {', '.join(c['output'])}.",
                      f"h {u};", f"h {w};", f"cx {u}, {v};", f"cx {w}, {z};", f"cz {u}, {w};"])
    q.append("barrier a, b, c, d;")
    corrections = []
    measurements = []
    for j, g in enumerate(groups):
        q.extend(["", f"// Group {j+1}"])
        copies = g["copies"]
        t, s = g["flags"]
        tx, sx = label(copies[-1], "x")
        for c in copies[:-1]:
            q.append(f"cx {wire(c, 'A')}, {tx};")
        for c in copies:
            lab = c["x"][1]
            for other in copies:
                if other is c:
                    continue
                if lab not in other["y"]:
                    raise ArithmeticError("missing site for phase gate")
                q.append(f"cz {wire(c, lab)}, {wire(other, lab)};")
        q.append(f"h {sx};")
        measurements.extend([f"flag[{t}] = measure {tx};", f"flag[{s}] = measure {sx};"])
        corrections.append(f"if (flag[{t}]) {{")
        corrections.extend(f"  z {label(c, 'y')[0]};" for c in copies)
        corrections.append("}")
        if len(copies) > 1:
            corrections.append(f"if (flag[{s}]) {{")
            corrections.extend(f"  z {wire(c, 'A')};" for c in copies[:-1])
            corrections.append("}")
    return "\n".join(q+[""]+measurements+corrections+[""])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("counts", type=int, nargs=3, metavar="COUNT")
    parser.add_argument("--qasm", type=Path, help="create a new OpenQASM 3 file")
    parser.add_argument("--summary", action="store_true", help="omit the per-copy schedule")
    args = parser.parse_args()
    try:
        result = summary(args.counts) if args.summary and not args.qasm else plan(args.counts)
        if args.qasm:
            text = circuit(result)
            with args.qasm.open("x", encoding="utf8", newline="\n") as file:
                file.write(text)
        if args.summary:
            result.pop("groups", None)
        print(json.dumps(result, indent=2))
    except (OSError, ValueError) as err:
        parser.error(str(err))


if __name__ == "__main__":
    main()
