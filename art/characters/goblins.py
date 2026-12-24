"""Four goblins: a raider with a cleaver, a mad one with a powder keg, one grown over with ice and
one in a shell of cooling lava."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from biped import *  # noqa: E402,F403

HIP, KNEE, ANKLE = (0.11, 0.0, 0.50), (0.14, -0.03, 0.30), (0.15, 0.0, 0.085)
SHOULDER, ELBOW, WRIST = (0.22, 0.0, 0.83), (0.31, 0.02, 0.67), (0.35, -0.05, 0.52)
BUILD = Build(HIP, KNEE, ANKLE, 0.18, SHOULDER, ELBOW, WRIST, waist=0.56, chest=0.70, neck=0.90, crown=1.15)


# --- shape -------------------------------------------------------------------------------------


def body(skin="goblin"):
    for s, k in SIDES.items():
        on(f"thigh.{s}")
        tube(skin, side(HIP, k), side(KNEE, k), 0.092, 0.066, 8)
        on(f"shin.{s}")
        tube(skin, side(KNEE, k), side(ANKLE, k), 0.064, 0.05, 8)
        for i in range(2):
            ring("rag", (0.148 * k, 0, 0.12 + 0.05 * i), 0.055, 0.02, (0.2 - 0.3 * i, 0, 0), n=8, sides=4)
        on(f"foot.{s}")
        ball(skin, (0.15 * k, -0.05, 0.045), (0.068, 0.12, 0.046), n=8)
        on(f"toe.{s}")
        for i in (-1, 0, 1):
            lathe("bone", [(0.016, 0), (0.0005, 0.05)], (0.15 * k + 0.036 * i, -0.15, 0.035), (PI / 2, 0, 0), n=4)
        on(f"upper_arm.{s}")
        tube(skin, side(SHOULDER, k), side(ELBOW, k), 0.07, 0.056, 8)
        on(f"fore_arm.{s}")
        tube(skin, side(ELBOW, k), side(WRIST, k), 0.056, 0.048, 8)
        way = Vector(side(WRIST, k)) - Vector(side(ELBOW, k))
        lathe("leather", [(0.066, 0.05), (0.06, 0.1), (0.07, 0.155)], side(ELBOW, k), way.to_track_quat("Z", "Y").to_euler(), n=8)
        on(f"hand.{s}")
        ball(skin, (0.35 * k, -0.09, 0.52), (0.056, 0.07, 0.06), n=8)
        for i in (-1, 0, 1):
            lathe("bone", [(0.013, 0), (0.0005, 0.055)], (0.35 * k + 0.034 * i, -0.14, 0.51), (PI / 2 + 0.3, 0, 0), n=4)
    on("hips")
    lathe(skin, [(0.15, 0.46), (0.18, 0.56), (0.17, 0.62)], scale=(1, 0.85, 1), n=10)
    for i in range(7):
        a = 2 * PI * i / 7 + 0.2
        plate("leather" if i % 2 else "dark_leather", [(-0.075, 0), (0.075, 0), (0.06, -0.13), (0, -0.19), (-0.06, -0.13)], 0.018, (0.175 * math.cos(a), 0.15 * math.sin(a), 0.575), (0.12, 0, a + PI / 2), 0)
    on("spine")
    lathe("leather", [(0.19, 0.55), (0.2, 0.66), (0.21, 0.72)], scale=(1, 0.86, 1), n=12)
    lathe("dark_leather", [(0.2, -0.028), (0.212, 0), (0.2, 0.028)], (0, 0, 0.575), scale=(1, 0.88, 1), n=12)
    on("chest")
    lathe("leather", [(0.205, 0.68), (0.218, 0.79), (0.18, 0.87), (0.1, 0.9)], scale=(1, 0.86, 1), n=12)
    tube(skin, (0, 0, 0.86), (0, -0.03, 0.97), 0.085, 0.08, 8)


def head(ear_angle=0.0, skin="goblin"):
    on("head")
    ball(skin, (0, -0.05, 1.06), (0.205, 0.19, 0.165), n=14)
    ball(skin, (0, -0.15, 0.99), (0.14, 0.12, 0.08), n=10)
    lathe("goblin_pale" if skin == "goblin" else skin, [(0.0005, 0), (0.032, 0.05), (0.045, 0.13)], (0, -0.39, 1.015), (-PI / 2 + 0.25, 0, 0), n=8)
    box("black", (0, -0.252, 0.967), (0.17, 0.03, 0.02), bevel=0)
    for k in (-1, 1):
        def ear(u, v, k=k):
            wide = 0.092 * math.sin(PI * min(1, 0.18 + v * 0.82)) * (1 - v * 0.25)
            return k * (0.17 + 0.34 * v), 0.0 + 0.13 * v + 0.045 * math.cos((u - 0.5) * PI), 1.09 + (0.08 + ear_angle) * v + (u - 0.5) * 2 * wide

        sheet(skin, ear, 4, 6, 0.02)
        ball("black", (k * 0.08, -0.213, 1.09), (0.054, 0.03, 0.046), n=8)
        ball("eye_yellow", (k * 0.08, -0.226, 1.086), (0.04, 0.028, 0.034), n=8)
        ball("black", (k * 0.073, -0.251, 1.084), (0.011, 0.008, 0.024), n=6)
        box(skin, (k * 0.085, -0.236, 1.135), (0.12, 0.065, 0.038), (0, -k * 0.42, 0), 0.01)
        lathe("bone", [(0.018, 0), (0.0005, 0.07)], (k * 0.066, -0.25, 0.965), (0.15, k * 0.15, 0), n=5)
    ring("gold", (0.43, 0.09, 1.05), 0.03, 0.008, (0, PI / 2, 0.3), n=8, sides=4)


def raider_gear():
    on("head")
    # A dented, pointed helmet: tall enough never to look like a hat.
    lathe("rust", [(0.225, 1.13), (0.215, 1.17), (0.19, 1.24), (0.12, 1.32), (0.04, 1.385), (0.0005, 1.43)], (0, -0.045, 0), (0, 0, 0), n=12, sharp=30)
    ring("dark_steel", (0, -0.045, 1.14), 0.215, 0.018, n=12, sides=4)
    box("dark_steel", (0, -0.268, 1.12), (0.035, 0.02, 0.12), bevel=0.006)
    on("upper_arm.R")
    for i, r in enumerate((0.125, 0.108)):
        lathe("rust", [(r, -0.035), (r * 0.95, 0), (r * 0.7, 0.055), (0.0005, 0.075)], (-0.225 - 0.028 * i, 0, 0.865 - 0.045 * i), (0, -0.5 - 0.15 * i, 0), n=9)
    lathe("bone", [(0.024, 0), (0.0005, 0.12)], (-0.25, 0, 0.925), (0, -0.45, 0), n=6)
    on("spine")
    ball("bone", (0, -0.19, 0.575), (0.042, 0.026, 0.046), n=8)
    on("hand.R")
    # The cleaver points ahead from the fist; its edge looks away from the body.
    tube("dark_leather", (-0.35, 0.03, 0.52), (-0.35, -0.2, 0.52), 0.024, 0.024, 6)
    plate("rust", [(0.045, 0.1), (-0.045, 0.1), (-0.12, 0.2), (-0.15, 0.48), (-0.09, 0.54), (-0.065, 0.47), (0.045, 0.51)], 0.034, (-0.35, -0.08, 0.52), (PI / 2, 0, 0), 0)
    plate("steel", [(-0.095, 0.17), (-0.13, 0.21), (-0.168, 0.47), (-0.112, 0.55), (-0.13, 0.46)], 0.018, (-0.35, -0.08, 0.52), (PI / 2, 0, 0), 0)


def powder_gear():
    on("head")
    lathe("dark_leather", [(0.212, 1.1), (0.2, 1.17), (0.14, 1.23), (0.0005, 1.255)], (0, -0.045, 0), n=12)
    for k in (-1, 1):
        lathe("gold", [(0.056, 0), (0.05, 0.035)], (k * 0.075, -0.2, 1.185), (PI / 2 + 0.35, 0, 0), n=8)
        lathe("black", [(0.042, 0), (0.0005, 0.04)], (k * 0.075, -0.202, 1.185), (PI / 2 + 0.35, 0, 0), n=8)
    ring("leather", (0, -0.045, 1.175), 0.2, 0.014, (0.15, 0, 0), n=12, sides=4)
    on("chest")
    lean = (-0.16, 0, 0)
    at = (0, 0.33, 0.46)
    lathe("wood", [(0.19, 0), (0.235, 0.15), (0.25, 0.31), (0.235, 0.47), (0.19, 0.62)], at, lean, n=12, sharp=20)
    for z, r in ((0.09, 0.225), (0.24, 0.252), (0.38, 0.252), (0.53, 0.225)):
        ring("dark_steel", (0, 0.33 + z * 0.16, 0.46 + z * 0.987), r - 0.004, 0.018, lean, n=12, sides=4)
    for k in (-1, 1):
        tube("dark_leather", (k * 0.13, -0.17, 0.62), (k * 0.15, -0.06, 0.88), 0.022, 0.022, 4)
        tube("dark_leather", (k * 0.15, -0.06, 0.88), (k * 0.14, 0.2, 0.86), 0.022, 0.022, 4)
    # Its fuse always glows: this one is dangerous even dead tired.
    tube("rag", (0, 0.43, 1.07), (0.03, 0.42, 1.2), 0.016, 0.014, 5)
    tube("rag", (0.03, 0.42, 1.2), (0.09, 0.38, 1.27), 0.014, 0.012, 5)
    ball("ember", (0.1, 0.37, 1.29), 0.045, n=8)


def shard(colour, at, radius, tall, way):
    """A crystal growing from a point in some direction."""
    turn = Vector(way).to_track_quat("Z", "Y").to_euler()
    lathe(colour, [(radius * 0.8, -tall * 0.1), (radius, tall * 0.35), (radius * 0.6, tall * 0.7), (0.0005, tall)], at, turn, n=6, sharp=5)


def frost_gear():
    """Ice has burst out of its back and shoulders, and hangs from its fist as a club."""
    on("head")
    for x, tall, r in ((0, 0.4, 0.075), (-0.1, 0.3, 0.06), (0.1, 0.3, 0.06), (-0.175, 0.2, 0.045), (0.175, 0.2, 0.045)):
        shard("ice" if x == 0 else "ice_pale", (x, -0.03, 1.15), r, tall, (x * 2.2, 0.25, 1))
    ring("ice", (0, -0.045, 1.14), 0.205, 0.024, n=12, sides=4)
    on("chest")
    for x, z, tall, r in ((0, 0.86, 0.46, 0.085), (-0.12, 0.8, 0.38, 0.07), (0.12, 0.8, 0.38, 0.07), (0, 0.72, 0.34, 0.07), (-0.1, 0.66, 0.24, 0.05), (0.1, 0.66, 0.24, 0.05)):
        shard("ice" if x == 0 else "ice_pale", (x, 0.13, z), r, tall, (x * 3, 1, 0.75))
    for s, k in SIDES.items():
        on(f"upper_arm.{s}")
        for out, tall in ((0.6, 0.24), (1.6, 0.18), (0.0, 0.17)):
            shard("ice_pale" if out else "ice", (0.23 * k, 0.02 * out, 0.86), 0.05, tall, (k * out, 0.25, 1))
        on(f"fore_arm.{s}")
        shard("ice", (0.33 * k, 0.0, 0.6), 0.035, 0.15, (k, 0.4, 0.3))
    on("hand.R")
    tube("ice_pale", (-0.35, 0.05, 0.52), (-0.35, -0.2, 0.52), 0.026, 0.032, 6)
    shard("ice", (-0.35, -0.16, 0.52), 0.075, 0.46, (0, -1, 0))
    for x, z in ((-1, 0.3), (1, 0.3), (0, 1), (0.2, -1)):
        shard("ice_pale", (-0.35, -0.28, 0.52), 0.034, 0.17, (x, -0.7, z))


def ember_gear():
    """Plates of black rock over glowing flesh. The light shows through every gap."""
    on("spine")
    lathe("ember", [(0.2, 0.56), (0.212, 0.66), (0.216, 0.73)], scale=(1, 0.87, 1), n=12)
    on("chest")
    lathe("ember", [(0.214, 0.68), (0.226, 0.79), (0.186, 0.87)], scale=(1, 0.87, 1), n=12)
    for row, (z, r, n, tall) in enumerate(((0.62, 0.222, 7, 0.1), (0.735, 0.236, 7, 0.1), (0.84, 0.212, 6, 0.08))):
        on("spine" if row == 0 else "chest")
        for i in range(n):
            a = 2 * PI * (i + 0.5 * (row % 2)) / n - PI / 2
            wide = r * 2 * PI / n * 0.86
            box("basalt" if (i + row) % 3 else "basalt_pale", (r * math.cos(a), r * 0.87 * math.sin(a), z), (wide, 0.055, tall), (0.12, 0, a + PI / 2), 0)
    for s, k in SIDES.items():
        on(f"upper_arm.{s}")
        ball("ember", (0.235 * k, 0, 0.855), 0.098, n=8)
        lathe("basalt", [(0.14, -0.05), (0.13, 0.03), (0.07, 0.09), (0.0005, 0.11)], (0.25 * k, 0, 0.87), (0, k * 0.55, 0), n=7, sharp=5)
        shard("basalt_pale", (0.29 * k, 0, 0.93), 0.036, 0.16, (k, 0, 1.1))
        on(f"fore_arm.{s}")
        way = Vector(side(WRIST, k)) - Vector(side(ELBOW, k))
        turn = way.to_track_quat("Z", "Y").to_euler()
        ring("ember", Vector(side(ELBOW, k)) + way * 0.35, 0.068, 0.014, turn, n=8, sides=4)
        lathe("basalt", [(0.082, 0.07), (0.076, 0.12), (0.088, 0.17)], side(ELBOW, k), turn, n=7, sharp=5)
        on(f"shin.{s}")
        lathe("basalt", [(0.085, 0.12), (0.09, 0.2), (0.075, 0.27)], (0.148 * k, -0.012, 0), n=7, sharp=5)
        ring("ember", (0.148 * k, -0.012, 0.195), 0.09, 0.01, n=8, sides=4)
    on("head")
    lathe("ember", [(0.212, 1.12), (0.2, 1.19), (0.13, 1.25)], (0, -0.045, 0), n=10)
    for i in range(6):
        a = 2 * PI * i / 6
        box("basalt" if i % 2 else "basalt_pale", (0.19 * math.cos(a), -0.045 + 0.18 * math.sin(a), 1.2), (0.17, 0.05, 0.13), (0.42, 0, a + PI / 2), 0.016)
    box("basalt", (0, -0.045, 1.275), (0.2, 0.2, 0.05), (0, 0, 0.4), 0.02)
    for k in (-1, 1):
        # Two broad horns: nothing pointed upwards, unlike the crystals of its cold cousin.
        tube("basalt_pale", (0.17 * k, -0.04, 1.2), (0.32 * k, -0.07, 1.25), 0.06, 0.045, 7)
        tube("basalt_pale", (0.32 * k, -0.07, 1.25), (0.38 * k, -0.15, 1.37), 0.045, 0.006, 7)
    on("hand.R")
    tube("dark_steel", (-0.35, 0.05, 0.52), (-0.35, -0.36, 0.52), 0.022, 0.022, 6)
    ball("ember", (-0.35, -0.42, 0.52), 0.095, n=8)
    for i in range(6):
        a = 2 * PI * i / 6
        box("basalt", (-0.35 + 0.085 * math.cos(a), -0.42, 0.52 + 0.085 * math.sin(a)), (0.05, 0.19, 0.075), (0, -a, 0), 0)


# --- movement ----------------------------------------------------------------------------------


class Raider(Biped):
    GAIT = Gait(speed=4.0, frames=22, stance=0.27, front=-0.16)
    WINDUP, LENGTH = 24, 46

    def idle(self, p):
        rig, breath = self.rig, math.sin(2 * PI * p)
        rig.moved["pelvis"] = (0, 0, -0.045 + 0.01 * breath)
        self.stand(0.09, 0.14)
        rig.turn("spine", x=16)
        rig.turn("chest", x=12 + 2 * breath, z=6 * math.sin(2 * PI * p))
        rig.turn("head", x=-26, z=-8 * math.sin(2 * PI * p))
        self.arm("R", heading(60, -1.0), heading(20, -0.1), heading(20, 0.9 + 0.1 * breath), heading(-90))
        self.arm("L", heading(-60, -1.2), heading(-10, -0.2), heading(0, -0.4))

    def run(self, p):
        rig, swing = self.rig, math.cos(2 * PI * (p - 0.02))
        rig.moved["pelvis"] = (0, 0, -0.055 + 0.03 * math.sin(4 * PI * p - 0.75 * PI))
        rig.turn("pelvis", x=8, z=-10 * swing)
        self.run_legs(p, self.GAIT)
        rig.turn("spine", x=22, z=9 * swing)
        rig.turn("chest", x=16, z=10 * swing)
        rig.turn("head", x=-42, z=-9 * swing, y=6 * swing)
        self.arm("R", heading(75, -0.35), heading(35, 0.7), heading(15, 1.2 + 0.25 * swing), heading(-90))
        self.arm("L", heading(-50, -0.5) + Vector((0, 0.5 * swing, 0)), heading(-5, -0.1 - 0.4 * swing))

    def attack(self, p):
        rig, t = self.rig, p * self.LENGTH
        up = ease(t / (self.WINDUP - 5))
        hit = ease((t - self.WINDUP + 5) / 5)
        rest = ease((t - self.WINDUP - 8) / (self.LENGTH - self.WINDUP - 8))
        cocked, struck = up * (1 - hit), hit * (1 - rest)
        rig.moved["pelvis"] = (0, -0.12 * struck + 0.05 * cocked, -0.045 - 0.08 * struck + 0.03 * cocked)
        self.leg("L", (-0.09 - 0.12 * struck, BUILD.ankle[2]), wide=0.14)
        self.leg("R", (0.09 + 0.1 * struck, BUILD.ankle[2]), 20 * struck, wide=0.18)
        rig.turn("spine", x=16 - 30 * cocked + 24 * struck, z=-16 * cocked)
        rig.turn("chest", x=12 - 26 * cocked + 22 * struck, z=-20 * cocked + 14 * struck)
        rig.turn("head", x=-26 + 34 * cocked - 30 * struck, z=20 * cocked)
        home = (heading(60, -1.0), heading(20, -0.1), heading(20, 0.9))
        high = (heading(50, 1.6), heading(20, 2.2), heading(175, 0.7))
        low = (heading(12, -0.25), heading(0, -0.35), heading(0, -0.45))
        pose = [a.normalized() * (1 - cocked - struck) + b.normalized() * cocked + c.normalized() * struck for a, b, c in zip(home, high, low)]
        self.arm("R", *pose, flat=heading(-90))
        self.arm("L", heading(-80, -1.2 + 1.3 * cocked), heading(-40, -0.2 + 0.5 * cocked), heading(-20, 0.2 * cocked - 0.4))

    def hurt(self, p):
        self.idle(0)
        rig, hit = self.rig, math.sin(PI * min(1, p + 0.25))
        rig.turn("spine", x=16 - 34 * hit)
        rig.turn("chest", x=12 - 20 * hit, z=18 * hit)
        rig.turn("head", x=-26 + 40 * hit)
        self.arm("L", heading(-90, 0.4), heading(-70, 0.9))


class PowderGoblin(Raider):
    GAIT = Gait(speed=3.6, frames=20, stance=0.28, front=-0.14)
    LENGTH = 60

    def idle(self, p):
        super().idle(p)
        self.arm("R", heading(70, -0.9), heading(-10, 0.6), heading(-20, 0.9))
        self.arm("L", heading(-70, -0.9), heading(10, 0.6), heading(20, 0.9))

    def run(self, p):
        super().run(p)
        swing = math.sin(4 * PI * p)
        self.rig.turn("spine", x=26, y=5 * math.cos(2 * PI * p))
        for s, k in SIDES.items():
            # Runs with its arms thrown up.
            self.arm(s, heading(-k * 80, 0.9 + 0.2 * k * swing), heading(-k * 50, 1.6), heading(-k * 30, 1.5 + 0.5 * swing))

    def attack(self, p):
        """The fuse burns down: it holds its head and shakes ever harder."""
        rig, t = self.rig, p * self.LENGTH
        fear = ease(p * 3)
        shake = math.sin(t * 2 * PI / 5) * (3 + 9 * p)
        rig.moved["pelvis"] = (0.012 * math.sin(t * 2 * PI / 5) * p, 0, -0.045 - 0.13 * fear)
        self.stand(0.04, 0.16)
        rig.turn("spine", x=16 + 10 * fear, y=shake * 0.5)
        rig.turn("chest", x=12 + 6 * fear, z=shake * 0.6)
        rig.turn("head", x=-30 - 10 * fear, y=shake)
        for s, k in SIDES.items():
            self.arm(s, heading(-k * 60, 0.35), heading(k * 25, 1.7), heading(k * 60, 0.9))


def build(name, gear, moves, ear_angle, skin="goblin"):
    start()
    rig = skeleton(BUILD)
    body(skin)
    head(ear_angle, skin)
    gear()
    poses = moves(rig, BUILD)
    rig.clip("idle", 80, poses.idle, loops=True, every=4)
    rig.clip("run", moves.GAIT.frames, poses.run, loops=True)
    rig.clip("attack", moves.LENGTH, poses.attack)
    rig.clip("hurt", 14, poses.hurt)
    finish(name, rig)


build("goblin", raider_gear, Raider, 0.0)
build("powder_goblin", powder_gear, PowderGoblin, -0.1)
build("frostling", frost_gear, Raider, 0.0, "goblin_frost")
build("emberling", ember_gear, Raider, -0.05, "goblin_ash")
