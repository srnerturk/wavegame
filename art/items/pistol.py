"""The antique pistol: a flintlock from another age that shoots light.

It points up from the middle of its grip, like the weapons in swords.py, and its butt hangs towards +x. A fist on
guard turns that side down, so -y is the gun's right side, where the lock is.
Places are written as (ahead, up) along the gun: ahead is where it shoots, up is the side of its sights.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import *  # noqa: E402,F403

BORE = 0.118  # How high the barrel lies over the middle of the fist.
BREECH, MUZZLE = 0.045, 0.73
RIGHT, LEFT = -1, 1
CORNER = PI / 8


def spot(ahead, up, y=0.0):
    return Vector((-up, y, ahead))


def side_plate(colour, outline, thick, y, bevel=0.004):
    return plate(colour, [(-up, ahead) for ahead, up in outline], thick, (0, y, 0), bevel=bevel)


def swept(colour, stations, n=10, sharp=50):
    """A bent, round body through (ahead, up, half as high, half as wide) stations."""
    verts, faces = [], []
    middles = [spot(ahead, up) for ahead, up, _high, _wide in stations]
    for i, (_ahead, _up, high, wide) in enumerate(stations):
        way = (middles[min(i + 1, len(middles) - 1)] - middles[max(i - 1, 0)]).normalized()
        across = way.cross(Vector((0, 1, 0)))
        for k in range(n):
            a = 2 * PI * k / n
            verts.append(middles[i] + across * high * math.cos(a) + Vector((0, wide * math.sin(a), 0)))
    for i in range(len(stations) - 1):
        for k in range(n):
            m = (k + 1) % n
            faces.append((i * n + k, i * n + m, (i + 1) * n + m, (i + 1) * n + k))
    faces += [tuple(range(n)), tuple(range(len(verts) - n, len(verts)))]
    return mesh(colour, verts, faces, sharp=sharp)


def octagon(colour, profile, up=BORE, sharp=12):
    """Spun around the bore, with a flat on top."""
    return lathe(colour, profile, spot(0, up), (0, 0, CORNER), n=8, sharp=sharp)


def on_flats(make, turns):
    """Repeats what lies on the top flat of the barrel on other flats, given in eighths of a turn."""
    for turn in turns:
        before = len(parts())
        make()
        axis = Matrix.Translation(spot(0, BORE))
        for part in parts()[before:]:
            part.data.transform(axis @ Matrix.Rotation(turn * PI / 4, 4, "Z") @ axis.inverted())


# --- the pieces --------------------------------------------------------------------------------


def barrel():
    octagon("black_steel", [(0.056, BREECH), (0.056, 0.2), (0.047, 0.24), (0.042, 0.6), (0.05, 0.665)])
    octagon("dark_steel", [(0.046, BREECH - 0.03), (0.05, BREECH)])
    for at, radius, wide in ((BREECH + 0.012, 0.062, 0.013), (0.222, 0.058, 0.014), (0.44, 0.05, 0.011)):
        octagon("gold", [(radius - 0.006, at - wide), (radius, at - wide * 0.5), (radius, at + wide * 0.5), (radius - 0.006, at + wide)])
    on_flats(tracery, (0,))
    on_flats(side_window, (-1, 1))
    on_flats(vine, (2, -2))


def tracery():
    """Light behind narrow church windows of gold: two tall ones that meet in a rose, and a small one at the breech."""
    window(0.262, 0.418, 0.0445, 0.0125)
    window(0.602, 0.462, 0.0415, 0.0125)
    window(0.092, 0.198, 0.0535, 0.0135)
    flat_star(0.44, 0.0515, 8, 0.0225, 0.013, "gold")
    flat_star(0.44, 0.0545, 4, 0.012, 0.006, "light")


def side_window():
    window(0.28, 0.4, 0.0445, 0.0105)
    flat_star(0.145, 0.0535, 8, 0.024, 0.012, "gold")
    leaf = [(0.024, 0), (0, 0.011), (-0.024, 0), (0, -0.011)]
    for ahead in (0.5, 0.56):
        mesh_leaf("gold", leaf, (ahead, 0.0415), 0.006)


def window(begin, end, high, half):
    """Its point is at the end."""
    long = end - begin

    def lancet(grow):
        back = math.copysign(grow * 1.3, long)
        points = [(begin - back, half + grow), (begin + long * 0.62, half + grow), (begin + long * 0.86, (half + grow) * 0.55), (end + back, 0)]
        return points + [(z, -y) for z, y in reversed(points[:-1])]

    mesh_leaf("gold", lancet(0.0025), (0, high), 0.006)
    mesh_leaf("light", lancet(-0.0055), (0, high + 0.0022), 0.006)
    # A bar and a thorn cut the light, so that it is a window and not a lamp.
    for share in (0.24, 0.5):
        box("gold", spot(begin + long * share, BORE + high + 0.004), (0.004, half * 2, 0.0055), bevel=0)


def flat_star(ahead, high, points, outer, inner, colour):
    outline = [((inner if i % 2 else outer) * math.cos(i * PI / points), (inner if i % 2 else outer) * math.sin(i * PI / points)) for i in range(points * 2)]
    mesh_leaf(colour, outline, (ahead, high), 0.007)


def vine():
    """A stem of gold that winds along the side, with thorns."""
    points = [(0.255 + 0.029 * i, 0.011 * (-1) ** i) for i in range(12)]
    for i, (a, b) in enumerate(zip(points, points[1:])):
        high = BORE + mix(0.0445, 0.0405, i / 11)
        tube("gold", spot(a[0], high, a[1]), spot(b[0], high, b[1]), 0.0042, 0.0042, 4)
        tube("gold", spot(a[0], high, a[1]), spot(a[0] + 0.018, high + 0.004, a[1] * 1.9), 0.0045, 0.001, 4)


def mesh_leaf(colour, outline, at, thick):
    """A thin (ahead, aside) shape on the top flat, at (ahead, above the bore)."""
    plate(colour, [(y, z) for z, y in outline], thick, spot(at[0], BORE + at[1]), (0, 0, PI / 2), bevel=0)


def muzzle():
    """The sun around the mouth: rays that lean ahead, and the light behind them."""
    octagon("gold", [(0.05, 0.652), (0.063, 0.664), (0.063, 0.682), (0.055, 0.692)])
    octagon("black_steel", [(0.052, 0.688), (0.062, 0.708), (0.074, MUZZLE), (0.05, MUZZLE), (0.038, 0.705)])
    lathe("light", [(0.047, MUZZLE - 0.018), (0.047, MUZZLE - 0.008), (0.024, MUZZLE - 0.001), (0.0005, MUZZLE + 0.002)], spot(0, BORE), n=10)
    for i in range(8):
        a, long = i * PI / 4, 0.075 if i % 2 == 0 else 0.05
        out = Vector((math.cos(a), math.sin(a), 0))
        root = spot(0.672, BORE) + out * 0.056
        tip = spot(0.672 + long * 0.75, BORE) + out * (0.056 + long * 0.72)
        lathe("gold", [(0.0165, 0), (0.013, long * 0.35), (0.0005, (tip - root).length)], root, (tip - root).to_track_quat("Z", "Y").to_euler(), n=4, sharp=5)


def stock():
    swept("wood_dark", [
        (0.565, 0.072, 0.018, 0.026), (0.54, 0.068, 0.026, 0.038), (0.34, 0.066, 0.032, 0.046), (0.2, 0.066, 0.043, 0.054),
        (0.1, 0.066, 0.05, 0.055), (0.045, 0.05, 0.05, 0.05), (0.01, 0.018, 0.046, 0.044), (-0.02, -0.03, 0.042, 0.04),
        (-0.048, -0.09, 0.04, 0.04), (-0.07, -0.145, 0.044, 0.044),
    ])
    # The cap of the forestock, and the strap of gold down the back of the grip.
    swept("gold", [(0.59, 0.073, 0.012, 0.018), (0.575, 0.072, 0.025, 0.034), (0.535, 0.07, 0.03, 0.043), (0.525, 0.07, 0.024, 0.036)])
    for (a0, u0), (a1, u1) in zip(BACK, BACK[1:]):
        tube("gold", spot(a0, u0), spot(a1, u1), 0.013, 0.013, 6)
    for ahead, up in ((-0.05, -0.098), (-0.064, -0.13)):
        ring("gold", spot(ahead, up), 0.0445, 0.0065, grip_turn(), n=10, sides=4)
    # Ribs of old gold hold barrel and stock together.
    for ahead, up, high, wide in ((0.5, 0.068, 0.031, 0.0425), (0.35, 0.066, 0.036, 0.0495)):
        swept("gold", [(ahead - 0.012, up, high, wide), (ahead, up, high + 0.004, wide + 0.004), (ahead + 0.012, up, high, wide)])
    # The rod that rams the light home.
    tube("steel", spot(0.2, 0.03), spot(0.64, 0.045), 0.011, 0.01, 6)
    lathe("gold", [(0.012, 0), (0.019, 0.015), (0.013, 0.035), (0.0005, 0.045)], spot(0.63, 0.0447), n=8)
    for at in (0.27, 0.46):
        ring("gold", spot(at, 0.033 + 0.034 * (at - 0.2)), 0.015, 0.007, n=8, sides=4)


# Along the back of the grip, from the breech down.
BACK = [(0.018, 0.108), (-0.022, 0.05), (-0.055, -0.02), (-0.084, -0.082)]
GRIP_ENDS = (-0.078, -0.158)
GRIP_WAY = spot(-0.36, -0.93).normalized()


def grip_turn():
    return GRIP_WAY.to_track_quat("Z", "Y").to_euler()


def knight_butt():
    """The grip ends in a helmet like his own, with light behind the visor. It looks where the gun shoots."""
    before = len(parts())
    lathe("gold", [(0.043, -0.014), (0.062, -0.002), (0.054, 0.014)], n=12)
    lathe("steel", [(0.052, 0.006), (0.06, 0.03), (0.063, 0.07), (0.057, 0.1), (0.038, 0.135), (0.018, 0.16), (0.0005, 0.172)], scale=(1.08, 1, 1), n=14, sharp=50)

    def front(grow, low, high, wide, beak=0.0):
        def shape(u, v):
            a = (u - 0.5) * 2 * wide
            r = grow + beak * max(0, math.cos(a)) ** 4 * (1 - abs(2 * v - 1) * 0.6)
            return r * 1.08 * math.cos(a), r * math.sin(a), mix(low, high, v)

        return shape

    sheet("steel", front(0.066, 0.006, 0.06, 1.3, 0.034), 10, 2, 0.006)
    sheet("black", front(0.0645, 0.056, 0.082, 1.2), 8, 1, 0.003)
    for k in (-1, 1):
        sheet("light", lambda u, v: (0.0725 * math.cos(k * mix(0.12, 0.8, u)), 0.0675 * math.sin(k * mix(0.12, 0.8, u)), 0.069 + (v - 0.5) * 0.013), 3, 1, 0.003)
    sheet("steel", front(0.067, 0.08, 0.098, 1.3, 0.014), 8, 1, 0.006)
    sheet("gold", front(0.07, 0.078, 0.086, 1.35, 0.014), 8, 1, 0.005)
    tube("gold", (0.083, 0, 0.082), (0.047, 0, 0.142), 0.007, 0.005, 5)
    for k in (-1, 1):
        lathe("gold", [(0.018, 0), (0.014, 0.009), (0.0005, 0.013)], (0, k * 0.06, 0.068), (-k * PI / 2, 0, 0), n=8)
    lathe("gold", [(0.014, 0.156), (0.011, 0.178)], n=6)
    # Horsehair from the tip, blown back.
    hair = [(0.0, 0.178, 0.012), (-0.024, 0.196, 0.022), (-0.058, 0.19, 0.025), (-0.088, 0.162, 0.021), (-0.104, 0.122, 0.012), (-0.104, 0.086, 0.002)]
    swept("wine", [(z, -x, thick, thick * 0.6) for x, z, thick in hair], n=7, sharp=60)
    # The helmet's top points away from the gun, and its face ahead.
    face = spot(1, 0)
    face = (face - GRIP_WAY * face.dot(GRIP_WAY)).normalized()
    lie = Matrix((face, GRIP_WAY.cross(face), GRIP_WAY)).transposed().to_4x4()
    for part in parts()[before:]:
        part.data.transform(Matrix.Translation(spot(*GRIP_ENDS)) @ lie)


def lock():
    """The right side: a plate of dark iron with a sun on it, the cock with its glowing flint, the pan and the steel."""
    y = RIGHT * 0.056
    outline = [(0.262, 0.078), (0.235, 0.098), (0.13, 0.112), (0.03, 0.108), (-0.012, 0.082), (-0.03, 0.05), (0.0, 0.034), (0.1, 0.032), (0.2, 0.048)]
    middle = (0.11, 0.072)
    wider = [(middle[0] + (a - middle[0]) * 1.07, middle[1] + (u - middle[1]) * 1.16) for a, u in outline]
    side_plate("gold", wider, 0.012, y, 0.003)
    side_plate("dark_steel", outline, 0.016, y + RIGHT * 0.006, 0.004)
    sun((0.075, 0.072), y + RIGHT * 0.016)
    # The cock: a swan's neck that holds the flint in its jaws.
    neck = [(0.012, 0.078), (-0.03, 0.118), (-0.034, 0.16), (0.004, 0.182), (0.03, 0.2)]
    out = y + RIGHT * 0.022
    ball("gold", spot(*neck[0], out + RIGHT * 0.004), (0.024, 0.012, 0.024), n=8)
    for i, (a, b) in enumerate(zip(neck, neck[1:])):
        tube("steel", spot(*a, out), spot(*b, out), 0.017 - 0.001 * i, 0.016 - 0.001 * i, 6)
    tube("steel", spot(-0.036, 0.15, out), spot(-0.075, 0.196, out), 0.012, 0.004, 5)
    for up in (0.192, 0.222):
        box("gold", spot(0.036, up, out), (0.011, 0.04, 0.05), bevel=0.003)
    tube("gold", spot(0.026, 0.222, out), spot(0.026, 0.246, out), 0.009, 0.007, 6)
    lathe("light", [(0.017, 0), (0.019, 0.03), (0.0005, 0.066)], spot(0.036, 0.207, out), n=4, sharp=5)
    # The pan, and the steel it strikes, which curls back like a wave.
    lathe("gold", [(0.012, -0.03), (0.028, -0.012), (0.03, 0.0)], spot(0.148, 0.118, out + RIGHT * 0.004), (0, -PI / 2, 0), n=8)
    ball("light", spot(0.146, 0.12, out + RIGHT * 0.004), (0.01, 0.02, 0.02), n=6)
    side_plate("steel", [(0.17, 0.112), (0.196, 0.114), (0.186, 0.15), (0.186, 0.182), (0.202, 0.212), (0.186, 0.218), (0.166, 0.186), (0.162, 0.15)], 0.042, out, 0.004)


def sun(at, y):
    lathe("gold", [(0.024, 0), (0.022, 0.006), (0.0005, 0.008)], spot(*at, y), (PI / 2, 0, 0), n=12)
    ball("sunlight", spot(*at, y - 0.006), (0.013, 0.006, 0.013), n=8)
    for i in range(12):
        a, long = i * PI / 6, 0.019 if i % 2 else 0.03
        c, s = math.cos(a), math.sin(a)
        ray = [(0.021, -0.0052), (0.021 + long, 0), (0.021, 0.0052)]
        if abs(at[1] + s * (0.021 + long) - 0.072) > 0.036:
            ray[1] = (0.034, 0)
        side_plate("gold", [(at[0] + r * c - w * s, at[1] + r * s + w * c) for r, w in ray], 0.006, y - 0.002, 0)


def left_side():
    """Where there is no lock, a lily of old gold with a vine of light holds the stock."""
    y = LEFT * 0.055
    side_plate("dead_gold", [(0.24, 0.074), (0.2, 0.094), (0.15, 0.084), (0.1, 0.104), (0.05, 0.09), (0.0, 0.096), (-0.018, 0.062),
                             (0.02, 0.044), (0.08, 0.052), (0.13, 0.038), (0.19, 0.056)], 0.012, y, 0.003)
    vine = [(0.21, 0.075), (0.16, 0.068), (0.12, 0.078), (0.07, 0.07), (0.02, 0.074)]
    for a, b in zip(vine, vine[1:]):
        tube("light", spot(*a, y + LEFT * 0.005), spot(*b, y + LEFT * 0.005), 0.0055, 0.0055, 5)


def guard():
    bow = [(0.21, 0.024), (0.185, -0.018), (0.145, -0.052), (0.095, -0.066), (0.045, -0.058), (0.0, -0.04)]
    for (a, b), wide in zip(zip(bow, bow[1:]), (0.011, 0.012, 0.013, 0.013, 0.011)):
        tube("gold", spot(*a), spot(*b), wide, wide, 6)
    tube("gold", spot(0.1, -0.064), spot(0.075, -0.108), 0.011, 0.004, 6)  # A spur for the finger.
    tube("steel", spot(0.115, 0.03), spot(0.1, -0.03), 0.009, 0.006, 5)


def sights():
    lathe("gold", [(0.013, 0), (0.0005, 0.036)], spot(0.63, BORE + 0.044), (0, -PI / 2, 0), n=4, sharp=5)
    box("gold", spot(0.062, BORE + 0.066), (0.02, 0.034, 0.014), bevel=0.003)


def antique_pistol():
    for piece in (barrel, muzzle, stock, knight_butt, lock, left_side, guard, sights):
        piece()


# --- for the other hand, while he reloads --------------------------------------------------------


def antique_pistol_flask():
    """A horn of powdered light. It pours where the hand points."""
    horn = [(-0.17, 0.09, 0.0005), (-0.16, 0.082, 0.05), (-0.1, 0.045, 0.062), (0.0, 0.005, 0.05), (0.08, 0.0, 0.032), (0.14, 0.008, 0.018)]
    for i, (a, b) in enumerate(zip(horn, horn[1:])):
        lathe("old_bone" if i > 1 else "gold", [(a[2], 0), (b[2], (spot(*b[:2]) - spot(*a[:2])).length)], spot(*a[:2]),
              (spot(*b[:2]) - spot(*a[:2])).to_track_quat("Z", "Y").to_euler(), n=8)
    ring("gold", spot(0.08, 0), 0.034, 0.007, n=8, sides=4)
    lathe("gold", [(0.021, 0.13), (0.015, 0.17)], spot(0, 0.008), n=8)
    lathe("light", [(0.012, 0.168), (0.015, 0.19), (0.0005, 0.24)], spot(0, 0.008), n=6)


def antique_pistol_rod():
    """The rod out of the stock. The hand holds its head, and it points into the barrel."""
    tube("steel", (0, 0, 0), (0, 0, 0.36), 0.015, 0.015, 6)
    lathe("gold", [(0.0005, -0.14), (0.034, -0.115), (0.022, -0.08), (0.026, -0.06), (0.015, -0.02)], n=8)
    lathe("gold", [(0.015, 0.34), (0.028, 0.36), (0.028, 0.39), (0.0005, 0.4)], n=8)


def mark_muzzle():
    """An empty node where the light leaves the barrel."""
    mark = bpy.data.objects.new("muzzle", None)
    bpy.context.collection.objects.link(mark)
    mark.location = spot(MUZZLE, BORE)


if __name__ == "__main__":
    for make in (antique_pistol, antique_pistol_flask, antique_pistol_rod):
        start()
        make()
        if make is antique_pistol:
            mark_muzzle()
        finish("swords/" + make.__name__)
