"""A guard of the ramparts who froze at his post: dented plate, a torn tabard, snow on helm and
shoulders, and ice that has grown out of his back and over his sword arm."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from acting import *  # noqa: E402,F403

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


EDGE = heading(-90)
FRONT = Dangling(("cape1",), bounces=1.9, calm=0.30, heavy=1.0, airy=0.5, covers="front", highest=80)
BACK = Dangling(("cape2",), bounces=1.7, calm=0.28, heavy=1.0, airy=0.8, covers="back", highest=55)


class Moves(Actor):
    """A dead man's drill: the ice holds every movement back until it breaks, and then the plate falls with it."""

    HOME = Stance(
        pelvis=(0, 0, -0.03), hips=(0, 0, -8), spine=(8, 2, 0), chest=(7, 3, 3), head=(-6, -9, 4),
        left=(-0.11, 0, 0, 0.035), right=(0.11, 0, 0, 0.05),
        right_arm=limb(heading(70, -1.7), heading(30, -1.0), heading(10, -0.55), EDGE), left_arm=limb(heading(-70, -2.0), heading(-20, -1.4)),
    )

    def idle(self, p):
        """He hangs in his armour. Now and then he shivers, and the ice creaks."""
        breath, lean = wave(p, 0, 2), wave(p)
        cold = glance(p, 0.56, 0.66, 0.05)
        shiver = math.sin(2 * PI * 32 * p) * cold
        sunk = glance(p, 0.20, 0.50, 0.12)
        self.show(replace(
            self.HOME,
            pelvis=(0.034 * lean, 0, -0.035 + 0.008 * breath - 0.014 * sunk),
            hips=(0, 3 * lean, -8 + 4 * lean),
            spine=(8 - breath + 4 * sunk - 4 * cold, 2 - 3 * lean, -2 * lean),
            chest=(7 - 1.6 * wave(p, 0.08, 2) + 4 * sunk - 5 * cold, 3 - 2 * lean, 3 + 2.0 * shiver),
            head=(-6 + 12 * sunk - 6 * cold, -9 + 7 * wave(p, 0.2) + 2.5 * shiver, 4 + 15 * wave(p, 0.15)),
            right_arm=limb(
                heading(70, -1.7 + 0.25 * cold), heading(30 + 5 * wave(p, 0.1), -1.0 + 0.05 * breath + 0.2 * cold),
                heading(10 + 9 * wave(p, 0.18), -0.55 + 0.07 * wave(p, 0.2, 2) + 0.05 * shiver), EDGE,
            ),
            left_arm=limb(heading(-70, -2.0 + 0.7 * cold), heading(-20 + 9 * wave(p, 0.12), -1.4 + 1.0 * cold), heading(-10 + 14 * wave(p, 0.2), -1.0 + 0.9 * cold)),
        ))

    def run(self, p):
        """One leg is stiffer than the other. The frozen sword arm rides along, the other one hauls."""
        rig, swing = self.rig, math.cos(2 * PI * (p - 0.02))
        bob, late, sway = math.sin(4 * PI * p - 0.75 * PI), math.sin(4 * PI * p - 1.2 * PI), math.sin(2 * PI * p + 0.25)
        limp = 0.5 + 0.5 * math.sin(2 * PI * p + 0.6)
        rig.moved["pelvis"] = (0.035 * sway, 0, -0.075 + 0.040 * bob - 0.012 * limp)
        rig.turn("pelvis", x=7, y=6 * sway, z=-12 * swing)
        self.step(p, GAIT)
        rig.turn("spine", x=15 - 3 * bob, y=-5 * sway, z=9 * swing)
        rig.turn("chest", x=11 - 4 * late, y=-4 * sway - 2, z=10 * swing)
        rig.turn("head", x=-22 + 8 * late, y=-7 + 7 * sway, z=-8 * swing)
        after = math.cos(2 * PI * (p - 0.12))
        self.arm("R", heading(76, -0.75 + 0.15 * late) + Vector((0, -0.4 * swing, 0)), heading(34 - 12 * after, 0.35 + 0.15 * late), heading(16 - 14 * after, 1.0 + 0.45 * math.sin(4 * PI * p - 1.45 * PI)), EDGE)
        self.arm("L", heading(-55, -1.5) + Vector((0, 1.3 * swing, 0)), heading(-10, -0.75) + Vector((0, 0.75 * after, 0)), heading(-5, -0.4) + Vector((0, 0.9 * math.cos(2 * PI * (p - 0.17)), 0)))

    def attack(self, p):
        """The blade has to be torn out of the frost, goes up in jerks, and comes down with the whole man."""
        home = self.HOME
        stuck = replace(
            home, pelvis=(0.03, -0.01, -0.13), hips=(6, 0, 2), spine=(20, 0, 2), chest=(16, 0, 2), head=(-14, -6, 4), right=(0.15, 0, 0, 0.06),
            right_arm=limb(heading(65, -1.5), heading(20, -1.1), heading(0, -0.9), EDGE), left_arm=limb(heading(-45, -1.3), heading(20, -0.5)),
        )
        torn = replace(
            stuck, pelvis=(-0.04, 0.08, -0.04), hips=(-3, 0, -20), spine=(-5, 0, -13), chest=(-6, 0, -16), head=(-2, -8, 44),
            left=(-0.15, 0.06, -8, 0.05), right=(0.20, 0, 0, 0.08),
            right_arm=limb(heading(85, 0.5), heading(60, 1.3), heading(60, 1.3), EDGE), left_arm=limb(heading(-60, -0.5), heading(-20, 0.1)),
        )
        high = replace(
            torn, pelvis=(-0.05, 0.14, 0.0), hips=(-7, 0, -25), spine=(-13, 0, -15), chest=(-13, 0, -20), head=(6, -6, 56),
            left=(-0.17, 0.13, -16, 0.06), right_arm=limb(heading(60, 1.6), heading(40, 2.6), heading(170, 1.0), EDGE), left_arm=limb(heading(-60, 0.2), heading(-25, 0.6)),
        )
        held = replace(
            high, pelvis=(-0.05, 0.17, -0.02), hips=(-8, 0, -28), spine=(-16, 0, -16), chest=(-16, 0, -23), head=(8, -6, 62), left=(-0.18, 0.17, -20, 0.06),
            right_arm=limb(heading(72, 1.7), heading(90, 2.8), heading(178, 0.35), EDGE), left_arm=limb(heading(-50, 0.4), heading(-15, 0.8)),
        )
        landed = replace(
            home, pelvis=(0.03, -0.21, -0.16), hips=(12, 0, 6), spine=(25, 0, 7), chest=(22, 0, 12), head=(-38, -4, -12),
            left=(-0.40, 0, 0, 0.045), right=(0.20, 0.03, 32, 0.07),
            right_arm=limb(heading(12, -0.15), heading(0, -0.28), heading(0, -0.32), EDGE), left_arm=limb(heading(-105, -0.6), heading(-130, 0.0), heading(-145, 0.4)),
        )
        through = replace(
            landed, pelvis=(0.05, -0.22, -0.22), hips=(15, 0, 14), spine=(31, 0, 13), chest=(27, 0, 18), head=(-44, -4, -22), right=(0.17, 0.05, 38, 0.07),
            right_arm=limb(heading(-6, -0.55), heading(-18, -0.7), heading(-28, -0.6), EDGE), left_arm=limb(heading(-120, -0.3), heading(-145, 0.4), heading(-155, 0.8)),
        )
        bent = replace(
            through, pelvis=(0.03, -0.15, -0.20), hips=(12, 0, 9), spine=(29, 0, 9), chest=(24, 0, 12), head=(-32, -8, -10), right=(0.12, 0.03, 16, 0.065),
            right_arm=limb(heading(10, -0.9), heading(-6, -0.95), heading(-14, -0.75), EDGE), left_arm=limb(heading(-80, -1.2), heading(-60, -0.7), heading(-40, -0.6)),
        )
        self.act([(0, home), (6, stuck), (14, torn), (21, high), (26, held), (WINDUP, landed), (33, through), (43, bent), (LENGTH, home)], p * LENGTH)

    def hurt(self, p):
        struck = replace(
            self.HOME, spine=(-14, -5, -10), chest=(-15, -6, -28), head=(24, 14, -20),
            right_arm=limb(heading(95, -0.9), heading(70, -0.2), heading(55, 0.4), EDGE), left_arm=limb(heading(-60, -0.9), heading(-15, 0.1), heading(-5, 0.5)),
        )
        bent = replace(
            self.HOME, spine=(16, 3, 3), chest=(14, 4, 8), head=(-16, -16, 10),
            right_arm=limb(heading(58, -1.6), heading(12, -0.9), heading(-6, -0.7), EDGE), left_arm=limb(heading(-75, -1.8), heading(-35, -1.2)),
        )
        self.recoil(self.HOME, struck, bent, HURT)(p)


HURT = 22

start()
rig = skeleton(BUILD, EXTRAS)
for part in (legs, torso, tabard, arms, helm, ice, sword):
    part()
moves = Moves(rig, BUILD)
tabards = [FRONT, BACK]
rig.clip("idle", 220, dangle(rig, tabards, moves.idle, 220, loops=True, wind=(0, 0.3, 0)), loops=True, every=2)
rig.clip("run", GAIT.frames, dangle(rig, tabards, moves.run, GAIT.frames, loops=True, wind=(0, GAIT.speed, 0)), loops=True)
rig.clip("attack", LENGTH, dangle(rig, tabards, moves.attack, LENGTH))
rig.clip("hurt", HURT, dangle(rig, tabards, moves.hurt, HURT))
finish("frozen_soldier", rig)
