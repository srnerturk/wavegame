"""The jailer of the palace: a tall man bent by the weight of his chains, his face behind bars of his own. He
swings an anchor and drags to him whoever it catches. The anchor is a model of its own: it leaves his hand."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from biped import *  # noqa: E402,F403

HIP, KNEE, ANKLE = (0.13, 0.0, 0.86), (0.155, -0.03, 0.48), (0.165, 0.0, 0.10)
SHOULDER, ELBOW, WRIST = (0.33, -0.05, 1.45), (0.42, 0.0, 1.11), (0.45, -0.07, 0.78)
BUILD = Build(HIP, KNEE, ANKLE, 0.24, SHOULDER, ELBOW, WRIST, waist=0.93, chest=1.14, neck=1.5, crown=1.95)
GAIT = Gait(speed=2.8, frames=40, stance=0.36, front=-0.31)
# The rules let go of the anchor at frame 54; the haul takes 42 frames.
RELEASE, LENGTH, HAUL = 54, 72, 42
NECK = (0, -0.15, 1.5)
EXTRAS = {
    # His head hangs ahead of his shoulders.
    "head": ("chest", NECK, (0, -0.19, 1.95)),
    "shackle": ("fore_arm.L", (0.45, -0.05, 0.84), (0.45, -0.05, 0.5)),
    "keys": ("hips", (-0.25, -0.09, 0.9), (-0.25, -0.09, 0.6)),
}


# --- shape -------------------------------------------------------------------------------------


def chain(colour, path, links, thick=0.03):
    """Links along path(share), each turned a quarter against the one before."""
    for i in range(links):
        begin, end = Vector(path(i / links)), Vector(path((i + 1) / links))
        long = (end - begin).length
        link = ring(colour, (0, 0, 0), 1, 0.36, n=6, sides=3)
        turn = (end - begin).to_track_quat("Z", "Y").to_matrix().to_4x4() @ Matrix.Rotation(PI / 2 * (i % 2) + 0.5, 4, "Z")
        flat = Matrix.Diagonal((thick, thick, long * 0.52, 1)) @ Matrix.Rotation(PI / 2, 4, "X")
        link.data.transform(Matrix.Translation((begin + end) / 2) @ turn @ flat)


def legs():
    for s, k in SIDES.items():
        on(f"thigh.{s}")
        tube("dark_leather", side(HIP, k), side(KNEE, k), 0.115, 0.08, 8)
        on(f"shin.{s}")
        lathe("dark_steel", [(0.082, 0.08), (0.08, 0.22), (0.1, 0.38), (0.092, 0.47)], (0.16 * k, 0, 0), n=9)
        ball("dark_steel", (0.156 * k, -0.075, 0.485), (0.068, 0.055, 0.08), n=7)
        for z in (0.17, 0.32):
            ring("dead_gold", (0.16 * k, 0, z), 0.092, 0.012, n=9, sides=3)
        on(f"foot.{s}")
        ball("black_steel", (0.165 * k, -0.045, 0.06), (0.085, 0.15, 0.064), n=8)
        on(f"toe.{s}")
        ball("dark_steel", (0.165 * k, -0.165, 0.045), (0.074, 0.08, 0.048), n=7)


def coat():
    """A long coat in strips. Below the knee a strip follows the leg it hangs over."""
    strips = 9
    for i in range(strips):
        middle = 2 * PI * (i + 0.5) / strips - PI / 2
        long = (0.62, 0.52, 0.66, 0.56)[i % 4]

        def shape(u, v, middle=middle, long=long):
            a = middle + (u - 0.5) * 2 * PI / strips * 1.22
            wide = 0.205 + 0.13 * v + 0.012 * (i % 2)
            point = 0.1 * (1 - abs(u - 0.5) * 2) * (v > 0.99)
            return wide * math.cos(a), wide * 0.86 * math.sin(a), 0.98 - long * v - point

        on("hips")
        strip = sheet("plum_tile" if i % 2 else "violet_dark", shape, 2, 4, 0.02)

        def share(place):
            if place.z > 0.86:
                return {"hips": 1.0}
            follow = min(0.75, (0.86 - place.z) * 1.7)
            left = min(1.0, max(0.0, 0.5 + place.x / 0.2))
            return {"hips": 1 - follow, "thigh.L": follow * left, "thigh.R": follow * (1 - left)}

        weigh(strip, share)


def torso():
    on("spine")
    lathe("violet_dark", [(0.205, 0.92), (0.2, 1.02), (0.235, 1.16)], (0, 0, 0), scale=(1, 0.84, 1), n=12)
    lathe("black_steel", [(0.215, -0.045), (0.232, 0), (0.215, 0.045)], (0, 0, 0.955), scale=(1, 0.88, 1), n=12)
    box("dead_gold", (0.04, -0.205, 0.955), (0.11, 0.035, 0.11), bevel=0.012)
    on("chest")
    # The back is a hump; the ribs are a cage of iron bands.
    ball("plum_tile", (0, 0.015, 1.31), (0.275, 0.225, 0.225), (0.3, 0, 0), n=12)
    lathe("dark_steel", [(0.232, 1.1), (0.255, 1.12), (0.255, 1.17), (0.24, 1.19)], (0, 0, 0), scale=(1, 0.84, 1), n=12)


def wrapped_chains():
    """Two loops across the body and a heavy coil over the back: what he is known by from afar."""

    def loop(tilt, k):
        def path(share):
            a = 2 * PI * share
            z = 1.285 + tilt * math.cos(a) * k
            wide = 0.285 if z > 1.2 else 0.27
            return wide * math.cos(a), 0.01 + (0.245 if math.sin(a) < 0 else 0.25) * math.sin(a), z

        return path

    on("chest")
    chain("steel", loop(0.185, 1), 16, 0.046)
    chain("steel", loop(0.17, -1), 16, 0.046)
    for i in range(2):

        def coil(share, i=i):
            a = 2 * PI * share + 0.3 * i
            return 0.02 + (0.235 - 0.035 * i) * math.cos(a), 0.27 + 0.055 * i - 0.05 * math.sin(a), 1.25 + (0.25 - 0.035 * i) * math.sin(a)

        chain("steel", coil, 14, 0.05)
    on("shackle")
    chain("steel", lambda share: (0.45, -0.05, 0.84 - 0.38 * share), 5, 0.04)
    on("keys")
    ring("dead_gold", (-0.25, -0.09, 0.8), 0.075, 0.012, (0, PI / 2, 0.3), n=10, sides=4)
    for a, long in ((-0.45, 0.16), (0.0, 0.2), (0.45, 0.15)):
        top = Vector((-0.25, -0.09 + 0.07 * math.sin(a), 0.8 - 0.07 * math.cos(a)))
        end = top + Vector((-0.02, math.sin(a) * long, -math.cos(a) * long))
        tube("dead_gold", top, end, 0.012, 0.012, 4)
        box("dead_gold", end + Vector((0, 0.022, 0.012)), (0.014, 0.05, 0.035), (a, 0, 0), 0)


def arms():
    for s, k in SIDES.items():
        on(f"upper_arm.{s}")
        ball("plum_tile", (0.325 * k, -0.04, 1.44), (0.125, 0.125, 0.12), n=8)
        tube("violet_dark", side(SHOULDER, k), side(ELBOW, k), 0.092, 0.072, 8)
        on(f"fore_arm.{s}")
        # Bare arms, bandaged up to the elbow, and iron cuffs that nobody ever took off.
        tube("marble_pale", side(ELBOW, k), side(WRIST, k), 0.07, 0.058, 8)
        way = Vector(side(WRIST, k)) - Vector(side(ELBOW, k))
        turn = way.to_track_quat("Z", "Y").to_euler()
        for i in range(2):
            ring("marble", Vector(side(ELBOW, k)) + way * (0.2 + 0.24 * i), 0.066, 0.012, turn, n=8, sides=3)
        lathe("dark_steel", [(0.078, 0.22), (0.092, 0.235), (0.092, 0.3), (0.078, 0.315)], side(ELBOW, k), turn, n=9, sharp=30)
        on(f"hand.{s}")
        x, z = WRIST[0] * k, WRIST[2]
        ball("marble_pale", (x, -0.115, z), (0.074, 0.075, 0.066), n=8)
        for i in range(4):
            tube("marble_pale", (x + (0.045 - 0.03 * i), -0.165, z + 0.035), (x + (0.045 - 0.03 * i), -0.17, z - 0.035), 0.019, 0.016, 5)


def helm():
    """An iron cowl drawn to a crooked peak, with prison bars where the face should be."""
    on("head")
    y = -0.19
    lathe("dark_steel", [(0.30, 1.42), (0.225, 1.52), (0.185, 1.62), (0.19, 1.75), (0.165, 1.86), (0.105, 1.95)], (0, y, 0), scale=(1, 1.08, 1), n=12, sharp=30)
    tube("dark_steel", (0, y, 1.93), (0, y + 0.06, 2.03), 0.108, 0.06, 9)
    lathe("dark_steel", [(0.062, 0), (0.0005, 0.17)], (0, y + 0.055, 2.02), (-0.95, 0, 0), n=9)
    ring("dead_gold", (0, y, 1.425), 0.3, 0.017, scale=(1, 1.08, 1), n=14, sides=4)
    ring("dead_gold", (0, y, 1.88), 0.163, 0.014, scale=(1, 1.08, 1), n=12, sides=4)
    front = y - 0.165
    ball("black", (0, front, 1.70), (0.125, 0.065, 0.135), n=10)
    # A frame like the gate of a cell.
    frame = [(-0.115, 1.575), (-0.13, 1.74), (-0.08, 1.835), (0, 1.865), (0.08, 1.835), (0.13, 1.74), (0.115, 1.575), (-0.115, 1.575)]
    for (x0, z0), (x1, z1) in zip(frame, frame[1:]):
        tube("dead_gold", (x0, front - 0.03 + 3.2 * x0 * x0, z0), (x1, front - 0.03 + 3.2 * x1 * x1, z1), 0.016, 0.016, 5)
    for x, top in ((-0.075, 1.83), (-0.0, 1.86), (0.075, 1.83)):
        tube("steel", (x, front - 0.055 + 3 * x * x, 1.575), (x, front - 0.055 + 3 * x * x, top), 0.0125, 0.0125, 5)
    for k in (-1, 1):
        ball("eye_hollow", (0.04 * k, front - 0.058, 1.735), (0.021, 0.014, 0.026), n=7)
        # Bolts that hold the cowl shut.
        ball("dead_gold", (0.205 * k, y - 0.02, 1.62), 0.03, n=6)


def anchor():
    """Points up from the grip, like the swords. The two flukes bite, the ring takes the chain."""
    lathe("dark_steel", [(0.021, -0.07), (0.024, 0.07), (0.03, 0.12), (0.034, 0.44), (0.044, 0.49)], n=7)
    ring("steel", (0, 0, -0.115), 0.046, 0.016, (PI / 2, 0, 0), n=10, sides=5)
    ring("dead_gold", (0, 0, 0.075), 0.027, 0.01, n=8, sides=4)
    ring("dead_gold", (0, 0, 0.42), 0.037, 0.013, n=8, sides=4)
    # The stock crosses the arms, as on every real anchor.
    tube("dark_steel", (0, -0.13, 0.13), (0, 0.13, 0.13), 0.019, 0.019, 6)
    for k in (-1, 1):
        ball("dead_gold", (0, 0.145 * k, 0.13), 0.03, n=6)
        bow = [(0, 0.475), (0.1, 0.465), (0.185, 0.41), (0.235, 0.32)]
        for (x0, z0), (x1, z1), r1, r2 in zip(bow, bow[1:], (0.046, 0.042, 0.034), (0.042, 0.034, 0.024)):
            tube("dark_steel", (x0 * k, 0, z0), (x1 * k, 0, z1), r1, r2, 7)
        fluke = [(0.265, 0.2), (0.155, 0.315), (0.225, 0.35), (0.305, 0.365)]
        plate("steel", [(x * k, z) for x, z in fluke], 0.034, bevel=0.008)
    lathe("steel", [(0.044, 0.48), (0.0005, 0.6)], n=5, sharp=5)


# --- movement ----------------------------------------------------------------------------------


REST_ARM = heading(35, -2.4), heading(5, -1.6), heading(0, -0.75)


class Moves(Biped):
    """He drags himself along; only the anchor makes him quick."""

    def hang(self, sway=0.0, back=0.0):
        """The loose end of his shackle and his keys hang straight down, whatever he does."""
        self.rig.aim("shackle", (0.6 * sway, 0.4 * sway + back, -1))
        self.rig.aim("keys", (-0.15 + 0.3 * sway, 0.5 * back + 0.3 * sway, -1))

    def hunch(self, lean=0.0, turn=0.0, look=0.0):
        self.rig.turn("spine", x=13 + lean * 0.5, z=turn * 0.45)
        self.rig.turn("chest", x=15 + lean * 0.5, z=turn * 0.55)
        self.rig.turn("head", x=-17 - lean * 0.7, z=look - turn * 0.8)

    def idle(self, p):
        rig, way = self.rig, 2 * PI * p
        breath = math.sin(way)
        rig.moved["pelvis"] = (0.015 * math.sin(way), 0.03, -0.045 + 0.01 * breath)
        self.stand(0.12, 0.09)
        self.hunch(1.5 * breath, 0, 9 * math.sin(way))
        self.arm("R", *REST_ARM, flat=heading(-90))
        self.arm("L", heading(-30, -2.6), heading(5, -2.0 + 0.1 * breath))
        self.hang(0.12 * math.sin(way + 0.8))

    def run(self, p):
        rig, swing = self.rig, math.cos(2 * PI * (p - 0.02))
        step = math.sin(4 * PI * p - 0.75 * PI)
        rig.moved["pelvis"] = (0.02 * math.sin(2 * PI * p), 0.03, -0.09 + 0.03 * step)
        rig.turn("pelvis", x=5, z=-9 * swing, y=4 * swing)
        self.run_legs(p, GAIT)
        self.hunch(8 + 2 * step, 12 * swing, 0)
        self.arm("R", heading(35, -2.2) + Vector((0, -0.5 * swing, 0)), heading(5, -1.3 + 0.2 * swing), heading(0, -0.4 + 0.15 * step), heading(-90))
        self.arm("L", heading(-30, -2.4) + Vector((0, 1.1 * swing, 0)), heading(0, -1.5 - 0.5 * swing))
        self.hang(0.35 * swing, 0.25)

    def attack(self, p):
        """Two rounds overhead, ever faster, and then the arm throws straight ahead."""
        rig, t, floor = self.rig, p * LENGTH, BUILD.ankle[2]
        up = ease(t / 9)
        throw = ease((t - 45) / (RELEASE - 45))
        after = ease((t - RELEASE) / 9)
        spin = min(1.0, max(0.0, (t - 7) / (RELEASE - 7)))
        around = 800 * (1 - spin**1.45)
        turning, thrown = up * (1 - throw), throw
        a = math.radians(around)
        rig.moved["pelvis"] = (0.03 * math.sin(a) * turning, 0.03 + 0.07 * turning - 0.24 * thrown, -0.045 + 0.03 * turning - 0.13 * thrown - 0.05 * after)
        rig.turn("pelvis", z=-16 * turning + 14 * thrown)
        self.leg("L", (-0.12 - 0.1 * up - 0.24 * thrown, floor), wide=0.1)
        self.leg("R", (0.12 + 0.1 * up + 0.1 * thrown, floor + 0.05 * thrown), 30 * thrown, wide=0.12)
        self.hunch(-24 * turning + 16 * thrown + 14 * after, -18 * turning + 34 * thrown + 14 * after, 0)
        rig.turned["spine"] = rig.turned["spine"] @ Quaternion((0, 1, 0), math.radians(-6 * math.sin(a) * turning))
        # The hand draws a small circle over his head and the anchor a large one around it.
        shoulder = rig.place("chest", side(SHOULDER, -1))
        away = heading(around)
        rest = shoulder + (REST_ARM[0].normalized() + REST_ARM[1].normalized()) * 0.335
        circle = Vector((shoulder.x * 1.1, -0.04, 2.06)) + away * 0.13
        ahead = shoulder + Vector((0.16, -0.67, 0.02)).lerp(Vector((0.36, -0.45, -0.42)), after)
        place = rest.lerp(circle, up).lerp(ahead, throw)
        self.reach("R", place, Vector((-1, 0.4, -0.3)))
        flying = away + Vector((0, 0, 0.12))
        point = REST_ARM[2].normalized().lerp(flying.normalized(), up)
        point = point.lerp(Vector((0.06, -1, 0.05 - 0.75 * after)).normalized(), ease((t - 50) / 4))
        rig.aim("hand.R", point, UP_FLAT.lerp(heading(-90), 1 - up))
        self.arm("L", heading(-45, -2.4 + 2.3 * turning + 0.9 * thrown), heading(-25 - 40 * thrown, -1.9 + 2.2 * turning + 0.8 * thrown))
        self.hang(0.5 * math.sin(a) * turning, 0.5 * thrown * (1 - after))

    def haul(self, p):
        """Hand over hand: he throws his weight back twice, and is ready again at the end."""
        rig, t, floor = self.rig, p * HAUL, BUILD.ankle[2]
        # 0 is stretched out ahead, 1 is pulled in to the hip.
        right = through([(0, 0.0), (4, 0.0), (15, 1.0), (24, 0.1), (36, 1.0), (HAUL, 1.0)], t)
        left = through([(0, 0.35), (6, 0.0), (15, 0.75), (20, 0.2), (25, 0.0), (36, 0.85), (HAUL, 0.85)], t)
        heave = through([(0, 0.0), (5, -0.1), (15, 1.0), (24, 0.35), (35, 1.1), (HAUL, 0.0)], t)
        done = ease((t - 36) / 6)
        rig.moved["pelvis"] = (0, -0.12 * (1 - done) + 0.24 * heave, -0.13 + 0.05 * done)
        rig.turn("pelvis", x=-7 * heave, z=8 * (1 - done))
        self.leg("L", (mix(-0.34, -0.14, done), floor), wide=0.11)
        self.leg("R", (0.2, floor), wide=0.14)
        self.hunch(14 - 36 * heave - 8 * done, 24 * (1 - done) - 34 * heave * (1 - done), 0)
        for s, k, pull in (("R", -1, right), ("L", 1, left)):
            far = Vector((0.07 * k, -0.86, 1.18))
            near = Vector((0.24 * k, -0.24 if k < 0 else -0.34, 1.0))
            place = far.lerp(near, pull) + Vector((0, 0.24 * heave - 0.05, 0.1 * math.sin(PI * pull)))
            self.reach(s, place, Vector((k, 0.9, -0.2)))
            rig.aim(f"hand.{s}", (-0.15 * k, -1, 0.12))
        self.hang(0.3 * heave, 0.35 * heave)

    def hurt(self, p):
        self.idle(0)
        hit = math.sin(PI * min(1, p + 0.25))
        self.hunch(-46 * hit, -20 * hit, 14 * hit)
        self.arm("R", heading(60, -2.4 + 1.3 * hit), heading(25, -1.6 + 1.2 * hit), heading(10, -0.75 + 0.7 * hit), heading(-90))
        self.arm("L", heading(-55, -2.6 + 1.9 * hit), heading(-20, -2.0 + 2.0 * hit))
        self.hang(0.6 * hit, -0.3 * hit)


UP_FLAT = Vector((0, 0, 1))

start()
rig = skeleton(BUILD, EXTRAS)
for part in (legs, coat, torso, wrapped_chains, arms, helm):
    part()
moves = Moves(rig, BUILD)
rig.clip("idle", 120, moves.idle, loops=True, every=4)
rig.clip("run", GAIT.frames, moves.run, loops=True)
rig.clip("attack", LENGTH, moves.attack)
rig.clip("haul", HAUL, moves.haul)
rig.clip("hurt", 14, moves.hurt)
finish("chain_warden", rig)

start()
anchor()
finish("anchor")

# One link of the chain between his hand and the anchor. It points along the anchor and is 0.2 m long.
start()
ring("steel", (0, 0, 0.1), 0.075, 0.022, turn=(PI / 2, 0, 0), scale=(0.75, 1.65, 1), n=10, sides=5)
finish("anchor_link")
