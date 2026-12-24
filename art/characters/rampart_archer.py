"""An archer of the ramparts: a wide iron hat full of snow, a scarf over his face, a fur collar and
arrows tipped with ice."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from bowman import *  # noqa: E402,F403


def limbs():
    for s, k in SIDES.items():
        on(f"thigh.{s}")
        tube("wolf_dark", side(HIP, k), side(KNEE, k), 0.08, 0.064, 8)
        on(f"shin.{s}")
        lathe("dark_leather", [(0.058, 0.09), (0.06, 0.2), (0.076, 0.35), (0.08, 0.41)], (0.105 * k, 0, 0), n=8)
        ring("snow_worn", (0.105 * k, 0, 0.405), 0.076, 0.022, n=8, sides=4)
        on(f"foot.{s}")
        ball("dark_leather", (0.11 * k, -0.045, 0.05), (0.06, 0.11, 0.05), n=8)
        on(f"toe.{s}")
        ball("dark_leather", (0.11 * k, -0.14, 0.035), (0.048, 0.054, 0.034), n=6)
        on(f"upper_arm.{s}")
        tube("wolf_dark", side(SHOULDER, k), side(ELBOW, k), 0.066, 0.054, 8)
        on(f"fore_arm.{s}")
        tube("wolf_dark", side(ELBOW, k), side(WRIST, k), 0.052, 0.042, 8)
        lathe("leather", [(0.052, 0.72), (0.06, 0.86)], (0.288 * k, -0.015, 0), n=8)
        on(f"hand.{s}")
        ball("dark_leather", (0.30 * k, -0.08, 0.71), (0.042, 0.06, 0.05), n=7)


def coat():
    on("hips")
    lathe("wine_dark", [(0.21, 0.5), (0.18, 0.66), (0.155, 0.81)], scale=(1, 0.82, 1), n=12)
    ring("snow_worn", (0, 0, 0.505), 0.205, 0.022, scale=(1, 0.82, 1), n=12, sides=4)
    on("spine")
    lathe("wolf_dark", [(0.155, 0.78), (0.165, 0.9), (0.18, 0.99)], scale=(1, 0.8, 1), n=12)
    ring("leather", (0, 0, 0.8), 0.162, 0.024, scale=(1, 0.84, 1), n=12, sides=4)
    on("chest")
    lathe("dark_steel", [(0.178, 0.97), (0.2, 1.08), (0.185, 1.17), (0.1, 1.25)], scale=(1, 0.8, 1), n=12, sharp=40)
    tube("leather", (0.17, -0.12, 1.16), (-0.14, -0.14, 0.88), 0.022, 0.022, 4)
    for i in range(11):
        a = 2 * PI * i / 11
        ball("snow_worn", (0.185 * math.cos(a), 0.15 * math.sin(a), 1.2), (0.062, 0.062, 0.05), n=6)
    # Quiver, with ice where the arrowheads would freeze anyway.
    tube("leather", (-0.14, 0.2, 0.9), (0.05, 0.24, 1.26), 0.058, 0.07, 8)
    for x, y in ((0.05, 0.22), (0.1, 0.26), (0.03, 0.28)):
        tube("wood_dark", (x - 0.05, y, 1.17), (x + 0.02, y, 1.4), 0.008, 0.008, 4)
        plate("wine", [(-0.03, 0), (0.03, 0), (0.02, 0.09), (-0.02, 0.09)], 0.006, (x + 0.01, y, 1.33), (0, 0.3, 0.6), 0)

    def cape(u, v):
        a = (u - 0.5) * 2
        ragged = 0.06 * (round(u * 8) % 2) * (v > 0.95)
        return a * (0.18 + 0.1 * v), 0.14 + 0.05 * (1 - a * a) + 0.1 * v, 1.19 - (0.6 - ragged) * v

    def share(place):
        v = (1.19 - place.z) / 0.6
        s = ease((v - 0.25) / 0.4)
        return {"chest": 1 - v / 0.1, "cape1": v / 0.1} if v < 0.1 else {"cape1": 1 - s, "cape2": s}

    weigh(sheet("wine", cape, 8, 6, 0.014), share)


def hat():
    on("head")
    ball("black", (0, -0.03, 1.4), (0.125, 0.13, 0.13), n=10)
    lathe("wine", [(0.15, 1.22), (0.158, 1.28), (0.146, 1.335)], (0, -0.03, 0), n=12)
    lathe("wine_dark", [(0.165, 1.2), (0.17, 1.235), (0.155, 1.26)], (0, -0.03, 0), n=12)
    for k in (-1, 1):
        ball("eye_frost", (k * 0.052, -0.156, 1.378), (0.032, 0.016, 0.017), n=6)
    # The brim is what one recognises from above.
    lathe("dark_steel", [(0.27, 1.435), (0.262, 1.455), (0.165, 1.49), (0.15, 1.56), (0.1, 1.63), (0.0005, 1.655)], (0, -0.02, 0), n=16, sharp=40)
    ring("steel", (0, -0.02, 1.44), 0.266, 0.013, n=16, sides=4)
    lathe("snow", [(0.225, 1.465), (0.185, 1.505), (0.15, 1.52)], (0, -0.02, 0), n=14)
    ball("snow", (0.01, 0.01, 1.63), (0.1, 0.1, 0.035), n=8)
    for i, tall in enumerate((0.09, 0.13, 0.07, 0.11)):
        a = PI * (0.18 + 0.21 * i)
        lathe("icicle", [(0.02, 0), (0.0005, tall)], (0.255 * math.cos(a), -0.02 + 0.255 * math.sin(a), 1.44), (PI, 0, 0), n=5)


start()
rig = skeleton(BUILD, EXTRAS)
for part in (limbs, coat, hat, bow):
    part()
record(rig)
finish("rampart_archer", rig)
