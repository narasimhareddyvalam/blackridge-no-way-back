# PROMPTS — How Does a Guard Decide?

## On screen

- **B00, reconstructed** (labelled "RECONSTRUCTED PROMPT" on screen): "Please use Walker to
  convert my game design document about Blackridge: No Way Back, a rainy-night crime thriller
  you play from a delivery van, into a playable Godot project. The guards in the warehouse
  escape and the airfield fight should decide for themselves." The real work began from the
  author's choice of technique and the brief (`e7577cc`).
- **B31, the viewer's prompt:** "Please use Walker to help me add an Investigate branch to the
  starter's guard: when his suspicion is at least 0.3 and he loses sight of the player, he walks
  to where he last saw her, looks around for four seconds, and goes back. Write a check that fails
  before you add it."

## The author's prompts that shaped this film

The author asked that this assignment's prompts not go into `docs/AUTHOR_PROMPTS_AND_DECISIONS.md`
(2026-12-08). The film's own provenance needs these, so they are recorded here only:

- 2026-12-11, choosing the technique: "go with your recommendation, behaviour tree with
  suspicion meter. before creating the video, take my approval on script"
- 2026-12-12, the film's direction: "make it as a simple video, clean to understand. rich in
  knowledge, deep in knowledge. explain it to like beginners but make sure its cool to
  understand, and visually, appealing, interesting for users and also super engaging"
- 2026-12-12, the approval of SCRIPT.md draft 2: "proceed. approved. make sure we are following
  all best brutalist best practices. turn on caffine mode till you are done"

## Generation

- **Narration:** local Kokoro, voice `am_onyx` (`runtime/scripts/generate_audio_kokoro.py`),
  cost $0.00; no paid API.
- **Pictures:** no generated images. The figures are Remotion components rendered from
  `beat_sheet.json`'s props (`BehaviourTreeLesson`, written for this film, and the toolkit's own).
  The gameplay is real engine footage.
