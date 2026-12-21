"""Exact 3-copy success protocols for the four-qubit linear cluster state.

No numerical quantum simulator is used. Coefficients are in the integral
basis (1,z,z^2,z^3) with z = exp(pi*i/4) and z^4 = -1. Real squared norms
can have a sqrt(2) part. The code retains it until it cancels.
"""
from fractions import Fraction as Q
from itertools import permutations, product
import json

G = tuple(range(8))
HALF = tuple(range(4))
LABEL = (0, 0, 1, 1, 2, 3, 2, 3)
POWER = (0, 1, 1, 4, 2, 7, 7, 6)
ZERO = (0, 0, 0, 0)
ROOT_TWO = (0, 1, 0, -1)


def require(test, details):
    if not test:
        raise AssertionError(details)


def dot(x, y):
    return (x & y).bit_count() % 2


def add_root(a, exponent):
    i = exponent % 4
    a[i] += (-1 if exponent % 8 >= 4 else 1)


def square(a):
    """Coefficients of z times its conjugate, including cross terms."""
    out = [0]*4
    for i, x in enumerate(a):
        for j, y in enumerate(a):
            k = (i-j) % 8
            out[k % 4] += x*y*(-1 if k >= 4 else 1)
    return out


def locc():
    # Within each two-element group chi_3 has opposite signs. This makes
    # the two rows of the local outcome basis orthogonal on each group.
    for g in HALF:
        require(sorted(dot(t, 3) for t in G if LABEL[t] == g) == [0, 1], "local measurement")
    successes = 0
    mass = Q(0)
    coords = 0
    probabilities = []
    # t and u are the A,A' outcomes. v and w are the B,B' outcomes.
    for t, u, v, w in product((0, 3), repeat=4):
        ok = (t ^ u ^ v ^ w) == 0
        output = {(i, j): [0]*4 for i, j in product(HALF, repeat=2)}
        for x, y in product(G, repeat=2):
            b = y
            exponent = (4*(dot(x, y)+dot(t, x)+dot(u, x)+dot(v, b)+dot(w, b))
                        + POWER[x]-POWER[b])
            add_root(output[LABEL[x], LABEL[b]], exponent)
        norm = [sum(col) for col in zip(*(square(c) for c in output.values()))]
        require(norm[1:] == [0, 0, 0], "irrational probability")
        # Input amplitude 1/8 and four normalized two-outcome measurements.
        p = Q(norm[0], (8*4)**2)
        if ok:
            for i, j in product(HALF, repeat=2):
                sign = 1 if t == u else -1
                require(tuple(output[i, j]) == tuple(sign*k for k in ROOT_TWO),
                        ("accepted amplitude", t, u, v, w, i, j))
                coords += 1
            successes += 1
            mass += p
        probabilities.append(p)
        require(p == (Q(1, 32) if ok else Q(3, 32)), "record probability")
    require(sum(probabilities) == 1 and mass == Q(1, 4), "LOCC probability")
    return {"records": len(probabilities), "accepted": successes,
            "accepted_diagonal_entries": coords, "success": str(mass)}


def orbit_id(s, t):
    return 0 if not (s or t) else 1 if not (s and t) else 2+dot(s, t)


def orbits():
    """Verify the four mode orbits under the simultaneous linear changes and swap."""
    def lin(s, a, b, c):
        return (a if s & 1 else 0) ^ (b if s & 2 else 0) ^ (c if s & 4 else 0)

    changes = []
    for a, b, c in permutations(range(1, 8), 3):
        if a ^ b == c:
            continue
        x = [lin(i, a, b, c) for i in G]
        transposed = [dot(i, a)+2*dot(i, b)+4*dot(i, c) for i in G]
        y = [transposed.index(i) for i in G]
        require(all(dot(i, j) == dot(x[i], y[j]) for i, j in product(G, repeat=2)), "duality")
        changes.append((x, y))
    sizes = []
    for s, t in ((0, 0), (0, 1), (1, 2), (1, 1)):
        orbit = {(x[s], y[t]) for x, y in changes}
        orbit |= {(j, i) for i, j in orbit}
        require(orbit == {(i, j) for i, j in product(G, repeat=2)
                          if orbit_id(i, j) == orbit_id(s, t)}, "mode orbit")
        sizes.append(len(orbit))
    require(len(changes) == 168, "number of changes")
    return sizes


def orbit_masses(kind):
    """Evaluate the squared norm for every character-shifted input state."""
    values = [[] for _ in range(4)]
    for s, t in product(G, repeat=2):
        output = {}
        for x, y in product(G, repeat=2):
            phase = 4*(dot(x, y)+dot(x, s)+dot(y, t))
            if kind == 0:
                key = (LABEL[x], LABEL[y])
                phase += POWER[x]-POWER[y]
            else:
                key = (0, 0)
                if kind == 1:
                    phase += 2*(x.bit_count()+y.bit_count())
                else:
                    phase += 4*(int(x == 0)+int(y != 0))
            add_root(output.setdefault(key, [0]*4), phase)
        norm = [sum(col) for col in zip(*(square(c) for c in output.values()))]
        values[orbit_id(s, t)].append(norm)
    results = []
    for group in values:
        total = [sum(col) for col in zip(*group)]
        require(total[1:] == [0]*3, "nonrational orbit mean")
        results.append(Q(total[0], 64*len(group)))
    return results


def separable():
    # The action away from the repeated-letter space reduces to identity
    # after independent fourth-root phases and Pauli shifts. Check the
    # distinct weights and the character identity used in this reduction.
    signatures = {}
    for i, j in product(G, repeat=2):
        key = tuple((int(i == k)-int(j == k)) % 4 for k in G)
        signatures.setdefault(key, []).append((i, j))
        require(sum((-1)**(dot(i, x)+dot(j, x)) for x in G) == 8*int(i == j), "shift average")
    require(len(signatures) == 57 and len(signatures[(0,)*8]) == 8, "phase blocks")
    sizes = orbits()
    table = [orbit_masses(k) for k in range(3)]
    expected = [[Q(1, 2), Q(15, 14), Q(41, 42), 1],
                [8, 0, Q(8, 7), Q(8, 7)],
                [Q(25, 4), Q(1, 4), Q(9, 4), Q(1, 4)]]
    require(table == expected, ("orbit masses", table))
    weights = [Q(v, 361) for v in (336, 21, 4)]
    require(sum(weights) == 1, "outside repeated words")
    for j in range(4):
        require(sum(w*row[j] for w, row in zip(weights, table)) == 1, ("channel", j))
    success = weights[0]*table[0][0]
    require(success == Q(168, 361) < Q(7, 15), "separable success")
    return {"orbit_sizes": sizes, "means": [[str(x) for x in row] for row in table],
            "weights": list(map(str, weights)), "success": str(success),
            "separable_upper": "7/15"}


def verify_cluster():
    return {"locc": locc(), "separable": separable()}


if __name__ == "__main__":
    print(json.dumps(verify_cluster(), indent=2))
