"""Vector diagrams for separation.pdf (eight qubits) and closure.pdf (three qutrits)."""
from math import sqrt
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from figures import Plot, INK, GREEN, PALE, RUST, LIGHT, GREY, WHITE


def network():
    p = Plot(1190, 320, "Eight-qubit conversion and the interval for the deterministic LOCC supremum")
    p.text(14, 29, "a", 28, INK, "start", 700)
    p.text(154, 31, "Input", 26, INK, weight=700)
    p.text(407, 31, "Target", 26, INK, weight=700)
    p.line(519, 4, 519, 312, LIGHT, 2)
    rows = (91, 143, 226, 278)
    for site, y in zip("ABCD", rows):
        p.text(21, y+8, site, 26, INK, weight=700)
        p.line(45, y, 245, y, LIGHT, 2.5)
        p.line(343, y, 480, y, LIGHT, 2.5)
    for x, a, b, color in ((86, 0, 1, INK), (86, 2, 3, INK), (166, 0, 3, GREEN),
                            (219, 1, 3, GREEN), (381, 0, 1, GREEN), (435, 0, 1, GREEN),
                            (408, 2, 3, GREEN)):
        p.line(x, rows[a], x, rows[b], color, 4)
        for v in (a, b):
            p.disk(x, rows[v], 10, color)
    p.line(86, 154, 86, 215, RUST, 3.3, "6 5")
    p.text(86, 68, "P", 22, INK)
    p.text(166, 68, "AD", 22, GREEN)
    p.text(219, 68, "BD", 22, GREEN)
    p.text(99, 193, "CZ", 20, RUST, "start")
    p.text(408, 68, "2 AB", 22, GREEN)
    p.text(408, 204, "1 CD", 22, GREEN)
    p.line(260, 179, 323, 179, INK, 3)
    p.poly([(310, 170), (326, 179), (310, 188)], INK, 3)
    p.text(545, 29, "b", 28, INK, "start", 700)
    p.text(864, 31, "Deterministic squared fidelity", 26, INK, weight=700)

    def axis(f):
        return 607+517*(f-.59)/.04

    lo = 3*sqrt(3)/2-2
    hi = .5+1.5*sqrt((7*sqrt(105)-69)/384)
    for i in range(5):
        x = axis(.59+.01*i)
        p.line(x, 69, x, 267, LIGHT, 2)
        p.line(x, 267, x, 275, INK, 2)
        p.text(x, 302, f"{.59+.01*i:.2f}", 22, GREY)
    p.line(axis(.587), 267, axis(.634), 267, INK, 2)
    for x, y in ((axis(lo), 119), (axis(hi), 187)):
        p.line(x, y, x, 267, GREY, 1.8, "4 5")
    p.line(axis(lo), 157, axis(hi), 157, GREEN, 6)
    p.text((axis(lo)+axis(hi))/2, 140, "LOCC supremum", 24, GREEN, weight=700)
    p.disk(axis(lo), 157, 10, GREEN)
    p.disk(axis(hi), 157, 10, WHITE, GREEN)
    p.disk(axis(hi), 215, 10, RUST)
    p.text(axis(lo)-12, 82, "Three stages", 24, INK, "middle", 700)
    p.text(axis(lo)-12, 109, f"{lo:.6f}", 22, GREY)
    p.text(axis(hi)-24, 211, "Separable optimum", 24, RUST, "end", 700)
    p.text(axis(hi)-24, 239, f"{hi:.6f}", 22, RUST, "end")
    p.save("deterministic-gap")


def barrier():
    p = Plot(570, 416, "One local change at a time forces a crossing of a shaded region")
    xx = lambda u: 68+202*u
    yy = lambda v: 358-145*v
    xy = lambda u, v: (xx(u), yy(v))
    for a, b, c, d in ((0, .5, .5, 2.2), (.5, 0, 2.2, .5)):
        p.poly([xy(a, b), xy(c, b), xy(c, d), xy(a, d)], "none", fill=PALE, closed=True)
    for z in (.5, 1, 2):
        color = GREEN if z == .5 else LIGHT
        p.line(*xy(z, 0), *xy(z, 2.2), color, 2, "5 5")
        p.line(*xy(0, z), *xy(2.2, z), color, 2, "5 5")
        p.text(xx(z), yy(0)+28, f"{z:g}", 20, GREY)
        p.text(xx(0)-18, yy(z)+7, f"{z:g}", 20, GREY, "end")
    p.line(*xy(0, 0), *xy(2.24, 0), INK, 2.2)
    p.line(*xy(0, 0), *xy(0, 2.24), INK, 2.2)
    p.text(535, 365, "u", 24, INK)
    p.text(66, 22, "v", 24, INK)
    for u, v in ((1, 2), (2, 1)):
        p.disk(*xy(u, v), 9, GREEN)
        p.text(xx(u)+16, yy(v)+7, "×4", 21, GREEN, "start")
    p.poly([xy(4/3, 4/3), xy(.25, 4/3), xy(.25, .2), xy(0, .2), xy(0, 0)], RUST, 3)
    for u, v in ((.25, 4/3), (.25, .2), (0, .2)):
        p.disk(*xy(u, v), 6, RUST)
    p.disk(*xy(0, 0), 9, GREEN)
    p.disk(*xy(4/3, 4/3), 9, INK)
    p.text(xx(4/3)+14, yy(4/3)-10, "Root", 23, INK, "start", 700)
    p.text(xx(0), 398, "Chosen", 21, GREEN)
    p.text(xx(1.34), yy(.19), "Crossing costs ≥ 1/2", 22, GREEN)
    p.save("qutrit-barrier")


if __name__ == "__main__":
    network()
    barrier()
