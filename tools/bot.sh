#!/bin/bash
# Bots play whole runs, headless and faster than real time. They are healed, so every run ends.
#   tools/bot.sh MODE:SEED:SWORD[:LEVEL] ...   e.g. tools/bot.sh normal:1:0 hard:2:1 boss:3:2:5
# MODE normal | hard (takes the hard door) | boss (straight to the boss with random items)
#      | ramparts (the second chapter) | commander (straight to its boss)
#      | library (the third chapter) | sage (straight to its boss) | palace (the fourth) | king (straight to its boss)
#      | crypt (the prologue, always with dawn; it strays between lessons,
#        and an odd seed slays everybody before it does what a lesson asks for)
# SWORD 0 dawn, 1 spear, 2 hammer, 3 daggers, 4 whip. An even seed takes the ice wave, an odd one the flame wave.
# In front of the command: CRITICAL=never for runs without critical blows, BUYS=nothing for empty-handed ones,
# PUSH=1 for bots that strike towards broken edges, BOONS=none for runs without boons,
# BOONS=finisher_ice,throw_ice for runs with these from the start and no others, SPELL=never for runs without spells,
# CANDLES=all for a knight with every lasting strength; without it he has none.
source "$(dirname "$0")/env.sh"
[ $# -gt 0 ] || { sed -n 2,14p "$0"; exit 1; }
for run in "$@"; do
	IFS=: read -r mode seed sword level <<<"$run"
	MODE=$mode SEED=$seed SWORD=$sword LEVEL=${level:-1} timeout 100 "$GODOT" --headless --fixed-fps 60 --path . \
		--log-file "$LOGS/bot_$run.log" -s tools/bot.gd 2>&1 | head -c 2000000 >"$LOGS/bot_$run.out" &
done
wait
for run in "$@"; do
	echo "== $run"
	grep -aE "^BOT|SCRIPT ERROR|SHADER ERROR" "$LOGS/bot_$run.out" | cut -c1-220 | head -30
done
