"""Exact tests of the symmetry spectra, full measurement trees and round counts.

Only integer arithmetic is used. The exhaustive support comparison acts on
all sets in the stated small character groups, including sets that might
not be realized by any particular physical seed.
"""
from functools import lru_cache
from itertools import product
import json
from math import lcm, prod
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
import rounds


def check(ok, name):
    if not ok:
        raise AssertionError(name)


def mul(a, b):
    """Multiply x+y sqrt(3) represented by the integer pair (x,y)."""
    return a[0]*b[0]+3*a[1]*b[1], a[0]*b[1]+a[1]*b[0]


def pair_spectrum(n):
    # The three amplitudes are (n^2, n, i). Compute all nine traces of
    # W tensor W^* on the pair reduction, * denoting adjoint. The four
    # real parameters below give twice the real and imaginary parts in
    # Z[sqrt(3)]. Common positive denominator (n^4+n^2+1)^2 is suppressed.
    weights, phase = (n*n, n, 1), (0, 0, 1)
    out = {}
    for u, v in product(range(3), repeat=2):
        ra = rb = ia = ib = 0
        for k in range(3):
            j = (k+u) % 3
            power = (v*(u-k)) % 3
            a, b = ((2, 0), (-1, 1), (-1, -1))[power]  # a + i b sqrt(3)
            t = (a, 0, 0, b)
            for _ in range((phase[k]-phase[j]) % 4):
                t = (-t[2], -t[3], t[0], t[1])
            d = weights[k]*weights[j]
            ra, rb, ia, ib = [x+d*y for x, y in zip((ra, rb, ia, ib), t)]
        whole, root = ra*ra+ia*ia+3*(rb*rb+ib*ib), 2*(ra*rb+ia*ib)
        check(whole % 4 == root % 4 == 0, "exact squared modulus")
        out[u, v] = (whole//4, root//4)
    for a, b in out:
        check(out[a, b] == out[-a % 3, -b % 3], "opposite labels")
    natural = (out[0, 0], out[0, 1], out[1, 0], out[1, 1], out[1, 2])
    f = n**6+n**4+n**2
    check(natural == (((n**4+n**2+1)**2, 0), (n**8-n**6-n**2+1, 0),
                      (f-2*n**3, 0), (f+n**3, -n**5-n**4), (f+n**3, n**5+n**4)),
          "explicit Weyl spectra")
    return natural


def distinct_spectra(m):
    values = {(1, 0)}
    for j in range(m):
        spectrum = pair_spectrum(5+j)
        values = {mul(x, y) for x in values for y in spectrum}
        check(len(values) == 5**(j+1) and (0, 0) not in values, "tensor spectrum collision")
    return len(values)


def filters(word, j):
    """Eight times the diagonal filter effect at site j, zero based."""
    weight = (2, -1, -1)
    return 8+weight[word[j]]+(weight[(word[j]+word[j-1]) % 3] if j else 0)


def shift(word, j, a):
    return word[:j]+((word[j]+a) % 3,)+word[j+1:]


def tree(m):
    """Propagate the full vector as (squared magnitude, phase exponent).

    The common branch denominator after j steps is the seed denominator
    times 24^j, including the probability of each public trit.
    """
    words = list(product(range(3), repeat=m))
    for j in range(m):
        for w in words:
            diagonal = [filters(shift(w, j, a), j) for a in range(3)]
            check(min(diagonal) > 0 and sum(diagonal) == 24, "Kraus completeness")
    start = {}
    for x, y in product(words, repeat=2):
        d = tuple((b-a) % 3 for a, b in zip(x, y))
        z = tuple((-a-b) % 3 for a, b in zip(x, y))
        amp = prod(((5+i)**4, (5+i)**2, 1)[k] for i, k in enumerate(d))
        start[x, y, z] = amp, d.count(2) % 4
    norm = prod(3*(n**4+n*n+1) for n in range(5, 5+m))
    check(sum(a for a, _ in start.values()) == norm, "input norm")
    target = {k: (a*prod(filters(k[j % 2], j) for j in range(m)), e)
              for k, (a, e) in start.items()}
    check(sum(a for a, _ in target.values()) == norm*8**m, "target norm")

    def step(j, state):
        if j == m:
            check(state == target, "terminal phase or amplitude")
            return 1
        leaves = 0
        for u in range(3):
            out = {}
            for key, (a, e) in state.items():
                k = tuple(shift(w, j, u) for w in key)
                out[k] = a*filters(k[j % 2], j), e
            check(sum(a for a, _ in out.values()) == norm*8**(j+1), "branch mass")
            leaves += step(j+1, out)
        return leaves
    return step(0, start)


def schedules(orders, n):
    """Independent enumeration by subgroup actions on phase labels."""
    group = list(product(*(range(d) for d in orders)))
    denom = lcm(*orders)
    pairs = []
    for g in group[1:]:
        h = tuple(-a % d for a, d in zip(g, orders))
        if g <= h:
            pairs.append({g, h})
    # Twirling by one element keeps a set of local conjugate pairs.
    # Every subgroup twirl is the intersection of these masks.
    masks = {(1 << len(pairs))-1}
    for g in group:
        keep = 0
        for k, pair in enumerate(pairs):
            if all(sum(a*b*(denom//d) for a, b, d in zip(g, h, orders)) % denom == 0
                   for h in pair):
                keep |= 1 << k
        masks |= {x & keep for x in masks}

    @lru_cache(None)
    def best(state):
        if not any(state):
            return 0
        vals = []
        for mask in masks:
            t = tuple(x & mask for x in state)
            if sum(a != b for a, b in zip(t, state)) == 1:
                r = best(t)
                if r is not None:
                    vals.append(1+r)
        return min(vals, default=None)

    supports = [[z for k, pair in enumerate(pairs) if mask >> k & 1 for z in sorted(pair)]
                for mask in range(1 << len(pairs))]
    hits = 0
    for state in product(range(len(supports)), repeat=n):
        data = {str(i): supports[a] for i, a in enumerate(state)}
        check(rounds.solve(orders, data)["minimum_rounds"] == best(state), "reverse search")
        hits += 1
    return hits


def verify(full):
    m = 7 if full else 4
    n = 4 if full else 2
    for j in range(1, m+1):
        result = rounds.solve(**rounds.chain(j))
        check(result["minimum_rounds"] == j and result["broadcast_order"] ==
              ["AB"[a % 2] for a in range(j)], "optimal speakers")
    check(not rounds.solve(**rounds.qutrit())["attainable_in_closure"], "qutrit obstruction")
    check(json.loads((ROOT/"examples/ternary-rounds.json").read_text()) == rounds.chain(3),
          "chain input")
    total = schedules((4,), 3)
    if full:
        total += schedules((3, 3), 3) + schedules((2, 2, 2), 2)
    return {"support_instances": total, "distinct_products": distinct_spectra(m),
            "full_state_triples": n, "complete_records": tree(n)}


if __name__ == "__main__":
    print(verify(True))
