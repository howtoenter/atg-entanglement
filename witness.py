"""Pauli measurement witness and a specified Pauli noise model for five_pairs.qasm.

A score counts trials on which every Bell pair agrees in a single randomly
chosen setting, with the expected anticorrelation for Y. Both flags must
be kept and used for correction. Ideal measurements or equivalent local,
basis-independent noise are assumed. See paper/activation.pdf for details.

The optional model uses a common error probability per source/local gate,
per classical flag and per final readout. It does not use hardware data.
"""
from collections import Counter
from decimal import Decimal, localcontext, ROUND_CEILING, ROUND_FLOOR
from fractions import Fraction as Q
from functools import lru_cache
from math import comb
from pathlib import Path
import argparse
import json
import re

QASM = Path(__file__).resolve().parent/"circuits"/"five_pairs.qasm"
PAIRS = ((0, 3), (6, 9), (1, 7), (4, 10), (5, 8))
LINKS = ("AB", "CD", "AC", "BD", "BC")
U, V, W, Z = "XZXZZ", "ZXZXX", "YYYYY", "ZZZZZ"
SETTINGS = {"three": (U, V, W), "two": (U, V), "uniform": ("XXXXX", Z)}


def check(ok, msg):
    if not ok:
        raise ArithmeticError(msg)


def rounded(x, up=False, precision=12):
    """Directed decimal display of a rational bound."""
    with localcontext() as ctx:
        ctx.prec = precision
        ctx.rounding = ROUND_CEILING if up else ROUND_FLOOR
        return str(Decimal(x.numerator)/Decimal(x.denominator))


def interval(x, y=None):
    return [rounded(x), rounded(x if y is None else y, up=True)]


def tail(passes, trials, null):
    """Exact Pr[Binomial(trials, null) >= passes] for rational null."""
    if not (0 <= passes <= trials and 0 < null < 1):
        raise ValueError("expected 0 <= passes <= trials and 0 < null < 1")
    a, den = null.numerator, null.denominator
    b = den-a
    # Evaluate the shorter tail with integer arithmetic.
    if 2*passes < trials:
        return 1-tail(trials-passes+1, trials, 1-null) if passes else Q(1)
    term = comb(trials, passes)*a**passes*b**(trials-passes)
    total = term
    for k in range(passes, trials):
        term = term*(trials-k)*a//((k+1)*b)
        total += term
    return Q(total, den**trials)


def score(passes, trials, mode="three"):
    if trials < 1 or passes < 0 or passes > trials:
        raise ValueError("expected 0 <= passes <= trials, trials positive")
    choices = SETTINGS[mode]
    cap = Q(1, len(choices))
    return {"passes": passes, "trials": trials, "equiprobable_settings": choices,
            "link_order": LINKS,
            "observed_rate": str(Q(passes, trials)),
            "nulls": [{"scope": text, "pass_ceiling": str(p),
                       "one_sided_p_value_upper": rounded(tail(passes, trials, p), up=True)}
                      for p, text in ((cap+(1-cap)/4, "at most one laboratory mixes inputs"),
                                      (cap+(1-cap)/2, "at most two mixing laboratories or at most four joins"))],
            "requirements": "Fixed design, fresh uniform setting after corrected output is fixed, "
                            "all trials included. See the paper for the trusted input and measurement model."}


def qubit(s):
    m = re.fullmatch(r"([abcd])\[(\d)\]", s)
    check(m and int(m[2]) <= 2, "wire outside example")
    return 3*"abcd".index(m[1])+int(m[2])


def gates():
    """Read just the unitary prefix. The measurement conventions are fixed below."""
    ops = []
    for line in QASM.read_text(encoding="utf8").splitlines():
        s = line.split("//")[0].strip()
        if not s or s.startswith(("OPENQASM", "include", "qubit", "bit", "barrier")):
            continue
        if s.startswith("flag"):
            break
        gate, args = s[:-1].split(" ", 1)
        wires = tuple(qubit(w.strip()) for w in args.split(","))
        check(len(wires) == {"h": 1, "cx": 2, "cz": 2}[gate], "gate")
        ops.append((gate, wires))
    check(len(ops) == 24, "unexpected circuit")
    return ops


def bit(a, i):
    return (a >> i) & 1


def syndrome(x, z, remaining):
    """Track Pauli exponents modulo phase. Low five bits flag Z-test failures."""
    for op, wires in remaining:
        a, b = wires[0], wires[-1]
        if op == "h":
            v = (bit(x, a)^bit(z, a)) << a
            x, z = x^v, z^v
        elif op == "cx":
            x ^= bit(x, a) << b
            z ^= bit(z, b) << a
        elif op == "cz":
            z ^= (bit(x, a) << b) ^ (bit(x, b) << a)
    # An X error on a measured wire toggles its Pauli-frame correction.
    if bit(x, 2):
        z ^= (1 << 6) | (1 << 4) | (1 << 5)
    if bit(x, 11):
        z ^= (1 << 0) | (1 << 1)
    return sum(((bit(x, i)^bit(x, j)) << e) +
               ((bit(z, i)^bit(z, j)) << (5+e)) for e, (i, j) in enumerate(PAIRS))


@lru_cache(maxsize=1)
def generators():
    """One tuple of binary syndrome generators per independent location."""
    ops = gates()
    locations = []
    for k, (_, wires) in enumerate(ops):
        rows = []
        for i in wires:
            rows.append(syndrome(1 << i, 0, ops[k+1:]))
            rows.append(syndrome(0, 1 << i, ops[k+1:]))
        locations.append(tuple(rows))
    for i in (2, 11):
        locations.append((syndrome(1 << i, 0, ()),))
    return tuple(locations)


@lru_cache(maxsize=1)
def masks():
    """How many noise factors of each arity a character can see."""
    out = []
    for mask in range(1024):
        counts = Counter(len(g) for g in generators() if any((mask & z).bit_count() % 2 for z in g))
        out.append((counts[2], counts[4], counts[1]))
    return tuple(out)


@lru_cache(maxsize=1)
def histograms():
    # The joint fidelity excludes final output measurement noise. Pair
    # agreement in one basis includes a flip for each of its two readouts.
    all_masks, z, x = Counter(), Counter(), Counter()
    for mask, (a, b, c) in enumerate(masks()):
        all_masks[a, b, c] += 1
        if mask < 32:
            z[a, b, c+2*mask.bit_count()] += 1
        if mask % 32 == 0:
            x[a, b, c+2*mask.bit_count()] += 1
    return all_masks, z, x


@lru_cache(maxsize=243)
def layout_histogram(layout):
    """Polynomial of the all-match event, including final readout errors."""
    check(len(layout) == 5 and set(layout) <= set("XYZ"), "axes")
    result = Counter()
    for subset in range(32):
        zz = sum(1 << i for i in range(5) if bit(subset, i) and layout[i] != "X")
        xx = sum(1 << i for i in range(5) if bit(subset, i) and layout[i] != "Z")
        a, b, c = masks()[zz | (xx << 5)]
        result[a, b, c+2*subset.bit_count()] += 1
    return result


def probability(poly, p):
    u, v, w = parameters(p)
    return sum((k*u**a*v**b*w**c for (a, b, c), k in poly.items()), Q(0))/sum(poly.values())


def pass_rate(p, mode):
    return sum(probability(layout_histogram(q), p) for q in SETTINGS[mode])/len(SETTINGS[mode])


def parameters(p):
    p = Q(p)
    if not 0 <= p <= Q(1, 2):
        raise ValueError("error probability must be between 0 and 1/2")
    return 1-4*p/3, 1-16*p/15, 1-2*p


def rate_model(p):
    f, z, x = (probability(h, p) for h in histograms())
    return f, z, x, (z+x)/2


def distribution(p):
    """Joint law of ten Bell error bits before measuring the output qubits.

    Use one common integer denominator for a fast exact Walsh transform.
    """
    u, v, w = parameters(p)
    a, b, c = [max(q) for q in zip(*masks())]
    factors = [[x.numerator**i*x.denominator**(k-i) for i in range(k+1)]
               for x, k in ((u, a), (v, b), (w, c))]
    val = [factors[0][i]*factors[1][j]*factors[2][h] for i, j, h in masks()]
    den = val[0]*1024
    for h in range(10):
        for j in range(1024):
            if not bit(j, h):
                k = j | (1 << h)
                val[j], val[k] = val[j]+val[k], val[j]-val[k]
    check(min(val) >= 0 and sum(val) == den, "invalid Bell distribution")
    return val, den


# Fixed point enclosures. For 1 <= x <= 2 write t=(x-1)/(x+1).
# ln x = 2 sum t^(2j+1)/(2j+1). With t <= 1/3 the tail after 12
# terms is < 1/SCALE. Downward rounding t costs at most 3/SCALE by
# the derivative bound 9/4. Each of the twelve floors costs < 1/SCALE.
SCALE = 1 << 36


def log_floor(a, b):
    """SCALE * ln(a/b) rounded down, with total error below 16 units."""
    check(b <= a <= 2*b and b > 0, "log interval")
    u = (a-b)*SCALE//(a+b)
    return sum((2*u**(2*i+1))//((2*i+1) << (72*i)) for i in range(12))


LOG2 = log_floor(2, 1)


def entropy(nums, den):
    """Rigorous rational enclosure of Shannon entropy in bits."""
    high = low = 0
    for a, times in Counter(nums).items():
        if not a:
            continue
        k = den.bit_length()-a.bit_length()
        if a << k > den:
            k -= 1
        value = log_floor(den, a << k)
        low += times*a*(k*(LOG2+16)+value)
        high += times*a*(k*LOG2+value+16)
    return Q(low, den*(LOG2+16)), Q(high, den*LOG2)


def marginal(nums, indices):
    out = [0]*(4**len(indices))
    for key, value in enumerate(nums):
        target = sum((bit(key, e)+2*bit(key, e+5)) << (2*j) for j, e in enumerate(indices))
        out[target] += value
    return out


def hashing(p):
    nums, den = distribution(p)
    prefixes = [(Q(0), Q(0))]
    singles = []
    for i in range(5):
        singles.append(entropy(marginal(nums, [i]), den))
        prefixes.append(entropy(marginal(nums, range(i+1)), den))
    cond = [(max(0, a-d), b-c) for (a, b), (c, d) in zip(prefixes[1:], prefixes)]
    feasible = max(x[1] for x in cond) < 1
    return {"link_order": list(LINKS), "joint_entropy_bits": interval(*prefixes[-1]),
            "conditional_entropy_bits": [interval(*h) for h in cond],
            "separate_hashing_yield_lower": rounded(sum(max(Q(0), 1-b) for _, b in singles)),
            "sequential_hashing_yield_lower": rounded(5-prefixes[-1][1]) if feasible else None,
            "scope": "Asymptotic Bell pairs per block before output measurement, "
                     "assuming independent blocks and ideal subsequent distillation."}


def model(p):
    f, z, x, _ = rate_model(p)
    v, d = distribution(p)
    check(Q(v[0], d) == f, "Bell fidelity")
    predictions = {}
    for name, choices in SETTINGS.items():
        cap = Q(1, len(choices))
        value = pass_rate(p, name)
        predictions[name] = {"equiprobable_settings": choices, "pass_rate": interval(value),
                             "above_one_lab_ceiling": value > cap+(1-cap)/4,
                             "above_two_lab_ceiling": value > cap+(1-cap)/2}
    return {"noise_probability": str(p), "joint_squared_fidelity": interval(f),
            "all_Z_agree": interval(z), "all_X_agree": interval(x), "link_order": LINKS,
            "predictions": predictions, "hashing": hashing(p)}


def thresholds():
    def solve(name, level):
        def value(p):
            return pass_rate(p, name) if name else probability(histograms()[0], p)
        lo, hi = Q(0), Q(1, 2)
        check(value(lo) > level > value(hi), "missing bracket")
        for _ in range(32):
            mid = (lo+hi)/2
            if value(mid) > level:
                lo = mid
            else:
                hi = mid
        return interval(lo, hi)
    results = {}
    for name, choices in SETTINGS.items():
        cap = Q(1, len(choices))
        results[name] = {str(level): solve(name, level)
                         for level in (cap+(1-cap)/4, cap+(1-cap)/2)}
    results["fidelity"] = {"1/4": solve(None, Q(1, 4)), "1/2": solve(None, Q(1, 2))}
    return results


def main():
    p = argparse.ArgumentParser(description=__doc__)
    mode = p.add_mutually_exclusive_group(required=True)
    mode.add_argument("--score", nargs=2, type=int, metavar=("PASSES", "TRIALS"))
    mode.add_argument("--noise", type=Q, help="modeled error probability, e.g. 1/100")
    mode.add_argument("--thresholds", action="store_true", help="crossings in the common noise model")
    p.add_argument("--settings", choices=tuple(SETTINGS),
                   help="required for --score. three = XZXZZ, ZXZXX, YYYYY. "
                        "two = XZXZZ, ZXZXX. uniform = XXXXX, ZZZZZ. Order AB CD AC BD BC.")
    a = p.parse_args()
    if bool(a.score) != bool(a.settings):
        p.error("--score and --settings must be used together")
    try:
        result = (score(*a.score, a.settings) if a.score else thresholds() if a.thresholds else model(a.noise))
    except (ValueError, ArithmeticError) as exc:
        p.error(str(exc))
    print(json.dumps(result, indent=2))


if __name__ == "__main__":
    main()
