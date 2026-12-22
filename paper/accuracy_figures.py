"""Generate the two panels in accuracy.pdf using full state-vector replay."""
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE.parent), str(HERE)]
from deadline import build, replay
from figures import Plot, GREEN, RUST, PALE, LIGHT, INK, GREY


def figure():
    p = Plot(1250, 334, "Balancing four imperfect exits and comparing with an unchanged timeout")
    p.line(603, 5, 603, 323, LIGHT, 2)
    p.text(10, 28, "a", 27, INK, "start", 700)
    p.text(301, 28, "Four pairs, four equal costs", 27, INK, weight=700)
    p.text(628, 28, "b", 27, INK, "start", 700)
    p.text(940, 28, "Error reduction relative to truncation", 27, INK, weight=700)
    for i, title in enumerate(("Pair", "Probability", "Shift", "Cost")):
        p.text((62, 202, 354, 499)[i], 74, title, 23, GREY, weight=700)
    p.line(12, 90, 584, 90, LIGHT, 2)
    for j in range(4):
        y = 123+45*j
        if j % 2 == 0:
            p.poly([(12, y-28), (584, y-28), (584, y+12), (12, y+12)], PALE, 1, PALE, True)
        p.text(62, y, str(j+1), 23, INK)
        p.text(202, y, f"1/{2*4**j}", 23, RUST)
        p.text(354, y, f"1/{32 >> j}", 23, GREEN, weight=700)
        p.text(499, y, "1/2048", 23, INK, weight=700)
    p.text(303, 309, "Cost = probability × (shift)²", 23, GREY)

    def xy(m, factor):
        return 698+29.7*m, 261-1.08*factor

    for y in (0, 50, 100, 150):
        p.line(*xy(0, y), *xy(16.4, y), LIGHT, 2)
        p.text(685, xy(0, y)[1]+5, f"{y}×", 20, GREY, "end")
    for m in (0, 4, 8, 12, 16):
        p.text(xy(m, 0)[0], 286, str(m), 20, GREY)
    for a, c, txt, pos in [(1, RUST, "Odd", (894, 105)), (2, GREEN, "Even", (1080, 212))]:
        vals = [xy(m, replay(build(m))["improvement_factor"]) for m in range(a, 17, 2)]
        p.poly(vals, c, 3.3)
        for x, y in vals:
            p.disk(x, y, 6.4, c)
        p.text(*pos, txt, 23, c, weight=700)
    x, y = xy(8, 49)
    p.line(x, y+8, x+15, y+26, GREEN, 1.5)
    p.text(x+20, y+33, "49×", 22, GREEN, "start", 700)
    p.text(938, 321, "Number of pairs, m", 22, GREY)
    p.save("accuracy")


if __name__ == "__main__":
    figure()
