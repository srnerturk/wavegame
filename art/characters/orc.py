"""An armoured orc that hides behind a tower shield. The shield is a model of its own: it breaks."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from acting import *  # noqa: E402,F403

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


UP = Vector((0, 0, 1))
EDGE = heading(-60)


def shielded(push=0.0, lift=0.0, turn=0.0, tip=0.0):
    """The shield stands upright before it. push is towards the enemy, turn opens it to the side, tip leans it over."""
    upright = Vector((0.0, 0.0, 1.0)) + heading(turn) * tip
    return limb(heading(-22, -0.75 + 0.1 * push + lift), heading(26 - 8 * push, 0.12 + 0.6 * lift), upright, heading(turn))


class Moves(Actor):
    """A wall on legs. Nothing about it is quick but the last moment of its blow."""

    HOME = Stance(
        pelvis=(0, 0, -0.05), hips=(0, 0, -8), spine=(11, 0, 0), chest=(9, 0, 8), head=(-16, 0, 0),
        left=(-0.13, 0, 0, 0.04), right=(0.13, 0, 0, 0.06),
        right_arm=limb(heading(70, -1.2), heading(35, -0.5), heading(30, 0.55), EDGE), left_arm=shielded(),
    )
    STRUCK = replace(
        HOME, pelvis=(0, 0.07, -0.05), spine=(-12, -5, -6), chest=(-14, -6, -14), head=(14, 10, 14),
        right_arm=limb(heading(100, -0.7), heading(70, -0.1), heading(50, 0.9), EDGE), left_arm=shielded(-1.4, 0.12, -14, -0.32),
    )
    BENT = replace(
        HOME, spine=(19, 0, 2), chest=(15, 0, 12), head=(-22, -4, -6),
        right_arm=limb(heading(55, -1.2), heading(15, -0.6), heading(10, 0.1), EDGE), left_arm=shielded(0.8, -0.05, 4, 0.12),
    )

    def idle(self, p):
        """Breathes with its whole back and lets the mace swing in its fist."""
        breath, lean, heft = wave(p, 0, 2), wave(p), glance(p, 0.55, 0.62, 0.07)
        after = wave(p, 0.12, 2)
        self.show(replace(
            self.HOME,
            pelvis=(0.035 * lean, 0, -0.055 + 0.012 * breath - 0.03 * heft),
            hips=(0, 2.5 * lean, -8 + 3 * lean),
            spine=(11 - 2 * breath + 4 * heft, -2.5 * lean, -2 * lean),
            chest=(9 - 3.5 * breath, -1.5 * lean, 8 - 3 * lean),
            head=(-16 + 4 * after, 3 * lean, 12 * wave(p, 0.15) - 4 * heft),
            right_arm=limb(
                heading(70, -1.2 + 0.12 * breath + 0.3 * heft), heading(35 + 7 * wave(p, 0.1), -0.5 + 0.10 * after + 0.2 * heft),
                heading(30 + 16 * wave(p, 0.2), 0.55 + 0.22 * after + 0.5 * heft), EDGE,
            ),
            left_arm=shielded(0.25 * after, 0.03 * breath + 0.10 * heft, 3 * lean, -0.05 * heft),
        ))

    def run(self, p):
        """Every step falls: it drops onto the foot, and shield and mace come down after it."""
        rig, swing = self.rig, math.cos(2 * PI * (p - 0.02))
        bob, late, sway = math.sin(4 * PI * p - 0.75 * PI), math.sin(4 * PI * p - 1.2 * PI), math.sin(2 * PI * p + 0.25)
        fall = max(0.0, -bob) ** 2
        rig.moved["pelvis"] = (0.055 * sway, 0, -0.075 + 0.035 * bob - 0.015 * fall)
        rig.turn("pelvis", x=6, y=7 * sway, z=-11 * swing)
        self.step(p, GAIT, wide=-0.03)
        rig.turn("spine", x=14 - 3 * bob, y=-6 * sway, z=9 * swing)
        rig.turn("chest", x=11 - 4 * late, y=-5 * sway, z=9 * swing)
        rig.turn("head", x=-25 + 8 * late, y=5 * sway, z=-7 * swing)
        self.limb("L", shielded(0.4 + 0.25 * swing, 0.07 * late, 4 * swing, 0.05 + 0.05 * late))
        after = math.cos(2 * PI * (p - 0.12))
        self.arm("R", heading(82, -0.9 + 0.2 * late) + Vector((0, -0.55 * swing, 0)), heading(60 - 18 * after, -0.05 + 0.2 * late), heading(42 - 22 * after, 1.0 + 0.55 * math.sin(4 * PI * p - 1.45 * PI)), EDGE)

    def attack(self, p):
        """The mace goes all the way around: down, back, up over the shoulder, and through the floor."""
        home = self.HOME
        dip = replace(
            home, pelvis=(0.04, 0.0, -0.13), hips=(4, 0, -10), spine=(20, 0, -6), chest=(14, 0, -4), head=(-26, 0, 16),
            right=(0.16, 0, 0, 0.07),
            right_arm=limb(heading(85, -1.3), heading(95, -1.0), heading(110, -0.7), EDGE), left_arm=shielded(0.3, -0.04, 2, 0.08),
        )
        back = replace(
            dip, pelvis=(-0.02, 0.09, -0.09), hips=(0, 0, -22), spine=(2, 0, -14), chest=(0, 0, -16), head=(-8, 0, 40),
            left=(-0.16, 0.05, -8, 0.05), right=(0.22, 0, 0, 0.09),
            right_arm=limb(heading(115, -0.2), heading(130, 0.3), heading(150, 0.9), EDGE), left_arm=shielded(0.9, 0.10, -8, -0.05),
        )
        high = replace(
            back, pelvis=(-0.05, 0.14, -0.02), hips=(-6, 0, -26), spine=(-13, 0, -14), chest=(-12, 0, -20), head=(8, 0, 46),
            left=(-0.17, 0.12, -16, 0.06), right=(0.23, 0, 0, 0.10),
            right_arm=limb(heading(70, 1.3), heading(60, 2.3), heading(150, 1.4), EDGE), left_arm=shielded(1.2, 0.20, -16, -0.12),
        )
        held = replace(
            high, pelvis=(-0.05, 0.18, -0.04), hips=(-7, 0, -29), spine=(-16, 0, -15), chest=(-15, 0, -23), head=(10, 0, 50), left=(-0.18, 0.16, -20, 0.06),
            right_arm=limb(heading(80, 1.4), heading(95, 2.4), heading(172, 0.8), EDGE),
        )
        landed = replace(
            home, pelvis=(0.04, -0.20, -0.16), hips=(12, 0, 8), spine=(24, 0, 8), chest=(22, 0, 14), head=(-34, 0, -14),
            left=(-0.40, 0, 0, 0.05), right=(0.20, 0.04, 28, 0.08),
            right_arm=limb(heading(16, -0.05), heading(4, -0.25), heading(0, -0.30), EDGE), left_arm=shielded(0.4, -0.04, -34, 0.06),
        )
        through = replace(
            landed, pelvis=(0.05, -0.21, -0.23), hips=(15, 0, 14), spine=(30, 0, 12), chest=(27, 0, 18), head=(-42, 0, -20),
            right=(0.17, 0.07, 36, 0.08),
            right_arm=limb(heading(6, -0.45), heading(-4, -0.6), heading(-6, -0.55), EDGE), left_arm=shielded(0.3, -0.12, -38, 0.14),
        )
        # The floor throws the mace back up once.
        thrown = replace(
            through, pelvis=(0.04, -0.17, -0.17), spine=(24, 0, 11), chest=(20, 0, 16), head=(-32, 0, -16),
            right_arm=limb(heading(10, -0.35), heading(-2, -0.25), heading(0, 0.15), EDGE), left_arm=shielded(0.3, 0.02, -30, 0.02),
        )
        spent = replace(
            thrown, pelvis=(0.03, -0.12, -0.18), hips=(9, 0, 6), spine=(26, 0, 7), chest=(21, 0, 12), head=(-30, 0, -8), right=(0.15, 0.02, 14, 0.07),
            right_arm=limb(heading(25, -0.9), heading(8, -0.75), heading(5, -0.5), EDGE), left_arm=shielded(-0.2, -0.05, -10, 0.10),
        )
        self.act([(0, home), (7, dip), (17, back), (25, high), (31, held), (WINDUP, landed), (39, through), (44, thrown), (53, spent), (LENGTH, home)], p * LENGTH)

    def hurt(self, p):
        """The shield takes it: it is beaten back against its bearer, who shoves it out again."""
        self.recoil(self.HOME, self.STRUCK, self.BENT, HURT)(p)


HURT = 22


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
rig.clip("idle", 200, moves.idle, loops=True, every=2)
rig.clip("run", GAIT.frames, moves.run, loops=True)
rig.clip("attack", LENGTH, moves.attack)
rig.clip("hurt", HURT, moves.hurt)
finish("orc", rig)

start()
tower_shield()
finish("tower_shield")
