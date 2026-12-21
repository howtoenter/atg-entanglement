"""Exact primal and dual bounds for the simultaneous EPR fidelity exponent.

Supply a nonzero rectangular matrix. Entries may be rationals or [real,imag].
The solver uses NumPy only to propose witnesses. All printed intervals are
checked using rational arithmetic. Checking a saved proof needs no packages.
"""
from __future__ import annotations

import argparse
from fractions import Fraction as Q
import json
from math import isqrt
from pathlib import Path
from typing import NamedTuple


class Gaussian(NamedTuple):
    """An exact complex rational. Only the operations used below are defined."""

    re: Q
    im: Q

    def __add__(self, z):
        return Gaussian(self.re + z.re, self.im + z.im)

    def __sub__(self, z):
        return Gaussian(self.re - z.re, self.im - z.im)

    def __mul__(self, z):
        return Gaussian(self.re*z.re - self.im*z.im, self.im*z.re + self.re*z.im)

    def conj(self):
        return Gaussian(self.re, -self.im)

    def norm2(self):
        return self.re**2 + self.im**2

    def scale(self, a):
        return Gaussian(self.re*a, self.im*a)

    def data(self):
        return [str(self.re), str(self.im)]


ZERO = Gaussian(Q(0), Q(0))


def rational(x):
    if type(x) not in (int, str, Q):
        raise ValueError("use integers, decimal strings or exact fractions")
    return Q(x)


def parse(z):
    if isinstance(z, list) and len(z) == 2:
        return Gaussian(rational(z[0]),rational(z[1]))
    return Gaussian(rational(z),Q(0))


def rectangle(rows):
    if not isinstance(rows, list) or not rows:
        raise ValueError("expected a nonempty matrix")
    if any(not isinstance(row,list) or not row or len(row) != len(rows[0]) for row in rows):
        raise ValueError("matrix rows must be nonempty and have equal size")
    return [[parse(z) for z in row] for row in rows]


def encode(matrix):
    return [[z.data() for z in row] for row in matrix]


def dot(u, v):
    return sum((x.conj()*y for x,y in zip(u,v,strict=True)), ZERO)


def positive_semidefinite(a):
    """Hermitian Schur complements with an explicit zero-pivot test.

    The input matrix is constructed Hermitian in dual_ok. Only the upper
    triangle is needed after that. All pivots and comparisons are exact.
    """
    m = len(a)
    for k in range(m):
        z = a[k][k]
        if z.im or z.re < 0:
            return False
        if not z.re:
            if any(a[k][j] != ZERO for j in range(k+1,m)):
                return False
            continue
        for i in range(k+1,m):
            w = a[k][i].conj().scale(1/z.re)
            if w == ZERO:
                continue
            for j in range(i,m):
                a[i][j] = a[i][j] - w*a[k][j]
    return True


def dual_ok(c, r, s):
    q,m = len(c),len(c[0])
    if len(r) != q or len(s) != m:
        return False
    a = [[ZERO for _ in range(q+m)] for _ in range(q+m)]
    for i,v in enumerate(r+s):
        a[i][i] = Gaussian(v,Q(0))
    for i,row in enumerate(c):
        for j,z in enumerate(row):
            a[i][q+j] = z
            a[q+j][i] = z.conj()
    return positive_semidefinite(a)


def check(proof):
    """Return exact bounds for w(C / ||C||_F). Never trust saved scores."""
    if proof["format"] != "duplicated-matrix-v1":
        raise ValueError("unsupported format")
    c = rectangle(proof["matrix"])
    u,v = rectangle(proof["rows"]),rectangle(proof["columns"])
    r,s = [list(map(rational, proof[k])) for k in ("left_diagonal","right_diagonal")]
    q,m = len(c),len(c[0])
    if len(u)!=q or len(v)!=m or len(u[0])!=len(v[0]):
        raise ValueError("witness dimension mismatch")
    if any(sum(a.norm2() for a in row)>1 for row in u+v):
        raise ValueError("primal vector outside the unit ball")
    if not dual_ok(c,r,s):
        raise ValueError("dual block matrix is not positive semidefinite")
    mass = sum(z.norm2() for row in c for z in row)
    if not mass:
        raise ValueError("zero matrix")
    objective = sum((z * dot(u[i],v[j])
                     for i,row in enumerate(c) for j,z in enumerate(row)),ZERO)
    lo = objective.norm2()/(q*m*mass)
    # The two dual diagonals may be rescaled inversely to balance their traces.
    hi = min(Q(1), sum(r)*sum(s)/(q*m*mass))
    if not 0 <= lo <= hi <= 1:
        raise ArithmeticError("inconsistent weak-duality interval")
    return lo,hi


def rounded_rows(vectors, unit):
    result = []
    for row in vectors:
        ints = [(int(z.real*unit), int(z.imag*unit)) for z in row]
        norm2 = sum(x*x+y*y for x,y in ints)
        denominator = max(unit, isqrt(max(0,norm2-1))+1)
        result.append([Gaussian(Q(x,denominator),Q(y,denominator)) for x,y in ints])
    return result


def propose(matrix, iterations=500, digits=12):
    """Alternating vector updates plus a singular-value estimate.

    This is only a search heuristic. It always hands its result to check().
    A large gap is visible if the search does not approach the optimum.
    """
    import numpy as np
    c = rectangle(matrix)
    scale = max(max(abs(z.re),abs(z.im)) for row in c for z in row)
    if not scale:
        raise ValueError("zero matrix")
    if iterations < 1 or not 3 <= digits <= 14:
        raise ValueError("use positive iterations and 3 to 14 digits")
    mat = np.asarray([[complex(float(z.re/scale),float(z.im/scale)) for z in row]
                      for row in c],dtype=np.complex128)
    q,m = mat.shape
    if q > m:
        # Swapping the two vector families and taking the adjoint preserves
        # the absolute objective. Work in the smaller of the two dimensions.
        other = propose(encode([[row[j].conj() for row in c] for j in range(m)]),
                        iterations,digits)
        return {"format":other["format"], "matrix":encode(c),
                "rows":other["columns"], "columns":other["rows"],
                "left_diagonal":other["right_diagonal"], "right_diagonal":other["left_diagonal"]}

    def normalize(x):
        norms = np.linalg.norm(x,axis=1)
        return x/np.maximum(norms[:,None],1e-30), norms

    u = np.eye(q,dtype=np.complex128)
    for _ in range(iterations):
        v,_ = normalize(mat.conj().T @ u)
        prev = u
        u,r = normalize(mat @ v)
        if np.max(np.abs(u-prev)) < 1e-14:
            break
    v,s = normalize(mat.conj().T @ u)
    r = np.linalg.norm(mat @ v,axis=1)
    r,s = np.maximum(r,1e-14),np.maximum(s,1e-14)
    factor = float(np.linalg.norm(mat/np.sqrt(r[:,None]*s[None,:]),ord=2))
    factor = max(1.0,factor)
    unit = 10**digits

    def up(values):
        return [Q(int(np.ceil(z*unit*factor)),unit)*scale for z in values]

    for _ in range(16):
        left,right = up(r),up(s)
        if dual_ok(c,left,right):
            break
        factor *= 1.0000000001
    else:
        # Diagonal dominance is an elementary fallback even on ill-conditioned inputs.
        bound = max(q,m)*2*scale
        left,right = [bound]*q,[bound]*m

    return {"format":"duplicated-matrix-v1","matrix":encode(c),
            "rows":encode(rounded_rows(u,unit)),"columns":encode(rounded_rows(v,unit)),
            "left_diagonal":list(map(str,left)),"right_diagonal":list(map(str,right))}


def decimal_interval(lo,hi,digits=12):
    def fmt(z):
        unit = 10**digits
        return f"{z//unit}.{z%unit:0{digits}d}"
    return [fmt((lo*10**digits).__floor__()), fmt((hi*10**digits).__ceil__())]


def load_json(path):
    return json.loads(path.read_text(encoding="utf8"),parse_float=Q)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--matrix",type=Path,help="solve a JSON array of rows (NumPy required)")
    mode.add_argument("--check",type=Path,help="verify a self-contained proof using the standard library")
    parser.add_argument("--save",type=Path,help="save a verified proof, including its input matrix")
    parser.add_argument("--iterations",default=500,type=int)
    parser.add_argument("--digits",default=12,type=int)
    args = parser.parse_args()
    try:
        p = (load_json(args.check) if args.check is not None else
             propose(load_json(args.matrix),args.iterations,args.digits))
        lo,hi = check(p)
        if args.save is not None:
            if args.save.resolve() == (args.matrix or args.check).resolve():
                raise ValueError("use a separate output path")
            args.save.write_text(json.dumps(p,indent=2,default=str)+"\n",encoding="utf8")
        print(json.dumps({"verified":True, "w_outward": decimal_interval(lo,hi),
                          "w_exact_bounds":[str(lo),str(hi)],
                          "interpretation":"At full dimensions the optimal fidelity is between "
                          "(pi/4) * lower^n and upper^n, using the normalized input."},indent=2))
    except (OSError,ImportError,ValueError,KeyError,IndexError,ArithmeticError,TypeError) as exc:
        parser.error(str(exc))


if __name__ == "__main__":
    main()
