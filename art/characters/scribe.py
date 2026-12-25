"""A drowned monk who still writes down everything he sees. The book is chained to him, and the quill cuts."""
import os
import random
import sys
from dataclasses import fields, replace

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from biped import *  # noqa: E402,F403

HIP, KNEE, ANKLE = (0.10, 0.0, 0.64), (0.11, -0.03, 0.36), (0.13, 0.0, 0.07)
SHOULDER, ELBOW, WRIST = (0.25, 0.0, 1.13), (0.35, 0.05, 0.89), (0.38, -0.06, 0.67)
BUILD = Build(HIP, KNEE, ANKLE, 0.2, SHOULDER, ELBOW, WRIST, waist=0.74, chest=0.95, neck=1.22, crown=1.6)
# The rules strike after 42 frames.
STRIKE, LENGTH = 42, 78
TOP, HEM = 0.82, 0.07
BOOK = Vector((0, -0.47, 0.93))
BOOK_TILT = 0.04
NIB = 0.37  # From the fist to the tip that writes.

EXTRAS = {
    "robe1": ("hips", (0, 0, 0.68), (0, 0, 0.38)),
    "robe2": ("robe1", (0, 0, 0.38), (0, 0, 0.06)),
    "book": ("chest", (0, -0.2, 0.92), (0, -0.5, 0.92)),
    "pots": ("hips", (-0.24, -0.08, 0.72), (-0.27, -0.09, 0.5)),
}

chance = random.Random(3)


# --- shape -------------------------------------------------------------------------------------


def faded(part, colour, share):
    """Mixes in a second colour. share(place) runs from 0 to 1."""
    other = PALETTE[colour][1]
    colours = part.data.color_attributes["Color"].data
    for vertex in part.data.vertices:
        s = min(1, max(0, share(vertex.co)))
        colours[vertex.index].color = (*(mix(c, w, s) for c, w in zip(colours[vertex.index].color, other)), 1)
    return part


def soaked(part):
    return faded(part, "ink", lambda p: 0.9 * ease((0.34 - p.z) / 0.3) + 0.1 * math.sin(p.x * 40))


def chain(begin, end, links, sag):
    begin, end = Vector(begin), Vector(end)
    points = [begin.lerp(end, i / links) - Vector((0, 0, sag * math.sin(PI * i / links))) for i in range(links + 1)]
    for i, (a, b) in enumerate(zip(points, points[1:])):
        turn = (b - a).to_track_quat("X", "Z") @ Quaternion((1, 0, 0), PI / 2 * (i % 2))
        long = (b - a).length
        ring("rust", (a + b) / 2, long * 0.5, 0.011, turn.to_euler(), (1.25, 0.72, 1), n=7, sides=3)


def robe():
    folds = 22

    def skirt(u, v):
        a = 2 * PI * u
        r = 0.205 + 0.17 * v ** 1.3 + 0.022 * math.cos(a * 8) * v
        ragged = 0.075 * (round(u * folds) % 2) * (v > 0.99) + 0.03 * math.sin(a * 3) * (v > 0.99)
        return r * math.cos(a), r * 0.92 * math.sin(a) + 0.03 * v, TOP - (TOP - HEM - ragged) * v

    def share(place):
        v = (TOP - place.z) / (TOP - HEM)
        if v < 0.2:
            return {"hips": 1.0}
        s = ease((v - 0.2) / 0.35) if v < 0.55 else ease((v - 0.55) / 0.35)
        return {"hips": 1 - s, "robe1": s} if v < 0.55 else {"robe1": 1 - s, "robe2": s}

    weigh(soaked(sheet("habit", skirt, folds, 7, 0.016)), share)
    weigh(lathe("black", [(0.26, 0.2), (0.14, 0.76)], n=12), share)
    # A scapular hangs down in front and behind, wet to the knee.
    for y, long in ((-1, 0.55), (1, 0.62)):
        cloth = lambda u, v, y=y, long=long: (
            (u - 0.5) * (0.21 + 0.05 * v), y * (0.215 + 0.13 * v ** 1.2 - 0.03 * abs(u - 0.5)) + 0.02 * v, 0.84 - (long - 0.05 * (round(u * 4) % 2) * (v > 0.99)) * v)
        weigh(soaked(sheet("moss", cloth, 4, 6, 0.014)), share)
    on("spine")
    lathe("habit", [(0.215, 0.74), (0.21, 0.86), (0.24, 1.02)], scale=(1, 0.9, 1), n=14)
    for z in (0.795, 0.83):
        ring("bone", (0, 0, z), 0.222, 0.017, (0.05, 0, 0), (1, 0.92, 1), n=16)
    on("hips")
    for x, long in ((0.1, 0.3), (0.135, 0.22)):
        tube("bone", (x, -0.2, 0.8), (x + 0.03, -0.3, 0.8 - long), 0.012, 0.012, 5)
        ball("bone", (x + 0.03, -0.3, 0.79 - long), 0.023, n=6)
    for s, k in SIDES.items():
        on(f"shin.{s}")
        tube("skin_drowned", side(KNEE, k), side(ANKLE, k), 0.055, 0.04, 7)
        on(f"foot.{s}")
        ball("skin_drowned", (0.13 * k, -0.05, 0.045), (0.058, 0.11, 0.045), n=8)
        on(f"toe.{s}")
        for i in range(3):
            ball("skin_drowned", ((0.13 + 0.034 * (i - 1)) * k, -0.17, 0.025), (0.02, 0.042, 0.024), n=6)


def pots():
    on("pots")
    for x, y, z, r in ((-0.27, -0.13, 0.62, 0.056), (-0.29, 0.02, 0.57, 0.048)):
        tube("dark_leather", (-0.225, y * 0.8, 0.79), (x, y, z + r), 0.008, 0.008, 4)
        lathe("ink_smoke", [(r * 0.55, -r), (r, -r * 0.5), (r, r * 0.35), (r * 0.45, r * 0.8), (r * 0.6, r * 1.1)], (x, y, z), n=8)
        ring("dead_gold", (x, y, z + r * 1.05), r * 0.55, 0.009, n=8, sides=4)
        ball("ink", (x - r * 0.6, y - r * 0.7, z), (r * 0.4, r * 0.4, r), n=5)


def cowl():
    on("chest")
    ball("habit", (0, 0.06, 1.1), (0.265, 0.21, 0.19), n=14)
    # The hood lies on his bent back, heavy with water.
    ball("habit", (0, 0.225, 1.13), (0.17, 0.11, 0.17), (0.5, 0, 0), n=12)
    ball("black", (0, 0.2, 1.225), (0.115, 0.075, 0.06), (0.5, 0, 0), n=10)
    faded(lathe("habit", [(0.33, 1.02), (0.315, 1.1), (0.235, 1.2), (0.16, 1.27), (0.135, 1.24)], scale=(1, 0.86, 1), n=18), "moss", lambda p: (1.1 - p.z) / 0.1)
    ring("moss", (0, 0, 1.03), 0.325, 0.016, scale=(1, 0.86, 1), n=20, sides=4)
    # Barnacles and weed: he has stood here for a long time.
    for x, y, z, r in ((0.2, 0.05, 1.2, 0.04), (0.255, 0.0, 1.165, 0.03), (0.235, 0.09, 1.16, 0.026), (-0.18, 0.13, 1.2, 0.036), (-0.24, 0.11, 1.15, 0.028)):
        way = Vector((x, y, 0.35)).to_track_quat("Z", "Y").to_euler()
        lathe("library_pale", [(r, -0.01), (r * 0.62, r), (r * 0.42, r * 0.9), (0.0005, r * 0.4)], (x, y, z), way, n=7, sharp=20)
    for x, y, long in ((0.3, -0.05, 0.3), (0.26, -0.14, 0.2), (-0.3, 0.02, 0.26), (-0.27, 0.13, 0.36), (0.24, 0.2, 0.3)):
        weed = lambda u, v, x=x, y=y, long=long: (x * (1 + 0.06 * v) + (u - 0.5) * 0.045 * (1 - 0.7 * v), y * 1.1 + 0.018 * math.sin(v * 9), 1.08 - long * v)
        sheet("moss", weed, 1, 5, 0.01)


def book():
    """Its pages stay empty: the game shows a sign above them."""
    on("book")
    begin = len(parts())
    box("book_plum", (0, 0, 0), (0.74, 0.47, 0.028), bevel=0.008)
    box("dead_gold", (0, 0, -0.004), (0.06, 0.482, 0.04), bevel=0.008)
    for k in (-1, 1):
        pages = lambda u, v, k=k: (k * (0.008 + 0.335 * u), (v - 0.5) * 0.42, 0.03 + 0.05 * math.sin(PI * min(1, u * 1.25 + 0.12)) * (1 - 0.35 * u))
        sheet("paper", pages, 7, 1, 0.018)
        sheet("page", lambda u, v, k=k: (k * (0.01 + 0.34 * u), (v - 0.5) * 0.43, 0.02 + 0.03 * math.sin(PI * min(1, u * 1.2 + 0.1))), 6, 1, 0.026)
        for y in (-1, 1):
            corner = [(0, 0), (-0.1, 0), (0, -0.1)]
            plate("dead_gold", [(x * k, -z * y) for x, z in corner], 0.044, (0.378 * k, 0.243 * y, 0), (PI / 2, 0, 0), 0)
        # Ink has run over the lower edge.
        for x, long in ((0.12, 0.12), (0.2, 0.19), (0.24, 0.09)):
            lathe("ink", [(0.012, 0.02), (0.01, -long * 0.6), (0.015, -long * 0.88), (0.0005, -long)], (x * k, -0.24, 0.02), n=6)
    sheet("moss", lambda u, v: (0.02 + (u - 0.5) * 0.04, -0.235 - 0.02 * v, 0.05 - 0.26 * v), 1, 3, 0.008)
    place = Matrix.Translation(BOOK) @ Matrix.Rotation(BOOK_TILT, 4, "X")
    for part in parts()[begin:]:
        part.data.transform(place)
    # It hangs from his neck, and he could not put it down if he wanted to.
    for k in (-1, 1):
        chain((0.15 * k, -0.15, 1.24), place @ Vector((0.35 * k, 0.2, 0.0)), 6, 0.03)
        chain((0.21 * k, -0.17, 1.17), place @ Vector((0.36 * k, -0.2, 0.01)), 8, 0.05)


def arms():
    for s, k in SIDES.items():
        on(f"upper_arm.{s}")
        tube("habit", side(SHOULDER, k), side(ELBOW, k), 0.098, 0.082, 10)
        on(f"fore_arm.{s}")
        way = Vector(side(WRIST, k)) - Vector(side(ELBOW, k))
        spin = way.to_track_quat("Z", "Y").to_euler()
        lathe("habit", [(0.08, -0.03), (0.098, 0.08), (0.135, 0.17)], side(ELBOW, k), spin, n=12)
        ring("moss", Vector(side(ELBOW, k)) + way.normalized() * 0.168, 0.135, 0.013, spin, n=14)
        lathe("black", [(0.126, 0.171), (0.03, 0.177)], side(ELBOW, k), spin, n=12)
        tube("skin_drowned", side(ELBOW, k), side(WRIST, k), 0.04, 0.036, 7)
        on(f"hand.{s}")
        x, y, z = side(WRIST, k)
        ball("skin_drowned", (x, y - 0.045, z), (0.05, 0.062, 0.048), n=9)
        for i in range(4):
            knuckle = Vector((x - 0.035 * k, y - 0.095, z + 0.036 - 0.024 * i))
            tube("skin_drowned", knuckle + Vector((0.055 * k, 0.018, 0)), knuckle, 0.0155, 0.014, 5)
            tube("ink" if s == "R" else "skin_drowned", knuckle, knuckle + Vector((-0.012 * k, 0.045, 0)), 0.014, 0.011, 5)


def quill():
    """As long as a sword. One end writes, the other one cuts."""
    on("hand.R")
    x, y, z = side(WRIST, -1)
    at = Vector((x, y - 0.06, z))
    bend = lambda h: 0.16 * max(0.0, h) ** 2
    rod = [(h, 0.02 - 0.012 * max(0, h) / 0.95) for h in (-0.2, 0.1, 0.3, 0.5, 0.7, 0.95)]
    for (a, r), (b, q) in zip(rod, rod[1:]):
        tube("bone", at + Vector((0, bend(a), a)), at + Vector((0, bend(b), b)), r, q, 6)
    lathe("black_steel", [(0.026, -0.19), (0.03, -0.215), (0.036, -0.26), (0.018, -0.33), (0.0005, -NIB)], at, scale=(0.55, 1, 1), n=8, sharp=25)
    ball("ink", at + Vector((0, 0, -NIB + 0.035)), (0.013, 0.018, 0.045), n=6)
    ring("dead_gold", at + Vector((0, 0, -0.18)), 0.024, 0.009, n=8, sides=4)

    notches = {3: 0.45, 7: 0.62, 10: 0.5}

    def vane(sign, wide):
        def shape(u, v):
            h = 0.13 + 0.86 * v
            full = wide * math.sin(PI * min(1, 0.13 + v * 0.95)) ** 0.6 * (1 - 0.35 * v)
            out = u * full * (notches.get(round(v * 13), 1.0) if sign > 0 else 1.0)
            return 0.012 * math.sin(v * 7) * u, bend(h) + sign * out, h + 0.13 * u * (1 - 0.5 * v)

        return lambda u, v: at + Vector(shape(u, v))

    faded(sheet("paper", vane(1, 0.15), 2, 13, 0.011), "ink", lambda p: 1.0 - (p - at).z / 0.35)
    faded(sheet("paper", vane(-1, 0.085), 2, 13, 0.011), "ink", lambda p: 1.0 - (p - at).z / 0.35)
    front = vane(-1, 0.085)
    sheet("steel", lambda u, v: front(1.0, v) + Vector((0, -0.026 * u, 0.004)), 1, 13, 0.012)


def head():
    on("head")
    ball("skin_drowned", (0, -0.075, 1.4), (0.135, 0.155, 0.16), n=14)
    lathe("skin_drowned", [(0.1, 1.2), (0.085, 1.32)], (0, -0.03, 0), n=9)
    # A long jaw that hangs open.
    ball("skin_drowned", (0, -0.15, 1.295), (0.082, 0.09, 0.075), n=10)
    ball("black", (0, -0.222, 1.292), (0.034, 0.026, 0.052), n=8)
    lathe("skin_drowned", [(0.02, 0.0), (0.033, 0.07), (0.024, 0.1), (0.0005, 0.115)], (0, -0.2, 1.445), (PI - 0.42, 0, 0), n=7)
    for k in (-1, 1):
        ball("ink", (0.058 * k, -0.2, 1.405), (0.041, 0.03, 0.036), n=9)
        ball("eye_drowned", (0.057 * k, -0.219, 1.405), (0.02, 0.016, 0.019), n=8)
        ball("skin_drowned", (0.06 * k, -0.2, 1.45), (0.052, 0.034, 0.018), (0.2, -0.28 * k, 0), n=8)
        ball("skin_drowned", (0.09 * k, -0.17, 1.345), (0.032, 0.035, 0.026), n=8)
        ball("skin_drowned", (0.14 * k, -0.05, 1.38), (0.02, 0.034, 0.05), (0.2, 0, 0), n=8)
        # Ink runs from his eyes.
        tube("ink", (0.064 * k, -0.222, 1.385), (0.078 * k, -0.2, 1.3), 0.009, 0.004, 5)
    # A shaven crown, and around it hair like weed.
    locks = 15
    for i in range(locks):
        a = mix(-0.35, PI + 0.35, i / (locks - 1))
        long = chance.uniform(0.17, 0.31)
        wide = 0.045
        lean = chance.uniform(-0.03, 0.03)

        def lock(u, v, a=a, long=long, lean=lean):
            b = a + (u - 0.5) * wide / 0.14 * 2 * (1 - 0.75 * v)
            r = 0.146 + 0.02 * math.sin(PI * min(1, v * 1.5)) + 0.02 * v
            return r * math.cos(b) + lean * v, -0.07 + r * 1.12 * math.sin(b), 1.475 - long * v

        sheet("ink" if i % 3 else "moss", lock, 1, 4, 0.016)


# --- movement ----------------------------------------------------------------------------------


@dataclass(frozen=True)
class Pose:
    """One moment of the whole body, in numbers only. Turns are degrees, as Rig.turn takes them.
    A foot is (y on the floor, height above it, tilt, how far out)."""

    pelvis: tuple = (0.0, 0.02, -0.03)
    hips: tuple = (4.0, 0.0, 0.0)
    spine: tuple = (10.0, 0.0, 0.0)
    chest: tuple = (12.0, 0.0, 0.0)
    head: tuple = (-6.0, 0.0, 0.0)
    left: tuple = (-0.05, 0.0, 0.0, 0.05)
    right: tuple = (0.06, 0.0, 0.0, 0.07)
    wrist: tuple = (-0.47, -0.26, 0.88)
    elbow: tuple = (-1.0, 0.5, -0.4)
    fist: tuple = (0.25, -1.0, 0.0)
    feather: tuple = (-0.35, 0.05, 1.0)
    book: tuple = (0.0, 0.0, 0.0)
    cloth: tuple = (3.0, 0.0)


REST = Pose()
HURT = replace(REST, pelvis=(0.0, 0.09, -0.04), spine=(-10.0, 0.0, 10.0), chest=(-6.0, 0.0, 12.0), head=(16.0, 10.0, -14.0),
               wrist=(-0.62, -0.1, 1.05), feather=(-0.7, 0.4, 0.8), book=(-14.0, 6.0, 0.0), cloth=(-10.0, 3.0))
RAISED = replace(REST, pelvis=(0.0, 0.08, -0.06), hips=(0.0, 0.0, -16.0), spine=(2.0, 0.0, -20.0), chest=(4.0, 0.0, -24.0), head=(-4.0, 0.0, 48.0),
                 left=(-0.1, 0.0, 0.0, 0.05), right=(0.12, 0.0, 0.0, 0.07),
                 wrist=(-0.6, 0.22, 1.3), elbow=(-0.6, 0.6, -0.6), fist=(-0.75, -0.65, 0.0), feather=(-0.55, 0.75, 0.6), cloth=(-9.0, -4.0))
HELD = replace(RAISED, pelvis=(0.0, 0.11, -0.075), chest=(2.0, 0.0, -29.0), head=(-2.0, 0.0, 53.0), wrist=(-0.6, 0.27, 1.34), feather=(-0.45, 0.85, 0.55))
PASSING = replace(REST, pelvis=(0.0, -0.04, -0.07), hips=(6.0, 0.0, -2.0), spine=(12.0, 0.0, -4.0), chest=(12.0, 0.0, -6.0), head=(-12.0, 0.0, 12.0),
                  left=(-0.2, 0.0, 0.0, 0.05), right=(0.13, 0.01, 8.0, 0.07),
                  wrist=(-0.7, -0.22, 1.16), elbow=(-0.6, 0.6, -0.5), fist=(0.25, -1.0, 0.0), feather=(-1.0, -0.3, 0.05), cloth=(8.0, 6.0))
STRUCK = replace(PASSING, pelvis=(0.0, -0.12, -0.08), hips=(8.0, 0.0, 8.0), spine=(14.0, 0.0, 12.0), chest=(12.0, 0.0, 14.0), head=(-16.0, 0.0, -26.0),
                 wrist=(-0.3, -0.62, 1.12), elbow=(-1.0, 0.1, 0.1), fist=(1.0, -0.15, 0.0), feather=(-0.15, -1.0, -0.12), cloth=(14.0, 8.0))
THROUGH = replace(STRUCK, hips=(6.0, 0.0, 16.0), spine=(12.0, 0.0, 22.0), chest=(10.0, 0.0, 26.0), head=(-12.0, 0.0, -50.0),
                  wrist=(0.2, -0.62, 1.12), elbow=(-0.5, -0.6, 0.5), fist=(0.7, 0.7, 0.0), feather=(0.85, -0.55, 0.05), cloth=(10.0, 12.0))


def gather(s):
    """Starts slowly and arrives at full speed: a blow."""
    return s**1.8


def settle(s):
    return 1 - (1 - s) ** 1.8


def across(direction, thing):
    """The direction without its part along a thing in the fist, so that the thing points exactly where it should."""
    thing = Vector(thing).normalized()
    return Vector(direction) - thing * Vector(direction).dot(thing)


class Moves(Biped):
    def show(self, pose, legs=True):
        rig = self.rig
        rig.moved["pelvis"] = pose.pelvis
        rig.turn("pelvis", *pose.hips)
        for bone in ("spine", "chest", "head", "book"):
            rig.turn(bone, *getattr(pose, bone))
        if legs:
            for s, (y, height, tilt, wide) in (("L", pose.left), ("R", pose.right)):
                self.leg(s, (y - pose.pelvis[1], BUILD.ankle[2] + height), tilt, wide)
        self.drape(*pose.cloth)
        self.reach("R", pose.wrist, pose.elbow)
        rig.aim("hand.R", across(pose.fist, pose.feather), pose.feather)
        # The other hand carries the book from below.
        self.reach("L", rig.place("book", BOOK + Vector((0.31, 0.06, -0.09))), (1.0, 0.3, -0.7))
        rig.aim("hand.L", (-0.5, -0.8, 0.25), (0.8, -0.4, 0.4))

    def drape(self, trail, sway):
        for i in (1, 2):
            a = math.radians(trail * (0.4 + 0.6 * i))
            self.rig.aim(f"robe{i}", (math.sin(math.radians(sway * i)), math.sin(a), -math.cos(a)))
        self.rig.aim("pots", (-0.1 - math.sin(math.radians(sway)) * 1.5, math.sin(math.radians(trail)), -1.0))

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
        self.show(replace(REST, pelvis=(0.0, 0.02, -0.03 + 0.008 * breath), chest=(12.0 + 2 * breath, 0.0, 1.5 * late), head=(-6.0 + 3 * late, 4.0 * breath, 7.0 * late),
                          wrist=(-0.47, -0.26, 0.88 + 0.014 * breath), feather=(-0.35 + 0.05 * late, 0.05, 1.0), cloth=(3.0 + breath, 2.0 * late)))

    def run(self, p):
        """A hurried shuffle, bent over the book so that nothing gets lost."""
        a = 2 * PI * p
        swing = math.cos(a)
        self.show(replace(REST, pelvis=(0.0, 0.0, -0.05 + 0.018 * math.sin(2 * a - 2.3)), hips=(8.0, 3.0 * math.sin(a), -7.0 * swing), spine=(14.0, 0.0, 5.0 * swing),
                          chest=(14.0, -3.0 * math.sin(a), 6.0 * swing), head=(-18.0, 4.0 * math.sin(a), -4.0 * swing),
                          wrist=(-0.5, -0.18 - 0.07 * swing, 0.9), feather=(-0.35, 0.5 + 0.08 * math.sin(2 * a), 1.0),
                          book=(3.0 * math.sin(2 * a), 0.0, 0.0), cloth=(8.0 + 4 * math.sin(2 * a), 5.0 * math.sin(a))), legs=False)
        self.step(p, 0.17, 0.05)

    def write(self, p):
        """The nib runs along a line and jumps back, three times over."""
        a, line = 2 * PI * p, (p * 3) % 1
        along = mix(-0.27, 0.0, ease(line / 0.8)) if line < 0.8 else mix(0.0, -0.27, ease((line - 0.8) / 0.2))
        lift = 0.05 * math.sin(PI * max(0, line - 0.8) / 0.2)
        jot = math.sin(line * 2 * PI * 7) * (line < 0.8)
        pose = replace(REST, spine=(12.0, 0.0, 0.0), chest=(15.0 + math.sin(a), 0.0, 5.0), head=(10.0, -5.0, 60 * (along + 0.13)), cloth=(3.0, math.sin(a)))
        self.show(pose)
        nib = self.rig.place("book", BOOK + Vector((along, 0.02 + 0.02 * jot, 0.075 + 0.006 * jot + lift)))
        feather = Vector((-0.42 + 0.05 * jot, -0.05 + 0.06 * jot, 1.0)).normalized()
        self.reach("R", nib + feather * NIB + Vector((-0.03, 0.05, 0)), pose.elbow)
        self.rig.aim("hand.R", (0.6, -0.8, 0.2), feather)


start()
rig = skeleton(BUILD, EXTRAS)
for part in (robe, pots, cowl, arms, head, book, quill):
    part()
moves = Moves(rig, BUILD)
rig.clip("idle", 110, moves.idle, loops=True, every=5)
rig.clip("run", 40, moves.run, loops=True)
rig.clip("attack", LENGTH, moves.play([
    (0, REST, ease), (18, RAISED, ease), (35, HELD, ease), (39, PASSING, gather), (STRIKE, STRUCK, lambda s: s), (48, THROUGH, settle), (56, THROUGH, ease), (LENGTH, REST, ease),
], LENGTH))
rig.clip("write", 120, moves.write, loops=True)
rig.clip("hurt", 16, moves.play([(0, REST, ease), (4, HURT, settle), (16, REST, ease)], 16))
finish("scribe", rig)
