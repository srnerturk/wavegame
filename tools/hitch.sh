#!/bin/bash
# Measures in a window how much the first use of an effect halts the game, without and with the
# rehearsal before the first fight. Takes about a minute.
source "$(dirname "$0")/env.sh"
"$GODOT" --headless --path . --import >/dev/null 2>&1
for rehearse in 0 1; do
	[ $rehearse = 1 ] && echo "== with the rehearsal" || echo "== without"
	REHEARSE=$rehearse timeout 120 "$GODOT" --path . -s tools/hitch.gd 2>&1 | grep -aE "^HITCH|SCRIPT ERROR"
done
