"""Check the communication region against a finite allocation problem.

Units in the dynamic program are fractions of arbitrarily long blocks.
The postselected slot is an asymptotic endpoint, not a one-copy instrument.
With no postselected slots the test also checks deterministic finite budgets.
"""
from functools import lru_cache
from itertools import product
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from tradeoff import plan


def compare(steps=6):
    @lru_cache(None)
    def optimal(n, a, b, g, left, right):
        # Cost to pad when no inputs remain, one per missing symbol.
        if not n or not (a+b):
            return a+b
        one, two = max(0, a-1), max(0, b-1)
        # Options per slot. Extra symbols can always be discarded.
        best = 1+optimal(n-1, one, two, g, left, right)
        if left and a:
            best = min(best, optimal(n-1, one, b, g, left-1, right))
        if right and b:
            best = min(best, optimal(n-1, a, two, g, left, right-1))
        if g:
            best = min(best, optimal(n-1, one, two, g-1, left, right))
        return best

    cases = 0
    deterministic = 0
    for a, b in product(range(2*steps+1), repeat=2):
        for g, left, right in product(range(steps+1), repeat=3):
            output = plan(a, b, g, left, right, steps)
            expect = optimal(steps, a, b, g, left, right)
            blocks = output["allocation"]
            if not (sum(blocks.values()) == steps and min(blocks.values()) >= 0
                    and output["fidelity_exponent"] == expect):
                raise AssertionError((a, b, g, left, right, output, expect))
            cases += 1
            deterministic += g == 0
    optimal.cache_clear()
    return {"directional_budgets": cases, "of_which_deterministic": deterministic}


if __name__ == "__main__":
    print(compare())
