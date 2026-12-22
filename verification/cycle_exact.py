"""The 12-level GHZ construction over Z[w], w a primitive fifth root.

All effects at A and B are scaled by 6. A matrix entry is a tuple of
four integers on 1,w,w^2,w^3. No numerical eigendecompositions occur.
"""
from fractions import Fraction as Q
from itertools import product
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import infinite as kit

D = 12
IV = range(D)
IJ = list(product(IV, repeat=2))


def check(ok, why):
    if not ok:
        raise AssertionError(why)


def canonical(values):
    a, b, c, d, e = values
    return a-e, b-e, c-e, d-e


def power(n):
    return canonical(int(j == n % 5) for j in range(5))


def add(*terms):
    return tuple(map(sum, zip(*terms)))


def scale(n, x):
    return tuple(n*t for t in x)


def mul(a, b):
    c = [0]*5
    for i, x in enumerate(a):
        for j, y in enumerate(b):
            c[(i+j) % 5] += x*y
    return canonical(c)


def matrix(site, value):
    """Scaled average for an integer, or vertex for three labels."""
    ans = {(i, j): scale(6*int(i == j), power(0)) for i, j in IJ}
    for i in range(site, 6, 2):
        indices = (i, (i+1) % 6, i+6)
        k = value if type(value) is int else 3*value[i//2]
        for a, b in product(range(3), repeat=2):
            if a != b:
                ans[indices[a], indices[b]] = add(
                    scale(3-k, power(0)), scale(k, power((a-b)*(1 if site == 0 else -2))))
    return ans


def diagonal_action(m, phases, sign):
    return {(a, b): mul(x, power(sign*(phases[b]-phases[a]))) for (a, b), x in m.items()}


def minor():
    """A 12 by 12 minor of the product symmetry diagonals, w -> 3 mod 11."""
    check(pow(3, 5, 11) == 1, "root of unity")
    u = [kit.phases(a, b) for k, l in kit.EXITS for a, b in product(kit.trios(k), kit.trios(l))]
    rows = [[pow(3, v[i]-v[6+(i+j) % 6], 11) for i in range(6) for j in (1, 2)]
            for v in u]
    det = 1
    for i in IV:
        pivot = next((t for t in range(i, D) if rows[t][i]), None)
        check(pivot is not None, "singular minor")
        if pivot != i:
            rows[i], rows[pivot] = rows[pivot], rows[i]
            det = -det
        det = det * rows[i][i] % 11
        for j in range(i+1, D):
            q = rows[j][i]*pow(rows[i][i], -1, 11)
            rows[j] = [(x-q*y) % 11 for x, y in zip(rows[j], rows[i])]
    check(det == 1, "ordered minor")
    return det


def verify(full):
    e = [(k, l) for k, l in product(range(4), repeat=2) if (k+2*l) % 5 == 2]
    check(set(e) == set(kit.EXITS) and len(e) == 4, "four projected points")
    for pos in (0, 1):
        check({s[pos] for s in e} == set(range(4)), "injective projection")
    labels = list(product((0, 1), repeat=3))
    target = [matrix(0, (0, 0, 0)), matrix(1, (0, 0, 1))]
    initial = [matrix(0, 1), matrix(1, 1)]
    # A and B have disjoint off-diagonal supports. C is unit diagonal
    # and every entry above its diagonal is nonzero.
    z = (0, 0, 0, 0)
    for a, b in (target, initial):
        check(all(i == j or a[i, j] == z or b[i, j] == z for i, j in IJ),
              "GHZ normalization")
    c = [[Q(1) if i == j else Q((1+i)*(1+j), 169) for j in IV] for i in IV]
    check(len(set(sum(x) for x in c)) == D, "row sums distinguish vertices")
    check(all(1-Q(i*i, 169) > 0 for i in range(1, 13)), "positive diagonal remainder")

    terminal = []
    for a, b in product(labels, repeat=2):
        try:
            u = kit.phases(a, b)
        except ValueError:
            check((sum(a), sum(b)) not in e, "incorrectly rejected labels")
            continue
        check((sum(a), sum(b)) in e and len(u) == D, "accepted labels")
        x, y = diagonal_action(target[0], u, 1), diagonal_action(target[1], u, -1)
        check(x == matrix(0, a) and y == matrix(1, b), "wrong terminal effects")
        terminal.append((a, b, x, y))
    check(len(terminal) == 12, "number of exits")

    # All binary stages change only the named party, using equal weights.
    for j, p in enumerate(kit.PIVOTS):
        exit_pair, nxt = kit.EXITS[j], kit.PIVOTS[(j+1) % 4]
        side = j % 2
        other = 1-side
        check(exit_pair[other] == p[other] == nxt[other], "unchanged party")
        check(exit_pair[side] in (0, 3) and exit_pair[other] in (1, 2), "trit party")
        pa, ex, ne = [matrix(side, point[side]) for point in (p, exit_pair, nxt)]
        check(all(scale(2, pa[i]) == add(ex[i], ne[i]) for i in IJ), "binary matrix split")
        for pos in (0, 1):
            leaves = [t[pos+2] for t in terminal if tuple(map(sum, t[:2])) == exit_pair]
            avg = matrix(pos, exit_pair[pos])
            check(len(leaves) == 3 and all(add(*(l[i] for l in leaves)) == scale(3, avg[i])
                                          for i in IJ), "trit matrix split")
    if full:
        # Reconstruct the entire AB effect without multiplying local
        # probabilities for the two sites independently. The exit weights
        # are (8,4,2,1)/45 per triple, conditional on this cycle succeeding.
        for i, j in product(IJ, repeat=2):
            ans = add(*(scale(2**(3-kit.EXITS.index((sum(a), sum(b)))), mul(x[i], y[j]))
                        for a, b, x, y in terminal))
            check(ans == scale(45, mul(initial[0][i], initial[1][j])),
                  "joint terminal resolution")
    length = 256 if full else 12
    cut = sum(kit.optimal_tail(r) for r in range(length))
    check(cut+2*kit.optimal_tail(length) == 3, "tail sum")
    for r in range(2, length+1):
        check(kit.optimal_tail(r-1)-kit.optimal_tail(r) == Q(1, 2**(r-1)), "termination law")
    return {"all_label_words": 64, "successful_words": len(terminal),
            "full_joint_entries": D**4 if full else None, "tail_terms": length,
            "symmetry_minor_mod_11": minor()}


if __name__ == "__main__":
    print(verify(True))
