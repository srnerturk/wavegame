"""The icon of the application: our knight, his crimson plume and the sword that lights his face.

blender -b --factory-startup -P art/items/app_icon.py -- [draft] [sheet] [again] [install] [vigil] [crossing] [oath]
Without a name all three are drawn. "draft" is quick and coarse, "sheet" only lays out the pictures there are,
"again" uses the last rendered light: only colours, crops and sizes are made anew.
To change the icon of the game: `-- install vigil` (or crossing, oath) writes app_icon.png, .icns and .ico anew.
Every option gives NAME.png, which fills the square (Windows), and NAME_macos.png, a rounded square with an
empty border (macOS), both also in every smaller size, into .godot/look/logo.
"""
import os
import random
import struct
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import *  # noqa: E402,F403
from forge import gothic, moulding, pane  # noqa: E402
from studio import blurred  # noqa: E402

import bmesh  # noqa: E402
import numpy  # noqa: E402

WORDS = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
DRAFT = "draft" in WORDS
OUT = os.path.join(ROOT, ".godot", "look", "logo")
SIZE = 1024
SMALLER = (512, 256, 128, 64, 48, 32, 16)
FORWARD, UP = Vector((0, -1, 0)), Vector((0, 0, 1))


# --- the knight --------------------------------------------------------------------------------


def bring(path):
    """The objects of a model of the game. Only this copy is posed and smoothed."""
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=os.path.join(MODELS, path + ".glb"))
    return [o for o in bpy.data.objects if o not in before]


def smooth(thing, corner=50):
    """Rounds the few sides of a game model for a picture this large; true corners stay."""
    bpy.ops.object.select_all(action="DESELECT")
    thing.select_set(True)
    bpy.context.view_layer.objects.active = thing
    bpy.ops.mesh.customdata_custom_splitnormals_clear()
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.remove_doubles(threshold=0.0002)
    bpy.ops.object.mode_set(mode="OBJECT")
    data = thing.data
    faces_of = {}
    for face in data.polygons:
        for key in face.edge_keys:
            faces_of.setdefault(key, []).append(face.normal)
    crease = data.attributes.new("crease_edge", "FLOAT", "EDGE")
    for edge in data.edges:
        sides = faces_of.get(edge.key, [])
        flat = len(sides) == 2 and sides[0].length and sides[1].length and sides[0].angle(sides[1]) < math.radians(corner)
        crease.data[edge.index].value = 0.0 if flat else 1.0
    rounding = thing.modifiers.new("round", "SUBSURF")
    rounding.levels = rounding.render_levels = 2
    bpy.ops.object.modifier_apply(modifier="round")
    bpy.ops.object.shade_smooth_by_angle(angle=math.radians(38))


def _tidy_helmet(shape, data):
    """What the game's camera never shows: the first bead of the plume goes, the breathing holes sink into the visor."""
    paint = shape.loops.layers.color.get("Color")
    metal = {i for i, m in enumerate(data.materials) if m.name.startswith("metal")}
    seen, holes, beads = set(), [], []
    for vertex in shape.verts:
        if vertex in seen:
            continue
        island, open_ = [], [vertex]
        seen.add(vertex)
        while open_:
            one = open_.pop()
            island.append(one)
            for edge in one.link_edges:
                other = edge.other_vert(one)
                if other not in seen:
                    seen.add(other)
                    open_.append(other)
        if not vertex.link_loops:
            continue
        size = max((v.co - vertex.co).length for v in island)
        r, g, _b, _a = vertex.link_loops[0][paint]
        if size < 0.03 and max(r, g) < 0.15:
            holes.append(island)
        elif r > 2.5 * g and size > 0.05 and min(v.co.z for v in island) > 1.7:
            beads += island
    steel = bmesh.new()
    steel.from_mesh(data)
    bmesh.ops.delete(steel, geom=[f for f in steel.faces if f.material_index not in metal], context="FACES")
    wall = BVHTree.FromBMesh(steel)
    for island in holes:
        middle = sum((v.co for v in island), Vector()) / len(island)
        axis = Vector((0, middle.y * 0.15, middle.z))
        way = (axis - middle).normalized()
        hit = wall.ray_cast(middle - way * 0.12, way)[0]
        if hit:
            for vertex in island:
                vertex.co += hit + way * 0.0085 - middle
    steel.free()
    bmesh.ops.delete(shape, geom=beads, context="VERTS")


class Knight:
    def __init__(self):
        things = bring("knight")
        self.rig = next(o for o in things if o.type == "ARMATURE")
        self.body = next(o for o in things if o.type == "MESH" and o.parent == self.rig)
        for thing in things:
            if thing not in (self.rig, self.body):
                bpy.data.objects.remove(thing)
        self.rig.animation_data_clear()
        self.rig.rotation_mode, self.rig.rotation_euler = "XYZ", (0, 0, 0)
        for bone in self.rig.pose.bones:
            bone.matrix_basis = Matrix()
        bpy.context.view_layer.update()

    def turn(self, name, degrees, axis):
        bone = self.rig.pose.bones[name]
        self._spin(bone, Matrix.Rotation(math.radians(degrees), 4, Vector(axis)))

    def aim(self, name, way):
        bone = self.rig.pose.bones[name]
        self._spin(bone, (bone.tail - bone.head).rotation_difference(Vector(way)).to_matrix().to_4x4())

    def _spin(self, bone, turn):
        about = Matrix.Translation(bone.head)
        bone.matrix = about @ turn @ about.inverted() @ bone.matrix
        bpy.context.view_layer.update()

    def reach(self, side, target, elbow, hand):
        """Puts the wrist on a point, with the elbow towards a direction."""
        upper, fore = (self.rig.pose.bones[f"{part}.{side}"] for part in ("upper_arm", "fore_arm"))
        a, b = upper.length, fore.length
        way = Vector(target) - upper.head
        far = min(way.length, (a + b) * 0.995)
        way.normalize()
        out = Vector(elbow)
        out = (out - way * out.dot(way)).normalized()
        along = (a * a - b * b + far * far) / (2 * far)
        self.aim(upper.name, way * along + out * math.sqrt(max(0.0, a * a - along * along)))
        self.aim(fore.name, Vector(target) - fore.head)
        self.aim(f"hand.{side}", hand)

    def settle(self):
        """Freezes the pose, and leaves the plume and bare fists out: they are drawn finer here."""
        self.head = self.rig.pose.bones["head"].matrix @ self.rig.data.bones["head"].matrix_local.inverted()
        body = self.body
        names = {g.index: g.name for g in body.vertex_groups}
        doomed = {v.index for v in body.data.vertices if v.groups and names[max(v.groups, key=lambda g: g.weight).group].startswith(("plume", "hand"))}
        bpy.ops.object.select_all(action="DESELECT")
        body.select_set(True)
        bpy.context.view_layer.objects.active = body
        bpy.ops.object.modifier_apply(modifier=next(m.name for m in body.modifiers if m.type == "ARMATURE"))
        body.parent = None
        body.matrix_world = Matrix()
        shape = bmesh.new()
        shape.from_mesh(body.data)
        shape.verts.ensure_lookup_table()
        bmesh.ops.delete(shape, geom=[shape.verts[i] for i in doomed], context="VERTS")
        _tidy_helmet(shape, body.data)
        shape.to_mesh(body.data)
        shape.free()
        smooth(body)


def plume(at, spine, wide=0.075, locks=46, seed=4):
    """Horsehair in tapered locks along a line that starts at the tip of the helmet."""
    chance = random.Random(seed)
    curves = bpy.data.curves.new("plume", "CURVE")
    curves.dimensions, curves.bevel_depth, curves.bevel_resolution = "3D", 1.0, 3
    steps = 22
    for i in range(locks):
        a, out = chance.uniform(0, 2 * PI), math.sqrt(chance.random())
        long, thick = chance.uniform(0.72, 1.0) if i % 3 else chance.uniform(0.9, 1.08), chance.uniform(0.016, 0.027)
        wave, late = chance.uniform(-0.012, 0.012), chance.uniform(0.8, 1.2)
        line = curves.splines.new("POLY")
        line.points.add(steps)
        for k in range(steps + 1):
            t = k / steps * long
            middle, ahead = spine(t), spine(t + 0.01)
            way = (ahead - middle).normalized()
            across = way.cross(Vector((0.8, -0.6, 0)) if abs(way.x) < 0.3 else Vector((0, 1, 0))).normalized()
            other = way.cross(across)
            open_ = wide * (0.22 + 1.05 * math.sin(min(1, t * 1.02) * PI * 0.78) ** 0.9 * late) * out
            place = middle + across * open_ * math.sin(a) + other * open_ * math.cos(a) * 0.72
            place += across * wave * math.sin(t * 9 + a)
            line.points[k].co = (*(at @ place), 1)
            line.points[k].radius = thick * max(0.02, min(1, 0.55 + t * 3) * (1 - (k / steps) ** 2.6))
    curves.materials.append(bpy.data.materials.new("hair"))
    thing = bpy.data.objects.new("plume", curves)
    bpy.context.scene.collection.objects.link(thing)


def game_plume(lift=0.0, long=1.25, aside=0.0):
    """The same bow as in the game, a little fuller and longer. aside blows it to his left."""
    return lambda t: Vector((aside * t, 0.01 + 0.34 * t * long * (1 - abs(aside)), 1.80 + 0.30 * math.sin(min(PI, t * 2.3)) * (0.62 + lift) - (0.34 - lift) * t * t * long))


class Sword:
    """The Dawn sword. Its grip lies at `at`, its blade points along `way`, its flat looks at `face`."""

    def __init__(self, at, way, face, size=1.0):
        self.thing = next(o for o in bring("swords/dawn") if o.type == "MESH" and o.name.startswith("model"))
        up = Vector(way).normalized()
        flat = Vector(face)
        flat = (flat - up * flat.dot(up)).normalized()
        self.place = Matrix.Translation(at) @ Matrix((-flat.cross(up), -flat, up)).transposed().to_4x4() @ Matrix.Scale(size, 4)
        colours = self.thing.data.color_attributes["Color"].data
        for corner in colours:
            r, g, b, _a = corner.color
            if r > 0.9 and b < 0.5:  # The sun in the guard is pale fire: orange light means danger.
                corner.color = (1.0, 0.88, 0.58, 1)
        smooth(self.thing)
        for i, slot in enumerate(self.thing.data.materials):
            if slot.name.startswith("glow"):
                self.thing.data.materials[i] = slot.copy()
                self.thing.data.materials[i].name = "beam"
        self.thing.matrix_world = self.place

    def gauntlet(self, height, thumb=1):
        """A plated fist around the grip."""
        first = len(parts())
        ball("dark_leather", (0, 0.03, height), (0.062, 0.06, 0.07), n=14)
        for i in range(4):
            z = height - 0.054 + 0.036 * i
            for j in range(6):
                a, b = (-2.75 + 0.47 * (j + s) for s in (0, 1))
                r = 0.057 - 0.003 * abs(i - 1.5)
                tube("dark_leather" if j % 2 else "steel", (r * math.cos(a), r * math.sin(a), z), (r * math.cos(b), r * math.sin(b), z), 0.0185, 0.0185, 10)
        for i in range(2):
            ball("steel", (thumb * (0.045 - 0.03 * i), -0.055 - 0.012 * i, height + 0.062), (0.03, 0.024, 0.021), n=10)
        box("steel", (-thumb * 0.062, 0.02, height), (0.03, 0.085, 0.13), bevel=0.012)
        for part in parts()[first:]:
            part.matrix_world = self.place @ part.matrix_world

    def along(self, height, ahead=0.0):
        return self.place @ Vector((0, -ahead, height))


# --- the arch ----------------------------------------------------------------------------------


def arch(place, half, spring, rise, seed=2):
    """A pointed doorway in a dark wall, with the night behind it."""
    chance = random.Random(seed)
    first = len(parts())
    bottom = -2.2
    for row in range(32):
        x = -2.6 + (0.2 if row % 2 else 0.0)
        while x < 2.6:
            wide = chance.uniform(0.34, 0.5)
            box("slab", (x + wide / 2, 0.12 + chance.uniform(-0.015, 0.015), bottom + 0.19 * row), (wide - 0.016, 0.2, 0.176), bevel=0.016)
            x += wide
    box("mortar", (0, 0.2, 0.8), (7, 0.1, 7))
    outer = gothic(half, bottom, spring, rise, 9)
    stones = list(zip(outer, outer[1:]))
    for i, (a, b) in enumerate(stones):
        a, b = Vector(a), Vector(b)
        length = (b - a).length
        for k in range(max(1, round(length / 0.21))):
            n = max(1, round(length / 0.21))
            p, q = a.lerp(b, k / n), a.lerp(b, (k + 1) / n)
            out = Vector((q.y - p.y, -(q.x - p.x))).normalized()
            deep = 0.21 + (0.03 if (i + k) % 2 else 0.0)
            gap = (q - p) * 0.035
            fan = [p + gap, q - gap, q - gap + out * deep + (q - p) * 0.10, p + gap + out * deep - (q - p) * 0.10]
            lean = chance.uniform(-0.012, 0.012)
            mesh("rampart", [(v.x, y, v.y) for y in (-0.10 + lean, 0.1) for v in fan], [(0, 1, 2, 3), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)], bevel=0.018)
    inner = gothic(half, bottom, spring, rise, 24)
    moulding("rampart", inner, [(0.02, 0.06), (-0.03, 0.05), (-0.035, 0.015), (-0.07, 0.01), (-0.075, -0.03)], 0.0)
    pane("window_glow", inner, 0.005)
    night = parts()[-1]
    night.data.materials[0] = bpy.data.materials.new("night")
    for part in parts()[first:]:
        part.matrix_world = place @ part.matrix_world
        part["wall"] = True


# --- surfaces and light ------------------------------------------------------------------------


def surfaces(moon):
    """moon is where the night behind the arch is brightest, in the world."""
    for material in list(bpy.data.materials):
        kind = material.name.split(".")[0]
        material.use_nodes = True
        nodes, links = material.node_tree.nodes, material.node_tree.links
        nodes.clear()

        def node(name, **values):
            made = nodes.new("ShaderNode" + name)
            for key, value in values.items():
                made.inputs[key.replace("_", " ")].default_value = value
            return made

        out, paint = node("OutputMaterial"), node("VertexColor")
        paint.layer_name = "Color"
        if kind in ("glow", "beam", "night"):
            shine = node("Emission")
            links.new(shine.outputs[0], out.inputs[0])
            if kind == "glow":
                links.new(paint.outputs[0], shine.inputs[0])
                shine.inputs[1].default_value = 5.0
            elif kind == "beam":
                # White in the middle and cyan at the edges, so that it stays a blade and not a stick.
                where, split, off, edge, ramp = node("TexCoord"), node("SeparateXYZ"), node("Math"), node("Math"), node("ValToRGB")
                off.operation, edge.operation = "ABSOLUTE", "DIVIDE"
                edge.inputs[1].default_value = 0.056
                links.new(where.outputs["Object"], split.inputs[0])
                links.new(split.outputs[0], off.inputs[0])
                links.new(off.outputs[0], edge.inputs[0])
                links.new(edge.outputs[0], ramp.inputs[0])
                low, high = ramp.color_ramp.elements
                low.position, low.color = 0.30, (2.2, 3.0, 3.3, 1)
                high.position, high.color = 0.98, (0.10, 1.05, 1.9, 1)
                sun, tint, red = node("Mix"), node("SeparateColor"), node("Math")
                sun.data_type, red.operation, red.inputs[1].default_value = "RGBA", "GREATER_THAN", 0.7
                links.new(paint.outputs[0], tint.inputs[0])
                links.new(tint.outputs[0], red.inputs[0])
                links.new(red.outputs[0], sun.inputs[0])
                links.new(ramp.outputs[0], sun.inputs[6])
                sun.inputs[7].default_value = (2.4, 2.1, 1.35, 1)
                links.new(sun.outputs[2], shine.inputs[0])
                shine.inputs[1].default_value = 1.0
            else:
                where, away, ramp, noise, mixed = node("NewGeometry"), node("VectorMath"), node("ValToRGB"), node("TexNoise", Scale=2.6, Detail=5), node("Mix")
                away.operation = "DISTANCE"
                away.inputs[1].default_value = moon
                links.new(where.outputs["Position"], away.inputs[0])
                links.new(away.outputs["Value"], ramp.inputs[0])
                low, high = ramp.color_ramp.elements
                low.position, low.color = 0.0, (0.055, 0.17, 0.46, 1)
                high.position, high.color = 0.95, (0.003, 0.008, 0.032, 1)
                ramp.color_ramp.elements.new(0.42).color = (0.022, 0.066, 0.22, 1)
                mixed.data_type, mixed.blend_type = "RGBA", "MULTIPLY"
                mixed.inputs[0].default_value = 0.55
                links.new(ramp.outputs[0], mixed.inputs[6])
                links.new(noise.outputs[0], mixed.inputs[7])
                links.new(mixed.outputs[2], shine.inputs[0])
                shine.inputs[1].default_value = 0.75
            continue
        surface = node("BsdfPrincipled")
        links.new(surface.outputs[0], out.inputs[0])
        if kind == "hair":
            surface.inputs["Base Color"].default_value = (0.50, 0.006, 0.022, 1)
            surface.inputs["Roughness"].default_value = 0.5
            surface.inputs["Specular IOR Level"].default_value = 0.22
            continue
        links.new(paint.outputs[0], surface.inputs["Base Color"])
        metal = kind == "metal"
        noise, rough, bump = node("TexNoise", Scale=11 if metal else 16, Detail=7), node("MapRange"), node("Bump", Strength=0.10 if metal else 0.3, Distance=0.02)
        rough.inputs[3].default_value, rough.inputs[4].default_value = (0.22, 0.46) if metal else (0.7, 0.95)
        surface.inputs["Metallic"].default_value = 0.9 if metal else 0.0
        surface.inputs["Specular IOR Level"].default_value = 0.5 if metal else 0.12
        links.new(noise.outputs[0], rough.inputs[0])
        links.new(rough.outputs[0], surface.inputs["Roughness"])
        links.new(noise.outputs[0], bump.inputs["Height"])
        links.new(bump.outputs[0], surface.inputs["Normal"])


def sky(strength=0.2):
    """Something cold and uneven for the metal to mirror."""
    world = bpy.context.scene.world = bpy.data.worlds.new("w")
    world.use_nodes = True
    nodes, links = world.node_tree.nodes, world.node_tree.links
    place, split, ramp = (nodes.new("ShaderNode" + kind) for kind in ("TexCoord", "SeparateXYZ", "ValToRGB"))
    links.new(place.outputs["Generated"], split.inputs[0])
    links.new(split.outputs[2], ramp.inputs[0])
    links.new(ramp.outputs[0], nodes["Background"].inputs[0])
    nodes["Background"].inputs[1].default_value = strength
    low, high = ramp.color_ramp.elements
    low.color, high.color = (0.012, 0.018, 0.05, 1), (0.30, 0.42, 0.85, 1)
    ramp.color_ramp.elements.new(0.35).color = (0.05, 0.075, 0.19, 1)


def lamp(at, target, power, colour, size, tall=None, only=None):
    """only is a collection of the things it lights; the rest stays dark."""
    light = bpy.data.lights.new("l", "AREA")
    light.energy, light.color, light.size = power, colour, size
    if tall:
        light.shape, light.size_y = "RECTANGLE", tall
    thing = bpy.data.objects.new("l", light)
    bpy.context.scene.collection.objects.link(thing)
    if only:
        thing.light_linking.receiver_collection = only
    thing.location = at
    thing.rotation_euler = (Vector(target) - Vector(at)).to_track_quat("-Z", "Y").to_euler()


class Eye:
    """A camera around the knight. Its words "right", "up" and "near" make lights easy to place."""

    def __init__(self, around, above, target, high, far=4.2, roll=0.0):
        a, e = math.radians(around), math.radians(above)
        self.target, self.around = Vector(target), a
        self.near = Vector((math.sin(a) * math.cos(e), -math.cos(a) * math.cos(e), math.sin(e)))
        self.right = Vector((math.cos(a), math.sin(a), 0))
        self.up = self.near.cross(self.right)
        camera = bpy.data.cameras.new("c")
        camera.lens, camera.sensor_width = 36 * far / high, 36
        thing = bpy.data.objects.new("c", camera)
        bpy.context.scene.collection.objects.link(thing)
        thing.location = self.target + self.near * far
        thing.rotation_euler = ((-self.near).to_track_quat("-Z", "Y").to_matrix() @ Matrix.Rotation(math.radians(roll), 3, "Z")).to_euler()
        bpy.context.scene.camera = thing

    def spot(self, right, up, near):
        return self.target + self.right * right + self.up * up + self.near * near

    def behind(self, right, far):
        """Where the wall stands: upright, square to the eye, heights counted from the floor."""
        middle = self.target + self.right * right - Vector((self.near.x, self.near.y, 0)).normalized() * far
        middle.z = 0
        return Matrix.Translation(middle) @ Matrix.Rotation(self.around, 4, "Z")


COLD, DEEP, BEAM = (0.45, 0.66, 1.0), (0.22, 0.34, 1.0), (0.42, 0.88, 1.0)


# --- three options -----------------------------------------------------------------------------


def vigil():
    """Straight ahead and close: a slightly smaller sword stands upright before the closed visor, held in both hands."""
    knight = Knight()
    sword = Sword((0, -0.38, 0.90), (0, 0, 1), FORWARD, 0.8)
    knight.reach("R", (-0.09, -0.30, 0.92), (-1, 0.2, -0.5), (0.6, -0.5, 0))
    knight.reach("L", (0.09, -0.30, 0.82), (1, 0.2, -0.5), (-0.6, -0.5, 0))
    knight.settle()
    sword.gauntlet(0.03, 1)
    plume(knight.head, game_plume(0.12, 1.35, 0.42), 0.085)
    eye = Eye(0, 2, (0.02, 0, 1.485), 1.17)
    arch(eye.behind(0, 0.75), 0.56, 1.42, 0.72)
    lamp(sword.along(0.62, -0.03), (0, 0, 1.45), 9, BEAM, 0.05, 0.8)
    return eye, eye.spot(0, 0.2, -0.75)


def crossing():
    """Three quarters: the blade crosses the picture and lights the visor from below."""
    knight = Knight()
    knight.turn("head", -8, UP)
    at = Vector((-0.30, -0.42, 0.96))
    sword = Sword(at, (0.40, -0.40, 0.88), (-0.5, -0.86, 0.1))
    knight.reach("R", at + Vector((-0.02, 0.05, -0.03)), (-1, 0.4, -0.6), (0.3, -0.9, 0))
    knight.settle()
    sword.gauntlet(0, 1)
    plume(knight.head, game_plume(0.12, 1.55), 0.095, 54)
    eye = Eye(-34, 4, (0.115, -0.05, 1.455), 1.33)
    arch(eye.behind(0.05, 0.8), 0.6, 1.4, 0.74)
    lamp(sword.along(0.6, -0.05), (0, 0, 1.45), 10, BEAM, 0.05, 0.8)
    return eye, eye.spot(-0.05, 0.2, -0.8)


def oath():
    """From below and nearly from the side: he lifts the sword and looks up at it."""
    knight = Knight()
    knight.turn("head", -12, (1, 0, 0))
    at = Vector((-0.20, -0.42, 1.08))
    sword = Sword(at, (0, 0.05, 1), (0.8, -0.5, 0))
    knight.reach("R", at + Vector((0, 0.05, -0.03)), (-0.6, 0.2, -1), (0, -1, 0))
    knight.settle()
    sword.gauntlet(0, 1)
    plume(knight.head, game_plume(0.08, 1.4))
    eye = Eye(60, -15, (0, -0.09, 1.58), 1.30)
    arch(eye.behind(0, 0.8), 0.62, 1.62, 0.78)
    lamp(sword.along(0.6, -0.02), (0, 0, 1.5), 10, BEAM, 0.05, 0.8)
    return eye, eye.spot(0, 0.15, -0.8)


OPTIONS = (vigil, crossing, oath)
# What 32 and 16 pixels show: the middle of the crop, and how much of the picture it keeps.
CLOSER = {"vigil": (0.54, 0.59, 0.80), "crossing": (0.52, 0.58, 0.82), "oath": (0.50, 0.55, 0.88)}
CLOSEST = {**CLOSER, "crossing": (0.53, 0.63, 0.74)}  # At 16 pixels only plume, visor and blade have room.


# --- from light to picture ---------------------------------------------------------------------


def pixels_of(path):
    image = bpy.data.images.load(path)
    wide, tall = image.size
    pixels = numpy.empty(wide * tall * 4, dtype=numpy.float32)
    image.pixels.foreach_get(pixels)
    bpy.data.images.remove(image)
    return pixels.reshape(tall, wide, 4)


def save(pixels, name):
    tall, wide = pixels.shape[:2]
    image = bpy.data.images.new("out", wide, tall, alpha=True)
    image.pixels.foreach_set(numpy.clip(pixels, 0, 1).astype(numpy.float32).ravel())
    image.filepath_raw, image.file_format = os.path.join(OUT, name + ".png"), "PNG"
    image.save()
    bpy.data.images.remove(image)


def encoded(linear):
    linear = numpy.clip(linear, 0, 1)
    return numpy.where(linear < 0.0031308, linear * 12.92, 1.055 * numpy.power(linear, 1 / 2.4) - 0.055)


def decoded(colour):
    return numpy.where(colour < 0.04045, colour / 12.92, numpy.power((colour + 0.055) / 1.055, 2.4))


def developed(light, glow=0.75):
    """Glow around what shines, darker corners, and a soft shoulder instead of burnt patches."""
    side = light.shape[0]
    bright = numpy.clip(light - 1.0, 0, 4)
    for reach, share in ((side // 170, 0.22), (side // 50, 0.20), (side // 16, 0.24)):
        light = light + numpy.stack([blurred(bright[..., c], max(1, reach)) for c in range(3)], axis=2) * share * glow * numpy.array((0.35, 0.85, 1.15))
    y, x = numpy.mgrid[-1:1:side * 1j, -1:1:side * 1j]
    corner = numpy.clip((numpy.hypot(x, y) - 0.62) / 0.8, 0, 1)
    light = light * (1 - 0.72 * corner ** 1.3)[..., None]
    return 1 - numpy.exp(-light * 1.45)


def resampled(square, down, across):
    """The picture at these rows and columns, mixed from the nearest pixels."""
    for axis, spots in enumerate((down, across)):
        spots = numpy.clip(spots, 0, SIZE - 1)
        low = numpy.floor(spots).astype(int)
        high = numpy.minimum(low + 1, SIZE - 1)
        part = (spots - low).astype(numpy.float32).reshape((-1, 1, 1) if axis == 0 else (1, -1, 1))
        square = numpy.take(square, low, axis) * (1 - part) + numpy.take(square, high, axis) * part
    return square


def closer(square, x, y, share):
    """A tighter crop for the smallest sizes. x and y are its middle, counted from the lower left corner."""
    steps = ((numpy.arange(SIZE) + 0.5) / SIZE - 0.5) * share
    return resampled(square, (y + steps) * SIZE - 0.5, (x + steps) * SIZE - 0.5)


def rounded(square):
    """The shape of a macOS icon: 824 of 1024 pixels, soft corners, a shadow and a thin edge of light."""
    middle = SIZE / 2
    y, x = numpy.mgrid[0:SIZE, 0:SIZE] + 0.5
    out = numpy.maximum(numpy.abs(numpy.stack([x, y]) - middle) - (412 - 186), 0)
    depth = 186 - numpy.hypot(out[0], out[1])
    inside = numpy.clip(depth + 0.5, 0, 1)
    small = resampled(square, ((numpy.arange(SIZE) + 0.5 - middle) / 824 + 0.5) * SIZE - 0.5, ((numpy.arange(SIZE) + 0.5 - middle) / 824 + 0.5) * SIZE - 0.5)
    edge = numpy.clip(1 - numpy.abs(depth - 2.5) / 2.5, 0, 1) * (0.25 + 0.75 * y / SIZE)
    small = small + edge[..., None] * numpy.array((0.10, 0.17, 0.30))
    shadow = numpy.roll(blurred(inside.astype(numpy.float32), 9), -10, axis=0) * 0.45
    alpha = inside + shadow * (1 - inside)
    return numpy.concatenate([small * (inside / numpy.maximum(alpha, 1e-4))[..., None], alpha[..., None]], axis=2)


def reduced(picture, side):
    """Averages light, not colour codes, and gives the smallest ones their edges back."""
    n = SIZE // side
    if n == 1:
        return picture
    if SIZE % side:
        steps = (numpy.arange(n * side) + 0.5) / (n * side) * SIZE - 0.5
        picture = resampled(picture, steps, steps)
    solid = picture[..., 3:4]
    boxes = numpy.concatenate([picture[..., :3] * solid, solid], axis=2).reshape(side, n, side, n, 4).mean(axis=(1, 3))
    colour = boxes[..., :3] / numpy.maximum(boxes[..., 3:4], 1e-4)
    if side <= 64:
        near = numpy.pad(colour, ((1, 1), (1, 1), (0, 0)), "edge")
        soft = (near[:-2, 1:-1] + near[2:, 1:-1] + near[1:-1, :-2] + near[1:-1, 2:]) / 4
        colour = numpy.clip(colour + (colour - soft) * 0.45, 0, 1)
    return numpy.concatenate([colour, boxes[..., 3:4]], axis=2)


def light_of(option):
    """Renders an option, and keeps its light for "again"."""
    target = os.path.join(OUT, option.__name__ + ("_draft" if DRAFT else "") + ".exr")
    if "again" in WORDS:
        return pixels_of(target)[..., :3]
    start()
    eye, moon = option()
    surfaces(moon)
    sky()
    wall = {part.name for part in parts() if part.get("wall")}
    figure = bpy.data.collections.new("figure")
    for thing in bpy.context.scene.collection.objects:
        if thing.type in ("MESH", "CURVE") and thing.name not in wall:
            figure.objects.link(thing)
    lamp(eye.spot(-1.5, 0.9, -0.6), eye.target, 100, COLD, 0.5, only=figure)
    lamp(eye.spot(1.5, 0.8, -0.6), eye.target, 100, DEEP, 0.5, only=figure)
    lamp(eye.spot(-0.8, 1.8, 2.4), eye.target, 7, COLD, 1.2, only=figure)
    steel = bpy.data.collections.new("steel")
    for thing in figure.objects:
        if any(slot and slot.name == "beam" for slot in thing.data.materials):
            steel.objects.link(thing)
    lamp(eye.spot(-0.5, 0.3, 1.8), eye.target, 16, COLD, 1.6, only=steel)
    lamp(eye.spot(0, 2.2, 1.4), eye.spot(0, 0.2, -0.8), 14, DEEP, 0.8)
    scene = bpy.context.scene
    scene.render.engine, scene.cycles.device, scene.cycles.samples = "CYCLES", "CPU", 24 if DRAFT else 220
    scene.cycles.use_denoising, scene.cycles.max_bounces = True, 5
    scene.render.resolution_x = scene.render.resolution_y = 512 if DRAFT else SIZE
    scene.render.image_settings.file_format = "OPEN_EXR"
    scene.view_settings.view_transform = "Standard"
    scene.render.filepath = target
    bpy.ops.render.render(write_still=True)
    return pixels_of(target)[..., :3]


def draw(option):
    raw = light_of(option)
    light = developed(raw)
    name = option.__name__
    if DRAFT:
        save(numpy.concatenate([encoded(light), numpy.ones_like(light[..., :1])], axis=2), name + "_draft")
        return
    faint = developed(raw, 0.25)  # Less glow for the smallest, or it fills the slit of the visor.
    stark = numpy.power(developed(raw, 0.0), 1.25) * 1.05  # Dimmer steel, so that the blade alone is white at 16.
    for ending, shape in (("", lambda view: numpy.concatenate([view, numpy.ones_like(view[..., :1])], axis=2)), ("_macos", rounded)):
        views = {SIZE: shape(light)}
        views[32], views[16] = shape(closer(faint, *CLOSER[name])), shape(closer(stark, *CLOSEST[name]))
        for side in (SIZE, *SMALLER):
            small = reduced(views.get(side, views[SIZE]), side)
            save(numpy.concatenate([encoded(small[..., :3]), small[..., 3:4]], axis=2), name + ending + ("" if side == SIZE else f"_{side}"))
    print(f"ICON {name}")


def contact_sheet():
    """Every option at 512, 64, 32 and 16, on a light and on a dark ground, in both shapes."""
    gap, step = 32, 512 * 2 + 64 * 2 + 32 * 5
    whole = numpy.zeros((3 * (512 + gap) + gap, 2 * step, 3), dtype=numpy.float32)
    whole[:, :step], whole[:, step:] = decoded(numpy.array((0.93, 0.93, 0.94))), decoded(numpy.array((0.11, 0.11, 0.13)))

    def put(name, left, top):
        picture = pixels_of(os.path.join(OUT, name + ".png"))[::-1]
        tall, wide = picture.shape[:2]
        spot = whole[top:top + tall, left:left + wide]
        spot[:] = spot * (1 - picture[..., 3:4]) + decoded(picture[..., :3]) * picture[..., 3:4]

    for row, option in enumerate(OPTIONS):
        top = gap + row * (512 + gap)
        for ground in (0, 1):
            left = ground * step + gap
            put(f"{option.__name__}_macos_512", left, top)
            put(f"{option.__name__}_512", left + 512 + gap, top)
            for column, ending in enumerate(("_macos", "")):
                for side, down in ((64, 120), (32, 232), (16, 312)):
                    put(f"{option.__name__}{ending}_{side}", left + 2 * (512 + gap) + column * (64 + gap) + (64 - side) // 2, top + down)
    save(numpy.concatenate([encoded(whole), numpy.ones_like(whole[..., :1])], axis=2)[::-1], "contact_sheet")


def install(name):
    """Makes this option the icon of the game. project.godot and export_presets.cfg name the three files."""
    target = os.path.join(ROOT, "content", "interface", "app_icon")

    def picture(ending, side):
        with open(os.path.join(OUT, f"{name}{ending}" + ("" if side == SIZE else f"_{side}") + ".png"), "rb") as file:
            return file.read()

    with open(target + ".png", "wb") as file:
        file.write(picture("", 512))
    sides = (16, 32, 48, 64, 128, 256)
    images = [picture("", side) for side in sides]
    begin = 6 + 16 * len(sides)
    with open(target + ".ico", "wb") as file:
        file.write(struct.pack("<3H", 0, 1, len(sides)))
        for side, image in zip(sides, images):
            file.write(struct.pack("<4B2H2I", side % 256, side % 256, 0, 0, 1, 32, len(image), begin))
            begin += len(image)
        file.write(b"".join(images))
    folder = os.path.join(bpy.app.tempdir, "app_icon.iconset")
    os.makedirs(folder)
    for side in (16, 32, 128, 256, 512):
        for scale, ending in ((1, ""), (2, "@2x")):
            with open(os.path.join(folder, f"icon_{side}x{side}{ending}.png"), "wb") as file:
                file.write(picture("_macos", side * scale))
    subprocess.run(["iconutil", "-c", "icns", "-o", target + ".icns", folder], check=True)
    print(f"ICON {name} is the icon of the game")


os.makedirs(OUT, exist_ok=True)
chosen = [option for option in OPTIONS if option.__name__ in WORDS] or ([] if "sheet" in WORDS else OPTIONS)
for option in chosen:
    draw(option)
if not DRAFT:
    contact_sheet()
if "install" in WORDS:
    if len(chosen) != 1 or DRAFT:
        sys.exit("install needs exactly one option, and no draft")
    install(chosen[0].__name__)
