"""Independent matrix and state checks of the GHZ encoding on small predicates.

Use NumPy. The 106-level instance propagates the full three-party vector.
The 319-level instance compares all choices using Gram matrices. These are
checks of the construction machinery, not simulations of the large example.
"""
from fractions import Fraction
from pathlib import Path
from tempfile import TemporaryDirectory
import gzip
import json
import sys

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import limits as model


def example(bits):
    q = model.Logic()
    names = [q.bit(v, i, Fraction(1, 2)) for i, v in enumerate(bits)]
    if len(bits) == 1:
        h = q.binary((names[0],))
    else:
        h = q.both(*names)
    if q.val[h] != int(all(bits)):
        raise AssertionError("predicate")
    return q


def read(net):
    with TemporaryDirectory() as tmp:
        path = Path(tmp)/"state.json.gz"
        net.export(path)
        data = json.loads(gzip.decompress(path.read_bytes()))
    return data


def effects(data, labels=None):
    d = data["d"]
    alpha = 1/data["alpha_denominator"]
    es = [np.eye(d, dtype=complex) for _ in range(3)]
    for j, (site, u, v) in enumerate(data["links"]):
        es[site][u, v] = es[site][v, u] = alpha*(2+(j+1)/(1+len(data["links"])))
    unit = 2j*np.pi/data["phase_denominator"]
    for i, (site, a, choices, weights, default) in enumerate(data["registers"]):
        k = len(choices)
        l = k*(k-1)+1
        distribution = (np.eye(k)[labels[i]] if labels is not None
                        else np.array(weights)/sum(weights))
        columns = np.exp(unit*np.outer(np.arange(l), choices))
        es[site][a:a+l, a:a+l] += alpha*((columns*distribution)@columns.conj().T-np.eye(l))
    return es


def root(H):
    u, M = np.linalg.eigh(H)
    if min(u) <= 0.25:
        raise AssertionError("eigenvalue bound")
    return (M*np.sqrt(u))@M.conj().T


def state(operators):
    d = len(operators[0])
    return np.einsum("ja,ka,la->jkl", *operators, optimize=True)/np.sqrt(d)


def overlap(left, right):
    M, N, P = [a.conj().T@b for a, b in zip(left, right)]
    return (M*N*P).sum()/len(M)


def run(num):
    from itertools import product

    net = model.Network(example((0,)*num))
    data = read(net)
    d = data["d"]
    G = list(map(root, effects(data)))
    inv = list(map(np.linalg.inv, G))
    target = list(map(root, effects(data, [r[-1] for r in data["registers"]])))
    largest = 0.0
    histories = 0

    def compare(a, b):
        nonlocal largest
        largest = max(largest, float(np.linalg.norm(a-b)))
        if largest >= 1e-10:
            raise AssertionError(largest)

    compare(overlap(G, G), 1)
    compare(overlap(target, target), 1)
    if num == 1:
        initial, final = state(G), state(target)
    sums = [np.zeros((d, d), dtype=complex) for _ in range(num)]
    for word in product((0, 1), repeat=num):
        other = example(word)
        total = np.zeros((d, d), dtype=complex)
        for rotation in range(3):
            labels = [r[3] for r in model.registers(other, rotation)[0]]
            mats = list(map(root, effects(data, labels)))
            phase = [np.exp((2j*np.pi/21)*np.array(a, dtype=int))
                     for a in net.correction(other, rotation)]
            maps = [(m@v)*z[:, None] for m, v, z in zip(mats, inv, phase)]
            for j in range(num):
                sums[j] += maps[j].conj().T@maps[j]/(3*(2**num))
            total += maps[2].conj().T@maps[2]/3
            propagated = [m@g for m, g in zip(maps, G)]
            compare(overlap(propagated, propagated), 1)
            compare(overlap(propagated, target), 1)
            if num == 1:
                out = initial
                for j, m in enumerate(maps):
                    out = np.moveaxis(np.tensordot(m, out, axes=(1, j)), 0, j)
                compare(out, final)
            histories += 1
        compare(total, np.eye(d))
    for mat in sums:
        compare(mat, np.eye(d))
    return {"dimension": d, "histories": histories,
            "full_vector_entries_per_history": d**3 if num == 1 else 0,
            "maximum_norm_error": largest}


if __name__ == "__main__":
    print(json.dumps([run(1), run(2)], indent=2))
