"""The crown of light that floats above an elite enemy."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import *  # noqa: E402,F403

POINTS = 6

start()
lathe("gold", [(0.2, 0), (0.21, 0.02), (0.2, 0.07), (0.185, 0.07), (0.185, 0)], n=24)
for i in range(POINTS):
    a = 2 * PI * i / POINTS
    at = (0.195 * math.cos(a), 0.195 * math.sin(a))
    plate("gold", [(-0.075, 0), (0.075, 0), (0.02, 0.09), (0, 0.17), (-0.02, 0.09)], 0.018, (*at, 0.06), (0, 0, a + PI / 2), 0)
    ball("sunlight", (*at, 0.245), 0.026, n=8)
    ball("ruby" if i % 2 else "silver", (0.212 * math.cos(a), 0.212 * math.sin(a), 0.04), 0.022, n=6)
finish("crown")
