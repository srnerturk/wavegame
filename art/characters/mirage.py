"""A drowned scholar who carries a mirror where the face should be, and a blade of glass in each hand."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from biped import *  # noqa: E402,F403

HIP, KNEE, ANKLE = (0.09, 0.0, 0.68), (0.10, -0.02, 0.38), (0.11, 0.0, 0.08)
SHOULDER, ELBOW, WRIST = (0.22, 0.0, 1.20), (0.31, 0.02, 0.97), (0.35, -0.05, 0.76)
BUILD = Build(HIP, KNEE, ANKLE, 0.17, SHOULDER, ELBOW, WRIST, waist=0.78, chest=1.0, neck=1.29, crown=1.62)
# The rules strike after 30 frames.
STRIKE, LENGTH = 30, 52
TOP, HEM = 0.84, 0.02

EXTRAS = {
    "robe1": ("hips", (0, 0, 0.70), (0, 0, 0.38)),
    "robe2": ("robe1", (0, 0, 0.38), (0, 0, 0.04)),
    "veil": ("head", (0, 0.13, 1.5), (0, 0.2, 1.0)),
}


def robe():
    folds = 20

    def skirt(u, v):
        a = 2 * PI * u
        r = 0.17 + 0.2 * v ** 1.5 + 0.022 * math.cos(a * 7) * v
        trail = 0.16 * v ** 3 * max(0.0, math.sin(a))
        ragged = 0.07 * (round(u * folds) % 2) * (v > 0.99)
        return r * math.cos(a), r * 0.88 * math.sin(a) + trail, TOP - (TOP - HEM - ragged) * v

    def share(place):
        v = (TOP - place.z) / (TOP - HEM)
        if v < 0.2:
            return {"hips": 1.0}
        s = ease((v - 0.2) / 0.35) if v < 0.55 else ease((v - 0.55) / 0.35)
        return {"hips": 1 - s, "robe1": s} if v < 0.55 else {"robe1": 1 - s, "robe2": s}

    weigh(sheet("drowned", skirt, folds, 9, 0.014), share)
    weigh(lathe("black", [(0.2, 0.14), (0.1, 0.78)], n=12), share)
    # A stole with golden ends hangs down in front.
    for k in (-1, 1):
        band = lambda u, v, k=k: (k * (0.055 + 0.075 * u), -0.185 - 0.13 * v ** 1.4 - 0.012, 1.02 - 0.68 * v)
        weigh(sheet("drowned_pale", band, 2, 7, 0.012), lambda p: share(p) if p.z < 0.8 else {"spine": 1.0})
        weigh(box("dead_gold", (k * 0.093, -0.325, 0.37), (0.085, 0.02, 0.05), (0.22, 0, 0)), share)
    on("spine")
    lathe("drowned", [(0.17, 0.78), (0.165, 0.9), (0.2, 1.05)], scale=(1, 0.84, 1), n=14)
    ring("dead_gold", (0, 0, 0.82), 0.178, 0.02, scale=(1, 0.88, 1), n=16)
    for i, k in enumerate((-1, 1)):
        box(("book_plum", "book_ochre")[i], (k * 0.19, 0.02, 0.72), (0.05, 0.13, 0.17), (0, 0.12 * k, 0))
        box("page", (k * 0.192, 0.012, 0.72), (0.036, 0.13, 0.15), (0, 0.12 * k, 0), 0)
    on("chest")
    ball("drowned", (0, 0.03, 1.14), (0.21, 0.165, 0.17), n=12)
    lathe("drowned_pale", [(0.29, 1.07), (0.25, 1.18), (0.16, 1.28), (0.1, 1.31)], (0, 0.01, 0), scale=(1, 0.84, 1), n=16)
    ring("dead_gold", (0, 0.01, 1.085), 0.284, 0.014, scale=(1, 0.84, 1), n=20, sides=4)


def arms():
    for s, k in SIDES.items():
        on(f"upper_arm.{s}")
        tube("drowned", side(SHOULDER, k), side(ELBOW, k), 0.08, 0.068, 9)
        on(f"fore_arm.{s}")
        way = Vector(side(WRIST, k)) - Vector(side(ELBOW, k))
        spin = way.to_track_quat("Z", "Y").to_euler()
        lathe("drowned", [(0.066, -0.02), (0.085, 0.1), (0.125, 0.2)], side(ELBOW, k), spin, n=10)
        lathe("dead_gold", [(0.122, 0.185), (0.131, 0.2), (0.122, 0.212)], side(ELBOW, k), spin, n=10)
        lathe("black", [(0.11, 0.19), (0.04, 0.196)], side(ELBOW, k), spin, n=10)
        on(f"hand.{s}")
        x, y, z = side(WRIST, k)
        ball("drowned_pale", (x, y - 0.045, z), (0.042, 0.058, 0.046), n=8)
        # A splinter of a great mirror, held like a blade.
        tube("dead_gold", (x, y - 0.03, z - 0.07), (x, y - 0.03, z + 0.07), 0.026, 0.026, 7)
        shard = [(-0.05, 0.08), (0.055, 0.1), (0.07, 0.3), (0.02, 0.62), (-0.03, 0.34)]
        plate("ice", shard, 0.022, (x, y - 0.03, z), (0, 0, PI / 2))
        plate("mirror_edge", [(0.052, 0.12), (0.062, 0.12), (0.078, 0.3), (0.022, 0.64), (0.064, 0.3)], 0.026, (x, y - 0.03, z), (0, 0, PI / 2), 0)


def head():
    on("head")
    ball("black", (0, 0.0, 1.45), (0.13, 0.13, 0.165), n=12)

    def hood(u, v):
        a = (u - 0.5) * 2 * 2.3
        r = mix(0.19, 0.0005, ease((v - 0.45) / 0.55)) if v > 0.45 else mix(0.215, 0.19, v / 0.45)
        return r * math.sin(a), r * 1.1 * math.cos(a) + 0.08 * ease((v - 0.5) * 2), 1.26 + 0.44 * v ** 0.85

    sheet("drowned", hood, 16, 8, 0.02)
    # The mirror. It shows no face, only light from somewhere else.
    lean = (PI / 2 - 0.12, 0, 0)
    lathe("mirror", [(0.0005, 0.03), (0.06, 0.027), (0.105, 0.012), (0.112, 0)], (0, -0.15, 1.46), lean, (0.9, 1.25, 1), n=20)
    ring("dead_gold", (0, -0.148, 1.46), 0.112, 0.02, lean, (0.92, 1.26, 1), n=24)
    for a in (0.6, 1.0, 1.4, PI / 2, PI - 1.4, PI - 1.0, PI - 0.6):
        x, z = 0.118 * math.cos(a), 0.155 * math.sin(a)
        lathe("gold", [(0.014, 0), (0.0005, 0.085)], (x, -0.15, 1.46 + z), (0, PI / 2 - a, 0), n=5)
    plate("mirror_edge", [(-0.05, 0.03), (-0.035, 0.05), (0.05, -0.055), (0.036, -0.07)], 0.006, (0, -0.184, 1.475), (-0.12, 0, 0), 0)

    def veil(u, v):
        return (u - 0.5) * (0.26 + 0.12 * v), 0.17 + 0.05 * v - 0.05 * abs(u - 0.5), 1.52 - (0.55 - 0.05 * (round(u * 6) % 2) * (v > 0.99)) * v

    weigh(sheet("drowned_pale", veil, 6, 6, 0.012), lambda p: {"head": 1 - ease((1.5 - p.z) / 0.25), "veil": ease((1.5 - p.z) / 0.25)})


class Moves(Biped):
    def cloth(self, trail, sway=0.0):
        for i in (1, 2):
            a = math.radians(trail * (0.4 + 0.6 * i))
            self.rig.aim(f"robe{i}", (math.sin(math.radians(sway * i)), math.sin(a), -math.cos(a)))
        a = math.radians(14 + trail * 1.3)
        self.rig.aim("veil", (math.sin(math.radians(sway)), math.sin(a), -math.cos(a)))

    def idle(self, p):
        rig, breath = self.rig, math.sin(2 * PI * p)
        rig.moved["pelvis"] = (0, 0, 0.03 + 0.022 * breath)
        rig.turn("spine", x=3)
        rig.turn("chest", x=2 + 2 * breath)
        rig.turn("head", x=2, y=5 * breath)
        for s, k in SIDES.items():
            self.arm(s, heading(-70 * k, -1.7), heading(-28 * k, -0.35 + 0.05 * breath), heading(-22 * k, 0.05), Vector((0, 0, 1)))
        self.cloth(3, 3 * breath)

    def run(self, p):
        """It does not walk. It glides, and the wet cloth trails behind."""
        rig, wave = self.rig, math.sin(2 * PI * p)
        rig.moved["pelvis"] = (0, 0, 0.06 + 0.02 * wave)
        rig.turn("pelvis", x=10, y=3 * wave)
        rig.turn("spine", x=10)
        rig.turn("chest", x=5, z=4 * wave)
        rig.turn("head", x=-18, z=-4 * wave)
        for s, k in SIDES.items():
            self.arm(s, heading(-110 * k, -1.1) + Vector((0, 0.5, 0)), heading(-60 * k, -0.35), heading(-35 * k, -0.1 + 0.08 * wave * k), Vector((0, 0, 1)))
        self.cloth(26 + 4 * wave, 4 * wave)

    def attack(self, p):
        """Both blades go up and out, wait there, and close like scissors."""
        rig, t = self.rig, p * LENGTH
        up = ease(t / 18)
        hit = ease((t - STRIKE + 6) / 7)
        rest = ease((t - STRIKE - 8) / (LENGTH - STRIKE - 8))
        cocked, struck = up * (1 - hit), hit * (1 - rest)
        rig.moved["pelvis"] = (0, 0.05 * cocked - 0.12 * struck, 0.03 + 0.1 * cocked - 0.05 * struck)
        rig.turn("spine", x=3 - 14 * cocked + 20 * struck)
        rig.turn("chest", x=2 - 12 * cocked + 16 * struck)
        rig.turn("head", x=2 + 14 * cocked - 26 * struck)
        for s, k in SIDES.items():
            home = (heading(-70 * k, -1.7), heading(-28 * k, -0.35), heading(-22 * k, 0.05))
            high = (heading(-95 * k, 0.75), heading(-70 * k, 1.4), heading(-120 * k, 1.1))
            low = (heading(-25 * k, -0.35), heading(35 * k, -0.2), heading(62 * k, -0.15))
            self.arm(s, *(a.normalized() * max(0.0, 1 - cocked - struck) + b.normalized() * cocked + c.normalized() * struck for a, b, c in zip(home, high, low)), Vector((0, 0, 1)))
        self.cloth(3 + 14 * struck - 6 * cocked)

    def hurt(self, p):
        self.idle(0)
        hit = math.sin(PI * min(1, p + 0.25))
        self.rig.turn("spine", x=3 - 26 * hit)
        self.rig.turn("chest", x=2 - 12 * hit, z=16 * hit)
        self.rig.turn("head", x=2 + 22 * hit, y=12 * hit)
        self.cloth(3 - 12 * hit)


start()
rig = skeleton(BUILD, EXTRAS)
for part in (robe, arms, head):
    part()
moves = Moves(rig, BUILD)
rig.clip("idle", 110, moves.idle, loops=True, every=5)
rig.clip("run", 40, moves.run, loops=True, every=2)
rig.clip("attack", LENGTH, moves.attack)
rig.clip("hurt", 14, moves.hurt)
finish("mirage", rig)
