#!/usr/bin/env bash
# The ElevenLabs sounds (the author set the key, 2026-12-18); the run that followed the naming pass
# professional): every suite through scripts/run-test.sh
# (docs/superpowers/specs/2026-12-15-story-camera-cinematics-design.md). Same method as logs/animation/baseline/run_suites.sh (Assignment 7): three workers, each an
# APFS clone of game/, tools/ and scripts/ in its own folder, so each has its own .scratch-home;
# run-test.sh still checks the player's real save folder after every test. The tests are listed in
# tests.txt beside this script (name:fps, one per line): every game/tests/test_*.gd and the two
# tools/tests suites at 60 fps, and the night dimming test also at 30 and 144 fps, as in Assignment 7.
# Each worker's clone goes into a new folder under <scratch> (the run stops if one is already
# there; nothing is removed).
# Usage, from the repository root: bash logs/a10/sounds/suites/run_suites.sh <scratch>
set -u
repo="$PWD"
out="$repo/logs/a10/sounds/suites"
scratch="$1"
tests=()
while IFS= read -r line; do
	[ -n "$line" ] && tests+=("$line")
done < "$out/tests.txt"
for w in 0 1 2; do
	if [ -e "$scratch/suite_w$w" ]; then
		echo "$scratch/suite_w$w is already there; give a new scratch folder" >&2
		exit 1
	fi
	mkdir -p "$scratch/suite_w$w"
	cp -cR "$repo/game" "$repo/tools" "$repo/scripts" "$scratch/suite_w$w/"
done
run_worker() {
	local w=$1
	local i=0
	for entry in "${tests[@]}"; do
		if [ $((i % 3)) -eq "$w" ]; then
			local name="${entry%%:*}" fps="${entry##*:}"
			(cd "$scratch/suite_w$w" && LOG_DIR="$out" scripts/run-test.sh "$name" "$fps" 1200 \
				> "$out/${name%.gd}_${fps}.out" 2>&1)
			echo "$name:$fps:$?" >> "$out/status_w$w.txt"
		fi
		i=$((i + 1))
	done
}
date -u "+start %Y-%m-%dT%H:%M:%SZ, revision $(git -C "$repo" rev-parse --short HEAD)" > "$out/RUN.txt"
run_worker 0 & run_worker 1 & run_worker 2 &
wait
date -u "+end %Y-%m-%dT%H:%M:%SZ" >> "$out/RUN.txt"
summary="$out/SUMMARY.txt"
: > "$summary"
for entry in "${tests[@]}"; do
	name="${entry%%:*}"; fps="${entry##*:}"
	log="$out/${name%.gd}_${fps}fps.log"
	status=$(grep -h "^$name:$fps:" "$out"/status_w*.txt | head -1 | cut -d: -f3)
	result=$(grep -E "RESULT" "$log" 2>/dev/null | tail -1)
	bad=$(grep -cE "SCRIPT ERROR|SHADER ERROR" "$log" 2>/dev/null)
	errors=$(grep -c "^ERROR:" "$log" 2>/dev/null)
	printf "%-34s %-4s exit %s   %s | bad lines %s, ERROR: lines %s\n" "$name" "$fps" \
		"$status" "$result" "$bad" "$errors" >> "$summary"
done
python3 -I tools/tests/check_first_drive_art.py > "$out/check_first_drive_art.log" 2>&1
echo "check_first_drive_art.py exit $? $(grep -E "RESULT" "$out/check_first_drive_art.log" | tail -1)" \
	>> "$summary"
python3 -I tools/tests/check_names.py > "$out/check_names.log" 2>&1
echo "check_names.py exit $? $(grep -E "RESULT" "$out/check_names.log" | tail -1)" >> "$summary"
echo DONE >> "$summary"
