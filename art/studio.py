"""Light and soft edges for everything drawn as a flat picture."""
import bpy
import numpy


def light_up():
    scene = bpy.context.scene
    world = scene.world = bpy.data.worlds.new("w")
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs[0].default_value = (0.42, 0.5, 0.85, 1)
    world.node_tree.nodes["Background"].inputs[1].default_value = 0.75
    for power, colour, turn in ((3.6, (1, 0.93, 0.82), (0.75, -0.35, 0)), (2.2, (0.5, 0.65, 1), (0.9, 0, 2.4)), (1.2, (0.6, 0.45, 1), (1.3, 0, -1.6))):
        light = bpy.data.lights.new("l", "SUN")
        light.energy, light.color = power, colour
        lamp = bpy.data.objects.new("l", light)
        scene.collection.objects.link(lamp)
        lamp.rotation_euler = turn


def blurred(layer, reach):
    for _ in range(3):
        for axis in (0, 1):
            wide = numpy.pad(layer, [(reach + 1, reach) if i == axis else (0, 0) for i in (0, 1)])
            total = numpy.cumsum(wide, axis=axis)
            n = layer.shape[axis]
            high = numpy.take(total, range(2 * reach + 1, 2 * reach + 1 + n), axis=axis)
            layer = (high - numpy.take(total, range(0, n), axis=axis)) / (2 * reach + 1)
    return layer
