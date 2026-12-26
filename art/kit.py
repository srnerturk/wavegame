"""Shared building blocks for every model of the game.

A model is a list of simple parts. Each part belongs to one bone and has one colour from the
palette. Models face -Y while they are built and +X once exported, which is "ahead" in the game.
"""
import math
import os

import bpy
from mathutils import Matrix, Quaternion, Vector
from mathutils.bvhtree import BVHTree

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MODELS = os.path.join(ROOT, "content", "models")
FPS = 60
PI = math.pi

# name: (surface, linear colour). The game dresses the three surfaces with its own shader.
PALETTE = {
    "steel": ("metal", (0.40, 0.45, 0.56)),
    "dark_steel": ("metal", (0.13, 0.15, 0.21)),
    "black_steel": ("metal", (0.085, 0.102, 0.155)),
    "mail": ("metal", (0.17, 0.19, 0.25)),
    "gold": ("metal", (0.80, 0.46, 0.10)),
    "dead_gold": ("metal", (0.46, 0.34, 0.16)),
    "night_cloth": ("matte", (0.040, 0.070, 0.175)),
    "navy": ("matte", (0.035, 0.085, 0.33)),
    "wine": ("matte", (0.23, 0.018, 0.035)),
    "leather": ("matte", (0.20, 0.085, 0.035)),
    "dark_leather": ("matte", (0.075, 0.035, 0.02)),
    "black": ("matte", (0.008, 0.008, 0.015)),
    "rust": ("metal", (0.24, 0.115, 0.07)),
    "goblin": ("matte", (0.13, 0.27, 0.065)),
    "goblin_pale": ("matte", (0.27, 0.40, 0.12)),
    "goblin_frost": ("matte", (0.10, 0.20, 0.30)),
    "goblin_ash": ("matte", (0.085, 0.07, 0.075)),
    "orc": ("matte", (0.16, 0.22, 0.17)),
    "orc_pale": ("matte", (0.27, 0.33, 0.24)),
    "bone": ("matte", (0.62, 0.55, 0.39)),
    "fur": ("matte", (0.13, 0.105, 0.11)),
    "fur_pale": ("matte", (0.24, 0.19, 0.18)),
    "skin_pink": ("matte", (0.42, 0.20, 0.19)),
    "rag": ("matte", (0.20, 0.16, 0.10)),
    "moss": ("matte", (0.055, 0.085, 0.06)),
    "violet": ("matte", (0.085, 0.03, 0.15)),
    "violet_dark": ("matte", (0.03, 0.012, 0.055)),
    "wood": ("matte", (0.21, 0.10, 0.04)),
    "wood_dark": ("matte", (0.09, 0.045, 0.022)),
    "ember": ("glow", (1.0, 0.28, 0.04)),
    "eye_yellow": ("glow", (0.9, 0.62, 0.08)),
    "skin_frost": ("matte", (0.20, 0.27, 0.36)),
    "eye_frost": ("glow", (0.40, 0.72, 1.0)),
    "wolf": ("matte", (0.155, 0.195, 0.275)),
    "wolf_dark": ("matte", (0.050, 0.064, 0.100)),
    "eye_ghost": ("glow", (0.35, 0.8, 0.3)),
    "stone": ("matte", (0.100, 0.103, 0.132)),
    "stone_pale": ("matte", (0.175, 0.182, 0.222)),
    "basalt": ("matte", (0.034, 0.033, 0.045)),
    "basalt_pale": ("matte", (0.085, 0.083, 0.105)),
    "slab": ("matte", (0.062, 0.064, 0.082)),
    "mortar": ("matte", (0.038, 0.038, 0.050)),
    "rampart": ("matte", (0.072, 0.092, 0.132)),
    "rampart_pale": ("matte", (0.130, 0.160, 0.215)),
    "flagstone": ("matte", (0.050, 0.064, 0.094)),
    "snow": ("matte", (0.42, 0.50, 0.62)),
    "snow_worn": ("matte", (0.170, 0.210, 0.285)),
    "icicle": ("matte", (0.30, 0.42, 0.56)),
    "window_glow": ("glow", (0.34, 0.23, 0.09)),
    # The sunken library: green stone, old wood and thousands of books.
    "library_stone": ("matte", (0.050, 0.074, 0.068)),
    "library_pale": ("matte", (0.110, 0.142, 0.122)),
    "library_tile": ("matte", (0.034, 0.055, 0.051)),
    "library_wood": ("matte", (0.085, 0.048, 0.026)),
    "book_green": ("matte", (0.045, 0.115, 0.080)),
    "book_brown": ("matte", (0.175, 0.090, 0.045)),
    "book_blue": ("matte", (0.040, 0.072, 0.135)),
    "book_plum": ("matte", (0.105, 0.050, 0.095)),
    "book_ochre": ("matte", (0.230, 0.160, 0.060)),
    "drowned": ("matte", (0.044, 0.140, 0.130)),
    "drowned_pale": ("matte", (0.120, 0.260, 0.225)),
    "mirror": ("glow", (0.150, 0.360, 0.300)),
    "mirror_edge": ("glow", (0.340, 0.700, 0.580)),
    "page": ("matte", (0.400, 0.370, 0.270)),
    # Those who drowned in it: wet paper, ink, and flesh that has not seen the sun.
    "paper": ("matte", (0.580, 0.545, 0.410)),
    "ink": ("matte", (0.014, 0.026, 0.032)),
    "ink_smoke": ("matte", (0.070, 0.118, 0.122)),
    "habit": ("matte", (0.105, 0.088, 0.050)),
    "skin_drowned": ("matte", (0.270, 0.350, 0.280)),
    "eye_drowned": ("glow", (0.480, 0.900, 0.480)),
    "gullet": ("matte", (0.070, 0.016, 0.052)),
    "tongue": ("matte", (0.330, 0.105, 0.240)),
    "glass_deep": ("glow", (0.006, 0.050, 0.052)),
    "glass_sea": ("glow", (0.016, 0.130, 0.115)),
    "glass_jade": ("glow", (0.060, 0.300, 0.220)),
    # The broken palace: ivory marble, plum tiles and cloth that has lost its shine.
    "marble": ("matte", (0.150, 0.138, 0.136)),
    "marble_pale": ("matte", (0.255, 0.236, 0.222)),
    "marble_tile": ("matte", (0.128, 0.118, 0.120)),
    "plum_tile": ("matte", (0.052, 0.036, 0.066)),
    "bordeaux": ("matte", (0.150, 0.020, 0.048)),
    "bordeaux_dark": ("matte", (0.066, 0.010, 0.026)),
    "parade_steel": ("metal", (0.205, 0.172, 0.190)),
    "eye_hollow": ("glow", (0.62, 0.46, 1.0)),
    # The crypt under the cathedral: warm sandstone, packed earth, roots and old bones.
    "crypt_stone": ("matte", (0.098, 0.080, 0.062)),
    "crypt_pale": ("matte", (0.190, 0.160, 0.122)),
    "crypt_slab": ("matte", (0.078, 0.064, 0.050)),
    "earth": ("matte", (0.052, 0.034, 0.022)),
    "earth_pale": ("matte", (0.092, 0.062, 0.040)),
    "root": ("matte", (0.105, 0.068, 0.040)),
    "old_bone": ("matte", (0.360, 0.305, 0.205)),
    "shroud": ("matte", (0.205, 0.175, 0.130)),
    "wine_dark": ("matte", (0.10, 0.008, 0.018)),
    "wax": ("matte", (0.50, 0.44, 0.31)),
    "candle": ("glow", (0.60, 0.375, 0.11)),
    "glass_violet": ("glow", (0.05, 0.013, 0.13)),
    "glass_blue": ("glow", (0.012, 0.034, 0.14)),
    "glass_pale": ("glow", (0.065, 0.072, 0.16)),
    # Stained glass, drawn by a shader of its own. The ruby is for windows only: elsewhere red means danger.
    "glass_amber": ("glow", (0.62, 0.21, 0.02)),
    "glass_honey": ("glow", (0.78, 0.40, 0.07)),
    "glass_ruby": ("glow", (0.36, 0.022, 0.075)),
    "glass_plum": ("glow", (0.20, 0.035, 0.36)),
    "glass_lilac": ("glow", (0.36, 0.17, 0.62)),
    "silver": ("metal", (0.62, 0.68, 0.80)),
    "ruby": ("metal", (0.55, 0.025, 0.09)),
    "ice": ("metal", (0.30, 0.62, 0.90)),
    "ice_pale": ("matte", (0.62, 0.84, 0.96)),
    "void": ("glow", (0.22, 0.05, 0.55)),
    "light": ("glow", (0.25, 0.85, 1.0)),
    "sunlight": ("glow", (1.0, 0.72, 0.25)),
}

# These wear the game's stone shader in models that ask for it.
STONE = {"stone", "stone_pale", "slab", "mortar", "rampart", "rampart_pale", "flagstone",
         "library_stone", "library_pale", "library_tile", "marble", "marble_pale", "marble_tile", "plum_tile",
         "crypt_stone", "crypt_pale", "crypt_slab", "earth", "earth_pale"}

_parts = []
_bone = None
_has_stone = False


def start(has_stone=False):
    global _has_stone
    _has_stone = has_stone
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.scene.render.fps = FPS
    _parts.clear()
    on(None)


def parts():
    return _parts


def on(bone):
    """Every part made from now on moves with this bone."""
    global _bone
    _bone = bone


# --- parts -------------------------------------------------------------------------------------


def mesh(colour, verts, faces, at=(0, 0, 0), turn=(0, 0, 0), scale=(1, 1, 1), sharp=40, bevel=0, thick=0):
    data = bpy.data.meshes.new("part")
    data.from_pydata(verts, [], faces)
    data.validate()
    part = bpy.data.objects.new("part", data)
    bpy.context.collection.objects.link(part)
    part.location, part.rotation_euler, part.scale = at, turn, scale
    surface, rgb = PALETTE[colour]
    if _has_stone and colour in STONE:
        surface = "stone"
    data.materials.append(bpy.data.materials.get(surface) or bpy.data.materials.new(surface))
    bpy.ops.object.select_all(action="DESELECT")
    part.select_set(True)
    bpy.context.view_layer.objects.active = part
    if thick:
        part.modifiers.new("thick", "SOLIDIFY").thickness = thick
    if bevel:
        rounding = part.modifiers.new("bevel", "BEVEL")
        rounding.width, rounding.segments, rounding.limit_method = bevel, 1, "ANGLE"
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.normals_make_consistent(inside=False)
    bpy.ops.object.mode_set(mode="OBJECT")
    bpy.ops.object.convert(target="MESH")
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    bpy.ops.object.shade_smooth_by_angle(angle=math.radians(sharp))
    colours = part.data.color_attributes.new("Color", "FLOAT_COLOR", "POINT")
    for i in range(len(part.data.vertices)):
        colours.data[i].color = (*rgb, 1)
    if _bone:
        weigh(part, lambda _place: {_bone: 1.0})
    _parts.append(part)
    return part


def weigh(part, share):
    """share(place) returns how much each bone moves that point."""
    part.vertex_groups.clear()
    for vertex in part.data.vertices:
        for bone, weight in share(vertex.co).items():
            group = part.vertex_groups.get(bone) or part.vertex_groups.new(name=bone)
            group.add([vertex.index], weight, "REPLACE")


def lathe(colour, profile, at=(0, 0, 0), turn=(0, 0, 0), scale=(1, 1, 1), n=16, arc=None, **more):
    """Spins (radius, height) points around the vertical axis. An arc is (from, to) in radians."""
    begin, end = arc or (0, 2 * PI)
    columns = n + 1 if arc else n
    verts, faces = [], []
    for radius, height in profile:
        for i in range(columns):
            a = begin + (end - begin) * i / n
            verts.append((radius * math.cos(a), radius * math.sin(a), height))
    for j in range(len(profile) - 1):
        for i in range(n):
            k = (i + 1) % columns
            faces.append((j * columns + i, j * columns + k, (j + 1) * columns + k, (j + 1) * columns + i))
    if not arc:
        last = (len(profile) - 1) * columns
        if profile[0][0] > 0.001:
            faces.append(tuple(range(columns)))
        if profile[-1][0] > 0.001:
            faces.append(tuple(last + i for i in range(columns)))
    return mesh(colour, verts, faces, at, turn, scale, **more)


def ball(colour, at, size, turn=(0, 0, 0), n=10):
    size = size if hasattr(size, "__len__") else (size,) * 3
    rows = max(5, n // 2 + 1)
    profile = [(max(0.0005, math.sin(PI * i / rows)), -math.cos(PI * i / rows)) for i in range(rows + 1)]
    return lathe(colour, profile, at, turn, size, n=n, sharp=80)


def box(colour, at, size, turn=(0, 0, 0), bevel=0.012):
    x, y, z = (side / 2 for side in size)
    verts = [(sx * x, sy * y, sz * z) for sz in (-1, 1) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    faces = [(0, 1, 2, 3), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)]
    return mesh(colour, verts, faces, at, turn, bevel=bevel)


def tube(colour, begin, end, r1, r2, n=10):
    begin, end = Vector(begin), Vector(end)
    way = end - begin
    long = way.length
    profile = [(r1 * 0.6, -r1 * 0.6), (r1, 0), (r2, long), (r2 * 0.6, long + r2 * 0.6)]
    return lathe(colour, profile, begin, way.to_track_quat("Z", "Y").to_euler(), n=n, sharp=70)


def ring(colour, at, radius, thick, turn=(0, 0, 0), scale=(1, 1, 1), n=16, sides=5):
    verts, faces = [], []
    for j in range(sides):
        b = 2 * PI * j / sides
        for i in range(n):
            a, r = 2 * PI * i / n, radius + thick * math.cos(b)
            verts.append((r * math.cos(a), r * math.sin(a), thick * math.sin(b)))
    for j in range(sides):
        for i in range(n):
            k, m = (i + 1) % n, (j + 1) % sides
            faces.append((j * n + i, j * n + k, m * n + k, m * n + i))
    return mesh(colour, verts, faces, at, turn, scale, sharp=80)


def sheet(colour, shape, nu, nv, thick=0.02):
    """Cloth or a curved plate. shape(u, v) gives a point for u and v between 0 and 1."""
    verts = [shape(i / nu, j / nv) for j in range(nv + 1) for i in range(nu + 1)]
    w = nu + 1
    faces = [(j * w + i, j * w + i + 1, (j + 1) * w + i + 1, (j + 1) * w + i) for j in range(nv) for i in range(nu)]
    return mesh(colour, verts, faces, sharp=60, thick=thick)


def plate(colour, outline, thick, at=(0, 0, 0), turn=(0, 0, 0), bevel=0.006):
    """A flat shape cut from (x, z) points."""
    n = len(outline)
    verts = [(x, y, z) for y in (-thick / 2, thick / 2) for x, z in outline]
    faces = [tuple(range(n)), tuple(range(n, 2 * n))] + [(i, (i + 1) % n, (i + 1) % n + n, i + n) for i in range(n)]
    return mesh(colour, verts, faces, at, turn, bevel=bevel)


def blade(colour, outline, thick, at=(0, 0, 0)):
    """A double-edged blade that points up. The outline is (half width, height) from the hilt on."""
    verts, faces = [], []
    for half, height in outline:
        verts += [(-half, 0, height), (0, -thick, height), (half, 0, height), (0, thick, height)]
    for j in range(len(outline) - 1):
        for i in range(4):
            k = (i + 1) % 4
            faces.append((j * 4 + i, j * 4 + k, (j + 1) * 4 + k, (j + 1) * 4 + i))
    return mesh(colour, verts, faces, at, sharp=15)


# --- skeleton and movement ---------------------------------------------------------------------


class Rig:
    """Bones plus poses described in the model's own directions instead of bone axes."""

    def __init__(self, bones):
        """bones: name -> (parent, head, tail), parents first."""
        armature = bpy.data.armatures.new("rig")
        self.object = bpy.data.objects.new("rig", armature)
        bpy.context.collection.objects.link(self.object)
        bpy.context.view_layer.objects.active = self.object
        bpy.ops.object.mode_set(mode="EDIT")
        for name, (parent, head, tail) in bones.items():
            bone = armature.edit_bones.new(name)
            bone.head, bone.tail = head, tail
            bone.parent = armature.edit_bones[parent] if parent else None
            bone.align_roll((0, 0, 1) if abs((bone.tail - bone.head).normalized().z) < 0.7 else (0, -1, 0))
        bpy.ops.object.mode_set(mode="OBJECT")
        self.parents = {name: parent for name, (parent, _h, _t) in bones.items()}
        self.rest = {b.name: b.matrix_local.to_3x3() for b in armature.bones}
        self.clips = []
        self.clear()

    def clear(self):
        self.turned = {}
        self.moved = {}
        self.sized = {}

    def whole(self, name):
        """The bone's turn since rest, in the model's directions."""
        if name is None:
            return Quaternion()
        return self.whole(self.parents[name]) @ self.turned.get(name, Quaternion())

    def place(self, name, point):
        """Where a point that rests at `point` ends up when it moves with this bone."""
        if name is None:
            return Vector(point)
        head = self.object.data.bones[name].head_local
        moved = head + Vector(self.moved.get(name, (0, 0, 0)))
        turned = self.turned.get(name, Quaternion()) @ (Vector(point) - head)
        return self.place(self.parents[name], moved + turned)

    def turn(self, name, x=0, y=0, z=0):
        """Degrees around the model's axes: +x leans ahead, +z turns to the model's left."""
        self.turned[name] = (
            Quaternion((0, 0, 1), math.radians(z))
            @ Quaternion((0, 1, 0), math.radians(y))
            @ Quaternion((1, 0, 0), math.radians(x))
        )

    def aim(self, name, direction, flat=None):
        """Points a bone in a direction. flat is where the flat of a blade in it faces."""
        parent = self.whole(self.parents[name])
        direction = Vector(direction).normalized()
        if flat is None:
            now = parent @ self.rest[name].col[1]
            goal = now.rotation_difference(direction) @ parent
        else:
            flat = Vector(flat)
            flat = (flat - direction * flat.dot(direction)).normalized()
            wanted = Matrix((direction.cross(flat), direction, flat)).transposed()
            goal = (wanted @ self.rest[name].transposed()).to_quaternion()
        self.turned[name] = parent.inverted() @ goal

    def clip(self, name, frames, pose, loops=False, every=1):
        """Records pose(share), share running from 0 to 1."""
        self.object.animation_data_create()
        name = name + "-loop" if loops else name
        action = bpy.data.actions.new(name)
        self.object.animation_data.action = action
        before = {}
        for frame in range(0, frames + 1, every):
            self.clear()
            pose(frame / frames)
            for bone in self.object.pose.bones:
                rest = self.rest[bone.name].to_quaternion()
                turn = rest.inverted() @ self.turned.get(bone.name, Quaternion()) @ rest
                if bone.name in before and before[bone.name].dot(turn) < 0:
                    turn.negate()
                before[bone.name] = turn
                bone.rotation_mode = "QUATERNION"
                bone.rotation_quaternion = turn
                bone.location = self.rest[bone.name].transposed() @ Vector(self.moved.get(bone.name, (0, 0, 0)))
                bone.keyframe_insert("rotation_quaternion", frame=frame)
                bone.scale = (self.sized.get(bone.name, 1.0),) * 3
                bone.keyframe_insert("location", frame=frame)
                bone.keyframe_insert("scale", frame=frame)
        self.clips.append((name, action))
        self.object.animation_data.action = None


def mix(a, b, share):
    return a + (b - a) * share


def ease(share):
    share = min(1, max(0, share))
    return share * share * (3 - 2 * share)


def through(keys, at):
    """Smoothly follows (time, value) keys. Values are numbers or tuples."""
    for (t0, a), (t1, b) in zip(keys, keys[1:]):
        if at <= t1:
            s = ease((at - t0) / (t1 - t0))
            return tuple(mix(p, q, s) for p, q in zip(a, b)) if isinstance(a, tuple) else mix(a, b, s)
    return keys[-1][1]


# --- finishing ---------------------------------------------------------------------------------


def _shade_corners(model, rays=20, reach=0.22):
    """Darkens creases, so shapes stay readable without textures."""
    data = model.data
    tree = BVHTree.FromPolygons([v.co for v in data.vertices], [tuple(p.vertices) for p in data.polygons])
    golden = PI * (3 - math.sqrt(5))
    fan = []
    for i in range(rays):
        z = 1 - (i + 0.5) / rays
        r = math.sqrt(1 - z * z)
        fan.append(Vector((r * math.cos(golden * i), r * math.sin(golden * i), z)))
    glows = {v for p in data.polygons if data.materials[p.material_index].name == "glow" for v in p.vertices}
    colours = data.color_attributes["Color"].data
    for vertex in data.vertices:
        if vertex.index in glows:
            continue
        up = vertex.normal.to_track_quat("Z", "Y")
        begin = vertex.co + vertex.normal * 0.004
        free = 0
        for ray in fan:
            hit = tree.ray_cast(begin, up @ ray, reach)
            free += 1 if hit[0] is None else hit[3] / reach * 0.6
        light = mix(0.35, 1.08, free / rays)
        r, g, b, a = colours[vertex.index].color
        colours[vertex.index].color = (r * light, g * light, b * light, a)


def _join():
    bpy.ops.object.select_all(action="DESELECT")
    for part in _parts:
        part.select_set(True)
    bpy.context.view_layer.objects.active = _parts[0]
    bpy.ops.object.join()
    model = bpy.context.view_layer.objects.active
    model.name = "model"
    return model


def dress():
    """Gives the three surfaces a look for pictures that Blender draws itself."""
    for name, metal, rough, glow in (("matte", 0, 0.85, 0), ("stone", 0, 0.9, 0), ("metal", 0.6, 0.42, 0), ("glow", 0, 0.5, 4)):
        for material in [m for m in bpy.data.materials if m.name.split(".")[0] == name]:
            material.use_nodes = True
            nodes, links = material.node_tree.nodes, material.node_tree.links
            nodes.clear()
            surface, out, paint = (nodes.new(n) for n in ("ShaderNodeBsdfPrincipled", "ShaderNodeOutputMaterial", "ShaderNodeVertexColor"))
            links.new(paint.outputs[0], surface.inputs["Base Color"])
            links.new(surface.outputs[0], out.inputs[0])
            surface.inputs["Metallic"].default_value = metal
            surface.inputs["Roughness"].default_value = rough
            if glow:
                links.new(paint.outputs[0], surface.inputs["Emission Color"])
                surface.inputs["Emission Strength"].default_value = glow


def whole():
    """Joins the parts into one shaded model."""
    model = _join()
    _shade_corners(model)
    return model


def finish(path, rig=None):
    """Joins the parts and writes content/models/<path>.glb."""
    model = whole()
    if rig:
        model.parent = rig.object
        model.modifiers.new("rig", "ARMATURE").object = rig.object
        for name, action in rig.clips:
            track = rig.object.animation_data.nla_tracks.new()
            track.name = name
            track.strips.new(name, 0, action)
        rig.object.rotation_euler.z = PI / 2
    triangles = sum(len(p.vertices) - 2 for p in model.data.polygons)
    target = os.path.join(MODELS, path + ".glb")
    os.makedirs(os.path.dirname(target), exist_ok=True)
    bpy.ops.export_scene.gltf(
        filepath=target, export_yup=True, export_vertex_color="ACTIVE", export_all_vertex_colors=False,
        export_animations=bool(rig), export_animation_mode="NLA_TRACKS", export_force_sampling=True,
    )
    print(f"MODEL {path} {triangles} triangles")
