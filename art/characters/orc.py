"""An armoured orc that hides behind a tower shield. The shield is a model of its own: it breaks."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from biped import *  # noqa: E402,F403

HIP, KNEE, ANKLE = (0.17, 0.0, 0.64), (0.20, -0.03, 0.38), (0.21, 0.0, 0.11)
SHOULDER, ELBOW, WRIST = (0.42, 0.0, 1.17), (0.53, 0.03, 0.90), (0.56, -0.05, 0.63)
BUILD = Build(HIP, KNEE, ANKLE, 0.24, SHOULDER, ELBOW, WRIST, waist=0.72, chest=0.92, neck=1.26, crown=1.6)
GAIT = Gait(speed=3.0, frames=34, stance=0.33, front=-0.23)
WINDUP, LENGTH = 36, 70


def body():
    for s, k in SIDES.items():
        on(f"thigh.{s}")
        tube("orc", side(HIP, k), side(KNEE, k), 0.155, 0.115, 8)
        on(f"shin.{s}")
        lathe("dark_steel", [(0.1, 0.09), (0.13, 0.24), (0.135, 0.38)], (0.205 * k, 0, 0), n=10)
        lathe("rust", [(0.085, 0), (0.0005, 0.07)], (0.2 * k, -0.1, 0.38), (PI / 2, 0, 0), n=8)
        on(f"foot.{s}")
        ball("dark_leather", (0.21 * k, -0.05, 0.07), (0.105, 0.17, 0.075), n=8)
        on(f"toe.{s}")
        ball("dark_steel", (0.21 * k, -0.17, 0.05), (0.09, 0.08, 0.055), n=8)
        on(f"upper_arm.{s}")
        tube("orc", side(SHOULDER, k), side(ELBOW, k), 0.14, 0.11, 8)
        for i, r in enumerate((0.225, 0.19)):
            lathe("dark_steel", [(r, -0.07), (r * 0.97, 0), (r * 0.72, 0.09), (0.0005, 0.13)], (k * (0.41 + 0.045 * i), 0, 1.23 - 0.085 * i), (0, k * (0.4 + 0.2 * i), 0), n=10)
        for a in (-0.9, 0, 0.9):
            lathe("bone", [(0.035, 0), (0.0005, 0.13)], (k * 0.47, 0.12 * math.sin(a), 1.32), (0.7 * -math.sin(a), k * 0.5, 0), n=5)
        on(f"fore_arm.{s}")
        tube("orc", side(ELBOW, k), side(WRIST, k), 0.112, 0.085, 8)
        way = Vector(side(WRIST, k)) - Vector(side(ELBOW, k))
        lathe("dark_steel", [(0.115, 0.06), (0.11, 0.16), (0.125, 0.23)], side(ELBOW, k), way.to_track_quat("Z", "Y").to_euler(), n=8)
        on(f"hand.{s}")
        ball("orc", (0.56 * k, -0.09, 0.63), (0.1, 0.11, 0.105), n=8)
    on("hips")
    lathe("dark_leather", [(0.27, 0.55), (0.27, 0.66), (0.29, 0.75)], scale=(1, 0.82, 1), n=12)
    for i in range(7):
        a = 2 * PI * i / 7 + 0.45
        plate("dark_steel" if i % 2 else "leather", [(-0.1, 0), (0.1, 0), (0.08, -0.22), (-0.08, -0.22)], 0.025, (0.28 * math.cos(a), 0.24 * math.sin(a), 0.74), (0.13, 0, a + PI / 2), 0)
    on("spine")
    ball("orc_pale", (0, -0.03, 0.88), (0.3, 0.265, 0.2), n=12)
    lathe("leather", [(0.295, -0.045), (0.312, 0), (0.295, 0.045)], (0, 0, 0.76), scale=(1, 0.86, 1), n=12)
    ball("bone", (0, -0.27, 0.76), (0.07, 0.045, 0.075), n=8)
    for k in (-1, 1):
        ball("black", (k * 0.026, -0.31, 0.77), (0.018, 0.012, 0.02), n=6)
    on("chest")
    lathe("dark_steel", [(0.31, 0.93), (0.36, 1.05), (0.35, 1.18), (0.22, 1.29)], scale=(1, 0.74, 1), n=14)
    ring("rust", (0, 0, 0.945), 0.315, 0.022, scale=(1, 0.76, 1), n=14, sides=4)
    for i in range(6):
        a = PI * (0.15 + 0.14 * i)
        ball("rust", (0.335 * math.cos(a), -0.265 * math.sin(a), 1.17), 0.022, n=5)


def head():
    on("head")
    ball("orc", (0, -0.13, 1.42), (0.165, 0.17, 0.165), n=12)
    box("orc_pale", (0, -0.225, 1.325), (0.23, 0.16, 0.1), bevel=0.035)
    box("black", (0, -0.306, 1.352), (0.17, 0.014, 0.018), bevel=0)
    ball("orc", (0, -0.3, 1.415), (0.045, 0.035, 0.03), n=6)
    for k in (-1, 1):
        lathe("bone", [(0.028, 0), (0.02, 0.06), (0.0005, 0.125)], (k * 0.085, -0.295, 1.335), (0.15, k * 0.2, 0), n=6)
        ball("black", (k * 0.07, -0.262, 1.46), (0.045, 0.03, 0.03), n=8)
        ball("eye_yellow", (k * 0.07, -0.278, 1.457), (0.029, 0.022, 0.019), n=6)
        lathe("orc", [(0.05, 0), (0.0005, 0.15)], (k * 0.14, -0.1, 1.43), (0, k * 1.2, -k * 0.3), (0.6, 1, 1), n=5)
    # A horned iron cap with a brow that hides half the eyes.
    lathe("dark_steel", [(0.192, 1.475), (0.19, 1.52), (0.15, 1.6), (0.07, 1.65), (0.0005, 1.665)], (0, -0.12, 0), n=12)
    ring("rust", (0, -0.12, 1.485), 0.188, 0.022, (0.06, 0, 0), n=12, sides=4)
    for k in (-1, 1):
        points = [(k * 0.17, -0.1, 1.53), (k * 0.27, -0.1, 1.56), (k * 0.33, -0.13, 1.66), (k * 0.32, -0.18, 1.76)]
        for (a, b, r1, r2) in zip(points, points[1:], (0.05, 0.04, 0.026), (0.04, 0.026, 0.004)):
            tube("bone", a, b, r1, r2, 6)


def mace():
    on("hand.R")
    x, z = -0.56, 0.63
    tube("wood_dark", (x, 0.1, z), (x, -0.62, z), 0.034, 0.038, 6)
    ball("dark_steel", (x, -0.7, z), 0.125, n=10)
    for i in range(6):
        a = i * PI / 3
        lathe("rust", [(0.036, 0), (0.0005, 0.12)], (x + 0.1 * math.cos(a), -0.7, z + 0.1 * math.sin(a)), (0, PI / 2 - a, 0), n=5)
    lathe("rust", [(0.036, 0), (0.0005, 0.13)], (x, -0.8, z), (PI / 2, 0, 0), n=5)
    ring("rust", (x, -0.57, z), 0.045, 0.018, (PI / 2, 0, 0), n=8, sides=4)


class Moves(Biped):
    def shield_up(self, push=0.0, breath=0.0):
        """The shield is upright and faces ahead, whatever the body does."""
        self.arm("L", heading(-22, -0.75 + 0.1 * push), heading(26 - 8 * push, 0.12 + 0.02 * breath), Vector((0, 0, 1)), heading(0))

    def idle(self, p):
        rig, breath = self.rig, math.sin(2 * PI * p)
        rig.moved["pelvis"] = (0, 0, -0.04 + 0.01 * breath)
        rig.turn("pelvis", z=-8)
        self.stand(0.12, 0.1)
        rig.turn("spine", x=10)
        rig.turn("chest", x=8 + 1.5 * breath, z=8)
        rig.turn("head", x=-14)
        self.shield_up(0, breath)
        self.arm("R", heading(70, -1.2), heading(35, -0.5), heading(30, 0.55 + 0.06 * breath), heading(-60))

    def run(self, p):
        rig, swing = self.rig, math.cos(2 * PI * (p - 0.02))
        bob = math.sin(4 * PI * p - 0.75 * PI)
        rig.moved["pelvis"] = (0, 0, -0.06 + 0.03 * bob)
        rig.turn("pelvis", x=5, z=-7 * swing, y=4 * swing)
        self.run_legs(p, GAIT)
        rig.turn("spine", x=12, z=6 * swing, y=-5 * swing)
        rig.turn("chest", x=9, z=4 * swing)
        rig.turn("head", x=-20, z=-4 * swing)
        self.shield_up(0.3, bob)
        self.arm("R", heading(80, -0.8) + Vector((0, 0.3 * swing, 0)), heading(60, 0.1), heading(40, 1.1 + 0.15 * bob), heading(-60))

    def attack(self, p):
        rig, t = self.rig, p * LENGTH
        up = ease(t / (WINDUP - 6))
        hit = ease((t - WINDUP + 6) / 6)
        rest = ease((t - WINDUP - 14) / (LENGTH - WINDUP - 14))
        high, low = up * (1 - hit), hit * (1 - rest)
        floor = BUILD.ankle[2]
        rig.moved["pelvis"] = (0, 0.05 * high - 0.12 * low, -0.04 - 0.07 * low)
        rig.turn("pelvis", z=-8 - 14 * high + 10 * low)
        self.leg("L", (-0.12 - 0.14 * low, floor), wide=0.1)
        self.leg("R", (0.12 + 0.12 * low, floor), 14 * low, wide=0.14)
        rig.turn("spine", x=10 - 20 * high + 20 * low, z=-10 * high + 8 * low)
        rig.turn("chest", x=8 - 18 * high + 18 * low, z=8 - 26 * high + 14 * low)
        rig.turn("head", x=-14 + 22 * high - 22 * low, z=24 * high - 10 * low)
        self.shield_up(0.6 * high - 0.4 * low)
        stay = 1 - high - low
        poses = zip(
            (heading(70, -1.2), heading(35, -0.5), heading(30, 0.55)),
            (heading(60, 1.3), heading(40, 2.4), heading(170, 0.6)),
            (heading(20, -0.05), heading(4, -0.2), heading(0, -0.42)),
        )
        self.arm("R", *(a.normalized() * stay + b.normalized() * high + c.normalized() * low for a, b, c in poses), flat=heading(-90))

    def hurt(self, p):
        self.idle(0)
        hit = math.sin(PI * min(1, p + 0.25))
        self.rig.turn("spine", x=10 - 16 * hit)
        self.rig.turn("chest", x=8 - 12 * hit, z=8 - 10 * hit)
        self.rig.turn("head", x=-14 + 20 * hit)
        self.shield_up(0)


def tower_shield():
    """Held upright by its middle, off to the bearer's left, so it covers the whole front."""
    aside = -0.30

    def curve(grow, half, low, high, bulge=0.13):
        def shape(u, v):
            a = (u - 0.5) * 2
            z = mix(low, high, v)
            point = 0.14 * (1 - abs(a)) ** 1.0 if v == 0 else 0
            return aside + a * half, -0.1 - grow - bulge * (1 - a * a), z - point

        return shape

    sheet("wood", curve(0, 0.46, -0.62, 0.5), 10, 5, 0.05)
    for a in (-0.62, -0.2, 0.2, 0.62):
        tube("wood_dark", (aside + a * 0.46, -0.135 - 0.13 * (1 - a * a), -0.62), (aside + a * 0.46, -0.135 - 0.13 * (1 - a * a), 0.5), 0.012, 0.012, 4)
    for low, high in ((0.36, 0.47), (-0.1, 0.0), (-0.52, -0.42)):
        sheet("dark_steel", curve(0.03, 0.475, low, high), 10, 1, 0.03)
    for k in (-1, 1):
        tube("dark_steel", (aside + k * 0.465, -0.11, -0.63), (aside + k * 0.465, -0.11, 0.51), 0.032, 0.032, 6)
        for z in (0.415, -0.05, -0.47):
            ball("rust", (aside + k * 0.3, -0.245, z), 0.028, n=6)
    lathe("dark_steel", [(0.15, 0), (0.12, 0.05), (0.05, 0.09)], (aside, -0.255, -0.05), (PI / 2, 0, 0), n=10)
    lathe("bone", [(0.055, 0), (0.035, 0.1), (0.0005, 0.22)], (aside, -0.31, -0.05), (PI / 2, 0, 0), n=6)


start()
rig = skeleton(BUILD)
for part in (body, head, mace):
    part()
moves = Moves(rig, BUILD)
rig.clip("idle", 100, moves.idle, loops=True, every=4)
rig.clip("run", GAIT.frames, moves.run, loops=True)
rig.clip("attack", LENGTH, moves.attack)
rig.clip("hurt", 14, moves.hurt)
finish("orc", rig)

start()
tower_shield()
finish("tower_shield")
