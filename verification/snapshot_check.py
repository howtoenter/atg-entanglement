"""Independent check of the snapshot model with forward fault convolution.

The synthetic cases run with the standard suite. A pinned wheel optionally
checks every setting at the three selected layouts for each device.
"""
from collections import defaultdict
from fractions import Fraction as Q
import json
from pathlib import Path
import sys
from zipfile import ZipFile

sys.path[:0] = [str(p) for p in Path(__file__).resolve().parents[:2]]
import audit as a
from hidden_ring import require
import snapshots as model


def fault_mask(ops, offset, word, checks):
    """Record a forward propagated Pauli as a flip on each of the checks."""
    bits = [0]*6  # I, X, Z, Y
    for i, q in enumerate(ops[offset][1]):
        bits[q] = (word >> (2*i)) & 3
    for op, q in ops[offset+1:]:
        if op == "h":
            bits[q[0]] = (0, 2, 1, 3)[bits[q[0]]]
        if op == "sdg":
            bits[q[0]] = (0, 3, 2, 1)[bits[q[0]]]
        if op == "cz":
            i, j = q
            bits[i] ^= 2*(bits[j]&1)
            bits[j] ^= 2*(bits[i]&1)
    flipped = sum((b&1) << i for i, b in enumerate(bits))
    return sum(((flipped & m).bit_count() % 2) << j for j, (m, _) in enumerate(checks))


def convolve(s, key, line, rates, nodes):
    # Do not reuse the polynomial, the backward error propagation or the
    # attenuation factors. Use the full distribution of nonidentity errors.
    ops = model.native(s, key, line)
    checks = a.layout(6, s)[1]
    dist = {0: 1}
    for offset, (op, qs) in enumerate(ops+[("read", (i,)) for i in range(6)]):
        if op in ("z", "sdg"):
            continue
        if op == "read":
            i = qs[0]
            rel = rates["read", nodes[i]]
            by_fault = [(rel, sum(((m >> i)&1) << j for j, (m, _) in enumerate(checks)))]
        else:
            typ = {"h": "sx", "y": "x"}.get(op, op)
            r = rates[(typ, *sorted(nodes[q] for q in qs))]
            d = 2**len(qs)
            rel = r*(d+1)/d
            by_fault = [(rel/(d*d-1), fault_mask(ops, offset, code, checks)) for code in range(1, d*d)]
        new = defaultdict(int)
        for t, weight in dist.items():
            new[t] += weight*(1-rel)
            for prob, flip in by_fault:
                new[t ^ flip] += weight*prob
        dist = new
    require(abs(sum(dist.values())-1) < 1e-12, "normalized error law")
    return dist[0]


def average(line, private, rates, nodes, optimized=False):
    if private:
        return sum(convolve(s, k, line, rates, nodes) for s in "XYZ" for k in range(8))/24
    if optimized:
        return sum(convolve(s, None, line, rates, nodes) * w
                   for s, w in a.OPTIMIZED.items())/90
    return sum(convolve(s, None, line, rates, nodes) * {"L": 2, "R": 2}.get(s, 1)
               for s in "LRXYZ")/7


def synthetic():
    from itertools import combinations
    nodes = tuple(range(6))
    rates = {(op, i): Q(j+2*i, 10000) for j, op in enumerate(("sx", "x", "read"), 1)
             for i in nodes}
    rates.update({("cz", i, j): Q(2*i+j, 2000) for i, j in combinations(nodes, 2)})
    checks = []
    for line in (False, True):
        factors = {idx: 1-(Q(4, 3) if idx[0] == "cz" else 2)*v for idx, v in rates.items()}
        for private, optimized in ((False, False), (True, False), (False, True)):
            f = average(line, private, rates, nodes, optimized)
            require(f == model.mean_score(factors, private, line, optimized), "exact forward vs backward")
            checks.append(int(f*10**9))
    # Exhaust a small asymmetric two-outcome calibration grid.
    count = 0
    for e0 in (Q(0), Q(1, 50), Q(1, 3)):
        for e1 in (Q(1, 20), Q(0), Q(1, 2)):
            for flip in (Q(0), Q(1, 100), Q(1, 4)):
                for b in (0, 1):
                    errors = (e0, e1)
                    actual = (errors[b]+(1-flip)*errors[1-b]+flip*(1-errors[b]))/2
                    require(actual == (e0+e1+flip*(1-e0-e1))/2, "readout mask law")
                    count += 1
    require(model.design(True)["critical"] == 53 and model.design(False)["critical"] == 473,
            "fixed shot designs")
    return {"model_ppb_floor": checks, "asymmetric_cases": count}


def compare_best(wheel):
    report = json.loads(model.REPORT.read_text(encoding="utf8"))
    require(model.sha256(wheel.read_bytes()).hexdigest() == model.DIGEST, "pinned wheel")
    count = 0
    with ZipFile(wheel) as z:
        for name, d in report["devices"].items():
            data = json.loads(z.read(f"qiskit_ibm_runtime/fake_provider/backends/{name}/props_{name}.json"))
            line = d["layout"] == "line"
            rates = model.rates(data)
            for j, k in enumerate(("interleaved", "private", "optimized")):
                nodes = d[k]["best_layout"]
                forward = average(line, j == 1, rates, nodes, j == 2)
                prediction = model.profile(rates, nodes, line)[j]
                require(abs(forward-prediction) < 1e-12, "forward snapshot")
                require(int(forward*10**6) == d[k]["best_ppm"], "best report row")
                count += 1
    print("Checked", count, "selected settings-averaged scores by forward propagation.")


if __name__ == "__main__":
    print(synthetic())
    if len(sys.argv) == 2:
        compare_best(Path(sys.argv[1]))
