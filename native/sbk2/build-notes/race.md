# The race

## Records (`include/race.h`, `include/player.h`, `include/panels.h`)
- `SceneMemory()` gives a `Race *` in a race, whatever the course and mode. What the older files called each field stands in
  `race-renames.txt`; where a word there means two things the files are named.
- `Race.ground` is a record, not an array: `&race->ground`. `CourseFacts.light` is a `LightSource`.
- `corners` and `spots` point into a file (FILE_RACE_CORNERS): read them, never write.
- The scene holds `panel_sheet`, `things_shapes`, `things_pictures`, `corners_file` and `snapshots` until the race is over.
- How a race ends: `RACE_AGAIN` to `COINS_WON_WELL`; the scene that made it gets it as its result.
- `panels.h` is for the display only.

## The views
- Each person has a sky, a world and a panel view: `VIEW_SKIES`, `VIEW_WORLDS`, `VIEW_PANELS` plus his number, with lights and
  camera in group `VIEW_GROUP` plus his number. `VIEW_SCREEN` is one flat view over all.
- One person has the whole window, two have the upper and the lower half, three and four quarters: the first two at the left. With
  three the fourth quarter stays black, as on the console.
- The race gives edges on the console's screen (320 by 240, no border). `ViewReach` (`draw/views.c`) takes them to the window's.

## Panels
- `PanelX(player, side, x)`, `PanelY(player, side, y)`: the console's place, moved out to the view's real edge. `PANEL_SCREEN` as the
  player means the whole window. `PanelHalfWide`, `PanelHalfHigh`: how far the view reaches from its middle.
- They read what `ViewPlaceAll` last worked out, so a panel follows a new window shape one tick later.

## Time
- The scene's routines run on whole steps only. Panels and cameras move in every tick; the race's clock counts steps.
- The two kinds of demo run at `TickRateSet(1)`, from `RaceSceneInit` to `RaceSceneTakeDown`.
- A camera that jumps, and the riders at a snapshot of the intro, say `DrawCut` or `DrawCutRange`. Whoever puts a rider elsewhere at
  once does the same for him and sets `camera_reset`.

## Beware
The first routine of every course's overlay has one address on the console, so the decompilation may call it by another course's
name. In `RaceSceneMakeTasks` it was `RollerDraw` and is `LessonsLoad`.
`course/course_setup.c` had the same with `ClingingGhostDraw`.
