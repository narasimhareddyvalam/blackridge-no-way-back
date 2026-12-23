# Voice credits

Every spoken line in Blackridge: No Way Back (C94; the author, 2026-12-20: "add ethan and maya voice
from eleven labs"; "where ever there are dialogues use a voice") was generated for the game by
Narasimha Reddy Valam with ElevenLabs text to speech (elevenlabs.io), through the author's own
ElevenLabs key, in ElevenLabs' premade voices:

| Speaker | ElevenLabs voice |
| --- | --- |
| Ethan | Chris |
| Maya | Sarah (through the telephone band on her calls) |
| Adrian | Brian |
| Lily | Jessica, raised about three and a half semitones toward a child's pitch |
| The dock hand | Roger |
| The father | Bill (through the telephone band) |
| The radio | Eric (through a receiver's band) |
| The man at the crossing | Callum |

Claude Code wrote `tools/make_voices_elevenlabs.py`, which reads every line from the game's scripts
(`tools/voices/list_lines.gd`), sends it, and readies each voice for the game: mono, 16-bit,
44.1 kHz, trimmed and levelled. `voice_table.gd` maps each line to its file. The game's credits
name ElevenLabs.
