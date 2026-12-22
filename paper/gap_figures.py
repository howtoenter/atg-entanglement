"""Vector illustrations for the five-T threshold and the eight-input proposal."""
from math import sqrt
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent)]
from figures import Plot, INK, GREEN, PALE, RUST, LIGHT, GREY, WHITE


def source_gain():
    p = Plot(1200, 384, "A three-source network and the exact five-T tradeoff between acceptance and fidelity")
    p.text(16, 29, "a", 28, INK, "start", 700)
    p.text(156, 31, "Eight input qubits", 26, INK, weight=700)
    p.text(436, 31, "Bell targets", 26, INK, weight=700)
    p.line(561, 3, 561, 375, LIGHT, 2)
    rows = (101, 167, 245, 311)
    for site, y in zip("ABCD", rows):
        p.text(21, y+8, site, 27, INK, weight=700)
        p.line(43, y, 247, y, LIGHT, 2.5)
        p.line(364, y, 514, y, LIGHT, 2.5)
    for x, a, b, color in ((89, 0, 1, INK), (89, 2, 3, INK), (166, 0, 3, GREEN),
                            (221, 1, 3, GREEN), (408, 0, 1, GREEN), (465, 0, 1, GREEN),
                            (436, 2, 3, GREEN)):
        p.line(x, rows[a], x, rows[b], color, 4)
        for v in (a, b):
            p.disk(x, rows[v], 10, color)
    p.line(89, 178, 89, 234, RUST, 3.2, "6 5")
    p.text(89, 75, "P", 22, INK)
    p.text(166, 75, "AD", 22, GREEN)
    p.text(221, 75, "BD", 22, GREEN)
    p.text(107, 211, "CZ", 19, RUST, "start")
    p.text(436, 75, "2 AB", 22, GREEN)
    p.text(436, 218, "1 CD", 22, GREEN)
    p.line(269, 204, 333, 204, INK, 2.8)
    p.poly([(321, 195), (336, 204), (321, 213)], INK, 2.8)
    p.text(303, 181, "5 T", 24, RUST, weight=700)
    for x, y, s in ((115, 109, "1"), (135, 175, "2"), (126, 319, "2")):
        p.text(x, y, s, 22, RUST, weight=700)
    p.text(273, 368, "Local T states at A, B, D", 24, RUST)
    p.text(587, 29, "b", 28, INK, "start", 700)
    p.text(646, 30, "Best conditional fidelity with five T states", 25, INK, "start", 700)

    def xy(x, y):
        return 672+x*472, 312-(y-.5)*1320

    for j in range(4):
        z = .5+j/20
        y = xy(0, z)[1]
        p.line(*xy(0, z), *xy(1, z), LIGHT, 2)
        p.text(657, y+7, f"{z:.2f}", 21, GREY, "end")
    for j in range(5):
        x = j/4
        p.line(*xy(x, .5), *xy(x, .494), INK, 1.5)
        p.text(xy(x, .5)[0], 341, f"{x:g}", 21, GREY)
    t = sqrt(2)
    vertices = [(0, 0), ((4-t)/8, (2+t)/16), ((6-t)/8, (4+t)/16),
                ((30-t)/32, 9*(2+t)/64), (1, 19*(2+t)/128)]
    limit = []
    for (x, y), (a, b) in zip(vertices, vertices[1:]):
        for j in range(81):
            u = j/80
            z = x+u*(a-x)
            limit.append((z, (y+u*(b-y))/z if z else (5+3*t)/14))
    p.poly([xy(*v) for v in [(0, .5), *limit, (1, .5)]], "none", fill=PALE, closed=True)
    p.line(*xy(0, .5), *xy(0, .683), INK, 2)
    p.line(*xy(0, .5), *xy(1, .5), INK, 2)
    z = vertices[2][0]
    while z < 1:
        a = min(z+.021, 1)
        p.line(*xy(z, .5+(t-1)/(8*z)), *xy(a, .5+(t-1)/(8*a)), GREY, 3)
        z = a+.014
    p.poly([xy(*v) for v in limit], GREEN, 4.5)
    for (x, y), (dx, dy) in zip(vertices[1:], [(11, -12), (-75, 30), (-74, 29), (0, -24)]):
        a, b = xy(x, y/x)
        p.disk(a, b, 8.3, RUST)
        p.text(a+dx, b+dy, f"{y/x:.3f}", 21, RUST, "start" if dx else "middle", 700)
    p.text(750, 286, "F = 0.5 with 0–4 T states", 20, INK, "start")
    p.text(1057, 142, "Universal", 20, GREY)
    p.text(1057, 165, "bound", 20, GREY)
    p.line(1050, 173, 1060, 220, GREY, 1.5)
    p.text(905, 376, "Probability of acceptance", 23, INK)
    p.save("five-gain")


def columns():
    p = Plot(1150, 302, "An adaptive Hadamard doubles the probability of optimal fidelity")
    for a, title in enumerate(("D reads a column flag", "D conditions on the flag", "D tests the row")):
        p.text((191, 575, 966)[a], 33, title, 25, INK, weight=700)
    for x in (376, 775):
        p.line(x, 15, x, 288, LIGHT, 2)
    for k in (0, 1):
        y = 92+k*124
        p.disk(46, y, 22, PALE, GREEN)
        p.text(46, y+8, str(k), 24, GREEN, weight=700)
        for j, x in enumerate((149, 283)):
            p.text(x, y-25, "b = "+str(j), 19, GREY)
            p.text(x, y+9, ("|+⟩", "|0⟩")[j ^ k], 29, INK)
        p.line(322, y, 422, y, GREY, 2.2)
        p.poly([(410, y-8), (423, y), (410, y+8)], GREY, 2.2)
        p.disk(470, y, 24, GREEN if k else PALE, GREEN)
        p.text(470, y+8, "H" if k else "I", 23, WHITE if k else GREEN, weight=700)
        p.text(567, y+9, "|+⟩", 29, GREEN)
        p.text(670, y+9, "|0⟩", 29, GREEN)
        p.line(707, y, 835, y, GREEN, 2.2)
        p.poly([(823, y-8), (836, y), (823, y+8)], GREEN, 2.2)
        p.text(980, y+7, "Accept  0.1616", 25, RUST)
        p.text(980, y+36, "Reject  0.3384", 21, GREY)
    p.line(24, 158, 1128, 158, LIGHT, 1.6)
    p.text(192, 136, "Measured flag = 0", 20, GREY)
    p.text(192, 260, "Measured flag = 1", 20, GREY)
    p.text(612, 136, "Same ordered states", 20, GREY)
    p.text(612, 260, "Same ordered states", 20, GREY)
    p.save("five-feedback")


def lattice():
    p = Plot(1130, 404, "Ten active sites. Both phases use only nearest neighbors.")
    pos = [(1, 1), (1, 0), (2, 1), (3, 2), (0, 1), (0, 2), (1, 2), (2, 2), (2, 0), (3, 1)]
    labels = "AABBCDDDAB"
    inks = {"A": GREEN, "B": RUST, "C": "#655785", "D": "#255e8a"}
    for offset, headline, edges in [
            (0, "Source preparation", [(1, 0), (0, 6), (1, 0), (3, 7), (4, 5), (0, 2), (0, 4)]),
            (377, "After delivery", [(0, 1), (1, 8), (3, 9), (2, 9), (6, 7), (5, 6), (6, 7)])]:
        p.text(180+offset, 27, headline, 25, INK, weight=700)
        p.line(offset+359, 10, offset+359, 393, LIGHT, 2)
        def center(rc):
            return offset+71+rc[1]*105, 78+rc[0]*90
        for i in range(4):
            for j in range(3):
                if i:
                    p.line(*center((i-1, j)), *center((i, j)), LIGHT, 2)
                if j:
                    p.line(*center((i, j-1)), *center((i, j)), LIGHT, 2)
        for a, b in set(edges):
            x, y = center(pos[a])
            u, v = center(pos[b])
            p.line(x, y, u, v, INK, 4.5)
            if edges.count((a, b)) > 1:
                p.text((x+u)/2, (y+v)/2-9, "×2", 20, GREY)
        for i, rc in enumerate(pos):
            x, y = center(rc)
            hue = inks[labels[i]]
            p.disk(x, y, 23, hue if i < 8 else WHITE, hue)
            p.text(x, y+8, str(i), 23, WHITE if i < 8 else hue, weight=700)
    p.text(790, 28, "Laboratory", 25, INK, "start", 700)
    for i, (letter, group) in enumerate(zip("ABCD", ("0, 1 and helper 8", "2, 3 and helper 9", "4", "5, 6, 7"))):
        y = 83+57*i
        hue = inks[letter]
        p.disk(809, y, 18, hue, hue)
        p.text(809, y+7, letter, 19, WHITE, weight=700)
        p.text(849, y+8, group, 23, INK, "start")
    p.line(787, 296, 1104, 296, LIGHT, 2)
    p.text(789, 336, "14 two-qubit gates", 25, GREEN, "start", 700)
    p.text(789, 372, "4 measured flags", 23, GREY, "start")
    p.save("five-grid")


def power():
    from fractions import Fraction as Q
    import eight_noise
    from witness import tail
    p = Plot(1080, 421, "Modeled power to reject the four-resource-qubit null in 2,000 attempts")
    p.text(86, 27, "Power", 23, INK, "start", 700)

    def xy(x, y):
        return 88+1.88*x, 334-279*y

    for j in range(5):
        y = j/4
        p.line(*xy(0, y), *xy(500, y), LIGHT, 1.7)
        p.text(68, xy(0, y)[1]+7, f"{y:g}", 21, GREY, "end")
    for x in range(0, 501, 100):
        p.line(*xy(x, 0), *xy(x, -.025), INK)
        p.text(xy(x, 0)[0], 367, f"{x/1000:.1f}%", 21, GREY)
    p.line(*xy(0, 1), *xy(0, 0), INK, 1.8)
    p.line(*xy(0, 0), *xy(500, 0), INK, 1.8)
    p.line(*xy(300, 0), *xy(300, 1), GREY, 1.8, "5 6")
    for i, (name, target, trials, hue) in enumerate((
            ("All attempts", 1403, 2000, GREY),
            ("Five T, grid", 433, 600, RUST),
            ("Heralded rotations", 642, 900, GREEN))):
        xx = (231, 496, 741)[i]
        p.line(xx, 19, xx+43, 19, hue, 4.5)
        p.text(xx+56, 26, name, 22, hue, "start")
        curve = []
        for x in range(0, 501, 10):
            val = eight_noise.predict(.0002, x/100000, .005, heralded=i > 0, grid=i == 1)
            ready, score = val if i else (1., val)
            acq = tail(trials, 2000, Q(round(ready*10**6), 10**6)) if i else 1
            hit = tail(target, trials, Q(round(score*10**6), 10**6))
            curve.append(xy(x, float(acq*hit)))
        p.poly(curve, hue, 4)
        p.disk(*curve[30], 7.5, hue)
    p.text(550, 410, "Two-qubit Pauli fault probability per gate", 23, INK)
    p.save("five-power")


if __name__ == "__main__":
    source_gain()
    columns()
    lattice()
    power()
