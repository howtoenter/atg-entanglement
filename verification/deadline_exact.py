"""Exact checks for the finite-deadline construction. Standard library only.

All probabilities are rational. The block weights and phase action are
checked without taking matrix square roots. The derivative constant uses
a separate quadratic field. Run with --full for all stated horizons.
"""
import argparse
from fractions import Fraction as Q
from itertools import product
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import deadline as kit
import infinite
from cycle_exact import IJ, add, check, diagonal_action, matrix, mul, power, scale


def weights(site, spec):
    """The three blocks as affine combinations of E(0), E(1) and E(3)."""
    if len(spec) == 2:
        k, t = spec
        check(k in range(4) and (site == 0 or t == 0), "bad effect")
        check((k in (0, 3) and -1 <= t <= 0) or
              (k in (1, 2) and 0 <= t <= 1), "matrix lower bound")
        row = (Q(3-k, 3)-t/15, Q(k, 3)-t/15, 2*t/15)
        return row*3
    check(all(k in ((0, 1, 3) if site == 0 else (0, 1)) for k in spec), "alphabet")
    return tuple(int(a == b) for a in spec for b in (0, 1, 3))


def check_phase(a, b, phase):
    """Scaled entries in the integral fifth-root ring on all ordered pairs."""
    check((sum(a)+2*sum(b)) % 5 == 2, "uncorrectable residue")
    for side, word in enumerate((a, b)):
        h = matrix(side, infinite.BASE[side])
        actual = diagonal_action(h, phase, 1 if side == 0 else -1)
        expected = {(j, k): scale(6*int(j == k), power(0)) for j, k in IJ}
        for j, t in enumerate(word):
            i = 2*j+side
            block = (i, (i+1) % 6, i+6)
            for x, y in product(range(3), repeat=2):
                if x != y:
                    expected[block[x], block[y]] = scale(3, power((x-y)*t*(1 if not side else -2)))
        check(actual == expected, "wrong correcting phase")


def walk(m, seen):
    nodes = kit.tree(m)
    queue = [(len(nodes)-1, Q(1), 0, ((1, Q()), (1, Q())))]
    visited = set()
    reached = Q()
    cost = Q()
    last, count, approx = 0, 0, 0
    while queue:
        node, mass, depth, state = queue.pop()
        check(node not in visited, "unexpected node reuse")
        visited.add(node)
        side, choices = nodes[node]
        check(side in (0, 1) and sum(p for p, _, _ in choices) == 1, "instrument")
        values = [[] for _ in range(9)]
        for p, spec, nxt in choices:
            check(p > 0 and isinstance(p, Q), "rational probability")
            for col, x in zip(values, weights(side, spec), strict=True):
                col.append(p*x)
            both = list(state)
            both[side] = spec
            if isinstance(nxt, int):
                check(0 <= nxt < node, "backward labels")
                queue.append((nxt, mass*p, depth+1, both))
                continue
            a, b = both
            check(len(b) == 3, "missing B label")
            if len(a) == 2:
                e, t = a
                check(e in (0, 3) and -1 <= t < 0, "invalid A exit")
                a = (e//3,)*3
                cost += mass*p*t**2
                approx += 1
            if (a, b, nxt) not in seen:
                check_phase(a, b, nxt)
                seen.add((a, b, nxt))
            reached += mass*p
            count += 1
            last = max(last, depth+1)
        check(tuple(map(sum, values)) == weights(side, state[side]), "failed local split")
    check(len(visited) == len(nodes) == 4*m+3 and reached == 1, "missing branch")
    check(cost == Q(2, m*4**m) == 100*kit.bound(m), "loss budget")
    check(last == 2*m+1 and count == 9*m+12 and approx == 3*m, "count or deadline")
    return count, approx, len(nodes)

def constants():
    """Compute the leading constant from the actual block in Z[w]/Phi_5(w)."""
    def conjugate(z):
        return add(*(scale(x, power(-j)) for j, x in enumerate(z)))

    def abs2(z):
        return mul(z, conjugate(z))

    def real(a, b=0):
        return add(scale(a+b, power(0)), scale(2*b, power(1)), scale(2*b, power(4)))

    v = [[scale(Q(1, 30), add(scale(2, power(3*(i-j))), scale(-1, power(i-j)),
                                scale(-1, power(0)))) for j in range(3)] for i in range(3)]
    f = add(*(abs2(x) for row in v for x in row))
    check(f == real(Q(45, 900), Q(5, 900)), "block Frobenius norm")
    for k in (0, 1):
        a = [add(*(mul(x, power(k*j)) for j, x in enumerate(row))) for row in v]
        mean = scale(Q(1, 3), add(*(mul(x, power(-k*j)) for j, x in enumerate(a))))
        cross = add(scale(Q(1, 3), add(*map(abs2, a))), scale(-1, abs2(mean)))
        # Half the squared Frobenius norm of the square-root derivative.
        p = abs2(mean)
        c = scale(Q(1, 2), add(scale(Q(1, 8), p), scale(Q(4, 9), cross),
                              scale(Q(1, 2), add(f, scale(-1, p), scale(-2, cross)))))
        check(c == real(Q(1381, 155520), Q(215, 155520)), "leading coefficient")
    check(Q(9, 4)**2 > 5 and Q(77, 100)**2 < Q(3, 5), "radical brackets")
    check((45+5*Q(9, 4))/3600 < (Q(4, 5)+Q(77, 100))/100, "one-percent bound")


def verify(full):
    seen = set()
    constants()
    end = 64 if full else 5
    rows = [walk(m, seen) for m in range(1, end+1)]
    count, approx, splits = map(sum, zip(*rows))
    return {"pair_counts": end, "largest_deadline": 2*end+1, "records": count,
            "imperfect_exits": approx, "local_splits": splits,
            "distinct_phase_corrections": len(seen), "phase_entries": 2*len(IJ)*len(seen),
            "scaled_deficit_limit": "(1381+215*sqrt(5))/155520"}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--full", action="store_true")
    print(verify(parser.parse_args().full))
