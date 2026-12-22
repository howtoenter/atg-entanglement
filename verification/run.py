"""Run the research note checks. Python 3.10+, standard library only.

Run "python verification/run.py --full --reference" to compare with
the counts and certified intervals in the checked-in report.
"""
from __future__ import annotations

import argparse
from fractions import Fraction
import json
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

from activation import verify_activation
from budgets import compare
from circuit import verify_circuit
from cluster import verify_cluster
from exact import verify_all
from geometry import verify_geometry
from quantum import verify_quantum
from noise import verify_noise
from routing_cone import verify_cone
from routing_pairs import verify_pairing
from routing_exact import verify_routing
from routing_prices import verify_prices
from routing_experiment import verify_experiment
from routing_impact import verify_impact
from audit_tests import verify_audit
from snapshot_check import synthetic
from optimal_audit import verify_optimal
from processing_check import verify_processing
from source_layer import verify_layer
from bridge_layouts import check_layouts
from adaptive_bridge import verify_adaptive
from bridge_moment import verify_moment
from pair_measurements import verify_pairs
from magic import verify_magic
from gap import verify_gap
from sep_split import verify_split
from likelihood import verify as verify_likelihood
from cycle_exact import verify as verify_cycle
from deadline_exact import verify as verify_deadline
from rounds_exact import verify as verify_rounds
from limit_game import verify as verify_limit_game
from limit_net import verify as verify_limit_net
from five_exact import verify as verify_five_programs
from five_optimum import stored as stored_five_bounds
from extraction import CZ, contract_rows, require


def exported_maps():
    data = json.loads((HERE.parent/"examples"/"cz-maps.json").read_text(encoding="utf8"))
    require(tuple(map(tuple, data["matrix"])) == CZ, "exported CZ sign")
    require(data["diagonal_in"] == 25 and data["diagonal_out"] == 2, "exported sizes")
    require(data["shape_out"] == [4, 4, 4, 2] and data["site_order"] == ["A", "A'", "B", "B'"],
            "exported format")
    maps = [[[(i, Fraction(a, b)) for i, a, b in col] for col in site] for site in data["columns"]]
    require(list(map(len, maps)) == [50, 50, 50, 2], "exported columns")
    return contract_rows(CZ, data["diagonal_in"], maps)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--full", action="store_true", help="include larger groups, patches and filters")
    parser.add_argument("--reference", action="store_true", help="compare full results to report.json")
    parser.add_argument("--save", type=Path, help="write a JSON report to the chosen path")
    args = parser.parse_args()
    if args.reference and not args.full:
        parser.error("--reference requires --full")
    result = {"suite": "full" if args.full else "quick", "exported_map": exported_maps(),
              "extraction": verify_all(args.full), "quantum": verify_quantum(args.full), "cluster": verify_cluster(),
              "circuit": verify_circuit(), "activation": verify_activation(args.full),
              "noise": verify_noise(args.full),
              "allocations": compare(6 if args.full else 4),
              "geometry": verify_geometry(args.full),
              "routing_cone": verify_cone(), "routing_pairs": verify_pairing(),
              "routing_circuits": verify_routing(args.full),
              "routing_prices": verify_prices(args.full),
              "eight_experiment": verify_experiment(args.full),
              "routing_impact": verify_impact(args.full),
              "source_audit": verify_audit(args.full),
              "optimized_audit": verify_optimal(),
              "bounded_groups": verify_processing(args.full),
              "source_protection": verify_layer(args.full),
              "bridge_layouts": check_layouts(),
              "adaptive_bridge": verify_adaptive(args.full),
              "bridge_moment": verify_moment(args.full),
              "pair_measurements": verify_pairs(args.full),
              "magic_threshold": verify_magic(args.full),
              "small_network": verify_gap(args.full),
              "separable_and_local": verify_split(args.full),
              "likelihood": verify_likelihood(args.full),
              "unbounded_cycle": verify_cycle(args.full),
              "deadline": verify_deadline(args.full),
              "limits_game": verify_limit_game(args.full),
              "limits_network": verify_limit_net(args.full),
              "broadcasts": verify_rounds(args.full),
              "five_programs": verify_five_programs(),
              "five_upper_assembly": stored_five_bounds() if args.full else None,
              "snapshot_formula": synthetic()}
    if args.reference:
        saved = json.loads((HERE/"report.json").read_text(encoding="utf8"))
        require(result == saved, "results differ from report.json")
    report = json.dumps(result, indent=2, allow_nan=False)
    if args.save:
        args.save.write_text(report+"\n", encoding="utf8")
    print(report)


if __name__ == "__main__":
    main()
