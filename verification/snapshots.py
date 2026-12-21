"""Offline sensitivity study for six-port tests, using a pinned wheel as data.

Nothing is installed, imported from the archive, downloaded or submitted.
Do not interpret the output as a QPU run, calibration guarantee or protocol
for keeping the setting or key secret from the processing system.
"""
from __future__ import annotations

import argparse
from collections import Counter, defaultdict
from fractions import Fraction as Q
from functools import lru_cache
from hashlib import sha256
import json
from math import prod
from pathlib import Path
from statistics import median
import sys
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
import audit as a
from witness import tail

WHEEL = "qiskit_ibm_runtime-0.53.0-py3-none-any.whl"
DIGEST = "16cfbfaf0cf8fba52d21441afe6cc6d96c8f7f1b26065ab9555bdf2001ef0744"
NAMES = ("aachen", "berlin", "boston", "chicago", "kingston", "miami", "phoenix", "pittsburgh")
REPORT = ROOT/"verification"/"snapshots.json"
MARGIN = Q(1, 100)


def native(setting, key, line):
    """Keep H as a single noisy SX with ideal Z rotations. Expand every CX."""
    ops = []
    for op, q in a.operations(6, setting, key, line):
        if op == "cx":
            target = ("h", q[1:])
            ops.extend((target, ("cz", q), target))
        else:
            ops.append((op, q))
    for i, basis in enumerate(a.layout(6, setting)[0]):
        if basis == "Y":
            ops.append(("sdg", (i,)))
        if basis != "Z":
            ops.append(("h", (i,)))
    return ops


def term_factors(ops, mask):
    """Factors by error type for one product of acceptance parities.

    A single-qubit gate of average infidelity r gives a factor 1-2r
    on an active Pauli, a CZ gives 1-4r/3. Z phases are ideal. Propagate
    only the support since the reference signs are checked separately.
    """
    x, z = 0, mask
    factors = [("read", i) for i in range(6) if mask >> i & 1]
    for op, wires in reversed(ops):
        i, j = wires[0], wires[-1]
        u, v = 1 << i, 1 << j
        if not (u | v) & (x | z):
            continue
        if op == "cz":
            factors.append(("cz", min(i, j), max(i, j)))
            if x & u:
                z ^= v
            if x & v:
                z ^= u
        elif op == "h":
            factors.append(("sx", i))
            if (x ^ z) & u:
                x ^= u
                z ^= u
        elif op == "sdg":
            z ^= x & u
        elif op in ("x", "y"):
            factors.append(("x", i))
        elif op != "z":
            raise ValueError(op)
    if x:
        raise ArithmeticError("non-diagonal parity on initial zeros")
    return tuple(sorted(factors))


@lru_cache(maxsize=None)
def polynomial(private, line, optimized=False):
    """Gate-count monomials in attenuation factors, with integer weights."""
    counts = Counter()
    weights, _ = a.settings(6, private, optimized)
    for setting, mass in weights.items():
        checks = a.layout(6, setting)[1]
        for key in (range(8) if private else (None,)):
            ops = native(setting, key, line)
            for j in range(1 << len(checks)):
                mask = 0
                for bit, (m, _) in enumerate(checks):
                    if j >> bit & 1:
                        mask ^= m
                counts[term_factors(ops, mask)] += mass*(8 >> len(checks))
    return counts


def mean_score(factors, private, line, optimized=False):
    terms = polynomial(private, line, optimized)
    return sum(count*prod(factors[key] for key in term) for term, count in terms.items())/sum(terms.values())


def paths(device, line):
    graph = defaultdict(set)
    for op in device["gates"]:
        if op["gate"] == "cz":
            i, j = op["qubits"]
            graph[i].add(j)
            graph[j].add(i)

    def walk(path):
        if len(path) == 6:
            if line or path[0] in graph[path[-1]]:
                yield path
        else:
            for v in sorted(graph[path[-1]]):
                if v not in path:
                    yield from walk(path+(v,))

    for q in sorted(graph):
        yield from walk((q,))


def rates(device):
    def val(data, key):
        return next(t["value"] for t in data if t["name"] == key)
    r = {}
    for g in device["gates"]:
        if g["gate"] in ("x", "sx", "cz"):
            index = (g["gate"], *sorted(g["qubits"]))
            v = val(g["parameters"], "gate_error")
            if r.get(index, v) != v:
                raise ValueError("direction dependent CZ")
            r[index] = v
    for i, q in enumerate(device["qubits"]):
        e0 = val(q, "prob_meas1_prep0")
        e1 = val(q, "prob_meas0_prep1")
        # Independent random X per wire, undone in classical software.
        r["read", i] = (e0+e1+r["x", i]*(1-e0-e1))/2
    return r


def profile(r, nodes, line):
    factors = {}
    for i, u in enumerate(nodes):
        for op in ("read", "sx", "x"):
            v = r[op, u]
            if not 0 <= v <= (0.5 if op == "read" else 2/3):
                return None
            factors[op, i] = 1-2*v
    for j in range(5 if line else 6):
        k = (j+1) % 6
        v = r[("cz", *sorted((nodes[j], nodes[k])))]
        if not 0 <= v <= 0.8:
            return None
        factors[("cz", *sorted((j, k)))] = 1-4*v/3
    # Worst key applies X or Y to ports 0,1,2,3. The Z phase on 5 is virtual.
    private_fault = 1-prod(1-1.5*r["x", i] for i in nodes[:4])
    return (mean_score(factors, False, line), mean_score(factors, True, line),
            mean_score(factors, False, line, True), private_fault)


@lru_cache(maxsize=None)
def design(private, optimized=False):
    weights, base = a.settings(6, private, optimized)
    n, q = (64, base+MARGIN) if private else (500, base)
    lo, hi = 0, n
    while lo+1 < hi:
        m = (lo+hi)//2
        if tail(m, n, q) <= Q(1, 100):
            hi = m
        else:
            lo = m
    critical = hi
    lo, hi = 0, 10**6
    while lo+1 < hi:
        m = (lo+hi)//2
        if tail(critical, n, Q(m, 10**6)) >= Q(9, 10):
            hi = m
        else:
            lo = m
    return {"trials": n, "critical": critical, "power90_min_ppm": hi}


def study(device):
    line = len(device["qubits"]) == 156
    r = rates(device)
    total = 0
    results = {}
    for path in paths(device, line):
        total += 1
        values = profile(r, path, line)
        if values is not None:
            results[path] = values
    info = {"last_update": device["last_update_date"][:10], "layout": "line" if line else "ring",
            "embeddings": total, "valid": len(results)}
    for j, key in enumerate(("interleaved", "private", "optimized")):
        target = design(j == 1, j == 2)["power90_min_ppm"]
        valid = {p: int(s[j]*10**6) for p, s in results.items() if j != 1 or s[3] <= float(MARGIN)}
        best = max(valid.values())
        info[key] = {"eligible": len(valid), "power90": sum(v >= target for v in valid.values()),
                     "median_ppm": int(median(valid.values())), "best_ppm": best,
                     "best_layout": list(min(p for p, v in valid.items() if v == best))}
    return info


def compare(wheel):
    if sha256(wheel.read_bytes()).hexdigest() != DIGEST:
        raise ValueError("Expected the exact pinned PyPI wheel "+WHEEL)
    results = {"wheel": WHEEL, "sha256": DIGEST, "interleaved": design(False),
               "optimized": design(False, True),
               "private": dict(design(True), margin=str(MARGIN)), "devices": {}}
    with ZipFile(wheel) as z:
        for name in NAMES:
            path = f"qiskit_ibm_runtime/fake_provider/backends/{name}/props_{name}.json"
            data = json.loads(z.read(path))
            results["devices"][name] = study(data)
    return results


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("wheel", type=Path)
    cli.add_argument("--reference", action="store_true")
    args = cli.parse_args()
    result = compare(args.wheel)
    if args.reference and result != json.loads(REPORT.read_text(encoding="utf8")):
        raise SystemExit("snapshot calculation differs from the reference")
    print(json.dumps(result, indent=2))
