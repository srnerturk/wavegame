"""Rubies for the hearts and the sun of the special. Frames are in ironwork.py."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import *  # noqa: E402,F403
from studio import blurred, light_up  # noqa: E402

import numpy  # noqa: E402

TARGET = os.path.join(ROOT, "content", "interface")
PIXELS_PER_UNIT = 100
FLAT = (PI / 2, 0, 0)


def heart_outline(size, n=48):
    return [(16 * math.sin(t) ** 3 * size, (13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t)) * size) for t in (2 * PI * i / n for i in range(n))]


def heart_setting():
    edge = [(x, 0, z + 0.03) for x, z in heart_outline(0.0265)]
    for a, b in zip(edge, edge[1:] + edge[:1]):
        tube("gold", a, b, 0.045, 0.045, 8)
    for x, z in ((0, -0.5), (0.43, 0.14), (-0.43, 0.14)):
        lathe("gold", [(0.075, 0), (0.0005, 0.1)], (x, -0.03, z), FLAT, n=4)


def ruby():
    def gem(u, v):
        t, r = 2 * PI * u, v
        x, z = 16 * math.sin(t) ** 3, 13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t)
        return x * r * 0.0255, -0.2 * (1 - max(0, r - 0.45) / 0.55), z * r * 0.0255 + 0.03

    heart_setting()
    sheet("ruby", gem, 14, 4, 0.004)
    ball("ice_pale", (-0.17, -0.21, 0.19), (0.075, 0.02, 0.04), (0, 0.6, 0), 8)


def ruby_lost():
    heart_setting()
    plate("slab", [(x, z) for x, z in heart_outline(0.025)], 0.05, (0, 0.02, 0.03), bevel=0)
    crack = [(0.03, 0.26), (-0.08, 0.12), (0.05, 0.0), (-0.05, -0.14), (0.02, -0.33)]
    for a, b in zip(crack, crack[1:]):
        tube("wine", (a[0], -0.02, a[1]), (b[0], -0.02, b[1]), 0.02, 0.014, 6)
    tube("wine", (0.05, -0.02, 0.0), (0.22, -0.02, 0.1), 0.016, 0.004, 6)
    tube("wine", (-0.05, -0.02, -0.14), (-0.19, -0.02, -0.05), 0.014, 0.004, 6)


def seal(ray, disc, metal):
    ring(metal, (0, 0, 0), 1.08, 0.085, FLAT, n=64, sides=10)
    ring("gold", (0, -0.03, 0), 0.97, 0.022, FLAT, n=64, sides=8)
    lathe("void_stone", [(0.99, 0), (0.99, 0.03), (0.0005, 0.03)], (0, 0.08, 0), FLAT, n=64)
    for i in range(16):
        a = 2 * PI * i / 16
        long = 0.86 if i % 2 == 0 else 0.7
        wide = 0.085 if i % 2 == 0 else 0.06
        c, s = math.cos(a), math.sin(a)
        plate(ray, [(0.42 * c - wide * s, 0.42 * s + wide * c), (long * c, long * s), (0.42 * c + wide * s, 0.42 * s - wide * c)], 0.05, (0, 0, 0), bevel=0)
    lathe(disc, [(0.36, 0), (0.33, 0.08), (0.2, 0.13), (0.0005, 0.15)], (0, 0, 0), FLAT, n=32)
    ring("gold", (0, -0.03, 0), 0.38, 0.03, FLAT, n=40, sides=8)
    for i in range(8):
        a = 2 * PI * i / 8 + PI / 8
        ball("gold", (1.08 * math.cos(a), -0.08, 1.08 * math.sin(a)), 0.04, n=8)


def picture(name, make, wide, tall, halo=None, sharpness=1):
    """Sharper pictures are shown smaller than they are, so they stay crisp on dense screens."""
    start()
    make()
    whole()
    dress()
    for material in bpy.data.materials:
        if material.name == "glow":
            surface = next(n for n in material.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
            surface.inputs["Emission Strength"].default_value = 1.1
    light_up()
    scene = bpy.context.scene
    camera = bpy.data.cameras.new("c")
    camera.type, camera.ortho_scale = "ORTHO", max(wide, tall) / PIXELS_PER_UNIT
    wide, tall = wide * sharpness, tall * sharpness
    eye = bpy.data.objects.new("c", camera)
    scene.collection.objects.link(eye)
    eye.location, eye.rotation_euler = (0, -6, 0), FLAT
    scene.camera = eye
    scene.render.engine, scene.cycles.device, scene.cycles.samples = "CYCLES", "CPU", 48
    scene.cycles.use_denoising, scene.cycles.max_bounces = True, 3
    scene.view_settings.view_transform = "Standard"
    scene.render.film_transparent = True
    scene.render.resolution_x, scene.render.resolution_y = wide, tall
    scene.render.image_settings.color_mode = "RGBA"
    scene.render.filepath = target = os.path.join(TARGET, name + ".png")
    bpy.ops.render.render(write_still=True)
    if halo:
        image = bpy.data.images.load(target)
        pixels = numpy.empty(wide * tall * 4, dtype=numpy.float32)
        image.pixels.foreach_get(pixels)
        pixels = pixels.reshape(tall, wide, 4)
        solid = pixels[..., 3:4]
        glow = blurred(pixels[..., 3], 5 * sharpness)[..., None] * 0.6 * (1 - solid)
        alpha = solid + glow
        colour = (pixels[..., :3] * solid + numpy.array(halo, dtype=numpy.float32) * glow) / numpy.maximum(alpha, 1e-4)
        image.pixels.foreach_set(numpy.concatenate([colour, alpha], axis=2).astype(numpy.float32).ravel())
        image.filepath_raw, image.file_format = target, "PNG"
        image.save()
    print(f"ICON {name}")


PALETTE["void_stone"] = ("matte", (0.006, 0.0055, 0.009))
PALETTE["iron"] = ("metal", (0.115, 0.108, 0.115))
os.makedirs(TARGET, exist_ok=True)
SHADOW = (0.0, 0.0, 0.01)
picture("ruby", ruby, 112, 112, SHADOW, 2)
picture("ruby_lost", ruby_lost, 112, 112, SHADOW, 2)
picture("sun_seal", lambda: seal("iron", "iron", "iron"), 256, 256, SHADOW, 2)
picture("sun_seal_lit", lambda: seal("sunlight", "sunlight", "gold"), 256, 256, SHADOW, 2)
