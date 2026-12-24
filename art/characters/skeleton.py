"""A hooded skeleton with a bow almost as tall as itself."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from bowman import *  # noqa: E402,F403


def bones():
    for s, k in SIDES.items():
        on(f"thigh.{s}")
        tube("bone", side(HIP, k), side(KNEE, k), 0.042, 0.032, 6)
        ball("bone", side(KNEE, k), 0.05, n=6)
        on(f"shin.{s}")
        tube("bone", side(KNEE, k), side(ANKLE, k), 0.034, 0.028, 6)
        lathe("dark_leather", [(0.062, 0.1), (0.05, 0.17), (0.075, 0.27)], (0.107 * k, 0, 0), n=8)
        on(f"foot.{s}")
        ball("dark_leather", (0.11 * k, -0.045, 0.05), (0.055, 0.11, 0.05), n=8)
        on(f"toe.{s}")
        ball("dark_leather", (0.11 * k, -0.14, 0.035), (0.045, 0.05, 0.034), n=6)
        on(f"upper_arm.{s}")
        ball("bone", side(SHOULDER, k), 0.06, n=6)
        tube("bone", side(SHOULDER, k), side(ELBOW, k), 0.034, 0.028, 6)
        on(f"fore_arm.{s}")
        ball("bone", side(ELBOW, k), 0.042, n=6)
        tube("bone", side(ELBOW, k), side(WRIST, k), 0.03, 0.024, 6)
        lathe("leather", [(0.045, 0.72), (0.05, 0.84)], (0.288 * k, -0.015, 0), n=8)
        on(f"hand.{s}")
        ball("bone", (0.30 * k, -0.08, 0.71), (0.036, 0.055, 0.045), n=6)
    on("hips")
    lathe("bone", [(0.06, 0.68), (0.14, 0.74), (0.12, 0.8)], scale=(1, 0.7, 1), n=8)
    for i in range(6):
        a = 2 * PI * i / 6 + 0.3
        plate("moss", [(-0.075, 0), (0.075, 0), (0.05, -0.2), (0.01, -0.3), (-0.06, -0.17)], 0.014, (0.13 * math.cos(a), 0.11 * math.sin(a), 0.8), (0.1, 0, a + PI / 2), 0)
    on("spine")
    for i in range(3):
        ball("bone", (0, 0.02, 0.8 + 0.06 * i), (0.042, 0.045, 0.032), n=6)
    lathe("dark_leather", [(0.135, -0.025), (0.145, 0), (0.135, 0.025)], (0, 0, 0.8), scale=(1, 0.8, 1), n=10)
    on("chest")
    ball("black", (0, 0, 1.08), (0.1, 0.075, 0.12), n=8)
    for i, r in enumerate((0.125, 0.15, 0.155, 0.135)):
        ring("bone", (0, 0, 0.97 + 0.062 * i), r, 0.018, (0.18, 0, 0), (1, 0.78, 1), n=10, sides=4)
    box("bone", (0, -0.118, 1.06), (0.035, 0.02, 0.2), (0.1, 0, 0), 0)
    tube("dark_leather", (0.17, -0.1, 1.16), (-0.13, -0.13, 0.86), 0.02, 0.02, 4)
    # Quiver on its back.
    tube("leather", (-0.14, 0.17, 0.92), (0.05, 0.2, 1.26), 0.055, 0.065, 8)
    for x, y in ((0.05, 0.19), (0.09, 0.22), (0.04, 0.235)):
        tube("wood", (x - 0.05, y, 1.17), (x + 0.02, y, 1.4), 0.008, 0.008, 4)
        plate("bone", [(-0.03, 0), (0.03, 0), (0.02, 0.09), (-0.02, 0.09)], 0.006, (x + 0.01, y, 1.33), (0, 0.3, 0.6), 0)


def skull_and_hood():
    on("head")
    ball("bone", (0, -0.03, 1.4), (0.125, 0.135, 0.13), n=10)
    box("bone", (0, -0.105, 1.295), (0.12, 0.09, 0.07), bevel=0.015)
    box("black", (0, -0.152, 1.325), (0.1, 0.01, 0.014), bevel=0)
    lathe("black", [(0.02, 0), (0.0005, 0.03)], (0, -0.155, 1.365), (PI / 2, 0, 0), n=3)
    for k in (-1, 1):
        ball("black", (k * 0.05, -0.137, 1.41), (0.038, 0.03, 0.04), n=8)
        ball("eye_ghost", (k * 0.048, -0.157, 1.408), 0.018, n=6)

    def hood(u, v):
        a = (u - 0.5) * 2 * 2.25
        r = mix(0.2, 0.0005, ease((v - 0.45) / 0.55)) if v > 0.45 else mix(0.215, 0.2, v / 0.45)
        tip = ease((v - 0.5) * 2)
        return r * math.sin(a), 0.02 + r * 1.05 * math.cos(a) + 0.1 * tip, 1.2 + 0.43 * v ** 0.85

    sheet("moss", hood, 14, 7, 0.018)
    on("chest")
    lathe("moss", [(0.27, 1.12), (0.22, 1.2), (0.13, 1.27)], scale=(1, 0.8, 1), n=12)

    def cloak(u, v):
        a = (u - 0.5) * 2
        ragged = 0.06 * (round(u * 8) % 2) * (v > 0.95)
        return a * (0.2 + 0.09 * v), 0.13 + 0.05 * (1 - a * a) + 0.1 * v, 1.19 - (0.56 - ragged) * v

    def share(place):
        v = (1.19 - place.z) / 0.56
        s = ease((v - 0.25) / 0.4)
        return {"chest": 1 - v / 0.1, "cape1": v / 0.1} if v < 0.1 else {"cape1": 1 - s, "cape2": s}

    weigh(sheet("moss", cloak, 8, 6, 0.014), share)


start()
rig = skeleton(BUILD, EXTRAS)
for part in (bones, skull_and_hood, bow):
    part()
record(rig)
finish("skeleton", rig)
