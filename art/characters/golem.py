"""The boss: a giant of black stone around a heart of embers, still wearing its broken shackles."""
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from biped import *  # noqa: E402,F403

HIP, KNEE, ANKLE = (0.36, 0.0, 1.10), (0.42, -0.05, 0.64), (0.44, 0.0, 0.2)
SHOULDER, ELBOW, WRIST = (0.88, 0.0, 2.2), (1.14, 0.06, 1.6), (1.2, -0.12, 1.02)
BUILD = Build(HIP, KNEE, ANKLE, 0.5, SHOULDER, ELBOW, WRIST, waist=1.28, chest=1.62, neck=2.32, crown=2.95)
GAIT = Gait(speed=2.5, frames=58, stance=0.36, front=-0.43)
RUSH = Gait(speed=7.0, frames=26, stance=0.3, front=-0.45)
FIST, FIST_LENGTH = 48, 90
CHARGE, CHARGE_LENGTH = 60, 190
SLAM, SLAM_LENGTH = 54, 84
STUNNED, ROAR, DEATH = 90, 60, 100
FLOOR = ANKLE[2]

chance = random.Random(7)


def rock(colour, at, size, turn=(0, 0, 0), n=6, rough=0.16):
    """A split boulder: no two faces lie the same way."""
    profile = [(0.55, -0.92), (0.98, -0.42), (1.0, 0.3), (0.62, 0.9)]
    verts, faces = [], []
    for radius, height in profile:
        for i in range(n):
            a = 2 * PI * (i + 0.5 * (height > 0)) / n
            r = radius * (1 + chance.uniform(-rough, rough))
            verts.append((r * math.cos(a), r * math.sin(a), height + chance.uniform(-rough, rough) * 0.6))
    for j in range(3):
        for i in range(n):
            k = (i + 1) % n
            faces += [(j * n + i, j * n + k, (j + 1) * n + i), (j * n + k, (j + 1) * n + k, (j + 1) * n + i)]
    faces += [tuple(range(n)), tuple(3 * n + i for i in range(n))]
    size = size if hasattr(size, "__len__") else (size,) * 3
    return mesh(colour, verts, faces, at, turn, size, sharp=12)


def shard(colour, at, size, long, turn):
    lathe(colour, [(size * 0.8, 0), (size, long * 0.25), (0.0005, long)], at, turn, n=5, sharp=12)


def limb(begin, end, r1, r2, colour="basalt"):
    """Two boulders on a glowing bone, so light shows where they part."""
    begin, end = Vector(begin), Vector(end)
    way = end - begin
    turn = way.to_track_quat("Z", "Y").to_euler()
    tube("ember", begin, end, r1 * 0.72, r2 * 0.72, 7)
    rock(colour, begin + way * 0.24, (r1, r1, way.length * 0.31), turn)
    rock(colour, begin + way * 0.80, (r2, r2, way.length * 0.29), turn)


def body():
    for s, k in SIDES.items():
        on(f"thigh.{s}")
        limb(side(HIP, k), side(KNEE, k), 0.27, 0.23)
        on(f"shin.{s}")
        limb(side(KNEE, k), side(ANKLE, k), 0.23, 0.27)
        rock("basalt_pale", (KNEE[0] * k, -0.24, 0.66), (0.17, 0.1, 0.17))
        on(f"foot.{s}")
        rock("basalt", (ANKLE[0] * k, -0.1, 0.13), (0.29, 0.36, 0.13), n=7)
        on(f"toe.{s}")
        for i in (-1, 0, 1):
            rock("basalt_pale", (ANKLE[0] * k + i * 0.17, -0.45, 0.085), (0.09, 0.13, 0.08))
        on(f"upper_arm.{s}")
        limb(side(SHOULDER, k), side(ELBOW, k), 0.27, 0.22)
        rock("basalt_pale", (0.93 * k, 0.02, 2.34), (0.42, 0.40, 0.27), (0, k * 0.45, 0), n=8)
        for i, (x, y, long) in enumerate(((0.86, 0.12, 0.42), (1.05, -0.08, 0.34), (1.1, 0.2, 0.26))):
            shard("basalt", (x * k, y, 2.48 - i * 0.05), 0.1, long, (-0.2, k * (0.35 + 0.25 * i), 0))
        on(f"fore_arm.{s}")
        limb(side(ELBOW, k), side(WRIST, k), 0.25, 0.3)
        way = Vector(side(WRIST, k)) - Vector(side(ELBOW, k))
        turn = way.to_track_quat("Z", "Y").to_euler()
        lathe("dark_steel", [(0.33, 0.33), (0.36, 0.36), (0.36, 0.48), (0.33, 0.51)], side(ELBOW, k), turn, n=10)
        for i in range(4):
            ring("rust", (1.48 * k, -0.06 - 0.02 * i, 1.17 - 0.12 * i), 0.055, 0.02, (0, PI / 2 if i % 2 else 0, PI / 2 * (i % 2)), (1, 1, 1), n=8, sides=4)
        on(f"hand.{s}")
        x = WRIST[0] * k
        ball("ember", (x, -0.16, 0.88), (0.25, 0.25, 0.22), n=8)
        rock("basalt", (x, -0.08, 0.92), (0.31, 0.26, 0.24), n=7)
        for i in range(3):
            rock("basalt_pale", (x + (i - 1) * 0.19, -0.33, 0.86), (0.1, 0.13, 0.17))
        rock("basalt", (x - k * 0.27, -0.22, 0.94), (0.1, 0.14, 0.12))
    on("hips")
    ball("ember", (0, 0, 1.13), (0.36, 0.28, 0.2), n=9)
    for i in range(6):
        a = 2 * PI * i / 6 + 0.3
        rock("basalt" if i % 2 else "basalt_pale", (0.36 * math.cos(a), 0.27 * math.sin(a), 1.12), (0.2, 0.15, 0.2), (0, 0, a + PI / 2))
    on("spine")
    tube("ember", (0, 0, 1.2), (0, 0, 1.7), 0.33, 0.4, 9)
    for row, (z, r) in enumerate(((1.36, 0.36), (1.6, 0.44))):
        for i in range(6):
            a = 2 * PI * (i + 0.5 * row) / 6
            rock("basalt_pale" if (i + row) % 3 == 0 else "basalt", (r * math.cos(a), r * 0.78 * math.sin(a), z), (0.21, 0.13, 0.12), (0, 0, a + PI / 2))


def torso():
    on("chest")
    ball("ember", (0, 0, 2.02), (0.66, 0.42, 0.42), n=12)
    # Slabs over the embers. The gaps between them are the cracks.
    slabs = [
        (0.31, -0.34, 2.14, 0.29, 0.29, -0.15), (-0.31, -0.34, 2.14, 0.29, 0.29, 0.15),
        (0.27, -0.36, 1.78, 0.2, 0.14, -0.1), (-0.27, -0.36, 1.78, 0.2, 0.14, 0.1),
        (0.62, -0.18, 1.98, 0.2, 0.28, -0.9), (-0.62, -0.18, 1.98, 0.2, 0.28, 0.9),
        (0.62, 0.2, 2.0, 0.2, 0.3, 0.9), (-0.62, 0.2, 2.0, 0.2, 0.3, -0.9),
        (0.3, 0.38, 2.08, 0.3, 0.32, 0.15), (-0.3, 0.38, 2.08, 0.3, 0.32, -0.15), (0, 0.42, 1.76, 0.3, 0.13, 0),
    ]
    for i, (x, y, z, wide, high, turn) in enumerate(slabs):
        rock("basalt_pale" if i in (0, 1, 8, 9) else "basalt", (x, y, z), (wide, 0.13, high), (0, 0, turn), n=7, rough=0.12)
    for k in (-1, 1):
        rock("basalt", (0.45 * k, 0.02, 2.36), (0.32, 0.32, 0.13), (0, k * 0.2, 0), n=7)
    for i, (x, z, long) in enumerate(((0, 2.38, 0.5), (0.28, 2.3, 0.4), (-0.28, 2.3, 0.4), (0, 2.02, 0.32))):
        shard("basalt", (x, 0.42, z), 0.13, long, (-0.75, x * 0.8, 0))


def head():
    on("head")
    z = 2.52
    ball("black", (0, -0.2, z), (0.22, 0.21, 0.2), n=9)
    box("ember", (0, -0.39, z - 0.105), (0.27, 0.05, 0.06), bevel=0)
    rock("basalt_pale", (0, -0.16, z + 0.16), (0.27, 0.28, 0.17), n=7)
    rock("basalt", (0, -0.24, z - 0.2), (0.22, 0.22, 0.1), n=7)
    for k in (-1, 1):
        rock("basalt", (k * 0.21, -0.17, z - 0.02), (0.1, 0.2, 0.17))
        box("basalt_pale", (k * 0.11, -0.43, z + 0.12), (0.2, 0.1, 0.07), (0.15, k * 0.38, 0), 0.015)
        ball("ember", (k * 0.105, -0.4, z + 0.03), (0.075, 0.05, 0.042), (0, k * 0.3, 0), n=6)
        # Horns, broken on its left.
        bent = [(k * 0.22, -0.12, z + 0.2), (k * 0.42, -0.14, z + 0.3), (k * 0.5, -0.24, z + 0.5), (k * 0.45, -0.36, z + 0.68)]
        for (a, b, r1, r2) in list(zip(bent, bent[1:], (0.1, 0.08, 0.055), (0.08, 0.055, 0.006)))[: 3 if k < 0 else 2]:
            tube("basalt", a, b, r1, r2, 6)
    rock("basalt", (0, -0.43, z + 0.0), (0.045, 0.05, 0.08))
    for i in range(-2, 3):
        lathe("basalt", [(0.026, 0), (0.0005, 0.08)], (i * 0.062, -0.42, z - 0.13), n=4, sharp=12)


class Moves(Biped):
    def arms(self, spread=0.0, lift=0.0, swing=0.0):
        """Heavy arms held off the body. swing moves the left one ahead and the right one back."""
        for s, k in SIDES.items():
            out, ahead = 0.55 + 0.7 * spread, 0.12 + swing * k
            self.arm(s, (k * out, -ahead, -1.0 + 1.1 * lift), (k * (0.12 + 0.75 * spread), -0.42 - ahead, -0.9 + 1.9 * lift))

    def idle(self, p):
        rig, breath = self.rig, math.sin(2 * PI * p)
        rig.moved["pelvis"] = (0, 0, -0.07 + 0.018 * breath)
        self.stand(0.16, 0.16)
        rig.turn("spine", x=8)
        rig.turn("chest", x=8 + 2 * breath)
        rig.turn("head", x=-24, z=6 * math.sin(2 * PI * p + 1))
        self.arms(0.05 + 0.03 * breath)

    def run(self, p):
        rig, swing = self.rig, math.cos(2 * PI * (p - 0.02))
        bob = math.sin(4 * PI * p - 0.75 * PI)
        rig.moved["pelvis"] = (-0.05 * math.sin(2 * PI * p), 0, -0.09 + 0.04 * bob)
        rig.turn("pelvis", x=3, z=-8 * swing, y=4 * math.sin(2 * PI * p))
        self.run_legs(p, GAIT)
        rig.turn("spine", x=11, z=7 * swing)
        rig.turn("chest", x=8, z=6 * swing, y=-5 * math.sin(2 * PI * p))
        rig.turn("head", x=-26, z=-6 * swing)
        self.arms(0.05, 0.05, -0.45 * swing)

    def attack(self, p):
        """The right fist goes up high, hangs there and comes down in front."""
        rig, t = self.rig, p * FIST_LENGTH
        up = ease(t / (FIST - 14))
        hit = ease((t - FIST + 7) / 7)
        rest = ease((t - FIST - 18) / (FIST_LENGTH - FIST - 18))
        high, low = up * (1 - hit), hit * (1 - rest)
        shiver = 0.012 * math.sin(t * 2.4) * high
        rig.moved["pelvis"] = (shiver, 0.12 * high - 0.38 * low, -0.07 - 0.26 * low)
        rig.turn("pelvis", x=-4 * high + 14 * low, z=-14 * high + 8 * low)
        self.leg("L", (-0.16 - 0.42 * low, FLOOR), wide=0.16)
        self.leg("R", (0.16 + 0.3 * low, FLOOR + 0.06 * low), 28 * low, wide=0.2)
        rig.turn("spine", x=8 - 18 * high + 26 * low, z=-14 * high + 10 * low)
        rig.turn("chest", x=8 - 16 * high + 20 * low, z=-16 * high + 16 * low)
        rig.turn("head", x=-24 + 24 * high - 22 * low, z=22 * high - 14 * low)
        self.arms(0.05 + 0.3 * high + 0.4 * low, 0.1 * high)
        rested = [rig.turned[f"{bone}.R"].copy() for bone in ("upper_arm", "fore_arm", "hand")]
        if high + low > 0.001:
            if hit > 0:
                self.reach("R", Vector((-0.75, 0.1, 3.1)).lerp(Vector((-0.35, -1.75, 0.42)), hit), (-1, 0.2, 0.6))
                rig.aim("hand.R", (0, -0.35, -1), (0, -1, 0.35))
            else:
                self.arm("R", heading(75, 0.9), heading(120, 2.4), heading(20, 1.2))
            share = high + low
            for bone, was in zip(("upper_arm", "fore_arm", "hand"), rested):
                rig.turned[f"{bone}.R"] = was.slerp(rig.turned[f"{bone}.R"], share)

    def charge(self, p):
        """Two scrapes of the foot, then a run with the head down."""
        rig, t = self.rig, p * CHARGE_LENGTH
        low = ease(t / 14)
        going = ease((t - CHARGE + 5) / 9)
        cycle = max(0.0, t - CHARGE) / RUSH.frames
        swing, bob = math.cos(2 * PI * cycle) * going, math.sin(4 * PI * cycle) * going
        scrape = math.sin(PI * min(1.0, (t % 28) / 24)) if 4 < t < 56 else 0.0
        rig.moved["pelvis"] = (0, 0.12 * low * (1 - going), -0.07 - 0.17 * low + 0.06 * bob)
        rig.turn("pelvis", x=10 * low, z=-9 * swing)
        if going > 0.5:
            self.run_legs(cycle, RUSH)
        else:
            self.leg("L", (-0.3 * low - 0.1, FLOOR), wide=0.18)
            self.leg("R", (0.2 + 0.5 * scrape * low, FLOOR + 0.12 * math.sin(PI * scrape)), 22 * scrape, wide=0.2)
        rig.turn("spine", x=8 + 14 * low + 4 * going, z=8 * swing)
        rig.turn("chest", x=8 + 14 * low, z=7 * swing)
        rig.turn("head", x=-24 - 26 * low + 14 * going)
        self.arms(0.05 + 0.5 * low - 0.2 * going, 0.1 * low, -0.55 * swing)

    def slam(self, p):
        """Both fists tear the floor open."""
        rig, t = self.rig, p * SLAM_LENGTH
        up = ease(t / (SLAM - 14))
        hit = ease((t - SLAM + 7) / 7)
        rest = ease((t - SLAM - 10) / (SLAM_LENGTH - SLAM - 10))
        high, low = up * (1 - hit), hit * (1 - rest)
        rig.moved["pelvis"] = (0.012 * math.sin(t * 2.4) * high, 0.1 * high - 0.2 * low, -0.07 - 0.36 * low)
        rig.turn("pelvis", x=-5 * high + 14 * low)
        self.leg("L", (-0.16 - 0.2 * low, FLOOR), wide=0.2)
        self.leg("R", (0.16 + 0.12 * low, FLOOR), 10 * low, wide=0.24)
        rig.turn("spine", x=8 - 18 * high + 18 * low)
        rig.turn("chest", x=8 - 18 * high + 14 * low)
        rig.turn("head", x=-24 + 4 * high - 26 * low)
        self.arms()
        rested = {f"{b}.{s}": rig.turned[f"{b}.{s}"].copy() for b in ("upper_arm", "fore_arm", "hand") for s in SIDES}
        if high + low > 0.001:
            for s, k in SIDES.items():
                if hit > 0:
                    self.reach(s, Vector((0.6 * k, 0.1, 3.2)).lerp(Vector((0.55 * k, -1.35, 0.42)), hit), (k, 0.2, 0.5))
                    rig.aim(f"hand.{s}", (0, -0.35, -1), (0, -1, 0.35))
                else:
                    self.arm(s, heading(-70 * k, 1.1), heading(-150 * k, 2.6), heading(-20 * k, 1.2))
            for bone, was in rested.items():
                rig.turned[bone] = was.slerp(rig.turned[bone], high + low)

    def roar(self, p):
        rig = self.rig
        crouch = ease(p / 0.16) * (1 - ease((p - 0.16) / 0.14))
        out = ease((p - 0.16) / 0.16) * (1 - ease((p - 0.82) / 0.18))
        shiver = out * math.sin(p * 150)
        rig.moved["pelvis"] = (0.012 * shiver, 0, -0.07 - 0.2 * crouch - 0.05 * out)
        self.stand(0.18, 0.2 + 0.08 * out)
        rig.turn("spine", x=8 + 14 * crouch - 18 * out)
        rig.turn("chest", x=8 + 14 * crouch - 22 * out, z=1.5 * shiver)
        rig.turn("head", x=-24 + 36 * crouch - 14 * out, z=3 * shiver)
        self.arms(0.05 + 0.85 * out - 0.05 * crouch, 0.5 * out)

    def stunned(self, p):
        """Thrown back by the wall, it sways until it finds itself again."""
        rig, back = self.rig, math.exp(-7 * p) * math.sin(PI * min(1, p * 9))
        dazed = ease(p / 0.12) * (1 - ease((p - 0.84) / 0.16))
        sway = math.sin(p * 2 * PI * 2.2) * dazed
        rig.moved["pelvis"] = (0.07 * sway, 0.3 * back, -0.07 - 0.2 * dazed)
        rig.turn("pelvis", y=4 * sway)
        self.leg("L", (-0.2 + 0.3 * back, FLOOR), wide=0.2)
        self.leg("R", (0.2 + 0.35 * back, FLOOR), wide=0.24)
        rig.turn("spine", x=8 + 9 * dazed - 40 * back, y=7 * sway)
        rig.turn("chest", x=8 + 7 * dazed - 20 * back, y=6 * sway)
        rig.turn("head", x=-24 + 36 * dazed - 20 * back, y=16 * sway, z=14 * math.cos(p * 2 * PI * 2.2) * dazed)
        self.arms(0.05 - 0.1 * dazed + 0.8 * back, 0.3 * back, 0.12 * sway)

    def death(self, p):
        """Down on its knees, then the light throws it open."""
        rig = self.rig
        fall, burst = ease(p / 0.4), ease((p - 0.55) / 0.35)
        shiver = math.sin(p * 210) * (0.3 + 0.7 * burst)
        rig.moved["pelvis"] = (0.02 * shiver, 0.05, -0.07 - 0.5 * fall)
        rig.turn("pelvis", x=4 * fall)
        self.leg("L", (-0.12 + 0.5 * fall, FLOOR), 50 * fall, wide=0.25)
        self.leg("R", (0.16 + 0.42 * fall, FLOOR), 50 * fall, wide=0.28)
        rig.turn("spine", x=8 + 16 * fall - 38 * burst, z=2 * shiver)
        rig.turn("chest", x=8 + 14 * fall - 36 * burst)
        rig.turn("head", x=-24 + 44 * fall - 58 * burst, z=4 * shiver)
        self.arms(0.05 + 0.95 * burst, 0.55 * burst)


start()
rig = skeleton(BUILD)
for part in (body, torso, head):
    part()
moves = Moves(rig, BUILD)
rig.clip("idle", 120, moves.idle, loops=True, every=4)
rig.clip("run", GAIT.frames, moves.run, loops=True)
rig.clip("attack", FIST_LENGTH, moves.attack)
rig.clip("charge", CHARGE_LENGTH, moves.charge)
rig.clip("slam", SLAM_LENGTH, moves.slam)
rig.clip("roar", ROAR, moves.roar)
rig.clip("stunned", STUNNED, moves.stunned)
rig.clip("death", DEATH, moves.death)
finish("golem", rig)
