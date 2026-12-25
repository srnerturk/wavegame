"""The last boss: the king who took the sun out of the sky and broke it. A starved giant in court armour, under a
mantle far too wide for him, with a beard of marble on a closed mask and what is left of the sun on his brow.

He sits on the bone "seat" of walking_throne.py. In sit and at the start of rise his pelvis is at SITTING above the
model's origin; standing it rests at PELVIS. His sword is a model of its own, items/royal_sword.py, held in hand.R."""
import os
import sys
from dataclasses import replace

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from biped import *  # noqa: E402,F403
from regalia import CROWN_SIZE, crown, put_on  # noqa: E402

HIP, KNEE, ANKLE = (0.115, 0.0, 1.20), (0.13, -0.03, 0.665), (0.14, 0.0, 0.11)
SHOULDER, ELBOW, WRIST = (0.285, 0.0, 1.83), (0.40, 0.03, 1.46), (0.45, -0.05, 1.09)
BUILD = Build(HIP, KNEE, ANKLE, 0.27, SHOULDER, ELBOW, WRIST, waist=1.32, chest=1.56, neck=1.94, crown=2.38)
GAIT = Gait(speed=3.4, frames=34, stance=0.34, front=-0.32)
PELVIS = HIP[2] + 0.02
SITTING = 1.16
CAPE_TOP, CAPE_HEM = 1.90, 0.05
CAPE_JOINTS = [(0.17, 1.88), (0.27, 1.45), (0.36, 1.00), (0.46, 0.54), (0.58, 0.08)]
CROWN_AT = (0, -0.005, 2.305)
FINGERS = 0.10

EXTRAS = {
    f"cape{i + 1}": (f"cape{i}" if i else "chest", (0, *CAPE_JOINTS[i]), (0, *CAPE_JOINTS[i + 1])) for i in range(4)
} | {
    "tabard1": ("hips", (0, -0.17, 1.26), (0, -0.21, 0.88)),
    "tabard2": ("tabard1", (0, -0.21, 0.88), (0, -0.24, 0.48)),
    "beard": ("head", (0, -0.17, 2.05), (0, -0.23, 1.72)),
    "crown": ("head", CROWN_AT, (0, CROWN_AT[1], CROWN_AT[2] + 0.2)),
}
for letter, sign in SIDES.items():
    EXTRAS[f"fingers.{letter}"] = (f"hand.{letter}", (WRIST[0] * sign, WRIST[1] - FINGERS, WRIST[2]), (WRIST[0] * sign, WRIST[1] - FINGERS - 0.12, WRIST[2]))


# --- shape -------------------------------------------------------------------------------------


def along(begin, end):
    return (Vector(end) - Vector(begin)).to_track_quat("Z", "Y").to_euler()


def faded(part, colour, share):
    """Mixes in a second colour. share(place) runs from 0 to 1."""
    other = PALETTE[colour][1]
    colours = part.data.color_attributes["Color"].data
    for vertex in part.data.vertices:
        s = min(1, max(0, share(vertex.co)))
        colours[vertex.index].color = (*(mix(c, w, s) for c, w in zip(colours[vertex.index].color, other)), 1)
    return part


def legs():
    for s, k in SIDES.items():
        hip, knee, ankle = (Vector(side(p, k)) for p in (HIP, KNEE, ANKLE))
        on(f"thigh.{s}")
        tube("mail", hip, knee, 0.088, 0.06, 7)
        sheet("black_steel", lambda u, v: (k * (0.122 + 0.012 * v) + (0.100 - 0.026 * v) * math.sin((u - 0.5) * 3.6), -0.015 * v - (0.104 - 0.024 * v) * math.cos((u - 0.5) * 3.6), 1.10 - 0.36 * v), 6, 2, 0.014)
        # A long hip plate hangs outside of each thigh, like the leaf of a dead flower.
        plate("parade_steel", [(-0.095, 0.02), (0.095, 0.02), (0.105, -0.16), (0.0, -0.40), (-0.105, -0.16)], 0.02, (0.215 * k, 0.0, 1.20), (0, k * -0.13, PI / 2), 0.006)
        plate("dead_gold", [(-0.012, 0.0), (0.012, 0.0), (0.0, -0.33)], 0.034, (0.217 * k, 0.0, 1.19), (0, k * -0.13, PI / 2), 0)
        on(f"shin.{s}")
        lathe("black_steel", [(0.047, 0.0), (0.05, 0.14), (0.074, 0.36), (0.062, 0.48)], ankle, along(ankle, knee), n=9)
        plate("dead_gold", [(-0.04, 0.12), (-0.082, 0.42), (-0.092, 0.66), (-0.052, 0.66), (-0.05, 0.42)], 0.018, (0.135 * k, 0, 0.03), (0, 0, PI / 2), 0)
        # Knee guards beaten into small suns.
        lathe("dead_gold", [(0.062, -0.01), (0.054, 0.02), (0.0005, 0.035)], knee + Vector((0, -0.055, 0.0)), (PI / 2, 0, 0), n=8, sharp=20)
        for i in range(3):
            a = PI * (0.25 + 0.25 * i)
            lathe("dead_gold", [(0.017, 0.05), (0.0005, 0.105)], knee + Vector((0, -0.055, 0.0)), Vector((math.cos(a), -0.1, math.sin(a))).to_track_quat("Z", "Y").to_euler(), n=4, sharp=5)
        on(f"foot.{s}")
        lathe("black_steel", [(0.062, -0.08), (0.066, -0.02), (0.055, 0.05)], ankle + Vector((0, 0.01, -0.025)), n=8)
        ball("black_steel", (0.14 * k, -0.08, 0.055), (0.064, 0.10, 0.054), n=8)
        on(f"toe.{s}")
        lathe("parade_steel", [(0.056, 0), (0.044, 0.07), (0.0005, 0.20)], (0.14 * k, -0.145, 0.036), (PI / 2, 0, 0), (1, 0.55, 1), n=7)


def torso():
    on("hips")
    lathe("mail", [(0.175, 1.08), (0.165, 1.18), (0.135, 1.32)], scale=(1, 0.84, 1), n=10)
    lathe("black_steel", [(0.195, 1.17), (0.178, 1.235), (0.15, 1.29)], scale=(1, 0.86, 1), n=12)
    ring("dead_gold", (0, 0, 1.235), 0.18, 0.018, scale=(1, 0.87, 1), n=12, sides=4)
    # The clasp of the belt is an empty eclipse.
    ring("dead_gold", (0, -0.175, 1.235), 0.052, 0.013, (PI / 2, 0, 0), n=10, sides=4)
    lathe("black", [(0.045, 0), (0.0005, 0.012)], (0, -0.165, 1.235), (PI / 2, 0, 0), n=9)
    on("spine")
    # Starved: the waist is as narrow as a bundle of ribs.
    lathe("black_steel", [(0.138, 1.29), (0.126, 1.38), (0.15, 1.52), (0.17, 1.58)], scale=(1, 0.84, 1), n=12)
    for i in range(4):
        z = 1.345 + 0.058 * i
        r = 0.134 + 0.010 * i
        for k in (-1, 1):
            a = [Vector((k * r * math.sin(t), -0.86 * r * math.cos(t), z - 0.05 * (1 - t / 1.7) ** 2)) for t in (0.12, 0.85, 1.7)]
            for b, c in zip(a, a[1:]):
                tube("parade_steel", b, c, 0.014, 0.012, 4)
    on("chest")
    lathe("black_steel", [(0.16, 1.54), (0.20, 1.64), (0.225, 1.75), (0.20, 1.84), (0.11, 1.92)], scale=(1, 0.8, 1), n=14, sharp=45)
    lathe("dead_gold", [(0.012, -0.16), (0.022, 0.0), (0.012, 0.14)], (0, -0.178, 1.67), (0.12, 0, 0), n=4, sharp=5)
    lathe("parade_steel", [(0.115, 1.87), (0.10, 1.95), (0.09, 2.02)], (0, 0, 0), n=10)
    # Where the sun once was: a hollow in the breastplate with a rim of rays, and one spark left in it.
    ring("dead_gold", (0, -0.192, 1.74), 0.055, 0.012, (PI / 2 + 0.1, 0, 0), n=10, sides=4)
    lathe("black", [(0.05, 0), (0.0005, 0.02)], (0, -0.182, 1.74), (PI / 2 + 0.1, 0, 0), n=9)
    ball("candle", (0, -0.198, 1.735), (0.018, 0.012, 0.024), n=6)
    for i in range(7):
        a = -0.2 + (PI + 0.4) * i / 6
        lathe("dead_gold", [(0.014, 0.06), (0.0005, 0.125)], (0, -0.186, 1.74), Vector((math.cos(a), 0.12 + 0.3 * abs(math.cos(a)), math.sin(a))).to_track_quat("Z", "Y").to_euler(), n=4, sharp=5)


def tabard():
    def cloth(u, v):
        a = (u - 0.5) * 2
        torn = (0.0, 0.16, 0.05, 0.02, 0.10, 0.04, 0.0)[round(u * 6)] * max(0, (v - 0.5) * 2)
        return a * (0.075 + 0.055 * v), -0.168 - 0.075 * v + 0.04 * a * a, 1.225 - (0.80 - torn) * v

    def share(place):
        s = ease((1.02 - place.z) / 0.28)
        return {"tabard1": 1 - s, "tabard2": s}

    on("tabard1")
    weigh(faded(sheet("bordeaux", cloth, 6, 7, 0.014), "bordeaux_dark", lambda p: (0.75 - p.z) / 0.35), share)
    for k in (0.0, 1.0):
        points = [Vector(cloth(k, v / 4)) + Vector((0, -0.008, 0)) for v in range(4)]
        for a, b in zip(points, points[1:]):
            weigh(tube("dead_gold", a, b, 0.009, 0.009, 4), share)
    # The crown of the house, sewn on.
    emblem = plate("dead_gold", [(-0.05, 0), (0.05, 0), (0.065, 0.075), (0.028, 0.04), (0.0, 0.10), (-0.028, 0.04), (-0.065, 0.075)], 0.012, (0, -0.222, 0.90), (0.09, 0, 0), 0)
    weigh(emblem, share)


def arms():
    for s, k in SIDES.items():
        shoulder, elbow, wrist = (Vector(side(p, k)) for p in (SHOULDER, ELBOW, WRIST))
        on(f"upper_arm.{s}")
        tube("mail", shoulder, elbow, 0.062, 0.046, 7)
        # Lames that hang down like folded wings: nothing on him points up but the crown.
        for i, r in enumerate((0.15, 0.13, 0.108)):
            at = shoulder.lerp(elbow, 0.08 + 0.22 * i) + Vector((0.012 * k, 0, 0.0))
            lathe("parade_steel" if i % 2 else "black_steel", [(r, -0.055), (r * 0.94, 0.0), (r * 0.66, 0.055), (0.0005, 0.075)], at, (0, k * (0.55 - 0.08 * i), 0), n=9)
            tilt = 0.55 - 0.08 * i
            ring("dead_gold", at - Vector((k * math.sin(tilt), 0, math.cos(tilt))) * 0.053, r, 0.008, (0, k * tilt, 0), n=10, sides=4)
        on(f"fore_arm.{s}")
        ball("black_steel", elbow, 0.056, n=7)
        lathe("dead_gold", [(0.045, 0), (0.032, 0.03), (0.0005, 0.13)], elbow + Vector((0.02 * k, 0.03, 0)), Vector((0.45 * k, 1, 0.1)).to_track_quat("Z", "Y").to_euler(), n=6, sharp=25)
        lathe("black_steel", [(0.045, 0.03), (0.05, 0.14), (0.058, 0.24), (0.092, 0.35)], elbow, along(elbow, wrist), n=9)
        ring("dead_gold", elbow.lerp(wrist, 0.93), 0.09, 0.01, along(elbow, wrist), n=9, sides=4)
        hand(s, k, wrist)


def hand(s, k, wrist):
    """Long thin fingers. The right ones have closed around a grip and will not open again."""
    on(f"hand.{s}")
    ball("parade_steel", wrist + Vector((0, -0.045, 0.018 if s == "R" else 0)), (0.056, 0.07, 0.036 if s == "L" else 0.05), n=8)
    if s == "R":
        for i in range(4):
            y = -0.012 - 0.026 * i
            on("hand.R")
            tube("black_steel", wrist + Vector((-0.045, y - 0.015, 0.03)), wrist + Vector((-0.052, y - 0.015, -0.032)), 0.0165, 0.014, 5)
            on("fingers.R")
            tube("black_steel", wrist + Vector((-0.05, y - 0.015, -0.034)), wrist + Vector((0.02, y - 0.015, -0.046)), 0.014, 0.011, 5)
        on("hand.R")
        tube("black_steel", wrist + Vector((0.045, -0.02, 0.02)), wrist + Vector((0.02, -0.085, -0.03)), 0.017, 0.012, 5)
        return
    for i in range(4):
        x, long = (i - 1.5) * 0.028, (0.085, 0.10, 0.098, 0.08)[i]
        spread = (i - 1.5) * 0.15
        knuckle = wrist + Vector((x, -0.095, 0.0))
        ahead = Vector((math.sin(spread), -math.cos(spread), 0.0))
        on("hand.L")
        ball("dead_gold", knuckle + Vector((0, 0, 0.012)), 0.018, n=5)
        on("fingers.L")
        joint = knuckle + ahead * long
        tube("black_steel", knuckle, joint, 0.0155, 0.013, 5)
        lathe("parade_steel", [(0.0135, -0.005), (0.012, 0.035), (0.0005, 0.12)], joint, (ahead + Vector((0, 0, -0.35))).to_track_quat("Z", "Y").to_euler(), n=5)
    on("hand.L")
    root = wrist + Vector((-0.045, -0.035, -0.005))
    joint = root + Vector((-0.05, -0.06, -0.012))
    tube("black_steel", root, joint, 0.0165, 0.013, 5)
    lathe("parade_steel", [(0.013, 0), (0.0005, 0.09)], joint, Vector((-0.3, -1, -0.3)).to_track_quat("Z", "Y").to_euler(), n=5)


def mantle():
    """White fur on a king of marble, and a collar that stands behind his head like an open fan."""
    on("chest")

    def fur(u, v):
        a = 2 * PI * u
        out = mix(0.13, 0.345, v**0.8)
        back = max(0.0, math.sin(a))
        front = max(0.0, -math.sin(a)) ** 2
        return out * math.cos(a) * 1.06, 0.01 + out * math.sin(a) * 0.80, 1.955 - 0.15 * v**1.6 - 0.05 * back * v - 0.06 * front

    sheet("marble_pale", fur, 14, 2, 0.05)
    for i in range(19):
        a = 2 * PI * (i + 0.5) / 19
        for v, tall, r in ((1.0, 0.15, 0.052), (0.55, 0.12, 0.045)):
            if v < 1 and i % 2:
                continue
            at = Vector(fur((i + 0.5 * (v < 1)) / 19 % 1, v)) + Vector((0, 0, 0.012))
            way = Vector((math.cos(a), 0.85 * math.sin(a), -0.9 if v == 1 else -0.35))
            lathe("marble_pale", [(r, 0), (r * 0.75, tall * 0.4), (0.0005, tall)], at, way.to_track_quat("Z", "Y").to_euler(), n=5, sharp=20)
            if i % 3 == 0:
                # Ermine: every third tuft has a black tail.
                lathe("black", [(r * 0.42, tall * 0.62), (0.0005, tall * 1.12)], at, way.to_track_quat("Z", "Y").to_euler(), n=4)
    for k in (-1, 1):
        lathe("dead_gold", [(0.055, 0), (0.045, 0.02), (0.0005, 0.035)], (0.175 * k, -0.215, 1.83), (PI / 2 - 0.5, 0, k * 0.4), n=8, sharp=20)
    for i in range(6):
        share = i / 5
        ball("dead_gold", (mix(-0.16, 0.16, share), -0.25 - 0.03 * math.sin(PI * share), 1.815 - 0.075 * math.sin(PI * share)), 0.015, n=5)

    def fan(u, v):
        a = (u - 0.5) * 2 * 1.25
        out = mix(0.15, 0.33, v)
        point = 0.055 * (1 - abs((u * 6) % 1 - 0.5) * 2) * v
        broken = 0.09 * max(0, 1 - abs(u - 0.2) / 0.1) * v
        return out * math.sin(a), 0.045 + out * 0.62 * math.cos(a), 1.90 + (0.30 + 0.07 * math.cos(a)) * v - point - broken

    sheet("bordeaux", fan, 12, 3, 0.018)
    for i in range(7):
        begin, end = Vector(fan(i / 6, 0)), Vector(fan(i / 6, 1))
        if i != 1:
            tube("dead_gold", begin, end + (end - begin) * 0.10, 0.012, 0.007, 4)


def cape():
    """It was made to be carried by six pages. Now he drags it through the ruins."""
    lengths = [1.0, 0.88, 0.97, 0.80, 0.95, 1.0, 0.74, 0.93, 1.0, 0.84, 0.70, 0.96, 0.86, 0.98, 0.9]

    def shape(u, v):
        a = (u - 0.5) * 2
        wide = 0.27 + 0.33 * v
        fold = 0.034 * math.sin(u * PI * 7) * min(1, v * 1.5)
        hem = mix(1.0, lengths[round(u * 14)], max(0, (v - 0.55) / 0.45))
        return a * wide, 0.16 + 0.06 * (1 - a * a) + 0.38 * v**1.25 + fold, CAPE_TOP - (CAPE_TOP - CAPE_HEM) * v * hem

    def share(place):
        v = (CAPE_TOP - place.z) / (CAPE_TOP - CAPE_HEM) * 4
        if v < 0.3:
            return {"chest": 1 - v / 0.3, "cape1": v / 0.3}
        joint = min(3, max(1, round(v)))
        s = ease((v - joint + 0.4) / 0.8)
        return {f"cape{joint}": 1 - s, f"cape{joint + 1}": s}

    on("chest")
    weigh(faded(sheet("bordeaux", shape, 14, 11, 0.016), "bordeaux_dark", lambda p: (0.95 - p.z) / 0.8 + 0.15 * math.sin(p.x * 29)), share)
    # A border of gold thread. It has come off where the hem is torn.
    for u in (0.0, 1.0):
        points = [Vector(shape(u, v / 7)) for v in range(1, 7)]
        for a, b in zip(points, points[1:]):
            weigh(tube("dead_gold", a, b, 0.012, 0.012, 3), share)


def mask():
    on("head")
    lathe("mail", [(0.105, 1.90), (0.09, 2.0), (0.11, 2.1)], n=9)
    ball("black_steel", (0, 0.015, 2.19), (0.158, 0.172, 0.175), n=10)

    def face(u, v):
        """The face from his own tomb: a hard brow, no eyes, cheeks sunk in under the bones."""
        a = (u - 0.5) * 2
        z = mix(1.985, 2.335, v)
        wide = through([(0, 0.060), (0.2, 0.105), (0.5, 0.140), (0.75, 0.146), (1.0, 0.140)], v)
        deep = through([(0, 0.205), (0.2, 0.205), (0.42, 0.195), (0.58, 0.178), (0.70, 0.222), (1.0, 0.200)], v)
        hollow = 0.030 * math.exp(-((v - 0.32) / 0.11) ** 2) * math.exp(-((abs(a) - 0.6) / 0.2) ** 2)
        socket = 0.048 * math.exp(-((v - 0.56) / 0.08) ** 2) * math.exp(-((abs(a) - 0.42) / 0.22) ** 2)
        cheek = 0.022 * math.exp(-((v - 0.45) / 0.06) ** 2) * math.exp(-((abs(a) - 0.62) / 0.2) ** 2)
        return a * wide, -deep + 0.125 * a * a + hollow + socket - cheek, z

    faded(sheet("marble_pale", face, 12, 13, 0.016), "paper", lambda _p: 0.7)
    nose = [(0, -0.19, 2.225), (-0.017, -0.20, 2.2), (0.017, -0.20, 2.2), (-0.028, -0.205, 2.105), (0.028, -0.205, 2.105), (0, -0.262, 2.11), (0, -0.232, 2.2), (0, -0.21, 2.09)]
    faded(mesh("marble_pale", nose, [(0, 1, 6), (0, 6, 2), (1, 3, 5, 6), (6, 5, 4, 2), (3, 7, 5), (5, 7, 4), (1, 0, 2, 4, 7, 3)], sharp=30), "paper", lambda _p: 0.75)
    for k in (-1, 1):
        ball("black", (0.058 * k, -0.166, 2.178), (0.043, 0.022, 0.024), (0, 0.22 * k, 0), n=8)
        ball("eye_hollow", (0.058 * k, -0.184, 2.176), (0.026, 0.01, 0.009), (0, 0.22 * k, 0), n=7)
        faded(tube("marble_pale", (0.016 * k, -0.225, 2.198), (0.118 * k, -0.158, 2.238), 0.019, 0.009, 5), "paper", lambda _p: 0.7)
        # The mask is held by a rim of old gold.
        points = [Vector(face(0.5 + 0.5 * k, v / 5)) for v in range(6)]
        for a, b in zip(points, points[1:]):
            tube("dead_gold", a, b, 0.012, 0.012, 4)
    # It cracked on the day the sun did.
    crack = [Vector(face(u, v)) + Vector((0, -0.010, 0)) for u, v in ((0.68, 1.0), (0.62, 0.80), (0.71, 0.66), (0.70, 0.42), (0.78, 0.26))]
    for a, b in zip(crack, crack[1:]):
        tube("black", a, b, 0.007, 0.005, 4)


def beard():
    """Carved locks that taper to a point on his chest."""
    def share(place):
        s = ease((2.06 - place.z) / 0.10)
        return {"head": 1 - s, "beard": s}

    on("beard")
    locks = [(0.0, 0.34, 0.046, 0.0), (-0.042, 0.28, 0.038, 0.006), (0.042, 0.27, 0.038, 0.006), (-0.078, 0.20, 0.032, 0.03), (0.078, 0.20, 0.032, 0.03), (-0.02, 0.24, 0.034, -0.014), (0.022, 0.22, 0.034, -0.014)]
    for x, long, r, back in locks:
        way = Vector((-x * 1.1, -0.42, -1))
        lock = lathe("marble_pale", [(r * 0.7, -0.02), (r, long * 0.18), (r * 0.72, long * 0.6), (0.0005, long)], (x, -0.195 + back, 2.055), way.to_track_quat("Z", "Y").to_euler(), n=6, sharp=25)
        weigh(faded(lock, "paper", lambda _p: 0.7), share)
    for k in (-1, 1):
        weigh(faded(tube("marble_pale", (0.008 * k, -0.232, 2.086), (0.088 * k, -0.178, 2.045), 0.017, 0.006, 5), "paper", lambda _p: 0.75), share)


def crowned():
    on("crown")
    put_on(crown(), CROWN_AT, (-0.05, 0.05, 0), CROWN_SIZE)


# --- movement ----------------------------------------------------------------------------------


def way(direction):
    return Vector(direction).normalized()


@dataclass(frozen=True)
class Pose:
    """One moment of the whole body. Turns are (x, y, z) degrees, as Rig.turn takes them.
    A foot is (y on the floor, height above it, tilt, how far out). Arms are (upper, fore) directions."""

    pelvis: tuple = (0.0, 0.02, -0.03)
    hips: tuple = (0.0, 0.0, 8.0)
    spine: tuple = (-2.0, 0.0, 3.0)
    chest: tuple = (0.0, 0.0, 4.0)
    head: tuple = (5.0, 0.0, -13.0)
    left: tuple = (-0.17, 0.0, 0.0, 0.05)
    right: tuple = (0.17, 0.0, 0.0, 0.09)
    sword_arm: object = (heading(62, -1.9), heading(30, -1.25))
    sword: object = heading(24, -0.50)
    flat: object = heading(-66)
    free_arm: object = (heading(-75, -2.1), heading(-22, -0.75))
    free_hand: object = heading(-10, -0.25)
    palm: object = (0.0, 0.0, 1.0)  # Where the back of the free hand faces.
    fingers: float = 22.0
    cape: tuple = (10.0, 11.0, 13.0, 16.0)
    sway: float = 0.0
    tabard: tuple = (5.0, 5.0)


GUARD = Pose()
NUMBERS = ("pelvis", "hips", "spine", "chest", "head", "left", "right", "cape", "tabard")
SINGLE = ("sway", "fingers")
ARMS = {s: [f"{bone}.{s}" for bone in ("upper_arm", "fore_arm", "hand")] for s in SIDES}


def steady(s):
    return s


def gather(s):
    """Starts slowly and arrives at full speed: a blow."""
    return s**1.8


def settle(s):
    """Leaves at full speed and comes to rest."""
    return 1 - (1 - s) ** 1.8


class Moves(Biped):
    def show(self, a, b=None, share=0.0):
        """The body between two poses. Arms turn in their joints, so a blade travels along an arc."""
        b = b or a
        rig = self.rig
        now = {name: tuple(mix(p, q, share) for p, q in zip(getattr(a, name), getattr(b, name))) for name in NUMBERS}
        now |= {name: mix(getattr(a, name), getattr(b, name), share) for name in SINGLE}
        rig.moved["pelvis"] = now["pelvis"]
        rig.turn("pelvis", *now["hips"])
        for name in ("spine", "chest", "head"):
            rig.turn(name, *now[name])
        for name in ("left", "right"):
            y, height, tilt, wide = now[name]
            self.leg(name[0].upper(), (y - now["pelvis"][1], BUILD.ankle[2] + height), tilt, wide)
        for i, lift in enumerate(now["cape"], 1):
            r = math.radians(lift)
            rig.aim(f"cape{i}", (now["sway"] * i * 0.3, math.sin(r), -math.cos(r)))
        for i, lift in enumerate(now["tabard"], 1):
            r = math.radians(lift)
            rig.aim(f"tabard{i}", (0, -math.sin(r), -math.cos(r)))
        rig.aim("beard", rig.whole("head") @ Vector((0, -0.18, -1)) + Vector((0, 0, -0.8)))
        self.hold(a)
        begin = {bone: rig.turned[bone].copy() for s in SIDES for bone in ARMS[s]}
        self.hold(b)
        for bone, turn in begin.items():
            rig.turned[bone] = turn.slerp(rig.turned[bone], share)
        rig.turn("fingers.L", x=now["fingers"])

    def hold(self, pose):
        self.arm("R", way(pose.sword_arm[0]), way(pose.sword_arm[1]), way(pose.sword), pose.flat)
        self.arm("L", way(pose.free_arm[0]), way(pose.free_arm[1]), way(pose.free_hand), pose.palm)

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
        """He stands as if a hall were watching. Only the cape and the fingers are alive."""
        a = 2 * PI * p
        breath, late = math.sin(a), math.sin(a - 0.9) + math.sin(0.9)
        self.show(replace(
            GUARD,
            pelvis=(0.0, 0.02, -0.03 + 0.010 * breath),
            chest=(-1.4 * breath, 0.0, 4.0),
            head=(5.0 + 1.2 * breath, 0.0, -13.0 + 6 * math.sin(a - 0.5)),
            sword=heading(24 + 3 * breath, -0.50 + 0.04 * late),
            fingers=22 + 16 * math.sin(2 * a),
            free_hand=heading(-10, -0.25 + 0.12 * breath),
            cape=(10.0 + 0.6 * breath, 11.0 + breath, 13.0 + 2.0 * late, 16.0 + 3.0 * late),
            sway=0.05 * math.sin(a - 0.4),
            tabard=(5.0 + breath, 5.0 + 2 * late),
        ))

    def run(self, p):
        """Long strides, the point of the sword low beside him and one hand already reaching for you."""
        swing, wave = math.cos(2 * PI * (p - 0.02)), 4 * PI * p
        self.show(replace(
            GUARD,
            pelvis=(0.0, 0.0, -0.10 + 0.035 * math.sin(wave - 0.75 * PI)),
            hips=(6.0, 0.0, -9.0 * swing),
            spine=(8.0, 0.0, 7.0 * swing),
            chest=(6.0, 0.0, 8.0 * swing),
            head=(-10.0, 0.0, -6.0 * swing),
            sword_arm=(heading(112, -1.35) + Vector((0, 0.2 * swing, 0)), heading(85, -0.95)),
            sword=heading(128 + 5 * swing, -0.30 + 0.06 * swing),
            flat=heading(38, 0.6),
            free_arm=(heading(-30, -1.0) + Vector((0, 0.35 * swing, 0)), heading(-6, -0.12 - 0.15 * swing)),
            free_hand=heading(-4, 0.1),
            fingers=14 + 10 * swing,
            cape=(30.0 + 3 * math.sin(wave), 41.0 + 5 * math.sin(wave - 0.9), 50.0 + 8 * math.sin(wave - 1.8), 57.0 + 11 * math.sin(wave - 2.7)),
            sway=0.10 * swing,
            tabard=(20 + 14 * abs(swing), -4 + 16 * math.sin(wave - 1.0)),
        ))
        self.run_legs(p, GAIT)

    def sit(self, p):
        a = 2 * PI * p
        breath = math.sin(a)
        self.show(replace(
            SEATED,
            chest=(SEATED.chest[0] + 1.5 * breath, 0.0, SEATED.chest[2]),
            head=(SEATED.head[0] - breath, SEATED.head[1], SEATED.head[2] + 5 * math.sin(a - 0.6)),
            sword=way(SEATED.sword) + Vector((0.03 * math.sin(a - 0.5), 0, 0)),
            fingers=SEATED.fingers + 22 * max(0.0, math.sin(3 * a)) * (p < 0.5),
        ))

    def drain(self, p):
        """He opens his arms, and the light of somebody else runs into the hollow in his chest."""
        a = 2 * PI * p
        pull, late = math.sin(2 * a), math.sin(2 * a - 0.9)
        self.show(replace(
            OPEN,
            pelvis=(0.0, 0.05, -0.05 + 0.015 * pull),
            chest=(OPEN.chest[0] - 3.0 * pull, 0.0, 0.0),
            head=(OPEN.head[0] - 2 * pull, 2.5 * math.sin(a), 0.0),
            free_arm=(heading(-82, 0.12 + 0.08 * pull), heading(-58, 0.62 + 0.10 * late)),
            sword_arm=(heading(82, 0.12 + 0.08 * pull), heading(62, 0.50 + 0.10 * late)),
            fingers=-12 + 16 * late,
            cape=(16.0 + 2 * pull, 24.0 + 4 * late, 36.0 + 6 * math.sin(2 * a - 1.6), 50.0 + 10 * math.sin(2 * a - 2.4)),
            sway=0.14 * math.sin(a),
            tabard=(12.0 + 5 * pull, 22.0 + 9 * late),
        ))

    def fall(self, p):
        """Over and over, and nothing to hold on to. The crown is no longer with him: it stays above and rolls."""
        a = 2 * PI * p
        self.show(replace(
            GUARD,
            pelvis=(0.0, 0.0, 0.0),
            hips=(0.0, 0.0, 0.0),
            spine=(-14 + 10 * math.sin(a), 0.0, 9 * math.sin(2 * a)),
            chest=(-12 + 8 * math.sin(a), 0.0, 9 * math.sin(2 * a)),
            head=(-20 + 10 * math.cos(a), 12 * math.sin(a), 0.0),
            left=(-0.34 * math.cos(2 * a), 0.30 + 0.12 * math.sin(2 * a), -18.0, 0.20),
            right=(0.34 * math.cos(2 * a), 0.30 - 0.12 * math.sin(2 * a), -18.0, 0.20),
            sword_arm=(heading(75, 0.35 + 0.8 * math.sin(2 * a)), heading(45, 0.6 + 0.9 * math.cos(2 * a))),
            sword=heading(70, 0.9),
            free_arm=(heading(-75, 0.35 - 0.8 * math.sin(2 * a)), heading(-45, 0.6 - 0.9 * math.cos(2 * a))),
            free_hand=heading(-30, 1.2),
            palm=heading(150),
            fingers=-10 + 20 * math.sin(2 * a),
            cape=(50.0 + 8 * math.sin(2 * a), 80.0 + 14 * math.sin(2 * a - 0.8), 112.0 + 18 * math.sin(2 * a - 1.6), 138.0 + 22 * math.sin(2 * a - 2.4)),
            sway=0.2 * math.sin(a),
            tabard=(40.0 + 12 * math.sin(2 * a), 70.0 + 18 * math.sin(2 * a - 1)),
        ))
        # The whole man turns over around his pelvis, backwards.
        middle = Vector((0, 0, PELVIS))
        self.rig.turn("root", x=-360 * p)
        self.rig.moved["root"] = middle - self.rig.turned["root"] @ middle
        self.rig.sized["crown"] = 0.001


# He sits askew, one claw on the head of a marble lion, the sword upright on the other armrest.
SEATED = replace(
    GUARD, pelvis=(0.0, 0.0, SITTING - PELVIS), hips=(-5.0, 0.0, 0.0), spine=(-3.0, 3.0, 0.0), chest=(6.0, 3.0, -4.0), head=(12.0, 6.0, 8.0),
    left=(-0.64, 0.445, 0.0, 0.10), right=(-0.60, 0.445, 0.0, 0.12),
    sword_arm=(heading(82, -1.35), heading(24, 0.02)), sword=heading(78, 2.4), flat=heading(12),
    free_arm=(heading(-60, -1.35), heading(-14, 0.02)), free_hand=heading(-4, -0.35), fingers=34.0,
    cape=(9.0, 2.0, -82.0, -88.0), tabard=(84.0, 28.0),
)
LEANING = replace(
    SEATED, pelvis=(0.0, -0.14, SITTING - PELVIS + 0.02), hips=(16.0, 0.0, 0.0), spine=(16.0, 0.0, 0.0), chest=(12.0, 0.0, 0.0), head=(-18.0, 0.0, 0.0),
    left=(-0.50, 0.18, 0.0, 0.08), right=(-0.44, 0.10, 0.0, 0.10),
    sword_arm=(heading(80, -1.2), heading(22, -0.3)), sword=heading(30, 0.9), flat=heading(-60),
    free_arm=(heading(-70, -1.2), heading(-20, -0.35)), cape=(20.0, 16.0, 0.0, -30.0), tabard=(62.0, 14.0),
)
CROUCHED = replace(
    GUARD, pelvis=(0.0, -0.05, -0.26), hips=(14.0, 0.0, 4.0), spine=(14.0, 0.0, 2.0), chest=(12.0, 0.0, 2.0), head=(-16.0, 0.0, -6.0),
    left=(-0.28, 0.0, 0.0, 0.07), right=(0.02, 0.0, 0.0, 0.11),
    sword_arm=(heading(75, -1.4), heading(35, -0.8)), sword=heading(28, -0.30),
    free_arm=(heading(-80, -1.3), heading(-40, -0.6)), cape=(22.0, 24.0, 30.0, 40.0), tabard=(30.0, 8.0),
)
PROUD = replace(
    GUARD, pelvis=(0.0, 0.02, 0.0), spine=(-7.0, 0.0, 3.0), chest=(-8.0, 0.0, 4.0), head=(-3.0, 0.0, -10.0),
    left=(-0.17, 0.0, 0.0, 0.05), sword_arm=(heading(80, -1.3), heading(55, -1.0)), sword=heading(46, -0.60), flat=heading(-44),
    free_arm=(heading(-85, -1.3), heading(-55, -0.9)), cape=(8.0, 9.0, 16.0, 26.0),
)

HURT = replace(
    GUARD, pelvis=(0.0, 0.12, -0.08), spine=(-16.0, 0.0, 10.0), chest=(-13.0, 0.0, 14.0), head=(22.0, 8.0, -20.0),
    sword_arm=(heading(85, -0.9), heading(72, -0.6)), sword=heading(92, -0.4), flat=heading(0, 1),
    free_arm=(heading(-80, -0.6), heading(-25, 0.1)), free_hand=heading(-10, 0.6), palm=heading(180), fingers=-8.0, cape=(12.0, 18.0, 32.0, 46.0),
)

# From his right: the long blade waits behind him at the height of the shoulder.
RIGHT_BACK = replace(
    GUARD, pelvis=(0.0, 0.13, -0.13), hips=(0.0, 0.0, -18.0), spine=(-3.0, 0.0, -24.0), chest=(-3.0, 0.0, -28.0), head=(2.0, 0.0, 62.0),
    left=(-0.30, 0.0, 0.0, 0.07), right=(0.30, 0.0, 0.0, 0.12),
    sword_arm=(heading(96, 0.10), heading(116, 0.45)), sword=heading(150, 0.55), flat=heading(0, 1),
    free_arm=(heading(-8, -0.30), heading(8, 0.05)), free_hand=heading(4, 0.25), fingers=4.0, cape=(9.0, 10.0, 13.0, 18.0), sway=-0.12,
)
RIGHT_HELD = replace(RIGHT_BACK, pelvis=(0.0, 0.16, -0.15), chest=(-3.0, 0.0, -32.0), head=(2.0, 0.0, 66.0), sword=heading(157, 0.58))
RIGHT_BLOW = replace(
    GUARD, pelvis=(0.0, -0.26, -0.20), hips=(9.0, 0.0, 10.0), spine=(9.0, 0.0, 10.0), chest=(7.0, 0.0, 14.0), head=(-14.0, 0.0, -32.0),
    left=(-0.62, 0.0, 0.0, 0.07), right=(0.40, 0.03, 26.0, 0.12),
    sword_arm=(heading(22, -0.35), heading(8, -0.30)), sword=heading(2, -0.20), flat=heading(0, 1),
    free_arm=(heading(-120, -0.6), heading(-138, -0.4)), cape=(26.0, 33.0, 40.0, 46.0), sway=0.3, tabard=(18.0, 26.0),
)
RIGHT_THROUGH = replace(
    RIGHT_BLOW, hips=(8.0, 0.0, 22.0), spine=(8.0, 0.0, 20.0), chest=(6.0, 0.0, 26.0), head=(-12.0, 0.0, -62.0),
    sword_arm=(heading(-28, -0.45), heading(-62, -0.35)), sword=heading(-106, -0.18), cape=(20.0, 28.0, 38.0, 47.0), sway=0.5,
)

# Back-handed from his left, the blade over the shoulder and the cape wound around him.
LEFT_BACK = replace(
    GUARD, pelvis=(0.0, 0.07, -0.13), hips=(0.0, 0.0, 26.0), spine=(-2.0, 0.0, 24.0), chest=(-2.0, 0.0, 28.0), head=(0.0, 0.0, -72.0),
    left=(0.24, 0.0, 0.0, 0.10), right=(-0.26, 0.0, 0.0, 0.10),
    sword_arm=(heading(-30, 0.10), heading(-76, 0.45)), sword=heading(-146, 0.65), flat=heading(0, 1),
    free_arm=(heading(-130, -0.9), heading(-110, -0.7)), sway=0.2,
)
LEFT_BLOW = replace(
    GUARD, pelvis=(0.0, -0.22, -0.18), hips=(7.0, 0.0, 4.0), spine=(7.0, 0.0, 2.0), chest=(5.0, 0.0, 0.0), head=(-12.0, 0.0, -6.0),
    left=(0.40, 0.03, 26.0, 0.12), right=(-0.56, 0.0, 0.0, 0.08),
    sword_arm=(heading(10, -0.22), heading(0, -0.18)), sword=heading(-4, -0.14), flat=heading(0, 1),
    free_arm=(heading(-140, -0.7), heading(-150, -0.5)), cape=(24.0, 31.0, 38.0, 45.0), sway=-0.25, tabard=(16.0, 24.0),
)
LEFT_THROUGH = replace(
    LEFT_BLOW, hips=(6.0, 0.0, -12.0), spine=(5.0, 0.0, -14.0), chest=(4.0, 0.0, -18.0), head=(-10.0, 0.0, 42.0),
    sword_arm=(heading(72, -0.10), heading(88, 0.02)), sword=heading(108, 0.10), sway=-0.45,
)

# Both arms go up, and then the whole starved length of him comes down with the point.
RAISED = replace(
    GUARD, pelvis=(0.0, 0.10, 0.0), hips=(-5.0, 0.0, 0.0), spine=(-12.0, 0.0, 0.0), chest=(-13.0, 0.0, -4.0), head=(20.0, 0.0, 4.0),
    left=(-0.24, 0.0, 0.0, 0.08), right=(0.28, 0.0, 0.0, 0.11),
    sword_arm=(heading(25, 2.6), heading(-160, 3.4)), sword=heading(178, 1.1), flat=heading(-90),
    free_arm=(heading(-22, 2.4), heading(150, 3.4)), free_hand=heading(60, 2.0), palm=heading(180), fingers=40.0,
    cape=(4.0, 6.0, 10.0, 18.0),
)
RAISED_HELD = replace(RAISED, pelvis=(0.0, 0.13, 0.01), spine=(-14.0, 0.0, 0.0), chest=(-15.0, 0.0, -4.0), sword=heading(178, 0.75))
SLAM = replace(
    GUARD, pelvis=(0.0, -0.20, -0.42), hips=(22.0, 0.0, 4.0), spine=(22.0, 0.0, 0.0), chest=(18.0, 0.0, 0.0), head=(-34.0, 0.0, -4.0),
    left=(-0.52, 0.0, 0.0, 0.12), right=(0.50, 0.07, 44.0, 0.14),
    sword_arm=(heading(12, -0.55), heading(-6, -0.45)), sword=heading(-2, -0.61), flat=heading(-90),
    free_arm=(heading(-20, -0.60), heading(18, -0.45)), free_hand=heading(20, -0.4), fingers=30.0,
    cape=(46.0, 58.0, 66.0, 72.0), tabard=(40.0, 10.0),
)
SLAM_HELD = replace(SLAM, pelvis=(0.0, -0.21, -0.45), sword=heading(-2, -0.59), cape=(40.0, 44.0, 48.0, 56.0))

BECKON = replace(
    GUARD, pelvis=(0.0, 0.04, -0.10), hips=(4.0, 0.0, 10.0), spine=(6.0, 0.0, 8.0), chest=(6.0, 0.0, 8.0), head=(6.0, 0.0, -24.0),
    free_arm=(heading(-60, -1.5), heading(10, -0.9)), free_hand=heading(20, -1.0), fingers=55.0,
)
CALL = replace(
    GUARD, pelvis=(0.0, 0.0, 0.0), hips=(-2.0, 0.0, -6.0), spine=(-8.0, 0.0, -6.0), chest=(-9.0, 0.0, -8.0), head=(-14.0, 0.0, 14.0),
    left=(-0.20, 0.0, 0.0, 0.06),
    sword_arm=(heading(84, -1.0), heading(66, -0.8)), sword=heading(70, -0.55), flat=heading(-20),
    free_arm=(heading(-62, 1.6), heading(-35, 5.0)), free_hand=heading(-10, 2.2), palm=heading(180, 0.4), fingers=-14.0,
    cape=(8.0, 14.0, 26.0, 40.0), sway=-0.15, tabard=(8.0, 12.0),
)
CALL_HELD = replace(CALL, chest=(-11.0, 0.0, -9.0), free_hand=heading(-6, 1.3), fingers=6.0, cape=(9.0, 18.0, 32.0, 48.0))

OPEN = replace(
    GUARD, pelvis=(0.0, 0.05, -0.05), hips=(-3.0, 0.0, 0.0), spine=(-9.0, 0.0, 0.0), chest=(-10.0, 0.0, 0.0), head=(-10.0, 0.0, 0.0),
    left=(-0.13, 0.0, 0.0, 0.14), right=(0.13, 0.0, 0.0, 0.16),
    sword=heading(84, 0.30), flat=heading(-6, 0.4), free_hand=heading(-60, 0.9), palm=heading(-150, -0.6), fingers=-12.0,
)

SLASH_1 = (42, [(0, GUARD, ease), (14, RIGHT_BACK, ease), (21, RIGHT_HELD, ease), (27, RIGHT_BLOW, gather), (31, RIGHT_THROUGH, settle), (33, RIGHT_THROUGH, ease), (42, GUARD, ease)], None)
CLIPS = {
    "attack": SLASH_1,
    "slash_1": SLASH_1,
    "slash_2": (42, [(0, GUARD, ease), (12, LEFT_BACK, ease), (18, LEFT_BACK, ease), (24, LEFT_BLOW, gather), (29, LEFT_THROUGH, settle), (32, LEFT_THROUGH, ease), (42, GUARD, ease)], None),
    "slam": (66, [(0, GUARD, ease), (22, RAISED, ease), (36, RAISED_HELD, ease), (42, SLAM, gather), (52, SLAM_HELD, settle), (66, GUARD, ease)], (24, 36, 1.5)),
    "call": (60, [(0, GUARD, ease), (12, BECKON, ease), (26, CALL, ease), (44, CALL_HELD, ease), (60, GUARD, ease)], None),
    "rise": (72, [(0, SEATED, ease), (8, SEATED, ease), (22, LEANING, ease), (38, CROUCHED, ease), (56, PROUD, ease), (72, GUARD, ease)], None),
    "hurt": (16, [(0, GUARD, ease), (4, HURT, settle), (16, GUARD, ease)], None),
}


start()
rig = skeleton(BUILD, EXTRAS)
for part in (legs, torso, tabard, arms, mantle, cape, mask, beard, crowned):
    part()
moves = Moves(rig, BUILD)
rig.clip("idle", 150, moves.idle, loops=True, every=3)
rig.clip("run", GAIT.frames, moves.run, loops=True)
rig.clip("sit", 180, moves.sit, loops=True, every=3)
rig.clip("drain", 120, moves.drain, loops=True, every=2)
rig.clip("fall", 60, moves.fall, loops=True)
for name, (frames, keys, shiver) in CLIPS.items():
    rig.clip(name, frames, moves.play(keys, frames, shiver))
finish("crowned_king", rig)
