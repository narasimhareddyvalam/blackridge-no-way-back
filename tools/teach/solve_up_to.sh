#!/usr/bin/env bash
# tools/teach/solve_up_to.sh <exercise 1-4> <destination folder>
# Copies teach/starter/ to <destination> and puts the solution's files in for every exercise
# before <exercise> (CHANGE-BRIEF.md §6, the author's choice A: the exercises are done in order).
# The copy is how each check is shown to fail for its own reason: on the starter with only the
# earlier exercises solved, a check must still fail on its own assertion. Never used on
# teach/starter/ itself, which keeps every stub. Run from the repository root.
set -eu
if [ $# -ne 2 ]; then
	echo "usage: tools/teach/solve_up_to.sh <exercise 1-4> <destination>" >&2
	exit 2
fi
upto=$1
dest=$2
exercise_files() {
	case "$1" in
		1) echo "bt/selector.gd bt/sequence.gd" ;;
		2) echo "ai/suspicion_meter.gd" ;;
		3) echo "actors/walk_to_point.gd" ;;
		4) echo "actors/guard_brain.gd" ;;
	esac
}
rm -rf "$dest"
mkdir -p "$dest"
(cd teach/starter && tar cf - --exclude .godot .) | (cd "$dest" && tar xf -)
sed -i '' "s/(starter)/(starter, exercises before $upto solved)/" "$dest/project.godot"
solved=""
for exercise in $(seq 1 $((upto - 1))); do
	for file in $(exercise_files "$exercise"); do
		cp "teach/solution/$file" "$dest/$file"
		solved="$solved $file"
	done
done
echo "starter copy in $dest; solved:${solved:- nothing}"
