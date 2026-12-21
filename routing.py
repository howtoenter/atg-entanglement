"""Plan deterministic Bell links from four-laboratory Fourier clusters and Bell stock.

All quantities refer to the same local dimension. See paper/routing.pdf for
the theorem and verification/routing_cone.py for the integer certificate.
The optional OpenQASM 3 export uses qubits. No credentials or SDK required.
"""
from __future__ import annotations

import argparse
from collections import Counter
from functools import lru_cache
from itertools import permutations
import json
from pathlib import Path

LABS = "ABCD"
LINKS = ("AB", "CD", "AC", "BD", "AD", "BC")
SPLITS = ("AB|CD", "AC|BD", "AD|BC")
# The first three entries count sources. A negative link consumes stock.
# The square entry is a formal vector, never run as a one-copy protocol.
STEPS = {
    "drop":          (0, 0, 0,   0,  0,  0,  0,  0, -1),
    "chain":         (0, 0, 0,   1, -1,  0,  0, -1, -1),
    "swap":          (0, 0, 0,   1,  0,  0, -1, -1,  0),
    "square":        (0, 0, 0,   1,  1, -1, -1, -1, -1),
    "unused":        (1, 0, 0,   0,  0,  0,  0,  0,  0),
    "cross":         (1, 0, 0,   0,  0,  1,  0,  0,  0),
    "exchange":      (1, 0, 0,   0,  0,  1,  1, -1, -1),
    "parallel":      (1, 0, 0,   0,  0,  1,  1,  0, -2),
    "double_ac":     (1, 0, 0,   0,  0,  2,  0, -1, -1),
    "internal":      (1, 0, 0,   1,  0,  0,  0,  0,  0),
    "move":          (1, 0, 0,   1,  0,  1,  0, -1,  0),
    "free":          (1, 0, 0,   1,  1,  0,  0,  0, -1),
    "double_ab":     (1, 0, 0,   2,  0,  0,  0, -1, -1),
    "replace":       (1, 1, 0,   1, -1,  0,  0,  1,  1),
    "triangle":      (1, 1, 0,   1,  0,  1,  0,  0,  1),
    "bend":          (1, 1, 0,   1,  1,  0,  0,  1,  0),
    "path":          (1, 1, 0,   1,  1,  1,  0,  0,  0),
    "free_two":      (1, 1, 0,   1,  1,  1,  1,  0, -1),
    "weave":         (2, 0, 0,   0,  0,  1,  1,  1, -1),
    "exchange_plus": (2, 0, 0,   1,  1,  1,  1, -1, -1),
    "bridge":        (2, 0, 0,   2,  2,  1, -1, -1, -1),
    "five":          (1, 1, 1,   1,  1,  1,  1,  1,  0),
    "weave_plus":    (2, 1, 0,   0,  0,  2,  0,  1,  1),
    "shift":         (2, 1, 0,   2,  0,  0,  0,  1,  1),
    "balanced":      (2, 1, 0,   2,  2,  0,  0,  0,  0),
    "bridge_plus":   (2, 1, 0,   2,  2,  2,  0, -1, -1),
    "eight":         (2, 2, 1,   2,  2,  2,  2,  0,  0),
}
DOUBLE = "two_squares"
STEPS[DOUBLE] = tuple(2*i for i in STEPS["square"])


def relabel(v, order):
    """Map the canonical names ABCD to the four letters of order."""
    if sorted(order) != list(LABS):
        raise ValueError("expected a permutation of ABCD")
    trans = str.maketrans(LABS, order)
    result = [0]*9
    for j, edge in enumerate(LINKS):
        k = LINKS.index("".join(sorted(edge.translate(trans))))
        result[k+3] = v[j+3]
        result[k//2] = v[j//2]
    return tuple(result)


def vector(step):
    name, order = step
    return relabel(STEPS[name], order)


def _library():
    table = {}
    for name, v in STEPS.items():
        for orientation in permutations(LABS):
            order = "".join(orientation)
            table.setdefault(relabel(v, order), (name, order))
    return table


LIBRARY = _library()


def _validate(values, length, what):
    values = tuple(values)
    if len(values) != length or any(type(x) is not int or x < 0 for x in values):
        raise ValueError(f"expected {length} nonnegative integers for {what}")
    return values


def limits(v):
    """Yield (name, demand, capacity) for signed link increments."""
    n, x = v[:3], v[3:]
    m, total = sum(n), sum(x)
    for lab in LABS:
        yield f"degree {lab}", sum(t for e, t in zip(LINKS, x) if lab in e), m
    for j, pair in enumerate(SPLITS):
        both = x[2*j]+x[2*j+1]
        yield f"total at {pair}", total, 2*m-n[j]
        yield f"cut {pair}", total-both, 2*m-n[j]
        yield f"total plus {pair}", total+both, 2*m+n[j]
        for k in (2*j, 2*j+1):
            yield f"total minus {LINKS[k]}", total-x[k], 2*m-n[j]
            yield f"total plus {LINKS[k]}", total+x[k], 2*m


def _slacks(v):
    return v[:3]+tuple(cap-demand for _, demand, cap in limits(v))


def _fits(v, h):
    return all(min(0, x) <= y <= max(0, x) for x, y in zip(v, h))


def _subtract(v, h, count=1):
    return tuple(x-count*y for x, y in zip(v, h))


def _ordered_key(h):
    return (-sum(h[:3]), -sum(h[3:]), h)


BASIS = tuple((h, _slacks(h)) for h in sorted(LIBRARY, key=_ordered_key)
              if LIBRARY[h][0] != DOUBLE)


def _reduce(v):
    # Each iteration makes a positive coordinate or a nonnegative slack
    # smaller than its value on the chosen primitive. All decrease weakly
    # in absolute value. Runtime is independent of the number of copies
    # apart from integer arithmetic.
    out = Counter()
    while any(v):
        available = _slacks(v)
        for h, charges in BASIS:
            if not _fits(v, h):
                continue
            bounds = [a//b for a, b in zip(available, charges) if b]
            bounds.extend(a//b for a, b in zip(v[3:], h[3:]) if b)
            count = min(bounds)
            if count > 0:
                out[h] += count
                v = _subtract(v, h, count)
                break
        else:
            raise ArithmeticError("missing primitive in certified cone")
    return out


@lru_cache(maxsize=512)
def _without_square(v):
    """Only used for the bounded sum of two primitives."""
    if not any(v):
        return ()
    if v in LIBRARY and LIBRARY[v][0] != "square":
        return (v,)
    for h, _ in BASIS:
        if LIBRARY[h][0] == "square" or not _fits(v, h):
            continue
        rest = _subtract(v, h)
        if min(_slacks(rest)) >= 0:
            answer = _without_square(rest)
            if answer is not None:
                return (h,)+answer
    return None


def _resolve(raw):
    # Compatible square obstructions necessarily use the same diagonals.
    blocks = raw.copy()
    for square in list(raw):
        if LIBRARY[square][0] != "square":
            continue
        pairs, odd = divmod(blocks.pop(square), 2)
        if pairs:
            blocks[tuple(2*i for i in square)] += pairs
        if not odd:
            continue
        for h in list(blocks):
            if not blocks[h] or LIBRARY[h][0] == DOUBLE:
                continue
            repl = _without_square(tuple(a+b for a, b in zip(square, h)))
            if repl is not None:
                blocks[h] -= 1
                blocks.update(repl)
                break
        else:
            return None
    return +blocks


def _dictionary(values):
    return {link: k for link, k in zip(LINKS, values) if k}


def plan(counts, target, stock=(0,)*6):
    """Return a checked single-batch plan, or give the exact scope of a fallback."""
    n = _validate(counts, 3, "clusters")
    y = _validate(target, 6, "target")
    b = _validate(stock, 6, "stock")
    x = _subtract(y, b)
    v = n+x
    result = {"clusters": dict(zip(SPLITS, n)), "stock": _dictionary(b),
              "target": _dictionary(y)}
    failed = [{"constraint": name, "value": value, "limit": cap, "excess": value-cap}
              for name, value, cap in limits(v) if value > cap]
    if failed:
        return dict(result, status="impossible", violations=failed)
    raw = _reduce(v)
    blocks = _resolve(raw)
    factor = 1
    if blocks is None:
        if sum(n):
            raise ArithmeticError("unresolved square in a cluster instance")
        factor = 2
        blocks = _resolve(Counter({k: 2*c for k, c in raw.items()}))
    if blocks is None:
        raise ArithmeticError("unresolved doubled square")
    kept = [min(a, t)*factor for a, t in zip(y, b)]
    schedule = []
    balance = [0]*9
    for h, count in sorted(blocks.items(), key=lambda z: _ordered_key(z[0])):
        name, order = LIBRARY[h]
        if name == "square" or count < 1 or not _fits(tuple(factor*t for t in v), h):
            raise ArithmeticError("invalid protocol step")
        for i, value in enumerate(h):
            balance[i] += count*value
        schedule.append({"template": name, "ABCD_to": order, "repeat": count})
    if balance != [factor*t for t in v]:
        raise ArithmeticError("invalid resource balance")
    result.update(status="feasible" if factor == 1 else "two_batches",
                  batches=factor, untouched=_dictionary(kept), schedule=schedule)
    if factor == 2:
        result["scope"] = ("Double both the input and the target. This construction "
                           "does not decide single-batch feasibility for Bell-only stock.")
    return result


def parse_links(words):
    values = Counter()
    for item in words:
        lab, sep, count = item.partition("=")
        key = "".join(sorted(lab.upper()))
        if key not in LINKS or not sep or not count.isascii() or not count.isdigit():
            raise ValueError(f"expected a link and a nonnegative count, got {item!r}")
        values[key] += int(count)
    return tuple(values[k] for k in LINKS)


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("counts", type=int, nargs=3, metavar="N")
    p.add_argument("--target", nargs="+", required=True, metavar="AB=2")
    p.add_argument("--stock", nargs="*", default=[], metavar="AC=1")
    p.add_argument("--qasm", type=Path, help="create a new qubit circuit for the reported schedule")
    args = p.parse_args()
    try:
        result = plan(args.counts, parse_links(args.target), parse_links(args.stock))
        if args.qasm and result["status"] != "impossible":
            from routing_circuit import circuit
            source = circuit(result)
            with args.qasm.open("x", encoding="utf8", newline="\n") as stream:
                stream.write(source)
            result["circuit"] = str(args.qasm)
    except (OSError, ValueError) as exc:
        p.error(str(exc))
    print(json.dumps(result, indent=2))


if __name__ == "__main__":
    main()
