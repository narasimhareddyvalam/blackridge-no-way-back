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

## The second render (2026-12-20, 17:40 to 18:37 EST)

- **Why:** the author, watching the first render: "everything is checked and approved. so it
  shouldnt say pending anywhere"; "update gdd to four missions. no discrepancies"; "human decisions
  should be more, tested should be more"; "in the rules add, always best practices"; then "can you
  rerender the video".
- **What changed:** `build/make_reel.py` (begun on `develop` for the corrections, then brought to
  this build: no voices, the ledger 2 / 1 / 1, the counts recounted from this repository's GDD.md by
  `build/count_status.py`: 88 tested, 93 played by the author, 14 the author's decisions, 2
  proposed). B01, G1B, G2C, G2D, G3A, G3B, G4, G5B, G6, G9B, G11B, G12 and Y narrated again
  (Kokoro `am_onyx`; B01's 0.8 s lead baked), all 26 aligned (0 fallback), bound, and 17 scenes
  rendered again (those 13 and B00, G1A, G2A, G8); G3A, G5B, G8 and G9B once more after the fixes
  below.
- **Found and fixed on the contact sheets:** G3A's fourth row never showed (ExecutedData renders a
  fixed 15 s and was held; the line was tightened so every row lands by 10.9 s); G8 still read "the
  tag a10: to clone once it exists" (now the clone of `a10`, 2026-12-20 22:17-22:42 UTC); G5B and
  G9B showed the wrong GDD lines (the excerpt line numbers were `develop`'s; moved to this GDD.md's
  289 and 274, G8's to 273, the evidence ranges likewise).
- **Checks:** `./art godot-gdd --check`: PASS (22 sections, 12 excerpts, 35 evidence files);
  `bookend_check.py`: PASS; the final's GATE T: PASS, status "ready".
- **The film:** `claude-liam-blackridge-gdd.mp4`, 3840x2160, 30 fps, 473.833 s (7:53.8),
  42,822,736 bytes, SHA-256 `0a9e335eeb6ed8dc32ab1f42886e3d44981b766496c98066d7c7d115a77e717b`.
  Sound: -24.6 LUFS integrated, peak -3.7 dBFS. On the author's OneDrive, linked in README.md and
  SUBMISSION.md. The first render is kept on the author's Mac as
  `claude-liam-blackridge-gdd.first-render.mp4`.
