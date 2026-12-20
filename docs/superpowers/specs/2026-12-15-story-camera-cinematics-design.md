# Story, camera and cinematics rework: design

> **Status at submission (2026-12-20, recorded by Claude Code):** this is a dated record, kept as
> written. Every check, verdict, playtest or approval it shows as pending, waiting or to come was
> settled by the final submission: the author played the finished game and its exported build and
> approved it ("i tested everything and everything is approved"; "i confirmed everything and
> everything is working, everything is done according to what i want"). The current state is in
> TEST-REPORT.md, GDD.md and README.md.

**Date:** 2026-12-15
**Status:** draft for the author's approval. Not committed. Nothing in it is built yet.
**Written by:** Claude Code, from the author's decisions in conversation, 2026-12-13 to 2026-12-15.
Marked *(Claude Code's call)*: choices the author has not made. Marked *(draft)*: words the author has
not yet approved (C03: the story's words are the author's). Everything else is the author's decision.

## 1. Why

- **The professor's feedback:** driving was first person and everything else third person, and the
  switch confused him.
- **The author's own read:** the story feels "disconnected after loading the palette": the van swap,
  the guards turning on Ethan and the dispatcher's repeat job are never explained, and the big
  reveals happen only in cutscenes.
- **What the author asked for:** "the entire story to come together", "realistic", "thrilling,
  engaging", "shooting", "nice animations, sound effects and cut scenes", places "super realistic
  and not just plain, boring, not lively", "multiple characters", "already available assets", "high
  graphics level ... kind of like gta 6", "most of it ... gamer playable, but where animations arent
  smooth make them into cut scenes", "cinematic camera shots", "everything should be amazing and
  clear", and tasks inside each mission, each shown "clearly with a point" on the map.
- **When:** the final project, the only deliverable left, is due 2026-12-20. The author wants all of
  it by then, with runs through the nights.

## 2. Goals, non-goals, anti-goals

**Goals**
- **G1.** The original story (`docs/GAME_STORY.md`), made engaging, in four missions where every
  step has a reason the player can see.
- **G2.** Every mission split into numbered tasks, each with its point: objective text, the amber
  marker and the map's pin (the guidance built in #356, `objective_target()` per mission).
- **G3.** The player switches first and third person anywhere, on foot and in the van.
- **G4.** Mostly playable. Cutscenes only where people face or touch each other or where Ethan isn't
  there, filmed with real cinematic shots.
- **G5.** Realistic, lively places: people at work, machines running, sound.
- **G6.** The game plays start to finish at every stage of the build.

**Non-goals** (from `AGENTS.md` and `GAME_DESIGN.md` §3, except what §3 below lifts): city
simulation, procedural traffic, wanted-level police, multiplayer, branching missions, multiple
endings, voice acting (dialogue stays subtitles with sound, `GAME_DESIGN.md` §10).

**Anti-goals** (a failure even if it works)
- A player who doesn't know what to do next, or why.
- A camera change the player didn't ask for, outside a cutscene or a short cinematic moment (§7.4).
- Close, stiff animation on screen: escorting, hand-holding, hugging, lip-sync, a hand that misses
  what it grabs.
- Procedures no real place would follow (security patrols at a delivery dock, a shootout in a
  working port).
- Empty, lifeless places.
- The ending's order broken (C04), or the watcher identified.
- A broken build on 2026-12-20.

## 3. Constraints

- **Engine and machine:** Godot 4.7.2, Forward+; the author's MacBook Air M4, 16 GB.
- **Shaders:** every file in `game/shaders/` is the author's. Agents never create, edit or delete
  files there; shader needs are reported instead.
- **Canon:** the story's words are the author's (C03). The ending's order is protected (C04): the
  hopeful family resolution, the suspenseful watcher (never identified), the cut to black, then
  the title.
- **Process:**
  - Work stays on `develop`. `main` changes only through a pull request the author approves.
  - No Claude co-author trailer; authorship is stated in the message.
  - Each run ends with `HANDOFF.md`.
  - For building this design's plan, the author allowed (2026-12-15):
    - running its steps back to back, nights included, without an OK between them;
    - committing each step on `develop` once its tests pass;
    - windowed runs while the author is away;
    - a GPU check right after the camera lands.
  - Every choice made along the way is marked as Claude Code's. Anything outside the plan still
    needs the author's OK.
- **Controls and autoloads:** none new without the author's OK. This design asks for B, Left Ctrl,
  and T opening the phone (§14).
- **One writer per animated node:** `driver.gd` alone plays Ethan's clips; each guard's own script
  plays his. Missions decide game state (caught, health, retries); guards, trees and meters only
  read it (Assignment 9's rule, kept for everything new).
- **The night look stays:** the fog materials, volumetric fog off, AgX at exposure 1.3
  (`industrial_loop.gd`). The dawn drive in Mission 4 needs the author's OK (§14). The epilogue
  already has its own sunlit world drawn over the screen (`epilogue.gd`), which leaves the night
  untouched.
- **Assets:** free only, credited (C10): what is already in `game/`, `source_assets/rocketbox/`,
  Mixamo, Poly Haven (CC0), Sketchfab CC BY through Blender MCP. The author rejected Rocketbox for
  the guards (#321). Near-photoreal and consistent detail (C11).
  - New Mixamo clips: Claude Code downloads them through the author's logged-in Chrome (the
    author's choice, 2026-12-15) and moves them from Downloads into `source_assets/mixamo/`, kept out
    of Git as now.
  - Sketchfab models come through Blender MCP while the author's Blender is open, otherwise through
    the same Chrome.
- **Evidence:** `logs/*.log`, `logs/particles/`, `logs/animation/`, `evidence/captures/` and
  `captures/` are never overwritten.
- **Windowed Godot runs** (shot checks, captures, the phone videos in §8) happen while the author is
  away (the author, 2026-12-15). Otherwise runs are headless.
- **Tests:** `scripts/run-test.sh`. This rework changes missions, so tests that pin removed beats
  change; each retirement or re-pin is its own commit with its reason (§13).
  - Assignment 9's guard tests drive the old escape and Maya's handover at the service gate, which
    this design removes. They move to small test-only scenes that check the same rules without any
    mission, and new tests check the technique in the new encounters *(Claude Code's call)*.
  - `teach/` is untouched.
- **`CLAUDE.md`** still points at Assignment 9's brief. Its "Out of scope" list freezes the guards'
  places and routes, the missions' rules, the save rules and every existing test. It is updated for
  this rework before building starts, with the author's OK (§14).
- **The final project** is the only deliverable left (the author: "theres no assignment 10, theres
  only final project left"). `docs/ROADMAP.md` §4, written for it under the name "Assignment 10", lists
  more than the game, all made from the finished game:
  - the two films (godot-walkthrough and godot-gdd);
  - the macOS release export with its inspected pack and SHA-256;
  - a clean clone of `a10` that passes every check;
  - the pitch ledger;
  - the documents: `GDD.md`, `TEST-REPORT.md`, `PERFORMANCE.md`, `FRICTIONAL.md`, `SOURCES.md`,
    `LICENSE`, README.

  Whether these are still required by Dec 20 is the author's answer (§14). If they are, the build
  freezes on the evening of Dec 18 (§12).
- **Uncommitted work already in the tree** must not be lost:
  - a Codex session's C69 (five dialogue revisions, the author's choice) and C70 (Maya leads Lily
    away before Adrian draws), with edits in `story_scenes.gd`, `last_run.gd`, `lily.gd`,
    `driver.gd`, `rifle_carry.gd`, `handgun.gd`, several tests, `docs/REALISM_REVIEW.md`;
  - this conversation's run-sheet fix, 14 → 2 pallets (`first_drive.gd`, `navigation_display.gd`,
    `test_on_foot.gd`; on foot 54/54, dash screen 16/16, logs in `logs/a10/run_sheet/`).

  How each is committed is the author's call, before building starts.

  `stash@{0}` (2026-12-08: Lily hand-holding and the cut to the gate, pitch narration, prompt log
  #477–#482) stays stashed and untouched, because hand-holding is gone from the story *(Claude Code's
  call)*.
- **Other sessions:** no other session (Codex, the author's other account) works on `develop` during
  the build *(Claude Code's assumption; the author corrects it if wrong)*.
- **Scope change:** `GAME_DESIGN.md` §3 says not to attempt large interiors. The author lifted that
  for this rework ("change it"): Mission 2's two-floor office block, and SUVs that chase and shoot.
  It is recorded as a decision, not by editing `GAME_DESIGN.md`.

## 4. Approaches considered

**The story**

| | Approach | Outcome |
| :-- | :-- | :-- |
| A | Keep the built story and patch its gaps | Leaves it "disconnected" |
| B | Claude Code's rewrites: a witness van, a man called Marsh, swapping vans, a guns witness | Rejected: "how can we take the wrong van?", "stick onto the original story" |
| C | The original story, made engaging one mission at a time | **Chosen** |

The old Mission 3 had two halves; the author made each its own mission: four missions.

**The camera**

| | Approach | Outcome |
| :-- | :-- | :-- |
| 1 | Third person by default, cockpit on a key | **Chosen**, then extended to on foot: "yeah everywhere" |
| 2 | Third person only | Throws away the cockpit work |
| 3 | Keep the cockpit, smooth the switch | Still two views, the cause of the confusion |

Claude Code first suggested adding first person on foot after the four missions; the author
questioned it. It is built **early**, so every new place and move is made once, for both views.

**Cutscenes or play:** mostly playable, with cinematic cutscenes where live animation can't look
right (the author, 2026-12-15).

## 5. What holds the story together

- **The hit.** Ethan, blinded by an oncoming van's high beams on the hill road, hits a man at the
  crossing and drives away believing no one saw. The man is the son of a dock worker at the
  transfer shed. The oncoming van was Adrian Vale's men. They turn back, take the body and take the
  recording from the bus shelter's camera. Their reason *(Claude Code's call)*: no police on the
  hill road they use, and a driver they now own. The son is "missing", not dead, so his father still
  hopes.
- **Vale's hold on Ethan.** Mission 2's "new dispatcher" is Vale's operation; the job puts rifles in
  Ethan's van. When Vale's crew sees him see the rifles, they want him dead. In Mission 3 the same
  number sends him the shelter camera's video of the hit: blackmail into "one last pickup", which is
  a trap.
- **Maya's two phones** *(Claude Code's call, consistent with GAME_STORY Act IV and the built "M"
  thread)*. Adrian ordered Maya to deliver Ethan; she refused (the voice memo, Mission 4). She then
  pretended to comply from her own phone, the one saved in Ethan's contacts (the "M." texts the
  leader carries in Mission 3), while working against Adrian from a second phone: the warnings in
  Mission 2, the warehouse gate opening, the berth 2 floodlights cut. At the end of Mission 3 she
  leaves that second phone in Ethan's van. In Mission 4 it proves everything.
- **The father.** Ethan meets him (Mission 2) and signs the seal log in front of him; finds the
  poster with his number (Mission 2's end); calls him and can't speak (Mission 3); and finally tells
  him: "It was me." (Mission 4).
- **Lily.** Five years old, held by Adrian as his hold over Maya. He plans to fly her out
  (Mission 4).
- **The ending.** Ethan stops running: he calls the father, puts the gun down, and tells the police
  everything, the hill road included.
- **Timeline:**
  - Mission 1: night one, from 23:41.
  - Mission 2: "days later".
  - Mission 3: the next night *(Claude Code's call)*, the pickup at 01:40.
  - Mission 4: two days later, from before dawn to that night.
  - The epilogue: six months later.

## 6. The four missions

How to read the lists:
- **Play** is played.
- **Cutscene** is watched (black bars).
- **Moment** is a 1–3 second cinematic shot inside play (§7.4).
- Numbers are the tasks shown on screen. Each task has its point on the map, named in brackets.
- Lines in quotes are the author's or were accepted in conversation; final wording is approved with
  this document unless marked *(draft)*.

### 6.1 Mission 1, Night Freight (mostly built: `night_freight/`)

**In one line:** the last delivery of the night; on the way down the pass, Ethan hits a man and
drives away.

- **Cutscene:** the opening, as built: the studio card, BLACKRIDGE 23:41, NIGHT FREIGHT.
- **Play:**
  1. **Sign the run sheet** (the clipboard by the office door). The sheet fills the screen; no hand
     animation. Timber to the depot, bay 2, over the pass, because the valley road is closed;
     2 pallets.
  2. **Get in the van** (the driver's door).
  3. **Climb the switchbacks** (the top of the hairpin bends). Maya calls; T answers ("Lock your
     door tonight."). Also new: a deer steps into the lights and bounds away. A near miss that sets
     up the hit.
  4. **Stop at the viewpoint** (the pull-off). The town's lights below, rain on the glass. One quiet
     minute before everything goes wrong.
     - **Moment:** the camera swings out over the valley, showing the road down to the depot.
  5. **Cross the pass** (the pass).
  6. **Take the descent to the depot** (the depot). The dark straight, the oncoming high beams, the
     man on the crossing. This task never finishes; it is wiped off the screen.
     - **Cutscene, 2 s:** the hit, through Ethan's windshield: the man's face in the glare, the
       impact, the glass starring. This is the cockpit camera, so in first person there is no cut.
     - **Cutscene, about 4 s (C79, added 2026-12-17):** as the van comes to rest, the bus shelter's
       camera replays the hit as security footage (grey, grainy, a blinking REC, the time): a hint
       the player gets, and Ethan doesn't, that someone recorded it.
     - **Cutscene, about 3 s (built, C67):** the shock, seen from outside through the cracked
       windshield: his hands clamping the wheel, his head dropping, his stare into the rain.
  7. **DRIVE.** No number, no explanation, only the point at the depot. E does nothing: he can't get
     out.
  8. **Park in bay 2** (the bay). Engine off, the rain, his breathing. Black.
- **Cutscene:** meanwhile, at the crossing (§7.3 has its shot list). The dark van turns back, men
  lift something heavy in silhouette, the shelter camera's red light goes out, and someone reads
  Ethan's van number into a phone.
- **Hook:** they have his van's number.
- **By the end, the player knows:** Ethan hit a man and fled. Only the player knows that others took
  the body and the recording.
- **Changes to the built mission:** the deer, the viewpoint moment, the 2-second windshield cut, the
  closing cutscene, the bus shelter's camera, and the task numbering. The run sheet is already
  fixed.

### 6.2 Mission 2, The Wrong Cargo (rework of `the_wrong_cargo/`)

**In one line:** a well-paid night job turns out to be gun smuggling; Ethan is seen, escapes on
foot through a building full of armed men, and loses them on the hill road. On the way he meets the
father of the man he hit.

- **Cutscene:** a sweeping shot of the transfer shed's yard at night; the title THE WRONG CARGO.
- **Play:**
  1. **Read the job** (phone, T). Days later; Ethan needs the money. A new dispatcher offers double
     pay for one night job: pick up a sealed pallet at the transfer shed, deliver it to a warehouse.
     "Do not open."
  2. **Drive to the transfer shed** (its gate). Maya calls and tells him to keep taking the work.
  3. **Check in at the gate** (the booth window). The guard talks through his window; subtitles.
  4. **Back onto bay 9** (the bay).
  5. **Load the pallet** (the van's rear), using the loading chain that is built: doors, chock,
     lift, jack, roll it in, strap it, doors.
- **Cutscene:** the father seals the van (`seal_cutscene.gd`, reworked; it stays in real time, the
  author's earlier choice).
  - His son isn't answering calls, and nobody knows what has happened.
  - He asks: "You drive the hill road?" Ethan says no.
  - The MISSING poster on the dock office glass, then a half-second flash of the face in the glare.
  - It ends with the seal log held out to Ethan.
- **Play:**
  6. **Sign the seal log.** The log fills the screen.
  7. **Drive to the warehouse** (its booth). The radio news appeals for help finding the missing man.
  8. **Check in and back onto door 3** (the booth, then the door). The sign says Vale Freight.
  9. **Hand in your keys** (the dock office hatch), as drivers do. A close shot of the keys on the
     counter.
  10. **Wait in the drivers' room** (its door), and get a coffee from the machine by the window.
- **Cutscene, 8 s:** through the glass, his pallet is opened: rifles in the timber. A man looks up
  and sees him.
- **Play:**
  - A text from an unknown number: "They saw you. Get out. Your keys are on the board in the office."
  11. **Get out of the drivers' room** before they reach the door.
  12. **Get upstairs to the office**, through the racking and up the stairs, past the guards.
  13. **Take your keys** from the key cabinet in the manager's office.
  14. **Get down to your van** by the fire escape.
  15. **Break out.** Another text: the gate is opening. Floor it while they shoot.
      - **Moment:** the van bursts through the opening gate.
  16. **Lose them.** Two SUVs follow along the valley road, men leaning out and shooting. Bullet
      holes star the new windshield (the old one broke on the hill road), and the mirrors fill with
      headlights. On the hairpins the second SUV can't hold the turns.
      - **Moment:** an SUV spins out on the wet road at the gas station.
  17. **Go dark** (the viewpoint). Lights off (L), pull into the black. Their high beams sweep past,
      and they're gone.
      - **Moment:** the camera drops low outside the dark van as the beams sweep over it.
  18. **Pull over at the bus stop** (the shelter at the crossing, where the son was hit *(Claude
      Code's call)*). The poster fills the screen: his face, his father's number.
- **Hook:** the man he hit has a face, a name and a father looking for him.
- **By the end, the player knows:** the job was gun smuggling for Vale Freight; someone is secretly
  helping Ethan; the man he hit is missing and his father is searching.
- **The escape's rules:**
  - The building: the warehouse floor with tall racking for cover; the drivers' room by the dock;
    stairs up to an office floor (the manager's office with the key cabinet, a corridor, a break
    room); a fire escape down to the yard. It's an office block on two floors inside the shed, as
    real warehouses are built.
  - The men are Vale's crew, not night security: they guard a gun shipment, know Ethan has seen it,
    and shoot on sight. They notice gradually: a glance, a shout, then gunfire.
  - Ethan is unarmed: he can't shoot back.
  - Takedowns from behind only. The man is knocked out, not killed: Ethan is a driver, not a killer.
  - The meters are in §9.3.
- **Removed from the built mission:**
  - the container yard and the dark van ("TAKE THE DARK VAN");
  - the cut in the fence and the old unarmed escape;
  - the inspection's bill of lading and its scale ticket (the dropped overweight thread);
  - "retrieving a vehicle from a fenced yard".

### 6.3 Mission 3, Dead Freight (new: `dead_freight/`, built from Last Run's first half)

**In one line:** someone saw the hit, and they use it to send Ethan into a trap meant to kill him;
he fights back with a gun for the first time and learns his own sister set him up.

- **Cutscene:** the gas station under its canopy in the rain, seen through a long lens from across
  the road; the title DEAD FREIGHT.
- **Play:**
  1. **Fill up** (the pump), at the 24-hour gas station.
  2. **Pay inside** (the counter).
  3. **Watch the video** (phone, T). From the dispatcher's number: the shelter camera's footage of
     the hit, grainy, timestamped, his van's number clear. "Talk to the police and this goes with
     you. One last pickup: berth 2, 01:40. Do it and it disappears."
  4. **Call the number on the poster** (the payphone, C64). The father answers ("Hello? …Is that
     you?" *(draft)*). The player can only listen, then hang up.
  5. **Drive to berth 2** (the wharf gate). Maya calls: "Whatever they want, do it. Please." He
     thinks she's scared for him; in truth Adrian is forcing her.
  6. **Park at berth 2** (the bay), facing the gate, engine running.
- **Cutscene, 6 s:** two SUVs swing in and box him in; men step out with rifles.
- **Play:**
  7. **Get to cover** (the containers), unarmed.
     - **Moment:** every floodlight dies, one by one. The dark saves him.
  8. **Take a gun:** a takedown from behind in the dark, then pick up the man's rifle.
  9. **Fight your way out**, among the containers.
  10. **Read the leader's phone.** Texts from "M." arranging Ethan's jobs: "He'll come alone." "He
      trusts me." The phone fills the screen. It's Maya's number.
  11. **Get out** (the van). The shot-up van, through the gate.
      - **Moment:** the van smashes out through the gate.
  12. **Drive to the depot and park in your bay** (bay 2).
- **Cutscene:** Maya is waiting at the depot in the rain.
  - She tells him everything (the C69 lines): she is married to Adrian Vale, the owner of Vale
    Freight; they have a five-year-old daughter, Lily; Adrian is holding her.
  - "I raised you." He walks away into the rain.
  - She leans into his van for a moment; we don't see why. Easy to miss.
- **Hook:** his sister set him up, and she left something in his van.
- **By the end, the player knows:** Adrian's people saw the hit and have the video; berth 2 was set
  up to kill Ethan; Maya set up his jobs; Vale is her husband's company, and her daughter is his
  hostage.
- **Still a mystery:** who cut the lights, and who sent Mission 2's warnings.
- **Built pieces reused:** `waterfront.gd`, `ambush.gd`, the attacker's phone and its "M" thread,
  the depot scene and Maya's car (`last_run.gd` step 4, `story_scenes.gd`).
- **Changed:**
  - the ambush starts with Ethan unarmed, then the lights die and the takedown gives him the rifle;
  - the gas station opening is new;
  - Maya no longer gives Ethan a pistol (the gun comes from the takedown).

### 6.4 Mission 4, Last Run (rework of `last_run/`: its second half)

**In one line:** Ethan finds out Maya refused to trade his life for Lily's, forgives her, and
together they get Lily back the night Adrian tries to fly her out.

- **Card:** TWO DAYS LATER, over a shot of the van parked in the gas station's truck lot before dawn
  *(Claude Code's call)*. Ethan has been sleeping in it.
- **Play:**
  1. **Find what's buzzing** (the van's passenger side). Maya's second phone, under the passenger
     seat *(Claude Code's call)*: a reminder she set, "Please listen." *(draft)*.
  2. **Go through Maya's phone.** You open each item yourself:
     - the voice memo: Adrian's ultimatum (bring Ethan to the berth: him or Lily), a long silence,
       then Maya: "No.";
     - the Mission 2 texts, sent from this phone;
     - the wharf's lighting log, showing she switched berth 2's floodlights off;
     - a short video of Lily: "Hi, Uncle Ethan.";
     - her last message: the viewpoint, first light *(Claude Code's call: how he knows where to
       meet)*.
  3. **Drive to the viewpoint at first light** (the pull-off). A dawn drive: the valley's lights going
     out one by one, mist, a log truck grinding up the hill.
- **Cutscene:** at the railing (the C69 lines).
  - Maya doesn't ask to be forgiven. He forgives her, and says trust will take time.
  - Adrian knows she has turned against him. Tonight a small plane (the PC-12) takes him and Lily to
    a bigger airport, where a long-range jet is waiting.
  - "Bring her home. And come home yourself."
- **Card:** THAT NIGHT.
- **Play:**
  4. **Answer Maya** (phone, T): the convoy's route from Vale's compound along the coastal road.
  5. **Cut them off** (the rail crossing). You know the freight roads, so you take the back lots
     and beat a freight train to the port rail crossing.
     - **Moment:** the barriers drop and the train thunders between you and the convoy.
  6. **Block the road** (the narrow stretch). Park across it, lights off, rain on the roof, and wait.
  7. **Blind them, then fight.** As their men climb out, your high beams hit their eyes.
     - **Moment:** your high beams in the men's eyes, seen from their side.
  8. **Search the cars** (each car): bags of cash and passports, but no Lily. A decoy.
     - **Moment:** across the flats, the plane's propeller spins up.
  9. **Open the airfield gate** (the keypad), with Maya's code.
  10. **Get to the hangar** (the hangar door). Sneak or shoot past Adrian's men while the engine's
      whine rises, the clock. The charter pilot doing his walk-around is a hired pilot with no idea
      what's going on: he runs when the shooting starts.
- **Cutscene:** the hangar office.
  - Lily is there with a woman paid to mind her, who is scared and steps aside.
  - Ethan kneels in the doorway: "I'm your Uncle Ethan. Your mom sent me."
  - Fade. The next shot: Lily already buckled into the van's passenger seat.
- **Play:**
  11. **Get Lily out** (the service gate). Adrian's SUV comes after you across the airfield. In the
      van, Lily asks if he's really her uncle; he promises her a real drive when this is over.
- **Cutscene:** the service gate.
  - Lily is already in Maya's car (C70's intent, without the walk).
  - Adrian pulls up and blames them both. Ethan steps out.
- **Play:**
  12. **The standoff.** You aim at Adrian; you can't fire until he draws. He draws: time slows for a
      second (the only slow motion in the game). Fire. If you're too slow, he fires first and you
      try again.
- **Cutscene, 5 s:** Adrian falls, seen from far off. Rain. Then sirens.
- **Play:**
  13. **CALL HIM** (phone, T). The number from the poster. This time Ethan speaks: "It was me."
  14. **PUT THE GUN DOWN** (E).
- **Cutscene:** the police.
  - He lays the rifle on the wet road and raises his hands as the patrol cars arrive.
  - Maya holds Lily, lit red and blue.
  - Ethan and Maya speak about the past (the built reunion lines), filmed wide, standing apart.
  - The card: HE TOLD THEM EVERYTHING. / THAT NIGHT. THE HILL ROAD INCLUDED.
  - Then SIX MONTHS LATER: the family home in late-afternoon sun, GAME_STORY's final cinematic
    word for word, up to "Ethan takes the keys. They leave laughing." (`epilogue.gd`, built).
- **Play:**
  15. **The drive Lily was promised:** a short sunlit road with Maya and Lily beside you, the mirror
      of the first night. The opening drive's music returns.
- **Cutscene:** back at the house, the camera holds on the empty driveway longer than expected. The
  black sedan across the street. The watcher photographs the house. The phone screen: "Found
  them." "All three?" "Yes." "Don't approach them. Not yet." He drives away. Absolute black. Then
  BLACKRIDGE: NO WAY BACK.
- **By the end, the player knows:** Maya was forced, refused, and protected Ethan throughout; Adrian
  died because he drew first; Ethan stopped running; someone in Adrian's world is still watching.
- **Built pieces reused:**
  - the airfield, the PC-12, the hangar and its three armed men (`hangar_encounter.gd`);
  - the convoy's two SUVs (`convoy.gd`), the police lights, the ending and the epilogue world;
  - Maya's car, Lily, Adrian.
- **Changed:**
  - the tail becomes an intercept (the race, the train, the roadblock, the decoy);
  - Maya's recording becomes her phone;
  - there is no hand-holding ("E takes her hand" goes), and C70's walk becomes a cut;
  - the ending is played: the call, the gun down;
  - the epilogue drive is playable.

## 7. Cutscenes and cinematic shots

### 7.1 What becomes a cutscene

- **Played:** everything Ethan does with the wheel, his feet, his fists or a gun, plus the phone.
- **Cutscenes:** moments where people face or touch each other, and places Ethan isn't.
- **Small moves stay playable:** takedowns, the payphone, picking up a rifle, the fuel nozzle, the
  van's door. Where a hand must meet something exactly, the camera cuts to a close shot for a
  second, or fades, as getting into the van does now (`_board_van`).

### 7.2 The look

The camera does the moving, so the characters barely have to.
- **Moving shots:** slow push-ins on the key line; tracking shots alongside vehicles; slow rises and
  falls.
- **Angles:** low for a threat (the SUVs, Adrian); high when Ethan is alone and small.
- **Long lens from far away** for watching (the cleanup, the watcher).
- **Framing through things:** rain on glass, a fence, the gap between containers, a mirror, a
  puddle.
- **Focus pulls**, e.g. from the poster to the father.
- **Light that tells the story:** the camera's red light going out, the floodlights dying.
- **Silhouettes** against headlights and work lights. Faces stay mostly in shadow or rain: there is
  no lip-sync and no facial animation (`GAME_DESIGN.md` §10).
- **Inserts** (close shots of objects: the seal, the poster, the keys, the phone) instead of hands.
- **People are already in place** when a shot starts. Nobody walks together, hugs or holds hands.
- **Black bars** while watching; they slide away when control returns.
- **Every cutscene can be skipped:** E, Enter or Space, as `cutscene_director.gd` does now. It
  already moves its camera through eased shots with lens, focus and lighting per shot, dips through
  black between places, and hands back to the player's own camera without a cut. This is shot
  design, not new technology.
- **They look the same in first and third person.** For a player in first person, the hand-back may
  dip through black instead of flying the camera into Ethan's head (the builder's call).
- **Subtitles always.**

### 7.3 Shot lists

Lengths are targets, about eight to nine minutes in all.

| Cutscene | Length | Key shots |
| :-- | :-- | :-- |
| M1 opening | as built | as built |
| M1 the hit | 2 s | The cockpit camera: wipers, the glare flares, a figure resolves a metre from the bumper, impact, the glass stars. Back to the player's view, the van stopped. |
| M1 the shelter camera's footage (C79) | ~4 s | The bus shelter's camera, 10 m past the crossing and held still on it, replays the last seconds of the hit at 15 frames a second, grey and grainy, "CAM 04 HILL RD / BUS SHELTER", a blinking REC, "THU 23:52" and the seconds: the van comes down the hill road at the camera, lights full on, its plate BR 048 on the front; the man steps out onto the crossing in its beams; the impact; the van comes on and passes beneath the camera. That frame held a moment, then black. Then the shock. |
| M1 meanwhile at the crossing | ~45 s | 1. High and far, long lens: the empty crossing in the rain; far down the road tail lights stop, then turn back. 2. Road level, rain bouncing: the dark van's lights fill the frame; a door opens; only boots step into a puddle. 3. Through the shelter's wet glass, soft focus: two shapes crouch over something in the road; a tarp unfolds. 4. Close on the van's back doors as they slam; the body is never shown. 5. Close on the shelter camera: its red light blinks, then goes out. 6. Inside the van, over a shoulder, no face: a phone screen lights a jaw. "BR zero four eight." 7. A slow rise high above the road as the van drives off; the rain washes the road. Black. |
| M2 opening | ~8 s | A sweeping shot over the transfer shed's yard at night: forklifts, trucks, rain. Title. |
| M2 the father seals the van | real time, ~60 s | Wide from the dock: he comes down the dock stair with the seal and the log. Over Ethan's back: the father at the van's doors as he talks. Insert: the bolt seal through the hasp, its click. The father half-lit by the dock light: "You drive the hill road?" Focus pull from him to the MISSING poster on the office glass. Half-second flash: the face in the glare. Insert: the log held out, a pen on it. |
| M2 the window | ~8 s | Past the coffee cup, through the glass: below, men cut the wrap off the pallet; planks lift; rifles in foam. Long lens: a rifle lifted into the light. Reverse, from the floor up: a man looks up at Ethan's silhouette in the window. He points; others turn. |
| M3 opening | ~8 s | The gas station canopy in the rain from across the road, long lens; a truck passes in the foreground. Title. |
| M3 the ambush | ~6 s | Low behind the van's rear wheel: headlights flare in the mirror. High and wide: two SUVs swing in and box the van in. Low angle: doors open; men step out, rifles up, the leader in the middle. |
| M3 Maya at the depot | ~90 s | Wide: the depot under work lights, Maya waiting by her car in the rain as the shot-up van rolls in. Long lens through the fence: the two of them standing apart. Over Maya's shoulder, his face in shadow: the C69 lines. Insert: her hands working her keys. Wide: he walks away into the rain. From across the yard: she leans into his van's passenger door for a moment. Fade. |
| M4 two days later | ~6 s | The van in the truck lot before dawn, windows fogged. Card. |
| M4 the viewpoint | ~75 s | Very wide from the valley side: the pull-off at first light, the van and Maya's car, mist below, town lights going out. Far profile two-shot at the railing, a metre apart. Over-shoulder shots, faces soft against the bright sky. A log truck grinds past behind them, a pause in the talk. Wide: Maya drives off; Ethan alone as the sun breaks. Card: THAT NIGHT. |
| M4 the hangar office | ~20 s | From inside the office at Lily's height: the door opens, Ethan's silhouette against the hangar lights. The minder raises her hands and backs to the wall. Lily on a chair with her backpack, seen past Ethan's legs. He kneels, his back to us, her face in the desk lamp: "I'm your Uncle Ethan. Your mom sent me." Fade. Up from black: Lily buckled in the passenger seat. |
| M4 the service gate | ~20 s | Wide: the van pulls up; Maya's car waits beyond the gate, headlights on. Cut away to the airfield behind: headlights coming. Cut back, through Maya's car window: Lily in the back seat. Low angle: Adrian's SUV slides in and he steps out, backlit by his own headlights, and speaks. Ethan steps out (cut). |
| M4 Adrian falls | ~5 s | High and far, behind Maya's car: the shot; Adrian drops out of the headlight beam. Rain. Sirens far off. |
| M4 the police and the card | ~40 s | Red and blue washing over the wet road; patrol cars arrive. Insert: the rifle on the asphalt. Ethan, hands up, in silhouette. Long lens: Maya holding Lily. Wide: Ethan and Maya speak, standing apart. The card. |
| M4 six months later | as built | GAME_STORY's final cinematic up to "They leave laughing." |
| M4 the watcher | as built | The empty driveway held; the sedan; the watcher; the phone; black 2.2 s; the title. |

### 7.4 Cinematic moments inside play

- **What they are:** 1–3 seconds each.
- **Control:** while driving, the van holds its line during the shot, then control is straight back.
  On foot, the moment happens while Ethan is in cover or still.
- **Where:** the list is in §6, marked **Moment**.
- **Mission bookends:** each mission opens on a sweeping shot of the place with its title, and ends
  on a held shot (the hook).
- **Slow motion** happens once in the whole game: the standoff (§6.4, task 12).

## 8. The phone

- **What it does:** tells the story between the action: calls, texts, the video, the leader's phone,
  Maya's phone.
- **T** opens it when there is something new (a small badge says so) and answers calls, as now.
  There is no other phone key.
- **What it shows:**
  - calls (`phone_call.gd`, built: ringing, missed, lines as subtitles);
  - messages;
  - a video player;
  - a voice memo (a waveform with its lines as subtitles; the silence shown as a flat line);
  - a document view (the lighting log);
  - a call screen for dialling a saved number (the father's, saved from the poster).
- **The two videos:**
  - the shelter camera's footage of the hit (Mission 3);
  - Lily's three-second wave (Mission 4).

  Both are short clips made from the game itself, with grain and a timestamp for the shelter
  camera, played on the phone. Making them needs one windowed capture run, with the author's OK.
- **Someone else's phone** (the leader's) opens the same way, with its own contents.

## 9. Systems

### 9.1 The camera

- **Two views,** third person (the default) and first person, on foot and in the van.
  - Tap **B** to switch.
  - The choice stays until the player changes it, and getting in or out of the van keeps it.
  - Whether it is saved between sessions is the builder's call, if a settings file exists.
- **In the van, third person:** a camera behind and a little above the van.
  - It follows with a slight lag, swings out in turns, and pulls back a little at speed.
  - The mouse looks around; after a moment the camera drifts back behind the van. F re-centres it.
  - A small speed and gear readout shows in a corner *(Claude Code's call)*.
  - The door mirrors and the reversing camera stop rendering *(Claude Code's call: GPU)*.
- **In the van, first person:** the cockpit as built, with its mirrors, gauges, dash screen and moon
  roof. No hands on the wheel (#355).
- **Hold B while driving:** a cinematic camera that cuts between roadside, low and high angles every
  few seconds. Let go to get your view back.
- **On foot, third person:** the spring-arm camera as built (`driver.gd`).
- **On foot, first person:**
  - The camera sits at Ethan's eyes with his head hidden, so his own clips are what you see
    (doors, takedowns). There is no second set of arm animations.
  - Running motion is steadied so the view doesn't bounce.
  - Arms are kept out of walls in tight rooms.
  - An aim pose raises the rifle to his eye.
- **Ethan in the van:** seated in the driver's seat, visible from outside (third person and the
  cinematic camera), hidden in the cockpit view. The seated pose built in #355 and removed may be
  reused from history without its hands-on-wheel cockpit view.
- **Lily in the van:** seated in the passenger seat in Mission 4's getaway, visible in both views.
- **Getting in and out:** the built door animation and short fade; the camera comes out of the fade
  in the player's chosen view.
- **Mission 1's glare** must still blind in third person, and the man must still appear too late to
  stop. The 2-second cockpit cut carries the impact itself.

### 9.2 Combat and stealth

- **The guards' brains:** Assignment 9's behaviour tree and suspicion meter (`game/shared/ai/`),
  for the armed men in Mission 2's escape, Mission 3's wharf, Mission 4's convoy and hangar. The
  meter gives "a glance, a shout, then gunfire".
- **Crouch:** hold **Left Ctrl**. Slower, quieter, and hidden behind low cover.
- **Takedown:**
  - **E** behind a man who hasn't noticed Ethan.
  - Ethan strikes and the man falls: two clips timed together, no paired grab. The man is knocked
    out, not killed.
  - It costs strength.
  - If a capture shows it can't look right live, it gets a one-second close cut (§7.1).
- **Weapons:** the rifle as built (C68: fire, aim, reload), from Mission 3's takedown onward.
  Ethan has no gun in Missions 1–2.
- **Shooting at the van:**
  - bullet holes appear on the body and the glass;
  - Ethan's health can drop when a shot comes through the glass;
  - at 0 he retries from the checkpoint.
- **The SUVs' pursuit (new):**
  - Mission 2's and Mission 4's SUVs follow the van along the roads, close in and shoot from the
    windows.
  - They can crash on their own (the gas station spin, the hairpins).
  - They lose a van that goes dark out of their sight.
  - It is built on the scripted SUVs (`scripted_suv`).

### 9.3 The three meters

| Meter | What it shows | Rule |
| :-- | :-- | :-- |
| Health | How hurt Ethan is | Drops when he's hit (as `hangar_encounter.gd`: 100, 20 a hit). At 0, back to the last checkpoint. |
| Stealth | How close any guard is to spotting him | The highest suspicion among guards who can see him (the built `seen_marks.gd` marks stay over the guards). Full: they open fire. |
| Strength | Ethan's stamina | Drained by sprinting and takedowns; refills while walking, faster while hidden. Low: no sprint, no takedown. |

- **Where they show:** beside the minimap, bottom left, only while they matter: on foot in danger,
  or health in a chase.
- **Who owns them:** the mission owns health and retries (as now); the guards' meters feed stealth;
  strength has one owner, the builder's choice. Nothing else writes them.

### 9.4 Places

Lively means people at work, machines running and sound, as a real place has at that hour.

| Place | Mission | State | Life in it |
| :-- | :-- | :-- | :-- |
| Lumber yard office (C36) | 1 | built | the yard light, rain on corrugated iron |
| The hill road: switchbacks, viewpoint, pass, descent | 1, 2, 4 | built | a log truck, the deer (new), wind, rain |
| The crossing and its bus shelter | 1, 2 | shelter built (`bus_stop.gd`) | new: the solar camera with its red light; the MISSING poster from Mission 2 |
| Freight depot, bay 2 | 1, 3 | built | a forklift driver, a mechanic under a work light, another driver loading, a radio, reversing beepers |
| Transfer shed, bay 9 | 2 | built | the father, a forklift and its driver, dock workers, the dock office with the poster |
| Vale Freight warehouse compound, door 3 | 2 | compound built; office block new | the booth guard, the drivers' room (coffee machine, TV), the two-floor office block, Vale's crew |
| Valley road and gas station (`town_station.gd`) | 2, 3 | built | a clerk, a man fuelling, a delivery driver smoking, the shop's radio, rain on the canopy, the payphone (C64) |
| Vale's private wharf, berth 2 (`waterfront.gd`) | 3 | built | a watchman, the leader and 5–6 different gunmen, humming reefer containers with cables and lights, a container handler, a yard tractor, a lit office cabin with a radio, lashing gear, signs, switched-off cameras, a ship at the next berth, the busy terminal across the harbour, a passing tug, a foghorn |
| Viewpoint at first light | 4 | place built; dawn new | the valley's lights going out, mist, birdsong, a log truck |
| Back lots, port rail crossing, the narrow stretch | 4 | new | a freight train (locomotive and wagons), barriers, signals, the bell |
| Airfield and hangar (`airfield.gd`) | 4 | built | the rotating beacon, edge lights, the lit windsock, a fuel truck, the PC-12, the charter pilot, airfield guards |
| The service gate | 4 | built | Maya's car, the police arriving |
| The family home (`epilogue.gd`) | 4 | built | new: a short sunlit road in its own world (§9.5) |

### 9.5 Dawn and day

- **Dawn:** the drive to the viewpoint needs a dawn sky and light on the main map, for that part
  only. It needs the author's OK (§14).
- **The playable epilogue drive:** a short sunlit road added to the epilogue's own world, so the
  night map is untouched *(Claude Code's call)*.

### 9.6 Saving

- **Four missions in a row:** `night_freight`, `the_wrong_cargo`, `dead_freight`, `last_run`.
- **Save version 3:** checkpoints per task, as the missions save now.
- **Old saves:**
  - a version 2 save inside Last Run's first half (depot, waterfront, ambush, confrontation)
    resumes in Dead Freight;
  - one past it resumes in Last Run.

## 10. Cast

| Role | Model | Missions |
| :-- | :-- | :-- |
| Ethan Cole | `driver`, `ethan` (built) | all |
| Maya | `maya` (built) | 1–4 (calls), 3, 4 |
| Lily, five | `lily` (built) | 4 |
| Adrian Vale | `adrian` (built) | 4 |
| The father (a dock worker) | `dock_worker` (built) | 2, 3 and 4 (voice) |
| The son | `pedestrian` (built) | 1, 2 (poster), 3 (video) |
| Vale's crew | `syndicate_man`, `compound_guard` (built), varied | 2, 3, 4 |
| Booth guards | `guard` (built) | 2 |
| Forklift driver | `forklift_driver` (built) | 2, depot |
| Gas station clerk, customers, mechanic, other drivers | new, free sources | 2, 3, depot |
| The charter pilot | new | 4 |
| Lily's minder (a woman) | new | 4 |
| Airfield guards | new or `compound_guard` | 4 |
| Police officers | new | 4 |
| The watcher | as built in the epilogue | 4 |

- New people come from `source_assets/rocketbox/` (not for guards, #321), Mixamo or Sketchfab CC
  BY, matching C11's detail level.
- Background people are Claude Code's call. The look of each new named role (the pilot, the minder,
  the police) is shown to the author at the end, as labelled comparison tiles.

## 11. Keeping it engaging

- **Pacing:** no more than a minute or two without something new: a call, a sight, a threat.
- **Every mission plays differently:**
  - Mission 1: the drive and the shock.
  - Mission 2: stealth and a chase.
  - Mission 3: an ambush and a firefight.
  - Mission 4: a race, a rescue and a standoff.
- **A clock wherever the story has one:** the 01:40 pickup, the SUVs behind you, the plane's
  engine.
- **Sound carries the tension:** no music on calm drives, a pulse when danger comes, silence after
  the hit. The opening drive's music returns on the last drive.

## 12. Build order (2026-12-15 to 12-20)

Each phase leaves the game playable start to finish.

- **No greybox (C51: realistic from the start):** Phase B plays the story in places that already
  exist. Each new place lands finished, one at a time, in Phase C. Until then the escape plays in
  the compound as built, and the race skips the train *(Claude Code's call)*.
- **Freeze:** if the final project still needs §3's other deliverables, the game stops changing on
  the evening of Dec 18 and the last two days go to them. Otherwise the build runs to Dec 20 (the
  author's answer, §14).

- **A. Camera (first):**
  - the third-person van camera and B;
  - first person on foot;
  - Ethan seated in the van;
  - the speed and gear readout;
  - mirrors switched by view;
  - the tests;
  - a GPU check, windowed and on power, once the camera lands.
- **B. Story spine:**
  - four missions with the new task lists, in the places that exist;
  - Mission 2's swap, fence and inspection removed;
  - `dead_freight` split out of Last Run;
  - save version 3;
  - the phone's messages and dialling;
  - every new line in place as a draft.

  At the end of B the whole story plays, plainly.
- **C. Set pieces:**
  - Mission 2's office block, escape, crouch, takedowns and meters;
  - the SUV pursuit and Mission 2's chase;
  - Mission 3's ambush as redesigned;
  - Mission 4's race, train, roadblock and decoy;
  - the standoff.
- **D. Cutscenes:** every shot list in §7.3, the 2-second hit, the phone videos (one windowed
  capture, with the author's OK).
- **E. Life and polish:**
  - people, machines and sounds in every place;
  - the moments and the slow motion;
  - hold-B, the deer;
  - dawn (with the author's OK), the epilogue drive.
- **F. Finish:**
  - every suite;
  - one GPU price run on power;
  - the author's playthrough and fixes;
  - `HANDOFF.md`.

**If time runs short, cut in this order:**
1. hold-B's cinematic camera;
2. the deer;
3. the playable epilogue drive (the built cinematic stays);
4. the slow motion;
5. extra background people;
6. moments other than the train and the floodlights.

Never cut: a story beat, the view switch, the task guidance, the ending's order.

If more must give, the author's order (2026-12-15):
1. background life: fewer extras, but each place keeps its key workers and sounds;
2. shorter cutscenes: fewer shots, every beat kept;
3. smaller set pieces: for example one chasing SUV instead of two, or fewer rooms in the office
   block.

## 13. Testing

- **New rules:** each gets a headless test that runs the real game loop, with key presses where
  the player acts, a pinned frame rate and seeded randomness. This covers:
  - the view switch and its persistence;
  - seated Ethan visible only from outside;
  - takedowns and crouch;
  - the meters;
  - the SUVs following and losing the van;
  - the train blocking the convoy;
  - the standoff's no-fire-before-the-draw rule;
  - every mission's task order and its points;
  - save version 3 and old-save mapping;
  - every cutscene's texts.
- **Tests likely to retire or change** (each in its own commit, with its reason):
  - Mission 2: `test_container_yard.gd`, `test_escape.gd`, `test_escape_route.gd`,
    `test_getaway.gd`, `test_inspection.gd`, `test_mission_two.gd`;
  - Missions 3–4: `test_last_run.gd`, `test_ambush.gd`, `test_proof.gd`, `test_convoy.gd`,
    `test_handover.gd`, `test_maya_gun_lines.gd`, `test_rescue.gd`, `test_ending.gd`,
    `test_scene_lines.gd`;
  - others: `test_save_rules.gd`, `test_guidance.gd`, `test_on_foot.gd`, `test_free_exit.gd`.

  - Assignment 9's tests (`test_ai_*`, `test_hangar.gd`) move to test-only scenes (§3).
  - Tests about the cockpit (`test_cockpit.gd`, `test_mirrors.gd`, `test_rear_camera.gd`,
    `test_shock_state.gd`) select first person at their start.

  A test that changes for a reason this design requires gets its own commit stating that reason,
  whether it is listed here or not. A test that changes for any other reason is a failure to
  explain, not to re-pin.
- **Human checks, at the end:** how it looks and feels.

## 14. Needs the author's OK

1. **New controls:** B (tap to switch view; hold in the van for the cinematic camera), Left Ctrl
   (crouch), and T also opening the phone.
2. **Ethan visible in the driver's seat from outside** (the cockpit view stays hands-free).
3. **Dawn light** on the main map for Mission 4's drive to the viewpoint.
4. **The playable epilogue drive** before the watcher (the order is unchanged).
5. **The 2-second windshield cut at the hit,** and the played ending (the call and the gun down
   instead of switching off the engine).
6. **One windowed capture run** for the phone's two videos.
7. **How to commit** the uncommitted C69/C70 work and the run-sheet fix (§3).
8. **Recording this design's decisions** as C71 onward in `docs/DESIGN_DECISIONS.md`, including the
   scope change (large interiors, SUVs that chase and shoot) and the four missions.
9. **Updating `CLAUDE.md`** for this rework (its "Current change" and "Out of scope" still describe
   Assignment 9).
10. **Whether the final project still needs** `docs/ROADMAP.md` §4's films, export, clean-clone check,
    pitch ledger and documents by Dec 20. The answer sets the freeze (§12).

## 15. Left to the builder

These are Claude Code's choices, each stated as such when made:
- distances, lags, field of view, rates and timings;
- the slow motion's factor;
- the meters' numbers and the tap/hold threshold for B;
- file and node structure;
- test names;
- where background people stand and what they do;
- sound sources (free, credited);
- shot timings within §7.3;
- the office block's exact layout within §6.2.

## 16. Still needed in the author's words

- The son's name and the photo on the poster.
- The father's name, if he has one on screen.
- Final wording of every line marked *(draft)*, and of the new lines Phase B places (the gate guard,
  the radio appeal, Lily in the van, Adrian at the gate, the convoy's men).
