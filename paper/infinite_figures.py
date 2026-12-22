"""The six blocks, projected splits and sharp tail in infinite.pdf."""
from math import pi, cos, sin, hypot
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from figures import Plot, GREEN, RUST, PALE, LIGHT, INK, GREY, WHITE


def arrow(p, start, end, color):
    x, y = start
    u, v = end
    d = hypot(u-x, v-y)
    i, j = (u-x)/d, (v-y)/d
    p.line(x+10*i, y+10*j, u-15*i, v-15*j, color, 3.5)
    p.poly([(u-12*i, v-12*j), (u-25*i-6*j, v-25*j+6*i), (u-25*i+6*j, v-25*j-6*i)],
           color, 1.5, color, True)


def diagram():
    p = Plot(1210, 367, "Six local triples, four splits and optimal survival probability")
    for x in (398, 814):
        p.line(x, 5, x, 359, LIGHT, 2)
    for x, a, title in ((14, "a", "Twelve basis states"), (414, "b", "A cycle with four exits"),
                        (828, "c", "Still running")):
        p.text(x, 27, a, 26, INK, "start", 700)
        p.text(x+182, 27, title, 25, INK, weight=700)

    def pos(i, radius=97):
        return 195+radius*cos(pi*i/3), 185+radius*sin(pi*i/3)
    for i in range(6):
        x, y = pos(i)
        a, b = pos(i+1)
        u, v = pos(i+.5, 136)
        col = (GREEN, RUST)[i % 2]
        p.poly([(x, y), (a, b), (u, v)], col, 2.2, PALE if not i % 2 else "#fbebe0", True)
        p.line(x, y, a, b, col, 4)
        p.disk(u, v, 12, WHITE, col)
        p.text(u, v+6, str(i+6), 17, col, weight=700)
    for i in range(6):
        x, y = pos(i)
        p.disk(x, y, 14, INK)
        p.text(x, y+6, str(i), 18, WHITE, weight=700)
    p.text(196, 179, "A blocks", 23, GREEN, weight=700)
    p.text(196, 207, "B blocks", 23, RUST, weight=700)
    p.text(195, 355, "One triple per edge", 21, GREY)

    def xy(k, l):
        return (480+83*k, 307-80*l)

    for i in range(4):
        p.line(*xy(i, 0), *xy(i, 3), LIGHT, 1.6)
        p.line(*xy(0, i), *xy(3, i), LIGHT, 1.6)
        p.text(441, xy(0, i)[1]+7, str(i), 21, GREY)
        p.text(xy(i, 0)[0], 345, str(i), 21, GREY)
    p.text(441, 49, "y", 21, RUST, weight=700)
    p.text(765, 345, "x", 21, GREEN, weight=700)
    pivots = [(1, 1), (2, 1), (2, 2), (1, 2)]
    exits = [(0, 1), (2, 0), (3, 2), (1, 3)]
    p.poly([xy(*q) for q in pivots], "none", fill=PALE, closed=True)
    for i, s in enumerate(pivots):
        c = (GREEN, RUST)[i % 2]
        arrow(p, xy(*s), xy(*pivots[(i+1) % 4]), c)
        arrow(p, xy(*s), xy(*exits[i]), c)
        p.disk(*xy(*exits[i]), 11, INK)
        p.disk(*xy(*s), 10, WHITE, INK)
    p.text(535, 261, "Start", 20, INK, weight=700)

    for j, label in enumerate(("1", "1/2", "1/4", "1/8", "1/16", "1/32")):
        y = 79+42*j
        p.text(875, y+6, str(j+1), 22, INK)
        x = 917+215/2**j
        p.line(917, y, 1132, y, LIGHT, 14)
        p.line(917, y, x, y, GREEN, 14)
        p.text(1170, y+6, label, 20, INK)
    p.text(1019, 352, "After r broadcasts", 21, GREY)
    p.save("infinite-cycle")


if __name__ == "__main__":
    diagram()
