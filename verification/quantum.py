"""Exact small checks for the LOCC note. No external package is needed."""
from __future__ import annotations

from copy import deepcopy
from fractions import Fraction as Q
from itertools import product
from pathlib import Path
import sys

BASE = Path(__file__).resolve().parents[1]
sys.path.insert(0,str(BASE))
from extraction import codebooks, dot, require
from locc_bound import ZERO, Gaussian, check, decimal_interval, load_json, rectangle, parse
from moments import plus


def orthogonal(rows,mod,dim):
    for i,a in enumerate(rows):
        for j,b in enumerate(rows):
            require(len(a) == len(b) == dim,"row length")
            total = (0,0)
            for x,y in zip(a,b,strict=True):
                total = plus(total,ROOTS[mod][(x-y)%mod])
            require(total == (dim*int(i==j),0), ("Gram",i,j,dim,total))


# Each pair is in the integral basis 1,zeta_M, for M either 3 or 4.
ROOTS = {3: ((1,0),(0,1),(-1,-1)),
         4: ((1,0),(0,1),(-1,0),(0,-1))}


def test_filter(n,k,mod):
    """Exact coefficient sum of the three Fourier filters with the input phase.

    The D=2 boxes are chosen to keep the test tractable. M>2(D-1) is enough
    for the character sum. The general protocol chooses M=d*D.
    """
    classes = codebooks(n,k,2,2)
    words = list(classes)
    group = list(product(range(mod),repeat=k))
    length = len(group)
    require(mod%n == 0,"need n-th roots of unity")
    # A dephased Fourier matrix with additional row and column phases.
    W = [[(i*j*(mod//n)+i+2*j)%mod for j in range(n)] for i in range(n)]
    orthogonal(W,mod,n)
    aa = {}
    ap = {}
    bb = {}
    for i,h in enumerate(words):
        aa[i] = [[(dot(v,l)-dot(h,l))%mod for l in group] for v in classes[h]]
        ap[i] = [[-dot(w,l)%mod for l in group] for w in classes[h]]
        orthogonal(aa[i],mod,length)
        orthogonal(ap[i],mod,length)
    for y in range(n):
        bb[y] = [[(dot(g,l)-W[j][y])%mod for l in group] for j,g in enumerate(words)]
        orthogonal(bb[y],mod,length)

    mass = seen = 0
    for i,v,w,j,y in product(range(n),repeat=5):
        # Sum over the original shared label. No equality or orthogonality
        # is assumed in the contraction.
        out = (0,0)
        for a,b,c in zip(aa[i][v],ap[i][w],bb[y][j],strict=True):
            out = plus(out,ROOTS[mod][(W[i][y]+a+b+c)%mod])
        require(out == (length*int(i == j and v == w),0), ("amplitude",i,v,w,j,y,out))
        mass += out[0]**2
        seen += 1
    prob = Q(mass,n**2*length**4)
    require(prob == Q(n,length**2),"normalization")
    return {"N":n,"k":k,"M":mod,"L":length,"coefficients":seen,"success":str(prob)}


def reduced_spectra(input_file):
    """Check squared Schmidt coefficients by a polynomial of the reduced matrix.

    Before normalization the proposed spectra have integer eigenvalues.
    A trace and a quadratic identity suffice on flat cuts. For the 4,2 cut
    the third moment check enforces that the support also allows zeros.
    """
    c = rectangle(load_json(BASE/"examples"/input_file))
    psi = {(i,i,j,j):c[i][j] for i,j in product(range(2),range(3))}
    require(sum(x.norm2() for x in psi.values()) == 6, "input norm")
    cuts = [(0,),(1,),(2,),(3,),(0,1),(0,2),(0,3)]
    for cut in cuts:
        def tag(x,inside):
            return tuple(j for i,j in enumerate(x) if (i in cut) == inside)
        keys = sorted({tag(x,True) for x in psi})
        mat = [[ZERO for _ in keys] for _ in keys]
        for (i,u),(j,v) in product(psi.items(),repeat=2):
            if tag(i,False)==tag(j,False):
                a,b = keys.index(tag(i,True)),keys.index(tag(j,True))
                mat[a][b] += u*v.conj()
        def multiply(a,b):
            return [[sum((x*y for x,y in zip(row,col,strict=True)), ZERO)
                     for col in zip(*b,strict=True)] for row in a]
        def trace(a):
            return sum((row[i] for i,row in enumerate(a)),ZERO)
        sq = multiply(mat,mat)
        require(trace(mat) == Gaussian(Q(6),Q(0)),"trace")
        if cut == (0,1):
            cube = multiply(sq,mat)
            for i,j in product(range(len(keys)), repeat=2):
                require(cube[i][j] + mat[i][j].scale(8) == sq[i][j].scale(6),"minimal polynomial")
            require(trace(sq) == Gaussian(Q(20),Q(0)),"two distinct eigenvalues")
        else:
            val = 1 if len(cut)==2 else (3 if cut[0] < 2 else 2)
            require(sq == [[x.scale(val) for x in row] for row in mat],"scaled projection")
    return len(cuts)


def test_certificates():
    out = {}
    for name in ("sign","phase","coupled","projector"):
        obj = load_json(BASE/"examples"/(name+".cert.json"))
        require(rectangle(obj["matrix"]) == rectangle(load_json(BASE/"examples"/(name+".json"))),
                "certificate attached to wrong matrix")
        lo,hi = check(obj)
        require(0 < lo <= hi < 1 and hi-lo < Q(1,10**10),"interval width")
        if name == "sign":
            require(lo <= Q(5,9) <= hi,"closed form sign")
        if name == "projector":
            require(lo == hi == Q(1, 2), "exact projector certificate")
        if name == "phase":
            require(9*lo > 3 and (9*lo-3)**2 <= 8 <= (9*hi-3)**2,"closed form phase")
        out[name] = decimal_interval(lo,hi)
        for key in ("left_diagonal","right_diagonal","rows","columns"):
            corrupted = deepcopy(obj)
            if key.endswith("diagonal"):
                corrupted[key][0] = "0"
            else:
                corrupted[key][0][0] = ["2","0"]
            try:
                check(corrupted)
            except ValueError:
                pass
            else:
                raise AssertionError(("invalid witness accepted",key))
    return out


def exponent_grid():
    """Compare the claimed linear trade-off to enumeration in units of 1/12."""
    count = 0
    one = 12
    for a,b,g in product(range(2*one+1),range(2*one+1),range(2*one+1)):
        closed = max(0,a-one,b-one,a+b-2*one,a+b-one-g)
        # t is the common time used for the two-link endpoint. i and j use
        # the remaining time for the two deterministic endpoints.
        best = a+b
        for t in range(min(g,a,b,one)+1):
            for i in range(min(one-t,a-t)+1):
                j = min(one-t-i,b-t)
                best = min(best,a+b-2*t-i-j)
        require(closed == best,("exponent",a,b,g))
        count += 1
    return count


def frame_example():
    """Cross-check VV*, V*V and the separation of paired probabilities.

    The differences of raw intensities are quadratic forms in four real
    variables. A grid with five values in each variable determines the full
    polynomial identity of degree <= 4 in each variable.
    """
    v = rectangle([[[1, 1], 0], [0, [1, 1]], [1, 1], [1, -1], [1, [0, 1]], [1, [0, -1]]])
    matrix = rectangle(load_json(BASE/"examples"/"projector.json"))
    for i, j in product(range(2), repeat=2):
        require(sum((row[i].conj()*row[j] for row in v), ZERO) == parse(6*int(i == j)), "tight frame")
    for i, j in product(range(6), repeat=2):
        require(sum((x*y.conj() for x, y in zip(v[i], v[j])), ZERO) == matrix[i][j], "frame columns")
        require(sum((matrix[i][k]*matrix[k][j] for k in range(6)), ZERO) == matrix[i][j].scale(6),
                "projector scaling")
    count = 0
    for a, b, c, d in product(range(-2, 3), repeat=4):
        x, y = parse([a, b]), parse([c, d])
        squared = [(h*x+k*y).norm2() for h, k in v]
        diffs = [squared[i]-squared[i+1] for i in (0, 2, 4)]
        require(diffs == [2*(x.norm2()-y.norm2()), 4*(x.conj()*y).re, -4*(x.conj()*y).im],
                "paired probabilities")
        require(sum(u*u for u in diffs) == 4*(x.norm2()+y.norm2())**2, "Bloch sphere")
        count += 1
    # (6 + sqrt(37))^2 = 73 + 12 sqrt(37) < 150.
    require((150-73)**2 > 144*37, "strict constant")
    return count


def verify_quantum(full=False):
    configs = [(2,2,4),(3,3,3)]
    if full:
        configs.append((4,4,4))
    return {"filters":[test_filter(*cfg) for cfg in configs],
            "exact_reduced_states":sum(reduced_spectra(name+".json") for name in ("sign","phase")),
            "projector_polynomial_grid":frame_example(),
            "verified_w_intervals":test_certificates(),"time_sharing_triples":exponent_grid()}


if __name__ == "__main__":
    import json
    print(json.dumps(verify_quantum("--full" in sys.argv),indent=2))
