"""A hooded skeleton with a bow almost as tall as itself."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from biped import *  # noqa: E402,F403

HIP, KNEE, ANKLE = (0.09, 0.0, 0.74), (0.10, -0.02, 0.42), (0.11, 0.0, 0.085)
SHOULDER, ELBOW, WRIST = (0.20, 0.0, 1.16), (0.27, 0.02, 0.93), (0.30, -0.04, 0.71)
BUILD = Build(HIP, KNEE, ANKLE, 0.18, SHOULDER, ELBOW, WRIST, waist=0.80, chest=0.98, neck=1.24, crown=1.5)
GAIT = Gait(speed=3.5, frames=28, stance=0.29, front=-0.2)
DRAW, LENGTH = 60, 78
STRING_PULL = 0.34

EXTRAS = {
    "string": ("hand.L", (0.30, 0.10, 0.71), (0.30, 0.16, 0.71)),
    "arrow": ("string", (0.30, 0.10, 0.71), (0.30, -0.02, 0.71)),
    "cape1": ("chest", (0, 0.12, 1.18), (0, 0.16, 0.95)),
    "cape2": ("cape1", (0, 0.16, 0.95), (0, 0.2, 0.68)),
}


def bones():
    for s, k in SIDES.items():
        on(f"thigh.{s}")
        tube("bone", side(HIP, k), side(KNEE, k), 0.042, 0.032, 6)
        ball("bone", side(KNEE, k), 0.05, n=6)
        on(f"shin.{s}")
        tube("bone", side(KNEE, k), side(ANKLE, k), 0.034, 0.028, 6)
        lathe("dark_leather", [(0.062, 0.1), (0.05, 0.17), (0.075, 0.27)], (0.107 * k, 0, 0), n=8)
        on(f"foot.{s}")
        ball("dark_leather", (0.11 * k, -0.045, 0.05), (0.055, 0.11, 0.05), n=8)
        on(f"toe.{s}")
        ball("dark_leather", (0.11 * k, -0.14, 0.035), (0.045, 0.05, 0.034), n=6)
        on(f"upper_arm.{s}")
        ball("bone", side(SHOULDER, k), 0.06, n=6)
        tube("bone", side(SHOULDER, k), side(ELBOW, k), 0.034, 0.028, 6)
        on(f"fore_arm.{s}")
        ball("bone", side(ELBOW, k), 0.042, n=6)
        tube("bone", side(ELBOW, k), side(WRIST, k), 0.03, 0.024, 6)
        lathe("leather", [(0.045, 0.72), (0.05, 0.84)], (0.288 * k, -0.015, 0), n=8)
        on(f"hand.{s}")
        ball("bone", (0.30 * k, -0.08, 0.71), (0.036, 0.055, 0.045), n=6)
    on("hips")
    lathe("bone", [(0.06, 0.68), (0.14, 0.74), (0.12, 0.8)], scale=(1, 0.7, 1), n=8)
    for i in range(6):
        a = 2 * PI * i / 6 + 0.3
        plate("moss", [(-0.075, 0), (0.075, 0), (0.05, -0.2), (0.01, -0.3), (-0.06, -0.17)], 0.014, (0.13 * math.cos(a), 0.11 * math.sin(a), 0.8), (0.1, 0, a + PI / 2), 0)
    on("spine")
    for i in range(3):
        ball("bone", (0, 0.02, 0.8 + 0.06 * i), (0.042, 0.045, 0.032), n=6)
    lathe("dark_leather", [(0.135, -0.025), (0.145, 0), (0.135, 0.025)], (0, 0, 0.8), scale=(1, 0.8, 1), n=10)
    on("chest")
    ball("black", (0, 0, 1.08), (0.1, 0.075, 0.12), n=8)
    for i, r in enumerate((0.125, 0.15, 0.155, 0.135)):
        ring("bone", (0, 0, 0.97 + 0.062 * i), r, 0.018, (0.18, 0, 0), (1, 0.78, 1), n=10, sides=4)
    box("bone", (0, -0.118, 1.06), (0.035, 0.02, 0.2), (0.1, 0, 0), 0)
    tube("dark_leather", (0.17, -0.1, 1.16), (-0.13, -0.13, 0.86), 0.02, 0.02, 4)
    # Quiver on its back.
    tube("leather", (-0.14, 0.17, 0.92), (0.05, 0.2, 1.26), 0.055, 0.065, 8)
    for x, y in ((0.05, 0.19), (0.09, 0.22), (0.04, 0.235)):
        tube("wood", (x - 0.05, y, 1.17), (x + 0.02, y, 1.4), 0.008, 0.008, 4)
        plate("bone", [(-0.03, 0), (0.03, 0), (0.02, 0.09), (-0.02, 0.09)], 0.006, (x + 0.01, y, 1.33), (0, 0.3, 0.6), 0)


def skull_and_hood():
    on("head")
    ball("bone", (0, -0.03, 1.4), (0.125, 0.135, 0.13), n=10)
    box("bone", (0, -0.105, 1.295), (0.12, 0.09, 0.07), bevel=0.015)
    box("black", (0, -0.152, 1.325), (0.1, 0.01, 0.014), bevel=0)
    lathe("black", [(0.02, 0), (0.0005, 0.03)], (0, -0.155, 1.365), (PI / 2, 0, 0), n=3)
    for k in (-1, 1):
        ball("black", (k * 0.05, -0.137, 1.41), (0.038, 0.03, 0.04), n=8)
        ball("eye_ghost", (k * 0.048, -0.157, 1.408), 0.018, n=6)

    def hood(u, v):
        a = (u - 0.5) * 2 * 2.25
        r = mix(0.2, 0.0005, ease((v - 0.45) / 0.55)) if v > 0.45 else mix(0.215, 0.2, v / 0.45)
        tip = ease((v - 0.5) * 2)
        return r * math.sin(a), 0.02 + r * 1.05 * math.cos(a) + 0.1 * tip, 1.2 + 0.43 * v ** 0.85

    sheet("moss", hood, 14, 7, 0.018)
    on("chest")
    lathe("moss", [(0.27, 1.12), (0.22, 1.2), (0.13, 1.27)], scale=(1, 0.8, 1), n=12)

    def cloak(u, v):
        a = (u - 0.5) * 2
        ragged = 0.06 * (round(u * 8) % 2) * (v > 0.95)
        return a * (0.2 + 0.09 * v), 0.13 + 0.05 * (1 - a * a) + 0.1 * v, 1.19 - (0.56 - ragged) * v

    def share(place):
        v = (1.19 - place.z) / 0.56
        s = ease((v - 0.25) / 0.4)
        return {"chest": 1 - v / 0.1, "cape1": v / 0.1} if v < 0.1 else {"cape1": 1 - s, "cape2": s}

    weigh(sheet("moss", cloak, 8, 6, 0.014), share)


def bow():
    """Built upright in the left fist; the string's middle follows the drawing hand."""
    on("hand.L")
    x, y, z = 0.30, -0.095, 0.71
    limb = [(-0.62, 0.17), (-0.5, 0.1), (-0.3, 0.01), (-0.1, -0.03), (0.1, -0.03), (0.3, 0.01), (0.5, 0.1), (0.62, 0.17)]
    for (h1, b1), (h2, b2) in zip(limb, limb[1:]):
        tube("wood", (x, y + b1, z + h1), (x, y + b2, z + h2), 0.02 + 0.012 * (1 - abs(h1)), 0.02 + 0.012 * (1 - abs(h2)), 5)
    for h in (-0.62, 0.62):
        lathe("gold", [(0.026, -0.03), (0.0005, 0.05 if h > 0 else -0.09)], (x, y + 0.17, z + h), n=5)
    lathe("dark_leather", [(0.036, -0.07), (0.036, 0.07)], (x, y - 0.03, z), n=6)
    middle = Vector((x, 0.10, z))
    for h in (-0.62, 0.62):
        end = Vector((x, y + 0.17, z + h))
        weigh(tube("bone", end, middle, 0.006, 0.006, 3), lambda place: {"string": 1.0} if abs(place.z - z) < 0.1 else {"hand.L": 1.0})
    on("arrow")
    tube("wood", (x, 0.10, z), (x, -0.6, z), 0.013, 0.013, 4)
    lathe("ember", [(0.034, 0), (0.0005, 0.09)], (x, -0.59, z), (PI / 2, 0, 0), n=5)


class Moves(Biped):
    def cloak(self, lift, wave=0.0):
        for i in (1, 2):
            a = math.radians(lift * (0.7 + 0.4 * i) + wave * i)
            self.rig.aim(f"cape{i}", (0, math.sin(a), -math.cos(a)))

    def bow_down(self, breath=0.0):
        self.rig.sized["arrow"] = 0.001
        self.arm("L", heading(-50, -1.6), heading(-15, -0.9 + 0.05 * breath), heading(-10, -0.3), heading(170, 1.2))
        self.arm("R", heading(60, -2.0), heading(20, -1.0 + 0.05 * breath))

    def idle(self, p):
        rig, breath = self.rig, math.sin(2 * PI * p)
        rig.moved["pelvis"] = (0, 0, -0.02 + 0.006 * breath)
        rig.turn("pelvis", z=-10)
        self.stand(0.08, 0.05)
        rig.turn("spine", x=6)
        rig.turn("chest", x=7 + breath)
        rig.turn("head", x=-10, y=5 * math.sin(2 * PI * p), z=10)
        self.bow_down(breath)
        self.cloak(8, 2 * breath)

    def run(self, p):
        rig, swing = self.rig, math.cos(2 * PI * (p - 0.02))
        rig.moved["pelvis"] = (0, 0, -0.06 + 0.03 * math.sin(4 * PI * p - 0.75 * PI))
        rig.turn("pelvis", x=5, z=-9 * swing)
        self.run_legs(p, GAIT)
        rig.turn("spine", x=8, z=8 * swing)
        rig.turn("chest", x=6, z=8 * swing)
        rig.turn("head", x=-14, z=-7 * swing, y=5 * swing)
        self.bow_down()
        self.arm("R", heading(40, -1.4) + Vector((0, 0.8 * swing, 0)), heading(10, -0.2 - 0.4 * swing))
        self.cloak(36, 7 * math.sin(4 * PI * p))

    def attack(self, p):
        """Draws for as long as its line shows, then lets go."""
        rig, t = self.rig, p * LENGTH
        up = ease(t / 16) * (1 - ease((t - DRAW - 8) / (LENGTH - DRAW - 8)))
        drawn = ease((t - 12) / 26) if t < DRAW else 0.0
        tremble = 0.01 * math.sin(t * 2.4) * drawn if t < DRAW else 0.0
        turned = 62 * up
        rig.moved["pelvis"] = (0, 0, -0.04 * up - 0.02)
        rig.turn("pelvis", z=-10 - 22 * up)
        self.leg("L", (-0.1 - 0.1 * up, BUILD.ankle[2]), wide=0.05)
        self.leg("R", (0.08 + 0.12 * up, BUILD.ankle[2]), wide=0.08)
        rig.turn("spine", x=6 * (1 - up), z=-(turned - 22) * 0.5)
        rig.turn("chest", x=6 * (1 - up), z=-(turned - 22) * 0.5)
        rig.turn("head", x=-8, z=turned + 10)
        aim = heading(0, tremble)
        self.arm("L", heading(-50, -1.6).normalized().lerp(aim, up), heading(-15, -0.9).normalized().lerp(aim, up), heading(-10, -0.3).normalized().lerp(aim, up), heading(170, 1.2).normalized().lerp(Vector((0, 0, 1)), up))
        rig.moved["string"] = (0, STRING_PULL * drawn, 0)
        rig.sized["arrow"] = max(0.001, ease((t - 6) / 8)) if t < DRAW else 0.001
        string = rig.place("string", (0.30, 0.10, 0.71))
        resting = rig.place("chest", (-0.32, -0.05, 0.78))
        self.reach("R", resting.lerp(string, ease(t / 11) if t < DRAW else up), heading(110, 0.35))
        self.cloak(8 + 8 * up)

    def hurt(self, p):
        self.idle(0)
        hit = math.sin(PI * min(1, p + 0.25))
        self.rig.turn("spine", x=6 - 26 * hit)
        self.rig.turn("chest", x=7 - 16 * hit, z=-20 * hit)
        self.rig.turn("head", x=-10 + 34 * hit, y=18 * hit)


start()
rig = skeleton(BUILD, EXTRAS)
for part in (bones, skull_and_hood, bow):
    part()
moves = Moves(rig, BUILD)
rig.clip("idle", 100, moves.idle, loops=True, every=4)
rig.clip("run", GAIT.frames, moves.run, loops=True)
rig.clip("attack", LENGTH, moves.attack)
rig.clip("hurt", 14, moves.hurt)
finish("skeleton", rig)
