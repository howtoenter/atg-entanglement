"""Numerical cross-checks of the analytic inputs of separation A2-A8.

Run with NumPy. The circuit-side calculation contracts full 8-qubit
vectors. The smaller calculation builds the matrices of the proof.
These checks do not replace sep_bound.py or the analytic arguments.
"""
from itertools import product
import numpy as np


def check(ok, what):
    if not ok:
        raise AssertionError(what)


T = np.sqrt((9+np.sqrt(105))/6)
C = T/(2*(3*T*T+1))
GAMMA = 2*T/(1+T*T)
I = np.eye(2)
DIMS = (4, 4, 2, 8)
RNG = np.random.default_rng(1729)


def norm2(a):
    return np.vdot(a, a).real


def adj(a):
    # Definition by entries for two-dimensional spaces.
    return np.array([[a[1, 1], -a[0, 1]], [-a[1, 0], a[0, 0]]])


def stock():
    source = np.zeros(DIMS)
    tau = []
    mismatch = []
    for i, j in product(range(2), repeat=2):
        u = np.zeros(DIMS)
        v = np.zeros(DIMS)
        for a, b in product(range(2), repeat=2):
            u[2*i+a, 2*i+b, j, 4*j+2*a+b] = .5
            v[2*i+a, 2*(1-i)+b, j, 4*j+2*a+b] = .5
        source += (-1)**(i*j)*u/2
        tau.append(u)
        mismatch.append(v)
    target = np.einsum('ij,kl->ijkl', np.eye(4), np.eye(2))/np.sqrt(8)
    return source, target, tau, mismatch


SOURCE, TARGET, TAU, MISMATCH = stock()


def direct(maps):
    def act(ops, ket):
        for a, op in enumerate(ops):
            ket = np.moveaxis(np.tensordot(op, ket, (1, a)), 0, a)
        return ket
    q = abs(np.vdot(TARGET, act(maps, SOURCE)))**2
    effects = [x.conj().T @ x for x in maps]

    def mean(e, states):
        return sum(np.vdot(u, act(e, u)).real/4 for u in states)
    weights = [mean(effects, TAU), mean(effects, MISMATCH)]
    for i in (0, 1):
        test = effects.copy()
        # Replace each stock block of the input effect by tr(X) I-X.
        x = test[i].reshape(2, 2, 2, 2)
        test[i] = (np.kron(np.trace(x, axis1=1, axis2=3), I)-test[i])
        weights.append(mean(test, TAU))
    return np.array([q, *weights])


def compress(maps):
    a, b, c, d = maps
    aa, bb, dd = [np.split(x, 2, axis=1) for x in (a, b, d)]
    x, y = [[v.conj().T @ v for v in group] for group in (aa, bb)]
    z = sum(norm2(c[:, j])*dd[j].T @ dd[j].conj() for j in range(2))
    r = [np.einsum('uv,avbu->ab', p, z.reshape(2, 2, 2, 2)) for p in y]
    return x, y, z, r, aa, bb, dd


def evaluate(maps):
    x, y, z, r, aa, bb, dd = compress(maps)
    f, g, h, k = [sum(np.kron(p, q) for p, q in zip(x1, y1))
                  for x1, y1 in ((x, y), (x, y[::-1]), (list(map(adj, x)), y),
                                 (x, list(map(adj, y))))]
    v = [(a.conj().T @ b.conj()).reshape(-1) for a, b in zip(aa, bb)]
    u = [dd[j].T @ maps[2][:, j] for j in range(2)]
    q = abs(sum(np.vdot(v[0]+(-1)**j*v[1], u[j]) for j in range(2)))**2/128
    test = np.array([q, *(np.trace(l @ z).real/16 for l in (f, g, h, k))])
    err = np.max(np.abs(test-direct(maps)))
    check(err < 5e-12, "wavefunction, signs and comparison weights")
    H = f+C*(g+h+k)
    lam = sum(np.vdot(t, np.linalg.pinv(H, hermitian=True) @ t).real for t in v)
    slack = np.trace(H @ z).real-32*q
    check(lam <= 2+1e-11 and slack >= -1e-10, "record inequality")
    qs = [np.trace(a @ b).real for a, b in product(x, r)]
    aa = [np.trace(adj(a) @ b).real for a, b in zip(x, r)]
    check(abs(sum(qs[1:3])-16*test[2]) < 1e-11 and abs(sum(aa)-16*test[3]) < 1e-11,
          "compressed effects")
    L2 = ((qs[1]-qs[2])**2+(sum(aa)-qs[1]-qs[2])**2
          +(aa[0]-aa[1]-GAMMA*(qs[0]-qs[3]))**2
          +sum(norm2(a@b-b@a) for a, b in product(x, r)))
    return err, test, slack, lam, L2


def unitary(n):
    a = RNG.standard_normal((n, n))+1j*RNG.standard_normal((n, n))
    return np.linalg.qr(a)[0]


def seed(first):
    x = np.array([[T, 1], [0, T]]) if first else I
    z = np.array([[0, T], [T, 1]]) if first else I
    a = np.diag(np.sqrt(x.ravel()))
    b = a.copy()
    d = np.zeros((2, 8))
    if first:
        a = a[[1, 0, 2, 3]]
    for j, h, k in product(range(2), repeat=3):
        d[j, 4*j+2*h+k] = (-1)**(j*h*k)*np.sqrt(z[h, k])
    return a, b, I, d


def rotated_seed(first):
    a, b, c, d = seed(first)
    # Both stock pairs are invariant under U tensor conjugate(U).
    x, y, v, w = unitary(2), unitary(2), unitary(4), unitary(2)
    return (v @ a @ np.kron(I, x),
            v.conj() @ b @ np.kron(I, y), w @ c,
            w.conj() @ d @ np.kron(I, np.kron(x.conj(), y.conj())))


def instrument(n, m):
    z = unitary(2*m)[:, :n]
    check(z.shape == (2*m, n), "isometry size")
    return np.split(z, 2)


def audit():
    errors = []
    for first in (False, True):
        for _ in range(64):
            err, stat, s, lam, check2 = evaluate(rotated_seed(first))
            errors.append(err)
            check(abs(s) < 1e-10 and abs(lam-2) < 1e-11 and check2 < 1e-20, "saturating seeds")
            check(abs(stat[0]-(9*T*T/32 if first else 1/8)) < 1e-11, "seed overlap")
    root = tuple(map(np.eye, DIMS))
    for _ in range(32):
        total = np.zeros(5)
        level = [root]
        for pos in RNG.permutation(4):
            new = []
            for maps in level:
                x, _, _, r, *_ = compress(maps)
                children = []
                for m in instrument(DIMS[pos], (4, 4, 2, 4)[pos]):
                    if pos == 3:
                        # Split into rank-2 maps at the last local decoding.
                        children.extend(maps[:pos]+(k,)+maps[pos+1:] for k in np.split(m, 2))
                    else:
                        children.append(maps[:pos]+(m,)+maps[pos+1:])
                xs, rs = [], []
                for child in children:
                    u, _, _, v, *_ = compress(child)
                    xs.append(u)
                    rs.append(v)
                for changing, orig, sides in ((pos == 0, x, xs), (pos != 0, r, rs)):
                    expected = [np.sum(sides, axis=0)] if changing else sides
                    for out in expected:
                        check(np.linalg.norm(np.subtract(orig, out)) < 1e-11, "one-site split")
                new.extend(children)
            level = new
        for maps in level:
            err, stat, *_ = evaluate(maps)
            total += stat
            errors.append(err)
        check(np.max(abs(total[1:]-1)) < 1e-11, "unital tests")
    print(f"Checked {len(errors)} product maps including 128 tight records, "
          f"maximum absolute contraction error {max(errors):.3g}")


if __name__ == "__main__":
    audit()
