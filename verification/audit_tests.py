"""Exact source audit, private ring signals, noise and shot-planning checks."""
from collections import Counter, defaultdict
from fractions import Fraction as Q
from itertools import product
from pathlib import Path
import sys

sys.path[:0] = [str(p) for p in Path(__file__).resolve().parents[:2]]
import audit as a
from hidden_ring import ideal, pauli, require, verify_hidden
from witness import tail

SCENARIOS = (("0.0001", "0.002", "0.002"), ("0.0002", "0.003", "0.005"),
             ("0.0005", "0.005", "0.01"))


def verify_ring():
    # No amplitude propagation through a simulator is assumed in this check.
    # Evaluate every computational coefficient right through the two flags.
    psi = ideal()
    count = 0
    active = Counter()
    for key in range(8):
        u = psi
        for gate, q in a.hidden_gates(key):
            active[gate] += 1
            u = pauli(u, int(gate in "xy") << q, int(gate in "zy") << q)
        phase = u[0]
        require(phase in (-1, 1) and u == [phase*t for t in psi], "preserve the ideal input")
        for x, b, f, g, c, d in product((0, 1), repeat=6):
            z = sum(u[x+2*b+4*(f ^ b)+8*t+16*c+32*d]*(-1)**(t*c+t*g+f*c+g*b)
                    for t in (0, 1))
            require(z == phase*(-1)**(f*g)*int(x == b and c == d), "corrected coefficient")
            count += 1
    graph = {tuple(sorted(qs)) for name, qs in a.operations(6, "X") if len(qs) == 2}
    require(graph == {(0, 5)} | {(i, i+1) for i in range(5)}, "ring edges")
    return count


def verify_line():
    from routing_exact import evolve
    ops = a.operations(6, "L", line=True)
    state = {0: 1}
    cuts, level = Counter(), [0]*6
    for op, qs in ops:
        state = evolve(state, op, *qs)
        if len(qs) == 2:
            lo, hi = sorted(qs)
            require(hi-lo == 1, "preparation on a path")
            cuts[lo] += 1
            level[lo] = level[hi] = 1+max(level[lo], level[hi])
    require([state.get(i, 0) for i in range(64)] == ideal(), "exact line source")
    require(max(level) == 4 and [cuts[i] for i in range(5)] == [1, 2, 2, 2, 1],
            "source depth and number of entanglers")
    for s in "XYZ":
        require(a.operations(6, s, line=True)[len(ops):] ==
                a.operations(6, s)[len(a.operations(6, "R")):], "fixed processor")
    require(a.predict(6, 0, 0, 0, True, True)["mean"] == 1, "ideal private line")
    return [sum(cuts.values()), max(level)]


def verify_layouts():
    # Every read bit participates in both source checks. Every individual
    # stabilizer generator occurs once in their union.
    for n in a.FILES:
        table = []
        for s in ("L", "R"):
            axes, checks = a.layout(n, s)
            read = 0
            for mask, _ in checks:
                read |= mask
                xs = sum(1 << i for i in range(n) if axes[i] == "X" and mask >> i & 1)
                table.append((xs, xs ^ mask))
            require(read == (1 << n)-1, "full coverage")
        require(len(table) == n, "generator count")
        for x, z in table:
            require(all(((x & b).bit_count()+(z & a0).bit_count()) % 2 == 0 for a0, b in table),
                    "commutation")
        echelon = {}
        for x, z in table:
            v = x+(z << n)
            while v and v.bit_length() in echelon:
                v ^= echelon[v.bit_length()]
            require(v, "rank")
            echelon[v.bit_length()] = v
        for s in a.WEIGHTS:
            require(sum(a.histogram(n, s).values()) == 1 << len(a.layout(n, s)[1]), "all subsets")
        require(a.predict(n, 0, 0, 0)["mean"] == 1, "ideal source")
        exp = {14: 4, 20: 6}.get(n, 2)
        require(2*((7*a.ceiling(n)-5)/2)**exp >= 1, "rounded outward")
    require(a.predict(6, 0, 0, 0, True)["mean"] == 1, "private source")


def convolve_ring(s, key, rates, line=False, n=6, homogeneous=False):
    """Forward Pauli errors with exact integer weights as a check of the Walsh sum."""
    p1, p2, pr = map(Q, rates)
    axes, checks = a.layout(n, s)
    ops = a.operations(n, s, key, line)
    den, dist = 1, {0: 1}
    for j, (act, wires) in enumerate(ops+tuple(("read", (i,)) for i in range(n))):
        total = 1 if act == "read" else 4**len(wires)-1
        rate = pr if act == "read" else p1 if total == 3 else p2
        fault = Counter()
        fault[0] = total*(rate.denominator-rate.numerator)
        for code in range(1, total+1):
            if act == "read":
                read = 1 << wires[0]
            else:
                ps = [0]*n
                for i, q in enumerate(wires):
                    ps[q] = (code >> (2*i)) & 3
                for op, pair in ops[j+1:]:
                    u, v = pair[0], pair[-1]
                    if op == "cx":
                        ps[v] ^= ps[u] & 1
                        ps[u] ^= ps[v] & 2
                    elif op == "cz":
                        ps[v] ^= 2*(ps[u] & 1)
                        ps[u] ^= 2*(ps[v] & 1)
                    elif op == "h":
                        ps[u] = (0, 2, 1, 3)[ps[u]]
                read = sum(1 << i for i, t in enumerate(ps) if t and "IXZY"[t] != axes[i])
            mask = sum(((read & v).bit_count() % 2) << i for i, (v, _) in enumerate(checks))
            fault[mask] += rate.numerator
        den *= total*rate.denominator
        nxt = defaultdict(int)
        for x, w in dist.items():
            for y, v in fault.items():
                nxt[x ^ y] += w*v
        dist = nxt
    require(sum(dist.values()) == den, "mass")
    if homogeneous:
        return sum(Q(v, den)*(1+2*Q(-1, 2)**x.bit_count())/3 for x, v in dist.items())
    return Q(dist[0], den)


def plan(trials, null, expected):
    lo, hi = 0, trials+1
    while hi-lo > 1:
        m = (lo+hi)//2
        if tail(m, trials, null) <= Q(1, 100):
            hi = m
        else:
            lo = m
    require(hi <= trials and tail(lo, trials, null) > Q(1, 100), "critical pass count")
    prob = Q(int(expected*10**6), 10**6)
    return [trials, hi, int(tail(hi, trials, prob)*10**6)]


def hardware_sensitivity():
    """Illustrative union bound using H2 product sheet v4.00, Table 1.
    These are assumptions about a fault model. No hardware service is used.
    """
    result = []
    for first, second, spam, idle in (("0.00003", "0.001", "0.001", "0.0002"),
                                      ("0.0002", "0.002", "0.005", "0.002")):
        p1 = 3*Q(first)/2
        p2 = 5*Q(second)/4
        pm = 3*Q(idle)/2
        # Uniform cap of 64 one-qubit locations, six ZZ gates, six
        # combined preparation/readout faults, 3*6 memory locations.
        defect = 64*p1+6*p2+6*Q(spam)+18*pm
        result.append(str(1-defect))
    return result


def verify_audit(full):
    ring = verify_ring()
    verify_layouts()
    signals = verify_hidden()
    synthetic = {}
    for n, private, line in ((6, False, False), (12, False, False), (14, False, False), (20, False, False),
                             (6, True, False), (6, False, True), (6, True, True)):
        results = []
        for rates in SCENARIOS:
            row = a.predict(n, *rates, private=private, line=line)
            if n == 6 and full:
                for s in row:
                    if s != "mean":
                        keys = range(8) if private else (None,)
                        checked = sum(convolve_ring(s, k, rates, line) for k in keys)/len(keys)
                        require(row[s] == checked, "forward vs backward noise")
            results.append(int(row["mean"]*10**9))
        synthetic[str(n)+("_line" if line else "")+("_private" if private else "")] = results
    shots = [plan(500, a.ceiling(6), a.predict(6, *SCENARIOS[1])["mean"]),
             plan(64, Q(2, 3)+Q('0.0025'), a.predict(6, *SCENARIOS[2], private=True)["mean"])]
    dataset = [["Z", "000000"]]*60+[["X", "lost"]]*4
    require(a.evaluate(6, dataset, 64, True)["passed"] == 60, "trial scorer")
    for k in (51, 52):
        values = [["Z", "000000"]]*k+[["Y", "lost"]]*(64-k)
        require(a.evaluate(6, values, 64, True, "0.0025")["at_one_percent"] == (k == 52),
                "predeclared margin")
    for args in ((6, dataset, 50, True), (6, dataset, 100, False), (6, [["L", "000000"]], 1, True)):
        try:
            a.evaluate(*args)
        except ValueError:
            continue
        raise AssertionError("bad trial accepted")
    return {**signals, "ring_coefficients": ring, "line_gates_depth": verify_line(), "model_pass_ppb_floor": synthetic,
            "fixed_n_threshold_power_ppm": shots, "sheet_sensitivity": hardware_sensitivity()}


if __name__ == "__main__":
    print(verify_audit(True))
