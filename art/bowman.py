"""Whoever carries a long bow: its skeleton, the bow itself, and how it is drawn."""
from acting import *  # noqa: F403

HIP, KNEE, ANKLE = (0.09, 0.0, 0.74), (0.10, -0.02, 0.42), (0.11, 0.0, 0.085)
SHOULDER, ELBOW, WRIST = (0.20, 0.0, 1.16), (0.27, 0.02, 0.93), (0.30, -0.04, 0.71)
BUILD = Build(HIP, KNEE, ANKLE, 0.18, SHOULDER, ELBOW, WRIST, waist=0.80, chest=0.98, neck=1.24, crown=1.5)
GAIT = Gait(speed=3.5, frames=28, stance=0.29, front=-0.2)
DRAW, LENGTH = 60, 78
STRING_PULL = 0.34

EXTRAS = {
    "string": ("hand.L", (0.30, 0.10, 0.71), (0.30, 0.16, 0.71)),
    "arrow": ("string", (0.30, 0.10, 0.71), (0.30, -0.02, 0.71)),
    "cape1": ("chest", (0, 0.12, 1.18), (0, 0.16, 0.95)),
    "cape2": ("cape1", (0, 0.16, 0.95), (0, 0.2, 0.68)),
}


def bow():
    """Built upright in the left fist; the string's middle follows the drawing hand."""
    on("hand.L")
    x, y, z = 0.30, -0.095, 0.71
    limb = [(-0.62, 0.17), (-0.5, 0.1), (-0.3, 0.01), (-0.1, -0.03), (0.1, -0.03), (0.3, 0.01), (0.5, 0.1), (0.62, 0.17)]
    for (h1, b1), (h2, b2) in zip(limb, limb[1:]):
        tube("wood", (x, y + b1, z + h1), (x, y + b2, z + h2), 0.02 + 0.012 * (1 - abs(h1)), 0.02 + 0.012 * (1 - abs(h2)), 5)
    for h in (-0.62, 0.62):
        lathe("gold", [(0.026, -0.03), (0.0005, 0.05 if h > 0 else -0.09)], (x, y + 0.17, z + h), n=5)
    lathe("dark_leather", [(0.036, -0.07), (0.036, 0.07)], (x, y - 0.03, z), n=6)
    middle = Vector((x, 0.10, z))
    for h in (-0.62, 0.62):
        end = Vector((x, y + 0.17, z + h))
        weigh(tube("bone", end, middle, 0.006, 0.006, 3), lambda place: {"string": 1.0} if abs(place.z - z) < 0.1 else {"hand.L": 1.0})
    on("arrow")
    tube("wood", (x, 0.10, z), (x, -0.6, z), 0.013, 0.013, 4)
    lathe("ember", [(0.034, 0), (0.0005, 0.09)], (x, -0.59, z), (PI / 2, 0, 0), n=5)


CLOAK = Dangling(("cape1", "cape2"), bounces=1.5, calm=0.30, heavy=0.9, airy=0.75, covers="back", least=0.10, highest=75)
FLAT = Vector((0, 0, 1))


class Bowman(Actor):
    """Tall, patient and dry in the joints. The whole back draws the bow, and lets go with it."""

    LOW_BOW = limb(heading(-50, -1.6), heading(-15, -0.9), heading(-10, -0.3), heading(170, 1.2))
    HOME = Stance(
        pelvis=(0, 0, -0.03), hips=(0, 0, -10), spine=(7, 0, 0), chest=(8, 0, 0), head=(-12, 0, 10),
        left=(-0.09, 0, 0, 0.03), right=(0.09, 0, 0, 0.045),
        right_arm=limb(heading(60, -2.0), heading(20, -1.0)), left_arm=LOW_BOW,
    )

    def idle(self, p):
        """Sways like something hung up, listens, and tilts its head at what it hears."""
        self.rig.sized["arrow"] = 0.001
        breath, lean = wave(p, 0, 2), wave(p)
        hark = glance(p, 0.30, 0.52, 0.05) - 0.7 * glance(p, 0.74, 0.88, 0.04)
        self.show(replace(
            self.HOME,
            pelvis=(0.032 * lean, 0, -0.03 + 0.008 * breath - 0.012 * abs(lean)),
            hips=(0, 3 * lean, -10 + 4 * lean),
            spine=(7 - breath, -3 * lean, -2 * lean + 4 * hark),
            chest=(8 - 2 * wave(p, 0.08, 2), -2.5 * lean, 6 * hark),
            head=(-12 + 3 * wave(p, 0.2, 2) + 3 * hark, 13 * hark, 10 + 24 * hark),
            right_arm=limb(heading(60, -2.0), heading(20 + 14 * wave(p, 0.12), -1.0 + 0.10 * wave(p, 0.15, 2)), heading(20 + 24 * wave(p, 0.2), -0.7 + 0.25 * wave(p, 0.25, 2))),
            left_arm=limb(
                heading(-50, -1.6), heading(-15 + 5 * wave(p, 0.1), -0.9 + 0.08 * wave(p, 0.12, 2)),
                heading(-10 + 7 * wave(p, 0.15), -0.3 + 0.09 * wave(p, 0.2, 2)), heading(170, 1.2),
            ),
        ))

    def run(self, p):
        """Long, loose strides. The bow is kept low and steady, everything else rattles along."""
        rig, swing = self.rig, math.cos(2 * PI * (p - 0.02))
        bob, late, sway = math.sin(4 * PI * p - 0.75 * PI), math.sin(4 * PI * p - 1.25 * PI), math.sin(2 * PI * p + 0.3)
        rig.sized["arrow"] = 0.001
        rig.moved["pelvis"] = (0.03 * sway, 0, -0.075 + 0.045 * bob)
        rig.turn("pelvis", x=7, y=5 * sway, z=-13 * swing)
        self.step(p, GAIT)
        rig.turn("spine", x=12 - 3 * bob, y=-4 * sway, z=11 * swing)
        rig.turn("chest", x=9 - 4 * late, y=-3 * sway, z=12 * swing)
        rig.turn("head", x=-21 + 7 * late, y=6 * sway, z=-10 * swing)
        after = math.cos(2 * PI * (p - 0.10))
        self.limb("L", limb(
            heading(-55, -1.5) + Vector((0, 0.45 * swing, 0)), heading(-14, -0.8 + 0.12 * late) + Vector((0, 0.15 * after, 0)),
            heading(-8 + 6 * after, -0.25 + 0.16 * late), heading(170, 1.2),
        ))
        self.arm("R", heading(45, -1.4) + Vector((0, -1.05 * swing, 0)), heading(12 - 16 * after, -0.25 + 0.55 * after), heading(0, 0.55 * after - 0.1))

    def attack(self, p):
        """Over the shoulder for an arrow, up with the bow, and the back bends as far as the string does."""
        t, home = p * LENGTH, self.HOME
        ahead = limb(heading(0, 0.0), heading(0, 0.0), heading(0, 0.0), FLAT)
        fetch = replace(
            home, pelvis=(0.0, 0.02, -0.08), hips=(2, 0, -20), spine=(10, 0, -10), chest=(8, 0, -12), head=(-14, 0, 36), right=(0.15, 0.07, 6, 0.07),
            left_arm=limb(heading(-35, -0.9), heading(-8, -0.4), heading(0, -0.1), heading(180, 2.0)),
        )
        nocked = replace(
            home, pelvis=(0.0, 0.03, -0.09), hips=(0, 0, -32), spine=(3, 0, -20), chest=(3, 0, -20), head=(-10, 0, 72),
            left=(-0.20, 0, 0, 0.04), right=(0.20, 0, 0, 0.09), left_arm=ahead,
        )
        drawn = replace(nocked, pelvis=(0.0, 0.08, -0.12), hips=(-3, 0, -36), spine=(-5, 0, -22), chest=(-6, 0, -24), head=(-2, 6, 82))
        aimed = replace(drawn, pelvis=(0.0, 0.09, -0.13), chest=(-8, 0, -25), head=(-3, 9, 83))
        loosed = replace(
            aimed, pelvis=(0.0, 0.0, -0.10), hips=(3, 0, -24), spine=(8, 0, -14), chest=(8, 0, -10), head=(-14, 0, 48), right=(0.19, 0.02, 14, 0.09),
            left_arm=limb(heading(0, -0.12), heading(4, -0.35), heading(8, -0.75), heading(180, 0.6) + FLAT),
        )
        self.act([(0, home), (9, fetch), (18, nocked), (40, drawn), (DRAW, aimed), (DRAW + 5, loosed), (LENGTH, home)], t, LEADS | dict.fromkeys(("left_arm", "head", "spine", "chest"), 0.0))
        rig, held = self.rig, t < DRAW
        pulled = ease((t - 19) / 23) if held else 0.0
        if held and pulled > 0.5:
            shake = 0.7 * math.sin(t * 2.4) * (pulled - 0.5)
            rig.turned["chest"] = rig.turned["chest"] @ Quaternion((1, 0, 0), math.radians(shake))
        rig.moved["string"] = (0, STRING_PULL * pulled if held else 0.035 * math.sin((t - DRAW) * 1.9) * math.exp(-(t - DRAW) / 3), 0)
        rig.sized["arrow"] = max(0.001, ease((t - 13) / 5)) if held else 0.001
        string = rig.place("string", (0.30, 0.10, 0.71))
        # The hand: hanging, over the shoulder, on the string, thrown back by the shot, hanging.
        rest, quiver, flung = (rig.place("chest", at) for at in ((-0.32, -0.05, 0.78), (-0.15, 0.17, 1.38), (-0.46, 0.26, 1.10)))
        go = flow([(0, (0.0, 0.0, 0.0)), (8, (1.0, 0.0, 0.0)), (10, (1.0, 0.0, 0.0)), (18, (0.0, 1.0, 0.0)), (DRAW, (0.0, 1.0, 0.0)), (DRAW + 5, (0.0, 0.0, 1.0)), (DRAW + 8, (0.0, 0.0, 1.0)), (LENGTH, (0.0, 0.0, 0.0))], t)
        there = rest + (quiver - rest) * go[0] + (string - rest) * go[1] + (flung - rest) * go[2]
        self.reach("R", there, heading(110, 0.35 + 0.9 * go[0] - 0.9 * (1 - sum(go))))

    def hurt(self, p):
        """Bones: the skull goes last and furthest."""
        struck = replace(
            self.HOME, spine=(-19, 5, -8), chest=(-20, 6, -26), head=(32, -18, -14),
            right_arm=limb(heading(100, -0.3), heading(75, 0.4), heading(50, 0.9)), left_arm=limb(heading(-75, -0.7), heading(-40, -0.2), heading(-25, 0.35), heading(170, 1.2)),
        )
        bent = replace(
            self.HOME, spine=(15, 0, 3), chest=(15, 0, 6), head=(-22, 9, 16),
            right_arm=limb(heading(45, -1.8), heading(0, -0.8)), left_arm=limb(heading(-42, -1.6), heading(-5, -0.8), heading(0, -0.35), heading(170, 1.2)),
        )
        self.rig.sized["arrow"] = 0.001
        self.recoil(self.HOME, struck, bent, HURT)(p)


HURT = 22


def record(rig):
    moves = Bowman(rig, BUILD)
    rig.clip("idle", 220, dangle(rig, [CLOAK], moves.idle, 220, loops=True, wind=(0, 0.4, 0)), loops=True, every=2)
    rig.clip("run", GAIT.frames, dangle(rig, [CLOAK], moves.run, GAIT.frames, loops=True, wind=(0, GAIT.speed, 0)), loops=True)
    rig.clip("attack", LENGTH, dangle(rig, [CLOAK], moves.attack, LENGTH, wind=(0, 0.4, 0)))
    rig.clip("hurt", HURT, dangle(rig, [CLOAK], moves.hurt, HURT, wind=(0, 0.4, 0)))
