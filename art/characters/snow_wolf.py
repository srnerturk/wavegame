"""A wolf of the ramparts: high shoulders, a mane that has frozen into spikes, and a long leap."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from acting import *  # noqa: E402,F403

RUN_FRAMES = 24
# The rules crouch for 27 frames and fly for 18.
CROUCH, LEAP, LENGTH = 27, 18, 72
SIDES = {"L": 1, "R": -1}


def skeleton():
    bones = {
        "root": (None, (0, 0, 0), (0, 0, 0.2)),
        "pelvis": ("root", (0, 0.36, 0.52), (0, 0.12, 0.55)),
        "chest": ("pelvis", (0, 0.06, 0.55), (0, -0.24, 0.58)),
        "head": ("chest", (0, -0.34, 0.68), (0, -0.62, 0.68)),
        "jaw": ("head", (0, -0.42, 0.62), (0, -0.66, 0.57)),
        "tail1": ("pelvis", (0, 0.44, 0.54), (0, 0.64, 0.46)),
        "tail2": ("tail1", (0, 0.64, 0.46), (0, 0.86, 0.40)),
    }
    for s, k in SIDES.items():
        bones |= {
            f"arm.{s}": ("chest", (0.13 * k, -0.22, 0.52), (0.145 * k, -0.18, 0.28)),
            f"foot.{s}": (f"arm.{s}", (0.145 * k, -0.18, 0.28), (0.145 * k, -0.22, 0.05)),
            f"toe.{s}": (f"foot.{s}", (0.145 * k, -0.24, 0.045), (0.145 * k, -0.34, 0.03)),
            f"thigh.{s}": ("pelvis", (0.12 * k, 0.34, 0.48), (0.145 * k, 0.28, 0.28)),
            f"hind.{s}": (f"thigh.{s}", (0.145 * k, 0.28, 0.28), (0.145 * k, 0.38, 0.05)),
        }
    return Rig(bones)


def spike(colour, at, radius, tall, way):
    lathe(colour, [(radius, 0), (radius * 0.72, tall * 0.45), (0.0005, tall)], at, Vector(way).to_track_quat("Z", "Y").to_euler(), n=5, sharp=5)


def body():
    on("pelvis")
    ball("wolf", (0, 0.3, 0.52), (0.14, 0.2, 0.155), n=10)
    waist = tube("wolf", (0, 0.32, 0.53), (0, -0.16, 0.555), 0.135, 0.185, 10)
    weigh(waist, lambda place: {"chest": 1.0} if place.y < 0 else {"pelvis": 1.0})
    ball("snow", (0, 0.12, 0.45), (0.1, 0.26, 0.085), n=8)
    on("chest")
    ball("wolf", (0, -0.13, 0.55), (0.19, 0.25, 0.215), n=12)
    ball("snow", (0, -0.24, 0.47), (0.14, 0.17, 0.15), n=9)
    tube("wolf", (0, -0.22, 0.62), (0, -0.4, 0.71), 0.155, 0.115, 9)
    # Tufts of fur lie along the back, darker than the coat.
    for i in range(6):
        on("chest" if i < 3 else "pelvis")
        y = -0.18 + 0.115 * i
        spike("wolf_dark", (0, y, 0.715 - 0.012 * i - 0.02 * (i > 2)), 0.075 - 0.006 * i, 0.17, (0, 1, 0.42))
    on("chest")
    for k in (-1, 1):
        for y, z, tall in ((-0.27, 0.66, 0.2), (-0.15, 0.66, 0.2), (-0.32, 0.54, 0.16)):
            spike("wolf_dark" if z > 0.6 else "snow", (0.12 * k, y, z), 0.06, tall, (0.75 * k, 0.9, 0.1 if z > 0.6 else -0.5))
    # The mane has frozen: this is what tells it from any other beast.
    for x, y, tall, r in ((0, -0.28, 0.27, 0.05), (-0.08, -0.2, 0.23, 0.045), (0.08, -0.2, 0.23, 0.045), (0, -0.12, 0.25, 0.048), (-0.07, -0.02, 0.17, 0.038), (0.07, -0.02, 0.17, 0.038)):
        spike("ice" if x == 0 else "ice_pale", (x, y, 0.72 - 0.6 * abs(x)), r, tall, (x * 5, 0.75, 1))


def head():
    on("head")
    ball("wolf", (0, -0.44, 0.71), (0.125, 0.135, 0.115), n=10)
    lathe("wolf", [(0.082, 0), (0.066, 0.1), (0.044, 0.19)], (0, -0.5, 0.69), (PI / 2 + 0.1, 0, 0), n=8)
    lathe("wolf_dark", [(0.05, 0), (0.03, 0.17)], (0, -0.49, 0.745), (PI / 2 + 0.24, 0, 0), n=6)
    ball("black", (0, -0.695, 0.68), (0.03, 0.024, 0.024), n=6)
    for k in (-1, 1):
        ball("snow", (k * 0.075, -0.46, 0.665), (0.06, 0.1, 0.055), n=7)
        lathe("wolf_dark", [(0.052, -0.03), (0.046, 0.05), (0.0005, 0.17)], (k * 0.075, -0.385, 0.785), (-0.3, k * 0.25, 0), scale=(1, 0.55, 1), n=6)
        ball("eye_frost", (k * 0.066, -0.545, 0.742), (0.022, 0.02, 0.016), n=6)
        box("wolf_dark", (k * 0.068, -0.535, 0.77), (0.07, 0.06, 0.022), (0, -k * 0.35, 0), 0.006)
        lathe("bone", [(0.014, 0), (0.0005, 0.07)], (k * 0.032, -0.655, 0.652), (PI + 0.1, 0, 0), n=4)
        spike("ice_pale", (k * 0.1, -0.42, 0.65), 0.03, 0.14, (k, 0.9, -0.3))
    on("jaw")
    lathe("wolf_dark", [(0.052, 0), (0.028, 0.19)], (0, -0.45, 0.615), (PI / 2 - 0.02, 0, 0), n=6)
    for k in (-1, 1):
        lathe("bone", [(0.011, 0), (0.0005, 0.05)], (k * 0.022, -0.61, 0.625), (0.1, 0, 0), n=4)


def legs():
    for s, k in SIDES.items():
        on(f"arm.{s}")
        ball("wolf", (0.135 * k, -0.2, 0.48), (0.075, 0.105, 0.135), n=8)
        tube("wolf", (0.14 * k, -0.2, 0.42), (0.145 * k, -0.18, 0.27), 0.062, 0.044, 7)
        on(f"foot.{s}")
        tube("snow", (0.145 * k, -0.18, 0.28), (0.145 * k, -0.22, 0.05), 0.044, 0.034, 7)
        on(f"toe.{s}")
        ball("snow", (0.145 * k, -0.265, 0.035), (0.05, 0.075, 0.035), n=7)
        on(f"thigh.{s}")
        ball("wolf", (0.115 * k, 0.32, 0.42), (0.07, 0.115, 0.165), n=8)
        on(f"hind.{s}")
        tube("wolf", (0.145 * k, 0.28, 0.29), (0.145 * k, 0.39, 0.16), 0.052, 0.036, 7)
        tube("snow", (0.145 * k, 0.39, 0.16), (0.145 * k, 0.36, 0.05), 0.036, 0.032, 6)
        ball("snow", (0.145 * k, 0.32, 0.033), (0.046, 0.08, 0.033), n=7)
    on("tail1")
    tube("wolf", (0, 0.44, 0.55), (0, 0.66, 0.46), 0.055, 0.075, 7)
    on("tail2")
    lathe("snow", [(0.074, 0), (0.07, 0.1), (0.0005, 0.27)], (0, 0.65, 0.462), Vector((0, 1, -0.3)).to_track_quat("Z", "Y").to_euler(), n=7)


TAIL = Dangling(("tail1", "tail2"), bounces=2.2, calm=0.30, heavy=0.25, airy=0.30, highest=165)
SPEED = 6.5
# Of a gallop, the share each paw is on the floor, and where it comes down, seen from its own place.
STANCE, TOUCHES = 1 / 6, -0.20
LEAVES = TOUCHES + SPEED * STANCE * RUN_FRAMES / FPS
# joint, elbow or knee, wrist or heel, where the middle joint points, what carries it.
LEGS = {
    "arm": ((0.13, -0.22, 0.52), (0.145, -0.18, 0.28), (0.145, -0.22, 0.05), Vector((0, 1, 0)), "chest", "foot"),
    "thigh": ((0.12, 0.34, 0.48), (0.145, 0.28, 0.28), (0.145, 0.38, 0.05), Vector((0, -1, 0.2)), "pelvis", "hind"),
}
STILL = {
    "pelvis": (0.0, 0.0, 0.0), "loin": (0.0, 0.0, 0.0), "chest": (0.0, 0.0, 0.0), "head": (0.0, 0.0, 0.0), "jaw": (0.0,), "tail": (4.0, 0.0),
    # Each paw is (ahead of its place, above the floor); behind is negative.
    "arm.L": (0.0, 0.0), "arm.R": (0.0, 0.0), "thigh.L": (0.0, 0.0), "thigh.R": (0.0, 0.0),
}


def paw(rig, part, s, ahead, height, narrow=0.0):
    """Puts a paw on a place of the floor, whatever the body above it does."""
    k = SIDES[s]
    joint, middle, end, bend, parent, lower = LEGS[part]
    first = (Vector(middle) - Vector(joint)).length
    second = (Vector(end) - Vector(middle)).length
    here = rig.place(parent, side(joint, k))
    way = Vector((k * (end[0] - narrow), end[1] - ahead, end[2] + height)) - here
    long = min(way.length, (first + second) * 0.998)
    missing = way.length - long
    way.normalize()
    out = (bend - way * way.dot(bend)).normalized()
    along = max(-first, min(first, (first**2 + long**2 - second**2) / (2 * long)))
    elbow = way * along + out * math.sqrt(max(0.0, first**2 - along**2))
    rig.aim(f"{part}.{s}", elbow)
    rig.aim(f"{lower}.{s}", way * long - elbow)
    if part == "arm":
        # A lifted paw hangs from its wrist.
        rig.aim(f"toe.{s}", (0, -1, -0.15 - 9 * min(0.2, height)))
    return missing


def stand(rig, body, narrow=0.0):
    rig.moved["pelvis"] = body["pelvis"]
    for bone, name in (("pelvis", "loin"), ("chest", "chest"), ("head", "head")):
        rig.turn(bone, *body[name])
    rig.turn("jaw", x=body["jaw"][0])
    rig.turn("tail1", x=body["tail"][0], z=body["tail"][1])
    rig.turn("tail2", x=body["tail"][0] * 0.5, z=body["tail"][1] * 1.3)
    for name in ("arm.L", "arm.R", "thigh.L", "thigh.R"):
        part, s = name.split(".")
        paw(rig, part, s, *body[name], narrow)


def idle(rig, p):
    """It pants, sniffs along the floor for whoever smells warm, and its tail never rests."""
    pant, lean = wave(p, 0, 6), wave(p)
    sniff = glance(p, 0.36, 0.62, 0.09)
    prick = glance(p, 0.72, 0.84, 0.03)
    stand(rig, STILL | {
        "pelvis": (0.022 * lean, 0, -0.012 + 0.004 * pant - 0.014 * sniff),
        "loin": (2.5 * sniff, 2.5 * lean, 3 * lean),
        "chest": (1.2 * pant + 6 * sniff - 3 * prick, 2 * lean, -4 * lean),
        "head": (8 + 1.5 * wave(p, 0.1, 6) + 13 * sniff - 12 * prick, 5 * wave(p, 0.1), 16 * wave(p, 0.12) + 8 * math.sin(2 * PI * 5 * p) * sniff),
        "jaw": (9 + 6 * pant - 9 * max(sniff, prick),),
        "tail": (4 + 9 * prick - 5 * sniff, 15 * wave(p, 0, 2)),
        "arm.R": (0.0, 0.05 * prick),
    })


def stride(q):
    """One paw through its round: (how far ahead, how high). On the floor it goes back exactly as fast as the wolf goes on."""
    q %= 1
    if q <= STANCE:
        return -mix(TOUCHES, LEAVES, q / STANCE), 0.0
    back, up = flow([(STANCE, (LEAVES, 0.0)), (0.30, (LEAVES + 0.12, 0.10)), (0.55, (0.02, 0.21)), (0.80, (TOUCHES - 0.15, 0.17)), (0.93, (TOUCHES - 0.10, 0.05)), (1.0, (TOUCHES, 0.0))], q)
    return -back, up


def run(rig, p):
    """A gallop: hind paws, a long flight, front paws, and a short one with everything gathered under the belly."""
    gather = math.cos(2 * PI * (p - 0.86))
    pitch = math.sin(2 * PI * (p - 0.30))
    height = math.cos(4 * PI * (p - 0.37))
    sway = math.sin(2 * PI * p)
    rig.moved["pelvis"] = (0.012 * sway, 0.03 * gather, -0.03 + 0.045 * height)
    rig.turn("pelvis", x=7 * pitch - 10 * gather, y=3 * sway)
    rig.turn("chest", x=19 * gather - 1 * pitch, y=-3 * sway, z=4 * sway)
    # The head stays on its prey.
    rig.turn("head", x=11 - 8 * gather - 6 * math.sin(2 * PI * (p - 0.36)), z=-4 * sway)
    rig.turn("jaw", x=13 + 7 * math.sin(2 * PI * (p - 0.15)))
    rig.turn("tail1", x=-10 - 9 * gather, z=5 * sway)
    rig.turn("tail2", x=-6)
    # Each pair comes down one paw after the other.
    for part, s, at in (("thigh", "R", 0.02), ("thigh", "L", 0.09), ("arm", "L", 0.44), ("arm", "R", 0.52)):
        q = (p - at) % 1
        missing = paw(rig, part, s, *stride(q), 0.035)
        if q < STANCE and missing > 0.02:
            print(f"MODEL snow_wolf: {part}.{s} lacks {missing:.3f} m")


ATTACK = [
    (0, STILL | {"loin": (3, 0, 0), "head": (12, 0, 0), "jaw": (12,)}),
    (6, STILL | {"pelvis": (0, 0.03, -0.07), "chest": (4, 0, 0), "head": (2, 0, 0), "jaw": (20,), "arm.L": (0.08, 0.05), "tail": (16, 0)}),
    # Low in front, the hips high behind it: ready to spring.
    (14, STILL | {"pelvis": (0, 0.15, -0.13), "loin": (7, 0, 0), "chest": (6, 0, 0), "head": (-14, 0, 0), "jaw": (24,), "arm.L": (0.09, 0), "arm.R": (0.03, 0), "tail": (26, 0)}),
    (24, STILL | {"pelvis": (0, 0.20, -0.20), "loin": (8, 0, 0), "chest": (9, 0, 0), "head": (-17, 0, 0), "jaw": (30,), "arm.L": (0.09, 0), "arm.R": (0.03, 0), "tail": (30, 0)}),
    (28, STILL | {"pelvis": (0, -0.10, 0.02), "loin": (-16, 0, 0), "chest": (-10, 0, 0), "head": (12, 0, 0), "jaw": (38,), "arm.L": (0.44, 0.40), "arm.R": (0.38, 0.32), "thigh.L": (-0.24, 0.02), "thigh.R": (-0.20, 0.02), "tail": (-8, 0)}),
    # Stretched out in the air, all teeth.
    (33, STILL | {"pelvis": (0, -0.12, 0.06), "loin": (-8, 0, 0), "chest": (-12, 0, 0), "head": (15, 0, 0), "jaw": (46,), "arm.L": (0.64, 0.50), "arm.R": (0.60, 0.42), "thigh.L": (-0.42, 0.22), "thigh.R": (-0.36, 0.17), "tail": (-14, 0)}),
    (39, STILL | {"pelvis": (0, -0.08, 0.05), "loin": (4, 0, 0), "chest": (2, 0, 0), "head": (4, 0, 0), "jaw": (30,), "arm.L": (0.46, 0.20), "arm.R": (0.40, 0.14), "thigh.L": (-0.12, 0.26), "thigh.R": (-0.06, 0.22), "tail": (4, 0)}),
    (45, STILL | {"pelvis": (0, -0.05, -0.01), "loin": (14, 0, 0), "chest": (4, 0, 0), "head": (-12, 0, 0), "jaw": (2,), "arm.L": (0.24, 0), "arm.R": (0.17, 0), "thigh.L": (0.12, 0.12), "thigh.R": (0.16, 0.08), "tail": (34, 0)}),
    # Skids, head down, and shakes what it has bitten.
    (50, STILL | {"pelvis": (0, 0.04, -0.13), "loin": (6, 0, 10), "chest": (8, 0, 8), "head": (-16, 0, 22), "jaw": (0,), "arm.L": (0.22, 0), "arm.R": (0.14, 0), "thigh.L": (0.10, 0), "thigh.R": (0.13, 0), "tail": (16, 0)}),
    (56, STILL | {"pelvis": (0, 0.03, -0.10), "loin": (4, 0, -6), "chest": (6, 0, -8), "head": (-10, 0, -22), "jaw": (6,), "arm.L": (0.16, 0), "arm.R": (0.10, 0), "thigh.L": (0.05, 0), "thigh.R": (0.08, 0), "tail": (2, 0)}),
    (63, STILL | {"pelvis": (0, 0.01, -0.05), "loin": (2, 0, 2), "chest": (2, 0, 3), "head": (4, 0, 9), "jaw": (12,), "arm.L": (0.05, 0.03), "arm.R": (0.03, 0), "tail": (6, 0)}),
    (LENGTH, STILL),
]


def attack(rig, p):
    t = p * LENGTH
    leads = {"loin": 1.0, "chest": 0.0, "head": -0.6, "jaw": -0.6, "tail": -1.0}
    body = {name: flow([(frame, moment[name]) for frame, moment in ATTACK], t + leads.get(name, 0.4)) for name in STILL}
    # Before it springs, its hips find their place.
    ready = ease((t - 9) / 4) * (1 - ease((t - 23) / 3))
    wiggle = math.sin((t - 9) * 2 * PI / 7.5) * ready
    x, y, z = body["pelvis"]
    body["pelvis"] = (x + 0.035 * wiggle, y, z)
    body["loin"] = (body["loin"][0], 5 * wiggle, 7 * wiggle)
    body["chest"] = (body["chest"][0], -3 * wiggle, body["chest"][2] - 8 * wiggle)
    stand(rig, body)


def hurt(rig, p):
    """In the game its legs go on running, and only its root tells of the blow: that throws the whole wolf round."""
    t = p * HURT
    hit, after = flow([(0, (0.55, 0.2)), (3, (1.0, 0.9)), (6, (0.85, 1.0)), (13, (-0.22, -0.1)), (HURT, (0.0, 0.0))], t)
    rig.moved["root"] = (0, 0.07 * hit, 0.035 * max(0.0, hit))
    rig.turn("root", x=-11 * hit, y=7 * hit, z=17 * hit)
    rig.turn("chest", x=-9 * after, z=13 * after)
    rig.turn("head", x=-12 * after, y=-10 * after, z=24 * after)
    rig.turn("jaw", x=26 * max(0.0, after))
    rig.turn("tail1", x=-26 * hit, z=-20 * after)


HURT = 20

start()
rig = skeleton()
for part in (body, head, legs):
    part()


def flying(t):
    return (0, 4.0 / (LEAP / FPS) * 0.6, 0) if CROUCH <= t < CROUCH + LEAP else (0, 0, 0)


for name, frames, pose, loops, every, wind in (
    ("idle", 200, idle, True, 2, (0, 0, 0)), ("run", RUN_FRAMES, run, True, 1, (0, SPEED, 0)), ("attack", LENGTH, attack, False, 1, flying), ("hurt", HURT, hurt, False, 1, (0, 0, 0)),
):
    swung = dangle(rig, [TAIL], lambda p, pose=pose: pose(rig, p), frames, loops, wind)
    rig.clip(name, frames, swung, loops, every)
finish("snow_wolf", rig)
