"""Four goblins: a raider with a cleaver, a mad one with a powder keg, one grown over with ice and
one in a shell of cooling lava."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from acting import *  # noqa: E402,F403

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

EDGE = heading(-90)
AT_REST = Stance(
    pelvis=(0, 0, -0.055), hips=(0, 0, -8), spine=(17, 0, 3), chest=(13, 0, 5), head=(-28, 0, 0),
    left=(-0.10, 0, 0, 0.055), right=(0.10, 0, 0, 0.065),
    right_arm=limb(heading(60, -1.0), heading(20, -0.1), heading(20, 0.9), EDGE),
    left_arm=limb(heading(-60, -1.1), heading(-8, -0.1), heading(0, -0.2)),
)


class Raider(Actor):
    """Never still: it ducks, hops into its blows, and is thrown about by its own cleaver."""

    GAIT = Gait(speed=4.0, frames=22, stance=0.27, front=-0.16)
    WINDUP, LENGTH = 24, 46
    HOME = AT_REST
    # It comes out of a run: low, with a foot still in the air.
    ARRIVE = replace(
        AT_REST, pelvis=(0, 0.02, -0.09), hips=(4, 0, -4), spine=(24, 0, 2), chest=(18, 0, 4), head=(-40, 0, 0),
        left=(-0.12, 0.05, -8, 0.05), right=(0.13, 0, 6, 0.06),
        right_arm=limb(heading(50, -0.9), heading(5, -0.3), heading(-5, 0.6), EDGE),
        left_arm=limb(heading(-50, -0.9), heading(10, 0.1), heading(20, 0.2)),
    )
    DUCK = replace(
        ARRIVE, pelvis=(0.03, -0.02, -0.15), hips=(6, 0, 6), spine=(30, 0, 8), chest=(20, 0, 8), head=(-46, 0, -12),
        left=(-0.17, 0, 0, 0.06),
        right_arm=limb(heading(40, -1.0), heading(-15, -0.4), heading(-30, 0.2), EDGE),
    )
    COCKED = Stance(
        pelvis=(-0.05, 0.13, 0.0), hips=(-6, 0, -28), spine=(-12, 0, -18), chest=(-12, 0, -24), head=(2, 0, 58),
        left=(-0.17, 0.13, -16, 0.07), right=(0.20, 0, 0, 0.10),
        right_arm=limb(heading(75, 1.0), heading(95, 1.9), heading(150, 0.9), EDGE),
        left_arm=limb(heading(-35, 0.0), heading(-8, 0.25), heading(0, 0.5)),
    )
    COILED = replace(
        COCKED, pelvis=(-0.05, 0.17, -0.03), hips=(-7, 0, -32), spine=(-15, 0, -20), chest=(-15, 0, -28), head=(4, 0, 66),
        left=(-0.18, 0.17, -20, 0.07),
        right_arm=limb(heading(85, 1.1), heading(110, 1.8), heading(168, 0.35), EDGE),
    )
    LANDED = Stance(
        pelvis=(0.03, -0.22, -0.15), hips=(12, 0, 8), spine=(28, 0, 8), chest=(24, 0, 12), head=(-42, 0, -16),
        left=(-0.36, 0, 0, 0.06), right=(0.20, 0.03, 34, 0.09),
        right_arm=limb(heading(14, -0.15), heading(0, -0.25), heading(-2, -0.25), EDGE),
        left_arm=limb(heading(-105, -0.4), heading(-140, 0.1), heading(-150, 0.5)),
    )
    THROUGH = replace(
        LANDED, pelvis=(0.05, -0.23, -0.19), hips=(14, 0, 20), spine=(32, 0, 16), chest=(26, 0, 22), head=(-44, 0, -34),
        right=(0.16, 0.06, 40, 0.08),
        right_arm=limb(heading(-12, -0.55), heading(-28, -0.55), heading(-42, -0.35), EDGE),
        left_arm=limb(heading(-120, 0.0), heading(-150, 0.5), heading(-155, 0.9)),
    )
    DRAGGED = replace(
        THROUGH, pelvis=(0.04, -0.17, -0.16), spine=(27, 0, 15), chest=(22, 0, 20), head=(-38, 0, -30), right=(0.05, 0.05, 20, 0.08),
        right_arm=limb(heading(-5, -0.8), heading(-30, -0.45), heading(-50, 0.0), EDGE),
        left_arm=limb(heading(-95, -0.5), heading(-90, 0.0), heading(-80, 0.2)),
    )
    STRUCK = Stance(
        pelvis=(0, 0.08, -0.05), spine=(-20, -4, 8), chest=(-20, -5, 26), head=(26, 10, 14),
        right_arm=limb(heading(80, -0.1), heading(60, 0.5), heading(40, 1.6), EDGE),
        left_arm=limb(heading(-75, 0.3), heading(-45, 0.9), heading(-20, 1.2)),
    )
    BENT = replace(
        AT_REST, spine=(27, 0, -3), chest=(20, 0, -4), head=(-20, -4, -8),
        right_arm=limb(heading(50, -1.2), heading(5, -0.4), heading(0, 0.4), EDGE),
        left_arm=limb(heading(-45, -1.2), heading(15, -0.3), heading(30, -0.2)),
    )
    # When each stance is reached. The blow lands when the warning ends.
    TIMES = (0, 5, 15, 20, 24, 27, 34, 46)

    def idle(self, p):
        """Weight from foot to foot, the cleaver weighed in the hand, and a quick look to each side."""
        rig, home = self.rig, self.HOME
        breath, lean = wave(p, 0.0, 3), wave(p)
        look = glance(p, 0.16, 0.36) - glance(p, 0.62, 0.78)
        toss = glance(p, 0.40, 0.44, 0.04)
        self.show(replace(
            home,
            pelvis=(0.03 * lean, 0.0, -0.06 + 0.012 * breath - 0.02 * abs(lean)),
            hips=(0, 3 * lean, -8 + 5 * lean),
            spine=(17 + 1.5 * breath, -3 * lean, 3 - 3 * lean),
            chest=(13 + 2.5 * wave(p, 0.08, 3), -2 * lean, 5 + 7 * look),
            head=(-28 - 4 * abs(look) + 2 * wave(p, 0.2, 3), 9 * look - 3 * lean, -34 * look),
            right_arm=limb(
                heading(60, -1.0 + 0.2 * toss), heading(20 + 6 * lean, -0.1 + 0.08 * wave(p, 0.1, 3) + 0.4 * toss),
                heading(20 + 12 * lean, 0.9 + 0.2 * wave(p, 0.15, 3) + 1.4 * toss), EDGE,
            ),
            left_arm=limb(heading(-60, -1.1), heading(-8 - 8 * look, -0.1 + 0.07 * wave(p, 0.12, 3)), heading(8 * look, -0.2 + 0.35 * wave(p, 0.2, 3))),
        ))

    def run(self, p):
        """A scamper: bent double, thrown from foot to foot, the cleaver bouncing after it."""
        rig, swing = self.rig, math.cos(2 * PI * (p - 0.02))
        bob, late, sway = math.sin(4 * PI * p - 0.75 * PI), math.sin(4 * PI * p - 1.25 * PI), math.sin(2 * PI * p + 0.3)
        rig.moved["pelvis"] = (0.028 * sway, 0, -0.07 + 0.042 * bob)
        rig.turn("pelvis", x=9, y=5 * sway, z=-15 * swing)
        self.step(p, self.GAIT)
        rig.turn("spine", x=23 - 3 * bob, y=-4 * sway, z=12 * swing)
        rig.turn("chest", x=17 - 4 * late, y=-4 * sway, z=14 * swing)
        rig.turn("head", x=-43 + 7 * late, y=5 * sway, z=-11 * swing)
        after = math.cos(2 * PI * (p - 0.10))
        self.arm("R", heading(70, -0.35 + 0.15 * late) + Vector((0, -0.35 * swing, 0)), heading(40 - 12 * after, 0.7), heading(22 - 16 * after, 1.3 + 0.5 * late), EDGE)
        self.arm("L", heading(-55, -0.6) + Vector((0, 0.95 * swing, 0)), heading(-5 - 14 * swing, 0.15 - 0.75 * after), heading(10, 0.1 - 0.9 * after))

    def attack(self, p):
        stances = (self.ARRIVE, self.DUCK, self.COCKED, self.COILED, self.LANDED, self.THROUGH, self.DRAGGED, self.HOME)
        self.act(list(zip(self.TIMES, stances)), p * self.LENGTH)

    def hurt(self, p):
        self.recoil(self.HOME, self.STRUCK, self.BENT, HURT)(p)


class FrostRaider(Raider):
    """Its cold sits in its bones: hunched, shivering, and it hacks straight down as if splitting ice."""

    HOME = replace(AT_REST, spine=(20, 0, 2), chest=(17, 0, 3), head=(-34, 0, 0), left_arm=limb(heading(-35, -1.1), heading(50, -0.2), heading(70, 0.1)))
    BENT = replace(Raider.BENT, spine=(30, 0, -3), chest=(23, 0, -4))
    COCKED = replace(
        Raider.COCKED, hips=(-6, 0, -12), spine=(-15, 0, -8), chest=(-16, 0, -10), head=(6, 0, 26),
        right_arm=limb(heading(55, 1.6), heading(40, 2.8), heading(170, 1.4), EDGE),
        left_arm=limb(heading(-70, 0.7), heading(-60, 1.3), heading(-40, 1.6)),
    )
    COILED = replace(
        COCKED, pelvis=(-0.02, 0.17, 0.02), hips=(-8, 0, -14), spine=(-19, 0, -8), chest=(-20, 0, -12), head=(10, 0, 30), left=(-0.18, 0.17, -20, 0.07),
        right_arm=limb(heading(55, 1.9), heading(80, 3.0), heading(178, 0.5), EDGE),
    )
    LANDED = replace(Raider.LANDED, hips=(14, 0, 0), spine=(32, 0, 2), chest=(28, 0, 4), head=(-48, 0, -4))
    THROUGH = replace(
        Raider.THROUGH, hips=(16, 0, 4), spine=(36, 0, 4), chest=(30, 0, 6), head=(-52, 0, -8),
        right_arm=limb(heading(10, -0.9), heading(0, -0.8), heading(-4, -0.5), EDGE),
    )
    DRAGGED = replace(THROUGH, pelvis=(0.03, -0.17, -0.16), spine=(30, 0, 4), chest=(26, 0, 6), head=(-44, 0, -8), right=(0.05, 0.05, 20, 0.08))

    def idle(self, p):
        super().idle(p)
        cold = glance(p, 0.44, 0.58) + 0.25
        shiver = math.sin(2 * PI * 26 * p) * cold
        self.rig.turned["chest"] = self.rig.turned["chest"] @ Quaternion((0, 0, 1), math.radians(2.6 * shiver))
        self.rig.turned["head"] = self.rig.turned["head"] @ Quaternion((0, 1, 0), math.radians(3.0 * shiver))
        # The free arm lies across its chest for warmth.
        self.arm("L", heading(-32, -1.1), heading(52, -0.15 + 0.03 * shiver), heading(75, 0.1))


class EmberRaider(Raider):
    """It cannot stand still over its own heat, and mows its torch around the whole front."""

    COCKED = replace(
        Raider.COCKED, pelvis=(-0.07, 0.10, -0.08), hips=(2, 0, -36), spine=(4, 0, -24), chest=(4, 0, -30), head=(-14, 0, 78),
        left=(-0.20, 0.10, -14, 0.09), right=(0.20, 0, 0, 0.14),
        right_arm=limb(heading(115, -0.05), heading(130, 0.1), heading(160, 0.5), Vector((0, 0, 1))),
        left_arm=limb(heading(-10, 0.0), heading(20, 0.3), heading(30, 0.6)),
    )
    COILED = replace(
        COCKED, pelvis=(-0.09, 0.13, -0.11), hips=(2, 0, -42), spine=(5, 0, -26), chest=(5, 0, -36), head=(-16, 0, 90), left=(-0.22, 0.14, -18, 0.09),
        right_arm=limb(heading(125, 0.05), heading(145, 0.2), heading(185, 0.35), Vector((0, 0, 1))),
    )
    LANDED = replace(
        Raider.LANDED, pelvis=(0.04, -0.17, -0.14), hips=(8, 0, 14), spine=(18, 0, 14), chest=(14, 0, 18), head=(-30, 0, -34),
        right_arm=limb(heading(12, -0.10), heading(4, 0.0), heading(14, 0.08), Vector((0, 0, 1))),
        left_arm=limb(heading(-100, -0.1), heading(-130, 0.2), heading(-150, 0.5)),
    )
    THROUGH = replace(
        LANDED, pelvis=(0.07, -0.15, -0.14), hips=(6, -4, 40), spine=(14, 0, 24), chest=(12, 0, 32), head=(-24, 0, -72), right=(0.06, 0.07, 30, 0.10),
        right_arm=limb(heading(-38, 0.05), heading(-70, 0.15), heading(-95, 0.35), Vector((0, 0, 1))),
        left_arm=limb(heading(-140, -0.1), heading(-175, 0.2), heading(-190, 0.4)),
    )
    DRAGGED = replace(
        THROUGH, pelvis=(0.06, -0.10, -0.12), hips=(4, -3, 34), chest=(12, 0, 28), head=(-24, 0, -60), right=(-0.04, 0.05, 10, 0.10),
        right_arm=limb(heading(-42, -0.2), heading(-85, 0.3), heading(-120, 0.7), Vector((0, 0, 1))),
    )

    def idle(self, p):
        super().idle(p)
        hop = abs(math.sin(2 * PI * 4 * p)) * glance(p, 0.52, 0.92, 0.05)
        x, y, z = self.rig.moved["pelvis"]
        self.rig.moved["pelvis"] = (x, y, z + 0.035 * hop)
        lean = wave(p)
        self.plant("L", -0.10, 0.05 * max(0.0, wave(p, 0, 4)) * glance(p, 0.52, 0.92, 0.05), 0, 0.055)
        self.plant("R", 0.10, 0.05 * max(0.0, -wave(p, 0, 4)) * glance(p, 0.52, 0.92, 0.05), 0, 0.065 + 0.01 * lean)


class PowderGoblin(Raider):
    """Wound up from the start, with far too much on its back."""

    GAIT = Gait(speed=3.6, frames=20, stance=0.28, front=-0.14)
    LENGTH = 60
    HOME = replace(
        AT_REST, right_arm=limb(heading(70, -0.9), heading(-10, 0.6), heading(-20, 0.9)), left_arm=limb(heading(-70, -0.9), heading(10, 0.6), heading(20, 0.9)),
    )
    STRUCK = replace(Raider.STRUCK, right_arm=limb(heading(80, 0.6), heading(50, 1.6), heading(20, 1.8)), left_arm=limb(heading(-80, 0.6), heading(-50, 1.6), heading(-20, 1.8)))
    BENT = replace(Raider.BENT, right_arm=limb(heading(50, -1.1), heading(-20, 0.2), heading(-30, 0.4)), left_arm=limb(heading(-50, -1.1), heading(20, 0.2), heading(30, 0.4)))

    def idle(self, p):
        """It rubs its hands and keeps looking over its shoulder at what it carries."""
        super().idle(p)
        rub = wave(p, 0, 6) * (1 - glance(p, 0.60, 0.80))
        for s, k in SIDES.items():
            self.arm(s, heading(-k * 70, -0.9 + 0.1 * wave(p, 0, 3)), heading(k * (10 + 5 * rub), 0.6 + 0.12 * k * rub), heading(k * 22, 0.9 + 0.3 * k * rub))

    def run(self, p):
        """Arms in the air. The powder pulls it over at every step."""
        super().run(p)
        rig, sway = self.rig, math.sin(2 * PI * p + 0.3)
        rig.turn("spine", x=25, y=-9 * sway, z=6 * math.cos(2 * PI * p))
        rig.turn("chest", x=15, y=-7 * math.sin(2 * PI * p - 0.4))
        for s, k in SIDES.items():
            flap = math.sin(4 * PI * p - 0.6 + 0.5 * k)
            whip = math.sin(4 * PI * p - 1.6 + 0.5 * k)
            self.arm(s, heading(-k * (80 - 14 * sway), 0.9 + 0.35 * flap), heading(-k * (50 + 24 * whip), 1.6 + 0.3 * flap), heading(-k * (30 + 60 * whip), 1.5))

    def attack(self, p):
        """The fuse burns down: a leap of fright, a dance on burning soles, and at last it swells."""
        rig, t = self.rig, p * self.LENGTH
        fright = flow([(0, (0.0,)), (4, (-0.5,)), (9, (1.0,)), (15, (0.0,))], t)[0]
        swell = ease((t - 48) / 11)
        panic = ease((t - 12) / 8) * (1 - swell)
        # The dance gets faster until the very end.
        beat = 2 * PI * (max(0.0, t - 12) / 17 + (max(0.0, t - 12) / 34) ** 2)
        hop, side_ = abs(math.sin(beat)), math.sin(beat)
        shake = math.sin(t * 2 * PI / 5) * (2 + 8 * p) * (1 - 0.5 * swell)
        rig.moved["pelvis"] = (0.05 * side_ * panic, 0.03 * swell, -0.07 + 0.13 * max(0.0, fright) + 0.10 * min(0.0, fright) - 0.05 * panic + 0.04 * hop * panic + 0.055 * swell)
        rig.turn("pelvis", x=4 - 8 * swell, y=7 * side_ * panic, z=9 * side_ * panic + 0.3 * shake)
        up = 0.10 * max(0.0, fright)
        self.plant("L", -0.06, up + 0.19 * max(0.0, side_) ** 0.7 * panic, 24 * swell + 14 * max(0.0, fright), 0.06 + 0.05 * swell)
        self.plant("R", 0.06, up + 0.19 * max(0.0, -side_) ** 0.7 * panic, 24 * swell + 14 * max(0.0, fright), 0.06 + 0.05 * swell)
        rig.turn("spine", x=17 - 14 * fright + 10 * panic - 24 * swell, y=-9 * side_ * panic + 0.4 * shake)
        rig.turn("chest", x=13 - 12 * fright + 8 * panic - 26 * swell, y=-5 * side_ * panic, z=0.5 * shake)
        rig.turn("head", x=-30 + 14 * fright - 6 * panic + 6 * swell, y=shake, z=30 * math.sin(beat * 0.5) * panic)
        for s, k in SIDES.items():
            clutch = limb(heading(-k * 60, 0.35 + 0.15 * k * side_), heading(k * 25, 1.7), heading(k * 60, 0.9))
            thrown = limb(heading(-k * 82, 0.9), heading(-k * 70, 1.7), heading(-k * 50, 1.6 + 0.05 * shake))
            burst = limb(heading(-k * 98, 0.35), heading(-k * 100, 0.5), heading(-k * 90, 1.0))
            now = Vector(self.HOME.right_arm).lerp(Vector(thrown), max(0.0, ease((t + 2) / 8))).lerp(Vector(clutch), panic if t < 48 else 1.0).lerp(Vector(burst), swell)
            self.limb(s, now)


HURT = 20


def build(name, gear, moves, ear_angle, skin="goblin"):
    start()
    rig = skeleton(BUILD)
    body(skin)
    head(ear_angle, skin)
    gear()
    poses = moves(rig, BUILD)
    rig.clip("idle", 200, poses.idle, loops=True, every=2)
    rig.clip("run", moves.GAIT.frames, poses.run, loops=True)
    rig.clip("attack", moves.LENGTH, poses.attack)
    rig.clip("hurt", HURT, poses.hurt)
    finish(name, rig)


build("goblin", raider_gear, Raider, 0.0)
build("powder_goblin", powder_gear, PowderGoblin, -0.1)
build("frostling", frost_gear, FrostRaider, 0.0, "goblin_frost")
build("emberling", ember_gear, EmberRaider, -0.05, "goblin_ash")
