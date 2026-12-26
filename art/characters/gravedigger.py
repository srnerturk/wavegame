"""The boss of the prologue: a grumpy, hunched giant who has buried the same knight far too often. Belly first, small
legs, huge hands, a hood caked with earth in which mushrooms have settled, and the shovel that does all of his talking.
The lantern on his belt went out long ago. He is never killed: in "death" he sits down and gives up, "sit_talk" goes on there.

The shovel is a part of the model. It hangs on its own bone in the right hand and both arms are solved to where it is,
so a pose says where the shovel goes and the hands follow. The bone "blade" sits in the middle of its iron."""
import os
import random
import sys
from dataclasses import replace

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from acting import *  # noqa: E402,F403

PALETTE.update({
    "grave_cloth": ("matte", (0.120, 0.132, 0.098)),
    "grave_cloth_dark": ("matte", (0.050, 0.056, 0.042)),
    "caked_earth": ("matte", (0.088, 0.060, 0.036)),
    "earth_dry": ("matte", (0.215, 0.160, 0.100)),
    "sallow": ("matte", (0.440, 0.335, 0.235)),
    "sallow_dark": ("matte", (0.270, 0.190, 0.135)),
    "grizzled": ("matte", (0.440, 0.430, 0.400)),
    "worn_iron": ("metal", (0.360, 0.385, 0.430)),
    "linen": ("matte", (0.300, 0.258, 0.185)),
    "hide": ("matte", (0.105, 0.078, 0.052)),
    "hide_dark": ("matte", (0.052, 0.040, 0.030)),
    "grey_wood": ("matte", (0.175, 0.128, 0.080)),
    "brown_rust": ("metal", (0.165, 0.112, 0.078)),
    "sooty_glass": ("metal", (0.030, 0.036, 0.042)),
})

HIP, KNEE, ANKLE = (0.25, 0.0, 0.90), (0.30, -0.05, 0.53), (0.31, 0.0, 0.16)
SHOULDER, ELBOW, WRIST = (0.54, -0.20, 1.90), (0.84, -0.08, 1.36), (0.90, -0.30, 0.78)
BUILD = Build(HIP, KNEE, ANKLE, 0.42, SHOULDER, ELBOW, WRIST, waist=1.05, chest=1.55, neck=1.98, crown=2.45)
GAIT = Gait(speed=2.4, frames=44, stance=0.40, front=-0.34)

# Where a shaft runs through a closed hand, seen from the wrist.
GRIP = Vector((0, -0.19, -0.115))
KNUCKLES, FINGER_JOINT = Vector((0, -0.255, -0.015)), Vector((0, -0.285, -0.145))


def thumb_line(k):
    """Root, joint and tip of a thumb that lies around a shaft, seen from the wrist."""
    return Vector((-0.115 * k, -0.06, -0.03)), Vector((-0.170 * k, -0.150, -0.105)), Vector((-0.115 * k, -0.225, -0.180))


# The shovel stands beside him while he is built: its handle on top, its iron on the floor, its hollow side ahead.
SHOVEL_TOP = Vector((-1.45, -0.15, 2.30))
SHAFT, IRON, IRON_HALF = 1.50, 0.82, 0.31
IRON_MIDDLE = 1.85
IRON_LIFT = 0.16  # How far the iron bends towards its hollow side over its length.

UPPER_LONG = (Vector(ELBOW) - Vector(SHOULDER)).length
BELLY, BELLY_SIZE = (0, -0.13, 1.17), (0.64, 0.62, 0.50)
LANTERN_AT, KEYS_AT = Vector((0.58, -0.22, 0.93)), Vector((-0.57, -0.24, 0.93))
CAPE_JOINTS = [(0.44, 1.72), (0.52, 1.28), (0.60, 0.86), (0.68, 0.42)]

EXTRAS = {
    # The head hangs ahead of the shoulders.
    "head": ("chest", (0, -0.28, 1.98), (0, -0.34, 2.45)),
    "belly": ("spine", (0, -0.05, 1.28), (0, -0.05, 1.45)),
    "jaw": ("head", (0, -0.40, 2.06), (0, -0.62, 1.96)),
    "brows": ("head", (0, -0.62, 2.27), (0, -0.74, 2.27)),
    "lantern": ("hips", LANTERN_AT, LANTERN_AT - Vector((0, 0, 0.3))),
    "keys": ("hips", KEYS_AT, KEYS_AT - Vector((0, 0, 0.3))),
} | {
    f"cape{i + 1}": (f"cape{i}" if i else "chest", (0, *CAPE_JOINTS[i]), (0, *CAPE_JOINTS[i + 1])) for i in range(3)
}
for letter, sign in SIDES.items():
    at = Vector(side(WRIST, sign))
    EXTRAS[f"fingers.{letter}"] = (f"hand.{letter}", at + KNUCKLES, at + FINGER_JOINT)
    EXTRAS[f"tips.{letter}"] = (f"fingers.{letter}", at + FINGER_JOINT, at + FINGER_JOINT + Vector((0, 0.1, -0.05)))
    root, joint, tip = thumb_line(sign)
    EXTRAS[f"thumb.{letter}"] = (f"hand.{letter}", at + root, at + joint)
    EXTRAS[f"thumb_tip.{letter}"] = (f"thumb.{letter}", at + joint, at + tip)
EXTRAS["shovel"] = ("hand.R", SHOVEL_TOP, SHOVEL_TOP - Vector((0, 0, 0.3)))
EXTRAS["blade"] = ("shovel", SHOVEL_TOP - Vector((0, 0, IRON_MIDDLE)), SHOVEL_TOP - Vector((0, 0, IRON_MIDDLE + 0.2)))

chance = random.Random(11)


# --- shape -------------------------------------------------------------------------------------


def towards(direction):
    return Vector(direction).to_track_quat("Z", "Y").to_euler()


def faded(part, colour, share):
    """Mixes in a second colour. share(place) runs from 0 to 1."""
    other = PALETTE[colour][1]
    colours = part.data.color_attributes["Color"].data
    for vertex in part.data.vertices:
        s = min(1, max(0, share(vertex.co)))
        colours[vertex.index].color = (*(mix(c, w, s) for c, w in zip(colours[vertex.index].color, other)), 1)
    return part


def muddy(part, top, deep=0.35):
    """Earth that has crept up from below."""
    return faded(part, "caked_earth", lambda p: (top - p.z) / deep + 0.22 * math.sin(p.x * 17 + p.y * 11))


def clod(at, size, colour="caked_earth", turn=None):
    size = Vector(size) if hasattr(size, "__len__") else Vector((size, size, size * 0.6))
    verts, faces, n = [], [], 6
    for radius, height in ((0.95, -0.6), (0.85, 0.35), (0.35, 0.95)):
        for i in range(n):
            a, r = 2 * PI * i / n + height, radius * chance.uniform(0.8, 1.15)
            verts.append((r * math.cos(a), r * math.sin(a), height))
    for j in range(2):
        faces += [(j * n + i, j * n + (i + 1) % n, (j + 1) * n + (i + 1) % n, (j + 1) * n + i) for i in range(n)]
    faces += [tuple(range(n)), tuple(2 * n + i for i in range(n))]
    return mesh(colour, verts, faces, at, turn or (0, 0, chance.uniform(0, 3)), size, sharp=25)


def legs():
    for s, k in SIDES.items():
        hip, knee, ankle = (Vector(side(p, k)) for p in (HIP, KNEE, ANKLE))
        on(f"thigh.{s}")
        tube("hide", hip, knee, 0.205, 0.165, 9)
        # A patch on the knee: he has knelt in a lot of graves.
        ball("earth_dry", knee + Vector((0, -0.105, 0.01)), (0.10, 0.07, 0.10), n=7)
        on(f"shin.{s}")
        muddy(lathe("hide_dark", [(0.125, -0.02), (0.135, 0.12), (0.165, 0.26)], ankle, towards(knee - ankle), n=10), 0.42)
        lathe("hide", [(0.165, 0.21), (0.20, 0.24), (0.195, 0.31), (0.15, 0.33)], ankle, towards(knee - ankle), n=10)
        on(f"foot.{s}")
        muddy(ball("hide_dark", (0.32 * k, -0.07, 0.115), (0.165, 0.235, 0.115), n=10), 0.16, 0.14)
        ring("caked_earth", (0.32 * k, -0.09, 0.03), 0.158, 0.03, scale=(1, 1.42, 1), n=10, sides=3)
        on(f"toe.{s}")
        muddy(ball("hide_dark", (0.32 * k, -0.335, 0.105), (0.155, 0.15, 0.105), n=9), 0.15, 0.14)
        clod((0.36 * k, -0.40, 0.165), 0.05)


def belly_point(a, z, out=0.0):
    """A point on the belly: a runs from ahead to his left, in radians."""
    rise = min(0.999, abs(z - BELLY[2]) / BELLY_SIZE[2])
    r = math.sqrt(1 - rise * rise)
    return Vector(((BELLY_SIZE[0] * r + out) * math.sin(a), BELLY[1] - (BELLY_SIZE[1] * r + out) * math.cos(a), z))


def trunk():
    on("hips")
    ball("hide", (0, 0.02, 0.93), (0.43, 0.40, 0.24), n=10)

    def skirt(u, v):
        a = 2 * PI * u
        ragged = 0.07 * (round(u * 18) % 3 == 0) * v + 0.04 * (round(u * 18) % 2) * v
        r = 0.50 + 0.07 * v + 0.02 * math.sin(a * 5) * v
        return r * math.sin(a), -0.07 - r * 0.93 * math.cos(a), 0.92 - 0.30 * v + ragged

    muddy(sheet("grave_cloth_dark", skirt, 18, 2, 0.02), 0.72, 0.25)
    ring("hide_dark", (0, -0.10, 0.90), 0.545, 0.036, (0.05, 0, 0), (1, 0.95, 1.7), n=18, sides=4)
    box("worn_iron", (0, -0.635, 0.875), (0.19, 0.04, 0.15), (0.1, 0, 0), 0.02)
    box("hide_dark", (0, -0.650, 0.875), (0.11, 0.04, 0.07), (0.1, 0, 0), 0.01)
    on("spine")
    lathe("grave_cloth", [(0.50, 1.35), (0.54, 1.55), (0.42, 1.78)], (0, -0.04, 0), scale=(1, 0.82, 1), n=14)
    on("belly")
    ball("linen", BELLY, BELLY_SIZE, n=16)
    # The shirt gives up in the middle: two buttons still fight.
    for z in (1.55, 1.61):
        ball("bone", belly_point(0.0, z, 0.0) + Vector((0, -0.01, 0)), (0.026, 0.014, 0.026), n=6)

    def apron(u, v):
        a = (u - 0.5) * 2
        z = 1.50 - 0.68 * v
        spot = belly_point(a * (0.62 + 0.22 * v), max(z, 1.02), 0.022 + 0.012 * math.sin(u * 14) * v)
        spot.z = z + 0.05 * a * a * (1 - v) + (0.0, 0.03, 0.0, 0.05, 0.02, 0.0, 0.04, 0.01, 0.0)[round(u * 8)] * v
        return spot

    muddy(sheet("hide", apron, 8, 5, 0.018), 1.02, 0.30)
    for k in (-1, 1):
        tube("hide_dark", belly_point(0.58 * k, 1.52, 0.02), Vector((0.30 * k, -0.42, 1.86)), 0.026, 0.026, 5)
    box("hide_dark", belly_point(0.32, 1.22, 0.035), (0.20, 0.03, 0.18), (0, 0, 0.32), 0.012)
    on("chest")
    ball("grave_cloth", (0, -0.08, 1.76), (0.55, 0.42, 0.34), n=10)


def mantle():
    """The cloak: a short cape over the shoulders that gives way to the arms, and a long back that drags earth along."""
    on("chest")
    ball("grave_cloth", (0, 0.13, 1.88), (0.45, 0.37, 0.33), n=10)

    def shoulders(u, v):
        a = 0.42 + (2 * PI - 0.84) * u
        out = through([(0, 0.24), (0.35, 0.56), (0.7, 0.75), (1.0, 0.82)], v)
        z = through([(0, 2.13), (0.35, 2.06), (0.7, 1.86), (1.0, 1.60)], v)
        ragged = (0.0, 0.09, 0.03, 0.12, 0.02, 0.07)[round(u * 22) % 6] * (v > 0.95)
        fold = 0.022 * math.sin(a * 9) * v
        return (out + fold) * math.sin(a), -0.05 - (out * 0.66 + fold) * math.cos(a), z + ragged - 0.05 * math.cos(a)

    def with_arms(place):
        s = 0.62 * ease((abs(place.x) - 0.34) / 0.36)
        return {"chest": 1 - s, "upper_arm.L" if place.x > 0 else "upper_arm.R": s}

    weigh(faded(sheet("grave_cloth", shoulders, 22, 5, 0.024), "caked_earth", lambda p: (1.76 - p.z) / 0.22 + 0.2 * math.sin(p.x * 19)), with_arms)

    lengths = [0.92, 1.0, 0.86, 0.97, 0.80, 0.94, 1.0, 0.88, 0.99, 0.83, 0.96, 1.0, 0.90]

    def back(u, v):
        a = (u - 0.5) * 2
        wide = 0.60 + 0.14 * v
        fold = 0.036 * math.sin(u * PI * 9) * min(1, v * 2)
        hem = mix(1.0, lengths[round(u * 12)], max(0, (v - 0.6) / 0.4))
        return a * wide, 0.40 + 0.25 * v - 0.46 * a * a * (1 - 0.65 * v) + fold, 1.84 - 1.42 * v * hem

    def with_cape(place):
        v = (1.72 - place.z) / (1.72 - 0.42) * 3
        if v < 0.2:
            s = max(0.0, (v + 0.3) / 0.5)
            return {"chest": 1 - s, "cape1": s}
        joint = min(2, max(1, round(v)))
        s = ease((v - joint + 0.4) / 0.8)
        return {f"cape{joint}": 1 - s, f"cape{joint + 1}": s}

    weigh(muddy(sheet("grave_cloth", back, 12, 7, 0.022), 0.95, 0.5), with_cape)
    # A patch, sewn on in a hurry.
    patch = plate("grave_cloth_dark", [(-0.11, -0.12), (0.10, -0.10), (0.12, 0.10), (-0.09, 0.13)], 0.012, (0.20, 0.505, 1.22), (0.17, 0, -0.22))
    weigh(patch, with_cape)
    # What falls out of a grave stays on whoever digs it.
    on("chest")
    for x, y, z, size in ((-0.30, 0.10, 2.13, 0.12), (0.34, 0.02, 2.11, 0.10), (0.05, 0.27, 2.17, 0.15), (-0.52, -0.04, 1.99, 0.09), (0.55, 0.06, 1.98, 0.08), (0.22, 0.25, 2.13, 0.08)):
        clod((x, y, z), size, "caked_earth" if size > 0.085 else "earth_dry")
    for x, y, z, tall, lean in ((0.02, 0.27, 2.21, 0.15, 0.1), (0.12, 0.31, 2.18, 0.10, 0.4), (-0.31, 0.11, 2.17, 0.10, -0.4)):
        lathe("page", [(0.020, 0), (0.016, tall)], (x, y, z), (0, lean, 0), n=6)
        lathe("bone", [(0.068, -0.012), (0.058, 0.024), (0.028, 0.052), (0.0005, 0.060)], (x + tall * math.sin(lean), y, z + tall * math.cos(lean)), (0, lean, 0), n=9)
    # The rope that lets coffins down.
    points = [Vector((0.40, -0.33, 1.98)), Vector((0.20, -0.52, 1.80)), belly_point(-0.18, 1.55, 0.05), belly_point(-0.72, 1.43, 0.04), belly_point(-1.25, 1.36, 0.03), belly_point(-1.75, 1.36, 0.0)]
    for a, b in zip(points, points[1:]):
        for turn in (0.0, PI):
            shift = Vector((0, 0.0, 0.017 * math.cos(turn)))
            tube("earth_dry", a + shift, b - shift, 0.026, 0.026, 3)


def arms():
    for s, k in SIDES.items():
        shoulder, elbow, wrist = (Vector(side(p, k)) for p in (SHOULDER, ELBOW, WRIST))
        on(f"upper_arm.{s}")
        ball("grave_cloth", shoulder, (0.20, 0.20, 0.20), n=8)
        lathe("grave_cloth", [(0.18, 0), (0.150, UPPER_LONG * 0.90), (0.120, UPPER_LONG * 0.90)], shoulder, towards(elbow - shoulder), n=10)
        ring("grave_cloth_dark", shoulder.lerp(elbow, 0.88), 0.140, 0.036, towards(elbow - shoulder), n=10, sides=4)
        on(f"fore_arm.{s}")
        ball("sallow", elbow, 0.128, n=8)
        faded(lathe("sallow", [(0.115, 0.0), (0.150, 0.16), (0.146, 0.30), (0.112, 0.46), (0.094, 0.60)], elbow, towards(wrist - elbow), n=9), "sallow_dark", lambda p: (0.95 - p.z) / 0.25)
        lathe("hide_dark", [(0.112, 0.445), (0.126, 0.46), (0.116, 0.60), (0.10, 0.61)], elbow, towards(wrist - elbow), n=9)
        for t in (0.485, 0.56):
            ring("hide", elbow + (wrist - elbow).normalized() * t, 0.118, 0.016, towards(wrist - elbow), n=9, sides=3)
        hand(s, k, wrist)


def hand(s, k, wrist):
    """Hands like spades themselves, closed around a shaft that runs across the palm."""
    on(f"hand.{s}")
    ball("sallow", wrist, (0.105, 0.105, 0.09), n=8)
    ball("sallow", wrist + Vector((0, -0.135, 0.005)), (0.155, 0.165, 0.080), n=10)
    root, joint, tip = (wrist + p for p in thumb_line(k))
    on(f"thumb.{s}")
    tube("sallow", root, joint, 0.052, 0.046, 6)
    on(f"thumb_tip.{s}")
    tube("sallow", joint, tip, 0.045, 0.036, 6)
    for i in range(4):
        x, r = (i - 1.5) * 0.073, (0.041, 0.045, 0.044, 0.038)[i if k < 0 else 3 - i]
        across = Vector((x, 0, 0))
        on(f"fingers.{s}")
        faded(tube("sallow", wrist + KNUCKLES + across, wrist + FINGER_JOINT + across, r * 1.12, r * 0.95, 5), "sallow_dark", lambda p: 0.8 * (p.z - wrist.z + 0.02) / 0.03)
        on(f"tips.{s}")
        end = wrist + across + Vector((0, -0.175, -0.205))
        tube("sallow", wrist + FINGER_JOINT + across, end, r * 0.95, r * 0.8, 5)


def face():
    on("head")
    ball("sallow", (0, -0.43, 2.18), (0.235, 0.215, 0.245), n=10)
    ball("black", (0, -0.36, 2.19), (0.275, 0.17, 0.285), n=9)
    for k in (-1, 1):
        ball("sallow", (0.125 * k, -0.575, 2.125), (0.088, 0.080, 0.075), n=8)
        ball("bone", (0.087 * k, -0.612, 2.215), (0.050, 0.032, 0.040), n=8)
        ball("black", (0.078 * k, -0.638, 2.210), (0.021, 0.014, 0.024), n=6)
        # Bags under his eyes: nobody lets him sleep either.
        ball("sallow_dark", (0.090 * k, -0.622, 2.172), (0.056, 0.028, 0.022), (0, 0.15 * k, 0), n=7)
        # Side whiskers.
        for i in range(3):
            lathe("grizzled", [(0.030, -0.02), (0.040, 0.03), (0.0005, 0.10)], (0.185 * k, -0.52 - 0.02 * i, 2.13 - 0.06 * i), towards((0.05 * k, -0.75, -0.7)), n=5, sharp=25)
        ball("sallow_dark", (0.058 * k, -0.690, 2.105), (0.042, 0.045, 0.036), n=7)
    faded(ball("sallow", (0, -0.715, 2.118), (0.078, 0.110, 0.080), n=11), "skin_pink", lambda p: 0.6 * (-0.70 - p.y) / 0.14)
    tube("sallow", (0, -0.60, 2.235), (0, -0.69, 2.15), 0.040, 0.058, 7)
    ball("sallow_dark", (0.052, -0.785, 2.150), 0.017, n=5)
    # The upper lip pulls the corners of his mouth down.
    lip = [Vector((x, -0.645 + 0.9 * x * x, 2.035 - 3.2 * x * x)) for x in (-0.155, -0.08, 0.0, 0.08, 0.155)]
    for a, b in zip(lip, lip[1:]):
        tube("sallow_dark", a, b, 0.026, 0.026, 4)
    ball("black", (0, -0.52, 2.01), (0.150, 0.115, 0.055), n=9)
    on("brows")
    for k in (-1, 1):
        for i, (x, z, long, lean) in enumerate(((0.030, 2.262, 0.10, 0.25), (0.072, 2.285, 0.125, 0.65), (0.118, 2.308, 0.135, 1.05), (0.160, 2.318, 0.12, 1.5))):
            lathe("grizzled", [(0.030, -0.02), (0.044, 0.025), (0.026, long * 0.65), (0.0005, long)], (x * k, -0.628 + 0.02 * i, z), towards((lean * k, -0.75, 0.32)), n=6, sharp=25)
    on("jaw")
    faded(ball("sallow", (0, -0.475, 1.965), (0.205, 0.185, 0.105), n=10), "fur_pale", lambda p: 0.55 + 0.25 * math.sin(p.x * 60) * math.sin(p.y * 50))
    ball("sallow", (0, -0.620, 1.945), (0.085, 0.060, 0.060), n=8)
    low = [Vector((x, -0.640 + 0.9 * x * x, 1.998 - 2.6 * x * x)) for x in (-0.13, -0.065, 0.0, 0.065, 0.13)]
    for a, b in zip(low, low[1:]):
        tube("sallow_dark", a, b, 0.021, 0.021, 4)
    for x, tall in ((-0.075, 0.075), (0.085, 0.055)):
        lathe("bone", [(0.018, 0), (0.016, tall * 0.6), (0.006, tall)], (x, -0.650, 1.990), n=5)


def hood():
    on("head")

    def shell(u, v):
        a = 2 * PI * u
        size = through([(0, 0.88), (0.16, 1.02), (0.45, 1.13), (0.72, 0.92), (0.9, 0.45), (1.0, 0.05)], v)
        y = through([(0, -0.600), (0.16, -0.570), (0.45, -0.34), (0.72, -0.06), (0.9, 0.12), (1.0, 0.20)], v)
        up = through([(0, 0.0), (0.45, 0.025), (0.72, 0.06), (0.9, 0.09), (1.0, 0.08)], v)
        # The rim leans back at the top, so the face is seen from above.
        lean = 0.10 * math.cos(a) * (1 - v)
        fold = 0.012 * math.sin(a * 7) * (0.2 < v < 0.8)
        point = 0.045 * max(0.0, math.cos(a)) ** 4 * (1 - 0.5 * v)
        return (0.315 * size + fold) * math.sin(a), y + lean, 2.185 + up + (0.335 * size + fold + point) * math.cos(a)

    faded(sheet("grave_cloth", shell, 20, 7, 0.030), "caked_earth", lambda p: 0.75 * ease((p.z - 2.40) / 0.14) * (0.6 + 0.4 * math.sin(p.x * 23 + p.y * 17)))
    rim = [Vector(shell(i / 20, 0)) for i in range(20)]
    middle = sum(rim, Vector()) / len(rim)

    def hem(u, v):
        spot, a = rim[round(u * 20) % 20], 2 * PI * v
        return spot + (spot - middle).normalized() * 0.030 * math.cos(a) + Vector((0, 0.030 * math.sin(a), 0))

    sheet("grave_cloth_dark", hem, 20, 4, 0)
    for x, y, z, size in ((-0.12, -0.24, 2.555, 0.08), (0.10, -0.14, 2.55, 0.06)):
        clod((x, y, z), size)


def belongings():
    """A lantern that has gone out, with a burnt stump behind its broken pane, and a key for every vault."""
    on("lantern")
    x, y, z = LANTERN_AT
    ring("worn_iron", (x, y, z - 0.035), 0.040, 0.010, (PI / 2, 0, 0), n=9, sides=4)
    lathe("dark_steel", [(0.125, -0.135), (0.095, -0.105), (0.034, -0.075), (0.0005, -0.070)], (x, y, z), n=8, sharp=25)
    # Sooty glass behind, nothing but splinters ahead.
    lathe("sooty_glass", [(0.084, -0.340), (0.088, -0.23), (0.084, -0.13)], (x, y, z), n=8, arc=(PI * 0.05, PI * 0.95), sharp=25, thick=0.006)
    for i, tall in enumerate((0.05, 0.085, 0.04)):
        a = -PI * (0.2 + 0.3 * i)
        lathe("sooty_glass", [(0.022, 0), (0.0005, tall)], (x + 0.08 * math.cos(a), y + 0.08 * math.sin(a), z - 0.340), n=4)
    lathe("wax", [(0.050, -0.345), (0.036, -0.33), (0.034, -0.265), (0.020, -0.258)], (x, y, z), n=8)
    lathe("black", [(0.007, -0.262), (0.004, -0.225)], (x, y, z), n=4)
    lathe("dark_steel", [(0.090, -0.385), (0.122, -0.378), (0.122, -0.345), (0.078, -0.335)], (x, y, z), n=8, sharp=25)
    for i in range(4):
        a = PI / 4 + PI / 2 * i
        spot = Vector((x + 0.102 * math.cos(a), y + 0.102 * math.sin(a), z))
        tube("dark_steel", spot - Vector((0, 0, 0.350)), spot - Vector((0, 0, 0.125)), 0.011, 0.011, 4)
    on("keys")
    x, y, z = KEYS_AT
    ring("dead_gold", (x - 0.02, y, z - 0.09), 0.098, 0.016, (0, PI / 2, 0), n=14, sides=3)
    for i, (tall, colour) in enumerate(((0.24, "worn_iron"), (0.29, "dead_gold"), (0.21, "brown_rust"), (0.26, "worn_iron"))):
        a = (i - 1.5) * 0.42
        top = Vector((x - 0.03, y + 0.098 * math.sin(a), z - 0.09 - 0.098 * math.cos(a)))
        low = top + Vector((0.0, 0.10 * math.sin(a), -tall))
        ring(colour, top, 0.034, 0.012, (0, PI / 2, 0.2 * i), n=8, sides=3)
        tube(colour, top - Vector((0, 0, 0.03)), low, 0.012, 0.012, 4)
        box(colour, low + Vector((0, -0.032, 0.020)), (0.014, 0.055, 0.050), (0.1, 0, 0), 0)


def shovel():
    """Taller than the knight. The iron has bitten so many stones that its edge is no longer a line."""
    on("shovel")

    def down(t, x=0.0, y=0.0):
        return SHOVEL_TOP + Vector((x, y, -t))

    tube("grey_wood", down(0.0, -0.135), down(0.0, 0.135), 0.036, 0.036, 7)
    lathe("brown_rust", [(0.050, -0.09), (0.056, -0.05), (0.050, 0.01)], down(0.0), n=8)
    bends = [(0.02, 0, 0), (0.45, 0.010, 0.006), (0.9, -0.008, 0.004), (1.25, 0.004, -0.004), (SHAFT, 0, 0)]
    for a, b in zip(bends, bends[1:]):
        tube("grey_wood", down(*a), down(*b), 0.044, 0.044, 8)
    for t in (0.38, 0.42, 0.95, 0.99):
        ring("hide_dark", down(t), 0.046, 0.016, n=8, sides=3)
    lathe("worn_iron", [(0.070, 0.0), (0.062, 0.04), (0.056, 0.32), (0.052, 0.34)], down(SHAFT + 0.05), n=9)
    for t in (1.26, 1.40):
        ball("brown_rust", down(t, 0, -0.060), 0.017, n=5)

    def iron(u, v):
        a = (u - 0.5) * 2
        half = IRON_HALF * through([(0, 0.90), (0.12, 1.0), (0.55, 0.96), (0.78, 0.78), (0.92, 0.46), (1.0, 0.16)], v)
        bitten = 0.05 * max(0, 1 - abs(u - 0.875) / 0.10) * max(0, 1 - abs(v - 0.55) / 0.15)
        short = (0.0, 0.0, 0.035, 0.0, 0.0, 0.022, 0.0, 0.0, 0.0)[round(u * 8)] * v
        hollow = -0.085 * a * a * (1 - 0.5 * v) - IRON_LIFT * v**1.3
        return SHOVEL_TOP + Vector((a * (half - bitten * (a > 0)), hollow + 0.03, -(SHAFT - 0.06) - (IRON - short) * v))

    def wear(p):
        t = (SHOVEL_TOP.z - p.z - SHAFT) / IRON
        return 0.75 * ease((0.35 - t) / 0.4) + 0.25 * math.sin(p.x * 31) * math.sin(p.z * 23)

    faded(sheet("worn_iron", iron, 8, 8, 0.026), "brown_rust", wear)
    # The folded steps for his boots, and the ridge down the back.
    for k in (0, 1):
        tube("brown_rust", iron(0.5 + 0.12 * (1 if k else -1), 0.0), iron(k, 0.0), 0.030, 0.026, 5)
    for v in range(3):
        tube("worn_iron", iron(0.5, v / 6) + Vector((0, 0.02, 0)), iron(0.5, (v + 1) / 6) + Vector((0, 0.02, 0)), 0.036 - 0.009 * v, 0.027 - 0.009 * v, 5)
    for u, v, size in ((0.42, 0.62, 0.075), (0.60, 0.74, 0.055), (0.34, 0.80, 0.045)):
        clod(iron(u, v) + Vector((0, -0.030, 0)), (size, size * 1.2, size * 0.40), turn=(PI / 2, 0, 0))


# --- movement ----------------------------------------------------------------------------------


@dataclass(frozen=True)
class Hold:
    """Where the shovel is: the place under the right hand, the way from handle to iron, and where its hollow looks.
    It is seen from the chest, or from the floor when it is planted or dropped."""

    at: tuple
    along: object
    face: object
    from_floor: bool = False


@dataclass(frozen=True)
class Free:
    """An arm that has let go: directions of the two bones, of the hand, and of the back of the hand, from the chest."""

    upper: object
    fore: object
    hand: object
    back: object


@dataclass(frozen=True)
class Propped:
    """An arm whose hand lies flat on the floor and stays there while the body moves: the wrist, and where it points."""

    at: tuple
    hand: object


@dataclass(frozen=True)
class Pose:
    """One moment of the whole body. Turns are (x, y, z) degrees, as Rig.turn takes them.
    A foot is (y on the floor, height above it, tilt, how far out)."""

    pelvis: tuple = (0.0, 0.02, -0.06)
    hips: tuple = (2.0, 0.0, 6.0)
    spine: tuple = (3.0, 0.0, 3.0)
    chest: tuple = (3.0, 0.0, 3.0)
    head: tuple = (-14.0, 0.0, -10.0)
    left: tuple = (-0.13, 0.0, 0.0, 0.06)
    right: tuple = (0.13, 0.0, 0.0, 0.08)
    shovel: Hold = Hold((-0.52, -0.86, 1.26), (0.76, -0.10, 0.62), (0.0, -1.0, 0.0))
    right_at: float = 0.17  # Where each hand is on the shaft, from the handle.
    left_at: float = 0.74
    right_free: object = None  # None holds the shovel.
    left_free: object = None
    right_open: float = 0.0
    left_open: float = 0.0
    right_thumb: float = 0.0  # 1 sticks the thumb out.
    jaw: float = 0.0
    brows: float = 0.0  # Positive is up.
    cape: tuple = (8.0, 9.0, 10.0)
    sway: float = 0.0
    dangle: tuple = (0.0, 0.0)  # How the lantern and the keys swing: to his left, ahead.
    aside: float = 0.0  # They lie down beside him.


GUARD = Pose()
HIPS_FIRST, HIPS_LEAD = ("pelvis", "hips", "left", "right"), 1.5
NUMBERS = ("pelvis", "hips", "spine", "chest", "head", "left", "right", "cape", "dangle")
SINGLE = ("right_at", "left_at", "right_open", "left_open", "right_thumb", "jaw", "brows", "sway", "aside")
ARMS = {s: [f"{bone}.{s}" for bone in ("upper_arm", "fore_arm", "hand")] for s in SIDES}
UPPER = UPPER_LONG
FORE = (Vector(WRIST) - Vector(ELBOW)).length
THIGH = (Vector(KNEE) - Vector(HIP)).length
SHIN = (Vector(ANKLE) - Vector(KNEE)).length
SHRUG = 0.20  # A shoulder goes along when the arm alone is too short.


def steady(s):
    return s


def gather(s):
    """Starts slowly and arrives at full speed: a blow."""
    return s**1.9


def settle(s):
    """Leaves at full speed and comes to rest."""
    return 1 - (1 - s) ** 1.9


def frame(x, y, z):
    return Matrix((x, y, z)).transposed().to_quaternion()


def held(along, face):
    """The shovel's turn since it stood beside him."""
    along = Vector(along).normalized()
    face = Vector(face)
    face = (face - along * face.dot(along)).normalized()
    return frame((-face).cross(-along), -face, -along)


class Moves(Biped):
    worst = 0.0  # How far a hand ever stayed away from the shaft.

    def bend(self, joint, end, first, second, out):
        """Two bones between a joint and an end: the directions of both, and what is missing."""
        way = end - joint
        missing = max(0.0, way.length - (first + second) * 0.998)
        long = way.length - missing
        way.normalize()
        out = (out - way * way.dot(out)).normalized()
        along = max(-first, min(first, (first**2 + long**2 - second**2) / (2 * long)))
        middle = way * along + out * math.sqrt(max(0.0, first**2 - along**2))
        return middle, way * long - middle, missing

    def plant(self, s, foot, height, tilt, wide):
        """Puts the ankle on a place on the floor, whatever the pelvis does."""
        rig, k = self.rig, SIDES[s]
        hip = rig.place("hips", side(HIP, k))
        # A foot that tips over its toes lifts the heel.
        height = max(height, 0.21 * math.sin(math.radians(tilt)))
        ankle = Vector((k * (ANKLE[0] + wide), foot, ANKLE[2] + height))
        thigh, shin, _ = self.bend(hip, ankle, THIGH, SHIN, Vector((0.30 * k, -1, 0.1)))
        rig.aim(f"thigh.{s}", thigh)
        rig.aim(f"shin.{s}", shin)
        ahead = Vector((k * 0.09, -BUILD.foot * 0.58, -ANKLE[2] * 0.6))
        rig.aim(f"foot.{s}", Quaternion((1, 0, 0), math.radians(tilt)) @ ahead)
        rig.turn(f"toe.{s}", x=-min(28.0, max(0.0, tilt * 0.6)))

    def grip(self, s, place, along, thumb_back=False):
        """Closes the hand around the shaft at a place. Returns how far it stayed away."""
        rig, k = self.rig, SIDES[s]
        chest = rig.whole("chest")
        rig.moved[f"upper_arm.{s}"] = (0, 0, 0)
        shoulder = rig.place("chest", side(SHOULDER, k))
        ahead = chest @ Vector((0, -1, 0))
        thumb = along * (-1 if thumb_back else 1)
        fore = (place - shoulder).normalized()
        elbow_out = chest @ Vector((k, 0.25, -0.22))
        missing = 0.0
        for _ in range(5):
            knuckles = fore + ahead * 0.7
            knuckles = (knuckles - thumb * knuckles.dot(thumb)).normalized()
            # In rest the thumb lies towards the body's middle and the back of the hand looks up.
            x, y = thumb * -k, -knuckles
            turn = frame(x, y, x.cross(y))
            wrist = place - turn @ GRIP
            short = max(0.0, (wrist - shoulder).length - (UPPER + FORE) * 0.985)
            shrug = (wrist - shoulder).normalized() * min(SHRUG, short)
            rig.moved[f"upper_arm.{s}"] = chest.inverted() @ shrug
            upper, lower, missing = self.bend(shoulder + shrug, wrist, UPPER, FORE, elbow_out)
            fore = lower.normalized()
        rig.aim(f"upper_arm.{s}", upper)
        rig.aim(f"fore_arm.{s}", lower)
        rig.turned[f"hand.{s}"] = rig.whole(f"fore_arm.{s}").inverted() @ turn
        return missing

    def let_go(self, s, free):
        chest = self.rig.whole("chest")
        self.rig.moved[f"upper_arm.{s}"] = (0, 0, 0)
        if isinstance(free, Propped):
            shoulder = self.rig.place("chest", side(SHOULDER, SIDES[s]))
            upper, lower, _ = self.bend(shoulder, Vector(free.at), UPPER, FORE, chest @ Vector((SIDES[s], 0.6, 0)))
            self.arm(s, upper, lower, Vector(free.hand), Vector((0, 0, 1)))
            return
        self.arm(s, *(chest @ Vector(d).normalized() for d in (free.upper, free.fore, free.hand)), chest @ Vector(free.back))

    def placed(self, hold):
        """The shovel under the right hand and its turn, for the body as it is now."""
        if hold.from_floor:
            return Vector(hold.at), held(hold.along, hold.face)
        chest = self.rig.whole("chest")
        return self.rig.place("chest", hold.at), chest @ held(hold.along, hold.face)

    def show(self, a, b=None, share=0.0, bounce=0.0, thumb_back=False, ahead=None):
        """The body between two poses. ahead: where its feet and hips already are, for they move first."""
        b = b or a
        rig = self.rig
        now = {name: tuple(mix(p, q, share) for p, q in zip(getattr(a, name), getattr(b, name))) for name in NUMBERS}
        now |= {name: mix(getattr(a, name), getattr(b, name), share) for name in SINGLE}
        if ahead:
            first, second, further = ahead
            now |= {name: tuple(mix(p, q, further) for p, q in zip(getattr(first, name), getattr(second, name))) for name in HIPS_FIRST}
        rig.moved["pelvis"] = now["pelvis"]
        rig.turn("pelvis", *now["hips"])
        for name in ("spine", "chest", "head"):
            rig.turn(name, *now[name])
        rig.moved["belly"] = (0, 0, bounce)
        rig.turn("belly", x=-bounce * 60)
        for name in ("left", "right"):
            self.plant(name[0].upper(), *now[name])
        rig.turn("jaw", x=now["jaw"])
        rig.moved["brows"] = (0, 0, 0.045 * now["brows"])
        rig.turn("brows", x=-10 * now["brows"])
        # Cloth hangs level, however crooked he stands.
        across = rig.whole("chest") @ Vector((-1, 0, 0))
        across.z = 0
        for i, lift in enumerate(now["cape"], 1):
            # Where the floor begins, the cloak lies down.
            long = math.dist(CAPE_JOINTS[i - 1], CAPE_JOINTS[i])
            above = rig.place(f"cape{i}", (0, *CAPE_JOINTS[i - 1])).z - 0.24
            down = min(math.cos(math.radians(lift)), above / long)
            way = Vector((now["sway"] * i * 0.3, math.sqrt(1 - down * down), -down))
            rig.aim(f"cape{i}", way, across.cross(way))
        x, y = now["dangle"]
        rig.aim("lantern", (x + 0.05 + now["aside"], -y, -1))
        rig.aim("keys", (x * 0.8 - 0.05 - 1.5 * now["aside"], -y * 1.2, -1))
        self.hands(a, b, share, now, thumb_back)
        for s, open_ in (("L", now["left_open"]), ("R", now["right_open"])):
            rig.turn(f"fingers.{s}", x=-72 * open_)
            rig.turn(f"tips.{s}", x=-82 * open_)
            self.stick_out(s, now["right_thumb"] if s == "R" else open_)

    def stick_out(self, s, share):
        """Straightens the thumb away from the fingers."""
        root, joint, tip = thumb_line(SIDES[s])
        out = Vector((-SIDES[s], -0.12, 0.10))
        first = Quaternion().slerp((joint - root).rotation_difference(out), share)
        second = Quaternion().slerp((tip - joint).rotation_difference(out), share)
        self.rig.turned[f"thumb.{s}"] = first
        self.rig.sized[f"thumb.{s}"] = 1 + 0.35 * share
        self.rig.turned[f"thumb_tip.{s}"] = first.inverted() @ second

    def hands(self, a, b, share, now, thumb_back):
        rig = self.rig
        (at, turn), (at_b, turn_b) = self.placed(a.shovel), self.placed(b.shovel)
        at, turn = at.lerp(at_b, share), turn.slerp(turn_b, share)
        along = turn @ Vector((0, 0, -1))
        handle = at - along * now["right_at"]

        def left(share_of_way=1.0):
            return self.grip("L", at + along * (now["left_at"] - now["right_at"]) * share_of_way, along)

        def solve(s, pose):
            free = pose.left_free if s == "L" else pose.right_free
            if free:
                return self.let_go(s, free)
            if s == "R":
                self.worst = max(self.worst, self.grip("R", at, along, thumb_back))
            elif left() > 0:
                # The hand slides towards the other one as far as it must.
                near, far = 0.30, 1.0
                for _ in range(10):
                    middle = (near + far) / 2
                    near, far = (near, middle) if left(middle) > 0 else (middle, far)
                self.worst = max(self.worst, left(near))

        for s in SIDES:
            solve(s, a)
            begin = {bone: rig.turned[bone].copy() for bone in ARMS[s]}
            shoulder = Vector(rig.moved[f"upper_arm.{s}"])
            solve(s, b)
            for bone, was in begin.items():
                rig.turned[bone] = was.slerp(rig.turned[bone], share)
            rig.moved[f"upper_arm.{s}"] = shoulder.lerp(Vector(rig.moved[f"upper_arm.{s}"]), share)
        palm = rig.whole("hand.R")
        rig.turned["shovel"] = palm.inverted() @ turn
        rig.moved["shovel"] = palm.inverted() @ (handle - rig.place("hand.R", SHOVEL_TOP))

    def play(self, keys, frames, thuds=(), shiver=None):
        """keys: (frame, pose, how it gets there). thuds are the frames in which his belly is shaken.
        shiver is (from, to, how far)."""

        def between(t):
            for (t0, a, _), (t1, b, how) in zip(keys, keys[1:]):
                if t <= t1:
                    return a, b, how((t - t0) / (t1 - t0))

        def pose(p):
            t = p * frames
            bounce = sum(-0.075 * math.exp(-(t - at) / 9) * math.sin((t - at) * 0.55) for at in thuds if t > at)
            self.show(*between(t), bounce, ahead=between(min(frames, t + HIPS_LEAD * ease(t / 5))))
            if shiver and shiver[0] < t < shiver[1]:
                x, y, z = self.rig.moved["pelvis"]
                self.rig.moved["pelvis"] = (x + shiver[2] * math.sin(t * 2.3), y, z)

        return pose

    # Loops

    def idle(self, p):
        """He breathes with his whole belly, weighs the shovel and mutters into his hood."""
        a = 2 * PI * p
        breath, late = math.sin(2 * a), math.sin(2 * a - 0.8)
        weigh_it = math.sin(a - 0.6)
        mutter = max(0.0, math.sin(a - 2.6)) * abs(math.sin(9 * a))
        x, y, z = GUARD.shovel.at
        self.show(replace(
            GUARD,
            pelvis=(0.035 * math.sin(a), 0.02, -0.06 + 0.010 * breath),
            hips=(2.0, 1.5 * math.sin(a), 6.0),
            spine=(3.0 - 1.0 * breath, 0.0, 3.0 - 2 * weigh_it),
            chest=(3.0 - 1.6 * breath, -1.5 * math.sin(a), 3.0 - 2 * weigh_it),
            head=(-14.0 + 1.5 * late, 3.0 * weigh_it, -10.0 + 13 * math.sin(a + 0.6)),
            shovel=replace(GUARD.shovel, at=(x, y, z + 0.020 * late), along=(0.76, -0.10 - 0.04 * weigh_it, 0.62 + 0.09 * weigh_it)),
            jaw=9 * mutter,
            brows=0.35 * math.sin(a + 1.0) - 0.5 * mutter,
            cape=(8.0 + 0.5 * breath, 9.0 + late, 10.0 + 2 * late),
            sway=0.05 * math.sin(a - 0.5),
            dangle=(0.05 * math.sin(a - 0.6), 0.04 * late),
        ), bounce=0.014 * breath)

    def run(self, p):
        """A heavy waddle: he throws his belly from one small leg over the other."""
        a = 2 * PI * p
        swing, roll = math.cos(a - 0.12), math.sin(a + 0.25)
        bob, late = math.sin(2 * a - 0.75 * PI), math.sin(2 * a - 0.55 * PI - 1.2)
        x, y, z = GUARD.shovel.at
        feet = [self._running_foot(q % 1, GAIT) for q in (p, p + 0.5)]
        self.show(replace(
            GUARD,
            pelvis=(0.075 * roll, -0.02, -0.115 + 0.030 * bob),
            hips=(5.0, -6.0 * roll, -9.0 * swing),
            spine=(7.0, 5.0 * roll, 8.0 * swing),
            chest=(6.0, 6.0 * roll, 9.0 * swing),
            head=(-23.0 + 3 * late, -4.0 * roll, -8.0 * swing),
            left=(feet[0][0][0], feet[0][0][1] - ANKLE[2], feet[0][1], 0.0),
            right=(feet[1][0][0], feet[1][0][1] - ANKLE[2], feet[1][1], 0.0),
            shovel=replace(GUARD.shovel, at=(x, y - 0.03, z + 0.03 * late), along=(0.80, -0.16, 0.50 + 0.06 * late)),
            jaw=4 + 4 * bob,
            cape=(20.0 + 3 * bob, 27.0 + 5 * late, 34.0 + 9 * math.sin(2 * a - 3.6)),
            sway=-0.16 * roll,
            dangle=(-0.22 * roll, 0.16 * late),
        ), bounce=0.035 * late)

    def talk(self, p):
        """The right hand rests on the planted shovel, the left one tells you what it thinks of you."""
        a = 2 * PI * p
        wave, flap = math.sin(2 * a), abs(math.sin(7 * a)) * (0.55 + 0.45 * math.sin(3 * a + 1))
        lift = 0.5 - 0.5 * math.cos(2 * a)
        self.show(replace(
            LEANING,
            pelvis=(-0.09 + 0.02 * math.sin(a), 0.02, -0.07 + 0.008 * wave),
            chest=(3.0 - 1.5 * wave, -3.0, -4.0 + 4 * math.sin(a)),
            head=(-15.0 + 5 * math.sin(3 * a), 5.0 * math.sin(a + 0.4), 8.0 + 6 * math.sin(2 * a)),
            left_free=Free(
                heading(-62, -0.95 + 0.35 * lift), heading(-34 - 22 * math.sin(2 * a - 0.5), 0.35 + 0.55 * lift),
                heading(-28 - 34 * math.sin(2 * a - 1.0), 0.9), heading(150 - 25 * wave, 0.35),
            ),
            left_open=0.80 + 0.20 * math.sin(2 * a - 0.6),
            jaw=19 * flap,
            brows=0.7 * math.sin(3 * a),
            cape=(8.0, 9.0 + wave, 10.0 + 2 * wave),
            sway=0.06 * math.sin(a),
            dangle=(0.06 * math.sin(2 * a), 0.05 * math.sin(a)),
        ), bounce=0.012 * math.sin(4 * a), thumb_back=True)

    def sit_talk(self, p):
        """He tells you to go, and which way: up the stairs behind him."""
        t = p * SIT_TALK
        self.play(SITTING_WORDS, SIT_TALK)(p)
        words = sum(ease((t - begin) / 8) * (1 - ease((t - end + 8) / 8)) for begin, end in ((24, 86), (104, 172), (190, 216)))
        lips = words * abs(math.sin(t * 0.21)) * (0.65 + 0.35 * math.sin(t * 0.09))
        self.rig.turned["jaw"] = Quaternion((1, 0, 0), math.radians(17 * lips)) @ self.rig.turned["jaw"]
        self.rig.turned["head"] = Quaternion((1, 0, 0), math.radians(3 * words * math.sin(t * 0.16))) @ self.rig.turned["head"]


LEANING = replace(
    GUARD, pelvis=(-0.09, 0.02, -0.07), hips=(2.0, -4.0, -4.0), spine=(4.0, -3.0, -4.0), chest=(3.0, -3.0, -4.0), head=(-15.0, 0.0, 8.0),
    left=(0.05, 0.0, 0.0, 0.05), right=(-0.06, 0.0, 0.0, 0.03),
    shovel=Hold((-0.82, -0.66, 1.52), (-0.10, -0.12, -1.0), (0.0, -1.0, 0.0), True), right_at=0.72,
    left_free=Free(heading(-62, -0.95), heading(-34, 0.4), heading(-28, 0.9), heading(150, 0.35)), left_open=0.9,
)

# The shovel goes around the front of his face, not through it.
SWUNG_PAST = replace(
    GUARD, pelvis=(-0.02, 0.05, -0.12), hips=(3.0, 0.0, -6.0), spine=(3.0, 0.0, -10.0), chest=(3.0, 0.0, -11.0), head=(-12.0, 0.0, 20.0),
    left=(-0.18, 0.0, 0.0, 0.06), right=(0.18, 0.0, 0.0, 0.10),
    shovel=Hold((-0.42, -0.94, 1.36), (0.22, -0.90, 0.22), (0.4, -0.2, 0.9)), left_at=0.62, brows=-0.5,
)
# From his right: the shovel waits behind him and the whole belly is wound up.
RIGHT_BACK = replace(
    GUARD, pelvis=(-0.05, 0.10, -0.13), hips=(0.0, 0.0, -24.0), spine=(0.0, 0.0, -30.0), chest=(0.0, 0.0, -32.0), head=(-10.0, 0.0, 66.0),
    left=(-0.24, 0.07, -8.0, 0.07), right=(0.24, 0.0, 0.0, 0.12),
    shovel=Hold((-0.26, -0.74, 1.56), heading(24, 0.16), (0.8, -0.3, 0.9)), left_at=0.60,
    brows=-0.8, jaw=5.0, cape=(8.0, 12.0, 18.0), sway=-0.25, dangle=(-0.12, 0.1),
)
RIGHT_HELD = replace(
    RIGHT_BACK, pelvis=(-0.10, 0.17, -0.18), hips=(-2.0, -4.0, -30.0), chest=(-3.0, 0.0, -38.0), head=(-10.0, 0.0, 78.0),
    left=(-0.25, 0.14, -14.0, 0.09), dangle=(0.0, 0.0),
)
RIGHT_BLOW = replace(
    GUARD, pelvis=(0.0, -0.17, -0.17), hips=(6.0, 0.0, -2.0), spine=(9.0, 0.0, -6.0), chest=(8.0, 0.0, -8.0), head=(-20.0, 0.0, 14.0),
    left=(-0.44, 0.0, 0.0, 0.09), right=(0.27, 0.05, 30.0, 0.12),
    shovel=Hold((-0.28, -0.74, 1.46), heading(-14, -0.10), (0.65, 0.0, 1.0)), left_at=0.60,
    brows=-1.0, jaw=16.0, cape=(18.0, 26.0, 36.0), sway=0.35, dangle=(0.25, 0.1),
)
RIGHT_THROUGH = replace(
    RIGHT_BLOW, pelvis=(0.09, -0.18, -0.19), hips=(8.0, 4.0, 22.0), spine=(9.0, 0.0, 22.0), chest=(7.0, 0.0, 26.0), head=(-18.0, 0.0, -52.0),
    right=(0.20, 0.08, 38.0, 0.10),
    shovel=Hold((-0.02, -0.80, 1.46), heading(-46, 0.02), (1.0, 0.0, 0.6)), sway=0.55, dangle=(0.4, 0.0),
)
# The iron is not done yet: it drags him another step around.
RIGHT_DRAGGED = replace(
    RIGHT_THROUGH, pelvis=(0.13, -0.10, -0.15), hips=(4.0, 7.0, 30.0), spine=(4.0, 3.0, 28.0), chest=(2.0, 0.0, 32.0), head=(-14.0, 0.0, -68.0),
    right=(0.10, 0.10, 14.0, 0.12), shovel=Hold((0.04, -0.84, 1.44), heading(-60, 0.14), (0.4, -0.3, 0.8)), jaw=8.0, brows=0.2,
)

# The first blow ends where the second one begins: over his left shoulder.
LEFT_BACK = replace(
    GUARD, pelvis=(0.06, 0.02, -0.14), hips=(0.0, 0.0, 22.0), spine=(0.0, 0.0, 26.0), chest=(0.0, 0.0, 30.0), head=(-10.0, 0.0, -62.0),
    left=(-0.30, 0.0, 0.0, 0.09), right=(0.22, 0.0, 0.0, 0.12),
    shovel=Hold((0.06, -0.86, 1.42), heading(-64, 0.28), (-0.6, -0.6, 0.8)), left_at=0.62,
    brows=-0.6, jaw=5.0, cape=(8.0, 12.0, 18.0), sway=0.3, dangle=(0.1, 0.0),
)
LEFT_HELD = replace(
    LEFT_BACK, pelvis=(0.10, 0.10, -0.19), hips=(-1.0, 4.0, 27.0), chest=(-2.0, 0.0, 37.0), head=(-10.0, 0.0, -72.0),
    right=(0.05, 0.13, -10.0, 0.13), dangle=(-0.05, 0.0),
)
LEFT_BLOW = replace(
    GUARD, pelvis=(0.0, -0.15, -0.17), hips=(6.0, 0.0, 0.0), spine=(9.0, 0.0, -4.0), chest=(8.0, 0.0, -6.0), head=(-20.0, 0.0, 8.0),
    left=(0.24, 0.05, 30.0, 0.10), right=(-0.42, 0.0, 0.0, 0.11),
    shovel=Hold((-0.22, -0.76, 1.46), heading(-19, -0.10), (-1.0, 0.0, 0.8)), left_at=0.60,
    brows=-1.0, jaw=18.0, cape=(18.0, 26.0, 36.0), sway=-0.35, dangle=(-0.25, 0.1),
)
LEFT_THROUGH = replace(
    LEFT_BLOW, pelvis=(-0.10, -0.14, -0.19), hips=(7.0, -4.0, -24.0), spine=(7.0, 0.0, -28.0), chest=(5.0, 0.0, -30.0), head=(-16.0, 0.0, 66.0),
    left=(0.16, 0.08, 36.0, 0.10),
    shovel=Hold((-0.28, -0.74, 1.50), heading(18, 0.06), (-1.0, 0.0, 0.7)), sway=-0.55, dangle=(-0.4, 0.0),
)
LEFT_DRAGGED = replace(
    LEFT_THROUGH, pelvis=(-0.14, -0.05, -0.15), hips=(3.0, -7.0, -32.0), spine=(3.0, -3.0, -32.0), chest=(1.0, 0.0, -34.0), head=(-12.0, 0.0, 76.0),
    left=(0.02, 0.09, 10.0, 0.12), right=(-0.36, 0.0, 0.0, 0.11),
    shovel=Hold((-0.30, -0.74, 1.46), heading(24, -0.06), (-1.0, 0.0, 0.9)), jaw=8.0, brows=0.2,
)

DIP = replace(
    GUARD, pelvis=(0.0, 0.0, -0.24), hips=(10.0, 0.0, 0.0), spine=(9.0, 0.0, 0.0), chest=(8.0, 0.0, 0.0), head=(-26.0, 0.0, 0.0),
    shovel=Hold((-0.46, -0.76, 1.20), (0.55, -0.62, 0.62), (0.0, -0.5, 1.0)), left_at=0.62, brows=-0.5,
)
LIFTING = replace(
    GUARD, pelvis=(0.0, 0.04, -0.10), hips=(2.0, 0.0, 0.0), spine=(1.0, 0.0, 0.0), chest=(0.0, 0.0, 0.0), head=(-8.0, 0.0, 0.0),
    left=(-0.16, 0.0, 0.0, 0.07), right=(0.16, 0.0, 0.0, 0.10),
    shovel=Hold((-0.34, -1.02, 2.02), (0.14, -0.30, 0.95), (0.0, 0.95, 0.30)), left_at=0.52, brows=-0.8, jaw=4.0,
)
TIPPING = replace(
    GUARD, pelvis=(0.0, -0.04, -0.12), hips=(4.0, 0.0, 0.0), spine=(4.0, 0.0, 0.0), chest=(2.0, 0.0, 0.0), head=(-12.0, 0.0, 0.0),
    left=(-0.31, 0.04, -6.0, 0.09), right=(0.22, 0.03, 16.0, 0.13),
    shovel=Hold((-0.16, -1.02, 2.34), (0.05, -0.62, 0.78), (0.0, 0.78, 0.62)), left_at=0.52, brows=-1.0, jaw=20.0, cape=(14.0, 26.0, 38.0),
)
RAISED = replace(
    GUARD, pelvis=(0.0, 0.08, -0.03), hips=(-4.0, 0.0, 0.0), spine=(-9.0, 0.0, 0.0), chest=(-10.0, 0.0, 0.0), head=(6.0, 0.0, 0.0),
    left=(-0.22, 0.10, -10.0, 0.08), right=(0.22, 0.0, 0.0, 0.12),
    shovel=Hold((-0.20, -0.66, 2.74), (0.08, 0.72, 0.62), (0.0, 0.62, -0.72)), left_at=0.52,
    brows=-1.0, jaw=8.0, cape=(5.0, 16.0, 30.0),
)
RAISED_HELD = replace(
    RAISED, pelvis=(0.0, 0.16, -0.01), hips=(-7.0, 0.0, 0.0), chest=(-14.0, 0.0, 0.0), left=(-0.25, 0.19, -18.0, 0.08),
    shovel=replace(RAISED.shovel, along=(0.08, 0.80, 0.42)), jaw=14.0,
)
SLAM = replace(
    GUARD, pelvis=(0.0, -0.20, -0.30), hips=(14.0, 0.0, 0.0), spine=(18.0, 0.0, 0.0), chest=(16.0, 0.0, 0.0), head=(-34.0, 0.0, 0.0),
    left=(-0.42, 0.0, 0.0, 0.10), right=(0.24, 0.07, 36.0, 0.14),
    shovel=Hold((-0.10, -1.05, 0.93), (0.05, -1.60, -0.80), (0.0, -0.45, 1.0), True), left_at=0.55,
    brows=-1.0, jaw=22.0, cape=(34.0, 44.0, 54.0), dangle=(0.0, 0.35),
)
SLAM_HELD = replace(SLAM, pelvis=(0.0, -0.21, -0.36), spine=(21.0, 0.0, 0.0), jaw=8.0, cape=(28.0, 26.0, 26.0), dangle=(0.0, 0.0))
# The iron is stuck in the ground: he leans back, tugs, and stumbles when it comes loose.
TUGGING = replace(
    SLAM_HELD, pelvis=(0.0, -0.09, -0.35), hips=(6.0, 0.0, 0.0), spine=(12.0, 0.0, 0.0), chest=(12.0, 0.0, 0.0), head=(-22.0, 6.0, 0.0),
    right=(0.24, 0.0, 0.0, 0.14), brows=-1.0, jaw=3.0,
)
LOOSE = replace(
    GUARD, pelvis=(0.02, 0.13, -0.15), hips=(-3.0, 0.0, 4.0), spine=(-4.0, 0.0, 2.0), chest=(-4.0, 0.0, 2.0), head=(-6.0, 0.0, -8.0),
    left=(-0.22, 0.15, -14.0, 0.07), right=(0.26, 0.0, 0.0, 0.11),
    shovel=Hold((-0.44, -0.94, 1.38), (0.50, -0.52, 0.72), (0.0, -0.9, 0.3)), left_at=0.64, brows=0.6, jaw=10.0,
)

HURT = replace(
    GUARD, pelvis=(0.02, 0.15, -0.09), hips=(-6.0, 0.0, 10.0), spine=(-12.0, 0.0, 8.0), chest=(-11.0, 0.0, 10.0), head=(12.0, 9.0, -18.0),
    left=(-0.10, 0.03, -14.0, 0.06), right=(0.24, 0.0, 0.0, 0.10),
    shovel=Hold((-0.56, -0.86, 1.30), (0.80, -0.22, 0.42), (0.0, -1.0, 0.0)), left_at=0.66,
    brows=1.0, jaw=20.0, cape=(16.0, 26.0, 40.0), dangle=(0.1, 0.4),
)

# An old man who has had enough: the shovel goes up in one hand and the fist of the other one shakes at you.
SWALLOWED = replace(
    GUARD, pelvis=(0.0, 0.04, -0.20), hips=(8.0, 0.0, 0.0), spine=(12.0, 0.0, 0.0), chest=(12.0, 0.0, 0.0), head=(8.0, 0.0, 0.0),
    shovel=Hold((-0.90, -0.80, 1.34), (-0.30, -0.42, 1.0), (0.0, -1.0, 0.0)), right_at=0.62,
    left_free=Free(heading(-78, -0.8), heading(-8, 0.5), heading(0, 0.9), heading(-80, 0.3)), brows=-1.0,
)
YELLING = replace(
    GUARD, pelvis=(0.0, -0.03, -0.06), hips=(-2.0, 0.0, 6.0), spine=(-8.0, 0.0, 6.0), chest=(-9.0, 0.0, 6.0), head=(-14.0, 0.0, -8.0),
    left=(-0.20, 0.0, 0.0, 0.10), right=(0.16, 0.0, 0.0, 0.12),
    shovel=Hold((-0.98, -0.52, 2.10), (-0.30, 0.05, 1.0), (0.1, -1.0, 0.0)), right_at=0.62,
    left_free=Free(heading(-48, -0.15), heading(-14, 1.5), heading(-4, 2.4), heading(160, 0.9)),
    brows=0.9, jaw=34.0, cape=(12.0, 20.0, 30.0), dangle=(0.1, 0.1),
)
FIST_DOWN = replace(
    YELLING, chest=(-5.0, 0.0, 8.0), head=(-10.0, 4.0, -10.0), jaw=30.0,
    shovel=replace(YELLING.shovel, at=(-0.98, -0.56, 1.98), along=(-0.36, -0.10, 1.0)),
    left_free=Free(heading(-40, -0.40), heading(-10, 0.75), heading(-4, 1.1), heading(160, 1.4)),
)
FIST_UP = replace(YELLING, head=(-17.0, -4.0, -6.0), jaw=38.0)

# He gives up: he sits down in the dust like a sack of it, and does not mean to get up again today.
REELING = replace(
    HURT, pelvis=(0.0, 0.10, -0.10), left=(-0.16, 0.0, 0.0, 0.08), right=(0.22, 0.0, 0.0, 0.12), hips=(-4.0, 5.0, 4.0),
    shovel=Hold((-0.66, -0.96, 1.30), (0.16, -0.62, 0.90), (0.0, -1.0, 0.0)), left_at=0.56, brows=1.0, jaw=12.0, dangle=(0.2, 0.1),
)
LETTING_GO = replace(
    REELING, pelvis=(0.0, 0.20, -0.22), hips=(4.0, 0.0, 0.0), spine=(6.0, 0.0, 0.0), chest=(8.0, 0.0, 0.0), head=(-14.0, 0.0, 0.0),
    left=(-0.22, 0.0, 0.0, 0.10), right=(-0.08, 0.0, 0.0, 0.14),
    shovel=Hold((-0.94, -0.62, 1.14), (-0.26, -0.18, 1.0), (0.0, -1.0, 0.2), True),
    left_free=Free(heading(-72, -0.7), heading(-40, -0.2), heading(-35, 0.3), heading(-30, 3.0)), left_open=0.9, right_open=0.3,
)
SITTING = replace(
    GUARD, pelvis=(0.0, 0.34, -0.60), hips=(-6.0, 0.0, 0.0), spine=(10.0, 0.0, 0.0), chest=(12.0, 0.0, 0.0), head=(10.0, 0.0, 0.0),
    left=(-0.34, 0.03, -58.0, 0.16), right=(-0.34, 0.03, -58.0, 0.18),
    shovel=Hold((-1.36, -0.42, 0.105), (-0.42, -1.0, -0.05), (0.0, 0.05, 1.0), True),
    right_free=Propped((-0.90, -0.20, 0.13), (-0.25, -1.0, 0.0)), left_free=Propped((0.92, -0.26, 0.13), (0.35, -1.0, 0.0)),
    left_open=1.0, right_open=1.0, right_thumb=1.0, brows=0.8, jaw=16.0, cape=(14.0, 40.0, 84.0), dangle=(0.1, 0.1), aside=1.0,
)
FALLING = replace(
    SITTING, pelvis=(0.0, 0.32, -0.42), left=(-0.30, 0.06, -26.0, 0.14), right=(-0.26, 0.05, -26.0, 0.16), hips=(0.0, 0.0, 0.0),
    shovel=Hold((-1.24, -0.62, 0.62), (-0.40, -0.75, 0.62), (0.0, 0.4, 1.0), True),
    right_free=Free(heading(75, -0.4), heading(50, 0.1), heading(40, 0.4), (0.0, 0.0, 1.0)),
    left_free=Free(heading(-75, -0.4), heading(-50, 0.1), heading(-40, 0.4), (0.0, 0.0, 1.0)),
    cape=(22.0, 50.0, 80.0), jaw=26.0, brows=1.0,
)
# The pose he keeps while he talks.
SPENT = replace(
    SITTING, pelvis=(0.0, 0.34, -0.61), spine=(12.0, 0.0, 0.0), chest=(13.0, 2.0, 0.0), head=(2.0, 5.0, 6.0),
    left=(-0.34, 0.03, -52.0, 0.20), right=(-0.34, 0.03, -52.0, 0.22), brows=0.2, jaw=4.0, dangle=(0.0, 0.0),
)
INHALING = replace(SPENT, spine=(5.0, 0.0, 0.0), chest=(3.0, 0.0, 0.0), head=(-4.0, 0.0, 0.0), jaw=15.0, brows=0.8)
SHRUGGING = replace(
    SPENT, spine=(8.0, 0.0, 3.0), chest=(8.0, 0.0, 4.0), head=(-12.0, -7.0, -4.0), brows=0.9,
    left_free=Free(heading(-62, -1.1), heading(-48, 0.25), heading(-45, 0.2), heading(150, -2.0)), left_open=1.0,
)
THIS_WAY = replace(
    SPENT, spine=(6.0, 0.0, -6.0), chest=(5.0, -3.0, -8.0), head=(-14.0, 8.0, -6.0), brows=-0.2,
    right_free=Free(heading(75, -0.25), heading(88, 1.9), (-0.20, -0.50, 0.80), (-0.89, -0.02, -0.235)), right_open=-0.25, right_thumb=1.0,
)
OVER_THERE = replace(
    THIS_WAY, chest=(3.0, -4.0, -12.0), head=(-12.0, 10.0, -30.0), brows=0.6,
    right_free=Free(heading(84, 0.05), heading(112, 1.7), (-0.20, -0.35, 0.90), (-0.956, -0.02, -0.22)),
)

SIT_TALK = 240
SITTING_WORDS = [
    (0, SPENT, ease), (24, INHALING, ease), (46, SHRUGGING, ease), (72, SHRUGGING, ease), (100, THIS_WAY, ease), (112, OVER_THERE, ease),
    (124, THIS_WAY, ease), (136, OVER_THERE, ease), (156, OVER_THERE, ease), (184, SPENT, ease), (206, INHALING, ease), (240, SPENT, ease),
]
# name: frames, keys, thuds of the belly, shiver.
CLIPS = {
    "slam": (78, [(0, GUARD, ease), (8, DIP, ease), (16, LIFTING, gather), (25, RAISED, settle), (35, RAISED_HELD, ease), (39, TIPPING, gather), (42, SLAM, steady), (50, SLAM_HELD, settle), (57, TUGGING, ease), (59, TUGGING, ease), (66, LOOSE, settle), (78, GUARD, ease)], (42, 64), (24, 36, 0.010)),
    "slash_1": (48, [(0, GUARD, ease), (7, SWUNG_PAST, gather), (15, RIGHT_BACK, settle), (20, RIGHT_HELD, ease), (27, RIGHT_BLOW, gather), (33, RIGHT_THROUGH, steady), (39, RIGHT_DRAGGED, settle), (48, LEFT_BACK, ease)], (27,), None),
    "slash_2": (60, [(0, LEFT_BACK, ease), (15, LEFT_HELD, ease), (24, LEFT_BLOW, gather), (31, LEFT_THROUGH, steady), (39, LEFT_DRAGGED, settle), (60, GUARD, ease)], (24,), None),
    "roar": (78, [(0, GUARD, ease), (14, SWALLOWED, ease), (24, FIST_UP, settle), (30, FIST_DOWN, ease), (36, FIST_UP, ease), (42, FIST_DOWN, ease), (48, FIST_UP, ease), (54, FIST_DOWN, ease), (60, FIST_UP, ease), (78, GUARD, ease)], (24, 36, 48), None),
    "hurt": (20, [(0, GUARD, ease), (5, HURT, settle), (20, GUARD, ease)], (3,), None),
    "death": (130, [(0, GUARD, ease), (10, REELING, settle), (24, LETTING_GO, ease), (34, FALLING, gather), (41, SITTING, gather), (56, SPENT, settle), (72, INHALING, ease), (90, SPENT, ease), (108, INHALING, ease), (130, SPENT, ease)], (41,), None),
}

start()
rig = skeleton(BUILD, EXTRAS)
for part in (legs, trunk, mantle, arms, face, hood, belongings, shovel):
    part()
moves = Moves(rig, BUILD)


LOOSE_THINGS = [
    Dangling(("cape1", "cape2", "cape3"), bounces=1.5, calm=0.42, heavy=0.0, airy=0.30, covers="back", least=0.10, highest=64, hem=0.24, is_broad=True),
    Dangling(("lantern",), bounces=1.7, calm=0.14, heavy=0.0, airy=0.0, highest=175),
    Dangling(("keys",), bounces=2.3, calm=0.16, heavy=0.0, airy=0.0, highest=175),
]


def record(name, frames, pose, **more):
    wind = (0, GAIT.speed if name == "run" else 0, 0)
    pose = dangle(rig, LOOSE_THINGS, pose, frames, more.get("loops", False), wind)
    moves.worst = 0.0
    rig.clip(name, frames, pose, **more)
    if moves.worst > 0.01:
        print(f"MODEL gravedigger: in {name} a hand stays {moves.worst:.2f} m away from the shaft")


record("idle", 180, moves.idle, loops=True, every=2)
record("run", GAIT.frames, moves.run, loops=True)
record("talk", 180, moves.talk, loops=True, every=2)
record("sit_talk", SIT_TALK, moves.sit_talk, loops=True, every=2)
for name, (frames, keys, thuds, shiver) in CLIPS.items():
    record(name, frames, moves.play(keys, frames, thuds, shiver))
finish("gravedigger", rig)
