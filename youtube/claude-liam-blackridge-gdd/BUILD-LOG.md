# BUILD-LOG: Why Blackridge Is Made This Way

## Approvals

- **Narration and title** (RIFF.md as written, the title "Why Blackridge Is Made This Way"): the
  author, 2026-12-20, about 10:45 EST, answering "Do you approve both narrations as written?":
  "Approve both". Recorded in `metadata.approvals.narration` (build/make_reel.py).
- **The stills in Brutalist** (`runtime/remotion/public/blackridge-gdd/`, which the scenes read):
  the author, the same answer set: "Yes, copy them". `build/cut_stills.py --publish` copied the 25
  stills and 4 composites (their hashes in SHOTLIST.md and `media/stills/stills.json`).
- **Remotion 4.0.535 to 4.0.550** (Brutalist's "use the latest Remotion"): the author, 2026-12-20:
  "yes for remotion upgrade" (`./art remotion-upgrade`, with zod 4.6.7).
- **Where the film goes:** the author uploads it to OneDrive
  (Documents/Blackridge_No_Way_Back/Assignment_10); the local copy is deleted once it is there.

## Before the render (FACTCHECK.md, "To update before the render")

The author's play of the export, the tag `a10` and the quit-and-relaunch by hand had not happened
by the render, so G5B, G9B, G11B, G12, G2A, G8, V and G6 stay as written (pending); the game is
unchanged since `318b6eb7`, so B01's banner stands.

## The render (2026-12-20, 10:55 to 12:31 EST)

- **Scenes:** all 26 rendered by `remotion_scenes.py` on Remotion 4.0.550. Read on contact sheets
  before the final, then fixed and rendered again:
  - G1A, G5A, G6, G9A: the source line ran into the panels above it (the right column's text
    wrapped to too many lines); their captions were shortened to fit, measured against the
    column's width. G11A, G12: table rows wrapped into the note; their cells shortened.
  - G2C's card said "patrol guards, F3 on" under a frame of Vale's armed men: now "the office
    escape, F3 on" and "the wharf fight, F3 on".
  - GATE T refused the first final: four notes over its 12-word limit (G3A, G10A, G10B, G11A,
    shortened), G9B's title read as truncated ("…Rests On"; now "Export-Ready, and Its
    Evidence"), the game's own screen inside held frames read as type (G2B, G2C, G2D, G3B, G4:
    their designed text blocks declared as `qc.typography_regions`, with the reason), and
    lowercase-only runs under its height floor in EB Garamond at 4K (G10A, G11A, G12: units
    joined to their numbers, G11A's and G12's cells set in capitals).
  - The Verdict's second page clipped its last line at the card's edge: the IJ item's framing
    words were cut (the author's quote kept exact).
- **Final:** `./art final <reel> --height 2160 --fps 30 --out <reel>/exports/landscape`. GATE T:
  PASS; Gate V and the output checks passed (`exports/landscape/claude-liam-blackridge-gdd.verified.json`,
  status "ready").
- **The film:** `claude-liam-blackridge-gdd.mp4`, 3840x2160, 30 fps, 470.533 s (7:50.5),
  43,130,654 bytes, SHA-256 `f68962292797361f502eacd9a86d286b15164b66a55e64c353d4d5cb5f548abe`.
  Sound: -24.6 LUFS integrated, true peak -3.9 dBTP. `./art godot-gdd --check`: PASS.
- What the film shows as pending (the author's play of the export, the tag `a10`, the relaunch by
  hand) was pending when it was rendered.

## Files edited after this render

The film linked in README.md is the render above. After it, `build/make_reel.py` and
`build/count_status.py` were edited for a later cut; `beat_sheet.json`, RIFF.md, SCRIPT.md and
SHOTLIST.md here are the render's.
