"""The old candle maker: he sits on a crate, candles burn on the brim of his hat, and his pack is full of them."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from biped import *  # noqa: E402,F403

HIP, KNEE, ANKLE = (0.10, 0.0, 0.46), (0.13, -0.27, 0.42), (0.14, -0.29, 0.08)
SHOULDER, ELBOW, WRIST = (0.23, 0.0, 0.88), (0.32, 0.0, 0.68), (0.34, -0.12, 0.54)
BUILD = Build(HIP, KNEE, ANKLE, 0.17, SHOULDER, ELBOW, WRIST, waist=0.55, chest=0.72, neck=0.97, crown=1.3)
WAVE = 90


def candle(x, y, z, tall, r=0.026):
    lathe("wax", [(r * 1.25, 0), (r, tall * 0.2), (r, tall), (r * 0.6, tall + 0.004)], (x, y, z), n=8)
    ball("wax", (x + r * 0.8, y, z + tall * 0.72), (r * 0.4, r * 0.4, tall * 0.2), n=5)
    lathe("candle", [(0.0005, 0), (0.017, 0.022), (0.011, 0.05), (0.0005, 0.085)], (x, y, z + tall + 0.006), n=7)


def seat():
    on("root")
    box("wood", (0, 0.06, 0.2), (0.5, 0.42, 0.36), bevel=0.02)
    for z in (0.08, 0.32):
        box("wood_dark", (0, 0.06, z), (0.53, 0.45, 0.05), bevel=0.012)
    for k, tall in ((-1, 0.16), (1, 0.09)):
        candle(0.4 * k, -0.08 + 0.1 * k, 0.0, tall, 0.034)
    lathe("wax", [(0.085, 0), (0.07, 0.012), (0.0005, 0.016)], (-0.4, -0.18, 0), n=10)


def robe():
    on("pelvis")
    lathe("wine_dark", [(0.27, 0.37), (0.25, 0.46), (0.2, 0.62)], (0, 0.02, 0), scale=(1, 0.9, 1), n=14)
    for s, k in SIDES.items():
        on(f"thigh.{s}")
        tube("wine_dark", side(HIP, k), side(KNEE, k), 0.115, 0.1, 9)
        on(f"shin.{s}")
        lathe("wine_dark", [(0.115, -0.3), (0.105, -0.12), (0.095, 0.03)], side(KNEE, k), n=10)
        on(f"foot.{s}")
        ball("dark_leather", (0.14 * k, -0.33, 0.055), (0.062, 0.12, 0.055), n=8)
        on(f"toe.{s}")
        ball("dark_leather", (0.14 * k, -0.43, 0.045), (0.05, 0.06, 0.042), n=7)
    on("spine")
    lathe("wine_dark", [(0.215, 0.53), (0.225, 0.64), (0.235, 0.78)], scale=(1, 0.88, 1), n=14)
    ring("leather", (0, 0, 0.58), 0.222, 0.022, scale=(1, 0.9, 1), n=14)
    box("gold", (0, -0.21, 0.58), (0.07, 0.025, 0.06))
    # An apron stiff with wax.
    sheet("rag", lambda u, v: ((u - 0.5) * (0.3 + 0.08 * v), -0.215 - 0.05 * v - 0.02 * math.cos((u - 0.5) * 5), 0.8 - 0.36 * v), 5, 5, 0.014)
    for x, z, tall in ((-0.08, 0.66, 0.05), (0.05, 0.72, 0.07), (0.1, 0.56, 0.04)):
        ball("wax", (x, -0.262, z), (0.018, 0.01, tall), n=6)
    on("chest")
    ball("wine_dark", (0, 0.05, 0.86), (0.245, 0.2, 0.17), n=12)
    lathe("rag", [(0.2, 0.84), (0.2, 0.92), (0.13, 0.99)], (0, 0.0, 0), scale=(1, 0.88, 1), n=12)


def pack():
    """A basket on his back with more candles than anybody will ever buy."""
    on("chest")
    lathe("wood", [(0.16, 0.0), (0.2, 0.2), (0.225, 0.42)], (0, 0.31, 0.52), n=12)
    for z in (0.56, 0.72, 0.9):
        ring("wood_dark", (0, 0.31, z), 0.17 + 0.13 * (z - 0.52), 0.018, n=12)
    for i in range(9):
        a = 2.4 * i
        r = 0.055 * math.sqrt(i)
        lathe("wax", [(0.028, 0), (0.026, 0.2 + 0.05 * (i % 3)), (0.008, 0.215 + 0.05 * (i % 3))], (r * math.cos(a), 0.31 + r * math.sin(a), 0.84), (0.12 * math.sin(a), 0.12 * math.cos(a), 0), n=7)
    for k in (-1, 1):
        tube("leather", (0.13 * k, 0.17, 0.98), (0.15 * k, -0.17, 0.82), 0.02, 0.02, 6)


def arms():
    for s, k in SIDES.items():
        on(f"upper_arm.{s}")
        tube("wine_dark", side(SHOULDER, k), side(ELBOW, k), 0.09, 0.076, 8)
        on(f"fore_arm.{s}")
        way = Vector(side(WRIST, k)) - Vector(side(ELBOW, k))
        spin = way.to_track_quat("Z", "Y").to_euler()
        lathe("wine_dark", [(0.074, -0.02), (0.082, 0.08), (0.098, 0.15)], side(ELBOW, k), spin, n=9)
        lathe("black", [(0.086, 0.142), (0.04, 0.147)], side(ELBOW, k), spin, n=9)
        on(f"hand.{s}")
        ball("skin_pink", (0.34 * k, -0.17, 0.54), (0.044, 0.062, 0.046), n=8)
    on("hand.L")
    candle(0.34, -0.19, 0.56, 0.17, 0.028)
    ring("dead_gold", (0.34, -0.19, 0.575), 0.05, 0.012, n=10, sides=4)


def head():
    on("head")
    ball("skin_pink", (0, -0.05, 1.1), (0.135, 0.135, 0.145), n=12)
    ball("skin_pink", (0, -0.2, 1.085), (0.034, 0.055, 0.036), n=8)
    for k in (-1, 1):
        ball("black", (0.052 * k, -0.17, 1.125), (0.017, 0.012, 0.02), n=6)
        ball("bone", (0.055 * k, -0.172, 1.168), (0.045, 0.022, 0.016), (0, 0.25 * k, 0), n=7)
        ball("bone", (0.05 * k, -0.183, 1.045), (0.06, 0.028, 0.024), (0, 0.4 * k, 0), n=7)
        ball("skin_pink", (0.135 * k, -0.04, 1.1), (0.026, 0.03, 0.04), n=7)

    def beard(u, v):
        a = (u - 0.5) * 2.4
        r = (0.145 - 0.05 * v) * (1 - 0.35 * v)
        return r * math.sin(a) * 1.05, -0.05 - r * math.cos(a) - 0.03 * math.sin(PI * v), 1.06 - 0.3 * v * (1 - 0.35 * abs(u - 0.5) * 2)

    sheet("bone", beard, 8, 6, 0.03)
    # The brim carries a ring of burning candles.
    lathe("dark_leather", [(0.265, 1.225), (0.27, 1.242), (0.165, 1.25), (0.155, 1.33), (0.12, 1.42), (0.0005, 1.45)], (0, -0.03, 0), n=18)
    ring("dead_gold", (0, -0.03, 1.25), 0.168, 0.014, n=16)
    for i, tall in enumerate((0.1, 0.06, 0.12, 0.07, 0.11, 0.05, 0.09)):
        a = 2 * PI * i / 7 + 0.35
        candle(0.215 * math.cos(a), -0.03 + 0.215 * math.sin(a), 1.235, tall, 0.022)


class Moves(Biped):
    def sit(self, breath=0.0):
        self.rig.turn("spine", x=8)
        self.rig.turn("chest", x=8 + 1.5 * breath)
        self.hold(breath)

    def hold(self, breath=0.0):
        """The left hand keeps its candle upright on the knee."""
        self.arm("L", heading(-30, -1.6), heading(12, 0.05 + 0.02 * breath), heading(0), Vector((0, 0, 1)))

    def rest(self, breath=0.0):
        self.arm("R", heading(30, -1.7), heading(-20, -0.25 + 0.02 * breath), heading(-10, -0.3))

    def idle(self, p):
        breath = math.sin(2 * PI * p)
        self.sit(breath)
        self.rest(breath)
        self.rig.turn("head", x=-22 + 2 * breath, z=9 * math.sin(2 * PI * p + 0.6))

    def talk(self, p):
        a = 2 * PI * p
        self.sit(math.sin(a))
        self.rig.turn("head", x=-24 + 5 * math.sin(3 * a), y=4 * math.sin(2 * a), z=5 * math.sin(a))
        lift = 0.5 + 0.5 * math.sin(2 * a)
        self.arm("R", heading(42, -1.3 + 0.3 * lift), heading(12 + 24 * lift, 0.25 + 0.5 * lift), heading(5 + 30 * lift, 0.5))

    def wave(self, p):
        up = ease(p / 0.2) * (1 - ease((p - 0.78) / 0.22))
        self.sit()
        self.rig.turn("head", x=-22 - 4 * up, z=-6 * up, y=5 * up)
        swing = math.sin(p * WAVE * 0.3) * 22 * up
        low = (heading(30, -1.7), heading(-20, -0.25), heading(-10, -0.3))
        high = (heading(75, 0.1), heading(50 + swing, 2.2), heading(50 + swing * 1.5, 2.6))
        self.arm("R", *(a.normalized() * (1 - up) + b.normalized() * up for a, b in zip(low, high)))


start()
rig = skeleton(BUILD)
for part in (seat, robe, pack, arms, head):
    part()
moves = Moves(rig, BUILD)
rig.clip("idle", 160, moves.idle, loops=True, every=4)
rig.clip("talk", 150, moves.talk, loops=True, every=3)
rig.clip("wave", WAVE, moves.wave, every=2)
finish("candle_maker", rig)
