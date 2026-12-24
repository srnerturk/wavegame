# Shared by the scripts beside it.
cd "$(dirname "$0")/.."
GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
LOGS="${TMPDIR:-/tmp}/wavegame"
mkdir -p "$LOGS"
if ! command -v timeout >/dev/null; then
	timeout() { shift; "$@"; }
fi
