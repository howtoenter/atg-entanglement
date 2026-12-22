"""Trusted Pauli readout for the eight-input-qubit experiment in paper/gap.pdf.

An offline OpenQASM example includes PRIVATE verifier choices. Do not send
the whole file to the processor being tested. A reported word is six
corrected bits, qubit 5 first, followed by no flags. Keep all flags in the
separate audit log. A lost trial counts as a failure.
"""
from __future__ import annotations

import argparse
import csv
from fractions import Fraction as Q
import json
from math import acos, atan2, pi, sqrt
from pathlib import Path
import secrets

from bridge_blocks import critical
from pair_test import tickets
from witness import interval, rounded, tail

PAIRS = ((0, 2), (1, 3), (4, 5))
# P on 0,2,4,5 with the phase between 0 and 4. Stock on 1,6 and 3,7.
GENERATORS = ("ZIZIIIII", "IIIIZZII", "XIXIZIII", "ZIIIXXII",
              "IXIIIIXI", "IZIIIIZI", "IIIXIIIX", "IIIZIIIZ")
ALPHA = Q(1, 100)
# 1.732050807568 < sqrt(3) < 1.732050807569
IDEAL = Q(732050807568, 10**12)
SQRT2_LO = Q(1414213562373, 10**12)
SQRT2_HI = SQRT2_LO+Q(1, 10**12)


def angles():
    c = 2-sqrt(3)
    r = (2-c)/(3-c)
    u2 = 4/(3-c)
    p = u2/(u2+1-c*c)
    return (2*acos(sqrt(p)), 2*acos(sqrt(r)), acos(-c),
            2*atan2(2*sqrt(r*(1-r)), r+(1-r)*c))


def secret_layer(key):
    if type(key) is not int or not 0 <= key < 256:
        raise ValueError("expected an eight-bit private mask")
    out = []
    for q in range(8):
        mask = 0
        for i, row in enumerate(GENERATORS):
            if key >> i & 1:
                mask ^= "IXZY".index(row[q])
        out.append("IXZY"[mask])
    return "".join(out)


def check_basis(basis):
    if len(basis) != 3 or set(basis)-set("XYZ"):
        raise ValueError("use one letter from XYZ for each of the three pairs")


def qasm(basis=None, key=None, heralded=False, five_t=False, *, grid=False):
    """A local processor, with optional offline mask and measurements.

    Without a basis, qubits 0 through 5 are the delivered registers.
    """
    if basis is not None:
        check_basis(basis)
    if grid:
        return grid_program(basis, key)
    bias, tilt, phase, turn = angles()
    if heralded:
        bias = tilt = 2*acos(sqrt(4/5))
    if five_t:
        heralded = True
    q = ['OPENQASM 3.0;', 'include "stdgates.inc";', '',
         '// Inputs A 0,1   B 2,3   C 4   D 5,6,7. ' +
         ('Ancillas A 8, B 9,10 and D 11,12.' if five_t else 'Ancillas A 8,9 and B 10.'),
         f'qubit[{13 if five_t else 12 if heralded else 11}] q;',
         f'bit[{7 if five_t else 6 if heralded else 5}] f;']
    if five_t:
        q += ['// Accept f[5] = 0. Run all gates offline. No verifier basis until commitment.']
    elif heralded:
        q += ['// D uses q[11] for readiness. Accept only f[5] = 0 before any basis choice.',
              '// The offline example executes the remaining gates on every branch.']
    if basis is not None:
        q.append('bit[6] out;')
    q += ['', '// Source preparation. Relinquish the eight ports at the barrier.',
          'h q[0];', 'cx q[0], q[2];', 'h q[4];', 'cx q[4], q[5];',
          'cz q[0], q[4];', 'h q[1];', 'cx q[1], q[6];', 'h q[3];',
          'cx q[3], q[7];', 'barrier q;']
    if key is not None:
        q += ['', '// Private verifier only. Offline example, never disclose live controls.']
        q += [f'{p.lower()} q[{i}];' for i, p in enumerate(secret_layer(key)) if p != 'I']
        q += ['barrier q;']
    if five_t:
        q += five_program()
        return finish(q, basis, True)
    q += ['', '// A biases the repeated letter. B follows its public relabelling.',
          f'ry({bias:.17g}) q[8];', 'cx q[0], q[8];', 'f[0] = measure q[8];',
          'if (f[0]) { x q[0]; x q[2]; }',
          '', '// A and B measure local filters. Each result controls both ends of a link.']
    for i, s, flag, bit in ((0, 1, 9, 1), (2, 3, 10, 2)):
        q += [f'ry({(pi+tilt)/2:.17g}) q[{flag}];', f'cx q[{i}], q[{flag}];',
              f'ry({(tilt-pi)/2:.17g}) q[{flag}];', f'cx q[{i}], q[{flag}];']
        q += [f'cx q[{s}], q[{flag}];', f'f[{bit}] = measure q[{flag}];',
              f'if (f[{bit}]) {{ x q[{s}]; }}']
    q += ['barrier q;', '', '// D updates the stock columns and cancels the relabelling sign.',
          'if (f[0]) { z q[5]; }', 'if (f[1]) { x q[6]; }', 'if (f[2]) { x q[7]; }']
    if heralded:
        q += ['// Flag precisely the stock word 00. The other three words retain coherence.']
        for wire in (6, 7, 6, 7):
            q += [f'ry({pi/4:.17g}) q[11];', f'cx q[{wire}], q[11];']
        q += ['f[5] = measure q[11];',
              '// On the accepted subspace 1 xor a xor b equals ab.',
              'z q[5];', 'cz q[6], q[5];', 'cz q[7], q[5];']
    else:
        q += ['// Doubly controlled Rz(-2*phase) on q[5], controls q[6], q[7].']
        for wire, sign in ((6, -1), (7, 1), (6, -1), (7, 1)):
            q += [f'rz({sign*phase/2:.17g}) q[5];', f'cx q[{wire}], q[5];']
    return finish(q, basis, heralded, turn)


def five_program():
    block = ['', '// Prepare five T states after handoff. All remaining gates are Clifford.']
    for wire in range(8, 13):
        block.extend([f'h q[{wire}];', f't q[{wire}];'])
    block.extend(['h q[8];', 's q[8];', 'x q[8];'])
    for j in (9, 11):
        block.extend([f'cx q[{j}], q[{j+1}];', f'h q[{j}];', f's q[{j}];'])
    return block+[
        '', '// Filter i xor a at A and the pair i,b at B.',
        'cx q[0], q[8];', 'cx q[1], q[8];', 'f[0] = measure q[8];',
        'cx q[2], q[9];', 'cx q[3], q[10];', 'f[1] = measure q[9];',
        'f[2] = measure q[10];', 'barrier q;',
        'if (f[0]) { x q[1]; x q[6]; }',
        'if (f[1]) { x q[0]; x q[2]; z q[5]; x q[1]; x q[6]; }',
        'if (f[2]) { x q[3]; x q[7]; }',
        '', '// D first reads b. Conditional H exchanges the two normalized columns.',
        'cx q[7], q[12];', 'f[6] = measure q[12];', 'if (f[6]) { h q[11]; }',
        'cx q[6], q[11];', 'f[5] = measure q[11];',
        '// On the accepted subspace the stock indices cannot both be one.',
        'z q[5];', 'cz q[6], q[5];', 'cz q[7], q[5];']


def finish(q, basis, heralded, turn=None):
    q += ['h q[6];', 'h q[7];', 'f[3] = measure q[6];', 'f[4] = measure q[7];',
          'barrier q;', '', '// Local corrections and the final controlled reflection at A.',
          'if (f[3]) { z q[1]; }', 'if (f[4]) { z q[3]; }']
    if heralded:
        q += ['x q[0];', 'cx q[0], q[1];', 'x q[0];']
    else:
        q += ['sdg q[0];', 'x q[0];', f'ry({-turn/2:.17g}) q[1];', 'cz q[0], q[1];',
              f'ry({turn/2:.17g}) q[1];', 'x q[0];']
    return readout(q, basis)


def controlled_h(control, target, clean=False):
    """H on control zero, I on one. A clean target starts at zero."""
    x = f"q[{target}];"
    ops = ([] if clean else ["sdg"])+["h", "tdg", "h", "z"]
    return ([f"{g} {x}" for g in ops]+[f"cz q[{control}], {x}"]+
            [f"{g} {x}" for g in ["h", "t", "h", "s"]])


def grid_program(basis=None, key=None):
    """Ten active wires on a four-row, three-column square lattice."""
    q = ['OPENQASM 3.0;', 'include "stdgates.inc";', '',
         '// Static grid rows, a dot is unused.',
         '// . 4 5', '// 1 0 6', '// 8 2 7', '// . 9 3',
         '// A 0,1,8   B 2,3,9   C 4   D 5,6,7.',
         '// Count both t and tdg. Accept only f[3] = 0 before the verifier choices.',
         'qubit[10] q;', 'bit[4] f;']
    if basis is not None:
        q.append('bit[6] out;')
    q += ['', '// Route AD through clean data wire 0, uncomputing it before use in P.',
          'h q[1];', 'cx q[1], q[0];', 'cx q[0], q[6];', 'cx q[1], q[0];',
          'h q[3];', 'cx q[3], q[7];', 'h q[4];', 'cx q[4], q[5];',
          'h q[0];', 'cx q[0], q[2];', 'cz q[0], q[4];', 'barrier q;']
    if key is not None:
        q += ['', '// Private verifier only. Offline example, never disclose live controls.']
        q += [f'{p.lower()} q[{i}];' for i, p in enumerate(secret_layer(key)) if p != 'I']
        q += ['barrier q;']
    q += ['', '// A stores the parity in its final data wire and performs the weak filter.',
          'h q[8];', 't q[8];', 'h q[8];', 's q[8];', 'x q[8];',
          'cx q[0], q[1];', 'cx q[1], q[8];', 'f[0] = measure q[8];',
          '', '// B prepares plus for b = 0 and zero for b = 1.']
    q += controlled_h(3, 9, clean=True)
    q += ['cx q[2], q[9];', 'f[1] = measure q[9];', 'barrier q;',
          'if (f[0]) { x q[1]; x q[6]; }',
          'if (f[1]) { x q[0]; x q[2]; x q[6]; z q[5]; }',
          'x q[1];', '', '// D computes 1 xor a xor b and removes the sign.',
          'cx q[7], q[6];', 'x q[6];', 'cz q[5], q[6];',
          '// Test the stock with a controlled H and accept outcome zero.']
    q += controlled_h(7, 6)
    q += ['f[3] = measure q[6];', 'h q[7];', 'f[2] = measure q[7];', 'barrier q;',
          'if (f[2]) { z q[3]; }']
    return readout(q, basis)


def readout(q, basis):
    q += ['barrier q;', '// Commit all outputs before choosing bases.']
    if basis is not None:
        q += ['', '// Independent verifier. One setting for each output pair.']
        for axis, pair in zip(basis, PAIRS):
            for wire in pair:
                if axis == 'Y':
                    q.append(f'sdg q[{wire}];')
                if axis != 'Z':
                    q.append(f'h q[{wire}];')
        q += [f'out[{i}] = measure q[{i}];' for i in range(6)]
    return "\n".join(q)+"\n"


def missing(basis, word):
    check_basis(basis)
    if type(word) is not int or not 0 <= word < 64:
        raise ValueError("need one six-bit output")
    return sum((((word >> a) ^ (word >> b)) & 1) != (axis == "Y")
               for axis, (a, b) in zip(basis, PAIRS))


def cap(margin, ceiling="four", heralded=False):
    if ceiling == "five-t":
        # Round the irrational null UP. All attempts must count to
        # use the stronger unheralded bound.
        fid = (5+3*SQRT2_HI)/14 if heralded else 19*(2+SQRT2_HI)/128
    elif ceiling == "four":
        fid = Q(1, 2)
    else:
        raise ValueError("expected four or five-t as the ceiling")
    limit = (1+2*fid)/3+Q(margin)
    if Q(margin) < 0 or limit >= 1:
        raise ValueError("require a nonnegative allowance and a total null cap below one")
    return limit


def check_attempts(trials, attempts):
    if type(attempts) is not int or attempts < trials or type(trials) is not int or trials < 1:
        raise ValueError("require attempts >= trials >= 1")


def design(trials, margin=0, attempts=None, *, five_t=False, ceiling="four"):
    if five_t and attempts is None:
        raise ValueError("predeclare the attempt cap for the five-T circuit")
    if type(trials) is not int or trials < 1:
        raise ValueError("positive trial count required")
    limit = cap(margin, ceiling, attempts is not None)
    k = critical(trials, limit)
    if attempts is not None:
        check_attempts(trials, attempts)
        if five_t:
            p_low, p_high = (4-SQRT2_HI)/8, (4-SQRT2_LO)/8
            s_low, s_high = (4+SQRT2_LO)/7, (4+SQRT2_HI)/7
            lo, hi = tail(trials, attempts, p_low), tail(trials, attempts, p_high)
            q0 = q1 = Q(0)
            if k is not None:
                q0, q1 = tail(k, trials, s_low), tail(k, trials, s_high)
            return {"attempt_cap": attempts, "first_ready_trials": trials,
                    "null_ceiling": str(limit), "critical_at_one_percent": k,
                    "ideal_ready_probability": "(4-sqrt(2))/8",
                    "ideal_pass_given_ready": "(4+sqrt(2))/7",
                    "ideal_acquisition_interval": interval(lo, hi),
                    "ideal_power_interval": interval(lo*q0, hi*q1)}
        acquired = tail(trials, attempts, Q(61, 125))
        win = Q(0) if k is None else tail(k, trials, Q(97, 122))
        return {"attempt_cap": attempts, "first_ready_trials": trials,
                "null_ceiling": str(limit), "critical_at_one_percent": k,
                "ideal_ready_probability": "61/125", "ideal_pass_given_ready": "97/122",
                "ideal_acquisition_interval": interval(acquired),
                "ideal_power_interval": interval(win*acquired)}
    power = (interval(tail(k, trials, IDEAL), tail(k, trials, IDEAL+Q(1, 10**12)))
             if k is not None else ["0", "0"])
    return {"trials": trials, "null_ceiling": str(limit), "critical_at_one_percent": k,
            "ideal_pass_probability": "sqrt(3)-1", "ideal_power_interval": power}


def evaluate(rows, trials, margin=0, attempts=None, *, ceiling="four"):
    if type(trials) is not int or trials < 1:
        raise ValueError("predeclare a positive trial count")
    limit = cap(margin, ceiling, attempts is not None)
    bins = [0]*4
    if attempts is not None:
        check_attempts(trials, attempts)
    count = wins = losses = total = 0
    for total, row in enumerate(rows, start=1):
        if len(row) != 3 or count >= trials or total > (attempts or trials):
            raise ValueError(f"unexpected row {total+1}")
        basis, record, coin = row
        if attempts is not None and tuple(row) == ("", "skip", ""):
            continue
        count += 1
        check_basis(basis)
        if coin not in {"0", "1", "2", "3"}:
            raise ValueError(f"bad coin at row {total+1}")
        if record == "lost":
            losses += 1
            continue
        if len(record) != 6 or set(record)-set("01"):
            raise ValueError(f"bad six-bit output at row {total+1}")
        missed = missing(basis, int(record, 2))
        bins[missed] += 1
        wins += int(int(coin) < tickets(3, missed))
    if count != trials and total != attempts:
        raise ValueError("log every attempt until the last required trial or the cap")
    pv = tail(wins, trials, limit) if count == trials else Q(1)
    return {"trials": trials, "attempts_used": total, "acquired": count, "complete": count == trials,
            "lost": losses, "passed": wins, "failed_parity_histogram": bins,
            "null_ceiling": str(limit), "p_upper": rounded(pv, up=True),
            "at_one_percent": pv <= ALPHA}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--design", action="store_true")
    mode.add_argument("--records", type=Path)
    mode.add_argument("--sample", type=Path, help="write a new file for offline diagnosis only")
    parser.add_argument("--margin", default="0")
    parser.add_argument("--trials", type=int)
    parser.add_argument("--attempts", type=int, help="predeclared attempt cap for the heralded test")
    parser.add_argument("--heralded", action="store_true", help="use only with --sample")
    parser.add_argument("--five-t", action="store_true", help="five-T recipe for --design or --sample")
    parser.add_argument("--grid", action="store_true", help="ten-wire grid implementation of five T gates")
    parser.add_argument("--ceiling", choices=["four", "five-t"], default="four",
                        help="null uses four arbitrary local resource qubits or five standard T states")
    args = parser.parse_args()
    args.five_t = args.five_t or args.grid
    try:
        if args.sample:
            if args.heralded and args.five_t:
                parser.error("choose either --five-t or --heralded")
            if args.trials is not None or args.attempts is not None or Q(args.margin) != 0:
                parser.error("an offline sample does not take trial counts or margins")
            basis = "".join(secrets.choice("XYZ") for _ in range(3))
            code = qasm(basis, secrets.randbits(8), args.heralded, args.five_t, grid=args.grid)
            with args.sample.open("x", encoding="utf8", newline="\n") as stream:
                stream.write(f"// Offline only. Setting {basis}, coin {secrets.randbits(2)}.\n"+code)
            return
        if args.heralded:
            parser.error("use --attempts for the heralded design or records")
        if args.trials is None:
            parser.error("supply the predeclared --trials count")
        if args.records:
            if args.five_t:
                parser.error("use --attempts for a heralded log and --ceiling to choose a null")
            with args.records.open("r", encoding="utf8", newline="") as stream:
                rows = csv.reader(stream)
                if next(rows, None) != ["setting", "record", "coin"]:
                    raise ValueError("expected CSV header setting,record,coin")
                result = evaluate(rows, args.trials, args.margin, args.attempts, ceiling=args.ceiling)
        else:
            result = design(args.trials, args.margin, args.attempts, five_t=args.five_t, ceiling=args.ceiling)
    except (ValueError, OSError, ZeroDivisionError) as exc:
        parser.error(str(exc))
    print(json.dumps(result, indent=2))


if __name__ == "__main__":
    main()
