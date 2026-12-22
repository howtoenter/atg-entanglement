"""Exact Pauli-measurement recursion for the second outcome in gap.pdf.

This is an upper bound for recovery, not an optimization restricted to a
particular circuit. All target overlaps are unnormalized. Two conjugate
embeddings bound the integer ranges used in the max/sum recursion.
"""
from __future__ import annotations

from functools import lru_cache

import numpy as np

from five_codes import cliffords, cmul, codes, conj, refinements
from five_labs import BITS, PRICES, Quad, mass, sq
from magic import require, subspaces

# Store SCALE*q = a+b sqrt(2) by a*DEN+b*NUM. For |b| < DEN/2 on
# each side of a comparison this preserves order exactly: the difference
# between the integer and its exact scaled value is < 1/2, and two
# distinct pairs cannot tie. Both embeddings of each partial score are
# bounded in absolute value by 16 times the total squared norm (< 1024)
# after clearing the price denominator. The largest factor is
# 6+abs(-3-4 sqrt(2)) < 16.
SCALE = 8192
NUM, DEN = 768398401, 543339720
LIMIT = 16*SCALE*1024
require(NUM**2-2*DEN**2 == 1 and LIMIT < DEN//2, "integer packing")


def unpack(t):
    t = int(t)
    b = (t*pow(NUM, -1, DEN)+DEN//2) % DEN-DEN//2
    a = (t-b*NUM)//DEN
    require(a*DEN+b*NUM == t and max(abs(a), abs(b)) <= LIMIT, "score range")
    return Quad(a, b, SCALE)


def normalize(rows, squared, unit):
    """Factor rows into a unit-phase pattern and the squared entry modulus.

    The patterns are flat because the construction uses stabilizer tensors.
    The squared modulus is stored in units of 1/unit, with zero for a zero row.
    """
    a = rows.reshape(2, -1, 8)
    mag = (a*a).sum(0)
    first = mag.argmax(1)
    c = a[:, np.arange(len(first)), first]
    norm = mag.max(1)
    d = np.maximum(norm, 1)
    z = cmul(a, conj(c[:, :, None]), np.multiply)
    require(np.all(z % d[:, None] == 0), "ray phase")
    z //= d[:, None]
    require(np.all((z*z).sum(0) <= 1), "nonflat projected ray")
    s = np.broadcast_to(squared, rows.shape[1:-1]).reshape(-1)
    require(np.all((unit*norm) % s == 0), "ray denominator")
    return z, unit*norm//s


def identify(a):
    """Return distinct patterns plus the index of each input row."""
    b, ids = np.unique(a.transpose(1, 0, 2).reshape(-1, 16), axis=0, return_inverse=True)
    return b.reshape(-1, 2, 8).transpose(1, 0, 2), ids.reshape(-1)


def tabulate_cliffords(a, na, d, nd):
    i, x, y = np.array(BITS, dtype=np.int64).T
    u, m = cliffords(1)
    f, nf = cliffords(2)
    # Each choice of relative Clifford is a ket. Conjugating the entire
    # contracted scalar leaves its squared modulus invariant.
    ua = cmul(a[:, :, None, :, :], u[:, None, :, :, :])
    ab = cmul(ua[:, :, None], a.swapaxes(-1, -2)[:, None, :, None])
    nab = na[:, None, None]*na[None, :, None]*m[None, None, :]
    cd = cmul(u[:, None], d.swapaxes(-1, -2)[:, :, None])
    ncd = nd[:, None]*m[None, :]
    g = cd[..., 0, 2*x+y]+(1-2*i)*cd[..., 1, 4+2*x+y]
    gu, gs = normalize(g, ncd, 4)
    au, asq = normalize(ab[..., 2*i+x, 2*i+y], nab, 8)
    fu, fsq = normalize(f[..., 2*i+x, 2*i+y], nf, 8)
    left, gi = identify(gu)
    right, ui = identify(np.concatenate([au, fu], axis=1))
    require(left.shape == right.shape == (2, 1081, 8), "ray coverage")
    ai, fi = np.split(ui, [len(asq)])
    require(max(gs) <= 16 and max(asq) <= 8 and max(fsq) <= 8, "entry range")
    return (left, right, gi.reshape(-1, 24), gs.reshape(-1, 24),
            ai.reshape(-1, 24), asq.reshape(-1, 24), fi, fsq)


def norm_kernels(a, d):
    """Real bilinear forms for the terminal projected squared norms.

    Actual effects use denominators 2, 2 and 4. j is traced at C.
    """
    i, x, y = np.array(BITS, dtype=np.int64).T

    def restrict(t, k):
        return t[:, :, k[:, None], k[None, :]]

    def compress(t):
        z = np.concatenate([t[0], t[1]], axis=1).reshape(t.shape[1], 128)
        u, ids = np.unique(z, axis=0, return_inverse=True)
        return u, ids.reshape(-1)

    ab = cmul(restrict(a, 2*i+x)[:, :, None], restrict(a, 2*i+y)[:, None], np.multiply)
    sign = 1-2*(i[:, None] ^ i[None, :])
    cd = restrict(d, 2*x+y)+sign*restrict(d, 4+2*x+y)
    u, ai = compress(ab.reshape(2, 900, 8, 8))
    v, di = compress(conj(cd))
    unit = np.eye(4, dtype=np.int64)
    both = unit[(2*i+x)[:, None], (2*i+x)[None, :]]*unit[(2*i+y)[:, None], (2*i+y)[None, :]]
    return u, v, ai, di, both


def projected_masses(kernels, w):
    ab, cd, ai, di, identity = kernels
    a, b = w
    # Encode the 64 pair products before performing the linear contraction.
    h = DEN*(np.outer(a, a)+2*np.outer(b, b))+NUM*(np.outer(a, b)+np.outer(b, a))
    t = (cd*np.tile(h, (2, 1)).reshape(128)) @ ab.T
    pairs = t[di[:, None], ai[None, :]].reshape(1260, 30, 30)
    free = (cd[:, :64] @ (identity*h).reshape(-1))[di]
    require(np.all(pairs >= 0) and np.all(free >= 0), "negative mass")
    return pairs*(SCALE//16), free*(SCALE//4)


def weighted_kernel(left, right, w):
    # Dot products have real and imaginary coefficients between -80 and
    # 80. Their squared moduli, even after the largest rescaling below,
    # stay within int64. All matrix operations are on integer arrays.
    u, v = [cmul(left*row, right.swapaxes(-1, -2)) for row in w]
    return (SCALE//256)*((u*u+2*v*v).sum(0)*DEN+2*(u*v).sum(0)*NUM)


def terminal_scores(tables, w):
    left, right, gi, gs, ai, a_scale, fi, f_scale = tables
    z = weighted_kernel(left, right, w)
    f = np.zeros(len(z), dtype=np.int64)
    # Max over the full-rank A,B alternatives, ignoring duplicated rays.
    m = np.zeros(right.shape[1], dtype=np.int64)
    np.maximum.at(m, fi, f_scale)
    f[:] = (z*m).max(1)
    full = (f[gi]*gs).max(1)
    # Chunked maxima keep the memory bound small.
    best = np.empty((len(z), 900), dtype=np.int64)
    for j in range(0, len(z), 32):
        rows = z[j:j+32]
        best[j:j+32] = (rows[:, ai]*a_scale).max(2)
    pair = np.empty((1260, 900), dtype=np.int64)
    for j in range(0, len(pair), 32):
        part = slice(j, j+32)
        pair[part] = (best[gi[part]]*gs[part, :, None]).max(1)
    return pair.reshape(1260, 30, 30), full


@lru_cache(None)
def affine_tests():
    """51 nonempty affine supports and 35 restricted unitary moduli."""
    supports = {tuple(j for j in range(8) if s >> (j ^ i) & 1)
                for r in range(4) for s in subspaces(3, r) for i in range(8)}
    u, d = cliffords(2)
    i, x, y = np.array(BITS, dtype=np.int64).T
    z = 4*(u[:, :, 2*i+x, 2*i+y]**2).sum(0)//d[:, None]
    patterns = {tuple(map(int, row)) for row in np.unique(z, axis=0)}
    require(len(supports) == 51 and len(patterns) == 35, "affine or Clifford supports")
    for p in patterns:
        require(len(set(p)-{0}) <= 1, "nonuniform support")
    return sorted(supports), sorted(patterns)


def cd_cap(w):
    # Round *up* on a dyadic grid. For p_j=4|U_j|^2 flat on support,
    # (sum_L w_j |U_j|)^2 = max(p)/4 times the supported sum squared.
    supports, patterns = affine_tests()
    limit = Quad(1, 0, 4)
    for s in supports:
        n = mass(w[i] for i in s)
        if n == 0:
            continue
        for p in patterns:
            v = sum((w[i] for i in s if p[i]), Quad(0))
            limit = max(limit, max(p)*sq(v)/(32*n))
    den = SCALE//4
    lo, hi = 0, den
    while hi-lo > 1:
        mid = (lo+hi)//2
        if Quad(mid, 0, den) < limit:
            lo = mid
        else:
            hi = mid
    require(limit <= Quad(hi, 0, den) <= 1, "support ceiling")
    return hi


@lru_cache(None)
def build():
    la, a, na, pa = codes(2)
    ld, d, nd, pd = codes(3)
    require([g[1] for g in la] == [s*p for p in range(1, 16) for s in (1, -1)],
            "sibling order")
    return tabulate_cliffords(a, na, d, nd), norm_kernels(pa, pd), refinements(ld)


def allow_ab(scores):
    """Also allow measuring A or B now, in either order. Index 0 is full."""
    w = scores[..., 1:, 1:]
    base = w.shape[:-2]
    a = w.reshape(base+(15, 2, 30)).sum(-2).max(-2)
    b = w.reshape(base+(30, 15, 2)).sum(-1).max(-1)
    scores[..., 0, 1:] = np.maximum(scores[..., 0, 1:], a)
    scores[..., 1:, 0] = np.maximum(scores[..., 1:, 0], b)
    for r in (scores[..., 0, 1:], scores[..., 1:, 0]):
        t = r.reshape(base+(15, 2)).sum(-1).max(-1)
        scores[..., 0, 0] = np.maximum(scores[..., 0, 0], t)
    return scores


def bellman(pair, full, opts):
    s = np.zeros((1260, 31, 31), dtype=np.int64)
    s[:, 1:, 1:] = pair
    s[:, 0, 0] = full
    allow_ab(s)
    # One signed Pauli at D. Its 15 possible successors each have two signs.
    t = allow_ab(s[opts].sum(2).max(1))
    # No check yet at D. The first measurement has 63 choices.
    u = allow_ab(t.reshape(63, 2, 31, 31).sum(1).max(0))
    return unpack(u[0, 0])


def at_price(q, n, price):
    """Positive part of d*q - (a+b sqrt(2))*n in the packed embedding."""
    a, b, d = price.coeffs()
    score = d*q-a*n
    if b:
        # NUM is its own inverse modulo DEN. Recover both coefficients
        # of n, then encode sqrt(2)*n exactly.
        y = (n % DEN*(NUM % DEN)+DEN//2) % DEN-DEN//2
        x = (n-y*NUM)//DEN
        require(np.max(abs(y)) < SCALE*1024 and np.max(abs(x)) < SCALE*1024, "mass range")
        score -= b*(2*y*DEN+x*NUM)
    return np.maximum(0, score)


def solve(w):
    require(all(z.d == 1 and max(abs(z.a), abs(z.b)) <= 10 for z in w), "input range")
    total = 2*mass(w)
    require(total < 1024 and Quad(total.a, -total.b) < 1024, "two-embedding bound")
    arrays = np.array([(z.a, z.b) for z in w], dtype=np.int64).T
    tables, norms, opts = build()
    pair, full = terminal_scores(tables, arrays)
    pn, fn = projected_masses(norms, arrays)
    require(np.all(2*pair <= pn) and np.all(full <= fn), "terminal Schmidt bounds")
    require(np.all(pn[:, 0:2, 0:2].sum((1, 2)) == fn), "resolved mass")
    require(np.all(np.ptp(fn[opts].sum(2), axis=1) == 0), "D mass")
    cap = cd_cap(w)
    # Include rank loss at either pair of endpoints, even before deciding
    # which checks will be made. These bounds are proportional to mass.
    pair = np.maximum(pair, pn//4)
    full = np.maximum(full, fn//(SCALE//4)*cap)
    return [bellman(at_price(pair, pn, z), at_price(full, fn, z), opts)/(total*z.d)
            for z in PRICES]
