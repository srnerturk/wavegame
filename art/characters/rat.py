"""A dungeon rat. Low, quick, and never alone."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import *  # noqa: E402,F403

RUN_FRAMES = 18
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


def tail(rig, lift, sway):
    for i in range(3):
        rig.turn(f"tail{i + 1}", x=lift * (1 - 0.6 * i), z=sway * (1 + i * 0.6))


def idle(rig, p):
    breath = math.sin(2 * PI * p)
    rig.turn("head", x=6 * breath, z=12 * math.sin(2 * PI * p))
    rig.turn("chest", x=2 * breath)
    tail(rig, -8, 10 * breath)


def run(rig, p):
    """A bounding gallop: the back folds and stretches."""
    bound, reach = math.sin(2 * PI * p), math.cos(2 * PI * p)
    rig.moved["pelvis"] = (0, 0, 0.05 + 0.05 * math.sin(2 * PI * p + 0.6))
    rig.turn("pelvis", x=13 * bound)
    rig.turn("chest", x=-22 * bound)
    rig.turn("head", x=10 * bound)
    for s, k in SIDES.items():
        rig.turn(f"foot.{s}", x=-55 * math.sin(2 * PI * p + 0.25 * k))
        rig.turn(f"toe.{s}", x=30 * reach)
        rig.turn(f"hind.{s}", x=52 * math.sin(2 * PI * p + 0.2 * k))
    tail(rig, -16 * bound - 6, 9 * reach)


def attack(rig, p):
    t = p * LENGTH
    down = ease(t / (WINDUP - 5))
    leap = ease((t - WINDUP + 5) / 5)
    rest = ease((t - WINDUP - 6) / (LENGTH - WINDUP - 6))
    crouch, bite = down * (1 - leap), leap * (1 - rest)
    rig.moved["pelvis"] = (0, 0.1 * crouch - 0.3 * bite, -0.05 * crouch + 0.1 * bite)
    rig.turn("pelvis", x=14 * crouch - 22 * bite)
    rig.turn("chest", x=8 * crouch - 10 * bite)
    rig.turn("head", x=-30 * crouch + 30 * bite, y=0 if t > WINDUP else 6 * math.sin(t * 2) * crouch)
    for s in SIDES:
        rig.turn(f"foot.{s}", x=-10 * crouch - 60 * bite)
        rig.turn(f"hind.{s}", x=-12 * crouch + 45 * bite)
    tail(rig, -40 * crouch + 10 * bite, 14 * math.sin(t * 0.9) * crouch)


def hurt(rig, p):
    hit = math.sin(PI * min(1, p + 0.25))
    rig.turn("chest", x=-24 * hit, z=16 * hit)
    rig.turn("head", x=-26 * hit)
    tail(rig, -30 * hit, 0)


start()
rig = skeleton()
shape()
for name, frames, pose, loops, every in (
    ("idle", 60, idle, True, 4), ("run", RUN_FRAMES, run, True, 1), ("attack", LENGTH, attack, False, 1), ("hurt", 12, hurt, False, 1),
):
    rig.clip(name, frames, lambda p, pose=pose: pose(rig, p), loops, every)
finish("rat", rig)
