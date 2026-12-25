"""How the knight fights: series of three blows for every weapon, and one blow out of a dash.

The rules strike the moment the button is pressed, so a blow has no time to wind up. Its weight comes after:
the way back from one blow is the wind-up of the next, and the last pose of a clip's pace is the first
pose of the next clip. Whoever stops striking settles into rest.
Spells, the gathering before a special and the defeat are told with the same stances.
"""
from dataclasses import dataclass, replace

from biped import *  # noqa: F403

# A body is not a board: the hips lead, the arms follow, the blade comes last. In frames.
BODY_LEADS, BLADE_LAGS = 1.2, 0.8
HOLD, SETTLE = 9, 20
# A special slows time down: its 0.4 seconds of gathering are this many frames of the game.
GATHER = 7


@dataclass(frozen=True)
class Stance:
    """Angles are degrees to the knight's right of ahead, heights and ways are metres."""

    ahead: float = 0.0  # How far the pelvis is pushed ahead,
    drop: float = 0.06  # and how far it sinks.
    hips: float = 0.0
    lean: float = 8.0
    twist: float = 0.0  # The chest, further than the hips.
    left: tuple = (0.16, 0.0, 0.0)  # Each foot: how far ahead, how high, how much on its toes.
    right: tuple = (-0.2, 0.02, 12.0)
    arm: tuple = (60.0, 0.95, 0.5)  # The sword hand around the body: angle, height, distance.
    blade: tuple = (0.0, 20.0)  # Where the blade points: angle, rise.
    off: tuple = (-65.0, 0.92, 0.42)
    off_blade: tuple = (-30.0, 10.0)
    grip: float = 0.0  # Where the other hand holds the shaft, ahead of the first one.
    spin: float = 0.0


FIELDS = tuple(Stance.__dataclass_fields__)


def flat(stance):
    values = []
    for name in FIELDS:
        value = getattr(stance, name)
        values += value if isinstance(value, tuple) else (value,)
    return values


def raised(values):
    """The other way around: numbers back into a stance."""
    values, fields = list(values), {}
    for name in FIELDS:
        default = Stance.__dataclass_fields__[name].default
        if isinstance(default, tuple):
            fields[name] = tuple(values.pop(0) for _ in default)
        else:
            fields[name] = values.pop(0)
    return Stance(**fields)


def flow(keys, at):
    """Runs through (frame, numbers) without stopping at each, and never past a turning point."""
    if at <= keys[0][0]:
        return keys[0][1]
    for i, ((t0, a), (t1, b)) in enumerate(zip(keys, keys[1:])):
        if at > t1:
            continue
        before, after = keys[max(0, i - 1)], keys[min(len(keys) - 1, i + 2)]
        s, long = (at - t0) / (t1 - t0), t1 - t0
        h = ((1 + 2 * s) * (1 - s) ** 2, s * (1 - s) ** 2, s * s * (3 - 2 * s), s * s * (s - 1))
        return [
            h[0] * p + h[1] * long * _slope(before, (t0, a), (t1, b), n)
            + h[2] * q + h[3] * long * _slope((t0, a), (t1, b), after, n)
            for n, (p, q) in enumerate(zip(a, b))
        ]
    return keys[-1][1]


def _slope(before, here, after, n):
    if before[0] == here[0] or here[0] == after[0]:
        return 0.0
    come = (here[1][n] - before[1][n]) / (here[0] - before[0])
    go = (after[1][n] - here[1][n]) / (after[0] - here[0])
    return 0.0 if come * go <= 0 else 2 * come * go / (come + go)


def around(angle, height, distance):
    return heading(angle) * distance + Vector((0, 0, height))


def pointing(angle, rise):
    return heading(angle) * math.cos(math.radians(rise)) + Vector((0, 0, math.sin(math.radians(rise))))


class SwordPlay:
    def __init__(self, moves):
        self.moves, self.rig = moves, moves.rig

    def record(self, weapon, pace, blows, two_handed=False, paired=False):
        """blows: for each its (frame, stance) keys. The next blow's first stance is added at the pace."""
        for i, blow in enumerate(blows):
            start = blows[(i + 1) % len(blows)][0][1]
            spun = blow[-1][1].spin
            keys = [*blow, (pace - 1, replace(start, spin=spun)), (pace + HOLD, replace(start, spin=spun))]
            self.act(f"{weapon}_{i + 1}", keys, two_handed, paired)
        self._gather(weapon, blows[-1][0][1], two_handed, paired)

    def _gather(self, weapon, start, two_handed, paired):
        """Sinks under the light it draws in, and rises into the last blow of the series."""
        low = replace(start, hips=start.hips * 0.3, twist=start.twist * 0.2, lean=start.lean + 14, drop=start.drop + 0.12,
                      arm=(20, 0.8, 0.42), blade=(10, -25))
        self.act(f"{weapon}_gather", [(0, low), (GATHER, start), (30, start)], two_handed, paired)

    def act(self, name, keys, two_handed=False, paired=False, settles=True, more=None):
        """keys: (frame, stance). After the last one the knight goes back to rest, unless it is not to settle."""
        keys = [(frame, flat(stance)) for frame, stance in keys]
        last = keys[-1][0]
        frames = last + (SETTLE if settles else 0)

        def pose(p):
            frame = p * frames
            self._pose(keys, frame, ease((frame - last) / SETTLE) if settles else 0, two_handed, paired)
            if more:
                more(frame)

        self.rig.clip(name, frames, pose)

    def _pose(self, keys, frame, rest, two_handed, paired):
        body, arms = raised(flow(keys, frame + BODY_LEADS * ease(frame / 3))), raised(flow(keys, frame))
        blade = raised(flow(keys, max(0, frame - BLADE_LAGS)))
        drag = raised(flow(keys, frame - 5))
        self._stand(body)
        self._cloth(body, drag)
        self._arms(arms, blade, two_handed, paired)
        self.rig.turn("root", z=-body.spin)
        if rest > 0:
            self._settle(rest)

    def _stand(self, s):
        rig = self.rig
        rig.moved["pelvis"] = (0, -s.ahead, -s.drop)
        rig.turn("pelvis", x=s.lean * 0.25, z=-s.hips)
        floor = self.moves.build.ankle[2]
        for name, (ahead, height, tilt), wide in (("L", s.left, 0.1), ("R", s.right, 0.14)):
            self.moves.leg(name, (-ahead + s.ahead, floor + height), tilt, wide)
        rig.turn("spine", x=s.lean * 0.45, z=-s.twist * 0.45)
        rig.turn("chest", x=s.lean * 0.3, z=-s.twist * 0.55)
        rig.turn("head", x=-s.lean * 0.8, z=(s.hips + s.twist) * 0.85)

    def _arms(self, s, blade, two_handed, paired):
        rig = self.rig
        wrist, way = around(*s.arm), pointing(*blade.blade)
        self.moves.reach("R", wrist, heading(s.arm[0] + 60, -0.9))
        rig.aim("hand.R", way, heading(blade.blade[0] + 90, 0.15))
        other = around(*s.off)
        if two_handed:
            other = rig.place("hand.R", side(self.moves.build.wrist, -1)) + way.normalized() * s.grip
        self.moves.reach("L", other, heading(s.off[0] - 40, -0.9))
        if two_handed:
            rig.aim("hand.L", heading(s.blade[0] + 70, 0.1))
        elif paired:
            rig.aim("hand.L", pointing(*blade.off_blade), heading(blade.off_blade[0] - 90, 0.15))

    def _cloth(self, now, before):
        """What hangs from the body comes after it."""
        turn = (now.twist + now.hips + now.spin) - (before.twist + before.hips + before.spin)
        sway = max(-0.7, min(0.7, turn / 90))
        rush = max(0.0, now.ahead - before.ahead) * 70 + abs(turn) * 0.18
        self.moves.cape(14 + rush, 18 + rush * 1.2, 22 + rush * 1.35, sway=sway)
        self.moves.skirt(8 + rush * 0.35, 9 + rush * 0.4)

    def _settle(self, rest):
        rig = self.rig
        turned, moved, spun = rig.turned, rig.moved, rig.turned["root"]
        rig.clear()
        self.moves.idle(0)
        for bone in set(turned) | set(rig.turned):
            goal = rig.turned.get(bone, Quaternion())
            rig.turned[bone] = turned.get(bone, Quaternion()).slerp(goal, rest)
        rig.moved["pelvis"] = Vector(moved["pelvis"]).lerp(Vector(rig.moved["pelvis"]), rest)
        # A whole turn is no turn.
        rig.turned["root"] = spun if rest < 1 else Quaternion()


# --- the series --------------------------------------------------------------------------------


def dawn(play):
    """Three series that follow each other: a dance, a rise and a lunge. The feet change with every blow."""
    ahead_l = {"left": (0.36, 0, 0), "right": (-0.32, 0.06, 32)}
    ahead_r = {"left": (-0.3, 0.06, 32), "right": (0.34, 0, 0)}
    right = Stance(hips=26, twist=42, arm=(92, 1.14, 0.58), blade=(118, 32), off=(-35, 1.02, 0.42), ahead=-0.06, drop=0.09, **ahead_l)
    left = Stance(hips=-28, twist=-48, lean=15, drop=0.14, ahead=0.07, arm=(-48, 0.86, 0.44), blade=(-114, -12),
                  off=(-105, 0.85, 0.42), **ahead_r)
    wide = Stance(hips=30, twist=46, lean=10, drop=0.15, arm=(84, 1.0, 0.6), blade=(110, 8), off=(-50, 1.0, 0.45), **ahead_l)
    # The rise: from the floor to the sky, over the shoulder, and down with the whole weight.
    low = Stance(hips=32, twist=44, lean=22, drop=0.22, ahead=-0.05, arm=(98, 0.62, 0.54), blade=(128, -26), off=(-30, 0.8, 0.42), **ahead_l)
    risen = Stance(hips=-24, twist=-34, lean=-12, drop=0.0, ahead=0.08, arm=(-28, 1.46, 0.46), blade=(-96, 46), off=(-100, 0.95, 0.44), **ahead_r)
    cleft = Stance(hips=22, twist=30, lean=26, drop=0.2, ahead=0.1, arm=(58, 0.74, 0.56), blade=(84, -28), off=(-62, 1.05, 0.44), **ahead_l)
    leap = Stance(hips=14, twist=30, lean=-14, drop=-0.24, ahead=0.02, arm=(52, 1.52, 0.4), blade=(118, 54), off=(-60, 1.3, 0.42),
                  left=(0.1, 0.34, 30), right=(-0.22, 0.42, 50))
    crash = Stance(hips=-14, twist=-24, lean=38, drop=0.3, ahead=0.18, arm=(-6, 0.58, 0.56), blade=(-52, -24), off=(-110, 0.8, 0.5),
                   left=(0.44, 0, 0), right=(-0.34, 0.08, 44))
    # The lunge: across, low around, and far ahead behind the blade.
    over = Stance(hips=22, twist=36, lean=-4, drop=0.05, ahead=-0.05, arm=(76, 1.42, 0.5), blade=(112, 52), off=(-40, 1.05, 0.42), **ahead_l)
    felled = replace(left, lean=22, drop=0.2, arm=(-44, 0.68, 0.46), blade=(-110, -28))
    swept = Stance(hips=26, twist=40, lean=14, drop=0.24, ahead=0.05, arm=(86, 0.78, 0.6), blade=(118, -6), off=(-60, 1.0, 0.46), **ahead_l)
    drawn = Stance(hips=38, twist=46, lean=2, drop=0.18, ahead=-0.16, arm=(104, 0.96, 0.5), blade=(136, 4), off=(-14, 1.05, 0.48),
                   left=(0.12, 0.02, -8), right=(-0.3, 0, 0))
    far = Stance(hips=-30, twist=-40, lean=26, drop=0.26, ahead=0.32, arm=(-14, 1.0, 0.66), blade=(-58, 0), off=(-96, 1.0, 0.5),
                 left=(0.58, 0, 0), right=(-0.4, 0.09, 50))
    play.record("dawn", 24, [
        [
            (0, right),
            (4, replace(left, hips=-14, twist=-26, ahead=0.1, arm=(-15, 0.94, 0.54), blade=(-72, 2))),
            (9, replace(left, twist=-56, blade=(-138, -18))),
        ],
        [
            (0, left),
            (4, replace(right, hips=12, twist=24, lean=11, ahead=0.09, arm=(45, 1.04, 0.62), blade=(72, 18))),
            (9, replace(right, twist=52, lean=0, drop=0.05, ahead=0.06, arm=(88, 1.26, 0.6), blade=(132, 46))),
        ],
        [
            (0, wide),
            (4, replace(wide, spin=-62, drop=0.18, arm=(45, 0.95, 0.62), blade=(4, 0), ahead=0.05)),
            (9, replace(wide, spin=-225, drop=0.16, twist=-6, arm=(8, 0.92, 0.6), blade=(-26, -4), **ahead_r)),
            (15, replace(left, spin=-345, drop=0.17, ahead=0.1, blade=(-66, -8), arm=(-28, 0.9, 0.46))),
            (18, replace(left, spin=-360, drop=0.14, twist=-30, blade=(-60, 30), arm=(-10, 1.05, 0.46))),
        ],
        [
            (0, low),
            (4, replace(risen, hips=-8, twist=-14, lean=2, drop=0.08, arm=(2, 1.16, 0.6), blade=(-52, 22))),
            (10, replace(risen, arm=(-30, 1.5, 0.46), blade=(-104, 54))),
        ],
        [
            (0, risen),
            (4, replace(cleft, hips=8, twist=10, arm=(36, 0.96, 0.62), blade=(62, -8))),
            (9, replace(cleft, twist=36, blade=(98, -32))),
            (15, replace(cleft, drop=0.26, lean=18, arm=(70, 0.86, 0.54), blade=(112, -4))),
        ],
        [
            (0, leap),
            (4, replace(crash, drop=0.18, lean=26, arm=(2, 0.86, 0.6), blade=(-50, -6), left=(0.4, 0, 0))),
            (7, crash),
            (15, replace(crash, drop=0.27, lean=32)),
        ],
        [
            (0, over),
            (4, replace(felled, hips=-12, twist=-22, arm=(-8, 0.94, 0.58), blade=(-62, -8))),
            (9, replace(felled, twist=-54, blade=(-128, -30))),
        ],
        [
            (0, replace(left, drop=0.2, arm=(-52, 0.78, 0.46))),
            (4, replace(swept, hips=10, twist=18, arm=(44, 0.8, 0.62), blade=(68, -4))),
            (10, replace(swept, twist=48, blade=(134, -2))),
        ],
        [
            (0, drawn),
            (4, replace(far, ahead=0.26, drop=0.21, arm=(6, 1.02, 0.68), blade=(-36, 2))),
            (9, replace(far, twist=-50, blade=(-92, -4))),
            (17, replace(far, ahead=0.28, drop=0.22, blade=(-84, 6))),
        ],
    ])
    whirl = replace(far, lean=18, drop=0.24, twist=-16, arm=(6, 0.92, 0.66), blade=(-30, -4))
    play.act("dawn_dash", [
        (0, drawn), (4, replace(far, spin=-20)), (8, replace(whirl, spin=-170)), (13, replace(whirl, spin=-330)),
        (18, replace(far, spin=-360, twist=-50, blade=(-92, -4))),
    ])
    play.act("dawn_throw", [
        (0, replace(left, hips=-34, twist=-54, arm=(-60, 1.0, 0.42), blade=(-124, 6))),
        (4, replace(right, hips=14, twist=26, lean=16, ahead=0.14, drop=0.14, arm=(40, 1.12, 0.68), blade=(62, 12))),
        (12, replace(right, twist=50, lean=8, ahead=0.1, drop=0.11, arm=(84, 1.24, 0.6), blade=(122, 30))),
    ])


def spear(play):
    """Thrusts from the hip and the shoulder, then the whole body behind the point."""
    hip = Stance(hips=34, twist=30, ahead=-0.09, drop=0.09, lean=6, arm=(98, 0.86, 0.36), blade=(-4, 4), grip=0.42,
                 left=(0.22, 0, 0), right=(-0.28, 0, 4))
    high = replace(hip, arm=(80, 1.16, 0.38), blade=(-5, -7), lean=4, drop=0.05, hips=40)
    deep = replace(hip, ahead=-0.16, drop=0.17, hips=42, twist=36, arm=(112, 0.84, 0.42), lean=2, right=(-0.36, 0, 0))
    out = replace(hip, ahead=0.15, drop=0.11, hips=-14, twist=-24, lean=16, arm=(10, 0.98, 0.62), blade=(0, 0), grip=0.06,
                  left=(0.36, 0, 0), right=(-0.3, 0.07, 35))
    lunge = replace(out, ahead=0.3, drop=0.2, hips=-22, twist=-30, lean=24, arm=(6, 0.9, 0.72), blade=(0, 2),
                    left=(0.52, 0, 0), right=(-0.34, 0.09, 45))
    play.record("spear", 33, [
        [(0, hip), (4, out), (10, replace(out, ahead=0.17, blade=(0, -2)))],
        [(0, high), (4, replace(out, arm=(14, 1.08, 0.62), blade=(0, -5))), (10, replace(out, ahead=0.17, arm=(14, 1.06, 0.62), blade=(0, -7)))],
        [(0, deep), (4, replace(lunge, ahead=0.24)), (9, lunge), (17, replace(lunge, ahead=0.27, drop=0.17))],
    ], two_handed=True)
    play.act("spear_dash", [(0, deep), (4, lunge), (14, replace(lunge, ahead=0.28))], two_handed=True)


def hammer(play):
    """Falls from the shoulder, bites into the floor and has to be heaved up again."""
    right = Stance(hips=16, twist=26, lean=-9, ahead=-0.06, drop=0.03, arm=(52, 1.36, 0.36), blade=(150, 48), grip=-0.16,
                   left=(0.2, 0, 0), right=(-0.22, 0, 6))
    left = replace(right, hips=-14, twist=-30, arm=(-6, 1.38, 0.34), blade=(-150, 48))
    tall = replace(right, hips=0, twist=4, lean=-15, ahead=-0.1, drop=0.0, arm=(24, 1.5, 0.3), blade=(178, 62),
                   right=(-0.24, 0.03, 18), left=(0.18, 0, 0))
    down = Stance(hips=-6, twist=-14, lean=30, ahead=0.1, drop=0.2, arm=(8, 0.72, 0.5), blade=(-6, -34), grip=-0.16,
                  left=(0.32, 0, 0), right=(-0.26, 0.04, 26))
    crash = replace(down, lean=40, ahead=0.16, drop=0.3, arm=(6, 0.6, 0.52), blade=(0, -30), left=(0.4, 0, 0), right=(-0.32, 0.07, 42))

    def fall(start, end, heave):
        return [
            (0, start),
            (5, end),
            (8, replace(end, drop=end.drop + 0.03, blade=(end.blade[0], end.blade[1] + 7))),
            (12, end),
            (26, replace(end, lean=end.lean - 6, drop=end.drop - 0.02)),
            (44, heave),
        ]

    play.record("hammer", 67, [
        fall(right, down, replace(left, lean=6, drop=0.12, arm=(-12, 1.0, 0.44), blade=(-96, 2))),
        fall(left, replace(down, hips=8, twist=10, arm=(20, 0.72, 0.5), blade=(6, -34)),
             replace(tall, lean=8, drop=0.13, arm=(30, 0.98, 0.46), blade=(60, 20))),
        fall(tall, crash, replace(right, lean=10, drop=0.16, arm=(48, 0.92, 0.48), blade=(92, -6))),
    ], two_handed=True)
    play.act("hammer_dash", [(0, right), (5, crash), (20, replace(crash, lean=34, drop=0.27))], two_handed=True)


def daggers(play):
    """Both hands in turn, then both at once."""
    coil = Stance(hips=20, twist=34, lean=14, drop=0.12, arm=(72, 1.02, 0.5), blade=(86, 12), off=(-20, 0.92, 0.42), off_blade=(48, 8),
                  left=(0.2, 0, 0), right=(-0.2, 0.03, 18))
    other = replace(coil, hips=-20, twist=-36, arm=(16, 0.9, 0.4), blade=(-62, -4), off=(-74, 1.02, 0.5), off_blade=(-88, 12))
    open_ = replace(coil, hips=0, twist=0, lean=6, drop=0.08, arm=(78, 1.1, 0.52), blade=(82, 24), off=(-78, 1.1, 0.52), off_blade=(-82, 24))
    play.record("daggers", 14, [
        [(0, coil), (4, replace(other, ahead=0.07, arm=(10, 0.94, 0.52), blade=(-46, 0))), (7, replace(other, blade=(-78, -8)))],
        [(0, other), (4, replace(coil, ahead=0.07, off=(-8, 0.94, 0.52), off_blade=(46, 0), hips=14)), (7, replace(coil, off_blade=(72, -6)))],
        [
            (0, open_),
            (4, replace(open_, ahead=0.12, drop=0.15, lean=22, arm=(4, 0.96, 0.5), blade=(-38, 0), off=(-4, 0.88, 0.5), off_blade=(38, 0),
                        left=(0.32, 0, 0), right=(-0.26, 0.06, 34))),
            (8, replace(open_, ahead=0.1, drop=0.13, lean=18, arm=(20, 0.94, 0.5), blade=(-20, 4), off=(-20, 0.9, 0.5), off_blade=(20, 4))),
        ],
    ], paired=True)
    crossed = replace(open_, ahead=0.24, drop=0.22, lean=28, arm=(-10, 0.96, 0.56), blade=(-58, -4), off=(10, 0.86, 0.56),
                      off_blade=(58, -4), left=(0.5, 0, 0), right=(-0.36, 0.08, 44))
    play.act("daggers_dash", [(0, open_), (4, crossed), (12, crossed)], paired=True)


def whip(play):
    """The arm goes first and the lash comes after it."""
    back = Stance(hips=24, twist=36, lean=0, ahead=-0.05, drop=0.05, arm=(98, 1.3, 0.52), blade=(150, 34), off=(-40, 0.98, 0.42))
    across = Stance(hips=-22, twist=-42, lean=12, ahead=0.05, drop=0.09, arm=(-44, 1.0, 0.42), blade=(-138, 12), off=(-110, 0.86, 0.42),
                    left=(0.26, 0, 0), right=(-0.24, 0.05, 26))
    over = replace(back, hips=14, twist=24, lean=-10, arm=(50, 1.5, 0.36), blade=(172, 56), ahead=-0.08, drop=0.02)
    crack = Stance(hips=-8, twist=-16, lean=18, ahead=0.1, drop=0.1, arm=(12, 1.08, 0.66), blade=(-14, 2), off=(-120, 0.9, 0.42),
                   left=(0.32, 0, 0), right=(-0.26, 0.06, 32))
    play.record("whip", 40, [
        [
            (0, back),
            (4, replace(crack, arm=(8, 1.1, 0.62), blade=(-30, 8))),
            (8, replace(crack, twist=-30, arm=(-20, 1.04, 0.5), blade=(-52, -6))),
            (18, replace(across, blade=(-96, -20), arm=(-36, 0.9, 0.44))),
        ],
        [
            (0, across),
            (4, replace(crack, hips=8, twist=18, arm=(34, 1.1, 0.66), blade=(26, 6))),
            (8, replace(crack, hips=14, twist=30, arm=(56, 1.08, 0.62), blade=(54, -4))),
            (18, replace(back, lean=6, arm=(84, 1.0, 0.56), blade=(104, -14))),
        ],
        [
            (0, over),
            (4, replace(crack, lean=24, ahead=0.15, drop=0.14, blade=(0, 6))),
            (9, replace(crack, lean=30, ahead=0.18, drop=0.17, arm=(8, 0.86, 0.6), blade=(-2, -26))),
            (18, replace(crack, lean=22, ahead=0.12, drop=0.12, arm=(24, 0.84, 0.54), blade=(30, -24))),
        ],
    ])
    play.act("whip_dash", [(0, over), (4, replace(crack, lean=28, ahead=0.26, drop=0.2, blade=(0, 4), left=(0.5, 0, 0))),
                           (14, replace(crack, lean=22, ahead=0.2, drop=0.16))])


# --- beside the sword ---------------------------------------------------------------------------


def spells(play):
    """The free hand throws them, and the sword keeps out of the way."""
    away = Stance(hips=-8, twist=-10, arm=(96, 0.86, 0.5), blade=(140, -8), off=(-40, 1.5, 0.4), lean=-4, drop=0.03)
    down = replace(away, hips=22, twist=30, lean=34, drop=0.24, ahead=0.06, off=(-4, 0.5, 0.5), arm=(112, 0.9, 0.5), blade=(150, 12),
                   left=(0.34, 0, 0), right=(-0.28, 0.07, 40))
    play.act("ice_wave", [(0, away), (4, down), (7, replace(down, drop=0.27)), (18, replace(down, drop=0.25))])
    drawn = replace(away, hips=26, twist=34, lean=4, ahead=-0.04, off=(24, 1.02, 0.4))
    thrown = replace(away, hips=18, twist=26, lean=16, ahead=0.1, drop=0.11, off=(-6, 1.14, 0.66), arm=(116, 0.88, 0.5), blade=(158, -4),
                     left=(0.34, 0, 0), right=(-0.28, 0.06, 32))
    swept = replace(thrown, hips=4, twist=2, off=(-52, 1.16, 0.64))
    play.act("flame_wave", [(0, drawn), (4, thrown), (11, swept), (18, swept)])


def defeat(play):
    """The blow throws it back, the knees give way, and at last the head sinks."""
    knees = {"left": (-0.27, 0.0, 78.0), "right": (-0.3, 0.0, 78.0)}
    struck = Stance(lean=-16, ahead=-0.08, drop=0.05, twist=14, arm=(80, 1.2, 0.52), blade=(100, 40), off=(-85, 1.2, 0.5),
                    left=(0.12, 0.03, -8), right=(-0.2, 0, 10))
    giving = replace(struck, lean=6, ahead=0.0, drop=0.2, arm=(70, 0.9, 0.5), blade=(70, 5), off=(-80, 0.85, 0.5),
                     left=(0.0, 0.0, 20), right=(-0.24, 0.02, 45))
    fallen = Stance(lean=14, drop=0.315, ahead=0.0, twist=4, arm=(48, 0.5, 0.48), blade=(40, -16), off=(-62, 0.5, 0.42), **knees)
    upright = replace(fallen, lean=6, drop=0.3)
    sunk = replace(fallen, lean=30, twist=8, drop=0.33, arm=(44, 0.36, 0.46), blade=(38, -9), off=(-40, 0.34, 0.4))

    def bow(frame):
        play.rig.turn("head", x=mix(-8, 26, ease((frame - 34) / 34)), z=-6)

    keys = [(0, struck), (7, struck), (18, giving), (27, fallen), (34, upright), (66, sunk), (100, sunk)]
    play.act("defeat", keys, settles=False, more=bow)


def record_all(moves):
    play = SwordPlay(moves)
    dawn(play)
    spear(play)
    hammer(play)
    daggers(play)
    whip(play)
    spells(play)
    defeat(play)
