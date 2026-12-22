"""Exact dynamic simulation of the five-T programs.

Run from the repository root with Python 3.10+. Only the OpenQASM subset
used here is recognized. All amplitudes are integer polynomials in the
eighth root w, modulo w^4+1, with a power of sqrt(2) in the denominator.
The classical register starts at zero. A measured wire remains available.
"""
from __future__ import annotations

from collections import Counter, defaultdict
from fractions import Fraction as Q
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
ONE = (1, 0, 0, 0)
POS = {
    "five_grid": [(1, 1), (1, 0), (2, 1), (3, 2), (0, 1),
                  (0, 2), (1, 2), (2, 2), (2, 0), (3, 1)],
    "five_all": [(1, 1), (0, 1), (2, 1), (2, 3), (1, 0), (1, 2),
                 (0, 2), (1, 3), (0, 3), (2, 2), (0, 0)],
}
# Wires per party, flag count, preparation, per-record gate counts, path bit.
META = {"five_t": ("AABBCDDDABBDD", 7, 5, (16, 16), 5),
        "five_grid": ("AABBCDDDAB", 4, 7, (14, 14), 3),
        "five_all": ("AABBCDDDDBA", 7, 5, (13, 12), 2),
        "five_split": ("AABBCDDDDBA", 8, 5, (13, 12), 2),
        "five_reuse": ("AABBCDDDAB", 6, 7, (14, 14), 3)}
POS["five_reuse"] = POS["five_grid"]
POS["five_split"] = POS["five_all"]


def require(value, msg):
    if not value:
        raise ArithmeticError(msg)


def parse(name):
    code = (ROOT/"circuits"/(name+".qasm")).read_text(encoding="utf8")
    code = re.sub(r"//[^\n]*", "", code)
    statements = [s.strip() for s in re.sub(r"([{};])", r"\1\n", code).splitlines() if s.strip()]
    labs, nf, pre, counts, flag = META[name]
    require(statements[:4] == ["OPENQASM 3.0;", 'include "stdgates.inc";',
                               f"qubit[{len(labs)}] q;", f"bit[{nf}] f;"], "declarations")
    active = []
    ops = []
    after = False
    for line in statements[4:]:
        if line == "barrier q;":
            require(not active, "conditional barrier")
            after = True
            continue
        if line == "}":
            active.pop()
            continue
        match = re.fullmatch(r"if \((!?)f\[(\d+)\]\) \{", line)
        if match:
            require(after and int(match[2]) < nf, "flag read")
            active.append((int(match[2]), int(not match[1])))
            continue
        match = re.fullmatch(r"f\[(\d+)\] = measure q\[(\d+)\];", line)
        if match:
            wires = (int(match[2]),)
            op, write = "measure", int(match[1])
            require(after and write < nf, "flag write")
        else:
            match = re.fullmatch(r"(cx|cz|h|x|z|t|tdg|s|sdg) q\[(\d+)\](?:, q\[(\d+)\])?;", line)
            require(match, line)
            op, write = match[1], None
            wires = tuple(int(i) for i in match.groups()[1:] if i is not None)
            require(len(set(wires)) == len(wires) == 1+int(op in ("cx", "cz")), line)
        require(max(wires) < len(labs), "invalid wire")
        if after:
            require(len({labs[i] for i in wires}) == 1, "crossed the handoff boundary")
        if name in POS and len(wires) == 2:
            a, b = (POS[name][q] for q in wires)
            require(sum(abs(x-y) for x, y in zip(a, b)) == 1, "grid distance")
        ops.append((tuple(active), op, wires, write, after))
    require(after and not active, "control block")
    require(sum(len(w) == 2 and not a for _, _, w, _, a in ops) == pre, "preparation")
    return ops


def gate(state, op, wires):
    result = defaultdict(lambda: [0]*4)
    bit = 1 << wires[-1]
    for label, amp in state.items():
        if op == "h":
            moves = ((label & ~bit, 0), (label | bit, 4*int(bool(label & bit))))
        elif op in ("cx", "x"):
            moves = ((label ^ (bit if op == "x" or label >> wires[0] & 1 else 0), 0),)
        else:
            p = {"t": 1, "tdg": -1, "s": 2, "sdg": -2, "z": 4, "cz": 4}[op]
            moves = ((label, p if all(label >> j & 1 for j in wires) else 0),)
        for out, shift in moves:
            values = result[out]
            for j, val in enumerate(amp):
                power = (j+shift) % 8
                values[power % 4] += val if power < 4 else -val
    return {k: tuple(v) for k, v in result.items() if any(v)}


def simulate(name):
    ops = parse(name)
    labs, nf, _, counts, flag = META[name]
    branches = [(0, 0, 0, 0, Counter(), {0: ONE})]
    for tests, op, wires, write, after in ops:
        new = []
        for f, mask, h, n, t, state in branches:
            if any((f >> i & 1) != b for i, b in tests):
                new.append((f, mask, h, n, t, state))
                continue
            if op == "measure":
                require(not mask >> write & 1, "overwrote a flag")
                for value in range(2):
                    sub = {k: v for k, v in state.items() if (k >> wires[0] & 1) == value}
                    if sub:
                        new.append((f | value << write, mask | 1 << write, h, n, t, sub))
            else:
                if op in ("t", "tdg"):
                    require(after, "magic before handoff")
                    t = t + Counter([labs[wires[0]]])
                new.append((f, mask, h+(op == "h"), n+(len(wires) == 2), t, gate(state, op, wires)))
        branches = new
    require(len(branches) == len({f for f, *_ in branches}), "duplicate record")
    for f, mask, h, n, t, state in branches:
        path = f >> flag & 1
        written = nf
        if name in ("five_all", "five_split") and not path:
            written = 5
        elif name == "five_split" and not f & 32:
            written = 7
        elif name == "five_reuse" and not path:
            written = 4
        require(mask == (1 << written)-1, "missing flag")
        extra = 2 if name == "five_split" and f & 32 else 0
        require(n == counts[path]+extra and t == Counter("ABBDD"), "gate count")
        require(len({k >> 6 for k in state}) == 1, "output entangled with garbage")
        yield f, path, h, {k & 63: v for k, v in state.items()}


def square(amp):
    a, b, c, d = amp
    return a*a+b*b+c*c+d*d, a*b+b*c+c*d-a*d


def metrics(h, state):
    aligned = [v for k, v in state.items() if not ((k ^ (k >> 2)) & 3) and not ((k ^ (k >> 1)) & 16)]
    hit = square([sum(v[j] for v in aligned) for j in range(4)])
    mass = [square(v) for v in state.values()]
    return tuple(Q(sum(v[j] for v in mass), 2**h) for j in range(2)), tuple(Q(t, 8 << h) for t in hit)


def accept(name, flags):
    if name == "five_all":
        return True
    bit = {"five_t": 5, "five_grid": 3, "five_reuse": 5, "five_split": 7}[name]
    return not (flags >> bit & 1)


def audit(name):
    hist, totals = Counter(), Counter()
    for f, path, h, state in simulate(name):
        p, q = metrics(h, state)
        keep = accept(name, f)
        hist[path, keep] += 1
        for i in range(2):
            totals["p", i] += p[i]
            totals["q", i] += q[i]
            if keep:
                totals["keep", i] += p[i]
                totals["hit", i] += q[i]
            if not path:
                totals["first", i] += p[i]
                totals["first_hit", i] += q[i]
        if name in ("five_all", "five_split"):
            r, s = f >> 5 & 1, f >> 4 & 1
            if not path:
                a, b, m = 9, 0, 16
            elif not r:
                a, b, m = 1, 0, 32
            elif name == "five_all":
                a, b, m = 9, 4*(-1)**s, 32
            else:
                a, b, m = (8 if keep else 1), 0, 32
            require(q == (Q(2*a+2*b, 128*m), Q(a+2*b, 128*m)), "individual score")
            if path:
                require(all(not k & 10 and not ((k ^ (k >> 1)) & 16) for k in state),
                        "two reset qubits and aligned CD")
                if r and name == "five_split":
                    require(tuple((2 if keep else 4)*t for t in q) == p, "parity split")
        if name == "five_reuse" and path and keep:
            require(tuple(2*t for t in q) == p, "recovered Bell pair")

    def coeff(k):
        return tuple(Q(totals[k, i]) for i in range(2))

    require(coeff("p") == (1, 0), "total probability")
    if name in ("five_all", "five_split"):
        require(coeff("first") == (Q(1, 2), Q(-1, 16)), "two paths")
        require(coeff("first_hit") == (Q(18, 128), Q(9, 128)), "first score")
        require(coeff("q") == (Q(38, 128), Q(19, 128)), "unconditional optimum")
        fp, fq = (1, 0), coeff("q")
        counts = (16, 64, 0)
        if name == "five_split":
            fp, fq = (Q(30, 32), Q(-1, 32)), (Q(18, 64), Q(9, 64))
            counts = (16, 64, 32)
    else:
        fp, fq = (Q(1, 2), Q(-1, 8)), (Q(1, 8), Q(1, 16))
        require(coeff("first") == fp and coeff("first_hit") == fq, "ready score")
        counts = (64, 0, 64) if name == "five_t" else (8, 0, 8)
        if name == "five_reuse":
            fp, fq = (Q(6, 8), Q(-1, 8)), (Q(4, 16), Q(1, 16))
            counts = (8, 16, 8)
    require(hist == Counter({(0, True): counts[0], (1, True): counts[1], (1, False): counts[2]}),
            "complete record counts")
    require(coeff("keep") == fp and coeff("hit") == fq, "frontier vertex")
    return {"branches": sum(hist.values()), "accepted_branches": sum(counts[:2]),
            "p": list(map(str, coeff("keep"))), "pF": list(map(str, coeff("hit")))}


def verify():
    return {name: audit(name) for name in META}


if __name__ == "__main__":
    print(verify())
