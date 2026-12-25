#!/bin/bash
# Sums up what the game wrote down about real runs on this computer.
#   tools/diary.sh             the diary of this computer
#   tools/diary.sh FILE...     diaries that others have sent
# The game itself writes diary.jsonl next to its progress, one line for every run. Trials and bots write nothing.
HERE="$HOME/Library/Application Support/Godot/app_userdata/Işık Kılıcı/diary.jsonl"
[ $# -gt 0 ] || set -- "$HERE"
exec python3 -I "$(dirname "$0")/diary.py" "$@"
