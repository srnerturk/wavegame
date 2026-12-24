"""The player: a knight whose light leaks through the visor."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from biped import *  # noqa: E402,F403

HIP, KNEE, ANKLE = (0.13, 0.0, 0.70), (0.15, -0.025, 0.41), (0.155, 0.0, 0.10)
SHOULDER, ELBOW, WRIST = (0.30, 0.0, 1.07), (0.40, 0.03, 0.85), (0.43, -0.06, 0.64)
BUILD = Build(HIP, KNEE, ANKLE, 0.19, SHOULDER, ELBOW, WRIST, waist=0.76, chest=0.95, neck=1.2, crown=1.5)
GAIT = Gait(speed=6.0, frames=24, stance=0.27, front=-0.25)

CLOTH_BONES = {
    "front1": ("hips", (0, -0.23, 0.74), (0, -0.25, 0.55)),
    "front2": ("front1", (0, -0.25, 0.55), (0, -0.27, 0.36)),
    "back1": ("hips", (0, 0.21, 0.74), (0, 0.23, 0.55)),
    "back2": ("back1", (0, 0.23, 0.55), (0, 0.25, 0.4)),
    "cape1": ("chest", (0, 0.2, 1.14), (0, 0.25, 0.86)),
    "cape2": ("cape1", (0, 0.25, 0.86), (0, 0.31, 0.58)),
    "cape3": ("cape2", (0, 0.31, 0.58), (0, 0.38, 0.28)),
}


# --- shape -------------------------------------------------------------------------------------


def legs():
    for s, k in SIDES.items():
        on(f"thigh.{s}")
        tube("mail", side(HIP, k), side(KNEE, k), 0.115, 0.09)
        sheet("steel", lambda u, v: (k * 0.142 + 0.118 * math.sin((u - 0.5) * 2.6), -0.004 - 0.118 * math.cos((u - 0.5) * 2.6), 0.66 - 0.2 * v), 6, 2, 0.015)
        on(f"shin.{s}")
        lathe("steel", [(0.082, 0.0), (0.092, 0.1), (0.108, 0.2), (0.095, 0.28)], (0.153 * k, 0, 0.1), n=12)
        ball("steel", (0.15 * k, -0.075, 0.42), (0.082, 0.07, 0.085))
        ring("gold", (0.152 * k, 0, 0.385), 0.1, 0.012, n=12, sides=4)
        on(f"foot.{s}")
        lathe("dark_steel", [(0.085, 0), (0.09, 0.05), (0.08, 0.12)], (0.155 * k, 0.005, 0), n=10)
        for i in range(2):
            ball("steel", (0.155 * k, -0.06 - 0.055 * i, 0.055 - 0.01 * i), (0.085, 0.08, 0.068 - 0.008 * i), n=8)
        on(f"toe.{s}")
        lathe("steel", [(0.075, 0), (0.06, 0.05), (0.0005, 0.12)], (0.155 * k, -0.135, 0.038), (PI / 2, 0, 0), (1, 0.5, 1), n=8)


def torso():
    on("hips")
    lathe("mail", [(0.27, 0.56), (0.255, 0.68), (0.225, 0.8)], scale=(1, 0.82, 1), n=16)
    for k in (-1, 1):
        for i in range(2):
            sheet("steel", lambda u, v: (k * (0.255 + 0.02 * i + 0.03 * v) * math.cos((u - 0.5) * 1.5), 0.24 * math.sin((u - 0.5) * 1.5), 0.75 - 0.075 * i - 0.1 * v), 5, 1, 0.014)
    on("spine")
    lathe("mail", [(0.225, 0.76), (0.235, 0.9), (0.25, 1.0)], scale=(1, 0.8, 1))
    lathe("leather", [(0.245, -0.032), (0.257, 0), (0.245, 0.032)], (0, 0, 0.775), scale=(1, 0.88, 1))
    box("gold", (0, -0.243, 0.775), (0.095, 0.03, 0.08))
    box("black", (0, -0.258, 0.775), (0.05, 0.02, 0.04))
    box("leather", (0.2, -0.155, 0.7), (0.12, 0.08, 0.13), (0, 0, 0.6), 0.02)
    box("dark_leather", (0.206, -0.168, 0.742), (0.125, 0.08, 0.055), (0, 0, 0.6), 0.015)
    on("chest")
    lathe("steel", [(0.235, 0.86), (0.275, 0.96), (0.285, 1.05), (0.24, 1.14), (0.12, 1.2)], scale=(1, 0.8, 1), n=18)
    ring("wine", (0, 0.01, 1.185), 0.15, 0.052, scale=(1, 0.95, 0.9), n=14)


def tabard():
    """Hangs in front of the breastplate. The skirt below the belt follows the legs."""

    def cloth(face):
        def shape(u, v):
            if face > 0:
                v = mix(0.42, 1, v)  # The cape covers the back above the belt.
            x = (u - 0.5) * (0.35 + 0.12 * max(0, v - 0.4))
            z = 1.115 - 0.735 * v
            chest = 0.262 if v < 0.45 else 0.252 + 0.05 * (v - 0.45)
            fold = 0.012 * math.sin(u * PI * 5) * max(0, v - 0.45) * 2
            return x, face * (math.sqrt(max(0.0, chest**2 - (0.9 * x) ** 2)) - 0.012 * (v < 0.1)) + fold, z

        return shape

    def follow(first, second):
        def share(place):
            z = place.z
            if z > 0.9:
                return {"chest": 1.0}
            if z > 0.74:
                s = (z - 0.74) / 0.16
                return {"chest": s, "spine": 1 - s}
            if z > 0.55:
                s = (z - 0.55) / 0.19
                return {"spine": s * s, first: 1 - s * s}
            s = min(1, (0.55 - z) / 0.1)
            return {second: s, first: 1 - s}

        return share

    for face, bones in ((-1, ("front1", "front2")), (1, ("back1", "back2"))):
        shape = cloth(face)
        weigh(sheet("navy", shape, 8, 10, 0.018), follow(*bones))
        for u in (0.0, 1.0):
            for j in range(10):
                weigh(tube("gold", shape(u, j / 10), shape(u, (j + 1) / 10), 0.013, 0.013, 4), follow(*bones))
        for i in range(6):
            weigh(tube("gold", shape(i / 6, 1), shape((i + 1) / 6, 1), 0.015, 0.015, 4), follow(*bones))
    on("chest")
    lathe("gold", [(0.05, 0), (0.045, 0.02), (0.0005, 0.028)], (0, -0.262, 0.99), (PI / 2, 0, 0), n=12)
    for i in range(8):
        a, long = i * PI / 4, 0.055 if i % 2 else 0.075
        reach = 0.058 + long / 2
        box("gold", (reach * math.cos(a), -0.268, 0.99 + reach * math.sin(a)), (long, 0.014, 0.018), (0, -a, 0), 0.003)


def arms():
    for s, k in SIDES.items():
        shoulder, elbow, wrist = (Vector(side(p, k)) for p in (SHOULDER, ELBOW, WRIST))
        on(f"upper_arm.{s}")
        tube("mail", shoulder, elbow, 0.092, 0.078)
        for i, radius in enumerate((0.155, 0.14, 0.125)):
            lathe("steel", [(radius, -0.045), (radius * 0.97, 0), (radius * 0.72, 0.065), (0.0005, 0.092)], (k * (0.295 + 0.028 * i), 0, 1.105 - 0.055 * i), (0, k * (0.45 + 0.16 * i), 0), n=12)
        ring("gold", (k * 0.277, 0, 1.075), 0.153, 0.012, (0, k * 0.45, 0), n=14, sides=4)
        ball("steel", elbow, 0.085, n=8)
        on(f"fore_arm.{s}")
        way = wrist - elbow
        spin = way.to_track_quat("Z", "Y").to_euler()
        tube("mail", elbow, wrist, 0.075, 0.065, 8)
        lathe("steel", [(0.082, 0.04), (0.08, 0.13), (0.1, 0.205)], elbow, spin, n=10)
        ring("gold", elbow + way * 0.9, 0.097, 0.01, spin, n=12, sides=4)
        on(f"hand.{s}")
        ball("dark_leather", wrist + Vector((0, -0.035, 0)), (0.068, 0.082, 0.072), n=8)


def cape():
    def shape(u, v):
        a = (u - 0.5) * 2
        wide = 0.25 + 0.22 * v
        fold = 0.03 * math.sin(u * PI * 6) * v
        return a * wide, 0.2 + 0.07 * (1 - a * a) + 0.2 * v**1.4 + fold, 1.16 - 0.92 * v

    def share(place):
        v = (1.16 - place.z) / 0.92
        if v < 0.12:
            return {"chest": 1 - v / 0.12, "cape1": v / 0.12}
        if v < 0.45:
            s = ease((v - 0.2) / 0.25)
            return {"cape1": 1 - s, "cape2": s}
        s = ease((v - 0.5) / 0.25)
        return {"cape2": 1 - s, "cape3": s}

    weigh(sheet("wine", shape, 14, 12, 0.016), share)


def helmet():
    on("head")
    lathe("dark_steel", [(0.13, 1.17), (0.15, 1.25)], n=12)
    # A tall, pointed helmet.
    lathe("steel", [(0.2, 1.22), (0.208, 1.33), (0.212, 1.46), (0.2, 1.57), (0.15, 1.69), (0.07, 1.78), (0.0005, 1.82)], scale=(1, 1.06, 1), n=18, sharp=50)
    ring("steel", (0, 0, 1.225), 0.2, 0.02, scale=(1, 1.06, 1), n=16, sides=4)

    def front(grow, low, high, wide, beak=0.0):
        def shape(u, v):
            a = (u - 0.5) * 2 * wide
            r = grow + beak * max(0, math.cos(a)) ** 5 * (1 - abs(2 * v - 1) * 0.7)
            return r * math.sin(a), -r * 1.06 * math.cos(a), mix(low, high, v)

        return shape

    sheet("steel", front(0.225, 1.235, 1.435, 1.25, 0.075), 12, 3, 0.016)
    sheet("steel", front(0.23, 1.515, 1.57, 1.25, 0.03), 10, 1, 0.016)
    sheet("black", front(0.216, 1.42, 1.53, 1.15), 10, 1, 0.006)
    for k in (-1, 1):
        def eye(u, v, k=k):
            a = k * mix(0.13, 0.62, u)
            z = 1.475 + (v - 0.5) * 0.034 * (1 - 0.45 * u) + 0.014 * u
            return 0.226 * math.sin(a), -0.24 * math.cos(a), z

        sheet("light", eye, 4, 1, 0.008)
        lathe("gold", [(0.045, 0), (0.038, 0.022), (0.0005, 0.032)], (k * 0.215, -0.01, 1.47), (0, k * PI / 2, 0), n=10)
        for i in range(3):
            for j in range(2):
                a = k * (0.34 + 0.17 * i)
                r = 0.236 + 0.075 * math.cos(a) ** 5 * 0.75
                ball("black", (r * math.sin(a), -r * 1.06 * math.cos(a), 1.3 + 0.055 * j), 0.0125, n=6)
    # The gold cross on the brow.
    sheet("gold", front(0.243, 1.505, 1.53, 1.3, 0.03), 12, 1, 0.012)
    box("gold", (0, -0.213, 1.61), (0.03, 0.024, 0.19), (-0.4, 0, 0), 0.006)
    # Horsehair falling back from the tip.
    lathe("gold", [(0.034, 0), (0.026, 0.05)], (0, 0.01, 1.79), n=8)
    for i in range(8):
        t = i / 7
        ball("wine", (0, 0.03 + 0.3 * t, 1.86 + 0.07 * math.sin(t * 2.4) - 0.36 * t * t), (0.03 + 0.03 * math.sin(t * PI), 0.075, 0.062 - 0.02 * t), (-0.5 - t, 0, 0), 8)


# --- movement ----------------------------------------------------------------------------------


class Moves(Biped):
    def cape(self, *lifts, sway=0.0):
        for i, lift in enumerate(lifts, 1):
            a = math.radians(lift)
            self.rig.aim(f"cape{i}", (sway * i * 0.4, math.sin(a), -math.cos(a)))

    def skirt(self, front, back):
        for name, lift, face in (("front", front, -1), ("back", back, 1)):
            for i in (1, 2):
                a = math.radians(lift * (0.8 + 0.3 * i))
                self.rig.aim(f"{name}{i}", (0, face * math.sin(a), -math.cos(a)))

    # Loops

    def idle(self, p):
        rig, breath = self.rig, math.sin(p * 2 * PI)
        rig.moved["pelvis"] = (0, 0, -0.035 + 0.008 * breath)
        rig.turn("pelvis", z=-12)
        rig.turn("hips", z=4)
        self.leg("L", (-0.13, 0.1), wide=0.1)
        self.leg("R", (0.13, 0.1), wide=0.14)
        rig.turn("spine", x=4)
        rig.turn("chest", x=2 + 1.5 * breath)
        rig.turn("head", x=-4 - breath, z=12)
        self.arm("R", heading(50, -1.1), heading(8, 0.0 + 0.03 * breath), heading(-14, 0.75 + 0.04 * breath), heading(-90))
        self.arm("L", heading(-75, -1.9), heading(-20, -0.5 + 0.03 * breath))
        self.cape(12, 15 + 2 * breath, 18 + 4 * math.sin(p * 2 * PI - 1), sway=0.05 * math.sin(p * 2 * PI - 0.6))
        self.skirt(5, 6)

    def run(self, p):
        rig = self.rig
        rig.moved["pelvis"] = (0, 0, -0.075 + 0.035 * math.sin(4 * PI * p - 0.75 * PI))
        swing = math.cos(2 * PI * (p - 0.02))
        rig.turn("pelvis", x=8, z=-9 * swing)
        self.run_legs(p, GAIT)
        rig.turn("spine", x=9, z=8 * swing)
        rig.turn("chest", x=5, z=9 * swing)
        rig.turn("head", x=-16, z=-7 * swing)
        self.arm("L", heading(-40, -1.0) + Vector((0, 0.75 * swing + 0.35, 0)), heading(0, 0.35 - 0.35 * swing))
        self.arm("R", heading(120, -1.1) + Vector((0, 0.25 * swing, 0)), heading(75, -0.45), heading(128 + 5 * swing, -0.12 + 0.1 * swing), heading(0, 1))
        wave = 2 * PI * p * 2
        self.cape(48 + 4 * math.sin(wave), 62 + 8 * math.sin(wave - 1.1), 70 + 13 * math.sin(wave - 2.2), sway=0.1 * swing)
        self.skirt(24 + 14 * abs(swing), 30 + 12 * abs(swing))

    # Actions

    def dash(self, p):
        rig, out = self.rig, ease((p - 0.7) / 0.3)
        rig.moved["pelvis"] = (0, 0, mix(-0.17, -0.06, out))
        rig.turn("pelvis", x=mix(24, 8, out))
        self.leg("L", (mix(-0.32, -0.2, out), mix(0.13, 0.1, out)), -6)
        self.leg("R", (mix(0.44, 0.25, out), mix(0.3, 0.16, out)), 55)
        rig.turn("spine", x=mix(20, 8, out))
        rig.turn("chest", x=mix(12, 4, out), z=-14)
        rig.turn("head", x=mix(-42, -14, out), z=14)
        self.arm("L", heading(-150, -0.7), heading(-165, -0.3))
        self.arm("R", heading(140, -0.5), heading(160, -0.15), heading(172, 0.05), heading(0, 1))
        flutter = 6 * math.sin(p * 6 * PI)
        self.cape(76, 84 + flutter, 88 - flutter)
        self.skirt(38, 55)

    def slash(self, begin, end, spins=False, width=1.0):
        """Sweeps the blade from one side to the other. Angles are to the knight's right."""
        way = 1 if end > begin else -1

        def pose(p, frames):
            frame = p * frames
            sweep = ease(min(1, (frame + 0.6) / 4.6))
            rest = ease((frame - (16 if spins else 10)) / (frames - (16 if spins else 10)))
            angle = mix(begin, end, sweep) + way * 8 * ease((frame - 4) / 8)
            rig = self.rig
            if spins:
                rig.turn("root", z=-way * 360 * ease((frame - 2) / 17))
            lead = angle * (1 - rest)
            rig.moved["pelvis"] = (0, 0, mix(-0.09 * width, -0.035, rest))
            self.leg("L", (-0.2, 0.1), wide=0.1)
            self.leg("R", (0.24, 0.12), 12, wide=0.14)
            rig.turn("spine", x=mix(12 * width, 4, rest), z=-lead * 0.22)
            rig.turn("chest", x=mix(7, 2, rest), z=-lead * 0.3)
            rig.turn("head", x=mix(-12, -5, rest), z=lead * 0.42)
            spun = Quaternion((0, 0, 1), math.radians(-way * 360 * ease((frame - 2) / 17))) if spins else Quaternion()
            lag = -way * 26 * (1 - sweep) + way * 16 * sweep
            home = (heading(50, -1.1), heading(8), heading(-14, 0.75), heading(-90))
            struck = (heading(angle * 0.82 + 8, -0.42), heading(angle, -0.2), heading(angle + lag, -0.05), heading(0, 1))
            upper, fore, hand, flat = (spun @ a.normalized().lerp(b.normalized(), rest) for a, b in zip(struck, home))
            self.arm("R", upper, fore, hand, flat)
            away = heading(-100 - angle * 0.25, -0.55).lerp(heading(-75, -1.9), rest)
            self.arm("L", spun @ away, spun @ heading(-70 - angle * 0.4, -0.1).lerp(heading(-20, -0.5), rest))
            self.cape(24, 32, 38, sway=way * 0.35 * (1 - rest))
            self.skirt(12, 14)

        return pose

    def hurt(self, p):
        self.idle(0)
        rig, hit = self.rig, math.sin(PI * min(1, p * 1.0 + 0.25)) if p < 0.75 else 0.0
        rig.turn("spine", x=4 - 24 * hit)
        rig.turn("chest", x=2 - 14 * hit, z=10 * hit)
        rig.turn("head", x=-4 + 26 * hit, z=12)
        self.arm("L", heading(-60, -1.9 + 1.6 * hit), heading(-5, -0.5 + 1.2 * hit))


def main():
    start()
    rig = skeleton(BUILD, CLOTH_BONES)
    for part in (legs, torso, tabard, arms, cape, helmet):
        part()
    moves = Moves(rig, BUILD)
    rig.clip("idle", 120, moves.idle, loops=True, every=4)
    rig.clip("run", GAIT.frames, moves.run, loops=True)
    rig.clip("dash", 16, moves.dash)
    for name, begin, end, frames, spins in (
        ("slash_left", 78, -78, 22, False),
        ("slash_right", -78, 78, 22, False),
        ("finisher", 105, -105, 26, True),
    ):
        pose = moves.slash(begin, end, spins, 1.4 if spins else 1.0)
        rig.clip(name, frames, lambda p, pose=pose, frames=frames: pose(p, frames))
    rig.clip("hurt", 16, moves.hurt)
    finish("knight", rig)


main()
