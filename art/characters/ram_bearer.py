"""The gate-breaker of the palace guard: as wide as a door, behind a shield that carries a ram's head. Once it
runs it cannot stop, not even where the floor ends."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from biped import *  # noqa: E402,F403

HIP, KNEE, ANKLE = (0.19, 0.0, 0.67), (0.225, -0.03, 0.39), (0.24, 0.0, 0.11)
SHOULDER, ELBOW, WRIST = (0.47, 0.0, 1.27), (0.60, 0.03, 0.99), (0.62, -0.06, 0.73)
BUILD = Build(HIP, KNEE, ANKLE, 0.26, SHOULDER, ELBOW, WRIST, waist=0.76, chest=0.97, neck=1.40, crown=1.85)
WALK = Gait(speed=2.6, frames=38, stance=0.35, front=-0.28)
CHARGE = Gait(speed=9.0, frames=20, stance=0.19, front=-0.27)
# The rules let it paw the floor for 48 frames; then it is gone.
LENGTH = 48
UP = Vector((0, 0, 1))
# The middle of the shield, seen from the hand that holds it.
ASIDE = -0.26
SHIELD = Vector((WRIST[0] + ASIDE, WRIST[1] - 0.16, WRIST[2]))
EXTRAS = {
    # The shield hangs on the fist but keeps its own bearing.
    "shield": ("hand.L", WRIST, (WRIST[0], WRIST[1], WRIST[2] + 0.4)),
    "cloak": ("chest", (0, 0.27, 1.3), (0, 0.33, 0.8)),
}


# --- shape -------------------------------------------------------------------------------------


def sweep(colour, points, radii, n=8):
    """A thick line through points that may curl any way it likes."""
    points = [Vector(p) for p in points]
    verts, faces = [], []
    normal = None
    for i, (point, radius) in enumerate(zip(points, radii)):
        way = (points[min(i + 1, len(points) - 1)] - points[max(i - 1, 0)]).normalized()
        normal = normal or way.orthogonal()
        normal = (normal - way * way.dot(normal)).normalized()
        other = way.cross(normal)
        for j in range(n):
            a = 2 * PI * j / n
            verts.append(point + (normal * math.cos(a) + other * math.sin(a)) * radius)
    for i in range(len(points) - 1):
        for j in range(n):
            k = (j + 1) % n
            faces.append((i * n + j, i * n + k, (i + 1) * n + k, (i + 1) * n + j))
    faces += [tuple(range(n)), tuple((len(points) - 1) * n + j for j in range(n))]
    return mesh(colour, verts, faces, sharp=35)


def legs():
    for s, k in SIDES.items():
        on(f"thigh.{s}")
        tube("mail", side(HIP, k), side(KNEE, k), 0.165, 0.125, 9)
        lathe("dark_steel", [(0.165, 0.42), (0.19, 0.53), (0.185, 0.62)], (0.215 * k, -0.015, 0), n=10)
        on(f"shin.{s}")
        lathe("dark_steel", [(0.135, 0.05), (0.13, 0.16), (0.155, 0.30), (0.15, 0.38)], (0.235 * k, 0, 0), n=10)
        ball("parade_steel", (0.232 * k, -0.115, 0.40), (0.105, 0.075, 0.105), n=8)
        ring("dead_gold", (0.235 * k, 0, 0.335), 0.158, 0.014, n=10, sides=4)
        on(f"foot.{s}")
        ball("dark_steel", (0.24 * k, -0.05, 0.075), (0.125, 0.185, 0.08), n=8)
        on(f"toe.{s}")
        ball("parade_steel", (0.24 * k, -0.185, 0.055), (0.105, 0.095, 0.058), n=8)


def torso():
    on("hips")
    lathe("mail", [(0.3, 0.56), (0.31, 0.68), (0.3, 0.78)], scale=(1, 0.84, 1), n=12)
    for i in range(8):
        a = 2 * PI * i / 8 + PI / 8
        plate("dark_steel", [(-0.105, 0), (0.105, 0), (0.095, -0.2), (0, -0.255), (-0.095, -0.2)], 0.028, (0.32 * math.cos(a), 0.275 * math.sin(a), 0.77), (0.17, 0, a + PI / 2), 0.006)
    on("spine")
    lathe("dark_steel", [(0.315, 0.76), (0.365, 0.87), (0.36, 0.98)], scale=(1, 0.84, 1), n=14)
    lathe("dark_leather", [(0.325, -0.04), (0.342, 0), (0.325, 0.04)], (0, 0, 0.785), scale=(1, 0.86, 1), n=14)
    box("dead_gold", (0, -0.295, 0.785), (0.15, 0.04, 0.1), bevel=0.015)
    on("chest")
    lathe("dark_steel", [(0.35, 0.95), (0.42, 1.08), (0.42, 1.22), (0.33, 1.36), (0.21, 1.42)], scale=(1, 0.78, 1), n=16)
    ring("dead_gold", (0, 0, 0.965), 0.358, 0.018, scale=(1, 0.8, 1), n=16, sides=4)
    # A high collar takes the shock; the head sits deep in it.
    lathe("parade_steel", [(0.235, 1.34), (0.285, 1.42), (0.295, 1.52)], (0, -0.02, 0), scale=(1, 0.92, 1), arc=(0.1 * PI, 0.9 * PI), n=9, thick=0.03)
    for k in (-1, 1):
        for i in range(3):
            ball("dead_gold", (0.13 * k * (i + 0.6), -0.335 + 0.03 * i * i, 1.15), 0.024, n=5)


def cloak():
    """A short parade cloak, torn by every door it went through."""
    on("cloak")

    def cloth(u, v):
        ragged = (0.1 * (round(u * 8) % 2) + 0.05 * (round(u * 8) % 3)) * (v > 0.95)
        a = (u - 0.5) * 2
        return a * (0.36 + 0.06 * v), 0.365 + 0.05 * v - 0.12 * a * a + 0.02 * math.sin(a * 8) * v, 1.37 - (0.72 - ragged) * v

    sheet("plum_tile", cloth, 8, 5, 0.018)


def arms():
    for s, k in SIDES.items():
        on(f"upper_arm.{s}")
        tube("mail", side(SHOULDER, k), side(ELBOW, k), 0.145, 0.12, 8)
        for i, (r, colour) in enumerate(((0.255, "parade_steel"), (0.215, "dark_steel"), (0.185, "dark_steel"))):
            dome = [(r, -0.08), (r * 0.98, 0), (r * 0.74, 0.1), (0.0005, 0.145)]
            if i == 0:
                dome = [(r, -0.08), (r * 0.97, 0.01), (r * 0.8, 0.095), (r * 0.46, 0.155), (0.0005, 0.178)]
            lathe(colour, dome, (k * (0.45 + 0.05 * i), 0, 1.335 - 0.09 * i), (0, k * (0.38 + 0.18 * i), 0), n=11, sharp=50)
        ring("dead_gold", (k * 0.42, 0, 1.262), 0.253, 0.017, (0, k * 0.38, 0), n=12, sides=4)
        on(f"fore_arm.{s}")
        way = Vector(side(WRIST, k)) - Vector(side(ELBOW, k))
        turn = way.to_track_quat("Z", "Y").to_euler()
        lathe("dark_steel", [(0.12, -0.02), (0.125, 0.08), (0.16, 0.24)], side(ELBOW, k), turn, n=10)
        ring("dead_gold", Vector(side(ELBOW, k)) + way * 0.83, 0.16, 0.014, turn, n=10, sides=4)
        on(f"hand.{s}")
        ball("parade_steel", (0.62 * k, -0.1, 0.73), (0.115, 0.12, 0.115), n=8)
        for i in range(3):
            box("dead_gold", ((0.565 + 0.055 * i) * k, -0.19, 0.785), (0.042, 0.05, 0.04), bevel=0.01)


def helm():
    """A jouster's helm: the lower half juts out, and it can only look over it with its head down."""
    on("head")
    lathe("parade_steel", [(0.17, 1.40), (0.195, 1.50), (0.2, 1.62), (0.185, 1.72), (0.12, 1.80), (0.0005, 1.825)], (0, -0.06, 0), scale=(1, 1.08, 1), n=14)
    jaw = [(-0.2, -0.07, 1.36), (0, -0.33, 1.36), (0.2, -0.07, 1.36), (-0.206, -0.08, 1.60), (0, -0.40, 1.615), (0.206, -0.08, 1.60)]
    mesh("dark_steel", jaw, [(0, 1, 4, 3), (1, 2, 5, 4), (3, 4, 5), (0, 2, 1), (0, 3, 5, 2)], bevel=0.012)
    ball("black", (0, -0.2, 1.645), (0.15, 0.085, 0.045), n=10)
    for k in (-1, 1):
        ball("eye_hollow", (0.062 * k, -0.274, 1.648), (0.034, 0.018, 0.017), (0, -0.25 * k, 0), n=7)
        tube("dead_gold", (0, -0.402, 1.612), (0.206 * k, -0.085, 1.6), 0.014, 0.014, 5)
    plate("dead_gold", [(-0.2, 0), (-0.12, 0.11), (0.05, 0.19), (0.22, 0.14), (0.3, -0.06), (0.19, 0.0)], 0.034, (0, -0.06, 1.78), (0, 0, PI / 2), 0)


def ram_shield():
    on("shield")
    middle = SHIELD
    half, low, high = 0.45, -0.56, 0.58

    def outline(v):
        """Straight sides, a round top and a blunt point below."""
        z = mix(low, high, v)
        if v > 0.68:
            return half * math.sqrt(max(0.0, 1 - ((v - 0.68) / 0.34) ** 2)), z
        return half * min(1, 0.45 + 0.55 * (v / 0.3)), z

    def face(grow, inset=1.0):
        def shape(u, v):
            a = (u - 0.5) * 2
            wide, z = outline(v)
            return middle.x + a * wide * inset, middle.y - grow - 0.12 * (1 - (a * wide / half) ** 2), middle.z + z * inset

        return shape

    sheet("plum_tile", face(0), 8, 9, 0.05)
    edge = []
    for v in [i / 10 for i in range(11)]:
        edge.append(face(0.01)(1, v))
    edge += [face(0.01)(0, v) for v in [1 - i / 10 for i in range(11)]]
    sweep("parade_steel", [*edge, edge[0]], [0.036] * (len(edge) + 1), 6)
    # Four iron arms hold the ram's head.
    for x, z in ((0.33, 0.33), (-0.33, 0.33), (0.29, -0.27), (-0.29, -0.27)):
        tube("dead_gold", middle + Vector((x * 0.25, -0.15, z * 0.25)), middle + Vector((x, -0.075, z)), 0.032, 0.024, 5)
        ball("dead_gold", middle + Vector((x, -0.08, z)), 0.04, n=6)
    ram(middle + Vector((0, -0.13, 0.05)))


def ram(at):
    """The head is a battering ram first: a forehead of iron, a long nose, horns that curl once and a half."""

    def spot(x, y, z):
        return at + Vector((x, y, z))

    ball("parade_steel", spot(0, -0.07, 0.05), (0.15, 0.15, 0.17), n=10)
    lathe("parade_steel", [(0.135, 0), (0.105, 0.13), (0.075, 0.27), (0.04, 0.30)], spot(0, -0.1, 0.02), (PI / 2 + 0.75, 0, 0), (1, 1.05, 1), n=8, sharp=30)
    box("dead_gold", spot(0, -0.215, 0.06), (0.075, 0.06, 0.25), (-0.55, 0, 0), 0.015)
    for k in (-1, 1):
        ball("black", spot(0.032 * k, -0.325, -0.17), (0.014, 0.018, 0.018), n=5)
        ball("black", spot(0.105 * k, -0.185, 0.045), (0.036, 0.03, 0.026), n=6)
        ball("eye_hollow", spot(0.112 * k, -0.205, 0.045), (0.018, 0.014, 0.012), n=5)
        steps = 20
        points, radii = [], []
        for i in range(steps + 1):
            t = i / steps
            a = math.radians(148 - 500 * t)
            r = 0.205 * (1 - 0.66 * t)
            points.append(spot(k * (0.262 + r * math.cos(a)), -0.09 - 0.17 * t - 0.03 * math.sin(a), 0.08 + r * math.sin(a)))
            # Every other ring stands out: the ridges of the horn.
            radii.append(mix(0.092, 0.012, t**1.15) * (1.0 if i % 2 else 0.86))
        sweep("marble_pale", points, radii, 8)


# --- movement ----------------------------------------------------------------------------------


class Moves(Biped):
    def shield(self, place, turn=0.0, lean=0.0, tilt=0.0):
        """Puts the fist on a point. turn is where the shield looks, lean tips its upper edge ahead."""
        self.reach("L", place, (0.9, 0.5, -0.5))
        ahead = heading(turn)
        up = Quaternion(ahead.cross(UP), math.radians(-lean)) @ UP
        up = Quaternion(ahead, math.radians(tilt)) @ up
        self.rig.aim("shield", up, ahead)

    def cloak(self, back, sway=0.0):
        a = math.radians(back)
        self.rig.aim("cloak", (sway, math.sin(a), -math.cos(a)))

    def idle(self, p):
        rig, breath = self.rig, math.sin(2 * PI * p)
        rig.moved["pelvis"] = (0, 0, -0.045 + 0.01 * breath)
        rig.turn("pelvis", z=-10)
        self.stand(0.13, 0.1)
        rig.turn("spine", x=7)
        rig.turn("chest", x=6 + 1.5 * breath, z=-4)
        rig.turn("head", x=-8, z=12 + 5 * math.sin(2 * PI * p))
        self.shield((0.46, -0.44, 0.80 + 0.012 * breath), 4, 5)
        self.arm("R", heading(65, -1.7), heading(20, -1.2 + 0.05 * breath))
        self.cloak(9 + 2 * breath)

    def run(self, p):
        rig, swing = self.rig, math.cos(2 * PI * (p - 0.02))
        step = math.sin(4 * PI * p - 0.75 * PI)
        rig.moved["pelvis"] = (0.03 * math.sin(2 * PI * p), 0, -0.085 + 0.035 * step)
        rig.turn("pelvis", x=4, z=-7 * swing, y=5 * swing)
        self.run_legs(p, WALK)
        rig.turn("spine", x=11, z=4 * swing, y=-6 * swing)
        rig.turn("chest", x=9, z=5 * swing)
        rig.turn("head", x=-13, z=-3 * swing)
        self.shield((0.46, -0.47, 0.80 + 0.03 * step), 2 + 3 * swing, 6, 3 * swing)
        self.arm("R", heading(60, -1.5) + Vector((0, -0.7 * swing, 0)), heading(20, -0.7 + 0.3 * swing))
        self.cloak(18 + 6 * step, 0.05 * swing)

    def charge(self, p):
        """Head down behind the horns. The feet drum; the shield does not move."""
        rig, swing = self.rig, math.cos(2 * PI * (p - 0.02))
        step = math.sin(4 * PI * p - 0.75 * PI)
        rig.moved["pelvis"] = (0, 0, -0.13 + 0.03 * step)
        rig.turn("pelvis", x=14, z=-14 - 6 * swing)
        self.run_legs(p, CHARGE)
        rig.turn("spine", x=22, z=3 * swing)
        rig.turn("chest", x=16, z=-4 + 3 * swing)
        rig.turn("head", x=-18, z=16)
        self.shield((0.25, -0.74, 0.76 + 0.015 * step), 0, 17, 2 * swing)
        self.arm("R", heading(150, -0.7) + Vector((0, -0.5 * swing, 0)), heading(100, -0.7 - 0.3 * swing))
        self.cloak(62 + 8 * step, 0.05 * swing)

    def attack(self, p):
        """The shield comes down, the right hoof rakes the floor twice, and it is off."""
        t = p * LENGTH
        self.charge(0)
        turned, moved = dict(self.rig.turned), dict(self.rig.moved)
        self.rig.clear()
        self.paw(t)
        off = ease((t - 39) / 9)
        for bone in set(turned) | set(self.rig.turned):
            self.rig.turned[bone] = self.rig.turned.get(bone, Quaternion()).slerp(turned.get(bone, Quaternion()), off)
        for bone in set(moved) | set(self.rig.moved):
            here, there = (Vector(m.get(bone, (0, 0, 0))) for m in (self.rig.moved, moved))
            self.rig.moved[bone] = here.lerp(there, off)

    def paw(self, t):
        rig, floor = self.rig, BUILD.ankle[2]
        down = ease(t / 11)
        # (y, height, tilt) of the pawing foot: lifted ahead, slammed down, dragged back; twice.
        rake = through([
            (0, (0.13, 0.0, 0.0)), (8, (-0.12, 0.2, -12.0)), (13, (-0.24, 0.02, 0.0)), (22, (0.32, 0.085, 34.0)),
            (28, (-0.10, 0.22, -12.0)), (32, (-0.24, 0.02, 0.0)), (41, (0.34, 0.085, 34.0)), (48, (0.34, 0.085, 34.0)),
        ], t)
        drag = through([(0, 0.0), (13, 0.0), (22, 1.0), (30, 0.0), (32, 0.0), (41, 1.0), (48, 1.0)], t)
        rig.moved["pelvis"] = (0.05 * down, 0.07 * down - 0.05 * drag, -0.045 - 0.075 * down)
        rig.turn("pelvis", x=8 * down, z=-10 - 10 * down)
        self.leg("L", (-0.13 - 0.06 * down, floor), wide=0.12)
        self.leg("R", (rake[0], floor + rake[1]), rake[2], wide=0.12)
        rig.turn("spine", x=10 + 12 * down + 5 * drag, z=-3 * down)
        rig.turn("chest", x=8 + 12 * down)
        rig.turn("head", x=-8 - 8 * down + 10 * drag, z=12 + 6 * down)
        place = Vector((0.46, -0.44, 0.80)).lerp(Vector((0.30, -0.60, 0.70 - 0.03 * drag)), down)
        self.shield(place, 4 * (1 - down), 5 + 16 * down + 4 * drag)
        home, back = (heading(65, -1.7), heading(20, -1.2)), (heading(125, -0.6), heading(100, -0.4 - 0.4 * drag))
        self.arm("R", *(a.normalized().lerp(b.normalized(), down) for a, b in zip(home, back)))
        self.cloak(9 + 16 * down + 8 * drag)

    def hurt(self, p):
        self.idle(0)
        rig, hit = self.rig, math.sin(PI * min(1, p + 0.25))
        rig.turn("spine", x=10 - 17 * hit)
        rig.turn("chest", x=8 - 13 * hit, z=-4 + 14 * hit)
        rig.turn("head", x=-8 - 14 * hit, z=12, y=12 * hit)
        self.shield((0.46 + 0.1 * hit, -0.44 + 0.08 * hit, 0.80 - 0.05 * hit), -18 * hit, 5 - 12 * hit, 10 * hit)
        self.arm("R", heading(75, -1.7 + 1.3 * hit), heading(30, -1.2 + 1.4 * hit))
        self.cloak(9 + 16 * hit)

    def teeter(self, p):
        """On its toes over nothing. The heavy shield pulls ahead, everything else pulls back."""
        rig, way, floor = self.rig, 2 * PI * p, BUILD.ankle[2]
        rock = math.sin(way)
        rig.moved["pelvis"] = (0.05 * math.cos(way), 0.12 + 0.05 * rock, -0.10 - 0.02 * rock)
        rig.turn("pelvis", x=8 - 6 * rock)
        self.leg("L", (-0.02, floor + 0.075), 26, wide=0.16)
        self.leg("R", (-0.14 - 0.12 * rock, floor + 0.13 + 0.1 * rock), -10 + 14 * rock, wide=0.22)
        rig.turn("spine", x=16 - 20 * rock, y=7 * math.cos(way))
        rig.turn("chest", x=6 - 10 * rock, y=8 * math.cos(way), z=8 * math.cos(way))
        rig.turn("head", x=10 + 12 * rock, y=-8 * math.cos(way))
        # The arms row in circles, half a turn apart.
        self.shield((0.86 + 0.05 * rock, -0.24 - 0.24 * math.cos(way), 1.08 + 0.26 * math.sin(way)), -38 + 8 * rock, -10 * math.sin(way), 20 + 16 * math.cos(way))
        around = way + PI
        self.arm("R", heading(82, 0.15 + 0.75 * math.sin(around)) + Vector((0, -0.6 * math.cos(around), 0)), heading(75, 0.35 + 1.0 * math.sin(around + 0.5)) + Vector((0, -0.9 * math.cos(around + 0.5), 0)))
        self.cloak(24 - 14 * rock, 0.2 * math.cos(way))


start()
rig = skeleton(BUILD, EXTRAS)
for part in (legs, torso, cloak, arms, helm, ram_shield):
    part()
moves = Moves(rig, BUILD)
rig.clip("idle", 100, moves.idle, loops=True, every=4)
rig.clip("run", WALK.frames, moves.run, loops=True)
rig.clip("charge", CHARGE.frames, moves.charge, loops=True)
rig.clip("attack", LENGTH, moves.attack)
rig.clip("hurt", 14, moves.hurt)
rig.clip("teeter", 42, moves.teeter, loops=True)
finish("ram_bearer", rig)
