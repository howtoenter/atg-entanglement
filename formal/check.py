"""Compile all proof files against a prepared Mathlib checkout.

No network access, package installation or changes to the checkout are
performed by this script. See README.md for the pinned versions and cache.
"""
import argparse
import os
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parent
STD = ("Sweep", "Allocation", "Labels", "Pencils", "PhaseLogic")
MATH = ("Extraction", "Endpoint", "Probability", "Activation", "Network", "Prices", "Cone", "Spin", "Channel",
        "Interpolation", "Optimized", "Blocks", "SourceLayer", "Adaptive", "PairTest", "BlockDet", "Reference",
        "BridgeMoment", "FiveT", "IntegerRank", "ParityNorm", "StockWeights", "Triangles", "Frontier", "Comparator", "Projection",
        "Resultant", "LocalSplit", "Likelihood", "FullRank", "Broadcast", "Cycle", "Stopping", "Deadline", "FlatBlock",
        "DiagonalControl", "TiltGeometry", "TiltEnergy", "TiltFlow", "DeadlineSum", "Spread")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--mathlib", type=Path, help="path to Mathlib 4.28.0 with required modules built")
    mode.add_argument("--std", action="store_true", help="only the standard-library proofs")
    parser.add_argument("--lean", default="lean", help="Lean 4.28.0 executable")
    args = parser.parse_args()
    version = subprocess.check_output([args.lean, "--version"], text=True, cwd=ROOT)
    if "version 4.28.0," not in version:
        parser.error("expected Lean 4.28.0")
    print(version.strip(), flush=True)
    env = os.environ.copy()
    names = STD
    with TemporaryDirectory(prefix="atg_proofs_") as d:
        dirs = [Path(d)]
        if args.mathlib:
            ml = args.mathlib.resolve()
            lib = Path(".lake/build/lib/lean")
            if not (ml/lib/"Mathlib").is_dir() or not (ml/".lake/packages").is_dir():
                parser.error("Mathlib build/cache not found")
            dirs.extend(sorted(p/lib for p in (ml/".lake/packages").iterdir() if (p/lib).is_dir()))
            dirs.append(ml/lib)
            names += MATH
        env["LEAN_PATH"] = os.pathsep.join(map(str, dirs))
        for stem in names:
            print(f"\nChecking {stem}", flush=True)
            result = subprocess.run([args.lean, "-DwarningAsError=true", "-R", str(ROOT),
                                     "-o", str(Path(d)/(stem+".olean")), str(ROOT/(stem+".lean"))],
                                    cwd=ROOT, env=env, stdout=subprocess.PIPE,
                                    stderr=subprocess.STDOUT, encoding="utf8")
            print(result.stdout.strip(), flush=True)
            if result.returncode or "sorryAx" in result.stdout:
                raise SystemExit(1)
    print(f"\nPassed all {len(names)} files.")


if __name__ == "__main__":
    main()
