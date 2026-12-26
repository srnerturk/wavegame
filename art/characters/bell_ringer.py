"""A stooped monk who carries the bell of the ramparts on a pole, and a mallet to strike it."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from acting import *  # noqa: E402,F403

HIP, KNEE, ANKLE = (0.10, 0.0, 0.60), (0.11, -0.02, 0.34), (0.12, 0.0, 0.08)
SHOULDER, ELBOW, WRIST = (0.24, 0.0, 1.05), (0.34, 0.02, 0.85), (0.38, -0.06, 0.67)
BUILD = Build(HIP, KNEE, ANKLE, 0.18, SHOULDER, ELBOW, WRIST, waist=0.70, chest=0.88, neck=1.14, crown=1.42)
# The rules let the bell sound after 72 frames.
STRIKE, LENGTH = 72, 104
X, Y = 0.38, -0.10
HANG = (X, Y - 0.27, 1.68)

EXTRAS = {
    "robe1": ("hips", (0, 0, 0.62), (0, 0, 0.35)),
    "robe2": ("robe1", (0, 0, 0.35), (0, 0, 0.05)),
    "bell": ("hand.L", HANG, (HANG[0], HANG[1], HANG[2] - 0.3)),
}


def robe():
    folds = 18

    def skirt(u, v):
        a = 2 * PI * u
        r = 0.2 + 0.17 * v ** 1.2 + 0.02 * math.cos(a * 6) * v
        ragged = 0.05 * (round(u * folds) % 2) * (v > 0.99)
        return r * math.cos(a), r * 0.9 * math.sin(a), 0.74 - (0.71 - ragged) * v

    def share(place):
        v = (0.74 - place.z) / 0.71
        if v < 0.2:
            return {"hips": 1.0}
        s = ease((v - 0.2) / 0.35) if v < 0.55 else ease((v - 0.55) / 0.35)
        return {"hips": 1 - s, "robe1": s} if v < 0.55 else {"robe1": 1 - s, "robe2": s}

    weigh(sheet("rampart", skirt, folds, 8, 0.014), share)
    weigh(lathe("black", [(0.22, 0.12), (0.12, 0.68)], n=12), share)
    for s, k in SIDES.items():
        on(f"foot.{s}")
        ball("rag", (0.12 * k, -0.06, 0.04), (0.06, 0.12, 0.042), n=7)
        on(f"toe.{s}")
        ball("rag", (0.12 * k, -0.17, 0.034), (0.048, 0.06, 0.034), n=6)
    on("spine")
    lathe("rampart", [(0.21, 0.68), (0.2, 0.8), (0.225, 0.92)], scale=(1, 0.86, 1), n=12)
    ring("bone", (0, 0, 0.72), 0.212, 0.02, scale=(1, 0.88, 1), n=14, sides=5)
    tube("bone", (0.08, -0.2, 0.72), (0.1, -0.25, 0.42), 0.016, 0.02, 5)
    on("chest")
    ball("rampart", (0, 0.07, 1.0), (0.235, 0.2, 0.19), n=12)
    lathe("rampart_pale", [(0.31, 0.93), (0.275, 1.05), (0.19, 1.15), (0.12, 1.19)], (0, 0.02, 0), scale=(1, 0.86, 1), n=14)
    ball("snow", (0, 0.14, 1.13), (0.17, 0.12, 0.055), n=9)
    for x, tall in ((-0.17, 0.12), (-0.06, 0.16), (0.06, 0.1), (0.16, 0.14)):
        lathe("icicle", [(0.022, 0), (0.0005, tall)], (x, 0.255 - abs(x) * 0.4, 0.95), (PI, 0, 0), n=5)


def arms():
    for s, k in SIDES.items():
        on(f"upper_arm.{s}")
        tube("rampart", side(SHOULDER, k), side(ELBOW, k), 0.094, 0.082, 8)
        on(f"fore_arm.{s}")
        way = Vector(side(WRIST, k)) - Vector(side(ELBOW, k))
        spin = way.to_track_quat("Z", "Y").to_euler()
        lathe("rampart", [(0.078, -0.02), (0.09, 0.08), (0.115, 0.16)], side(ELBOW, k), spin, n=9)
        lathe("black", [(0.1, 0.15), (0.05, 0.156)], side(ELBOW, k), spin, n=9)
        on(f"hand.{s}")
        ball("skin_frost", (0.38 * k, -0.1, 0.67), (0.05, 0.066, 0.055), n=7)


def head():
    on("head")
    ball("black", (0, -0.05, 1.28), (0.125, 0.12, 0.135), n=10)
    for k in (-1, 1):
        ball("eye_frost", (k * 0.048, -0.162, 1.29), (0.024, 0.014, 0.014), n=6)
    # A beard of ice.
    for x, tall in ((0, 0.24), (-0.05, 0.19), (0.05, 0.19), (-0.09, 0.12), (0.09, 0.12)):
        lathe("ice_pale", [(0.034, 0), (0.0005, tall)], (x, -0.14 + abs(x) * 0.4, 1.225), (PI - 0.2, 0, 0), n=5)

    def hood(u, v):
        a = (u - 0.5) * 2 * 2.35
        r = mix(0.2, 0.0005, ease((v - 0.42) / 0.58)) if v > 0.42 else mix(0.215, 0.2, v / 0.42)
        return r * math.sin(a), r * 1.1 * math.cos(a) + 0.07 * ease((v - 0.5) * 2) - 0.02, 1.1 + 0.42 * v ** 0.85

    sheet("rampart", hood, 14, 7, 0.02)


def bell():
    """The pole is built upright, because the hand that carries it always points ahead."""
    on("hand.L")
    tube("wood_dark", (X, Y, 0.05), (X, Y, 1.8), 0.026, 0.028, 7)
    tube("wood_dark", (X, Y + 0.14, 1.72), (X, Y - 0.42, 1.76), 0.028, 0.024, 6)
    tube("wood_dark", (X, Y, 1.5), (X, Y - 0.2, 1.735), 0.018, 0.018, 5)
    for z in (1.1, 1.5, 1.78):
        ring("dark_steel", (X, Y, z), 0.03, 0.012, n=8, sides=4)
    ball("snow", (X, Y - 0.1, 1.785), (0.04, 0.24, 0.024), n=7)
    on("bell")
    x, y, z = HANG
    tube("dark_steel", (x, y, z + 0.06), (x, y, z - 0.03), 0.016, 0.016, 5)
    lathe("gold", [(0.215, -0.38), (0.2, -0.34), (0.15, -0.25), (0.125, -0.13), (0.1, -0.06), (0.045, -0.02), (0.0005, -0.015)], (x, y, z), n=16, sharp=40)
    lathe("black", [(0.19, -0.365), (0.0005, -0.3)], (x, y, z), n=16)
    ring("dark_steel", (x, y, z - 0.25), 0.152, 0.012, n=16, sides=4)
    ring("dark_steel", (x, y, z - 0.35), 0.206, 0.011, n=16, sides=4)
    ball("dark_steel", (x, y, z - 0.4), 0.04, n=7)
    for i, tall in enumerate((0.12, 0.08, 0.14)):
        a = 0.5 + 2.1 * i
        lathe("icicle", [(0.02, 0), (0.0005, tall)], (x + 0.2 * math.cos(a), y + 0.2 * math.sin(a), z - 0.37), (PI, 0, 0), n=5)


def mallet():
    on("hand.R")
    x, z = -0.38, 0.67
    tube("wood", (x, 0.04, z), (x, -0.42, z), 0.02, 0.022, 6)
    tube("wood_dark", (x, -0.42, z - 0.12), (x, -0.42, z + 0.12), 0.066, 0.066, 9)
    for k in (-1, 1):
        ring("dark_steel", (x, -0.42, z + 0.095 * k), 0.066, 0.013, n=9, sides=4)


ROBE = Dangling(("robe1", "robe2"), bounces=3.0, calm=0.55, heavy=0.8, airy=0.75)
BELL = Dangling(("bell",), bounces=1.5, calm=0.30, heavy=1.6, airy=0.0)
# Struck, it goes on for a while.
RINGING = replace(BELL, calm=0.20, highest=42)
UPRIGHT = Vector((0, 0, 1))


def pole(lift=0.0, tip=0.0, aside=0.0, forth=0.0):
    """The fist around the pole. tip leans the bell ahead, aside to his left, in degrees."""
    ahead = Quaternion((1, 0, 0), math.radians(tip)) @ Vector((0, -1, 0))
    up = Quaternion((1, 0, 0), math.radians(tip)) @ Vector((math.tan(math.radians(aside)), 0, 1))
    return limb(heading(-40, -0.7 + lift), heading(-2, 0.35 + 0.7 * lift + forth), ahead, up)


FLAT = heading(90)


class Moves(Actor):
    """An old back under a heavy bell. It never quite does what he wants, and he is always a little behind it."""

    HOME = Stance(
        pelvis=(0, 0, 0), hips=(0, 0, 0), spine=(14, 0, 0), chest=(13, 0, 0), head=(-15, 0, 0), left=(-0.03, 0, 0, 0.0), right=(0.03, 0, 0, 0.0),
        right_arm=limb(heading(60, -1.8), heading(20, -0.6), heading(10, -0.45), FLAT), left_arm=pole(),
    )

    def idle(self, p):
        """He leans on the pole, nods off, and starts up again before his forehead reaches it."""
        breath, lean = wave(p, 0, 2), wave(p)
        nod = flow([(0, (0.0,)), (0.30, (0.0,)), (0.62, (1.0,)), (0.67, (-0.35,)), (0.78, (0.0,)), (1, (0.0,))], p)[0]
        self.show(replace(
            self.HOME,
            pelvis=(0.03 * lean, 0, -0.012 + 0.008 * breath - 0.018 * max(0.0, nod)),
            hips=(0, 2.5 * lean, 3 * lean),
            spine=(14 - 1.5 * breath + 5 * nod, -3 * lean, 2 * lean),
            chest=(13 - 2.5 * wave(p, 0.08, 2) + 5 * nod, -2 * lean, 0),
            head=(-15 + 24 * nod + 2 * wave(p, 0.2, 2), 5 * lean + 5 * nod, 10 * wave(p, 0.1) * (1 - abs(nod))),
            right_arm=limb(
                heading(60, -1.8), heading(20 + 6 * wave(p, 0.1), -0.6 - 0.25 * nod + 0.06 * breath),
                heading(10 + 12 * wave(p, 0.18), -0.45 - 0.4 * nod + 0.12 * wave(p, 0.15, 2)), FLAT,
            ),
            left_arm=pole(0.04 * breath, 2.5 * nod + 1.5 * wave(p, 0.1, 2), 2.5 * lean),
        ))

    def run(self, p):
        """He throws the pole ahead, hangs himself on it, and hauls the rest after."""
        rig, sway, after = self.rig, wave(p), wave(p, 0.12)
        bob, late = wave(p, 0.06, 2), wave(p, 0.24, 2)
        rig.moved["pelvis"] = (0.045 * sway, 0, 0.0 + 0.026 * bob)
        rig.turn("pelvis", x=7, y=8 * sway, z=-9 * wave(p, 0.25))
        for s, k in SIDES.items():
            rig.turn(f"thigh.{s}", x=9 + 15 * k * wave(p, 0.2))
            rig.turn(f"shin.{s}", x=14)
        rig.turn("spine", x=20 - 4 * bob, y=-6 * sway, z=6 * wave(p, 0.25))
        rig.turn("chest", x=14 - 4 * late, y=-4 * sway, z=10 * wave(p, 0.25))
        rig.turn("head", x=-30 + 8 * late, y=5 * after, z=-9 * wave(p, 0.25))
        self.limb("L", pole(0.03 * bob, 5 + 1.5 * late, -3 * after, 0.05 * wave(p, 0.25)))
        self.arm("R", heading(66, -1.0) + Vector((0, 0.75 * wave(p, 0.25), 0)), heading(36, -0.35 + 0.15 * late) + Vector((0, 0.5 * wave(p, 0.33), 0)), heading(22 - 16 * wave(p, 0.35), 0.1 + 0.45 * late), FLAT)

    def attack(self, p):
        """He sets the pole down, swings the mallet once to find its weight, and throws all he has at the bell."""
        home = self.HOME
        braced = replace(
            home, pelvis=(0.02, 0.0, -0.05), spine=(19, 0, 4), chest=(17, 0, 6), head=(-20, 0, -8),
            right_arm=limb(heading(30, -1.4), heading(-15, -0.7), heading(-30, -0.5), FLAT), left_arm=pole(-0.05, 2, 0),
        )
        weighed = replace(
            home, pelvis=(-0.05, 0.03, -0.02), hips=(0, -4, -16), spine=(8, 0, -13), chest=(7, 0, -16), head=(-12, 0, 30),
            right_arm=limb(heading(95, -0.8), heading(100, -0.2), heading(110, 0.2), FLAT), left_arm=pole(0.0, 0, 1),
        )
        lowered = replace(
            weighed, pelvis=(0.0, 0.0, -0.06), hips=(0, 0, -6), spine=(16, 0, -4), chest=(14, 0, -5), head=(-22, 0, 10),
            right_arm=limb(heading(65, -1.3), heading(40, -0.9), heading(45, -0.6), FLAT), left_arm=pole(-0.03, 1, 0),
        )
        cocked = replace(
            home, pelvis=(-0.06, 0.06, 0.02), hips=(-3, -6, -16), spine=(-6, -4, -14), chest=(-7, 0, -18), head=(-4, 6, 34),
            right_arm=limb(heading(98, 0.4), heading(105, 1.3), heading(125, 1.2), FLAT), left_arm=pole(0.02, -2, 2),
        )
        held = replace(
            cocked, pelvis=(-0.07, 0.08, 0.0), hips=(-4, -7, -19), spine=(-9, -5, -16), chest=(-10, 0, -21), head=(-3, 8, 40),
            right_arm=limb(heading(108, 0.5), heading(122, 1.4), heading(150, 0.9), FLAT), left_arm=pole(0.03, -3, 2),
        )
        rung = replace(
            home, pelvis=(0.05, -0.06, -0.02), hips=(3, 6, 8), spine=(4, 4, 12), chest=(2, 0, 18), head=(-20, -6, -14),
            right_arm=limb(heading(-28, 0.75), heading(-45, 1.15), heading(-50, 0.95), FLAT), left_arm=pole(0.02, 1, -2),
        )
        past = replace(
            rung, pelvis=(0.07, -0.07, -0.05), hips=(4, 8, 14), spine=(9, 5, 16), chest=(8, 0, 24), head=(-18, -8, -22),
            right_arm=limb(heading(-48, 0.35), heading(-80, 0.7), heading(-98, 0.6), FLAT), left_arm=pole(-0.03, 6, -6),
        )
        # The stroke comes back through the pole into his arms.
        shaken = replace(
            past, pelvis=(0.03, 0.04, -0.07), hips=(0, -3, 6), spine=(6, -4, 6), chest=(6, -3, 8), head=(-8, 6, -6),
            right_arm=limb(heading(20, -0.4), heading(-20, 0.2), heading(-40, 0.3), FLAT), left_arm=pole(0.03, -4, 4),
        )
        self.act([
            (0, home), (10, braced), (24, weighed), (38, lowered), (54, cocked), (65, held), (STRIKE, rung), (STRIKE + 5, past), (STRIKE + 15, shaken),
            (LENGTH, home),
        ], p * LENGTH)
        # The foot of the pole stands on the floor, and he turns around it.
        rig, lean = self.rig, self.lean(p * LENGTH)
        hand = Vector(rig.whole("hand.L") @ Vector((0, -1, 0)))
        fist = Vector(self.GRIP) + Vector(lean)
        shoulder = rig.place("chest", SHOULDER)
        way, arm = fist - shoulder, (Vector(ELBOW) - Vector(SHOULDER)).length + (Vector(WRIST) - Vector(ELBOW)).length
        # The shoulder goes along where the arm is too short.
        shrug = way.normalized() * min(0.14, max(0.0, way.length - arm * 0.97))
        rig.moved["upper_arm.L"] = rig.whole("chest").inverted() @ shrug
        self.reach("L", fist - shrug, (0.8, 0.5, -0.4))
        rig.aim("hand.L", hand, Vector((lean[0] * 1.4, lean[1] * 1.4, 1)))

    # Where the fist is in HOME.
    GRIP = (0.38, -0.42, 0.94)

    def lean(self, t):
        """The pole takes the blow: it goes over with the bell, and comes back."""
        after = max(0.0, t - STRIKE)
        swing = math.sin(after * 0.30) * math.exp(-after / 9)
        return 0.10 * swing, -0.07 * swing, 0.0

    def hurt(self, p):
        struck = replace(
            self.HOME, spine=(-9, -5, 8), chest=(-8, -5, 22), head=(20, 12, 16),
            right_arm=limb(heading(88, -0.7), heading(62, 0.2), heading(45, 0.7), FLAT), left_arm=pole(0.04, -4, 3),
        )
        bent = replace(
            self.HOME, spine=(22, 0, -2), chest=(20, 0, -4), head=(-24, -4, -8),
            right_arm=limb(heading(50, -1.7), heading(5, -0.8), heading(-8, -0.7), FLAT), left_arm=pole(-0.08, 8, -4),
        )
        self.recoil(self.HOME, struck, bent, HURT)(p)


HURT, RUN = 24, 40

start()
rig = skeleton(BUILD, EXTRAS)
for part in (robe, arms, head, bell, mallet):
    part()
moves = Moves(rig, BUILD)
loose = [ROBE, BELL]
rig.clip("idle", 240, dangle(rig, loose, moves.idle, 240, loops=True), loops=True, every=2)
rig.clip("run", RUN, dangle(rig, loose, moves.run, RUN, loops=True, wind=(0, 3.2, 0)), loops=True)
rig.clip("attack", LENGTH, dangle(rig, [ROBE, RINGING], moves.attack, LENGTH, kicks={STRIKE: (2.6, -2.2, 0)}))
rig.clip("hurt", HURT, dangle(rig, [ROBE, replace(BELL, calm=0.7, highest=30)], moves.hurt, HURT))
finish("bell_ringer", rig)
