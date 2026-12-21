"""Finite bridge moment checks, including a sharp two-batch construction.

Integer arithmetic tests the raw-amplitude inequality on sample filters, not
all filters. The analytic proof is in S7. The inventory and circuit checks
use all source counts through size four and the physical recipe catalogue.
"""
from collections import Counter
from fractions import Fraction as Q
from itertools import product
from math import comb
from pathlib import Path
from random import Random
import sys

sys.path[:0] = [str(t) for t in Path(__file__).resolve().parents[:2]]
import audit
import bridge_blocks as joint
import pair_test
import processing
from processing_check import check, vectors
from witness import tail


def square(coeff):
    """Squared modulus at the primitive second, third or fourth root."""
    if len(coeff) == 2:
        return (coeff[0]-coeff[1])**2
    if len(coeff) == 3:
        a, b, c = coeff
        return a*a+b*b+c*c-a*b-b*c-c*a
    a, b, c, d = coeff
    return (a-c)**2+(b-d)**2


def sample(d, n, b, a, c, rng):
    # Two active coordinates per target register, zero extend to dimension d.
    # Local output coordinates are (x,z), x, (y,z), y respectively.
    labels = list(product(range(d), repeat=n))
    h, r, s = d**a, d**b, d**c

    def mat(keys, rows, cols):
        return {k: [[rng.randrange(-2, 3) for _ in range(cols)] for _ in range(rows)] for k in keys}

    first = mat(labels, h, 4)
    second = mat(product(labels, range(r)), s, 2)
    third = mat(labels, s, 4)
    fourth = mat(product(labels, range(r)), h, 2)
    out = list(product(range(2), repeat=3))
    poly = [[[0]*d for _ in out] for _ in out]
    left = right = 0
    for i, j, l in product(labels, labels, range(r)):
        z = sum(x*y for x, y in zip(i, j)) % d
        u = [sum(first[i][k][2*x+w]*fourth[j, l][k][y] for k in range(h)) for x, y, w in out]
        v = [sum(second[i, l][k][x]*third[j][k][2*y+w] for k in range(s)) for x, y, w in out]
        left += sum(t*t for t in u)
        right += sum(t*t for t in v)
        for x, row in zip(u, poly):
            for y, elem in zip(v, row):
                elem[z] += x*y
    hit = square([sum(row[i][k] for i, row in enumerate(poly)) for k in range(d)])
    p = sum(square(v) for row in poly for v in row)
    check(hit**2 <= d**(n+a+c)*p*left*right, ("bridge moment", d, n, b, a, c))
    return hit > 0


def schedules():
    # Inventory on (P, BD, AD, BC). Outputs (AB, CD, AC).
    # The entries in this order are S, T, X, Y, U, V, W from S7.
    rows = [((0, 1, 1, 0), (1, 0, 0)), ((0, 1, 0, 1), (0, 1, 0)),
            ((1, 0, 1, 0), (1, 0, 1)), ((1, 0, 0, 1), (0, 1, 1)),
            ((1, 0, 0, 1), (1, 1, 0)), ((1, 1, 0, 0), (1, 1, 0)),
            ((1, 0, 1, 0), (1, 1, 0))]
    out = []
    for src, dst in rows:
        vec = (src[0], 0, 0)+dst+(0,)*6+src[1:]+(0,)*5
        check(vec in processing.recipes() and processing.size(vec) <= 2, ("recipe", vec))
    for size, opts in enumerate((("YV", "XU", "UV"), ("TXYVW", "SXYUV", "SYUVW")), 1):
        for miss, names in enumerate(opts):
            ins, outs = zip(*(rows["STXYUVW".index(i)] for i in names))
            used = tuple(map(sum, zip(*ins)))
            total = (2*size, size, size, size)
            check(all(a <= b for a, b in zip(used, total)), ("input accounting", names, used))
            check(sum(total)-sum(used) == 2-size, "unused link")
            dst = tuple(map(sum, zip(*outs)))
            check(dst == tuple(size*x-int(miss == i) for i, x in enumerate((2, 2, 1))), names)
            out.append(list(dst))
    checked = 0
    for n in range(1, 41):
        for m in range(2*n+1):
            # Allocate one missing position per tile to an unneeded position
            # first. Distribute any remaining losses arbitrarily.
            total = [n*x for x in (2, 2, 1)]
            need = [m*x for x in (2, 2, 1)]
            for _ in range((n+1)//2):
                i = max(range(3), key=lambda j: total[j]-need[j])
                total[i] -= 1
            check(sum(max(0, b-a) for a, b in zip(total, need)) == max(0, 5*m-9*n//2),
                  "padding count")
            checked += 1
    return {"tiles": out, "orders": checked}


def square_protocol():
    # The measured offsets are corrected before the diagonal gate. Verify
    # the modular exponents with arbitrary digit values and phase outcomes.
    tested = 0
    for h in range(2, 6):
        d = h*h
        for i, off1, off2 in product(range(d), range(h), range(h)):
            a, b = divmod(i, h)
            at_d = ((a+off1) % h-off1) % h*h + ((b+off2) % h-off2) % h
            check(at_d == i, "two coherent copies")
            for j in range(d):
                check((i*j-at_d*j) % d == 0, "full cyclic phase")
                tested += 1
            for z, w in product(range(h), repeat=2):
                check((h*(z*(at_d//h)+w*(at_d % h))-h*(z*a+w*b)) % d == 0, "Fourier erasure")
        # The unused two h-links are swapped by a Bell measurement.
        for t, u, v in product(range(h), repeat=3):
            remote = (t+u) % h
            check((remote-u) % h == t and (v*t-v*((remote-u) % h)) % h == 0, "swap")
        check(Q(h, d)**2 == Q(1, d), "squared value of padded fidelity")
    return tested


def score_checks():
    check(joint.ceiling(1) == audit.ADAPTIVE_LIMIT and joint.ceiling(2) == Q(2, 3), "ceilings")
    q0 = joint.ceiling(2, ".01")
    check(joint.critical(250, q0) == 187 and joint.critical(1, q0) is None, "two-batch counts")
    check(tail(187, 250, q0) <= Q(".01") < tail(186, 250, q0), "two-batch size")
    check(joint.predict(2, 0, 0, 0) == joint.predict(3, 0, 0, 0, True) == 1, "ideal blocks")
    rates = (".0002", ".003", ".005")
    check(joint.predict(1, *rates) == pair_test.predict(14, *rates), "single copy")
    for wrong in range(11):
        rate = sum(Q(pair_test.tickets(10, j), 512)*Q(comb(wrong, j)*2**j, 3**wrong)
                   for j in range(wrong+1))
        check(rate == (Q(1, 3) if wrong else 1), ("Bell word", wrong))
    for hits in (186, 187):
        rows = [["Z"*10, "0"*28, "511"]]*hits+[["X"*10, "lost", "0"]]*(250-hits)
        check(joint.evaluate(2, rows, 250, ".01")["at_one_percent"] == (hits == 187), "CSV cutoff")
    # Using Z then X on the two batches makes flag bit 5 relevant only in the second one.
    basis = "Z"*5+"X"*5
    records = [[basis, format(1 << i, "028b"), "511"] for i in (5, 19)]
    score = joint.evaluate(2, records, 2)
    check(score["passed"] == 1 and score["failed_parity_histogram"][3] == 1, "word order")
    for row in ([basis, "0"*14, "0"], [basis, "lost", "512"], ["Q"*10, "lost", "0"],
                [basis, "lost", "-1"], [basis, "lost", ""], [basis, "0"*28, "01"]):
        try:
            joint.evaluate(2, [row], 1)
        except ValueError:
            continue
        raise AssertionError("accepted malformed block")
    for full in (True, False):
        masks = joint.generator_list(full)
        check(len(masks) == (14 if full else 12), "generator count")
        check(len({audit._multiply(masks, key) for key in range(1 << len(masks))}) == 1 << len(masks),
              "distinct keys")
    check(joint.qasm(2, basis, (1 << 26)-1).count("= measure") == 28, "measurement count")
    return {"critical_250": 187, "private_pass_ppb_floor": int(joint.predict(2, *rates)*10**9),
            "block_bits": 26, "acceptance_tickets": [pair_test.tickets(10, j) for j in range(11)]}


def verify_moment(full=False):
    rng = Random(812517)
    sizes = [v for size in range(1, 5) for v in vectors(4, size)]
    modes = Counter()
    for n, b, a, c in sizes:
        if n+b <= a+c:
            check(2*(2*n+b) <= 3*n+b+a+c, "merged exponent")
            modes["merged"] += 1
        else:
            check(min(a, c) == 0, "single retained link type")
            modes["interpolation"] += 1
    check(sum(modes.values()) == 69, "inventory count")
    nonzero = {str(d): sum(sample(d, *v, rng) for v in sizes)
               for d in ((2, 3, 4) if full else (2,))}
    return {"counts": dict(modes), "nonzero_samples": nonzero,
            "finite_schedules": schedules(), "digit_checks": square_protocol(), "joint_score": score_checks()}


if __name__ == "__main__":
    print(verify_moment(True))
