"""Finite stabilizer checks for paper/gap.pdf. Python 3.10+, no packages.

A flag is S <= T. T specifies the stabilizer ray in the input of the
contracted circuit. S specifies the input code on which it is an isometry.
For four inputs this program uses all symplectic subspaces. For five it
uses graph representatives and includes *all* local orientations of the
magic states. Every comparison in Q(sqrt(2)) uses integers.
"""
from __future__ import annotations

from collections import Counter
from functools import lru_cache
from itertools import combinations, product

from four_ports import all_spaces, commute


def require(ok, message):
    if not ok:
        raise ArithmeticError(message)


def positive(a, b):
    """Is a + b sqrt(2) positive?"""
    if b == 0:
        return a > 0
    if a == 0 or (a > 0) == (b > 0):
        return b > 0
    return (a*a > 2*b*b) == (a > 0)


def subspaces(n, r):
    """RREF basis of each r-plane, returned as a bitset of all its points."""
    for pivots in combinations(range(n), r):
        slots = [(i, j) for i, v in enumerate(pivots) for j in range(v+1, n)
                 if j not in pivots]
        for x in range(1 << len(slots)):
            rows = [1 << j for j in pivots]
            for k, (i, j) in enumerate(slots):
                rows[i] |= ((x >> k) & 1) << j
            space = [0]
            for j in rows:
                space += [k ^ j for k in space]
            yield sum(1 << k for k in space)


@lru_cache(None)
def planes(n):
    data = [(s, r) for r in range(n+1) for s in subspaces(n, r)]
    expected = {4: [1, 15, 35, 15, 1], 5: [1, 31, 155, 155, 31, 1]}
    require([sum(z == j for _, z in data) for j in range(n+1)] == expected[n],
            "Gaussian binomial coefficients")
    require(len(set(s for s, _ in data)) == len(data), "duplicate plane")
    return data


def dim(mask):
    return mask.bit_count().bit_length()-1


def bounds(n, supports, cuts, attainable):
    """h from product inputs. k from a Schmidt rank bound for any product.

    Both arguments use the same lab partition. Each set is a bitset
    indexed by a binary vector in T. Only maximal intersections T & L
    can improve dim(T & L) - dim(S & L).
    """
    avoid = [sum(1 << i for i, sup in enumerate(supports) if not sup & cut)
             for cut in range(1 << n)]
    geometry = [(avoid[j], avoid[~j], j.bit_count()-dim(avoid[~j])) for j in cuts]
    optimal = [(a, dim(a)) for a in attainable
               if not any(a != b and a & b == a for b in attainable)]
    for s, r in planes(n):
        k = max(0, max(v-r+dim(s & x)+dim(s & y) for x, y, v in geometry))
        h = n-r-max(t-dim(l & s) for l, t in optimal)
        require(0 <= k <= h <= n-r, "rank and product estimates disagree")
        yield s, r, h, k


def local_choices4(paired):
    if not paired:
        return [tuple(p << i for i, p in enumerate(x)) for x in product((1, 16, 17), repeat=4)]
    first = [a for a in range(1, 256) if not a & 204]
    two = [(a, b) for a, b in combinations(first, 2) if b < a ^ b and commute(a, b)]
    require(len(two) == 15, "two-qubit stabilizer choices")
    return [(a, b, c << 2, d << 3)
            for (a, b), c, d in product(two, (1, 16, 17), (1, 16, 17))]


def verify_four(paired):
    choices = local_choices4(paired)
    cuts = (3, 4, 8) if paired else range(1, 8)
    exceptional = total = 0
    for t in all_spaces():
        # Sorting a binary linear space as integers indexes it linearly:
        # take the unique basis reduced with the highest bit as pivot.
        require(all(t[i] ^ t[j] == t[i ^ j] for i in range(16) for j in (1, 2, 4, 8)),
                "basis indexing")
        zero = [sum(1 << j for j, p in enumerate(t) if commute(p, b)) for b in range(256)]
        allowed = {zero[u] & zero[v] & zero[w] & zero[z] for u, v, w, z in choices}
        for s, r, h, k in bounds(4, [(x | x >> 4) & 15 for x in t], cuts, allowed):
            total += 1
            if h == k:
                continue
            exceptional += 1
            p = t[s.bit_length()-1]
            require((r, h, k) == (1, 1, 0), "unexpected four-input exception")
            if paired:
                # A holds wires 0,1. Project on the local A factor a of p.
                # The ray has a fixed a and Schmidt rank two on
                # the cut separating the paired lab from the singles.
                a = p & 51
                require(a and p & 68 and p & 136 and
                        {w for w in t if not w & 204} == {0, a},
                        "conditional Bell obstruction")
            else:
                # Even products of the four local Paulis on the support
                # of p give the GHZ repetition subspace.
                parts = [p & (17 << i) for i in range(4)]
                require(all(parts) and all((u ^ v) in t for u, v in combinations(parts, 2))
                        and all(u not in t for u in parts), "GHZ obstruction")
    require(total == 2295*67 and exceptional == (810 if paired else 162), "flag counts")
    return {"flags": total, "cut_tight": total-exceptional, "exceptions": exceptional}


def swap_bit(x, j):
    return x ^ ((1 | 1 << j)*((x ^ (x >> j)) & 1))


def orbit(g):
    seen = {g}
    todo = [g]
    while todo:
        a = todo.pop()
        for j in range(len(a)):
            # Toggle every edge between different neighbors of j.
            t = tuple(x ^ a[j] ^ (1 << i) if (x >> j) & 1 else x for i, x in enumerate(a))
            if t not in seen:
                seen.add(t)
                todo.append(t)
        for j in range(1, len(a)):
            t = [swap_bit(x, j) for x in a]
            t[0], t[j] = t[j], t[0]
            if tuple(t) not in seen:
                seen.add(tuple(t))
                todo.append(tuple(t))
    return seen


def graphs(n):
    pairs = list(combinations(range(n), 2))
    seen = set()
    for x in range(1 << len(pairs)):
        g = [0]*n
        for i, (a, b) in enumerate(pairs):
            if (x >> i) & 1:
                g[a] |= 1 << b
                g[b] |= 1 << a
        if tuple(g) not in seen:
            t = orbit(tuple(g))
            require(t.isdisjoint(seen), "overlapping graph orbits")
            seen.update(t)
            yield tuple(g), len(t)
    require(len(seen) == 1 << len(pairs), "missing graphs")


def words(g):
    """Product of graph checks with generator mask x, written as signed Paulis."""
    for x in range(1 << len(g)):
        z = twice_edges = 0
        for i, a in enumerate(g):
            if x >> i & 1:
                z ^= a
                twice_edges += (x & a).bit_count()
        exponent = twice_edges+(x & z).bit_count()
        require(exponent % 2 == 0, "imaginary stabilizer")
        axes = tuple(((x >> i) & 1)+2*((z >> i) & 1) for i in range(len(g)))
        yield x, x | z, axes, (-1)**(exponent//2)


def gaps(w):
    allowed = {sum(1 << j for j, _, axes, _ in w if
                   all(a in (0, b) for a, b in zip(axes, lines)))
               for lines in product((1, 2, 3), repeat=5)}
    for s, r, h, k in bounds(5, [v for _, v, _, _ in w], range(1, 16), allowed):
        if h > k:
            yield s, r, h, k


def characters(w):
    """Orient a T state by its missing axis. Pauli signs restrict to a character.

    Output coefficients of eight times the expectation, including the
    stabilizer sign. Each nonzero coefficient is integral or sqrt(2)
    times an integer.
    """
    for missing in product((1, 2, 3), repeat=5):
        terms = []
        for j, support, axes, sign in w:
            if all(a != b for a, b in zip(axes, missing)):
                weight = support.bit_count()
                terms.append((j, weight, sign*(8 >> ((weight+1)//2))))
        for l in range(32):
            a = b = 0
            signed = []
            for j, weight, v in terms:
                if (j & l).bit_count() & 1:
                    v = -v
                a += v*(1-weight % 2)
                b += v*(weight % 2)
                signed.append((j, weight, v))
            yield (a, b), signed


def record(s, r, h, ray, signed):
    a, b = ray
    c = d = 0
    pattern = []
    for j, wt, v in signed:
        if (s >> j) & 1:
            c += v*(1-wt % 2)
            d += v*(wt % 2)
            if j:
                pattern.append(wt if v > 0 else -wt)
    require(not positive(-a, -b) and not positive(-c, -d), "negative projector mass")
    if not (c or d):
        require(not (a or b), "nonzero target with zero code mass")
        return None
    # G = (a+b sqrt(2))/(u+v sqrt(2)) is the factor over the best
    # projected product of Pauli eigenstates, on this one record.
    scale = 1 << (5-r-h)
    u, v = scale*c, scale*d
    if not positive(a-u, b-v):
        return None
    require(not positive(7*a-5*u-6*v, 7*b-5*v-3*u), "conditional ceiling")
    # b_code (G-1) = ((a-u)+(b-v)sqrt(2))/(8*2^(5-h)).
    # Compare with (sqrt(2)-1)/4 for rank one, half that for rank two.
    m = 1 << (7-h-r)
    require(r in (1, 2) and not positive(a-u+m, b-v-m), "excess ceiling")
    return r, h, a, b, tuple(sorted(pattern))


ROWS = {(2, 1, 16, 8, (-5, -5)): 2, (2, 1, 10, 7, (-4, -4)): 60,
        (2, 1, 18, 9, (-5,)): 60, (1, 2, 18, 9, (-5,)): 12,
        (2, 1, 26, 7, (-5, 4)): 4}


def verify_five():
    cases = Counter()
    rows = Counter()
    sizes = []
    for g, size in graphs(5):
        sizes.append(size)
        w = list(words(g))
        possible = list(gaps(w))
        cases.update((r, h, k) for _, r, h, k in possible)
        if not possible:
            continue
        for ray, signed in characters(w):
            for s, r, h, _ in possible:
                key = record(s, r, h, ray, signed)
                if key is not None:
                    rows[key] += 1
    require(len(sizes) == 11 and sum(sizes) == 1024, "graph census")
    require(cases == {(2, 1, 0): 83, (1, 1, 0): 2, (1, 2, 1): 22, (0, 3, 2): 1},
            "unresolved by the cuts")
    require(rows == ROWS, "gain patterns")
    return {"graph_class_sizes": sizes, "representative_flags": 374*len(sizes),
            "cut_exceptions": sum(cases.values()),
            "oriented_exceptions": sum(cases.values())*243*32,
            "positive_rows": [list(key[:4])+[list(key[4]), rows[key]] for key in sorted(rows)]}


def verify_magic(full=True):
    out = {"five_T": verify_five()}
    if full:
        out["four_singles"] = verify_four(False)
        out["pair_and_two_singles"] = verify_four(True)
    return out


if __name__ == "__main__":
    print(verify_magic())
