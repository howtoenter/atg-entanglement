"""Check local parts of the reduction in paper/limits.pdf by exact arithmetic."""
from collections import Counter
from fractions import Fraction as F
from itertools import permutations, product
from pathlib import Path
import argparse
import json
import random
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
sys.path.insert(0, str(Path(__file__).resolve().parent))
import limits as kit
import limit_game as game


def check(ok, msg):
    if not ok:
        raise AssertionError(msg)


def mask_and_digits():
    for alphabet in ((0, 7), *kit.MASK):
        d = [(a-b) % 21 for a, b in permutations(alphabet, 2)]
        check(len(set(d)) == len(d) and 0 not in d, "distinct ordered ratios")
    for i, j, k in product(range(3), repeat=3):
        a = sum(w[v] for w, v in zip(kit.MASK, (i, j, k))) % 21
        allowed = [(i, (i+b) % 3, (i+2*b) % 3) for b in (0, 1)]
        if (i, j, k) in allowed:
            check(a == 7*allowed.index((i, j, k)), "wrong mask sum")
        else:
            check(a % 7 != 0, "extraneous masking word")

    # Carry equations by exhaustive truth table, independent of the builder.
    for a, b, c in product(range(2), repeat=3):
        extensions = [(h, s) for h, s in product(range(2), repeat=2)
                      if (a+b+c-s-2*h) % 3 == 0 and (a+b-h) % 3 < 2]
        check(extensions == [divmod(a+b+c, 2)], "adder not functional")
    for a, b, c in product(range(2), repeat=3):
        logic = kit.Logic()
        labels = [logic.bit(t) for t in (a, b, c)]
        choices = labels + [-k for k in labels] + [1, -1]
        for x in product(choices, repeat=3):
            s, h = logic.adder(*x)
            check(logic.get(s)+2*logic.get(h) == sum(map(logic.get, x)), "adder shortcut")

    # Track the residual law and verify every visible bit marginal.
    for z in range(-100, 101):
        law = {z: F(1)}
        for j in range(8):
            nxt = Counter()
            mean = F(0)
            for t, p in law.items():
                digits = [t] if j == 7 else ([0] if t % 2 == 0 else [-1, 1])
                for d in digits:
                    check(-1 <= d <= 1 and (t-d) % 2 == 0, "digit")
                    nxt[(t-d)//2] += p/len(digits)
                    mean += p*d/len(digits)
            check(mean == (F(z, 128) if j == 7 else 0), "signed digit mean")
            law = nxt
        check(law == {0: 1}, "residual carry")

    for n in (kit.NX, kit.NY):
        for w in (-1, 1):
            for i in range(n):
                for e, sector in zip((-1, 1), game.selector(w, i, n)):
                    d = [int(w == e)*((j == i)-((j-1) % n == i)) for j in range(n)]
                    t = [sum(d[:j+1]) for j in range(n)]
                    check(tuple(n*a-sum(t) for a in t) == sector, "cyclic inverse")
    for x in range(-255, 256):
        circ = kit.Logic()
        try:
            word = circ.integer(x)
        except ValueError:
            check(abs(x) > 100, "integer incorrectly rejected")
            continue
        check(abs(x) <= 100 and sum(circ.get(v) << j for j, v in enumerate(word)) ==
              x % (1 << kit.WIDTH), "integer range")

def sample(i, j, w, rng):
    """Design a feasible integral terminal record by solving two rows directly."""
    x, u, h = rng.randrange(2), rng.randrange(2), rng.randint(-1, 2)
    y, v, k = rng.randrange(2), rng.randrange(2), rng.randint(-1, 2)
    def small():
        return rng.randint(-5, 5)

    b, c, g, r, s, P, Q, q = (small() for _ in range(8))
    if j == 0:
        q = 0
    if j == 1 and y != 1:
        c = 0
    if j == 2 and y+v != 0:
        g = 0
    if j == 3:
        r = y*b+k*q
    if j == 4:
        P = y*r+k*q
    if j == 5:
        P = v*b+k*q
    if j == 6:
        a, t = v*c+k*q, small()
        s, Q = a-2*t, a-3*t
    R = (b, c, g, r, s, P, Q, q)
    b, c, g, r, s, P, Q, q = (small() for _ in range(8))
    if i == 0:
        q = 0
    if i == 1 and x != 1:
        b = 0
    if i == 2 and x+u != 0:
        g = 0
    if i == 3:
        s = x*c+h*q
    if i == 4:
        Q = x*s+h*q
    if i == 5:
        Q = u*c+h*q
    if i == 6:
        P = 3*r-2*(u*b+h*q)
    if i == 14:
        b = w-c-g
    L = [b, c, g, r, s, P, Q, q]
    if 7 <= i < 14:
        L[i-7] = R[i-7]
    return (x, u, h), (y, v, k), w, tuple(L), R, i, j


def predicate(test):
    x, y, w, L, R, i, j = test
    return game.terminal(x+sum(game.selector(w, j, kit.NY), ()),
                         y+sum(game.selector(w, i, kit.NX), ()), (w,)+L+R)


def break_row(test):
    x, y, w, L, R, i, j = test
    for k in range(8):
        altered = tuple(a+(m == k) for m, a in enumerate(L))
        for a in (x, (0, 1, 1)):
            attempt = (a, y, w, altered, R, i, j)
            if not predicate(attempt):
                return attempt
    raise AssertionError("no failing trial")


def topology(net):
    """Identify the rigid stars and check disjoint support for all pairs."""
    degree = Counter()
    used = set()
    covered = bytearray(net.d)
    covered[0] = 1
    for site, hub, v in net.links:
        check(hub >= net.row_start+len(net.rows) and 0 <= v < net.d, "hub range")
        check(v != hub and (hub, v) not in used and (v, hub) not in used,
              "overlapping links")
        used.add((hub, v))
        degree[(site, hub)] += 1
        covered[hub], covered[v] = 1, 1
    check(all(covered) and min(degree.values()) >= 2, "rigid stars")
    first = 1
    for (site, alphabet, weights, label, _), start in zip(net.registers, net.offsets):
        check(start == first and 0 <= label < len(alphabet) == len(weights)
              and min(weights) >= 0 and sum(weights) > 0, "register support")
        first += 1 + len(alphabet)*(len(alphabet)-1)
    check(first == net.row_start, "register layout")
    # Every signed copy graph must be connected using its own rows.
    for k in range(2, 2+net.variables):
        m = len(net.rows)-net.variables*5+(k-2)*5
        edges = []
        for row in net.rows[m:m+5]:
            pair = [(site, t) for site, t in enumerate(row) if t]
            check(len(pair) == 2 and pair[0][1] == -pair[1][1] and
                  abs(pair[0][1]) == k, "copy signs")
            edges.append(set(pair))
        comp = {(0, k)}
        for _ in range(5):
            for edge in edges:
                if comp & edge:
                    comp |= edge
        check(len(comp) == 6, "disconnected phase copies")

def replay(net, case, turn):
    alt = kit.logic(case)
    table = net.correction(alt, turn)
    alts = kit.registers(alt, turn)[0]
    checks = 0
    for old, new, start in zip(net.registers, alts, net.offsets):
        site, alph, _, r, _ = old
        fresh = alph[new[3]]
        length = 1+len(alph)*(len(alph)-1)
        for a in range(length):
            for b in range(a):
                phase = (a-b)*alph[r]+table[site][start+b]-table[site][start+a]
                check((phase-(a-b)*fresh) % 21 == 0, "conjugated matrix entry")
                checks += 1
    return checks


def verify(full=False):
    mask_and_digits()
    rng = random.Random(21703)
    net = kit.Network(kit.logic())
    topology(net)
    count = 0
    for w, i, j in product((-1, 1), range(kit.NX), range(kit.NY)):
        if not full and j != i % kit.NY:
            continue
        point = sample(i, j, w, rng)
        check(predicate(point), "test construction")
        other = kit.logic(point)
        check(other.relations == net.base.relations and other.visible == net.base.visible,
              "instance-dependent layout")
        count += 1
        try:
            kit.logic(break_row(point))
        except ValueError:
            pass
        else:
            raise AssertionError("constraint violation accepted")
    tests = [(14, 6, -1, 0), (6, 5, 1, 1), (7, 3, -1, 2)]
    if not full:
        tests = tests[:1]
    entries = sum(replay(net, sample(i, j, w, rng), turn) for i, j, w, turn in tests)
    return {**net.summary(), "phase_table_triples": 27, "signed_means": 201,
            "admissible_samples": count, "rejected_samples": count,
            "correction_replays": len(tests), "lower_triangle_entries": entries}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--full", action="store_true")
    print(json.dumps(verify(parser.parse_args().full), indent=2))
