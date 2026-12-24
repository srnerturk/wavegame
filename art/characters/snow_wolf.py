"""A wolf of the ramparts: high shoulders, a mane that has frozen into spikes, and a long leap."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import *  # noqa: E402,F403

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


def tail(rig, lift, sway):
    rig.turn("tail1", x=lift, z=sway)
    rig.turn("tail2", x=lift * 0.5, z=sway * 1.3)


def idle(rig, p):
    breath = math.sin(2 * PI * p)
    rig.turn("chest", x=1.5 * breath)
    rig.turn("head", x=10 + 3 * breath, z=9 * math.sin(2 * PI * p))
    rig.turn("jaw", x=7 + 4 * breath)
    tail(rig, 4, 7 * breath)


def run(rig, p):
    """A gallop: the back folds while the hind legs reach past the front ones."""
    bound, reach = math.sin(2 * PI * p), math.cos(2 * PI * p)
    rig.moved["pelvis"] = (0, 0, 0.05 + 0.06 * math.sin(2 * PI * p + 0.6))
    rig.turn("pelvis", x=10 * bound)
    rig.turn("chest", x=-17 * bound)
    rig.turn("head", x=14 + 9 * bound)
    rig.turn("jaw", x=12)
    for s, k in SIDES.items():
        front, hind = 2 * PI * p + 0.3 * k, 2 * PI * p + 0.25 * k
        rig.turn(f"arm.{s}", x=-46 * math.sin(front))
        rig.turn(f"foot.{s}", x=26 + 30 * math.cos(front))
        rig.turn(f"toe.{s}", x=18 * reach)
        rig.turn(f"thigh.{s}", x=42 * math.sin(hind))
        rig.turn(f"hind.{s}", x=-16 + 26 * math.cos(hind))
    tail(rig, -22 - 12 * bound, 6 * reach)


def attack(rig, p):
    t = p * LENGTH
    down = ease(t / 14)
    leap = ease((t - CROUCH) / 5)
    land = ease((t - CROUCH - LEAP + 4) / 6)
    rest = ease((t - CROUCH - LEAP - 6) / (LENGTH - CROUCH - LEAP - 6))
    crouch, flight, landed = down * (1 - leap), leap * (1 - land), land * (1 - rest)
    tremble = math.sin(t * 2.2) * crouch
    rig.moved["pelvis"] = (0, 0.1 * crouch, -0.13 * crouch + 0.03 * flight - 0.09 * landed)
    rig.turn("pelvis", x=5 * crouch - 12 * flight + 9 * landed)
    rig.turn("chest", x=9 * crouch - 9 * flight + 7 * landed)
    rig.turn("head", x=-9 * crouch + 14 * flight - 18 * landed, y=2 * tremble)
    rig.turn("jaw", x=10 + 14 * crouch + 26 * flight - 6 * landed)
    for s, k in SIDES.items():
        rig.turn(f"arm.{s}", x=30 * crouch - 78 * flight - 28 * landed)
        rig.turn(f"foot.{s}", x=-62 * crouch + 22 * flight - 8 * landed)
        rig.turn(f"toe.{s}", x=20 * crouch + 20 * flight + 20 * landed)
        rig.turn(f"thigh.{s}", x=-32 * crouch + 62 * flight - 24 * landed)
        rig.turn(f"hind.{s}", x=36 * crouch + 18 * flight + 20 * landed)
    tail(rig, 14 * crouch - 34 * flight, 10 * math.sin(t * 0.8) * crouch)


def hurt(rig, p):
    hit = math.sin(PI * min(1, p + 0.25))
    rig.turn("chest", x=-14 * hit, z=16 * hit)
    rig.turn("head", x=-22 * hit, z=14 * hit)
    rig.turn("jaw", x=24 * hit)
    tail(rig, 26 * hit, 0)


start()
rig = skeleton()
for part in (body, head, legs):
    part()
for name, frames, pose, loops, every in (
    ("idle", 80, idle, True, 4), ("run", RUN_FRAMES, run, True, 1), ("attack", LENGTH, attack, False, 1), ("hurt", 14, hurt, False, 1),
):
    rig.clip(name, frames, lambda p, pose=pose: pose(rig, p), loops, every)
finish("snow_wolf", rig)
