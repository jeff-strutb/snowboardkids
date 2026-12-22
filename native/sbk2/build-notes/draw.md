# The drawing: what the others call

`include/draw.h` has every shared record of it; `sbk2.h` includes it. The records' old names and
fields are in `draw-renames.txt`. `DrawAdd`, `TaskStart` and their like are macros that take a routine
with a record of its own; the files that define them say `#define SBK_RAW_NAMES` before `sbk2.h`.

## Ticks
- `PictureBuild()` runs once at the end of every tick. Whatever is to be seen has to be handed to `DrawAdd` in every
  tick, whole step or not. Each entry is then drawn once a tick (`DrawAddToGroup` makes one for each view of the group),
  while its view has a part of the window and the display list has room.
- `SpriteAdvance`, the puffs, the twin flashes and the iris are called in every tick and count whole steps by themselves.
- What blinks goes by `frame_counter` (whole steps), not by `frame_made` (pictures).

## Views, in a window of any shape
- Places stay those of the console's screen. A view that reached the screen's edge reaches the window's;
  its lens is widened with it (`View.wide`, `View.tall`).
- `ViewFromLeft/Right(number, x)`, `ViewFromTop/Bottom(number, y)`: the place that stands as far from the view's real edge as
  it did from the console's. `number` is the view's, 0xFFFF for the whole screen.
- While something is drawn, `ScreenLeft/Top/Right/Bottom` and `clip_edges` are the edges of the view that is drawn.
- `PlaceTooFar(at)`: whether to draw; four times as far as the console, with a fade on the way.
  `PlaceWasTooFar(at)`: the console's own limit, for what the game goes by (coins that come back).
  Both ask about the view being drawn, so only draw routines may call them.

## Between two ticks (owner and part)
- `DrawAdd`'s record is the owner of what its routine draws. A routine that loads matrices uses
  `gSPMatrixOf(list, m, flags, DrawOwner(record), part)`; `DrawOwner` gives NULL for what lies in `NodeAlloc`'s memory.
- `gSPMatrixFacing(list)` turns what follows to the viewer.
- A thing that jumps: `DrawCut(owner)`.

## Pictures
- `SheetFindPicture(const SpriteSheet *, number, FoundPicture *)`, `SheetFindRecolored` with a palette of choice.
- `SheetSpriteBegin()`, then `SheetSpriteBind(sheet, picture, palette)`: sets up and binds for rectangles of one's own.
  `SheetPalette(sheet, picture, number)` counts from 0; `PALETTE_WHITE` is the white one.
- `WorldPictureSetFrame(WorldPicture *, sheet, number)`; `WorldPictureShow` and its like forget the matrix, the draw makes it.
- `PaletteTint` holds a copy of the sheet with one more palette, `TINTED`. Sprites in that palette must have
  `&tint->sheet` as their sheet, not the file's: the file's has no such palette, and the picture's own is taken.
- `TileMapDraw` is the plain window of a map. `src/menu/backdrop.c` draws those that cover the whole window.

## Texts
- `LettersWrite`, `LettersWritePlain`, `LettersWriteStart`: `const SpriteSheet *`, `const u16 *`.
- `SmallLettersSet(const SpriteSheet *)`, `SmallLettersShow(x, y, palette, const char *, view, layer)`; records are `Label`.
- `MessageFileLoad(number)` gives a `const MessageFile *`, `MessageFind(file, group, number)` a `const u16 *`.

## Sprites in the world, puffs, flashes, iris
- `SpriteOpen`, `SpritePlay`, `SpriteAdvance`, `SpriteDraw...`, `SpriteClose`: `WorldSprite *`. `SpriteSheetLoad(kind)` gives a
  `const SpriteSheet *`.
- `PuffMake`, `PuffMakeOn`: `Actor *`, `const Vec3i *` for the place from it. The actor has to outlive the puff.
- `TwinFlashMake`, `TwinGlowMake`: `const Vec3i *`. `FlashSheetLoad`/`Free`, `FlashCornersLoad`/`Free` keep the files loaded ahead.
- `Iris` begins with its `View`. Its times are in steps, and it ends where the console's did. At full size the opening
  covers the whole view, whatever the window's shape.

## Gone
`PictureDone`, `PictureSend`, `PictureSendWaiting`, `PictureRateSet`, `framebuffers`, `framebuffer_now`, `depth_buffer`, the segments, the
`clip_left`, `clip_top` and `clip_middle_x` kind of names (`clip_edges.left`, `clip_middle.x`).
