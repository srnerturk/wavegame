"""A gargoyle cub that broke off the palace roof: it squats on the edge like any other statue, then throws
itself at the player with its head in front, and sometimes that head stays in the floor."""
import os
import sys
from typing import NamedTuple

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import *  # noqa: E402,F403

SIDES = {"L": 1, "R": -1}
RUN_FRAMES = 18
# The rules crouch for 27 frames and fly until frame 48.
CROUCH, LANDING, LENGTH = 27, 48, 68

NECK = (0, -0.1, 0.54)
SHOULDER, ELBOW, WRIST = (0.13, -0.08, 0.43), (0.19, -0.02, 0.25), (0.115, -0.17, 0.05)
HIP, KNEE, ANKLE = (0.11, 0.12, 0.18), (0.21, -0.06, 0.27), (0.18, 0.08, 0.06)
# The wing, spread: its root, its wrist and the tips of three fingers.
ROOT, BEND = (0.06, 0.05, 0.5), (0.27, 0.16, 0.8)
FINGERS = (0.52, 0.27, 0.7), (0.47, 0.27, 0.45), (0.3, 0.2, 0.31)


def side(point, k):
    return (point[0] * k, point[1], point[2])


def skeleton():
    bones = {
        "root": (None, (0, 0, 0), (0, 0, 0.2)),
        "pelvis": ("root", (0, 0.13, 0.2), (0, 0.06, 0.34)),
        "chest": ("pelvis", (0, 0.06, 0.34), (0, -0.06, 0.5)),
        "head": ("chest", NECK, (0, -0.18, 0.76)),
        "jaw": ("head", (0, -0.17, 0.58), (0, -0.33, 0.545)),
        "tail1": ("pelvis", (0, 0.22, 0.13), (0, 0.42, 0.07)),
        "tail2": ("tail1", (0, 0.42, 0.07), (0, 0.6, 0.14)),
    }
    for s, k in SIDES.items():
        bones |= {
            f"wing.{s}": ("chest", side(ROOT, k), side(BEND, k)),
            f"wing_tip.{s}": (f"wing.{s}", side(BEND, k), side(FINGERS[1], k)),
            f"arm.{s}": ("chest", side(SHOULDER, k), side(ELBOW, k)),
            f"fore_arm.{s}": (f"arm.{s}", side(ELBOW, k), side(WRIST, k)),
            f"hand.{s}": (f"fore_arm.{s}", side(WRIST, k), (WRIST[0] * k, WRIST[1] - 0.1, 0.03)),
            f"thigh.{s}": ("pelvis", side(HIP, k), side(KNEE, k)),
            f"shin.{s}": (f"thigh.{s}", side(KNEE, k), side(ANKLE, k)),
            f"foot.{s}": (f"shin.{s}", side(ANKLE, k), (ANKLE[0] * k, ANKLE[1] - 0.13, 0.03)),
        }
    return Rig(bones)


# --- shape -------------------------------------------------------------------------------------


def pointing(way):
    return Vector(way).to_track_quat("Z", "Y").to_euler()


def claw(at, way, size=0.05):
    lathe("dead_gold", [(size * 0.36, 0), (0.0005, size)], at, pointing(way), n=4, sharp=5)


def body():
    on("pelvis")
    ball("marble_pale", (0, 0.1, 0.22), (0.135, 0.15, 0.14), n=9)
    on("chest")
    ball("marble_pale", (0, -0.02, 0.4), (0.15, 0.135, 0.165), (0.45, 0, 0), n=10)
    tube("marble_pale", (0, -0.04, 0.49), (0, -0.11, 0.58), 0.1, 0.085, 8)
    # The collar that once chained it to the roof.
    ring("dead_gold", (0, -0.075, 0.525), 0.106, 0.021, (0.62, 0, 0), n=12, sides=4)
    plate("dead_gold", [(-0.045, 0), (0.045, 0), (0.05, 0.06), (0.022, 0.032), (0, 0.075), (-0.022, 0.032), (-0.05, 0.06)], 0.02, (0, -0.177, 0.415), (0.25, 0, 0), 0)
    # Square stone scales run down the back.
    for i in range(5):
        on("chest" if i < 3 else "pelvis")
        at = (0, 0.055 + 0.042 * i, 0.55 - 0.085 * i)
        lathe("marble", [(0.05, 0), (0.0005, 0.1 - 0.008 * i)], at, (-0.95, 0, 0), (0.5, 1, 1), n=4, sharp=5)
    on("tail1")
    tube("marble_pale", (0, 0.2, 0.14), (0, 0.42, 0.07), 0.06, 0.036, 6)
    on("tail2")
    tube("marble_pale", (0, 0.42, 0.07), (0, 0.58, 0.13), 0.036, 0.022, 6)
    lathe("dead_gold", [(0.0005, -0.02), (0.05, 0.035), (0.0005, 0.13)], (0, 0.57, 0.125), pointing((0, 1, 0.5)), (1, 0.45, 1), n=4, sharp=5)


def head():
    on("head")
    ball("marble_pale", (0, -0.17, 0.685), (0.15, 0.145, 0.135), n=10)
    box("marble_pale", (0, -0.295, 0.655), (0.15, 0.13, 0.085), (0.15, 0, 0), 0.03)
    ball("marble", (0, -0.36, 0.685), (0.036, 0.022, 0.024), n=6)
    for k in (-1, 1):
        ball("black", (0.068 * k, -0.292, 0.718), (0.044, 0.026, 0.032), n=7)
        ball("eye_hollow", (0.068 * k, -0.309, 0.716), (0.023, 0.014, 0.017), n=6)
        # A heavy brow, so that it looks cross even as a statue.
        box("marble", (0.062 * k, -0.288, 0.752), (0.096, 0.055, 0.028), (0.1, -0.5 * k, 0.25 * k), 0.008)
        lathe("dead_gold", [(0.014, 0), (0.0005, 0.055)], (0.05 * k, -0.34, 0.62), (PI, 0, 0), n=4)
        points = [(0.075 * k, -0.15, 0.785), (0.115 * k, -0.1, 0.87), (0.135 * k, -0.02, 0.9), (0.14 * k, 0.05, 0.87)]
        for a, b, r1, r2 in zip(points, points[1:], (0.042, 0.034, 0.022), (0.034, 0.022, 0.003)):
            tube("dead_gold", a, b, r1, r2, 6)
        ear = [(0, -0.05), (0.09, -0.02), (0.2, 0.09), (0.075, 0.065), (0, 0.045)]
        plate("marble", [(x * k, z) for x, z in ear], 0.026, (0.12 * k, -0.14, 0.7), (0, 0, 0.45 * k), 0)
    on("jaw")
    box("marble", (0, -0.27, 0.585), (0.12, 0.15, 0.04), (0.1, 0, 0), 0.014)
    for k in (-1, 1):
        lathe("dead_gold", [(0.012, 0), (0.0005, 0.045)], (0.038 * k, -0.325, 0.595), n=4)


def limbs():
    for s, k in SIDES.items():
        on(f"arm.{s}")
        ball("marble_pale", (0.14 * k, -0.07, 0.42), (0.062, 0.07, 0.075), n=7)
        tube("marble_pale", side(SHOULDER, k), side(ELBOW, k), 0.052, 0.04, 6)
        on(f"fore_arm.{s}")
        tube("marble_pale", side(ELBOW, k), side(WRIST, k), 0.044, 0.04, 6)
        on(f"hand.{s}")
        ball("marble_pale", (WRIST[0] * k, -0.2, 0.038), (0.055, 0.065, 0.038), n=7)
        for x in (-0.034, 0, 0.034):
            claw(((WRIST[0] + x) * k, -0.245, 0.035), (0, -1, -0.35))
        on(f"thigh.{s}")
        ball("marble_pale", (0.165 * k, 0.03, 0.225), (0.075, 0.145, 0.105), (-0.45, 0, 0), n=8)
        on(f"shin.{s}")
        tube("marble_pale", side(KNEE, k), side(ANKLE, k), 0.048, 0.036, 6)
        on(f"foot.{s}")
        ball("marble_pale", (0.18 * k, 0.005, 0.036), (0.056, 0.095, 0.036), n=7)
        for x in (-0.034, 0, 0.034):
            claw(((0.18 + x) * k, -0.07, 0.033), (0, -1, -0.35))


def wings():
    """Bat wings carved out of one slab: thick fingers, thin stone between them, a ragged hem."""

    def skin(points, k):
        points = [Vector(side(p, k)) for p in points]
        middle = sum(points, Vector()) / len(points) + Vector((0, 0.03, 0))
        count = len(points)
        mesh("marble", [*points, middle], [(i, (i + 1) % count, count) for i in range(count)], sharp=20, thick=0.018)

    def hem(a, b, depth=0.3):
        """The skin hangs in a bow between two fingers."""
        return tuple(Vector(a).lerp(Vector(b), 0.5).lerp(Vector(BEND), depth))

    waist = (0.07, 0.11, 0.34)
    for s, k in SIDES.items():
        on(f"wing.{s}")
        tube("marble_pale", side(ROOT, k), side(BEND, k), 0.04, 0.03, 6)
        claw(side(BEND, k), (0.1 * k, -0.2, 1), 0.1)
        skin([ROOT, BEND, FINGERS[2], hem(FINGERS[2], waist, 0.25), waist], k)
        on(f"wing_tip.{s}")
        for tip in FINGERS:
            tube("marble_pale", side(BEND, k), side(tip, k), 0.022, 0.008, 5)
        skin([BEND, FINGERS[0], hem(FINGERS[0], FINGERS[1]), FINGERS[1]], k)
        skin([BEND, FINGERS[1], hem(FINGERS[1], FINGERS[2]), FINGERS[2]], k)


# --- movement ----------------------------------------------------------------------------------


class Pose(NamedTuple):
    """Where everything is. Places are (y, height), angles are degrees, ahead is positive."""

    back: float = 0.0
    lift: float = 0.0
    pelvis: float = 0.0
    chest: float = 0.0
    head: float = 0.0
    jaw: float = 0.0
    hand_y: float = WRIST[1]
    hand_z: float = WRIST[2]
    hand_dip: float = 12.0
    foot_y: float = ANKLE[1]
    foot_z: float = ANKLE[2]
    foot_dip: float = 13.0
    wing_flap: float = 0.0  # Raises the wings.
    wing_sweep: float = 35.0  # Folds them towards the back.
    wing_tilt: float = 0.0  # Lays them down along the body.
    wing_tip: float = 25.0  # Closes the fingers.
    tail: float = 0.0


# Hunched over the edge it sits on, looking down at whoever passes.
PERCHED = Pose(back=0.03, lift=-0.015, pelvis=9.0, chest=13.0, head=-12.0, hand_y=-0.15, wing_flap=10.0, wing_tilt=24.0, wing_sweep=28.0)


def limb(rig, body_bone, upper, lower, joints, target, bend):
    """Puts the end of a limb of two bones on a point, with its joint towards a direction."""
    first, joint, last = (Vector(p) for p in joints)
    begin = rig.place(body_bone, first)
    a, b = (joint - first).length, (last - joint).length
    way = Vector(target) - begin
    long = min(max(way.length, abs(a - b) * 1.02), (a + b) * 0.998)
    way.normalize()
    out = Vector(bend)
    out = (out - way * way.dot(out)).normalized()
    along = (a * a + long * long - b * b) / (2 * long)
    knee = way * along + out * math.sqrt(max(0.0, a * a - along * along))
    rig.aim(upper, knee)
    rig.aim(lower, way * long - knee)


def dipped(angle):
    return (0, -math.cos(math.radians(angle)), -math.sin(math.radians(angle)))


def strike(rig, pose, sway=0.0, spread=0.0, elbow=(0.6, 0.8, -0.1), knee=(0.7, -1, 0.5)):
    """Puts the whole cub into a pose. spread moves the left limbs ahead and the right ones back."""
    rig.moved["pelvis"] = (0, pose.back, pose.lift)
    rig.turn("pelvis", x=pose.pelvis)
    rig.turn("chest", x=pose.chest)
    rig.turn("head", x=pose.head, z=sway)
    rig.turn("jaw", x=pose.jaw)
    rig.turn("tail1", x=pose.tail, z=-sway)
    rig.turn("tail2", x=pose.tail * 0.6, z=-sway * 1.5)
    for s, k in SIDES.items():
        rig.turn(f"wing.{s}", x=-pose.wing_tilt, y=-k * pose.wing_flap, z=k * pose.wing_sweep)
        rig.turn(f"wing_tip.{s}", y=k * pose.wing_tip * 0.4, z=k * pose.wing_tip)
        hand = (WRIST[0] * k, pose.hand_y - spread * k, pose.hand_z)
        limb(rig, "chest", f"arm.{s}", f"fore_arm.{s}", [side(p, k) for p in (SHOULDER, ELBOW, WRIST)], hand, side(elbow, k))
        rig.aim(f"hand.{s}", dipped(pose.hand_dip))
        foot = (ANKLE[0] * k, pose.foot_y - spread * 0.5 * k, pose.foot_z)
        limb(rig, "pelvis", f"thigh.{s}", f"shin.{s}", [side(p, k) for p in (HIP, KNEE, ANKLE)], foot, side(knee, k))
        rig.aim(f"foot.{s}", dipped(pose.foot_dip))


def idle(rig, p):
    """A statue, but for a slow breath and one look aside."""
    breath = math.sin(2 * PI * p)
    look = through([(0, 0.0), (0.55, 0.0), (0.62, 14.0), (0.8, 14.0), (0.87, 0.0), (1, 0.0)], p)
    strike(rig, PERCHED._replace(chest=PERCHED.chest + 0.8 * breath, wing_sweep=PERCHED.wing_sweep + 1.5 * breath), look)


def run(rig, p):
    """One hop: the hind feet push, the wings help, the hands land first."""
    pushed = Pose(-0.06, 0.13, 38, 8, -44, 8, -0.42, 0.26, 10, 0.40, 0.18, 62, 22, 20, 30, 10, -30)
    aloft = Pose(-0.02, 0.21, 34, 14, -42, 14, -0.46, 0.2, 20, 0.3, 0.27, 45, -22, 25, 34, 20, -36)
    landed = Pose(0.0, 0.05, 46, 12, -46, 6, -0.36, 0.05, 12, 0.02, 0.17, 25, 10, 30, 30, 25, -14)
    gathered = Pose(0.0, 0.03, 28, 14, -34, 4, -0.09, 0.09, 40, -0.13, 0.065, 12, 34, 30, 24, 20, -8)
    pose = through([(0, pushed), (0.3, aloft), (0.56, landed), (0.8, gathered), (1, pushed)], p)
    strike(rig, Pose(*pose), 0, 0.03)


def attack(rig, p):
    t = p * LENGTH
    crouched = Pose(0.1, -0.055, 16, 14, -34, 12, -0.2, 0.05, 12, 0.08, 0.06, 13, 38, 25, 10, 5, 26)
    # Head first: the horns lead, everything else trails behind them.
    flying = Pose(-0.05, 0.27, 72, 12, -30, 26, 0.06, 0.38, 170, 0.78, 0.46, 150, 6, 30, 112, 6, -52)
    landed = Pose(0.0, -0.01, 34, 20, -40, 8, -0.36, 0.05, 12, 0.1, 0.06, 13, 20, 20, 30, 10, -10)
    keys = [(0, PERCHED), (12, crouched), (CROUCH, crouched._replace(back=0.13, lift=-0.07, wing_flap=46.0)),
            (CROUCH + 5, flying), (LANDING, flying._replace(pelvis=76.0, wing_sweep=36.0)), (LANDING + 7, landed), (LENGTH, PERCHED)]
    tremble = math.sin(t * 2.3) * 2.5 * ease(t / 12) * (t < CROUCH)
    strike(rig, Pose(*through(keys, t)), tremble)


def hurt(rig, p):
    hit = math.sin(PI * min(1, p + 0.25))
    thrown = Pose(0.08, 0.02, -14, -12, -26, 30, -0.24, 0.2, -20, 0.06, 0.06, 13, 30, 5, 0, 0, 24)
    strike(rig, Pose(*(mix(a, b, hit) for a, b in zip(PERCHED, thrown))), 16 * hit)


def stuck(rig, p):
    """Head in the floor up to the collar: the hands push, the legs kick, the wings beat for nothing."""
    way = 2 * PI * p
    tug = 0.5 + 0.5 * math.sin(way * 2)
    pose = Pose(0, 0, 128, 16, 6, 0, -0.2, 0.05, 12, 0, 0, 0, 30 * math.sin(way * 3), 10, 95, 5, 34 * math.sin(way * 2))
    strike(rig, pose)
    neck = rig.place("chest", NECK)
    lift = 0.05 + 0.03 * tug - neck.z
    sway = 7 * math.sin(way)
    strike(rig, pose._replace(back=0.1 - neck.y, lift=lift), 0)
    rig.turn("pelvis", x=128 - 6 * tug, y=sway)
    rig.moved["pelvis"] = (0, 0.1 - neck.y, lift)
    for s, k in SIDES.items():
        hand = (0.24 * k, -0.1 if k > 0 else 0.12, 0.05)
        limb(rig, "chest", f"arm.{s}", f"fore_arm.{s}", [side(j, k) for j in (SHOULDER, ELBOW, WRIST)], hand, (k, 0.3, 0.8))
        rig.aim(f"hand.{s}", (0.4 * k, -1, -0.2))
        kick = way * 2 + (0 if k > 0 else PI)
        hip = rig.place("pelvis", side(HIP, k))
        foot = hip + Vector((0.1 * k, 0.16 * math.sin(kick), 0.3 + 0.07 * math.cos(kick)))
        limb(rig, "pelvis", f"thigh.{s}", f"shin.{s}", [side(j, k) for j in (HIP, KNEE, ANKLE)], foot, (0.7 * k, -1, 0.1))
        rig.aim(f"foot.{s}", (0.1 * k, -1, 0.7 + 0.7 * math.cos(kick)))


start()
rig = skeleton()
for part in (body, head, limbs, wings):
    part()
for name, frames, pose, loops, every in (
    ("idle", 160, idle, True, 4), ("run", RUN_FRAMES, run, True, 1), ("attack", LENGTH, attack, False, 1),
    ("hurt", 14, hurt, False, 1), ("stuck", 60, stuck, True, 1),
):
    rig.clip(name, frames, lambda p, pose=pose: pose(rig, p), loops, every)
finish("stone_whelp", rig)
