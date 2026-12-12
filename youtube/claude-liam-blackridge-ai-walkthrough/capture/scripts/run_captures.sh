#!/usr/bin/env bash
# Records the film's four takes with Godot 4.7.2's Movie Maker at a true 3840x2160, 30 fps, from
# isolated APFS clones of the projects (the walkthrough skill: harness changes on a copy), each
# with an override.cfg that sets the 4K window (project.godot's 1280-wide window override wins
# over --resolution) and Theora at top quality. HOME is an empty folder, so no real save is read
# or written. Each .ogv is decoded once, start to finish, to H.264 (CRF 17, never retimed), then
# deleted to keep the disk free; the input logs stay in capture/logs/.
# Usage, from the repository root: bash youtube/claude-liam-blackridge-ai-walkthrough/capture/scripts/run_captures.sh <scratch> [take ...]
set -u
REPO="$PWD"
REEL="$REPO/youtube/claude-liam-blackridge-ai-walkthrough"
TAKES="$REPO/captures/ai/takes4k"
SCRATCH="$1"; shift
GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
mkdir -p "$TAKES" "$REEL/capture/logs" "$SCRATCH/home"
OVERRIDE='[display]
window/size/window_width_override=3840
window/size/window_height_override=2160
[editor]
movie_writer/video_quality=1.0
movie_writer/ogv/keyframe_interval=64
'
clone() {  # clone <source dir> <dest>
	rm -rf "$2"
	cp -cR "$1" "$2"
	rm -rf "$2/.godot"
	printf '%s' "$OVERRIDE" > "$2/override.cfg"
	HOME="$SCRATCH/home" "$GODOT" --headless --path "$2" --import > /dev/null 2>&1
}
record() {  # record <take> <project copy> <script> [args]
	local take=$1 project=$2 script=$3; shift 3
	local ogv="$SCRATCH/$take.ogv"
	echo "== $take: $(date '+%H:%M:%S')"
	HOME="$SCRATCH/home" "$GODOT" --path "$project" --fixed-fps 30 --write-movie "$ogv" \
		--script "$script" "$@" > "$REEL/capture/logs/$take.log" 2>&1
	echo "   exit $? at $(date '+%H:%M:%S'); $(grep -c '^INPUT' "$REEL/capture/logs/$take.log") input lines; $(grep 'RESULT' "$REEL/capture/logs/$take.log")"
	ffmpeg -v error -y -i "$ogv" -an -c:v libx264 -preset medium -crf 17 -pix_fmt yuv420p \
		-r 30 "$TAKES/$take.mp4" && rm -f "$ogv"
	ffprobe -v error -select_streams v:0 -show_entries stream=width,height,nb_frames \
		-of compact "$TAKES/$take.mp4"
}
want() { [ $# -eq 0 ] || [[ " $* " == *" $1 "* ]]; }
ALL="$*"
if [ -z "$ALL" ] || [[ " $ALL " == *" m2 "* ]] || [[ " $ALL " == *" m2h "* ]] || [[ " $ALL " == *" m3 "* ]]; then
	clone "$REPO/game" "$SCRATCH/cap_game"
fi
for take in m2 m2h m3; do
	if [ -z "$ALL" ] || [[ " $ALL " == *" $take "* ]]; then
		record "ai_$take" "$SCRATCH/cap_game" "$REPO/tools/captures/film_ai_guards.gd" -- "$take"
	fi
done
if [ -z "$ALL" ] || [[ " $ALL " == *" teach "* ]]; then
	(cd "$REPO" && tools/teach/solve_up_to.sh 3 "$SCRATCH/cap_starter_src" > /dev/null)
	clone "$SCRATCH/cap_starter_src" "$SCRATCH/cap_starter"
	clone "$REPO/teach/solution" "$SCRATCH/cap_solution"
	record ai_teach_starter_e3 "$SCRATCH/cap_starter" "$REPO/tools/captures/film_teach.gd"
	record ai_teach_solution "$SCRATCH/cap_solution" "$REPO/tools/captures/film_teach.gd"
fi
rm -f "$SCRATCH/cap_game/override.cfg"
echo "DONE $(date '+%H:%M:%S')"
