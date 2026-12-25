#!/bin/bash
# Opens the game for trying out chapters and bosses; the keys are explained in demo.gd.
source "$(dirname "$0")/env.sh"
"$GODOT" --headless --path . --import >/dev/null 2>&1
"$GODOT" --path . res://tools/demo.tscn
