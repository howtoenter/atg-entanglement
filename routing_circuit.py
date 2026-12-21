"""Qubit implementations of the primitives in the four-laboratory routing theorem.

The local part of each circuit is unitary up to the final measurements.
For each output stabilizer we solve for a parity of the measured flags that
restores its sign. This routine verifies its own linear equations. The tests
independently evolve the emitted circuits in the computational basis.
"""
from __future__ import annotations

from collections import Counter, defaultdict, deque
from copy import copy
from functools import lru_cache

from routing import LABS, LINKS, STEPS, vector


def _link(a, b):
    return "".join(sorted((a, b)))


class _Block:
    def __init__(self, name, order):
        self.name = name
        self.order = order
        self.translate = dict(zip(LABS, order))
        self.owner = []
        self.pre = []
        self.local = []
        self.sources = []
        self.stock = []
        self.stock_controls = []
        self.out = []
        self._build()

    def pair(self, ends):
        a, b = ends
        p = len(self.owner)
        self.owner.extend((self.translate[a], self.translate[b]))
        self.pre.extend([("h", p), ("cx", p, p+1)])
        return {a: p, b: p+1}

    def extra(self, ends):
        self.stock.append(_link(*(self.translate[a] for a in ends)))
        self.stock_controls.append(len(self.owner))
        return self.pair(ends)

    def cluster(self, e, f):
        x, y = self.pair(e), self.pair(f)
        self.pre.append(("cz", x[e[0]], y[f[0]]))
        self.sources.append(LINKS.index(_link(*(self.translate[a] for a in e)))//2)
        return x, y

    def gate(self, name, a, *others):
        if a in others or any(self.owner[a] != self.owner[b] for b in others):
            raise ArithmeticError("invalid local gate")
        self.local.append((name, a, *others))

    def h(self, *args):
        for wire in args:
            self.gate("h", wire)

    def cx(self, a, b):
        self.gate("cx", a, b)

    def cz(self, a, b):
        self.gate("cz", a, b)

    def keep(self, *pairs):
        self.out.extend(tuple(pair.values()) for pair in pairs)

    def swap(self, u, v):
        centre, = set(u) & set(v)
        self.cx(u[centre], v[centre])
        self.h(u[centre])
        return {k: q for link in (u, v) for k, q in link.items() if k != centre}

    def _build(self):
        n = self.name
        if n == "drop":
            self.extra("BC")
        elif n == "unused":
            self.cluster("AB", "CD")
        elif n == "swap":
            self.keep(self.swap(self.extra("AD"), self.extra("BD")))
        elif n == "chain":
            self.keep(self.swap(self.swap(self.extra("AD"), self.extra("CD")), self.extra("BC")))
        elif n == "two_squares":
            for a, b in ("AB", "CD"):
                for c in sorted(set(LABS)-{a, b}):
                    self.keep(self.swap(self.extra(a+c), self.extra(b+c)))
        elif n in ("cross", "internal"):
            x, y = self.cluster("AB", "CD")
            if n == "internal":
                self.keep(x)
            else:
                self.h(x["B"], y["D"], y["C"])
                self.out.append((x["A"], y["C"]))
        elif n in ("move", "parallel", "double_ac", "double_ab"):
            self._move()
        elif n in ("free", "free_two"):
            self._free()
        elif n in ("triangle", "path", "bend", "replace"):
            self._two()
        elif n in ("balanced", "eight"):
            self._mediator()
        elif n in ("exchange", "exchange_plus"):
            self._exchange()
        elif n in ("weave", "weave_plus", "bridge", "bridge_plus"):
            self._weave()
        elif n == "shift":
            self._shift()
        elif n == "five":
            # Discard BC, retaining AD. Use the common reader B.
            x, y = self.cluster("BA", "CD")
            z, w = self.cluster("BD", "AC")
            t, u = self.cluster("BC", "AD")
            for a, b in ((x, w), (x, u), (z, y), (z, u), (t, y), (t, w)):
                k, = set(a) & set(b)
                self.cz(a[k], b[k])
            self.cx(x["B"], t["B"])
            self.cx(z["B"], t["B"])
            self.h(t["C"])
            self.keep(x, y, z, w, u)
        else:
            raise ValueError(f"unknown circuit template {n!r}")

    def _move(self):
        x, y = self.cluster("AB", "CD")
        if self.name == "parallel":
            # Move C's endpoint to B and retain BD.
            moved = self.swap(y, self.extra("BC"))
            self.cz(x["B"], moved["B"])
            self.keep(moved, self.swap(x, self.extra("BC")))
        else:
            moved = self.swap(y, self.extra("AD"))
            self.cz(x["A"], moved["A"])
            if self.name == "move":
                self.keep(x, moved)
            elif self.name == "double_ac":
                self.keep(moved, self.swap(x, self.extra("BC")))
            else:
                self.keep(x, self.swap(moved, self.extra("BC")))

    def _free(self):
        x, y = self.cluster("AB", "CD")
        t = self.extra("BC")
        self.cx(x["B"], t["B"])
        self.cz(t["C"], y["C"])
        self.keep(x, y)
        if self.name == "free_two":
            z, w = self.cluster("AC", "BD")
            self.cx(w["B"], t["B"])
            self.cz(t["C"], z["C"])
            self.cz(x["A"], z["A"])
            self.cz(y["D"], w["D"])
            self.keep(z, w)
        self.h(t["C"])

    def _two(self):
        x, y = self.cluster("AB", "CD")
        z, w = self.cluster("AC", "BD")
        if self.name == "path":
            self.cz(x["A"], z["A"])
            self.cz(y["D"], w["D"])
            self.cx(x["B"], w["B"])
            self.h(w["D"])
            self.keep(x, y, z)
            return
        self.cz(x["B"], w["B"])
        self.cz(y["C"], z["C"])
        if self.name == "bend":
            self.h(w["B"], z["C"])
            self.cx(x["A"], z["A"])
            self.cx(y["D"], w["D"])
            self.h(w["D"])
            self.keep(x, y)
            self.out.append((z["A"], w["D"]))
        else:
            self.cx(y["D"], w["D"])
            self.h(y["D"])
            self.keep(x, {"B": w["B"], "C": y["C"]})
            self.keep(self.swap(z, self.extra("CD")) if self.name == "replace" else z)

    def _mediator(self):
        # The Fourier pair g,h mediates the phase of minus the product
        # of two sums. Every unwanted cross term has a local reader.
        left, right = [], []
        for a, b, c, d in (["ABCD", "ACBD"] if self.name == "eight" else ["ABDC"]):
            x, y = self.cluster(a+b, c+d)
            u, v = self.cluster(a+b, c+d)
            left.extend((x, v))
            right.extend((y, u))
            self.keep(x, y, u, v)
        g, h = self.cluster("AD", "BC") if self.name == "eight" else self.cluster("AC", "BD")
        for labels, control in ((left, g), (right, h)):
            for term in labels:
                k, = set(term) & set(control)
                self.cz(term[k], control[k])
        for a in left:
            for b in right:
                sites = sorted(set(a) & set(b))
                if sites:
                    k = sites[0]
                    self.cz(a[k], b[k])
        self.h(*g.values(), *h.values())

    def _exchange(self):
        x, y = self.cluster("AB", "CD")
        t, u = self.extra("AD"), self.extra("BC")
        self.cz(x["A"], t["A"])
        self.cz(x["B"], u["B"])
        self.cx(y["C"], u["C"])
        self.cx(y["D"], t["D"])
        if self.name == "exchange_plus":
            p, q = self.cluster("AB", "CD")
            self.cz(x["B"], p["B"])
            self.cz(y["D"], q["D"])
            self.cx(p["A"], t["A"])
            self.cx(p["B"], u["B"])
            self.cz(q["C"], u["C"])
            self.cz(q["D"], t["D"])
            self.keep(p, q)
        self.h(*x.values(), *y.values())
        self.out.extend([(t["A"], u["C"]), (u["B"], t["D"])])

    def _weave(self):
        # In the short weave, interchange C and D throughout.
        a, b, c, d = "ABDC" if self.name == "weave" else "ABCD"
        x, y = self.cluster(a+b, c+d)
        p, q = self.cluster(a+b, c+d)
        if self.name.endswith("_plus"):
            z, w = self.cluster(a+c, b+d)
            self.keep(z)
        else:
            z, w = None, self.extra(b+d)
        self.cz(w[b], p[b])
        self.cz(w[d], y[d])
        if self.name.startswith("bridge"):
            t, u = self.extra(a+d), self.extra(b+c)
            self.cx(x[b], u[b])
            self.cx(w[b], u[b])
            self.cx(q[d], t[d])
            self.cx(w[d], t[d])
            self.h(w[b], w[d])
            # Charge p*t and y*u on the old letters. After the additions
            # these phases would each require two controlled signs.
            self.cz(p[a], t[a])
            self.cz(y[c], u[c])
            self.cx(x[a], t[a])
            self.cx(q[c], u[c])
            ka, kc, left, right = t[a], u[c], x[a], q[c]
            self.keep(x, y, p, q)
        else:
            self.cx(x[b], w[b])
            self.cx(q[d], w[d])
            self.h(x[b], p[b], y[d], q[d], p[a], y[c])
            self.cx(p[a], x[a])
            self.cx(y[c], q[c])
            ka, kc, left, right = x[a], q[c], p[a], y[c]
            self.out.extend([(w[b], y[c]), (w[d], p[a])])
        if z is not None:
            self.cz(z[a], ka)
            self.cz(z[a], left)
            self.cz(z[c], right)
        self.out.append((ka, kc))

    def _shift(self):
        x, y = self.cluster("AB", "CD")
        p, q = self.cluster("AB", "CD")
        z, w = self.cluster("AC", "BD")
        self.cz(y["D"], w["D"])
        self.cx(z["C"], y["C"])
        self.cx(w["D"], q["D"])
        self.h(z["C"], w["D"])
        self.cz(x["A"], z["A"])
        self.cz(p["B"], w["B"])
        self.keep(x, p)
        self.out.extend([(z["A"], y["D"]), (w["B"], q["C"])])

    def finish(self):
        delta = vector((self.name, self.order))
        expected = Counter({e: t for e, t in zip(LINKS, delta[3:]) if t > 0})
        consumed = Counter({e: -t for e, t in zip(LINKS, delta[3:]) if t < 0})
        if Counter(self.sources) != Counter({i: t for i, t in enumerate(delta[:3]) if t}):
            raise ArithmeticError("incorrect cluster input")
        if Counter(self.stock) != consumed:
            raise ArithmeticError("incorrect Bell input")
        pairs = Counter(_link(self.owner[a], self.owner[b]) for a, b in self.out)
        used = {q for pair in self.out for q in pair}
        if pairs != expected or len(used) != 2*len(self.out):
            raise ArithmeticError("incorrect output assignment")
        self.flags = sorted(set(range(len(self.owner)))-used)
        self.frames = self._frames()
        return self

    def _frames(self):
        # Write a real Pauli word as (-1)^sign X^x Z^z and pull back
        # through the unitary circuit. On |0...0> a positive Z word is fixed.
        def pull(x, z):
            sign = 0
            for name, i, *rest in reversed(self.pre+self.local):
                a, b = (x >> i) & 1, (z >> i) & 1
                if name == "h":
                    sign ^= a & b
                    x ^= (a ^ b) << i
                    z ^= (a ^ b) << i
                elif name == "cx":
                    j, = rest
                    x ^= a << j
                    z ^= ((z >> j) & 1) << i
                elif name == "cz":
                    j, = rest
                    c = (x >> j) & 1
                    sign ^= a & c
                    z ^= (a << j) | (c << i)
                else:
                    raise ArithmeticError(name)
            return x, sign

        rows = {}
        for j, q in enumerate(self.flags):
            x, _ = pull(0, 1 << q)
            mask = 1 << j
            while x:
                key = x.bit_length()
                if key not in rows:
                    rows[key] = (x, mask)
                    break
                x ^= rows[key][0]
                mask ^= rows[key][1]
        frames = []
        for a, b in self.out:
            v = (1 << a) | (1 << b)
            for op, x, z in (("x", 0, v), ("z", v, 0)):
                syndrome, _ = pull(x, z)
                mask = 0
                while syndrome:
                    pivot = rows.get(syndrome.bit_length())
                    if pivot is None:
                        raise ArithmeticError(f"{self.name}: no parity to restore {op} on {a},{b}")
                    syndrome ^= pivot[0]
                    mask ^= pivot[1]
                flag_z = sum(1 << q for j, q in enumerate(self.flags) if (mask >> j) & 1)
                rest, sign = pull(x, z | flag_z)
                if rest:
                    raise ArithmeticError("invalid Pauli relation")
                if sign:
                    frames.append((op, a, -1))
                frames.extend((op, a, j) for j in range(len(self.flags)) if (mask >> j) & 1)
        return frames


@lru_cache(maxsize=320)
def block(name, order="ABCD"):
    if name not in STEPS or name == "square":
        raise ValueError("no circuit for the formal square vector")
    return _Block(name, order).finish()


def _lift(base, take):
    """Use existing labels in place of the requested Bell sources.

    Measure the extra readers in X at the end. Re-solving the Pauli
    equations absorbs the new signs into the one common broadcast.
    No changes are made to cached templates.
    """
    new = [(control, lab) for link, control in zip(base.stock, base.stock_controls)
           for lab in take(link)]
    if not new:
        return base
    piece = copy(base)
    piece.owner, piece.pre, piece.local = list(base.owner), list(base.pre), list(base.local)
    for control, lab in new:
        q = len(piece.owner)
        piece.owner.append(lab)
        piece.pre.append(("cx", control, q))
        piece.h(q)
    return piece.finish()


def period_circuit(result):
    """Export the entire period in routing_rates.solve, including all zeros."""
    pool = Counter(result["initial_bells"])
    for item in result["ghz_to_bell"]:
        pool[item["to"]] += item["count"]
    s = dict(result, status="feasible", batches=1, stock=pool, target=result["perfect_pairs"])
    return circuit(s, assignments=result["ghz_to_bell"], padding=result["pad_with_product_zeros"],
                   period=result["period"])


def circuit(schedule, *, assignments=(), padding=None, period=None):
    """Return a complete OpenQASM 3 program, including resource preparation."""
    if schedule["status"] not in ("feasible", "two_batches"):
        raise ValueError("no feasible schedule")
    # All source preparation precedes all local processing, even if
    # independent primitives occur successively in the integer plan.
    clusters = Counter()
    stock = Counter()
    wanted = Counter()
    count = Counter()
    prep, local, meas, corr, header = [], [], [], [], []
    flag_count = 0
    labels = defaultdict(deque)
    for item in assignments:
        group, link = item["from"], item["to"]
        if not set(link) < set(group) <= set(LABS) or item["count"] < 1:
            raise ValueError("invalid GHZ assignment")
        labels[link].append([group, item["count"]])

    def take(link):
        if not labels[link]:
            return ()
        group, _ = labels[link][0]
        labels[link][0][1] -= 1
        if not labels[link][0][1]:
            labels[link].popleft()
        return sorted(set(group)-set(link))

    def wire(site):
        key = f"{site.lower()}[{count[site]}]"
        count[site] += 1
        return key

    for link, copies in schedule["untouched"].items():
        for _ in range(copies):
            a, b = map(wire, link)
            header.append(f"// Bell {link} {a} {b}")
            prep.extend([f"h {a};", f"cx {a}, {b};"])
            for lab in take(link):
                z = wire(lab)
                prep.append(f"cx {a}, {z};")
                local.append(f"h {z};")
                meas.append(f"flag[{flag_count}] = measure {z};")
                corr.append(f"if (flag[{flag_count}]) {{ z {a}; }}")
                flag_count += 1
            stock[link] += 1
            wanted[link] += 1
    for row in schedule["schedule"]:
        name, order = row["template"], row["ABCD_to"]
        base = block(name, order)
        for _ in range(row["repeat"]):
            piece = _lift(base, take)
            ws = [wire(v) for v in piece.owner]
            clusters.update(piece.sources)
            stock.update(piece.stock)
            for i, j in piece.out:
                link = _link(piece.owner[i], piece.owner[j])
                wanted[link] += 1
                a, b = (i, j) if piece.owner[i] < piece.owner[j] else (j, i)
                header.append(f"// Bell {link} {ws[a]} {ws[b]}")
            for ops, target in ((piece.pre, prep), (piece.local, local)):
                target.append(f"// {name} ABCD -> {order}")
                for gate, *ij in ops:
                    target.append(gate+" "+", ".join(ws[i] for i in ij)+";")
            for j, q in enumerate(piece.flags):
                meas.append(f"flag[{flag_count+j}] = measure {ws[q]};")
            for op, i, j in piece.frames:
                gate = f"{op} {ws[i]};"
                corr.append(gate if j < 0 else f"if (flag[{flag_count+j}]) {{ {gate} }}")
            flag_count += len(piece.flags)

    if any(labels.values()):
        raise ArithmeticError("unspent GHZ assignment")
    for link, copies in (padding or {}).items():
        for _ in range(copies):
            a, b = map(wire, link)
            header.append(f"// Product {link} {a} {b}")
    from routing import SPLITS
    k = schedule["batches"]
    if (any(clusters[i] != k*schedule["clusters"].get(s, 0) for i, s in enumerate(SPLITS))
            or any(stock[e] != k*schedule["stock"].get(e, 0) or
                   wanted[e] != k*schedule["target"].get(e, 0) for e in LINKS)):
        raise ArithmeticError("circuit and requested resources differ")
    if not count:
        raise ValueError("empty resources have no circuit")
    lines = ["OPENQASM 3.0;", 'include "stdgates.inc";', "",
             f"// Number of input and output batches: {period or k}",
             "// Expected output pairs, in the logical frame after all corrections.",
             *header, ""]
    if padding:
        lines.append("// Each product entry denotes two fresh local zeros, each pair costing a factor 1/2 in fidelity.")
    sites = [a for a in LABS if count[a]]
    lines.extend(f"qubit[{count[a]}] {a.lower()};" for a in sites)
    if flag_count:
        lines.append(f"bit[{flag_count}] flag;")
    resource_note = "// Sources, prior Bell stock and GHZ states" if assignments else "// Sources and prior Bell stock"
    lines.extend(["", resource_note, *prep,
                  "barrier "+", ".join(a.lower() for a in sites)+";",
                  "", "// Only local quantum gates from here on", *local])
    if meas:
        lines.extend(["", "// Local measurements", *meas])
    if corr:
        lines.extend(["", "// Broadcast all flags once, then update local frames", *corr])
    return "\n".join(lines)+"\n"
