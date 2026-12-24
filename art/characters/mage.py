"""A robed mage with a burning coal on its staff. Nobody has seen its face, or its feet."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from biped import *  # noqa: E402,F403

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


class Moves(Biped):
    def robe(self, trail, sway):
        for i in (1, 2):
            a = math.radians(trail * (0.4 + 0.6 * i))
            self.rig.aim(f"robe{i}", (math.sin(math.radians(sway * i)), math.sin(a), -math.cos(a)))

    def staff_arm(self, forth=0.0, rise=0.0):
        # The staff stays upright because the hand always points ahead.
        self.arm("R", heading(48 - 20 * forth, -1.0 + 1.3 * rise), heading(4, 0.15 + 0.9 * rise), heading(0), Vector((0, 0, 1)))

    def idle(self, p):
        rig, breath = self.rig, math.sin(2 * PI * p)
        rig.moved["pelvis"] = (0, 0, 0.012 * breath)
        rig.turn("spine", x=5)
        rig.turn("chest", x=6 + 2 * breath)
        rig.turn("head", x=-3, z=6 * math.sin(2 * PI * p))
        self.staff_arm()
        self.arm("L", heading(-60, -1.6), heading(20, 0.1 + 0.05 * breath), heading(40, 0.25))
        self.robe(3, 2 * breath)
        rig.moved["coal"] = (0, 0, 0.014 * breath)

    def run(self, p):
        """Glides: only the robe tells that it walks."""
        rig, sway = self.rig, math.sin(2 * PI * p)
        rig.moved["pelvis"] = (0, 0, 0.02 + 0.018 * math.sin(4 * PI * p))
        rig.turn("pelvis", x=6, y=2.5 * sway)
        rig.turn("spine", x=9, y=-2 * sway)
        rig.turn("chest", x=5, z=5 * sway)
        rig.turn("head", x=-14)
        self.staff_arm(0.4)
        self.arm("L", heading(-65, -1.3) + Vector((0, 0.25 * sway, 0)), heading(10, -0.2), heading(20, 0.1))
        self.robe(19 + 5 * math.sin(4 * PI * p), 4 * sway)
        rig.moved["coal"] = (0, 0, 0.012 * math.sin(4 * PI * p))

    def attack(self, p):
        """The spell falls at once: it throws its staff up and holds the fire there."""
        rig, t = self.rig, p * LENGTH
        up = ease((t + 1) / CAST) * (1 - ease((t - 34) / (LENGTH - 34)))
        shiver = math.sin(t * 1.7) * up
        rig.moved["pelvis"] = (0, 0, 0.09 * up)
        rig.turn("spine", x=5 - 14 * up)
        rig.turn("chest", x=6 - 12 * up, z=8 * up)
        rig.turn("head", x=-3 + 6 * up)
        self.staff_arm(up, up)
        self.arm("L", heading(-60, -1.6).normalized().lerp(heading(-55, 0.5), up), heading(20, 0.1).normalized().lerp(heading(-20, 0.9), up), heading(40, 0.25).normalized().lerp(heading(-10, 0.8 + 0.1 * shiver), up))
        self.robe(3 - 8 * up, 3 * shiver)
        rig.moved["coal"] = (0, 0, 0.13 * up)
        rig.sized["coal"] = 1 + 0.6 * up + 0.12 * shiver

    def hurt(self, p):
        self.idle(0)
        hit = math.sin(PI * min(1, p + 0.25))
        self.rig.turn("spine", x=5 - 24 * hit)
        self.rig.turn("chest", x=6 - 14 * hit, z=14 * hit)
        self.rig.turn("head", x=-3 + 26 * hit)


start()
rig = skeleton(BUILD, EXTRAS)
for part in (robe, arms, hood, staff):
    part()
moves = Moves(rig, BUILD)
rig.clip("idle", 100, moves.idle, loops=True, every=4)
rig.clip("run", 40, moves.run, loops=True)
rig.clip("attack", LENGTH, moves.attack)
rig.clip("hurt", 14, moves.hurt)
finish("mage", rig)
