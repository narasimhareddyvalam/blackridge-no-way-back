#!/usr/bin/env bash
# The clean-clone check after the naming pass (docs/ROADMAP.md §4, "Reproduction: a clean clone of
# a10 imports and passes every check"): game/, tools/ and scripts/ exported from HEAD with git
# archive (tracked files only: no Godot cache, nothing untracked), imported by Godot from nothing,
# then every suite run from that copy in three workers, as run_suites.sh does (tests.txt beside
# this script). The name check needs Git, so it reads the repository itself; the art check reads
# the copy. Nothing is removed; the run stops if <scratch>/clean is already there.
# Usage, from the repository root: bash logs/a10/naming/clean/run_clean.sh <scratch>
set -u
repo="$PWD"
out="$repo/logs/a10/naming/clean"
scratch="$1"
clean="$scratch/clean"
if [ -e "$clean" ]; then
	echo "$clean is already there; give a new scratch folder" >&2
	exit 1
fi
mkdir -p "$clean"
git -C "$repo" archive HEAD game scripts tools | tar -x -C "$clean"
date -u "+export %Y-%m-%dT%H:%M:%SZ, revision $(git -C "$repo" rev-parse --short HEAD)" > "$out/IMPORT.txt"
(cd "$clean" && HOME="$clean/.scratch-home" "${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}" \
	--headless --path game --import > "$out/import.log" 2>&1)
echo "import exit $?" >> "$out/IMPORT.txt"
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
	cp -cR "$clean/game" "$clean/tools" "$clean/scripts" "$scratch/suite_w$w/"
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
(cd "$clean" && python3 -I tools/tests/check_first_drive_art.py) > "$out/check_first_drive_art.log" 2>&1
echo "check_first_drive_art.py exit $? $(grep -E "RESULT" "$out/check_first_drive_art.log" | tail -1)" \
	>> "$summary"
python3 -I tools/tests/check_names.py > "$out/check_names.log" 2>&1
echo "check_names.py exit $? $(grep -E "RESULT" "$out/check_names.log" | tail -1)" >> "$summary"
echo DONE >> "$summary"
