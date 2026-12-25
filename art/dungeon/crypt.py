"""The crypt under the cathedral: a long burial vault, and the hall of the one who digs the graves."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from masonry import *  # noqa: E402,F403
from nave import FarStones  # noqa: E402

HIGH, LOW = 4.3, 0.9
# Half the way out, and how much of the wall its frame takes.
DOOR_HALF, DOOR_SPRING, DOOR_RISE, FACE = 1.6, 1.25, 1.55, 0.2
FRAME_HALF, FRAME_TOP = 2.3, 3.5
chance = random.Random(7)


def flat(stones, wall, u0, u1, low, high, out, tone=1.0, cut=0.03, back=-0.02):
    stones.solid(wall.outline([(u0, low), (u1, low), (u1, high), (u0, high)], back),
                 wall.outline([(u0 + cut, low + cut), (u1 - cut, low + cut), (u1 - cut, high - cut), (u0 + cut, high - cut)], out), tone, 0.08)


# --- what lies around in a grave -----------------------------------------------------------------

def skull(at, turn=0.0, size=1.0):
    first = len(parts())
    ball("old_bone", (0, 0.02, 0.12), (0.1, 0.125, 0.1), n=8)
    box("old_bone", (0, -0.065, 0.045), (0.11, 0.1, 0.09), bevel=0.018)
    for k in (-1, 1):
        ball("black", (k * 0.043, -0.09, 0.115), (0.03, 0.028, 0.03), n=6)
    lathe("black", [(0.014, 0), (0.0005, 0.03)], (0, -0.114, 0.07), n=3)
    settle(first, at, turn, size)


def bone(begin, end, thick=0.022):
    begin, end = Vector(begin), Vector(end)
    tube("old_bone", begin, end, thick, thick, 5)
    for tip in (begin, end):
        ball("old_bone", tip, thick * 1.7, n=5)


def urn(at, size=1.0, tone="crypt_pale"):
    lathe(tone, [(0.09 * size, 0), (0.07 * size, 0.03 * size), (0.16 * size, 0.17 * size), (0.15 * size, 0.27 * size), (0.07 * size, 0.34 * size), (0.1 * size, 0.38 * size)], at, n=10)


class Roots:
    """Roots as one part: each a line that wanders and grows thin."""

    SIDES = 5

    def __init__(self):
        self.verts, self.faces = [], []

    def grow(self, at, way, long, thick, wander=0.35, branches=2, droop=0.25):
        at, way = Vector(at), Vector(way).normalized()
        steps = max(4, round(long / 0.16))
        first = len(self.verts)
        for i in range(steps + 1):
            share = i / steps
            side = way.orthogonal().normalized()
            across = way.cross(side)
            r = thick * (1 - share) ** 0.8 + 0.004
            for s in range(self.SIDES):
                a = 2 * PI * s / self.SIDES
                self.verts.append(tuple(at + side * math.cos(a) * r + across * math.sin(a) * r))
            if i and branches and i < steps - 2 and chance.random() < branches / steps * 1.6:
                turn = Vector([chance.uniform(-1, 1) for _ in range(3)])
                self.grow(at, way + turn * 0.8, long * (1 - share) * 0.6, r * 0.65, wander, 0, droop)
                # What the branch added must not come between the rings of this root.
                return self._go_on(at, way, long * (1 - share), r, wander, droop, first, i)
            at = at + way * long / steps
            way = (way + Vector([chance.uniform(-wander, wander) for _ in range(3)]) + Vector((0, 0, -droop * 0.3))).normalized()
        self._close(first, steps)

    def _go_on(self, at, way, long, thick, wander, droop, first, rings):
        self._close(first, rings)
        self.grow(at, way, long, thick, wander, 0, droop)

    def _close(self, first, steps):
        n = self.SIDES
        for i in range(steps):
            a = first + i * n
            self.faces += [(a + s, a + (s + 1) % n, a + n + (s + 1) % n, a + n + s) for s in range(n)]

    def build(self):
        if self.verts:
            mesh("root", self.verts, self.faces, sharp=70)


def rough(x, y, seed=0.0):
    """Uneven, but the same every time."""
    return (math.sin(x * 2.1 + seed) * math.cos(y * 2.7 - seed * 1.3) + 0.5 * math.sin(x * 5.3 - y * 4.1 + seed * 2)
            + 0.3 * math.sin(x * 9.7 + y * 8.3 + seed)) / 1.8


def heap(x, y, half_x, half_y, high, seed, colour="earth_pale", turn=0.0):
    """Earth that somebody has thrown up with a shovel. It never spreads beyond its half sizes."""
    first = len(parts())
    around, rings = 26, 7
    verts, faces = [], []
    for j in range(rings):
        share = j / (rings - 1)
        for i in range(around):
            a = 2 * PI * i / around
            r = (1 - share) * (0.9 + 0.1 * rough(math.cos(a) * 2, math.sin(a) * 2, seed)) + 0.001
            px, py = r * math.cos(a), r * math.sin(a)
            z = high * (1 - r ** 1.5) * (1 + 0.16 * rough(px * 3, py * 3, seed)) if j else -0.03
            verts.append((px * half_x, py * half_y, z))
    for j in range(rings - 1):
        for i in range(around):
            k = (i + 1) % around
            faces.append((j * around + i, j * around + k, (j + 1) * around + k, (j + 1) * around + i))
    faces.append(tuple((rings - 1) * around + i for i in range(around)))
    mesh(colour, verts, faces, sharp=50)
    clods = Stones("earth", int(seed * 10) + 3)
    clods.SOFT = 0.02
    for _ in range(int(9 + half_x * half_y * 9)):
        a, r = chance.uniform(0, 2 * PI), chance.uniform(0.3, 0.88)
        size = chance.uniform(0.05, 0.13)
        cx, cy = r * math.cos(a) * half_x * 0.92, r * math.sin(a) * half_y * 0.92
        cz = high * (1 - r ** 1.5) - size * 0.3
        spin = chance.uniform(0, 1.5)
        ring_of = lambda s, z: [(cx + s * math.cos(spin + q * PI / 2.5), cy + s * math.sin(spin + q * PI / 2.5), z) for q in range(5)]
        clods.solid(ring_of(size, cz), ring_of(size * 0.6, cz + size), 1.5, 0.35)
    clods.build()
    settle(first, (x, y, 0), turn)


# --- walls ---------------------------------------------------------------------------------------

def lay_out(half_x, half_y):
    global HALF_X, HALF_Y, NORTH, WEST, SOUTH_IN, SOUTH_OUT, EAST_IN, EAST_OUT
    HALF_X, HALF_Y = half_x, half_y
    NORTH = Wall((0, HALF_Y, 0), (1, 0, 0), (0, -1, 0))
    WEST = Wall((-HALF_X, 0, 0), (0, 1, 0), (1, 0, 0))
    SOUTH_IN = Wall((0, -HALF_Y, 0), (1, 0, 0), (0, 1, 0))
    SOUTH_OUT = Wall((0, -HALF_Y - 0.5, 0), (1, 0, 0), (0, -1, 0))
    EAST_IN = Wall((HALF_X, 0, 0), (0, 1, 0), (-1, 0, 0))
    EAST_OUT = Wall((HALF_X + 0.5, 0, 0), (0, 1, 0), (1, 0, 0))


def core(wall, begin, end, low, high):
    corners = [wall.at(u, h, d) for d in (-0.5, -0.02) for u, h in ((begin, low), (end, low), (end, high), (begin, high))]
    mesh("earth", corners, [(0, 1, 2, 3), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)])


def high_wall(stones, wall, begin, end, low=0.0, top=HIGH):
    dark = lambda _u, h: 1.15 - 0.16 * h
    wall.face(stones, begin, end, low, top, depth=0.07, course=0.43, tone=dark, ragged=0.3)
    core(wall, begin, end, low - (0.3 if low == 0 else 0), top - 0.3)


def end_of_wall(stones, x, y, along, out, long=0.5):
    """What one sees of a tall wall where it ends at a low one."""
    side = Wall((x, y, 0), along, out)
    side.face(stones, 0, long, -2.4, HIGH - 0.35, depth=0.05, course=0.43, tone=lambda _u, h: max(0.05, min(0.95, 0.75 + h * 0.3)))
    core(side, 0, long, -2.4, HIGH - 0.4)


def ground_above(wall, begin, end, top=HIGH):
    """The earth that the vault was dug into hangs over its walls."""
    long = end - begin
    def shape(a, b):
        u = begin + long * a
        lump = rough(u * 1.3, b * 2, wall.origin.x)
        return tuple(wall.at(u, top - 0.42 + (0.62 + 0.3 * lump) * math.sin(b * PI * 0.62) , 0.16 + 0.1 * lump - 1.5 * b))
    sheet("earth", shape, max(6, int(long * 3.2)), 6, 0.03)


def hanging_roots(roots, wall, begin, end, top=HIGH, every=1.2):
    u = begin + 0.4
    while u < end - 0.3:
        long = chance.uniform(0.5, 1.9)
        roots.grow(wall.at(u, top - 0.15, 0.1), wall.out * 0.25 + Vector((0, 0, -1)), long, chance.uniform(0.025, 0.055), 0.28)
        u += chance.uniform(0.5, 1.5) * every


def pier(stones, trim, wall, u, top=3.35, half=0.34):
    """A pillar in the wall. The vault that it carried has fallen: only the first stones of its ribs are left."""
    flat(trim, wall, u - half - 0.1, u + half + 0.1, 0, 0.34, 0.5, 0.95, 0.02)
    flat(trim, wall, u - half - 0.04, u + half + 0.04, 0.34, 0.5, 0.44, 1.1, 0.04)
    h, i = 0.5, 0
    while h < top - 0.02:
        tall = min(chance.uniform(0.42, 0.6), top - h)
        if top - h - tall < 0.2:
            tall = top - h
        flat(stones, wall, u - half, u + half, h + 0.005, h + tall - 0.005, 0.36, 1.1 - 0.1 * h, 0.02)
        h, i = h + tall, i + 1
    flat(trim, wall, u - half - 0.06, u + half + 0.06, top, top + 0.14, 0.44, 1.1, 0.02)
    flat(trim, wall, u - half - 0.14, u + half + 0.14, top + 0.14, top + 0.32, 0.52, 1.15, 0.05)
    # Ribs: one out into the room and one to each side, broken off after a few stones.
    for side, count in ((0, chance.choice((2, 3))), (-1, chance.choice((1, 2, 3))), (1, chance.choice((2, 3)))):
        def ring_at(a):
            out, up = 2.6 * (1 - math.cos(a)), 2.6 * math.sin(a)
            h = top + 0.3 + up
            if side:
                begin, end = sorted((u + side * (out - 0.05), u + side * (out + 0.27)))
                return [wall.at(begin, h, 0.02), wall.at(end, h, 0.02), wall.at(end, h, 0.36), wall.at(begin, h, 0.36)]
            return [wall.at(u - 0.17, h, out + 0.06), wall.at(u + 0.17, h, out + 0.06), wall.at(u + 0.13, h, out + 0.42), wall.at(u - 0.13, h, out + 0.42)]
        for k in range(count):
            ragged = 0.1 if k == count - 1 else 0.0
            front = ring_at((k + 1) * 0.13 - 0.008)
            front = [p + Vector((0, 0, ragged * chance.uniform(-1, 0.6))) for p in front]
            trim.solid(ring_at(k * 0.13), front, 0.95, 0.12)


def niche(trim, wall, u, low, half, spring, rise, deep=0.32, sill=True):
    """An opening in the wall with a frame of worn stones, and the dark behind it."""
    inner = pointed(half, spring, rise, 5)
    outer = pointed(half + 0.17, spring, rise + 0.2, 5)
    arch(trim, wall, (u, low), inner, outer, 0.0, deep, 1.05)
    if sill:
        flat(trim, wall, u - half - 0.24, u + half + 0.24, low - 0.15, low, deep + 0.1, 1.2, 0.03)
    pane("black", wall, shifted(inner, u, low), 0.066)


def sleeper(wall, u, h, half, kind):
    """Somebody who was laid to rest here long ago."""
    along = wall.along
    turn = math.atan2(along.y, along.x)
    head = -half + 0.26
    skull(wall.at(u + head, h, 0.22), wall.turn() + chance.uniform(-0.5, 0.5), 0.95)
    if kind == "shroud":
        first = len(parts())
        ball("shroud", (0.12, 0, 0.07), (0.34, 0.12, 0.13), n=8)
        ball("shroud", (0.62, 0, 0.055), (0.5, 0.1, 0.1), n=8)
        for x in (-0.05, 0.3, 0.72):
            ring("rag", (x, 0, 0.05), 0.105, 0.016, (0, PI / 2, 0), n=9, sides=4)
        settle(first, wall.at(u + head + 0.28, h, 0.21), turn)
    else:
        for i in range(5):
            ring("old_bone", wall.at(u + head + 0.26 + i * 0.075, h + 0.06, 0.2), 0.085 - i * 0.006, 0.011, (0, PI / 2, turn), (1, 0.8, 1), n=8, sides=3)
        bone(wall.at(u + head + 0.18, h + 0.05, 0.2), wall.at(u + head + 0.72, h + 0.05, 0.2), 0.018)
        for k in (-1, 1):
            bone(wall.at(u + head + 0.76, h + 0.03, 0.2 + k * 0.06), wall.at(u + half - 0.2, h + 0.03, 0.2 + k * 0.08), 0.02)
        bone(wall.at(u + head + 0.25, h + 0.03, 0.32), wall.at(u + head + 0.75, h + 0.02, 0.33), 0.016)


def beds(trim, wall, u, half):
    """Two graves in the wall, one above the other."""
    for i, h in enumerate((0.52, 1.9)):
        niche(trim, wall, u, h, half, 0.5, 0.36, 0.3)
        sleeper(wall, u, h, half, "shroud" if (i + int(u * 3)) % 2 else "bones")
    urn(wall.at(u + half - 0.12, 0.52, 0.27), 0.6)


def bone_wall(trim, wall, u, half):
    """Skulls in rows between the ends of long bones."""
    niche(trim, wall, u, 0.5, half, 1.35, 0.85, 0.34)
    for row in range(6):
        h = 0.52 + row * 0.3
        wide = half - 0.1 if h < 1.7 else half - 0.1 - (h - 1.6) * 0.75
        count = int(wide * 2 / (0.235 if row % 2 else 0.1))
        for i in range(count):
            x = u - wide + (i + 0.5) * wide * 2 / count
            if row % 2:
                if chance.random() < 0.9:
                    skull(wall.at(x, h, 0.17 + chance.uniform(-0.02, 0.03)), wall.turn() + chance.uniform(-0.25, 0.25), chance.uniform(0.95, 1.08))
            else:
                for k in (0, 1):
                    ball("old_bone", wall.at(x + 0.02 * k, h + 0.05 + k * 0.12, 0.2 + chance.uniform(-0.02, 0.03)), (0.048, 0.05, 0.05), n=5)


def mourner(trim, wall, u, half, is_broken):
    """A stone figure in a hood. Time has taken the head of some."""
    niche(trim, wall, u, 0.5, half, 1.6, 0.8, 0.34)
    first = len(parts())
    lathe("crypt_pale", [(0.25, 0), (0.25, 0.1), (0.2, 0.12)], n=8, sharp=30)
    folds = 18
    verts, faces = [], []
    for j, (r, z) in enumerate(((0.21, 0.12), (0.19, 0.35), (0.155, 0.75), (0.15, 1.0), (0.185, 1.2), (0.15, 1.32), (0.07, 1.38))):
        for i in range(folds):
            a = 2 * PI * i / folds
            fold = 1 + (0.09 if i % 2 else -0.06) * (1 - j / 6)
            verts.append((r * fold * math.cos(a), r * fold * 0.72 * math.sin(a), z))
    for j in range(6):
        for i in range(folds):
            k = (i + 1) % folds
            faces.append((j * folds + i, j * folds + k, (j + 1) * folds + k, (j + 1) * folds + i))
    faces.append(tuple(6 * folds + i for i in range(folds)))
    mesh("crypt_pale", verts, faces, sharp=50)
    for k in (-1, 1):
        tube("crypt_pale", (k * 0.18, 0, 1.22), (k * 0.17, -0.1, 0.98), 0.062, 0.058, 7)
        tube("crypt_pale", (k * 0.17, -0.1, 0.98), (k * 0.02, -0.17, 1.1), 0.055, 0.035, 7)
    if is_broken:
        lathe("crypt_stone", [(0.07, 1.36), (0.05, 1.42), (0.0005, 1.4)], n=7, sharp=10)
        ball("crypt_pale", (0.33, -0.1, 0.1), (0.11, 0.12, 0.13), (0.6, 1.2, 0), 9)
    else:
        lathe("crypt_pale", [(0.12, 1.3), (0.15, 1.42), (0.14, 1.56), (0.08, 1.68), (0.0005, 1.74)], (0, 0.0, 0), scale=(1, 0.95, 1), n=11)
        ball("black", (0, -0.095, 1.49), (0.085, 0.06, 0.11), n=8)
        ball("crypt_pale", (0, -0.1, 1.45), (0.05, 0.045, 0.075), n=7)
    settle(first, wall.at(u, 0.5, 0.24), wall.turn(), 1.06)


def bays_on(trim, wall, ends, kinds):
    for (begin, end), kind in zip(zip(ends, ends[1:]), kinds):
        u, half = (begin + end) / 2, (end - begin) / 2 - 0.62
        if kind == "beds":
            beds(trim, wall, u, min(half, 1.15))
        elif kind == "bones":
            bone_wall(trim, wall, u, min(half, 0.95))
        elif kind in ("mourner", "broken"):
            mourner(trim, wall, u, 0.52, kind == "broken")


def low_wall(stones, inside, outside, begin, end):
    inside.face(stones, begin, end, 0.0, LOW - 0.12, course=0.39)
    outside.face(stones, begin, end, -2.4, LOW - 0.12, tone=lambda _u, h: max(0.02, min(1.0, 0.75 + h * 0.35)))
    u = begin
    while u < end - 0.01:
        wide = chance.uniform(0.7, 1.4)
        if end - u - wide < 0.5:
            wide = end - u
        foot, top = LOW - 0.12, LOW - chance.uniform(0, 0.03)
        ring_of = lambda cut, h: [inside.at(u + 0.01 + cut, h, 0.05 - cut), inside.at(u + wide - 0.01 - cut, h, 0.05 - cut),
                                  inside.at(u + wide - 0.01 - cut, h, cut - 0.55), inside.at(u + 0.01 + cut, h, cut - 0.55)]
        stones.solid(ring_of(0, foot), ring_of(0.03, top), 1.25)
        u += wide


def on_low_wall(inside, begin, end, taken):
    """Skulls, urns and bones that found no other place."""
    u, i = begin + 0.8, 0
    while u < end - 0.5:
        if all(abs(u - t) > 0.65 for t in taken):
            at = inside.at(u, LOW - 0.02, -0.25)
            kind = i % 3
            if kind == 0:
                skull(at, inside.turn() + chance.uniform(-0.8, 0.8) + PI * (chance.random() < 0.5), 1.0)
                skull(inside.at(u + 0.24, LOW - 0.02, -0.2), chance.uniform(0, 6), 0.9)
            elif kind == 1:
                lathe("crypt_stone", [(0.11, 0), (0.08, 0.04), (0.16, 0.15), (0.15, 0.2), (0.07, 0.26), (0.09, 0.29)], at, n=10)
            else:
                bone(inside.at(u - 0.2, LOW + 0.02, -0.3), inside.at(u + 0.25, LOW + 0.02, -0.14))
                bone(inside.at(u - 0.18, LOW + 0.05, -0.12), inside.at(u + 0.2, LOW + 0.06, -0.33))
            i += 1
        u += chance.uniform(1.5, 2.6)


# The vault. Its gates hang between two piers, so the walls are divided the way the lessons are.
VAULT = (7, 20)
VAULT_GATES = (-6.5, 4.5)
VAULT_PIERS = (-19.55, -15.2, -10.85, -6.5, -2.83, 0.83, 4.5, 8.2, 11.9, 15.6, 19.45)
VAULT_BAYS = ("mourner", "beds", "bones", "beds", "broken", "beds", "mourner", "beds", "bones", "broken")
# Candles that the game lights one by one: wall, place along it, height, distance. From the south to the north.
VAULT_CANDLES = (("WEST", -10.85, 0, 0.64), ("EAST", -8.4, LOW, -0.25), ("WEST", -7.2, 0, 0.3), ("EAST", -4.4, LOW, -0.25),
                 ("WEST", -2.83, 0, 0.64), ("EAST", 0.4, LOW, -0.25), ("WEST", 0.83, 0, 0.64), ("EAST", 3.4, LOW, -0.25),
                 ("WEST", 5.27, 0, 0.3), ("EAST", 7.6, LOW, -0.25), ("WEST", 11.9, 0, 0.64), ("EAST", 13.0, LOW, -0.25),
                 ("NORTH", -3.42, 0, 0.3), ("NORTH", 3.42, 0, 0.3))
VAULT_BOWL = 10.4


def leave_candles(places):
    walls = {"WEST": WEST, "EAST": EAST_IN, "NORTH": NORTH, "SOUTH": SOUTH_IN}
    for wall, u, h, d in places:
        candles(walls[wall].at(u, h, d), 4, chance, 0.11, False)


def vault_walls():
    stones, trim, roots = Stones("crypt_stone", 5), Stones("crypt_pale", 6), Roots()
    high_wall(stones, WEST, -HALF_Y, HALF_Y)
    north_wall(stones, HALF_X + 0.5)
    low_wall(stones, SOUTH_IN, SOUTH_OUT, -HALF_X - 0.5, HALF_X + 0.5)
    low_wall(stones, EAST_IN, EAST_OUT, -HALF_Y, HALF_Y)
    box("earth", (0, -HALF_Y - 0.25, -0.86), (2 * HALF_X + 0.9, 0.44, 3.1), bevel=0)
    box("earth", (HALF_X + 0.25, 0, -0.86), (0.44, 2 * HALF_Y - 0.1, 3.1), bevel=0)
    end_of_wall(stones, HALF_X + 0.5, HALF_Y - 0.02, (0, 1, 0), (1, 0, 0))
    end_of_wall(stones, -HALF_X - 0.5, -HALF_Y - 0.0, (1, 0, 0), (0, -1, 0))
    for i, u in enumerate(VAULT_PIERS):
        pier(stones, trim, WEST, u, 3.35 if i % 4 != 2 else 3.0)
    for u in (-6.6, -2.72, 2.72, 6.6):
        pier(stones, trim, NORTH, u, 3.35, 0.3)
    bays_on(trim, WEST, VAULT_PIERS, VAULT_BAYS)
    for k in (-1, 1):
        mourner(trim, NORTH, k * 4.66, 0.52, k > 0)
    ground_above(WEST, -HALF_Y, HALF_Y + 0.5)
    ground_above(NORTH, -HALF_X - 0.5, HALF_X + 0.5)
    hanging_roots(roots, WEST, -HALF_Y, HALF_Y)
    hanging_roots(roots, NORTH, -HALF_X, -2.4)
    hanging_roots(roots, NORTH, 2.4, HALF_X)
    on_low_wall(EAST_IN, -HALF_Y, HALF_Y, [u for wall, u, *_ in VAULT_CANDLES if wall == "EAST"] + [VAULT_BOWL, *VAULT_GATES])
    on_low_wall(SOUTH_IN, -HALF_X, HALF_X, [])
    # Roots have found their way over the low walls, too.
    for u in (-17.0, -12.2, -1.6, 6.0, 15.2):
        roots.grow(EAST_IN.at(u, LOW + 0.02, -0.5), EAST_IN.out + Vector((0, chance.uniform(-1, 1), 0.1)), 1.3, 0.045, 0.3, 2, 1.0)
    for part in (stones, trim, roots):
        part.build()
    leave_candles(VAULT_CANDLES)


def north_wall(stones, half):
    for k in (-1, 1):
        high_wall(stones, NORTH, *sorted((k * FRAME_HALF, k * half)))
    high_wall(stones, NORTH, -FRAME_HALF, FRAME_HALF, FRAME_TOP)


# --- the floor -----------------------------------------------------------------------------------

def carpet(begin, end):
    """Where so many have walked that the stone shines."""
    return lambda x, y: 1.32 if abs(x + 0.35 * math.sin(y * 0.45)) < 1.25 and begin < y < end else 0.95


def slab_floor(half_x, half_y, graves, pits, tread, inside=lambda _x, _y: True, seed=3, cut=lambda corners: corners):
    """Worn slabs in rows. Some are the lids of graves, some have sunk or broken and show the earth."""
    slabs = Slabs("crypt_slab", seed)
    shade = slab_shade(half_x, half_y)
    ledger = Slabs("crypt_pale", seed + 1)
    taken = [(x - 0.6, y - 1.0, x + 0.6, y + 1.0) for x, y in graves] + list(pits)
    for row in range(int(2 * half_y)):
        y = -half_y + row
        blocked = sorted((x0, x1) for x0, y0, x1, y1 in taken if y0 < y + 0.5 < y1)
        begin = -half_x
        for x0, x1 in [*blocked, (half_x, half_x)]:
            u = begin
            while u < x0 - 0.02:
                wide = chance.uniform(0.75, 1.45)
                if x0 - u - wide < 0.5:
                    wide = x0 - u
                x = u + wide / 2
                if inside(x, y + 0.5) and chance.random() > 0.035:
                    g, sunk = 0.018, chance.uniform(0.0, 0.028)
                    corners = [(u + g, y + g), (u + wide - g, y + g), (u + wide - g, y + 1 - g), (u + g, y + 1 - g)]
                    tone = tread(x, y + 0.5) * chance.uniform(0.86, 1.12)
                    for part in filter(None, map(cut, broken(corners))):
                        slabs.solid([(*p, -0.075) for p in part], [(*p, -0.01 - sunk) for p in part], tone, 0.08, shade)
                u += wide
            begin = x1
    for x, y in graves:
        lid = [(x - 0.56, y - 0.96), (x + 0.56, y - 0.96), (x + 0.56, y + 0.96), (x - 0.56, y + 0.96)]
        ledger.solid([(*p, -0.075) for p in lid], [(*p, -0.012) for p in lid], 0.72, 0.1, shade)
    slabs.build()
    ledger.build()
    for x, y in graves:
        cross = [(x + a, y + b) for a, b in CROSS]
        n = len(cross)
        mesh("crypt_stone", [(*p, z) for z in (-0.03, 0.0) for p in cross],
             [tuple(range(n)), tuple(range(n, 2 * n))] + [(i, (i + 1) % n, (i + 1) % n + n, i + n) for i in range(n)])
        for k in (-1, 1):
            box("crypt_stone", (x + k * 0.48, y, -0.007), (0.035, 1.78, 0.01), bevel=0)
            box("crypt_stone", (x, y + k * 0.88, -0.007), (0.96, 0.035, 0.01), bevel=0)


CROSS = ((-0.045, -0.65), (0.045, -0.65), (0.045, 0.2), (0.31, 0.2), (0.31, 0.29), (0.045, 0.29),
         (0.045, 0.62), (-0.045, 0.62), (-0.045, 0.29), (-0.31, 0.29), (-0.31, 0.2), (-0.045, 0.2))


def broken(corners):
    """A slab now and then has cracked in two."""
    if chance.random() > 0.14:
        return [corners]
    a, b, c, d = (Vector((*p, 0)) for p in corners)
    s, t = chance.uniform(0.3, 0.7), chance.uniform(0.3, 0.7)
    top, foot = d.lerp(c, t), a.lerp(b, s)
    g = Vector((0.02, 0, 0))
    return [[tuple(p[:2]) for p in part] for part in ((a, foot - g, top - g, d), (foot + g, b, c, top + g))]


def bed_of_earth(y0, y1, west, east):
    """Uneven earth under the slabs, between two edges that may slant. It shows wherever a slab is missing."""
    def shape(a, b):
        y = y0 + (y1 - y0) * b
        x = west(y) + (east(y) - west(y)) * a
        return x, y, -0.05 + 0.022 * rough(x * 1.7, y * 1.7)
    sheet("earth_pale", shape, max(1, int((east(y0) - west(y0)) * 2)), max(1, int((y1 - y0) * 2)), 0)


VAULT_GRAVES = ((3.6, -17.0), (4.2, -12.0), (-3.4, -3.0), (3.6, 0.0), (-4.4, 1.0), (0.0, 7.0), (4.4, 8.0), (-4.4, 10.0), (3.0, 13.0))


def vault_floor():
    bed_of_earth(-HALF_Y, HALF_Y, lambda _y: -HALF_X, lambda _y: HALF_X)
    slab_floor(HALF_X, HALF_Y, VAULT_GRAVES, (), carpet(-20, 20))


# --- things in the vault -------------------------------------------------------------------------

def fence():
    """One side of a gate, from the opening at the origin to the wall 5.4 metres to the east."""
    long, half = 5.4, 0.3
    trim, stones = Stones("crypt_pale", 21), Stones("crypt_stone", 22)
    trim.block((0, -half, 0), (0.72, half, 0.26), 0.95, 0.03)
    h = 0.26
    for tall in (0.42, 0.38, 0.42):
        stones.block((0.06, -half + 0.05, h), (0.66, half - 0.05, h + tall), 1.05, 0.01)
        h += tall
    trim.block((0.02, -half + 0.01, h), (0.7, half - 0.01, h + 0.12), 1.15, 0.05)
    trim.solid([(0.1, -0.22, h + 0.12), (0.62, -0.22, h + 0.12), (0.62, 0.22, h + 0.12), (0.1, 0.22, h + 0.12)],
               [(0.3, -0.04, h + 0.34), (0.42, -0.04, h + 0.34), (0.42, 0.04, h + 0.34), (0.3, 0.04, h + 0.34)], 1.1)
    for y, out in ((-half, -1), (half, 1)):
        face = Wall((0, y - out * 0.04, 0), (1, 0, 0), (0, out, 0))
        face.face(stones, 0.72, long, 0.0, 0.52, depth=0.05, course=0.26)
    box("earth", ((0.72 + long) / 2, 0, 0.25), (long - 0.74, 2 * half - 0.1, 0.5), bevel=0)
    x = 0.72
    while x < long - 0.01:
        wide = chance.uniform(0.6, 1.1)
        if long - x - wide < 0.4:
            wide = long - x
        trim.block((x + 0.006, -half, 0.52), (x + wide - 0.006, half, 0.66 - chance.uniform(0, 0.02)), 1.2, 0.04)
        x += wide
    trim.build()
    stones.build()
    count = 17
    for i in range(count):
        x = 0.84 + i * (long - 0.95) / (count - 1)
        bent = 0.05 if i in (6, 13) else 0.0
        iron_bar(x, 0.64, 1.5, bent)
    for h in (0.78, 1.34):
        box("dark_steel", ((0.7 + long) / 2, 0, h), (long - 0.7, 0.05, 0.05), bevel=0.008)
    skull((0.36, -0.05, h - 0.06 + 0.42), 0.0, 1.0)


def iron_bar(x, low, high, bent=0.0):
    tube("dark_steel", (x, 0, low), (x + bent, 0, high), 0.02, 0.02, 5)
    lathe("rust", [(0.02, 0), (0.05, 0.05), (0.0005, 0.17)], (x + bent, 0, high), scale=(1, 0.5, 1), n=5, sharp=20)


LEAF = 1.56


def leaf():
    """One half of an iron gate. It hangs at the origin and reaches to the east."""
    top = lambda x: 1.62 + 0.42 * math.sin(PI / 2 * x / LEAF)
    tube("dark_steel", (0.04, 0, 0.06), (0.04, 0, 1.72), 0.036, 0.036, 7)
    tube("dark_steel", (LEAF - 0.03, 0, 0.06), (LEAF - 0.03, 0, top(LEAF)), 0.03, 0.03, 7)
    ball("rust", (0.04, 0, 1.78), 0.06, n=7)
    for h in (0.3, 1.62):
        box("rust", (0.05, 0, h), (0.12, 0.1, 0.09), bevel=0.015)
    for i in range(1, 8):
        x = 0.04 + i * (LEAF - 0.07) / 8
        iron_bar(x, 0.08, top(x))
    for h in (0.16, 0.62, 1.42):
        box("dark_steel", (LEAF / 2, 0, h), (LEAF - 0.06, 0.045, 0.06), bevel=0.008)
    points = [(x, top(x) - 0.09) for x in (0.04 + i * (LEAF - 0.07) / 6 for i in range(7))]
    for (a, h), (b, k) in zip(points, points[1:]):
        tube("dark_steel", (a, 0, h), (b, 0, k), 0.022, 0.022, 5)
    # Wrought scrolls, and half of the knight's sun where the leaves meet.
    for x in (0.42, 0.98):
        for k in (-1, 1):
            ring("dark_steel", (x + k * 0.11, 0, 1.02), 0.1, 0.016, (PI / 2, 0, 0), n=12, sides=4)
            ring("dark_steel", (x, 0, 1.02 + k * 0.17), 0.075, 0.014, (PI / 2, 0, 0), n=10, sides=4)
        ball("dead_gold", (x, 0, 1.02), (0.04, 0.03, 0.04), n=6)
    for k in (-1, 1):
        ring("dead_gold", (LEAF - 0.1, k * 0.035, 0.98), 0.055, 0.012, (PI / 2, 0, 0), n=10, sides=4)


SARCOPHAGUS = (2.1, 2.6)


def sarcophagus():
    """The knight's own bed. Its lid lies askew, as if somebody had pushed it away from within."""
    half_x, half_y = SARCOPHAGUS[0] / 2, SARCOPHAGUS[1] / 2
    x0, x1 = half_x - 1.4, half_x
    trim, stones = Stones("crypt_pale", 31), Stones("crypt_stone", 32)
    trim.block((x0, -half_y, 0), (x1, half_y, 0.16), 0.95, 0.03)
    middle = (x0 + x1) / 2
    for a, b in (((x0 + 0.07, -half_y + 0.07), (x0 + 0.21, half_y - 0.07)), ((x1 - 0.21, -half_y + 0.07), (x1 - 0.07, half_y - 0.07)),
                 ((x0 + 0.21, -half_y + 0.07), (x1 - 0.21, -half_y + 0.23)), ((x0 + 0.21, half_y - 0.23), (x1 - 0.21, half_y - 0.07))):
        stones.block((*a, 0.16), (*b, 0.8), 1.0, 0.0)
    for a, b in (((x0, -half_y), (x0 + 0.25, half_y)), ((x1 - 0.25, -half_y), (x1, half_y)),
                 ((x0 + 0.25, -half_y), (x1 - 0.25, -half_y + 0.27)), ((x0 + 0.25, half_y - 0.27), (x1 - 0.25, half_y))):
        trim.block((*a, 0.8), (*b, 0.92), 1.15, 0.02)
    for wall, reach, count in ((Wall((x1 - 0.07, 0, 0.2), (0, 1, 0), (1, 0, 0)), 0.52, 4), (Wall((middle, -half_y + 0.07, 0.2), (1, 0, 0), (0, -1, 0)), 0.5, 2)):
        for i in range(count):
            u = (i - (count - 1) / 2) * reach
            arch(trim, wall, (u, 0), pointed(0.17, 0.22, 0.24, 3), pointed(0.235, 0.22, 0.31, 3), -0.01, 0.055)
            pane("black", wall, shifted(pointed(0.17, 0.22, 0.24, 3), u), 0.0, 0.006)
    # Inside it is dark. A crumpled shroud and a cushion still show where he lay.
    box("black", (middle, 0, 0.3), (0.96, 2.14, 0.04), bevel=0)
    sheet("shroud", lambda a, b: (middle - 0.44 + 0.88 * a, -1.0 + 1.6 * b, 0.42 + 0.075 * rough(a * 5, b * 7, 2.0) + 0.12 * (2 * a - 1) ** 2), 14, 18, 0.02)
    ball("wine_dark", (middle, 0.82, 0.42), (0.32, 0.17, 0.1), n=10)
    # The shroud hangs out over the edge that he climbed across.
    sheet("shroud", lambda a, b: (x1 - 0.3 + 0.32 * min(1, b * 2.4), -0.35 + 0.62 * a + 0.05 * math.sin(b * 5), 0.94 + 0.02 * math.sin(a * 14) - 0.62 * max(0, b - 0.4)), 12, 10, 0.02)
    trim.build()
    stones.build()
    lid(x0, half_x)


def lid(x0, half_x):
    first = len(parts())
    slab = Stones("crypt_pale", 33)
    slab.block((-0.46, -1.22, -0.13), (0.46, 1.22, 0), 1.0, 0.03)
    slab.build()
    for k in (-1, 1):
        box("crypt_stone", (k * 0.38, 0, 0.012), (0.05, 2.2, 0.03), bevel=0)
        box("crypt_stone", (0, k * 1.1, 0.012), (0.76, 0.05, 0.03), bevel=0)
    # He is carved on it, with his sword on his chest.
    ball("crypt_pale", (0, 0.78, 0.03), (0.13, 0.16, 0.11), n=9)
    box("black", (0, 0.72, 0.125), (0.15, 0.028, 0.03), bevel=0)
    ball("crypt_pale", (0, 0.33, 0.01), (0.25, 0.32, 0.1), n=9)
    ball("crypt_pale", (0, -0.38, 0.0), (0.2, 0.62, 0.09), n=8)
    box("dead_gold", (0, -0.1, 0.1), (0.05, 1.0, 0.02), bevel=0.005)
    box("dead_gold", (0, 0.28, 0.105), (0.26, 0.045, 0.03), bevel=0.005)
    # Pushed aside, it still lies across the far half and tips over the edge.
    place = Matrix.Translation((-half_x + 0.76, 0.0, 1.05)) @ Matrix.Rotation(0.15, 4, "Z") @ Matrix.Rotation(-0.07, 4, "Y")
    for part in parts()[first:]:
        part.data.transform(place)


DAIS = (3.3, 3.6, 0.6, 1.4)


def dais():
    """A low platform in a corner, with four steps to the south."""
    wide, deep, high, stairs = DAIS
    half_x, half_y = wide / 2, deep / 2
    slabs, stones, trim = Slabs("crypt_slab", 41), Stones("crypt_stone", 42), Stones("crypt_pale", 43)
    box("earth", (0, 0, high / 2 - 0.03), (wide - 0.12, deep - 0.06, high - 0.06), bevel=0)
    for i in range(3):
        for j in range(3):
            x, y = -half_x + 0.12 + i * (wide - 0.24) / 3, -half_y + 0.01 + j * (deep - 0.01) / 3
            corners = [(x + 0.01, y + 0.01), (x + (wide - 0.24) / 3 - 0.01, y + 0.01), (x + (wide - 0.24) / 3 - 0.01, y + (deep - 0.01) / 3 - 0.01), (x + 0.01, y + (deep - 0.01) / 3 - 0.01)]
            slabs.solid([(*p, high - 0.08) for p in corners], [(*p, high - 0.008 - chance.uniform(0, 0.01)) for p in corners], 1.15 if (i + j) % 2 else 0.85, 0.1)
    for k in (-1, 1):
        side = Wall((k * half_x, 0, 0), (0, 1, 0), (k, 0, 0))
        side.face(stones, -half_y, half_y, 0, high - 0.12, depth=0.035, course=0.24)
        trim.block(sorted_low((k * (half_x - 0.13), -half_y, high - 0.12), (k * (half_x + 0.04), half_y, high + 0.004)), sorted_high((k * (half_x - 0.13), -half_y, high - 0.12), (k * (half_x + 0.04), half_y, high + 0.004)), 1.15, 0.01)
    steps = 4
    for i in range(steps):
        y1 = -half_y - i * stairs / steps + 0.03
        top = high - i * high / steps
        n = 3
        for j in range(n):
            x0 = -half_x + j * wide / n
            trim.block((x0 + 0.006, y1 - stairs / steps, -0.05), (x0 + wide / n - 0.006, y1, top - (0.004 if i == 0 else chance.uniform(0.004, 0.02))), 1.05 - 0.09 * i, 0.012)
    for part in (slabs, stones, trim):
        part.build()


def sorted_low(a, b):
    return tuple(min(p) for p in zip(a, b))


def sorted_high(a, b):
    return tuple(max(p) for p in zip(a, b))


STRIP = (14.0, 2.0)
SPEARS = [((i + 0.5) * 0.7 - STRIP[0] / 2 + (0.35 if j == 1 else 0) * 0.5, (j - 1) * 0.62) for j in range(3) for i in range(20)]


def grate():
    """A trench across the whole vault, closed by iron. Flat, so that everybody walks over it."""
    long, wide = STRIP
    box("black", (0, 0, 0.0), (long, wide, 0.02), bevel=0)
    for y in (-0.93, -0.31, 0.31, 0.93):
        box("dark_steel", (0, y, 0.012), (long, 0.15 if abs(y) > 0.5 else 0.1, 0.045), bevel=0.01)
    for i in range(21):
        box("dark_steel", (-long / 2 + i * long / 20, 0, 0.01), (0.09, wide, 0.04), bevel=0.008)
    for x, y in SPEARS:
        ring("mail", (x, y, 0.014), 0.13, 0.022, n=8, sides=4)
    for i in range(21):
        for y in (-0.93, 0.93):
            ball("rust", (-long / 2 + i * long / 20, y, 0.036), (0.045, 0.045, 0.014), n=6)


def spears():
    """What was buried with an army of dead knights comes up through it."""
    for i, (x, y) in enumerate(SPEARS):
        tall = 0.5 + 0.06 * ((i * 7) % 3)
        lathe("wood_dark", [(0.034, 0), (0.03, tall - 0.3)], (x, y, 0), n=5)
        ring("rust", (x, y, tall - 0.3), 0.036, 0.016, n=6, sides=3)
        lathe("steel", [(0.03, tall - 0.3), (0.085, tall - 0.2), (0.0005, tall + 0.06)], (x, y, 0), (0, 0, i * 0.9), (1, 0.45, 1), n=6, sharp=15)


def makers_candles():
    """What the candle maker has set down beside his way: a crowd of candles on an old headstone."""
    slab = Stones("crypt_pale", 51)
    slab.block((-0.44, -0.3, 0), (0.44, 0.3, 0.2), 0.95, 0.03)
    slab.block((-0.3, -0.02, 0.2), (0.34, 0.27, 0.4), 1.1, 0.02)
    slab.build()
    wicks = []
    for x, y, z, tall in FLAMES:
        lathe("wax", [(0.062, 0), (0.05, 0.02), (0.045, tall), (0.02, tall - 0.012)], (x, y, z), n=8)
        ball("wax", (x + 0.02, y - 0.02, z), (0.085, 0.08, 0.02), n=7)
        lathe("black", [(0.006, 0), (0.004, 0.035)], (x, y, z + tall - 0.012), n=4)
        wicks.append(z + tall)
    lathe("dead_gold", [(0.05, 0), (0.12, 0.02), (0.13, 0.05), (0.1, 0.035)], (0.3, -0.17, 0.2), n=10)


# x, y, foot, height. The scene puts a flame on each.
FLAMES = ((-0.3, -0.16, 0.2, 0.16), (-0.12, -0.2, 0.2, 0.1), (0.3, -0.17, 0.22, 0.22), (0.08, -0.13, 0.2, 0.17),
          (-0.18, 0.13, 0.4, 0.27), (0.04, 0.16, 0.4, 0.36), (0.22, 0.1, 0.4, 0.2), (-0.36, 0.1, 0.2, 0.3))


# --- the way out ---------------------------------------------------------------------------------

DOOR = Wall((0, 0, 0), (1, 0, 0), (0, -1, 0))
STEPS, STEP_DEEP, STEP_HIGH = 8, 0.3, 0.2


def portal():
    """A pointed doorway, and behind it the stairs that lead up into the cathedral."""
    trim, stones, steps = Stones("crypt_pale", 11), Stones("crypt_stone", 12), Stones("crypt_pale", 13)
    for step, (grow, front) in enumerate(((0.0, 0.40), (0.17, 0.47), (0.34, 0.54))):
        inner = pointed(DOOR_HALF + grow, DOOR_SPRING, DOOR_RISE + grow * 1.1, 8)
        outer = pointed(DOOR_HALF + grow + 0.18, DOOR_SPRING, DOOR_RISE + (grow + 0.18) * 1.1, 8)
        arch(trim, DOOR, (0, 0), inner, outer, FACE - 0.3, front, 1.0 + 0.12 * step)
    # Stones between the arch and the wall around it.
    inner = pointed(DOOR_HALF + 0.45, DOOR_SPRING, DOOR_RISE + 0.5, 8)
    outer = []
    for u, h in inner:
        up = h - DOOR_SPRING
        reach = max(abs(u) / FRAME_HALF, up / (FRAME_TOP - DOOR_SPRING) if up > 0 else 0)
        outer.append((u / reach, DOOR_SPRING + up / reach) if up > 0 else (math.copysign(FRAME_HALF, u), h))
    arch(stones, DOOR, (0, 0), inner, outer, FACE - 0.3, FACE + 0.05, 0.95)
    for k in (-1, 1):
        flat(trim, DOOR, k * 1.86 - 0.32, k * 1.86 + 0.32, 0, 0.3, 0.62, 1.1)
    # The stairwell.
    begin = FACE - 0.32
    for i in range(STEPS):
        back = begin - i * STEP_DEEP
        for j, (x0, x1) in enumerate(((-1.7, -0.5), (-0.5, 0.65), (0.65, 1.7))):
            a, b = DOOR.at(x0 + 0.006, -0.05, back), DOOR.at(x1 - 0.006, (i + 1) * STEP_HIGH - chance.uniform(0, 0.015), back - STEP_DEEP - 0.02)
            steps.block(sorted_low(a, b), sorted_high(a, b), 1.6 + 0.05 * i, 0.012)
    threshold = sorted_low(DOOR.at(-1.7, -0.08, FACE + 0.12), DOOR.at(1.7, -0.006, begin)), sorted_high(DOOR.at(-1.7, -0.08, FACE + 0.12), DOOR.at(1.7, -0.006, begin))
    steps.block(*threshold, 1.1, 0.01)
    # Its walls sink with every step away, or the eye would see them over the wall of the room.
    for k in (-1, 1):
        side = Wall((k * 1.7, -begin, 0), (0, 1, 0), (-k, 0, 0))
        for i in range(STEPS):
            top = 3.7 - i * STEP_DEEP
            side.face(stones, i * STEP_DEEP, (i + 1) * STEP_DEEP, 0, top, depth=0.05, tone=lambda _u, h: 0.9)
            core(side, i * STEP_DEEP, (i + 1) * STEP_DEEP, -0.1, top)
    for part in (trim, stones, steps):
        part.build()
    # The knight's sun over the way up.
    plate("dead_gold", [((0.2 if i % 2 else 0.33) * math.cos(i * PI / 8), (0.2 if i % 2 else 0.33) * math.sin(i * PI / 8)) for i in range(16)], 0.06, (0, -0.55, 3.12))
    ball("dead_gold", (0, -0.58, 3.12), (0.13, 0.05, 0.13), n=8)


def daylight():
    """What falls down the stairs once they are free: light on every step."""
    begin = FACE - 0.32
    for i in range(STEPS):
        back = begin - i * STEP_DEEP
        half = 1.05 + 0.05 * i
        box("light", tuple(DOOR.at(0.12 - 0.02 * i, (i + 1) * STEP_HIGH + 0.012, back - STEP_DEEP / 2 - 0.02)), (2 * min(half, 1.5), STEP_DEEP - 0.05, 0.012), bevel=0)


def door_top(u):
    points = pointed(DOOR_HALF - 0.02, DOOR_SPRING, DOOR_RISE - 0.02, 12)[1:-1]
    for (a, h), (b, k) in zip(points, points[1:]):
        if a <= u <= b:
            return h + (k - h) * (u - a) / (b - a)
    return DOOR_SPRING


def door_bars():
    """Bars far enough apart to see the stairs behind them."""
    y = -0.3
    for i in range(6):
        u = (i - 2.5) * 0.56
        tube("dark_steel", (u, y, 0.1), (u, y, door_top(u) - 0.03), 0.032, 0.032, 6)
        lathe("rust", [(0.032, 0), (0.05, -0.03), (0.0005, -0.12)], (u, y, 0.13), n=6)
    for h in (0.45, 1.25, 1.95):
        half = DOOR_HALF - 0.02 if h < DOOR_SPRING + 0.01 else max(u for u in (i * 0.02 for i in range(80)) if door_top(u) > h)
        box("dark_steel", (0, y, h), (half * 2, 0.05, 0.075), bevel=0.01)
        for i in range(6):
            u = (i - 2.5) * 0.56
            if abs(u) < half:
                ball("rust", (u, y - 0.035, h), 0.034, n=5)


# --- the hall of the gravedigger -----------------------------------------------------------------

HALL = (11, 9)
# How much of each corner is cut off.
CUT = 4.5
DIAGONAL = CUT * math.sqrt(2) / 2
HALL_CANDLES = (("SOUTH", -3.2, LOW, -0.25), ("EAST", -2.2, LOW, -0.25), ("SOUTH", 3.4, LOW, -0.25), ("WEST", -3.62, 0, 0.3),
                ("EAST", 3.0, LOW, -0.25), ("NORTH", -5.63, 0, 0.3), ("WEST", 3.62, 0, 0.3), ("NORTH", 5.63, 0, 0.3),
                ("NORTH", -3.27, 0, 0.3), ("NORTH", 3.27, 0, 0.3))


def corner(east, north):
    """The wall across a corner, seen from inside, and its other side."""
    out = Vector((-east, -north, 0)).normalized()
    along = Vector((out.y, -out.x, 0)) if east * north > 0 else Vector((-out.y, out.x, 0))
    middle = Vector((east * (HALF_X - CUT / 2), north * (HALF_Y - CUT / 2), 0))
    if along.y < 0:
        along = -along
    return Wall(middle, along, out), Wall(middle - out * 0.5, along, -out)


def hall_reach(y):
    """How far the floor goes to the east and to the west."""
    return min(HALF_X, HALF_X + HALF_Y - CUT - abs(y))


def is_in_hall(x, y):
    return abs(x) < hall_reach(y) + 0.45


def cut_to_hall(corners):
    """What of a slab lies inside the cut corners."""
    for east, north in ((1, 1), (1, -1), (-1, 1), (-1, -1)):
        beyond = lambda p: east * p[0] + north * p[1] - (HALF_X + HALF_Y - CUT + 0.1)
        kept = []
        for a, b in zip(corners, corners[1:] + corners[:1]):
            if beyond(a) <= 0:
                kept.append(a)
            if beyond(a) * beyond(b) < 0:
                share = beyond(a) / (beyond(a) - beyond(b))
                kept.append(tuple(p + (q - p) * share for p, q in zip(a, b)))
        corners = kept
        if len(corners) < 3:
            return []
    return corners


def hall_floor():
    for row in range(2 * HALF_Y):
        y = -HALF_Y + row
        begin = lambda v: -hall_reach(v) - 0.1
        for x0, _y0, x1, _y1 in sorted(p for p in PIT_ROWS if p[1] < y + 0.5 < p[3]):
            bed_of_earth(y, y + 1, begin, lambda _v, x0=x0: x0)
            begin = lambda _v, x1=x1: x1
        bed_of_earth(y, y + 1, begin, lambda v: hall_reach(v) + 0.1)
    worn = lambda x, y: 1.25 if math.hypot(x, y * 1.15) < 4.4 + 0.5 * rough(x, y) else 0.9
    slab_floor(HALF_X, HALF_Y, ((-3.0, 4.0), (3.4, 3.0), (-4.6, -2.0), (4.4, -3.0), (0.6, -5.0)), PIT_ROWS, worn, is_in_hall, 9, cut_to_hall)


# Pits as the rows of slabs see them.
PIT_ROWS = ((-10.4, -3, -9.4, -1), (-10.4, 0, -9.4, 2), (-6, -8, -4, -7), (9.4, -1, 10.4, 1))


def open_grave(x0, y0, x1, y1, seed):
    """Dug straight down, with roots in its sides and the corner of a coffin at the bottom."""
    deep = -1.25
    earth = Stones("earth", seed)
    for wall, long in ((Wall(((x0 + x1) / 2, y1, 0), (1, 0, 0), (0, -1, 0)), x1 - x0), (Wall((x0, (y0 + y1) / 2, 0), (0, 1, 0), (1, 0, 0)), y1 - y0),
                       (Wall(((x0 + x1) / 2, y0, 0), (1, 0, 0), (0, 1, 0)), x1 - x0), (Wall((x1, (y0 + y1) / 2, 0), (0, 1, 0), (-1, 0, 0)), y1 - y0)):
        wall.face(earth, -long / 2, long / 2, deep, -0.03, depth=0.05, course=0.3, tone=lambda _u, h: 1.7 + 1.0 * h)
        corners = [wall.at(u, h, d) for d in (-0.06, 0.0) for u, h in ((-long / 2, deep), (long / 2, deep), (long / 2, -0.05), (-long / 2, -0.05))]
        mesh("earth", corners, [(0, 1, 2, 3), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)])
    earth.build()
    middle = ((x0 + x1) / 2, (y0 + y1) / 2)
    box("black", (*middle, deep), (x1 - x0, y1 - y0, 0.05), bevel=0)
    along_x = x1 - x0 > y1 - y0
    box("wood", (*middle, deep + 0.2), (1.7, 0.62, 0.36) if along_x else (0.62, 1.7, 0.36), bevel=0.04)
    for k in (-0.5, 0.5):
        box("dark_steel", (middle[0] + (k if along_x else 0), middle[1] + (0 if along_x else k), deep + 0.21), (0.07, 0.66, 0.38) if along_x else (0.66, 0.07, 0.38), bevel=0.01)


# Heaps: x, y, half sizes, height, turn. Each touches the wall behind it, so nobody can slip through.
HEAPS = ((-10.1, 3.05, 0.85, 0.95, 0.85, 0.0), (-10.0, -4.45, 0.95, 1.05, 0.8, 0.0), (-2.9, -7.95, 1.05, 0.95, 0.7, 0.0), (10.1, 2.1, 0.85, 1.0, 0.7, 0.0),
         (7.95, -6.0, 1.6, 0.95, 0.85, PI / 4), (-7.9, 5.95, 2.25, 1.0, 1.2, PI / 4))


def hall_graves():
    for i, pit in enumerate(PIT_ROWS):
        open_grave(*pit, 61 + i)
    for i, (x, y, half_x, half_y, high, turn) in enumerate(HEAPS):
        heap(x, y, half_x, half_y, high, i * 1.7 + 0.4, turn=turn)
    # Headstones at the graves, none of them straight.
    for x, y, turn, tilt, kind in ((-10.72, -2.0, PI / 2, 0.08, 0), (-10.72, 1.0, PI / 2, -0.1, 1), (-5.0, -8.32, 0.1, -0.05, 2), (10.7, 0.0, -PI / 2, 0.07, 0)):
        headstone(x, y, turn, tilt, kind)
    shovel((-7.75, 5.75, 0.95), 0.35, 0.5)
    shovel((7.8, -5.85, 0.5), -0.3, 2.2)
    pick((-2.7, -8.2, 0.42))
    skull((-9.4, -4.75, 0.42), 0.8)
    skull((10.0, 2.7, 0.3), 4.6)
    bone((-10.0, 3.4, 0.5), (-9.6, 3.0, 0.42))
    bone((-3.3, -8.0, 0.3), (-3.5, -8.35, 0.34))


def headstone(x, y, turn, tilt, kind):
    first = len(parts())
    face = Wall((0, 0.07, 0), (1, 0, 0), (0, -1, 0))
    stone = Stones("crypt_pale", 71 + kind)
    outline = (pointed(0.34, 0.62, 0.36, 5), [(-0.3, 0), (-0.34, 0.8), (-0.2, 0.98), (0.2, 0.98), (0.34, 0.8), (0.3, 0)],
               [(-0.32, 0), (-0.32, 0.74), (-0.12, 0.68), (0.04, 0.88), (0.33, 0.6), (0.32, 0)])[kind]
    stone.solid(face.outline(outline, 0), face.outline([(u * 0.93, h * 0.97 + 0.01) for u, h in outline], 0.14), 1.0)
    stone.build()
    box("crypt_stone", (0, -0.078, 0.5), (0.05, 0.02, 0.4), bevel=0)
    box("crypt_stone", (0, -0.078, 0.58), (0.24, 0.02, 0.05), bevel=0)
    for part in parts()[first:]:
        part.data.transform(Matrix.Rotation(tilt, 4, "Y"))
    settle(first, (x, y, -0.03), turn)


def shovel(at, lean, turn):
    first = len(parts())
    tube("wood", (0, 0, 0), (0, 0, 1.15), 0.026, 0.024, 7)
    tube("wood_dark", (-0.1, 0, 1.17), (0.1, 0, 1.17), 0.024, 0.024, 6)
    plate("rust", [(-0.13, 0.02), (0.13, 0.02), (0.12, -0.26), (0, -0.38), (-0.12, -0.26)], 0.03)
    tube("dark_steel", (0, 0, -0.06), (0, 0, 0.16), 0.035, 0.032, 6)
    for part in parts()[first:]:
        part.data.transform(Matrix.Rotation(lean, 4, "X"))
    settle(first, at, turn)


def pick(at):
    x, y, z = at
    tube("wood", (x, y, z), (x + 0.75, y - 0.12, z + 0.05), 0.026, 0.024, 7)
    tube("rust", (x, y, z), (x + 0.03, y + 0.3, z - 0.06), 0.034, 0.008, 5)
    tube("rust", (x, y, z), (x - 0.03, y - 0.3, z - 0.06), 0.034, 0.012, 5)


def hall_walls():
    stones, trim, roots = Stones("crypt_stone", 15), Stones("crypt_pale", 16), Roots()
    side_x, side_y = HALF_X - CUT, HALF_Y - CUT
    north_wall(stones, side_x)
    high_wall(stones, WEST, -side_y, side_y)
    low_wall(stones, SOUTH_IN, SOUTH_OUT, -side_x - 0.2, side_x + 0.2)
    low_wall(stones, EAST_IN, EAST_OUT, -side_y - 0.2, side_y + 0.2)
    box("earth", (0, -HALF_Y - 0.25, -0.86), (2 * side_x + 0.3, 0.44, 3.1), bevel=0)
    box("earth", (HALF_X + 0.25, 0, -0.86), (0.44, 2 * side_y + 0.3, 3.1), bevel=0)
    north_west, _ = corner(-1, 1)
    high_wall(stones, north_west, -DIAGONAL - 0.1, DIAGONAL + 0.1)
    south_east, south_east_out = corner(1, -1)
    low_wall(stones, south_east, south_east_out, -DIAGONAL - 0.1, DIAGONAL + 0.1)
    core(south_east, -DIAGONAL - 0.1, DIAGONAL + 0.1, -2.4, LOW - 0.14)
    # Two corners lie along the line of sight. Their walls step down towards the eye.
    for east, north in ((1, 1), (-1, -1)):
        crumbling_wall(stones, corner(east, north)[0], DIAGONAL + 0.15)
    for u in (-2.72, 2.72, -6.2, 6.2):
        pier(stones, trim, NORTH, u, 3.35, 0.3)
    for u in (-4.2, 0.0, 4.2):
        pier(stones, trim, WEST, u)
    for u in (-2.75, 2.75):
        pier(stones, trim, north_west, u, 3.2, 0.3)
    bays_on(trim, WEST, (-4.2, 0.0, 4.2), ("beds", "beds"))
    for k in (-1, 1):
        bone_wall(trim, NORTH, k * 4.46, 0.8)
    mourner(trim, north_west, 0.0, 0.6, False)
    for wall, begin, end in ((NORTH, -side_x, side_x), (WEST, -side_y, side_y), (north_west, -DIAGONAL, DIAGONAL)):
        ground_above(wall, begin - 0.3, end + 0.3)
    hanging_roots(roots, NORTH, -side_x, -2.4)
    hanging_roots(roots, NORTH, 2.4, side_x)
    hanging_roots(roots, WEST, -side_y, side_y)
    hanging_roots(roots, north_west, -DIAGONAL, DIAGONAL, every=0.7)
    on_low_wall(EAST_IN, -side_y, side_y, [u for wall, u, *_ in HALL_CANDLES if wall == "EAST"] + [HALL_BOWLS[1]])
    on_low_wall(SOUTH_IN, -side_x, side_x, [u for wall, u, *_ in HALL_CANDLES if wall == "SOUTH"] + [HALL_BOWLS[0]])
    for part in (stones, trim, roots):
        part.build()
    leave_candles(HALL_CANDLES)


HALL_BOWLS = (-5.4, 0.4)


def crumbling_wall(stones, wall, half):
    """Its stones go right through it, so it may break off anywhere. It ends low where the eye looks over it."""
    course, row = 0.41, 0
    h = -2.46
    while h < HIGH - 0.3:
        share = max(0.0, (h + course - LOW) / (HIGH - LOW)) ** 0.8
        u = -half + share * 2 * half
        if row % 2 and h + course > LOW:
            u += 0.22
        while u < half - 0.01:
            wide = chance.uniform(0.6, 1.0)
            if half - u - wide < 0.45:
                wide = half - u
            corners = lambda d, cut: wall.outline([(u + cut, h + cut), (u + wide - cut, h + cut), (u + wide - cut, h + course - cut), (u + cut, h + course - cut)], d)
            stones.solid(corners(-0.56, 0.006), corners(0.03 + chance.uniform(0, 0.03), 0.012), max(0.1, min(1.1, 0.95 + 0.3 * min(h, 0) - 0.05 * h)))
            u += wide
        h, row = h + course, row + 1


# --- far away ------------------------------------------------------------------------------------

DEEP = -9.0


def foundations(stones, roots, wall, begin, count, step, top):
    """The heavy pillars that carry the cathedral."""
    rise = step * 0.4
    spring = top - rise - 0.9
    for i in range(count + 1):
        u = begin + i * step
        x, y = wall.at(u, 0)[:2]
        lathe("crypt_pale", [(1.0, DEEP), (1.0, spring - 0.75), (0.85, spring - 0.7), (0.85, spring - 0.55), (1.25, spring - 0.1), (1.25, spring + 0.12)], (x, y, 0), n=9, sharp=30)
        for h in (DEEP + 4.5, spring - 2.2):
            ring("crypt_stone", (x, y, h), 1.0, 0.13, n=9, sides=4)
    for i in range(count):
        u = begin + (i + 0.5) * step
        inner = pointed(step / 2 - 1.1, spring, rise, 6)[1:-1]
        outer = pointed(step / 2 - 0.1, spring, rise + 0.85, 6)[1:-1]
        arch(stones, wall, (u, 0), inner, outer, -0.5, 0.5)
        for _ in range(3):
            roots.grow(wall.at(u + chance.uniform(-1.6, 1.6), top - 0.5, 0.2), (0, 0, -1), chance.uniform(2.0, 5.0), chance.uniform(0.06, 0.12), 0.2)
    long = count * step
    outline = [(begin - 1, top - 0.4), (begin + long + 1, top - 0.4), (begin + long + 1, top), (begin - 1, top)]
    stones.solid(wall.outline(outline, -0.7), wall.outline(outline, 0.7))
    def earth(a, b):
        u = begin - 1 + (long + 2) * a
        return tuple(wall.at(u, top - 0.1 + (0.9 + 0.5 * rough(u, b * 3)) * math.sin(PI * b), 1.0 - 2.4 * b))
    sheet("earth_pale", earth, int(long * 1.4), 6, 0.05)


def catacombs(stones, wall, begin, count, top):
    """Lower galleries before the room: graves in the earth, row below row. They stay under the eye."""
    wide = 3.4
    for i in range(count):
        u = begin + i * wide
        high = top - (0.0, 0.5, 0.2, 0.8)[i % 4]
        stones.solid(wall.outline([(u + 0.03, DEEP), (u + wide - 0.03, DEEP), (u + wide - 0.03, high), (u + 0.03, high)], -1.2),
                     wall.outline([(u + 0.03, DEEP), (u + wide - 0.03, DEEP), (u + wide - 0.03, high - 0.1), (u + 0.03, high - 0.1)], 0.0), 0.7)
        for k, h in enumerate((high - 1.35, high - 2.75, high - 4.15)):
            shape = pointed(1.15, 0.5, 0.42, 4)
            arch(stones, wall, (u + wide / 2, h), shape, pointed(1.36, 0.5, 0.62, 4), -0.02, 0.22, 1.5)
            pane("black", wall, shifted(shape, u + wide / 2, h), 0.03)
            if (i + k) % 3 == 0:
                lathe("candle", [(0.0005, 0), (0.05, 0.08), (0.0005, 0.24)], wall.at(u + wide / 2 + 0.6, h + 0.08, 0.16), n=5)
            for s in range((i * 2 + k) % 3):
                ball("old_bone", wall.at(u + wide / 2 - 0.7 + s * 0.35, h + 0.13, 0.15), 0.14, n=6)


    long = count * wide
    def soil(a, b):
        u = begin + long * a
        return tuple(wall.at(u, top - 0.3 + (0.62 + 0.4 * rough(u * 0.9, b * 4, top)) * math.sin(PI * min(1, b * 1.3 + 0.12)), 0.35 - 2.6 * b))
    sheet("earth_pale", soil, int(long * 1.6), 6, 0.05)


def far(half_x, half_y):
    stones, roots = FarStones("crypt_pale", 3), Roots()
    step = 5.6
    count = math.ceil((2 * half_x + 14) / step)
    foundations(stones, roots, Wall((0, half_y + 6.4, 0), (1, 0, 0), (0, -1, 0)), -half_x - 6, count, step, 6.6)
    count = math.ceil((2 * half_y + 12) / step)
    foundations(stones, roots, Wall((-half_x - 6.4, 0, 0), (0, 1, 0), (1, 0, 0)), -half_y - 8, count, step, 6.6)
    catacombs(stones, Wall((0, -half_y - 5.0, 0), (1, 0, 0), (0, -1, 0)), -half_x - 3, math.ceil((2 * half_x + 8) / 3.4), -0.9)
    catacombs(stones, Wall((half_x + 5.0, 0, 0), (0, 1, 0), (1, 0, 0)), -half_y - 3, math.ceil((2 * half_y + 6) / 3.4), -0.9)
    stones.build()
    roots.build()


def in_plan(plan, build):
    def go():
        lay_out(*plan)
        build()
    return go


PIECES = {
    "floor": in_plan(VAULT, vault_floor), "walls": in_plan(VAULT, vault_walls), "far": lambda: far(*VAULT),
    "hall_floor": in_plan(HALL, hall_floor), "hall_walls": in_plan(HALL, hall_walls), "hall_graves": in_plan(HALL, hall_graves), "hall_far": lambda: far(*HALL),
    "fence": fence, "leaf": leaf, "sarcophagus": sarcophagus, "dais": dais, "grate": grate, "spears": spears, "makers_candles": makers_candles,
    "portal": portal, "gate": door_bars, "daylight": daylight,
}

if __name__ == "__main__":
    # Names after "--" build only those pieces.
    for name in sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else PIECES:
        chance.seed(name)
        start(has_stone=True)
        PIECES[name]()
        finish("dungeon/crypt_" + name)
