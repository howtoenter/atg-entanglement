"""Count calibrated placements of two 14-qubit circuits on archived CZ graphs.

Use the same data-only Qiskit IBM Runtime wheel as snapshots.py. No download,
backend access, installation or execution of code from the archive is needed.
"""
from __future__ import annotations

import argparse
from collections import Counter, defaultdict
from fractions import Fraction as Q
from functools import lru_cache
from itertools import product
import hashlib
import json
from math import prod
from pathlib import Path
from statistics import median
import sys
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT), str(ROOT/"verification")]
import audit
import bridge_grid as g
import pair_test as pt
from snapshots import DIGEST, MARGIN, NAMES, WHEEL, rates
from witness import tail

REPORT = Path(__file__).with_suffix(".json")
SLOTS = tuple(range(14))


def require(condition, why):
    if not condition:
        raise AssertionError(why)


@lru_cache(maxsize=2)
def edges(patch):
    ops, _ = g.process()
    return tuple(sorted({tuple(sorted(w)) for name, w in g.prepare(patch)+ops if name == "cz"}))


def embeddings(patch, r):
    """All injective embeddings of the used edges. Extra edges are allowed."""
    adj, want = defaultdict(set), defaultdict(set)
    for t in r:
        if t[0] == "cz":
            i, j = t[1:]
            adj[i].add(j)
            adj[j].add(i)
    for i, j in edges(patch):
        want[i].add(j)
        want[j].add(i)
    order, prior = [], {}
    while len(order) < 14:
        v = max((u for u in SLOTS if u not in order),
                key=lambda u: (len(want[u].intersection(order)), len(want[u])))
        prior[v] = tuple(want[v].intersection(order))
        order.append(v)
    result = [-1]*14

    def step(k, taken):
        if k == len(order):
            yield tuple(result)
            return
        v = order[k]
        opts = set.intersection(*(adj[result[w]] for w in prior[v])) if k else set(adj)
        for u in sorted(opts-taken):
            if len(adj[u]) >= len(want[v]):
                result[v] = u
                yield from step(k+1, taken | {u})

    yield from step(0, set())


def terms(patch, basis, key=0, only=None):
    # Every key has exactly two SX pulses at each of the twelve covered
    # positions. The virtual Z rotations affect signs only.
    local, order = g.process()
    seq = g.prepare(patch)+g.protect(key)+local+g.rotate(basis, order)
    checks = audit.layout(14, basis)[1]
    for s in (range(1 << len(checks)) if only is None else (only,)):
        mask = 0
        for j, (m, _) in enumerate(checks):
            if s >> j & 1:
                mask ^= m
        yield seq, audit.bits(*(order[i] for i in SLOTS if mask >> i & 1))


def monomial(seq, mask):
    x, z = 0, mask
    terms = [("read", j) for j in SLOTS if mask >> j & 1]
    for gate, w in reversed(seq):
        i, j = w[0], w[-1]
        u, v = 1 << i, 1 << j
        if not (x | z) & (u | v):
            continue
        if gate == "cz":
            terms.append(("cz", *sorted(w)))
            if x & u:
                z ^= v
            if x & v:
                z ^= u
        elif gate == "sdg":
            if x & u:
                z ^= u
        elif gate == "sx":
            terms.append(("sx", i))
            if z & u:
                x ^= u
        elif gate == "h":
            terms.append(("sx", i))
            if (x ^ z) & u:
                x ^= u
                z ^= u
        elif gate != "z":
            raise ValueError(gate)
    require(x == 0, "wrong stabilizer support")
    return tuple(sorted(terms))


@lru_cache(maxsize=2)
def polynomials(patch):
    return {s: Counter(monomial(*row) for row in terms(patch, s)) for s in "XYZ"}


@lru_cache(maxsize=2)
def all_stabilizers(patch):
    return Counter(monomial(*next(terms(patch, word, only=mask))) for word, mask in pt.paulis(5))


def predict(patch, r, nodes=SLOTS, homogeneous=False):
    coeffs = {}
    for i in SLOTS:
        for op in ("read", "sx"):
            v = r[op, nodes[i]]
            if not 0 <= v <= (0.5 if op == "read" else 2/3):
                return None
            coeffs[op, i] = 1-2*v
    for i, j in edges(patch):
        err = r[("cz", *sorted((nodes[i], nodes[j])))]
        if not 0 <= err <= 0.8:
            return None
        coeffs["cz", i, j] = 1-4*err/3
    if homogeneous:
        p = all_stabilizers(patch)
        fid = sum(c*prod(coeffs[k] for k in term) for term, c in p.items())/1024
        return (1+2*fid)/3
    return {s: sum(c*prod(coeffs[k] for k in term) for term, c in p.items())/32
            for s, p in polynomials(patch).items()}


def forward(patch, basis, r, nodes=SLOTS, key=0, homogeneous=False):
    """Independent calculation tracking the whole five-bit error syndrome."""
    local, shift = g.process()
    checks = audit.layout(14, basis)[1]
    ops = (g.prepare(patch)+g.protect(key)+local+g.rotate(basis, shift)
           + [("read", (i,)) for i in SLOTS])
    dist = {0: 1.0}
    for offset, (op, slots) in enumerate(ops):
        if op in ("z", "sdg"):
            continue
        if op == "read":
            flip = r["read", nodes[slots[0]]]
            m = 1 << shift.index(slots[0])
            law = Counter({0: 1-flip})
            delta = sum(bool(m & mask) << j for j, (mask, _) in enumerate(checks))
            law[delta] += flip  # Some flags do not affect the Z decision.
        else:
            size = 2**len(slots)
            fault = r[(("sx" if op == "h" else op), *sorted(nodes[i] for i in slots))]*(size+1)/size
            law = Counter({0: 1-fault})
            for choice in range(1, size**2):
                pauli = [0]*14
                for j, u in enumerate(slots):
                    pauli[u] = choice >> (2*j) & 3
                for gate, loc in ops[offset+1:]:
                    i, j = loc[0], loc[-1]
                    if gate == "cz":
                        pauli[i] ^= 2*(pauli[j]&1)
                        pauli[j] ^= 2*(pauli[i]&1)
                    elif gate == "sx":
                        pauli[i] = (0, 1, 3, 2)[pauli[i]]
                    elif gate == "h":
                        pauli[i] = (0, 2, 1, 3)[pauli[i]]
                    elif gate == "sdg":
                        pauli[i] = (0, 3, 2, 1)[pauli[i]]
                flip = sum((pauli[t] & 1) << i for i, t in enumerate(shift))
                delta = sum(((m & flip).bit_count() % 2) << j for j, (m, _) in enumerate(checks))
                law[delta] += fault/(size**2-1)
        new = Counter()
        for a, x in dist.items():
            for b, y in law.items():
                new[a ^ b] += x*y
        dist = new
    require(abs(sum(dist.values())-1) < 1e-11, "normalization")
    if homogeneous:
        return sum(v*pt.tickets(5, mask.bit_count()) for mask, v in dist.items())/16
    return dist[0]


def check_homogeneous(patch, r, nodes=SLOTS):
    direct = sum(forward(patch, "".join(w), r, nodes, 2717, True) for w in product("XYZ", repeat=5))/243
    require(abs(predict(patch, r, nodes, True)-direct) < 1e-11, "homogeneous convolution")
    return direct


def check_layouts():
    out = {}
    for patch in g.PATCHES:
        gates = g.validate(patch)
        require(len(edges(patch)) == 20, "grid edges")
        xy = g.PATCHES[patch]
        r = {(op, i): (i+1)*rate for i in SLOTS for op, rate in
             (("sx", 0.00004), ("read", 0.0011))}
        for i, j in edges(patch):
            r["cz", i, j] = (i+2*j+1)*0.00025
        pred = predict(patch, r)
        for s in "XYZ":
            for k in (1, 0x769, 4095):
                require(abs(forward(patch, s, r, key=k)-pred[s]) < 1e-11,
                        "forward propagation")
                require(Counter(monomial(*row) for row in terms(patch, s, k))
                        == polynomials(patch)[s], "key dependence")
                require(g.qasm(patch, s, k, 512).count("sx ") == 24, "control pulses")
        mean = check_homogeneous(patch, r)
        require(mean >= sum(pred.values())/3-1e-11, "pointwise domination")
        em = list(embeddings(patch, r))
        require(SLOTS in em and len(set(em)) == len(em), "embedding enumeration")
        require(all(sum(abs(a-b) for a, b in zip(xy[u[i]], xy[u[j]])) == 1
                    for u in em for i, j in edges(patch)), "adjacency")
        out[patch] = {"cz_per_stage": gates, "edges": len(edges(patch)),
                      "self_embeddings": len(em),
                      "synthetic_ppb": [int(pred[s]*10**9) for s in "XYZ"],
                      "homogeneous_ppb": int(mean*10**9)}
    return out


def design(n=500, adaptive=False):
    null = (audit.ADAPTIVE_LIMIT if adaptive else audit.BRIDGE_LIMIT)+MARGIN
    lo, hi = 0, n
    while hi-lo > 1:
        mid = (hi+lo)//2
        if tail(mid, n, null) <= Q(1, 100):
            hi = mid
        else:
            lo = mid
    critical = hi
    require(tail(critical, n, null) <= Q(1, 100) < tail(critical-1, n, null), "critical count")
    lo, hi = 0, 10**6
    while hi-lo > 1:
        mid = (lo+hi)//2
        if tail(critical, n, Q(mid, 10**6)) >= Q(9, 10):
            hi = mid
        else:
            lo = mid
    return {"trials": n, "critical": critical, "null": str(null), "power90_min_ppm": hi}


def study(patch, r, designs, homogeneous=False):
    fixed, longer, adaptive, flexible = (designs[k] for k in ("design", "longer", "adaptive", "adaptive_longer"))
    threshold = fixed["power90_min_ppm"]
    scores = {}
    stress = {key: 1.10*v for key, v in r.items()}
    robust = 0
    robust_adaptive = 0
    total = 0
    for nodes in embeddings(patch, r):
        total += 1
        pred = predict(patch, r, nodes, homogeneous)
        if pred is None:
            continue
        scores[nodes] = int((pred if homogeneous else sum(pred.values())/3)*10**6)
        if homogeneous:
            require(pred >= sum(predict(patch, r, nodes).values())/3-1e-11, "pointwise domination")
        if scores[nodes] >= threshold:
            heavier = predict(patch, stress, nodes, homogeneous)
            if heavier is not None:
                ppm = int((heavier if homogeneous else sum(heavier.values())/3)*10**6)
                robust += int(ppm >= threshold)
                robust_adaptive += int(ppm >= adaptive["power90_min_ppm"])
    require(len(scores) <= total, "layout count")
    out = {"embeddings": total, "valid": len(scores),
           "power90": sum(v >= threshold for v in scores.values()),
           "also_power90_with_10pct_more_error": robust,
           "also_power90_adaptive_with_10pct_more_error": robust_adaptive,
           "power90_longer": sum(v >= longer["power90_min_ppm"] for v in scores.values()),
           "power90_adaptive": sum(v >= adaptive["power90_min_ppm"] for v in scores.values()),
           "power90_adaptive_longer": sum(v >= flexible["power90_min_ppm"] for v in scores.values())}
    if scores:
        best = max(scores.values())
        nodes = min(k for k, v in scores.items() if v == best)
        if homogeneous:
            check_homogeneous(patch, r, nodes)
        else:
            pred = predict(patch, r, nodes)
            for s in "XYZ":
                require(abs(forward(patch, s, r, nodes, 2717)-pred[s]) < 1e-11, "selected placement")
        out.update({"median_ppm": int(median(scores.values())), "best_ppm": best,
                    "best_layout": list(nodes),
                    "best_power_ppm_floor":
                    int(tail(fixed["critical"], fixed["trials"], Q(best, 10**6))*10**6),
                    "best_power_adaptive_ppm_floor":
                    int(tail(adaptive["critical"], adaptive["trials"], Q(best, 10**6))*10**6)})
    return out


def compare(path):
    if hashlib.sha256(path.read_bytes()).hexdigest() != DIGEST:
        raise ValueError("expected the pinned wheel "+WHEEL)
    report = {"wheel": WHEEL, "sha256": DIGEST, "design": design(),
              "longer": design(2000), "adaptive": design(adaptive=True),
              "adaptive_longer": design(2000, adaptive=True), "devices": {}}
    with ZipFile(path) as wheel:
        for name in NAMES:
            data = json.loads(wheel.read(
                f"qiskit_ibm_runtime/fake_provider/backends/{name}/props_{name}.json"))
            r = rates(data)
            info = {"as_of": data["last_update_date"][:10]}
            for patch in g.PATCHES:
                info[patch] = study(patch, r, report)
                info[patch]["homogeneous"] = study(patch, r, report, homogeneous=True)
            report["devices"][name] = info
    return report


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("wheel", type=Path)
    cli.add_argument("--reference", action="store_true")
    opts = cli.parse_args()
    check_layouts()
    result = compare(opts.wheel)
    if opts.reference:
        require(result == json.loads(REPORT.read_text(encoding="utf8")), "archived placements changed")
    print(json.dumps(result, indent=2))
