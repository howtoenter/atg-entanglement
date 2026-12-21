"""Vector figures for the notes. All curves and labels are generated locally."""
from __future__ import annotations

from math import cos, sin, pi, sqrt, log2
from pathlib import Path
from xml.sax.saxutils import escape

OUT = Path(__file__).resolve().parent/"figures"
INK = "#17333d"
GREEN = "#006961"
PALE = "#d9eee9"
RUST = "#a44929"
LIGHT = "#e6ecec"
GREY = "#51636c"
WHITE = "#ffffff"


class Plot:
    def __init__(self, w, h, title):
        self.data = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" '
                     f'width="{w}" height="{h}" role="img"><title>{escape(title)}</title>',
                     f'<rect width="{w}" height="{h}" fill="{WHITE}"/>']

    def line(self, x1, y1, x2, y2, color=INK, width=1.5, dash=""):
        extra = f' stroke-dasharray="{dash}"' if dash else ""
        self.data.append(f'<line x1="{x1:.3f}" y1="{y1:.3f}" x2="{x2:.3f}" y2="{y2:.3f}" '
                         f'stroke="{color}" stroke-width="{width}"{extra}/>')

    def text(self, x, y, value, size=20, color=INK, anchor="middle", weight=400):
        self.data.append(f'<text x="{x:.2f}" y="{y:.2f}" fill="{color}" font-family="Libertinus Serif, Georgia, serif" '
                         f'font-size="{size}" font-weight="{weight}" text-anchor="{anchor}">{escape(value)}</text>')

    def poly(self, points, color=GREEN, width=2, fill="none", closed=False):
        kind = "polygon" if closed else "polyline"
        coords = " ".join(f"{x:.3f},{y:.3f}" for x, y in points)
        self.data.append(f'<{kind} fill="{fill}" stroke="{color}" stroke-width="{width}" '
                         f'stroke-linejoin="round" points="{coords}"/>')

    def disk(self, x, y, r=6, fill=GREEN, color=WHITE):
        self.data.append(f'<circle cx="{x:.3f}" cy="{y:.3f}" r="{r}" stroke="{color}" stroke-width="2" fill="{fill}"/>')

    def save(self, name):
        OUT.mkdir(exist_ok=True)
        (OUT/(name+".svg")).write_text("\n".join(self.data+["</svg>", ""]), encoding="utf8", newline="\n")


def regions():
    p = Plot(900, 350, "Exact rate region at gamma = 0.4 for three communication regimes")
    for i, (a, b, title) in enumerate(((1, 1, "Unrestricted"), (.4, 1, "Only first to second"),
                                       (.4, .4, "No crossing messages"))):
        left = 50+300*i
        bottom = 254

        def xy(u, v):
            return left+207*u, bottom-207*v

        def label(u, v, t):
            p.text(*xy(u, v), t, size=19, color=GREY)

        p.text(left+103, 25, title, size=23, weight=700)
        z = [(0, 0), (a, 0), (a, min(b, 1.4-a)), (min(a, 1.4-b), b), (0, b)]
        p.poly([xy(u, v) for u, v in z], color="none", fill=PALE, closed=True)
        for g in (.4, 1):
            p.line(*xy(0, g), *xy(1, g), GREY, 1.2, "4 4")
            p.line(*xy(g, 0), *xy(g, 1), GREY, 1.2, "4 4")
            label(g, -.11, str(g))
            label(-.1, g-.028, str(g))
        p.line(*xy(0, 0), *xy(1.05, 0), INK, 2)
        p.line(*xy(0, 0), *xy(0, 1.05), INK, 2)
        p.poly([xy(u, v) for u, v in z[1:]], GREEN, 4)
        label(-.055, -.09, "0")
        p.text(*xy(1.09, -.045), "a", size=22)
        p.text(*xy(-.075, 1.03), "b", size=22)
        p.disk(*xy(.8, .6), 7.5, fill=RUST)
        p.text(left+103, 314, ("a + b ≤ 1.4", "a ≤ 0.4", "a, b ≤ 0.4")[i], size=22, color=GREEN)
    p.save("communication")


def separation():
    p = Plot(900, 257, "Equal cut spectra and unequal deterministic fidelity exponents")
    scale = 36

    def xy(n, v):
        return 75+scale*n, 204-10*v
    for k in range(0, 17, 4):
        p.line(*xy(0, k), *xy(16, k), LIGHT, 1.7)
        p.text(57, xy(0, k)[1]+6, str(k), size=19, color=GREY, anchor="end")
        p.text(xy(k, 0)[0], 229, str(k), size=19, color=GREY)
    p.line(*xy(0, 16), *xy(0, 0))
    p.line(*xy(0, 0), *xy(16, 0))
    p.text(13, 24, "Fidelity loss  −log₂ F", 22, INK, "start", 700)
    p.text(675, 226, "Copies  n", 22, INK, "start")
    for value, color, name in ((5/9, RUST, "signs"), ((3+2*sqrt(2))/9, GREEN, "phases")):
        exponent = -log2(value)
        p.line(*xy(0, 0), *xy(16, 16*exponent), color, 4)
        for n in range(4, 17, 4):
            p.disk(*xy(n, n*exponent), 6.5, fill=color)
        p.text(671, xy(16, 16*exponent)[1]+6, f"{exponent:.4f} n   ({name})", 22, color, "start", 700)
    p.save("fidelity")


def pentagon():
    p = Plot(900, 151, "The five maximal matchings of the cycle")
    for i in range(5):
        x = 90+i*180
        a = [(x+67*sin(2*pi*j/5), 82-67*cos(2*pi*j/5)) for j in range(5)]
        for j, z in enumerate(a):
            used = j in (i, (i+2) % 5)
            p.line(*z, *a[(j+1) % 5], GREEN if used else "#cad7d9", 8 if used else 2.5)
        for j, z in enumerate(a):
            p.disk(*z, 7, fill=RUST if j == (i-1) % 5 else GREEN)
    p.save("matchings")


def routes():
    p = Plot(900, 380, "Two-route feasible region in bits for local dimensions four and two")
    def xy(a, b):
        return 46+85*a, 332-85*b

    curve = [(0, 3)] + [(i/100, sqrt(10-(i/100)**2)) for i in range(100, 301)] + [(3, 0)]
    pts = [xy(*z) for z in curve]
    p.poly(pts+[xy(3.6, 0), xy(3.6, 3.6), xy(0, 3.6)], color="none", fill=PALE, closed=True)
    for i in range(1, 4):
        p.line(*xy(0, i), *xy(3.6, i), GREY, 1, "5 5")
        p.line(*xy(i, 0), *xy(i, 3.6), GREY, 1, "5 5")
        p.text(xy(i, 0)[0], 359, str(i), 20)
        p.text(26, xy(0, i)[1]+6, str(i), 20)
    p.line(*xy(0, 0), *xy(3.6, 0), INK, 2)
    p.line(*xy(0, 0), *xy(0, 3.6), INK, 2)
    p.poly(pts, GREEN, 4)
    p.line(*xy(0, 0), *xy(3.6, 3.6), GREY, 1.8, "5 5")
    p.text(371, 338, "r₊", 23)
    p.text(24, 25, "r₋", 23)
    p.disk(*xy(2, 2), 7.5, fill=RUST)
    p.disk(*xy(sqrt(5), sqrt(5)), 7.5, fill=GREEN)
    p.text(437, 67, "Equal budgets", 28, INK, "start", 700)
    p.text(437, 107, "The boundary is at √5 bits per route.", 23, GREY, "start")
    p.disk(446, 159, 7.5, fill=GREEN)
    p.text(468, 166, "Exact outputs are attainable in green.", 22, GREEN, "start")
    p.disk(446, 203, 7.5, fill=RUST)
    p.text(468, 210, "At (2, 2) the fidelity decays exponentially.", 22, RUST, "start")
    p.text(437, 279, "A single route", 28, INK, "start", 700)
    p.text(437, 319, "Either axis reaches feasibility at 3 bits.", 23, GREY, "start")
    p.save("routes")


def cycle_match():
    p = Plot(900, 276, "How a shared control is returned and refilled")
    # Fixed coordinates make the schematic identical on all platforms.
    for x1, x2, y, desc, color in (
        (30, 330, 59, "Coupled pairs", INK), (30, 330, 144, "Common label", GREEN),
        (551, 858, 59, "Independent pairs", INK), (551, 858, 144, "Returned label", GREEN)):
        p.line(x1, y, x2, y, color, 2.4)
        p.poly([(x2-10, y-5), (x2, y), (x2-10, y+5)], color, 2)
        p.text((x1+x2)/2, y-12, desc, 24, color, weight=700)
    p.poly([(337, 26), (544, 26), (544, 178), (337, 178)], GREEN, 1.8, PALE, True)
    p.text(441, 93, "Local maps", 27, GREEN, weight=700)
    p.text(441, 127, "one block", 21, GREY)
    p.poly([(858, 152), (858, 233), (32, 233), (32, 152)], GREY, 2)
    p.poly([(26, 165), (32, 152), (38, 165)], GREY, 2)
    p.text(444, 220, "Add one fresh label, then trim to the required size", 23, INK)
    p.save("control")


def packing():
    p = Plot(1020, 260, "Three cluster assignments on A, B, C, D yield five Bell pairs")
    matchings = (("AB", "CD"), ("AC", "BD"), ("AD", "BC"))
    positions = dict(A=(0, 0), B=(119, 0), C=(0, 103), D=(119, 103))
    for i, (left, title) in enumerate(zip((30, 255, 480, 827),
                                          ("AB | CD", "AC | BD", "AD | BC", "Five pairs"))):
        def pt(c):
            x, y = positions[c]
            return left+x, 78+y
        p.text(left+59.5, 32, title, 25, INK if i < 3 else GREEN, weight=700)
        if i < 3:
            for j, pair in enumerate(matchings[i]):
                p.line(*pt(pair[0]), *pt(pair[1]), (GREEN, RUST)[j], 4.2)
        else:
            for a, b in ("AB", "AC", "CD", "BD", "BC"):
                p.line(*pt(a), *pt(b), GREEN, 4.2)
        for c in "ABCD":
            x, y = pt(c)
            p.disk(x, y, 15, INK)
            p.text(x, y+6.5, c, 19, WHITE, weight=700)
        p.text(left+59.5, 236, "Coupled" if i < 3 else "Independent", 23, GREY)
        if i in (0, 1):
            p.text(left+172, 140, "+", 36, GREY)
    p.line(652, 129, 772, 129, GREEN, 3)
    p.poly(((758, 118), (772, 129), (758, 140)), GREEN, 3)
    p.text(712, 107, "LOCC", 22, GREEN, weight=700)
    p.text(712, 163, "P = 1", 22, GREEN)
    p.save("packing")

    p = Plot(900, 286, "Five groups distil fifteen Bell pairs from counts 5, 3, 2")
    for i, (k, name) in enumerate(zip((5, 3, 2), ("AB | CD", "AC | BD", "AD | BC"))):
        y = 33+60*i
        p.text(122, y+8, name, 22, INK, "end", 700)
        for r in range(5):
            x = 207+143*r
            fill = PALE if r < k else "#f2f4f4"
            p.poly(((x-58,y-22),(x+58,y-22),(x+58,y+22),(x-58,y+22)), "none", 0, fill, True)
            if r < k:
                text = " + ".join((matchings[i][1],) if r >= (3, 2, 0)[i] else matchings[i])
                p.text(x, y+7, text, 21, GREEN, weight=700)
    p.line(11, 191, 870, 191, GREY, 1.2)
    p.text(122, 223, "Yield", 23, INK, "end", 700)
    for i, value in enumerate((5, 5, 3, 1, 1)):
        p.text(207+143*i, 223, str(value), 24, RUST, weight=700)
        p.text(207+143*i, 261, "Group "+str(i+1), 19, GREY)
    p.save("schedule")


def test_curve():
    from fractions import Fraction
    import sys

    sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
    from witness import pass_rate
    p = Plot(900, 370, "Three-setting model and two limits on coherent processing")
    p.text(77, 31, "All five pairs pass", 23, INK, "start", 700)

    def xy(x, y):
        return 80+226*x, 300-425*(y-.42)

    for v in (.5, 2/3, .8, 1):
        y = xy(0, v)[1]
        solid = v in (.5, 2/3)
        p.line(80, y, 758, y, RUST if solid else LIGHT, 1.6, "5 5" if solid else "")
        p.text(66, y+6, "2/3" if v == 2/3 else f"{v:.1f}", 19, GREY, "end")
    for u in range(4):
        x = xy(u, 0)[0]
        p.line(x, 52, x, 300, LIGHT, 1)
        p.text(x, 326, str(u)+"%", 20, GREY)
    p.poly([xy(.05*i, float(pass_rate(Fraction(i, 2000), "three"))) for i in range(61)], GREEN, 4)
    p.poly([(80, 52), (80, 300), (758, 300)], INK, 1.5)
    p.text(420, 359, "Error probability per location", 22, INK)
    pt = xy(1, float(pass_rate(Fraction(1, 100), "three")))
    p.disk(*pt, 7.6, fill=GREEN)
    p.text(pt[0]+15, pt[1]-10, "76.40%", 20, GREEN, "start", 700)
    for x, v, lab, tag in ((1.5149, 2/3, "1.51%", "2 labs"), (2.6243, .5, "2.62%", "1 lab")):
        x, y = xy(x, v)
        p.disk(x, y, 7, fill=RUST)
        p.text(x+13, y-9, lab, 19, RUST, "start")
        p.text(787, y+6, tag, 20, RUST, "start")
    p.save("test")


def eight_links():
    p = Plot(1030, 232, "Five differently assigned clusters and eight independent output links")
    panels = ((89, "2 × P", "AB CD"), (317, "2 × Q", "AC BD"),
              (545, "1 × R", "AD BC"), (906, "8 Bell pairs", "AB CD AC BD"))
    for i, (x, label, edges) in enumerate(panels):
        p.text(x, 29, label, 27, INK if i != 2 else RUST, weight=700)
        sites = dict(zip("ABCD", ((x-61, 78), (x+61, 78), (x-61, 199), (x+61, 199))))
        for a, b in ("AB", "BD", "CD", "AC"):
            p.line(*sites[a], *sites[b], LIGHT, 2.4)
        for edge in edges.split():
            (u, v), (z, t) = (sites[q] for q in edge)
            if i < 3:
                p.line(u, v, z, t, RUST if i == 2 else GREEN, 5)
            else:
                for offset in (-5, 5):
                    dx, dy = (offset, 0) if u == z else (0, offset)
                    p.line(u+dx, v+dy, z+dx, t+dy, GREEN, 4.2)
        for q, (u, v) in sites.items():
            p.disk(u, v, 20, fill=WHITE, color=INK)
            p.text(u, v+7.8, q, 23, INK, weight=700)
    p.text(203, 150, "+", 36, GREY)
    p.text(431, 150, "+", 36, GREY)
    p.line(659, 138, 774, 138, GREEN, 3.8)
    p.poly([(760, 127), (776, 138), (760, 149)], GREEN, 3.8)
    p.text(717, 114, "LOCC", 22, GREEN, weight=700)
    p.save("eight")


def fidelity_curves():
    p = Plot(1010, 350, "Five requested qubit pairs from three clusters")
    def xy(t, f):
        return 78+670*t/12, 279-247*f
    for i in range(5):
        p.line(*xy(0, i/4), *xy(12, i/4), LIGHT, 1.4)
        p.text(61, xy(0, i/4)[1]+6, f"{i*25}%", 19, GREY, "end")
    for i in range(0, 13, 2):
        p.line(*xy(i, 0), *xy(i, 1), LIGHT, 1.4)
        p.text(xy(i, 0)[0], 303, str(i), 19, GREY)
    p.poly([xy(0, 1), xy(0, 0), xy(12, 0)], INK)
    p.line(*xy(0, 6/7), *xy(12, 6/7), RUST, 3, "8 5")
    p.text(768, 73, "6/7  ·  catalytic limit", 21, RUST, "start", 700)
    p.poly([xy(i/12, 2**(-i/24)) for i in range(145)], GREEN, 3.8)
    for i in range(2, 13, 2):
        p.disk(*xy(i, 2**(-i/2)), 7.8)
    p.text(771, 272, "Unassisted bound", 21, GREEN, "start", 700)
    p.text(412, 339, "Number of batches", 22)
    p.save("routing-fidelity")


def ring_audit():
    p = Plot(1020, 310, "Six qubits, with a source preparation cut followed by two local interactions")
    labs = ("A", "B", "b", "c", "C", "D")
    for x, title in ((143, "Input"), (507, "Local gates"), (871, "Output")):
        p.text(x, 29, title, 27, INK, weight=700)
        points = [(x+112*cos((i-2)*pi/3), 170+111*sin((i-2)*pi/3)) for i in range(6)]
        for j in range(6):
            start, end = points[j], points[(j+1) % 6]
            color, width, dash = LIGHT, 2.2, "5 5"
            if x == 143 and j in (0, 2, 4, 5):
                color, width, dash = (RUST if j == 5 else GREEN), 5, ""
            if x == 507 and j in (1, 3):
                color, width, dash = RUST, 5, ""
            if x == 871 and j in (0, 4):
                for dy in (-5, 5):
                    p.line(start[0], start[1]+dy, end[0], end[1]+dy, GREEN, 4)
            else:
                p.line(*start, *end, color, width, dash)
        for j, (u, v) in enumerate(points):
            p.disk(u, v, 19.5, fill=PALE if j in (2, 3) else WHITE, color=INK)
            p.text(u, v+7.8, labs[j], 23, INK, weight=700)
    p.text(143, 177, "CZ on AD", 22, RUST, weight=700)
    p.text(496, 132, "CX", 21, RUST, weight=700)
    p.text(496, 224, "CZ", 21, RUST, weight=700)
    p.text(871, 163, "Two flags", 21, GREY)
    p.text(871, 189, "from b, c", 21, GREY)
    for x in (323, 687):
        p.line(x-24, 170, x+24, 170, INK, 3)
        p.poly([(x+12, 160), (x+24, 170), (x+12, 180)], INK, 3)
    p.save("audit-ring")


def placement_power():
    import json
    source = OUT.parents[1]/"verification"/"snapshots.json"
    data = json.loads(source.read_text(encoding="utf8"))["devices"]
    p = Plot(1040, 500, "Fraction of valid layouts with modeled power at least 90%, 500 trials")
    p.text(8, 27, "Layouts with at least 90% modeled power", 27, INK, "start", 700)
    p.disk(25, 65, 7, RUST)
    p.text(44, 72, "Two input settings", 22, RUST, "start")
    p.disk(310, 65, 8, GREEN)
    p.text(328, 72, "Twelve input settings", 22, GREEN, "start")
    p.text(1022, 72, "500 trials per design", 22, GREY, "end")
    for x in range(0, 81, 20):
        u = 210+7.3*x
        p.line(u, 102, u, 450, LIGHT, 2)
        p.text(u, 482, f"{x}%", 21, GREY)
    for i, name in enumerate(("aachen", "boston", "kingston", "pittsburgh",
                              "berlin", "chicago", "miami", "phoenix")):
        row = data[name]
        y = 122 + 42*i + (13 if i >= 4 else 0)
        if i == 4:
            p.line(8, y-29, 1022, y-29, LIGHT, 1.5)
        p.text(8, y+7, name.title(), 22, INK, "start", 700)
        p.text(173, y+7, row["layout"], 19, GREY, "end")
        before, after = [100*row[k]["power90"]/row["valid"] for k in ("interleaved", "optimized")]
        x0, x1 = 210+7.3*before, 210+7.3*after
        p.line(x0, y, x1, y, "#8ca29f", 4)
        p.disk(x0, y, 8, RUST)
        p.disk(x1, y, 8 if x1 > x0+10 else 5.2, GREEN)
        p.text(915, y+7, f"{before:.1f}%", 21, RUST, "end")
        p.text(1022, y+7, f"{after:.1f}%", 21, GREEN, "end", 700)
    p.save("input-power")


def bridge_order():
    p = Plot(1050, 251, "Four laboratories turn two Fourier clusters and three Bell pairs into five specified pairs")
    ys = (69, 118, 167, 216)

    def register(x, u, v, color=GREEN):
        p.line(x, ys[u], x, ys[v], color, 4)
        for j in (u, v):
            p.disk(x, ys[j], 8.7, color)

    for a, b in ((48, 432), (627, 1014)):
        for j, y in enumerate(ys):
            p.line(a, y, b, y, LIGHT, 2)
            p.text(a-19, y+7, "ABCD"[j], 24, INK, weight=700)
    for x in (90, 161):
        p.text(x, 33, "P", 23, RUST, weight=700)
        register(x, 0, 1, RUST)
        register(x, 2, 3, RUST)
        p.line(x, 127, x, 158, RUST, 2.5, "4 3")
    for x, (i, j) in zip((253, 323, 393), ((1, 3), (0, 3), (1, 2))):
        p.text(x, 33, "ABCD"[i]+"ABCD"[j], 21, GREEN)
        register(x, i, j)
    for x, (i, j) in zip((665, 737, 809, 881, 953), ((0, 1), (0, 1), (0, 2), (2, 3), (2, 3))):
        p.text(x, 33, "ABCD"[i]+"ABCD"[j], 21, GREEN)
        register(x, i, j)
    p.line(462, 141, 564, 141, INK, 2.5)
    p.poly([(554, 133), (565, 141), (554, 149)], INK, 2.5)
    p.text(514, 114, "Local gates", 20, INK, weight=700)
    p.text(514, 181, "One round", 20, GREY)
    p.save("bridge-order")


def bridge_placements():
    import sys
    sys.path.insert(0, str(OUT.parents[1]))
    import bridge_grid as grid
    p = Plot(1040, 410, "Two delivery layouts on a square grid. Edges mark source or local interactions")
    for name, x0 in (("4x4", 99), ("5x3", 566)):
        points = [(x0+94*x, (80 if name == "4x4" else 128)+94*y) for x, y in grid.PATCHES[name]]
        p.text(x0+(141 if name == "4x4" else 188), 27, name.replace("x", " × ")+" patch", 26,
               INK, weight=700)
        stages = ((grid.prepare(name), RUST), (grid.process()[0], GREEN))
        shared = set.intersection(*({tuple(sorted(q)) for cmd, q in ops if cmd == "cz"}
                                    for ops, _ in stages))
        for ops, color in stages:
            for cmd, q in ops:
                if cmd != "cz":
                    continue
                dx = dy = 0
                if tuple(sorted(q)) in shared:
                    move = 4 if color == RUST else -4
                    if points[q[0]][0] == points[q[1]][0]:
                        dx = move
                    else:
                        dy = move
                xy = [(points[j][0]+dx, points[j][1]+dy) for j in q]
                p.line(*xy[0], *xy[1], color, 4, "8 4" if color == RUST else "")
        for j, (x, y) in enumerate(points):
            p.disk(x, y, 27, PALE, GREEN)
            p.text(x, y+8, "AAABBBBCCCDDDD"[j]+str(j), 23, INK, weight=700)
    p.save("bridge-grid")


def bridge_power():
    import sys
    from fractions import Fraction as Q
    sys.path.insert(0, str(OUT.parents[1]))
    import audit
    import pair_test
    from witness import tail

    from bridge_blocks import critical, ceiling
    target = critical(500, ceiling(1, Q(1, 100)))
    if target is None:
        raise ArithmeticError("unattainable critical count")
    p = Plot(1040, 455, f"Modeled power for varying groups, {target} or more successes in 500 trials")
    p.text(8, 28, "Power at 500 trials", 26, INK, "start", 700)
    for x, hue, label in [(353, RUST, "Common basis"), (654, GREEN, "Independent bases")]:
        p.line(x, 21, x+52, 21, hue, 5)
        p.text(x+67, 29, label, 24, hue, "start", 700)

    def xy(x, y):
        return 89+x*0.129, 363-294*y

    for t in (0, .25, .5, .75, 1):
        p.line(*xy(0, t), *xy(7000, t), LIGHT, 1.9)
        p.text(74, xy(0, t)[1]+7, f"{100*t:.0f}%", 21, GREY, "end")
    for x in range(0, 7001, 1000):
        v, y = xy(x, 0)
        p.line(v, 69, v, y, LIGHT, 1.8)
        p.text(v, y+30, f"{(x+2000)/10000:.1f}%", 21, GREY)
    p.line(*xy(0, .9), *xy(7000, .9), GREY, 2, "6 6")
    p.text(1001, xy(0, .9)[1]+7, "90%", 20, GREY, "start")
    p.line(*xy(3000, 0), *xy(3000, 1), GREY, 2, "5 5")
    for method, hue in ((0, RUST), (1, GREEN)):
        curve = []
        for ppm in range(0, 7001, 50):
            rates = (".0002", Q(ppm+2000, 10**6), ".005")
            prob = pair_test.predict(14, *rates) if method else audit.predict(14, *rates, private=True)["mean"]
            power = tail(target, 500, Q(int(prob*10**6), 10**6))
            curve.append(xy(ppm, float(power)))
        p.poly(curve, hue, 4.6)
        p.disk(*curve[60], 8, hue)
    p.text(538, 440, "Two-qubit Pauli fault probability per gate", 24, INK)
    p.save("bridge-power")


if __name__ == "__main__":
    bridge_power()
    bridge_order()
    bridge_placements()
    placement_power()
    ring_audit()
    eight_links()
    fidelity_curves()
    test_curve()
    packing()
    regions()
    separation()
    pentagon()
    routes()
    cycle_match()
