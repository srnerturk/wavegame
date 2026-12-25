"""The last boss, first half: a throne that has grown tired of waiting. Ivory marble on four gilded lion legs, two
carved lions that have woken up, and a backrest that broke when the palace was torn out of the ground.

The king sits on the bone "seat": it rests where his pelvis belongs and moves with the body."""
import os
import sys
from dataclasses import dataclass

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import *  # noqa: E402,F403

SIDES = {"L": 1, "R": -1}
UPPER, LOWER = 0.47, 0.47
SOLE = 0.17  # The ankle's height when the paw is flat.
SEAT = (0, -0.08, 1.16)
BODY = (0, 0.05, 0.85)


@dataclass(frozen=True)
class Leg:
    """Where a leg begins, where its ankle rests, and which way its knee bends."""

    hip: Vector
    ankle: Vector
    bend: Vector


LEGS = {
    f"{pair}.{s}": Leg(Vector((x * k, y, 0.97)), Vector((out * k, stand, SOLE)), Vector((0.35 * k, way, 0)))
    for s, k in SIDES.items()
    for pair, x, y, out, stand, way in (("front", 0.68, -0.46, 0.79, -0.60, 1), ("hind", 0.66, 0.50, 0.77, 0.62, -1))
}
TAIL = [(0, 0.60, 0.92), (0, 0.86, 1.02), (0, 1.08, 1.24), (0, 1.16, 1.52)]
LION = Vector((0.70, -0.60, 1.40))
LEAN = 0.10  # How far the backrest leans, in radians.
BACK_AT = Vector((0, 0.50, 0.98))


def knee_of(hip, ankle, bend):
    """Two bones of fixed length between two points."""
    way = ankle - hip
    long = min(way.length, (UPPER + LOWER) * 0.998)
    way.normalize()
    out = (bend - way * way.dot(bend)).normalized()
    along = (UPPER**2 + long**2 - LOWER**2) / (2 * long)
    return hip + way * along + out * math.sqrt(max(0.0, UPPER**2 - along**2))


KNEES = {name: knee_of(leg.hip, leg.ankle, leg.bend) for name, leg in LEGS.items()}


def skeleton():
    bones = {
        "root": (None, (0, 0, 0), (0, 0, 0.2)),
        "body": ("root", BODY, (BODY[0], BODY[1], BODY[2] + 0.3)),
        "seat": ("body", SEAT, (SEAT[0], SEAT[1], SEAT[2] + 0.2)),
        "back": ("body", BACK_AT, BACK_AT + Vector((0, 0.1, 1.0))),
        "drape": ("back", (0, 0.62, 1.95), (0, 0.68, 1.15)),
    }
    for i in range(3):
        bones[f"tail{i + 1}"] = (f"tail{i}" if i else "body", TAIL[i], TAIL[i + 1])
    for s, k in SIDES.items():
        at = Vector((LION.x * k, LION.y, LION.z))
        bones[f"lion.{s}"] = ("body", at + Vector((0, 0.08, 0)), at + Vector((0, -0.2, 0)))
        bones[f"jaw.{s}"] = (f"lion.{s}", at + Vector((0, -0.04, -0.06)), at + Vector((0, -0.22, -0.09)))
    for name, leg in LEGS.items():
        bones[f"upper_{name}"] = ("body", leg.hip, KNEES[name])
        bones[f"lower_{name}"] = (f"upper_{name}", KNEES[name], leg.ankle)
        bones[f"paw_{name}"] = (f"lower_{name}", leg.ankle, leg.ankle + Vector((0, -0.2, -0.05)))
    return Rig(bones)


# --- shape -------------------------------------------------------------------------------------


def along(begin, end):
    return (Vector(end) - Vector(begin)).to_track_quat("Z", "Y").to_euler()


def spike(colour, at, radius, tall, way, n=5):
    lathe(colour, [(radius, 0), (radius * 0.7, tall * 0.45), (0.0005, tall)], at, Vector(way).to_track_quat("Z", "Y").to_euler(), n=n, sharp=5)


def chassis():
    on("body")
    box("marble", (0, 0.075, 0.80), (1.18, 1.07, 0.2), bevel=0.04)
    box("dead_gold", (0, 0.09, 0.905), (1.40, 1.18, 0.045), bevel=0.012)
    box("marble_pale", (0, 0.09, 0.955), (1.34, 1.12, 0.09), bevel=0.02)
    # A belly of carved leaves, so that it does not look like a table from ahead.
    for i in range(7):
        x = (i - 3) * 0.155
        tall = 0.24 - 0.05 * abs(i - 3)
        plate("dead_gold", [(-0.075, 0), (0.075, 0), (0.05, -tall * 0.55), (0, -tall), (-0.05, -tall * 0.55)], 0.035, (x, -0.475, 0.80), (0.12, 0, 0), 0.008)
    for x in (-0.36, 0.0, 0.36):
        plate("dead_gold", [(-0.11, 0), (0.11, 0), (0.0, -0.17)], 0.03, (x, 0.615, 0.79), bevel=0)
    # The step for his feet hangs out ahead like a tongue.
    for k in (-1, 1):
        tube("dead_gold", (0.30 * k, -0.44, 0.76), (0.29 * k, -0.68, 0.40), 0.04, 0.032, 6)
    box("marble_pale", (0, -0.77, 0.415), (0.72, 0.36, 0.07), bevel=0.018)
    box("dead_gold", (0, -0.96, 0.415), (0.76, 0.03, 0.09), bevel=0.01)


def cushion():
    on("body")

    def pillow(u, v):
        x, y = (u - 0.5) * 2, (v - 0.5) * 2
        swell = (1 - x**4) * (1 - y**4)
        return x * 0.53, 0.03 + y * 0.46, 1.0 + 0.065 * swell**0.6

    sheet("bordeaux", pillow, 8, 6, 0.03)
    box("bordeaux_dark", (0, 0.03, 0.995), (1.03, 0.90, 0.05), bevel=0.02)
    for x, y in ((-0.53, -0.43), (0.53, -0.43)):
        ball("dead_gold", (x, y, 0.995), 0.035, n=7)
        lathe("dead_gold", [(0.012, 0), (0.032, -0.09), (0.028, -0.13)], (x, y - 0.015, 0.98), n=7)

    def runner(u, v):
        """The cloth under the cushion falls over the front, and somebody has walked on it."""
        a = (u - 0.5) * 2
        torn = (0.0, 0.10, 0.02, 0.14, 0.04, 0.09, 0.0)[round(u * 6)] * v
        return a * 0.27, -0.505 - 0.045 * math.sin(v * PI), 1.0 - (0.36 - torn) * v

    sheet("bordeaux_dark", runner, 6, 3, 0.016)


def arms():
    for s, k in SIDES.items():
        on("body")
        x = 0.70 * k
        for y in (-0.36, -0.12, 0.12, 0.34):
            lathe("marble_pale", [(0.05, 1.0), (0.032, 1.045), (0.045, 1.14), (0.030, 1.25), (0.05, 1.29)], (x, y, 0), n=6)
        box("marble_pale", (x, -0.02, 1.315), (0.17, 1.02, 0.07), bevel=0.02)
        box("dead_gold", (x, -0.02, 1.358), (0.11, 1.0, 0.03), bevel=0.01)
        # The front post that carries the lion.
        lathe("marble", [(0.10, 0.95), (0.10, 1.02), (0.075, 1.06), (0.085, 1.26), (0.10, 1.32)], (x, -0.55, 0), n=8, sharp=30)
        lion(s, k)


def lion(s, k):
    at = Vector((LION.x * k, LION.y, LION.z))

    def spot(x, y, z):
        return at + Vector((x, y, z))

    on(f"lion.{s}")
    ball("dead_gold", spot(0, 0, 0.01), (0.115, 0.13, 0.115), n=10)
    # A lion's muzzle is short and square, with two round cheeks. A longer one would make a wolf of it.
    box("dead_gold", spot(0, -0.105, 0.035), (0.062, 0.13, 0.06), (0.28, 0, 0), 0.015)
    ball("black", spot(0, -0.182, 0.012), (0.036, 0.02, 0.022), n=6)
    for j in (-1, 1):
        ball("dead_gold", spot(0.042 * j, -0.135, -0.03), (0.055, 0.06, 0.042), n=7)
        ball("dead_gold", spot(0.09 * j, 0.0, 0.10), (0.035, 0.022, 0.038), n=6)
    for j in (-1, 1):
        ball("eye_hollow", spot(0.058 * j, -0.108, 0.05), (0.02, 0.016, 0.014), n=6)
        box("dead_gold", spot(0.056 * j, -0.105, 0.077), (0.075, 0.05, 0.022), (0, -j * 0.4, 0), 0.005)
        lathe("bone", [(0.012, 0), (0.0005, 0.06)], spot(0.045 * j, -0.165, -0.05), (PI, 0, 0), n=4)
    # A mane of marble flames in two rows.
    for i in range(11):
        a = -PI * 0.36 + 2 * PI * 0.86 * i / 10
        way = Vector((math.cos(a), 0.55, math.sin(a)))
        spike("marble_pale", spot(0.085 * math.cos(a), 0.0, 0.085 * math.sin(a)), 0.062, 0.2, way)
        if i % 2:
            spike("marble", spot(0.05 * math.cos(a), 0.07, 0.05 * math.sin(a)), 0.055, 0.2, (way.x, 1.3, way.z))
    on(f"jaw.{s}")
    lathe("dead_gold", [(0.068, 0), (0.05, 0.11)], spot(0, -0.045, -0.08), (PI / 2 - 0.15, 0, 0), scale=(1, 0.6, 1), n=7)
    for j in (-1, 1):
        lathe("bone", [(0.01, 0), (0.0005, 0.045)], spot(0.034 * j, -0.14, -0.08), n=4)


def backrest():
    """Tall as a church window. The upper right of it stayed behind when the palace broke away."""
    on("back")

    def put(part):
        part.data.transform(Matrix.Translation(BACK_AT) @ Matrix.Rotation(-LEAN, 4, "X"))
        return part

    # x to his left, z from the seat up.
    slab = [(-0.56, 0.0), (0.56, 0.0), (0.60, 1.25), (0.50, 1.58), (0.30, 1.80), (0.13, 1.90), (0.05, 1.74), (-0.08, 1.70), (-0.12, 1.52), (-0.30, 1.44), (-0.36, 1.24), (-0.52, 1.17)]
    put(plate("marble", slab, 0.13, bevel=0.015))
    inner = [(-0.42, 0.06), (0.42, 0.06), (0.45, 1.12), (0.34, 1.34), (0.0, 1.34), (-0.10, 1.26), (-0.28, 1.20), (-0.41, 1.0)]
    put(plate("bordeaux", inner, 0.07, (0, -0.055, 0), bevel=0.03))
    for i, (x, z) in enumerate(((-0.21, 0.35), (0.21, 0.35), (0.0, 0.58), (-0.21, 0.81), (0.21, 0.81), (0.0, 1.04), (0.26, 1.16))):
        put(ball("dead_gold", (x, -0.093, z), 0.022, n=6))
    # A rim of old gold follows whatever edge is left.
    rim = [(0.47, 0.06), (0.50, 1.14), (0.37, 1.40), (0.02, 1.40)]
    for (x0, z0), (x1, z1) in zip(rim, rim[1:]):
        put(tube("dead_gold", (x0, -0.075, z0), (x1, -0.075, z1), 0.022, 0.022, 5))
    put(tube("dead_gold", (-0.47, -0.075, 0.06), (-0.46, -0.075, 1.02), 0.022, 0.022, 5))
    # Pillars: a whole one with its pinnacle, and one that ends in a stump.
    for k in (-1, 1):
        put(lathe("marble_pale", [(0.11, -0.05), (0.11, 0.06), (0.075, 0.1), (0.07, 0.62), (0.095, 0.66), (0.095, 0.72), (0.07, 0.76)], (0.61 * k, 0, 0), n=8, sharp=30))
        put(ring("dead_gold", (0.61 * k, 0, 0.69), 0.095, 0.016, n=8, sides=4))
    put(lathe("marble_pale", [(0.07, 0.76), (0.066, 1.38), (0.105, 1.44), (0.105, 1.54), (0.07, 1.58), (0.055, 1.74), (0.0005, 2.13)], (0.61, 0, 0), n=8, sharp=30))
    put(ring("dead_gold", (0.61, 0, 1.49), 0.105, 0.016, n=8, sides=4))
    for i in range(4):
        a = i * PI / 2 + PI / 4
        put(spike_part("dead_gold", (0.61 + 0.07 * math.cos(a), 0.07 * math.sin(a), 1.56), 0.03, 0.18, (math.cos(a) * 0.35, math.sin(a) * 0.35, 1)))
    stump = put(lathe("marble_pale", [(0.07, 0.76), (0.068, 1.06), (0.05, 1.12), (0.0005, 1.10)], (-0.61, 0, 0), n=8, sharp=20))
    for vertex in stump.data.vertices:
        if vertex.co.z > BACK_AT.z + 0.95:
            vertex.co.z += 0.9 * (vertex.co.x + 0.61) - 0.02
    # The sun he stole rises over his head. Its right half is gone.
    middle = (0.15, -0.075, 1.52)
    put(lathe("dead_gold", [(0.15, -0.025), (0.15, 0.03), (0.11, 0.045)], middle, (PI / 2, 0, 0), n=12, arc=(-PI * 0.38, PI * 0.62)))
    for i in range(6):
        a = -PI * 0.30 + PI * 0.84 * i / 5
        long = 0.29 if i % 2 else 0.2
        c, s = math.cos(a), math.sin(a)
        put(plate("dead_gold", [(x * c - z * s, x * s + z * c) for x, z in ((0.16, -0.035), (0.16 + long, 0), (0.16, 0.035))], 0.04, middle, bevel=0))
    # Cracks run down from the break, on both faces.
    for y in (-0.095, 0.069):
        for line in ([(-0.12, 1.5), (-0.05, 1.33), (-0.13, 1.17), (-0.02, 0.98)], [(-0.36, 1.22), (-0.27, 1.05), (-0.34, 0.86)]):
            for (x0, z0), (x1, z1) in zip(line, line[1:]):
                put(tube("black", (x0, y, z0), (x1, y, z1), 0.012, 0.007, 4))
    for k in (-1, 1):
        put(tube("dead_gold", (0.44 * k, 0.07, 0.05), (0.44 * k, 0.07, 1.1), 0.024, 0.024, 5))
    put(tube("dead_gold", (-0.46, 0.075, 1.02), (0.52, 0.075, 1.02), 0.026, 0.026, 6))

    def drape(u, v):
        """A banner of the house, hung over the rail behind him."""
        a = (u - 0.5) * 2
        torn = (0.0, 0.2, 0.04, 0.12, 0.02, 0.26, 0.08, 0.17, 0.0)[round(u * 8)] * max(0, (v - 0.4) / 0.6)
        fold = 0.02 * math.sin(u * PI * 5) * min(1, v * 2)
        return a * (0.36 + 0.03 * v), 0.105 + 0.03 * v + fold, 1.03 - (0.98 - torn) * v

    cloth = put(sheet("bordeaux", drape, 8, 5, 0.016))
    weigh(cloth, lambda place: {"back": 1 - ease((1.98 - place.z) / 0.25), "drape": ease((1.98 - place.z) / 0.25)})


def spike_part(colour, at, radius, tall, way):
    spike(colour, at, radius, tall, way)
    return parts()[-1]


def legs():
    for name, leg in LEGS.items():
        s = name[-1]
        k, front = SIDES[s], name.startswith("front")
        hip, knee, ankle = leg.hip, KNEES[name], leg.ankle
        on("body")
        ball("marble_pale", hip + Vector((0.0, 0, -0.02)), (0.15, 0.19, 0.17), n=8)
        on(f"upper_{name}")
        middle = hip.lerp(knee, 0.35)
        ball("marble_pale", middle, (0.135, 0.165 if front else 0.2, 0.22), along(hip, knee), n=9)
        tube("marble_pale", hip.lerp(knee, 0.4), knee, 0.13, 0.098, 8)
        # Leaves of gold curl off the haunch.
        side_way = Vector((k, 0, 0))
        for i in range(3):
            way = Vector((0.55 * k, -0.7 + 0.7 * i, 0.75))
            spike("dead_gold", hip.lerp(knee, 0.30) + side_way * 0.07 + Vector((0, -0.08 + 0.08 * i, 0)), 0.055, 0.24, way)
        on(f"lower_{name}")
        ball("dead_gold", knee, (0.11, 0.115, 0.115), n=8)
        spike("dead_gold", knee, 0.06, 0.2, (0.2 * k, 1 if front else -1, 0.35))
        tube("dead_gold", knee, ankle, 0.098, 0.074, 8)
        ring("marble_pale", knee.lerp(ankle, 0.72), 0.084, 0.024, along(knee, ankle), n=8, sides=4)
        on(f"paw_{name}")
        ball("dead_gold", ankle, (0.095, 0.1, 0.09), n=8)
        ball("dead_gold", ankle + Vector((0, -0.09, -0.085)), (0.145, 0.165, 0.09), n=9)
        for i in range(4):
            x = (i - 1.5) * 0.068
            toe = ankle + Vector((x, -0.215 + 0.018 * abs(i - 1.5), -0.105))
            ball("dead_gold", toe, (0.044, 0.07, 0.064), n=6)
            lathe("bone", [(0.021, 0), (0.017, 0.05), (0.0005, 0.12)], toe + Vector((0, -0.045, 0.005)), Vector((x * 1.5, -1, -0.55)).to_track_quat("Z", "Y").to_euler(), n=4)


def tail():
    for i in range(3):
        on(f"tail{i + 1}")
        tube("dead_gold", TAIL[i], TAIL[i + 1], 0.045 - 0.007 * i, 0.038 - 0.007 * i, 7)
        ball("dead_gold", TAIL[i], 0.052 - 0.006 * i, n=6)
    tip = Vector(TAIL[3])
    for i in range(6):
        a = i * PI / 3
        spike("bordeaux" if i % 2 else "bordeaux_dark", tip - Vector((0, 0, 0.04)), 0.045, 0.28, (0.35 * math.cos(a), 0.25 + 0.35 * math.sin(a), 1))


# --- movement ----------------------------------------------------------------------------------


@dataclass
class Gait:
    """A planted paw goes from ahead to behind at exactly the speed of the body."""

    speed: float
    frames: int
    stance: float
    lift: float

    @property
    def stride(self):
        return self.speed * self.stance * self.frames / FPS

    def paw(self, p):
        """(ahead, height, tilt) of a paw, measured from where it rests."""
        p %= 1
        half = self.stride / 2
        if p < self.stance:
            s = p / self.stance
            return mix(half, -half, s), 0.0, 14 * ease((s - 0.75) / 0.25)
        s = (p - self.stance) / (1 - self.stance)
        ahead = through([(0, -half), (0.12, -half * 1.12), (0.85, half * 1.12), (1, half)], s)
        return ahead, self.lift * math.sin(PI * s) ** 0.8, through([(0, 14.0), (0.3, 62.0), (0.75, -16.0), (1, 0.0)], s)


WALK = Gait(speed=2.6, frames=34, stance=0.56, lift=0.17)
GALLOP = Gait(speed=9.0, frames=24, stance=0.215, lift=0.30)
WINDUP, CLAW, CLAW_HIT, HURT, COLLAPSE, TEETER = 48, 60, 36, 18, 90, 72
# How far ahead of the origin the floor ends in the teeter clip.
EDGE = 0.40


class Beast:
    def __init__(self, rig):
        self.rig = rig
        self.stood = [part.data for part in parts() if not part.vertex_groups.keys()[0].startswith("tail")]

    def body(self, up=0.0, ahead=0.0, aside=0.0, pitch=0.0, roll=0.0, turn=0.0):
        """pitch lowers the front, roll lowers its right, turn looks to its left."""
        self.rig.moved["body"] = (aside, -ahead, up)
        self.rig.turn("body", x=pitch, y=-roll, z=turn)

    def leg(self, name, ankle, tilt=0.0, spin=None, bend=None):
        """Puts an ankle on a point of the world. tilt lifts the heel."""
        rig, leg = self.rig, LEGS[name]
        hip = rig.place("body", leg.hip)
        turned = rig.whole("body")
        ankle = Vector(ankle)
        knee = knee_of(hip, ankle, turned @ (bend or leg.bend))
        reach = ankle - hip
        if reach.length > (UPPER + LOWER) * 0.998:
            ankle = hip + reach.normalized() * (UPPER + LOWER) * 0.998
        rig.aim(f"upper_{name}", knee - hip)
        rig.aim(f"lower_{name}", ankle - knee)
        goal = (spin or Quaternion()) @ Quaternion((1, 0, 0), math.radians(tilt))
        rig.turned[f"paw_{name}"] = rig.whole(f"lower_{name}").inverted() @ goal

    def step(self, name, ahead=0.0, up=0.0, tilt=0.0, aside=0.0):
        """Moves a paw from where it rests."""
        self.leg(name, LEGS[name].ankle + Vector((aside, -ahead, up)), tilt)

    def stand(self, but=()):
        for name in LEGS:
            if name not in but:
                self.step(name)

    def looks(self, lions=0.0, jaws=8.0, turn=0.0, apart=0.0):
        for s, k in SIDES.items():
            self.rig.turn(f"lion.{s}", x=lions, z=turn + apart * k)
            self.rig.turn(f"jaw.{s}", x=jaws)

    def trail(self, lift=0.0, sway=0.0, drape=0.0, back=0.0):
        """The backrest is in the way of a tail that lifts and of a banner that swings ahead."""
        for i in range(3):
            self.rig.turn(f"tail{i + 1}", x=lift * (1 - 0.2 * i), z=sway * (0.6 + 0.3 * i), y=sway * 0.4)
        self.rig.turn("drape", x=drape)
        self.rig.turn("back", x=back)

    # Loops

    def idle(self, p):
        """A slow breath, and one paw that would rather be elsewhere."""
        a = 2 * PI * p
        breath, late = math.sin(a), math.sin(a - 0.8)
        tap = [max(0.0, math.sin(PI * (p - t) / 0.10)) if t < p < t + 0.10 else 0.0 for t in (0.50, 0.62)]
        scrape = ease((p - 0.74) / 0.10) * (1 - ease((p - 0.86) / 0.1))
        self.body(up=-0.015 + 0.022 * breath, pitch=1.3 * late, roll=1.5 * math.sin(a + 0.6), aside=0.012 * math.sin(a + 0.6))
        self.stand(but=("front.L",))
        self.step("front.L", ahead=0.10 * sum(tap) + 0.05 * scrape, up=0.10 * sum(tap), tilt=-26 * sum(tap) + 5 * scrape)
        self.looks(4 + 4 * late, 9 + 7 * breath, 12 * math.sin(a - 0.4), 5 * breath)
        self.trail(6 * breath, 20 * math.sin(a) + 9 * math.sin(2 * a + 1), 2 + 2 * late, 0.6 * breath)

    def run(self, p):
        """A heavy walk. Opposite corners step together, the hind one a little earlier."""
        a = 2 * PI * p
        bob = math.sin(2 * a - 0.9)
        self.body(up=-0.05 + 0.028 * bob, pitch=2 + 2.2 * math.sin(2 * a + 0.4), roll=3.6 * math.sin(a), aside=0.03 * math.sin(a), turn=2.5 * math.cos(a))
        for name, late in (("front.L", 0.0), ("hind.R", 0.07), ("front.R", 0.5), ("hind.L", 0.57)):
            ahead, up, tilt = WALK.paw(p + late)
            self.step(name, ahead - (0.03 if name.startswith("front") else -0.05), up, tilt)
        self.looks(-4 + 5 * bob, 12 + 5 * bob, -3 * math.cos(a))
        self.trail(-10 + 6 * bob, 16 * math.sin(a), 11 + 5 * bob, -1.2 * bob)

    def charge(self, p):
        """A gallop: both front paws reach out together, then both hind ones throw the body on."""
        a = 2 * PI * p
        self.body(up=-0.05 + 0.075 * math.sin(a - 0.5), pitch=4 + 10 * math.sin(a + 1.0), ahead=0.05 * math.sin(a))
        for name, late in (("front.L", 0.0), ("front.R", 0.07), ("hind.L", 0.50), ("hind.R", 0.57)):
            ahead, up, tilt = GALLOP.paw(p + late)
            swing = max(0.0, 1 - abs(((p + late) % 1) - 0.62) / 0.38)
            self.step(name, ahead * (1 + 0.25 * swing) + (0.05 if name.startswith("front") else 0.0), up, tilt)
        self.looks(-12 - 9 * math.sin(a + 1.0), 30 + 6 * math.sin(a))
        self.trail(-26 + 12 * math.sin(a - 0.6), 6 * math.sin(a), 34 + 9 * math.sin(a - 1), -2 - 1.5 * math.sin(a))

    def teeter(self, p):
        """The floor ended EDGE ahead of the origin. Its belly lies on the brink, and only the hind claws still hold."""
        a = 2 * PI * p
        sway = math.sin(a)
        self.body(up=-0.40 + 0.03 * sway, ahead=0.20, pitch=27 + 4.0 * sway, roll=3.5 * math.sin(a + 1.2))
        for name, k in (("hind.L", 1), ("hind.R", -1)):
            slip = 0.045 * max(0.0, math.sin(a * 2 + k * 1.2))
            self.step(name, ahead=-0.06 + slip, tilt=20 + 9 * sway, aside=0.10 * k)
        for name, k in (("front.L", 1), ("front.R", -1)):
            b = a * 2 + (PI if k < 0 else 0)
            hip = self.rig.place("body", LEGS[name].hip)
            self.leg(name, hip + Vector((0.13 * k, -0.52 - 0.22 * math.cos(b), -0.30 + 0.27 * math.sin(b))), tilt=5 - 45 * math.sin(b + 0.7))
        self.looks(-26 + 7 * math.sin(a + 0.5), 34 + 8 * math.sin(2 * a), 10 * math.sin(a), 10)
        self.trail(-14 + 20 * sway, 26 * math.sin(2 * a), 1 + sway, 2 * sway)

    # Once

    def windup(self, p):
        """It sits back on its haunches and drags the front claws over the marble. The charge starts from the last frame."""
        t = p * WINDUP
        down = ease(t / 16)
        coil = ease((t - 34) / 10)
        self.body(up=-0.20 * down - 0.04 * coil, ahead=-0.24 * down - 0.05 * coil, pitch=-3 * down + 9 * coil, roll=2.5 * math.sin(t * 0.42) * down * (1 - coil))
        for name in ("hind.L", "hind.R"):
            self.step(name)
        for name, begin in (("front.R", 8), ("front.L", 21)):
            s = (t - begin) / 15
            reach = through([(0, 0.0), (0.3, 0.26), (0.42, 0.26), (0.9, -0.10), (1.0, -0.05)], min(1, max(0, s)))
            lift = 0.17 * math.sin(PI * min(1, max(0, s / 0.42))) if s > 0 else 0.0
            drag = ease((s - 0.4) / 0.1) * (1 - ease((s - 0.9) / 0.1))
            self.step(name, ahead=reach, up=lift + 0.02 * drag, tilt=-20 * lift / 0.17 + 17 * drag)
        shake = math.sin(t * 2.1) * down
        self.looks(16 * down - 20 * coil, 8 + 24 * down + 1.5 * shake, 2.0 * shake)
        self.trail(9 * down, 14 * math.sin(t * 0.35) * down, 3 * down, 3 * down + 0.5 * shake)

    def claw(self, p):
        """The right forepaw goes up, stays there, and comes down ahead at CLAW_HIT."""
        t = p * CLAW
        up = ease(t / 20)
        hit = min(1.0, max(0.0, (t - CLAW_HIT + 6) / 6)) ** 1.8
        rest = ease((t - CLAW_HIT - 9) / (CLAW - CLAW_HIT - 9))
        high, low = up * (1 - hit), hit * (1 - rest)
        shake = math.sin(t * 2.3) * high * (t > 18)
        jolt = math.exp(-max(0, t - CLAW_HIT) / 3) * (t >= CLAW_HIT)
        self.body(
            up=0.09 * high - 0.14 * low - 0.03 * jolt, ahead=-0.16 * high + 0.20 * low, aside=0.10 * high,
            pitch=-15 * high + 12 * low, roll=-9 * high + 7 * low + 0.4 * shake, turn=-9 * high + 11 * low,
        )
        self.stand(but=("front.R",))
        home = LEGS["front.R"].ankle
        raised, struck = Vector((-1.00, -0.48, 2.12)), Vector((-0.42, -1.24, SOLE + 0.01))
        spot = home.lerp(raised, up)
        if hit > 0:
            # Out and over, not straight through the air.
            bow = Vector((-0.05, -0.55, 0.25)) * math.sin(PI * hit)
            spot = raised.lerp(struck, hit) + bow
        if rest > 0:
            spot = struck.lerp(home, rest) + Vector((0, 0, 0.16 * math.sin(PI * rest)))
        self.leg("front.R", spot, tilt=-78 * high - 2 * shake + (0 if rest else 8 * low), bend=Vector((-0.5, 1, -0.3)))
        self.looks(-8 * high + 14 * low, 10 + 28 * high - 8 * low, -14 * high + 10 * low)
        self.trail(-14 * high + 18 * low, 14 * math.sin(t * 0.3), 6 * low, 2 * high - 3 * low)

    def hurt(self, p):
        hit = through([(0, 0.0), (0.22, 1.0), (0.45, 0.8), (1, 0.0)], p)
        self.body(up=-0.07 * hit, ahead=-0.13 * hit, pitch=-9 * hit, roll=8 * hit, turn=-6 * hit)
        self.stand()
        self.looks(-24 * hit, 9 + 28 * hit, 0, 16 * hit)
        self.trail(8 * hit, 20 * hit, 10 * hit, -5 * hit)

    def collapse(self, p):
        """The right legs fold, it comes down on its belly, rolls onto its right side and does not get up."""
        t = p * COLLAPSE
        buckle = ease(t / 14)
        drop = min(1.0, max(0.0, (t - 10) / 14)) ** 1.8
        over = min(1.0, max(0.0, (t - 26) / 30)) ** 2.2
        rock = math.exp(-max(0, t - 56) / 7) * math.sin(max(0, t - 56) * 0.42) * 7 if t > 56 else 0.0
        limp = ease((t - 24) / 34)
        roll = 5 * buckle + 9 * drop + 68 * over - abs(rock)
        self.body(pitch=9 * buckle * (1 - over) + 2 * over, roll=roll, turn=-10 * over)
        sink = through([(0, 0.0), (8, -0.03), (24, -0.52), (90, -0.52)], t)
        # Once it lies down, the floor carries it: never through it, never above it.
        if t > 14:
            lowest = min(self._lowest(), 0.0) if drop < 1 else self._lowest()
            settled = -lowest
            sink = max(sink, settled) if drop < 1 else settled
        self.rig.moved["body"] = (-0.25 * over, 0.0, sink)
        for name, leg in LEGS.items():
            k = SIDES[name[-1]]
            fore = -1 if name.startswith("front") else 1
            planted = leg.ankle + Vector((0.10 * k * drop, 0.12 * fore * drop, 0))
            curled = leg.hip + Vector((0.10 * k, 0.40 * fore, -0.42 + (0.05 if k > 0 else 0.16)))
            free = self.rig.place("body", curled)
            free.z = max(free.z, 0.13)
            spot = planted.lerp(free, limp)
            droop = 35 * limp * (1 + 0.15 * math.sin(max(0, t - 50) * 0.4) * math.exp(-max(0, t - 50) / 12))
            body = self.rig.whole("body")
            self.leg(name, spot, tilt=droop, spin=Quaternion().slerp(body, limp))
        self.looks(20 * limp - 14 * drop * (1 - limp), 10 + 26 * drop, 0, 8 * drop)
        self.trail(8 * drop - 30 * limp, -16 * over, 3 * drop, 0.4 * rock)

    def _lowest(self):
        """How deep the body's own corners reach, for a body that has not been moved."""
        self.rig.moved["body"] = (0, 0, 0)
        turn, head = self.rig.whole("body"), Vector(BODY)
        return min((head + turn @ (corner - head)).z for corner in CORNERS)


# The hull of the seat, the arms and the backrest, which is what it lies on.
CORNERS = [Vector((x * k, y, z)) for k in (-1, 1) for x, y, z in (
    (0.80, -0.56, 0.90), (0.80, 0.56, 0.90), (0.80, -0.62, 1.42), (0.80, 0.50, 1.36), (0.60, -0.56, 0.70), (0.60, 0.60, 0.70),
    (0.72, 0.62, 1.70), (0.38, -0.94, 0.38),
)] + [Vector((0.68, 0.72, 2.45))]


if __name__ == "__main__":
    start()
    rig = skeleton()
    for part in (chassis, cushion, arms, backrest, legs, tail):
        part()
    beast = Beast(rig)
    for name, frames, pose, loops, every in (
        ("idle", 150, beast.idle, True, 3), ("run", WALK.frames, beast.run, True, 1), ("charge", GALLOP.frames, beast.charge, True, 1),
        ("windup", WINDUP, beast.windup, False, 1), ("claw", CLAW, beast.claw, False, 1), ("teeter", TEETER, beast.teeter, True, 1),
        ("hurt", HURT, beast.hurt, False, 1), ("collapse", COLLAPSE, beast.collapse, False, 1),
    ):
        rig.clip(name, frames, pose, loops, every)
    finish("walking_throne", rig)
