"""The three swords. Each points up from the middle of its grip."""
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


if __name__ == "__main__":
    for make in (dawn, spear, hammer):
        start()
        make()
        finish("swords/" + make.__name__)
