"""An arrow in flight. It points up here; the scene lays it down."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import *  # noqa: E402,F403

start()
tube("wood", (0, 0, -0.45), (0, 0, 0.3), 0.026, 0.026, 6)
lathe("ember", [(0.075, 0.27), (0.05, 0.36), (0.0005, 0.52)], n=6)
ring("ember", (0, 0, 0.2), 0.03, 0.016, n=8, sides=4)
for i in range(3):
    plate("bone", [(0.02, -0.46), (0.09, -0.5), (0.09, -0.34), (0.02, -0.24)], 0.012, turn=(0, 0, i * 2 * PI / 3), bevel=0)
finish("arrow")
