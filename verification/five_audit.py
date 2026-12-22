"""Numerical audit of the two large five-T calculations, separate from the proof.

Generate stabilizer vectors by affine supports and quadratic phases. Obtain
frames and input codes by splitting four-qubit vectors, without generating
Clifford groups. Recompute recovery by directly contracting the frames.
Check the two first-sign matrix tests on all 1080 rays without orbit
reduction, using actual singular values for the nontrivial inequalities.

Needs only NumPy. This is a cross-check for implementation and transcription
errors. The integer proof and the logical reductions are in gap.pdf S18–S22.
"""
from __future__ import annotations

import argparse
from functools import lru_cache
from itertools import combinations, product
import json
from pathlib import Path

import numpy as np

T = np.sqrt(2.)
TOL = 2e-10
REF = Path(__file__).with_name("five_bounds.json")


def check(ok, why):
    if not ok:
        raise ArithmeticError(why)


def adj(m):
    return m.swapaxes(-1, -2).conj()


@lru_cache(None)
def affine_rays(n):
    """Every nonempty affine support, one basis, and all quadratic phases."""
    size = 2**n
    rays = []
    for k in range(n+1):
        labels = np.array(list(product(range(2), repeat=k)), dtype=int)
        exponents = [labels[:, i] for i in range(k)]
        exponents.extend(2*labels[:, i]*labels[:, j] for i, j in combinations(range(k), 2))
        coeff = product(*([range(4)]*k+[range(2)]*(len(exponents)-k)))
        powers = (np.asarray(list(coeff)) @ np.asarray(exponents)) if k else np.zeros((1, 1))
        phases = np.array([1, 1j, -1, -1j])[(powers % 4).astype(int)]
        seen = set()
        for basis in combinations(range(1, size), k):
            span = np.bitwise_xor.reduce(labels*np.array(basis, dtype=int), axis=1)
            key = frozenset(span)
            if len(key) != 2**k or key in seen:
                continue
            seen.add(key)
            for offset in range(size):
                points = span ^ offset
                if offset == min(points):
                    row = np.zeros((len(phases), size), complex)
                    row[:, points] = phases
                    rays.append(row)
    result = np.concatenate(rays)
    check(len(result) == {2: 60, 3: 1080, 4: 36720}[n], "affine ray count")
    return result


@lru_cache(None)
def pauli_checks(n):
    """Signed first projections, with opposite outcomes consecutive."""
    one = [np.eye(2), np.array([[0, 1], [1, 0]]), np.array([[0, -1j], [1j, 0]]), np.diag([1, -1])]
    ops = one
    for _ in range(1, n):
        ops = [np.kron(a, b) for a in ops for b in one]
    return np.array([(ops[0]+sign*m)/2 for m in ops[1:] for sign in (1, -1)])


def key(m):
    # Stabilizer projections have dyadic entries.
    a = 8*m
    b = np.concatenate([a.real.ravel(), a.imag.ravel()])
    check(np.max(abs(b-np.rint(b))) < 1e-12, "projector grid")
    return np.rint(b).astype("i1").tobytes()


@lru_cache(None)
def frames():
    vectors = affine_rays(4)
    a = pauli_checks(2)
    ai = {key(x): i for i, x in enumerate(a)}
    dd = {}
    by_d = {}
    by_ab = [[] for _ in range(900)]
    all_ab = []
    # A stabilizer marginal is a normalized projection. Select a rank
    # using its purity. Multiply the ket by sqrt(rank) to get the frame.
    for v in vectors:
        for n, ranks in [(2, (2, 4)), (3, (2,))]:
            w = v.reshape(-1, 2**n)
            m = w.T @ w.conj()
            r = round(m.trace().real**2 / np.vdot(m, m).real)
            if r not in ranks:
                continue
            scale = r/m.trace().real
            u = np.sqrt(scale)*w
            if n == 3:
                label = key(m*scale)
                if label not in dd:
                    dd[label] = m*scale
                    by_d[label] = []
                by_d[label].append(u)
            elif r == 4:
                all_ab.append(u)
            else:
                left, right = ai[key((w @ w.conj().T)*scale)], ai[key(m*scale)]
                by_ab[30*left+right].append(u)
    check(len(dd) == 1260 and len(all_ab) == 11520 and
          all(len(x) == 24 for x in by_ab+list(by_d.values())), "frame families")
    return np.array(list(dd.values())), np.array(list(by_d.values())), np.array(by_ab), np.array(all_ab)


def refinements(d):
    """Identify D's children by projector containment and complementation."""
    parents = pauli_checks(3)
    index = {key(x): i for i, x in enumerate(d)}
    ov = parents.reshape(126, -1).conj() @ d.reshape(1260, -1).T
    check(np.all(np.isclose(ov, 2).sum(axis=0) == 3), "three parents")
    options = []
    for p, row in zip(parents, ov):
        pairs = []
        for j in np.flatnonzero(np.isclose(row, 2)):
            k = index[key(p-d[j])]
            if k > j:
                pairs.append([j, k])
        check(len(pairs) == 15, "sibling complements")
        options.append(pairs)
    return np.array(options)


def distinct_rows(rows):
    """Identify equal rows up to global phase. Keep their actual size."""
    flat = rows.reshape(-1, 8)
    j = np.argmax(np.abs(flat), axis=1)
    p = flat[np.arange(len(j)), j]
    ph = np.divide(p.conj(), abs(p), out=np.ones_like(p), where=p != 0)
    data = flat*ph[:, None]
    _, keep, ids = np.unique(data.round(12), axis=0, return_index=True, return_inverse=True)
    check(np.max(abs(data-data[keep][ids.ravel()])) < 1e-12, "row grouping")
    return data[keep], ids.reshape(rows.shape[:-1])


@lru_cache(None)
def contractions():
    d, cd, pair, free = frames()
    i, a, b = np.array(list(product(range(2), repeat=3))).T
    m, n, c = 2*i+a, 2*i+b, 2*a+b
    g = cd[:, :, 0, c]+(1-2*i)*cd[:, :, 1, 4+c]
    g, gi = distinct_rows(g)
    full = free[:, m, n]
    u, ui = distinct_rows(pair[:, :, m, n])
    f, _ = distinct_rows(full)
    # The Gram of V after forgetting C is the sum over j.
    dv = d[:, c[:, None], c]+(1-2*(i[:, None] ^ i))*d[:, 4+c[:, None], 4+c]
    ab = pauli_checks(2)
    k = ab[:, None, m[:, None], m] * ab[None, :, n[:, None], n]
    ab = np.vstack([np.eye(8).reshape(1, 64), k.reshape(-1, 64)])
    affine = np.unique(np.abs(affine_rays(3)), axis=0)
    check(len(affine) == 51, "all nonempty supports")
    return (g, gi, u, ui, f, dv.reshape(-1, 64), ab, affine, refinements(d))


def maximize_first(s):
    """A and B can make a check at any stage. Use 30 for an uncut site."""
    for a in (1, 2, 1):
        out = np.swapaxes(s, 2, a)
        v = out[..., :30:2]+out[..., 1:30:2]
        out[..., 30] = np.maximum(out[..., 30], v.max(-1))
    return s


def value(w):
    g, gi, u, ui, f, dv, ab, supports, child = contractions()
    # First maximize over CD, then over AB. No integer encoding.
    score = np.empty((1260, len(u)))
    for low in range(0, len(u), 128):
        sl = slice(low, low+128)
        cand = abs((g*w) @ u[sl].T)**2/8
        score[:, sl] = cand[gi].max(1)
    both = np.empty((1260, 900))
    for low in range(0, 1260, 32):
        sl = slice(low, low+32)
        both[sl] = score[sl][:, ui].max(-1)
    free = (abs((g*w) @ f.T)**2/8).max(-1)[gi].max(-1)
    mass = (dv*np.outer(w, w).ravel()) @ ab.T
    check(np.max(abs(mass.imag)) < TOL and np.min(mass.real) >= -TOL, "real Born mass")
    m = mass.real
    paired = m[:, 1:].reshape(1260, 15, 2, 15, 2).sum((2, 4))
    check(np.max(abs(paired-m[:, 0, None, None])) < TOL, "complete measurements")
    check(np.all(free <= m[:, 0]+TOL) and np.all(both <= m[:, 1:]/2+TOL), "rank bounds")
    # Directly test every affine support and every restricted full frame.
    words = supports*w
    nz = np.sum(words**2, axis=1)
    ok = nz > 1e-12
    test = (words[ok] @ abs(f.T))**2/(8*nz[ok, None])
    cap = np.ceil(2048*max(.25, np.max(test))-1e-8)/2048
    both = np.maximum(both, m[:, 1:]/4)
    free = np.maximum(free, m[:, 0]*cap)
    result = []
    for price in [0., .25, (4*T-3)/6]:
        s = np.zeros((1260, 31, 31))
        s[:, :30, :30] = np.maximum(both-price*m[:, 1:], 0).reshape(-1, 30, 30)
        s[:, 30, 30] = np.maximum(free-price*m[:, 0], 0)
        final = maximize_first(s)
        parent = np.maximum.reduce([final[a]+final[b]
                                    for a, b in child.transpose(1, 2, 0)])
        first = maximize_first(parent)
        start = maximize_first((first[::2]+first[1::2]).max(0, keepdims=True))
        result.append(start[0, 30, 30]/(2*w.dot(w)))
    return np.array(result)


def recoveries():
    table = json.loads(REF.read_text(encoding="utf8"))["recoveries"]
    error = []
    for row in table:
        w = np.array([a+b*T for a, b in row["weights"]])
        reference = [(a+b*T)/d for a, b, d in row["upper_by_price"]]
        error.extend(abs(value(w)-reference))
    check(len(error) == 150 and max(error) < TOL, "recovery disagreement")
    print(len(error), "recovery entries, maximum discrepancy", max(error), flush=True)


# Entries are ordered (0,0), (0,1), (1,0), (1,1).
WEIGHT = np.array([1., T-1, T-1, 1.])
METRIC = np.array([[1.42, .48, .48, 1.16], [.48, .77, .36, 1.38],
                   [.48, .36, .77, 1.38], [1.16, 1.38, 1.38, 3.42]])


def compressed(n):
    """Keep one representative per normalized Gram and factor by diagonalization."""
    rays = affine_rays(n)
    checks = pauli_checks(n)
    effects = [checks, rays[:, :, None]*rays.conj()[:, None, :]]
    if n == 2:
        effects.append(np.eye(4)[None])
    else:
        effects.append(frames()[0])
    f = np.kron(np.eye(2**(n-2)), [[1+T, T-1, 0, 0], [0, 0, 1, 1]])
    x = f @ np.concatenate(effects) @ f.T
    tr = x.trace(axis1=-2, axis2=-1).real
    x = x[tr > 1e-12]/tr[tr > 1e-12, None, None]
    # Split the real and imaginary parts for reliable sorting despite -0j.
    data = np.concatenate([x.real, x.imag], axis=1)
    _, keep = np.unique(np.rint(10**11*data).astype(np.int64), axis=0, return_index=True)
    x = x[keep]
    val, vec = np.linalg.eigh(x)
    check(np.min(val) > -1e-11, "negative compressed Gram")
    val[abs(val) < 1e-12] = 0
    factor = np.sqrt(val)[:, :, None]*adj(vec)
    check(np.max(abs(adj(factor) @ factor-x)) < 1e-11, "Gram factorization")
    rank = (val > 0).sum(1)
    check(len(rank) == {2: 39, 3: 1173}[n], "normalized effect count")
    return x, factor, rank


def bilinear(x, mat):
    """Sum over (row, col) and its primed copy for all pairs of Grams."""
    n, d, _ = x.shape
    k = mat.reshape(d, d, d, d).transpose(0, 2, 1, 3).reshape(d*d, d*d)
    rows = x.reshape(n, -1)
    a = (rows @ k) @ rows.T
    check(np.max(abs(a.imag)) < 1e-11, "imaginary comparison")
    return a.real.copy()


def nuclear(a):
    return np.linalg.svd(a, compute_uv=False).sum(-1)**2


def two_by_two():
    x, f, _ = compressed(2)
    worst = 0
    for g in affine_rays(3).reshape(-1, 2, 4):
        den = bilinear(x, (g.conj().T @ g)*METRIC)
        check(np.min(den) >= -TOL, "ordinary signed response")
        tests = []
        for v in g:
            n = (v*WEIGHT).reshape(2, 2)
            scores = nuclear((f @ n)[:, None] @ f.transpose(0, 2, 1))
            ratio = np.divide(scores, den, where=den > 1e-11, out=np.zeros_like(scores))
            alpha = int(np.ceil(1000*ratio.max()-1e-8))
            check(np.max(scores-alpha/1000*den) < TOL, "ordinary inequality")
            tests.append(alpha)
        worst = max(worst, sum(tests))
    check(worst == 998, "ordinary grid")
    print("ordinary, 1080 rays, largest grid sum", worst, flush=True)


def four_by_four(limit=1080):
    """No symmetry of the CD rays. Verify both cases of the Gram test."""
    x, f, rank = compressed(3)
    check(np.bincount(rank).tolist() == [0, 516, 602, 12, 43], "rank counts")
    # The matrix domination alone settles pairs with a rank-one factor.
    check(np.linalg.eigvalsh(METRIC-4/3*np.outer(WEIGHT, WEIGHT))[0] > 0, "domination")
    f, x = f[rank > 1], x[rank > 1]
    m = np.minimum.outer(rank[rank > 1], rank[rank > 1])
    i, j = np.indices((4, 4))
    r, s, b, u = i//2, i % 2, j//2, j % 2
    idx = (2*s+u).ravel()
    mat = METRIC[np.ix_(idx, idx)]
    tested = svds = 0
    worst = -np.inf
    for g in affine_rays(3)[:limit]:
        h = g.reshape(2, 2, 2)
        p, q = ((-1)**((r ^ b)*u)*h[r ^ k, r ^ b, s ^ u] for k in range(2))
        n = p*WEIGHT[idx].reshape(4, 4)
        left = bilinear(x, np.outer(n.conj(), n))
        factor = np.minimum(m, np.linalg.matrix_rank(n, tol=1e-11))
        d0 = bilinear(x, mat*np.outer(p.conj(), p))
        d1 = bilinear(x, mat*np.outer(q.conj(), q))
        for den in (2*d0, d0+d1):
            check(np.min(den) >= -TOL, "coherent signed response")
            # A cheap Frobenius bound settles most pairs. For the rest
            # compare actual singular values with the full response.
            a, c = np.where(factor*left > den+1e-12)
            tested += den.size
            svds += len(a)
            for start in range(0, len(a), 32768):
                sl = slice(start, start+32768)
                y = (f[a[sl]] @ n) @ f[c[sl]].transpose(0, 2, 1)
                delta = nuclear(y)-den[a[sl], c[sl]]
                worst = max(worst, np.max(delta))
                check(worst < TOL, "coherent inequality")
    print("coherent,", limit, "rays,", tested, "pairs,", svds, "explicit SVDs,",
          "largest excess on these", worst, flush=True)


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--only", choices=("recovery", "comparison"))
    args = cli.parse_args()
    if args.only != "comparison":
        recoveries()
    if args.only != "recovery":
        two_by_two()
        four_by_four()


if __name__ == "__main__":
    main()
