"""How the knight handles the antique pistol: one hand, side on, like a duellist who knows that he is watched.

The rules shoot the moment the button is pressed: the barrel lies on the line at frame 2 (`SHOT`) and kicks after it.
What the kick throws up is the way to the next shot. Every clip is called `antique_pistol_<what>`. Those that share
the name of a common clip (idle, run, run_back, hurt, dash_end, ice_wave, flame_wave) stand in for it, because a gun
cannot be carried like a blade.
The scene leaves out hips and legs while he runs, so what has to be aimed well there turns only the chest.
"""
from sword_play import *  # noqa: F403

NAME = "antique_pistol_"
# 60 / 3.2 shots a second.
PACE = 19
# The game reads every second frame, so what matters stands on even ones.
SHOT, KICKED = 2, 4
RELOAD, BEAM = 84, 96
# How high the barrel lies over the fist, as in items/pistol.py.
BORE = 0.118
# On his hip, and the elbow out.
AKIMBO = {"off": (-112, 0.82, 0.27)}


def level(angle):
    """Where the lock looks when the barrel points there and the butt hangs down."""
    return heading(angle + 90, 0.1)


class PistolPlay(SwordPlay):
    # The gun kicks, and the body can only answer.
    body_leads, blade_lags = 0.0, 0.0

    def rest(self):
        self.idle(0)

    def shoot(self, name, keys, **options):
        self.act(NAME + name, keys, **options)

    # Standing and running with it

    def idle(self, p):
        """Muzzle up and a hand on the hip. Out of boredom he spins the gun around his finger."""
        self.moves.idle(p)
        seconds = p * 12
        breath = math.sin(seconds * PI)
        look = ease((seconds - 6.0) / 0.9) * (1 - ease((seconds - 9.2) / 1.1))
        turns = 720 * ease((seconds - 6.9) / 1.3)
        self.moves.arm(
            "R",
            heading(50, -1.1).lerp(heading(40, -0.62), look),
            heading(8, 0.03 * breath).lerp(heading(4, 0.62), look),
            pointing(mix(46, -8, look), mix(60 + 2 * breath, 24, look) - turns),
            level(mix(46, -8, look)),
        )
        self.akimbo()

    def akimbo(self):
        hip = self.rig.place("hips", (0.285, -0.03, 0.83))
        self.moves.reach("L", hip, heading(-125, 0.15))

    def run(self, p):
        """The muzzle stays up at the shoulder and swings with the steps."""
        self.moves.run(p)
        swing = math.cos(2 * PI * (p - 0.05))
        bounce = math.sin(4 * PI * p - 0.75 * PI)
        self.moves.arm("R", heading(58 + 8 * swing, -1.25 - 0.12 * bounce), heading(8 + 6 * swing, 0.85 + 0.12 * bounce),
                       pointing(44 + 6 * swing, 66 + 5 * bounce), level(44 + 6 * swing))

    def run_back(self, p):
        """Going away, he keeps the barrel on whoever follows."""
        self.moves.run_back(p)
        swing = math.cos(2 * PI * (p + 0.02))
        bounce = math.sin(4 * PI * p + 0.75 * PI)
        self.moves.arm("R", heading(26, -0.5 + 0.05 * bounce), heading(-2, 0.12 + 0.05 * bounce), pointing(2 * swing, 4 + 2 * bounce), level(2 * swing))

    def hurt(self, p):
        self.moves.hurt(p)
        hit = math.sin(PI * min(1, p + 0.25)) if p < 0.75 else 0.0
        self.moves.arm("R", heading(50 + 20 * hit, -1.1 + 0.9 * hit), heading(8 + 40 * hit, 0.5 * hit), pointing(46 + 20 * hit, 60 + 40 * hit), level(46 + 20 * hit))

    def dash_end(self, p):
        def brake():
            self.moves._brake()
            self.moves.arm("R", heading(70, -0.55), heading(18, 0.35), pointing(8, 34), level(8))

        self.moves._through([(0.0, self.moves._rush), (0.3, brake), (0.45, brake), (1.0, self.rest)], p)

    # How a stance is built

    def _stand(self, s):
        super()._stand(s)
        # Side on, the foot behind him stands across the line.
        out = max(0.0, min(70.0, -(s.hips + s.twist) * 0.75))
        above = self.rig.whole(self.rig.parents["foot.L"])
        self.rig.turned["foot.L"] = above.inverted() @ Quaternion((0, 0, 1), math.radians(out)) @ above @ self.rig.turned["foot.L"]

    def _bend(self, s):
        """However far he is turned, he leans along the line of the shot."""
        rig = self.rig
        for bone, lean, turn in (("pelvis", 0.25, s.hips), ("spine", 0.7, s.hips + s.twist * 0.45), ("chest", 1.0, s.hips + s.twist),
                                 ("head", 0.25, (s.hips + s.twist) * 0.15)):
            goal = Quaternion((1, 0, 0), math.radians(s.lean * lean)) @ Quaternion((0, 0, 1), math.radians(-turn))
            rig.turned[bone] = rig.whole(rig.parents[bone]).inverted() @ goal

    def _arms(self, s, blade, two_handed, paired):
        rig = self.rig
        way = pointing(*blade.blade)
        self.moves.reach("R", around(*s.arm), heading(s.arm[0] + 60, -0.9))
        rig.aim("hand.R", way, level(blade.blade[0]))
        other = around(*s.off)
        if s.follows:
            above = level(blade.blade[0]).cross(way).normalized()
            fist = rig.place("hand.R", side(self.moves.build.wrist, -1))
            other = other.lerp(fist + way * s.grip + above * BORE, min(1.0, s.follows))
        self.moves.reach("L", other, heading(s.off[0] - 14, 0.1).lerp(heading(-100, -0.5), min(1.0, s.follows)))
        if paired:
            rig.aim("hand.L", pointing(*s.off_blade), heading(s.off_blade[0] - 90, 0.15))


# --- the clips ----------------------------------------------------------------------------------

# Side on: the right shoulder, the arm and the barrel are one line.
SIDE_ON = Stance(hips=-30, twist=-44, lean=-3, drop=0.05, ahead=0.02, left=(-0.28, 0, 0), right=(0.26, 0, 0),
                 arm=(3, 1.18, 0.71), blade=(0, 0), **AKIMBO)
STRIDE = {"left": (0.32, 0, 0), "right": (-0.3, 0.06, 30)}
# After the last shot the muzzle smokes over his head, and he lets it.
SMOKING = replace(SIDE_ON, hips=-12, twist=-26, lean=-9, drop=0.06, ahead=-0.05, arm=(32, 1.36, 0.42), blade=(12, 82), off=(-106, 0.9, 0.42))


def series(play):
    """Six shots in one movement. Each kick carries the gun to where the next shot needs it."""
    drawn = replace(SIDE_ON, arm=(8, 1.24, 0.6), blade=(2, 24))
    kicked = replace(SIDE_ON, lean=-9, ahead=-0.02, arm=(8, 1.36, 0.62), blade=(6, 46))
    # Leaning away from it, as if it were nothing.
    aloof = replace(SIDE_ON, hips=-22, twist=-50, lean=-13, ahead=-0.09, drop=0.08, arm=(0, 1.22, 0.64), off=(-128, 0.84, 0.26), right=(0.3, 0, -4))
    aloof_drawn = replace(aloof, arm=(-10, 1.34, 0.5), blade=(-16, 26))
    # The left foot passes, and the gun comes from across the chest.
    passing = replace(SIDE_ON, hips=6, twist=-24, lean=9, drop=0.09, ahead=0.1, arm=(4, 1.12, 0.66), off=(-118, 0.96, 0.46), **STRIDE)
    across = replace(passing, twist=-46, ahead=0.02, arm=(-20, 1.1, 0.46), blade=(-32, 12), off=(-100, 0.84, 0.36))
    # From the hip, without looking.
    hip = replace(SIDE_ON, hips=14, twist=16, lean=-10, drop=0.12, ahead=-0.05, arm=(58, 0.88, 0.44), blade=(0, 2), off=(-74, 1.12, 0.5), **STRIDE)
    swung = replace(hip, twist=34, hips=20, arm=(84, 1.06, 0.48), blade=(24, 28), off=(-60, 1.0, 0.46))
    # Deep and far ahead, and once around with the kick.
    deep = replace(SIDE_ON, drop=0.2, lean=6, ahead=0.12, arm=(2, 1.02, 0.73), right=(0.44, 0, 0), left=(-0.36, 0.03, 20), off=(-140, 1.12, 0.52))
    coiled = replace(deep, ahead=0.02, twist=-22, arm=(26, 0.96, 0.5), blade=(10, 24))
    # From the sky, with the whole man behind it.
    sky = replace(SIDE_ON, drop=-0.02, lean=-10, ahead=-0.06, arm=(16, 1.56, 0.36), blade=(6, 64), off=(-130, 1.2, 0.5), right=(0.2, 0.08, -14), left=(-0.26, 0, 0))
    mighty = replace(SIDE_ON, drop=0.17, lean=10, ahead=0.19, arm=(2, 1.12, 0.74), right=(0.5, 0, 0), left=(-0.36, 0.04, 30), off=(-150, 1.16, 0.56))

    def shot(start, fired, kicked, *after):
        return [(0, start), (SHOT, fired), (KICKED, kicked), *after]

    blows = [
        shot(drawn, SIDE_ON, kicked, (10, replace(kicked, arm=(2, 1.4, 0.56), blade=(-8, 44)))),
        shot(aloof_drawn, aloof, replace(aloof, lean=-19, arm=(8, 1.4, 0.56), blade=(10, 52)), (11, replace(aloof, lean=-6, ahead=-0.02, arm=(-8, 1.34, 0.46), blade=(-24, 40)))),
        shot(across, passing, replace(passing, lean=1, twist=-6, arm=(16, 1.28, 0.6), blade=(18, 44)), (11, replace(passing, lean=-2, twist=20, arm=(52, 1.3, 0.54), blade=(38, 44)))),
        shot(swung, hip, replace(hip, lean=-15, arm=(72, 1.0, 0.42), blade=(10, 44)), (11, replace(hip, hips=-6, twist=0, lean=-2, arm=(46, 1.02, 0.44), blade=(14, 38), left=(-0.05, 0.05, 10), right=(0.05, 0.08, 0)))),
        shot(coiled, deep, replace(deep, lean=-2, arm=(4, 1.24, 0.62), blade=(2, 42), spin=-24),
             (10, replace(deep, spin=-170, drop=0.12, lean=0, ahead=0.02, arm=(20, 1.34, 0.5), blade=(16, 40), right=(0.24, 0.05, 0), left=(-0.2, 0.04, 26))),
             (15, replace(sky, spin=-318, arm=(18, 1.5, 0.4), blade=(10, 54)))),
    ]
    starts = [aloof_drawn, across, swung, coiled, sky]
    for i, (blow, start) in enumerate(zip(blows, starts), 1):
        ready = replace(start, spin=-360.0 if blow[-1][1].spin else 0.0)
        play.shoot(str(i), [*blow, (PACE - 1, ready), (PACE + HOLD, ready)])
    # The kick of the last one goes through the whole body, down to the heels.
    thrown = replace(mighty, lean=-27, drop=0.12, ahead=-0.12, twist=-26, arm=(20, 1.56, 0.44), blade=(14, 98), off=(-128, 1.36, 0.62),
                     right=(0.32, 0.16, -28), left=(-0.42, 0, 0))
    play.shoot("6", [
        (0, sky), (SHOT, mighty), (KICKED, replace(thrown, ahead=0.0, lean=-14, blade=(8, 66), arm=(12, 1.46, 0.54), right=(0.42, 0.04, -10))),
        (8, thrown), (14, replace(thrown, lean=-14, drop=0.13, ahead=-0.12, blade=(16, 88), arm=(28, 1.44, 0.44), right=(0.24, 0, 0), off=(-116, 1.02, 0.5))),
        (22, SMOKING), (32, SMOKING),
    ])


def reload(play):
    """Powder, rod, and a turn around the finger. Only what lies above the belt tells it, so it also works in a run."""
    over = replace(SMOKING, hips=0, twist=16, lean=7, drop=0.05, ahead=0.0, arm=(44, 0.65, 0.43), blade=(-64, 38), off=(-52, 0.74, 0.3),
                   off_blade=(-40, -20), left=(0.14, 0, 0), right=(-0.18, 0, 6))
    pouring = replace(over, twist=24, follows=1.0, grip=0.94, off_blade=(96, -62))
    ramming = replace(over, twist=26, follows=1.0, off_blade=(114, -40))
    loaded = replace(over, twist=10, lean=3, arm=(38, 0.92, 0.44), blade=(-30, 60), off=(-95, 0.88, 0.42), off_blade=(-70, -20))
    done = replace(SIDE_ON, hips=0, twist=-40, lean=-2, arm=(4, 1.16, 0.68), blade=(0, -360), off_blade=(150, -30), left=(-0.2, 0, 0), right=(0.2, 0, 0))

    def watch(frame):
        """He looks at what his hands do, until they are done."""
        share = ease(frame / 10) * (1 - ease((frame - 60) / 10))
        nod = Quaternion((1, 0, 0), math.radians(20 * share))
        play.rig.turned["head"] = Quaternion((0, 0, 1), math.radians(16 * share)) @ play.rig.turned["head"] @ nod

    play.shoot("reload", [
        (0, replace(SMOKING, hips=0)), (8, over), (12, replace(over, off=(-50, 0.7, 0.28))),
        (19, pouring), (23, replace(pouring, grip=0.88)), (27, replace(pouring, grip=0.95)), (31, replace(pouring, grip=0.88)),
        # Out of the stock, over the mouth, and down twice.
        (37, replace(ramming, grip=0.66)), (42, replace(ramming, grip=1.12)), (46, replace(ramming, grip=0.8, lean=11)),
        (50, replace(ramming, grip=1.06)), (54, replace(ramming, grip=0.79, lean=13)), (58, replace(ramming, grip=0.92, follows=0.8)),
        (63, loaded), (67, replace(loaded, arm=(28, 1.02, 0.5), blade=(-10, 30))),
        (74, replace(loaded, twist=-14, arm=(16, 1.1, 0.56), blade=(0, -150))), (RELOAD - 3, replace(done, blade=(0, -352))), (RELOAD, done), (RELOAD + 10, done),
    ], paired=True, more=watch)


def fan(play):
    """All that is left at once, from the left to the right."""
    flank = replace(SIDE_ON, hips=0, twist=-62, lean=6, drop=0.13, arm=(-36, 1.08, 0.5), blade=(-66, 10), off=(-150, 0.9, 0.36), right=(0.3, 0, 0), left=(-0.3, 0.03, 20))
    out = replace(flank, twist=26, lean=2, arm=(52, 1.14, 0.66), off=(-88, 1.06, 0.54))
    keys = [(0, flank)]
    for i in range(6):
        swept = raised([mix(a, b, i / 5) for a, b in zip(flat(flank), flat(out))])
        keys.append((SHOT + 2 * i, replace(swept, blade=(-45 + 18 * i, 1))))
    flung = replace(out, twist=40, lean=-10, drop=0.08, arm=(70, 1.42, 0.52), blade=(62, 62), off=(-92, 1.16, 0.56))
    play.shoot("fan", [*keys, (17, flung), (24, replace(flung, lean=-6, twist=32, arm=(62, 1.36, 0.48), blade=(48, 76)))])


def special(play):
    """The barrel pours out all its light and drives him back over the floor, until his other hand has to help."""
    braced = replace(SIDE_ON, drop=0.17, lean=9, ahead=0.1, arm=(3, 1.12, 0.69), right=(0.42, 0, 0), left=(-0.38, 0.02, 14), off=(-140, 1.1, 0.5))
    start = replace(braced, arm=(10, 1.2, 0.56), blade=(0, 26), ahead=0.04)
    low = replace(start, hips=-10, twist=-12, lean=18, drop=0.24, arm=(34, 0.86, 0.3), blade=(-30, 72), off=(-20, 0.9, 0.3))
    play.shoot("gather", [(0, low), (GATHER, start), (30, start)])

    keys = [(0, start), (SHOT, braced)]
    for frame in range(6, SHOT + BEAM, 4):
        share = (frame - SHOT) / BEAM
        pushed, helps, tremble = ease(share) * 0.6 + share * 0.4, ease((share - 0.22) / 0.16), (-1) ** (frame // 4) * (0.4 + share)
        keys.append((frame, replace(
            braced, ahead=0.1 - 0.34 * pushed, lean=9 + 9 * math.sin(PI * share), drop=0.17 + 0.05 * pushed, twist=-44 + 20 * helps,
            arm=(3 + 5 * helps, 1.12 - 0.02 * share + 0.007 * tremble, 0.69 - 0.13 * helps), blade=(0.5 * tremble, 0.9 * tremble),
            right=(0.42 - 0.3 * pushed, 0, -5 * pushed), left=(-0.38 - 0.28 * pushed, 0.02, 14), follows=helps, grip=0.3,
        )))
    spent = keys[-1][1]
    flung = replace(spent, lean=-20, ahead=-0.3, drop=0.13, twist=-20, arm=(18, 1.54, 0.42), blade=(12, 96), follows=0.0, off=(-122, 1.34, 0.6))
    keys += [(SHOT + BEAM, replace(spent, blade=(0, 0))), (SHOT + BEAM + 5, flung), (SHOT + BEAM + 16, replace(flung, lean=6, drop=0.16, ahead=-0.24, arm=(44, 0.86, 0.42), blade=(24, 6), off=(-84, 0.86, 0.4))),
             (SHOT + BEAM + 24, replace(flung, lean=4, drop=0.13, ahead=-0.2, arm=(46, 0.84, 0.42), blade=(26, 0), off=(-84, 0.84, 0.4)))]

    def blast(frame):
        """What hangs from him flies back from the light."""
        gale = ease((frame - SHOT) / 5) * (1 - ease((frame - SHOT - BEAM) / 14))
        flutter = 9 * math.sin(frame * 0.8)
        play.moves.cape(*(mix(low, high, gale) for low, high in ((16, 50 + flutter * 0.4), (20, 66 - flutter), (24, 76 + flutter * 1.4))), sway=0.12 * gale * math.sin(frame * 0.31))
        play.moves.skirt(mix(8, 4, gale), mix(9, 42 + flutter * 0.6, gale))

    play.shoot("special", keys, more=lambda frame: frame <= SHOT + BEAM + 14 and blast(frame))


def dash_shot(play):
    """Out of the slide, almost lying back."""
    slide = replace(SIDE_ON, drop=0.29, lean=-12, ahead=0.08, arm=(4, 0.98, 0.7), right=(0.58, 0, -6), left=(-0.36, 0.05, 48), off=(-138, 0.98, 0.52))
    play.shoot("dash", [
        (0, replace(slide, drop=0.24, arm=(34, 0.86, 0.46), blade=(12, 30))), (SHOT, slide),
        (KICKED, replace(slide, lean=-20, arm=(10, 1.2, 0.6), blade=(8, 52))), (16, replace(slide, drop=0.22, lean=-8, ahead=0.12, arm=(8, 1.12, 0.6), blade=(4, 20))),
    ])


def record_pistol(moves, stride_frames, rest_frames):
    play = PistolPlay(moves)
    rig = play.rig
    rig.clip(NAME + "idle", rest_frames, play.idle, loops=True, every=4)
    rig.clip(NAME + "run", stride_frames, play.run, loops=True)
    rig.clip(NAME + "run_back", stride_frames, play.run_back, loops=True)
    series(play)
    reload(play)
    fan(play)
    special(play)
    dash_shot(play)
    rig.clip(NAME + "hurt", 16, play.hurt)
    rig.clip(NAME + "dash_end", 26, play.dash_end)
    spells(play, NAME)
