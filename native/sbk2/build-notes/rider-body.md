# Bones, bodies, bosses and small lights

## Bones (`src/rider/bone_motion.c`)
- One record, `BoneStep` in `player.h`; `BoneMotion` is another name for it. An actor's joints and a rider's bones are both rows of it.
  `half`, `rest`, `keys` and `places` are for `bone_motion.c` alone.
- The files are `const MotionFile *`: no casts. `MotionLinksFind` gives a `const PartLink *`, `MotionKeysFind` a `const MotionKey *`.
- `MotionStepOnce`, `MotionStepRepeat`, `BoneStepOnce`, `BoneStepRepeat` and their mirrored twins are called in EVERY tick. The first tick of two shows
  the pose half way, the last one that of the step to the bit, and counts the step. A new key shows at once and stays for the rest
  of its step. Whoever calls them in one tick only gets half steps that are never counted (first tick), or whole steps (last tick).
- They give 1 in the LAST tick of a step only. A motion that is over and is still played gives 1 in every step's last tick.
- Where a motion starts again its first tick still goes towards the last key; the new round begins in the last tick.
- `MotionPart`, `BonePart` set a pose for a share: any tick, as often as wanted.

## A rider's body
- Owners of matrices: `&p->parts[n]` (the drawer takes the `Model`) and `p->shadow`. All lie in the `Player`, so `DrawCutRange(p, sizeof(Player))`
  cuts everything of him. `RiderBuildBody` cuts the parts itself in the tick in which he changes sides (`MODELS_MIRRORED`).
- `RidersFinishFrame`: settling, bodies, shadows and the way along the course in every tick; the order, the goal and the shaking on whole steps.
- Blinking goes by `frame_counter & 1`. The board's sounds are asked for in every tick, its snow is made on whole steps.
- `rider_shades` is a row of `RiderShade` (`player.h`).

## Puffs, rings, lights, marks
- The makers do not look at the tick: call them once a step. `RiderPuffMakeGround` leaves out every other step by itself.
- Speeds handed to `ShotTrailMake`, `BoardSprayMake`, `LongPuffsMake` are those of a whole step.
- `GrowingMarkShow` and `GrowingMarkShowAs` take an `Actor *`; the mark goes with its `PART_BOARD`. The time is in steps.

## Bosses
- What the three share is in `boss_stance.c` (`BossPutAtStart` to `BossShadowPlace`). They keep to `rider.md`: hits, states and shots on whole steps,
  steering, moving and touching in every tick.
- `CourseBossThrown` looks at the start of the step whether he is on the ground: one who is hit there makes one small hop, as on the console.
- `TwoFormBossChange` cuts everything of him. L on the second pad still gives him the second form, as on the console.
- In every tick `stance`, `whole`, `parts[].at`, the balls and the target in `Race.targets` are made anew in the boss's Run. The matrices stand at
  `heading.t`, where he was settled last (as on the console); they are made again at his new place in `RidersFinishFrame`. `target.at` is `place` itself.
- Only the turret boss reads a pad, and only when a player rides him: `buttons_pressed` is given in a step's first tick and 0 in the others.
