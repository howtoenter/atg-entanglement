
"""Finite model of the flag and boundary arguments. Only the standard library is used.

Each site is cyclic. Several sites can share one physical location, so direct
products of cyclic alphabets require no new algebra. All checks on finite
groups, word counts and coefficients are exact.
"""
from __future__ import annotations

from dataclasses import dataclass
from itertools import product, permutations
from math import lcm, prod
from random import Random
from typing import Iterable, Iterator

Word = tuple[int, ...]
Code = frozenset[Word]


def check(condition: bool, detail: object) -> None:
    if not condition:
        raise AssertionError(detail)


def words(radices: Word) -> Iterator[Word]:
    return product(*(range(n) for n in radices))


def translate(x: Word, y: Word, mod: Word) -> Word:
    return tuple((a + b) % m for a, b, m in zip(x, y, mod, strict=True))


def span(mod: Word, generators: Iterable[Word]) -> Code:
    c = frozenset({(0,) * len(mod)})
    for gen in generators:
        u = (0,) * len(mod)
        out = set()
        while True:
            out.update(translate(x, u, mod) for x in c)
            u = translate(u, gen, mod)
            if u in c:
                break
        c = frozenset(out)
    return c


def subgroups(mod: Word) -> Iterator[Code]:
    """Enumerate the subgroup lattice by adjoining one generator at a time."""
    elements = set(words(mod))
    trivial = span(mod, ())
    seen, pending = {trivial}, [trivial]
    while pending:
        c = pending.pop()
        yield c
        if len(c) == len(elements):
            continue
        covered = set(c)
        for gen in sorted(elements - c):
            if gen in covered:
                continue
            u = (0,) * len(mod)
            out = set()
            while True:
                out.update(translate(x, u, mod) for x in c)
                u = translate(u, gen, mod)
                if u in c:
                    break
            new = frozenset(out)
            # Only skip generators in this coset, not all generators in new.
            covered.update(translate(x, gen, mod) for x in c)
            if new not in seen:
                seen.add(new)
                pending.append(new)


def annihilator(mod: Word, c: Code) -> Code:
    # Independent, unoptimized character pairing. Avoid complex roots of unity.
    d = lcm(*mod)
    mul = tuple(d // m for m in mod)
    rows = [tuple(a * b for a, b in zip(x, mul, strict=True)) for x in c]
    return frozenset(
        y for y in words(mod)
        if all(sum(a * b for a, b in zip(row, y, strict=True)) % d == 0 for row in rows)
    )


def factors(n: int) -> Word:
    if n < 1:
        raise ValueError("cyclic group orders must be positive")
    out = []
    p = 2
    while p * p <= n:
        while n % p == 0:
            n //= p
            out.append(p)
        p += 1
    return tuple(out + ([n] if n > 1 else []))


@dataclass(frozen=True)
class Digit:
    site: int
    size: int
    low: int
    high: int


def flags(mod: Word, reverse: bool = False) -> tuple[Digit, ...]:
    digits = []
    for i, n in enumerate(mod):
        low = 1
        for p in factors(n)[::(-1 if reverse else 1)]:
            digits.append(Digit(i, p, low, n // (p * low)))
            low *= p
    return tuple(digits)


def encode(c: Code, digits: tuple[Digit, ...], dual: bool = False) -> Code:
    return frozenset(
        tuple((x[t.site] // (t.high if dual else t.low)) % t.size for t in digits)
        for x in c
    )


def orders(digits: tuple[Digit, ...]) -> Iterator[Word]:
    """Linear extensions, including interleavings when sites coincide."""
    for perm in permutations(range(len(digits))):
        if all(perm.index(i - 1) < perm.index(i) for i in range(1, len(perm))
               if digits[i - 1].site == digits[i].site):
            yield perm


def project(x: Word, order: Word) -> Word:
    return tuple(x[i] for i in order)


def projection_size(c: Code, order: Word) -> int:
    return len({project(x, order) for x in c})


def decision_tables(c: Code, sizes: Word, order: Word):
    """Infer every prefix rule from raw support, without group identities."""
    rules = {}
    free = []
    for pos, j in enumerate(order):
        prefixes = {}
        for x in c:
            prefixes.setdefault(project(x, order[:pos]), set()).add(x[j])
        counts = {len(v) for v in prefixes.values()}
        if counts == {sizes[j]}:
            free.append(j)
        elif counts == {1}:
            rules[j] = {pre: next(iter(allowed)) for pre, allowed in prefixes.items()}
        else:
            raise AssertionError(("irregular branching", j, counts, sizes))
    check(len(c) == prod(sizes[i] for i in free), ("word count", order))
    check(projection_size(c, tuple(free)) == len(c), ("input not injective", order))
    return frozenset(free), rules


def verify_flags(mod: Word, c: Code, reverse: bool = False) -> int:
    d = annihilator(mod, c)
    check(len(c) * len(d) == prod(mod), ("pairing", mod, c))
    ds = flags(mod, reverse)
    sizes = tuple(t.size for t in ds)
    a, b = encode(c, ds), encode(d, ds, True)
    check((len(a), len(b)) == (len(c), len(d)), "non-bijective digit encoding")
    cnt = 0
    for order in orders(ds):
        p, _ = decision_tables(a, sizes, order)
        q, _ = decision_tables(b, sizes, order[::-1])
        check(not (p & q) and p | q == frozenset(order), ("noncomplementary", mod, c, order))
        cnt += 1
    return cnt


def shift(o: Word, i: int, sign: int = 1) -> Word:
    return tuple(t + sign * (j == i) for j, t in enumerate(o))


def patch(sizes: Word, centers: tuple[Word, ...], seed: int):
    """Explicit signed/permuted factor graph, including dangling check ports."""
    rng = Random(seed)
    r = len(sizes)
    check(len(set(centers)) == len(centers) and all(len(o) == r for o in centers), "bad patch")
    junctions = sorted({shift(o, i) for o in centers for i in range(r)})
    outside = tuple((y, i) for y in junctions for i in range(r) if shift(y, i, -1) not in centers)
    tables = {}
    for o in centers:
        for i, n in enumerate(sizes):
            perm = list(range(n))
            rng.shuffle(perm)
            tables[o, i] = (tuple(perm), tuple(rng.choice((-1, 1)) for _ in range(n)))
    return junctions, outside, tables


def contract(a: Code, b: Code, sizes: Word, centers: tuple[Word, ...], data):
    """Direct contraction, independent of any order, counting paths before signs."""
    junctions, outside, tables = data
    r = len(sizes)
    boundary = {}
    local_indices = {y: tuple(i for i in range(r) if (y, i) in outside) for y in junctions}
    for symbols in product(a, repeat=len(centers)):
        fixed = {}
        sign = 1
        for o, x in zip(centers, symbols, strict=True):
            for i, letter in enumerate(x):
                vals, signs = tables[o, i]
                fixed[shift(o, i), i] = vals[letter]
                sign *= signs[letter]
        allowed = []
        for y in junctions:
            possibilities = [
                project(w, local_indices[y]) for w in b
                if all(w[i] == fixed.get((y, i), w[i]) for i in range(r))
            ]
            allowed.append(possibilities)
            if not possibilities:
                break
        if len(allowed) != len(junctions):
            continue
        for outputs in product(*allowed):
            word = sum(outputs, ())
            check(word not in boundary, ("multiple internal extensions", word))
            boundary[word] = sign
    return boundary


def sweep(a: Code, b: Code, sizes: Word, centers: tuple[Word, ...], data, order: Word):
    """Compute the very same signed boundary by a causal sweep."""
    junctions, outside, tables = data
    ins, _ = decision_tables(a, sizes, order)
    cin, crules = decision_tables(b, sizes, order[::-1])
    check(cin == frozenset(order) - ins, "wrong input assignment")
    tile_decoder = {project(x, tuple(sorted(ins))): x for x in a}
    inverse = {k: tuple(perm.index(i) for i in range(len(perm))) for k, (perm, _) in tables.items()}
    height = [len(order) - order.index(i) for i in range(len(order))]
    schedule = sorted(centers, key=lambda o: -sum(h * t for h, t in zip(height, o, strict=True)))
    incoming = [edge for edge in outside if edge[1] in cin]
    answer = {}
    for inp in words(tuple(sizes[i] for _, i in incoming)):
        known = dict(zip(incoming, inp, strict=True))
        sign = 1

        def read(y, i):
            if (y, i) not in known:
                check(i not in cin, ("noncausal dependency", y, i, order))
                earlier = order[order.index(i) + 1:][::-1]
                known[y, i] = crules[i][tuple(read(y, j) for j in earlier)]
            return known[y, i]

        for o in schedule:
            key = tuple(inverse[o, i][read(shift(o, i), i)] for i in sorted(ins))
            x = tile_decoder[key]
            for i, letter in enumerate(x):
                vals, signs = tables[o, i]
                sign *= signs[letter]
                if i in cin:
                    check((shift(o, i), i) not in known, "written twice")
                    known[shift(o, i), i] = vals[letter]
        out = tuple(read(*edge) for edge in outside)
        check(out not in answer, ("nonunique input", order))
        answer[out] = sign
    check(len(answer) == len(b) ** (len(junctions) - len(centers)), "boundary dimension")
    return answer


def verify_patch(mod: Word, generators: tuple[Word, ...], centers: tuple[Word, ...], seed: int):
    c = span(mod, generators)
    ds = flags(mod)
    sizes = tuple(t.size for t in ds)
    a, b = encode(c, ds), encode(annihilator(mod, c), ds, True)
    data = patch(sizes, centers, seed)
    target = contract(a, b, sizes, centers, data)
    n = 0
    for order in orders(ds):
        obtained = sweep(a, b, sizes, centers, data, order)
        check(target == obtained, ("sweep disagrees with contraction", mod, seed, order))
        n += 1
    return n, len(target)
