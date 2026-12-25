#!/bin/bash
# Bots that play like people: they see warnings, react late, miss, buy, choose and die. Nobody heals them.
#   tools/career.sh career PLAYER:SEED[:RUNS] ...     run after run with one save; what opened when. RUNS is 40.
#   tools/career.sh matrix [players=average] [chapters=1-4] [levels=1,3,5] [swords=dawn,hammer] [seeds=1-4]
#   tools/career.sh grid [the same options]           is every chapter and every level harder than the one before?
#                                                     5 levels, dawn and seeds=1-24 unless told otherwise
#   tools/career.sh stuck [the same options]          how many runs in a row until a level is passed? At most 12
#   tools/career.sh run PLAYER:CHAPTER:LEVEL:SWORD:SEED ...   single runs, room by room
#   tools/career.sh report FILE [grid]                the tables of earlier runs again
#   tools/career.sh test                              tests how the bots choose
# PLAYER is beginner, average or expert. SWORD is dawn, spear, hammer, daggers, whip, antique_pistol.
# In matrix and grid everything is open to everybody and no lasting candle burns: gear=same, to compare places.
# With gear=earned one has the items, boons and candles of somebody who comes there for the first time: only that
# can be held against the bands of the plan. run and stuck always play with the latter.
# Everything runs in a copy of the project, so that others may change it meanwhile.
# In front of the command: AT_ONCE=4 processes (at most 8), COMMIT=HEAD plays that commit instead of the
# working folder, KEEP=1 plays the copy of the last time again, with the bots of that time.
# PLACE=NAME keeps copy and results in a folder of its own. Two callers at once need two, or they spoil each other.
source "$(dirname "$0")/env.sh"
[ $# -gt 0 ] || { sed -n 2,18p "$0"; exit 1; }
LOGS="$LOGS${PLACE:+/$PLACE}"
mkdir -p "$LOGS"
COPY="$LOGS/player_copy"

make_copy() {
	# Not even a newer bot goes into it: it may ask for things that the older game does not have.
	[ -n "$KEEP" ] && [ -d "$COPY" ] && return
	rm -rf "$COPY"
	mkdir -p "$COPY"
	if [ -n "$COMMIT" ]; then
		git archive "$COMMIT" | tar -x -C "$COPY"
		cp tools/player_* tools/test_player_* "$COPY/tools/"
	else
		for part in *; do
			case $part in mcp-* | Pasted* | docs) ;; *) cp -Rc "$part" "$COPY/" ;; esac
		done
	fi
	cp -Rc .godot "$COPY/.godot"
	# Threads that finish now sooner, now later would make every run of a seed another one.
	printf '[navigation]\nworld/map_use_async_iterations=false\nworld/region_use_async_iterations=false\n[threading]\nworker_pool/max_threads=1\n' \
		>"$COPY/override.cfg"
	timeout 300 "$GODOT" --headless --path "$COPY" --log-file "$LOGS/player_import.log" --import >"$LOGS/player_import.out" 2>&1
	if grep -aE "SCRIPT ERROR|Parse Error" "$LOGS/player_import.out" | sort -u | head -5 | grep .; then
		echo "The project does not compile right now. Try again, or play a commit: COMMIT=HEAD $0 ..."
		exit 1
	fi
}

SUMS="$COPY/tools/player_runs.py"
case $1 in
report) SUMS="$(pwd)/tools/player_runs.py" ;;
test)
	make_copy
	timeout 120 "$GODOT" --headless --path "$COPY" --log-file "$LOGS/player_test.log" -s addons/gut/gut_cmdln.gd \
		-gconfig= -gexit -gtest=res://tools/test_player_choices.gd 2>&1 |
		grep -aE "Failed\]|SCRIPT ERROR|Parse Error|Passing Tests|Failing Tests|^Tests"
	exit ;;
*) make_copy ;;
esac
GODOT="$GODOT" LOGS="$LOGS" COPY="$COPY" exec python3 -I "$SUMS" "$@"
