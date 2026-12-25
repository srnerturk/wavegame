"""What lies around the Frozen Ramparts: the foot of the castle and a snowed-in town deep below it,
with lights in a few windows. And the frozen lantern that the fight kindles."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from masonry import *  # noqa: E402,F403
from nave import FarStones  # noqa: E402

HALF_X, HALF_Y = 15.5, 10.5
# The mist swallows everything down there.
DEEP = -7.5
chance = random.Random(23)


def foot_of_the_castle():
    """The walls go on down into the mist, or the yard would float. Snow holds on a ledge here and there."""
    stones = FarStones("rampart_pale", 3)
    for wall, long in ((Wall((0, -HALF_Y, 0), (1, 0, 0), (0, -1, 0)), HALF_X), (Wall((HALF_X, 0, 0), (0, 1, 0), (1, 0, 0)), HALF_Y)):
        for row in range(8):
            top, tall = -1.2 - row * 0.8, 0.8
            out = 0.14 + row * 0.13
            u = -long - 0.2 - chance.uniform(0, 1)
            while u < long + out:
                wide = chance.uniform(1.0, 2.1)
                near = out + chance.uniform(0, 0.07)
                edges = [(u + 0.03, top - tall + 0.03), (u + wide - 0.03, top - tall + 0.03), (u + wide - 0.03, top - 0.02), (u + 0.03, top - 0.02)]
                stones.solid(wall.outline(edges, -0.3), wall.outline(edges, near), chance.uniform(0.55, 1.25))
                if chance.random() < 0.16:
                    sheet("snow", lambda s, t: tuple(wall.at(u + wide * s, top + 0.09 * math.sin(PI * s) * (1 - t), near - 0.08 + 0.16 * t)), 5, 2, 0.02)
                u += wide
        for u in range(int(-long) + 2, int(long), 6):  # buttresses break the long line
            for row, (high, far) in enumerate(((-1.7, 0.75), (-3.6, 1.15), (-5.4, 1.6))):
                low = high - 2.0
                edges = [(u - 0.45, low), (u + 0.45, low), (u + 0.45, high), (u - 0.45, high)]
                stones.solid(wall.outline(edges, 0), wall.outline(edges, far), 1.2 - 0.1 * row)
                sheet("snow", lambda s, t: tuple(wall.at(u - 0.5 + s, high + 0.1 * math.sin(PI * s), 0.1 + (far - 0.05) * t)), 4, 2, 0.03)
    stones.build()


def turned(x, y, turn, u, v, z):
    return (x + u * math.cos(turn) - v * math.sin(turn), y + u * math.sin(turn) + v * math.cos(turn), z)


def house(x, y, eaves, wide, deep, turn):
    """Only its upper floor and its roof show above the mist."""
    at = lambda u, v, z: turned(x, y, turn, u, v, z)
    a, b = wide / 2, deep / 2
    ridge = eaves + deep * 0.62
    walls = FarStones("rampart", 5)
    walls.solid([at(-a, -b, DEEP), at(a, -b, DEEP), at(a, b, DEEP), at(-a, b, DEEP)], [at(-a, -b, eaves), at(a, -b, eaves), at(a, b, eaves), at(-a, b, eaves)], 1.2)
    for k in (-1, 1):
        walls.solid([at(k * a - 0.05, -b, eaves), at(k * a + 0.05, -b, eaves), at(k * a + 0.05, b, eaves), at(k * a - 0.05, b, eaves)],
                    [at(k * a - 0.05, -0.05, ridge), at(k * a + 0.05, -0.05, ridge), at(k * a + 0.05, 0.05, ridge), at(k * a - 0.05, 0.05, ridge)], 1.2)
    chimney = chance.uniform(-0.6, 0.6) * a
    walls.solid([at(chimney + du, 0.35 + dv, eaves) for du, dv in ((-0.2, -0.2), (0.2, -0.2), (0.2, 0.2), (-0.2, 0.2))],
                [at(chimney + du, 0.35 + dv, ridge + 0.45) for du, dv in ((-0.2, -0.2), (0.2, -0.2), (0.2, 0.2), (-0.2, 0.2))], 1.3)
    walls.build()
    for k in (-1, 1):  # both slopes, heavy with snow
        sheet("snow", lambda s, t: at((s * 2 - 1) * (a + 0.25), k * (b + 0.3) * t, ridge + 0.1 - (ridge - eaves + 0.25) * t + 0.12 * math.sin(PI * t)), 6, 4, 0.12)
    for side, long, off in ((-1, wide, b), (1, deep, a)):
        for i in range(max(1, int(long / 1.1))):
            if chance.random() < 0.25:
                continue
            u = -long / 2 + 0.55 + i * 1.1
            for z in (eaves - 0.95, eaves - 2.3):
                corners = ((u - 0.16, z), (u + 0.16, z), (u + 0.16, z + 0.5), (u - 0.16, z + 0.5))
                spot = [at(p, -off - 0.03, h) if side < 0 else at(off + 0.03, p, h) for p, h in corners]
                mesh_pane(spot)


def mesh_pane(corners):
    """A lit window, wherever it looks to."""
    a, b, _, d = (Vector(p) for p in corners)
    sheet("window_glow", lambda s, t: tuple(a + (b - a) * s + (d - a) * t), 1, 1, 0.012)


def watchtower(x, y, r, top, has_hat=True):
    lathe("rampart", [(r * 1.12, DEEP), (r, top - 1.2), (r, top - 0.9), (r * 1.22, top - 0.5), (r * 1.22, top)], (x, y, 0), n=8, sharp=30)
    stones = FarStones("rampart_pale", 9)
    for i in range(8):
        a = (i + 0.5) * PI / 4
        at = lambda u, v, z: turned(x + r * 1.05 * math.cos(a), y + r * 1.05 * math.sin(a), a, u, v, z)
        foot = [at(u, v, top) for u, v in ((-0.12, -0.3), (0.12, -0.3), (0.12, 0.3), (-0.12, 0.3))]
        stones.solid(foot, [(p[0], p[1], top + 0.45) for p in foot], 1.2)
    stones.build()
    if has_hat:
        lathe("snow", [(r * 1.15, top + 0.35), (r * 0.8, top + 1.0), (r * 0.35, top + 1.9), (0.02, top + 2.7)], (x, y, 0), n=9, sharp=30)
    else:
        lathe("snow", [(r * 1.0, top), (r * 0.6, top + 0.2), (0.01, top + 0.28)], (x, y, 0), n=9)
    for a, z in ((-PI / 2, top - 2.0), (0, top - 3.4), (-PI / 4, top - 5.0)):
        across, out = (-math.sin(a), math.cos(a)), (math.cos(a), math.sin(a))
        mesh_pane([(x + out[0] * (r * 1.07) + across[0] * u, y + out[1] * (r * 1.07) + across[1] * u, h) for u, h in ((-0.13, z), (0.13, z), (0.13, z + 0.75), (-0.13, z + 0.75))])


def town_wall(points, top):
    """Winds from tower to tower."""
    stones = FarStones("rampart", 17)
    trim = FarStones("rampart_pale", 18)
    for (x0, y0), (x1, y1) in zip(points, points[1:]):
        long = math.dist((x0, y0), (x1, y1))
        turn = math.atan2(y1 - y0, x1 - x0)
        at = lambda u, v, z: turned(x0, y0, turn, u, v, z)
        stones.solid([at(u, v, DEEP) for u, v in ((0, -0.5), (long, -0.5), (long, 0.5), (0, 0.5))], [at(u, v, top) for u, v in ((0, -0.4), (long, -0.4), (long, 0.4), (0, 0.4))], 1.1)
        sheet("snow", lambda s, t: at(long * s, 0.45 * (t * 2 - 1), top + 0.12 * math.sin(PI * t)), 4, 3, 0.02)
        for i in range(int(long / 1.7)):
            u = 0.85 + i * 1.7
            trim.solid([at(u + du, dv, top) for du, dv in ((-0.42, -0.42), (0.42, -0.42), (0.42, -0.1), (-0.42, -0.1))],
                       [at(u + du, dv, top + 0.55) for du, dv in ((-0.42, -0.42), (0.42, -0.42), (0.42, -0.1), (-0.42, -0.1))], 1.2)
    stones.build()
    trim.build()


def far_town():
    foot_of_the_castle()
    for x, y, eaves, wide, deep, turn in (
        (-14.0, -15.0, -2.9, 3.4, 2.6, 0.12), (-9.6, -16.4, -2.4, 3.0, 2.6, -0.2), (-5.4, -15.2, -3.3, 3.0, 2.4, 0.1), (-0.6, -16.6, -2.5, 3.6, 2.8, 0.25),
        (4.2, -15.2, -3.1, 3.0, 2.4, -0.15), (8.8, -16.6, -2.6, 3.4, 2.8, 0.1), (13.4, -15.4, -3.2, 3.0, 2.6, 0.35),
        (-12.0, -20.4, -2.6, 3.4, 2.8, 0.4), (-3.4, -20.6, -2.2, 3.4, 2.8, -0.3), (5.8, -21.0, -2.6, 3.6, 3.0, 0.2), (18.6, -18.4, -2.8, 3.2, 2.8, 0.75),
        (20.0, -10.4, -2.9, 2.6, 3.2, 0.1), (21.2, -5.6, -2.5, 2.6, 3.2, -0.15), (20.0, -1.0, -3.2, 2.4, 3.0, 0.1), (21.4, 3.8, -2.5, 2.8, 3.2, 0.2), (20.2, 8.8, -3.0, 2.6, 3.2, -0.1),
        (25.6, -8.0, -2.4, 2.8, 3.2, 0.4), (25.8, 1.0, -2.6, 2.8, 3.2, -0.3),
    ):
        house(x, y, eaves, wide, deep, turn)
    rim = [(-21, -25), (-9, -27), (3, -26), (14, -27.5), (24, -22), (30, -11), (29, 1), (31, 12)]
    town_wall(rim, -1.4)
    for i, (x, y) in enumerate(rim):
        watchtower(x, y, 1.5, 0.6 if i % 2 else -0.4, i % 2 == 1)
    # Behind the keep and the western wall, higher than both.
    for x, y, r, top in ((-6, 17.5, 1.5, 9.5), (9, 19, 1.8, 11.0), (-22, 5, 1.6, 7.0), (-23, -6, 1.4, 5.4)):
        watchtower(x, y, r, top)


def frozen_lantern():
    """Stands on the battlements. Its light is made in the game, 0.82 above its foot."""
    lathe("dark_steel", [(0.13, 0), (0.12, 0.05), (0.05, 0.1), (0.035, 0.2), (0.035, 0.5), (0.07, 0.56), (0.15, 0.6), (0.15, 0.64)], n=6, sharp=30)
    for i in range(4):
        a = PI / 4 + i * PI / 2
        tube("dark_steel", (0.13 * math.cos(a), 0.13 * math.sin(a), 0.63), (0.13 * math.cos(a), 0.13 * math.sin(a), 0.99), 0.013, 0.013, 5)
    lathe("dark_steel", [(0.17, 0.98), (0.15, 1.03), (0.05, 1.12), (0.02, 1.2)], n=6, sharp=30)
    lathe("wax", [(0.045, 0.64), (0.045, 0.74), (0.01, 0.745)], n=7)
    lathe("snow", [(0.175, 1.01), (0.15, 1.08), (0.07, 1.16), (0.0005, 1.2)], n=8)
    lathe("snow", [(0.2, 0), (0.15, 0.06), (0.05, 0.1)], n=8)
    for a in (0.2, 1.5, 2.6, 3.9, 5.2):
        long = chance.uniform(0.1, 0.24)
        lathe("icicle", [(0.022, 0), (0.012, -long * 0.5), (0.0005, -long)], (0.165 * math.cos(a), 0.165 * math.sin(a), 0.99), n=5)


if __name__ == "__main__":
    for name, build in (("far_town", far_town), ("frozen_lantern", frozen_lantern)):
        start(has_stone=True)
        build()
        finish("dungeon/" + name)
