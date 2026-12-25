"""The librarian of the drowned halls. He bound his own eyes; a horn is strapped to his ear, and he strikes at what he hears."""
import os
import sys
from dataclasses import fields, replace

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from biped import *  # noqa: E402,F403

HIP, KNEE, ANKLE = (0.19, 0.0, 0.82), (0.22, -0.04, 0.46), (0.24, 0.0, 0.12)
SHOULDER, ELBOW, WRIST = (0.50, 0.0, 1.60), (0.70, 0.05, 1.22), (0.74, -0.08, 0.84)
BUILD = Build(HIP, KNEE, ANKLE, 0.32, SHOULDER, ELBOW, WRIST, waist=0.95, chest=1.28, neck=1.74, crown=2.2)
# The rules strike after 54 frames.
STRIKE, LENGTH = 54, 104
TOP, HEM = 1.0, 0.2
# The great book sits on its pole this far above the upper fist, and the lower fist holds the pole below it.
HEAD_AT, SECOND_GRIP = 0.86, -0.46

EXTRAS = {
    "robe1": ("hips", (0, 0, 0.88), (0, 0, 0.55)),
    "robe2": ("robe1", (0, 0, 0.55), (0, 0, 0.2)),
    "keys": ("hips", (0.44, -0.2, 0.98), (0.47, -0.22, 0.6)),
    "knot": ("head", (0, 0.2, 2.0), (0, 0.32, 1.7)),
}


# --- shape -------------------------------------------------------------------------------------


def faded(part, colour, share):
    """Mixes in a second colour. share(place) runs from 0 to 1."""
    other = PALETTE[colour][1]
    colours = part.data.color_attributes["Color"].data
    for vertex in part.data.vertices:
        s = min(1, max(0, share(vertex.co)))
        colours[vertex.index].color = (*(mix(c, w, s) for c, w in zip(colours[vertex.index].color, other)), 1)
    return part


def tome(cover, size, place, metal="dead_gold"):
    """A shut book. It lies on its cover; its back is on the left (-x) side."""
    x, y, z = size
    begin = len(parts())
    for side_ in (-1, 1):
        box(cover, (0, 0, side_ * z * 0.44), (x, y, z * 0.12), bevel=0.008)
    box("page", (x * 0.02, 0, 0), (x * 0.9, y * 0.93, z * 0.78), bevel=0)
    lathe(cover, [(z * 0.5, -y / 2), (z * 0.5, y / 2)], (-x * 0.47, 0, 0), (PI / 2, 0, 0), (0.55, 1, 1), n=10)
    for t in (-0.3, 0.3):
        lathe(metal, [(z * 0.54, -y * 0.035), (z * 0.54, y * 0.035)], (-x * 0.47, y * t, 0), (PI / 2, 0, 0), (0.6, 1, 1), n=10)
    for part in parts()[begin:]:
        part.data.transform(place)


def robe():
    folds = 24

    def skirt(u, v):
        a = 2 * PI * u
        r = 0.44 + 0.06 * v + 0.024 * math.cos(a * 9) * v
        ragged = 0.07 * (round(u * folds) % 2) * (v > 0.99)
        return r * math.cos(a), r * 0.9 * math.sin(a), TOP - (TOP - HEM - ragged) * v

    def share(place):
        v = (TOP - place.z) / (TOP - HEM)
        if v < 0.2:
            return {"hips": 1.0}
        s = ease((v - 0.2) / 0.35) if v < 0.55 else ease((v - 0.55) / 0.35)
        return {"hips": 1 - s, "robe1": s} if v < 0.55 else {"robe1": 1 - s, "robe2": s}

    weigh(faded(sheet("book_plum", skirt, folds, 7, 0.02), "ink", lambda p: 1.1 * ease((0.62 - p.z) / 0.45)), share)
    weigh(lathe("black", [(0.4, 0.4), (0.3, 0.95)], n=14), share)

    def apron(u, v):
        a = (u - 0.5) * (1.5 - 0.2 * v)
        r = 0.47 + 0.075 * v
        return r * math.sin(a), -r * 0.92 * math.cos(a), 1.04 - 0.72 * v

    weigh(faded(sheet("book_brown", apron, 6, 5, 0.022), "ink", lambda p: 0.9 * ease((0.55 - p.z) / 0.35)), share)
    on("spine")
    # A great belly under the apron.
    lathe("book_plum", [(0.43, 0.92), (0.475, 1.05), (0.48, 1.2), (0.45, 1.36)], (0, -0.02, 0), scale=(1, 0.92, 1), n=20)

    def bib(u, v):
        x, z = (u - 0.5) * (0.62 - 0.16 * v), 1.0 + 0.56 * v
        belly = mix(0.482, 0.425, ease((z - 1.25) / 0.25))
        return x, -0.02 - belly * math.sqrt(1 - (x / 0.52) ** 2), z

    weigh(sheet("book_brown", bib, 8, 6, 0.022), lambda p: {"spine": 1 - ease((p.z - 1.2) / 0.2), "chest": ease((p.z - 1.2) / 0.2)})
    ring("dark_leather", (0, -0.015, 1.0), 0.475, 0.034, scale=(1, 0.93, 1), n=22)
    box("dead_gold", (0, -0.475, 1.0), (0.17, 0.035, 0.13), bevel=0.014)
    box("dark_leather", (0, -0.49, 1.0), (0.1, 0.025, 0.065), bevel=0)
    for s, k in SIDES.items():
        on(f"thigh.{s}")
        tube("dark_leather", side(HIP, k), side(KNEE, k), 0.15, 0.1, 8)
        on(f"shin.{s}")
        lathe("dark_leather", [(0.125, -0.34), (0.105, -0.15), (0.1, 0.02)], side(KNEE, k), n=10)
        on(f"foot.{s}")
        ball("dark_leather", (0.24 * k, -0.07, 0.09), (0.125, 0.19, 0.1), n=10)
        on(f"toe.{s}")
        lathe("rust", [(0.12, 0), (0.115, 0.07), (0.07, 0.13), (0.0005, 0.15)], (0.24 * k, -0.18, 0.075), (PI / 2, 0, 0), (1, 0.62, 1), n=10)


def keys():
    """A ring as wide as a plate. He opens nothing any more."""
    on("keys")
    middle = Vector((0.5, -0.24, 0.83))
    tube("dark_leather", (0.43, -0.2, 0.99), middle + Vector((0, 0, 0.13)), 0.018, 0.018, 5)
    ring("black_steel", middle, 0.13, 0.017, (PI / 2, 0, 0.5 + PI / 2), n=16, sides=5)
    for i, long in enumerate((0.24, 0.3, 0.2, 0.27, 0.22)):
        a = PI * (0.16 + 0.17 * i)
        way = Vector((-0.48 * math.cos(a), 0.88 * math.cos(a), -math.sin(a))).normalized()
        at = middle + way * 0.13
        down = (Vector((0.05 * (i % 2), 0, -1)) + way * 0.35).normalized()
        metal = ("dead_gold", "rust", "steel")[i % 3]
        ring(metal, at + down * 0.035, 0.038, 0.012, (0, PI / 2, 0.6 * i), n=8, sides=4)
        tube(metal, at + down * 0.07, at + down * long, 0.013, 0.013, 5)
        for t in (0.96, 0.8):
            box(metal, at + down * long * t + Vector((0.0, -0.03, 0)), (0.016, 0.055, 0.026), bevel=0)


def torso():
    on("chest")
    ball("book_plum", (0, 0.03, 1.47), (0.52, 0.4, 0.3), n=18)
    lathe("book_brown", [(0.36, 1.6), (0.33, 1.7), (0.23, 1.79)], (0, 0.0, 0), scale=(1, 0.88, 1), n=16)
    ring("dead_gold", (0, 0, 1.615), 0.355, 0.02, scale=(1, 0.88, 1), n=20, sides=4)
    for k in (-1, 1):
        tube("dark_leather", (0.24 * k, -0.34, 1.62), (0.19 * k, -0.425, 1.5), 0.032, 0.032, 6)
        ball("dead_gold", (0.18 * k, -0.445, 1.485), 0.034, n=7)
        tube("dark_leather", (0.24 * k, -0.33, 1.6), (0.22 * k, 0.36, 1.62), 0.03, 0.03, 6)
    # He carries the last books that stayed dry.
    for i, (colour, size, turn) in enumerate((
        ("book_green", (0.5, 0.36, 0.13), 0.1), ("book_ochre", (0.44, 0.33, 0.11), -0.16), ("book_blue", (0.48, 0.35, 0.14), 0.06), ("book_brown", (0.38, 0.3, 0.1), -0.25),
    )):
        z = (1.2, 1.325, 1.455, 1.58)[i]
        tome(colour, size, Matrix.Translation((0, 0.52, z)) @ Matrix.Rotation(turn, 4, "Z"))
    for x in (-0.13, 0.13):
        tube("dark_leather", (x, 0.36, 1.12), (x, 0.72, 1.12), 0.017, 0.017, 4)
        tube("dark_leather", (x, 0.72, 1.12), (x, 0.71, 1.65), 0.017, 0.017, 4)
        tube("dark_leather", (x, 0.71, 1.65), (x, 0.3, 1.68), 0.017, 0.017, 4)


def arms():
    for s, k in SIDES.items():
        shoulder, elbow, wrist = (Vector(side(p, k)) for p in (SHOULDER, ELBOW, WRIST))
        on(f"upper_arm.{s}")
        tube("book_plum", shoulder, elbow, 0.175, 0.14, 11)
        # Open books for shoulder plates, their backs turned up.
        for lift, colour, long, wide in ((0.0, "book_green", 0.44, 0.31), (0.035, "page", 0.4, 0.28)):
            for d in (-1, 1):
                roof = lambda u, v, d=d, lift=lift, long=long, wide=wide: (
                    k * (0.56 + (v - 0.5) * 0.0 + d * wide * u * 0.86), (v - 0.5) * long, 1.845 - lift - (0.24 + (0.1 if d > 0 else 0)) * u ** 1.4 * wide / 0.31)
                sheet(colour, roof, 3, 1, 0.026 if colour != "page" else 0.034)
        tube("book_green", (0.56 * k, -0.22, 1.845), (0.56 * k, 0.22, 1.845), 0.036, 0.036, 7)
        for y in (-0.14, 0.14):
            ring("dead_gold", (0.56 * k, y, 1.845), 0.04, 0.012, (PI / 2, 0, 0), n=8, sides=4)
        for y in (-0.2, 0.2):
            box("dead_gold", (k * 0.82, y, 1.53), (0.05, 0.075, 0.09), (0, k * 0.75, 0), 0.006)
        on(f"fore_arm.{s}")
        spin = (wrist - elbow).to_track_quat("Z", "Y").to_euler()
        lathe("book_plum", [(0.135, -0.03), (0.145, 0.06), (0.13, 0.13)], elbow, spin, n=11)
        lathe("dark_leather", [(0.112, 0.09), (0.12, 0.2), (0.1, 0.36), (0.112, 0.385)], elbow, spin, n=11)
        for t in (0.15, 0.31):
            ring("rust", elbow + (wrist - elbow).normalized() * t, 0.117, 0.014, spin, n=11, sides=4)
        on(f"hand.{s}")
        x, y, z = wrist
        ball("skin_drowned", (x, y - 0.06, z), (0.095, 0.1, 0.088), n=10)
        for i in range(4):
            knuckle = Vector((x - 0.065 * k, y - 0.15, z + 0.066 - 0.044 * i))
            tube("skin_drowned", knuckle + Vector((0.11 * k, 0.03, 0)), knuckle, 0.03, 0.028, 6)
            tube("skin_drowned", knuckle, knuckle + Vector((-0.02 * k, 0.08, 0)), 0.027, 0.022, 6)


def head():
    on("head")
    lathe("skin_drowned", [(0.2, 1.66), (0.19, 1.82)], (0, -0.02, 0), n=12)
    ball("skin_drowned", (0, -0.05, 2.0), (0.215, 0.225, 0.235), n=16)
    ball("skin_drowned", (0, -0.13, 1.86), (0.2, 0.165, 0.125), n=14)
    ball("skin_drowned", (0, -0.29, 1.94), (0.055, 0.075, 0.055), n=9)
    # A mouth pressed shut, and folds that hang beside it.
    tube("black", (-0.075, -0.288, 1.838), (0.075, -0.288, 1.838), 0.012, 0.012, 5)
    for k in (-1, 1):
        ball("skin_drowned", (0.1 * k, -0.235, 1.87), (0.07, 0.06, 0.07), n=9)
        tube("black", (0.075 * k, -0.288, 1.838), (0.1 * k, -0.277, 1.812), 0.011, 0.005, 5)
    # The cloth goes round four times. What is under it has bled ink.
    for i, (z, tilt, turn) in enumerate(((2.065, 0.05, 0.03), (2.03, -0.07, -0.05), (2.1, -0.03, 0.09), (2.0, 0.09, 0.0))):
        lathe(("paper", "bone")[i % 2], [(0.222, -0.034), (0.236, -0.02), (0.237, 0.02), (0.222, 0.036)], (0, -0.05, z), (tilt, turn, 0), (1, 1.05, 1), n=16)
    for k in (-1, 1):
        ball("ink", (0.088 * k, -0.268, 2.045), (0.05, 0.03, 0.036), (0, 0, 0.35 * k), n=9)
        tube("ink", (0.095 * k, -0.272, 2.02), (0.1 * k, -0.252, 1.9), 0.013, 0.006, 5)
    ball("paper", (0, 0.2, 2.05), (0.06, 0.05, 0.05), n=8)
    for k, long in ((-1, 0.36), (1, 0.46)):
        tail = lambda u, v, k=k, long=long: (k * (0.02 + 0.09 * v) + (u - 0.5) * 0.085, 0.22 + 0.11 * v ** 0.7 + 0.015 * math.sin(v * 8), 2.05 - (long - 0.05 * (round(u * 2) == 1) * (v > 0.99)) * v)
        weigh(sheet("bone", tail, 2, 5, 0.012), lambda p: {"knot": 1.0})
    # A flat cap on the bald skull.
    lathe("book_plum", [(0.17, 2.165), (0.175, 2.19), (0.13, 2.25), (0.0005, 2.27)], (0, -0.03, 0), n=14)
    ring("dead_gold", (0, -0.03, 2.172), 0.172, 0.014, n=16, sides=4)
    ear()
    trumpet()


def ear():
    """His right ear has grown as large as a hand."""
    root, out = Vector((-0.2, -0.03, 1.98)), Vector((-1, 0.30, 0))

    def shell(colour, size, dent, thick):
        def shape(u, v):
            a = mix(-0.75 * PI, 0.95 * PI, u)
            tall = 0.23 if math.sin(a) > 0 else 0.13
            r = v * size
            pull = 0.10 * max(0, math.sin(a)) ** 3
            along = 0.12 + 0.125 * math.cos(a) * r + pull * r
            return root + out * along + Vector((0, -0.05 * math.sin(PI * v) * dent + 0.045 * v * v, tall * math.sin(a) * r + 0.05 * pull))

        return sheet(colour, shape, 12, 3, thick)

    shell("skin_drowned", 1.0, 1.0, 0.026)
    part = shell("skin_pink", 0.72, 1.0, 0.014)
    part.data.transform(Matrix.Translation((0, -0.018, 0.0)))
    ball("black", root + Vector((-0.045, -0.045, 0.0)), (0.035, 0.03, 0.045), n=7)
    ring("dead_gold", root + out * 0.17 + Vector((0, 0.0, -0.13)), 0.035, 0.009, (PI / 2, 0, 0.3), n=9, sides=4)


def trumpet():
    """On the left he wears a brass horn that catches every step."""
    root, way = Vector((0.19, -0.05, 1.98)), Vector((1.0, -0.42, 0.42)).normalized()
    spin = way.to_track_quat("Z", "Y").to_euler()
    profile = [(0.034, 0.0), (0.04, 0.1), (0.055, 0.2), (0.09, 0.3), (0.155, 0.38), (0.2, 0.41)]
    lathe("gold", profile + [(0.19, 0.405), (0.14, 0.365), (0.075, 0.28)], root, spin, n=16)
    lathe("black", [(0.08, 0.285), (0.0005, 0.27)], root, spin, n=12)
    ring("dead_gold", root + way * 0.41, 0.2, 0.018, spin, n=18, sides=5)
    for t, r in ((0.09, 0.05), (0.21, 0.067)):
        ring("dead_gold", root + way * t, r, 0.013, spin, n=12, sides=4)
    ball("dark_leather", root, (0.06, 0.08, 0.08), n=9)
    for lean in (-0.45, 0.45):
        points = [Vector((0.225 * math.cos(a), -0.05 + 0.2 * math.sin(a) * math.sin(lean), 1.98 + 0.262 * math.sin(a) * math.cos(lean))) for a in (PI * i / 7 for i in range(8))]
        for a, b in zip(points, points[1:]):
            tube("dark_leather", a, b, 0.015, 0.015, 4)


def hammer():
    """The catalogue of the whole library, bound in iron, on a pole."""
    on("hand.R")
    x, y, z = side(WRIST, -1)
    fist = Vector((x, y - 0.1, z))
    begin = len(parts())
    tube("wood_dark", (0, 0, -0.68), (0, 0, HEAD_AT + 0.3), 0.036, 0.04, 9)
    lathe("black_steel", [(0.0005, -0.82), (0.05, -0.76), (0.052, -0.66), (0.04, -0.64)], n=9)
    for h in (-0.14, -0.05, 0.05, 0.14, -0.38, -0.46, -0.54):
        ring("dark_leather", (0, 0, h), 0.04, 0.012, (0.15, 0, 0), n=8, sides=3)
    wide, deep, tall = 0.6, 0.3, 0.74
    middle = HEAD_AT
    for k in (-1, 1):
        box("book_green", (0, k * deep * 0.44, middle), (wide, deep * 0.14, tall), bevel=0.012)
    box("page", (0.03, 0, middle), (wide * 0.9, deep * 0.76, tall * 0.94), bevel=0)
    for i in range(5):
        box("paper", (0.303, deep * (0.26 - 0.13 * i), middle), (0.006, 0.014, tall * 0.92), bevel=0)
    lathe("book_green", [(deep * 0.51, -tall / 2), (deep * 0.51, tall / 2)], (-wide * 0.47, 0, middle), scale=(0.55, 1, 1), n=12)
    for h in (-0.24, 0.24):
        box("black_steel", (-0.01, 0, middle + h), (wide + 0.05, deep + 0.045, 0.085), bevel=0.012)
        lathe("black_steel", [(deep * 0.57, -0.043), (deep * 0.57, 0.043)], (-wide * 0.47, 0, middle + h), scale=(0.6, 1, 1), n=12)
        for x_ in (-0.2, 0.0, 0.2):
            for d in (-1, 1):
                lathe("steel", [(0.032, 0), (0.0005, 0.045)], (x_, d * (deep / 2 + 0.022), middle + h), (PI / 2 * d * -1, 0, 0), n=6, sharp=20)
    for d in (-1, 1):
        for sx in (-1, 1):
            for sz in (-1, 1):
                corner = [(0, 0), (-0.13 * sx, 0), (0, -0.13 * sz)]
                plate("dead_gold", corner, 0.02, (sx * 0.305, d * deep * 0.52, middle + sz * 0.375), bevel=0)
        # A lock without a key. Something behind it is awake.
        lathe("dead_gold", [(0.1, 0), (0.092, 0.024), (0.0005, 0.032)], (0, d * deep * 0.5, middle), (-PI / 2 * d, 0, 0), n=16)
        ball("eye_drowned", (0, d * (deep * 0.5 + 0.03), middle + 0.02), (0.022, 0.012, 0.024), n=8)
        plate("eye_drowned", [(-0.009, 0.01), (0.009, 0.01), (0.018, -0.05), (-0.018, -0.05)], 0.02, (0, d * (deep * 0.5 + 0.03), middle), bevel=0)
    for part in parts()[begin:]:
        part.data.transform(Matrix.Translation(fist))


# --- movement ----------------------------------------------------------------------------------


@dataclass(frozen=True)
class Pose:
    """One moment of the whole body, in numbers only. Turns are degrees, as Rig.turn takes them.
    A foot is (y on the floor, height above it, tilt, how far out)."""

    pelvis: tuple = (0.0, 0.0, -0.05)
    hips: tuple = (2.0, 0.0, 0.0)
    spine: tuple = (5.0, 0.0, 0.0)
    chest: tuple = (6.0, 0.0, -12.0)
    head: tuple = (-6.0, 0.0, 12.0)
    left: tuple = (-0.1, 0.0, 0.0, 0.06)
    right: tuple = (0.1, 0.0, 0.0, 0.08)
    wrist: tuple = (-0.32, -0.56, 1.28)
    elbow: tuple = (-1.0, 0.3, -0.5)
    fist: tuple = (0.5, -1.0, 0.3)
    pole: tuple = (-0.85, -0.12, 1.0)
    second: tuple = (0.45, -0.5, 1.2)  # Where the left wrist goes when it lets go of the pole.
    lets_go: tuple = (0.0,)
    cloth: tuple = (2.0, 0.0)


REST = Pose()
HURT = replace(REST, pelvis=(0.0, 0.1, -0.07), spine=(-6.0, 0.0, 8.0), chest=(-6.0, 0.0, 10.0), head=(14.0, 10.0, -12.0), cloth=(-8.0, 3.0), wrist=(-0.32, -0.42, 1.36))
LISTENING = replace(REST, pelvis=(0.04, -0.02, -0.08), hips=(3.0, 0.0, -8.0), spine=(7.0, 4.0, -8.0), chest=(7.0, 5.0, -10.0), head=(2.0, 24.0, -20.0),
                    wrist=(-0.62, -0.42, 1.14), fist=(0.0, -1.0, 0.0), pole=(-0.05, 0.0, 1.0), second=(0.60, -0.36, 1.80), lets_go=(1.0,))
LIFTED = replace(REST, pelvis=(0.0, 0.04, -0.03), spine=(-2.0, 0.0, -4.0), chest=(-4.0, 0.0, -6.0), head=(0.0, 0.0, 4.0),
                 left=(-0.24, 0.0, 0.0, 0.08), right=(0.16, 0.0, 0.0, 0.1),
                 wrist=(-0.32, -0.42, 1.75), elbow=(-1.0, 0.0, 0.0), fist=(0.0, -0.9, 0.5), pole=(-0.15, 0.15, 1.0))
OVERHEAD = replace(LIFTED, pelvis=(0.0, 0.12, -0.08), hips=(-4.0, 0.0, 0.0), spine=(-10.0, 0.0, 0.0), chest=(-12.0, 0.0, 0.0), head=(8.0, 0.0, 0.0),
                   wrist=(-0.16, -0.02, 2.24), elbow=(-1.0, -0.3, 0.2), fist=(0.0, -0.75, 0.65), pole=(0.0, 0.62, 0.72), cloth=(-6.0, 0.0))
HELD = replace(OVERHEAD, pelvis=(0.0, 0.15, -0.11), chest=(-15.0, 0.0, 0.0), wrist=(-0.16, 0.05, 2.24), pole=(0.0, 0.76, 0.6))
FALLING = replace(REST, pelvis=(0.0, -0.05, -0.06), spine=(8.0, 0.0, 0.0), chest=(8.0, 0.0, 0.0), head=(-8.0, 0.0, 0.0),
                  left=(-0.36, 0.05, -10.0, 0.08), right=(0.24, 0.0, 6.0, 0.1),
                  wrist=(-0.15, -0.62, 1.86), elbow=(-1.0, 0.0, 0.0), fist=(0.0, -0.45, -0.9), pole=(0.0, -0.95, 0.5), cloth=(10.0, 0.0))
SLAM = replace(FALLING, pelvis=(0.0, -0.16, -0.18), hips=(10.0, 0.0, 0.0), spine=(18.0, 0.0, 0.0), chest=(18.0, 0.0, 0.0), head=(-26.0, 0.0, 0.0),
               left=(-0.42, 0.0, 0.0, 0.08), right=(0.34, 0.0, 18.0, 0.1),
               wrist=(-0.13, -0.86, 0.72), elbow=(-1.0, 0.2, 0.2), fist=(0.0, -0.4, -1.0), pole=(0.0, -1.0, -0.42), cloth=(16.0, 0.0))
SETTLED = replace(SLAM, pelvis=(0.0, -0.17, -0.2), spine=(19.0, 0.0, 0.0), wrist=(-0.13, -0.86, 0.69), head=(-20.0, 6.0, 0.0), cloth=(4.0, 0.0))


def gather(s):
    """Starts slowly and arrives at full speed: a blow."""
    return s**1.8


def settle(s):
    return 1 - (1 - s) ** 1.8


def steady(s):
    return s


def across(direction, thing):
    """The direction without its part along a thing in the fist, so that the thing points exactly where it should."""
    thing = Vector(thing).normalized()
    return Vector(direction) - thing * Vector(direction).dot(thing)


class Moves(Biped):
    def show(self, pose, legs=True):
        rig = self.rig
        rig.moved["pelvis"] = pose.pelvis
        rig.turn("pelvis", *pose.hips)
        for bone in ("spine", "chest", "head"):
            rig.turn(bone, *getattr(pose, bone))
        if legs:
            for s, (y, height, tilt, wide) in (("L", pose.left), ("R", pose.right)):
                self.leg(s, (y - pose.pelvis[1], BUILD.ankle[2] + height), tilt, wide)
        self.hang(*pose.cloth)
        self.reach("R", pose.wrist, pose.elbow)
        rig.aim("hand.R", across(pose.fist, pose.pole), pose.pole)
        # The left fist closes around the pole below the right one.
        on_pole = rig.place("hand.R", Vector(side(WRIST, -1)) + Vector((0, -0.1, SECOND_GRIP)))
        pole = Vector(pose.pole).normalized()
        knuckles = across((-0.8, -0.6, 0.0), pole).normalized()
        free = pose.lets_go[0]
        self.reach("L", (on_pole - knuckles * 0.1).lerp(Vector(pose.second), free), (1.0, -0.35, -0.35))
        held = rig.turned["hand.L"].copy()
        rig.aim("hand.L", knuckles, pole)
        gripping = rig.turned["hand.L"].copy()
        rig.turned["hand.L"] = gripping.slerp(held, free)

    def hang(self, trail, sway):
        for i in (1, 2):
            a = math.radians(trail * (0.4 + 0.6 * i))
            self.rig.aim(f"robe{i}", (math.sin(math.radians(sway * i)), math.sin(a), -math.cos(a)))
        self.rig.aim("keys", (0.08 + math.sin(math.radians(sway * 2.5)), math.sin(math.radians(trail * 1.4)), -1.0))
        self.rig.aim("knot", (math.sin(math.radians(sway * 2)), 0.38 + math.sin(math.radians(trail * 1.5)), -1.0))

    def step(self, p, reach, lift):
        """A foot that stays down for more than half of the way, and is never lifted out of the robe."""
        for s, share in (("L", p % 1), ("R", (p + 0.5) % 1)):
            down = share < 0.58
            along = mix(-reach, reach, share / 0.58) if down else mix(reach, -reach, ease((share - 0.58) / 0.42))
            up = 0.0 if down else math.sin(PI * (share - 0.58) / 0.42)
            self.leg(s, (along, BUILD.ankle[2] + lift * up), 26 * up * (1 - (share - 0.58) / 0.42), 0.05)

    def play(self, keys, frames):
        """keys: (frame, pose, how it gets there)."""

        def pose(p):
            for (t0, a, _), (t1, b, how) in zip(keys, keys[1:]):
                if p * frames <= t1:
                    share = how((p * frames - t0) / (t1 - t0))
                    return self.show(Pose(*(tuple(mix(x, y, share) for x, y in zip(getattr(a, f.name), getattr(b, f.name))) for f in fields(Pose))))
            return self.show(keys[-1][1])

        return pose

    def idle(self, p):
        breath, late = math.sin(2 * PI * p), math.sin(2 * PI * p - 0.8)
        self.show(replace(REST, pelvis=(0.0, 0.0, -0.05 + 0.01 * breath), chest=(6.0 + 2 * breath, 0.0, -12.0), head=(-6.0, 6.0 * late, 12.0 + 9.0 * breath),
                          wrist=(-0.32, -0.56, 1.28 + 0.02 * breath), cloth=(2.0, 1.5 * late)))

    def run(self, p):
        """Every step comes down with his whole weight."""
        a = 2 * PI * p
        swing, sway = math.cos(a), math.sin(a)
        self.show(replace(REST, pelvis=(0.05 * sway, 0.0, -0.055 + 0.04 * math.sin(2 * a - 2.0)), hips=(6.0, 4.0 * sway, -7.0 * swing), spine=(8.0, -3.0 * sway, 5.0 * swing),
                          chest=(8.0, -4.0 * sway, -12.0 + 6.0 * swing), head=(-14.0 + 3 * math.sin(2 * a), 4.0 * sway, 12.0 - 4.0 * swing),
                          wrist=(-0.32 + 0.03 * sway, -0.56, 1.28 + 0.03 * math.sin(2 * a - 2.6)), pole=(-0.85, -0.04 + 0.06 * math.sin(2 * a), 1.0),
                          cloth=(1.0 + 3 * math.sin(2 * a), 5.0 * sway)), legs=False)
        self.step(p, 0.22, 0.085)

    def listen(self, p):
        """He holds his breath. Only the horn turns a little, looking for the sound."""
        search = ease(p / 0.2) - 2 * ease((p - 0.45) / 0.15) + ease((p - 0.8) / 0.2)
        self.show(replace(LISTENING, head=(2.0, 24.0 + 2 * search, -20.0 + 8 * search), pelvis=(0.04, -0.02, -0.08 + 0.003 * math.sin(2 * PI * p))))


start()
rig = skeleton(BUILD, EXTRAS)
for part in (robe, keys, torso, arms, head, hammer):
    part()
moves = Moves(rig, BUILD)
rig.clip("idle", 130, moves.idle, loops=True, every=5)
rig.clip("run", 56, moves.run, loops=True)
rig.clip("listen", 120, moves.listen, loops=True, every=3)
rig.clip("attack", LENGTH, moves.play([
    (0, REST, ease), (16, LIFTED, ease), (32, OVERHEAD, ease), (47, HELD, ease), (51, FALLING, gather), (STRIKE, SLAM, steady), (59, SETTLED, settle), (78, SETTLED, ease), (LENGTH, REST, ease),
], LENGTH))
rig.clip("hurt", 18, moves.play([(0, REST, ease), (5, HURT, settle), (18, REST, ease)], 18))
finish("blind_librarian", rig)
