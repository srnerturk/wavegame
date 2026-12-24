"""Draws frames of an exported character, to check what the game will get.

blender --background --python art/preview.py -- OUT.png MODEL HELD VIEW CLIP:SECONDS ...
VIEW is front, side, back or game. HELD is like hand.R=swords/dawn, or "-".
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *  # noqa: E402,F403

VIEWS = {"front": (8, -2.6, 2.2), "side": (0.5, -8, 1.5), "back": (-7, 4, 4), "game": (6, -6, 6.5)}
COLUMNS = 5


def dress():
    for name, metal, rough, glow in (("matte", 0, 0.85, 0), ("metal", 0.6, 0.42, 0), ("glow", 0, 0.5, 4)):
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


def load(path):
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=os.path.join(MODELS, path + ".glb"))
    return [o for o in bpy.data.objects if o not in before]


def pose(rig, clip, seconds):
    action = next(a for a in bpy.data.actions if a.name.split("-")[0].removesuffix("_rig") == clip)
    for track in rig.animation_data.nla_tracks:
        track.mute = True
    rig.animation_data.action = action
    rig.animation_data.action_slot = action.slots[0]
    bpy.context.scene.frame_set(0, subframe=0)
    frame = seconds * FPS
    bpy.context.scene.frame_set(int(frame), subframe=frame % 1)


def main():
    out, model, held, view, *shots = sys.argv[sys.argv.index("--") + 1 :]
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.render.fps = FPS
    rig = next(o for o in load(model) if o.type == "ARMATURE")
    if held != "-":
        bone, path = held.split("=")
        thing = next(o for o in load(path) if o.type == "MESH")
        thing.parent, thing.parent_type, thing.parent_bone = rig, "BONE", bone
        thing.matrix_parent_inverse.identity()
        # A hand points along its own Y, and children hang from its tail.
        grip = 0.035 - rig.data.bones[bone].length
        thing.matrix_basis = Matrix.Translation((0, grip, 0)) @ Matrix.Rotation(-PI / 2, 4, "X")
    dress()
    bpy.ops.mesh.primitive_plane_add(size=60)
    floor = bpy.data.materials.new("floor")
    floor.use_nodes = True
    floor.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.05, 0.055, 0.09, 1)
    bpy.context.object.data.materials.append(floor)
    world = scene.world = bpy.data.worlds.new("w")
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs[0].default_value = (0.3, 0.38, 0.75, 1)
    world.node_tree.nodes["Background"].inputs[1].default_value = 0.45
    for kind, power, colour, turn in (("SUN", 3.0, (0.8, 0.88, 1), (0.8, 0.5, 0.6)), ("SUN", 1.2, (1, 0.7, 0.45), (0.9, -0.9, 0))):
        light = bpy.data.lights.new("l", kind)
        light.energy, light.color = power, colour
        lamp = bpy.data.objects.new("l", light)
        scene.collection.objects.link(lamp)
        lamp.rotation_euler = turn
    camera = bpy.data.cameras.new("c")
    camera.type, camera.ortho_scale = "ORTHO", 2.7
    eye = bpy.data.objects.new("c", camera)
    scene.collection.objects.link(eye)
    eye.location = VIEWS[view]
    target = Vector((0.1, 0, 0.92))
    eye.rotation_euler = (target - eye.location).to_track_quat("-Z", "Y").to_euler()
    scene.camera = eye
    scene.render.engine, scene.cycles.device, scene.cycles.samples = "CYCLES", "CPU", 12
    scene.cycles.use_denoising, scene.cycles.max_bounces = True, 2
    scene.view_settings.view_transform = "Standard"
    size = 340 if len(shots) > 2 else 800
    scene.render.resolution_x = scene.render.resolution_y = size
    tiles = []
    for i, shot in enumerate(shots):
        clip, seconds = shot.split(":")
        pose(rig, clip, float(seconds))
        scene.render.filepath = f"{out}.{i}.png"
        bpy.ops.render.render(write_still=True)
        tiles.append(bpy.data.images.load(scene.render.filepath))
    sheet_of(tiles, size, out)


def sheet_of(tiles, size, out):
    import numpy

    columns = min(COLUMNS, len(tiles))
    rows = -(-len(tiles) // columns)
    whole = numpy.zeros((rows * size, columns * size, 4), dtype=numpy.float32)
    for i, tile in enumerate(tiles):
        pixels = numpy.empty(size * size * 4, dtype=numpy.float32)
        tile.pixels.foreach_get(pixels)
        top, left = (rows - 1 - i // columns) * size, (i % columns) * size
        whole[top : top + size, left : left + size] = pixels.reshape(size, size, 4)
        os.remove(bpy.path.abspath(tile.filepath))
    image = bpy.data.images.new("sheet", columns * size, rows * size)
    image.pixels.foreach_set(whole.ravel())
    image.filepath_raw, image.file_format = out, "PNG"
    image.save()


main()
