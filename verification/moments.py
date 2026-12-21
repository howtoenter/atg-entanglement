
"""Exact second moments for small tensor networks with shared cycles.

Pairs of integers represent complex coefficients. No floating-point norm checks.
"""
from itertools import permutations, product
from math import comb

from flags import check

ZERO = (0, 0)


def plus(z, w):
    return (z[0] + w[0], z[1] + w[1])


def mul(z, w):
    return (z[0]*w[0] - z[1]*w[1], z[1]*w[0] + z[0]*w[1])


def scale(z, d):
    return (d*z[0], d*z[1])


def conj(z):
    return (z[0], -z[1])


def ip(x, y):
    z = ZERO
    for a, b in zip(x, y, strict=True):
        z = plus(z, mul(conj(a), b))
    return z


def signed_perms(d):
    return [(p, s) for p in permutations(range(d)) for s in product((-1, 1), repeat=d)]


def atomic_moment(d):
    ps = signed_perms(d)
    for a,b,c,h in product(range(d), repeat=4):
        lhs = sum(s[a]*s[c] for p,s in ps if p[a] == b and p[c] == h)
        check(lhs*d == len(ps)*int(a == c and b == h), ("atomic", d,a,b,c,h))
    return len(ps)


def network(left, right, e1, e2, external):
    """Two edges from left to right, with an open leg on each tensor."""
    p, s = e1
    q, t = e2
    out = []
    for a, b in product(range(external), repeat=2):
        v = ZERO
        for i, j in product(range(len(p)), range(len(q))):
            l = (a*len(p) + i)*len(q) + j
            r = (b*len(p) + p[i])*len(q) + q[j]
            v = plus(v, scale(mul(left[l], right[r]), s[i]*t[j]))
        out.append(v)
    return tuple(out)


def check_open_cycle():
    d, e, ext = 2, 3, 2
    left, right, left2, right2 = [
        tuple((((i+offset)**2+3*offset) % 7 - 3, (i*5+offset) % 9 - 4)
              for i in range(d*e*ext))
        for offset in (1, 3, 5, 7)
    ]
    total = 0
    observed = ZERO
    for edge1, edge2 in product(signed_perms(d), signed_perms(e)):
        x = network(left, right, edge1, edge2, ext)
        y = network(left2, right2, edge1, edge2, ext)
        observed = plus(observed, ip(x, y))
        total += 1
    predicted = mul(ip(left, left2), ip(right, right2))
    check(predicted[1] != 0, "degenerate imaginary test")
    check(scale(observed, d*e) == scale(predicted, total), "mixed complex moment")
    return total


def check_discarded():
    """A two-vertex directed cycle with a dense orthogonal decomposition.

    U + V is the identity with coefficients multiplied by 5.
    The ideal contraction has no boundary here. This test targets the moment
    identity only, so it intentionally does not require a causal ideal network.
    """
    u = ((1, 0), (0, 2), (0, -2), (1, 0))
    v = ((4, 0), (0, -2), (0, 2), (4, 0))
    y = tuple(plus(a,b) for a,b in zip(u,v,strict=True))
    check(ip(u, v) == ZERO, "orthogonal split")
    by_weight = [0, 0, 0]
    mixed = ZERO
    cross_nonzero = False
    ps = signed_perms(2)
    for s,t in product(ps, repeat=2):
        a, b, c, d = [network(x,z,s,t,1)[0] for x,z in product((u,v),repeat=2)]
        check(plus(plus(a,b),plus(c,d)) == network(y,y,s,t,1)[0], "linearity")
        summands = [a, plus(b,c), d]
        for j, term in enumerate(summands):
            by_weight[j] += mul(conj(term), term)[0]
        cross = mul(conj(b), c)
        cross_nonzero |= cross != ZERO
        mixed = plus(mixed, cross)
    check(cross_nonzero and mixed == ZERO, "orthogonality is in expectation")
    for j in range(3):
        rhs = len(ps)**2 * comb(2,j) * ip(u,u)[0]**(2-j) * ip(v,v)[0]**j
        check(4*by_weight[j] == rhs, ("binomial", j))
    return len(ps)**2


def verify_moments():
    return {
        "edge_orders": {str(d): atomic_moment(d) for d in (2,3,4)},
        "complex_open_network_assignments": check_open_cycle(),
        "orthogonal_cycle_assignments": check_discarded(),
    }


if __name__ == "__main__":
    print(verify_moments())
