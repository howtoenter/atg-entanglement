"""Infinite-round pure-state conversion on three 12-level systems.

Examples:
  python infinite.py --rounds 8
  python infinite.py --verify
  python infinite.py --export cycle.npz

Only verification and export use NumPy. The archive stores both state
vectors and the complete local tree for one cycle. Repeat on the single
return branch. See paper/infinite.pdf for the hypotheses and proof.
"""
import argparse
from fractions import Fraction
from itertools import product
import json
from pathlib import Path

D = 12
PIVOTS = ((1, 1), (2, 1), (2, 2), (1, 2))
EXITS = ((0, 1), (2, 0), (3, 2), (1, 3))
BASE = ((0, 0, 0), (0, 0, 1))


def trios(weight):
    return [t for t in product(range(2), repeat=3) if sum(t) == weight]


def phases(a, b):
    """Exponents of the diagonal at A. B uses their negatives."""
    u = [0]*D
    for i, bit in enumerate(j for pair in zip(a, b) for j in pair):
        step = -(i % 2+1)*(bit-int(i == 5))
        u[6+i] = (u[i]+2*step) % 5
        end = (u[i]+step) % 5
        if i < 5:
            u[i+1] = end
        elif end:
            raise ValueError("the last phase does not close the cycle")
    return tuple(u)


def optimal_tail(r):
    """Minimum probability of more than r broadcasts for an exact protocol."""
    if type(r) is not int or r < 0:
        raise ValueError("nonnegative integer round count required")
    return Fraction(1, 2**max(r-1, 0))


def effect(party, state):
    """Local positive matrix for a number (average) or a triple of bits."""
    import numpy as np

    out = np.eye(D, dtype=complex)
    if party == 2:
        v = np.arange(1, D+1)/(D+1)
        return out+np.outer(v, v)-np.diag(v*v)
    step = 1 if party == 0 else -2
    z = np.exp(2j*np.pi*step/5)
    w = np.array([1, z, z*z])
    one = np.outer(w, w.conj())
    for j in range(3):
        i = 2*j+party
        ids = [i, (i+1) % 6, 6+i]
        r = state/3 if type(state) is int else state[j]
        out[np.ix_(ids, ids)] = (np.eye(3)+(1-r)*np.ones((3, 3))+r*one)/2
    return out


def root(a):
    import numpy as np

    vals, vectors = np.linalg.eigh(a)
    if vals.min() <= 0:
        raise ArithmeticError("strictly positive effect required")
    return (vectors*np.sqrt(vals)) @ vectors.conj().T


def kraus(party, old, new):
    import numpy as np

    inv = np.linalg.inv(root(effect(party, old)))
    return np.stack([root(effect(party, x)) @ inv/np.sqrt(len(new)) for x in new])


def state_vector(pair):
    import numpy as np

    a, b, c = [root(effect(j, x)) for j, x in enumerate((*pair, None))]
    return np.einsum('ai,bi,ci->abc', a, b, c)/np.sqrt(D)


def build():
    """Arrays indexed from zero. For binary outcomes 0 exits and 1 continues."""
    import numpy as np

    data = {"source": state_vector((1, 1)), "target": state_vector(BASE)}
    for j, (p, e) in enumerate(zip(PIVOTS, EXITS)):
        active = j % 2
        other = 1-active
        forward = PIVOTS[(j+1) % 4]
        data[f"binary_{j}"] = kraus(active, p[active], (e[active], forward[active]))
        data[f"trit_{j}"] = kraus(other, e[other], trios(e[other]))
        labels = list(product(*map(trios, e)))
        data[f"labels_{j}"] = np.array(labels)
        angles = np.array([phases(a, b) for a, b in labels])
        data[f"phase_A_{j}"] = np.exp(2j*np.pi*angles/5)
    return data


def verify(data):
    """Replay all local histories using the full vectors and Kraus matrices."""
    import numpy as np

    def norm(a):
        return float(np.linalg.norm(a))

    def complete(ops):
        return norm(sum(a.conj().T @ a for a in ops)-np.eye(D))

    def output(a, b):
        return np.einsum('ij,kl,jlm->ikm', a, b, data["source"], optimize=True)

    errors = [abs(norm(data[k])-1) for k in ("source", "target")]
    maps = [np.eye(D), np.eye(D)]
    effects = np.zeros((D*D, D*D), dtype=complex)
    for j in range(4):
        side = j % 2
        other = 1-side
        binary, trit = data[f"binary_{j}"], data[f"trit_{j}"]
        errors.extend((complete(binary), complete(trit)))
        for m, k in enumerate(trit):
            ops = maps.copy()
            ops[side] = binary[0] @ maps[side]
            ops[other] = k @ maps[other]
            phase = data[f"phase_A_{j}"][m]
            a, b = phase[:, None]*ops[0], phase.conj()[:, None]*ops[1]
            vector = output(a, b)
            probability = 1/(3*2**(j+1))
            errors.extend((abs(norm(vector)**2-probability),
                           norm(vector-np.sqrt(probability)*data["target"])))
            effects += np.kron(a.conj().T @ a, b.conj().T @ b)
        maps[side] = binary[1] @ maps[side]
    errors.extend((norm(np.kron(*maps)-np.eye(D*D)/4),
                   norm(output(*maps)-data["source"]/4),
                   norm(effects-15*np.eye(D*D)/16)))
    if not np.all(np.isfinite(errors)) or max(errors) > 2e-12:
        raise ArithmeticError(f"cycle discrepancy {max(errors)}")
    return {"success_histories": 12, "reset_histories": 1, "largest_norm_error": max(errors),
            "initial_squared_overlap": float(abs(np.vdot(data["source"], data["target"]))**2)}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--rounds", type=int, default=5,
                        help="evaluate the exact termination tail")
    parser.add_argument("--verify", action="store_true", help="replay with NumPy")
    parser.add_argument("--export", type=Path, help="write NumPy archive to a new file")
    args = parser.parse_args()
    if not 0 <= args.rounds <= 10000:
        parser.error("use from 0 through 10000 broadcasts")
    tail = optimal_tail(args.rounds)
    result = {"local_dimensions": [D]*3, "broadcasts": args.rounds,
              "minimum_probability_still_running": str(tail),
              "achievable_probability_finished": str(1-tail),
              "minimum_expected_broadcasts": 3, "cycle_return_probability": "1/16"}
    if args.verify or args.export:
        try:
            import numpy as np
        except ImportError:
            parser.error("verification and export require NumPy")
        data = build()
        result["numerical_check"] = verify(data)
        if args.export:
            try:
                with args.export.open("xb") as f:
                    np.savez_compressed(f, **data)
            except OSError as exc:
                parser.error(str(exc))
    print(json.dumps(result, indent=2))


if __name__ == "__main__":
    main()
