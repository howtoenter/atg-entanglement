"""Forward density-matrix check of eight_noise.py. Optional NumPy.

The circuits are entered here by hand. The calculation evolves the full
density matrix. It averages masks, both actual
and reported flags, and all final settings. No backend or random sampling.
"""
from pathlib import Path
import sys
from itertools import product
from math import sin, cos, sqrt, acos, pi, atan2

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import eight
import eight_noise

I = np.eye(2)
X = I[::-1]
Z = np.diag([1, -1])
Y = 1j*X@Z
H = (X+Z)/sqrt(2)
CX = np.array([[1, 0, 0, 0], [0, 1, 0, 0], [0, 0, 0, 1], [0, 0, 1, 0]])
CZ = np.diag([1, 1, 1, -1])
SDG = np.diag([1, -1j])


def ry(t):
    return cos(t/2)*I-1j*sin(t/2)*Y


def rz(t):
    return np.diag([np.exp(-.5j*t), np.exp(.5j*t)])


def size(rho):
    return len(rho).bit_length()-1


def channel(rho, qs, unitary, probability):
    """Qubit zero is most significant here. The gate's first wire is its control."""
    n = size(rho)
    d = 1 << len(qs)
    rest = 1 << (n-len(qs))
    order = list(qs)+[j for j in range(n) if j not in qs]
    axes = order+[i+n for i in order]
    x = rho.reshape((2,)*(2*n)).transpose(axes).reshape(d, rest, d, rest)
    if unitary is not None:
        x = np.einsum("ki,iajb->kajb", unitary, x)
        x = np.einsum("kajb,lj->kalb", x, unitary.conj())
    if probability:
        weight = d**2*probability/(d**2-1)
        mix = (weight/d)*np.einsum("iaib->ab", x)
        x = (1-weight)*x
        for i in range(d):
            x[i, :, i, :] += mix
    return x.reshape((2,)*(2*n)).transpose(np.argsort(axes)).reshape(rho.shape)


def separate(rho, q, value):
    n = size(rho)
    idx = np.flatnonzero(((np.arange(2**n) >> (n-q-1)) & 1) == value)
    return rho[np.ix_(idx, idx)]


def evolve(one, two, read, heralded, trusted=False, five_t=False, grid=False):
    def g(rho, unitary, *qs):
        return channel(rho, qs, unitary, one if len(qs) == 1 else two)

    def reset(rho):
        return np.kron(rho, np.diag([1., 0.]))

    def feedback(rho, wire, corrections):
        a, b = separate(rho, wire, 0), separate(rho, wire, 1)
        update = read*a+(1-read)*b
        for gate, q in corrections:
            update = g(update, gate, q)
        return (1-read)*a+read*b+update

    rho = np.zeros((256, 256), complex)
    rho[0, 0] = 1
    if grid:
        rho = g(rho, H, 1)
        for u, v in [(1, 0), (0, 6), (1, 0)]:
            rho = g(rho, CX, u, v)
        for u, v in [(3, 7), (4, 5), (0, 2)]:
            rho = g(g(rho, H, u), CX, u, v)
        rho = g(rho, CZ, 0, 4)
    else:
        for u, v in [(0, 2), (4, 5)]:
            rho = g(g(rho, H, u), CX, u, v)
        rho = g(rho, CZ, 0, 4)
        for u, v in [(1, 6), (3, 7)]:
            rho = g(g(rho, H, u), CX, u, v)
    if not trusted:
        for qgroup, keys in [([0, 2, 4, 5], range(16)), ([1, 6], range(0, 64, 16)),
                             ([3, 7], range(0, 256, 64))]:
            avg = np.zeros_like(rho)
            for key in keys:
                word = eight.secret_layer(key)
                branch = rho
                for j in qgroup:
                    if word[j] != "I":
                        branch = g(branch, {"X": X, "Y": Y, "Z": Z}[word[j]], j)
                avg += branch/len(keys)
            rho = avg

    def magic_wire(matrix, wire):
        return g(g(reset(matrix), H, wire), rz(pi/4), wire)

    def pair(matrix):
        matrix = magic_wire(magic_wire(matrix, 8), 9)
        return g(g(g(matrix, CX, 8, 9), H, 8), SDG.conj(), 8)

    def column(matrix, control, wire, clean=False):
        for gate in ([] if clean else [SDG])+[H, rz(-pi/4), H, Z]:
            matrix = g(matrix, gate, wire)
        matrix = g(matrix, CZ, control, wire)
        for gate in [H, rz(pi/4), H, SDG.conj()]:
            matrix = g(matrix, gate, wire)
        return matrix

    if grid:
        rho = g(g(g(magic_wire(rho, 8), H, 8), SDG.conj(), 8), X, 8)
        rho = g(g(rho, CX, 0, 1), CX, 1, 8)
        rho = feedback(rho, 8, [(X, 1), (X, 6)])
        rho = g(column(reset(rho), 3, 8, True), CX, 2, 8)
        rho = feedback(rho, 8, [(X, 0), (X, 2), (X, 6), (Z, 5)])
        rho = g(rho, X, 1)
        rho = g(g(g(rho, CX, 7, 6), X, 6), CZ, 5, 6)
        rho = column(rho, 7, 6)
        rho = (1-read)*separate(rho, 6, 0)+read*separate(rho, 6, 1)
        rho = feedback(g(rho, H, 6), 6, [(Z, 3)])
        return rho

    if five_t:
        rho = g(g(g(magic_wire(rho, 8), H, 8), SDG.conj(), 8), X, 8)
        rho = g(g(rho, CX, 0, 8), CX, 1, 8)
        rho = feedback(rho, 8, [(X, 1), (X, 6)])
        rho = g(g(pair(rho), CX, 2, 8), CX, 3, 9)
        rho = feedback(rho, 8, [(X, 0), (X, 2), (Z, 5), (X, 1), (X, 6)])
        rho = feedback(rho, 8, [(X, 3), (X, 7)])
        rho = g(pair(rho), CX, 7, 9)
        rho = feedback(rho, 9, [(H, 8)])
        rho = g(rho, CX, 6, 8)
        rho = (1-read)*separate(rho, 8, 0)+read*separate(rho, 8, 1)
        rho = g(g(g(rho, Z, 5), CZ, 6, 5), CZ, 7, 5)
        return finish(rho, g, feedback, True)
    c = 2-sqrt(3)
    r = 4/5 if heralded else (3-sqrt(3))/2
    p = 4/5 if heralded else 4/(4+(3-c)*(1-c**2))
    rho = g(g(reset(rho), ry(2*acos(sqrt(p))), 8), CX, 0, 8)
    rho = feedback(rho, 8, [(X, 0), (X, 2), (Z, 5)])
    t = 2*acos(sqrt(r))
    for i, a, b in [(0, 1, 6), (2, 3, 7)]:
        rho = reset(rho)
        for angle in [(pi+t)/2, (t-pi)/2]:
            rho = g(g(rho, ry(angle), 8), CX, i, 8)
        rho = g(rho, CX, a, 8)
        rho = feedback(rho, 8, [(X, a), (X, b)])
    if heralded:
        rho = reset(rho)
        for j in (6, 7, 6, 7):
            rho = g(g(rho, ry(pi/4), 8), CX, j, 8)
        rho = (1-read)*separate(rho, 8, 0)+read*separate(rho, 8, 1)
        rho = g(g(g(rho, Z, 5), CZ, 6, 5), CZ, 7, 5)
    else:
        for j in (6, 7, 6, 7):
            rho = g(g(rho, rz(acos(-c)*(-.5 if j == 6 else .5)), 5), CX, j, 5)
    return finish(rho, g, feedback, heralded)


def finish(rho, g, feedback, heralded):
    c = 2-sqrt(3)
    r = (3-sqrt(3))/2
    rho = g(g(rho, H, 6), H, 7)
    rho = feedback(rho, 7, [(Z, 3)])
    rho = feedback(rho, 6, [(Z, 1)])
    if heralded:
        rho = g(g(g(rho, X, 0), CX, 0, 1), X, 0)
    else:
        u = atan2(2*sqrt(r*(1-r)), r+(1-r)*c)
        rho = g(g(rho, SDG, 0), X, 0)
        rho = g(g(g(g(rho, ry(-u), 1), CZ, 0, 1), ry(u), 1), X, 0)
    return rho


def measure(rho, read):
    mass = np.trace(rho).real
    if np.max(abs(rho-rho.conj().T)) > 1e-11 or abs(np.trace(rho).imag) > 1e-11:
        raise ArithmeticError("invalid output")
    rates = np.zeros(4)
    axes = {"X": H, "Y": H@SDG, "Z": I}
    toggle = 2*read*(1-read)
    for basis in product("XYZ", repeat=3):
        state = rho
        for j, ch in enumerate((*basis[:2], *basis[:2], basis[2], basis[2])):
            state = channel(state, (j,), axes[ch], 0)
        for word, value in enumerate(state.diagonal().real):
            bits = f"{word:06b}"
            misses = [int((bits[a] != bits[b]) != (ch == "Y"))
                      for (a, b), ch in zip(((0, 2), (1, 3), (4, 5)), basis)]
            dist = [1]
            for bit in misses:
                dist = np.convolve(dist, ([toggle, 1-toggle] if bit else [1-toggle, toggle]))
            rates += value*dist/(mass*27)
    return mass, np.dot(rates, [1, 0, .5, .25])


def verify():
    largest = 0
    for trusted, kind in product((False, True), range(4)):
        heralded, five_t, grid = kind != 0, kind >= 2, kind == 3
        for errors in [(0, 0, 0), (.0001, .002, .002), (.0002, .003, .005),
                       (.0002, .005, .005), (.0037, .008, .013)]:
            ref = eight_noise.predict(*errors, trusted, heralded=heralded, five_t=five_t, grid=grid)
            if not heralded:
                ref = (1., ref)
            result = measure(evolve(*errors, heralded, trusted, five_t, grid), errors[-1])
            delta = max(abs(x-y) for x, y in zip(result, ref))
            largest = max(largest, delta)
            if not delta < 1e-11:
                raise ArithmeticError((trusted, heralded, errors, result, ref))
    print("40 full density checks. Largest absolute discrepancy", largest)


if __name__ == "__main__":
    verify()
