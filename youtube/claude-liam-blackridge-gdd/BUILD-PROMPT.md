# BUILD-PROMPT: Why Blackridge Is Made This Way

One paste-ready Claude Code prompt that takes this reel from approved narration to a checked 4K
master. Run it from the Blackridge repository root, with the Brutalist toolkit at
`~/Desktop/brutalist.art`. It never publishes, never pushes or commits, never calls a paid API, and
never edits `game/`, `game/shaders/` or `game/project.godot`. Do not start it before the author has
approved RIFF.md's narration (CLAUDE.md: the author approves each step).

```text
Read ~/Desktop/brutalist.art/skills/make/godot-gdd/SKILL.md in full (walker mode), and what it
names: skills/make/ai-explainer/SKILL.md, skills/make/riff/SKILL.md, RENDER-TARGETS.md,
docs/PIPELINE-SAFETY.md, OUTRO-LOCK.md, skills/make/godot-gdd/references/design-evidence.md.
Then finish youtube/claude-liam-blackridge-gdd in this order, stopping on any failure and
reporting it. The beat table is build/make_reel.py: change beats there and rerun it, never edit
beat_sheet.json, gdd-evidence.json, RIFF.md, SHOTLIST.md or GDD-COVERAGE.md by hand, and never
run two writers on the reel at once.

0. Gates. (a) The author's approval of RIFF.md's narration is recorded: set
   metadata.approvals.narration in build/make_reel.py to status "approved", the author's name and
   a timezone-aware time, with the author's words in BUILD-LOG.md; any wording the author changed
   goes into BEATS first. (b) git status shows game/ unchanged since 318b6eb7; if the game changed,
   stop: the export, its SHA-256 and every "318b6eb7" must be redone first. (c) Re-read
   FACTCHECK.md's "To update before the render" list (the author's play of the export, the tag
   a10, F12.6) and update the beats that changed. Then:
     python3 youtube/claude-liam-blackridge-gdd/build/make_reel.py
     (cd ~/Desktop/brutalist.art && source .venv/bin/activate &&
      ./art godot-gdd --check <repo>/youtube/claude-liam-blackridge-gdd --gdd <repo>/GDD.md &&
      python3 runtime/scripts/bookend_check.py <repo>/youtube/claude-liam-blackridge-gdd)
   Both must PASS.

1. Stills. For each row of SHOTLIST.md's stills table, find the moment in the take's log
   (youtube/claude-liam-blackridge-walkthrough/capture/logs/<take>.log, its FILM and STATE lines),
   read the frames around it, and cut one PNG at the take's native size from
   captures/a10/takes4k/<take>.mp4 (ffmpeg -ss <t> -frames:v 1); never retime, never stage. Read
   every PNG: a frame that does not show its moment is replaced, or its composite cell dropped and
   the card changed in BEATS. Build the four composites (SHOTLIST.md) with a small label in each
   cell (the layer, "held frame", the take and time) and the crops labelled "crop". Write the take
   times and every image's SHA-256 into SHOTLIST.md (add them to STILLS in make_reel.py) and keep
   the PNGs in youtube/claude-liam-blackridge-gdd/media/stills/ (ignored by Git). With the author's
   OK (it writes inside the toolkit, as the A9 film did), copy them to
   ~/Desktop/brutalist.art/runtime/remotion/public/blackridge-gdd/.

2. Audio, the master clock: python3 runtime/scripts/generate_audio_kokoro.py <reel> (am_onyx,
   speed 1.0). Bake B01's 0.8 s and V's 0.5 s lead and O's 1.0 s tail with ffmpeg, re-measure each
   beat's actual_duration_s, then python3 runtime/scripts/align.py <reel>. Listen to every beat:
   names (Blackridge, Ethan, Maya, Lily, Adrian, ElevenLabs), the IDs (P9, R8, C89, F3), the
   numbers and every quoted line.

3. Bind: python3 youtube/claude-liam-blackridge-gdd/build/make_reel.py --bind. Every cue and
   page turn now comes from mp3/words.json and every durationSeconds from the measured audio. Run
   the two checks from step 0 again.

4. Pilots, one beat at a time: python3 runtime/scripts/remotion_scenes.py <reel> --only <BID>
   for one beat of each scene (G1A board with an image, G2A board flow, G8 board cards, G2B
   figure, G3A and G10B ExecutedData, G10A LectureEvidenceTable, V the verdict's page turns, B00,
   B01, O), plus --stills. Read the frames: type at least 41 px at 4K, 4.5:1 contrast, no overflow
   (the excerpt panel, the figure cards never wrap, the tables' rows above their note), the status
   labels legible, each held frame labelled. Fix the props in BEATS, not the components.

5. Render the rest the same way, one beat at a time.

6. Final: ./art final <reel> --height 2160 --fps 30 --out <reel>/exports/landscape. GATE T and the
   final checks must pass; no slate may remain.

7. Visual QC (CLAUDE-CODE-VISUAL-QC-CHECK.md): sample frames at 2 fps and at 15, 50 and 85% of
   every beat, read them, log defects and fixes in _qc/REPORT.md, and fix root causes until no
   BLOCKER or MAJOR remains. Watch and listen to the whole master once, start to end.

8. Report: the master's full path, its SHA-256 and duration, an `open "<path>"` command, the
   checks' real output, and what is still pending (FACTCHECK.md). Write BUILD-LOG.md. Do not
   publish, upload, commit or push.
```
