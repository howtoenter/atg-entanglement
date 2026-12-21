"""Exact comparison with the seven cut constraints and the total yield."""
from fractions import Fraction as Q
from itertools import product
from pathlib import Path
import sys

sys.path[:0] = [str(p) for p in Path(__file__).resolve().parents[:2]]
from routing_rates import GROUPS, LINKS, PRICES, REPRESENTATIVES, bound, catalytic, dot
from routing_cone import charges, require

# Twice the nonnegative cut multipliers, in order A B C D P Q R.
MULTIPLIERS = ("0002000", "1111000", "0110001", "0000002",
               "0110110", "0000022", "0112110", "0222000",
               "0002022", "0200222", "0110132", "0202022",
               "0000224", "0222222")


def basic_cuts():
    result = []
    for side in ("A", "B", "C", "D", "AB", "AC", "AD"):
        w = tuple(int(len(set(e) & set(side)) == 1) for e in LINKS)
        g = tuple(int(0 < len(set(t) & set(side)) < len(t)) for t in GROUPS)
        n = tuple(1 if len(side) == 1 or side == p else 2 for p in ("AB", "AC", "AD"))
        result.append(n+w+g)
        require((n, w, g) in PRICES, "cut appears in price list")
    return result


def ratios():
    cuts = basic_cuts()
    require(len(MULTIPLIERS) == len(REPRESENTATIVES), "all representatives")
    for j, ((a, w), row) in enumerate(zip(REPRESENTATIVES, MULTIPLIERS), 1):
        price = next(x+y+z for x, y, z in PRICES if x+y == tuple(map(int, a+w)))
        coeff = tuple(map(int, row))
        require(len(coeff) == 7 and min(coeff) >= 0, "cut coefficients")
        paid = tuple(dot(coeff, col) for col in zip(*cuts))
        factor = 4 if j == 2 else 3
        require(all(l <= factor*z for l, z in zip(paid, price)), "input comparison")
        require(all(l >= 2*z for l, z in zip(paid[3:9], price[3:9])), "output comparison")
        require(max(price[:3]) <= 2*max(price[3:9]), "isolated cluster comparison")
    # Two sharp outer examples and a sharp inner example.
    no = (0,)*6
    for n, b, y, expected, total in (
            ((1, 0, 0), no, (1, 1, 0, 0, 0, 0), Q(1, 2), False),
            ((0, 1, 1), no, (2, 1, 0, 0, 0, 0), Q(2, 3), True),
            ((1, 0, 0), (0, 0, 0, 0, 0, 1), (1, 1, 0, 0, 0, 0), Q(1), True)):
        require(all(dot(v[3:9], y) <= dot(v[:9], n+b) for v in cuts), "cut example")
        require((sum(y) <= 2*sum(n)-max(n)+sum(b)) == total, "total comparison")
        f = catalytic(n, y, b)
        require(Q(f["limiting_catalytic_fidelity"]) == expected, "exact radial value")
    inner = catalytic((0, 0, 0), y, b, (0, 0, 0, 0, 1))
    require(inner["limiting_catalytic_fidelity"] == "1/2", "isolated cluster price")
    require(bound((2, 2, 2), (1, 3, 1, 3, 1, 3))[0] == Q(9, 4), "denominator four")


def count_orders(m):
    """Count labeled inventories and nonempty requests with no initial links or GHZs."""
    requests = []
    for a, b, c, d, e, f in product(range(m+1), repeat=6):
        if max(a+c+e, a+d+f, b+c+f, b+d+e) > m:
            continue
        y = (a, b, c, d, e, f)
        if sum(y):
            requests.append(y)
    cut, total, feasible = 0, 0, 0
    for i in range(m+1):
        for j in range(m-i+1):
            n = (i, j, m-i-j)
            for y in requests:
                if any(sum(y)-sum(y[2*t:2*t+2]) > 2*m-k for t, k in enumerate(n)):
                    continue
                cut += 1
                if sum(y) > 2*m-max(n):
                    continue
                total += 1
                if min(charges(n+y)) >= 0:
                    feasible += 1
    return [m, cut, total, feasible]


def verify_impact(full):
    ratios()
    return {"cut_certificates": len(MULTIPLIERS),
            "orders_by_size": [count_orders(m) for m in range(1, 6 if full else 4)]}


if __name__ == "__main__":
    print(verify_impact(True))
