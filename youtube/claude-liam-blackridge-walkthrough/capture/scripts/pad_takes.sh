#!/usr/bin/env bash
# Puts each take's native picture, unscaled, in a 3840x2160 frame: the game's fullscreen frame on
# this Mac is 3420x2148 (its 16:10 picture 3420x2137 in it; run_captures.sh), and Brutalist's
# walkthrough check takes only 16:9 captures at least 2160 pixels tall. So the frame is padded
# with black, 210 px at each side and 6 px above and below, never scaled: every pixel the game drew
# is kept as drawn. The video is encoded again (CRF 16, 30 fps, never retimed); the game's sound is
# copied as it is. The take's hash before and after is written to capture/logs/pad_takes.log.
# Usage, from the repository root:
#   bash youtube/claude-liam-blackridge-walkthrough/capture/scripts/pad_takes.sh <take>...
set -u
REPO="$PWD"
TAKES="$REPO/captures/a10/takes4k"
LOG="$REPO/youtube/claude-liam-blackridge-walkthrough/capture/logs/pad_takes.log"
for take in "$@"; do
	src="$TAKES/$take.mp4"
	size=$(ffprobe -v error -select_streams v:0 -show_entries stream=width,height -of csv=p=0 "$src")
	if [ "$size" = "3840,2160" ]; then
		echo "$take: already 3840x2160" | tee -a "$LOG"
		continue
	fi
	before=$(shasum -a 256 "$src" | cut -d' ' -f1)
	nice -n 15 ffmpeg -v error -y -i "$src" -vf "pad=3840:2160:210:6:black" -c:v libx264 \
		-preset medium -crf 16 -pix_fmt yuv420p -r 30 -c:a copy "$TAKES/$take.padded.mp4" \
		&& mv "$TAKES/$take.padded.mp4" "$src"
	after=$(shasum -a 256 "$src" | cut -d' ' -f1)
	echo "$take: $size padded to $(ffprobe -v error -select_streams v:0 -show_entries stream=width,height,nb_frames -of csv=p=0 "$src"); sha256 before $before, after $after" | tee -a "$LOG"
done
