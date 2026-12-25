"""The two ways out: a pointed doorway, the gate that closes it and the light behind it."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from masonry import *  # noqa: E402,F403

# The middle of the doorway stands on the floor, against the wall it belongs to.
WALL = Wall((0, 0, 0), (1, 0, 0), (0, -1, 0))
HALF, SPRING, RISE = 1.12, 1.3, 1.3
OPENING = pointed(HALF, SPRING, RISE, 7)
FACE = 0.25  # The wall's stones begin this far in front of the door's middle.


def portal(is_hard):
    trim = Stones("stone_pale", 11)
    for step, (grow, front) in enumerate(((0.0, 0.40), (0.16, 0.46), (0.32, 0.52))):
        inner = pointed(HALF + grow, SPRING, RISE + grow * 1.15, 7)
        outer = pointed(HALF + grow + 0.17, SPRING, RISE + (grow + 0.17) * 1.15, 7)
        arch(trim, WALL, (0, 0), inner, outer, FACE - 0.05, front, 1.0 + 0.12 * step)
    for k in (-1, 1):
        trim.block((k * 1.4 - 0.3, -0.55, 0), (k * 1.4 + 0.3, -0.2, 0.28), 1.1)
    trim.build()
    pane("black", WALL, OPENING, FACE + 0.01, 0.02)
    if is_hard:
        skull((0, -0.5, 3.12), 1.35)
        for k in (-1, 1):
            chain((k * 1.45, -0.5, 2.6), (k * 0.45, -0.56, 3.0), 0.05, sag=0.12)
            skull((k * 1.42, -0.5, 1.5), 0.55)
    else:
        # A keystone with the knight's sun.
        plate("gold", [((0.2 if i % 2 else 0.33) * math.cos(i * PI / 8), (0.2 if i % 2 else 0.33) * math.sin(i * PI / 8)) for i in range(16)], 0.06, (0, -0.52, 2.98))
        ball("gold", (0, -0.55, 2.98), (0.13, 0.05, 0.13), n=8)


def skull(at, size):
    first = len(parts())
    ball("bone", (0, 0.02, 0.06), (0.27, 0.25, 0.25), n=12)
    box("bone", (0, -0.12, -0.16), (0.27, 0.2, 0.16), bevel=0.035)
    for k in (-1, 1):
        ball("black", (k * 0.105, -0.2, 0.03), (0.075, 0.06, 0.07), n=8)
        ball("glass_violet", (k * 0.105, -0.235, 0.03), 0.035, n=6)
        for (a, b, r1, r2) in (((0.2, 0, 0.18), (0.42, 0, 0.3), 0.075, 0.055), ((0.42, 0, 0.3), (0.47, -0.05, 0.55), 0.055, 0.006)):
            tube("stone", (k * a[0], a[1], a[2]), (k * b[0], b[1], b[2]), r1, r2, 7)
    lathe("black", [(0.035, 0), (0.0005, 0.08)], (0, -0.225, -0.08), n=4)
    for i in range(5):
        box("black", ((i - 2) * 0.05, -0.222, -0.19), (0.011, 0.012, 0.09), bevel=0)
    settle(first, at, 0, size)


def top_at(u):
    """How high the opening is at this place."""
    points = OPENING[1:-1]
    for (a, h), (b, k) in zip(points, points[1:]):
        if a <= u <= b:
            return h + (k - h) * (u - a) / (b - a)
    return SPRING


def gate():
    y = -0.35
    for i in range(7):
        u = (i - 3) * 0.32
        tube("dark_steel", (u, y, 0.1), (u, y, top_at(u) - 0.03), 0.034, 0.034, 6)
        lathe("rust", [(0.034, 0), (0.05, -0.03), (0.0005, -0.13)], (u, y, 0.14), n=6)
    for h in (0.42, 0.95, 1.48, 1.98):
        half = HALF - 0.02 if h < SPRING else max(u for u in (i * 0.02 for i in range(56)) if top_at(u) > h)
        box("dark_steel", (0, y, h), (half * 2, 0.05, 0.075), bevel=0.01)
        for i in range(7):
            u = (i - 3) * 0.32
            if abs(u) < half:
                ball("rust", (u, y - 0.035, h), 0.032, n=5)


for name, build in (
    ("portal", lambda: portal(False)),
    ("hard_portal", lambda: portal(True)),
    ("gate", gate),
    ("passage", lambda: pane("light", WALL, OPENING, FACE + 0.035, 0.01)),
):
    start(has_stone=True)
    build()
    finish("dungeon/" + name)
