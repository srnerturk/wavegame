"""A suit of parade armour with nobody inside: the pieces keep their places in the air, darkness shows
between them, and two pale lights look out of an open helm."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from biped import *  # noqa: E402,F403

HIP, KNEE, ANKLE = (0.12, 0.0, 0.70), (0.135, -0.02, 0.40), (0.14, 0.0, 0.085)
SHOULDER, ELBOW, WRIST = (0.29, 0.0, 1.15), (0.37, 0.02, 0.92), (0.40, -0.05, 0.70)
BUILD = Build(HIP, KNEE, ANKLE, 0.2, SHOULDER, ELBOW, WRIST, waist=0.77, chest=0.94, neck=1.27, crown=1.62)
GAIT = Gait(speed=3.8, frames=26, stance=0.3, front=-0.21)
WINDUP, LENGTH = 30, 58
EXTRAS = {
    "sash": ("hips", (0, 0.15, 0.76), (0, 0.19, 0.46)),
}


def hollow(colour, profile, at=(0, 0, 0), turn=(0, 0, 0), scale=(1, 1, 1), n=12, sharp=40):
    """A shell one can look into: a second skin of darkness lies just inside of it."""
    lathe(colour, profile, at, turn, scale, n=n, sharp=sharp)
    lathe("black", [(r * 0.86, h) for r, h in profile], at, turn, scale, n=n)


def legs():
    for s, k in SIDES.items():
        on(f"thigh.{s}")
        hollow("parade_steel", [(0.068, 0.45), (0.086, 0.54), (0.096, 0.63)], (0.128 * k, -0.005, 0), n=10)
        ring("dead_gold", (0.128 * k, -0.005, 0.63), 0.096, 0.01, n=10, sides=4)
        on(f"shin.{s}")
        # The knee floats: there is a hand's breadth of nothing below it.
        ball("parade_steel", (0.135 * k, -0.05, 0.40), (0.07, 0.055, 0.075), n=8)
        lathe("dead_gold", [(0.03, 0), (0.0005, 0.07)], (0.135 * k, -0.095, 0.40), (PI / 2, 0, 0), n=5)
        hollow("parade_steel", [(0.066, 0.10), (0.068, 0.18), (0.082, 0.29)], (0.138 * k, 0, 0), n=10)
        ring("dead_gold", (0.138 * k, 0, 0.29), 0.083, 0.01, n=10, sides=4)
        on(f"foot.{s}")
        ball("parade_steel", (0.14 * k, -0.045, 0.05), (0.07, 0.11, 0.052), n=8)
        on(f"toe.{s}")
        lathe("parade_steel", [(0.056, 0), (0.05, 0.05), (0.0005, 0.15)], (0.14 * k, -0.12, 0.036), (PI / 2 - 0.12, 0, 0), scale=(1, 0.66, 1), n=7)


def torso():
    on("hips")
    hollow("parade_steel", [(0.215, 0.62), (0.19, 0.70), (0.165, 0.77)], scale=(1, 0.82, 1))
    ring("dead_gold", (0, 0, 0.62), 0.216, 0.013, scale=(1, 0.82, 1), n=14, sides=4)
    for k in (-1, 1):
        plate("parade_steel", [(-0.085, 0), (0.085, 0), (0.07, -0.16), (0.0, -0.21), (-0.07, -0.16)], 0.022, (0.115 * k, -0.17, 0.655), (-0.16, 0, 0.35 * k), 0.006)
    on("spine")
    ball("eye_hollow", (0, 0, 0.88), (0.035, 0.035, 0.05), n=8)
    on("chest")
    hollow("parade_steel", [(0.165, 0.94), (0.225, 1.04), (0.24, 1.12), (0.19, 1.21), (0.125, 1.25)], scale=(1, 0.8, 1), n=14)
    ring("dead_gold", (0, 0, 1.25), 0.127, 0.016, scale=(1, 0.8, 1), n=14, sides=4)
    ring("dead_gold", (0, 0, 0.945), 0.168, 0.012, scale=(1, 0.8, 1), n=14, sides=4)
    box("dead_gold", (0, -0.198, 1.07), (0.022, 0.02, 0.2), (-0.05, 0, 0), 0.006)
    # The king's crown, beaten into the breast.
    plate("dead_gold", [(-0.085, 0), (0.085, 0), (0.1, 0.1), (0.045, 0.055), (0.0, 0.125), (-0.045, 0.055), (-0.1, 0.1)], 0.02, (0, -0.2, 1.06), (-0.05, 0, 0), 0)


def sash():
    """What is left of a parade cloak."""
    on("sash")

    def cloth(u, v):
        ragged = 0.09 * (round(u * 7) % 2) * (v > 0.95)
        a = (u - 0.5) * 2
        return a * (0.15 + 0.05 * v), 0.155 + 0.05 * v - 0.03 * a * a, 0.77 - (0.4 - ragged) * v

    sheet("violet", cloth, 7, 4, 0.014)


def arms():
    for s, k in SIDES.items():
        on(f"upper_arm.{s}")
        hollow("parade_steel", [(0.16, -0.06), (0.15, 0.0), (0.1, 0.06), (0.0005, 0.085)], (0.30 * k, 0, 1.18), (0, k * 0.5, 0))
        ring("dead_gold", (0.275 * k, 0, 1.135), 0.158, 0.012, (0, k * 0.5, 0), n=14, sides=4)
        way = Vector(side(ELBOW, k)) - Vector(side(SHOULDER, k))
        hollow("parade_steel", [(0.05, 0.13), (0.056, 0.17), (0.052, 0.21)], side(SHOULDER, k), way.to_track_quat("Z", "Y").to_euler(), n=9)
        on(f"fore_arm.{s}")
        way = Vector(side(WRIST, k)) - Vector(side(ELBOW, k))
        hollow("parade_steel", [(0.05, 0.05), (0.064, 0.1), (0.086, 0.17)], side(ELBOW, k), way.to_track_quat("Z", "Y").to_euler(), n=9)
        on(f"hand.{s}")
        ball("parade_steel", (0.40 * k, -0.08, 0.70), (0.06, 0.075, 0.064), n=8)
        for i in range(3):
            box("dead_gold", ((0.37 + 0.03 * i) * k, -0.135, 0.735), (0.022, 0.03, 0.02), bevel=0.004)


def helm():
    """Open in front, with a crest, and a gap where a neck should be."""
    on("head")
    shell = [(0.150, 1.33), (0.175, 1.42), (0.18, 1.52), (0.158, 1.62), (0.1, 1.69), (0.0005, 1.73)]
    lathe("parade_steel", shell, (0, 0.0, 0), scale=(1, 1.1, 1), n=16, sharp=40)
    ball("black", (0, -0.105, 1.475), (0.128, 0.105, 0.115), n=12)
    # The rim around the darkness.
    rim = [(-0.13, 1.35), (-0.145, 1.45), (-0.13, 1.545), (-0.06, 1.585), (0, 1.565), (0.06, 1.585), (0.13, 1.545), (0.145, 1.45), (0.13, 1.35)]
    for (x0, z0), (x1, z1) in zip(rim, rim[1:]):
        tube("dead_gold", (x0, -0.185 + 0.45 * x0 * x0 * 4, z0), (x1, -0.185 + 0.45 * x1 * x1 * 4, z1), 0.016, 0.016, 5)
    for k in (-1, 1):
        ball("eye_hollow", (0.055 * k, -0.203, 1.475), (0.028, 0.016, 0.02), (0, 0.35 * k, 0), n=8)
        # Two short wings, one of them bent.
        plate("dead_gold", [(0, 0), (0.05, 0.02), (0.11, 0.2 if k > 0 else 0.12), (0.03, 0.13), (-0.02, 0.06)], 0.018, (0.165 * k, 0.03, 1.52), (0, 0, 0.5 if k > 0 else PI - 0.5), 0)
    for i in range(6):
        a = -0.75 + i * 0.36
        lathe("violet", [(0.034, 0), (0.04, 0.05), (0.0005, 0.17)], (0, 0.02 + 0.165 * math.sin(a), 1.53 + 0.17 * math.cos(a)), (-a, 0, 0), scale=(0.7, 1.3, 1), n=6)
    ring("dead_gold", (0, 0, 1.33), 0.152, 0.014, scale=(1, 1.1, 1), n=16, sides=4)


def sword():
    on("hand.R")
    x, z = -0.40, 0.70
    tube("dark_leather", (x, 0.09, z), (x, -0.14, z), 0.022, 0.022, 6)
    ball("dead_gold", (x, 0.115, z), 0.036, n=6)
    tube("dead_gold", (x - 0.13, -0.17, z), (x, -0.145, z), 0.013, 0.022, 6)
    tube("dead_gold", (x + 0.13, -0.17, z), (x, -0.145, z), 0.013, 0.022, 6)
    plate("parade_steel", [(-0.036, 0), (0.036, 0), (0.05, 0.5), (0.062, 0.6), (0.0, 0.76), (-0.03, 0.6)], 0.02, (x, -0.16, z), (PI / 2, 0, 0), 0)


class Moves(Biped):
    """It marches as if on parade, and every piece follows a little late."""

    def rattle(self, amount, at):
        """Nobody holds the pieces together."""
        rig = self.rig
        rig.moved["head"] = (0, 0, amount * math.sin(at))
        for s, k in SIDES.items():
            rig.moved[f"upper_arm.{s}"] = (k * amount * 0.4 * math.sin(at + 1), 0, amount * 0.8 * math.sin(at + 1.2 * k))

    def cloth(self, back):
        a = math.radians(back)
        self.rig.aim("sash", (0, math.sin(a), -math.cos(a)))

    def idle(self, p):
        rig, breath = self.rig, math.sin(2 * PI * p)
        rig.moved["pelvis"] = (0, 0, -0.012 + 0.008 * breath)
        self.stand(0.09, 0.07)
        rig.turn("chest", x=3 + breath)
        rig.turn("head", x=6, z=10 * math.sin(2 * PI * p), y=5)
        self.arm("R", heading(55, -2.0), heading(15, -1.1), heading(5, -0.4), heading(-90))
        self.arm("L", heading(-60, -2.2), heading(-10, -1.6))
        self.rattle(0.014, 2 * PI * p + 0.8)
        self.cloth(5 + 2 * breath)

    def run(self, p):
        rig, swing = self.rig, math.cos(2 * PI * (p - 0.02))
        step = math.sin(4 * PI * p - 0.75 * PI)
        rig.moved["pelvis"] = (0, 0, -0.045 + 0.035 * step)
        rig.turn("pelvis", x=4, z=-8 * swing, y=2 * swing)
        self.run_legs(p, GAIT)
        rig.turn("spine", x=7, z=6 * swing)
        rig.turn("chest", x=5, z=8 * swing)
        rig.turn("head", x=-8, z=-10 * swing, y=4 * swing)
        self.arm("R", heading(60, -1.2) + Vector((0, -0.5 * swing, 0)), heading(20, 0.1), heading(5, 1.6), heading(-90))
        self.arm("L", heading(-50, -1.8) + Vector((0, 0.9 * swing, 0)), heading(-8, -0.8 - 0.5 * swing))
        self.rattle(0.028, 4 * PI * p - 0.3 * PI)
        self.cloth(30 + 9 * step)

    def attack(self, p):
        rig, t = self.rig, p * LENGTH
        up = ease(t / (WINDUP - 6))
        hit = ease((t - WINDUP + 5) / 5)
        rest = ease((t - WINDUP - 10) / (LENGTH - WINDUP - 10))
        cocked, struck = up * (1 - hit), hit * (1 - rest)
        rig.moved["pelvis"] = (0, 0.06 * cocked - 0.16 * struck, -0.012 - 0.07 * struck)
        self.leg("L", (-0.09 - 0.2 * struck, BUILD.ankle[2]), wide=0.08)
        self.leg("R", (0.09 + 0.12 * struck, BUILD.ankle[2]), 20 * struck, wide=0.1)
        rig.turn("spine", x=-8 * cocked + 14 * struck, z=-26 * cocked + 20 * struck)
        rig.turn("chest", x=3 - 6 * cocked + 10 * struck, z=-28 * cocked + 26 * struck)
        rig.turn("head", x=6 - 4 * struck, z=48 * cocked - 40 * struck)
        home = (heading(55, -2.0), heading(15, -1.1), heading(5, -0.4))
        # Drawn far to the side, and mown across the front.
        far = (heading(115, 0.15), heading(125, 0.3), heading(150, 0.5))
        across = (heading(5, -0.15), heading(-25, 0.0), heading(-55, 0.05))
        pose = [a.normalized() * (1 - cocked - struck) + b.normalized() * cocked + c.normalized() * struck for a, b, c in zip(home, far, across)]
        self.arm("R", *pose, flat=(0, 0, 1))
        self.arm("L", heading(-65, -1.8 + 1.4 * cocked), heading(-30, -1.2 + 1.2 * cocked))
        # The blow pulls the empty pieces out of their places.
        self.rattle(0.02 + 0.07 * struck, 0.6 + 2 * p)
        self.cloth(5 + 26 * struck)

    def hurt(self, p):
        self.idle(0)
        rig, hit = self.rig, math.sin(PI * min(1, p + 0.25))
        rig.turn("spine", x=-22 * hit)
        rig.turn("chest", x=3 - 14 * hit, z=-18 * hit)
        rig.turn("head", x=6 - 34 * hit, y=5 + 24 * hit)
        self.rattle(0.09 * hit, 1.3)
        self.cloth(5 + 14 * hit)

    def fall(self, p):
        """Arms and legs row in the empty air."""
        rig, way = self.rig, 2 * PI * p
        rig.turn("spine", x=-18 + 8 * math.sin(way))
        rig.turn("head", x=-20, y=16 * math.sin(way))
        self.leg("L", (-0.22 * math.cos(way), 0.24 + 0.1 * math.sin(way)), -20, wide=0.14)
        self.leg("R", (0.22 * math.cos(way), 0.24 - 0.1 * math.sin(way)), -20, wide=0.14)
        for s, k in SIDES.items():
            self.arm(s, heading(-80 * k, 0.9 + 0.8 * math.sin(way * 2 + k)), heading(-50 * k, 1.4 + 0.9 * math.cos(way * 2 + k)))
        self.rattle(0.08, way)
        self.cloth(120)


start()
rig = skeleton(BUILD, EXTRAS)
for part in (legs, torso, sash, arms, helm, sword):
    part()
moves = Moves(rig, BUILD)
rig.clip("idle", 100, moves.idle, loops=True, every=4)
rig.clip("run", GAIT.frames, moves.run, loops=True)
rig.clip("attack", LENGTH, moves.attack)
rig.clip("hurt", 14, moves.hurt)
rig.clip("fall", 30, moves.fall, loops=True)
finish("hollow_armour", rig)
