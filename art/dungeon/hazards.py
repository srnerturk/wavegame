"""What hurts. The red warnings on the floor belong to the scenes, not to the models."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from masonry import *  # noqa: E402,F403

SPOTS = [(x * 0.8, y * 0.8) for x in (-1, 0, 1) for y in (-1, 0, 1)]


def grate():
    """An iron plate with a dark hole for every stake. Flat, so the warning lies on top of it."""
    box("mail", (0, 0, 0.0), (2.4, 2.4, 0.04), bevel=0.01)
    for k in (-1, 1):
        box("dark_steel", (k * 1.16, 0, 0.008), (0.08, 2.4, 0.05), bevel=0.008)
        box("dark_steel", (0, k * 1.16, 0.008), (2.4, 0.08, 0.05), bevel=0.008)
        box("dark_steel", (k * 0.4, 0, 0.006), (0.05, 2.24, 0.045), bevel=0.006)
        box("dark_steel", (0, k * 0.4, 0.006), (2.24, 0.05, 0.045), bevel=0.006)
    for x, y in SPOTS:
        lathe("black", [(0.2, 0.0), (0.2, 0.026)], (x, y, 0), n=10)
        ring("rust", (x, y, 0.022), 0.2, 0.014, n=10, sides=4)
    for x in (-1.16, 1.16):
        for y in (-1.16, 1.16):
            ball("rust", (x, y, 0.03), (0.05, 0.05, 0.014), n=6)


def stakes():
    for i, (x, y) in enumerate(SPOTS):
        turn = (0, 0, i)
        lathe("dark_steel", [(0.15, 0.0), (0.155, 0.1), (0.115, 0.32)], (x, y, 0), turn, n=6, sharp=20)
        lathe("steel", [(0.115, 0.32), (0.0005, 0.72)], (x, y, 0), turn, n=6, sharp=20)
        ring("rust", (x, y, 0.13), 0.15, 0.025, turn, n=6, sides=4)


def fire_gargoyle():
    """Its mouth is where the flames come from: 0.6 metres up, looking along +X."""
    trim = Stones("stone_pale", 31)
    trim.solid([(-0.24, -0.46, 0.0), (0.16, -0.46, 0.0), (0.16, 0.46, 0.0), (-0.24, 0.46, 0.0)],
               [(-0.24, -0.36, 0.22), (0.08, -0.36, 0.22), (0.08, 0.36, 0.22), (-0.24, 0.36, 0.22)], 0.9)
    trim.solid([(-0.24, -0.4, 0.22), (-0.24, 0.4, 0.22), (-0.24, 0.4, 0.95), (-0.24, -0.4, 0.95)],
               [(-0.12, -0.34, 0.22), (-0.12, 0.34, 0.22), (-0.12, 0.34, 0.9), (-0.12, -0.34, 0.9)], 0.8)
    trim.build()
    first = len(parts())
    gargoyle_head((0, 0, 0), 1.25)
    settle(first, (-0.03, 0, 0.68), PI / 2)
    # Soot where the fire has licked the stone.
    ring("black", (0.2, 0, 0.585), 0.13, 0.03, (0, PI / 2, 0), n=10, sides=4)


def fire_bar():
    """Burning iron balls on chains that a turning axle keeps in the air."""
    ring("dark_steel", (0, 0, 0.6), 0.42, 0.05, n=12, sides=4)
    for k in (-1, 1):
        chain((k * 0.45, 0, 0.6), (k * 3.0, 0, 0.6), 0.07)
        for x in (0.8, 1.4, 2.0, 2.6, 3.0):
            ball("ember", (k * x, 0, 0.6), 0.22, n=8)
            ring("dark_steel", (k * x, 0, 0.6), 0.225, 0.028, (0, 0, 0), n=10, sides=4)
            ring("dark_steel", (k * x, 0, 0.6), 0.225, 0.028, (PI / 2, 0, 0), n=10, sides=4)
        for i in range(5):
            a = i * 2 * PI / 5
            lathe("rust", [(0.04, 0), (0.0005, 0.12)], (k * 3.0, 0.2 * math.cos(a), 0.6 + 0.2 * math.sin(a)), (-math.atan2(math.cos(a), math.sin(a)), 0, 0), n=5)


for name, build in (("grate", grate), ("stakes", stakes), ("fire_gargoyle", fire_gargoyle), ("fire_bar", fire_bar)):
    start(has_stone=True)
    build()
    finish("dungeon/" + name)
