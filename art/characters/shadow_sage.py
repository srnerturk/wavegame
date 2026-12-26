"""The third boss: the last sage of the drowned library, a robe of ink that has forgotten who wore it.
A pale old mask under a tall mitre, fingers like quills, and books that will not leave him alone. He swallows candle light."""
import os
import random
import sys
from dataclasses import fields, replace

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from biped import *  # noqa: E402,F403

HIP, KNEE, ANKLE = (0.10, 0.0, 1.10), (0.11, -0.03, 0.60), (0.11, 0.0, 0.10)
SHOULDER, ELBOW, WRIST = (0.27, 0.0, 1.68), (0.43, 0.05, 1.33), (0.48, -0.06, 0.96)
BUILD = Build(HIP, KNEE, ANKLE, 0.2, SHOULDER, ELBOW, WRIST, waist=1.18, chest=1.42, neck=1.80, crown=2.2)
TOP, HEM = 1.28, 0.03
HAT = 0.47
CLASP = (0, -0.235, 1.6)
# When a blow lands, in frames.
CLAW, CLAW_LENGTH = 36, 72
THROW, THROW_LENGTH = 42, 80
# Three books and three pages: a third of a turn brings the ring back to itself.
RING, RING_AT = 0.80, 1.62

EXTRAS = {
    "robe1": ("hips", (0, 0, 1.12), (0, 0, 0.60)),
    "robe2": ("robe1", (0, 0, 0.60), (0, 0, 0.06)),
    "clasp": ("chest", CLASP, (0, -0.335, 1.6)),
    "beard": ("head", (0, -0.17, 1.86), (0, -0.21, 1.5)),
    "orbit": ("root", (0, 0, RING_AT), (0, 0, RING_AT + 0.2)),
}
for number in range(6):
    angle = 2 * PI * number / 6 - PI / 2 + PI / 6
    spot = Vector((RING * math.cos(angle), RING * math.sin(angle), RING_AT))
    EXTRAS[f"{'tome' if number % 2 == 0 else 'page'}{number // 2 + 1}"] = ("orbit", spot, spot + Vector((0, 0, 0.12)))
for letter, sign in SIDES.items():
    EXTRAS[f"fingers.{letter}"] = (f"hand.{letter}", (0.48 * sign, -0.24, 0.96), (0.48 * sign, -0.42, 0.96))
    EXTRAS[f"sleeve.{letter}"] = (f"fore_arm.{letter}", (0.475 * sign, -0.03, 1.0), (0.475 * sign, 0.10, 0.62))

chance = random.Random(5)


# --- shape -------------------------------------------------------------------------------------


def faded(part, colour, share):
    """Mixes in a second colour. share(place) runs from 0 to 1."""
    other = PALETTE[colour][1]
    colours = part.data.color_attributes["Color"].data
    for vertex in part.data.vertices:
        s = min(1, max(0, share(vertex.co)))
        colours[vertex.index].color = (*(mix(c, w, s) for c, w in zip(colours[vertex.index].color, other)), 1)
    return part


def wisp(root, way, long, wide, curl, colour="ink", tip="ink_smoke", steps=6):
    """A tatter that leaves the cloth as cloth and ends as smoke. curl swings its end, in metres."""
    root, way, curl = Vector(root), Vector(way).normalized(), Vector(curl)
    flat = way.cross(Vector((root.x, root.y, 0.0)).normalized() if math.hypot(root.x, root.y) > 0.01 else Vector((0, 1, 0))).normalized()

    def shape(u, v):
        middle = root + way * long * v + curl * v**2 + flat * 0.035 * math.sin(v * 7) * v
        return middle + flat * (u - 0.5) * 2 * wide * (1 - v) ** 0.75 * (1 + 0.25 * math.sin(v * 9))

    return faded(sheet(colour, shape, 2, steps, 0.012), tip, lambda p: 1.15 * ((p - root).length / long) ** 1.4)


def robe_share(place):
    v = (TOP - place.z) / (TOP - HEM)
    if v < 0.15:
        return {"hips": 1.0}
    s = ease((v - 0.15) / 0.4) if v < 0.55 else ease((v - 0.55) / 0.25)
    return {"hips": 1 - s, "robe1": s} if v < 0.55 else {"robe1": 1 - s, "robe2": s}


def robe():
    folds = 24

    def skirt(u, v):
        a = 2 * PI * u
        r = 0.165 + 0.10 * v + 0.20 * v**3 + (0.026 * math.cos(a * 6) + 0.012 * math.cos(a * 11 + 1)) * v
        ragged = 0.13 * (round(u * folds) % 2) * (v > 0.99)
        return r * math.cos(a), r * 0.9 * math.sin(a) + 0.07 * v**3, TOP - (TOP - 0.16 - ragged) * v

    weigh(faded(sheet("ink", skirt, folds, 11, 0.016), "ink_smoke", lambda p: 0.8 * ease((0.5 - p.z) / 0.5)), robe_share)
    weigh(lathe("black", [(0.24, 0.3), (0.12, 1.2)], n=12), robe_share)
    # The hem never touches the floor: it comes apart into smoke.
    for i in range(26):
        a = 2 * PI * i / 26 + chance.uniform(-0.1, 0.1)
        low = i % 2 == 0
        z = 0.34 if low else 0.5
        r = 0.375 if low else 0.315
        out = Vector((math.cos(a), math.sin(a), 0))
        round_ = Vector((-math.sin(a), math.cos(a), 0)) * chance.choice((-1, 1))
        weigh(wisp(out * r + Vector((0, 0.03, z)), out * 0.5 + Vector((0, 0, -1)), chance.uniform(0.3, 0.42), chance.uniform(0.04, 0.062), out * 0.14 + round_ * 0.17 + Vector((0, 0.05, 0.10))), robe_share)
    # Long straight bands with golden ends, like a priest's.
    for k in (-1, 1):
        band = lambda u, v, k=k: (k * (0.042 + 0.07 * u + 0.02 * v), -0.185 - 0.085 * v - 0.075 * v**3 - 0.008, 1.40 - 0.95 * v)
        weigh(sheet("ink_smoke", band, 2, 10, 0.012), lambda p: robe_share(p) if p.z < 1.2 else {"spine": 1.0})
        end = Vector((k * 0.097, -0.355, 0.44))
        weigh(box("dead_gold", end, (0.095, 0.022, 0.055), (0.2, 0, 0)), robe_share)
        for i in (-1, 0, 1):
            weigh(lathe("dead_gold", [(0.011, 0), (0.0005, -0.075)], end + Vector((0.032 * i, -0.004, -0.025)), n=4), robe_share)
        for z, y in ((1.1, -0.227), (0.86, -0.26), (0.64, -0.305)):
            weigh(plate("dead_gold", [(-0.022, 0), (0, 0.032), (0.022, 0), (0, -0.032)], 0.02, (k * 0.09, y, z), (0.15, 0, 0), 0), robe_share)


def torso():
    on("spine")
    lathe("ink", [(0.165, 1.17), (0.15, 1.28), (0.175, 1.45)], scale=(1, 0.86, 1), n=16)
    for z in (1.215, 1.265):
        ring("dead_gold", (0, 0, z), 0.162, 0.013, (0.05, 0, 0), (1, 0.9, 1), n=18, sides=4)
    on("chest")
    ball("ink", (0, 0.02, 1.58), (0.235, 0.18, 0.2), n=16)
    # A mantle that hangs from sharp, thin shoulders.
    faded(lathe("ink", [(0.36, 1.45), (0.35, 1.55), (0.29, 1.68), (0.17, 1.78), (0.1, 1.82)], (0, 0.01, 0), scale=(1, 0.74, 1), n=22), "ink_smoke", lambda p: 0.75 * ease((1.62 - p.z) / 0.17))
    for i in range(16):
        a = 2 * PI * (i + 0.5) / 16
        out = Vector((math.cos(a), 0.74 * math.sin(a), 0))
        wisp(out * 0.345 + Vector((0, 0.01, 1.5)), out * 0.25 + Vector((0, 0, -1)), chance.uniform(0.16, 0.3) * (1.35 if out.y > 0.3 else 1), 0.045, out * 0.05 + Vector((0, 0.03, 0)), steps=4)
    for k in (-1, 1):
        # The shoulders rise into thin horns of smoke.
        wisp((0.27 * k, 0.02, 1.68), (0.65 * k, 0.2, 0.75), 0.36, 0.075, (0.02 * k, 0.12, 0.10), steps=6)
        wisp((0.21 * k, 0.09, 1.70), (0.35 * k, 0.45, 0.8), 0.26, 0.055, (0.05 * k, 0.1, 0.02), steps=5)
        # A chain from shoulder to shoulder carries the clasp.
        links = []
        for i in range(8):
            x, z = mix(0.235, 0.05, i / 7), mix(1.70, 1.625, i / 7) - 0.035 * math.sin(PI * i / 7)
            r = through([(1.55, 0.35), (1.68, 0.29), (1.78, 0.17)], z)
            links.append(Vector((k * x, 0.01 - 0.74 * math.sqrt(r * r - x * x) - 0.012, z)))
        for i, (a, b) in enumerate(zip(links, links[1:])):
            tube("dead_gold", a, b, 0.011, 0.011, 5)
            ball("dead_gold", b, 0.019, n=5)


def clasp():
    """An empty sun. The light that he swallows burns behind it."""
    on("clasp")
    x, y, z = CLASP
    turn = (PI / 2 - 0.12, 0, 0)
    lathe("black", [(0.0005, -0.002), (0.062, 0.0), (0.066, 0.012), (0.0005, 0.016)], (x, y + 0.012, z), turn, n=16)
    ring("dead_gold", (x, y, z), 0.074, 0.016, turn, n=18, sides=5)
    for i in range(10):
        a = 2 * PI * i / 10
        long = 0.062 if i % 2 else 0.095
        lathe("dead_gold", [(0.017, 0), (0.0005, long)], (x + 0.08 * math.cos(a), y - 0.012 * math.sin(a) * 0.5, z + 0.08 * math.sin(a)), (0, PI / 2 - a, 0), n=4, sharp=10)
    # Its bars are the lashes of a shut eye.
    for i in range(3):
        tube("dead_gold", (0.034 * (i - 1), y - 0.012, z + 0.058), (0.02 * (i - 1), y - 0.012, z - 0.062), 0.007, 0.007, 4)


def arms():
    for s, k in SIDES.items():
        shoulder, elbow, wrist = (Vector(side(p, k)) for p in (SHOULDER, ELBOW, WRIST))
        on(f"upper_arm.{s}")
        tube("ink", shoulder, elbow, 0.082, 0.068, 10)
        on(f"fore_arm.{s}")
        spin = (wrist - elbow).to_track_quat("Z", "Y").to_euler()
        lathe("ink", [(0.068, -0.03), (0.082, 0.1), (0.115, 0.22), (0.15, 0.31)], elbow, spin, n=14)
        ring("dead_gold", elbow + (wrist - elbow).normalized() * 0.31, 0.15, 0.012, spin, n=16)
        lathe("black", [(0.14, 0.311), (0.03, 0.317)], elbow, spin, n=14)
        tube("bone", elbow.lerp(wrist, 0.4), wrist, 0.028, 0.024, 7)
        # The long end of the sleeve hangs from the wrist.
        share = lambda p, s=s: {f"fore_arm.{s}": 1 - ease((1.06 - p.z) / 0.14), f"sleeve.{s}": ease((1.06 - p.z) / 0.14)}
        for i in range(7):
            a = PI * (0.06 + 0.88 * i / 6)
            root = Vector((0.475 * k + 0.135 * math.cos(a), 0.0 + 0.115 * math.sin(a), 1.075))
            weigh(wisp(root, (0.12 * math.cos(a), 0.22, -1), 0.3 + 0.24 * math.sin(a) + chance.uniform(-0.04, 0.04), 0.05, (0, 0.07, 0.02), steps=5), share)
        hand(s, k, wrist)


def hand(s, k, wrist):
    """Too long, and with one joint too many. The palm faces the floor."""
    on(f"hand.{s}")
    ball("bone", wrist + Vector((0, -0.06, 0)), (0.052, 0.078, 0.03), n=9)
    fingers = [((i - 1.5) * 0.028, -0.115 - 0.012 * (1.5 - abs(i - 1.5)), (i - 1.5) * 0.16, (0.13, 0.15, 0.145, 0.12)[i]) for i in range(4)]
    for x, y, spread, long in fingers:
        on(f"hand.{s}")
        begin = wrist + Vector((x, y + 0.02, 0.0))
        knuckle = begin + Vector((math.sin(spread) * long, -math.cos(spread) * long, 0.02))
        tube("bone", begin, knuckle, 0.0165, 0.0125, 6)
        on(f"fingers.{s}")
        ball("bone", knuckle, 0.0165, n=6)
        tip = knuckle + Vector((math.sin(spread) * long * 0.8, -math.cos(spread) * long * 0.8, -0.055))
        tube("bone", knuckle, tip, 0.0125, 0.009, 6)
        lathe("ink", [(0.0125, -0.01), (0.011, 0.03), (0.0005, 0.12)], tip, Vector((math.sin(spread), -math.cos(spread), -0.75)).to_track_quat("Z", "Y").to_euler(), n=5)
    on(f"hand.{s}")
    root = wrist + Vector((-0.045 * k, -0.04, -0.005))
    joint = root + Vector((-0.06 * k, -0.075, -0.02))
    tube("bone", root, joint, 0.017, 0.012, 6)
    lathe("ink", [(0.012, 0), (0.0005, 0.13)], joint, Vector((-0.3 * k, -1, -0.5)).to_track_quat("Z", "Y").to_euler(), n=5)


def head():
    on("head")
    lathe("ink", [(0.13, 1.72), (0.085, 1.82), (0.09, 1.9)], n=10)
    ball("ink", (0, 0.02, 1.99), (0.155, 0.165, 0.2), n=14)
    veil = lambda u, v: ((0.165 + 0.05 * v) * math.cos(PI * u), 0.02 + (0.18 + 0.06 * v) * math.sin(PI * u), 2.08 - (0.42 - 0.06 * (round(u * 12) % 2) * (v > 0.99)) * v)
    faded(sheet("ink", veil, 12, 5, 0.014), "ink_smoke", lambda p: 0.8 * ease((1.86 - p.z) / 0.2))

    def face(u, v):
        """A mask of an old man: hollow temples and cheeks, a high brow, a long chin."""
        a = (u - 0.5) * 2
        z = mix(1.765, 2.14, v)
        wide = through([(0, 0.038), (0.2, 0.082), (0.5, 0.122), (0.75, 0.128), (1.0, 0.112)], v)
        deep = through([(0, 0.200), (0.2, 0.195), (0.42, 0.185), (0.6, 0.175), (0.72, 0.205), (1.0, 0.180)], v)
        hollow = 0.024 * math.exp(-((v - 0.3) / 0.12) ** 2) * math.exp(-((abs(a) - 0.55) / 0.22) ** 2)
        socket = 0.050 * math.exp(-((v - 0.565) / 0.085) ** 2) * math.exp(-((abs(a) - 0.40) / 0.22) ** 2)
        cheek = 0.018 * math.exp(-((v - 0.43) / 0.07) ** 2) * math.exp(-((abs(a) - 0.6) / 0.2) ** 2)
        return a * wide, -deep + 0.105 * a * a + hollow + socket - cheek, z

    faded(sheet("bone", face, 16, 15, 0.014), "paper", lambda p: ease((p.z - 1.8) / 0.25) * 0.8)
    # A nose like a beak.
    nose = [(0, -0.165, 2.03), (-0.016, -0.18, 2.0), (0.016, -0.18, 2.0), (-0.03, -0.19, 1.905), (0.03, -0.19, 1.905), (0, -0.262, 1.915), (0, -0.2, 2.015), (0, -0.2, 1.885)]
    mesh("bone", nose, [(0, 1, 6), (0, 6, 2), (1, 3, 5, 6), (6, 5, 4, 2), (3, 7, 5), (5, 7, 4), (1, 0, 2, 4, 7, 3)], sharp=30)
    for k in (-1, 1):
        ball("black", (0.05 * k, -0.158, 1.978), (0.037, 0.02, 0.026), (0, -0.18 * k, 0), n=10)
        ball("eye_drowned", (0.05 * k, -0.176, 1.976), (0.0165, 0.01, 0.0125), n=8)
        tube("bone", (0.018 * k, -0.202, 2.004), (0.1 * k, -0.158, 2.034), 0.014, 0.007, 6)
        # Old ink has dried in the wrinkles.
        tube("ink", (0.054 * k, -0.166, 1.95), (0.066 * k, -0.158, 1.85), 0.007, 0.002, 4)
        tube("ink", (0.036 * k, -0.198, 1.9), (0.054 * k, -0.18, 1.845), 0.004, 0.003, 4)
    tube("black", (-0.042, -0.196, 1.843), (0.042, -0.196, 1.843), 0.0075, 0.0075, 5)
    for z, half in ((2.075, 0.055), (2.1, 0.04)):
        tube("ink", (-half, -0.196, z), (half, -0.196, z + 0.004), 0.003, 0.003, 4)
    # The mask is held by a rim of old gold.
    points = [Vector(face(0.0, v / 8)) for v in range(9)]
    for a, b in zip(points, points[1:]):
        for k in (-1, 1):
            tube("dead_gold", (a.x * k, a.y, a.z), (b.x * k, b.y, b.z), 0.012, 0.012, 5)
    # Ink runs out from under it, and that is his beard. It parts above the clasp, so that nothing hides the light in there.
    for x, long, wide in ((-0.05, 0.2, 0.026), (0.05, 0.22, 0.026), (-0.02, 0.13, 0.03), (0.022, 0.15, 0.03)):
        weigh(wisp((x, -0.185, 1.81), (x * 6, -0.16, -1), long, wide, (x * 1.2, 0.02, 0), steps=5), lambda p: {"head": 1 - ease((1.83 - p.z) / 0.1), "beard": ease((1.83 - p.z) / 0.1)})


def mitre():
    """Two tall horns of a priest's hat, split from side to side."""
    on("head")
    ring("dead_gold", (0, 0.015, 2.125), 0.152, 0.02, (-0.1, 0, 0), (1, 1.12, 1), n=22, sides=5)
    outline = [(0.0, 0.15), (0.12, 0.178), (0.28, 0.182), (0.42, 0.145), (0.55, 0.075), (0.62, 0.004)]

    def shell(front, grow=0.0, low=0.0, high=1.0, wide=1.0):
        def shape(u, v):
            t = mix(low, high, v) * HAT
            a = (u - 0.5) * 2
            half = through([(h / 0.62, w) for h, w in outline], t / HAT) * wide
            bulge = (0.185 + grow) * math.sqrt(max(0.0, 1 - (0.82 * a * half / 0.182) ** 2)) * (1 - 0.62 * (t / HAT) ** 1.5)
            return a * half, 0.015 + front * bulge + 0.05 * t, 2.12 + t

        return shape

    for front in (-1, 1):
        sheet("ink", shell(front), 8, 9, 0.02)
        sheet("ink_smoke", shell(front, 0.012, 0.03, 0.9, 0.72), 6, 7, 0.01)
        # A golden band up the middle, and a golden edge.
        sheet("dead_gold", shell(front, 0.022, 0.0, 0.97, 0.14), 2, 9, 0.012)
        sheet("dead_gold", shell(front, 0.022, 0.05, 0.10, 0.88), 8, 1, 0.012)
        edge = shell(front)
        for u in (0.0, 1.0):
            points = [Vector(edge(u, v / 7)) for v in range(8)]
            for a, b in zip(points, points[1:]):
                tube("dead_gold", a, b, 0.013, 0.013, 5)
        lathe("dead_gold", [(0.02, 0), (0.026, 0.02), (0.0005, 0.085)], edge(0.5, 1.0), n=6, sharp=20)
    # The black between the horns.
    lathe("black", [(0.14, 0.0), (0.145, 0.15), (0.07, 0.3), (0.0005, 0.37)], (0, 0.03, 2.12), scale=(1, 0.8, 1), n=12)
    # A great shut eye on the front: whoever reads too long goes blind.
    front = shell(-1, 0.036)

    def on_front(x, z):
        """A point on the hat, x to his left and z above its rim."""
        t = z / HAT
        half = through([(h / 0.62, w) for h, w in outline], t)
        return Vector(front(0.5 + 0.5 * x / half, t))

    lid = [on_front(0.105 * math.cos(b), 0.175 + 0.05 * math.sin(b)) for b in (PI + PI * i / 8 for i in range(9))]
    for a, b in zip(lid, lid[1:]):
        tube("gold", a, b, 0.0115, 0.0115, 5)
    for i in range(7):
        b = PI + PI * (i + 0.5) / 7
        begin = on_front(0.105 * math.cos(b), 0.175 + 0.05 * math.sin(b))
        end = on_front(0.135 * math.cos(b), 0.17 + 0.095 * math.sin(b))
        lathe("gold", [(0.0105, 0), (0.0005, (end - begin).length)], begin, (end - begin).to_track_quat("Z", "Y").to_euler(), n=5)


def ring_of_books():
    for i in range(6):
        a = 2 * PI * i / 6 - PI / 2 + PI / 6
        at = Vector((RING * math.cos(a), RING * math.sin(a), RING_AT))
        place = Matrix.Translation(at) @ Matrix.Rotation(a + PI / 2, 4, "Z")
        begin = len(parts())
        if i % 2 == 0:
            on(f"tome{i // 2 + 1}")
            for k in (-1, 1):
                # Half open, like a bird.
                cover = lambda u, v, k=k: (k * 0.135 * u, 0.012 + 0.05 * u - 0.03 * u * u, (v - 0.5) * 0.2)
                sheet("book_ochre", cover, 3, 1, 0.012)
                for j in range(3):
                    leaf = lambda u, v, k=k, j=j: (k * 0.122 * u, -0.004 + (0.03 - 0.03 * j) * u - 0.018 * math.sin(PI * u), (v - 0.5) * 0.18)
                    sheet("paper", leaf, 4, 1, 0.008)
                box("dead_gold", (k * 0.128, 0.033, 0.085), (0.03, 0.022, 0.034), bevel=0)
                box("dead_gold", (k * 0.128, 0.033, -0.085), (0.03, 0.022, 0.034), bevel=0)
            tube("book_ochre", (0, 0.016, -0.095), (0, 0.016, 0.095), 0.018, 0.018, 6)
            tilt = Matrix.Rotation(0.35, 4, "X")
        else:
            on(f"page{i // 2 + 1}")
            page = lambda u, v: ((u - 0.5) * 0.17, 0.035 * math.sin(u * 4 + v * 2) + 0.03 * (v - 0.5), (v - 0.5) * (0.24 - 0.03 * (round(u * 4) % 2) * (v < 0.01)))
            sheet("paper", page, 4, 5, 0.007)
            for v in (0.78, 0.6, 0.42):
                line = lambda u, w, v=v: page(0.25 + 0.5 * u, v + 0.05 * (w - 0.5))
                sheet("ink", line, 2, 1, 0.014)
            tilt = Matrix.Rotation(-0.25, 4, "X") @ Matrix.Rotation(0.3, 4, "Y")
        for part in parts()[begin:]:
            part.data.transform(place @ tilt)


# --- movement ----------------------------------------------------------------------------------


@dataclass(frozen=True)
class Pose:
    """One moment of the whole body, in numbers only. Turns are degrees, as Rig.turn takes them.
    robe1 and robe2 are how far the upper and the lower half of the robe swing back, sway to his left."""

    pelvis: tuple = (0.0, 0.0, 0.03)
    hips: tuple = (0.0, 0.0, 0.0)
    spine: tuple = (4.0, 0.0, 0.0)
    chest: tuple = (6.0, 0.0, 0.0)
    head: tuple = (2.0, 0.0, 0.0)
    left: tuple = (0.38, -0.36, 1.26)
    right: tuple = (-0.38, -0.36, 1.26)
    elbow_l: tuple = (1.0, 0.5, -0.5)
    elbow_r: tuple = (-1.0, 0.5, -0.5)
    hand_l: tuple = (-0.15, -1.0, 0.05)
    hand_r: tuple = (0.15, -1.0, 0.05)
    back_l: tuple = (0.35, 0.0, 1.0)  # Where the back of the hand faces.
    back_r: tuple = (-0.35, 0.0, 1.0)
    curl: tuple = (28.0, 28.0)
    robe: tuple = (1.0, 5.0, 0.0)
    ring: tuple = (0.0, 0.0, 1.0)  # Turn, height over its place beside him, size of what flies in it.


REST = Pose()
HURT = replace(REST, pelvis=(0.0, 0.12, 0.05), spine=(-12.0, 0.0, 8.0), chest=(-12.0, 0.0, 12.0), head=(22.0, 12.0, -14.0),
               left=(0.52, -0.24, 1.55), right=(-0.56, -0.14, 1.42), curl=(-8.0, -8.0), robe=(-10.0, -22.0, 4.0), ring=(-12.0, 0.08, 1.0))

# A clawing sweep of the right hand.
CLAW_UP = replace(REST, pelvis=(0.0, 0.1, 0.08), hips=(-2.0, 0.0, -14.0), spine=(-6.0, 0.0, -18.0), chest=(-8.0, 0.0, -22.0), head=(4.0, 0.0, 46.0),
                  right=(-0.62, 0.12, 2.10), elbow_r=(-0.8, 0.6, -0.2), hand_r=(-0.25, -0.25, 1.0), back_r=(-0.4, 1.0, 0.2),
                  left=(0.34, -0.5, 1.40), hand_l=(-0.3, -1.0, 0.2), curl=(35.0, -16.0), robe=(-5.0, -10.0, -4.0), ring=(-22.0, 0.07, 1.0))
CLAW_HELD = replace(CLAW_UP, pelvis=(0.0, 0.15, 0.10), chest=(-10.0, 0.0, -27.0), head=(5.0, 0.0, 51.0), right=(-0.62, 0.2, 2.15), curl=(35.0, -22.0), ring=(-28.0, 0.09, 1.0))
CLAW_HIT = replace(REST, pelvis=(0.0, -0.3, -0.06), hips=(10.0, 0.0, 8.0), spine=(14.0, 0.0, 14.0), chest=(14.0, 0.0, 16.0), head=(-18.0, 0.0, -34.0),
                   right=(-0.16, -0.98, 1.28), elbow_r=(-1.0, 0.0, 0.3), hand_r=(0.35, -1.0, -0.2), back_r=(-0.8, -0.3, 0.6),
                   left=(0.62, 0.2, 1.30), elbow_l=(0.8, 0.6, 0.2), hand_l=(0.5, 0.8, -0.1), curl=(10.0, 38.0), robe=(20.0, 34.0, 6.0), ring=(16.0, -0.05, 1.0))
CLAW_PAST = replace(CLAW_HIT, hips=(10.0, 0.0, 18.0), chest=(14.0, 0.0, 28.0), head=(-18.0, 0.0, -52.0), right=(0.42, -0.78, 1.02), hand_r=(1.0, -0.3, -0.25), back_r=(0.1, -0.7, 0.7),
                    curl=(10.0, 56.0), robe=(12.0, 20.0, 16.0), ring=(34.0, -0.03, 1.0))

# Both hands throw something down.
CAST_UP = replace(REST, pelvis=(0.0, 0.05, 0.16), spine=(-8.0, 0.0, 0.0), chest=(-10.0, 0.0, 0.0), head=(-8.0, 0.0, 0.0),
                  left=(0.34, -0.12, 2.34), right=(-0.34, -0.12, 2.34), elbow_l=(1.0, 0.2, 0.0), elbow_r=(-1.0, 0.2, 0.0),
                  hand_l=(-0.2, -0.2, 1.0), hand_r=(0.2, -0.2, 1.0), back_l=(0.4, 1.0, 0.2), back_r=(-0.4, 1.0, 0.2), curl=(-14.0, -14.0), robe=(-2.0, -8.0, 0.0), ring=(20.0, 0.28, 1.0))
CAST_HELD = replace(CAST_UP, pelvis=(0.0, 0.08, 0.22), chest=(-13.0, 0.0, 0.0), left=(0.38, -0.02, 2.40), right=(-0.38, -0.02, 2.40), curl=(18.0, 18.0), ring=(34.0, 0.34, 1.0))
CAST_DOWN = replace(REST, pelvis=(0.0, -0.12, -0.14), hips=(6.0, 0.0, 0.0), spine=(18.0, 0.0, 0.0), chest=(18.0, 0.0, 0.0), head=(-20.0, 0.0, 0.0),
                    left=(0.32, -0.80, 0.92), right=(-0.32, -0.80, 0.92), elbow_l=(1.0, 0.3, 0.3), elbow_r=(-1.0, 0.3, 0.3),
                    hand_l=(0.1, -0.75, -0.7), hand_r=(-0.1, -0.75, -0.7), back_l=(0.2, -0.7, 0.7), back_r=(-0.2, -0.7, 0.7), curl=(-20.0, -20.0), robe=(8.0, 24.0, 0.0), ring=(40.0, -0.42, 1.0))

SWALLOW = replace(REST, pelvis=(0.0, 0.02, 0.53), hips=(-4.0, 0.0, 0.0), spine=(-12.0, 0.0, 0.0), chest=(-16.0, 0.0, 0.0), head=(-26.0, 0.0, 0.0),
                  left=(0.92, -0.10, 2.24), right=(-0.92, -0.10, 2.24), elbow_l=(0.4, 0.5, -1.0), elbow_r=(-0.4, 0.5, -1.0),
                  hand_l=(0.7, -0.35, 0.6), hand_r=(-0.7, -0.35, 0.6), back_l=(0.6, 0.6, -0.6), back_r=(-0.6, 0.6, -0.6), curl=(4.0, 4.0), robe=(-4.0, 9.0, 0.0), ring=(0.0, 0.14, 1.0))
TORN = replace(SWALLOW, pelvis=(0.0, 0.08, 0.66), hips=(-8.0, 0.0, 0.0), spine=(-20.0, 0.0, 0.0), chest=(-24.0, 0.0, 0.0), head=(-32.0, 0.0, 0.0),
               left=(0.86, 0.22, 2.36), right=(-0.86, 0.22, 2.36), curl=(-28.0, -28.0), robe=(-14.0, -30.0, 0.0), ring=(30.0, 0.3, 1.0))
DROPPING = replace(REST, pelvis=(0.0, 0.06, 0.02), spine=(4.0, 0.0, 4.0), chest=(6.0, 0.0, 6.0), head=(14.0, 0.0, 0.0),
                   left=(0.68, -0.30, 1.95), right=(-0.72, -0.24, 1.98), curl=(-10.0, -10.0), robe=(-6.0, 50.0, 0.0), ring=(48.0, -0.1, 1.0))
KNEES = replace(REST, pelvis=(0.0, 0.05, -0.56), hips=(6.0, 0.0, 0.0), spine=(9.0, 0.0, 2.0), chest=(11.0, 0.0, 3.0), head=(10.0, 0.0, 0.0),
                left=(0.44, -0.30, 0.44), right=(-0.48, -0.24, 0.42), elbow_l=(1.0, 0.4, 0.2), elbow_r=(-1.0, 0.4, 0.2),
                hand_l=(0.2, -1.0, -0.42), hand_r=(-0.2, -1.0, -0.42), back_l=(0.1, -0.3, 1.0), back_r=(-0.1, -0.3, 1.0), curl=(6.0, 6.0), robe=(-12.0, 88.0, 0.0), ring=(60.0, -0.45, 1.0))
STRUCK_DOWN = replace(KNEES, pelvis=(0.0, 0.02, -0.62), spine=(26.0, 0.0, 2.0), chest=(24.0, 0.0, 3.0), head=(28.0, 0.0, 0.0), ring=(58.0, -0.58, 1.0))
GATHERING = replace(KNEES, pelvis=(0.0, 0.02, -0.30), hips=(2.0, 0.0, 0.0), spine=(12.0, 0.0, 0.0), chest=(12.0, 0.0, 0.0), head=(6.0, 0.0, 0.0),
                    left=(0.52, -0.30, 0.95), right=(-0.52, -0.30, 0.95), robe=(-6.0, 52.0, 0.0), ring=(80.0, -0.2, 1.0))
TOWERING = replace(REST, pelvis=(0.0, 0.03, 0.15), spine=(-4.0, 0.0, 0.0), chest=(-6.0, 0.0, 0.0), head=(-6.0, 0.0, 0.0),
                   left=(0.66, -0.22, 1.40), right=(-0.66, -0.22, 1.40), curl=(0.0, 0.0), robe=(-2.0, -6.0, 0.0), ring=(110.0, 0.12, 1.0))
FOLDED = replace(REST, pelvis=(0.0, 0.02, -0.04), spine=(16.0, 0.0, 0.0), chest=(18.0, 0.0, 0.0), head=(18.0, 0.0, 0.0),
                 left=(0.10, -0.38, 1.44), right=(-0.10, -0.40, 1.36), hand_l=(-1.0, -0.3, 0.2), hand_r=(1.0, -0.3, 0.2), back_l=(-0.2, -1.0, 0.2), back_r=(0.2, -1.0, 0.2), curl=(48.0, 48.0),
                 robe=(0.0, 0.0, 0.0), ring=(-20.0, -0.1, 0.9))
ROAR = replace(REST, pelvis=(0.0, -0.10, 0.10), hips=(4.0, 0.0, 0.0), spine=(4.0, 0.0, 0.0), chest=(2.0, 0.0, 0.0), head=(-20.0, 0.0, 0.0),
               left=(0.90, -0.22, 1.80), right=(-0.90, -0.22, 1.80), elbow_l=(0.5, 0.6, -0.8), elbow_r=(-0.5, 0.6, -0.8), hand_l=(0.7, -0.6, 0.5), hand_r=(-0.7, -0.6, 0.5),
               back_l=(0.5, 0.7, 0.2), back_r=(-0.5, 0.7, 0.2), curl=(-18.0, -18.0), robe=(10.0, 26.0, 0.0), ring=(60.0, 0.2, 1.0))
SUNKEN = replace(KNEES, pelvis=(0.0, 0.05, -0.62), spine=(24.0, 0.0, 0.0), chest=(26.0, 0.0, 0.0), head=(30.0, 0.0, 0.0),
                 left=(0.14, -0.46, 0.66), right=(-0.14, -0.48, 0.60), hand_l=(-1.0, -0.2, -0.2), hand_r=(1.0, -0.2, -0.2), back_l=(-0.2, -1.0, 0.3), back_r=(0.2, -1.0, 0.3),
                 curl=(50.0, 50.0), ring=(-40.0, -0.52, 0.75))
STAGGER = replace(HURT, pelvis=(0.02, 0.18, 0.02), head=(26.0, 16.0, -10.0), left=(0.6, -0.4, 1.85), right=(-0.4, -0.38, 1.5), ring=(-24.0, 0.15, 1.0))
DEAD = replace(KNEES, pelvis=(0.0, 0.12, -0.78), hips=(26.0, 0.0, 0.0), spine=(34.0, 6.0, 0.0), chest=(24.0, 8.0, -4.0), head=(2.0, 20.0, 12.0),
               left=(0.56, -0.74, 0.10), right=(-0.46, -0.84, 0.10), hand_l=(0.3, -1.0, -0.05), hand_r=(-0.2, -1.0, -0.05), back_l=(0.0, 0.0, 1.0), back_r=(0.0, 0.0, 1.0),
               curl=(12.0, 12.0), robe=(4.0, 94.0, 0.0), ring=(-60.0, -0.85, 1.0))


def gather(s):
    """Starts slowly and arrives at full speed: a blow."""
    return s**1.8


def settle(s):
    return 1 - (1 - s) ** 1.8


class Moves(Biped):
    def show(self, pose, time=0.0):
        rig = self.rig
        rig.moved["pelvis"] = pose.pelvis
        rig.turn("pelvis", *pose.hips)
        for bone in ("spine", "chest", "head"):
            rig.turn(bone, *getattr(pose, bone))
        upper, lower, sway = pose.robe
        for bone, degrees, share in (("robe1", upper, 1), ("robe2", lower, 2)):
            a = math.radians(degrees)
            rig.aim(bone, (math.sin(math.radians(sway * share)), math.sin(a), -math.cos(a)))
        # On his knees the cloth that lies behind him falls together.
        rig.sized["robe2"] = 1 - 0.4 * ease((lower - 50) / 40)
        rig.aim("beard", (math.sin(math.radians(sway)), -0.12 + 0.6 * math.sin(math.radians(upper)), -1.0))
        for s, wrist, elbow, hand, back, curl in (
            ("L", pose.left, pose.elbow_l, pose.hand_l, pose.back_l, pose.curl[0]), ("R", pose.right, pose.elbow_r, pose.hand_r, pose.back_r, pose.curl[1]),
        ):
            self.reach(s, wrist, elbow)
            hand, back = Vector(hand).normalized(), Vector(back)
            back = (back - hand * back.dot(hand)).normalized()
            rig.aim(f"hand.{s}", hand, back)
            c = math.radians(curl)
            rig.aim(f"fingers.{s}", hand * math.cos(c) - back * math.sin(c), hand * math.sin(c) + back * math.cos(c))
            rig.aim(f"sleeve.{s}", (math.sin(math.radians(sway)), 0.18 + math.sin(math.radians(upper)), -1.0))
        turn, height, size = pose.ring
        x, y, z = pose.pelvis
        rig.moved["orbit"] = (x, y, max(z, -0.7) + height)
        rig.turn("orbit", z=turn)
        for i in range(3):
            for name, late in (("tome", 0.0), ("page", 1.0)):
                bone = f"{name}{i + 1}"
                rig.sized[bone] = size
                rig.moved[bone] = (0, 0, 0.05 * math.sin(time + late * 2.1))
                rig.turn(bone, x=8 * math.sin(time + late), y=10 * math.sin(time + 1.2 + late))

    def play(self, keys, frames, shiver=(0, 0)):
        """keys: (frame, pose, how it gets there). Between the two frames of shiver he trembles."""

        def pose(p):
            t = p * frames
            for (t0, a, _), (t1, b, how) in zip(keys, keys[1:]):
                if t <= t1:
                    share = how((t - t0) / (t1 - t0))
                    now = Pose(*(tuple(mix(x, y, share) for x, y in zip(getattr(a, f.name), getattr(b, f.name))) for f in fields(Pose)))
                    break
            else:
                now = keys[-1][1]
            if shiver[0] < t < shiver[1]:
                shake = math.sin(t * 2.3)
                now = replace(now, chest=(now.chest[0], now.chest[1] + 1.6 * shake, now.chest[2]), head=(now.head[0], now.head[1] - 2.5 * shake, now.head[2]))
            self.show(now)

        return pose

    def idle(self, p):
        a = 2 * PI * p
        breath, late = math.sin(a), math.sin(a - 0.9)
        self.show(replace(REST, pelvis=(0.0, 0.0, 0.03 + 0.022 * breath), chest=(6.0 + 2 * breath, 0.0, 0.0), head=(2.0 + late, 5.0 * math.sin(a), 7.0 * late),
                          left=(0.38, -0.36, 1.26 + 0.03 * late), right=(-0.38, -0.36, 1.26 + 0.03 * math.sin(a - 1.4)), curl=(28.0 + 12 * late, 28.0 + 12 * math.sin(a - 1.6)),
                          robe=(1.0 + breath, 5.0 + 5 * late, 2.0 * breath), ring=(120.0 * p, 0.03 * breath, 1.0)), a)

    def run(self, p):
        """He glides bent forward, with everything he wears streaming behind."""
        a = 2 * PI * p
        wave, late = math.sin(a), math.sin(a - 0.9)
        self.show(replace(REST, pelvis=(0.0, 0.0, 0.06 + 0.02 * wave), hips=(10.0, 2.5 * wave, 0.0), spine=(12.0, 0.0, 0.0), chest=(8.0, 0.0, 4.0 * wave), head=(-22.0, 0.0, -4.0 * wave),
                          left=(0.56, 0.10 + 0.03 * late, 1.22), right=(-0.56, 0.10 - 0.03 * late, 1.22), elbow_l=(1.0, 0.7, 0.1), elbow_r=(-1.0, 0.7, 0.1),
                          hand_l=(0.35, 0.25, -1.0), hand_r=(-0.35, 0.25, -1.0), back_l=(0.7, -0.8, 0.2), back_r=(-0.7, -0.8, 0.2), curl=(16.0, 16.0),
                          robe=(24.0 + 3 * wave, 46.0 + 8 * late, 4.0 * late), ring=(120.0 * p, 0.03 * late, 1.0)), a)

    def swallow(self, p):
        """He hangs in the air and drinks: the ring turns three times as fast."""
        a = 2 * PI * p
        gulp = math.sin(2 * a)
        self.show(replace(SWALLOW, pelvis=(0.0, 0.02, 0.53 + 0.035 * math.sin(a)), chest=(-16.0 - 2.5 * gulp, 0.0, 0.0), head=(-26.0 - 3 * gulp, 3 * math.sin(a), 0.0),
                          left=(0.92 + 0.02 * gulp, -0.10, 2.24 + 0.04 * math.sin(a)), right=(-0.92 - 0.02 * gulp, -0.10, 2.24 + 0.04 * math.sin(a)), curl=(4.0 + 10 * gulp, 4.0 - 10 * gulp),
                          robe=(-4.0 + 3 * math.sin(a), 9.0 + 9 * math.sin(a - 1.0), 5.0 * math.sin(a - 0.5)), ring=(360.0 * p, 0.14 + 0.05 * math.sin(a), 1.0)), a)

    def stunned(self, p):
        a = 2 * PI * p
        breath = math.sin(a)
        self.show(replace(KNEES, spine=(9.0 + 2.5 * breath, 0.0, 2.0), chest=(11.0 + 3 * breath, 0.0, 3.0), head=(10.0 + 3 * math.sin(a - 0.8), 7.0 * math.sin(a), 0.0), ring=(60.0 + 120.0 * p, -0.45 + 0.03 * breath, 1.0)), a)


CLIPS = {
    "attack": (CLAW_LENGTH, [(0, REST, ease), (16, CLAW_UP, ease), (30, CLAW_HELD, ease), (CLAW, CLAW_HIT, gather), (42, CLAW_PAST, settle), (50, CLAW_PAST, ease), (CLAW_LENGTH, REST, ease)], (17, 30)),
    "cast": (THROW_LENGTH, [(0, REST, ease), (18, CAST_UP, ease), (36, CAST_HELD, ease), (THROW, CAST_DOWN, gather), (56, CAST_DOWN, ease), (THROW_LENGTH, REST, ease)], (20, 36)),
    "burst": (48, [(0, SWALLOW, ease), (6, TORN, settle), (18, TORN, ease), (28, DROPPING, gather), (33, STRUCK_DOWN, settle), (48, KNEES, ease)], (4, 20)),
    "rise": (60, [(0, KNEES, ease), (8, STRUCK_DOWN, ease), (26, GATHERING, ease), (42, TOWERING, settle), (60, replace(REST, ring=(120.0, 0.0, 1.0)), ease)], (0, 0)),
    "roar": (60, [(0, REST, ease), (16, FOLDED, ease), (21, FOLDED, ease), (29, ROAR, gather), (46, replace(ROAR, ring=(95.0, 0.2, 1.0)), ease), (60, replace(REST, ring=(120.0, 0.0, 1.0)), ease)], (28, 48)),
    "kneel": (36, [(0, REST, ease), (12, FOLDED, ease), (28, SUNKEN, ease), (36, SUNKEN, ease)], (0, 0)),
    "death": (84, [(0, REST, ease), (9, STAGGER, settle), (24, STAGGER, ease), (38, STRUCK_DOWN, gather), (50, KNEES, ease), (66, DEAD, gather), (84, DEAD, ease)], (9, 26)),
    "hurt": (16, [(0, REST, ease), (4, HURT, settle), (16, REST, ease)], (0, 0)),
}


start()
rig = skeleton(BUILD, EXTRAS)
for part in (robe, torso, clasp, arms, head, mitre, ring_of_books):
    part()
moves = Moves(rig, BUILD)
rig.clip("idle", 150, moves.idle, loops=True, every=3)
rig.clip("run", 48, moves.run, loops=True, every=2)
rig.clip("swallow", 120, moves.swallow, loops=True, every=2)
rig.clip("stunned", 120, moves.stunned, loops=True, every=3)
for name, (frames, keys, shiver) in CLIPS.items():
    rig.clip(name, frames, moves.play(keys, frames, shiver))
finish("shadow_sage", rig)
