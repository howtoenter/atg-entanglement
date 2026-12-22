"""Exact checks for the obstructions in paper/separation.pdf and paper/closure.pdf.

The qutrit calculation uses pairs of integers representing a+b*omega.
The only input from the classification of qutrit symmetries is that the
nine exhibited product symmetries exhaust the generic stabilizer.
"""
from fractions import Fraction as Q
from itertools import product, permutations
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from sep_polynomial import check


def det3(cols):
    (a, b, c), (d, e, f), (g, h, i) = cols
    return a*(e*i-f*h)-d*(b*i-c*h)+g*(b*f-c*e)


def minors(t):
    """Check the signs and full diagonal ranks after clearing denominators."""
    def tests(x, y):
        m = [[sum(x[2*i+k]*y[2*j+k] for k in range(2)) for j in range(2)] for i in range(2)]
        a, b = [sum(x[2*i+1-k]*y[2*i+k] for k in range(2)) for i in range(2)]
        return (m[0][1]-m[1][0], a+b-m[0][1]-m[1][0],
                (a-b)*(1+t*t)-2*t*(m[0][0]-m[1][1]))

    x = (t, 1, 0, t)
    r = (t, t*t+1, t*t, t)
    check(tests(x, r) == (0, 0, 0), "test vector at first seed")
    e = [tuple(int(i == j) for i in range(4)) for j in range(1, 4)]
    check(det3([tests(v, r) for v in e]) == -2*t*t, "X minor")
    check(det3([tests(x, v) for v in e]) == 2*t*t, "R minor")
    for u, v in ((2, 7), (3, 1)):
        check(tests((u, 0, 0, v), (v, 0, 0, u)) == (0, 0, 0), "balanced seed")


def add(*terms):
    return tuple(map(sum, zip(*terms)))


def mul(x, y):
    a, b = x
    c, d = y
    return a*c-b*d, a*d+b*c-b*d


def conj(x):
    a, b = x
    return a-b, -b


ONE, ZERO = (1, 0), (0, 0)
ROOTS = (ONE, (0, 1), (-1, -1))
IX = range(3)
LABELS = list(product(IX, repeat=2))


def weyl(u):
    a, b = u
    return tuple(tuple(ROOTS[j*b % 3] if i == (j+a) % 3 else ZERO for j in IX) for i in IX)


def adj(m):
    return tuple(tuple(conj(m[j][i]) for j in IX) for i in IX)


def dot(m, n):
    return tuple(tuple(add(*(mul(m[i][k], n[k][j]) for k in IX)) for j in IX) for i in IX)


def scaled_filter(u, v):
    # Eight times the local effect. The four unitaries have norm one.
    w = [weyl(u), weyl(v)]
    return tuple(tuple(add((8*int(i == j), 0), *(p[i][j] for p in w+list(map(adj, w))))
                       for j in IX) for i in IX)


def orbit(m):
    return [dot(dot(adj(weyl(u)), m), weyl(u)) for u in LABELS]


def score(a, b):
    # 64 tr[(a/24)(a/24 - b/24)] = tr[a(a-b)] / 9
    def tr_ab(x, y):
        z = dot(x, y)
        u, v = add(*(z[i][i] for i in IX))
        check(v == 0, "real inner product")
        return u
    return Q(tr_ab(a, a)-tr_ab(a, b), 9)


def qutrit():
    # Conditions before Lemma 2 of Hebenstreit, Spee and Kraus (1511.03158).
    # Strict triangle dominance excludes all the indicated phase relations.
    a, b, c = 1, 2, 4
    check(0 < a < b < c and a**3+b**3+c**3 > 3*a*b*c
          and c > a+b and b*c > a*b+a*c, "generic coefficients")
    state = {word: (0 if sum(word) % 3 else (a, b, c)[(word[1]-word[0]) % 3])
             for word in product(IX, repeat=3)}
    check(sum(v*v for v in state.values()) == 63, "seed normalization")
    for p, q in LABELS:
        for word, val in state.items():
            target = tuple((k+p) % 3 for k in word)
            check(mul((val, 0), ROOTS[q*sum(word) % 3]) == (state[target], 0),
                  "threefold symmetry")
    x = orbit(scaled_filter((1, 0), (0, 1)))
    y = orbit(scaled_filter((1, 1), (1, 2)))
    unit = tuple(tuple((8*int(i == j), 0) for j in IX) for i in IX)
    for side in (x, y):
        check(len(set(side)) == 9, "different local effects")
        for i in range(9):
            check(adj(side[i]) == side[i] and score(side[i], side[i]) == 0
                  and score(side[i], unit) == Q(4, 3), "orbit and root")
        for i, j in permutations(range(9), 2):
            check(score(side[i], side[j]) in (1, 2), "exposure")
    for i, j, k, l in product(IX, repeat=4):
        check(add(*(mul(u[i][j], v[k][l]) for u, v in zip(x, y)))
              == (9*64*int(i == j and k == l), 0), "two-site twirl")
    for i, j in product(range(9), repeat=2):
        u, v = score(x[i], x[j]), score(y[i], y[j])
        check(max(0, u+v-2*u*v) == 0, "barrier on every perfect record")


def verify_split(full):
    # Determinants have degree <= 8 after clearing 1+t^2, so these
    # distinct evaluation points also check the polynomial identities.
    for t in range(11):
        minors(t)
    if full:
        from sep_polynomial import verify
        counts = list(map(len, verify()))
    else:
        counts = None
    qutrit()
    return {"minor_samples": 11, "qutrit_operators": 9, "qutrit_barriers": 81,
            "primitive_terms": counts}


if __name__ == "__main__":
    print(verify_split(True))
