"""Turns the drawn pictures of the story into the ones the game shows.

  blender -b --factory-startup -P art/story/prepare.py

Reads art/story/raw/*.png and writes content/story/*.jpg, a little larger than a full HD screen,
because the camera moves closer to them.
"""
import pathlib

import bpy

HERE = pathlib.Path(__file__).parent
STORY = HERE.parent.parent / "content" / "story"
WIDTH = 2304
# The picture of the main menu stands still for long, so it keeps all that was drawn.
WHOLE = {"raised_light"}

settings = bpy.context.scene.render.image_settings
settings.file_format = "JPEG"
settings.quality = 93
bpy.context.scene.view_settings.view_transform = "Standard"
for raw in sorted((HERE / "raw").glob("*.png")):
    picture = bpy.data.images.load(str(raw))
    width, height = picture.size
    if width > WIDTH and raw.stem not in WHOLE:
        picture.scale(WIDTH, round(height * WIDTH / width))
    picture.save_render(str(STORY / f"{raw.stem}.jpg"))
    print("PICTURE", raw.stem, *picture.size)
