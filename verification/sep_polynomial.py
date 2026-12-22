"""Two integer constructions of the primitive polynomials for the SEP bound.

The first uses 4-column minors and the second expands the matrix determinant
itself after clearing both rotation denominators. No external dependencies.
Run directly, or see sep_bound.py for the subsequent sign certificate.
"""
from collections import defaultdict
from functools import lru_cache
from itertools import combinations, product
from math import comb, prod


def check(condition, reason):
    if not condition:
        raise AssertionError(reason)


# Pack monomial exponents in base 16. Every intermediate here is a product
# of at most four matrix entries of degree <= 2 in each variable, or the
# square of a four-column minor with at most one root per side per column.
UNIT = tuple(16**i for i in range(13))


def powers(monomial):
    return tuple(monomial // k % 16 for k in UNIT)


def combine(*terms):
    out = defaultdict(int)
    for scale, poly in terms:
        for k, v in poly.items():
            out[k] += scale * v
    return {k: v for k, v in out.items() if v}


def multiply(p, q):
    out = defaultdict(int)
    for i, v in p.items():
        for j, w in q.items():
            out[i+j] += v*w
    return {k: v for k, v in out.items() if v}


# Variables in the first expansion are the four square roots on each side,
# cos(alpha), sin(alpha), cos(beta), sin(beta), and c. The two eigenframes
# are [e0,e1] and [(cos,sin),(-sin,cos)].
def bracket(a, b, k):
    if a == b:
        return 0, 0
    if a > b:
        s, m = bracket(b, a, k)
        return -s, m
    if a//2 == b//2:
        return 1, 0
    if a == 0:
        return 1, UNIT[k+1] if b == 2 else UNIT[k]
    return (-1, UNIT[k]) if b == 2 else (1, UNIT[k+1])


@lru_cache(None)
def minor(directions):
    """Determinant of four product columns by the two bracket products."""
    a, b = zip(*directions)
    out = defaultdict(int)
    for sign, (i, j) in ((1, (2, 1)), (-1, (1, 2))):
        factors = (bracket(a[0], a[i], 8), bracket(a[j], a[3], 8),
                   bracket(b[0], b[j], 10), bracket(b[i], b[3], 10))
        signs, exponents = zip(*factors)
        out[sum(exponents)] += sign*prod(signs)
    return {k: v for k, v in out.items() if v}


def squared_minor(columns):
    out = defaultdict(int)
    for terms in product(*columns):
        directions, signs, exponents = zip(*terms)
        for k, v in minor(directions).items():
            out[k + sum(exponents)] += v*prod(signs)
    sq = multiply(out, out)
    for j in (8, 10):
        # Complete the degree to four using cos^2 + sin^2 = 1.
        new = defaultdict(int)
        for k, v in sq.items():
            d = k//UNIT[j] % 16 + k//UNIT[j+1] % 16
            check(d in (0, 2, 4), "angular degree of minor")
            h = (4-d)//2
            for a in range(h+1):
                new[k + 2*a*UNIT[j] + 2*(h-a)*UNIT[j+1]] += v*comb(h, a)
        sq = {k: v for k, v in new.items() if v}
    return sq


def weight(u, v):
    """Coefficient of the product projector with local eigenvectors u,v."""
    a, b, c = UNIT[u], UNIT[4+v], UNIT[12]
    if u//2 != v//2:
        return {2*(a+b)+c: 1}
    return {2*(a+b): 1, 2*(UNIT[u^1]+b)+c: 1, 2*(a+UNIT[4+(v^1)])+c: 1}


def binet():
    directions = list(product(range(4), repeat=2))
    output = []
    for degree, label in ((0, 0), (1, 0), (1, 1), (2, 0), (2, 1)):
        acc = defaultdict(int)
        j = 2*label
        # Two extra columns, each a signed sum in the same eigenframe.
        extra = ((((j, j), 1, UNIT[j]+UNIT[j+4]),
                  ((j+1, j+1), 1, UNIT[j+1]+UNIT[j+5])),
                 (((j, j+1), 1, UNIT[j]+UNIT[j+5]),
                  ((j+1, j), -1, UNIT[j+1]+UNIT[j+4])))
        for chosen in combinations(directions, 4-degree):
            base = tuple(((uv, 1, 0),) for uv in chosen)
            f = combine(*((1, squared_minor(base + part)) for part in combinations(extra, degree)))
            if f:
                for u, v in chosen:
                    f = multiply(f, weight(u, v))
                for k, val in f.items():
                    acc[k] += val
        output.append({k: v for k, v in acc.items() if v})
    return output


# Independent expansion. Now the last four variables after the roots are
# tan(alpha), tan(beta), c and z. Multiply the entire matrix by
# L=(1+tan^2(alpha))(1+tan^2(beta)) before taking its determinant.
def block(side, label):
    i = 4*side + 2*label
    x, y, t = 2*UNIT[i], 2*UNIT[i+1], UNIT[8+side]
    if label == 0:
        return [[{x: 1, x+2*t: 1}, {}], [{}, {y: 1, y+2*t: 1}]]
    return [[{x: 1, y+2*t: 1}, {x+t: 1, y+t: -1}],
            [{x+t: 1, y+t: -1}, {x+2*t: 1, y: 1}]]


def adj(x):
    return [[x[1][1], combine((-1, x[0][1]))],
            [combine((-1, x[1][0])), x[0][0]]]


def shift(poly, exponent):
    return {k+exponent: v for k, v in poly.items()}


def matrix(label):
    X, Y = [[block(side, i) for i in range(2)] for side in range(2)]
    J = [[0, 1], [-1, 0]]
    r = sum(UNIT[2*label+j] for j in (0, 1, 4, 5))
    radical = [r+2*a*UNIT[8]+2*b*UNIT[9] for a, b in product(range(2), repeat=2)]

    def entry(row, col):
        x, y = divmod(row, 2)
        u, v = divmod(col, 2)

        def tensor(p, q):
            return multiply(p[x][u], q[y][v])

        direct = combine(*((1, tensor(X[i], Y[i])) for i in range(2)))
        cross = combine(*((1, tensor(p, q)) for i in range(2) for p, q in
                          ((X[i], Y[1-i]), (adj(X[i]), Y[i]), (X[i], adj(Y[i])))))
        plane = combine((1, tensor(X[label], Y[label])),
                        (1, {k: J[x][u]*J[y][v] for k in radical}))
        return combine((1, direct), (1, shift(cross, UNIT[10])), (1, shift(plane, UNIT[11])))

    return [[entry(i, j) for j in range(4)] for i in range(4)]


def determinant(a):
    # Each subset of columns stores its minor on the initial rows.
    prev = {0: {0: 1}}
    for row in range(4):
        now = {}
        for mask, val in prev.items():
            for col in range(4):
                if (mask >> col) & 1:
                    continue
                index = mask | (1 << col)
                sign = (-1)**((mask >> col).bit_count())
                now[index] = combine((1, now.get(index, {})), (sign, multiply(val, a[row][col])))
        prev = now
    return prev[15]


def verify():
    polys = binet()
    D, n0, n1, m0, m1 = polys
    for i in range(2):
        expected = defaultdict(int)
        for degree, poly in enumerate((D, (n0, n1)[i], (m0, m1)[i])):
            for k, v in poly.items():
                e = powers(k)
                check(sum(e[:4]) == sum(e[4:8]) == 8 and e[8]+e[9] == e[10]+e[11] == 4,
                      "primitive homogeneity")
                # Evaluate both cosine arguments at 1, keeping the tangents.
                key = sum(UNIT[h]*e[h] for h in range(8))
                key += e[9]*UNIT[8] + e[11]*UNIT[9] + e[12]*UNIT[10] + degree*UNIT[11]
                expected[key] += v
        for t in UNIT[8:10]:
            expected = multiply(expected, {0: 1, 2*t: 2, 4*t: 1})
        check(len(expected) == 96354 and determinant(matrix(i)) == expected,
              f"two expansions disagree for label {i}")
    check(list(map(len, polys)) == [15272, 8569, 8569, 2077, 2077], "primitive sizes")
    return polys


if __name__ == "__main__":
    print("D, N0, N1, M0, M1 sizes", *map(len, verify()))
