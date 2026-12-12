#!/usr/bin/env bash
# Assignment 9, final (after the film's three debug-view fixes, 849bcea): every suite through scripts/run-test.sh. tests.txt beside this
# script is the baseline's list (logs/ai/baseline/tests.txt) plus the eight test_ai_*.gd. Same
# method as the baseline: three workers, each an APFS clone of game/, tools/ and scripts/ in its own
# folder, so each has its own .scratch-home; run-test.sh still checks the real save folder.
# Usage, from the repository root: bash logs/ai/final/run_suites.sh <scratch>
set -u
repo="$PWD"
out="$repo/logs/ai/final"
scratch="$1"
tests=()
while IFS= read -r line; do
	[ -n "$line" ] && tests+=("$line")
done < "$out/tests.txt"
for w in 0 1 2; do
	rm -rf "$scratch/suite_w$w"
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
rm -f "$out"/status_w*.txt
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
echo DONE >> "$summary"
