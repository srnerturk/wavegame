"""Two-legged characters: one skeleton, one way of planting feet, many bodies."""
from dataclasses import dataclass

from kit import *  # noqa: F403

# L is the character's own left, which is +x while building.
SIDES = {"L": 1, "R": -1}


@dataclass
class Build:
    """Where the joints are, for the left side. z is up and -y is ahead."""

    hip: tuple
    knee: tuple
    ankle: tuple
    foot: float  # From the ankle to the toes.
    shoulder: tuple
    elbow: tuple
    wrist: tuple
    waist: float
    chest: float
    neck: float
    crown: float


@dataclass
class Gait:
    """One planted foot goes from front to back at exactly the running speed."""

    speed: float
    frames: int
    stance: float  # Share of the cycle a foot is on the floor.
    front: float

    @property
    def back(self):
        return self.front + self.speed * self.stance * self.frames / FPS


def side(point, k):
    return (point[0] * k, point[1], point[2])


def heading(angle, rise=0.0):
    """A direction: 0 is ahead, positive degrees are to the character's right. rise is up."""
    a = math.radians(angle)
    return Vector((-math.sin(a), -math.cos(a), rise))


def skeleton(build, extras=None):
    b = build
    pelvis = b.hip[2] + 0.02
    bones = {
        "root": (None, (0, 0, 0), (0, 0, 0.2)),
        "pelvis": ("root", (0, 0, pelvis), (0, 0, pelvis + 0.13)),
        "hips": ("pelvis", (0, 0, pelvis), (0, 0, pelvis - 0.12)),
        "spine": ("pelvis", (0, 0, b.waist), (0, 0, b.chest)),
        "chest": ("spine", (0, 0, b.chest), (0, 0, b.neck - 0.03)),
        "head": ("chest", (0, 0, b.neck), (0, 0, b.crown)),
    }
    for s, k in SIDES.items():
        ankle, wrist = side(b.ankle, k), side(b.wrist, k)
        ball_of_foot = (ankle[0], ankle[1] - b.foot * 0.58, b.ankle[2] * 0.4)
        bones |= {
            f"thigh.{s}": ("hips", side(b.hip, k), side(b.knee, k)),
            f"shin.{s}": (f"thigh.{s}", side(b.knee, k), ankle),
            f"foot.{s}": (f"shin.{s}", ankle, ball_of_foot),
            f"toe.{s}": (f"foot.{s}", ball_of_foot, (ankle[0], ankle[1] - b.foot, ball_of_foot[2])),
            f"upper_arm.{s}": ("chest", side(b.shoulder, k), side(b.elbow, k)),
            f"fore_arm.{s}": (f"upper_arm.{s}", side(b.elbow, k), wrist),
            f"hand.{s}": (f"fore_arm.{s}", wrist, (wrist[0], wrist[1] - 0.12, wrist[2])),
        }
    return Rig(bones | (extras or {}))


class Biped:
    """Poses legs by where the ankles are, and arms by where they point."""

    def __init__(self, rig, build):
        self.rig, self.build = rig, build
        self.thigh = (Vector(build.knee) - Vector(build.hip)).length
        self.shin = (Vector(build.ankle) - Vector(build.knee)).length

    def leg(self, s, ankle, foot_tilt=0.0, wide=0.0):
        """Puts the ankle at (y, height), given a pelvis that may have moved."""
        rig, k = self.rig, SIDES[s]
        drop = rig.moved.get("pelvis", (0, 0, 0))[2]
        y, z = ankle[0], ankle[1] - drop - self.build.hip[2]
        long = min(math.hypot(y, z), (self.thigh + self.shin) * 0.998)
        towards = math.atan2(y, -z)
        bend = math.acos((self.thigh**2 + long**2 - self.shin**2) / (2 * self.thigh * long))
        knee = towards - bend
        end = Vector((0, long * math.sin(towards), -long * math.cos(towards)))
        joint = Vector((0, self.thigh * math.sin(knee), -self.thigh * math.cos(knee)))
        out = Vector((k * (0.07 + wide), 0, 0))
        straight = rig.whole("hips") @ rig.whole("pelvis").inverted()
        rig.aim(f"thigh.{s}", straight @ (joint + out * self.thigh))
        rig.aim(f"shin.{s}", straight @ (end - joint + out * self.shin))
        ahead = Vector((0, -self.build.foot * 0.58, -self.build.ankle[2] * 0.6))
        rig.aim(f"foot.{s}", Quaternion((1, 0, 0), math.radians(foot_tilt)) @ ahead)

    def arm(self, s, upper, fore, hand=None, flat=None):
        self.rig.aim(f"upper_arm.{s}", upper)
        self.rig.aim(f"fore_arm.{s}", fore)
        self.rig.aim(f"hand.{s}", hand or fore, flat)

    def reach(self, s, target, elbow_out):
        """Puts the wrist on a point, with the elbow bent towards a direction."""
        b, k = self.build, SIDES[s]
        shoulder = self.rig.place("chest", side(b.shoulder, k))
        upper = (Vector(b.elbow) - Vector(b.shoulder)).length
        fore = (Vector(b.wrist) - Vector(b.elbow)).length
        way = Vector(target) - shoulder
        long = min(way.length, (upper + fore) * 0.998)
        way.normalize()
        out = (Vector(elbow_out) - way * way.dot(Vector(elbow_out))).normalized()
        along = (upper**2 + long**2 - fore**2) / (2 * long)
        elbow = way * along + out * math.sqrt(max(0.0, upper**2 - along**2))
        self.arm(s, elbow, way * long - elbow)

    def stand(self, ahead=0.13, wide=0.1):
        floor = self.build.ankle[2]
        self.leg("L", (-ahead, floor), wide=wide)
        self.leg("R", (ahead, floor), wide=wide * 1.4)

    def run_legs(self, p, gait):
        self.leg("L", *self._running_foot(p % 1, gait))
        self.leg("R", *self._running_foot((p + 0.5) % 1, gait))

    def _running_foot(self, p, gait):
        floor, size = self.build.ankle[2], (self.thigh + self.shin) / 0.6
        front, back = gait.front, gait.back
        if p <= gait.stance:
            s = p / gait.stance
            lift = ease((s - 0.45) / 0.55)
            return (mix(front, back, s), floor + 0.115 * size * lift), 48 * lift
        y, height, tilt = through(
            [
                (gait.stance, (back, 0.115, 48.0)), (0.42, (back * 1.12, 0.32, 70.0)), (0.60, (back * 0.15, 0.30, 35.0)),
                (0.78, (front * 1.28, 0.23, -8.0)), (0.91, (front * 1.48, 0.09, -14.0)), (1.0, (front, 0.0, 0.0)),
            ],
            p,
        )
        return (y, floor + height * size), tilt
