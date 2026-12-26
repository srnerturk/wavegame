#!/bin/bash
# Brings the new sounds of the final polish into the game: downloads all takes, lets art/sounds/choose.py pick and
# prepare the best ones by measurement, imports them and puts their entries in place. Until then, and for every
# sound that does not arrive, the game plays the one it has. It may be run again at any time.
#   tools/fetch_sounds.sh
source "$(dirname "$0")/env.sh"
BLENDER="${BLENDER:-/Applications/Blender.app/Contents/MacOS/Blender}"
HOST=https://v3b.fal.media/files/b
RAW=art/sounds/raw
PART="$LOGS/part.mp3"

# File, size in bytes, address.
takes() {
	cat <<'END'
swing_antique_pistol_a1.mp3 25747 0ab7e31c/LSNwa2xK2hApX10ZmrhrB
swing_antique_pistol_a2.mp3 25747 0ab7e321/fg3_E6oWcrO_lFFhLAz-R
swing_antique_pistol_a3.mp3 25747 0ab7e321/DeeU_-1BFyMqs3m1vqHPe
pistol_heavy_a1.mp3 30136 0ab7e31c/QWqvWGZa-EoxwuICAlSe0
pistol_heavy_a2.mp3 30136 0ab7e321/85hqFgiseZFgnasyPpkno
pistol_heavy_a3.mp3 30136 0ab7e321/o0WkrAM-brUN5ydsfXp-X
pistol_reload_a1.mp3 34524 0ab7e31c/qOnz3hQ1di4aNb793n-Y1
pistol_reload_a2.mp3 34524 0ab7e321/vjub0xWuLp1ZVVM-OkBnJ
pistol_reload_a3.mp3 34524 0ab7e321/3PuRx3U5T2EwCRWuBB_mz
pistol_loaded_a1.mp3 15716 0ab7e31c/2Bxd6LsHJX8SAmdKCKmcq
pistol_loaded_a2.mp3 15716 0ab7e321/jD2IGhoxeb1KPTNDqBIWD
pistol_loaded_a3.mp3 15716 0ab7e321/-Bq8e-Jo1BQXbY1MEQflv
pistol_fan_a1.mp3 25747 0ab7e31c/ry4a_mTAmxxIK9N56HpMA
pistol_fan_a2.mp3 25747 0ab7e321/18FFuV543zaF5cHR5KwbG
pistol_fan_a3.mp3 25747 0ab7e321/Q0gKzE6j-fl9ruOUYsZgl
special_meridian_a1.mp3 49571 0ab7e31c/d1ce331sBU4jucCMkssHD
special_meridian_a2.mp3 49571 0ab7e321/5Uy3QZdiPTF7YhUPEI3cV
special_meridian_a3.mp3 49571 0ab7e321/aRnVtiTPN4-069XGyyWVy
touch_fire_a1.mp3 15716 0ab7e31c/e5rZiVLpavvRasafouQBZ
touch_fire_a2.mp3 15716 0ab7e321/z9LfN6KhRf4iYkG8kn8yI
touch_fire_a3.mp3 15716 0ab7e321/3weDVXdu3knzciAUnqThQ
touch_ice_a1.mp3 15716 0ab7e31c/UFuMDzjtTb3XCODpBziiG
touch_ice_a2.mp3 15716 0ab7e321/_opFmqRhdWhz_qT6He7UW
touch_ice_a3.mp3 15716 0ab7e321/GuAjIh9iTHFfqlMCh2Iay
touch_spark_a1.mp3 15716 0ab7e31c/hX0Ldrcy09zu7n6g5768v
touch_spark_a2.mp3 15716 0ab7e321/SQGSkJe7h-P0B7QfxJdK8
touch_spark_a3.mp3 15716 0ab7e321/7iNwBSPhYs09Cgjr2iJOP
boon_received_a1.mp3 40167 0ab7e31c/FcPg6Xaj_wJTjTUpMivCC
boon_received_a2.mp3 40167 0ab7e321/3JHilCtg1iNcXt_HTdhIt
boon_received_a3.mp3 40167 0ab7e321/eiWCMrHlftUQoqoG4rULG
candle_lit_a1.mp3 34524 0ab7e31c/XOZoWq4vmC2ZHM3HseGDR
candle_lit_a2.mp3 34524 0ab7e321/R7KzWLcQX7RdHYtURCloY
candle_lit_a3.mp3 34524 0ab7e321/fEiCJZFXkGat4BOn15caA
knight_returns_a1.mp3 54586 0ab7e31c/3PIaneis8aG5xbSlf4N0c
knight_returns_a2.mp3 54586 0ab7e321/RarVMtJ_Hbh5nyfPkhJBR
knight_returns_a3.mp3 54586 0ab7e321/WoL1USVY2vTl-yFiCoz7K
goal_unlocked_a1.mp3 40167 0ab7e31c/Kz8QJ41AoMmbMmprvSOgH
goal_unlocked_a2.mp3 40167 0ab7e321/ihsUGDiHAvmuJ8Rr5coay
goal_unlocked_a3.mp3 40167 0ab7e321/Cqjsrvz9yJH2aYrjsF8B2
END
}

size_of() { [ -f "$1" ] && wc -c <"$1" | tr -d ' '; }

mkdir -p "$RAW"
wanted=0
arrived=0
while read -r name size address; do
	wanted=$((wanted + 1))
	if [ "$(size_of "$RAW/$name")" != "$size" ]; then
		: >"$PART"
		curl --fail --silent --show-error --location --retry 2 --max-time 60 \
			--output "$PART" "$HOST/${address}_sound_effect.mp3" </dev/null
		if [ "$(size_of "$PART")" != "$size" ]; then
			echo "missing  $name"
			continue
		fi
		cp "$PART" "$RAW/$name"
	fi
	arrived=$((arrived + 1))
done < <(takes)
echo "$arrived of $wanted recordings are here"
[ "$arrived" -gt 0 ] || { echo "Nothing changed: the game keeps its old sounds."; exit 1; }

ready=$(mktemp -d "$LOGS/entries.XXXXXX") || exit 1
if ! "$BLENDER" --background --factory-startup --python-exit-code 1 --python art/sounds/choose.py -- "$ready" \
	>"$LOGS/choose.out" 2>&1; then
	tail -5 "$LOGS/choose.out"
	echo "The recordings could not be prepared: the game keeps its old sounds. Log: $LOGS/choose.out"
	exit 1
fi
grep -E "^TAKE|^NONE|^UNREADABLE" "$LOGS/choose.out"

# An entry goes into the game only when Godot knows every recording it names.
tools/test.sh import
placed=0
kept=$(grep -c "^NONE" "$LOGS/choose.out")
for entry in "$ready"/*.tres; do
	[ -e "$entry" ] || continue
	is_known=1
	for recording in $(grep -o 'content/sounds/[^"]*\.wav' "$entry"); do
		imported=$(sed -n 's/^path="res:\/\/\(.*\)"$/\1/p' "$recording.import" 2>/dev/null)
		[ -n "$imported" ] && [ -s "$imported" ] || is_known=0
	done
	if [ $is_known = 1 ]; then
		cp "$entry" content/sounds/entries/
		placed=$((placed + 1))
	else
		echo "not imported  $(basename "$entry" .tres)"
		kept=$((kept + 1))
	fi
done
echo "$placed sounds are new, $kept keep the old recording"

tools/test.sh soundboard run_sounds strike_sounds || { echo "The sounds are in place, but a test fails."; exit 1; }
if [ "$arrived" = "$wanted" ] && [ "$kept" = 0 ]; then
	echo "Everything arrived. Start the game and listen."
else
	echo "Not everything arrived. Run this again; what is missing keeps its old sound."
	exit 1
fi
