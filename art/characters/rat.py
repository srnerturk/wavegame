"""A dungeon rat. Low, quick, and never alone."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from acting import *  # noqa: E402,F403

# Short legs have to be quick to keep up with it.
RUN_FRAMES = 12
WINDUP, LENGTH = 18, 40
SIDES = {"L": 1, "R": -1}


def skeleton():
    bones = {
        "root": (None, (0, 0, 0), (0, 0, 0.15)),
        "pelvis": ("root", (0, 0.2, 0.25), (0, 0.05, 0.27)),
        "chest": ("pelvis", (0, 0.02, 0.27), (0, -0.16, 0.27)),
        "head": ("chest", (0, -0.2, 0.3), (0, -0.4, 0.29)),
        "tail1": ("pelvis", (0, 0.32, 0.24), (0, 0.48, 0.24)),
        "tail2": ("tail1", (0, 0.48, 0.24), (0, 0.64, 0.24)),
        "tail3": ("tail2", (0, 0.64, 0.24), (0, 0.8, 0.24)),
    }
    for s, k in SIDES.items():
        bones |= {
            f"foot.{s}": ("chest", (0.11 * k, -0.12, 0.2), (0.12 * k, -0.15, 0.03)),
            f"toe.{s}": (f"foot.{s}", (0.12 * k, -0.17, 0.03), (0.12 * k, -0.24, 0.02)),
            f"hind.{s}": ("pelvis", (0.13 * k, 0.2, 0.22), (0.15 * k, 0.18, 0.03)),
        }
    return Rig(bones)


def shape():
    on("pelvis")
    ball("fur", (0, 0.17, 0.28), (0.185, 0.21, 0.185), n=10)
    on("chest")
    ball("fur", (0, -0.08, 0.28), (0.15, 0.2, 0.15), n=10)
    for i in range(4):
        on("chest" if i < 2 else "pelvis")
        y = -0.14 + 0.13 * i
        lathe("fur_pale", [(0.045, 0), (0.0005, 0.13)], (0, y, 0.4 + 0.035 * math.sin(i)), (-0.7, 0, 0), n=4)
    on("head")
    ball("fur", (0, -0.27, 0.31), (0.115, 0.14, 0.11), n=8)
    lathe("fur_pale", [(0.085, 0), (0.05, 0.11), (0.022, 0.18)], (0, -0.34, 0.295), (PI / 2 + 0.12, 0, 0), n=7)
    ball("skin_pink", (0, -0.53, 0.277), 0.024, n=6)
    for k in (-1, 1):
        lathe("skin_pink", [(0.0005, 0), (0.07, 0.012), (0.06, 0.03)], (k * 0.09, -0.21, 0.42), (PI / 2 - 0.2, 0, k * 0.5), n=8)
        ball("eye_yellow", (k * 0.066, -0.365, 0.348), 0.026, n=6)
        lathe("bone", [(0.013, 0), (0.0005, 0.06)], (k * 0.014, -0.49, 0.265), (PI + 0.2, 0, 0), n=4)
    for s, k in SIDES.items():
        on(f"foot.{s}")
        tube("fur", (0.11 * k, -0.12, 0.2), (0.12 * k, -0.15, 0.045), 0.05, 0.028, 6)
        on(f"toe.{s}")
        ball("skin_pink", (0.12 * k, -0.19, 0.025), (0.035, 0.06, 0.024), n=6)
        on(f"hind.{s}")
        ball("fur", (0.14 * k, 0.18, 0.2), (0.075, 0.12, 0.11), n=7)
        ball("skin_pink", (0.15 * k, 0.12, 0.025), (0.038, 0.085, 0.024), n=6)
    for i in range(3):
        on(f"tail{i + 1}")
        tube("skin_pink", (0, 0.32 + 0.16 * i, 0.24), (0, 0.48 + 0.16 * i, 0.24), 0.034 - 0.009 * i, 0.025 - 0.009 * i, 5)


TAIL = Dangling(("tail1", "tail2", "tail3"), bounces=2.6, calm=0.22, heavy=0.2, airy=0.25, highest=165)
SPEED = 5.5
FORE, HIND = 0.175, 0.19  # From the joints to the floor.
STANCE = 0.18


def tail(rig, lift, sway):
    for i in range(3):
        rig.turn(f"tail{i + 1}", x=lift * (1 - 0.6 * i), z=sway * (1 + i * 0.6))


def idle(rig, p):
    """Sniffs in quick little bursts, sits up to listen, and never quite dares to stand still."""
    breath, lean = wave(p, 0, 5), wave(p)
    sniff = glance(p, 0.08, 0.40, 0.05)
    listen = glance(p, 0.55, 0.78, 0.04)
    twitch = math.sin(2 * PI * 22 * p) * sniff
    rig.moved["pelvis"] = (0.012 * lean, 0.03 * listen, 0.004 * breath - 0.012 * listen)
    rig.turn("pelvis", x=-15 * listen, z=6 * lean)
    rig.turn("chest", x=2 * breath + 5 * sniff - 13 * listen, z=-7 * lean)
    rig.turn("head", x=5 * sniff + 3.5 * twitch + 22 * listen, y=9 * listen, z=20 * wave(p, 0.1) + 14 * math.sin(2 * PI * 3 * p) * listen)
    for s, k in SIDES.items():
        rig.turn(f"foot.{s}", x=-3 * sniff + (30 - 14 * k) * listen)
        rig.moved[f"foot.{s}"] = (0, 0, 0.0)
        rig.turn(f"hind.{s}", x=15 * listen)
    tail(rig, -8 + 14 * listen, 20 * wave(p, 0, 2))


def leg(q, long):
    """One paw through its round: how far it is swung back, in degrees, and how far it is drawn up."""
    q %= 1
    half = SPEED * STANCE * RUN_FRAMES / FPS / 2
    reach = math.degrees(math.asin(min(0.95, half / long)))
    if q <= STANCE:
        return math.degrees(math.asin(max(-0.95, min(0.95, mix(-half, half, q / STANCE) / long)))), 0.0
    return flow([(STANCE, (reach, 0.0)), (0.32, (reach + 14, 0.035)), (0.62, (-8.0, 0.06)), (0.88, (-reach - 16, 0.03)), (1.0, (-reach, 0.0))], q)


def run(rig, p):
    """A gallop too quick to follow: the back folds and stretches, and the whole rat hops with it."""
    gather, pitch = math.cos(2 * PI * (p - 0.86)), math.sin(2 * PI * (p - 0.30))
    height, sway = math.cos(4 * PI * (p - 0.36)), math.sin(2 * PI * p)
    rig.moved["pelvis"] = (0.014 * sway, 0.02 * gather, 0.018 + 0.026 * height)
    rig.turn("pelvis", x=8 * pitch - 13 * gather, y=5 * sway, z=6 * sway)
    rig.turn("chest", x=25 * gather - 3 * pitch, y=-3 * sway, z=-9 * sway)
    rig.turn("head", x=-9 * gather - 5 * math.sin(2 * PI * (p - 0.36)), z=5 * sway)
    for part, s, at, long in (("hind", "R", 0.02, HIND), ("hind", "L", 0.10, HIND), ("foot", "L", 0.44, FORE), ("foot", "R", 0.54, FORE)):
        back, up = leg(p - at, long)
        # The legs answer to the floor and not to the back that folds above them.
        rig.turned[f"{part}.{s}"] = rig.whole(rig.parents[f"{part}.{s}"]).inverted() @ Quaternion((1, 0, 0), math.radians(back))
        rig.moved[f"{part}.{s}"] = (0, 0, up)
        if part == "foot":
            rig.turn(f"toe.{s}", x=-back * 0.6 + 400 * up)
    tail(rig, -8 - 10 * gather, 12 * math.sin(2 * PI * (p - 0.2)))


# pelvis: aside, back, up. Then the turns of loin, chest and head, how far back the paws are, and the tail.
BITE = [
    (0, ((0.0, 0.0, 0.01), (0, 0, 0), (3, 0, 0), (-3, 0, 0), (0.0, 0.0), (-10.0, 0.0))),
    (4, ((0.0, -0.05, -0.02), (3, 0, 0), (7, 0, 0), (-4, 0, 0), (14.0, 12.0), (-18.0, 10.0))),
    # Flat on the floor in front, the rump high, the teeth already showing.
    (11, ((0.0, 0.13, -0.035), (17, 0, 0), (4, 0, 0), (-36, 0, 0), (-42.0, -26.0), (-46.0, -12.0))),
    (15, ((0.0, 0.17, -0.045), (20, 0, 0), (3, 0, 0), (-42, 0, 0), (-50.0, -34.0), (-54.0, 0.0))),
    (WINDUP, ((0.0, -0.31, 0.10), (-22, 0, 0), (-12, 0, 0), (26, 0, 0), (-62.0, 52.0), (8.0, 0.0))),
    (21, ((0.0, -0.35, 0.06), (-10, 0, 0), (4, 0, 0), (34, 0, 12), (-46.0, 46.0), (24.0, 0.0))),
    # Lands on what it has bitten, and tears.
    (25, ((0.0, -0.27, -0.03), (9, 0, 8), (13, 0, 12), (10, 0, 30), (-20.0, -8.0), (-30.0, 14.0))),
    (29, ((0.0, -0.20, -0.01), (5, 0, -8), (9, 0, -12), (6, 0, -30), (-4.0, -4.0), (-8.0, -14.0))),
    (33, ((0.0, -0.10, 0.0), (2, 0, 3), (4, 0, 5), (2, 0, 12), (4.0, 4.0), (-10.0, 8.0))),
    (LENGTH, ((0.0, 0.0, 0.0), (0, 0, 0), (0, 0, 0), (0, 0, 0), (0.0, 0.0), (-8.0, 0.0))),
]


def attack(rig, p):
    t = p * LENGTH
    place, loin, chest, head_, paws, tail_ = (flow([(frame, moment[i]) for frame, moment in BITE], t + lead) for i, lead in enumerate((0, 0.6, 0, 0, 0.4, -1.0)))
    ready = ease((t - 7) / 3) * (1 - ease((t - 14) / 2))
    wiggle = math.sin((t - 7) * 2 * PI / 5) * ready
    rig.moved["pelvis"] = (0.02 * wiggle, place[1], place[2])
    rig.turn("pelvis", loin[0], 6 * wiggle, loin[2] + 9 * wiggle)
    rig.turn("chest", chest[0], 0, chest[2] - 9 * wiggle)
    rig.turn("head", *head_)
    for s, k in SIDES.items():
        for part, back in (("foot", paws[0]), ("hind", paws[1])):
            rig.turned[f"{part}.{s}"] = rig.whole(rig.parents[f"{part}.{s}"]).inverted() @ Quaternion((1, 0, 0), math.radians(back * (1 + 0.12 * k)))
    tail(rig, *tail_)


def hurt(rig, p):
    """In the game its legs go on running, and only its root tells of the blow: that flips the whole rat aside."""
    t = p * HURT
    hit, after = flow([(0, (0.55, 0.2)), (3, (1.0, 0.9)), (5, (0.9, 1.0)), (11, (-0.2, -0.15)), (HURT, (0.0, 0.0))], t)
    rig.moved["root"] = (0, 0.06 * hit, 0.05 * max(0.0, hit))
    rig.turn("root", x=-20 * hit, y=14 * hit, z=24 * hit)
    rig.turn("chest", x=-14 * after, z=16 * after)
    rig.turn("head", x=-16 * after, y=-12 * after, z=18 * after)
    tail(rig, -34 * hit, 22 * after)


HURT = 16

start()
rig = skeleton()
shape()
for name, frames, pose, loops, every, wind in (
    ("idle", 160, idle, True, 1, 0.0), ("run", RUN_FRAMES, run, True, 1, SPEED), ("attack", LENGTH, attack, False, 1, 0.0), ("hurt", HURT, hurt, False, 1, 0.0),
):
    swung = dangle(rig, [TAIL], lambda p, pose=pose: pose(rig, p), frames, loops, (0, wind, 0))
    rig.clip(name, frames, swung, loops, every)
finish("rat", rig)
