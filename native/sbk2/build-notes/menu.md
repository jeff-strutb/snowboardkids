# Menus' records, actors, cutscenes

## Headers
`sbk2.h` includes `actor.h`. A menu's file includes `menu.h`, `town.h`, `shop.h` or `cutscene.h` itself (`cutscene.h` brings
`cutscene_data.h`). Old names of records and fields: `menu-renames.txt`.

## Actors (`actor.h`, `src/rider/actor.c`, `src/menu/actor_motion.c`)
- `ActorDraw` and `ActorStep` (or `ActorStepShare`) are called in every tick. What `ActorStep` answers is not 0 only in the last
  tick of a step, so a motion's end is seen once.
- An `ActorMover` is run in every tick by `ActorMotionRun`. Its frames are whole steps; its speeds are for a whole step.
- `ActorCut(actor)` in the tick an actor jumps: put to a new place, or turned half round at once. `ActorWalkTo`, `ActorTurnTo`
  and `ActorTurnInFrames` do the latter when they answer 1 or 2; who calls them cuts.
- A routine started by the table `actor_kinds` takes its task's record: `void X(Record *task)`.

## Cutscenes (`cutscene.h`)
- `CutscenePlayerUpdate` runs in every tick. A frame of the script is a whole step: its events start in the first tick, `running`
  says that the step's ticks move the actors and the camera, and the frame is counted in the last. The answer 0 (the end) is to
  be acted on in the last tick.
- `CutscenePlayer.waiting`: set by who opens a window (`CutscenePlayerWait`), cleared by the window when it closes.
- `CutscenePlayer.set` (a `Backdrop`) and `wipe` (an `Iris`) lie in the player: hand on `&player->set`, `&player->wipe`.
- The camera works out a step's move as the step begins (`*_move`) and shares it out over the ticks, so that each whole step has
  the console's place. `CAMERA RESET` calls `DrawCut` on the three views.
- The curtain: the views stay whole and two black bars lie over them (`CurtainDraw`), from the window's real edges.
- `SYS INTMODE` does nothing: it told the console to leave pictures out.

## What an event holds
`cutscene_data.h` has a record for each command, the union `CutsceneData` has them all; `CutsceneEventData(event)` gives it. A
command's routines have these types, and the tables `cutscene_groups` points at are filled by them:

    void setup(CutsceneData *data, CutscenePlayer *player, s8 slot)
    s32  edit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot)
    void start(CutsceneData *data, CutscenePlayer *player, s8 slot)
    void step(CutscenePlayer *player, s8 slot)          every tick while the track is busy
    s16  last(CutsceneData *data, CutscenePlayer *player, s8 slot)

What a command remembers from step to step is `CutsceneActor.work`, a union by command.
