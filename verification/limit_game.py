"""Exact local tests for the finite terminal set in paper/limits.pdf.

No quantum network or full branch product is enumerated. Check the two
first splits, every pair of selected rows, the dyadic subroutine and its
completion on independent integer coordinates. Run with --full for longer
trajectories. The general obstruction is proved separately in the paper.
"""
from collections import Counter
from fractions import Fraction as F
from itertools import product
import argparse
import json

K = 16
BOUND = 100
NX, NY = 15, 7
ZERO = (0,) * 8
SIGNS = (-1, 1)


def check(ok, msg):
    if not ok:
        raise AssertionError(msg)


def mixture(point, branches):
    """Positive or zero masses with exactly the specified barycenter."""
    check(all(len(pt) == len(point) and p >= 0 for p, pt in branches), "branch")
    check(sum(p for p, _ in branches) == 1, "mass")
    check(all(sum(p * pt[i] for p, pt in branches) == orig
              for i, orig in enumerate(point)), "barycenter")


def selector(w, j, n):
    """Two vectors. Only the vector of sign w differs from zero."""
    return tuple(tuple((n * (t == j) - 1) * (e == w)
                       for t in range(n)) for e in SIGNS)


def rows_x(X, L, R, w):
    x, u, h = X
    b, c, g, r, s, P, Q, q = L
    return (q, (1-x)*b, (x+u)*g,
            s-x*c-h*q, Q-x*s-h*q, Q-u*c-h*q,
            3*r-P-2*(u*b+h*q),
            *(L[j]-R[j] for j in range(7)), b+c+g-w)


def rows_y(Y, R):
    y, v, k = Y
    b, c, g, r, s, P, Q, q = R
    return (q, (1-y)*c, (y+v)*g,
            r-y*b-k*q, P-y*r-k*q, P-v*b-k*q, 3*s-2*Q-v*c-k*q)


def terminal(X, Y, C):
    """The finite predicate on integers, including the two selectors."""
    A, ZX = X[:3], X[3:]
    B, ZY = Y[:3], Y[3:]
    w, L, R = C[0], C[1:9], C[9:]
    if (len(R) != 8 or w not in SIGNS or
            any(int(x) != x or abs(x) > BOUND for x in (*X, *Y, *C))):
        return False
    if not (0 <= A[0] <= 1 and 0 <= A[1] <= 1 and -1 <= A[2] <= 2
            and 0 <= B[0] <= 1 and 0 <= B[1] <= 1 and -1 <= B[2] <= 2):
        return False
    for z, rows, n in [(ZX, rows_y(B, R), NY), (ZY, rows_x(A, L, R, w), NX)]:
        if not any(row == 0 and z == sum(selector(w, j, n), ())
                   for j, row in enumerate(rows)):
            return False
    return True


def anchor(tag, t):
    """An exit and the positive-sign witness. G denotes the origin."""
    if tag == "B":
        return (1, (3*t-t*t)/2, 0), (t, t*t, 0), (1, 0, 0, t, 0, t*t, 0, 0)
    if tag == "C":
        return (t, t*t, 0), (1, 3*t-2*t*t, 0), (0, 1, 0, 0, t, 0, t*t, 0)
    check(tag == "G", "anchor")
    return (0, 0, 0), (0, 0, 0), (0, 0, 1, 0, 0, 0, 0, 0)


def outer(t):
    x, y = (t, t*t, 0), (t, t*t, 0)
    half = (t/2, t*t/4, 0)
    B, C = anchor("B", t), anchor("C", t/2)
    p = t/(2-t)
    check(B[1] == y and C[0] == half, "unchanged coordinate")
    mixture(x, [(p, B[0]), (1-p, half)])
    mixture(y, [(p, C[1]), (1-p, half)])


def scalar_row(z, h, b, q):
    return b, q, z*b+h*q

def corners(point, ranges):
    """Round free coordinates separately to the two endpoints."""
    for val, (lo, hi) in zip(point, ranges, strict=True):
        check(lo <= val <= hi, "box")
        if lo != hi:
            p = F(val-lo, hi-lo)
            mixture((val,), [(1-p, (lo,)), (p, (hi,))])
    return product(*(set(pair) for pair in ranges))


def integer_exit(z, h, b, q):
    """Only z, h can still be outside the third site."""
    if z not in (-1, 0, 1):
        check(b == 0, "a moving scalar still has a coefficient")
        for u in corners([z], [(0, 1)]):
            check(scalar_row(u[0], h, b, q) == scalar_row(z, h, b, q),
                  "free scalar")
            yield from integer_exit(u[0], h, b, q)
        return
    check(h in (-1, 0, 1, 2), "auxiliary grid")
    for B, Q in corners((b, q), [(-K, K)] * 2):
        yield z, h, B, Q, z*B+h*Q


def dyadic(z, b0, stats):
    """Yield an affordable superset of leaves. Verify all intermediate means."""
    b, h = b0, 0
    cost, loops = F(0), 0
    check(abs(b) <= 1 and -1 <= z <= 1, "bad initial scalar")
    while b and z not in (-1, 0, 1):
        check(0 < z < 1 and h in (0, 1), "recursion range")
        k = int(z > F(1, 2))
        delta = abs(z-k)
        cost += delta
        loops += 1
        check(cost <= 5 and loops <= 10000, "doubling budget")
        rho = F(z-k, 2*h-1)
        p = delta*abs(b)/K
        B = b/(1-p)
        Q = rho*B
        mask = K if Q > 0 else -K
        kept = scalar_row(z, h, B, Q)
        mixture(scalar_row(z, h, b, 0),
                [(p, scalar_row(z, h, 0, -mask)), (1-p, kept)])
        yield from integer_exit(z, h, 0, -mask)
        z1, h1 = 2*z-k, 1-h
        mixture((z, h), [(F(1, 2), (k, 3*h-1)), (F(1, 2), (z1, h1))])
        check(scalar_row(k, 3*h-1, B, Q) == kept ==
              scalar_row(z1, h1, B, Q), "orthogonal move")
        yield from integer_exit(k, 3*h-1, B, Q)
        p = abs(Q)/K
        B2 = B/(1-p)
        mixture(kept, [(p, scalar_row(z1, h1, 0, mask)),
                       (1-p, scalar_row(z1, h1, B2, 0))])
        yield from integer_exit(z1, h1, 0, mask)
        check(F(1, abs(B2)) == F(1, abs(b0))-2*cost/K and
              abs(B2) <= F(8, 3), "reciprocal drift")
        z, h, b = z1, h1, B2
    stats["subroutines"] += 1
    stats["doubling_steps"] += loops
    stats["longest_recursion"] = max(stats["longest_recursion"], loops)
    yield from integer_exit(z, h, b, 0)

# Scalar rows 3..6. For each, indices in the site triple and in the
# witness copy, followed by the eliminated coordinate(s) of that copy.
INDICES = {"X": [(0, 1, (4,)), (0, 4, (6,)), (1, 1, (6,)), (1, 0, (5,))],
           "Y": [(0, 0, (3,)), (0, 3, (5,)), (1, 0, (5,)), (1, 1, (4, 6))]}


def scalar_checks(side, j, positions, values, stats):
    """Test the affine reconstruction for each selected scalar row."""
    use, coeff, targets = INDICES[side][j-3]
    z, b = positions[use], values[coeff]
    leaves = set(dyadic(z, b, stats))
    if j == 6 and side == "X":
        free = list(corners([values[3]], [(-1, 1)]))
    elif j == 6:
        free = list(corners([values[4]-values[6]], [(-2, 2)]))
    else:
        free = [(0,)]

    def complete(a, t):
        if j != 6:
            return (a,)
        if side == "X":
            return (3*t-2*a,)
        return (a-2*t, a-3*t)

    t = values[3] if side == "X" else values[4]-values[6]
    check(complete(z*b, t) == tuple(values[k] for k in targets),
          "affine elimination")
    for (Z, H, B, Q, A), (T,) in product(leaves, free):
        pos, v = [0, 0, H], list(ZERO)
        pos[use] = Z
        v[coeff], v[7] = B, Q
        if side == "X" and j == 6:
            v[3] = T
        for target, u in zip(targets, complete(A, T), strict=True):
            v[target] = u
        check(all(int(x) == x and abs(x) <= BOUND for x in v), "terminal grid")
        stats["largest_coordinate"] = max(stats["largest_coordinate"], *map(abs, v))
        stats["reconstructed_cases"] += 1
        eq = rows_x(pos, v, ZERO, 1) if side == "X" else rows_y(pos, v)
        check(eq[j] == 0, "active equation")
    return tuple(pos), tuple(v)


def elementary(side, j, pos, v, w):
    """Return a representative grid point after the nonscalar splits."""
    m = [0] * 8
    a = [0] * 3
    if j == 1:  # (1-x)b or (1-y)c
        idx = int(side == "Y")
        if v[idx]:
            check(pos[0] == 1, "endpoint")
            a[0], m[idx] = 1, w
    elif j == 2 and v[2]:
        check(pos[:2] == (0, 0), "G endpoint")
        a[0], m[2] = pos[0], w
    elif j == NX-1:
        check(sum(v[:3]) == w, "normalization row")
        m[:3] = v[:3]
    return tuple(a), tuple(m)


def exercise(tag, t, stats):
    A, B, V = anchor(tag, t)
    check(not any(rows_x(A, V, V, 1)) and not any(rows_y(B, V)), "activation")
    mixture((0,) * 17, [(F(1, 2), (w,) + tuple(w*x for x in V)*2) for w in SIGNS])
    for w in SIGNS:
        v = tuple(w*x for x in V)
        pool = {}
        for side, pos in (("X", A), ("Y", B)):
            n = NX if side == "X" else NY
            choices = []
            for j in range(n):
                if 3 <= j <= 6:
                    choices.append(scalar_checks(side, j, pos, v, stats))
                else:
                    choices.append(elementary(side, j, pos, v, w))
            pool[side] = choices
        for i, j in product(range(NX), range(NY)):
            X, L = pool["X"][i]
            Y, R = pool["Y"][j]
            if 7 <= i < 14:
                L = tuple(R[a] if a == i-7 else 0 for a in range(8))
            full_X = X + sum(selector(w, j, NY), ())
            full_Y = Y + sum(selector(w, i, NX), ())
            check(terminal(full_X, full_Y, (w,) + L + R), "paired row")
            stats["paired_row_samples"] += 1
    stats["outer_exits"] += 1

def verify(full=False):
    stats = Counter()
    for n, w in product((NX, NY), SIGNS):
        mixture((0,)*(2*n), [(F(1, n), sum(selector(w, j, n), ())) for j in range(n)])
        for j in range(n):
            a, b = selector(w, j, n)
            check(all((1+w)*l == (1-w)*r == 0 for l, r in zip(a, b)), "sign")
            check(all(1+a[k]+b[k] == n*(j == k) for k in range(n)), "selection")
    check(anchor("G", F(0))[:2] == ((0, 0, 0),)*2, "origin")
    for tag in ("B", "G"):
        exercise(tag, F(0), stats)
    depth = 32 if full else 6
    for n in range(2, 2+depth):
        t = F(1, 2**n)
        outer(t)
        exercise("B", t, stats)
        exercise("C", t/2, stats)
    stats["outer_pairs"] = depth
    return dict(stats)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--full", action="store_true", help="use 32 dyadic scales")
    print(json.dumps(verify(parser.parse_args().full), indent=2))
