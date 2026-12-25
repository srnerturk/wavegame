"""Stone, arches and candles: what every part of the dungeon is built from.

The dungeon is built the way it stands in the game: +X is east and +Y is north, away from the camera.
"""
import random

from kit import *  # noqa: F403


class Stones:
    """Many stones as one part, each with its own shade. Time has rounded them: soft edges, a chipped
    corner now and then, shade deep in the joints. Mortar shows between them."""

    SOFT = 0.035
    CHIPPED = 0.14
    # How deep the edge is, how far it has drawn back, and its shade. One soft step is enough for walls.
    RINGS = ((1.0, 0.0, 0.92), (0.0, 1.0, 1.04))
    JOINT = 0.5
    # A long stone is only dark this close to its back.
    LONG, NEAR_JOINT = 0.5, 0.12

    def __init__(self, colour, seed=1):
        self.colour, self.verts, self.faces, self.tones = colour, [], [], []
        self.random = random.Random(seed)

    def solid(self, back, front, tone=1.0, vary=0.16, shade=lambda _p: 1.0):
        """Closes the space between two outlines with the same number of corners."""
        back, front = self._chip([Vector(p) for p in back], [Vector(p) for p in front])
        n, first = len(back), len(self.verts)
        middle = sum(front, Vector()) / n
        long = (middle - sum(back, Vector()) / n).length
        narrow = min((p - q).length for p, q in zip(front, front[2:] + front[:2]))
        soft = min(self.SOFT, long * 0.6, narrow * 0.2)
        rings = [(back, self.JOINT)]
        if long > self.LONG:
            rings.append(([b.lerp(f, self.NEAR_JOINT / long) for b, f in zip(back, front)], self.RINGS[0][2]))
        for depth, inset, worn in self.RINGS:
            share = 1 - soft * depth / long
            ring = [b.lerp(f, share) for b, f in zip(back, front)]
            rings.append(([p + (middle - p).normalized() * soft * inset for p in ring], worn))
        tone *= 1 + self.random.uniform(-vary, vary)
        for ring, worn in rings:
            self.verts += [tuple(p) for p in ring]
            self.tones += [tone * worn * shade(p) for p in ring]
        last = len(rings) - 1
        self.faces += [tuple(first + i for i in range(n)), tuple(first + last * n + i for i in range(n))]
        for r in range(last):
            a, b = first + r * n, first + (r + 1) * n
            self.faces += [(a + i, a + (i + 1) % n, b + (i + 1) % n, b + i) for i in range(n)]

    def _chip(self, back, front):
        """Breaks a corner off a square stone."""
        if len(back) != 4 or self.random.random() > self.CHIPPED:
            return back, front
        i, size = self.random.randrange(4), self.random.uniform(0.05, 0.12)

        def cut(ring):
            corner, before, after = ring[i], ring[i - 1], ring[(i + 1) % 4]
            points = [corner + (other - corner).normalized() * size for other in (before, after)]
            return ring[:i] + points + ring[i + 1 :]

        return cut(back), cut(front)

    def block(self, low, high, tone=1.0, cut=0.02):
        """An upright block that narrows a little towards its top."""
        (x0, y0, z0), (x1, y1, z1) = low, high
        self.solid(
            [(x0, y0, z0), (x1, y0, z0), (x1, y1, z0), (x0, y1, z0)],
            [(x0 + cut, y0 + cut, z1), (x1 - cut, y0 + cut, z1), (x1 - cut, y1 - cut, z1), (x0 + cut, y1 - cut, z1)],
            tone,
        )

    def build(self):
        part = mesh(self.colour, self.verts, self.faces, sharp=25)
        colours = part.data.color_attributes["Color"].data
        for i, tone in enumerate(self.tones):
            r, g, b, a = colours[i].color
            colours[i].color = (r * tone, g * tone, b * tone, a)
        # Flat faces stay flat and only the edges between them turn softly.
        bpy.ops.object.select_all(action="DESELECT")
        part.select_set(True)
        bpy.context.view_layer.objects.active = part
        bpy.ops.object.shade_smooth_by_angle(angle=math.radians(62))
        part.modifiers.new("flat", "WEIGHTED_NORMAL").keep_sharp = True
        bpy.ops.object.convert(target="MESH")
        return part


class Slabs(Stones):
    """For floors, which fill the picture: a deeper edge whose rim is worn pale."""

    RINGS = ((1.0, 0.0, 0.78), (0.3, 0.6, 1.1), (0.0, 1.7, 1.0))


def slab_shade(half_x, half_y):
    """The floor sinks into shade where it meets a wall."""
    def shade(place):
        return mix(0.5, 1.0, ease(min(half_x - abs(place.x), half_y - abs(place.y)) / 0.8))
    return shade


class Wall:
    """Places things on a wall by how far along, how high and how far out of it they are."""

    def __init__(self, origin, along, out):
        self.origin, self.along, self.out = Vector(origin), Vector(along), Vector(out)

    def at(self, u, h, d=0.0):
        return self.origin + self.along * u + self.out * d + Vector((0, 0, h))

    def turn(self):
        """Turns something that was built facing -Y so that it faces out of the wall."""
        return math.atan2(self.out.x, -self.out.y)

    def outline(self, points, d):
        return [self.at(u, h, d) for u, h in points]

    def face(self, stones, begin, end, low, high, depth=0.05, course=0.42, tone=lambda u, h: 1.0, ragged=0.0):
        """Rows of cut stones."""
        rows = max(1, round((high - low) / course))
        tall = (high - low) / rows
        for row in range(rows):
            u = begin
            h = low + row * tall
            while u < end - 0.01:
                wide = stones.random.uniform(0.6, 1.25)
                if row % 2 and u == begin:
                    wide *= 0.55
                if end - u - wide < 0.4:
                    wide = end - u
                if not (row == rows - 1 and stones.random.random() < ragged):
                    c, gap = 0.025, 0.008
                    a, b, lo, hi = u + gap, u + wide - gap, h + gap, h + tall - gap
                    out = depth * stones.random.uniform(0.6, 1.0)
                    stones.solid(
                        self.outline([(a, lo), (b, lo), (b, hi), (a, hi)], -0.02),
                        self.outline([(a + c, lo + c), (b - c, lo + c), (b - c, hi - c), (a + c, hi - c)], out),
                        tone(u, h),
                    )
                u += wide


def pointed(half, spring, rise, n=6, foot=0.0):
    """The outline of a gothic arch, from the left foot over the point to the right foot."""
    if rise < half * 1.15:
        # Two arcs only meet in a point when the arch is tall, so a low one is a squashed tall one.
        squash = rise / (half * 1.15)
        tall = pointed(half, 0, half * 1.15, n)
        return [(-half, foot), *((u, spring + h * squash) for u, h in tall[1:-1]), (half, foot)]
    c = (half * half - rise * rise) / (2 * half)
    r = half - c
    top = math.atan2(rise, -c)
    right = [(c + r * math.cos(top * i / n), spring + r * math.sin(top * i / n)) for i in range(n + 1)]
    left = [(-u, h) for u, h in right[:-1]]
    return [(-half, foot), *left, *reversed(right), (half, foot)]


def shifted(points, u, h=0.0):
    return [(a + u, b + h) for a, b in points]


def arch(stones, wall, at, inner, outer, back, front, tone=1.0):
    """The stones around an opening. inner and outer are outlines with the same number of points."""
    inner, outer = shifted(inner, *at), shifted(outer, *at)
    for i in range(len(inner) - 1):
        ring = [inner[i], inner[i + 1], outer[i + 1], outer[i]]
        middle = [sum(p[k] for p in ring) / 4 for k in (0, 1)]
        small = [tuple(m + (p - m) * 0.93 for p, m in zip(point, middle)) for point in ring]
        stones.solid(wall.outline(ring, back), wall.outline(small, front), tone)


def pane(colour, wall, points, d, thick=0.02):
    """A flat piece in an opening."""
    back, front = wall.outline(points, d), wall.outline(points, d + thick)
    n = len(points)
    faces = [tuple(range(n)), tuple(range(n, 2 * n))] + [(i, (i + 1) % n, (i + 1) % n + n, i + n) for i in range(n)]
    return mesh(colour, [tuple(p) for p in back + front], faces)


def candles(at, count, chance, spread=0.09, lit=True):
    """Half-burnt candles that stand together. The game itself lights those that are not lit."""
    x, y, z = at
    for i in range(count):
        a = 2.4 * i + 0.5
        r = spread * math.sqrt(i / max(1, count - 1)) if count > 1 else 0
        tall = chance.uniform(0.10, 0.26)
        place = (x + r * math.cos(a), y + r * math.sin(a), z)
        lathe("wax", [(0.038, 0), (0.03, 0.02), (0.027, tall), (0.012, tall - 0.01)], place, n=6)
        if lit:
            lathe("candle", [(0.0005, 0), (0.02, 0.03), (0.012, 0.065), (0.0005, 0.11)], (place[0], place[1], z + tall), n=5)


def chain(begin, end, size=0.05, colour="dark_steel", sag=0.0):
    """Links that hang between two points."""
    begin, end = Vector(begin), Vector(end)
    count = max(2, round((end - begin).length / (size * 2.3)))
    spots = [begin.lerp(end, i / count) - Vector((0, 0, sag * 4 * (i / count) * (1 - i / count))) for i in range(count + 1)]
    for i in range(count):
        way = (spots[i + 1] - spots[i]).to_track_quat("X", "Z").to_euler()
        way = (way.to_quaternion() @ Quaternion((1, 0, 0), PI / 2 * (i % 2))).to_euler()
        ring(colour, spots[i].lerp(spots[i + 1], 0.5), size, size * 0.24, way, (1.35, 0.8, 1), n=8, sides=3)


def gargoyle(at, turn, size=1.0, wings=True):
    """A crouching stone beast that looks along -Y before it is turned."""
    first = len(parts())
    ball("stone_pale", (0, 0.05, 0.16), (0.17, 0.24, 0.17), n=8)
    gargoyle_head((0, -0.24, 0.34), 0.62)
    for k in (-1, 1):
        ball("stone_pale", (k * 0.16, 0.08, 0.1), (0.08, 0.16, 0.12), n=7)
        tube("stone_pale", (k * 0.12, -0.12, 0.2), (k * 0.13, -0.27, 0.02), 0.05, 0.04, 6)
        if wings:
            plate("stone", [(0, 0.1), (0.1, 0.5), (0.34, 0.62), (0.27, 0.42), (0.36, 0.34), (0.24, 0.24), (0.27, 0.1)], 0.035, (k * 0.09, 0.16, 0.16), (0, 0, 0.5 * k) if k > 0 else (0, 0, PI - 0.5))
    settle(first, at, turn, size)


def gargoyle_head(at, size, mouth="black"):
    first = len(parts())
    ball("stone_pale", (0, 0.05, 0.05), (0.25, 0.27, 0.23), n=10)
    box("stone_pale", (0, -0.2, 0.045), (0.24, 0.24, 0.13), bevel=0.04)
    box("stone_pale", (0, -0.16, -0.19), (0.22, 0.24, 0.07), (0.3, 0, 0), 0.025)
    ball(mouth, (0, -0.16, -0.075), (0.105, 0.14, 0.085), n=8)
    ball("stone", (0, -0.31, 0.1), (0.07, 0.05, 0.045), n=6)
    for k in (-1, 1):
        ball("black", (k * 0.11, -0.185, 0.145), (0.05, 0.04, 0.032), (0, k * 0.4, 0), 7)
        box("stone", (k * 0.11, -0.2, 0.2), (0.15, 0.1, 0.05), (0.2, k * 0.45, 0), 0.02)
        for x, y in ((0.045, -0.3), (0.095, -0.25)):
            lathe("bone", [(0.022, 0), (0.0005, 0.085)], (k * x, y, 0.0), (PI, 0, 0), n=5)
        lathe("bone", [(0.02, 0), (0.0005, 0.07)], (k * 0.08, -0.26, -0.15), n=5)
        for (a, b, r1, r2) in (((0.15, 0.04, 0.2), (0.25, 0.09, 0.36), 0.06, 0.042), ((0.25, 0.09, 0.36), (0.24, 0.02, 0.5), 0.042, 0.006)):
            tube("stone", (k * a[0], a[1], a[2]), (k * b[0], b[1], b[2]), r1, r2, 6)
        lathe("stone_pale", [(0.07, 0), (0.0005, 0.22)], (k * 0.2, 0.05, 0.06), (0.4, k * 1.25, 0), (0.45, 1, 1), n=6)
    settle(first, at, 0, size)


def settle(first, at, turn, size=1.0):
    """Moves the parts made since `first` to their place."""
    place = Matrix.Translation(at) @ Matrix.Rotation(turn, 4, "Z") @ Matrix.Scale(size, 4)
    for part in parts()[first:]:
        part.data.transform(place)
