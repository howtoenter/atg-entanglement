
"""Planar fidelity certificates for qubit graph states. Python 3.10+.

Use integers for ranks and bits. Prices use floating point and the exact
angular integration formula (no sampling). For publication-quality certified
rounding, evaluate symbolic formulas or interval arithmetic separately.
"""
from __future__ import annotations

import argparse
from functools import lru_cache
import json
from math import atan2, cos, dist, fsum, hypot, isfinite, log2, pi, sin, sqrt
from pathlib import Path
from typing import Callable, Sequence

Point = tuple[float, float]


def binary_rank(rows: Sequence[int]) -> int:
    """Rank over GF(2), storing rows as nonnegative integer bit sets."""
    pivots = {}
    for row in rows:
        if type(row) is not int or row < 0:
            raise ValueError("binary rows must be nonnegative integers")
        while row:
            pivot = row.bit_length() - 1
            if pivot not in pivots:
                pivots[pivot] = row
                break
            row ^= pivots[pivot]
    return len(pivots)


def checked_pair(i, j, n):
    if not all(type(v) is int and 0 <= v < n for v in (i, j)) or i == j:
        raise ValueError(f"invalid endpoints {(i, j)} for {n} sites")


def adjacency(n: int, edges: Sequence[Sequence[int]]) -> tuple[int, ...]:
    rows = [0] * n
    for i, j in edges:
        checked_pair(i, j, n)
        if rows[i] >> j & 1:
            raise ValueError("repeated graph edge")
        rows[i] |= 1 << j
        rows[j] |= 1 << i
    return tuple(rows)


def graph_logrank(rows: Sequence[int], mask: int) -> int:
    """For graph amplitudes (-1)^Q the independent row characters are orthogonal."""
    return binary_rank([r & ~mask for i, r in enumerate(rows) if mask >> i & 1])


def validate_points(points) -> list[Point]:
    out = []
    for x, y in points:
        if any(type(a) not in (float,int) or not isfinite(a) for a in (x,y)):
            raise ValueError("coordinates must be finite real numbers")
        out.append((float(x),float(y)))
    return out


def angular_sectors(points: Sequence[Point]):
    """Yield a decreasing order and the integrated direction in each chamber."""
    walls = {0.0, 2*pi}
    for i, (x,y) in enumerate(points):
        for u, v in points[:i]:
            if (u,v) != (x,y):
                a = atan2(x-u, v-y) % pi
                walls.update((a, a+pi))
    walls = sorted(walls)
    for a,b in zip(walls, walls[1:]):
        t = (a+b)/2
        dx, dy = cos(t), sin(t)
        order = sorted(range(len(points)),
                       key=lambda i: points[i][0]*dx + points[i][1]*dy, reverse=True)
        # integral of (cos,sin) over the sector, stable for narrow sectors
        yield order, 2*sin((b-a)/2)*dx, 2*sin((b-a)/2)*dy


def planar_value(points: Sequence[Point], cut_bits: Callable[[int], float]) -> float:
    """Gaussian cut integral for a symmetric log-rank oracle on bit masks."""
    pts = validate_points(points)
    cache = lru_cache(maxsize=None)(cut_bits)

    def terms():
        for order, gx, gy in angular_sectors(pts):
            mask = 0
            for i, j in zip(order, order[1:]):
                mask |= 1 << i
                if pts[i] == pts[j]:
                    continue
                dx, dy = pts[i][0]-pts[j][0], pts[i][1]-pts[j][1]
                # The radial integral contributes 1/4 in dimension two.
                gap = dx*gx + dy*gy
                yield max(0.0, gap)*cache(mask)/4
    return fsum(terms())


def logsum2(values: Sequence[float]) -> float:
    m = max(values)
    if not isfinite(m):
        raise ValueError("nonfinite log-weight")
    return m + log2(fsum(2**(x-m) for x in values))


def natural(n, positive=False):
    if type(n) is not int or n < int(positive):
        raise ValueError("expected a positive integer" if positive else "expected a nonnegative integer")
    return n


def evaluate(model: dict) -> dict:
    """Certify a sum of branch classes. A multiplicity counts identical budgets."""
    pts = validate_points(model["positions"])
    rows = adjacency(len(pts), model["graph_edges"])
    copies = natural(model.get("copies", 1), positive=True)
    width = planar_value(pts, lambda _: 1)
    if not (isfinite(width) and width > 0):
        raise ValueError("positive output width required")
    price = planar_value(pts, lambda mask: graph_logrank(rows,mask))
    weights, branches = [], []
    if not model["branches"]:
        raise ValueError("at least one branch is required")
    for branch in model["branches"]:
        locations = pts + validate_points(branch.get("auxiliary_positions", []))
        lengths = []
        for i,j,bits in branch["wires"]:
            checked_pair(i,j,len(locations))
            lengths.append(natural(bits)*dist(locations[i], locations[j]))
        cost = fsum(lengths)
        count = natural(branch.get("multiplicity",1), positive=True)
        weight = (cost - copies*price)/width + log2(count)
        weights.append(weight)
        branches.append({"cost":cost,"multiplicity": count, "log2_contribution":weight})
    log_bound = min(0.0,logsum2(weights))
    return {"width":width, "target_bits_per_copy":price, "target_copies":copies,
            "branches":branches, "log2_fidelity_upper":log_bound,
            "fidelity_upper":2**log_bound if log_bound >= -1022 else None,
            "arithmetic":"binary64 estimate; use the log bound when linear output is null"}


def pentagon_rates(log_dimension: float) -> dict:
    """Theorem 12. Input log2(q); evaluates the entropy optimum without q**lambda overflow."""
    n = float(log_dimension)
    if not isfinite(n) or n < 1:
        raise ValueError("expected log2(q) >= 1")
    tau = (1 + sqrt(5))/2
    k = 4*sin(pi/5)/5
    lam = 2.5*(k-.4)/(.8-k)
    p = min(1-k,1/(1+4*2**(-n*lam)))
    t = (p-.2)/(.8-k)
    entropy = -p*log2(p)-(1-p)*log2((1-p)/4)
    return {"lower":(1-t)*.4+t*k+.4*entropy/n,
            "upper":(.8+log2(5)/n)/tau, "p":p, "t":t}


def two_routes(a: float, b: float, plus: float, minus: float) -> dict:
    """Theorem 11. Inputs are log2 dimensions and rank budgets per copy.

    The deficit exponent uses a midpoint between the two strict constraints.
    It is a valid analytic witness before rounding, not necessarily the best.
    """
    if (not all(isfinite(x) for x in (a,b,plus,minus)) or min(a,b)<=0 or min(plus,minus)<0):
        raise ValueError("positive log-dimensions and nonnegative budgets required")
    s = a+b
    c2 = 2*(a*a+b*b)
    if max(plus, minus) >= s or plus*plus + minus*minus >= c2:
        return {"feasible": True, "exponent": 0.0}
    z = (max((a-b)**2,plus**2)+min(s*s,c2-minus**2))/2
    mu = (z-a*a-b*b)/(2*a*b)
    if not -1 < mu < 1:
        raise ValueError("too close to the boundary for a reliable floating-point witness")
    width = sqrt(2+2*mu)+sqrt(2-2*mu)
    pp, pm = sqrt(z),sqrt(c2-z)
    if pp <= plus or pm <= minus:
        raise ValueError("insufficient precision for strict inequalities")
    return {"feasible": False, "cos_angle":mu,"width":width,
            "loads":[pp,pm],"exponent":min(pp-plus,pm-minus)**2/(s*width)}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    group = parser.add_mutually_exclusive_group(required=True)
    group.add_argument("--graph", type=Path, help="graph-state network description in JSON")
    group.add_argument("--pentagon", type=float, metavar="LOG2_Q", help="five-cycle rates")
    group.add_argument("--routes", type=float, nargs=4,
                       metavar=("A","B","R_PLUS","R_MINUS"), help="two-route threshold in bits")
    args = parser.parse_args()
    try:
        if args.graph is not None:
            result = evaluate(json.loads(args.graph.read_text(encoding="utf-8")))
        elif args.pentagon is not None:
            result = pentagon_rates(args.pentagon)
        else:
            result = two_routes(*args.routes)
        print(json.dumps(result, ensure_ascii=False, indent=2, allow_nan=False))
    except (OSError, KeyError, IndexError, AttributeError, TypeError, ValueError, ArithmeticError) as error:
        parser.error(str(error))


if __name__ == "__main__":
    main()
