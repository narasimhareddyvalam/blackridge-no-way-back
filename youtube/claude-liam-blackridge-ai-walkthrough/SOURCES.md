# SOURCES — How Does a Guard Decide?

- **Cited on screen (B10):** Damián Isla, "Handling Complexity in the *Halo 2* AI", GDC 2005
  proceedings, published on Gamasutra (now Game Developer), 11 March 2005:
  https://www.gamedeveloper.com/programming/gdc-2005-proceeding-handling-complexity-in-the-i-halo-2-i-ai
  Checked to exist on 2026-12-12. The film says only what that source says: Halo 2's AI is a
  hierarchy of about fifty behaviours, which Isla calls a "behavior DAG". The 50 dots on screen
  are that number. The film does not claim anything else about how Halo 2 works.
- **The game and its footage:** Blackridge: No Way Back, this repository, game and teach/ at
  `768358f`. The guards' models: qsardor57913's "Security Guard - Rigged 3D Model" and bumstrum's
  "guard" (both CC BY 4.0), credited in the repository's `SOURCES.md` and the game's credits.
- **Voice:** Kokoro (open weights, local), voice `am_onyx`.
- **Toolkit:** the Brutalist toolkit at `~/Desktop/brutalist.art` (skills `godot-waikthrough`,
  `riff`, `ai-explainer`), with its Claude components (`ClaudeComposerAsk`,
  `BrutalistHesitantWriter`, `GodotEngineEvidence`, `GodotDevWorkbench`, `ClaudeVerdictArtifact`,
  `ClaudeTitleOutro`), and one new component written for this film, `BehaviourTreeLesson`
  (`runtime/remotion/src/scenes/BehaviourTreeLesson.tsx`, registered in `Root.tsx`).
- **Fonts:** EB Garamond (SIL OFL), bundled with the toolkit; the system UI and mono fonts.
- **No music, no sound effects, no generated images.**
