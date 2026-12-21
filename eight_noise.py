"""Local Pauli noise model for the eight-qubit circuits.

Propagate observables in reverse through non-Clifford operations and
measurement-dependent corrections. Floating point. The model excludes
routing, delays, leakage, coherent noise and calibration uncertainty.
"""
from __future__ import annotations

import argparse
from collections import Counter, defaultdict
from fractions import Fraction as Q
from functools import lru_cache
from itertools import product
import json
from math import cos, sin, isfinite, pi
from pathlib import Path
import re

from bridge_blocks import critical
import eight
from witness import tail

SOURCE = Path(__file__).resolve().parent/"circuits"/"eight.qasm"


def mask(wires):
    return sum(1 << j for j in wires)


@lru_cache(maxsize=4)
def schedule(heralded=False, five_t=False, grid=False):
    """Collect each measured flag's corrections at its first use.

    A postponed correction on 5, 6 or 7 commutes with all intervening gates.
    Corrections after the two D measurements use distinct output qubits.
    """
    flags = [[] for _ in range(4 if grid else 7 if five_t else 5)]
    read = {}
    gates = []
    src = SOURCE.with_name("five_grid.qasm" if grid else "five_t.qasm" if five_t else "herald.qasm") if heralded else SOURCE
    for line in src.read_text(encoding="utf8").splitlines():
        s = line.strip()
        if not s or s.startswith(("//", "OPENQASM", "include", "qubit", "bit")):
            continue
        if s == "barrier q;":
            if len(gates) == (11 if grid else 9):
                gates.append(("private", (), 0))
        elif s.startswith("if "):
            i = int(re.search(r"f\[(\d+)\]", s)[1])
            for op, q in re.findall(r"([xzh]) q\[(\d+)\]", s):
                wire = int(q)
                if any(wire in item[1] for item in gates[read[i]+1:]):
                    raise ArithmeticError("cannot move a correction through an active wire")
                flags[i].append((op, wire))
        elif "measure" in s:
            i, q = map(int, re.findall(r"\[(\d+)\]", s))
            read[i] = len(gates)
            gates.append(("ready" if i == (3 if grid else 5) else "flag", (q,), i))
        else:
            op = s.split()[0].split("(")[0]
            wires = tuple(map(int, re.findall(r"q\[(\d+)\]", s)))
            angle = float(s.split("(")[1].split(")")[0]) if "(" in s else 0
            if op in ("t", "tdg"):
                gates.append(("rz", wires, pi/4 if op == "t" else -pi/4))
            else:
                gates.append((op, wires, angle))
    if (len(read) != (4 if grid else 5+int(heralded)+int(five_t))
            or sum(map(len, flags)) != (7 if grid else 12 if five_t else 9)
            or sum(g[0] == "private" for g in gates) != 1):
        raise ArithmeticError("unexpected program")
    return gates, flags


def observable(read):
    out = {}
    for axes in product("IXYZ", repeat=3):
        x = z = 0
        for t, pair in zip(axes, eight.PAIRS):
            if t in "XY":
                x |= mask(pair)
            if t in "ZY":
                z |= mask(pair)
        repeats = (x | z).bit_count()
        out[x, z] = (-1)**axes.count("Y")*(1-2*read)**repeats/64
    return out


def signed_step(x, z, name, u, v):
    initial = (x & z).bit_count()
    phase = 0
    if name == "x":
        phase = int(bool(z & u))
    elif name == "z":
        phase = int(bool(x & u))
    elif name in ("sdg", "s"):
        if x & u:
            return x, z ^ u, (-1 if z & u else 1)*(-1 if name == "s" else 1)
    elif name == "h":
        phase = int(bool(x & z & u))
        if (x ^ z) & u:
            x ^= u
            z ^= u
    elif name == "cz":
        phase = int(bool(x & u) and bool(x & v))
        if x & u:
            z ^= v
        if x & v:
            z ^= u
    elif name == "cx":
        if x & u:
            x ^= v
        if z & v:
            z ^= u
    else:
        raise ValueError(name)
    adjust = initial - (x & z).bit_count()
    if adjust % 2:
        raise ArithmeticError("non-Hermitian sign")
    return x, z, (-1 if (phase+adjust//2) % 2 else 1)


@lru_cache(maxsize=256)
def pulses(support):
    hist = Counter()
    for key in range(256):
        word = eight.secret_layer(key)
        hist[(mask(j for j, p in enumerate(word) if p != "I") & support).bit_count()] += 1
    return tuple(hist.items())


def predict(one, two, read, trusted=False, *, separate=False, heralded=False, five_t=False, grid=False):
    """Basis rotation error is included in the effective output bit-flip rate.

    With separate=True, return the result for each Pauli product as well.
    That option is for sensitivity analysis only.
    """
    if not all(isfinite(q) and 0 <= q <= 1 for q in [one, two, read]):
        raise ValueError("each probability must lie in [0,1]")
    f, g = 1-4*one/3, 1-16*two/15
    five_t = five_t or grid
    heralded = heralded or five_t
    gates, flags = schedule(heralded, five_t, grid)
    obs = observable(read)
    ready = back({(0, 0): 1.}, f, g, read, trusted, gates, flags) if heralded else 1.
    if ready <= 0:
        raise ValueError("no registered trials under this model")
    if separate:
        terms = {w: back({w: p}, f, g, read, trusted, gates, flags) for w, p in obs.items()}
        return (1+2*sum(terms.values())/ready)/3, terms
    p = (1+2*back(obs, f, g, read, trusted, gates, flags)/ready)/3
    return (ready, p) if heralded else p


def back(obs, f, g, read, trusted, gates, flags):
    for step in reversed(range(len(gates))):
        gate, wires, param = gates[step]
        q = defaultdict(float)
        if gate == "private":
            if trusted:
                continue
            # A Pauli channel on the honest prepared stabilizer state is a
            # mixture of its Pauli translates. All keys fix this density
            # matrix. Average only the number of active mask pulses.
            for (x, z), w in obs.items():
                q[x, z] = w*sum(n*f**j for j, n in pulses((x | z) & 255))/256
        elif gate == "ready":
            bit = 1 << wires[0]
            for (x, z), w in obs.items():
                if bit & (x | z):
                    raise ArithmeticError("invalid readiness flag")
                q[x, z] += w/2
                q[x, z | bit] += w*(1-2*read)/2
        elif gate == "flag" and param == 6:
            if flags[param] != [("h", 11)]:
                raise ArithmeticError("unexpected column feedback")
            bit, target = 1 << wires[0], 1 << 11
            for (x, z), w in obs.items():
                if bit & (x | z):
                    raise ArithmeticError("nontrivial auxiliary flag")
                xx, zz, sign = signed_step(x, z, "h", target, target)
                factor = sign*(f if (x | z) & target else 1)
                q[x, z] += w/2
                q[x, z | bit] += w*(1-2*read)/2
                q[xx, zz] += w*factor/2
                q[xx, zz | bit] -= w*factor*(1-2*read)/2
        elif gate == "flag":
            bit = 1 << wires[0]
            flip = mask(j for op, j in flags[param] if op == "x")
            sign = mask(j for op, j in flags[param] if op == "z")
            for (x, z), w in obs.items():
                if bit & (x | z):
                    raise ArithmeticError("nontrivial measured output")
                active = ((flip | sign) & (x | z)).bit_count()
                r = (-1)**((x & sign).bit_count()+(z & flip).bit_count())*f**active
                q[x, z] += w*(1+r)/2
                q[x, z | bit] += w*(1-r)*(1-2*read)/2
        else:
            u, v = 1 << wires[0], 1 << wires[-1]
            attenuation = f if len(wires) == 1 else g
            if gate in ("ry", "rz"):
                c, s = cos(param), sin(param)
            for (x, z), w in obs.items():
                if not ((u | v) & (x | z)):
                    q[x, z] += w
                    continue
                w *= attenuation
                if gate == "ry":
                    if (x ^ z) & u:
                        q[x, z] += c*w
                        q[x ^ u, z ^ u] += (s if x & u else -s)*w
                    else:
                        q[x, z] += w
                elif gate == "rz":
                    if x & u:
                        q[x, z] += c*w
                        q[x, z ^ u] += (s if z & u else -s)*w
                    else:
                        q[x, z] += w
                else:
                    xx, zz, t = signed_step(x, z, gate, u, v)
                    q[xx, zz] += t*w
        # Each fresh helper starts in |0>. At its first forward gate
        # the input X and Y expectations vanish and Z has expectation 1.
        if any(j >= 8 for j in wires):
            for j in wires:
                if j < 8 or any(j in item[1] for item in gates[:step]):
                    continue
                fixed = defaultdict(float)
                for (x, z), w in q.items():
                    if not x & (1 << j):
                        fixed[x, z & ~(1 << j)] += w
                q = fixed
        obs = {k: w for k, w in q.items() if w}
    return sum(w for (x, _), w in obs.items() if not x)


def model(one, two, read, trusted, trials, margin, attempts=None, *, five_t=False, ceiling="four", grid=False):
    five_t = five_t or grid
    if five_t and attempts is None:
        raise ValueError("the five-T circuit requires a predeclared attempt cap")
    p_ready = acquired = 1
    if attempts is not None:
        eight.check_attempts(trials, attempts)
        p_ready, p = predict(one, two, read, trusted, heralded=True, five_t=five_t, grid=grid)
        acquired = tail(trials, attempts, Q(int(p_ready*10**9), 10**9))
    else:
        p = predict(one, two, read, trusted)
    k = critical(trials, eight.cap(margin, ceiling, attempts is not None))
    floor_p = Q(int(p*10**9), 10**9)
    power = 0 if k is None else float(acquired*tail(k, trials, floor_p))
    return {"fault_probabilities": [one, two, read], "trusted_source": trusted,
            "processor": "five_grid" if grid else "five_t" if five_t else "herald" if attempts is not None else "eight",
            "ceiling": ceiling,
            "trials": trials, "margin": str(Q(margin)), "critical": k,
            "attempt_cap": attempts, "modeled_readiness": p_ready,
            "modeled_acceptance": p, "power_after_ppb_truncation": power}


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--model", type=float, nargs=3, metavar=("ONE", "TWO", "READ"), required=True)
    cli.add_argument("--trusted", action="store_true")
    cli.add_argument("--trials", type=int, required=True)
    cli.add_argument("--margin", default="0")
    cli.add_argument("--attempts", type=int, help="choose the heralded test with an attempt cap")
    cli.add_argument("--five-t", action="store_true", help="use the five-T circuit")
    cli.add_argument("--grid", action="store_true", help="ten-wire grid implementation of five T gates")
    cli.add_argument("--ceiling", choices=["four", "five-t"], default="four")
    args = cli.parse_args()
    try:
        print(json.dumps(model(*args.model, args.trusted, args.trials, args.margin, args.attempts,
                               five_t=args.five_t, ceiling=args.ceiling, grid=args.grid), indent=2))
    except (ValueError, ZeroDivisionError) as exc:
        cli.error(str(exc))
