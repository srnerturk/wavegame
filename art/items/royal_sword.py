"""The sword of the last king: broad, too long for one hand, half a sun for a guard and a wide point like that
of a headsman. It points up from the middle of its grip, like the weapons in swords.py."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import *  # noqa: E402,F403


def grip():
    lathe("bordeaux_dark", [(0.022, -0.2), (0.028, -0.04), (0.023, 0.1)], n=8)
    for z in (-0.17, -0.09, -0.01, 0.07):
        ring("dead_gold", (0, 0, z), 0.027, 0.006, n=8, sides=4)
    lathe("dead_gold", [(0.0005, -0.31), (0.03, -0.285), (0.05, -0.25), (0.03, -0.21), (0.022, -0.19)], n=8, sharp=25)


def guard():
    """A sun that sets on the blade. The outer ray on one side is gone."""
    lathe("dead_gold", [(0.085, -0.026), (0.092, 0.0), (0.085, 0.026)], (0, 0, 0.115), (PI / 2, 0, 0), n=14, arc=(0, PI))
    box("dead_gold", (0, 0, 0.112), (0.36, 0.05, 0.034), bevel=0.01)
    for k in (-1, 1):
        lathe("dead_gold", [(0.022, -0.01), (0.032, 0.02), (0.0005, 0.12)], (0.17 * k, 0, 0.112), (0, k * 1.15, 0), n=6, sharp=20)
        for a, long in ((0.42, 0.13), (0.85, 0.1)):
            if k < 0 and a < 0.5:
                long = 0.045
            c, s = math.cos(a) * k, math.sin(a)
            tip = 0.0 if long > 0.05 else 0.012
            outline = [(0.08, -0.02), (0.08 + long, -tip), (0.08 + long, tip), (0.08, 0.02)]
            plate("dead_gold", [(x * c - z * s * k, x * s + z * abs(c)) for x, z in outline], 0.026, (0, 0, 0.115), bevel=0)
    ball("candle", (0, 0, 0.135), (0.032, 0.044, 0.032), n=8)


def steel():
    blade("parade_steel", [(0.062, 0.12), (0.056, 0.3), (0.05, 0.8), (0.064, 1.18), (0.082, 1.36), (0.0005, 1.58)], 0.016)
    blade("steel", [(0.069, 0.16), (0.063, 0.3), (0.057, 0.8), (0.071, 1.18), (0.092, 1.37), (0.0005, 1.61)], 0.007)
    # A groove of old gold, with a last thread of the stolen light in it.
    blade("dead_gold", [(0.02, 0.18), (0.017, 0.5), (0.0005, 0.86)], 0.0215)
    blade("window_glow", [(0.006, 0.2), (0.005, 0.4), (0.0005, 0.62)], 0.0245)


start()
for part in (grip, guard, steel):
    part()
finish("swords/royal")
