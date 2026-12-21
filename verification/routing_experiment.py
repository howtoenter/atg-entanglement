"""Independent checks on the 20-wire experiment and the fixed-group witness."""
from collections import Counter
from fractions import Fraction as Q
from pathlib import Path
import re
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import eight_experiment as e


def require(ok, reason):
    if not ok:
        raise AssertionError(reason)


def partitions(n):
    if not n:
        yield ()
    else:
        for p in partitions(n-1):
            for j in range(2+max(p, default=-1)):
                yield p+(j,)


def group_check():
    types = "PPQQR"
    cases = Counter()
    for p in partitions(5):
        if not max(p):
            continue
        bound = Q(0)
        for g in set(p):
            counts = Counter(t for t, i in zip(types, p) if i == g)
            total = sum(counts.values())
            b = 2*total-max(counts.values())
            h = (5*counts["P"]+5*counts["Q"]+4*counts["R"])/Q(3)
            bound += min(b, h)
        cases[bound] += 1
    require(sum(cases.values()) == 51 and max(cases) == Q(23, 3), cases)
    return {str(f): n for f, n in sorted(cases.items())}


def measurement_check():
    idx = {e.wire(q): q for q in range(20)}
    data = e.SOURCE.read_text(encoding="utf8")
    links = [(idx[a], idx[b]) for a, b in re.findall(r"^// Bell \w+ (\S+) (\S+)$", data, re.M)]
    flags = {int(k): idx[a] for k, a in re.findall(r"flag\[(\d+)\] = measure (\S+);", data)}
    checks = re.findall(r"if \(flag\[(\d+)\]\) \{ z (\S+); \}", data)
    require(tuple(links) == e.PAIRS and len(flags) == 4 and len(checks) == 16, "wire lists")
    require(sorted(list(flags.values())+[u for pair in links for u in pair]) == list(range(20)),
            "all wires")
    n = 0
    for a in e.AXES:
        text = e.qasm(a)
        require(text.count(" = measure ") == 20 and "if (" not in text, "static measurements")
        for q in range(20):
            require(text.count(f"outcome[{q}] = measure {e.wire(q)};") == 1, "output order")
        for record in range(16):
            f = sum(1 << flags[j] for j in flags if (record >> j) & 1)
            corr = 0
            if a != "Z":
                for j, name in checks:
                    if (record >> int(j)) & 1:
                        corr ^= 1 << idx[name]
            for orientation in range(256):
                word = f ^ corr
                for j, (u, v) in enumerate(links):
                    bit = (orientation >> j) & 1
                    word ^= (bit << u) | ((bit ^ int(a == "Y")) << v)
                require(e.agrees(a, word), "honest result")
                require(not e.agrees(a, word ^ (1 << links[orientation % 8][0])), "flipped parity")
                n += 1
    return n


def forward():
    """Propagate every single-site Pauli fault forward. A column consists
    of its eight parity flips in each of the three static experiments."""
    actions = list(e.gates())
    tables = []
    for j, (_, wires) in enumerate(actions):
        errors = []
        for code in range(1, 4**len(wires)):
            p = [0]*20  # I X Z Y
            for h, wire in enumerate(wires):
                p[wire] = (code >> (2*h)) & 3
            for name, group in actions[j+1:]:
                u, v = group[0], group[-1]
                if name == "h":
                    p[u] = (0, 2, 1, 3)[p[u]]
                elif name == "cz":
                    p[u] ^= 2*(p[v] & 1)
                    p[v] ^= 2*(p[u] & 1)
                else:
                    require(name == "cx", name)
                    p[v] ^= p[u] & 1
                    p[u] ^= p[v] & 2
            errors.append([sum(1 << u for u, label in enumerate(p)
                               if label in ((1, 3) if u % 5 == 4 else anti))
                           for anti in ((2, 3), (1, 2), (1, 3))])
        tables.append(errors)
    tables.extend([[[1 << q]*3] for q in range(20)])
    return tables


def convolve(axis, faults, rates):
    dist, denominator = [1]+[0]*255, 1
    for errors in faults:
        rate = rates[{1: 2, 3: 0, 15: 1}[len(errors)]]
        t, v = rate.numerator, rate.denominator
        effects = Counter()
        for words in errors:
            actual = words[e.AXES.index(axis)]
            flip = sum(((actual & e.mask(axis, i)).bit_count() % 2) << i for i in range(8))
            effects[flip] += t
        effects[0] += (v-t)*len(errors)
        denominator *= v*len(errors)
        dist = [sum(dist[j ^ x]*m for x, m in effects.items()) for j in range(256)]
    require(sum(dist) == denominator, "unit mass")
    return Q(dist[0], denominator)


def scores():
    require(2*((3*e.NULL-1)/2)**3 >= 1 and e.ceiling() == e.NULL, "outward rounding")
    for r in (Q(0), Q(1, 250), Q(1, 8), Q(1, 2)):
        d = 2*r*(1-r)
        top = 0
        for i in range(9):
            for j in range(9-i):
                for k in range(9-i-j):
                    if i+j+k:
                        # i, j, k count Bell errors commuting with just X, Y, Z.
                        top = max(top, sum((1-d)**(8-b)*d**b for b in (i+j, j+k, k+i))/3)
        require(top == (1-d)**7*(1+d)/3, "best non-target eigenvalue")
        require(e.ceiling(r) >= ((1-d)**8-top)*(3*e.NULL-1)/2+top, "calibration ceiling")
    allgood = [["Z", "0"*20]]*100
    drop = [["X", "lost"]]*100
    good = e.evaluate(allgood+drop)
    require(good["peak_after"] == 100 and good["passed"] == 100 and good["trials"] == 200
            and good["crossed_one_percent"], "optional stopping and lost trials")
    require(not e.evaluate(drop+allgood)["crossed_one_percent"], "ordered scoring")
    for row in ([], [["Z", "0"]], [["A", "lost"]], [["Y", "0"*19+"2"]]):
        try:
            e.evaluate(row)
        except ValueError:
            continue
        raise AssertionError("bad dataset accepted")


def power(shots, prediction, limit):
    """Exact first-passage probability at e-value 100 under an iid model."""
    bet = e.alternative(limit)
    # At fixed n the e-value increases with the success count. Compute
    # the boundary by integer products, then retain all surviving paths.
    a, b = bet/limit, (1-bet)/(1-limit)
    count = [1]
    for n in range(1, shots+1):
        count = [x+y for x, y in zip([0]+count, count+[0])]
        while count and a**(len(count)-1)*b**(n-len(count)+1) >= 100:
            count.pop()
    # Truncate the model probability down to a millionth before evaluation.
    # A successful path remains successful if a failure changes to success.
    q = prediction.numerator*10**6//prediction.denominator
    return 1-Q(sum(m*q**k*(10**6-q)**(shots-k) for k, m in enumerate(count)), (10**6)**shots)


def verify_experiment(full):
    cases, records = group_check(), measurement_check()
    scores()
    faults = forward()
    nr = sum(map(len, faults))
    require(nr == 14*3+35*15+20, "fault locations")
    rates = [("0.0001", "0.002", "0.002"), ("0.0002", "0.003", "0.005"), ("0.0005", "0.005", "0.01")]
    results = []
    require(e.predict(0, 0, 0)["mean"] == 1, "ideal")
    for i, vals in enumerate(rates):
        row = e.predict(*vals)
        if full or not i:
            for a in e.AXES:
                require(convolve(a, faults, tuple(map(Q, vals))) == row[a], "forward vs backward")
        results.append(int(10**9*row["mean"]))
    report = {"five_source_partitions": cases, "readout_words": records, "individual_faults": nr,
              "model_pass_ppb_floor": results}
    if full:
        report["iid_power_lower_ppm"] = [
            int(10**6*power(n, e.predict(*rates[i])["mean"], e.ceiling(floor)))
            for n, i, floor in ((1000, 0, "0"), (4000, 1, "0.004"))]
        for n in (5, 55, 85):
            p = power(n, e.NULL, e.NULL)
            require(0 <= p <= Q(1, 100), "null failure rate")
    return report


if __name__ == "__main__":
    print(verify_experiment(True))
