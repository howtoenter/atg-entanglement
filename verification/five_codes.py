"""Small signed stabilizer codes and their integer matrix representations.

The leading coordinate holds the real and imaginary parts (integer
arrays). A group is sorted by absolute Pauli label and includes zero
for the positive identity. No phase or normalization is rounded.
"""
from __future__ import annotations

from functools import lru_cache

import numpy as np

from magic import require


def comm(n, x, y):
    x, y = abs(x), abs(y)
    return ((x & (y >> n)).bit_count()+(y & (x >> n)).bit_count()) % 2 == 0


def times(n, r, s):
    """Product of independent, commuting, signed Hermitian Paulis."""
    p, q = abs(r), abs(s)
    x, y = p % (1 << n), q % (1 << n)
    z, w = p >> n, q >> n
    e = ((x & z).bit_count()+(y & w).bit_count()+2*(y & z).bit_count()
         - ((x ^ y) & (z ^ w)).bit_count())
    require(e % 2 == 0 and p != q, "Pauli product")
    return (-1 if (r*s < 0) ^ (e % 4 != 0) else 1)*(p ^ q)


def extend(n, g, p):
    return tuple(sorted((*g, p, *(times(n, x, p) for x in g[1:])), key=abs))


def groups(n, rank):
    if rank == 0:
        yield (0,)
        return
    for g in groups(n, rank-1):
        # The new generator is the least unsigned element of its coset.
        for p in range(abs(g[-1])+1, 4**n):
            if all((abs(x) ^ p) > p and comm(n, x, p) for x in g[1:]):
                yield extend(n, g, p)
                yield extend(n, g, -p)


@lru_cache(None)
def pauli(n, r):
    dim = 1 << n
    x, z = abs(r) % dim, abs(r) >> n
    a = np.zeros((2, dim, dim), dtype=np.int64)
    for t in range(dim):
        phase = ((x & z).bit_count()+2*(t & z).bit_count()+2*(r < 0)) % 4
        a[phase % 2, t ^ x, t] = 1 if phase < 2 else -1
    return a


def projector(n, g):
    """The projector multiplied by the number of elements of g."""
    return sum(pauli(n, x) for x in g)


def ket(n, g):
    """A pure code as an unnormalized vector of Gaussian units and zeros."""
    m = projector(n, g)
    i = m[0].diagonal().argmax()
    t = m[:, :, i]
    scale = int(t[0, i])
    require(scale > 0 and np.all(t % scale == 0), "nonintegral stabilizer vector")
    k = t//scale
    require((k*k).sum()*scale == 1 << n, "stabilizer support")
    return k


def cmul(x, y, op=np.matmul):
    return np.stack([op(x[0], y[0])-op(x[1], y[1]), op(x[0], y[1])+op(x[1], y[0])])


def conj(x):
    return np.stack([x[0], -x[1]])


def basis(n, g):
    """Two columns defining a Clifford encoding, same squared norm."""
    labels = [p for p in range(1, 4**n) if all(comm(n, p, x) for x in g)]
    z = next(p for p in labels if p not in {abs(x) for x in g})
    x = next(p for p in labels if not comm(n, z, p))
    u = ket(n, extend(n, g, z))
    v = cmul(pauli(n, x), u)
    m = np.stack([u, v], axis=-1)
    s = int((u*u).sum())
    require(np.array_equal(len(g)*cmul(m, conj(m.swapaxes(-1, -2))), s*projector(n, g)),
            "code basis")
    return m, s


def codes(n):
    labels = list(groups(n, n-1))
    require(len(labels) == {2: 30, 3: 1260}[n], "signed code count")
    columns, norms = zip(*(basis(n, g) for g in labels))
    effects = np.stack([projector(n, g) for g in labels], axis=1)
    return labels, np.stack(columns, axis=1), np.array(norms, dtype=np.int64), effects


def refinements(terminal):
    """For each signed first D check, all second-check sibling pairs."""
    ids = {g: i for i, g in enumerate(terminal)}
    refinements = []
    for g in groups(3, 1):
        p = abs(g[1])
        pairs = [(ids[extend(3, g, q)], ids[extend(3, g, -q)]) for q in range(1, 64)
                 if q < q ^ p and comm(3, p, q)]
        require(len(pairs) == 15, "second measurement options")
        refinements.append(pairs)
    return np.array(refinements, dtype=np.int64)


@lru_cache(None)
def cliffords(n):
    """Unnormalized Clifford matrices from maximally entangled Choi rays."""
    m = 1 << n
    mask = (m-1)*(1+m*m)
    rays = [ket(2*n, g).reshape(2, m, m) for g in groups(2*n, 2*n)
            if all(mask & abs(x) for x in g[1:])]
    a = np.stack(rays, axis=1)
    scale = (a[:, :, 0]**2).sum(axis=(0, 2))
    b = cmul(a, conj(a.swapaxes(-1, -2)))
    require(len(rays) == {1: 24, 2: 11520}[n] and not b[1].any() and
            np.array_equal(b[0], scale[:, None, None]*np.eye(m, dtype=np.int64)),
            "Clifford Choi census")
    return a, scale


if __name__ == "__main__":
    for n in (1, 2):
        print(n, cliffords(n)[0].shape)
    for n in (2, 3):
        print(n, codes(n)[1].shape)
