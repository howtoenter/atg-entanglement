"""Diagram of the likelihood thresholds in the proof, with schematic paths."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from figures import Plot, INK, GREEN, PALE, RUST, LIGHT, GREY, WHITE


def cuts():
    p = Plot(1160, 298, "First passage of x and a second boundary at mu x divided by four")
    p.text(16, 27, "Likelihood  P / Q", 25, INK, "start", 700)
    p.text(1126, 27, "Later in the same protocol", 22, GREY, "end")
    p.poly([(114, 108), (1119, 108), (1119, 173), (114, 173)],
           "none", fill=PALE, closed=True)
    for y, label in [(108, "x"), (173, "μx"), (251, "μx / 4")]:
        p.text(91, y+7, label, 23, INK, "end")
        p.line(110, y, 1119, y, GREY, 1.7, "6 6")
    p.poly([(127, 49), (211, 79), (307, 63), (406, 142)], INK, 3.5)
    top = [(406, 142), (512, 81), (617, 93), (721, 58), (802, 67)]
    low = [(406, 142), (519, 150), (630, 222), (719, 212), (802, 269)]
    p.poly(top, GREEN, 4.5)
    p.poly(low, RUST, 4)
    for x, y in ((127, 49), (211, 79), (307, 63)):
        p.disk(x, y, 6, INK)
    for line, color in [(top, GREEN), (low, RUST)]:
        for x, y in line[1:]:
            p.disk(x, y, 7, color)
    p.disk(406, 142, 10, INK)
    p.text(139, 149, "First live crossing", 24, INK, "start", 700)
    p.text(840, 62, "Avoid the next level", 23, GREEN, "start", 700)
    p.text(840, 88, "Conditional Q ≥ κ", 22, GREEN, "start")
    p.text(840, 205, "Reach it while live", 23, RUST, "start", 700)
    p.text(840, 232, "Conditional Q ≤ 1 − κ", 22, RUST, "start")
    p.text(137, 212, "One-step bound", 22, GREY, "start")
    p.text(137, 237, "keeps the first hit in the band.", 21, GREY, "start")
    p.save("likelihood-cuts")


if __name__ == "__main__":
    cuts()
