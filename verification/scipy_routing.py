"""Optional independent floating-point primal check of the exact price formula.

The check builds the 25 inequalities directly and independently minimizes
the number of missing pairs and maximizes the fraction of whole targets.
No coefficients or bases are read from the price library.
"""
from collections import Counter
from fractions import Fraction as Q
from pathlib import Path
from random import Random
import sys

import numpy as np
import scipy
from scipy.optimize import linprog

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from routing_rates import catalytic, solve


def slacks(v):
    total, m = sum(v[3:]), sum(v[:3])
    a, b, c, d, e, f = v[3:]
    out = [m-a-c-e, m-a-d-f, m-b-c-f, m-b-d-e]
    for n, x, y in zip(v[:3], v[3::2], v[4::2]):
        z = 2*m-n-total
        out.extend((z, z+x, z+y, z+x+y, z+2*n-x-y, z+n-x, z+n-y))
    return np.array(out)


def main():
    rng = Random(802044)
    h = np.array([slacks(v) for v in np.eye(9)]).T
    edges = ("AB", "CD", "AC", "BD", "AD", "BC")
    groups = ("ABC", "ABD", "ACD", "BCD", "ABCD")
    options = [(i, j) for i, s in enumerate(groups) for j, e in enumerate(edges) if set(e) <= set(s)]
    unit = np.eye(6)
    change = np.hstack((unit, np.array([-unit[j] for _, j in options]).T))
    demand = -h[:, 3:] @ change
    equality = np.array([[0]*6+[int(i == t) for i, _ in options] for t in range(5)])
    periods = Counter()
    error = 0
    for it in range(2200):
        n = [rng.randrange(5) for _ in range(3)]
        stock = [rng.randrange(6) for _ in range(6)]
        target = [rng.randrange(14) for _ in range(6)]
        g = [rng.randrange(5) for _ in range(5)]
        if it % 6 == 0:
            n = [0]*3
        if it % 5 == 0:
            stock = [0]*6
        if it % 4 == 0:
            g = [0]*5
        cap = slacks(n+[-q for q in stock])
        rhs = [(0, None)]*len(options)
        first = linprog([-1]*6+[0]*len(options), A_ub=demand, b_ub=cap, A_eq=equality, b_eq=g,
                        bounds=[(0, q) for q in target]+rhs, method="highs")
        radial = np.column_stack((demand[:, :6] @ target, demand[:, 6:]))
        second = linprog([-1]+[0]*len(options), A_ub=radial, b_ub=cap, A_eq=equality[:, 5:], b_eq=g,
                         bounds=[(0, 1)]+rhs, method="highs")
        if not first.success or not second.success:
            raise ArithmeticError((it, first.message, second.message))
        data = solve(n, target, stock, g)
        loss = Q(data["loss_per_batch"])
        frac = Q(catalytic(n, target, stock, g)["limiting_catalytic_fidelity"])
        error = max(error, abs(float(loss)-(sum(target)+first.fun)), abs(float(frac)+second.fun))
        if error >= 1e-7:
            raise ArithmeticError((it, n, stock, target, g, error))
        periods[data["period"]] += 1
    print(f"SciPy {scipy.__version__}, 2200 instances, 4400 LPs, max absolute error {error:.3g}")
    print("Periods", sorted(periods.items()))


if __name__ == "__main__":
    main()
