"""A robed mage with a burning coal on its staff. Nobody has seen its face, or its feet."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from acting import *  # noqa: E402,F403

HIP, KNEE, ANKLE = (0.10, 0.0, 0.70), (0.11, -0.02, 0.40), (0.12, 0.0, 0.08)
SHOULDER, ELBOW, WRIST = (0.22, 0.0, 1.20), (0.32, 0.02, 0.98), (0.36, -0.06, 0.78)
BUILD = Build(HIP, KNEE, ANKLE, 0.18, SHOULDER, ELBOW, WRIST, waist=0.80, chest=1.0, neck=1.3, crown=1.6)
CAST, LENGTH = 7, 56

EXTRAS = {
    "robe1": ("hips", (0, 0, 0.72), (0, 0, 0.4)),
    "robe2": ("robe1", (0, 0, 0.4), (0, 0, 0.05)),
    "coal": ("hand.R", (-0.36, -0.06, 1.62), (-0.36, -0.06, 1.75)),
}


def robe():
    folds, rows = 20, 8

    def skirt(u, v):
        a = 2 * PI * u
        r = 0.18 + 0.2 * v ** 1.3 + 0.022 * math.cos(a * 7) * v
        ragged = 0.035 * (round(u * folds) % 2) * (v > 0.99)
        return r * math.cos(a), r * 0.88 * math.sin(a), 0.82 - (0.79 - ragged) * v

    def share(place):
        v = (0.82 - place.z) / 0.79
        if v < 0.2:
            return {"hips": 1.0}
        if v < 0.55:
            s = ease((v - 0.2) / 0.35)
            return {"hips": 1 - s, "robe1": s}
        s = ease((v - 0.55) / 0.35)
        return {"robe1": 1 - s, "robe2": s}

    weigh(sheet("violet", skirt, folds, rows, 0.014), share)
    weigh(lathe("black", [(0.22, 0.12), (0.12, 0.75)], n=12), share)

    def panel(u, v):
        x = (u - 0.5) * (0.15 + 0.05 * v)
        r = 0.2 + 0.2 * v ** 1.3
        return x, -r * 0.9, 0.82 - 0.7 * v

    weigh(sheet("violet_dark", panel, 2, 8, 0.014), share)
    for u in (0, 1):
        for j in range(8):
            weigh(tube("gold", panel(u, j / 8), panel(u, (j + 1) / 8), 0.012, 0.012, 4), share)
    for s, k in SIDES.items():
        on(f"foot.{s}")
        ball("dark_leather", (0.12 * k, -0.05, 0.04), (0.055, 0.11, 0.04), n=6)
        on(f"toe.{s}")
        ball("dark_leather", (0.12 * k, -0.15, 0.035), (0.045, 0.06, 0.035), n=6)
    on("spine")
    lathe("violet", [(0.19, 0.78), (0.185, 0.9), (0.21, 1.03)], scale=(1, 0.82, 1), n=12)
    lathe("leather", [(0.195, -0.03), (0.21, 0), (0.195, 0.03)], (0, 0, 0.83), scale=(1, 0.86, 1), n=12)
    box("gold", (0, -0.175, 0.83), (0.08, 0.025, 0.075))
    box("wine", (0.2, -0.05, 0.72), (0.05, 0.15, 0.19), (0, 0, 0.15), 0.01)
    box("bone", (0.205, -0.045, 0.72), (0.036, 0.15, 0.17), (0, 0, 0.15), 0)
    on("chest")
    lathe("violet", [(0.205, 1.0), (0.22, 1.12), (0.16, 1.25), (0.08, 1.3)], scale=(1, 0.8, 1), n=12)
    lathe("violet_dark", [(0.33, 1.09), (0.29, 1.19), (0.2, 1.28), (0.12, 1.32)], scale=(1, 0.8, 1), n=14)
    ring("gold", (0, 0, 1.092), 0.328, 0.014, scale=(1, 0.8, 1), n=14, sides=4)
    lathe("gold", [(0.045, 0), (0.035, 0.02)], (0, -0.225, 1.2), (PI / 2 - 0.4, 0, 0), n=8)
    ball("ember", (0, -0.24, 1.21), 0.024, n=6)


def arms():
    for s, k in SIDES.items():
        on(f"upper_arm.{s}")
        tube("violet", side(SHOULDER, k), side(ELBOW, k), 0.09, 0.085, 8)
        on(f"fore_arm.{s}")
        way = Vector(side(WRIST, k)) - Vector(side(ELBOW, k))
        spin = way.to_track_quat("Z", "Y").to_euler()
        lathe("violet", [(0.08, -0.02), (0.1, 0.1), (0.14, 0.2)], side(ELBOW, k), spin, n=9)
        lathe("black", [(0.12, 0.19), (0.05, 0.196)], side(ELBOW, k), spin, n=9)
        ring("gold", Vector(side(ELBOW, k)) + way * 0.9, 0.138, 0.011, spin, n=9, sides=4)
        on(f"hand.{s}")
        ball("bone", (0.36 * k, -0.1, 0.78), (0.042, 0.06, 0.048), n=6)
        for i in (-1, 0, 1):
            tube("bone", (0.36 * k + 0.024 * i, -0.13, 0.79), (0.36 * k + 0.034 * i, -0.2, 0.775), 0.013, 0.007, 4)


def hood():
    on("head")
    ball("black", (0, -0.03, 1.44), (0.135, 0.13, 0.15), n=10)
    for k in (-1, 1):
        ball("ember", (k * 0.052, -0.15, 1.45), (0.03, 0.018, 0.016), (0, -k * 0.35, 0), 6)

    def shape(u, v):
        a = (u - 0.5) * 2 * 2.5
        if v < 0.4:
            r = mix(0.2, 0.19, v / 0.4)
        else:
            r = mix(0.19, 0.0005, ((v - 0.4) / 0.6) ** 0.8)
        bent = max(0, v - 0.45) ** 2
        return r * math.sin(a), r * 1.05 * math.cos(a) + 0.55 * bent - 0.02, 1.27 + 0.78 * v - 0.25 * bent

    sheet("violet", shape, 14, 9, 0.02)
    for i in range(5):
        for k in (-1, 1):
            v1, v2 = 0.08 * i, 0.08 * (i + 1)
            u = 0.5 + 0.5 * k
            tube("gold", shape(u, v1), shape(u, v2), 0.013, 0.013, 4)


def staff():
    """Held upright, so it is built upright: the hand's bone only has to point ahead."""
    on("hand.R")
    x, y = -0.36, -0.1
    tube("wood_dark", (x, y, 0.06), (x, y, 1.42), 0.022, 0.028, 6)
    for z in (0.62, 0.95, 1.38):
        ring("gold", (x, y, z), 0.032, 0.011, n=8, sides=4)
    for i in range(4):
        a = i * PI / 2 + PI / 4
        c, s = math.cos(a), math.sin(a)
        points = [(x + 0.02 * c, y + 0.02 * s, 1.4), (x + 0.11 * c, y + 0.11 * s, 1.5), (x + 0.12 * c, y + 0.12 * s, 1.63), (x + 0.05 * c, y + 0.05 * s, 1.76)]
        for p, q, r1, r2 in zip(points, points[1:], (0.022, 0.019, 0.015), (0.019, 0.015, 0.003)):
            tube("dark_steel", p, q, r1, r2, 5)
    on("coal")
    ball("ember", (x, y, 1.6), (0.07, 0.07, 0.085), n=8)


ROBE = Dangling(("robe1", "robe2"), bounces=1.7, calm=0.4, heavy=0.8, airy=0.47)


class Moves(Actor):
    """Hangs in the air rather than stands on the floor. The coal leads, and the rest of him drifts after it."""

    def staff_arm(self, forth=0.0, rise=0.0, tip=0.0, aside=0.0):
        """The staff is upright as long as the hand points ahead. tip leans its head forward, aside to his left."""
        up = Vector((math.sin(math.radians(aside)), 0, 1)).normalized()
        ahead = Quaternion((1, 0, 0), math.radians(tip)) @ Vector((0, -1, 0))
        up = Quaternion((1, 0, 0), math.radians(tip)) @ up
        self.arm("R", heading(48 - 20 * forth, -1.0 + 1.3 * rise), heading(4, 0.15 + 0.9 * rise), ahead, up)

    def float(self, height, trail, aside=0.0):
        """His feet hang under him, inside the robe."""
        self.rig.moved["pelvis"] = (aside, 0, height)
        for s in SIDES:
            self.rig.turn(f"thigh.{s}", x=trail * 0.7)
            self.rig.turn(f"shin.{s}", x=trail * 0.5)
            self.rig.turn(f"foot.{s}", x=trail * 0.8)

    def idle(self, p):
        """He circles around his own staff like smoke, and the free hand feeds the coal."""
        rig, breath, lean = self.rig, wave(p, 0, 2), wave(p)
        feed = 0.5 + 0.5 * wave(p, 0.25)
        self.float(0.026 + 0.022 * breath, 0, 0.03 * lean)
        rig.turn("pelvis", y=2 * lean, z=5 * wave(p, 0.25))
        rig.turn("spine", x=6 - 1.5 * wave(p, 0.08, 2), y=-3 * lean, z=2 * lean)
        rig.turn("chest", x=6 - 2.5 * wave(p, 0.12, 2), y=-2 * lean, z=5 * lean)
        rig.turn("head", x=-4 + 4 * wave(p, 0.2, 2), y=5 * wave(p, 0.15), z=-16 * wave(p, 0.1))
        self.staff_arm(0.05 * breath, 0.05 * wave(p, 0.1, 2), 3 * wave(p, 0.15, 2), 4 * wave(p, 0.12))
        turn = 2 * PI * 2 * p
        self.arm(
            "L", heading(-58 + 8 * feed, -1.5 + 0.45 * feed), heading(20 + 12 * math.sin(turn), 0.15 + 0.45 * feed + 0.12 * math.cos(turn)),
            heading(40 + 22 * math.sin(turn - 0.7), 0.35 + 0.6 * feed + 0.25 * math.cos(turn - 0.7)),
        )
        rig.moved["coal"] = (0.012 * math.sin(turn), 0.012 * math.cos(turn), 0.02 * wave(p, 0.1, 2))
        rig.sized["coal"] = 1 + 0.06 * feed + 0.03 * wave(p, 0, 7)

    def run(self, p):
        """Glides in long pushes, leaning into them, and the robe streams behind."""
        rig, push, late, sway = self.rig, wave(p, 0, 2), wave(p, 0.18, 2), wave(p)
        self.float(0.035 + 0.026 * push, 17, 0.035 * sway)
        rig.turn("pelvis", x=9 - 2 * push, y=5 * sway, z=-5 * wave(p, 0.25))
        rig.turn("spine", x=12 - 3 * push, y=-3 * sway, z=3 * wave(p, 0.25))
        rig.turn("chest", x=8 - 3 * late, y=-3 * sway, z=7 * wave(p, 0.25))
        rig.turn("head", x=-22 + 6 * late, y=4 * sway, z=-5 * wave(p, 0.3))
        self.staff_arm(0.4 + 0.1 * push, 0.08 * late, 9 + 5 * late, 3 * sway)
        self.arm("L", heading(-78, -0.9 + 0.12 * late) + Vector((0, 0.35, 0)), heading(-58, -0.3 + 0.2 * late) + Vector((0, 0.35, 0)), heading(-70 + 12 * sway, 0.1 + 0.4 * wave(p, 0.28, 2)))
        rig.moved["coal"] = (0, 0.02 + 0.012 * late, 0.012 * push)
        rig.sized["coal"] = 1 + 0.05 * push

    def attack(self, p):
        """The spell falls at once: the staff is thrown up within a breath, held there, and driven into the floor."""
        rig, t = self.rig, p * LENGTH
        crouch, up, bent, down = flow([
            (0, (0.0, 0.0, 0.0, 0.0)), (3, (0.7, 0.05, 0.0, 0.0)), (CAST, (0.0, 1.0, 0.6, 0.0)), (11, (0.0, 1.16, 1.0, 0.0)), (17, (0.0, 1.0, 0.7, 0.0)),
            (32, (0.0, 1.06, 0.85, 0.0)), (36, (0.0, 1.14, 1.0, 0.0)), (42, (0.0, 0.05, -0.3, 1.0)), (46, (0.0, 0.10, -0.1, 0.7)), (LENGTH, (0.0, 0.0, 0.0, 0.0)),
        ], t)
        shiver, circle = math.sin(t * 1.7) * min(1.0, up), t * 0.34
        self.float(0.03 + 0.12 * up - 0.06 * crouch - 0.05 * down, 6 * up)
        rig.turn("pelvis", x=-5 * bent + 5 * down, z=-7 * bent)
        rig.turn("spine", x=6 - 15 * bent + 9 * crouch + 9 * down, z=-4 * bent)
        rig.turn("chest", x=6 - 15 * bent + 8 * crouch + 8 * down, z=10 * bent + 0.8 * shiver)
        rig.turn("head", x=-3 - 4 * bent - 8 * crouch - 12 * down, z=-4 * bent)
        self.staff_arm(up - 0.3 * crouch + 0.7 * down, up - 0.3 * crouch - 0.10 * down, -7 * bent + 6 * down, 1.5 * shiver)
        rest = limb(heading(-60, -1.5), heading(20, 0.2), heading(40, 0.4))
        # The free hand stirs what is falling.
        raised = limb(
            heading(-62, 0.45), heading(-28 + 16 * math.sin(circle), 1.0 + 0.2 * math.cos(circle)),
            heading(-10 + 34 * math.sin(circle - 0.6), 1.1 + 0.6 * math.cos(circle - 0.6)),
        )
        thrown = limb(heading(-85, -0.6), heading(-70, -0.4), heading(-60, -0.2))
        share, back = min(1.0, max(0.0, up)), max(0.0, down)
        self.limb("L", tuple((r * (1 - share) + h * share) * (1 - back) + d * back for r, h, d in zip(rest, raised, thrown)))
        rig.moved["coal"] = (0.02 * math.sin(circle * 2) * share, 0.02 * math.cos(circle * 2) * share, 0.13 * share)
        rig.sized["coal"] = 1 + 0.62 * share + 0.12 * shiver + 0.25 * crouch

    def hurt(self, p):
        """Blown back like a curtain; the staff keeps him from falling."""
        hit, back = flow([(0, (0.55, 0.0)), (3, (1.0, 0.0)), (6, (0.9, 0.0)), (14, (0.0, 1.0)), (HURT, (0.0, 0.0))], p * HURT)
        after, swung = flow([(0, (0.25, 0.0)), (5, (1.0, 0.0)), (8, (0.9, 0.0)), (16, (0.0, 1.0)), (HURT, (0.0, 0.0))], p * HURT)
        rig = self.rig
        self.float(0.026, 0)
        rig.turn("spine", x=6 - 24 * hit + 8 * back, y=-5 * hit, z=4 * hit)
        rig.turn("chest", x=6 - 18 * hit + 7 * back, y=-5 * hit, z=22 * hit - 5 * back)
        rig.turn("head", x=-4 + 34 * after - 12 * swung, y=10 * after, z=14 * after)
        self.staff_arm(-0.5 * hit + 0.2 * back, 0.30 * hit, -16 * after + 9 * swung, 14 * after - 5 * swung)
        self.arm("L", heading(-60 - 25 * hit, -1.5 + 1.7 * hit), heading(20 - 65 * hit, 0.2 + 0.8 * after), heading(40 - 60 * after, 0.4 + 0.9 * after))


HURT = 22
RUN = 60

start()
rig = skeleton(BUILD, EXTRAS)
for part in (robe, arms, hood, staff):
    part()
moves = Moves(rig, BUILD)
rig.clip("idle", 200, dangle(rig, [ROBE], moves.idle, 200, loops=True), loops=True, every=2)
rig.clip("run", RUN, dangle(rig, [ROBE], moves.run, RUN, loops=True, wind=(0, 2.8, 0)), loops=True)
# The fire above him blows down on his robe.
rig.clip("attack", LENGTH, dangle(rig, [ROBE], moves.attack, LENGTH, wind=lambda t: (0.5 * math.sin(t * 0.5), 1.5 * math.sin(t * 0.37), 0) if CAST < t < 40 else (0, 0, 0)))
rig.clip("hurt", HURT, dangle(rig, [ROBE], moves.hurt, HURT))
finish("mage", rig)
