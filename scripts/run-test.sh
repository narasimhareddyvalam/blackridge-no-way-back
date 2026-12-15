#!/usr/bin/env bash
# scripts/run-test.sh <test-file.gd> <fps|realtime> [timeout-seconds]  (LOG_DIR=<folder> keeps
# logs out of logs/). Godot runs with HOME=.scratch-home, so user:// is a scratch folder; the run
# fails if the project's real save folder changes, or if the test file does not exist, and (from
# Assignment 7) if a resource fails to load ("Failed loading resource").
# Project path from GODOT_PROJECT (Assignment 9; default: game). For the game, tests are looked for
# in game/tests/, then tools/tests/, and logs keep their earlier names; for any other project (the
# teaching projects, teach/starter and teach/solution) the test is res://tests/<test-file.gd> and
# its log is named <project>_<test>_<fps>.log, as the handout's wrapper names it.
set -o pipefail
if [ $# -lt 2 ]; then
	echo "usage: [GODOT_PROJECT=<path>] scripts/run-test.sh <test-file.gd> <fps|realtime>" \
		"[timeout-seconds]" >&2
	exit 2
fi
project="${GODOT_PROJECT:-game}"
project="${project%/}"
log_dir="${LOG_DIR:-logs}"
mkdir -p "$log_dir"
if [ "$2" = "realtime" ]; then
	fps_args=(); tag="realtime"
else
	fps_args=(--fixed-fps "$2"); tag="${2}fps"
fi
if [ "$project" = "game" ]; then
	log="$log_dir/$(basename "$1" .gd)_${tag}.log"
else
	log="$log_dir/$(basename "$project")_$(basename "$1" .gd)_${tag}.log"
fi
godot_bin="${GODOT:-$(command -v godot || echo /Applications/Godot.app/Contents/MacOS/Godot)}"
if [ ! -f "$project/project.godot" ]; then
	echo "PROJECT NOT FOUND: $project (no project.godot)" | tee "$log"
	exit 1
fi
if [ -f "$project/tests/$1" ]; then
	script="res://tests/$1"
elif [ "$project" = "game" ] && [ -f "tools/tests/$1" ]; then
	script="../tools/tests/$1"
else
	echo "TEST FILE NOT FOUND: $1 (looked in $project/tests/ and, for the game, tools/tests/)" \
		| tee "$log"
	exit 1
fi
name=$(sed -n 's/^config\/name="\(.*\)"$/\1/p' "$project/project.godot" | tr ':*?"<>|' '-------')
real_saves="$HOME/Library/Application Support/Godot/app_userdata/$name"
fingerprint() {
	if [ -d "$real_saves" ]; then
		find "$real_saves" -type f -exec stat -f '%N %z %Fm' {} + | sort | shasum -a 256
	else
		echo "absent"
	fi
}
before=$(fingerprint)
export HOME="$PWD/.scratch-home"
mkdir -p "$HOME"
timeout "${3:-120}" "$godot_bin" --headless --path "$project" --script "$script" "${fps_args[@]}" \
	2>&1 | tee "$log"
status=$?
if grep -qE "SHADER ERROR|SCRIPT ERROR|Failed loading resource" "$log"; then status=1; fi
if [ "$(fingerprint)" != "$before" ]; then
	echo "REAL SAVE FOLDER CHANGED: $real_saves" | tee -a "$log"
	status=1
fi
exit $status
