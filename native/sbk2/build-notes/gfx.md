# Drawing: the commands and the display

`include/gbi.h` stands. Macros of the console's names keep their arguments, but take native pointers
(`SbkImage`, `SbkPalette`, `Mtx`, `Vtx`, `Gfx`). What a list points at is read when the list is handed
over (`MachineFrameDraw`); images, and lists and vertices of files, have to stay.

## What takes the place of what
| In the fork | Now |
|---|---|
| `gSPSegment(1..3)` | `gxModelFiles(list, shapes, pictures, paint)`: only the paint is looked at, NULL leaves the one before |
| segment 2 for the corners of the bursting boxes | `gxVertices(list, vertices)`, of the file, before the program's list |
| `gDPSetTextureImage`, `SetTile`, `LoadBlock` and the local `gDPLoadTextureBlock_8b` | `gDPLoadTextureBlock_8b` of `gbi.h`; the local one goes |
| local `G_TT_RGBA16`, `G_OBJRM_*`, `gSPObjRenderMode`, `gDPSetDepthSource`, `gSPQuad`, `gRaw`, `gImmp1` | all in `gbi.h`; the local ones go |
| `gDPSetDepthImage`, depth filled with `gDPFillRectangle` | `gxClearDepth(list, x0, y0, x1, y1)`, in dots, the lower right not in it |
| colour filled (`G_CYC_FILL`, `gDPSetFillColor`, or by the environment colour) | `gxClearColour(list, x0, y0, x1, y1, r, g, b)` |
| the iris: colour image on the depth buffer | `gxClearDepth`; `gxDepthOnly(list, 1)`; the shape's model; `gxDepthOnly(list, 0)`; the black's set-up; `gxFillRest(list, x0, y0, x1, y1)` |
| rectangles cut at the left and top edge | not needed: places may be below 0 |

Records a macro takes (each evaluates its first argument, `draw_list_end++`, that often): bind 3,
`gSPTextureRectangle` 3, `gSPMatrixOf` 2, `gxTilesOf` 2, all others 1.

## The window
Dots are the console's 320 by 240; the window reaches from `ScreenLeft()` to `ScreenRight()` and
`ScreenTop()` to `ScreenBottom()`. They hold for a whole tick.
- `ScreenShare(own, edges, &wide, &tall)`: for a view that filled its part of the screen; gives its part of
  the window. The viewport's scale times `wide`, `tall`; its middle is the middle of `edges`; the lens through
  `ScreenOpenLens(&fov, &aspect, wide, tall)`. A view that is a small window in a menu stays as it is.
- `ScreenRunning(edges)` when `PictureBuild` or a task begins with a view, `ScreenRunning(NULL)` after: `ScreenLeft()` and
  the others then tell that view's edges.
- `gxFarLimit(list, 0)` in a view of the course: nothing is cut off at the far plane. Leave the lens's far as the
  console's: the fog, the depth and the riders' three shapes count from it. `gxFarFade(list, from, to)`: triangles
  farther along the view than `from` units fade and are gone at `to`; 0, 0 for none. Both are off at a list's start.
- `MachinePictureEdges(&left, &top, &right, &bottom)` (`machine.h`): the window's edges in dots, rounded outwards.

## Between two ticks
The display draws pictures between the last two ticks, from their two lists.
- `gxViewOf(list, view)` at the start of each view.
- `gSPMatrixOf(list, m, flags, owner, part)`: every matrix that moves, the view's own too (lens, turn, place).
  A matrix with no owner is not blended. Vertices made in the tick go with the matrix they follow.
- `gxSpriteOf(list, owner, part)`: the rectangles, texture windows and colours after it. `PictureBuild` says
  `gxSpriteOf(list, node->arg, 0)` before each node it draws, so a sprite's routine says something only if
  its number of rectangles changes (a part for each), and what is not in a node of its own likewise.
- `gxTilesOf(list, owner, part, x, y, width, height)` for tiled maps. Draw one tile more at each side.
- `DrawCut(owner)`, any time in the tick: this owner jumped. A view's camera: `DrawCut(view)`.
  `DrawCutRange(start, size)`: every owner in a piece of memory (a block or a task made anew).
- An owner is any pointer that stays the same from tick to tick. Not one from `NodeAlloc`.

## For the converter
- `GX_BIND` and `GX_PALETTE` with p NULL and b `GX_OF_PAINT` take picture 0 and palette 0 of the paint's
  `PicturesFile`. `GX_VTX` with p NULL counts from `gxVertices`: a is the first one's number.
- `GX_NEARER`: a the depth in 16.16, x the slot of the vertex, p the list. The drawer takes a finer shape
  farther off when the picture has more pixels than the console's.
- Geometry modes, other modes and combiners keep the cartridge's bits. A matrix's flags have the push bit
  as written in C (`G_MTX_PUSH` 1), not as the cartridge's command holds it.
- 64 vertex slots.
- Agreed with `models.md`: a bind names its picture by pointer, with the picture's own palette; only the paint
  is chosen in play. `0B000000 00000008` in `sprite_setup_list` is `GX_NOP`: the drawer does nothing for it.

## Inside (`platform/gfx`)
- `gfx.c` keeps the last lists (8 places), `frames.c` finds what is the same in two of them, `drawer.c` runs one,
  `screen.c` has the window's shape. The game's thread never waits for a picture, nor the other way round.
- Every list starts from the same state: identity matrices, the window as scissor, smooth shading, no lights, palette
  banks and paint, the far plane cutting, no fade. Nothing is left over from the tick before.
- A depth of `gDPSetPrimDepth` counts for rectangles and triangles while `G_ZS_PRIM` is set.
- `SBK_TWEENLOG=1` says how much of each list blends; `SBK_DRAWLOG=1` writes what is drawn; `SBK_TWEEN=0` and
  `display.cfg` show each tick as it is; `SBK_SIZE=1920x1080` with `--shots` draws a window of that size without one.
