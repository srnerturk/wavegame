"""The cursed chest: an iron-bound coffer with a skull for a lock. Its lid is a model of its own."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import *  # noqa: E402,F403

HALF_LONG, HALF_DEEP, TALL = 0.62, 0.4, 0.5
SLATS = 7
BANDS = (-0.4, 0.4)


def coffer():
    for i in range(3):
        box("wood" if i % 2 else "wood_dark", (0, 0, 0.14 + i * 0.155), (HALF_LONG * 2, HALF_DEEP * 2, 0.145), bevel=0.02)
    box("black", (0, 0, TALL + 0.01), (HALF_LONG * 2 - 0.12, HALF_DEEP * 2 - 0.12, 0.05), bevel=0)
    # What lies inside is seen only once the lid is up.
    ball("glass_violet", (0, 0, TALL + 0.02), (0.42, 0.22, 0.05), n=16)
    for x in (*BANDS, -HALF_LONG, HALF_LONG):
        box("dark_steel", (x, 0, 0.28), (0.09, HALF_DEEP * 2 + 0.05, 0.47), bevel=0.012)
        for z in (0.12, 0.28, 0.44):
            ball("rust", (x, -HALF_DEEP - 0.03, z), 0.024, n=6)
    for x in (-1, 1):
        for y in (-1, 1):
            lathe("dark_steel", [(0.05, 0), (0.085, 0.05), (0.06, 0.12)], (x * HALF_LONG, y * HALF_DEEP, 0), n=8)
        ring("rust", (x * (HALF_LONG + 0.07), 0, 0.3), 0.09, 0.018, (0, PI / 2, 0), n=12)


def lid():
    """Hinged along its back edge, which is the middle of the model."""
    middle, radius = -HALF_DEEP, HALF_DEEP
    for i in range(SLATS):
        a = PI * (i + 0.5) / SLATS
        at = (0, middle + math.cos(a) * radius * 0.94, math.sin(a) * radius * 0.72 + 0.02)
        slope = math.atan2(math.cos(a) * 0.72, -math.sin(a))
        box("wood" if i % 2 else "wood_dark", at, (HALF_LONG * 2, 0.2, 0.07), (slope, 0, 0), bevel=0.012)
    for x in (*BANDS, -HALF_LONG, HALF_LONG):
        points = [(x, middle + math.cos(PI * i / 8) * (radius + 0.02), math.sin(PI * i / 8) * radius * 0.8 + 0.02) for i in range(9)]
        for a, b in zip(points, points[1:]):
            tube("dark_steel", a, b, 0.05, 0.05, 6)
    for x in (-HALF_LONG + 0.03, HALF_LONG - 0.03):
        plate("wood_dark", [(math.cos(PI * i / 8) * radius * 0.95, math.sin(PI * i / 8) * radius * 0.72) for i in range(9)], 0.05, (x, middle, 0.02), (0, 0, PI / 2), 0)
    skull((0, middle * 2 - 0.06, 0.02))


def skull(at):
    x, y, z = at
    ball("bone", (x, y, z + 0.06), (0.15, 0.11, 0.14), n=12)
    box("bone", (x, y - 0.03, z - 0.08), (0.15, 0.12, 0.1), bevel=0.02)
    for k in (-1, 1):
        ball("black", (x + k * 0.058, y - 0.085, z + 0.05), (0.042, 0.035, 0.04), n=8)
        ball("glass_violet", (x + k * 0.058, y - 0.108, z + 0.05), 0.02, n=6)
        tube("bone", (x + k * 0.12, y, z + 0.13), (x + k * 0.25, y - 0.02, z + 0.21), 0.04, 0.028, 7)
        tube("bone", (x + k * 0.25, y - 0.02, z + 0.21), (x + k * 0.27, y - 0.05, z + 0.34), 0.028, 0.004, 7)
    for i in range(4):
        box("black", (x + (i - 1.5) * 0.034, y - 0.092, z - 0.09), (0.007, 0.008, 0.06), bevel=0)


for name, build in (("chest", coffer), ("chest_lid", lid)):
    start()
    build()
    finish("dungeon/" + name)
