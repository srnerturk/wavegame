"""The second boss: a duellist who led his army to wait for a dawn that never came, and froze with it.
Slim black plate under frost, a sun on his helm with half of its rays snapped off, a long torn cape
and a narrow sword with an edge of ice."""
import os
import random
import sys
from dataclasses import replace

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from biped import *  # noqa: E402,F403

HIP, KNEE, ANKLE = (0.13, 0.0, 1.10), (0.15, -0.03, 0.62), (0.16, 0.0, 0.11)
SHOULDER, ELBOW, WRIST = (0.31, 0.0, 1.69), (0.40, 0.03, 1.36), (0.44, -0.05, 1.03)
BUILD = Build(HIP, KNEE, ANKLE, 0.27, SHOULDER, ELBOW, WRIST, waist=1.2, chest=1.42, neck=1.82, crown=2.3)
GAIT = Gait(speed=4.6, frames=30, stance=0.28, front=-0.32)
CAPE_TOP, CAPE_LONG = 1.75, 1.42
CAPE_JOINTS = [(0.2, 1.72), (0.27, 1.40), (0.33, 1.06), (0.40, 0.70), (0.47, 0.34)]
EXTRAS = {
    f"cape{i + 1}": (f"cape{i}" if i else "chest", (0, *CAPE_JOINTS[i]), (0, *CAPE_JOINTS[i + 1])) for i in range(4)
} | {"tabard": ("hips", (0, -0.19, 1.16), (0, -0.21, 0.72))}

chance = random.Random(4)


# --- shape -------------------------------------------------------------------------------------


def frosted(part, share):
    """Pales a part where frost has settled. share(place, normal) runs from 0 to 1."""
    snow = PALETTE["snow"][1]
    colours = part.data.color_attributes["Color"].data
    for vertex in part.data.vertices:
        s = min(1, max(0, share(vertex.co, vertex.normal)))
        colours[vertex.index].color = (*(mix(c, w, s) for c, w in zip(colours[vertex.index].color, snow)), 1)
    return part


def from_above(_place, normal):
    return (normal.z - 0.55) * 1.3


def shard(colour, at, radius, tall, way):
    turn = Vector(way).to_track_quat("Z", "Y").to_euler()
    lathe(colour, [(radius * 0.8, -tall * 0.1), (radius, tall * 0.35), (radius * 0.6, tall * 0.7), (0.0005, tall)], at, turn, n=5, sharp=5)


def icicle(at, long, radius=0.022):
    lathe("icicle", [(radius, 0.015), (radius * 0.7, -long * 0.4), (0.0005, -long)], at, n=5)


def along(begin, end):
    return (Vector(end) - Vector(begin)).to_track_quat("Z", "Y").to_euler()


def legs():
    for s, k in SIDES.items():
        hip, knee, ankle = (side(p, k) for p in (HIP, KNEE, ANKLE))
        on(f"thigh.{s}")
        tube("mail", hip, knee, 0.098, 0.07, 8)
        sheet("black_steel", lambda u, v: (k * (0.137 + 0.018 * v) + (0.112 - 0.028 * v) * math.sin((u - 0.5) * 3.4), -0.012 * v - (0.115 - 0.025 * v) * math.cos((u - 0.5) * 3.4), 1.03 - 0.3 * v), 6, 2, 0.014)
        on(f"shin.{s}")
        lathe("black_steel", [(0.052, 0.0), (0.056, 0.12), (0.082, 0.32), (0.07, 0.43)], ankle, along(ankle, knee), n=9)
        # A ridge along the shin, and a pointed guard over the knee.
        plate("steel", [(-0.035, 0.12), (-0.088, 0.40), (-0.1, 0.62), (-0.06, 0.62), (-0.05, 0.40)], 0.022, (0.156 * k, 0, 0.03), (0, 0, PI / 2), 0.005)
        lathe("steel", [(0.074, -0.05), (0.082, 0.02), (0.05, 0.09), (0.0005, 0.15)], (0.15 * k, -0.045, 0.615), (0.16, 0, 0), (1, 0.85, 1), n=8, sharp=30)
        on(f"foot.{s}")
        lathe("black_steel", [(0.066, -0.075), (0.07, -0.02), (0.06, 0.04)], (0.16 * k, 0.012, 0.08), n=8)
        for i in range(2):
            ball("black_steel", (0.16 * k, -0.055 - 0.06 * i, 0.062 - 0.012 * i), (0.066, 0.075, 0.056 - 0.008 * i), n=8)
        on(f"toe.{s}")
        lathe("steel", [(0.058, 0), (0.046, 0.06), (0.0005, 0.17)], (0.16 * k, -0.145, 0.036), (PI / 2, 0, 0), (1, 0.55, 1), n=8)


def torso():
    on("hips")
    lathe("mail", [(0.205, 0.94), (0.19, 1.06), (0.165, 1.2)], scale=(1, 0.84, 1), n=12)
    for i in range(3):
        low = 1.14 - 0.065 * i
        r = 0.186 + 0.022 * i
        lathe("black_steel", [(r + 0.022, low - 0.05), (r + 0.012, low), (r - 0.012, low + 0.035)], scale=(1, 0.86, 1), n=14)
    ring("steel", (0, 0, 0.962), 0.25, 0.009, scale=(1, 0.86, 1), n=14, sides=4)
    on("spine")
    lathe("black_steel", [(0.158, 1.17), (0.155, 1.26), (0.18, 1.42)], scale=(1, 0.82, 1), n=14)
    ring("dead_gold", (0, 0, 1.19), 0.163, 0.016, scale=(1, 0.86, 1), n=14, sides=4)
    on("chest")
    frosted(lathe("black_steel", [(0.182, 1.38), (0.222, 1.5), (0.246, 1.6), (0.23, 1.69), (0.15, 1.77), (0.1, 1.8)], scale=(1, 0.8, 1), n=16, sharp=45), from_above)
    # The breastplate is drawn to a keel, and carries a sun that is only half risen.
    lathe("steel", [(0.012, -0.17), (0.02, 0.0), (0.012, 0.15)], (0, -0.196, 1.54), (0.1, 0, 0), n=4, sharp=5)
    box("dead_gold", (0, -0.212, 1.555), (0.2, 0.012, 0.016), (0.1, 0, 0), 0)
    for i in range(5):
        a = PI * (i + 0.5) / 5
        long = 0.045 if i % 2 else 0.06
        box("dead_gold", (0.085 * math.cos(a), -0.212, 1.565 + 0.085 * math.sin(a)), (long, 0.012, 0.015), (0, -a, 0), 0)
    lathe("dead_gold", [(0.045, -0.006), (0.045, 0.006)], (0, -0.211, 1.565), (PI / 2, 0, 0), n=10, arc=(0, PI))
    lathe("steel", [(0.17, 1.735), (0.15, 1.8), (0.158, 1.88)], (0, -0.01, 0), scale=(1, 0.92, 1), n=14)


def tabard():
    on("tabard")

    def cloth(u, v):
        a = (u - 0.5) * 2
        torn = (0.0, 0.13, 0.03, 0.17, 0.05, 0.11, 0.0)[round(u * 6)]
        return a * (0.085 + 0.035 * v), -0.2 - 0.035 * v + 0.03 * a * a, 1.17 - (0.56 - torn) * v

    frosted(sheet("night_cloth", cloth, 6, 5, 0.014), lambda place, _n: (0.80 - place.z) / 0.14)


def arms():
    for s, k in SIDES.items():
        shoulder, elbow, wrist = (Vector(side(p, k)) for p in (SHOULDER, ELBOW, WRIST))
        on(f"upper_arm.{s}")
        tube("mail", shoulder, elbow, 0.072, 0.056, 8)
        for i, r in enumerate((0.175, 0.150, 0.122)):
            tilt = 0.5 + 0.17 * i
            at = (k * (0.335 + 0.035 * i), 0, 1.735 - 0.07 * i)
            frosted(lathe("black_steel", [(r, -0.045), (r * 0.96, 0.0), (r * 0.7, 0.06), (0.0005, 0.085)], at, (0, k * tilt, 0), n=12), from_above)
            ring("steel", Vector(at) - Vector((k * math.sin(tilt), 0, math.cos(tilt))) * 0.043, r, 0.008, (0, k * tilt, 0), n=12, sides=4)
        # The upper lame ends in a wing that points up and out.
        plate("black_steel", [(0.0, -0.05), (0.17, -0.03), (0.33, 0.25), (0.13, 0.11), (0.0, 0.08)], 0.035, (0.31 * k, 0, 1.78), (0, 0, 0 if k > 0 else PI), 0.008)
        ball("snow", (0.30 * k, 0.0, 1.835), (0.12, 0.125, 0.036), (0, k * 0.35, 0), n=8)
        for x, y, long in ((0.50, 0.02, 0.19), (0.47, -0.11, 0.13), (0.46, 0.12, 0.14)):
            icicle((x * k, y, 1.625), long, 0.023)
        on(f"fore_arm.{s}")
        ball("black_steel", elbow, 0.068, n=8)
        lathe("steel", [(0.06, 0), (0.045, 0.03), (0.0005, 0.12)], elbow + Vector((0.045 * k, 0.03, 0)), Vector((k, 0.7, 0.1)).to_track_quat("Z", "Y").to_euler(), n=7, sharp=25)
        for y, long in ((0.075, 0.15), (0.02, 0.1)):
            icicle(elbow + Vector((0.03 * k, y, -0.04)), long, 0.017)
        lathe("black_steel", [(0.054, 0.03), (0.06, 0.12), (0.066, 0.2), (0.094, 0.315)], elbow, along(elbow, wrist), n=10)
        ring("steel", elbow.lerp(wrist, 0.92), 0.092, 0.009, along(elbow, wrist), n=10, sides=4)
        on(f"hand.{s}")
        ball("mail", wrist + Vector((0, -0.055, 0)), (0.066, 0.085, 0.072), n=8)
        box("black_steel", wrist + Vector((k * 0.014, -0.068, 0.052)), (0.112, 0.115, 0.04), bevel=0.012)


def growth():
    """Ice that has grown out of his left shoulder and his back while he waited."""
    on("chest")
    for x, y, z, tall, r in ((0.2, 0.13, 1.72, 0.44, 0.055), (0.29, 0.1, 1.70, 0.33, 0.045), (0.1, 0.16, 1.70, 0.30, 0.045)):
        shard("ice" if x == 0.2 else "ice_pale", (x, y, z), r, tall, (x * 1.9, 0.55, 1))


def cape():
    lengths = [1.0, 0.86, 0.97, 0.78, 0.92, 1.0, 0.83, 0.95, 0.72, 0.9, 1.0, 0.8, 0.94, 0.88, 1.0]

    def shape(u, v):
        a = (u - 0.5) * 2
        wide = 0.27 + 0.27 * v
        fold = 0.032 * math.sin(u * PI * 7) * min(1, v * 1.6)
        hem = mix(1.0, lengths[round(u * 14)], max(0, (v - 0.55) / 0.45))
        return a * wide, 0.185 + 0.05 * (1 - a * a) + 0.23 * v**1.3 + fold, CAPE_TOP - CAPE_LONG * v * hem

    def share(place):
        v = (CAPE_TOP - place.z) / (CAPE_TOP - 0.34) * 4
        if v < 0.25:
            return {"chest": 1 - v * 2, "cape1": v * 2}
        joint = min(3, max(1, round(v)))
        s = ease((v - joint + 0.4) / 0.8)
        return {f"cape{joint}": 1 - s, f"cape{joint + 1}": s}

    on("chest")
    cloth = sheet("night_cloth", shape, 14, 14, 0.016)
    frosted(cloth, lambda place, _n: (0.74 - place.z) / 0.5 + 0.12 * math.sin(place.x * 31))
    weigh(cloth, share)
    for u in (0, 2, 5, 7, 10, 12, 14):
        icicle(shape(u / 14, 1.0), 0.13, 0.02)
        weigh(parts()[-1], share)
    # Snow lies where the cape leaves the collar.
    on("chest")
    ball("snow", (0, 0.13, 1.765), (0.21, 0.08, 0.042), n=10)
    for k in (-1, 1):
        lathe("dead_gold", [(0.045, 0), (0.035, 0.018), (0.0005, 0.026)], (0.165 * k, -0.135, 1.70), (PI / 2 - 0.5, 0, k * 0.5), n=8)


def helm():
    on("head")
    lathe("mail", [(0.12, 1.78), (0.135, 1.92)], n=10)
    frosted(lathe("black_steel", [(0.158, 1.85), (0.172, 1.95), (0.176, 2.1), (0.168, 2.2), (0.128, 2.3), (0.06, 2.37), (0.0005, 2.4)], (0, -0.01, 0), scale=(1, 1.1, 1), n=16, sharp=45), from_above)
    ring("steel", (0, -0.01, 1.86), 0.162, 0.014, scale=(1, 1.1, 1), n=16, sides=4)

    def face(grow, low, high, wide, keel):
        """A plate around the front of the helm, drawn forward to an edge in the middle."""
        def shape(u, v):
            a = (u - 0.5) * 2 * wide
            r = grow + keel * max(0, 1 - abs(a) / 0.8)
            return r * math.sin(a), -0.01 - r * 1.1 * math.cos(a), mix(low, high, v)

        return shape

    sheet("black_steel", face(0.184, 1.83, 2.055, 1.25, 0.05), 12, 2, 0.014)
    sheet("steel", face(0.19, 2.105, 2.15, 1.35, 0.052), 12, 1, 0.016)
    sheet("black", face(0.174, 2.03, 2.12, 1.2, 0.03), 12, 1, 0.006)
    sheet("eye_frost", face(0.186, 2.071, 2.090, 0.72, 0.034), 8, 1, 0.006)
    # One upright edge from the brow down, and upright slots to breathe through.
    box("steel", (0, -0.27, 1.945), (0.02, 0.018, 0.23), (0, 0, 0), 0.006)
    for k in (-1, 1):
        for i in range(2):
            a = 0.36 + 0.24 * i
            r = 0.193 + 0.05 * max(0, 1 - a / 0.8)
            box("black", (k * r * math.sin(a), -0.01 - r * 1.1 * math.cos(a), 1.94), (0.016, 0.014, 0.1 - 0.02 * i), (0, 0, k * a), 0)
        lathe("dead_gold", [(0.042, 0), (0.034, 0.02), (0.0005, 0.03)], (k * 0.178, -0.02, 2.08), (0, k * PI / 2, 0), n=8)


def larger_head():
    """Big enough to be the first thing one sees from above."""
    for part in parts():
        if part.vertex_groups.keys() == ["head"]:
            part.data.transform(Matrix.Translation((0, 0, 1.84)) @ Matrix.Scale(1.12, 4) @ Matrix.Translation((0, 0, -1.84)))


def crest():
    """A rising sun behind the helm. On his right the rays have snapped off."""
    on("head")
    middle = Vector((0, 0.06, 2.2))
    band = [(0.215 * math.cos(a), 0.215 * math.sin(a)) for a in (PI * (i / 14 * 1.16 - 0.08) for i in range(15))]
    inner = [(x * 0.8, z * 0.8) for x, z in reversed(band)]
    plate("dead_gold", band + inner, 0.03, middle, bevel=0)
    for i in range(9):
        a = PI * (i / 8 * 1.08 - 0.04)
        whole_ray = i <= 4
        long = (0.27 if i % 2 == 0 else 0.19) if whole_ray else (0.075, 0.035, 0.09, 0.05)[i - 5]
        wide = 0.036 if i % 2 == 0 else 0.028
        if whole_ray:
            outline = [(0.2, -wide), (0.2 + long, 0), (0.2, wide)]
        else:
            tip = wide * (1 - long / 0.27)
            outline = [(0.2, -wide), (0.2 + long, -tip), (0.2 + long * 0.45, 0), (0.2 + long * 1.25, tip), (0.2, wide)]
        c, s = math.cos(a), math.sin(a)
        plate("dead_gold", [(x * c - z * s, x * s + z * c) for x, z in outline], 0.026, middle, bevel=0)
    for x, z, long in ((-0.2, 0.07, 0.13), (-0.13, 0.13, 0.09), (0.215, -0.03, 0.12)):
        icicle(middle + Vector((x, 0.0, z)), long, 0.017)


def sword():
    on("hand.R")
    x, y, z = side(WRIST, -1)

    def ahead(part):
        """Made pointing up from the fist, held pointing forward."""
        part.data.transform(Matrix.Translation((x, y - 0.055, z)) @ Matrix.Rotation(PI / 2, 4, "X"))

    ahead(lathe("dark_leather", [(0.018, -0.13), (0.023, 0.0), (0.019, 0.1)], n=7))
    ahead(lathe("dead_gold", [(0.0005, -0.2), (0.034, -0.165), (0.02, -0.125)], n=6, sharp=20))
    for k in (-1, 1):
        ahead(tube("black_steel", (0, 0, 0.105), (0.13 * k, 0, 0.125), 0.021, 0.015, 6))
        ahead(lathe("steel", [(0.018, 0), (0.024, 0.02), (0.0005, 0.085)], (0.125 * k, 0, 0.124), (0, k * 1.0, 0), n=5, sharp=20))
    ahead(ball("ice", (0, 0, 0.112), (0.034, 0.034, 0.034), n=7))
    # The steel is dark. What cuts is the ice along both edges.
    ahead(blade("ice_pale", [(0.04, 0.13), (0.05, 0.22), (0.046, 0.95), (0.034, 1.2), (0.0005, 1.42)], 0.008))
    ahead(blade("dark_steel", [(0.03, 0.12), (0.027, 0.7), (0.0005, 1.24)], 0.017))
    for h, k in ((0.3, 1), (0.52, -1)):
        shard("ice", (x + 0.04 * k, y - 0.055 - h, z), 0.017, 0.09, (k, -1.1, 0))


# --- movement ----------------------------------------------------------------------------------


@dataclass(frozen=True)
class Reach:
    """An arm that puts its wrist on a point."""

    wrist: tuple
    elbow_out: tuple


@dataclass(frozen=True)
class Pose:
    """One moment of the whole body. Turns are (x, y, z) degrees, as Rig.turn takes them.
    A foot is (y on the floor, height above it, tilt, how far out)."""

    pelvis: tuple = (0.0, 0.02, -0.07)
    hips: tuple = (2.0, 0.0, 9.0)
    spine: tuple = (3.0, 0.0, 4.0)
    chest: tuple = (2.0, 0.0, 5.0)
    head: tuple = (-3.0, 0.0, -17.0)
    left: tuple = (0.27, 0.0, 0.0, 0.10)
    right: tuple = (-0.23, 0.0, 0.0, 0.06)
    sword_arm: object = (heading(38, -1.0), heading(6, -0.25))
    sword: object = heading(-8, 0.42)
    flat: object = heading(-90)
    free_arm: object = (heading(-120, -1.7), heading(-75, -1.3))
    cape: tuple = (12.0, 13.0, 15.0, 17.0)
    sway: float = 0.0
    tabard: float = 5.0


GUARD = Pose()
NUMBERS = ("pelvis", "hips", "spine", "chest", "head", "left", "right", "cape")
ARMS = {s: [f"{bone}.{s}" for bone in ("upper_arm", "fore_arm", "hand")] for s in SIDES}


def smooth(s):
    return ease(s)


def steady(s):
    return s


def gather(s):
    """Starts slowly and arrives at full speed: a blow."""
    return s**1.8


def settle(s):
    """Leaves at full speed and comes to rest."""
    return 1 - (1 - s) ** 1.8


def way(direction):
    return Vector(direction).normalized()


class Moves(Biped):
    def show(self, a, b=None, share=0.0):
        """The body between two poses. Arms turn in their joints, so a blade travels along an arc."""
        b = b or a
        rig = self.rig
        for name in NUMBERS:
            value = tuple(mix(p, q, share) for p, q in zip(getattr(a, name), getattr(b, name)))
            if name == "pelvis":
                rig.moved["pelvis"] = value
            elif name == "hips":
                rig.turn("pelvis", *value)
            elif name in ("spine", "chest", "head"):
                rig.turn(name, *value)
            elif name in ("left", "right"):
                y, height, tilt, wide = value
                self.leg(name[0].upper(), (y - rig.moved["pelvis"][1], BUILD.ankle[2] + height), tilt, wide)
            else:
                sway = mix(a.sway, b.sway, share)
                for i, lift in enumerate(value, 1):
                    r = math.radians(lift)
                    rig.aim(f"cape{i}", (sway * i * 0.3, math.sin(r), -math.cos(r)))
        lift = math.radians(mix(a.tabard, b.tabard, share))
        rig.aim("tabard", (0, -math.sin(lift), -math.cos(lift)))
        self.hold(a)
        begin = {bone: rig.turned[bone].copy() for s in SIDES for bone in ARMS[s]}
        self.hold(b)
        for bone, turn in begin.items():
            rig.turned[bone] = turn.slerp(rig.turned[bone], share)

    def hold(self, pose):
        for s, arm in (("R", pose.sword_arm), ("L", pose.free_arm)):
            if isinstance(arm, Reach):
                self.reach(s, arm.wrist, arm.elbow_out)
            else:
                self.arm(s, way(arm[0]), way(arm[1]))
        self.rig.aim("hand.R", pose.sword, pose.flat)

    def play(self, keys, frames, shiver=None):
        """keys: (frame, pose, how it gets there). shiver is (from, to, degrees)."""

        def pose(p):
            t = p * frames
            for (t0, a, _), (t1, b, how) in zip(keys, keys[1:]):
                if t <= t1:
                    self.show(a, b, how((t - t0) / (t1 - t0)))
                    break
            else:
                self.show(keys[-1][1])
            if shiver and shiver[0] < t < shiver[1]:
                x = Quaternion((0, 0, 1), math.radians(shiver[2] * math.sin(t * 2.3)))
                self.rig.turned["upper_arm.R"] = x @ self.rig.turned["upper_arm.R"]

        return pose

    # Loops

    def idle(self, p):
        breath, later = math.sin(2 * PI * p), math.sin(2 * PI * p - 0.9) + math.sin(0.9)
        self.show(replace(
            GUARD,
            pelvis=(0.0, 0.02 + 0.012 * breath, -0.07 + 0.01 * breath),
            chest=(2.0 + 1.5 * breath, 0.0, 5.0),
            head=(-3.0 - breath, 0.0, -17.0),
            sword=heading(-8 + 4 * breath, 0.42 + 0.05 * later),
            cape=(12.0, 13.0 + breath, 15.0 + 1.5 * later, 17.0 + 2.5 * later),
        ))

    def run(self, p):
        rig, swing = self.rig, math.cos(2 * PI * (p - 0.02))
        wave = 4 * PI * p
        self.show(replace(
            GUARD,
            pelvis=(0.0, 0.0, -0.11 + 0.035 * math.sin(4 * PI * p - 0.75 * PI)),
            hips=(8.0, 0.0, -9.0 * swing),
            spine=(9.0, 0.0, 8.0 * swing),
            chest=(6.0, 0.0, 8.0 * swing),
            head=(-15.0, 0.0, -7.0 * swing),
            sword_arm=(heading(125, -1.15) + Vector((0, 0.22 * swing, 0)), heading(80, -0.75)),
            sword=heading(140 + 5 * swing, -0.02 + 0.08 * swing),
            flat=heading(0, 1),
            free_arm=(heading(-35, -1.1) + Vector((0, 0.7 * swing + 0.3, 0)), heading(-5, 0.1 - 0.35 * swing)),
            cape=(34.0 + 3 * math.sin(wave), 46.0 + 5 * math.sin(wave - 0.9), 54.0 + 8 * math.sin(wave - 1.8), 60.0 + 12 * math.sin(wave - 2.7)),
            sway=0.12 * swing,
            tabard=22 + 16 * abs(swing),
        ))
        self.run_legs(p, GAIT)


HURT = replace(
    GUARD, pelvis=(0.0, 0.1, -0.09), spine=(-16.0, 0.0, 12.0), chest=(-12.0, 0.0, 16.0), head=(20.0, 6.0, -26.0),
    sword_arm=(heading(80, -0.9), heading(75, -0.5)), sword=heading(98, -0.35), flat=heading(0, 1),
    free_arm=(heading(-95, -0.8), heading(-40, -0.3)), cape=(12.0, 18.0, 30.0, 42.0),
)

# From his right: the blade waits far behind him, level with the shoulder.
RIGHT_BACK = replace(
    GUARD, pelvis=(0.0, 0.14, -0.13), hips=(0.0, 0.0, -18.0), spine=(-2.0, 0.0, -24.0), chest=(-2.0, 0.0, -28.0), head=(0.0, 0.0, 62.0),
    left=(-0.24, 0.0, 0.0, 0.08), right=(0.30, 0.0, 0.0, 0.12),
    sword_arm=(heading(98, -0.05), heading(120, 0.25)), sword=heading(158, 0.32), flat=heading(0, 1),
    free_arm=(heading(-8, -0.35), heading(10, 0.05)), cape=(10.0, 11.0, 13.0, 15.0), sway=-0.12,
)
RIGHT_HELD = replace(RIGHT_BACK, pelvis=(0.0, 0.17, -0.15), chest=(-2.0, 0.0, -32.0), head=(0.0, 0.0, 66.0), sword=heading(164, 0.36))
RIGHT_BLOW = replace(
    GUARD, pelvis=(0.0, -0.24, -0.2), hips=(8.0, 0.0, 10.0), spine=(9.0, 0.0, 10.0), chest=(7.0, 0.0, 14.0), head=(-14.0, 0.0, -32.0),
    left=(0.36, 0.02, 18.0, 0.12), right=(-0.5, 0.0, 0.0, 0.08),
    sword_arm=(heading(22, -0.3), heading(8, -0.25)), sword=heading(2, -0.16), flat=heading(0, 1),
    free_arm=(heading(-125, -0.6), heading(-140, -0.4)), cape=(26.0, 32.0, 36.0, 40.0), sway=0.3, tabard=14.0,
)
RIGHT_THROUGH = replace(
    RIGHT_BLOW, hips=(8.0, 0.0, 22.0), spine=(9.0, 0.0, 20.0), chest=(7.0, 0.0, 26.0), head=(-12.0, 0.0, -62.0),
    sword_arm=(heading(-28, -0.45), heading(-62, -0.35)), sword=heading(-104, -0.18), cape=(20.0, 27.0, 34.0, 40.0), sway=0.5,
)

# Back-handed from his left, blade over the shoulder.
LEFT_BACK = replace(
    GUARD, pelvis=(0.0, 0.06, -0.12), hips=(0.0, 0.0, 26.0), spine=(0.0, 0.0, 24.0), chest=(0.0, 0.0, 28.0), head=(-2.0, 0.0, -72.0),
    sword_arm=(heading(-32, -0.05), heading(-78, 0.3)), sword=heading(-152, 0.42), flat=heading(0, 1),
    free_arm=(heading(-130, -0.9), heading(-110, -0.7)), sway=0.15,
)
LEFT_BLOW = replace(
    GUARD, pelvis=(0.0, -0.2, -0.17), hips=(7.0, 0.0, 8.0), spine=(7.0, 0.0, 2.0), chest=(5.0, 0.0, 0.0), head=(-12.0, 0.0, -8.0),
    left=(0.34, 0.02, 16.0, 0.12), right=(-0.44, 0.0, 0.0, 0.08),
    sword_arm=(heading(12, -0.2), heading(2, -0.15)), sword=heading(-6, -0.08), flat=heading(0, 1),
    free_arm=(heading(-140, -0.7), heading(-150, -0.5)), cape=(24.0, 30.0, 34.0, 38.0), sway=-0.25, tabard=12.0,
)
LEFT_THROUGH = replace(
    LEFT_BLOW, hips=(6.0, 0.0, -10.0), spine=(5.0, 0.0, -14.0), chest=(4.0, 0.0, -18.0), head=(-10.0, 0.0, 40.0),
    sword_arm=(heading(70, -0.12), heading(86, 0.0)), sword=heading(104, 0.08), sway=-0.45,
)

# The point stays on the player while everything behind it coils up.
COILED = replace(
    GUARD, pelvis=(0.0, 0.2, -0.36), hips=(10.0, 0.0, 34.0), spine=(12.0, 0.0, 12.0), chest=(8.0, 0.0, 10.0), head=(-26.0, 0.0, -54.0),
    left=(0.42, 0.0, 0.0, 0.16), right=(-0.26, 0.0, 0.0, 0.06),
    sword_arm=(heading(150, -0.35), heading(12, 0.42)), sword=heading(-2, 0.0), flat=heading(-90),
    free_arm=(heading(-10, -0.3), heading(-2, 0.05)), cape=(24.0, 32.0, 50.0, 70.0), tabard=20.0,
)
COILED_MORE = replace(COILED, pelvis=(0.0, 0.25, -0.40), spine=(14.0, 0.0, 14.0))
THRUST = replace(
    GUARD, pelvis=(0.0, -0.36, -0.36), hips=(16.0, 0.0, 34.0), spine=(12.0, 0.0, 16.0), chest=(10.0, 0.0, 20.0), head=(-34.0, 0.0, -66.0),
    left=(0.50, 0.03, 30.0, 0.10), right=(-0.80, 0.0, 0.0, 0.05),
    sword_arm=(heading(4, -0.02), heading(1, -0.02)), sword=heading(0, -0.04), flat=heading(-90),
    free_arm=(heading(-172, -0.12), heading(-176, 0.1)), cape=(44.0, 56.0, 64.0, 70.0), tabard=30.0,
)
THRUST_HELD = replace(THRUST, pelvis=(0.0, -0.40, -0.37), cape=(34.0, 38.0, 42.0, 46.0))

# The blade drags behind him along the floor before it comes up in a wide bow.
LOW_BEHIND = replace(
    GUARD, pelvis=(0.0, 0.1, -0.30), hips=(10.0, 0.0, -26.0), spine=(14.0, 0.0, -26.0), chest=(12.0, 0.0, -30.0), head=(-24.0, 0.0, 70.0),
    left=(-0.36, 0.0, 0.0, 0.12), right=(0.34, 0.02, 12.0, 0.16),
    sword_arm=(heading(125, -0.8), heading(140, -0.55)), sword=heading(164, -0.30), flat=heading(90, 0.5),
    free_arm=(heading(0, -0.6), heading(25, -0.2)), cape=(16.0, 22.0, 44.0, 70.0), sway=-0.15, tabard=18.0,
)
LOW_HELD = replace(LOW_BEHIND, pelvis=(0.0, 0.13, -0.35), chest=(13.0, 0.0, -35.0), head=(-24.0, 0.0, 75.0), sword=heading(172, -0.26))
PASSING = replace(
    LOW_BEHIND, pelvis=(0.0, -0.04, -0.26), hips=(6.0, 0.0, -8.0), spine=(8.0, 0.0, -10.0), chest=(6.0, 0.0, -12.0), head=(-16.0, 0.0, 28.0),
    left=(0.05, 0.04, 12.0, 0.12), right=(-0.05, 0.06, 0.0, 0.14),
    sword_arm=(heading(80, -0.45), heading(76, -0.25)), sword=heading(86, -0.32), flat=heading(170, 0.3),
    free_arm=(heading(-60, -0.7), heading(-60, -0.4)), cape=(22.0, 30.0, 46.0, 64.0), sway=0.1,
)
RISING = replace(
    GUARD, pelvis=(0.0, -0.22, -0.12), hips=(2.0, 0.0, 6.0), spine=(-2.0, 0.0, 8.0), chest=(-4.0, 0.0, 8.0), head=(-2.0, 0.0, -20.0),
    left=(0.34, 0.03, 26.0, 0.12), right=(-0.46, 0.0, 0.0, 0.10),
    sword_arm=(heading(18, -0.05), heading(8, 0.1)), sword=heading(4, 0.24), flat=heading(-90, -0.45),
    free_arm=(heading(-120, -0.8), heading(-130, -0.5)), cape=(30.0, 38.0, 44.0, 50.0), sway=0.35, tabard=16.0,
)
RISEN = replace(
    RISING, pelvis=(0.0, -0.20, -0.03), hips=(-2.0, 0.0, 16.0), spine=(-8.0, 0.0, 18.0), chest=(-8.0, 0.0, 22.0), head=(4.0, 0.0, -52.0),
    sword_arm=(heading(-20, 0.9), heading(-60, 1.7)), sword=heading(-112, 1.1), cape=(18.0, 26.0, 36.0, 44.0), sway=0.5,
)

SALUTE = replace(
    GUARD, pelvis=(0.0, 0.0, -0.01), hips=(-2.0, 0.0, 6.0), spine=(-7.0, 0.0, 2.0), chest=(-9.0, 0.0, 2.0), head=(-12.0, 0.0, -8.0),
    left=(0.14, 0.0, 0.0, 0.08), right=(-0.08, 0.0, 0.0, 0.06),
    sword_arm=(heading(60, 2.2), heading(20, 6.0)), sword=heading(0, 12.0), flat=heading(0),
    free_arm=(heading(-100, -0.9), heading(-85, -0.6)), cape=(8.0, 10.0, 16.0, 22.0),
)
DRAWN_UP = replace(
    SALUTE, pelvis=(0.0, 0.03, -0.10), spine=(4.0, 0.0, 6.0), chest=(4.0, 0.0, 6.0), head=(4.0, 0.0, -16.0),
    sword_arm=(heading(40, -1.1), heading(-20, 1.6)), sword=heading(0, 9.0), free_arm=GUARD.free_arm,
)
COMMAND = replace(
    GUARD, pelvis=(0.0, -0.18, -0.13), hips=(6.0, 0.0, 16.0), spine=(6.0, 0.0, 10.0), chest=(4.0, 0.0, 14.0), head=(-12.0, 0.0, -38.0),
    left=(0.30, 0.02, 14.0, 0.10), right=(-0.42, 0.0, 0.0, 0.08),
    sword_arm=(heading(6, 0.02), heading(2, 0.06)), sword=heading(0, 0.12), flat=heading(-90),
    free_arm=(heading(-120, -0.7), heading(-135, -0.4)), cape=(30.0, 38.0, 44.0, 48.0), tabard=12.0,
)

STAGGER = replace(
    HURT, pelvis=(0.03, 0.2, -0.16), spine=(-14.0, 6.0, 6.0), chest=(-12.0, 6.0, 6.0), head=(14.0, 8.0, -10.0),
    left=(0.46, 0.0, 0.0, 0.14), right=(-0.12, 0.03, -12.0, 0.08),
    free_arm=(heading(-80, -0.2), heading(-50, 0.2)),
)
KNEELING = replace(
    GUARD, pelvis=(0.0, 0.04, -0.545), hips=(4.0, 0.0, 0.0), spine=(12.0, 0.0, 0.0), chest=(10.0, 0.0, 0.0), head=(4.0, 0.0, 0.0),
    left=(-0.30, 0.0, 0.0, 0.14), right=(0.51, -0.005, 163.0, 0.08),
    sword_arm=Reach((-0.045, -0.62, 1.10), (-1.0, 0.1, -0.5)), sword=(0.0, 0.0, -1.0), flat=(0.0, -1.0, 0.0),
    free_arm=Reach((0.075, -0.60, 1.16), (1.0, 0.1, -0.5)), cape=(16.0, 22.0, 62.0, 86.0), tabard=58.0,
)
FALLING = replace(
    KNEELING, pelvis=(0.0, 0.10, -0.33), spine=(5.0, 0.0, 4.0), chest=(4.0, 0.0, 4.0), head=(0.0, 0.0, -8.0),
    left=(-0.28, 0.0, 0.0, 0.14), right=(0.50, 0.17, 70.0, 0.08),
    sword_arm=(heading(40, 0.35), heading(-15, 1.0)), sword=(0.0, -0.35, -1.0), flat=(0.0, -1.0, 0.35),
    free_arm=(heading(-40, 0.1), heading(20, 0.8)), cape=(8.0, 14.0, 36.0, 58.0), tabard=36.0,
)
SWEPT_OUT = replace(
    GUARD, pelvis=(0.0, 0.0, -0.10), hips=(2.0, 0.0, -4.0), spine=(0.0, 0.0, -10.0), chest=(-2.0, 0.0, -14.0), head=(-4.0, 0.0, 22.0),
    sword_arm=(heading(72, -0.35), heading(84, -0.2)), sword=heading(98, -0.12), flat=heading(0, 1),
    free_arm=(heading(-95, -0.8), heading(-80, -0.5)), cape=(16.0, 22.0, 28.0, 32.0), sway=0.25,
)
PULLED_OUT = replace(
    SWEPT_OUT, pelvis=(0.0, 0.03, -0.36), hips=(4.0, 0.0, 4.0), spine=(6.0, 0.0, 6.0), chest=(5.0, 0.0, 8.0), head=(-4.0, 0.0, -16.0),
    left=(-0.18, 0.0, 0.0, 0.13), right=(0.36, 0.15, 60.0, 0.08),
    sword_arm=(heading(0, -0.1), heading(-40, 0.1)), sword=heading(-62, -0.35), flat=heading(0, 1),
    cape=(12.0, 18.0, 40.0, 60.0), tabard=34.0,
)
ON_KNEES = replace(
    GUARD, pelvis=(0.0, 0.02, -0.55), hips=(0.0, 0.0, 0.0), spine=(2.0, 0.0, 0.0), chest=(2.0, 0.0, 2.0), head=(-8.0, 0.0, 0.0),
    left=(0.47, -0.005, 163.0, 0.16), right=(0.50, -0.005, 163.0, 0.14),
    sword_arm=(heading(60, -1.4), heading(20, -0.7)), sword=heading(10, -0.15), flat=heading(0, 1),
    free_arm=(heading(-75, -1.6), heading(-30, -1.2)), cape=(10.0, 16.0, 58.0, 86.0), tabard=30.0,
)
SINKING = replace(
    ON_KNEES, pelvis=(0.02, 0.12, -0.36), spine=(-4.0, 3.0, 3.0), chest=(-4.0, 3.0, 4.0), head=(4.0, 4.0, -5.0),
    left=(0.47, 0.20, 80.0, 0.15), right=(0.40, 0.20, 80.0, 0.12), cape=(12.0, 18.0, 44.0, 66.0), tabard=20.0,
)
DEAD = replace(
    ON_KNEES, pelvis=(0.0, 0.10, -0.58), hips=(6.0, 0.0, 0.0), spine=(15.0, 4.0, 0.0), chest=(15.0, 5.0, -6.0), head=(24.0, 14.0, 6.0),
    sword_arm=(heading(45, -2.6), heading(25, -2.0)), sword=heading(22, -0.17),
    free_arm=(heading(-40, -4.0), heading(-10, -3.0)), cape=(30.0, 26.0, 56.0, 88.0), tabard=42.0,
)

CLIPS = {
    "cut_right": (57, [(0, GUARD, smooth), (17, RIGHT_BACK, smooth), (27, RIGHT_HELD, smooth), (33, RIGHT_BLOW, gather), (39, RIGHT_THROUGH, settle), (44, RIGHT_THROUGH, smooth), (57, GUARD, smooth)], None),
    "cut_left": (45, [(0, GUARD, smooth), (11, LEFT_BACK, smooth), (15, LEFT_BACK, smooth), (21, LEFT_BLOW, gather), (27, LEFT_THROUGH, settle), (31, LEFT_THROUGH, smooth), (45, GUARD, smooth)], None),
    "lunge": (84, [(0, GUARD, smooth), (18, COILED, smooth), (35, COILED_MORE, smooth), (39, THRUST, gather), (57, THRUST_HELD, settle), (84, GUARD, smooth)], None),
    "crescent": (72, [(0, GUARD, smooth), (22, LOW_BEHIND, smooth), (35, LOW_HELD, smooth), (39, PASSING, gather), (42, RISING, steady), (49, RISEN, settle), (55, RISEN, smooth), (72, GUARD, smooth)], None),
    "roar": (60, [(0, GUARD, smooth), (9, DRAWN_UP, smooth), (19, SALUTE, smooth), (32, SALUTE, smooth), (39, COMMAND, gather), (48, COMMAND, smooth), (60, GUARD, smooth)], (19, 32, 1.5)),
    "kneel": (36, [(0, GUARD, smooth), (14, FALLING, smooth), (24, KNEELING, gather), (36, KNEELING, smooth)], None),
    "rise": (60, [(0, KNEELING, smooth), (8, KNEELING, smooth), (24, PULLED_OUT, smooth), (38, SWEPT_OUT, smooth), (44, SWEPT_OUT, smooth), (60, GUARD, smooth)], None),
    "death": (84, [(0, GUARD, smooth), (10, STAGGER, settle), (24, STAGGER, smooth), (35, SINKING, gather), (42, ON_KNEES, steady), (54, ON_KNEES, smooth), (72, DEAD, gather), (84, DEAD, smooth)], None),
    "hurt": (16, [(0, GUARD, smooth), (4, HURT, settle), (16, GUARD, smooth)], None),
}


start()
rig = skeleton(BUILD, EXTRAS)
for part in (legs, torso, tabard, arms, growth, cape, helm, crest, larger_head, sword):
    part()
moves = Moves(rig, BUILD)
rig.clip("idle", 120, moves.idle, loops=True, every=4)
rig.clip("run", GAIT.frames, moves.run, loops=True)
for name, (frames, keys, shiver) in ({"attack": CLIPS["cut_right"]} | CLIPS).items():
    rig.clip(name, frames, moves.play(keys, frames, shiver))
finish("dawnless_commander", rig)
