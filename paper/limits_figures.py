"""The outer splittings and the limiting fraction for limits.pdf."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from figures import Plot, GREEN, RUST, PALE, LIGHT, INK, GREY, WHITE


def diagram():
    p = Plot(1250, 350, "The dyadic construction and the fraction still on the central path")
    p.line(601, 5, 601, 342, LIGHT, 2)
    for x, a, title, gap in ((12, "a", "Two steps halve the parameter", 284),
                             (620, "b", "Probability of reaching pair N + 1", 310)):
        p.text(x, 27, a, 26, INK, "start", 700)
        p.text(x+gap, 27, title, 26, INK, weight=700)
    for j, x in enumerate([80, 286, 495]):
        p.disk(x, 130, 36, PALE, GREEN)
        p.text(x, 138, ["D(t)", "L(t)", "D(t/2)"][j], 22, INK, weight=700)
        if j == 2:
            continue
        p.line(x+38, 130, x+160, 130, GREEN, 3)
        p.poly([(x+162, 130), (x+149, 124), (x+149, 136)], GREEN, 2, GREEN, True)
        p.text(x+102, 108, "1 − p", 22, GREEN)
        p.line(x, 168, x, 245, RUST, 3)
        p.poly([(x, 252), (x-6, 237), (x+6, 237)], RUST, 2, RUST, True)
        p.text(x+19, 212, "p", 24, RUST)
        p.text(x, 285, ["B(t)", "C(t/2)"][j], 24, RUST, weight=700)
        p.text(x+105, 65, ["X speaks", "Y speaks"][j], 21, GREY)
    p.text(486, 226, "Repeat or", 21, GREY)
    p.text(486, 253, "finish as at O", 21, GREY)
    p.text(285, 334, "Start at t = 1/4,   p = t / (2 − t)", 22, GREY)

    def xy(n, fraction):
        return 706+59*n, 276-449*(fraction-0.52)

    for f in (1, .8, .6):
        p.line(*xy(0, f), *xy(8, f), LIGHT, 2)
        p.text(681, xy(0, f)[1]+6, f"{round(100*f)}%", 20, GREY, "end")
    pts = [xy(n, (0.75/(1-0.25/(2**n)))**2) for n in range(9)]
    p.line(*xy(0, 9/16), *xy(8.5, 9/16), RUST, 2.5, "8 5")
    p.text(1050, 139, "Limit   9/16", 27, RUST, weight=700)
    p.text(1050, 168, "56.25% of all runs", 22, GREY)
    p.line(1137, 181, 1137, 248, RUST, 1.5)
    p.poly(pts, GREEN, 4)
    for n, (x, y) in enumerate(pts):
        p.disk(x, y, 7, GREEN)
        p.text(x, 302, str(n), 21, INK)
    p.text(945, 334, "Pairs of splits completed, N", 21, GREY)
    p.save("limits-mass")


if __name__ == "__main__":
    diagram()
