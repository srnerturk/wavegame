"""A stooped monk who carries the bell of the ramparts on a pole, and a mallet to strike it."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from biped import *  # noqa: E402,F403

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


class Moves(Biped):
    def robe(self, trail, sway=0.0):
        for i in (1, 2):
            a = math.radians(trail * (0.4 + 0.6 * i))
            self.rig.aim(f"robe{i}", (math.sin(math.radians(sway * i)), math.sin(a), -math.cos(a)))

    def carry(self, swing=0.0):
        self.arm("L", heading(-40, -0.7), heading(-2, 0.35), heading(0), Vector((0, 0, 1)))
        self.rig.turn("bell", x=swing)

    def idle(self, p):
        rig, breath = self.rig, math.sin(2 * PI * p)
        rig.moved["pelvis"] = (0, 0, 0.008 * breath)
        rig.turn("spine", x=13)
        rig.turn("chest", x=12 + 2 * breath)
        rig.turn("head", x=-14, z=8 * breath)
        self.carry(4 * breath)
        self.arm("R", heading(60, -1.8), heading(20, -0.6), heading(10, -0.45), heading(90))
        self.robe(3, 2 * breath)

    def run(self, p):
        """Shuffles, and the bell drags him from side to side."""
        rig, sway = self.rig, math.sin(2 * PI * p)
        rig.moved["pelvis"] = (0, 0, 0.015 + 0.025 * abs(sway))
        rig.turn("pelvis", x=6, y=5 * sway)
        rig.turn("spine", x=18, y=-3 * sway)
        rig.turn("chest", x=13, z=6 * sway)
        rig.turn("head", x=-26, y=-3 * sway)
        self.carry(13 * math.sin(4 * PI * p))
        self.arm("R", heading(60, -1.2) + Vector((0, 0.4 * sway, 0)), heading(25, -0.4), heading(10, 0.1), heading(90))
        self.robe(20 + 5 * math.sin(4 * PI * p), 4 * sway)

    def attack(self, p):
        rig, t = self.rig, p * LENGTH
        up = ease(t / 40)
        hit = ease((t - STRIKE + 8) / 8)
        rest = ease((t - STRIKE - 12) / (LENGTH - STRIKE - 12))
        cocked, struck = up * (1 - hit), hit * (1 - rest)
        rig.moved["pelvis"] = (0, 0.03 * cocked - 0.05 * struck, 0.03 * cocked)
        rig.turn("spine", x=13 - 16 * cocked, z=-16 * cocked + 14 * struck)
        rig.turn("chest", x=12 - 14 * cocked, z=-18 * cocked + 22 * struck)
        rig.turn("head", x=-14 + 6 * cocked, z=26 * cocked - 10 * struck)
        after = max(0.0, t - STRIKE)
        self.carry(-34 * math.sin(after * 0.24) * math.exp(-after / 22))
        home = (heading(60, -1.8), heading(20, -0.6), heading(10, -0.45))
        high = (heading(80, 0.5), heading(70, 1.6), heading(95, 1.2))
        low = (heading(-28, 0.75), heading(-45, 1.15), heading(-50, 0.95))
        self.arm("R", *(a.normalized() * (1 - cocked - struck) + b.normalized() * cocked + c.normalized() * struck for a, b, c in zip(home, high, low)))
        self.robe(3 + 6 * struck, 4 * cocked)

    def hurt(self, p):
        self.idle(0)
        hit = math.sin(PI * min(1, p + 0.25))
        self.rig.turn("spine", x=13 - 24 * hit)
        self.rig.turn("chest", x=12 - 14 * hit, z=16 * hit)
        self.rig.turn("head", x=-14 + 26 * hit)
        self.carry(24 * hit)


start()
rig = skeleton(BUILD, EXTRAS)
for part in (robe, arms, head, bell, mallet):
    part()
moves = Moves(rig, BUILD)
rig.clip("idle", 100, moves.idle, loops=True, every=4)
rig.clip("run", 36, moves.run, loops=True)
rig.clip("attack", LENGTH, moves.attack)
rig.clip("hurt", 14, moves.hurt)
finish("bell_ringer", rig)
