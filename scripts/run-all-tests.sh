#!/usr/bin/env bash
# Every documented check (README.md, Tests), run from the repository root:
#   1. every game suite in scripts/tests.txt (one "<test>.gd:<fps>" a line) through
#      scripts/run-test.sh: Godot headless at that many fixed frames a second (60, the
#      frame-counted mode every suite uses; the night-dimming test also at 30 and 144);
#   2. the tools checks: tools/tests/check_first_drive_art.py, check_names.py,
#      check_sound_loops.py and check_assets.py;
#   3. Assignment 9's exercise checks: each teach/solution/tests/check_*.gd must pass, and each
#      teach/starter/tests/check_*.gd must fail on an assertion, never on a script error.
# Logs go under $LOG_DIR (default logs/all); SUMMARY.txt there lists every result. The script
# exits 0 only if every check came out as it should.
# Usage:  scripts/run-all-tests.sh              one suite at a time
#         scripts/run-all-tests.sh --workers 3  three at once, each in its own APFS clone of
#                                               game/, tools/ and scripts/ under $SCRATCH
#                                               (default ../blackridge-test-clones; macOS; the
#                                               run stops if a clone folder is already there)
set -u
repo="$PWD"
out="$repo/${LOG_DIR:-logs/all}"
workers=1
if [ "${1:-}" = "--workers" ]; then
	workers="${2:-3}"
fi
scratch="${SCRATCH:-$repo/../blackridge-test-clones}"
mkdir -p "$out"
tests=()
while IFS= read -r line; do
	[ -n "$line" ] && tests+=("$line")
done < "$repo/scripts/tests.txt"
date -u "+start %Y-%m-%dT%H:%M:%SZ, revision $(git -C "$repo" rev-parse --short HEAD 2>/dev/null)" \
	> "$out/RUN.txt"
run_worker() {
	local w=$1 dir=$2 i=0
	for entry in "${tests[@]}"; do
		if [ $((i % workers)) -eq "$w" ]; then
			local name="${entry%%:*}" fps="${entry##*:}"
			(cd "$dir" && LOG_DIR="$out" scripts/run-test.sh "$name" "$fps" 1200 \
				> "$out/${name%.gd}_${fps}.out" 2>&1)
			echo "$name:$fps:$?" >> "$out/status_w$w.txt"
		fi
		i=$((i + 1))
	done
}
if [ "$workers" -gt 1 ]; then
	for ((w = 0; w < workers; w++)); do
		if [ -e "$scratch/suite_w$w" ]; then
			echo "$scratch/suite_w$w is already there; give another SCRATCH" >&2
			exit 1
		fi
		mkdir -p "$scratch/suite_w$w"
		cp -cR "$repo/game" "$repo/tools" "$repo/scripts" "$scratch/suite_w$w/"
	done
	for ((w = 0; w < workers; w++)); do
		run_worker "$w" "$scratch/suite_w$w" &
	done
	wait
else
	run_worker 0 "$repo"
fi
summary="$out/SUMMARY.txt"
: > "$summary"
failed=0
for entry in "${tests[@]}"; do
	name="${entry%%:*}"; fps="${entry##*:}"
	log="$out/${name%.gd}_${fps}fps.log"
	status=$(grep -h "^$name:$fps:" "$out"/status_w*.txt | head -1 | cut -d: -f3)
	result=$(grep -E "RESULT" "$log" 2>/dev/null | tail -1)
	bad=$(grep -cE "SCRIPT ERROR|SHADER ERROR|Failed loading resource" "$log" 2>/dev/null)
	[ "$status" = "0" ] || failed=$((failed + 1))
	printf "%-34s %-4s exit %s   %s | bad lines %s\n" "$name" "$fps" "$status" "$result" \
		"$bad" >> "$summary"
done
for check in check_first_drive_art.py check_names.py check_sound_loops.py check_assets.py; do
	python3 -I "tools/tests/$check" > "$out/${check%.py}.log" 2>&1
	status=$?
	[ "$status" = "0" ] || failed=$((failed + 1))
	echo "$check exit $status $(grep -E "RESULT" "$out/${check%.py}.log" | tail -1)" >> "$summary"
done
for check in check_tree check_meter check_walk check_priority; do
	GODOT_PROJECT=teach/solution LOG_DIR="$out/teach" scripts/run-test.sh "$check.gd" 60 \
		> /dev/null 2>&1
	solved=$?
	GODOT_PROJECT=teach/starter LOG_DIR="$out/teach" scripts/run-test.sh "$check.gd" 60 \
		> /dev/null 2>&1
	unsolved=$?
	log="$out/teach/starter_${check}_60fps.log"
	broken=$(grep -cE "SCRIPT ERROR|SHADER ERROR|Failed loading resource" "$log" 2>/dev/null)
	asserted=$(grep -c "^FAIL" "$log" 2>/dev/null)
	as_it_should="yes"
	if [ "$solved" != "0" ] || [ "$unsolved" = "0" ] || [ "$broken" != "0" ] \
		|| [ "$asserted" = "0" ]; then
		as_it_should="no"
		failed=$((failed + 1))
	fi
	echo "teach $check: solution exit $solved, starter exit $unsolved with $asserted failed" \
		"assertions and $broken script errors; as it should: $as_it_should" >> "$summary"
done
date -u "+end %Y-%m-%dT%H:%M:%SZ" >> "$out/RUN.txt"
echo "ALL CHECKS: $failed not as they should be" >> "$summary"
cat "$summary"
[ "$failed" = "0" ]
