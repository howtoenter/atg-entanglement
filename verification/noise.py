"""Independent finite checks of the five-link witness and Pauli noise model.

Simulate each individual fault in the computational basis. No Pauli
propagation or Walsh inversion is used by this simulator. Cross-check the
full distribution by ordinary convolution on the ten Bell error bits.
"""
from collections import Counter, defaultdict
from decimal import Decimal, localcontext
from fractions import Fraction as Q
from itertools import combinations, product
from math import comb
from pathlib import Path
import json
import random
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
sys.path.insert(0, str(Path(__file__).resolve().parent))
import witness as w
import experiment
from design import verify_design

PARTITIONS = ((0, 1, 2), (0, 0, 1), (0, 1, 0), (0, 1, 1), (0, 0, 0))
SIGNS = ((0, 0, 0), (0, 1, 1), (1, 0, 1), (1, 1, 0))
EDGES = ((0, 3), (6, 9), (1, 7), (4, 10), (5, 8))


def require(ok, reason):
    if not ok:
        raise AssertionError(reason)


def partitions():
    def free(groups, selected):
        for rev in product((0, 1), repeat=len(selected)):
            colours = {}
            for j, i in enumerate(selected):
                for lab in range(4):
                    colours.setdefault((lab, groups[lab][i]), set()).add(SIGNS[lab][i]^rev[j])
            if all(len(s) == 1 for s in colours.values()):
                return True
        return False

    cases = Counter()
    for g in product(PARTITIONS, repeat=4):
        m = max(k for k in (1, 2, 3) if any(free(g, s) for s in combinations(range(3), k)))
        h = sum(len(set(p)) < 3 for p in g)
        joins = sum(3-len(set(p)) for p in g)
        require(h > 1 or m == 3, "single coherent laboratory")
        require((h > 2 and joins > 4) or m >= 2, "two labs or four joins")
        if m == 1:
            for i, j in combinations(range(3), 2):
                types = {s[i]^s[j] for p, s in zip(g, SIGNS) if p[i] == p[j]}
                require(types == {0, 1}, "inconsistent compatibility test")
        cases[m] += 1
    require(cases == {1: 67, 2: 419, 3: 139}, cases)
    return list(map(cases.get, (1, 2, 3)))


def parity(word, edge):
    return ((word >> edge[0])^(word >> edge[1])) & 1


def simulate(errors):
    """Sparse integer amplitudes in units of 1/sqrt(128), ignoring global i."""
    state = {0: 1}
    gates = w.gates()
    for index, (gate, wires) in enumerate(gates):
        new = defaultdict(int)
        i, j = wires[0], wires[-1]
        for word, amp in state.items():
            x, y = (word >> i) & 1, (word >> j) & 1
            if gate == "h":
                new[word & ~(1 << i)] += amp
                new[word | (1 << i)] += (-1)**x*amp
            elif gate == "cz":
                new[word] += (-1)**(x*y)*amp
            else:
                require(gate == "cx", gate)
                new[word ^ (x << j)] += amp
        state = {k: v for k, v in new.items() if v}
        for r, q in enumerate(wires):
            code = (errors.get(index, 0) >> (2*r)) & 3
            if code & 1:
                state = {key ^ (1 << q): a for key, a in state.items()}
            if code & 2:
                state = {key: a*(-1)**((key >> q) & 1) for key, a in state.items()}
    wave = {}
    records = Counter()
    for key, a in state.items():
        t, s = ((key >> 2) & 1)^errors.get(24, 0), ((key >> 11) & 1)^errors.get(25, 0)
        phase = t*sum((key >> q) & 1 for q in [6, 4, 5]) + s*sum((key >> q) & 1 for q in [0, 1])
        wave[key] = a*(-1)**phase
        records[t, s] += a*a
    require(sorted(records.values()) == [32]*4, "probability of each flag")
    result = None
    for key, a in wave.items():
        require(abs(a) == 1, "magnitude")
        zz = sum(parity(key, e) << j for j, e in enumerate(EDGES))
        xx = sum((a != wave[key ^ (1 << i) ^ (1 << k)]) << j for j, (i, k) in enumerate(EDGES))
        syndrome = zz+(xx << 5)
        if result is not None:
            require(result == syndrome, "mismatch between amplitudes or records")
        result = syndrome
    return result


def fault_tables(full):
    rng = random.Random(31415926)
    tables = []
    require(simulate({}) == 0, "ideal circuit")
    for index, generators in enumerate(w.generators()):
        outcomes = []
        for code in range(1, 1 << len(generators)):
            direct = simulate({index: code})
            via_generators = 0
            for j, effect in enumerate(generators):
                if code & (1 << j):
                    via_generators ^= effect
            require(direct == via_generators, ("local error", index, code))
            outcomes.append(direct)
        tables.append(outcomes)
    count = 192 if full else 16
    for _ in range(count):
        e, syndrome = {}, 0
        for i, table in enumerate(tables):
            if rng.randrange(3):
                e[i] = rng.randrange(1, len(table)+1)
                syndrome ^= table[e[i]-1]
        require(syndrome == simulate(e), "several faults")
    return tables, count


def convolve(tables, p):
    a, b = p.numerator, p.denominator
    dist, den = {0: 1}, 1
    for table in tables:
        multiplicities = Counter(table)
        new = defaultdict(int)
        for x, wgt in dist.items():
            new[x] += wgt*(b-a)*len(table)
            for y, count in multiplicities.items():
                new[x^y] += wgt*a*count
        dist = new
        den *= b*len(table)
    return [dist.get(k, 0) for k in range(1024)], den


def model_check(tables, p):
    nums, den = convolve(tables, p)
    y, b = w.distribution(p)
    require(all(a*b == c*den for a, c in zip(nums, y)), "joint distribution")
    f, z, x, score = w.rate_model(p)
    require(f == Q(nums[0], den), "zero error")
    flip = 2*p*(1-p)
    agree = [flip**j*(1-flip)**(5-j) for j in range(6)]
    for r, predicted in [(0, z), (5, x)]:
        pr = sum(agree[((k >> r) & 31).bit_count()]*a for k, a in enumerate(nums))/den
        require(pr == predicted, "readout")
    require(score == (z+x)/2, "pass rate")
    for layout in {u for layouts in w.SETTINGS.values() for u in layouts}:
        # Test signs of each Bell label directly using its X and Z errors.
        pr = Q(0)
        for k, a in enumerate(nums):
            bad = 0
            for edge, axis in enumerate(layout):
                dz = (k >> edge) & 1
                dx = (k >> (edge+5)) & 1
                bad += {"X": dx, "Z": dz, "Y": dx^dz}[axis]
            pr += agree[bad]*a
        require(pr/den == w.probability(w.layout_histogram(layout), p), ("readout", layout))
    with localcontext() as ctx:
        ctx.prec = 55
        entropy = sum(a*(Decimal(den)/a).ln() for a in nums if a)/den/Decimal(2).ln()
        lo, hi = w.entropy(nums, den)
        require(lo <= Q(entropy) <= hi and hi-lo < Q(1, 10**8), "entropy enclosure")
    return f, score


def plans():
    designs = [
        (40, 60, Q(1, 2), Q(7, 1000), Q(969, 1000)),
        (289, 400, Q(2, 3), Q(96, 10000), Q(976, 1000))]
    p1 = Q(76403, 100000)
    require(w.pass_rate(Q(1, 100), "three") > p1, "planned score")
    results = []
    for k, n, null, level, power in designs:
        actual = w.tail(k, n, null)
        guarantee = w.tail(k, n, p1)
        require(actual < level and guarantee > power, ("planned trial count", k, n))
        results.append({"passes": k, "trials": n, "null": str(null),
                        "size_upper": w.rounded(actual, True), "power_lower": w.rounded(guarantee)})
    for mode, layouts in w.SETTINGS.items():
        records = [(c, format(x, "012b")) for c in layouts for x in range(4096)]
        rows = experiment.evaluate(records+[(layouts[0], "lost")], mode)
        require(rows["passes"] == 128*len(layouts), "flag scorer")
        require(rows["trials"] == len(records)+1, "loss cannot be omitted")
    return results


def verify_noise(full=False):
    cases = partitions()
    tables, joint = fault_tables(full)
    f0, s0 = model_check(tables, Q(1, 100))
    require(f0 > Q(799, 1000) and s0 > Q(775, 1000), "one percent")
    errors = w.hashing(Q(1, 100))
    require(Q(errors["sequential_hashing_yield_lower"]) > Q(3074, 1000), "conditional hashing")
    if full:
        for p in [Q(1, 10), Q(1, 2), Q(7, 853), Q(1, 200)]:
            model_check(tables, p)
    count = 0
    for n in range(1, 32 if full else 12):
        for k in range(n+1):
            for q in [Q(5, 8), Q(3, 4), Q(1, 2), Q(2, 3)]:
                exact = sum(comb(n, i)*q**i*(1-q)**(n-i) for i in range(k, n+1))
                require(exact == w.tail(k, n, q), "binomial")
                require(Q(w.rounded(exact, up=True)) >= exact, "p-value rounding")
                count += 1
    require(w.rate_model(Q(0)) == (1, 1, 1, 1), "zero noise")
    return {"patterns_by_number_aligned": cases, "individual_faults": sum(map(len, tables)),
            "joint_fault_samples": joint, "distribution_entries": 1024*(5 if full else 1),
            "binomial_tails": count, "one_percent_fidelity": w.interval(f0),
            "one_percent_uniform": w.interval(s0), "one_percent_hashing": errors,
            "one_percent_two": w.interval(w.pass_rate(Q(1, 100), "two")),
            "one_percent_three": w.interval(w.pass_rate(Q(1, 100), "three")),
            "sample_plans": plans(), "design": verify_design(),
            "thresholds": w.thresholds()}


if __name__ == "__main__":
    print(json.dumps(verify_noise(True), indent=2))
