"""Wrought iron, old gold and leaded glass for flat pictures of the interface.

Everything stands in the picture's plane: x is to the right, z is up, and the eye looks along +y.
One unit is 100 pixels of the game's screen.
"""
from kit import *  # noqa: F403

PIXELS_PER_UNIT = 100
FLAT = (PI / 2, 0, 0)

PALETTE.update({
    "iron": ("metal", (0.10, 0.105, 0.135)),
    "bright_gold": ("metal", (0.83, 0.50, 0.17)),
    "old_gold": ("metal", (0.50, 0.33, 0.14)),
    "dark_slate": ("matte", (0.006, 0.008, 0.020)),
    "lead": ("matte", (0.004, 0.004, 0.007)),
})


def glass(rgb):
    """A colour that shines by itself."""
    name = "glass %.3f %.3f %.3f" % tuple(rgb)
    PALETTE[name] = ("glow", tuple(rgb))
    return name


# --- outlines ----------------------------------------------------------------------------------


def circle(radius, n=72):
    return [(radius * math.cos(2 * PI * i / n), radius * math.sin(2 * PI * i / n)) for i in range(n)]


def gothic(half, bottom, spring, rise, n=14):
    """A window with a pointed top."""
    aside = (rise * rise - half * half) / (2 * half)
    radius = half + aside
    top = math.atan2(rise, aside)
    right = [(-aside + radius * math.cos(top * i / n), spring + radius * math.sin(top * i / n)) for i in range(n + 1)]
    return [(half, bottom)] + right + [(-x, z) for x, z in reversed(right[:-1])] + [(-half, bottom)]


def moved(points, cx=0.0, cz=0.0, turn=0.0, size=1.0):
    c, s = math.cos(turn), math.sin(turn)
    return [(cx + size * (x * c - z * s), cz + size * (x * s + z * c)) for x, z in points]


def cut(shape, window):
    """The part of a shape inside a window. The window has no dents and runs against the clock."""
    for i in range(len(window)):
        a, b = window[i], window[(i + 1) % len(window)]

        def side(p):
            return (b[0] - a[0]) * (p[1] - a[1]) - (b[1] - a[1]) * (p[0] - a[0])

        left = []
        for j in range(len(shape)):
            p, q = shape[j - 1], shape[j]
            if (side(p) >= 0) != (side(q) >= 0):
                t = side(p) / (side(p) - side(q))
                left.append((p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t))
            if side(q) >= 0:
                left.append(q)
        shape = left
        if len(shape) < 3:
            return []
    return shape


def shrunk(shape, by):
    cx, cz = (sum(p[k] for p in shape) / len(shape) for k in (0, 1))
    small = []
    for x, z in shape:
        share = max(0.0, 1 - by / (math.hypot(x - cx, z - cz) or 1))
        small.append((cx + (x - cx) * share, cz + (z - cz) * share))
    return small


# --- pieces ------------------------------------------------------------------------------------


def half_round(wide, high, at=0.0, n=6):
    return [(at - wide / 2 * math.cos(PI * i / n), high * math.sin(PI * i / n)) for i in range(n + 1)]


def stepped(wide, high):
    """Two steps with a hollow between them, as on a church door."""
    steps = ((0, 0), (0, .55), (.12, .62), (.2, .5), (.34, .36), (.5, .4), (.62, .62), (.7, .95), (.84, 1), (.96, .85), (1, 0))
    return [(wide * out, high * up) for out, up in steps]


def moulding(colour, outline, profile, y=0.0):
    """Draws a profile of (outward, towards the eye) points along a closed outline."""
    n, verts, faces = len(outline), [], []
    points = [Vector(p) for p in outline]
    area = sum(points[i].cross(points[(i + 1) % n]) for i in range(n))
    side = 1 if area > 0 else -1
    for i in range(n):
        before = (points[i] - points[i - 1]).normalized()
        after = (points[(i + 1) % n] - points[i]).normalized()
        out_before, out_after = (Vector((way.y, -way.x)) * side for way in (before, after))
        corner = (out_before + out_after).normalized()
        corner /= max(0.45, corner.dot(out_before))
        for out, up in profile:
            place = points[i] + corner * out
            verts.append((place.x, y - up, place.y))
    k = len(profile)
    for i in range(n):
        j = (i + 1) % n
        faces += [(i * k + s, j * k + s, j * k + s + 1, i * k + s + 1) for s in range(k - 1)]
    mesh(colour, verts, faces, sharp=35)


def pane(colour, outline, y):
    """Something thin that is only seen from the front."""
    mesh(colour, [(x, y, z) for x, z in outline], [tuple(range(len(outline)))])


LILY = [
    (0, 1), (.13, .78), (.17, .58), (.10, .36), (.2, .42), (.36, .62), (.52, .58), (.56, .40), (.44, .27), (.40, .36),
    (.30, .33), (.20, .16), (.24, .10), (.24, .03), (.12, 0), (.14, -.16), (0, -.34),
]


def lily(colour, cx, cz, size, turn=0.0, y=-0.02):
    outline = LILY + [(-x, z) for x, z in reversed(LILY[1:-1])]
    plate(colour, moved(outline, cx, cz, turn, size), 0.12 * size ** .5, (0, y, 0), bevel=0.028 * size)
    ball(colour, (cx, y - .05 * size ** .5, cz), (.2 * size, .07 * size, .1 * size), (0, -turn, 0), 12)


def spike(colour, cx, cz, long, wide, turn, y=-0.02):
    """A thorn with a ridge."""
    outline = moved([(-wide, 0), (0, long), (wide, 0), (0, -wide * .8)], cx, cz, turn)
    ridge = ((outline[0][0] + outline[2][0]) / 2, y - wide * .75, (outline[0][1] + outline[2][1]) / 2)
    mesh(colour, [(x, y, z) for x, z in outline] + [ridge], [(0, 1, 4), (1, 2, 4), (2, 3, 4), (3, 0, 4)], sharp=10)


def gem(colour, cx, cz, radius, y=-0.1):
    lathe(colour, [(radius, 0), (radius * .72, radius * .38), (.0005, radius * .5)], (cx, y, cz), FLAT, n=8, sharp=10)
    ring("bright_gold", (cx, y, cz), radius * 1.08, radius * .2, FLAT, n=28, sides=8)


def disc(colour, radius, y, cx=0.0, cz=0.0):
    lathe(colour, [(radius, 0), (radius, .02), (.0005, .02)], (cx, y, cz), FLAT, n=64)


# --- the picture -------------------------------------------------------------------------------


def _polish():
    """Worn metal: hammered, dirty in the hollows, bright on the edges. Glass with streaks in it."""
    for material in bpy.data.materials:
        material.use_nodes = True
        nodes, links = material.node_tree.nodes, material.node_tree.links
        nodes.clear()
        surface, out, paint, noise = (nodes.new(kind) for kind in (
            "ShaderNodeBsdfPrincipled", "ShaderNodeOutputMaterial", "ShaderNodeVertexColor", "ShaderNodeTexNoise"))
        links.new(surface.outputs[0], out.inputs[0])
        kind = material.name.split(".")[0]
        surface.inputs["Specular IOR Level"].default_value = .5 if kind == "metal" else .1
        if kind == "glow":
            noise.inputs["Scale"].default_value, noise.inputs["Detail"].default_value = 3.5, 5
            streaks, mixed = nodes.new("ShaderNodeValToRGB"), nodes.new("ShaderNodeMix")
            low, high = streaks.color_ramp.elements
            low.position, low.color = .3, (.35, .35, .4, 1)
            high.position, high.color = .68, (1.5, 1.45, 1.35, 1)
            mixed.data_type, mixed.blend_type = "RGBA", "MULTIPLY"
            mixed.inputs[0].default_value = .75
            links.new(noise.outputs[0], streaks.inputs[0])
            links.new(paint.outputs[0], mixed.inputs[6])
            links.new(streaks.outputs[0], mixed.inputs[7])
            links.new(mixed.outputs[2], surface.inputs["Emission Color"])
            surface.inputs["Emission Strength"].default_value = 1.25
            surface.inputs["Base Color"].default_value = (.01, .01, .015, 1)
            surface.inputs["Roughness"].default_value = .3
            continue
        links.new(paint.outputs[0], surface.inputs["Base Color"])
        surface.inputs["Metallic"].default_value = .92 if kind == "metal" else 0
        noise.inputs["Scale"].default_value, noise.inputs["Detail"].default_value = 9, 6
        rough, bump = nodes.new("ShaderNodeMapRange"), nodes.new("ShaderNodeBump")
        rough.inputs[3].default_value, rough.inputs[4].default_value = (.22, .52) if kind == "metal" else (.7, .95)
        bump.inputs["Strength"].default_value, bump.inputs["Distance"].default_value = .22, .02
        links.new(noise.outputs[0], rough.inputs[0])
        links.new(rough.outputs[0], surface.inputs["Roughness"])
        links.new(noise.outputs[0], bump.inputs["Height"])
        links.new(bump.outputs[0], surface.inputs["Normal"])


def _light_up(scene):
    """Bright above and dark below, so that metal has something to mirror."""
    world = scene.world = bpy.data.worlds.new("w")
    world.use_nodes = True
    nodes, links = world.node_tree.nodes, world.node_tree.links
    place, parts_of, height, sky = (nodes.new(kind) for kind in (
        "ShaderNodeTexCoord", "ShaderNodeSeparateXYZ", "ShaderNodeMapRange", "ShaderNodeValToRGB"))
    height.inputs[1].default_value = -1
    links.new(place.outputs["Generated"], parts_of.inputs[0])
    links.new(parts_of.outputs[2], height.inputs[0])
    links.new(height.outputs[0], sky.inputs[0])
    links.new(sky.outputs[0], nodes["Background"].inputs[0])
    ramp = sky.color_ramp.elements
    ramp[0].color, ramp[1].color = (.05, .06, .16, 1), (1.2, 1.0, .8, 1)
    for at, colour in ((.52, (.12, .14, .30, 1)), (.7, (.75, .72, .8, 1))):
        ramp.new(at).color = colour
    for power, colour, turn in ((3.4, (1, .90, .74), (.7, -.45, 0)), (1.6, (.42, .58, 1), (1.0, 0, 2.5))):
        light = bpy.data.lights.new("l", "SUN")
        light.energy, light.color, light.angle = power, colour, .15
        lamp = bpy.data.objects.new("l", light)
        scene.collection.objects.link(lamp)
        lamp.rotation_euler = turn


def picture(name, make, wide, tall, sharpness=2):
    """Sharper than it is shown, so it stays crisp on dense screens."""
    start()
    make()
    whole()
    _polish()
    scene = bpy.context.scene
    _light_up(scene)
    camera = bpy.data.cameras.new("c")
    camera.type, camera.ortho_scale = "ORTHO", max(wide, tall) / PIXELS_PER_UNIT
    eye = bpy.data.objects.new("c", camera)
    scene.collection.objects.link(eye)
    eye.location, eye.rotation_euler = (0, -8, 0), FLAT
    scene.camera = eye
    scene.render.engine, scene.cycles.device, scene.cycles.samples = "CYCLES", "CPU", 48
    scene.cycles.use_denoising, scene.cycles.max_bounces = True, 4
    scene.view_settings.view_transform = "Standard"
    scene.render.film_transparent = True
    scene.render.resolution_x, scene.render.resolution_y = wide * sharpness, tall * sharpness
    scene.render.image_settings.color_mode = "RGBA"
    scene.render.filepath = os.path.join(ROOT, "content", "interface", name + ".png")
    bpy.ops.render.render(write_still=True)
    print(f"ICON {name}")
