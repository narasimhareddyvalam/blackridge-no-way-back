# SOURCES: Why Blackridge Is Made This Way

## The game and its records (this repository)

- **The game:** Blackridge: No Way Back, `game/` at the export's revision `318b6eb7` (identical at
  `c2b4f3f1` and `50d18a33`). Godot 4.7.2.stable.official.ed1daf0bf, Forward+ on Metal.
- **The design document:** `GDD.md`, SHA-256
  `fb0f87052e9efb87ae33ab1bd5c889148ebe0085d8f815cd44b13a04324f7af9` (header: revision of
  2026-12-18; rows through C93 added 2026-12-19). Every on-screen excerpt is a verbatim line range
  of it (`gdd-evidence.json`).
- **The brief:** `CHANGE-BRIEF.md` (§1 to §8, P6 to P9, A1 to A3, the dated revisions).
- **Results:** `TEST-REPORT.md` (the final project's rows, the author's notes, the limitations, the
  pitch ledger), `PERFORMANCE.md` (the frame budget, P9), `SUBMISSION.md`, `README.md`.
- **Decisions:** `docs/DESIGN_DECISIONS.md` (C12, C71 to C77, C84 to C93).
- **The author's words:** `FRICTIONAL.md` (the game change of 2026-10-28; the five Supervisory
  Capacities), quoted exactly, never rewritten.
- **Earlier briefs and the pitch:** `git show a5:CHANGE-BRIEF.md` … `git show a9:CHANGE-BRIEF.md`;
  `git show a8:pitch/PROJECT-BRIEF.md` (the four "will exist" items).
- **Logs:** `logs/a10/night/` (the final suite, the playthrough, the export, the clean clone),
  `logs/a10/framerate/`, `logs/a10/sounds2/cost/`, `logs/ai/cost/`, `logs/a10/audit/`. The small
  ones are copied, the large ones excerpted with their SHA-256, into `evidence/` (the disk was
  tight; no media copied).
- **Footage (planned):** held frames from the walkthrough film's 4K takes
  (`captures/a10/takes4k/`, scripted input through the real controls, recorded by
  `youtube/claude-liam-blackridge-walkthrough/capture/scripts/run_captures.sh`), named in
  SHOTLIST.md. Third-party models seen in them are credited in `ASSETS.md`, `SOURCES.md` and the
  game's credits; the sounds are the author's (ElevenLabs).

No outside source is cited on screen; every claim is about this game and its records.

## The toolkit

- Brutalist toolkit at `~/Desktop/brutalist.art` (main, updated 2026-12-19): skills `godot-gdd`
  (walker), `ai-explainer`, `riff`; `RENDER-TARGETS.md`, `docs/PIPELINE-SAFETY.md`,
  `OUTRO-LOCK.md`, `skills/make/godot-gdd/references/design-evidence.md`.
- Components, all on main: `ClaudeComposerAsk`, `BrutalistHesitantWriter`, `GodotDesignBoard`,
  `GodotDesignFigure`, `ExecutedData`, `LectureEvidenceTable`, `ClaudeVerdictArtifact`,
  `ClaudeTitleOutro`. Every beat's props were validated against these components' zod schemas
  (2026-12-20, all valid). No new component was written. The A9 film's `GodotEngineEvidence`
  (video with cards) is not on main; it is kept on the toolkit's branch
  `local/blackridge-films-before-update`.
- Library searches run (GATE L): "document design requirements scope loop evidence"; "evidence
  table rows ledger delivered changed dropped"; "grid of labelled game stills contact sheet several
  images" (no 16:9 still grid: the composites are images built from the stills); "gameplay video
  clip engine capture evidence with label cards" (nothing on main).
- **Voice:** Kokoro (open weights, local), `am_onyx`, Liam in for Bear. **Fonts:** EB Garamond
  (SIL OFL), bundled; the system UI and mono fonts. **No music, no sound effects, no generated
  images, no captions.**

## Corrections applied (DOUBLE-CHECK law)

The narration was written from the records, not from SCRIPT.md's summaries, and these differences
were corrected toward the records:

1. **The pillars (G1B).** SCRIPT.md named "realistic night driving, stealth before force, one
   compact fight per place"; GDD.md §2 names five other pillars. The film uses GDD.md's.
2. **The clean clone (G8).** Not a clone of `a10` (no tag yet) but of develop at `50d18a33`, from
   the local repository; "183 suites" is 183 runs of 181 suites.
3. **The frame budget (G10A).** The cost scripts last ran at `3580266` (2026-12-18), before C86 to
   C93; said on screen and aloud.
4. **The PF moment (Verdict).** The author drafted the shaders before the brief; the brief was
   committed first (`2729c26`, then `c055037`). The film quotes the author's sentence about the
   commit order.
5. **The rounds (G11A).** 292 is Claude Code's count from the record through C87, and includes
   faults Claude Code found itself; the board says so.
6. **The A6 rain (G2B).** Refined after the `a6` tag in Phase 2 (#330, #354) and by C89: nine
   commits to `game/effects/`; an earlier draft line said it changed once.
7. **Dated words removed.** No "tonight" or "two nights ago": dates are given ("December
   nineteenth").
8. **Spoken words Kokoro would misread.** "what we record" and "still to record" (read as the noun
   by Liam's pronunciation rules) became "what we measure" and "that play is pending"; the on-screen
   prompt matches the spoken one word for word.

## Conventions kept apart from facts

- Statuses are the GDD's own labels (tested, implemented, proposed, human decision pending); the
  counts are computed by `build/count_status.py`, not estimated.
- Explanations on the cards are labelled as explanation; only the left-hand excerpt and the quoted
  author's words are verbatim.
- The judgments in the narration ("the contract every mission keeps", "a wish, not a design") are
  Liam's, in the Teardown register, and claim nothing about play.
