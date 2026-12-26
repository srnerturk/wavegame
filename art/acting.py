"""How the enemies act: a blow taken by the whole body, and cloth, tails and bells that come after it."""
from dataclasses import replace

from biped import *  # noqa: F403

DOWN = Vector((0, 0, -1))
# The body begins a movement from the hips, and the weapon ends it. In frames.
LEADS = {
    "pelvis": 2.0, "hips": 2.0, "left": 2.0, "right": 2.0, "spine": 1.2, "chest": 0.5, "head": 1.0,
    "right_arm": 0.0, "left_arm": -0.8, "more": 0.0,
}
HAND_LAG = 1.2


def limb(upper, fore, hand=None, flat=None):
    """Where an arm points, as numbers one can go between. flat is where the flat of what it holds faces."""
    ways = [Vector(way).normalized() for way in (upper, fore, hand or fore)]
    return tuple(n for way in (*ways, Vector(flat).normalized() if flat else Vector((0, 0, 0))) for n in way)


@dataclass(frozen=True)
class Stance:
    """One moment of the whole body. Turns are (x, y, z) degrees as Rig.turn takes them.
    A foot is (y on the floor, height above it, tilt, how far out)."""

    pelvis: tuple = (0.0, 0.0, 0.0)
    hips: tuple = (0.0, 0.0, 0.0)
    spine: tuple = (0.0, 0.0, 0.0)
    chest: tuple = (0.0, 0.0, 0.0)
    head: tuple = (0.0, 0.0, 0.0)
    left: tuple = (-0.1, 0.0, 0.0, 0.05)
    right: tuple = (0.1, 0.0, 0.0, 0.06)
    right_arm: tuple = limb((-0.3, 0, -1), (0, -0.4, -1))
    left_arm: tuple = limb((0.3, 0, -1), (0, -0.4, -1))
    more: tuple = ()  # What only this body has.


def flow(keys, at):
    """Runs through (frame, numbers) without stopping at each, and never past a turning point."""
    if at <= keys[0][0]:
        return keys[0][1]
    for i, ((t0, a), (t1, b)) in enumerate(zip(keys, keys[1:])):
        if at > t1:
            continue
        before, after = keys[max(0, i - 1)], keys[min(len(keys) - 1, i + 2)]
        long = t1 - t0
        s = (at - t0) / long
        h = ((1 + 2 * s) * (1 - s) ** 2, s * (1 - s) ** 2, s * s * (3 - 2 * s), s * s * (s - 1))
        return tuple(
            h[0] * p + h[1] * long * _slope(before, (t0, a), (t1, b), n) + h[2] * q + h[3] * long * _slope((t0, a), (t1, b), after, n)
            for n, (p, q) in enumerate(zip(a, b))
        )
    return keys[-1][1]


def _slope(before, here, after, n):
    if before[0] == here[0] or here[0] == after[0]:
        return 0.0
    come = (here[1][n] - before[1][n]) / (here[0] - before[0])
    go = (after[1][n] - here[1][n]) / (after[0] - here[0])
    return 0.0 if come * go <= 0 else 2 * come * go / (come + go)


def wave(p, late=0.0, times=1):
    """A swing that comes back once in a loop, or several times. late is a share of its own round."""
    return math.sin(2 * PI * (times * p - late))


def glance(p, begin, end, quick=0.03):
    """0, then 1 between two moments of a loop, then 0: a look, a twitch, a shrug."""
    return ease((p - begin) / quick) * (1 - ease((p - end) / quick))


class Actor(Biped):
    def plant(self, s, foot, height=0.0, tilt=0.0, wide=0.05):
        """Puts the ankle on a place of the floor, whatever the pelvis does. Returns what the leg lacks."""
        rig, k, b = self.rig, SIDES[s], self.build
        hip = rig.place("hips", side(b.hip, k))
        # A foot that tips over its toes lifts the heel.
        height = max(height, b.foot * 0.5 * math.sin(math.radians(max(0.0, tilt))))
        way = Vector((k * (b.ankle[0] + wide), foot, b.ankle[2] + height)) - hip
        long = min(way.length, (self.thigh + self.shin) * 0.998)
        missing = way.length - long
        way.normalize()
        out = Vector((0.25 * k, -1, 0.1))
        out = (out - way * way.dot(out)).normalized()
        along = max(-self.thigh, min(self.thigh, (self.thigh**2 + long**2 - self.shin**2) / (2 * long)))
        knee = way * along + out * math.sqrt(max(0.0, self.thigh**2 - along**2))
        rig.aim(f"thigh.{s}", knee)
        rig.aim(f"shin.{s}", way * long - knee)
        ahead = Vector((k * 0.12 * b.foot, -b.foot * 0.58, -b.ankle[2] * 0.6))
        rig.aim(f"foot.{s}", Quaternion((1, 0, 0), math.radians(tilt)) @ ahead)
        rig.turn(f"toe.{s}", x=-min(35.0, max(0.0, tilt * 0.7)))
        return missing

    def step(self, p, gait, wide=-0.02, lift=1.0):
        """Runs: whatever foot is on the floor stays on its place there."""
        floor = self.build.ankle[2]
        for s, at in (("L", p % 1), ("R", (p + 0.5) % 1)):
            (y, z), tilt = self._running_foot(at, gait)
            missing = self.plant(s, y, (z - floor) * lift, tilt, wide)
            if at < gait.stance * 0.6 and missing > 0.012:
                print(f"MODEL a leg lacks {missing:.3f} m at {at:.2f} of the run")

    def limb(self, s, numbers, late=None):
        upper, fore, _, _ = (Vector(numbers[i : i + 3]) for i in range(0, 12, 3))
        late = late or numbers
        hand, flat = Vector(late[6:9]), Vector(late[9:12])
        self.arm(s, upper, fore, hand, flat if flat.length > 0.05 else None)

    def show(self, stance, late=None):
        rig = self.rig
        rig.moved["pelvis"] = stance.pelvis
        rig.turn("pelvis", *stance.hips)
        for bone in ("spine", "chest", "head"):
            rig.turn(bone, *getattr(stance, bone))
        self.plant("L", *stance.left)
        self.plant("R", *stance.right)
        late = late or stance
        self.limb("R", stance.right_arm, late.right_arm)
        self.limb("L", stance.left_arm, late.left_arm)

    def moment(self, keys, t, leads=LEADS):
        names = [name for name in LEADS if getattr(keys[0][1], name) != ()]
        return Stance(**{name: flow([(frame, getattr(stance, name)) for frame, stance in keys], t + leads[name]) for name in names})

    def act(self, keys, t, leads=LEADS):
        """The body between the stances of a clip, its hips first and its weapon last."""
        now = self.moment(keys, t, leads)
        self.show(now, self.moment(keys, t - HAND_LAG, leads))
        return now

    def recoil(self, home, struck, back, frames):
        """Struck from ahead: thrown back within three frames, then forward past its rest, then still."""
        begin = Stance(**{
            name: tuple(mix(a, b, 0.55) for a, b in zip(getattr(home, name), getattr(struck, name)))
            for name in LEADS if getattr(home, name) != ()
        })
        leads = LEADS | {"spine": 1.0, "chest": 0.4, "head": -1.0, "left_arm": -1.2, "right_arm": -1.0}
        return lambda p: self.act([(0, begin), (3, struck), (6, struck), (frames * 0.62, back), (frames, home)], p * frames, leads)


@dataclass(frozen=True)
class Dangling:
    """A row of bones that hangs on the body. bounces is how often it swings in a second, calm how soon it stops (1 at
    once), heavy how much it hangs down instead of keeping its shape, and airy how much of the wind it takes."""

    bones: tuple
    bounces: float = 1.6
    calm: float = 0.35
    heavy: float = 0.6
    airy: float = 1.0
    # "back" and "front" stay on that side of the body, and a front cloth lies over the knees.
    covers: str = ""
    least: float = 0.06
    highest: float = 65.0  # Degrees it can be lifted from hanging straight down.
    # A cloak lies down where the floor begins: how much of it hangs below the ends of its bones.
    hem: float = None
    is_broad: bool = False  # Hangs level across the back, however crooked the body stands.


STEPS_PER_FRAME = 4
WARM_UP_SECONDS = 3.0


def dangle(rig, things, pose, frames, loops=False, wind=(0, 0, 0), kicks=None):
    """The same pose, with everything loose swung by it. wind is metres per second, or a function of the frame.
    kicks: frame -> metres per second given to the ends."""
    dt = 1 / FPS / STEPS_PER_FRAME
    bones = rig.object.data.bones
    state, past = {}, {}
    kicks = kicks or {}

    def picture(frame):
        """Where everything would be if nothing were loose."""
        rig.clear()
        pose(frame / frames)
        now = {}
        for thing in things:
            first = thing.bones[0]
            body = rig.whole(rig.parents[first])
            now[first] = rig.place(rig.parents[first], bones[first].head_local)
            for bone in thing.bones:
                now[bone, "way"] = (rig.whole(bone) @ rig.rest[bone].col[1]).normalized()
            ahead = body @ Vector((0, -1, 0))
            ahead.z = 0
            now[first, "ahead"] = ahead.normalized()
            now[first, "knees"] = max((rig.whole(f"thigh.{s}") @ rig.rest[f"thigh.{s}"].col[1]).normalized().dot(ahead) for s in SIDES) if thing.covers == "front" else 0.0
        return now

    def tick(frame, now):
        air = Vector(wind(frame) if callable(wind) else wind)
        for step in range(1, STEPS_PER_FRAME + 1):
            share = step / STEPS_PER_FRAME
            for thing in things:
                first = thing.bones[0]
                was = past.get(first, now)
                joint = was[first].lerp(now[first], share)
                ahead = now[first, "ahead"]
                pull = (2 * PI * thing.bounces) ** 2
                brake = 2 * thing.calm * 2 * PI * thing.bounces
                for depth, bone in enumerate(thing.bones):
                    long = bones[bone].length
                    goal = was[bone, "way"].lerp(now[bone, "way"], share).lerp(DOWN, thing.heavy * 0.5).normalized()
                    tip, speed = state.get(bone, (joint + goal * long, Vector((0, 0, 0))))
                    breeze = air * thing.airy * (1 + 0.35 * depth)
                    force = (joint + goal * long - tip) * pull - (speed - breeze) * brake
                    speed = speed + force * dt
                    way = (tip + speed * dt - joint).normalized()
                    if thing.covers:
                        out = -ahead if thing.covers == "back" else ahead
                        least = max(thing.least, now[first, "knees"] * 0.95)
                        short = least - way.dot(out)
                        if short > 0:
                            way = (way + out * short * 1.1).normalized()
                    if way.z > -math.cos(math.radians(thing.highest)):
                        level = Vector((way.x, way.y, 0)).normalized() * math.sin(math.radians(thing.highest))
                        way = level + DOWN * math.cos(math.radians(thing.highest))
                    if thing.hem is not None:
                        deepest = max(0.0, (joint.z - thing.hem) / long)
                        if deepest < 1 and way.z < -deepest:
                            way = Vector((way.x, way.y, 0)).normalized() * math.sqrt(1 - deepest**2) + DOWN * deepest
                    new = joint + way * long
                    if bone in state:
                        speed = (new - tip) / dt
                    state[bone] = (new, speed)
                    joint = new
        for thing in things:
            past[thing.bones[0]] = now
        if frame in kicks:
            for thing in things:
                for bone in thing.bones:
                    tip, speed = state[bone]
                    state[bone] = (tip, speed + Vector(kicks[frame]))

    def ways(now):
        found = {}
        for thing in things:
            joint = now[thing.bones[0]]
            for bone in thing.bones:
                tip = state[bone][0]
                found[bone] = (tip - joint).normalized()
                joint = tip
        return found

    warm = int(WARM_UP_SECONDS * FPS)
    pictures = [picture(frame) for frame in range(frames + 1)]
    if loops:
        for frame in range(-(-warm // frames) * frames):
            tick(frame % frames, pictures[frame % frames])
    else:
        for _ in range(warm):
            tick(-1, pictures[0])
    record = []
    for frame in range(frames + 1):
        # A loop ends in the picture it began with.
        if loops and frame == frames:
            record.append(record[0])
            break
        tick(frame, pictures[frame])
        record.append(ways(pictures[frame]))
    rig.clear()

    def swung(p):
        result = pose(p)
        now = record[round(p * frames)]
        for thing in things:
            across = rig.whole(rig.parents[thing.bones[0]]) @ Vector((-1, 0, 0))
            across.z = 0
            for bone in thing.bones:
                rig.aim(bone, now[bone], across.cross(now[bone]) if thing.is_broad else None)
        return result

    return swung
