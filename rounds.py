"""Minimum deterministic broadcast count for a finite Abelian symmetry action.

Input consists of the cyclic orders of the character group and, for each
party, ALL nonidentity labels in the Fourier support of its target effect.
See paper/rounds.pdf and paper/closure.pdf for the hypotheses. This program does not test
the state's full stabilizer or the invariant parts of the target effects.

Examples:
  python rounds.py --chain 4
  python rounds.py --qutrit
  python rounds.py --input examples/ternary-rounds.json
"""
import argparse
from collections import deque
from itertools import product
import json
from pathlib import Path


def elementwise(x, y, orders):
    return tuple((a+b) % d for a, b, d in zip(x, y, orders))


def subgroup(labels, orders):
    """Generated subgroup in a product of cyclic groups."""
    zero = (0,)*len(orders)
    out = {zero}
    for label in labels:
        if label in out:
            continue
        pending = [zero]
        t = label
        while t not in out:
            pending.append(t)
            t = elementwise(t, label, orders)
        out = {elementwise(a, b, orders) for a in out for b in pending}
    return out


def instance(orders, supports):
    orders = tuple(orders)
    if not orders or any(type(d) is not int or d < 2 for d in orders):
        raise ValueError("cycle orders must be integers >= 2")
    if not isinstance(supports, dict) or not supports:
        raise ValueError("expected a nonempty dictionary of parties")
    names = tuple(supports)
    active = []
    for name in names:
        if not isinstance(name, str) or not name:
            raise ValueError("party names must be nonempty strings")
        labels = set()
        for x in supports[name]:
            if (len(x) != len(orders) or
                    any(type(v) is not int or not 0 <= v < d for v, d in zip(x, orders)) or not any(x)):
                raise ValueError(f"invalid nonidentity character at {name}")
            labels.add(tuple(x))
        if any(tuple(-v % d for v, d in zip(x, orders)) not in labels for x in labels):
            raise ValueError(f"missing conjugate character at {name}")
        active.append(frozenset(labels))
    return orders, names, tuple(active)


def deletions(state, orders):
    for i, side in enumerate(state):
        if not side:
            continue
        others = frozenset().union(*state[:i], *state[i+1:])
        keep = side.intersection(subgroup(others, orders))
        if keep != side:
            yield i, state[:i]+(keep,)+state[i+1:]


def solve(orders, supports):
    """Shortest reverse schedule. A move averages over all allowed symmetries."""
    orders, names, initial = instance(orders, supports)
    path = {initial: ()}
    todo = deque([initial])
    while todo:
        state = todo.popleft()
        if not any(state):
            return {"attainable_in_closure": True, "minimum_rounds": len(path[state]),
                    "broadcast_order": list(reversed(path[state])), "states_seen": len(path)}
        terminal = True
        for i, child in deletions(state, orders):
            terminal = False
            if child not in path:
                path[child] = path[state] + (names[i],)
                todo.append(child)
        if terminal:
            # Any nonempty fixed point is retained by every other schedule.
            return {"attainable_in_closure": False, "minimum_rounds": None,
                    "remaining": {n: [list(x) for x in sorted(s)] for n, s in zip(names, state)},
                    "states_seen": len(path)}
    raise ArithmeticError("strict deletions must terminate")


def chain(m):
    """Full support of the three-party family, including product labels."""
    if type(m) is not int or m < 1:
        raise ValueError("positive number of triples required")
    out = {"A": [], "B": [], "C": []}
    for parity, name in enumerate(("A", "B")):
        groups = []
        for j in range(parity, m, 2):
            choices = [(0,)*m]
            for value in (1, 2):
                v = [0]*m
                v[j] = value
                choices.append(tuple(v))
                if j:
                    v[j-1] = value
                    choices.append(tuple(v))
            groups.append(choices)
        for entries in product(*groups):
            if any(any(t) for t in entries):
                out[name].append(list(map(sum, zip(*entries))))
    return {"orders": [3]*m, "supports": out}


def qutrit():
    return {"orders": [3, 3],
            "supports": {"A": [[1, 0], [2, 0], [0, 1], [0, 2]],
                         "B": [[1, 1], [2, 2], [1, 2], [2, 1]], "C": []}}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--chain", type=int, metavar="M", help="M triples, local dimension 3^M")
    mode.add_argument("--qutrit", action="store_true", help="three-qutrit obstruction")
    mode.add_argument("--input", type=Path, help="JSON with orders and supports")
    args = parser.parse_args()
    try:
        if args.input is not None:
            data = json.loads(args.input.read_text(encoding="utf8"))
        elif args.qutrit:
            data = qutrit()
        else:
            data = chain(args.chain)
        print(json.dumps(solve(**data), indent=2))
    except (TypeError, ValueError, OSError) as exc:
        parser.error(str(exc))


if __name__ == "__main__":
    main()
