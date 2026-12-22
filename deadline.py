"""Deterministic conversion by a deadline for the 12-level GHZ pair.

  python deadline.py --pairs 8
  python deadline.py --pairs 8 --verify
  python deadline.py --pairs 8 --export deadline.npz

The first command uses only the standard library. NumPy is required for
full-vector replay or export. See paper/accuracy.pdf for the theorem,
the archive layout and the meaning of the comparison with truncation.
"""
import argparse
from fractions import Fraction as Q
from itertools import permutations
import json
import math
from pathlib import Path

import infinite as kit


def average(k, t=0):
    """Effect A(k)+tV or B(k) when t=0. A length-three tuple is a phase word."""
    return k, Q(t)


def refine(k, t, alternate=False):
    """Probability distribution on ternary-length words, symbols in Z/5."""
    if k not in (1, 2) or not 0 <= t <= 1:
        raise ValueError("invalid mixture")
    if alternate:
        if t != 1:
            raise ValueError("alternate decomposition requires full displacement")
        a, b = ((0, 0, 0), (1, 1, 3)) if k == 1 else ((1, 1, 1), (0, 0, 3))
        p = Q(2, 5)
    else:
        a, b = ((0, 0, 1), (0, 3, 3)) if k == 1 else ((0, 1, 1), (1, 3, 3))
        p = Q(t)/5
    for weight, base in ((1-p, a), (p, b)):
        words = sorted(set(permutations(base)))
        if weight:
            for word in words:
                yield weight/len(words), word


def tree(m):
    """Return a list of (speaker, outcomes) nodes, root last.

    Each outcome gives its exact conditional probability, the new local
    effect and either a smaller node index or the final phase exponents.
    """
    if type(m) is not int or m < 1:
        raise ValueError("at least one pair required")
    nodes = []

    def node(speaker, outcomes):
        nodes.append((speaker, list(outcomes)))
        return len(nodes)-1

    def finish_a(k, t, b, alternate=False):
        return node(0, ((p, a, kit.phases(a, b)) for p, a in refine(k, t, alternate)))

    def finish_b(k, a):
        return node(1, ((Q(1, 3), b, kit.phases(a, b)) for b in kit.trios(k)))

    start = None
    for j in reversed(range(m)):
        k = 1+j % 2
        e = 3*(k-1)
        s = Q(1, m*2**(m-j-1))
        t = (j+1)*s
        # At the final B broadcast the continuing bit and the extra trit
        # are sent jointly. Every resulting B outcome has its own A split.
        b = (k-1,)*3
        left = finish_a(3-k, t, b)
        steps = [(Q(1, 2), b, left)]
        if start is None:
            for bitword in kit.trios(3-k):
                steps.append((Q(1, 6), bitword, finish_a(3-k, t, bitword, True)))
        else:
            steps.append((Q(1, 2), average(3-k), start))
        right = node(1, steps)
        start = node(0, [(Q(1, 2), average(e, -s), finish_b(k, b)),
                         (Q(1, 2), average(3-k, t), right)])
    return nodes


def effect(site, spec):
    """Build a local effect from its two-number or three-symbol description."""
    import numpy as np

    if len(spec) == 2:
        k, t = spec
        base = kit.effect(site, k)
        if not t:
            return base
        if site != 0:
            raise ValueError("displacement belongs to A")
        v = (2*effect(0, (3,)*3)-kit.effect(0, 0)-kit.effect(0, 3))/15
        return base+float(t)*v
    out = np.eye(kit.D, dtype=complex)
    for j, symbol in enumerate(spec):
        i = 2*j+site
        ids = [i, (i+1) % 6, i+6]
        phase = np.exp(2j*np.pi*np.arange(3)*symbol*(1 if site == 0 else -2)/5)
        out[np.ix_(ids, ids)] = (np.eye(3)+np.outer(phase, phase.conj()))/2
    return out


def build(m):
    """Pack an executable tree. A and B are speakers 0 and 1. C is idle."""
    import numpy as np

    nodes = tree(m)
    specs = [None]*len(nodes)
    specs[-1] = (average(1), average(1))
    edges = [None]*len(nodes)
    for i in reversed(range(len(nodes))):
        site, choices = nodes[i]
        inv = np.linalg.inv(kit.root(effect(site, specs[i][site])))
        edges[i] = []
        for p, spec, nxt in choices:
            op = math.sqrt(float(p)) * (kit.root(effect(site, spec)) @ inv)
            if isinstance(nxt, int):
                pair = list(specs[i])
                pair[site] = spec
                specs[nxt] = tuple(pair)
                child, angle = nxt, (0,)*kit.D
            else:
                child, angle = -1, nxt
            edges[i].append((op, child, angle, float(p)))
    ops, dest, angles, probability = zip(*(edge for row in edges for edge in row))
    return {"source": kit.state_vector((1, 1)), "target": kit.state_vector(kit.BASE),
            "speaker": np.array([node[0] for node in nodes], dtype=np.int8),
            "offset": np.cumsum([0]+list(map(len, edges))),
            "kraus": np.stack(ops), "next": np.array(dest, dtype=np.int64),
            "phase_A": np.exp(2j*np.pi*np.array(angles)/5),
            "probability": np.array(probability), "pairs": np.array(m, dtype=np.int64)}

def replay(data):
    """Apply each Kraus map to the full input, including all rare outcomes."""
    import numpy as np

    nrm = np.linalg.norm
    m = int(data["pairs"])
    target = data["target"]
    diffs = [abs(nrm(v)-1) for v in (target, data["source"])]
    pointer = data["offset"]
    visited = set()
    initial = len(data["speaker"])-1
    stack = [(initial, data["source"], 0, 1.0, None)]
    reached, deficits, weighted, times = [], [], [], []
    while stack:
        node, psi, depth, mass, offset = stack.pop()
        if node in visited:
            raise ArithmeticError("duplicate node")
        visited.add(node)
        side = int(data["speaker"][node])
        lo, hi = map(int, pointer[node:node+2])
        diffs.append(nrm(sum(k.conj().T @ k for k in data["kraus"][lo:hi])-np.eye(kit.D)))
        for i in range(lo, hi):
            op, child = data["kraus"][i], int(data["next"][i])
            vec = np.moveaxis(np.tensordot(op, psi, axes=(1, side)), 0, side)
            p = float(data["probability"][i])
            diffs.append(abs(nrm(vec)**2-p))
            vec /= math.sqrt(p)
            # The first edge of the main A split is the only imperfect exit.
            j = depth//2 if depth % 2 == 0 and side == 0 and hi-lo == 2 and i == lo else offset
            if child >= 0:
                if child >= node:
                    raise ArithmeticError("unexpected link")
                stack.append((child, vec, depth+1, mass*p, j))
                continue
            u = data["phase_A"][i]
            vec = u[:, None, None]*u.conj()[None, :, None]*vec
            overlap = np.vdot(target, vec)
            deficit = nrm(vec-overlap*target)**2
            if j is None:
                diffs.append(nrm(vec-target))
            else:
                # Independent local check. At a perturbed A exit all off-diagonal
                # entries of the A overlap vanish after contraction with B and C.
                e = 3*(j % 2)
                s = Q(1, m*2**(m-j-1))
                a0 = kit.root(kit.effect(0, e))
                a = kit.root(effect(0, average(e, -s)))
                scalar = np.vdot(a0, a)/kit.D
                check = nrm(a-a0*scalar)/math.sqrt(kit.D)
                diffs += [abs(overlap-scalar), abs(math.sqrt(deficit)-check)]
                if math.sqrt(deficit) > float(s)/10+2e-12:
                    raise ArithmeticError("exit error exceeds the analytic bound")
            reached.append(mass*p)
            deficits.append(mass*p*float(deficit))
            weighted.append(mass*p*float(abs(overlap)**2))
            times.append(depth+1)
    total = math.fsum(deficits)
    diffs.extend((abs(math.fsum(reached)-1), abs(math.fsum(weighted)+total-1)))
    if len(visited) != initial+1 or max(times) != 2*m+1:
        raise ArithmeticError("tree size or depth discrepancy")
    if not np.all(np.isfinite(diffs)) or max(diffs) > 2e-12:
        raise ArithmeticError(f"replay discrepancy {max(diffs)}")
    if not 0 < total <= float(bound(m)):
        raise ArithmeticError("check the infidelity or floating-point precision")
    old = kit.state_vector((1+m % 2,)*2)
    tail = float(nrm(old-np.vdot(target, old)*target)**2)/4**m
    return {"records": len(reached), "largest_norm_error": float(max(diffs)),
            "squared_fidelity_deficit": total, "scaled_deficit_m_times_4_to_m": m*4**m*total,
            "unchanged_timeout_deficit": tail, "improvement_factor": tail/total}


def bound(m):
    """An analytic upper bound on the deficit of the constructed protocol."""
    return Q(1, 50*m*4**m)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--pairs", type=int, default=4, help="number of binary pairs")
    parser.add_argument("--verify", action="store_true", help="replay with NumPy")
    parser.add_argument("--export", type=Path, help="write a NumPy archive to a new file")
    args = parser.parse_args()
    m = args.pairs
    if not 1 <= m <= 1000:
        parser.error("use 1 through 1000 pairs")
    result = {"local_dimensions": [kit.D]*3, "pairs": m, "maximum_broadcasts": 2*m+1,
              "upper_bound_on_squared_fidelity_deficit": str(bound(m))}
    if args.verify or args.export:
        if m > 32:
            parser.error("use at most 32 pairs for double-precision replay or export")
        try:
            import numpy as np
        except ImportError:
            parser.error("verification and export require NumPy")
        data = build(m)
        result["full_replay"] = replay(data)
        if args.export:
            try:
                with args.export.open("xb") as f:
                    np.savez_compressed(f, **data)
            except OSError as exc:
                parser.error(str(exc))
    print(json.dumps(result, indent=2))


if __name__ == "__main__":
    main()
