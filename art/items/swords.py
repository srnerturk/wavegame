"""The weapons of light. Each points up from the middle of its grip."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import *  # noqa: E402,F403


def grip(low, high):
    lathe("dark_leather", [(0.024, low), (0.03, (low + high) / 2), (0.024, high)], n=8)
    for i in range(4):
        ring("gold", (0, 0, mix(low, high, (i + 0.5) / 4)), 0.028, 0.005, n=8, sides=4)


def dawn():
    """A long sword with a sun for a guard."""
    grip(-0.12, 0.1)
    ball("gold", (0, 0, -0.155), 0.046, n=8)
    for k in (-1, 1):
        tube("gold", (0, 0, 0.125), (k * 0.17, 0, 0.16), 0.032, 0.022, 8)
        ball("gold", (k * 0.185, 0, 0.165), 0.034, n=8)
    ball("sunlight", (0, 0, 0.13), (0.045, 0.05, 0.045), n=8)
    blade("steel", [(0.05, 0.15), (0.045, 0.34), (0.001, 0.42)], 0.026)
    blade("light", [(0.036, 0.15), (0.058, 0.3), (0.05, 0.95), (0.001, 1.16)], 0.016)


def spear():
    """A slender shaft that ends in a long needle of light."""
    lathe("dark_leather", [(0.02, -0.55), (0.024, 0.0), (0.02, 0.62)], n=8)
    lathe("gold", [(0.0005, -0.68), (0.03, -0.57), (0.024, -0.52)], n=8)
    for z in (-0.12, 0.12, 0.6):
        ring("gold", (0, 0, z), 0.026, 0.01, n=8, sides=4)
    for k in (-1, 1):
        plate("steel", [(0.02 * k, 0.62), (0.13 * k, 0.74), (0.09 * k, 0.9), (0.075 * k, 0.77), (0.02 * k, 0.72)], 0.022)
    blade("light", [(0.02, 0.62), (0.05, 0.82), (0.028, 1.15), (0.001, 1.55)], 0.018)


def hammer():
    """A war hammer with a piece of the sun locked in its head."""
    lathe("dark_leather", [(0.028, -0.2), (0.03, 0.1), (0.026, 0.75)], n=8)
    lathe("gold", [(0.0005, -0.27), (0.045, -0.23), (0.032, -0.18)], n=8)
    for z in (0.14, 0.62):
        ring("gold", (0, 0, z), 0.034, 0.012, n=8, sides=4)
    ball("sunlight", (0, 0, 0.86), (0.1, 0.13, 0.1), n=10)
    for k in (-1, 1):
        box("dark_steel", (k * 0.16, 0, 0.86), (0.13, 0.2, 0.22), bevel=0.03)
        box("steel", (k * 0.255, 0, 0.86), (0.07, 0.26, 0.28), bevel=0.035)
        box("gold", (k * 0.215, 0, 0.86), (0.022, 0.27, 0.29), bevel=0.012)
    box("steel", (0, 0, 0.975), (0.24, 0.1, 0.04))
    box("steel", (0, 0, 0.745), (0.24, 0.1, 0.04))
    lathe("steel", [(0.045, 0.99), (0.0005, 1.13)], n=8)


def dagger():
    """One of a pair: a short, broad leaf of light between two hooked quillons."""
    lathe("dark_leather", [(0.022, -0.075), (0.028, 0.0), (0.022, 0.075)], n=8)
    for z in (-0.045, 0.0, 0.045):
        ring("gold", (0, 0, z), 0.026, 0.005, n=8, sides=4)
    ring("gold", (0, 0, -0.115), 0.03, 0.013, (PI / 2, 0, 0), n=10, sides=5)
    ball("sunlight", (0, 0, 0.1), (0.034, 0.04, 0.034), n=8)
    for k in (-1, 1):
        tube("gold", (0, 0, 0.095), (k * 0.095, 0, 0.105), 0.026, 0.018, 8)
        tube("gold", (k * 0.095, 0, 0.105), (k * 0.125, 0, 0.165), 0.018, 0.005, 6)
    blade("steel", [(0.04, 0.11), (0.034, 0.21), (0.001, 0.27)], 0.023)
    blade("light", [(0.028, 0.11), (0.05, 0.24), (0.04, 0.42), (0.001, 0.58)], 0.014)


# How the lash lies when nobody swings it: (sideways, height), in the plane of a blade's flat. A knight
# on guard holds that plane upright, so the lash rises from his fist and then sags towards the floor.
LASH = [(0.0, 0.16), (0.075, 0.36), (0.06, 0.57), (-0.08, 0.77), (-0.27, 0.93), (-0.43, 1.11), (-0.47, 1.31), (-0.42, 1.47), (-0.48, 1.6)]


def through_points(points, share):
    """A smooth way through (sideways, height) points."""
    at = min(share, 0.9999) * (len(points) - 1)
    i, s = int(at), at % 1
    before, a, b, after = (Vector(points[min(len(points) - 1, max(0, j))]) for j in (i - 1, i, i + 1, i + 2))
    x, z = 0.5 * (2 * a + (b - before) * s + (2 * before - 5 * a + 4 * b - after) * s**2 + (3 * a - before - 3 * b + after) * s**3)
    return Vector((x, 0, z))


def lash(spot, links, thick=0.036):
    """A chain of light along spot(share), and a bright barb at the end."""
    for i in range(links):
        begin, end = spot(i / links), spot((i + 1) / links)
        link = chain_link((end - begin).length)
        size = thick / 0.036
        turn = (end - begin).to_track_quat("Z", "Y").to_matrix().to_4x4() @ Matrix.Rotation(PI / 2 * (i % 2), 4, "Z")
        link.data.transform(Matrix.Translation(begin) @ turn @ Matrix.Diagonal((size, size, 1, 1)))
    tip = spot(1)
    ahead = (tip - spot(1 - 0.3 / links)).normalized()
    before = set(parts())
    chain_barb()
    for part in set(parts()) - before:
        part.data.transform(Matrix.Translation(tip) @ ahead.to_track_quat("Z", "Y").to_matrix().to_4x4())


def chain_link(along=1.0, colour="light"):
    """An oval link along z that reaches into its neighbours."""
    link = ring(colour, (0, 0, 0), 0.42, 0.19, n=12, sides=6)
    link.data.transform(Matrix.Translation((0, 0, along / 2)) @ Matrix.Diagonal((0.09, 0.09, along * 1.24, 1)) @ Matrix.Rotation(PI / 2, 4, "X"))
    return link


def chain_barb():
    lathe("sunlight", [(0.012, -0.03), (0.036, 0.03), (0.0005, 0.2)], n=4, sharp=5)
    for k in (-1, 1):
        tube("sunlight", (0, 0, 0.035), (0.085 * k, 0, -0.05), 0.017, 0.002, 5)


def whip_grip():
    grip(-0.13, 0.09)
    lathe("gold", [(0.0005, -0.215), (0.036, -0.175), (0.026, -0.13)], n=8)
    # A small thorned crown lets the lash go.
    lathe("gold", [(0.03, 0.085), (0.05, 0.12), (0.034, 0.16)], n=8)
    for i in range(4):
        a = i * PI / 2
        c, s = math.cos(a), math.sin(a)
        tube("steel", (0.04 * c, 0.04 * s, 0.12), (0.085 * c, 0.085 * s, 0.185), 0.013, 0.002, 6)


def whip():
    """A lash of links of light that ends in a barb."""
    whip_grip()
    lash(lambda share: through_points(LASH, share), 18)


if __name__ == "__main__":
    for make in (dawn, spear, hammer, dagger, whip, whip_grip, chain_link, chain_barb):
        start()
        make()
        finish("swords/" + make.__name__)
