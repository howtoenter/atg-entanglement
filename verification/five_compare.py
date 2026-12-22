"""Comparison operators for the positive sign of a visible weight-five check.

Three forms appear in the physical plane census. The first test uses two
quadratics, the second uses 2 x 2 Gram matrices, and the last keeps a
coherent extra data bit and uses exterior powers of 4 x 4 matrices. All
tests are integer inequalities. No singular value calculation is used.
"""
from __future__ import annotations

from functools import lru_cache
from itertools import combinations, permutations

import numpy as np

from five_codes import cmul, conj, groups, ket, projector
from five_labs import Quad, V, sq
from magic import require

M = np.array([[142, 48, 48, 116], [48, 77, 36, 138],
              [48, 36, 77, 138], [116, 138, 138, 342]], dtype=np.int64)
SCALE = 100
TRACE = Quad(2082, 0, SCALE)
MASS = 10+6*sq(V)
CAP = TRACE/(4*MASS)
SINGLE = Quad(20756, 0, 1000)/(4*MASS)


def scalar_comparison():
    """The lone slot is at A or B. Clear the two denominators."""
    r, t, z = [Quad(k, 0, 1000) for k in (12730, 2306, 3414)]
    c = 3*sq(V)
    require(4*MASS*SINGLE == r+2*t+z and t > r*c/9 and t > z*c and 9/r+1/z < 1,
            "dominant columns")
    for m, n, a, b, d, e, u in ((9, 1, r, t, t, z, Quad(7767, 0, 10000)),
                                (c, c, t, z, r, t, Quad(2233, 0, 10000))):
        # m*x/(a*x+b) + n/(d*x+e) <= u on x>=0.
        A, B, C = u*a*d-m*d, u*(b*d+a*e)-m*e-n*a, u*b*e-n*b
        require(A > 0 and C > 0 and (B >= 0 or sq(B) < 4*A*C), "crossed terms")


def parity(p):
    return (-1)**sum(x > y for i, x in enumerate(p) for y in p[i+1:])


def comparison_matrix():
    for k in range(1, 5):
        det = 0
        for p in permutations(range(k)):
            z = parity(p)
            for i, j in enumerate(p):
                z *= int(M[i, j])
            det += z
        require(det > 0, "positive definite comparison")
    require(TRACE*SCALE == int(M.diagonal() @ np.array([9, 3, 3, 1])), "comparison mass")


# Ring arrays have initial axes (real/imag, rational/radical). Scalars
# without the complex coordinate are stored with leading dimension two.
def ring(x):
    return np.stack([x, np.zeros_like(x)], axis=1)


def bound(x, ceiling):
    require(x.dtype == np.int64 and np.max(np.abs(x), initial=0) <= ceiling,
            f"coefficient exceeds {ceiling}")
    return x


def mul(x, y, op=np.multiply):
    # The wrappers below are called only for the small dimensions here.
    # Bound before forming products, including accumulation in the dot.
    k = 1 if op is np.multiply else x.shape[-1]
    a = int(np.max(np.abs(x), initial=0))
    b = int(np.max(np.abs(y), initial=0))
    require(6*k*a*b < 2**61, "ring product range")
    p, q = x[:, 0], x[:, 1]
    u, v = y[:, 0], y[:, 1]
    return np.stack([cmul(p, u, op)+2*cmul(q, v, op),
                     cmul(p, v, op)+cmul(q, u, op)], axis=1)


def tp(x):
    return x.swapaxes(-1, -2)


def exterior(x, k):
    """k-th compound matrix, using the minor definition."""
    if k == 1:
        return x
    ids = np.array(list(combinations(range(x.shape[-1]), k)))
    out = 0
    for p in permutations(range(k)):
        v = x[..., ids[:, 0, None], ids[None, :, p[0]]]
        for i in range(1, k):
            v = mul(v, x[..., ids[:, i, None], ids[None, :, p[i]]])
        out = out+parity(p)*bound(v, 2**54)
    return out


def signs(z):
    """Nonnegative in the chosen real embedding. Use big integers on tails."""
    a, b = z
    if int(np.max(np.abs(z), initial=0)) >= 2**30:
        a, b = a.astype(object), b.astype(object)
    return np.asarray(np.where(a >= 0, (b >= 0) | (a*a >= 2*b*b),
                               (b > 0) & (a*a <= 2*b*b)), dtype=bool)


def rsquare(z):
    a, b = bound(z, 2**30)
    return np.stack([a*a+2*b*b, 2*a*b])


def trace_pair(x, y, paired=False):
    """Real part of the sum of entrywise products, optionally all pairs."""
    a = x.reshape(2, 2, len(x[0, 0]), -1)
    b = y.reshape(2, 2, len(y[0, 0]), -1)
    if not paired:
        return mul(a, tp(b), np.matmul)[0]
    z = mul(a, b)[0]
    bound(z, (2**62-1)//z.shape[-1])
    return z.sum(-1)


def scalar(z):
    return Quad(int(z[0]), int(z[1]))


@lru_cache(None)
def attachments(n):
    """Gram matrices after projecting the columns |s> d_s (and a free bit).

    d_0=(1+sqrt(2),sqrt(2)-1), d_1=(1,1). Any scalar multiplying the
    input effect can be dropped. Use trace division only as a hash key.
    """
    a = np.array([[1, -1, 0, 0], [0, 0, 1, 1]], dtype=np.int64)
    b = np.array([[1, 1, 0, 0], [0, 0, 0, 0]], dtype=np.int64)
    v = np.zeros((2, 2, 2**(n-1), 2**n), dtype=np.int64)
    v[0] = [np.kron(np.eye(2**(n-2), dtype=np.int64), t) for t in (a, b)]
    raw = np.stack([projector(n, g) for k in range(n-2, n+1) for g in groups(n, k)], axis=1)
    v = v[:, :, None]
    x = mul(mul(v, ring(raw), np.matmul), tp(v), np.matmul)
    bound(x, 64)
    keep = {}
    for i, m in enumerate(x.transpose(2, 0, 1, 3, 4)):
        r, s = map(int, m[0].trace(axis1=-2, axis2=-1))
        if not r and not s:
            continue
        norm = r*r-2*s*s
        # m / Tr m has numerator m times the algebraic conjugate of Tr m.
        z = np.stack([r*m[:, 0]-2*s*m[:, 1], r*m[:, 1]-s*m[:, 0]])
        h = np.append(z, norm)
        h = h//(np.gcd.reduce(h)*(1 if norm > 0 else -1))
        keep.setdefault(h.tobytes(), i)
    x = x[:, :, list(keep.values())]
    ranks = np.zeros(len(keep), dtype=np.int64)
    for k in range(1, x.shape[-1]+1):
        t = exterior(x, k).trace(axis1=-2, axis2=-1)
        require(not t[1].any() and np.all(signs(t[0])), "Gram trace")
        ranks += np.any(t[0] != 0, axis=0)
    require(len(keep) == {2: 39, 3: 1173}[n] and min(ranks) >= 1, "compression count")
    return x, ranks


@lru_cache(None)
def slices():
    g = np.stack([ket(3, z) for z in groups(3, 3)], axis=1)
    require(g.shape == (2, 1080, 8), "three-qubit rays")
    return g


def flatten_weights(g, lookup):
    """Multiply g by 1 or sqrt(2)-1 according to the parity of s,t."""
    return np.stack([g*(1-2*lookup), g*lookup], axis=1)


def response(x, y, g, m):
    """Trace of the comparison at all pairs of effects.

    g has shape (real/imag, list of CD contractions, row labels,
    column labels). m is the real comparison matrix on the joint labels.
    """
    d = x.shape[-1]
    a = g.reshape(2, -1, d*d)
    h = cmul(tp(conj(a)), a)*m
    h = h.reshape(2, d, d, d, d).transpose(0, 1, 3, 2, 4).reshape(2, d*d, d*d)
    u = x.reshape(2, 2, -1, d*d)
    t = mul(u, ring(h), np.matmul)
    return trace_pair(t, y)


def sandwich(n, y):
    # tr(X N* Y N^T) in entrywise pairing notation. The usual PSD
    # product uses the transpose of this second factor.
    a = n[:, :, None]
    return mul(mul(conj(a), y, np.matmul), tp(a), np.matmul)


def ordinary():
    """D has one slot. Dephase i and optimize the two slices separately."""
    x, _ = attachments(2)
    x2 = exterior(x, 2)
    bits = np.array([[0, 1], [1, 0]], dtype=np.int64)
    grid = 1000
    worst = 0
    for j in range(1080):
        g = slices()[:, j].reshape(2, 2, 2, 2)
        den = bound(response(x, x, g, M), 600000)
        parts = []
        for k in range(2):
            if not g[:, k].any():
                parts.append(0)
                continue
            n = flatten_weights(g[:, k], bits)
            w = sandwich(n, x)
            p = bound(trace_pair(x, w), 6000)
            q = bound(trace_pair(x2, exterior(w, 2)), 2**20)
            require(np.all(signs(q)), "negative determinant")
            rhs = 4*(SCALE*grid)**2*q
            # Test grid*100*(p+2 sqrt(q)) <= l*den without division.
            def ok(l):
                z = l*den-(SCALE*grid)*p
                return np.all(signs(z)) and np.all(signs(rsquare(z)-rhs))
            lo, hi = -1, grid
            require(ok(hi), "single-slice bound")
            while hi-lo > 1:
                l = (lo+hi)//2
                if ok(l):
                    hi = l
                else:
                    lo = l
            parts.append(hi)
        worst = max(worst, sum(parts))
    require(worst <= grid, "two-slice bound")
    return worst


def ray_id(g):
    u = g.reshape(2, -1)
    n = (u*u).sum(0)
    j = n.argmax()
    t = cmul(u, conj(u[:, j, None]), np.multiply)
    require(n[j] > 0 and not (t % n[j]).any(), "unnormalized ray")
    return tuple((t//n[j]).reshape(-1).tolist())


def neighbors(g, two):
    """Exact symmetries of the coherent comparison.

    Write E_st for the matrix in r,beta. E_11=Z E_00 Z and E_01=Z E_10 Z.
    Apply U_s=Z^s U Z^s to the first bit, or the analogous V_t to the
    second. For two CD components require U X U^dagger proportional to X.
    """
    r, b = np.indices((2, 2))
    q = r ^ b
    e = g.reshape(2, 2, 2, 2)[:, r, q, :]
    z = np.diag([1, -1]).astype(np.int64)
    x = z[::-1]*np.array([1, -1])
    eye = np.eye(2, dtype=np.int64)
    zero = np.zeros_like(eye)
    if two:
        ops = [(x, zero), (z, zero), (eye, x)]
    else:
        ops = [(x+z, zero), (np.diag([1, 0]), np.diag([0, 1]))]
    a, c = e[..., 0], e[..., 1]
    pairs = [(tp(a), z@tp(c)@z), (a, -c), (conj(a), conj(c))]
    for u in map(np.stack, ops):
        pairs.append((cmul(u, a), cmul(z@u@z, c)))
        pairs.append((cmul(a, tp(u)), cmul(c, tp(u))))
    for left, right in pairs:
        y = np.empty((2, 2, 2, 2), dtype=np.int64)
        y[:, r, q, 0], y[:, r, q, 1] = left, right
        yield ray_id(y)


def orbits(two):
    rays = {ray_id(g): g for g in slices().transpose(1, 0, 2)}
    require(len(rays) == 1080, "duplicate CD ray")
    todo = set(rays)
    while todo:
        initial = min(todo)
        todo.remove(initial)
        stack = [initial]
        size = 0
        while stack:
            k = stack.pop()
            size += 1
            for dest in neighbors(rays[k], two):
                require(dest in rays, "symmetry outside stabilizer list")
                if dest in todo:
                    todo.remove(dest)
                    stack.append(dest)
        yield rays[initial], size


def radical_nonnegative(a, b, d):
    """Sign of a + b sqrt(d), for d >= 0 and all three in Q(sqrt(2))."""
    if b == 0 or d == 0:
        return a >= 0
    if a >= 0:
        return b >= 0 or sq(a) >= sq(b)*d
    return b > 0 and sq(a) <= sq(b)*d


def nuclear(p, q, r, s, d):
    """Test (sum sqrt(lambda))^2 <= d using the elementary symmetric sums.

    y=sum_{i<j} sqrt(lambda_i lambda_j) solves
    y^2=q+2 sqrt((p+2y)(r+2y sqrt(s)))-2 sqrt(s).
    The RHS is nonnegative and concave on y>=0. If q>0 its value
    at zero is positive. Thus testing the supersolution x suffices.
    """
    require(min(p, q, r, s) >= 0, "elementary symmetric coefficient")
    x = (d-p)/2
    if x < 0 or q == 0:
        return x >= 0
    y = sq(x)-q
    return (radical_nonnegative(y, Quad(2), s)
            and radical_nonnegative(sq(y)+4*s-4*d*r, 4*y-8*d*x, s))


def coherent_test(g, two, data):
    x, ranks, compounds = data
    r, a, b, t = np.indices((2, 2, 2, 2))
    q, parity_bit, slot = r ^ b, a ^ t, (2*a+t).reshape(16)
    h = M[np.ix_(slot, slot)]
    rays = g.reshape(2, 2, 2, 2)
    e = np.stack([(1-2*q*t)*rays[:, r ^ k, q, parity_bit]
                  for k in (0, int(two))], axis=1).reshape(2, 2, 4, 4)
    n = flatten_weights(e[:, 0], parity_bit.reshape(4, 4))
    nr = max(k for k in range(1, 5) if exterior(n, k).any())
    den = bound(response(x, x, e, h), 2**27)
    w = sandwich(n, x)
    p = bound(trace_pair(x, w), 2**20)
    rank = np.minimum(np.minimum.outer(ranks, ranks), nr)
    # Cauchy on the nonzero singular values.
    i, j = np.where(~signs(den-SCALE*rank*p))
    if not len(i):
        return 0, 0
    val, gap = den[:, i, j], den[:, i, j]-SCALE*p[:, i, j]
    require(np.all(signs(gap)), "trace exceeds comparison")
    w2 = exterior(w, 2)
    c = bound(trace_pair(compounds[2][:, :, i], w2[:, :, j], paired=True), 2**35)
    # Cauchy on their pairwise products, exact at rank two.
    k = rank[i, j]
    require(np.all(signs(c)), "second symmetric coefficient")
    last = np.flatnonzero(~signs(rsquare(gap)-2*SCALE**2*k*(k-1)*c))
    if not len(last):
        return len(i), 0
    require(np.all(k[last] > 2), "two-root test")
    ii, jj = i[last], j[last]
    small = np.unique(jj)
    index = np.searchsorted(small, jj)
    higher = []
    for degree in (3, 4):
        v = exterior(w[:, :, small], degree)
        higher.append(trace_pair(compounds[degree][:, :, ii], v[:, :, index], paired=True))
    for l, u in enumerate(last):
        require(nuclear(scalar(p[:, i[u], j[u]]), scalar(c[:, u]),
                        scalar(higher[0][:, l]), scalar(higher[1][:, l]),
                        scalar(val[:, u])/SCALE), "coherent trace norm")
    return len(i), len(last)


def coherent():
    x, ranks = attachments(3)
    # At rank one M/100 >= w w^T suffices. The stronger inequality with
    # 4/3 gives domination after dephasing one binary label as well.
    lower = [[Quad(int(y), 0, SCALE) for y in row] for row in M]
    v = (Quad(1), V, V, Quad(1))
    for k in range(1, 5):
        det = Quad(0)
        for p in permutations(range(k)):
            t = Quad(parity(p))
            for i, j in enumerate(p):
                t *= lower[i][j]-Quad(4, 0, 3)*v[i]*v[j]
            det += t
        require(det > 0, "rank-one comparison")
    require(np.bincount(ranks).tolist() == [0, 516, 602, 12, 43], "compressed rank counts")
    keep = ranks > 1
    x, ranks = x[:, :, keep], ranks[keep]
    data = x, ranks, {i: exterior(x, i) for i in (2, 3, 4)}
    tests = tails = 0
    sizes = []
    for two in (True, False):
        classes = list(orbits(two))
        sizes.append(len(classes))
        require(sum(n for _, n in classes) == 1080, "CD coverage")
        for g, _ in classes:
            t, s = coherent_test(g, two, data)
            tests += t
            tails += s
    require(sizes == [38, 12], "coherent orbits")
    return {"orbits": sizes, "effects_of_rank_at_least_two": len(ranks),
            "second_coefficient_tests": tests, "higher_order_tests": tails}


def verify():
    scalar_comparison()
    comparison_matrix()
    worst = ordinary()
    return {"ordinary_grid_1000": worst, **coherent(),
            "lone_A_or_B": SINGLE.coeffs(), "lone_D": CAP.coeffs()}


if __name__ == "__main__":
    print(verify())
