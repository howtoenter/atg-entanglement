"""Optional independent reconstruction with the Normaliz command-line tool.

Run python verification/normaliz_check.py --normaliz /path/to/normaliz .
Tested with 3.11.1. No network access, installation or third-party bindings.
The generator calculations precede imports of the planner and price tables.
"""
from __future__ import annotations

import argparse
from itertools import combinations
import json
from pathlib import Path
import shutil
import subprocess
import sys
from tempfile import TemporaryDirectory

LINK = ((0, 1), (2, 3), (0, 2), (1, 3), (0, 3), (1, 2))
SETS = tuple(combinations(range(4), 3))+((0, 1, 2, 3),)


def axes(d):
    return [tuple(int(i == j) for j in range(d)) for i in range(d)]


def tests(v):
    """The six base families in routing section 2 and nonnegative supplies."""
    n = v[:3]
    m = sum(n)
    z = v[3:] if len(v) == 9 else tuple(a-b for a, b in zip(v[3:9], v[9:15]))
    total = sum(z)
    yield from n
    for i in range(4):
        yield m-sum(t for t, e in zip(z, LINK) if i in e)
    for j, count in enumerate(n):
        a, b = z[2*j:2*j+2]
        yield 2*m+count-total-a-b
        for omitted in (0, a, b, a+b):
            yield 2*m-count-total+omitted
    for a in z:
        yield 2*m-total-a
    if len(v) == 15:
        yield from v[3:]


def run(executable, folder, name, kind, matrix, option):
    rows = sorted(set(matrix))
    d = len(rows[0])
    lines = [f"amb_space {d}", f"{kind} {len(rows)}"]
    lines.extend(" ".join(map(str, v)) for v in rows)
    (folder/(name+".in")).write_text("\n".join(lines)+"\n", encoding="ascii")
    command = [str(executable), option, "-x=2", "--gen", "--cst", "--ext", name]
    subprocess.run(command, cwd=folder, timeout=180, check=True)
    result = {}
    for suffix in (".gen", ".cst", ".ext"):
        path = folder/(name+suffix)
        if not path.exists():
            continue
        lines = path.read_text(encoding="ascii").splitlines()
        nr, nc = map(int, lines[:2])
        vectors = {tuple(map(int, v.split())) for v in lines[2:2+nr]}
        require(len(vectors) == nr and nc == d and all(len(v) == d for v in vectors),
                "unexpected output format")
        result[suffix] = vectors
    return result


def require(test, reason):
    if not test:
        raise AssertionError(reason)


def reconstruct(executable, folder):
    def compute(*args):
        return run(executable, folder, *args)

    signed, base = [compute("d"+str(d), "inequalities",
                            zip(*(tuple(tests(v)) for v in axes(d))), "-N") for d in (9, 15)]
    direct = {(0,)*3+x+g for t, g in zip(SETS, axes(5))
              for e, x in zip(LINK, axes(6)) if set(e) < set(t)}
    require(len(direct) == 18, "all direct GHZ assignments")
    extended_rays = {v+(0,)*5 for v in signed[".ext"]} | direct
    lift = compute("lift", "cone", extended_rays, "-N")
    require(lift[".gen"] == {v+(0,)*5 for v in signed[".gen"]} | direct, "signed lift")
    rows = {r[:9]+tuple(-t for t in r[3:9])+r[9:] for r in lift[".cst"]}
    rows |= set(axes(20)[3:15])
    whole = compute("whole", "inequalities", rows, "-d")
    # The only formal atoms are four stock links on a cycle paying for
    # two diagonals. Two copies split into four swaps. For rates their
    # rays are already covered by the ordinary size-two columns.
    squares = set()
    for j in range(3):
        y = tuple(int(i//2 == j) for i in range(6))
        squares.add((0,)*3+y+tuple(1-t for t in y)+(0,)*5)
    require(squares <= whole[".gen"], "missing formal square")
    book = whole[".gen"]-squares
    cuts = []
    for k in range(1, 6):
        cols = {v for v in book if sum(v[:3])+sum(v[9:]) <= k}
        cuts.append(compute("width"+str(k), "cone", cols, "-s"))
    require(cuts[2][".cst"] == cuts[3][".cst"], "different three- and four-source cones")

    # Only now compare against the implementation.
    sys.path[:0] = [str(Path(__file__).resolve().parents[1]), str(Path(__file__).resolve().parent)]
    import processing as planner
    from processing_check import cone, extreme
    import routing
    through = {(0, 0, 0)+u+u for u in axes(6)}
    require(through <= base[".gen"], "pass-through")
    signed_base = {v[:3]+tuple(i-j for i, j in zip(v[3:9], v[9:])) for v in base[".gen"]-through}
    require(signed_base == {v for v, _ in routing.BASIS}, "routing table")
    prices = {v[:9]+v[15:] for v in planner.prices(5)}
    require(lift[".cst"] == prices | set(axes(14)[:3]+axes(14)[9:]), "lifted facets")
    require(book == set(planner.recipes()), "full nonnegative basis")
    data = []
    for k, check in enumerate(cuts, 1):
        constraints = sorted(planner.prices(k),
                             key=lambda v: (v not in planner.prices(5), sum(map(abs, v)), v))
        require(check[".ext"] == extreme(constraints, 20), "exact ray comparison")
        n, r = cone(k)
        data.append({"k": k, "recipes": n, "rays": r, "facets": len(check[".cst"])})
    return {"signed_basis": len(signed[".gen"]), "separate_stock_basis": len(base[".gen"]),
            "base_vectors": len(signed_base), "lifted_prices": len(prices),
            "all_generators": len(whole[".gen"]), "recipes": len(book), "cones": data}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--normaliz", default="normaliz", help="installed Normaliz executable")
    args = parser.parse_args()
    binary = shutil.which(args.normaliz)
    if not binary:
        parser.error("Normaliz not found. Pass an absolute path to the executable.")
    with TemporaryDirectory() as tmp:
        result = reconstruct(Path(binary).resolve(), Path(tmp))
    print(json.dumps(result, indent=2))


if __name__ == "__main__":
    main()
