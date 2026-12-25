"""The forged parts of the interface. After -- names, only those are made again."""
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from forge import *  # noqa: E402,F403

HUES = {
    "gold": (0.95, 0.50, 0.12), "ice": (0.10, 0.42, 0.85), "ember": (0.95, 0.20, 0.03),
    "rose": (0.70, 0.05, 0.13), "violet": (0.42, 0.10, 0.95),
}
NIGHT = (0.16, 0.06, 0.50)

# --- the card: a church window -----------------------------------------------------------------

HALF, BOTTOM, SPRING, RISE = 1.36, -2.82, 0.75, 1.72
TRANSOM, MIDDLE = -0.20, 0.95


def card_glass(hue):
    """Panes around the picture, set in lead."""
    chance = random.Random(3)
    window = gothic(HALF + .02, TRANSOM, SPRING, RISE)
    pane("lead", window, .12)
    for near, far, count, shift in ((0, .62, 8, 0), (.62, 1.12, 16, .5), (1.12, 1.75, 16, 0), (1.75, 3.4, 16, .5)):
        for i in range(count):
            a, b = (2 * PI * (i + k + shift) / count for k in (0, 1))
            arc = [(far * math.cos(mix(a, b, t / 4)), MIDDLE + far * math.sin(mix(a, b, t / 4))) for t in range(5)]
            back = [(near * math.cos(mix(b, a, t / 4)), MIDDLE + near * math.sin(mix(b, a, t / 4))) for t in range(5)]
            shape = cut(arc + (back if near else [(0, MIDDLE)]), window)
            if not shape:
                continue
            night = chance.choice((0, 0, .15, .75)) if near else 0
            light = .19 * max(.3, 1.15 - far * .33) * chance.uniform(.5, 1.1)
            pane(glass([mix(own, other, night) * light for own, other in zip(HUES[hue], NIGHT)]), shrunk(shape, .022), .09)


def card(metal, trim):
    window = gothic(HALF, BOTTOM, SPRING, RISE)
    pane("dark_slate", [(HALF, BOTTOM), (HALF, TRANSOM), (-HALF, TRANSOM), (-HALF, BOTTOM)], .08)
    moulding(metal, window, stepped(.2, .2), .05)
    moulding(trim, window, half_round(.045, .07, -.03), .02)
    box(metal, (0, 0, TRANSOM), (2 * HALF, .16, .1), bevel=.025)
    box(trim, (0, -.07, TRANSOM), (2 * HALF, .05, .025), bevel=.008)
    lathe(metal, [(.17, 0), (.15, .07), (.0005, .09)], (0, -.06, TRANSOM), FLAT, n=8, sharp=20)
    gem(glass((.8, .42, .10)), 0, TRANSOM, .085, -.14)
    for k in (-1, 1):
        spike(trim, k * .17, TRANSOM, .5, .045, -k * PI / 2, -.08)
        # A slender column with a pinnacle
        at = (k * (HALF + .145), -.1, 0)
        foot, head = BOTTOM - .06, SPRING
        lathe(metal, [(.085, foot), (.085, foot + .2), (.055, foot + .28), (.055, head - .13), (.095, head - .03), (.095, head + .05), (.07, head + .07)], at, n=12)
        for height, wide in ((foot + .26, .07), (head - .01, .09)):
            lathe(trim, [(wide, height), (wide + .015, height + .03), (wide, height + .06)], at, n=12)
        lathe(metal, [(.085, head + .05), (.07, head + .3), (.0005, head + 1.0)], at, n=4, sharp=10)
        ball(trim, (at[0], -.1, head + 1.01), .038, n=8)
    # Crockets climb the arch
    climb = gothic(HALF + .19, BOTTOM, SPRING, RISE + .2, 12)[1:]
    for i in range(3, 12, 2):
        (x, z), (x2, z2) = climb[i], climb[i + 1]
        for k in (-1, 1):
            spike(trim, k * x, z, .13, .045, k * (math.atan2(z2 - z, x2 - x) - PI / 2 - .7), -.06)
    lily(trim, 0, SPRING + RISE + .3, .3, 0, -.1)
    box(metal, (0, -.02, BOTTOM - .08), (2 * HALF + .46, .26, .14), bevel=.03)
    box(trim, (0, -.15, BOTTOM - .04), (2 * HALF + .3, .03, .025), bevel=.008)


# --- the fight ---------------------------------------------------------------------------------


def socket(metal, trim, is_crowned):
    """Holds a picture; the groove inside its ring shows how full it is."""
    ring(metal, (0, 0, 0), .80, .085, FLAT, n=80, sides=12)
    moulding(trim, circle(.90), half_round(.035, .06), -.03)
    moulding(trim, circle(.615), half_round(.04, .07))
    disc("lead", .80, .1)
    for i in range(24):
        ball(trim, (.81 * math.cos(2 * PI * i / 24), -.075, .81 * math.sin(2 * PI * i / 24)), .017, n=8)
    for i in range(4):
        a = PI / 2 * i
        lily(trim, .93 * math.cos(a), .93 * math.sin(a), .26, a - PI / 2, -.03)
        if is_crowned:
            b = a + PI / 4
            spike(metal, .87 * math.cos(b), .87 * math.sin(b), .24, .075, b - PI / 2)
            for c in (b - .24, b + .24):
                spike(trim, .88 * math.cos(c), .88 * math.sin(c), .12, .035, c - PI / 2)


def charge():
    """The light in the groove of a socket. White, so the game can colour it."""
    moulding(glass((1, 1, 1)), circle(.68), half_round(.055, .02))


PETAL = [(0, -.02), (.09, .10), (.118, .24), (.08, .345), (0, .40), (-.08, .345), (-.118, .24), (-.09, .10)]
PETALS = 12


def rose():
    """A round window for the combo. Its petals are lit by the game."""
    ring("iron", (0, 0, 0), 1.0, .06, FLAT, n=80, sides=10)
    moulding("old_gold", circle(1.075), half_round(.03, .05), -.02)
    moulding("old_gold", circle(.55), half_round(.05, .08), -.02)
    disc("lead", 1.0, .1)
    for i in range(PETALS):
        a = PI / 2 - 2 * PI * (i + .5) / PETALS
        shape = moved(PETAL, .575 * math.cos(a), .575 * math.sin(a), a - PI / 2)
        pane(glass((.018, .017, .03)), shape, .04)
        moulding("iron", shape, half_round(.03, .06), .03)
        b = PI / 2 - 2 * PI * i / PETALS
        ball("old_gold", (.955 * math.cos(b), -.04, .955 * math.sin(b)), .024, n=8)
    for i in range(4):
        a = PI / 2 * i
        lily("old_gold", 1.1 * math.cos(a), 1.1 * math.sin(a), .2, a - PI / 2)


def petal():
    pane(glass((1, 1, 1)), moved(shrunk(PETAL, .012), 0, -.19), 0)


def boss_frame():
    """The rail around the boss's life. The space for it is 626 by 20 pixels."""
    long, half = 3.15, .115
    rail = [(long, -half), (long + .16, 0), (long, half), (-long, half), (-long - .16, 0), (-long, -half)]
    moulding("iron", rail, stepped(.10, .13), .05)
    moulding("old_gold", rail, half_round(.03, .05, -.012), .02)
    for k in (-1, 1):
        lathe("iron", [(.2, 0), (.18, .1), (.0005, .13)], (k * (long + .3), 0, 0), FLAT, n=8, sharp=20)
        gem(glass((.75, .05, .03)), k * (long + .3), 0, .085, -.12)
        lily("old_gold", k * (long + .52), 0, .36, -k * PI / 2, -.04)
        spike("iron", k * (long + .27), .15, .26, .06, 0, 0)
        spike("iron", k * (long + .27), -.15, .26, .06, PI, 0)


def eclipse():
    """A sun without light: here the boss changes."""
    for i in range(16):
        a, is_long = 2 * PI * i / 16, i % 2 == 0
        spike("old_gold" if is_long else "iron", .17 * math.cos(a), .17 * math.sin(a), .22 if is_long else .13, .038, a - PI / 2)
    lathe("lead", [(.19, 0), (.17, .07), (.0005, .1)], (0, 0, 0), FLAT, n=32)
    ring("old_gold", (0, -.04, 0), .175, .025, FLAT, n=40, sides=8)


def lancet(rgb, trim):
    """One room on the way: a little window."""
    shape = gothic(.088, -.2, .02, .15, 8)
    pane(glass(rgb), shape, .06)
    moulding(trim, shape, half_round(.035, .06, .012), .03)
    box("iron", (0, .03, -.02), (.014, .03, .3), bevel=.003)


def boss_window(light):
    ring("iron", (0, 0, 0), .19, .032, FLAT, n=40, sides=8)
    disc("lead", .19, .1)
    for i in range(8):
        a = 2 * PI * i / 8
        leaf = moved([(0, 0), (.04, .07), (0, .12), (-.04, .07)], .035 * math.cos(a), .035 * math.sin(a), a - PI / 2)
        pane(glass((.95 * light, .12 * light, .03 * light)), leaf, .05)
        if i % 2 == 0:
            spike("old_gold", .21 * math.cos(a), .21 * math.sin(a), .09, .03, a - PI / 2)


def purse():
    """Hangs from the right edge of the screen."""
    rail = [(1.9, .27), (-1.2, .27), (-1.42, 0), (-1.2, -.27), (1.9, -.27)]
    pane("dark_slate", rail, .08)
    moulding("iron", rail, stepped(.08, .1), .04)
    moulding("old_gold", rail, half_round(.018, .04, -.045), .05)
    lily("old_gold", -1.44, 0, .2, PI / 2)


# --- choices -----------------------------------------------------------------------------------


def plaque(is_lit):
    """A button. Only its middle stretches: the ends are 64 pixels wide."""
    a, b = 1.40, .28
    rail = [(a, -b), (a + .16, 0), (a, b), (-a, b), (-a - .16, 0), (-a, -b)]
    metal, trim = ("old_gold", "bright_gold") if is_lit else ("iron", "old_gold")
    pane("lit_slate" if is_lit else "dark_slate", rail, .07)
    moulding(metal, rail, stepped(.085, .1), .04)
    moulding(trim, rail, half_round(.018, .04, -.05), .05)
    for k in (-1, 1):
        lily(trim, k * (a + .17), 0, .17, -k * PI / 2)
        for s in (-1, 1):
            ball(trim, (k * a, -.05, s * (b + .03)), .035, n=8)


def slab(half, corner, rail):
    """A plate with cut corners that can stretch both ways."""
    c = half - corner
    shape = [(half, -c), (half, c), (c, half), (-c, half), (-half, c), (-half, -c), (-c, -half), (c, -half)]
    pane("dark_slate", shape, .06)
    moulding("iron", shape, stepped(rail, rail * 1.1), .04)
    return shape


def tablet():
    shape = slab(.55, .14, .085)
    moulding("old_gold", shape, half_round(.018, .04, -.05), .05)
    for x in (-1, 1):
        for z in (-1, 1):
            ball("old_gold", (x * .515, -.04, z * .515), .035, n=8)


def mouse():
    """The right button is the lit one."""
    shape = [(x * .075, z * .11) for x, z in circle(1, 32)]
    pane("dark_slate", shape, .03)
    pane(glass((.95, .62, .2)), [(0, .025)] + [(x, z) for x, z in shape if x >= -.001 and z >= .025] + [], .02)
    moulding("silver", shape, half_round(.022, .03), .01)


def ornament():
    for k in (-1, 1):
        lathe("bright_gold", [(.022, .5), (.026, 1.0), (.016, 2.0), (.0005, 3.1)], (0, 0, 0), (0, k * PI / 2, 0), n=8)
        lily("bright_gold", k * .47, 0, .34, -k * PI / 2)
        for x in (1.0, 1.75):
            plate("bright_gold", moved([(-.09, 0), (0, .055), (.09, 0), (0, -.055)], k * x), .06, bevel=.012)
    for i in range(16):
        a, long = 2 * PI * i / 16, .21 if i % 2 == 0 else .12
        spike("bright_gold", .15 * math.cos(a), .15 * math.sin(a), long, .034, a - PI / 2, 0)
    lathe(glass((1, .72, .3)), [(.15, 0), (.12, .05), (.0005, .08)], (0, -.03, 0), FLAT, n=32)
    ring("bright_gold", (0, -.04, 0), .155, .02, FLAT, n=40, sides=8)


def pointer():
    """A forged point that looks up and to the left."""
    edge = moved([(0, 0), (.33, -.77), (.41, -.44), (.77, -.33)], -.41, .47)
    plate("silver", edge, .1, bevel=.035)
    moulding("bright_gold", edge, half_round(.07, .05), .0)
    moulding("ink", edge, half_round(.15, .01), .08)
    ball("sunlight", (-.41 + .34, -.1, .47 - .34), .07, n=12)


def reticle():
    """Four thin rays around a point, open in the middle."""
    for i in range(4):
        a = PI / 4 + i * PI / 2
        spike("moonlight", .3 * math.cos(a), .3 * math.sin(a), .16, .035, a - PI / 2, 0)
        spike("ink", .28 * math.cos(a), .28 * math.sin(a), .23, .065, a - PI / 2, .2)
    ball("moonlight", (0, 0, 0), .05, n=16)
    ball("ink", (0, .2, 0), .08, n=16)

# --- lessons: a board on chains, and the keys that are shown on it --------------------------------


def rounded(wide, tall, corner, n=6, cz=0.0):
    """Half of the width, half of the height, and how round the corners are."""
    shape = []
    for turn, (x, z) in enumerate(((1, 1), (-1, 1), (-1, -1), (1, -1))):
        for i in range(n + 1):
            a = PI / 2 * (turn + i / n)
            shape.append((x * (wide - corner) + corner * math.cos(a), cz + z * (tall - corner) + corner * math.sin(a)))
    return shape


def sloped(wide, high):
    """The side of a key: flat on top, then down to its foot."""
    return [(0, high), (wide * .3, high * 1.05), (wide * .5, high * .8), (wide, 0)]


def raised_key(foot, top):
    """An iron foot with a cap on it. The cap sits higher, so that its front side is seen."""
    pane("lead", foot, .02)
    moulding("iron", foot, half_round(.05, .06), .08)
    pane("key_face", top, -.12)
    moulding("iron", top, sloped(.075, .14), .0)
    moulding("old_gold", top, half_round(.022, .035, -.012), -.125)


def key_cap():
    raised_key(rounded(.33, .34, .09), rounded(.235, .225, .06, cz=.045))


def key_shoulder():
    """The button on the edge of a gamepad: one shoulder hangs lower."""
    outline = [
        (.44, -.27), (.50, -.24), (.52, -.05), (.47, .10), (.36, .20), (.18, .25), (-.42, .25), (-.50, .20),
        (-.52, .10), (-.52, -.18), (-.47, -.25)]
    raised_key(outline, moved(outline, 0, .035, 0, .80))


def key_round():
    raised_key(circle(.36, 48), moved(circle(.265, 48), 0, .035))


def key_stick():
    """The left stick in its gate, and the four ways it goes."""
    ring("iron", (0, 0, 0), .47, .055, FLAT, n=64, sides=12)
    moulding("old_gold", circle(.525), half_round(.028, .045), -.01)
    disc("lead", .47, .08)
    for i in range(4):
        a = PI / 2 * i
        spike("bright_gold", .335 * math.cos(a), .335 * math.sin(a), .085, .07, a - PI / 2, -.06)
    lathe("iron", [(.27, 0), (.285, .1), (.26, .17), (.215, .18), (.19, .14), (.0005, .11)], (0, -.04, 0), FLAT, n=48, sharp=50)
    moulding("old_gold", circle(.225, 48), half_round(.022, .03), -.215)


def key_mouse(lit):
    """One of its buttons shines: -1 is the left one."""
    def body(share):
        points = []
        for x, z in circle(1, 64):
            x, z = (math.copysign(abs(v) ** .84, v) for v in (x, z))
            points.append((.325 * share * x * (1 - .09 * z), .47 * z - math.copysign(.47 * (1 - share) * .7, z) * abs(z)))
        return points

    pane("key_face", body(1), .02)
    for side in (-1, 1):
        inner = [(x, z) for x, z in body(.84) if x > .062 and z > .03]
        button = [(.062, .03), (max(x for x, _ in inner), .03)] + inner + [(.062, max(z for _, z in inner))]
        button = [(side * x, z) for x, z in button]
        if side == lit:
            pane(glass((1.0, .60, .16)), button, -.03)
        moulding("bright_gold" if side == lit else "iron", button, half_round(.032, .05), -.02)
    moulding("iron", body(1), stepped(.065, .11), .03)
    moulding("old_gold", body(1), half_round(.02, .035, -.008), -.02)
    ball("iron", (0, -.05, .22), (.045, .05, .10), n=20)
    ball("bright_gold", (0, -.09, .22), (.024, .05, .066), n=20)
    moulding("old_gold", [(.2, -.08), (0, -.12), (-.2, -.08), (0, -.135)], half_round(.012, .03), -.0)


def signboard():
    """Hangs from the upper edge of the screen. Its corners keep their shape, the middle stretches."""
    half, top, bottom, corner = 1.72, .52, -.92, .17
    shape = [
        (half, bottom + corner), (half, top - corner), (half - corner, top), (-half + corner, top),
        (-half, top - corner), (-half, bottom + corner), (-half + corner, bottom), (half - corner, bottom)]
    pane("dark_slate", shape, .08)
    moulding("iron", shape, stepped(.12, .14), .05)
    moulding("old_gold", shape, half_round(.022, .045, -.05), .05)
    moulding("old_gold", shape, half_round(.02, .04, .118), .05)
    for k in (-1, 1):
        x = k * (half - .40)
        for i in range(6):
            ring("old_gold", (x, -.02, top + .15 + i * .085), .05, .015, FLAT, (.35 if i % 2 else 1, 1, 1), n=20, sides=8)
        lathe("iron", [(.1, 0), (.09, .07), (.0005, .1)], (x, -.08, top + .06), FLAT, n=8, sharp=20)
        gem(glass((.95, .55, .16)), x, top + .06, .045, -.17)
        lily("old_gold", k * (half - .14), bottom + .14, .2, k * PI * .25, -.06)


def slim(is_lit):
    """A narrow button for something beside the main choices. Its ends are 44 pixels wide."""
    a, b = 1.12, .185
    rail = [(a, -b), (a + .12, 0), (a, b), (-a, b), (-a - .12, 0), (-a, -b)]
    metal, trim = ("old_gold", "bright_gold") if is_lit else ("iron", "old_gold")
    pane("lit_slate" if is_lit else "dark_slate", rail, .07)
    moulding(metal, rail, stepped(.06, .08), .04)
    moulding(trim, rail, half_round(.016, .035, -.035), .05)
    for k in (-1, 1):
        lily(trim, k * (a + .12), 0, .13, -k * PI / 2)


def slot(half, tall):
    """A long narrow opening with pointed ends."""
    return [(half, -tall), (half + tall, 0), (half, tall), (-half, tall), (-half - tall, 0), (-half, -tall)]


def rail():
    """Shows how far a goal has come. Its ends are 20 pixels wide, the middle stretches."""
    shape = slot(.84, .075)
    pane("lead", shape, .06)
    moulding("iron", shape, stepped(.05, .07), .03)
    moulding("old_gold", shape, half_round(.014, .03, -.012), .02)
    for k in (-1, 1):
        lathe("old_gold", [(.05, 0), (.04, .04), (.0005, .06)], (k * .955, -.04, 0), FLAT, n=4)


def rail_light():
    """The light in the rail, cut like a gem."""
    pane(glass((1.0, .50, .10)), slot(.84, .062), .02)
    pane(glass((1.0, .74, .34)), [(.84, .004), (.84, .05), (-.84, .05), (-.84, .004)], .0)


def card_rays():
    """Shine from behind the arch of a rare card."""
    middle = .75
    for i in range(23):
        a = PI * (i + .5) / 23
        is_long = i % 2 == 1
        far = 1.62 if is_long else 1.55
        spike("bright_gold" if is_long else "old_gold", far * math.cos(a), middle + 1.16 * far * math.sin(a) - .18,
              .50 if is_long else .27, .075 if is_long else .05, a - PI / 2, .1)


def stub(x, floor, tall, wide):
    """A little candle that has burned for a while."""
    lathe("warm_wax", [(wide * 1.8, floor), (wide * 1.4, floor + .03), (wide, floor + .06), (wide * .96, floor + tall), (wide * .5, floor + tall - .02)], (x, -.12, 0), n=16)
    for turn, long in ((-.7, .45), (.4, .6)):
        side = x + wide * math.sin(turn)
        ball("warm_wax", (side, -.12 - wide * .9, floor + tall * (1 - long)), .026, n=8)
        box("warm_wax", (side, -.12 - wide * .85, floor + tall * (1 - long / 2)), (.035, .035, tall * long), bevel=.012)
    fire = [(0, 0), (.05, .06), (.055, .12), (.02, .22), (0, .30), (-.02, .22), (-.055, .12), (-.05, .06)]
    pane(glass((1.0, .48, .10)), moved(fire, x, floor + tall + .01), -.2)
    pane(glass((1.0, .86, .48)), moved(fire, x, floor + tall + .02, 0, .55), -.24)


def ledge():
    """A shelf in the candle maker's place. Wax of many nights hangs over its edge."""
    chance = random.Random(5)
    half, top = 6.3, -.12
    box("iron", (0, 0, top - .07), (2 * half, .5, .14), bevel=.03)
    box("dark_slate", (0, .05, top - .24), (2 * half - .3, .3, .22), bevel=.02)
    box("old_gold", (0, -.26, top - .07), (2 * half - .04, .03, .03), bevel=.01)
    box("iron", (0, -.05, top - .37), (2 * half - .5, .36, .06), bevel=.02)
    for i in range(29):
        lily("old_gold", (i - 14) * .42, top - .24, .17, 0, -.12)
    for k in (-1, 1):
        ball("old_gold", (k * (half + .06), -.05, top - .07), .09, n=12)
        spike("iron", k * (half - .5), top - .4, .26, .1, PI, -.05)
        for x, tall, wide in ((.12, .34, .075), (.34, .2, .09), (.55, .48, .06)):
            stub(k * (half - x), top, tall, wide)
        for i in range(7):
            x, long = k * (half - .05 - i * .1 - chance.uniform(0, .03)), chance.uniform(.08, .30) * (1 - i * .08)
            box("warm_wax", (x, -.29, top - long / 2 + .01), (.06, .05, long + .04), bevel=.024)
            ball("warm_wax", (x, -.29, top - long), .036, n=8)


def wax():
    """A cake of beeswax, still with the pattern of its comb, and the sun pressed into it."""
    cake = [(.42 * math.cos(PI / 3 * i), .42 * math.sin(PI / 3 * i)) for i in range(6)]
    pane("warm_wax", cake, .1)
    moulding("warm_wax", shrunk(cake, .03), half_round(.09, .1), .06)
    for i in range(6):
        a = PI / 3 * i + PI / 6
        cell = moved([(.105 * math.cos(PI / 3 * j), .105 * math.sin(PI / 3 * j)) for j in range(6)], .215 * math.cos(a), .215 * math.sin(a))
        moulding("honey", cell, half_round(.022, .04), .06)
    for i in range(12):
        spike("bright_gold", .085 * math.cos(PI / 6 * i), .085 * math.sin(PI / 6 * i), .075 if i % 2 else .05, .02, PI / 6 * i - PI / 2, -.02)
    lathe("bright_gold", [(.085, 0), (.07, .04), (.0005, .06)], (0, 0, 0), FLAT, n=24)


PALETTE["warm_wax"] = ("matte", (.74, .52, .25))
PALETTE["honey"] = ("matte", (.80, .36, .05))
PALETTE["key_face"] = ("matte", (.016, .016, .028))
PALETTE["ink"] = ("matte", (.004, .004, .010))
PALETTE["moonlight"] = ("glow", (.80, .90, 1.0))
PALETTE["lit_slate"] = ("matte", (0.075, 0.034, 0.007))
WON, HERE, AHEAD = (.95, .52, .14), (1.0, .93, .74), (.012, .012, .02)
PARTS = {
    **{f"glass_{hue}": (lambda hue=hue: card_glass(hue), 340, 640) for hue in HUES},
    "card": (lambda: card("iron", "old_gold"), 340, 640),
    "card_lit": (lambda: card("old_gold", "bright_gold"), 340, 640),
    "socket": (lambda: socket("iron", "old_gold", False), 250, 250),
    "socket_crowned": (lambda: socket("old_gold", "bright_gold", True), 250, 250),
    "charge": (charge, 160, 160),
    "rose": (rose, 280, 280),
    "petal": (petal, 32, 48),
    "boss_frame": (boss_frame, 800, 100),
    "eclipse": (eclipse, 100, 100),
    "room_won": (lambda: lancet(WON, "old_gold"), 28, 48),
    "room_here": (lambda: lancet(HERE, "bright_gold"), 28, 48),
    "room_ahead": (lambda: lancet(AHEAD, "iron"), 28, 48),
    "boss_ahead": (lambda: boss_window(.32), 64, 64),
    "boss_here": (lambda: boss_window(1), 64, 64),
    "purse": (purse, 340, 76),
    "plaque": (lambda: plaque(False), 344, 84),
    "plaque_lit": (lambda: plaque(True), 344, 84),
    "tablet": (tablet, 136, 136),
    "key": (lambda: slab(.14, .04, .045), 40, 40),
    "mouse_right": (mouse, 24, 32),
    "key_cap": (key_cap, 80, 80),
    "key_round": (key_round, 88, 88),
    "key_shoulder": (key_shoulder, 116, 72),
    "key_stick": (key_stick, 116, 116),
    "key_mouse_left": (lambda: key_mouse(-1), 84, 112),
    "key_mouse_right": (lambda: key_mouse(1), 84, 112),
    "signboard": (signboard, 376, 212),
    "slim": (lambda: slim(False), 268, 56),
    "slim_lit": (lambda: slim(True), 268, 56),
    "rail": (rail, 208, 32),
    "rail_light": (rail_light, 208, 32),
    "card_rays": (card_rays, 480, 640),
    "ledge": (ledge, 1320, 170),
    "wax": (wax, 96, 96),
    "ornament": (ornament, 640, 72),
    "pointer": (pointer, 128, 128),
    "reticle": (reticle, 128, 128),
}
wanted = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else PARTS
for name in wanted:
    picture(name, *PARTS[name])
