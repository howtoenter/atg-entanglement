"""Explicit null decoders and a span check of the lower bound for the private ring experiment.

The calculation uses unnormalized complex amplitudes with small *integer*
real and imaginary parts. No tolerances or numerical decompositions are used.
The first six bits of generator masks refer to the order in paper/audit.pdf.
"""
from itertools import product


# Bits are in increasing order A, B, b, c, C, D (A is least significant).
# A Pauli word is X^x Z^z, so phases are fixed even at Y positions.
GEN = ((0, 3), (0, 48), (3, 32), (48, 1), (12, 0), (0, 12))
SEEDS = (12, 21, 33)
# syndrome, observables on B b and c C
MEASURE = {12: ("IZ", "ZI"), 21: ("XI", "XZ"), 25: ("ZI", "XI"),
           33: ("YI", "ZZ"), 45: ("ZI", "ZI"), 52: ("IZ", "ZZ"), 56: ("ZZ", "ZI")}


# Four extra rows used in the Choi bound for arbitrary separable channels.
CHANNEL = {17: ("YI", "XZ"), 20: ("IX", "XZ"), 24: ("ZX", "XI"), 29: ("ZI", "XI")}


def require(ok, why):
    if not ok:
        raise AssertionError(why)


def ideal():
    state = [0j]*64
    for x, y, t in product((0, 1), repeat=3):
        state[3*x+48*y+12*t] = (-1)**(x*y)
    return state


def pauli(state, x, z):
    return [state[i ^ x]*(-1)**(((i ^ x) & z).bit_count()) for i in range(64)]


def partner(mask):
    x = ((2 if mask & 1 else 0) | (16 if mask & 2 else 0) | (4 if mask & 32 else 0))
    z = ((1 if mask & 4 else 0) | (32 if mask & 8 else 0) | (4 if mask & 16 else 0))
    return pauli(ideal(), x, z)


def decode(state, start, axes):
    active = []
    for j, a in enumerate(axes):
        if a == "I":
            continue
        q = 1 << (start+j)
        active.append(q)
        if a == "Y":
            state = [v*(-1j if i & q else 1) for i, v in enumerate(state)]
        if a != "Z":
            state = [state[i & ~q] + (-1 if i & q else 1)*state[i | q] for i in range(64)]
    flag = active[0]
    if len(active) == 2:
        state = [state[i ^ (flag if i & active[1] else 0)] for i in range(64)]
    return state, flag, (3 << start) ^ flag


def entangled(v):
    # A nonzero 2x2 coefficient matrix with equal orthogonal row norms.
    a, b, c, d = v
    n = a*a.conjugate()+b*b.conjugate()
    return n != 0 and n == c*c.conjugate()+d*d.conjugate() and a*c.conjugate()+b*d.conjugate() == 0


def decoded_pairs(state, axes):
    state, f, b = decode(state, 1, axes[0])
    state, g, c = decode(state, 3, axes[1])
    out = {}
    for flag in (0, f, g, f+g):
        matrix = [[state[flag+u+v] for v in (0, c, 32, 32+c)] for u in (0, 1, b, b+1)]
        if not any(any(row) for row in matrix):
            continue
        i, j = next((i, j) for i, j in product(range(4), repeat=2) if matrix[i][j])
        row, col = matrix[i], [r[j] for r in matrix]
        require(entangled(row) and entangled(col), "maximal pair")
        require(all(matrix[k][l]*matrix[i][j] == col[k]*row[l]
                    for k, l in product(range(4), repeat=2)), "product of pairs")
        out[flag] = col, row
    return out


def inner(v, w):
    return sum(a*b.conjugate() for a, b in zip(v, w))


def verify_pairing(plus, minus):
    require(plus and set(plus) == set(minus), "identical nonempty flags")
    differing = []
    for flag in set(plus) & set(minus):
        errors = 0
        for v, w in zip(plus[flag], minus[flag]):
            p = inner(v, w)
            if not p:
                errors += 1
            else:
                require(p*p.conjugate() == inner(v, v)*inner(w, w), "parallel or orthogonal")
        differing.append(errors)
    return sorted(differing)


def verify_hidden():
    psi = ideal()
    require(all(pauli(psi, x, z) == psi for x, z in GEN), "stabilizers")
    require(len({tuple(partner(j)) for j in range(64)}) == 64, "basis")
    span = {0}
    for t in SEEDS:
        span |= {s ^ t for s in span}
    require(len(span) == 8 and span-{0} == set(MEASURE), "three independent signs")
    cases = []
    for t, axes in (MEASURE | CHANNEL).items():
        require(any("I" in m for m in axes), "at most one mixing site")
        alt = partner(t)
        for j, (x, z) in enumerate(GEN):
            expected = [v*(-1 if t >> j & 1 else 1) for v in alt]
            require(pauli(alt, x, z) == expected, "syndrome")
        phase = int(t in (12, 17, 33))
        plus, minus = [decoded_pairs([a+sign*(1j**phase)*b for a, b in zip(psi, alt)], axes)
                       for sign in (1, -1)]
        differing = verify_pairing(plus, minus)
        expected = 2 if t in (12, 17, 21, 33) else 1
        require(differing == [expected]*(2 if t == 12 else 4), "Table 1")
        cases.append([t, phase, len(plus), len(minus), differing])
    # Sum the four anti-correlated AB vectors and rotate the auxiliary
    # Bell-Z vector to Bell-X and Bell-Y. H is unnormalized here.
    vectors = [partner(t) for t in (17, 21, 25, 29)]
    combined = list(map(sum, zip(*vectors)))
    for bit in (4, 8):
        combined = [combined[i & ~bit]+(-1 if i & bit else 1)*combined[i | bit]
                    for i in range(64)]
    y = [a*(1j if i & 4 else 1)*(-1j if i & 8 else 1) for i, a in enumerate(combined)]
    isolated = []
    for sign in (1, -1):
        v = [a+sign*1j*b for a, b in zip(combined, y)]
        hit = 2+(8 if sign == 1 else 4)
        require(v == [16 if i == hit else 0 for i in range(64)], "isolated channel direction")
        isolated.append(hit)
    return {"syndrome_phase_record_counts_and_differing_links": cases,
            "isolated_basis_indices": isolated}


if __name__ == "__main__":
    print(verify_hidden())
