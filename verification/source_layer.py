"""Independent checks for the preparation guarantee in paper/blocks.pdf."""
from collections import Counter
from fractions import Fraction as Q
from pathlib import Path
import sys

sys.path[:0] = [str(Path(__file__).resolve().parents[1]), str(Path(__file__).resolve().parent)]
import audit as a
import processing
from audit_tests import SCENARIOS, convolve_ring, plan


def require(ok, reason):
    if not ok:
        raise AssertionError(reason)


def signs():
    # The two parity checks on one cluster leave four labels 0,3,12,15.
    # Work on the unnormalized pair-code basis 00,01,10,11.
    core = (1, 1, 1, -1)
    alt = (1, -1, -1, -1)
    for t in range(16):
        eig = ((t ^ (t >> 1)) & 1, ((t >> 2) ^ (t >> 3)) & 1)
        require((eig == (0, 0)) == (t in (0, 3, 12, 15)), "local code")
    require(tuple(-v for v in core[::-1]) == alt, "spin reversal")
    require(sum(x*y for x, y in zip(core, alt)) == 0, "orthogonality")
    require(core[0]*core[3] != core[1]*core[2], "rank two")
    # Every difference label in the parity kernel, for up to five factors.
    for blocks in ((2, 4), (4, 4, 4), (4, 4, 2, 2, 2), (4,)*5):
        cases = Counter({(0, False, 0): 1})
        for length in blocks:
            nxt = Counter()
            for (code, bad, weight), multiplicity in cases.items():
                for t in range(1 << length):
                    z = t if length == 2 else (t ^ (t >> 1)) & 1 | ((t >> 1) ^ (t >> 2)) & 2
                    flag = length == 4 and t in (3, 12, 15)
                    nxt[code ^ z, bad or flag, weight+int(bool(t))] += multiplicity
            cases = nxt
        require(sum(v for (c, _, _), v in cases.items() if c == 0) == 1 << (sum(blocks)-2),
                "kernel size")
        require(cases[0, False, 1] == 0, "single deviation must be forbidden")


def mask_check(n):
    groups = a.protection(n)
    gen = [x for part in groups for x in part]
    require(len(gen) == n-2, "key length")
    for x, z in gen:
        require(all(((x & b).bit_count()+(z & y).bit_count()) % 2 == 0 for y, b in gen),
                "commutation")
    support = Counter()
    reps = {}
    # Binary-reflected Gray order changes exactly one generator per step.
    x = z = 0
    for i in range(1 << len(gen)):
        if i:
            y, b = gen[(i & -i).bit_length()-1]
            x ^= y
            z ^= b
            require(x or z, "dependent masks")
        key = i ^ (i >> 1)
        if n == 14 or i % 127 == 0:
            require((x, z) == a.protected_word(n, key), "mask product")
        support[x | z] += 1
        reps[x | z] = key
    for m in (0, 1, 27, (1 << n)-1, 0x92416, 0x79bad):
        counts = Counter()
        for mask, w in support.items():
            counts[(mask & m).bit_count()] += w
        require(counts == a.layer_costs(n, m), "noise histogram of private layer")
    excluded = a.bits(5, 12) if n == 14 else 1
    require(all(not t & excluded for t in support), "unmasked port")
    for k in range(len(gen)):
        for s in "XYZ":
            a.histogram(n, s, 1 << k)
    return [(reps[mask], w) for mask, w in support.items()]


def bridge_check(full):
    solved = processing.solve(5, (2, 0, 0), (2, 2, 1, 0, 0, 0), (0, 0, 0, 1, 1, 1))
    source = (a.BASE/"bridge.qasm").read_text(encoding="utf8")
    require(processing.circuit(solved) == source, "bridge circuit")
    output = a.operations(14, "X")
    two = [pair for _, pair in output if len(pair) == 2]
    prep = a.operations(14, "L")
    require(len(two) == 19 and sum(len(v) == 2 for _, v in prep) == 9, "entangling gates")
    # Two matchings give the two depth-two stages. Check the relative
    # order of all gates sharing a wire.
    for ops in (prep, output[len(prep):]):
        layers = [0]*14
        for _, pair in ops:
            if len(pair) == 2:
                i, j = pair
                layers[i] = layers[j] = 1+max(layers[i], layers[j])
        require(max(layers) == 2, "parallel stages")
    require((3*a.BRIDGE_LIMIT-1)**2 >= 2, "outward rounding")
    check_modes = {}
    for mode, kw, threshold in (("interleaved", {}, 0), ("trusted", {"trusted": True}, 424),
                                ("private", {"private": True, "margin": "0.01"}, 428)):
        if threshold:
            for wins in (threshold-1, threshold):
                data = [["Z", "0"*14]]*wins+[["X", "lost"]]*(500-wins)
                result = a.evaluate(14, data, 500, **kw)
                require(result["at_one_percent"] == (wins == threshold), "critical count")
        check_modes[mode] = [int(10**9*a.predict(14, *rates, private=mode == "private",
                                                trusted=mode == "trusted")["mean"])
                             for rates in SCENARIOS]
    if full:
        for s in a.WEIGHTS:
            measured = a.predict(14, *SCENARIOS[1])[s]
            require(convolve_ring(s, None, SCENARIOS[1], n=14) == measured, "forward bridge")
    return check_modes


def verify_layer(full=False):
    signs()
    bridge = bridge_check(full)
    protected = {}
    for n in (12, 14, 20):
        counts = mask_check(n)
        require(a.predict(n, 0, 0, 0, private=True)["mean"] == 1, "perfect processing")
        weights, limit = a.settings(n, private=True)
        rows = [a.predict(n, *rates, private=True) for rates in SCENARIOS]
        if full and n == 14:
            # One representative for every pattern of occupied Pauli slots
            # suffices. Pauli signs never change propagation of Pauli faults.
            for i, rates in enumerate(SCENARIOS):
                for s in weights:
                    forward = sum(c*convolve_ring(s, k, rates, n=n) for k, c in counts)
                    require(forward == (1 << (n-2))*rows[i][s], "full private bridge noise")
        protected[str(n)] = {"supports": len(counts), "keys": 1 << (n-2),
                             "mean_scaled": [int(r["mean"]*10**9) for r in rows],
                             "power_ppm_with_margin": [plan(500, limit+Q("0.01"), r["mean"]) for r in rows]}
    return {"bridge": bridge, "private": protected}


if __name__ == "__main__":
    print(verify_layer(True))
