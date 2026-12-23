#!/usr/bin/env bash
# Records the walkthrough's takes with Godot 4.7.2's Movie Maker at the game's native size on this
# Mac, 30 fps, from an isolated APFS clone of game/ (the walkthrough skill: harness changes on a
# copy); game/ itself is never touched. This display holds no 3840x2160 window: a 4K window is
# clamped to the screen, and Movie Maker then scales the clamped frame to fill 3840x2160 and crops
# the 16:10 game's top and bottom, cutting the HUD (probed 2026-12-19). So the copy's override.cfg
# opens the game fullscreen on the display set to 1710x1112 points (3420x2224 pixels) and records
# at the fullscreen window's own size, 3420x2148, unscaled: the game's 16:10 picture is 3420x2137
# in it. The edit places that picture in the 3840x2160 film at full height (a 1.006 scale) with
# narrow bars at the sides. Theora at top quality. The pointer is parked in the screen's top-right
# corner before each take, where no menu item sits. Each take runs with its own empty HOME, so no
# real save is read or written. Each .ogv is decoded once, start to finish, to H.264 (CRF 17,
# 30 fps, never retimed, the native size kept) with the game's own sound kept as AAC (the film keeps
# the game's sound under the narration), then deleted to keep the disk free; the input logs, with
# their INPUT, FILM, STATE and RESULT lines, stay in capture/logs/.
# Usage, from the repository root:
#   bash youtube/claude-liam-blackridge-walkthrough/capture/scripts/run_captures.sh <scratch> <take>...
# where a take is <player>:<arg>, the player tools/captures/film_a10_<player>.gd, e.g.
#   night_freight:t1 wrong_cargo:t5 last_run:t8
set -u
REPO="$PWD"
REEL="$REPO/youtube/claude-liam-blackridge-walkthrough"
TAKES="$REPO/captures/a10/takes4k"
SCRATCH="$1"; shift
GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
mkdir -p "$TAKES" "$REEL/capture/logs" "$SCRATCH"
WARP="${WARP:-}"
OVERRIDE='[display]
window/size/mode=3
window/size/window_width_override=3420
window/size/window_height_override=2148
[editor]
movie_writer/video_quality=1.0
movie_writer/ogv/keyframe_interval=64
'
if [ ! -d "$SCRATCH/cap_game" ]; then
	cp -cR "$REPO/game" "$SCRATCH/cap_game"
fi
printf '%s' "$OVERRIDE" > "$SCRATCH/cap_game/override.cfg"
record() {  # record <player> <arg>
	local player=$1 arg=$2 name="${1}_${2}"
	local home="$SCRATCH/home_$name"
	local ogv="$SCRATCH/$name.ogv"
	rm -rf "$home"; mkdir -p "$home"
	[ -n "$WARP" ] && "$WARP" 1709 1 > /dev/null
	echo "== $name: $(date '+%H:%M:%S')"
	HOME="$home" "$GODOT" --path "$SCRATCH/cap_game" --fixed-fps 30 --write-movie "$ogv" \
		--script "$REPO/tools/captures/film_a10_$player.gd" -- "$arg" \
		> "$REEL/capture/logs/$name.log" 2>&1
	echo "   exit $? at $(date '+%H:%M:%S'); $(grep -c '^INPUT' "$REEL/capture/logs/$name.log") input lines; $(grep 'RESULT' "$REEL/capture/logs/$name.log" | tail -1)"
	ffmpeg -v error -y -i "$ogv" -c:v libx264 -preset medium -crf 17 -pix_fmt yuv420p -r 30 \
		-c:a aac -b:a 256k "$TAKES/$name.mp4" && rm -f "$ogv"
	ffprobe -v error -show_entries stream=codec_type,width,height,nb_frames,duration \
		-of compact "$TAKES/$name.mp4"
}
for take in "$@"; do
	record "${take%%:*}" "${take#*:}"
done
echo "DONE $(date '+%H:%M:%S')"
