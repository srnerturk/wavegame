"""Shapes for the special attacks. They are one unit in size: the game stretches them to the beam."""
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import *  # noqa: E402,F403

chance = random.Random(12)


def great_spear():
    """A spear as long as a room. It points along +X, its tip at the origin."""
    blade("light", [(0.02, -3.4), (0.62, -2.7), (0.4, -1.6), (0.17, -0.7), (0.001, 0)], 0.2)
    blade("glass_blue", [(0.05, -3.9), (0.85, -3.1), (0.1, -2.6)], 0.12)
    lathe("light", [(0.09, -3.2), (0.07, -6.5), (0.0005, -8.0)], n=8)
    for z, r in ((-3.7, 0.42), (-4.3, 0.32), (-4.9, 0.22)):
        ring("light", (0, 0, z), r, 0.035, n=24, sides=5)
    for part in parts():
        part.data.transform(Matrix.Rotation(PI / 2, 4, "Y"))


def crack(at, turn, long, wide, depth=0):
    """A jagged line that gets thinner and splits."""
    steps = max(3, int(long * 9))
    spots, way = [Vector(at)], turn
    for _ in range(steps):
        way = turn + chance.uniform(-0.55, 0.55)
        spots.append(spots[-1] + Vector((math.cos(way), math.sin(way))) * long / steps)
    verts, faces = [], []
    for i, spot in enumerate(spots):
        half = wide * (1 - i / steps) ** 0.8 * chance.uniform(0.7, 1.25)
        off = Vector((-math.sin(turn), math.cos(turn))) * half
        verts += [(*(spot + off), 0), (*(spot - off), 0)]
    for i in range(steps):
        faces.append((2 * i, 2 * i + 1, 2 * i + 3, 2 * i + 2))
    mesh("sunlight", verts, faces)
    if depth < 2:
        for i in range(1, steps - 1):
            if chance.random() < 0.45:
                crack(spots[i], turn + chance.choice((-1, 1)) * chance.uniform(0.5, 0.95), long * (1 - i / steps) * 0.6, wide * 0.55 * (1 - i / steps), depth + 1)


def cracks():
    for i in range(9):
        a = i * 2 * PI / 9 + chance.uniform(-0.15, 0.15)
        crack((0.06 * math.cos(a), 0.06 * math.sin(a)), a, chance.uniform(0.68, 0.9), 0.028)


for make in (great_spear, cracks):
    start()
    make()
    finish("effects/" + make.__name__)
