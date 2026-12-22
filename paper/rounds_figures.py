"""Message sequence and character dependencies for six ternary rounds."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from figures import Plot, INK, GREEN, PALE, RUST, LIGHT, GREY, WHITE


def timeline():
    p = Plot(1180, 330, "Six alternating trit broadcasts for the fixed three-laboratory network")
    p.text(22, 28, "a", 27, INK, "start", 700)
    p.text(295, 28, "Which label becomes known?", 25, INK, weight=700)
    p.text(631, 28, "b", 27, INK, "start", 700)
    p.text(908, 28, "One broadcast per step", 25, INK, weight=700)
    p.line(601, 5, 601, 327, LIGHT, 2.3)
    for y in (99, 226):
        p.line(51, y, 561, y, LIGHT, 2)
    p.text(17, 107, "A", 25, GREEN, weight=700)
    p.text(17, 234, "B", 25, RUST, weight=700)
    def left(j):
        return 73+j*91, (99 if not j % 2 else 226)
    index = "₁₂₃₄₅₆"
    for i in range(5):
        x, y = left(i)
        u, v = left(i+1)
        p.line(x, y, u, v, GREY, 2.6)
        lab = "u"+index[i]+" + u"+index[i+1]
        mid = (x+u)/2
        p.poly([(mid-36, 148), (mid+36, 148), (mid+36, 176), (mid-36, 176)],
               "none", fill=WHITE, closed=True)
        p.text(mid, 169, lab, 20, RUST if not i % 2 else GREEN, weight=700)
    for i in range(6):
        x, y = left(i)
        p.disk(x, y, 25, GREEN if not i % 2 else RUST)
        p.text(x, y+7, "u"+index[i], 24, WHITE, weight=700)
    p.text(301, 295, "Each sum is visible at the site on its right.", 23, INK)
    for k, name in enumerate("ABC"):
        y = 86 + 84*k
        p.text(651, y+8, name, 25, (GREEN, RUST, GREY)[k], weight=700)
        p.line(677, y, 1152, y, LIGHT, 3)
    for j in range(6):
        x = 711 + 81*j
        start = 86 + (j % 2)*84
        color = RUST if j % 2 else GREEN
        p.line(x, 86, x, 254, color, 2.8)
        for y in (86, 170, 254):
            if y != start:
                p.disk(x, y, 8, WHITE, color)
            else:
                p.disk(x, y, 19, color)
                p.text(x, y+7, str(j+1), 21, WHITE, weight=700)
    p.text(912, 300, "Round number", 23, INK)
    p.save("alternating-trits")


if __name__ == "__main__":
    timeline()
