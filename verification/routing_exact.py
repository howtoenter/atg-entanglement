"""Independent sparse integer evolution of the exported OpenQASM 3 subset."""
from __future__ import annotations

from collections import Counter, defaultdict
from pathlib import Path
from random import Random
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT), str(ROOT/'verification')]
from routing import LABS, LINKS, STEPS, plan
from routing_circuit import circuit, period_circuit
from routing_rates import GROUPS, solve
from routing_cone import ZERO, feasible, orbit, permute, require


def evolve(state, op, i, j=None):
    if op == "x":
        return {index ^ (1 << i): a for index, a in state.items()}
    if op == "z":
        return {k: -a if (k >> i) & 1 else a for k, a in state.items()}
    if op == "cx":
        return {k ^ (((k >> i) & 1) << j): a for k, a in state.items()}
    if op == "cz":
        return {k: -a if (k >> i) & (k >> j) & 1 else a for k, a in state.items()}
    require(op == "h", "supported gate")
    new = defaultdict(int)
    mask = 1 << i
    for k, a in state.items():
        new[k & ~mask] += a
        new[k | mask] += -a if k & mask else a
    return {k: a for k, a in new.items() if a}


def link(a, b):
    return "".join(sorted((a[0].upper(), b[0].upper())))


def verify_text(text, v, retained=(), shared=None, zeros=None):
    state = {0: 1}
    ids, flags, updates = {}, {}, []
    outputs, partners, products, readers = [], {}, [], {}
    sources, stock = Counter(), Counter()
    active, coupled = set(), set()
    local, flag_size, h_count = False, 0, 0
    for row in text.splitlines():
        if row.startswith(("// Bell ", "// Product ")):
            _, _, label, a, b = row.split()
            require(link(a, b) == label and label in LINKS, "output declaration")
            (outputs if row.startswith("// Bell ") else products).append((a, b))
            continue
        if row.startswith(("//", "OPENQASM", "include ")) or not row:
            continue
        decl = re.fullmatch(r"(qubit|bit)\[(\d+)\] (\w+);", row)
        if decl:
            kind, m, name = decl.groups()
            if kind == "qubit":
                require(name in ("a", "b", "c", "d"), "laboratory")
                for t in range(int(m)):
                    ids[f"{name}[{t}]"] = len(ids)
            else:
                require(name == "flag" and not flag_size, "flag register")
                flag_size = int(m)
            continue
        if row.startswith("barrier "):
            fresh = {q for pair in products for q in pair}
            require(not local and set(partners).isdisjoint(fresh) and
                    set(partners) | fresh == set(ids), "one partition boundary")
            got = Counter()
            for a, group in readers.items():
                if len(group) > 2:
                    require(not set(group) & coupled, "no coupling to a shared label")
                    labs = "".join(sorted(q[0].upper() for q in group))
                    require(labs in GROUPS, "one reader per laboratory")
                    got[labs] += 1
                    stock[link(a, partners[a])] -= 1
            require(got == Counter(shared or {}), "GHZ resource count")
            require(Counter(link(a, b) for a, b in products) == Counter(zeros or {}), "zero counts")
            require(len(active) == 0, "every prepared superposition has a copy")
            local = True
            continue
        measure = re.fullmatch(r"flag\[(\d+)\] = measure (\S+);", row)
        if measure:
            require(local and not updates, "measure after local circuit")
            j, name = measure.groups()
            require(int(j) == len(flags), "measurement order")
            flags[int(j)] = ids[name]
            continue
        cond = re.fullmatch(r"if \(flag\[(\d+)\]\) \{ ([xz]) (\S+); \}", row)
        if cond:
            j, op, name = cond.groups()
            require(int(j) in flags, "valid control")
            updates.append((int(j), op, ids[name]))
            continue
        gate = re.fullmatch(r"(cx|cz|x|z|h) (\w\[\d+\])(?:, (\w\[\d+\]))?;", row)
        require(gate, row)
        op, a, b = gate.groups()
        require((b is not None) == (op in ("cx", "cz")), "arity")
        i, j = ids[a], None if b is None else ids[b]
        if flags:
            require(op in ("x", "z"), "Pauli updates only")
            updates.append((-1, op, i))
            continue
        if local:
            require(b is None or (i != j and a[0] == b[0]), "no nonlocal gate after distribution")
        elif op == "h":
            require(a not in partners and a not in active, "fresh source")
            active.add(a)
        elif op == "cx":
            require((a in active or a in readers) and b not in active and b not in partners
                    and link(a, b) in LINKS, "source pair or GHZ extension")
            if a in active:
                partners[a], partners[b] = b, a
                active.remove(a)
                stock[link(a, b)] += 1
                readers[a] = [a, b]
            else:
                partners[b] = a
                readers[a].append(b)
        else:
            require(op == "cz" and a in partners and b in partners, "cluster coupling")
            e, f = link(a, partners[a]), link(b, partners[b])
            require(LINKS.index(e) ^ 1 == LINKS.index(f), "complementary edges")
            require(all(q not in coupled for q in (a, b, partners[a], partners[b])),
                    "one coupling per cluster label")
            coupled.update((a, b, partners[a], partners[b]))
            stock[e] -= 1
            stock[f] -= 1
            sources[LINKS.index(e)//2] += 1
        state = evolve(state, op, i, j)
        h_count += int(op == "h")
    require(local and flag_size == len(flags), "flag count")
    require(tuple(sources[i] for i in range(3)) == tuple(v[:3]), "source counts")
    extra = Counter(retained)
    pairs = Counter(link(a, b) for a, b in outputs)
    for e, t in zip(LINKS, v[3:]):
        require(stock[e] == max(0, -t)+extra[e] and pairs[e] == max(0, t)+extra[e],
                "initial and final Bell stock")
    require(sorted([ids[w] for pair in outputs+products for w in pair]+list(flags.values()))
            == list(range(len(ids))), "no missing or reused output")
    require(all(q not in flags.values() for j, op, q in updates), "update on data")
    require(sum(a*a for a in state.values()) == 1 << h_count, "normalization")
    grouped = defaultdict(dict)
    for k, a in state.items():
        bits = sum(((k >> q) & 1) << t for t, q in flags.items())
        grouped[bits][k] = a
    for bits, branch in grouped.items():
        for j, op, wire in updates:
            if j < 0 or (bits >> j) & 1:
                branch = evolve(branch, op, wire)
        mask = sum(1 << ids[x] for pair in products for x in pair)
        require(all(k & mask == 0 for k in branch), "product padding is zero")
        require(len(branch) == 1 << len(outputs), "complete support")
        require(len(set(branch.values())) == 1, "equal signed amplitudes")
        for a, b in outputs:
            i, j = ids[a], ids[b]
            require(all(((k >> i) ^ (k >> j)) & 1 == 0 for k in branch), "Bell equality")
    return len(grouped), len(ids), len(state)


def request(v, extra=(0,)*6):
    return plan(v[:3], [max(t, 0)+a for t, a in zip(v[3:], extra)],
                [max(-t, 0)+a for t, a in zip(v[3:], extra)])


def audit(v):
    s = request(v)
    if not feasible(v):
        require(s["status"] == "impossible" and s["violations"], "detect infeasibility")
        return 0
    batches = s["batches"]
    require(batches == 1 or (not any(v[:3]) and batches == 2), "one batch when a cluster is present")
    expected = tuple(batches*t for t in v)
    net = [0]*9
    for step in s["schedule"]:
        key, order = step["template"], step["ABCD_to"]
        u = permute(STEPS[key], tuple(order.index(a) for a in LABS))
        require(key != "square" and min(a*b for a, b in zip(u, expected)) >= 0, "signs")
        require(all(a == 0 for a, b in zip(u, expected) if b == 0), "no borrowed link")
        for i, a in enumerate(u):
            net[i] += step["repeat"]*a
    require(tuple(net) == expected, "schedule cost and output")
    return batches


def period_examples():
    # A pure product fallback, GHZ3 and GHZ4, a fractional exponent,
    # a three-period example, and a Bell square that needs two copies.
    return [
        ((0, 0, 0), (1, 1, 0, 0, 0, 0), (0,)*6, (0,)*5),
        ((0, 0, 0), (1, 1, 0, 0, 0, 0), (0,)*6, (1, 0, 1, 0, 0)),
        ((1, 0, 0), (1, 1, 0, 0, 0, 0), (0,)*6, (0, 0, 0, 0, 1)),
        ((1, 0, 0), (1, 1, 0, 0, 0, 1), (0,)*6, (0, 0, 0, 0, 1)),
        ((0, 0, 0), (1, 1, 0, 0, 0, 0), (0, 0, 1, 0, 0, 1), (0, 1, 0, 0, 0)),
        ((0, 0, 0), (1, 1, 0, 0, 0, 0), (0, 0, 1, 1, 1, 1), (0,)*5),
    ]


def verify_periods(full):
    count, records = 0, 0
    for n, y, b, g in period_examples():
        result = solve(n, y, b, g)
        k = result["period"]
        kept = [result["perfect_pairs"].get(e, 0) for e in LINKS]
        zeros = {e: k*t-p for e, t, p in zip(LINKS, y, kept) if k*t != p}
        v = tuple(k*t for t in n)+tuple(p-k*t for p, t in zip(kept, b))
        common = {e: min(p, k*t) for e, p, t in zip(LINKS, kept, b)}
        shared = {h: k*t for h, t in zip(GROUPS, g)}
        branches, _, _ = verify_text(period_circuit(result), v, common, shared, zeros)
        records += branches
        count += 1
    # Test every way of lifting one occupied input edge in each canonical
    # template. This includes both partial labels and four-party labels.
    for template, u in STEPS.items():
        if template == "square":
            continue
        for i, link_name in enumerate(LINKS):
            if u[3+i] >= 0:
                continue
            for group in GROUPS if full else ("ABCD",):
                if not set(link_name) <= set(group):
                    continue
                s = request(u)
                text = circuit(s, assignments=[{"from": group, "to": link_name, "count": 1}])
                v = list(u)
                v[3+i] += 1
                branches, _, _ = verify_text(text, v, shared={group: 1})
                records += branches
                count += 1
                require(circuit(s) == circuit(request(u)), "stable template")
    return count, records


def verify_routing(full):
    count, total, max_wires, words, canonical = 0, 0, 0, 0, 0
    lib = []
    for key, v in STEPS.items():
        if key == "square":
            continue
        cases = sorted(orbit(v)) if full else [v]
        for u in cases:
            s = request(u if key != "two_squares" else tuple(a//2 for a in u))
            require(len(s["schedule"]) == 1 and s["schedule"][0]["template"] == key,
                    ("primitive", key))
            text = circuit(s)
            branches, wires, support = verify_text(text, u)
            count += 1
            total += branches
            words += support
            max_wires = max(max_wires, wires)
            if u == v:
                canonical += branches
            if key == "eight" and u == v:
                require((branches, wires, support) == (16, 20, 4096), "five-source block")
                require(text == (ROOT/"circuits"/"eight_pairs.qasm").read_text(encoding="utf8"),
                        "exported circuit")
        lib.extend(sorted(orbit(v)))
    require(canonical == 524 and max_wires == 20, "representative coverage")
    # A composed schedule, including a leftover odd square and an untouched pair.
    v = (1, 0, 0, 2, 1, -1, -1, -1, -1)
    verify_text(circuit(request(v, (1, 0, 0, 0, 0, 0))), v, ["AB"])
    verify_text(circuit(request(ZERO, (1, 0, 0, 0, 0, 0))), ZERO, ["AB"])
    require(audit((1, 1, 1, 2, 1, 1, 1, 0, 0)) == 0, "infeasible concentration")
    require(audit((1, 1, 1, 1, 1, 1, 1, 0, 1)) == 1, "five different links")
    require(audit(STEPS["square"]) == 2, "Bell-only fallback")
    rng = Random(457)
    trials = 320 if full else 20
    for _ in range(trials):
        # Nontrivial mixtures can use a link produced by another block.
        # The generated schedule must eliminate that dependence.
        samples = [rng.choice(lib) for _ in range(rng.randrange(1, 10))]
        weights = [rng.randrange(1, 10**36) for _ in samples]
        good = tuple(sum(a*t for a, t in zip(col, weights)) for col in zip(*samples))
        require(audit(good) > 0, "large feasible instance")
        n = tuple(rng.randrange(0, 8) for _ in range(3))
        audit(n+tuple(rng.randrange(-4, 13) for _ in range(6)))
    lifts, records = verify_periods(full)
    return {"GHZ_and_padding_circuits": lifts, "lifted_records": records,
            "circuit_types": count, "positive_records": total, "canonical_records": canonical,
            "support_words": words, "max_qubits": max_wires, "large_plans": trials}


if __name__ == "__main__":
    print(verify_routing(True))
