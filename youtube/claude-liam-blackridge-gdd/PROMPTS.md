# PROMPTS: Why Blackridge Is Made This Way

## On screen

- **B00, reconstructed** (labelled "RECONSTRUCTED PROMPT · BLACKRIDGE" on screen, and said aloud to
  be a reconstruction): "Please use Walker to convert my game design document about Blackridge: No
  Way Back, a rainy-night crime thriller you play from a delivery van, into a playable Godot
  project. Keep every feature labelled: proposed, implemented, tested, or waiting on my decision."
  The real work began from the author's own documents (`docs/GAME_STORY.md`,
  `docs/GAME_DESIGN.md`), the Assignment 4 GDD of 2026-10-19 and the briefs at each tag.
- **Y, the viewer's prompt** (read aloud word for word): "Please use Walker to revise one design
  hypothesis in my game design document. Pick one row still marked human decision pending,
  rewrite it as a claim one play session could prove wrong, and name the test that would settle it:
  who plays, what we measure, and what result would change the design. Change nothing else."

## The author's words that shaped this film

- 2026-12-19, quoted in SCRIPT.md: the professor sees only the films ("make sure the scripts
  include everything we did, my professor only sees the video", in the walkthrough's SCRIPT.md).
- SCRIPT.md draft 2 is this film's contract; this build was given it as approved on 2026-12-19.
  The narration in RIFF.md awaits the author's approval before any audio (CLAUDE.md: "at each step
  take my approval and then only do it").
- The author asked on 2026-12-08 that prompts no longer go into
  `docs/AUTHOR_PROMPTS_AND_DECISIONS.md`; the film's own provenance is recorded here only.

## How this reel was made

- **The session's instruction** (from the agent that launched this build, 2026-12-19): build the
  reel for Film 2 (beat sheet, narration, evidence files; not the render), from the approved
  SCRIPT.md, the Brutalist godot-gdd skill and the records, nothing invented; no audio until the
  author approves the narration; touch nothing outside the reel's folder; copy only small text
  records (the disk being tight).
- **Generation:** none yet. When approved: narration by local Kokoro, voice `am_onyx`
  (`runtime/scripts/generate_audio_kokoro.py`), cost $0.00, no paid API. Pictures: Remotion
  components rendered from `beat_sheet.json`'s props, and held frames cut from the game's own takes.
  No generated images, no music.
- **Built by:** `build/make_reel.py` (this reel) writes `beat_sheet.json`, `gdd-evidence.json`,
  `RIFF.md`, `SHOTLIST.md`, `GDD-COVERAGE.md` and the `evidence/` copies from one table of beats;
  `build/count_status.py` counts the GDD's status labels.
