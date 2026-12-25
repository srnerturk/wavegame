"""It looks like the cursed chest, down to the last nail, until the lid goes up: teeth, a tongue and four short legs.

The coffer and the lid repeat the shapes of dungeon/chest.py. Whoever changes the chest changes them here too."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import *  # noqa: E402,F403

HALF_LONG, HALF_DEEP, TALL = 0.62, 0.4, 0.5
SLATS = 7
BANDS = (-0.4, 0.4)
HINGE = Vector((0, HALF_DEEP, TALL))
LEGS = {"front.L": (1, -1), "front.R": (-1, -1), "back.L": (1, 1), "back.R": (-1, 1)}
# How far the coffer stands above the floor once the legs are out.
STANDING = 0.2
OPEN = 62
TONGUE = [(0, 0.12, 0.42), (0, -0.12, 0.5), (0, -0.33, 0.55), (0, -0.52, 0.5), (0, -0.68, 0.42)]
WAKE, BREATH, RUN_FRAMES = 36, 72, 28
# The rules strike after 27 frames.
STRIKE, LENGTH = 27, 54


def skeleton():
    bones = {
        "root": (None, (0, 0, 0), (0, 0, 0.15)),
        "body": ("root", (0, 0, 0.1), (0, 0, 0.4)),
        "lid": ("body", HINGE, HINGE + Vector((0, -0.4, 0))),
        "eyes": ("body", (0, 0.08, 0.5), (0, 0.08, 0.7)),
    }
    for i in range(4):
        bones[f"tongue{i + 1}"] = (f"tongue{i}" if i else "body", TONGUE[i], TONGUE[i + 1])
    for name, (kx, ky) in LEGS.items():
        bones[f"leg.{name}"] = ("body", (0.44 * kx, 0.24 * ky, 0.13), (0.47 * kx, 0.26 * ky, -0.02))
        bones[f"claw.{name}"] = (f"leg.{name}", (0.47 * kx, 0.26 * ky, -0.02), (0.48 * kx, 0.26 * ky - 0.1, -0.17))
    return Rig(bones)


# --- the chest ---------------------------------------------------------------------------------


def coffer():
    on("body")
    for i in range(3):
        colour, z = "wood" if i % 2 else "wood_dark", 0.14 + i * 0.155
        if i == 0:
            box(colour, (0, 0, z), (HALF_LONG * 2, HALF_DEEP * 2, 0.145), bevel=0.02)
            continue
        # Hollow, unlike the real one: something has to live in there.
        for k in (-1, 1):
            box(colour, (0, k * (HALF_DEEP - 0.035), z), (HALF_LONG * 2, 0.07, 0.145), bevel=0.02)
            box(colour, (k * (HALF_LONG - 0.035), 0, z), (0.07, HALF_DEEP * 2 - 0.02, 0.145), bevel=0.02)
    for x in BANDS:
        for k in (-1, 1):
            box("dark_steel", (x, k * (HALF_DEEP - 0.0125), 0.28), (0.09, 0.075, 0.47), bevel=0.012)
    for x in (*BANDS, -HALF_LONG, HALF_LONG):
        for z in (0.12, 0.28, 0.44):
            ball("rust", (x, -HALF_DEEP - 0.03, z), 0.024, n=6)
    for k in (-1, 1):
        box("dark_steel", (k * HALF_LONG, 0, 0.28), (0.09, HALF_DEEP * 2 + 0.05, 0.47), bevel=0.012)
        for y in (-1, 1):
            lathe("dark_steel", [(0.05, 0), (0.085, 0.05), (0.06, 0.12)], (k * HALF_LONG, y * HALF_DEEP, 0), n=8)
        ring("rust", (k * (HALF_LONG + 0.07), 0, 0.3), 0.09, 0.018, (0, PI / 2, 0), n=12)


def lid():
    on("lid")
    middle, radius = Vector((0, 0, TALL)), HALF_DEEP
    for i in range(SLATS):
        a = PI * (i + 0.5) / SLATS
        at = middle + Vector((0, math.cos(a) * radius * 0.94, math.sin(a) * radius * 0.72 + 0.02))
        slope = math.atan2(math.cos(a) * 0.72, -math.sin(a))
        box("wood" if i % 2 else "wood_dark", at, (HALF_LONG * 2, 0.2, 0.07), (slope, 0, 0), bevel=0.012)
    for x in (*BANDS, -HALF_LONG, HALF_LONG):
        points = [middle + Vector((x, math.cos(PI * i / 8) * (radius + 0.02), math.sin(PI * i / 8) * radius * 0.8 + 0.02)) for i in range(9)]
        for a, b in zip(points, points[1:]):
            tube("dark_steel", a, b, 0.05, 0.05, 6)
    for x in (-HALF_LONG + 0.03, HALF_LONG - 0.03):
        plate("wood_dark", [(math.cos(PI * i / 8) * radius * 0.95, math.sin(PI * i / 8) * radius * 0.72) for i in range(9)], 0.05, middle + Vector((x, 0, 0.02)), (0, 0, PI / 2), 0)
    skull(middle + Vector((0, -HALF_DEEP - 0.06, 0.02)))


def skull(at):
    x, y, z = at
    ball("bone", (x, y, z + 0.06), (0.15, 0.11, 0.14), n=12)
    box("bone", (x, y - 0.03, z - 0.08), (0.15, 0.12, 0.1), bevel=0.02)
    for k in (-1, 1):
        ball("black", (x + k * 0.058, y - 0.085, z + 0.05), (0.042, 0.035, 0.04), n=8)
        ball("glass_violet", (x + k * 0.058, y - 0.108, z + 0.05), 0.02, n=6)
        tube("bone", (x + k * 0.12, y, z + 0.13), (x + k * 0.25, y - 0.02, z + 0.21), 0.04, 0.028, 7)
        tube("bone", (x + k * 0.25, y - 0.02, z + 0.21), (x + k * 0.27, y - 0.05, z + 0.34), 0.028, 0.004, 7)
    for i in range(4):
        box("black", (x + (i - 1.5) * 0.034, y - 0.092, z - 0.09), (0.007, 0.008, 0.06), bevel=0)


# --- what lives in it --------------------------------------------------------------------------


def tooth(at, way, long, thick):
    """A crooked fang that bends at the tip."""
    at, way = Vector(at), Vector(way).normalized()
    turn = way.to_track_quat("Z", "Y").to_euler()
    lathe("gullet", [(thick * 1.5, -0.02), (thick * 0.9, 0.022)], at, turn, n=6)
    lathe("bone", [(thick, 0), (thick * 0.82, long * 0.45), (0.0005, long)], at, turn, n=6, sharp=30)


def jaws():
    on("body")
    # Below, the teeth stand inside the closed lid; above, they hang inside the coffer.
    for i in range(9):
        x = (i - 4) * 0.128
        tooth((x, -HALF_DEEP + 0.095, TALL - 0.01), (0.12 * (i % 2 - 0.5), 0.2, 1), (0.14, 0.085)[i % 2], 0.034)
    for k in (-1, 1):
        for i in range(3):
            tooth((k * (HALF_LONG - 0.1), -0.15 + 0.17 * i, TALL - 0.01), (-0.2 * k, 0, 1), (0.13, 0.09, 0.11)[i], 0.032)
    lathe("gullet", [(0.56, 0.0), (0.52, 0.08), (0.36, 0.02), (0.0005, -0.1)], (0, 0, TALL - 0.09), scale=(1, 0.62, 1), n=18)
    on("lid")
    for i in range(8):
        x = (i - 3.5) * 0.135
        tooth((x, -HALF_DEEP + 0.075, TALL + 0.055), (0.1 * (i % 2 - 0.5), 0.22, -1), (0.21, 0.12)[i % 2] if i not in (0, 7) else 0.24, 0.037)
    for k in (-1, 1):
        for i in range(3):
            tooth((k * (HALF_LONG - 0.1), -0.13 + 0.17 * i, TALL + 0.05), (-0.16 * k, 0, -1), (0.16, 0.11, 0.08)[i], 0.034)
    # The roof of the mouth, ribbed.
    roof = lambda u, v: ((u - 0.5) * 1.12, math.cos(PI * v) * 0.325, TALL + 0.045 + math.sin(PI * v) * (0.175 + 0.016 * math.cos(u * PI * 14)))
    sheet("gullet", roof, 14, 6, 0.02)


def eyes():
    """They wait right behind the crack of the lid."""
    on("eyes")
    for k in (-1, 1):
        # Closed they shrink, and look out between two teeth.
        for x, y, z, r in ((0.265, 0.08, 0.60, 0.066), (0.435, 0.13, 0.56, 0.043)):
            at = Vector((x * k, y, z))
            look = Vector((0, -0.86, 0.5))
            tube("gullet", at + Vector((-0.05 * k, 0.05, -0.24)), at, r * 0.62, r * 0.85, 7)
            ball("gullet", at, r * 1.1, n=9)
            ball("candle", at + look * r * 0.42, r * 0.84, n=10)
            ball("black", at + look * r * 1.2, (r * 0.13, r * 0.12, r * 0.52), (-0.52, 0, 0), n=7)
            # A heavy lid makes it look angry.
            ball("gullet", at + Vector((0, 0.1 * r, 0.62 * r)), (r * 1.06, r * 0.98, r * 0.5), (0.3, 0.35 * k, 0), n=9)


def tongue():
    widths = (0.13, 0.15, 0.15, 0.125, 0.02)

    def licking(top):
        def shape(u, v):
            i = min(3, int(v * 4))
            at = Vector(TONGUE[i]).lerp(Vector(TONGUE[i + 1]), v * 4 - i)
            wide = through([(j / 4, w) for j, w in enumerate(widths)], v)
            side_ = (u - 0.5) * 2
            return at.x + side_ * wide, at.y, at.z + top * 0.032 * (1 - side_**2) ** 0.5 + 0.02 * abs(side_) - 0.012 * (abs(side_) < 0.1) * (top > 0)

        return shape

    def share(place):
        along = through([(-p[1], i) for i, p in enumerate(TONGUE)], min(0.679, max(-0.119, -place.y)))
        joint = min(3, int(along))
        s = along - joint
        if s > 0.5 and joint < 3:
            return {f"tongue{joint + 1}": 1.5 - s, f"tongue{joint + 2}": s - 0.5}
        if s < 0.5 and joint > 0:
            return {f"tongue{joint + 1}": s + 0.5, f"tongue{joint}": 0.5 - s}
        return {f"tongue{joint + 1}": 1.0}

    for top in (1, -1):
        weigh(sheet("tongue", licking(top), 6, 11, 0.012), share)
    for i, (x, y) in enumerate(((0.06, -0.2), (-0.05, -0.3), (0.03, -0.42), (-0.03, -0.52))):
        weigh(ball("gullet", (x, y, through([(-p[1], p[2]) for p in TONGUE], -y) + 0.032), (0.018, 0.022, 0.01), n=6), share)


def legs():
    for name, (kx, ky) in LEGS.items():
        on(f"leg.{name}")
        hip, knee, foot = Vector((0.44 * kx, 0.24 * ky, 0.13)), Vector((0.5 * kx, 0.29 * ky, -0.03)), Vector((0.49 * kx, 0.27 * ky - 0.02, -0.155))
        tube("gullet", hip, knee, 0.1, 0.075, 9)
        for t in (0.35, 0.75):
            at = hip.lerp(knee, t)
            lathe("wood_dark", [(0.04, 0), (0.0005, 0.07)], at + Vector((0.075 * kx, 0, 0)), (0, kx * 1.9, 0), n=5, sharp=20)
        on(f"claw.{name}")
        tube("gullet", knee, foot, 0.07, 0.055, 9)
        ball("gullet", foot + Vector((0, -0.03, -0.005)), (0.1, 0.115, 0.042), n=9)
        for i in (-1, 0, 1):
            begin = foot + Vector((0.062 * i, -0.11 + 0.02 * abs(i), 0.004))
            way = Vector((0.35 * i, -1, -0.27))
            ball("gullet", begin, (0.036, 0.05, 0.036), n=5)
            lathe("bone", [(0.027, 0), (0.021, 0.055), (0.0005, 0.125)], begin + Vector((0, -0.025, 0.004)), way.to_track_quat("Z", "Y").to_euler(), n=6, sharp=30)


# --- movement ----------------------------------------------------------------------------------


def shape(rig, lid=0.0, out=0.0, tongue=None, eyes=0.0, tilt=0.0, lift=0.0, ahead=0.0, roll=0.0, turn=0.0, legs=None):
    """The whole creature. out runs from 0, a chest on the floor, to 1, standing on its feet.
    tongue: degrees of its four pieces, positive hangs down. legs: name -> (swing, bend)."""
    rig.turn("lid", x=-lid)
    rig.moved["body"] = (0, -ahead, STANDING * out + lift)
    rig.turn("body", x=tilt, y=roll, z=turn)
    # Closed, all of it is folded into the coffer.
    small = mix(0.01, 1.0, out)
    for name in LEGS:
        swing, bend = (legs or {}).get(name, (0, 0))
        rig.sized[f"leg.{name}"] = small
        rig.moved[f"leg.{name}"] = (0, 0, 0.12 * (1 - out))
        rig.turn(f"leg.{name}", x=swing)
        rig.turn(f"claw.{name}", x=bend)
    rig.sized["tongue1"] = mix(0.35, 1.0, out)
    rig.moved["tongue1"] = (0, 0.1 * (1 - out), -0.12 * (1 - out))
    for i, angle in enumerate(tongue or (0, 0, 0, 0)):
        rig.turn(f"tongue{i + 1}", x=angle * out)
    # From behind the crack to the depth of the open mouth.
    rig.sized["eyes"] = mix(0.72, 1.0, eyes)
    rig.moved["eyes"] = tuple(mix(a, b, eyes) for a, b in zip((0, -0.30, -0.045), (0, 0.06, 0.07)))


def closed(rig, _p):
    shape(rig)


def breathe(rig, p):
    """The lid rises by a hand, stays for a moment, and sinks again without a sound."""
    up = through([(0, 0.0), (0.12, 0.0), (0.42, 1.0), (0.62, 0.94), (0.9, 0.0), (1, 0.0)], p)
    shape(rig, lid=13 * up)
    look = through([(0, 0.0), (0.42, 0.0), (0.5, 1.0), (0.6, 1.0), (0.7, 0.0), (1, 0.0)], p)
    rig.turn("eyes", z=14 * look - 7 * up)


LOLL = (8, 14, 26, 34)


def awake(rig, p):
    breath, late = math.sin(2 * PI * p), math.sin(2 * PI * p - 0.9)
    shape(rig, lid=OPEN + 5 * breath, out=1, eyes=1, tongue=(6 + 3 * breath, 12 + 4 * late, 24 + 7 * late, 30 + 10 * late), lift=0.012 * breath, tilt=-3)


def wake(rig, p):
    """The lid flies open, it jumps, and the feet are there before it lands."""
    t = p * WAKE
    crouch = through([(0, 0.0), (4, 1.0), (7, 0.0), (WAKE, 0.0)], t)
    lid = through([(0, 0.0), (4, 0.0), (11, 104.0), (18, 78.0), (26, OPEN), (WAKE, OPEN)], t)
    out = ease((t - 5) / 7)
    hop = max(0.0, math.sin(PI * (t - 6) / 15)) * 0.26 if 6 < t < 21 else 0.0
    squash = through([(0, 0.0), (20, 0.0), (23, 1.0), (30, 0.0), (WAKE, 0.0)], t)
    legs = {n: (18 * hop / 0.26 * ky + 14 * squash * ky, -20 * squash * ky) for n, (_kx, ky) in LEGS.items()}
    lick = through([(0, 0.0), (8, -34.0), (20, 24.0), (WAKE, 0.0)], t)
    shape(rig, lid=lid, out=out, eyes=ease((t - 4) / 7), tilt=-14 * hop / 0.26 + 4 * squash - 3 * out, lift=hop - 0.05 * squash - 0.02 * crouch,
          tongue=tuple(a + lick * (0.5 + 0.35 * i) for i, a in enumerate(LOLL)), legs=legs, roll=3 * math.sin(t * 1.6) * crouch)


def run(rig, p):
    """Two hops a second, and the lid claps at every landing."""
    air = max(0.0, math.sin(PI * (p - 0.14) / 0.72)) if 0.14 < p < 0.86 else 0.0
    rise = math.cos(PI * (p - 0.14) / 0.72) if 0.14 < p < 0.86 else 0.0
    ground = 1 - ease(min(p, 1 - p) / 0.17)
    legs = {}
    for name, (_kx, ky) in LEGS.items():
        legs[name] = (-42 * rise * (1 if ky < 0 else 0.8) + 8 * ground * ky, 34 * air - 16 * ground * ky)
    flap = math.sin(2 * PI * p - 0.9)
    shape(rig, lid=40 - 30 * flap, out=1, eyes=1, tilt=-3 - 13 * rise, lift=0.24 * air - 0.05 * ground,
          tongue=(4, 6 + 16 * flap, 10 + 30 * flap, 12 + 38 * flap), legs=legs)


def attack(rig, p):
    """It leans back with the mouth as wide as it goes, then leaps and shuts it."""
    t = p * LENGTH
    back = ease(t / 14)
    leap = ease((t - 19) / 8)
    rest = ease((t - 37) / (LENGTH - 37))
    cocked, struck = back * (1 - leap), leap * (1 - rest)
    lid = through([(0, OPEN), (14, 104.0), (22, 112.0), (STRIKE, 9.0), (31, 20.0), (35, 10.0), (40, 16.0), (LENGTH, OPEN)], t)
    air = max(0.0, math.sin(PI * (t - 19) / 9)) * 0.2 if 19 < t < 28 else 0.0
    shiver = math.sin(t * 2.6) * cocked
    legs = {n: ((-14 if ky < 0 else 10) * cocked - 40 * air / 0.2 * -ky + (-12 if ky < 0 else 20) * struck, 22 * air / 0.2) for n, (_kx, ky) in LEGS.items()}
    shape(rig, lid=lid, out=1, eyes=1, tilt=mix(-3, 0, struck) - 20 * cocked + 14 * struck, lift=0.03 * cocked + air - 0.03 * struck, ahead=0.42 * struck - 0.16 * cocked, roll=2.5 * shiver,
          tongue=tuple(a * (1 - struck) - (10 + 16 * i) * cocked * 0.6 + (-6 + 4 * i) * struck for i, a in enumerate(LOLL)), legs=legs)


def hurt(rig, p):
    hit = math.sin(PI * min(1, p + 0.25))
    shape(rig, lid=OPEN - 34 * hit, out=1, eyes=1, tilt=-3 - 13 * hit, ahead=-0.1 * hit, roll=7 * hit, turn=9 * hit, lift=0.03 * hit,
          tongue=tuple(a + 18 * hit for a in LOLL))


start()
rig = skeleton()
for part in (coffer, lid, jaws, eyes, tongue, legs):
    part()
for name, frames, pose, loops, every in (
    ("idle", 60, closed, True, 60), ("breathe", BREATH, breathe, False, 2), ("wake", WAKE, wake, False, 1), ("awake", 90, awake, True, 5),
    ("run", RUN_FRAMES, run, True, 1), ("attack", LENGTH, attack, False, 1), ("hurt", 14, hurt, False, 1),
):
    rig.clip(name, frames, lambda p, pose=pose: pose(rig, p), loops, every)
finish("mimic", rig)
