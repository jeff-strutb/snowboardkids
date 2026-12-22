# Backdrops: what stands behind a menu (src/menu/backdrop.c)

They cover the window from edge to edge, whatever its shape; the middle 320 by 240 dots are always the console's.

## A place with its models: the town, a room, a mountain
The record is `Backdrop` (`cutscene.h`); it lies in the scene's or a task's work and stays where it is.

    PlaceOpen(&place, kind, &view);              /* 0, or 1 for a kind without a model */
    PlaceLight(&place, lights, ambient);         /* LightSource [3], u8 [4]: also puts them on the view's group */
    PlaceDraw(&place);                           /* in every tick */
    PlaceClose(&place);

- `PlaceShow(&place, 0)` hides it with all that moves in it, 1 shows it again.
- It is drawn with the view's own lens, which `src/draw/views.c` opens to the window: nothing else is to be done.
  Give the view the whole screen (`MenuViewFullScreen`), not a part of it. What lies past the models is the
  view's clear colour: a view that shows a place in the open should clear to its fog's.
- What moves in it makes tasks of its own of kind 0 in the scene that is running: one for each of its things.

## A picture made of tiles (`TileMap`, 320 by 240)
`TileMapInit(&map, file)` as before. What it is drawn with depends on what it shows:

| It is | Drawn with |
|---|---|
| one picture (a room, a sky, a logo's ground) | `DrawAdd(view, layer, BackdropPictureDraw, &map)`: goes on past its edges mirrored, so there is no seam and things that stand before it keep their place |
| a pattern that starts over, still or sliding | `DrawAdd(view, layer, BackdropPatternDraw, &map)`: goes on past its edges from its other side, after `wrap_columns`, `wrap_rows` |
| a panel, a window of its own in the menu | `DrawAdd(view, layer, TileMapDraw, &map)`, as it was |

In a window of 4 by 3 the first is `TileMapDraw`. A picture is not moved (`map.x`, `map.y` 0), and only its
320 by 240 dots are gone on with: the files have 256 lines, the last 16 were never seen. The view they are drawn in has to be one of the whole
screen. A pattern that slides is moved in every tick (`map.x += TickPart(step)`); `DrawCut(&map)` when it jumps.

## A colour or a fill
`RectFill` and its like: from `ScreenLeft()`, `ScreenTop()` to `ScreenRight()`, `ScreenBottom()`, less the view's middle.
