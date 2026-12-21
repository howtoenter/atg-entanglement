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


if __name__ == "__main__":
    test_curve()
    packing()
    regions()
    separation()
    pentagon()
    routes()
    cycle_match()
