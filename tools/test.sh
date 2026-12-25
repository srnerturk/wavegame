#!/bin/bash
# Runs tests headless and prints only what matters. Full logs: $TMPDIR/wavegame/*.out
#   tools/test.sh shop screens   test files by name, without "test_"
#   tools/test.sh unit           every unit test (seconds)
#   tools/test.sh all            everything, for the end of a task
#   tools/test.sh import         after adding a class_name, scene, text or picture
source "$(dirname "$0")/env.sh"
AT_ONCE="${AT_ONCE:-8}"

import() {
	timeout 120 "$GODOT" --headless --path . --log-file "$LOGS/import.log" --import 2>&1 |
		grep -E "SCRIPT ERROR|Parse Error|SHADER ERROR" | sort -u
}

run() { # name, GUT arguments
	local name=$1
	shift
	timeout 120 "$GODOT" --headless --path . --log-file "$LOGS/$name.log" \
		-s addons/gut/gut_cmdln.gd -gconfig= -gexit "$@" >"$LOGS/$name.out" 2>&1
}

report() {
	local name=$1 passed
	passed=$(grep -aE "^Passing Tests" "$LOGS/$name.out" | awk '{print $3}')
	if [ -n "$passed" ] && ! grep -aqE "^Failing Tests|SCRIPT ERROR|SHADER ERROR" "$LOGS/$name.out"; then
		echo "ok    $name ($passed)"
		return 0
	fi
	echo "FAIL  $name"
	grep -aE -A2 "Failed\]|SCRIPT ERROR|SHADER ERROR" "$LOGS/$name.out" | cut -c1-200 | awk '!seen[$0]++' | head -20
	return 1
}

[ $# -gt 0 ] || { sed -n 2,6p "$0"; exit 1; }
import
[ "$1" = import ] && exit
names=()
for wanted in "$@"; do
	case $wanted in
	unit) names+=(unit) ;;
	all) names+=(unit $(ls tests/integration/test_*.gd | sed 's/.*test_//;s/\.gd$//')) ;;
	*) names+=("$wanted") ;;
	esac
done
for name in "${names[@]}"; do
	while [ "$(jobs -rp | wc -l)" -ge $AT_ONCE ]; do sleep 0.2; done
	if [ "$name" = unit ]; then
		run unit -gdir=res://tests/unit &
	else
		file=$(ls tests/unit/test_"$name".gd tests/integration/test_"$name".gd 2>/dev/null | head -1)
		run "$name" -gtest="res://$file" &
	fi
done
wait
failed=0
for name in "${names[@]}"; do report "$name" || failed=1; done
exit $failed
