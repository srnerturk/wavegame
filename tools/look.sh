#!/bin/bash
# Takes pictures of the real game in a window and measures how long a frame takes.
#   tools/look.sh          the game as it is now, into .godot/look/now
#   tools/look.sh COMMIT   that older version too, into .godot/look/before
source "$(dirname "$0")/env.sh"
PROJECT=$PWD

take() { # project folder, name
	local folder="$PROJECT/.godot/look/$2"
	mkdir -p "$folder"
	(cd "$1" && timeout 120 "$GODOT" --headless --path . --import >/dev/null 2>&1)
	echo "== $2"
	LOOK_FOLDER="$folder" timeout 180 "$GODOT" --path "$1" \
		-s "$PROJECT/tools/look.gd" 2>&1 | tee "$folder/log.txt" | grep -aE "^LOOK|SCRIPT ERROR|SHADER ERROR"
}

if [ -n "$1" ]; then
	COPY=$(mktemp -d)
	git archive "$1" | tar -x -C "$COPY"
	cp -R .godot "$COPY/.godot"
	take "$COPY" before
	rm -rf "$COPY"
fi
take "$PROJECT" now
