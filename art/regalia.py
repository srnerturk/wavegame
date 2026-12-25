"""What makes the last king a king, in one place: his crown is on his head, and alone on the floor when he is gone."""
from kit import *  # noqa: F403

CROWN_RADIUS = 0.185
# On his head it is this much larger, so that it reads from the game's camera.
CROWN_SIZE = 1.12
# The band has burst behind his right ear, and the rays next to the gap are only stumps.
_GAP = (math.radians(150), math.radians(186))
_RAYS = 11


def _around(angle, radius, z=0.0):
    return Vector((radius * math.cos(angle), radius * math.sin(angle), z))


def crown():
    """A sun that somebody forged into a ring. It stands on z = 0 and faces -y."""
    made = len(parts())
    r = CROWN_RADIUS
    begin, end = _GAP[1], _GAP[0] + 2 * PI
    band = [(r - 0.012, 0.0), (r + 0.014, 0.0), (r + 0.02, 0.018), (r + 0.006, 0.03), (r + 0.006, 0.07), (r + 0.02, 0.082), (r + 0.012, 0.1), (r - 0.012, 0.1), (r - 0.012, 0.0)]
    lathe("dead_gold", band, n=26, arc=(begin, end))
    # The torn ends of the band are bent outward.
    for a, bent in ((begin, 0.5), (end, -0.5)):
        plate("dead_gold", [(-0.03, 0.004), (0.028, 0.0), (0.05 if bent > 0 else -0.05, 0.055), (0.02, 0.1), (-0.03, 0.096)], 0.024, _around(a, r + 0.006), (0, 0, a + PI / 2 + bent), 0)
    for i in range(_RAYS):
        # The first ray stands over his brow.
        a = -PI / 2 + 2 * PI * i / _RAYS
        away = abs((a - sum(_GAP) / 2 + PI) % (2 * PI) - PI)
        if away < 0.32:
            continue
        long = 0.33 if i == 0 else (0.25 if i % 2 == 0 else 0.17)
        wide = 0.036 if i % 2 == 0 else 0.028
        out = 0.16
        if away < 1.0:
            outline = [(-wide, 0), (wide, 0), (wide * 0.75, 0.05), (0.004, 0.035), (-wide * 0.7, 0.085)]
        else:
            outline = [(-wide, 0), (wide, 0), (wide * 0.42, long * 0.55), (0, long), (-wide * 0.42, long * 0.55)]
        root = _around(a, r + 0.002, 0.085)
        plate("dead_gold", outline, 0.02, root, (-out, 0, a + PI / 2), 0)
        if away >= 1.0 and i % 2 == 0:
            # What is left of the sun still smoulders in the grooves of the long rays.
            groove = [(-wide * 0.3, 0.02), (wide * 0.3, 0.02), (0, long * 0.66)]
            plate("candle" if i == 0 else "window_glow", groove, 0.028, root, (-out, 0, a + PI / 2), 0)
    for i in range(_RAYS):
        a = -PI / 2 + 2 * PI * (i + 0.5) / _RAYS
        if abs((a - sum(_GAP) / 2 + PI) % (2 * PI) - PI) > 0.5:
            ball("bordeaux", _around(a, r + 0.012, 0.05), (0.017, 0.017, 0.02), n=6)
    plate("candle", [(-0.026, 0.0), (0.0, -0.036), (0.026, 0.004), (0.01, 0.045), (-0.016, 0.036)], 0.02, (0, -r - 0.018, 0.052), bevel=0)
    return parts()[made:]


def put_on(pieces, at, tilt=(0, 0, 0), size=1.0):
    """Moves a finished crown to where it is worn."""
    turn = Matrix.Rotation(tilt[2], 4, "Z") @ Matrix.Rotation(tilt[1], 4, "Y") @ Matrix.Rotation(tilt[0], 4, "X")
    for piece in pieces:
        piece.data.transform(Matrix.Translation(at) @ turn @ Matrix.Scale(size, 4))
