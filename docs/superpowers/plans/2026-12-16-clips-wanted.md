# Clips wanted for the rework (Mixamo)

These moves have no clip in the project yet (`source_assets/mixamo/` and
`source_assets/rocketbox/Animations` were checked on 2026-12-15).

**How they come in:** the author's Adobe login. Either Claude Code downloads them through the
author's logged-in Chrome (C77), once Chrome is connected to the session, or the author downloads
them from this list.

**Names:** these are Mixamo search terms. Take the closest match by eye.

**Settings for each:** FBX for Unity (.fbx); Without Skin, except where marked; 30 frames per
second; no keyframe reduction; "In Place" ticked wherever Mixamo offers it.

**Where they go:** `source_assets/mixamo/` (kept out of Git, as now). The conversion into each
character's clips follows Assignment 7's way: as resources, never built in code.

## Ethan

| Move | Search terms | Used in |
| :-- | :-- | :-- |
| A takedown strike from behind (a forearm or elbow to the back of the head) | "Elbow Punch", "Hook Punch", "Punching" | Missions 2 and 3: takedowns |
| A crouched walk, looping | "Crouch Walk Forward" (downloaded, not converted), "Crouched Walking" | Mission 2: crouch (Left Ctrl) |
| A crouched idle | "Crouch Idle", "Crouching Idle" | Mission 2: crouch |
| Kneeling down and holding | "Stand To Kneel", "Kneeling Idle" | Mission 4: Lily's door |
| Hands up | "Standing To Surrender", "Surrender" | Mission 4: the police |
| Laying the rifle down | "Putting Down", "Picking Up" (played in reverse if needed) | Mission 4: PUT THE GUN DOWN |
| On a phone, standing | "Talking On A Cell Phone", "Phone Call" | Mission 3: the payphone |

## The guards and Vale's crew

| Move | Search terms | Used in |
| :-- | :-- | :-- |
| Knocked out, falling forward | "Knocked Out", "Falling Forward Death" | takedowns |
| Hit and falling | "Hit Reaction", "Dying" | firefights |
| Aiming from a seat, upper body | "Rifle Aiming Idle", "Sitting Shooting" | Missions 2 and 4: SUVs shooting from the windows |

## Lily

| Move | Search terms | Used in |
| :-- | :-- | :-- |
| Sitting, idle | "Sitting Idle", "Sitting" | Mission 4: the passenger seat |
| Waving (her video) | "Waving" | Mission 4: "Hi, Uncle Ethan." |

## Others (background people)

| Move | Search terms | Used in |
| :-- | :-- | :-- |
| Leaning on a counter, idle | "Leaning", "Standing Idle" | the gas station's clerk |
| Smoking, standing | "Smoking" | the gas station's delivery driver |
| Working under a vehicle or at a bench | "Mechanic", "Working On Device" | the depot's mechanic |
| Walk-around, pointing, checking | "Look Around", "Checking" | the charter pilot |

## Fallbacks if a clip can't be had

- **Takedowns:** a one-second close cut on the strike (design §7.1), with "Pushing" or "Push Stop".
- **Kneeling:** a fade on the line.
- **Hands up:** filmed from far, in silhouette.
- **Seated Lily:** "Male Sitting Pose" retargeted, or her idle frozen.
