#!/bin/sh
# Rebuilds the models in content/models and the pictures in content/icons. Give script paths to rebuild only those.
set -e
cd "$(dirname "$0")"
BLENDER="${BLENDER:-/Applications/Blender.app/Contents/MacOS/Blender}"
[ $# -gt 0 ] || set -- characters/*.py dungeon/*.py effects/*.py items/*.py
for script in "$@"; do
	"$BLENDER" --background --factory-startup --python-exit-code 1 --python "$script" 2>&1 |
		grep -E "^MODEL|^ICON|Error|^  File \"|^    [a-z]" || { echo "failed: $script"; exit 1; }
done
