"""A guard of the ramparts who froze at his post: dented plate, a torn tabard, snow on helm and
shoulders, and ice that has grown out of his back and over his sword arm."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from biped import *  # noqa: E402,F403

HIP, KNEE, ANKLE = (0.11, 0.0, 0.70), (0.125, -0.02, 0.40), (0.135, 0.0, 0.085)
SHOULDER, ELBOW, WRIST = (0.25, 0.0, 1.13), (0.33, 0.02, 0.91), (0.36, -0.04, 0.70)
BUILD = Build(HIP, KNEE, ANKLE, 0.19, SHOULDER, ELBOW, WRIST, waist=0.77, chest=0.94, neck=1.22, crown=1.5)
GAIT = Gait(speed=3.6, frames=28, stance=0.29, front=-0.2)
WINDUP, LENGTH = 30, 58
EXTRAS = {
    "cape1": ("hips", (0, -0.17, 0.74), (0, -0.19, 0.55)),
    "cape2": ("hips", (0, 0.17, 0.74), (0, 0.19, 0.50)),
}


def shard(colour, at, radius, tall, way):
    turn = Vector(way).to_track_quat("Z", "Y").to_euler()
    lathe(colour, [(radius * 0.8, -tall * 0.1), (radius, tall * 0.35), (radius * 0.6, tall * 0.7), (0.0005, tall)], at, turn, n=6, sharp=5)


def legs():
    for s, k in SIDES.items():
        on(f"thigh.{s}")
        tube("mail", side(HIP, k), side(KNEE, k), 0.092, 0.07, 8)
        ball("steel", (KNEE[0] * k, -0.045, KNEE[2]), (0.07, 0.062, 0.078), n=8)
        on(f"shin.{s}")
        lathe("dark_steel", [(0.062, 0.09), (0.066, 0.2), (0.084, 0.33), (0.07, 0.38)], (0.132 * k, 0, 0), n=9)
        on(f"foot.{s}")
        ball("dark_steel", (0.135 * k, -0.05, 0.05), (0.066, 0.12, 0.05), n=8)
        on(f"toe.{s}")
        ball("dark_steel", (0.135 * k, -0.15, 0.036), (0.054, 0.056, 0.036), n=6)


def torso():
    on("hips")
    lathe("mail", [(0.2, 0.60), (0.18, 0.72), (0.17, 0.8)], scale=(1, 0.82, 1), n=12)
    ring("leather", (0, 0, 0.775), 0.175, 0.024, scale=(1, 0.84, 1), n=12, sides=4)
    on("spine")
    lathe("dark_steel", [(0.165, 0.77), (0.175, 0.86), (0.2, 0.95)], scale=(1, 0.8, 1), n=12)
    on("chest")
    lathe("steel", [(0.2, 0.92), (0.228, 1.03), (0.215, 1.12), (0.15, 1.2), (0.09, 1.23)], scale=(1, 0.8, 1), n=12, sharp=40)
    box("dark_steel", (0, -0.178, 1.04), (0.02, 0.03, 0.2), (-0.05, 0, 0), 0.006)
    lathe("wine", [(0.215, 1.13), (0.2, 1.19), (0.13, 1.245)], scale=(1, 0.86, 1), n=10)
    plate("wine", [(-0.13, 0), (0.13, 0), (0.1, -0.13), (0.03, -0.1), (-0.02, -0.21), (-0.1, -0.11)], 0.016, (0, -0.2, 1.15), (-0.12, 0, 0), 0)


def tabard():
    """Two torn strips of cloth, stiff with frost at their hems."""
    for bone, front, tall in (("cape1", -1, 0.34), ("cape2", 1, 0.40)):
        on(bone)
        for colour, top, low in (("wine", 0.0, 0.86), ("snow_worn", 0.82, 1.0)):
            def cloth(u, v, front=front, tall=tall, top=top, low=low):
                a, d = (u - 0.5) * 2, mix(top, low, v)
                ragged = 0.07 * (round(u * 6) % 2) * (v > 0.95) * (low == 1.0)
                return a * (0.125 + 0.03 * d), front * (0.165 + 0.035 * d - 0.03 * a * a), 0.765 - (tall - ragged) * d

            sheet(colour, cloth, 6, 3, 0.014)


def arms():
    for s, k in SIDES.items():
        on(f"upper_arm.{s}")
        tube("mail", side(SHOULDER, k), side(ELBOW, k), 0.07, 0.058, 8)
        for i, r in enumerate((0.125, 0.112, 0.096)):
            lathe("steel" if i % 2 == 0 else "dark_steel", [(r, -0.03), (r * 0.95, 0.01), (r * 0.7, 0.055), (0.0005, 0.075)], ((0.255 + 0.022 * i) * k, 0, 1.165 - 0.048 * i), (0, k * (0.4 + 0.15 * i), 0), n=10)
        # Snow has settled there while he stood still.
        ball("snow", (0.25 * k, 0.01, 1.235), (0.095, 0.085, 0.035), n=8)
        on(f"fore_arm.{s}")
        ball("steel", side(ELBOW, k), 0.066, n=8)
        way = Vector(side(WRIST, k)) - Vector(side(ELBOW, k))
        lathe("dark_steel", [(0.056, 0.03), (0.066, 0.1), (0.075, 0.18)], side(ELBOW, k), way.to_track_quat("Z", "Y").to_euler(), n=9)
        on(f"hand.{s}")
        ball("dark_leather", (0.36 * k, -0.08, 0.70), (0.056, 0.072, 0.062), n=8)


def helm():
    on("head")
    lathe("steel", [(0.165, 1.2), (0.18, 1.3), (0.182, 1.42), (0.16, 1.53), (0.1, 1.61), (0.0005, 1.66)], (0, -0.02, 0), scale=(1, 1.08, 1), n=14, sharp=40)
    ring("dark_steel", (0, -0.02, 1.215), 0.17, 0.018, scale=(1, 1.08, 1), n=14, sides=4)
    # A closed visor drawn to a ridge, and one cold light along its slit.
    plate("dark_steel", [(-0.15, 0), (0.15, 0), (0.12, -0.13), (0.0, -0.2), (-0.12, -0.13)], 0.05, (0, -0.19, 1.41), (0.08, 0, 0), 0.012)
    lathe("steel", [(0.045, -0.12), (0.062, 0.0), (0.02, 0.085)], (0, -0.205, 1.325), (0.08, 0, 0), scale=(0.7, 1, 1), n=4, sharp=5)
    box("black", (0, -0.18, 1.435), (0.29, 0.07, 0.042), bevel=0.006)
    box("eye_frost", (0, -0.212, 1.435), (0.2, 0.012, 0.014), bevel=0)
    box("steel", (0, -0.17, 1.478), (0.31, 0.09, 0.036), (0.15, 0, 0), 0.01)
    for k in (-1, 1):
        ball("dark_steel", (0.178 * k, -0.06, 1.42), (0.025, 0.045, 0.045), n=8)
        for i in range(3):
            box("black", (k * 0.08, -0.222, 1.365 - 0.032 * i), (0.05, 0.012, 0.011), bevel=0)
    plate("dark_steel", [(-0.19, 0), (0.19, 0), (0.16, 0.09), (0.02, 0.15), (-0.13, 0.08)], 0.026, (0, 0.0, 1.57), (0, 0, PI / 2), 0.006)
    for k in (-1, 1):
        ball("snow", (0.055 * k, 0.03, 1.59), (0.072, 0.12, 0.036), n=8)
    for x, y, tall in ((-0.13, 0.11, 0.11), (0.0, 0.18, 0.15), (0.12, 0.13, 0.09)):
        lathe("icicle", [(0.024, 0), (0.0005, tall)], (x, y - 0.01, 1.225), (PI, 0, 0), n=5)


def ice():
    on("chest")
    for x, z, tall, r in ((0.04, 1.12, 0.40, 0.075), (-0.1, 1.06, 0.34, 0.062), (0.15, 1.04, 0.26, 0.055), (-0.03, 0.97, 0.26, 0.058)):
        shard("ice" if x > 0 else "ice_pale", (x, 0.13, z), r, tall, (x * 3, 0.9, 1))
    on("fore_arm.R")
    for z, out in ((0.86, 0.6), (0.79, 1.2)):
        shard("ice_pale", (-0.36, 0.0, z), 0.034, 0.15, (-1, out - 0.6, 0.7))
        lathe("icicle", [(0.02, 0), (0.0005, 0.11)], (-0.355, 0.03, z - 0.03), (PI, 0, 0), n=5)
    on("upper_arm.L")
    lathe("icicle", [(0.026, 0), (0.0005, 0.14)], (0.34, 0.0, 1.06), (PI, 0, 0), n=5)


def sword():
    on("hand.R")
    x, z = -0.36, 0.70
    tube("dark_leather", (x, 0.08, z), (x, -0.14, z), 0.022, 0.022, 6)
    ball("dark_steel", (x, 0.1, z), 0.034, n=6)
    box("dark_steel", (x, -0.15, z), (0.2, 0.035, 0.04), bevel=0.01)
    plate("steel", [(-0.042, 0), (0.042, 0), (0.038, 0.5), (0.0, 0.62), (-0.038, 0.5)], 0.02, (x, -0.16, z), (PI / 2, 0, 0), 0)
    # Ice has made the blade broader than any smith would.
    for y, k in ((-0.3, 1), (-0.42, -1), (-0.54, 1)):
        shard("ice", (x + 0.03 * k, y, z), 0.028, 0.13, (k, -0.9, 0))


class Moves(Biped):
    """Stiff in every joint, as if each step had to break ice first."""

    def cloth(self, front, back):
        for bone, lean in (("cape1", -front), ("cape2", back)):
            a = math.radians(lean)
            self.rig.aim(bone, (0, math.sin(a), -math.cos(a)))

    def idle(self, p):
        rig, breath = self.rig, math.sin(2 * PI * p)
        rig.moved["pelvis"] = (0, 0, -0.02 + 0.005 * breath)
        self.stand(0.09, 0.07)
        rig.turn("spine", x=7)
        rig.turn("chest", x=6 + breath, y=2)
        rig.turn("head", x=-4, y=-9, z=7 * math.sin(2 * PI * p))
        self.arm("R", heading(70, -1.7), heading(30, -1.0), heading(10, -0.55), heading(-90))
        self.arm("L", heading(-70, -2.0), heading(-20, -1.4))
        self.cloth(4 + breath, 5 + 2 * breath)

    def run(self, p):
        rig, swing = self.rig, math.cos(2 * PI * (p - 0.02))
        rig.moved["pelvis"] = (0, 0, -0.06 + 0.03 * math.sin(4 * PI * p - 0.75 * PI))
        rig.turn("pelvis", x=5, z=-8 * swing, y=3 * swing)
        self.run_legs(p, GAIT)
        rig.turn("spine", x=12, z=6 * swing)
        rig.turn("chest", x=8, z=6 * swing)
        rig.turn("head", x=-16, z=-5 * swing, y=-7 + 5 * swing)
        # The sword arm is frozen half raised, only the other one swings.
        self.arm("R", heading(70, -0.7), heading(25, 0.35), heading(10, 1.0 + 0.12 * swing), heading(-90))
        self.arm("L", heading(-55, -1.5) + Vector((0, 0.9 * swing, 0)), heading(-10, -0.9 - 0.5 * swing))
        self.cloth(24 + 12 * abs(swing), 26 + 8 * math.sin(4 * PI * p))

    def attack(self, p):
        rig, t = self.rig, p * LENGTH
        up = ease(t / (WINDUP - 6))
        hit = ease((t - WINDUP + 5) / 5)
        rest = ease((t - WINDUP - 10) / (LENGTH - WINDUP - 10))
        cocked, struck = up * (1 - hit), hit * (1 - rest)
        rig.moved["pelvis"] = (0, 0.05 * cocked - 0.14 * struck, -0.02 - 0.09 * struck + 0.01 * cocked)
        self.leg("L", (-0.09 - 0.16 * struck, BUILD.ankle[2]), wide=0.08)
        self.leg("R", (0.09 + 0.12 * struck, BUILD.ankle[2]), 20 * struck, wide=0.1)
        rig.turn("spine", x=7 - 20 * cocked + 20 * struck, z=-14 * cocked + 6 * struck)
        rig.turn("chest", x=6 - 16 * cocked + 18 * struck, z=-16 * cocked + 12 * struck)
        rig.turn("head", x=-4 + 18 * cocked - 24 * struck, z=20 * cocked)
        home = (heading(70, -1.7), heading(30, -1.0), heading(10, -0.55))
        high = (heading(45, 1.7), heading(10, 2.6), heading(178, 0.9))
        low = (heading(10, -0.3), heading(0, -0.35), heading(0, -0.4))
        pose = [a.normalized() * (1 - cocked - struck) + b.normalized() * cocked + c.normalized() * struck for a, b, c in zip(home, high, low)]
        self.arm("R", *pose, flat=heading(-90))
        self.arm("L", heading(-75, -1.8 + 1.5 * cocked), heading(-30, -1.0 + 1.2 * cocked))
        self.cloth(4 + 22 * struck, 5 + 26 * struck)

    def hurt(self, p):
        self.idle(0)
        rig, hit = self.rig, math.sin(PI * min(1, p + 0.25))
        rig.turn("spine", x=7 - 24 * hit)
        rig.turn("chest", x=6 - 14 * hit, z=-18 * hit)
        rig.turn("head", x=-4 + 30 * hit, y=-9 + 16 * hit)
        self.cloth(4 + 20 * hit, 5)


start()
rig = skeleton(BUILD, EXTRAS)
for part in (legs, torso, tabard, arms, helm, ice, sword):
    part()
moves = Moves(rig, BUILD)
rig.clip("idle", 110, moves.idle, loops=True, every=4)
rig.clip("run", GAIT.frames, moves.run, loops=True)
rig.clip("attack", LENGTH, moves.attack)
rig.clip("hurt", 14, moves.hurt)
finish("frozen_soldier", rig)
