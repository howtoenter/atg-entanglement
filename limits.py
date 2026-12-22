"""Compile the three-party example of paper/limits.pdf into sparse GHZ filters.

python limits.py
python limits.py --export limits.json.gz

This writes no dense state vectors. A printed dimension and a sparse encoding
specify the three positive local effects for each state. All phases are in
turns of 1/21. The exact test in verification/limit_game.py uses fractions.
"""
from collections import Counter
from fractions import Fraction as F
from itertools import chain
from pathlib import Path
import argparse
import gzip
import json

WIDTH = 12
NX, NY = 15, 7
MASK = ((1, 3, 0), (16, 6, 0), (4, 12, 0))
YES, NO = 1, -1


def require(ok, msg):
    if not ok:
        raise ValueError(msg)


class Logic:
    """Bit alphabet and affine equations over F3.

    Literal -i denotes NOT i. On subtracting the reference assignment, it
    contributes minus the variation of bit i. Coefficients in relations are
    stored as signed indices, with constant terms removed.
    """
    def __init__(self):
        self.val = [None, 1]
        self.visible = {}
        self.hidden = []
        self.relations = []
        self.operations = Counter()
        self.adders = {}

    def bit(self, v, site=None, mean=None):
        require(v in (0, 1), "nonbinary label")
        k = len(self.val)
        self.val.append(int(v))
        if site is None:
            self.hidden.append(k)
        else:
            require(0 <= mean <= 1 and site in range(3), "bad register")
            self.visible[k] = (site, F(mean))
        return k

    def get(self, x):
        return self.val[x] if x > 0 else 1-self.val[-x]

    def residue(self, plus, minus):
        return (sum(map(self.get, plus))-sum(map(self.get, minus))) % 3

    def equation(self, plus, minus):
        require(self.residue(plus, minus) == 0, "unsatisfied affine equation")
        terms = tuple(t for t in (*plus, *(-i for i in minus)) if abs(t) != 1)
        if terms:
            self.relations.append(terms)

    def binary(self, plus, minus=()):
        """Require that an affine combination has a binary residue."""
        k = self.bit(self.residue(plus, minus))
        self.equation(plus, (*minus, k))
        return k

    def adder(self, x, y, z=NO):
        x, y, z = sorted((x, y, z), key=lambda t: (abs(t), t))
        if x == NO and y == NO:
            return z, NO
        if x == YES and y == YES:
            return z, YES
        if x == -y:
            return -z, z
        if x == y:
            return z, x
        if y == z:
            return x, y
        if y == -z:
            return -x, x
        key = (x, y, z)
        if key not in self.adders:
            # T = x+y+z = s+2h as integers. x+y-h disambiguates T=0,3.
            h = self.bit(int(sum(map(self.get, key)) >= 2))
            s = self.binary(key, (h, h))
            self.binary((x, y), (h,))
            self.adders[key] = (s, h)
            self.operations["full_adders"] += 1
        return self.adders[key]

    def both(self, x, y):
        return self.adder(x, y)[1]

    def plus(self, a, b, carry=NO):
        out = []
        for x, y in zip(a, b, strict=True):
            s, carry = self.adder(x, y, carry)
            out.append(s)
        return tuple(out), carry

    def fixed(self, k):
        return tuple(YES if (k >> t) & 1 else NO for t in range(WIDTH))

    def sum_words(self, *words):
        v = self.fixed(0)
        for word in words:
            v = self.plus(v, word)[0]
        return v

    def sub(self, a, b):
        return self.plus(a, tuple(-t for t in b), YES)[0]

    def times(self, c, word):
        return tuple(self.both(c, t) for t in word)

    def integer(self, x):
        """Signed difference of two 8-bit words. Restrict to [-100,100]."""
        p = tuple(self.bit(int(x > 0 and (x >> j) & 1), 2, F(1, 2))
                  for j in range(8))
        m = tuple(self.bit(int(x < 0 and ((-x) >> j) & 1), 2, F(1, 2))
                  for j in range(8))
        pad = (NO,) * (WIDTH-8)
        w = self.sub(p+pad, m+pad)
        shifted = self.sum_words(w, self.fixed(100))
        carry = self.plus(shifted, self.fixed(-201))[1]
        self.equation((carry,), ())
        return w

    def if_zero(self, active, bits):
        """If the row is selected, every supplied bit must vanish."""
        for v in bits:
            if v != NO:
                self.binary((active, v))

    def selectors(self, site, n, sign, selected):
        """Encode cyclic differences of one-hot flags in each sign sector."""
        groups = []
        for e in (-1, 1):
            active = sign if e == 1 else -sign
            flags = [self.bit(int(j == selected and self.get(active))) for j in range(n)]
            running = flags[0]
            for f in flags[1:]:
                running = self.binary((running, f))
            self.equation((running,), (active,))
            for j in range(n):
                d = self.get(flags[j])-self.get(flags[j-1])
                p = self.bit(int(d > 0), site, F(1, 2))
                q = self.bit(int(d < 0), site, F(1, 2))
                self.equation((p, flags[j-1]), (q, flags[j]))
            groups.append(flags)
        return [self.binary((a, b)) for a, b in zip(*groups)]

    def rows(self, site, a, selected, witness, other, sign):
        """Integer row predicates. All residuals have magnitude < 4096."""
        b, c, g, r, s, P, Q, q = witness
        t, u, h = a
        def product_word(code, word):
            shift, slots = code
            terms = [self.times(slot, word) for slot in slots]
            return self.sum_words(*terms) if not shift else self.sub(self.sum_words(*terms), word)

        def double(word):
            return (NO,) + word[:-1]

        def triple(word):
            return self.sum_words(word, double(word))

        mask = product_word(h, q)

        def row(j, left, coord, right, factor=1):
            rhs = self.sum_words(product_word(coord, right), mask)
            self.if_zero(selected[j], self.sub(left, double(rhs) if factor == 2 else rhs))

        self.if_zero(selected[0], q)
        single = c if site else b
        self.if_zero(selected[1], self.sub(single, product_word(t, single)))
        # x+u on site X. y+v on site Y. Both are sums of slots.
        self.if_zero(selected[2], product_word((0, t[1]+u[1]), g))
        if site == 0:
            row(3, s, t, c)
            row(4, Q, t, s)
            row(5, Q, u, c)
            row(6, self.sub(triple(r), P), u, b, 2)
            for j in range(7):
                self.if_zero(selected[7+j], self.sub(witness[j], other[j]))
            unit = (YES,) + (-sign,) * (WIDTH-1)
            self.if_zero(selected[14], self.sub(self.sum_words(b, c, g), unit))
        else:
            row(3, r, t, b)
            row(4, P, t, r)
            row(5, P, u, b)
            row(6, self.sub(triple(s), double(Q)), u, c)

    def slot(self, site, value, a, b, initial):
        require(int(value) == value and a <= value <= b, "slot outside its grid")
        p = (initial-a)/(b-a)
        return -a, tuple(self.bit(int(j < value-a), site, p) for j in range(b-a))


def logic(sample=None):
    """Compile the terminal predicate using an arbitrary satisfying reference."""
    if sample is None:
        G = (0, 0, 1, 0, 0, 0, 0, 0)
        sample = ((0, 0, 0), (0, 0, 0), 1, G, G, 0, 0)
    A, B, w, L, R, i, j = sample
    require(w in (-1, 1) and 0 <= i < NX and 0 <= j < NY, "invalid labels")
    require(len(L) == len(R) == 8, "invalid copies")
    require(all(isinstance(x, int) and abs(x) <= 255 for x in (*L, *R)),
            "integer out of range")
    a = Logic()
    sign = a.bit((w+1)//2, 2, F(1, 2))
    sx = a.selectors(1, NX, sign, i)
    sy = a.selectors(0, NY, sign, j)
    copies = [tuple(a.integer(x) for x in v) for v in (L, R)]
    for site, (point, select) in enumerate(((A, sx), (B, sy))):
        coords = (a.slot(site, point[0], 0, 1, F(1, 4)),
                  a.slot(site, point[1], 0, 1, F(1, 16)),
                  a.slot(site, point[2], -1, 2, F(0)))
        a.rows(site, coords, select, copies[site], copies[1-site], sign)
    return a

def registers(circuit, rotate=0):
    """List the phase alphabets, G weights, H labels and physical wires."""
    result = []
    for k, (site, p) in circuit.visible.items():
        result.append((site, (0, 7), (p.denominator-p.numerator, p.numerator),
                       circuit.val[k], k))
    fresh = len(circuit.val)
    extra = []
    for j, h in enumerate(circuit.hidden):
        # Rotating the three allowed triples does not change a marginal.
        for r, alphabet in enumerate(MASK):
            label = (rotate+r*circuit.val[h]) % 3
            result.append((2, alphabet, (1, 1, 1), label, fresh+r))
        extra.append((h, h, h))
        extra.append((fresh, fresh+1, fresh+2, -h))
        fresh += 3
    return result, extra, fresh


def triples(relations, fresh):
    """Replace longer sums of phase changes by ternary equations."""
    result = []
    sums = []
    for row in relations:
        items = list(row)
        while len(items) > 3:
            a, b = items.pop(), items.pop()
            result.append((a, b, -fresh))
            sums.append((fresh, a, b))
            items.append(fresh)
            fresh += 1
        result.append(tuple(items + [0]*(3-len(items))))
    return result, sums, fresh


class Network:
    """Sparse registers and rigid entries. No d-by-d array is allocated."""
    def __init__(self, base):
        self.base = base
        self.registers, extra, n = registers(base)
        self.rows, self.sums, n = triples(chain(base.relations, extra), n)
        # For each variable the six signed copies are joined by five
        # opposite-sign equations. The resulting incidence graph is a path.
        self.variables = n - 2
        for k in range(2, n):
            self.rows.extend(((k, -k, 0), (0, -k, k), (-k, 0, k),
                              (-k, k, 0), (0, k, -k)))
        self.occ = {}
        self.d = 0
        self.mark((0, 0, 0))  # base
        self.offsets = []
        for site, alphabet, _, _, k in self.registers:
            self.offsets.append(self.d)
            size = 1 + len(alphabet)*(len(alphabet)-1)
            for j in range(size):
                # The second vector component carries the wire itself.
                # A spectator ties each higher power to its own base.
                names = [None]*3
                names[site if j < 2 else (site+1) % 3] = k if j == 1 else 0
                self.mark(names)
        self.row_start = self.d
        for row in self.rows:
            self.mark(row)
        self.links = []
        for (site, _), positions in self.occ.items():
            hub = self.d
            self.d += 1
            if len(positions) == 1:
                positions.append(self.d)
                self.d += 1
            for v in positions:
                self.links.append((site, hub, v))

    def mark(self, names):
        for site, name in enumerate(names):
            if name is not None:
                self.occ.setdefault((site, name), []).append(self.d)
        self.d += 1

    def summary(self):
        return {
            "local_dimension": self.d,
            "visible_bits": len(self.base.visible),
            "hidden_bits": len(self.base.hidden),
            "full_adders": self.base.operations["full_adders"],
            "phase_registers": len(self.registers),
            "wire_variables": self.variables,
            "ternary_equations": len(self.rows),
            "rigid_edges": len(self.links),
            "strict_diagonal_dominance_margin_above": "1/4",
        }

    def export(self, path):
        data = {"schema": "limits-ghz-v1", "d": self.d, "phase_denominator": 21,
                "alpha_denominator": 4*self.d,
                "registers": [(site, first, alphabet, weights, label)
                              for (site, alphabet, weights, label, _), first
                              in zip(self.registers, self.offsets)],
                "links": self.links}
        with path.open("xb") as fp:
            raw = json.dumps(data, separators=(",", ":")).encode("ascii")
            fp.write(gzip.compress(raw, mtime=0))

    def correction(self, alternative, rotate):
        """Recover diagonal phase corrections as residues modulo 21."""
        regs, _, _ = registers(alternative, rotate)
        require(self.base.relations == alternative.relations, "circuit changed")
        delta = {0: 0}
        for h in self.base.hidden:
            delta[h] = 7*(alternative.val[h]-self.base.val[h]) % 21
        for rec, old in zip(regs, self.registers, strict=True):
            site, alphabet, weights, label, k = rec
            require((site, alphabet, weights, k) == old[:3]+old[4:], "register changed")
            delta[k] = (alphabet[label]-alphabet[old[3]]) % 21

        def signed(x):
            return (-delta[-x]) % 21 if x < 0 else delta[x]

        for k, a, b in self.sums:
            delta[k] = (signed(a)+signed(b)) % 21
        # The diagonal U uses minus the change of the local column vector.
        tables = [bytearray(self.d) for _ in range(3)]
        for (site, alphabet, _, _, k), first in zip(regs, self.offsets):
            size = 1 + len(alphabet)*(len(alphabet)-1)
            for j in range(size):
                z = (j*delta[k]) % 21
                tables[site][first+j] = (-z) % 21
                tables[(site+2) % 3][first+j] = z
        for pos, row in enumerate(self.rows, self.row_start):
            for site, name in enumerate(row):
                tables[site][pos] = (-signed(name)) % 21
        for site, hub, v in self.links:
            if v < self.row_start+len(self.rows):
                t = tables[site][v]
            else:
                t = tables[site][hub]
                tables[site][v] = t
                tables[(site+1) % 3][v] = (-t) % 21
            tables[site][hub] = t
            tables[(site+1) % 3][hub] = (-t) % 21
        require(all((a+b+c) % 21 == 0 for a, b, c in zip(*tables)), "GHZ phase")
        require(all(tables[s][u] == tables[s][v] for s, u, v in self.links), "link phase")
        return tables


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--export", type=Path, help="new compressed JSON file")
    args = parser.parse_args()
    net = Network(logic())
    print(json.dumps(net.summary(), indent=2))
    if args.export:
        net.export(args.export)


if __name__ == "__main__":
    main()
