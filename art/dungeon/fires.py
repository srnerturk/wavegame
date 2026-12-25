"""Iron baskets and bowls for the golden fires that light the rooms."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from masonry import *  # noqa: E402,F403


def basket():
    """An iron fire basket on three legs, no wider than bodies can come to the wall."""
    for i in range(3):
        a = i * 2 * PI / 3 + PI / 2
        foot, knee, rim = ((r * math.cos(a), r * math.sin(a), z) for r, z in ((0.24, 0.0), (0.1, 0.42), (0.2, 0.86)))
        tube("dark_steel", foot, knee, 0.022, 0.026, 5)
        tube("dark_steel", knee, rim, 0.026, 0.02, 5)
    ring("dark_steel", (0, 0, 0.42), 0.11, 0.02, n=12, sides=5)
    bowl(0.62)


def bowl(low):
    lathe("dark_steel", [(0.05, low), (0.17, low + 0.06), (0.235, low + 0.2), (0.25, low + 0.27), (0.22, low + 0.27), (0.19, low + 0.17)], n=12)
    ring("dead_gold", (0, 0, low + 0.25), 0.245, 0.016, n=12, sides=4)
    coals = random.Random(4)
    for i in range(6):
        a, r = i * 2.4, 0.055 * math.sqrt(i)
        ball("candle" if i % 3 else "black", (r * math.cos(a), r * math.sin(a), low + 0.2 + coals.uniform(0, 0.03)), coals.uniform(0.06, 0.085), n=5)


for name, build in (("fire_basket", basket), ("fire_bowl", lambda: bowl(0.0))):
    start()
    build()
    finish("dungeon/" + name)
