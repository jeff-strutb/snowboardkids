/* functions.h: every function of the game, once, as it is defined.
 * Written by tools/fork.py --protos from the definitions in src; do not edit.
 * A record of a file's own is named by its tag. */
#ifndef SBK_FUNCTIONS_H
#define SBK_FUNCTIONS_H

struct AnswerWindow;
struct BackModel;
struct Backdrop;
struct Background;
struct BigWheel;
struct Blast;
struct BoardPrice;
struct Boards;
struct Boulder;
struct BoulderMaker;
struct BoxPiece;
struct Bumper;
struct Burst;
struct ButtonRow;
struct BuyConfirm;
struct Caption;
struct Channel;
struct ChoiceMark;
struct ChosenMarks;
struct Coins;
struct CoinsBanner;
struct ColorList;
struct ColorPicture;
struct ColorSparks;
struct ContinueWindow;
struct CourseBoard;
struct CourseCursor;
struct CourseModels;
struct CourseNames;
struct CoursePart;
struct CoursePicture;
struct CourseSign;
struct CourseText;
struct EndBoard;
struct EndRider;
struct FaceRow;
struct FaceStep;
struct FanField;
struct FanScreen;
struct Figure;
struct FirstPanel;
struct Flake;
struct Flash;
struct FrontRider;
struct Gate;
struct GateSign;
struct Glints;
struct HeldItem;
struct Helicopter;
struct HelpBox;
struct HitScreen;
struct IceBlock;
struct ItemBox;
struct ItemFlash;
struct ItemGuide;
struct ItemPage;
struct JumpMark;
struct LapScreen;
struct LapSign;
struct LastPanel;
struct Leaper;
struct LessonName;
struct LiftSeat;
struct LostFan;
struct MapViewer;
struct Mark;
struct MenuCursor;
struct MenuEntries;
struct MenuScenery;
struct MerryGoRound;
struct MidPanel;
struct ModeBoard;
struct ModeCursor;
struct ModeFirstPicture;
struct ModeNames;
struct ModePart;
struct ModePicture;
struct NoteList;
struct NoticeWindow;
struct OverheadMark;
struct PairMark;
struct PakAnswers;
struct PakPanels;
struct PakResults;
struct Pan;
struct Panel;
struct Parachute;
struct Penguin;
struct PictureViewer;
struct Piece;
struct PlacePicture;
struct PlacedModels;
struct PlayerHand;
struct PlayerLine;
struct PlayerSetup;
struct PlayerWindows;
struct PrizeScreen;
struct Puff;
struct QuestionBox;
struct RatFace;
struct RecordBanner;
struct ReturnPicture;
struct ReverseSign;
struct RewardLine;
struct RiderBox;
struct RiderFacts;
struct RiderMark;
struct RiderPanels;
struct Rock;
struct RowRider;
struct RumbleWindow;
struct SaveCard;
struct SaveChoices;
struct SaveFoot;
struct SaveTitle;
struct SaveWords;
struct Scenery;
struct Shell;
struct ShopRider;
struct Shot;
struct SkillGameNames;
struct Slab;
struct Smoke;
struct Snowfall;
struct Song;
struct SpaceCount;
struct Speck;
struct StaffRoll;
struct StandingSprites;
struct Standings;
struct Star;
struct StartSign;
struct StartSignal;
struct StickStep;
struct Strip;
struct SureWindow;
struct TargetField;
struct TargetShot;
struct TextWindow;
struct Thrower;
struct TippingDisc;
struct Title;
struct TitleChoices;
struct TitleShine;
struct Track;
struct TrackDrawer;
struct TrickScreen;
struct Twinkle;
struct Voice;
struct Water;
struct Wave;
struct WaveBankFile;

/* course/blinking_boards.c */
void BlinkingBoardsDraw(struct Boards *o);
void BlinkingBoardsUpdate(struct Boards *o);
void BlinkingBoardsInit(struct Boards *o);

/* course/boulder.c */
void BoulderDraw(struct Boulder *o);
void BoulderFly(struct Boulder *o);
void BoulderInit(struct Boulder *o);
void BoulderMake(s32 x, s32 y, s32 z, s16 turn, s16 node);
void BoulderMakerUpdate(struct BoulderMaker *o);

/* course/bumper.c */
void BumperDraw(struct Bumper *o);
void BumperUpdate(struct Bumper *o);
void BumperInit(struct Bumper *o);

/* course/coins.c */
void CoinsDraw(struct Coins *o);
void CoinsUpdate(struct Coins *o);
void CoinsReset(struct Coins *o);
void CoinsInit(struct Coins *o);

/* course/course_files.c */
void CourseLoadFiles(void);
void CourseLoadRiders(void);

/* course/course_models.c */
void CourseModelsDraw(struct CourseModels *o);
void CourseModelsUpdate(struct CourseModels *o);
void CourseModelsInit(struct CourseModels *o);

/* course/course_objects.c */
void CourseMakeObjects(void);

/* course/gate.c */
void GateDraw(struct Gate *o);
void GateShut(struct Gate *o);
void GateOpen(struct Gate *o);
void GateWait(struct Gate *o);
void GateInit(struct Gate *o);

/* course/gate_sign.c */
void GateSignDraw(struct GateSign *o);
void GateSignUpdate(struct GateSign *o);
void GateSignInit(struct GateSign *o);

/* course/goal_gate.c */
void GoalGateDraw(struct Gate *o);
void GoalGateUpdate(struct Gate *o);
void GoalGateInit(struct Gate *o);

/* course/ground_cells.c */
void GroundInit(void);
s32 GroundCellFind(s32 cell, s32 x, s32 z);
s32 GroundCellSearch(s32 x, s32 z);
void WallPushSpeed(s32 *speed_x, s32 *speed_z, s32 radius);
void GroundKindWallsPush(s32 cell, s32 x, s32 z, s32 radius, s8 wall, s32 *out_x, s32 *out_z, s32 *speed_x, s32 *speed_z);
void GroundWallsPushSpeed(s32 cell, s32 x, s32 z, s32 radius, s32 *out_x, s32 *out_z, s32 *speed_x, s32 *speed_z);
void WallPush(s32 radius);
void GroundWallsPush(s32 cell, s32 x, s32 z, s32 radius, s32 *out_x, s32 *out_z);
s32 GroundHeight(s32 cell, s32 x, s32 z);
s32 GroundKind(s32 cell, s32 x, s32 z);

/* course/helicopter.c */
void HelicopterDraw(struct Helicopter *o);
void HelicopterEaseRotor(struct Helicopter *o, s16 wanted);
void HelicopterEaseClimb(struct Helicopter *o, s32 wanted);
void HelicopterEaseSpeed(struct Helicopter *o, s32 wanted);
void HelicopterEaseTurn(struct Helicopter *o, s16 wanted);
void HelicopterMove(struct Helicopter *o);
void HelicopterThreeFlyThird(struct Helicopter *o);
void HelicopterThreeAwaitThird(struct Helicopter *o);
void HelicopterThreeFlySecond(struct Helicopter *o);
void HelicopterThreeAwaitSecond(struct Helicopter *o);
void HelicopterThreeFlyOn(struct Helicopter *o);
void HelicopterThreeFlyTurn(struct Helicopter *o);
void HelicopterThreeTakeOff(struct Helicopter *o);
void HelicopterThreeStand(struct Helicopter *o);
void HelicopterThreeInit(struct Helicopter *o);
void HelicopterSixFly(struct Helicopter *o);
void HelicopterSixPlaceInAir(struct Helicopter *o);
void HelicopterSixStandFast(struct Helicopter *o);
void HelicopterSixPlaceAgain(struct Helicopter *o);
void HelicopterSixStandSlow(struct Helicopter *o);
void HelicopterSixInit(struct Helicopter *o);
void HelicopterInit(struct Helicopter *o);

/* course/item_box.c */
void ItemBoxDraw(struct ItemBox *o);
void ItemBoxDrawSign(struct ItemBox *o);
void ItemBoxDrawRising(struct ItemBox *o);
void ItemBoxRise(struct ItemBox *o);
void ItemBoxSignHop(struct ItemBox *o);
void ItemBoxSignFall(struct ItemBox *o);
void ItemBoxWait(struct ItemBox *o);
void ItemBoxInit(struct ItemBox *o);

/* course/item_box_pieces.c */
void BoxPieceDraw(struct BoxPiece *o);
void BoxPieceFly(struct BoxPiece *o);
void BoxPieceInit(struct BoxPiece *o);
void BoxPieceMake(s32 x, s32 y, s32 z, s16 turn, s16 piece);

/* course/leaping_sprite.c */
void LeapingSpriteDraw(struct Leaper *o);
void LeapingSpriteFly(struct Leaper *o);
void LeapingSpriteWait(struct Leaper *o);
void LeapingSpriteInit(struct Leaper *o);

/* course/lift_seat.c */
void LiftSeatDrawComing(struct LiftSeat *o);
void LiftSeatComingDepart(struct LiftSeat *o);
void LiftSeatComingApproach(struct LiftSeat *o);
void LiftSeatComingInit(struct LiftSeat *o);
void LiftSeatDrawLeaving(struct LiftSeat *o);
void LiftSeatLeavingDepart(struct LiftSeat *o);
void LiftSeatLeavingCurve(struct LiftSeat *o);
void LiftSeatLeavingPass(struct LiftSeat *o);
void LiftSeatLeavingInit(struct LiftSeat *o);

/* course/merry_go_round.c */
void MerryGoRoundDraw(struct MerryGoRound *o);
void MerryGoRoundUpdate(struct MerryGoRound *o);
void MerryGoRoundInit(struct MerryGoRound *o);

/* course/park_rides.c */
void BigWheelDraw(struct BigWheel *o);
void BigWheelUpdate(struct BigWheel *o);
void BigWheelInit(struct BigWheel *o);
void TippingDiscDraw(struct TippingDisc *o);
void TippingDiscUpdate(struct TippingDisc *o);
void TippingDiscInit(struct TippingDisc *o);

/* course/penguin.c */
void PenguinDraw(struct Penguin *o);
void PenguinWalk(struct Penguin *o);
void PenguinInit(struct Penguin *o);
void PenguinMake(s16 node, s32 x0, s32 z0, s32 x1, s32 z1);

/* course/placed_models.c */
void PlacedModelsDraw(struct PlacedModels *o);
void PlacedModelsUpdate(struct PlacedModels *o);
void PlacedModelsInit(struct PlacedModels *o);

/* course/scenery.c */
void SceneryDrawGround(struct Scenery *o);
void SceneryDrawSky(struct Scenery *o);
void SceneryUpdate(struct Scenery *o);
void SceneryInit(struct Scenery *o);

/* course/scrolling_strip.c */
void ScrollingStripDraw(struct Strip *o);
void ScrollingStripUpdate(struct Strip *o);
void ScrollingStripInit(struct Strip *o);

/* course/segment_place.c */
s32 SegmentAlongGet(s32 at, s32 x, s32 z);
void SegmentCornerGet(s32 at, s32 *x, s32 *y, s32 *z, s16 *angle);
void SegmentAimFind(s32 at, s32 x, s32 z, s32 *out_x, s32 *out_z, s32 line, s32 side);
void SegmentEntryFind(s32 at, s32 *x, s32 *z, s32 line);
s32 SegmentNextGet(s32 at);

/* course/slab.c */
void SlabDraw(struct Slab *o);
void SlabTouchRider(Player *player, struct Slab *o);
void SlabUpdate(struct Slab *o);
void SlabInit(struct Slab *o);

/* course/snow_tracks.c */
s32 GroundSprayKind(s32 ground);
void SnowTrackUpdate(struct Track *o);
void SnowTrackInit(struct Track *o);
void SnowTrackMake(Vec3i *a, Vec3i *b, Vec3i *old_a, Vec3i *old_b, s32 unused_arg, s16 ground);

/* course/snowfall.c */
void SnowfallDraw(struct Snowfall *o);
void SnowfallUpdate(struct Snowfall *o);
void SnowfallInit(struct Snowfall *o);

/* course/speed_fans.c */
void CourseFansDraw(struct FanField *o);
void CourseFansUpdate(struct FanField *o);
void CourseFansReset(struct FanField *o);
void CourseFansInit(struct FanField *o);

/* course/standing_sprites.c */
void StandingSpritesDraw(struct StandingSprites *o);
void StandingSpritesUpdate(struct StandingSprites *o);
void StandingSpritesInit(struct StandingSprites *o);

/* course/still_boards.c */
void StillBoardsDraw(struct Boards *o);
void StillBoardsUpdate(struct Boards *o);
void StillBoardsInit(struct Boards *o);

/* course/swaying_snowman.c */
void SwayingSnowmanDraw(struct Thrower *o);
void SwayingSnowmanUpdate(struct Thrower *o);
void SwayingSnowmanInit(struct Thrower *o);
void SwayingSnowmanMake(s16 node, s32 x, s32 z, s16 facing);

/* course/target_snowmen.c */
void TargetSnowmenDraw(struct TargetField *o);
void TargetSnowmenUpdate(struct TargetField *o);
void TargetSnowmenReset(struct TargetField *o);
void TargetSnowmenInit(struct TargetField *o);

/* course/track_draw.c */
void SnowTracksDraw(struct TrackDrawer *o);
void SnowTracksUpdate(struct TrackDrawer *o);
void SnowTracksInit(struct TrackDrawer *o);

/* course/water.c */
void WaterDraw(struct Water *o);
void WaterUpdate(struct Water *o);
void WaterInit(struct Water *o);

/* draw/controls_page.c */
void ControlsPageWrite(void);
s32 ControlsPageRun(void);
s32 ControlsPageOpen(void);
void NoticeDraw(const char *text);

/* draw/draw_queue.c */
void DrawQueueEmpty(void);
void *DrawQueueAlloc(u32 size);
void DrawQueueAdd(DrawNote **list, void (*draw)(void *), void *arg);
void DrawQueueRun(DrawNote **list);

/* draw/frame_build.c */
void FrameWriteScene(void);
void DrawListsEmpty(void);
void FrameSetUp(void);
void FogSetThin(u8 red, u8 green, u8 blue);
void FogSetThick(u8 red, u8 green, u8 blue);
void FogWrite(void);
void FrameBuild(void);

/* draw/in_sight.c */
s32 ViewAnyNear(Vec3i *at);
s32 ViewDrawsPoint(Vec3i *at);

/* draw/matrices.c */
void MatrixHeapBegin(s32 frame);
void *MatrixHeapAlloc(u32 size);
Mtx *MatrixCopy(const Mtx *from);
void MatrixSetPlace(Mtx *out, const Vec3i *at);
void MatrixSetTurn(Mtx *out, const Xform *from);
void MatrixSetPlaceFromXform(const Xform *from, Mtx *out);
void MatrixFromXform(const Xform *from, Mtx *out);
Mtx *MatrixMake(const Xform *from);
Mtx *MatrixMakeTurn(const Xform *from);
Mtx *MatrixMakePlace(const Xform *from);
void XformQuarter(Xform *at);

/* draw/menu_room.c */
void MenuZoomFor(void (*draw)(void *));
void MenuZoomBegin(void (*draw)(void *));
void MenuZoomEnd(void);
void MenuAnswersBegin(s32 left, s32 width, s32 x, s32 y, s32 w, s32 pitch);
void MenuAnswersEnd(void);
void MenuLineBegin(s32 x, s32 y, s32 w, s32 h);
void MenuZoomPlace(s32 *x, s32 *y, s32 *w, s32 *h);
void MenuPieceBegin(s32 x, s32 y, s32 k, s32 to_x, s32 to_y);
void MenuPieceEnd(void);

/* draw/orbit_view.c */
void OrbitViewPlace(void);
void OrbitViewRun(void);
void OrbitViewPlaceShifted(void);
void OrbitViewRunShifted(void);

/* draw/screen_effects.c */
void ScreenFillRectangle(s16 left, s16 top, s16 right, s16 bottom, s16 red, s16 green, s16 blue);
s32 ScreenDarkStep(s32 level, s16 step, u8 darker);
void PictureCrossfadeDraw(s16 x, s16 y, const SpriteSheet *sheet, u16 first, u16 second, u8 amount);

/* draw/screen_views.c */
void ViewsReset(void);
void ViewClose(s32 number);
void ViewOpen(s32 number, s32 x, s32 y, u16 width, u16 height, u16 port_width, u16 port_height, f32 aspect);
void ViewOpenWithAngle(s32 number, s32 x, s32 y, u16 width, u16 height, u16 port_width, u16 port_height, f32 aspect, s16 fov, s32 far);
void ViewOpenNear(s32 number, s32 x, s32 y, u16 width, u16 height, u16 port_width, u16 port_height, f32 aspect);
void ViewOpenFar(s32 number, s32 x, s32 y, u16 width, u16 height, u16 port_width, u16 port_height, f32 aspect);
void ViewSetColor(s32 number, s32 red, s32 green, s32 blue);
void ViewMark(s32 number);

/* draw/sheet_sprite.c */
void SheetSpriteDrawPartOld(s16 x, s16 y, const SpriteSheet *sheet, u16 index, u16 scale_x, u16 scale_y, u8 part_x, u8 part_y, u8 width, u8 height);
void SheetSpriteDraw(s16 x, s16 y, const SpriteSheet *sheet, u16 index, u16 scale_x, u16 scale_y, u8 flip, u8 palette);
void SheetSpriteDrawInWindow(s16 x, s16 y, const SpriteSheet *sheet, u16 index, u16 scale_x, u16 scale_y, u8 flip, u8 palette, s16 left, s16 top, s16 right, s16 bottom);
void SheetSpriteDrawLit(s16 x, s16 y, const SpriteSheet *sheet, u16 index, u16 scale_x, u16 scale_y, u8 flip, u16 bright, u8 palette);
void SheetSpriteDrawLitInWindow(s16 x, s16 y, const SpriteSheet *sheet, u16 index, u16 scale_x, u16 scale_y, u8 flip, u16 bright, u8 palette, s16 left, s16 top, s16 right, s16 bottom);
void SheetSpriteDrawHalfLit(s16 x, s16 y, const SpriteSheet *sheet, u16 index, u16 bright);
void SheetSpriteDrawPart(s16 x, s16 y, const SpriteSheet *sheet, u16 index, u8 part_x, u8 part_y, u8 width, u8 height, u16 scale_x, u16 scale_y);
void SheetSpriteDrawFine(s16 x, s16 y, const SpriteSheet *sheet, u16 index, u16 scale_x, u16 scale_y, u8 flip);
void SheetSpriteDrawFull(s16 x, s16 y, const SpriteSheet *sheet, u16 index, u16 flip, u16 bright);
void SheetSpriteDrawFullInWindow(s16 x, s16 y, const SpriteSheet *sheet, u16 index, u16 flip, u16 bright, s16 half_width, s16 half_height);

/* draw/small_letters.c */
void SmallLetterCell(s16 x, s16 y, u16 column, u16 row, u16 palette);
void SmallLettersBegin(void);
void SmallLetterDraw(s16 x, s16 y, u8 ch, u16 palette);
void SmallLettersWrite(s16 x, s16 y, const u8 *letters, u16 palette);

/* draw/sprite.c */
void SpriteDraw(s16 x, s16 y, const SpriteSheet *sheet, u16 index);
void SpriteDrawGlowing(s16 x, s16 y, const SpriteSheet *sheet, u16 index);
void SpriteDrawDark(s16 x, s16 y, const SpriteSheet *sheet, u16 index);
void BoxFill(s16 x, s16 y, s16 width, s16 height, u8 red, u8 green, u8 blue);
void SpriteDrawFullPalette(s16 x, s16 y, const SpriteSheet *sheet, u16 index);
void SpriteDrawRecoloured(s16 x, s16 y, const SpriteSheet *sheet, u16 index, u16 palette);
void SpriteDrawShrunk(s16 x, s16 y, const SpriteSheet *sheet, u16 index, u16 scale);
void SpriteDrawShrunkRecoloured(s16 x, s16 y, const SpriteSheet *sheet, u16 index, u16 palette, u16 scale);

/* draw/sprite_sheet.c */
void SpriteFind(const SpriteSheet *sheet, u16 index, const SbkImage **image, const SbkPalette **palette);
void SpriteFindRecoloured(const SpriteSheet *sheet, u16 index, u16 colours, const SbkImage **image, const SbkPalette **palette);
void SpriteFindSized(const SpriteSheet *sheet, u16 index, const SbkImage **image, const SbkPalette **palette, s16 *width, s16 *height);
const SbkPalette *PaletteLit(const SbkPalette *from, u16 bright);

/* draw/text.c */
void TextDrawAlphabet(s16 x, s16 y, const u16 *text, u8 small, u16 bright, u16 alphabet);
void TextDraw(s16 x, s16 y, const u16 *text, u8 small, u16 bright);
void TextLetterDraw(s16 x, s16 y, u16 letter, u8 small, u16 bright, u16 alphabet);
void TextDrawAlphabetColour(s16 x, s16 y, const u16 *text, u8 small, u16 bright, u16 palette, u16 alphabet);
void TextDrawColour(s16 x, s16 y, const u16 *text, u8 small, u16 bright, u16 palette);
void TextLetterDrawColour(s16 x, s16 y, u16 letter, u8 small, u16 bright, u16 palette, u16 alphabet);
void AsciiLetterDraw(s16 x, s16 y, u16 texel_x, u16 texel_y, u16 palette, u16 bright);
void AsciiTextDraw(s16 x, s16 y, const u8 *text, u16 palette, u16 bright);

/* draw/text_buttons.c */
const u16 *TextWithButtons(const u16 *text, s32 width, s32 most);
const u16 *TextForFingers(const u16 *text, const char *words, s32 width, s32 most);
void GoOnDraw(s16 x, s16 y, const SpriteSheet *sheet, u16 button, s32 second);

/* draw/tile_map.c */
void MapViewerInit(struct MapViewer *o);
void MapViewerUpdate(struct MapViewer *o);
void MapViewerDraw(TileMap *map);
void MapViewerNothing(void);
void TileMapDraw(TileMap *map, u8 full_palette, s16 columns, s16 rows);
void TileMapDrawBetween(TileMap *map, u8 full_palette, s16 columns, s16 rows, s32 more_x, s32 more_y);

/* math/direction.c */
s16 DirectionOfLine(s32 x, s32 z);
s16 DirectionBetween(s32 from_x, s32 from_z, s32 to_x, s32 to_z);

/* math/perspective.c */
void PerspectiveMake(Mtx *out, f32 height, f32 aspect, f32 nearest, f32 farthest, f32 scale);

/* math/random.c */
s32 RandomDraw(void);
s32 RandomDrawCourse(void);
void RandomRestartCourse(void);
s32 RandomDrawRider(Player *player);
void RandomRestart(void);

/* math/sine.c */
f32 SineOf(f32 angle);
f32 CosineOf(f32 angle);

/* math/turns.c */
void XformClear(Xform *out);
s16 Sine(s16 angle);
s16 Cosine(s16 angle);
void TurnX(Xform *out, s16 angle);
void TurnY(Xform *out, s16 angle);
void TurnZ(Xform *out, s16 angle);
void TurnJoin(Xform *a, Xform *b, Xform *out);
void TurnXYZ(Xform *out, s16 x, s16 y, s16 z);
void TurnXY(Xform *out, s16 x, s16 y);
void TurnZX(Xform *out, s16 x, s16 z);
void TurnXZ(Xform *out, s16 x, s16 z);
void TurnZY(Xform *out, s16 y, s16 z);
void TurnZXY(Xform *out, s16 x, s16 y, s16 z);
void TurnYZX(Xform *out, s16 x, s16 y, s16 z);
void TurnZYX(Xform *out, s16 x, s16 y, s16 z);
void TurnXZY(Xform *out, s16 x, s16 y, s16 z);
void TurnYX(Xform *out, s16 x, s16 y);
void TurnPoint(Xform *turn, Vec3i *in, Vec3i *out);
void XformJoin(Xform *a, Xform *b, Xform *out);
void XformJoinPlace(Xform *a, Xform *b, Xform *out);
s32 SquareRoot(u64 number);

/* menu/board_banner.c */
void BoardBannerDraw(Object *arg);
void BoardBannerUpdate(Object *arg);
void BoardBannerInit(Object *arg);

/* menu/board_cursor.c */
void BoardCursorDraw(Object *arg);
void BoardCursorUpdate(Object *arg);
void BoardCursorInit(Object *arg);

/* menu/board_done_signs.c */
void BoardDoneSignsDraw(Object *arg);
void BoardDoneSignsUpdate(Object *arg);
void BoardDoneSignsInit(Object *arg);
void BoardMenuPartEnded(s32 part);

/* menu/board_label.c */
void BoardLabelDraw(Object *arg);
void BoardLabelUpdate(Object *arg);
void BoardLabelInit(Object *arg);

/* menu/board_levels.c */
void BoardLevelsDraw(Object *arg);
void BoardLevelsReturn(Object *arg);
void BoardLevelsLeave(Object *arg);
void BoardLevelsEnd(Object *arg);
void BoardLevelsUpdate(Object *arg);
void BoardLevelsInit(Object *arg);

/* menu/board_list.c */
void BoardListDraw(Object *arg);
void BoardListUpdate(Object *arg);
void BoardListInit(Object *arg);

/* menu/board_models.c */
void BoardModelsDraw(Object *arg);
void BoardModelsUpdate(Object *arg);
void BoardModelsInit(Object *arg);
void BoardNextModelsDraw(Object *arg);
void BoardNextModelsUpdate(Object *arg);
void BoardNextModelsInit(Object *arg);

/* menu/board_select.c */
s32 BoardDesignHad(s32 player, s32 board);
void BoardSelectSetup(void);
void BoardSelectRun(void);
void BoardSelectLeave(void);

/* menu/board_shop.c */
void ShopOpen(void);
void ShopEntriesRun(void);
void ShopListOpen(void);
void ShopListRun(void);
void ShopBuyAsk(void);
void ShopPaintLevelRun(void);
void ShopPaintOpen(void);
void ShopPaintRun(void);
void ShopPaintTurnPage(void);
void ShopPaintBack(void);
void ShopPaintLeave(void);
void ShopPaintBoard(void);
void ShopPaintReveal(void);
void ShopFadeOut(void);

/* menu/board_stats.c */
void BoardStatsDraw(Object *arg);
void BoardStatsUpdate(Object *arg);
void BoardStatsInit(Object *arg);

/* menu/board_text.c */
void BoardTextDraw(Object *arg);
void BoardTextUpdate(Object *arg);
void BoardTextInit(Object *arg);

/* menu/continue_screen.c */
void ContinueScreenOpen(void);
void ContinueScreenRun(void);
void ContinueScreenFadeOut(void);

/* menu/continue_window.c */
void ContinueWindowDraw(struct ContinueWindow *self);
void ContinueWindowRun(struct ContinueWindow *self);
void ContinueWindowInit(struct ContinueWindow *self);

/* menu/corner_marks.c */
void CornerMarksDraw(Object *o);
void CornerMarksUpdate(Object *o);
void CornerMarksInit(Object *o);

/* menu/course_names.c */
void CourseNamesDraw(Object *object);
void CourseNamesUpdate(Object *object);
void CourseNamesInit(struct CourseNames *o);

/* menu/course_panel.c */
void CourseCursorDraw(struct CourseCursor *o);
void CourseCursorUpdate(Object *arg);
void CourseCursorInit(struct CourseCursor *o);
void CourseHeadingDraw(struct CoursePart *o);
void CourseHeadingUpdate(struct CoursePart *o);
void CourseHeadingInit(struct CoursePart *o);
void CourseFactsDraw(struct CoursePart *o);
void CourseFactsUpdate(struct CoursePart *o);
void CourseFactsInit(struct CoursePart *o);
void CoursePrizesDraw(struct CourseBoard *o);
void CoursePrizesUpdate(struct CourseBoard *o);
void CoursePrizesInit(struct CourseBoard *o);
void CourseBoardDraw(struct CourseBoard *o);
void CourseBoardUpdate(struct CourseBoard *o);
void CourseBoardInit(struct CourseBoard *o);
void SkillCourseBoardDraw(struct CourseBoard *o);
void SkillCourseBoardUpdate(struct CourseBoard *o);
void SkillCourseBoardInit(struct CourseBoard *o);
void CourseTextDraw(struct CourseText *o);
void CourseTextUpdate(Object *arg);

/* menu/course_pictures.c */
void CoursePictureFirstDraw(Object *object);
void CoursePictureFirstUpdate(struct CoursePicture *o);
void CoursePictureFirstInit(struct CoursePicture *o);
void CoursePictureSecondDraw(struct CoursePicture *o);
void CoursePictureSecondUpdate(struct CoursePicture *o);
void CoursePictureSecondInit(struct CoursePicture *o);
void CoursePictureThirdDraw(struct CoursePicture *o);
void CoursePictureThirdUpdate(struct CoursePicture *o);
void CoursePictureThirdInit(struct CoursePicture *o);
void CoursePictureFourthDraw(struct CoursePicture *o);
void CoursePictureFourthUpdate(struct CoursePicture *o);
void CoursePictureFourthInit(struct CoursePicture *o);
void CoursePictureFifthDraw(struct CoursePicture *o);
void CoursePictureFifthUpdate(struct CoursePicture *o);
void CoursePictureFifthInit(struct CoursePicture *o);
void CoursePictureSixthDraw(struct CoursePicture *o);
void CoursePictureSixthUpdate(struct CoursePicture *o);
void CoursePictureSixthInit(struct CoursePicture *o);
void CoursePictureSeventhDraw(struct CoursePicture *o);
void CoursePictureSeventhUpdate(struct CoursePicture *o);
void CoursePictureSeventhInit(struct CoursePicture *o);
void CoursePictureEighthDraw(struct CoursePicture *o);
void CoursePictureEighthUpdate(struct CoursePicture *o);
void CoursePictureEighthInit(struct CoursePicture *o);
void CoursePictureNinthDraw(struct CoursePicture *o);
void CoursePictureNinthUpdate(struct CoursePicture *o);
void CoursePictureNinthInit(struct CoursePicture *o);
void CoursePictureTenthDraw(struct CoursePicture *o);
void CoursePictureTenthUpdate(struct CoursePicture *o);
void CoursePictureTenthInit(struct CoursePicture *o);
void CoursePictureReturnDraw(struct ReturnPicture *o);
void CoursePictureReturnUpdate(struct ReturnPicture *o);
void CoursePictureReturnInit(struct ReturnPicture *o);

/* menu/course_select.c */
void CourseSelectReturn(void);
void CourseSelectSetup(void);
void CourseSelectFromGame(void);
void CourseSelectRun(void);
void CourseSelectConfirm(void);
void CourseSelectBack(void);
void CourseSelectLeave(void);

/* menu/demo_race.c */
void DemoRaceInit(void);
void DemoRaceWait(void);
void DemoRaceRun(void);
void DemoRaceEnd(void);

/* menu/demo_scene.c */
void DemoSceneInit(void);
void DemoSceneWait(void);
void DemoSceneRun(void);
void DemoSceneEnd(void);

/* menu/ending_backdrop.c */
void BackdropDraw(struct Backdrop *o);
void BackdropStandLast(struct Backdrop *o);
void BackdropLastRideEnd(struct Backdrop *o);
void BackdropLastRide(struct Backdrop *o);
void BackdropWaitLastRide(struct Backdrop *o);
void BackdropRoundBack(struct Backdrop *o);
void BackdropBackToStart(struct Backdrop *o);
void BackdropRunOut(struct Backdrop *o);
void BackdropRoundOn(struct Backdrop *o);
void BackdropWaitFirstRide(struct Backdrop *o);
void BackdropInit(struct Backdrop *o);
void SlowBackdropDraw(struct Backdrop *o);
void SlowBackdropBack(struct Backdrop *o);
void SlowBackdropOn(struct Backdrop *o);
void SlowBackdropWait(struct Backdrop *o);
void SlowBackdropInit(struct Backdrop *o);
void FrontPictureDraw(struct Backdrop *o);
void FrontPictureStandLast(struct Backdrop *o);
void FrontPictureReturn(struct Backdrop *o);
void FrontPictureWait(struct Backdrop *o);
void FrontPictureLeave(struct Backdrop *o);
void FrontPictureInit(struct Backdrop *o);

/* menu/ending_boards.c */
void EndBoardMake(s32 x, s32 y, s32 z, u16 board, u16 paint, u8 owner);
void EndBoardDraw(struct EndBoard *o);
void EndBoardLie(struct EndBoard *o);
void EndBoardFly(struct EndBoard *o);
void EndBoardWait(struct EndBoard *o);
void EndBoardGlideIn(struct EndBoard *o);

/* menu/ending_fifth_rider.c */
void FifthRiderEmpty(void);
void FifthRiderFinalPose(struct EndRider *self);
void FifthRiderHoldForPose(struct EndRider *self);
void FifthRiderWaitBeforePose(struct EndRider *self);
void FifthRiderStandWithItem(struct EndRider *self);
void FifthRiderRunBackIn(struct EndRider *self);
void FifthRiderWaitToReturn(struct EndRider *self);
void FifthRiderWalkOff(struct EndRider *self);
void FifthRiderTurnToLeave(struct EndRider *self);
void FifthRiderTakeItemBack(struct EndRider *self);
void FifthRiderBeforeTakeBack(struct EndRider *self);
void FifthRiderWaitAlone(struct EndRider *self);
void FifthRiderSignalSecond(struct EndRider *self);
void FifthRiderPauseAfterStop(struct EndRider *self);
void FifthRiderSlideToEdge(struct EndRider *self);
void FifthRiderThrownBack(struct EndRider *self);
void FifthRiderBesideFirst(struct EndRider *self);
void FifthRiderWaitForFirst(struct EndRider *self);
void FifthRiderSignalFirst(struct EndRider *self);
void FifthRiderWaitAnswer(struct EndRider *self);
void FifthRiderWaitAfterWalkOn(struct EndRider *self);
void FifthRiderWalkOn(struct EndRider *self);
void FifthRiderWaitForStart(struct EndRider *self);
void FifthRiderInit(struct EndRider *self);
void HeldItemDraw(struct HeldItem *item);
void HeldItemShow(struct HeldItem *item);

/* menu/ending_fill.c */
void EndingPeaksFill(TileMap *map);
void EndingSceneFill(TileMap *map, s32 columns);
void EndingCurtainFill(TileMap *map);

/* menu/ending_first_rider.c */
void FirstRiderEmpty(void);
void FirstRiderFinalPose(struct EndRider *arg);
void FirstRiderHoldBeforePose(struct EndRider *self);
void FirstRiderWaitFifth(struct EndRider *self);
void FirstRiderReactAfterSlide(struct EndRider *self);
void FirstRiderPauseAfterSlide(struct EndRider *self);
void FirstRiderSlideToStop(struct EndRider *self);
void FirstRiderSpringBack(struct EndRider *self);
void FirstRiderRush(struct EndRider *self);
void FirstRiderRideInPlace(struct EndRider *self);
void FirstRiderSlowBackground(struct EndRider *self);
void FirstRiderPullAhead(struct EndRider *self);
void FirstRiderRideBeside(struct EndRider *self);
void FirstRiderSpeedInFromRight(struct EndRider *self);
void FirstRiderReenterAtSpeed(struct EndRider *self);
void FirstRiderChaseOff(struct EndRider *self);
void FirstRiderLeapUp(struct EndRider *self);
void FirstRiderStandUntilStepBack(struct EndRider *self);
void FirstRiderCreepUp(struct EndRider *self);
void FirstRiderSlideBack(struct EndRider *self);
void FirstRiderDriftBack(struct EndRider *self);
void FirstRiderRideUntilBurst(struct EndRider *self);
void FirstRiderSurgeAhead(struct EndRider *self);
void FirstRiderRideUntilSurge(struct EndRider *self);
void FirstRiderFallBackAgain(struct EndRider *self);
void FirstRiderGainAgain(struct EndRider *self);
void FirstRiderGiveCueAndGain(struct EndRider *self);
void FirstRiderFallBack(struct EndRider *self);
void FirstRiderEmptyBetween(void);
void FirstRiderGain(struct EndRider *self);
void FirstRiderRideAtEdge(struct EndRider *self);
void FirstRiderCatchUp(struct EndRider *self);
void FirstRiderReenterForRace(struct EndRider *self);
void FirstRiderRaceOff(struct EndRider *self);
void FirstRiderTurnToRace(struct EndRider *self);
void FirstRiderStandUntilCalled(struct EndRider *self);
void FirstRiderShuffle(struct EndRider *self);
void FirstRiderBeforeShuffle(struct EndRider *self);
void FirstRiderHoldBeforeShuffle(struct EndRider *self);
void FirstRiderIdleAfterRound(struct EndRider *self);
void FirstRiderStandAfterRound(struct EndRider *self);
void FirstRiderRoundLast(struct EndRider *self);
void FirstRiderRoundFast(struct EndRider *self);
void FirstRiderRoundSlow(struct EndRider *self);
void FirstRiderOpenRound(struct EndRider *self);
void FirstRiderBeforeRound(struct EndRider *self);
void FirstRiderStepAside(struct EndRider *self);
void FirstRiderGatherWait(struct EndRider *self);
void FirstRiderWalkBack(struct EndRider *self);
void FirstRiderRecover(struct EndRider *self);
void FirstRiderRestLonger(struct EndRider *self);
void FirstRiderRestAfterThrow(struct EndRider *self);
void FirstRiderBounceOff(struct EndRider *self);
void FirstRiderCrash(struct EndRider *self);
void FirstRiderTrailOthers(struct EndRider *self);
void FirstRiderDropBack(struct EndRider *self);
void FirstRiderEaseBackground(struct EndRider *self);
void FirstRiderRideInFront(struct EndRider *self);
void FirstRiderSpeedIn(struct EndRider *self);
void FirstRiderReenter(struct EndRider *self);
void FirstRiderSpeedOff(struct EndRider *self);
void FirstRiderSetOff(struct EndRider *self);
void FirstRiderPrepareToRide(struct EndRider *self);
void FirstRiderWaitBeforeRiding(struct EndRider *self);
void FirstRiderPauseAfterItem(struct EndRider *self);
void FirstRiderRepeatWithItem(struct EndRider *self);
void FirstRiderStartWithItem(struct EndRider *self);
void FirstRiderHoldItem(struct EndRider *self);
void FirstRiderTakeItem(struct EndRider *self);
void FirstRiderStandByFifth(struct EndRider *self);
void FirstRiderWalkToFifth(struct EndRider *self);
void FirstRiderAnswer(struct EndRider *self);
void FirstRiderListenAgain(struct EndRider *self);
void FirstRiderListen(struct EndRider *self);
void FirstRiderWalkOn(struct EndRider *self);
void FirstRiderWaitForStart(struct EndRider *self);
void FirstRiderInit(struct EndRider *self);

/* menu/ending_fourth_rider.c */
void EndFourthLastPose(struct EndRider *o);
void EndFourthWaitLastPose(struct EndRider *o);
void EndFourthLandingLast(struct EndRider *o);
void EndFourthLandingHold(struct EndRider *o);
void EndFourthComeNearer(struct EndRider *o);
void EndFourthSlideAfterLeap(struct EndRider *o);
void EndFourthLongLeap(struct EndRider *o);
void EndFourthRushLeft(struct EndRider *o);
void EndFourthWaitRushLeft(struct EndRider *o);
void EndFourthDriftRight(struct EndRider *o);
void EndFourthWaitDriftRight(struct EndRider *o);
void EndFourthThirdEntry(struct EndRider *o);
void EndFourthWaitThirdEntry(struct EndRider *o);
void EndFourthLeaveLeft(struct EndRider *o);
void EndFourthWaitLeaveLeft(struct EndRider *o);
void EndFourthEdgeLeft(struct EndRider *o);
void EndFourthRestBeforeEdge(struct EndRider *o);
void EndFourthStepLeft(struct EndRider *o);
void EndFourthWaitStepLeft(struct EndRider *o);
void EndFourthLeaveRight(struct EndRider *o);
void EndFourthRestBeforeLeaveRight(struct EndRider *o);
void EndFourthSwaySecondLeft(struct EndRider *o);
void EndFourthSwaySecondRight(struct EndRider *o);
void EndFourthSwayFirstLeft(struct EndRider *o);
void EndFourthSwayFirstRight(struct EndRider *o);
void EndFourthWaitSway(struct EndRider *o);
void EndFourthSecondEntry(struct EndRider *o);
void EndFourthRushOutLeft(struct EndRider *o);
void EndFourthRepeatInPlace(struct EndRider *o);
void EndFourthWaitRepeat(struct EndRider *o);
void EndFourthComeLeft(struct EndRider *o);
void EndFourthBoardSecond(struct EndRider *o);
void EndFourthBoardFirst(struct EndRider *o);
void EndFourthRestAtRight(struct EndRider *o);
void EndFourthSlideRight(struct EndRider *o);
void EndFourthRelayLeapSecond(struct EndRider *o);
void EndFourthRelayLeapFirst(struct EndRider *o);
void EndFourthRelayLand(struct EndRider *o);
void EndFourthRelayJump(struct EndRider *o);
void EndFourthRelayWait(struct EndRider *o);
void EndFourthRestBeforeRelay(struct EndRider *o);
void EndFourthHoldBeforeRelay(struct EndRider *o);
void EndFourthComeBackLeft(struct EndRider *o);
void EndFourthRepeatBeforeComeBack(struct EndRider *o);
void EndFourthBeforeRepeat(struct EndRider *o);
void EndFourthMoveAsBoardsFly(struct EndRider *o);
void EndFourthStandAtMark(struct EndRider *o);
void EndFourthFirstEntry(struct EndRider *o);
void EndFourthWaitFirstEntry(struct EndRider *o);
void EndFourthInit(struct EndRider *o);

/* menu/ending_marks.c */
void EndBurstDraw(struct RiderMark *o);
void EndBurstRun(struct RiderMark *o);
void EndBurstInit(struct RiderMark *o);
void EndBurstMake(s16 x, s16 y, u8 rider, u8 flip);
void EndJumpMarkDraw(struct JumpMark *o);
void EndJumpMarkRun(struct JumpMark *o);
void EndJumpMarkInit(struct JumpMark *o);
void EndSlowMarkDraw(struct RiderMark *o);
void EndSlowMarkRun(struct RiderMark *o);
void EndSlowMarkInit(struct RiderMark *o);
void EndSlowMarkMake(s16 x, s16 y, u8 rider);
void EndPairDraw(struct PairMark *o);
void EndPairRun(struct PairMark *o);
void EndPairInit(struct PairMark *o);
void EndFloatMarkDraw(struct Mark *o);
void EndFloatMarkRun(struct Mark *o);
void EndFloatMarkInit(struct Mark *o);
void EndSwingMarkDraw(struct Mark *o);
void EndSwingMarkRun(struct Mark *o);
void EndSwingMarkInit(struct Mark *o);
void EndFlashDraw(struct Mark *o);
void EndFlashRun(struct Mark *o);
void EndFlashInit(struct Mark *o);
void EndFlashMake(s16 x, s16 y);
void EndTrailDraw(struct RiderMark *o);
void EndTrailRun(struct RiderMark *o);
void EndTrailInit(struct RiderMark *o);
void EndTrailMake(s16 x, s16 y, u8 rider, u8 flip);
void EndStillTrailDraw(struct Mark *o);
void EndStillTrailRun(struct Mark *o);
void EndStillTrailInit(struct Mark *o);
void EndOpenMarkDraw(struct Mark *o);
void EndOpenMarkRun(struct Mark *o);
void EndOpenMarkInit(struct Mark *o);
void EndOpenMarkMake(s16 x, s16 y);
void EndLongMarkDraw(struct Mark *o);
void EndLongMarkRun(struct Mark *o);
void EndLongMarkInit(struct Mark *o);
void EndLongMarkMake(s16 x, s16 y, u8 stay);
void EndDriftMarkDraw(struct Mark *o);
void EndDriftMarkRun(struct Mark *o);
void EndDriftMarkInit(struct Mark *o);

/* menu/ending_screen.c */
void EndingScreenOpen(void);
void EndingScreenStart(void);
void EndingScreenRun(void);
void EndingScreenFadeOut(void);

/* menu/ending_second_rider.c */
void SecondRiderFinalPose(struct EndRider *self);
void SecondRiderBeforePose(struct EndRider *self);
void SecondRiderWaitFifth(struct EndRider *self);
void SecondRiderReactAfterSlide(struct EndRider *self);
void SecondRiderPauseAfterSlide(struct EndRider *self);
void SecondRiderSlideToStop(struct EndRider *self);
void SecondRiderSpringBack(struct EndRider *self);
void SecondRiderRush(struct EndRider *self);
void SecondRiderRideInPlace(struct EndRider *self);
void SecondRiderPullAhead(struct EndRider *self);
void SecondRiderRideBeside(struct EndRider *self);
void SecondRiderSpeedInFromRight(struct EndRider *self);
void SecondRiderReenterAtSpeed(struct EndRider *self);
void SecondRiderChaseOff(struct EndRider *self);
void SecondRiderTurnToChase(struct EndRider *self);
void SecondRiderStandUntilLeap(struct EndRider *self);
void SecondRiderStepBack(struct EndRider *self);
void SecondRiderStandBeforeStep(struct EndRider *self);
void SecondRiderFinishClipAfterCreep(struct EndRider *self);
void SecondRiderCreepUp(struct EndRider *self);
void SecondRiderRideUntilCreep(struct EndRider *self);
void SecondRiderBurstIn(struct EndRider *self);
void SecondRiderReenterBehind(struct EndRider *self);
void SecondRiderDropOff(struct EndRider *self);
void SecondRiderRideBehind(struct EndRider *self);
void SecondRiderSpeedIn(struct EndRider *self);
void SecondRiderReenter(struct EndRider *self);
void SecondRiderSpeedOff(struct EndRider *self);
void SecondRiderReadyToRide(struct EndRider *self);
void SecondRiderPrepareToRide(struct EndRider *self);
void SecondRiderSignalFirst(struct EndRider *self);
void SecondRiderBeforeSignal(struct EndRider *self);
void SecondRiderWatch(struct EndRider *self);
void SecondRiderSlideForward(struct EndRider *self);
void SecondRiderRunIn(struct EndRider *self);
void SecondRiderWaitForStart(struct EndRider *self);
void SecondRiderInit(struct EndRider *self);

/* menu/ending_third_rider.c */
void EndThirdLastPose(struct EndRider *o);
void EndThirdWaitLastPose(struct EndRider *o);
void EndThirdWaitBeforeLast(struct EndRider *o);
void EndThirdRestAfterSet(struct EndRider *o);
void EndThirdSetLast(struct EndRider *o);
void EndThirdSetThird(struct EndRider *o);
void EndThirdSetSecond(struct EndRider *o);
void EndThirdWaitSet(struct EndRider *o);
void EndThirdRestBeforeSet(struct EndRider *o);
void EndThirdSecondHopFourth(struct EndRider *o);
void EndThirdSecondHopThird(struct EndRider *o);
void EndThirdSecondHopSecond(struct EndRider *o);
void EndThirdSecondHopDown(struct EndRider *o);
void EndThirdSecondHop(struct EndRider *o);
void EndThirdDashLeft(struct EndRider *o);
void EndThirdWaitDashLeft(struct EndRider *o);
void EndThirdDriftToMiddle(struct EndRider *o);
void EndThirdWaitDriftToMiddle(struct EndRider *o);
void EndThirdThirdEntry(struct EndRider *o);
void EndThirdWaitThirdEntry(struct EndRider *o);
void EndThirdLeaveLeft(struct EndRider *o);
void EndThirdLeapLeft(struct EndRider *o);
void EndThirdWaitLeapLeft(struct EndRider *o);
void EndThirdCreepRight(struct EndRider *o);
void EndThirdPauseBeforeCreep(struct EndRider *o);
void EndThirdSlideLeft(struct EndRider *o);
void EndThirdCrossLeft(struct EndRider *o);
void EndThirdWaitCrossLeft(struct EndRider *o);
void EndThirdDriftFarRight(struct EndRider *o);
void EndThirdWaitDriftFarRight(struct EndRider *o);
void EndThirdSwayRight(struct EndRider *o);
void EndThirdSwayRestLeft(struct EndRider *o);
void EndThirdSwayLeft(struct EndRider *o);
void EndThirdSwayRestRight(struct EndRider *o);
void EndThirdEaseRight(struct EndRider *o);
void EndThirdStartEaseRight(struct EndRider *o);
void EndThirdDropLeft(struct EndRider *o);
void EndThirdWaitDropLeft(struct EndRider *o);
void EndThirdSecondEntry(struct EndRider *o);
void EndThirdWaitSecondEntry(struct EndRider *o);
void EndThirdRushOutLeft(struct EndRider *o);
void EndThirdSetOffLeft(struct EndRider *o);
void EndThirdHoldBeforeSetOff(struct EndRider *o);
void EndThirdPlayBeforeSetOff(struct EndRider *o);
void EndThirdShuffleLeft(struct EndRider *o);
void EndThirdWaitShuffleLeft(struct EndRider *o);
void EndThirdComeLeft(struct EndRider *o);
void EndThirdHoldBeforeComing(struct EndRider *o);
void EndThirdWaitAtBack(struct EndRider *o);
void EndThirdRestAtBack(struct EndRider *o);
void EndThirdMoveBack(struct EndRider *o);
void EndThirdRelayWaitEnd(struct EndRider *o);
void EndThirdRelayLast(struct EndRider *o);
void EndThirdRelayFast(struct EndRider *o);
void EndThirdRelaySlow(struct EndRider *o);
void EndThirdRelayOpen(struct EndRider *o);
void EndThirdMoveToRelay(struct EndRider *o);
void EndThirdWaitMoveToRelay(struct EndRider *o);
void EndThirdComeBackLeft(struct EndRider *o);
void EndThirdFirstHopThird(struct EndRider *o);
void EndThirdFirstHopSecond(struct EndRider *o);
void EndThirdFirstHopDown(struct EndRider *o);
void EndThirdFirstHop(struct EndRider *o);
void EndThirdWaitFirstHop(struct EndRider *o);
void EndThirdFirstEntry(struct EndRider *o);
void EndThirdWaitFirstEntry(struct EndRider *o);
void EndThirdInit(struct EndRider *o);

/* menu/game_select.c */
void GameSelectReturn(void);
void GameSelectSetup(void);
void GameSelectRun(void);
void GameSelectNext(void);
void GameSelectLeave(void);

/* menu/ghost_notice.c */
void GhostNoticeDraw(Object *o);
void GhostNoticeUpdate(Object *o);

/* menu/item_guide.c */
void ItemGuideDrawWindow(struct ItemGuide *o);
void ItemGuideDrawItems(struct ItemGuide *o);
void ItemGuideUpdate(struct ItemGuide *o);
void ItemGuideInit(struct ItemGuide *o);

/* menu/item_page.c */
void ItemPageDraw(Object *arg);
void ItemPageLeave(struct ItemPage *o);
void ItemPageUpdate(struct ItemPage *o);
void ItemPageInit(struct ItemPage *o);

/* menu/lap_select.c */
void LapSelectDraw(Object *o);
void LapSelectUpdate(Object *o);
void LapSelectInit(Object *o);

/* menu/lesson_show.c */
void LessonMenuStart(void);
void LessonMenuInit(void);
void LessonMenuFadeIn(void);
void LessonMenuRun(void);
void LessonMenuFadeOut(void);
void LessonMenuEnd(void);
void LessonShowInit(void);
void LessonShowFadeIn(void);
void LessonShowText(void);
void LessonShowOpen(void);
void LessonShowRun(void);
void LessonShowFadeOut(void);
void LessonShowEnd(void);

/* menu/lesson_try.c */
void LessonTryStart(void);
void LessonTryNext(void);
void LessonTryInit(void);
void LessonTryFadeIn(void);
void LessonTryText(void);
void LessonTryOpen(void);
void LessonTryRun(void);
void LessonTryDim(void);
void LessonTryAsk(void);
void LessonTryFadeOut(void);
void LessonTryAnswer(void);
void LessonTryLeave(void);
void LessonCloseFadeIn(void);
void LessonCloseText(void);
void LessonCloseFadeOut(void);
void LessonCloseEnd(void);
void LessonTryEnd(void);

/* menu/lesson_windows.c */
void LessonAnswersDraw(Object *arg);
void LessonAnswersGone(struct AnswerWindow *o);
void LessonAnswersUpdate(struct AnswerWindow *o);
void LessonAnswersInit(struct AnswerWindow *o);
void LessonTextDraw(Object *arg);
void LessonTextLeave(struct TextWindow *o);
void LessonTextUpdate(struct TextWindow *o);
void LessonTextInit(struct TextWindow *o);
void LessonTextStay(struct TextWindow *o);
void LessonTextEndInit(struct TextWindow *o);
void LessonNameDraw(struct LessonName *o);
void LessonNameLeave(struct LessonName *o);
void LessonNameWait(struct LessonName *o);
void LessonNameInit(struct LessonName *o);

/* menu/logo_screens.c */
void LogoOpen(void);
void LogoFirstShow(void);
void LogoFirstFadeOut(void);
void LogoPause(void);
void LogoSecondShow(void);
void LogoSecondFadeOut(void);

/* menu/menu_flow.c */
void MenuFlowNewGame(void);
void MenuFlowFirst(void);
void MenuFlowFirstAgain(void);
void MenuFlowAfterFirst(void);
void MenuFlowGroup(void);
void MenuFlowAfterGroup(void);
void MenuFlowModeAgain(void);
void MenuFlowMode(void);
void MenuFlowAfterMode(void);
void MenuFlowSkill(void);
void MenuFlowAfterSkill(void);
void MenuFlowFourthChoice(void);
void MenuFlowFifthChoice(void);
void MenuFlowAfterFifthChoice(void);
void MenuFlowCourse(void);
void MenuFlowAfterCourse(void);
void MenuFlowToTitle(void);
void MenuFlowAfterGroupRace(void);
void MenuFlowGroupRaceChoice(void);
void MenuFlowCourseWon(void);
void MenuFlowAfterOwnRace(void);

/* menu/menu_scenery.c */
void MenuSceneryDrawNear(struct MenuScenery *o);
void MenuSceneryDrawBack(struct MenuScenery *o);
void MenuSceneryUpdate(struct MenuScenery *o);
void MenuSceneryInit(struct MenuScenery *o);

/* menu/menu_snow.c */
void MenuSnowDraw(struct Flake *o);
void MenuSnowDrift(struct Flake *o);
void MenuSnowSwing(struct Flake *o);
void MenuSnowInit(struct Flake *o);

/* menu/mode_board.c */
void ModeBoardDraw(struct ModeBoard *o);
void ModeBoardUpdate(struct ModeBoard *o);
void ModeBoardInit(struct ModeBoard *o);

/* menu/mode_names.c */
void ModeNamesDraw(Object *object);
void ModeNamesUpdate(Object *object);
void ModeNamesInit(struct ModeNames *o);

/* menu/mode_panel.c */
void ModeCursorDraw(struct ModeCursor *o);
void ModeCursorUpdate(Object *arg);
void ModeCursorInit(struct ModeCursor *o);
void ModeTextDraw(struct ModePart *o);
void ModeTextUpdate(struct ModePart *o);
void ModeTextInit(struct ModePart *o);
void ModeHeadingDraw(struct ModePart *o);
void ModeHeadingUpdate(struct ModePart *o);
void ModeHeadingInit(struct ModePart *o);
void ModeMoneyDraw(struct ModePart *o);
void ModeMoneyUpdate(struct ModePart *o);
void ModeMoneyInit(struct ModePart *o);
void MenuShadeBoxDraw(s16 x, s16 y, u16 scaleX, u16 scaleY);

/* menu/mode_pictures.c */
void ModePictureRaceDraw(struct ModeFirstPicture *o);
void ModePictureRaceUpdate(struct ModeFirstPicture *o);
void ModePictureRaceInit(struct ModeFirstPicture *o);
void ModePictureSkillDraw(struct ModePicture *o);
void ModePictureSkillUpdate(struct ModePicture *o);
void ModePictureSkillInit(struct ModePicture *o);
void ModePictureTimeAttackDraw(struct ModePicture *o);
void ModePictureTimeAttackUpdate(struct ModePicture *o);
void ModePictureTimeAttackInit(struct ModePicture *o);
void ModePictureShopDraw(struct ModePicture *o);
void ModePictureShopUpdate(struct ModePicture *o);
void ModePictureShopInit(struct ModePicture *o);
void ModePictureSaveDraw(struct ModePicture *o);
void ModePictureSaveUpdate(struct ModePicture *o);
void ModePictureSaveInit(struct ModePicture *o);

/* menu/net_draw.c */
void NetTextDraw(s32 x, s32 y, const char *text, s32 narrow, s32 bright, s32 palette);
void NetTextMiddle(s32 x, s32 y, const char *text, s32 narrow, s32 bright, s32 palette);
void NetLineMiddle(s32 x, s32 y, const char *text, s32 palette, s32 bright);
void NetWindowDraw(s32 x, s32 y, s32 width, s32 height, s32 slot, s32 bright);

/* menu/net_lobby.c */
void NetLobbySetup(void);
void NetLobbyRun(void);
void NetLobbyLeave(void);

/* menu/net_menu.c */
const char *NetMachineName(s32 machine);
void NetFlowBegin(void);
void NetFlowMenu(void);
void NetFlowAfterMenu(void);
void NetFlowLobby(void);
void NetFlowAfterLobby(void);
void NetFlowAfterCourse(void);
void NetFlowAfterBoard(void);
void NetFlowAfterRace(void);
void NetMenuDraw(void *unused);
void NetMenuSetup(void);
void NetMenuRun(void);
void NetMenuLeave(void);

/* menu/option_drawer.c */
void OptionDrawerDraw(Object *arg);
void OptionDrawerUpdate(Object *arg);
void OptionDrawerInit(Object *arg);

/* menu/pak_manager.c */
void PakJobButtonsDraw(struct ButtonRow *self);
void PakJobButtonsRun(struct ButtonRow *self);
void PakJobButtonsInit(struct ButtonRow *self);
void PakReplyButtonsDraw(struct ButtonRow *self);
void PakReplyButtonsRun(struct ButtonRow *self);
void PakReplyButtonsInit(struct ButtonRow *self);
void PakSpaceDraw(struct SpaceCount *self);
void PakSpaceRun(struct SpaceCount *self);
void PakSpaceInit(struct SpaceCount *self);
void PakNoteListDraw(struct NoteList *self);
void PakNoteListRun(struct NoteList *self);
void PakNoteListInit(struct NoteList *self);
void PakBackdropDraw(struct Backdrop *self);
void PakBackdropRun(struct Backdrop *self);
void PakBackdropInit(struct Backdrop *self);
void LonePictureDraw(struct Backdrop *self);
void LonePictureRun(struct Backdrop *self);
void LonePictureInit(struct Backdrop *self);
void EraseFailedDraw(struct NoticeWindow *self);
void EraseFailedRun(Object *arg);
void EraseFailedInit(struct NoticeWindow *self);
void EraseSureDraw(struct SureWindow *self);
void EraseSureRun(struct SureWindow *self);
void EraseSureInit(struct SureWindow *self);

/* menu/pak_notes_screen.c */
void PakNotesOpen(void);
void PakNotesPickJob(void);
void PakNotesPickNote(void);
void PakNotesPickReply(void);
void PakNotesAskSure(void);
void PakNotesShowNotice(void);
void PakNotesFadeOut(void);

/* menu/pak_panels.c */
void PakPanelsDraw(Object *arg);
void PakPanelsUpdate(struct PakPanels *o);
void PakPanelsInit(struct PakPanels *o);
void PakRanksDraw(Object *arg);
void PakRanksUpdate(struct PakResults *o);
void PakRanksInit(struct PakResults *o);
void PakWindowsDraw(Object *arg);
void PakWindowsUpdate(Object *arg);
void PakWindowsInit(Object *arg);
void PakAnswersDraw(Object *arg);
void PakAnswersUpdate(Object *arg);
void PakAnswersInit(struct PakAnswers *o);

/* menu/pak_save_screen.c */
void PakSaveOpen(void);
void PakSaveRun(void);
void PakSaveFadeOut(void);
void PakSaveAsk(void);

/* menu/pak_screen.c */
void PakScreenSetup(void);
void PakScreenRun(void);
void PakScreenEmpty(void);
void RumbleScreenRun(void);

/* menu/picture_viewer.c */
void PictureViewerDraw(struct PictureViewer *o);
void PictureViewerRun(struct PictureViewer *o);
void PictureViewerInit(struct PictureViewer *o);

/* menu/player_count.c */
void PlayerCountSetup(void);
void PlayerCountRun(void);

/* menu/player_lines.c */
void QuestionBoxDraw(struct QuestionBox *o);
void QuestionBoxUpdate(Object *arg);
void QuestionBoxInit(struct QuestionBox *o);
void OnePlayerLineDraw(struct PlayerLine *o);
void OnePlayerLineUpdate(struct PlayerLine *o);
void OnePlayerLineInit(struct PlayerLine *o);
void TwoPlayerLineDraw(struct PlayerLine *o);
void TwoPlayerLineUpdate(struct PlayerLine *o);
void TwoPlayerLineInit(struct PlayerLine *o);
void ThreePlayerLineDraw(struct PlayerLine *o);
void ThreePlayerLineUpdate(struct PlayerLine *o);
void ThreePlayerLineInit(struct PlayerLine *o);
void FourPlayerLineDraw(struct PlayerLine *o);
void FourPlayerLineUpdate(struct PlayerLine *o);
void FourPlayerLineInit(struct PlayerLine *o);
void PlayerHandDraw(struct PlayerHand *o);
void PlayerHandUpdate(struct PlayerHand *o);
void PlayerHandInit(struct PlayerHand *o);

/* menu/player_windows.c */
void PlayerWindowsDraw(Object *arg);
void PlayerWindowsUpdate(Object *arg);
void PlayerWindowsInit(struct PlayerWindows *o);

/* menu/record_panel.c */
void RecordPanelDraw(Object *arg);
void RecordPanelUpdate(Object *arg);
void RecordPanelInit(Object *arg);
void StartSignDraw(Object *arg);
void StartSignUpdate(Object *arg);
void StartSignInit(Object *arg);
void RecordTimeDraw(RaceTime *time, s32 x, s32 y, s32 color);

/* menu/reward_riders.c */
void RewardFrontRiderUpdate(struct FrontRider *o);
void RewardFrontRiderAwaitLight(struct FrontRider *o);
void RewardFrontRiderInit(struct FrontRider *o);
void RewardRowRiderUpdate(struct RowRider *o);
void RewardRowRiderInit(struct RowRider *o);
void RewardRowRiderMake(s32 figure, s32 character);

/* menu/reward_scene.c */
void LevelSceneStart(void);
void LevelSceneDark(void);
void LevelSceneShow(void);
void LevelSceneDarken(void);
void LevelSceneEnd(void);

/* menu/reward_scenery.c */
void RewardSceneryDrawStand(Object *arg);
void RewardSceneryDrawBack(Object *o);
void RewardSceneryUpdate(Object *o);
void RewardSceneryInit(Object *o);

/* menu/reward_title.c */
void RewardTitleDraw(struct Title *o);
void RewardTitleCopyUpdate(struct Title *o);
void RewardTitleSwing(struct Title *o);
void RewardTitleInit(struct Title *o);
void RewardTitleShineDraw(struct TitleShine *o);
void RewardTitleShineUpdate(struct TitleShine *o);
void RewardLineDraw(struct RewardLine *o);
void RewardLineUpdate(struct RewardLine *o);
void RewardLineInit(struct RewardLine *o);

/* menu/rider_choice.c */
void RiderBoxDraw(Object *arg);
void RiderBoxUpdate(Object *arg);
void RiderBoxInit(struct RiderBox *o);
void RiderPanelsDraw(Object *arg);
void RiderPanelsUpdate(Object *arg);
void RiderPanelsInit(struct RiderPanels *o);
void FaceRowDraw(Object *arg);
void FaceRowUpdate(struct FaceRow *o);
void FaceRowInit(Object *arg);
void RiderHandsDraw(Object *arg);
void RiderHandsUpdate(Object *arg);
void RiderHandsInit(Object *arg);
void RiderFactsDraw(Object *arg);
void RiderFactsUpdate(Object *arg);
void RiderFactsInit(struct RiderFacts *o);
void ChosenMarksDraw(Object *arg);
void ChosenMarksUpdate(Object *arg);
void ChosenMarksInit(struct ChosenMarks *o);

/* menu/rider_select.c */
void RiderSelectSetup(void);
void RiderSelectRun(void);
void RiderSelectConfirm(void);
void RiderSelectLeave(void);

/* menu/rumble_window.c */
void RumbleWindowDraw(struct RumbleWindow *self);
void RumbleWindowRun(Object *arg);
void RumbleWindowInit(struct RumbleWindow *self);

/* menu/save_window.c */
void SaveWindowCardDraw(struct SaveCard *o);
void SaveWindowCardUpdate(struct SaveCard *o);
void SaveWindowCardInit(struct SaveCard *o);
void SaveWindowPlateDraw(struct SaveFoot *o);
void SaveWindowPlateUpdate(struct SaveFoot *o);
void SaveWindowPlateInit(struct SaveFoot *o);
void SaveWindowWordsDraw(struct SaveWords *o);
void SaveWindowWordsUpdate(Object *arg);
void SaveWindowWordsInit(struct SaveWords *o);
void SaveWindowChoicesDraw(Object *arg);
void SaveWindowChoicesUpdate(struct SaveChoices *o);
void SaveWindowChoicesInit(struct SaveChoices *o);
void SaveWindowTitleDraw(struct SaveTitle *o);
void SaveWindowTitleUpdate(struct SaveTitle *o);
void SaveWindowTitleInit(struct SaveTitle *o);

/* menu/scrolling_background.c */
void MenuBackgroundDraw(struct Background *o);
void MenuBackgroundUpdate(struct Background *o);
void MenuBackgroundInit(struct Background *o);
void TileMapOpen(TileMap *map, const TileMapFile *file);
void MenuBackgroundNothing(s16 unused);

/* menu/shop_colors.c */
void ShopColorListDraw(Object *arg);
void ShopColorListUpdate(Object *arg);
void ShopColorListInit(struct ColorList *o);
void ShopColorPictureDraw(struct ColorPicture *o);
void ShopColorPictureUpdate(struct ColorPicture *o);
void ShopColorPictureInit(struct ColorPicture *o);

/* menu/shop_menu_captions.c */
void ShopMenuCursorDraw(struct MenuCursor *o);
void ShopMenuCursorUpdate(struct MenuCursor *o);
void ShopMenuCursorInit(struct MenuCursor *o);
void ShopMenuWordsDraw(struct Caption *o);
void ShopMenuWordsUpdate(struct Caption *o);
void ShopMenuWordsInit(struct Caption *o);
void ShopMenuTitleDraw(struct Caption *o);
void ShopMenuTitleUpdate(struct Caption *o);
void ShopMenuTitleInit(struct Caption *o);
void ShopMoneyDraw(struct Caption *o);
void ShopMenuMoneyUpdate(struct Caption *o);
void ShopMenuMoneyInit(struct Caption *o);
void ShopBoardsMoneyUpdate(struct Caption *o);
void ShopBoardsMoneyInit(struct Caption *o);

/* menu/shop_menu_entries.c */
void ShopMenuEntriesDraw(Object *arg);
void ShopMenuEntriesUpdate(Object *arg);
void ShopMenuEntriesInit(struct MenuEntries *o);
void ShopMenuHelpBoxDraw(struct HelpBox *o);
void ShopMenuHelpBoxUpdate(struct HelpBox *o);
void ShopMenuHelpBoxInit(struct HelpBox *o);

/* menu/shop_menu_panels.c */
void ShopMenuFirstPanelDraw(struct FirstPanel *o);
void ShopMenuFirstPanelUpdate(struct FirstPanel *o);
void ShopMenuFirstPanelInit(struct FirstPanel *o);
void ShopMenuMiddlePanelDraw(struct LastPanel *o);
void ShopMenuMiddlePanelUpdate(struct LastPanel *o);
void ShopMenuMiddlePanelInit(struct LastPanel *o);
void ShopMenuLeavePanelDraw(struct LastPanel *o);
void ShopMenuLeavePanelUpdate(struct LastPanel *o);
void ShopMenuLeavePanelInit(struct LastPanel *o);

/* menu/shop_purchase.c */
void ShopMenuRiderDraw(Object *arg);
void ShopMenuRiderUpdate(struct ShopRider *o);
void ShopMenuRiderInit(struct ShopRider *o);
void ShopPriceDraw(struct BoardPrice *o);
void ShopPriceUpdate(struct BoardPrice *o);
void ShopPriceInit(struct BoardPrice *o);
void ShopConfirmDraw(struct BuyConfirm *o);
void ShopConfirmUpdate(struct BuyConfirm *o);
void ShopConfirmInit(struct BuyConfirm *o);

/* menu/shop_sparks.c */
void ShopColorSparksDraw(struct ColorSparks *o);
void ShopColorSparksUpdate(struct ColorSparks *o);
void ShopColorSparksInit(Object *arg);

/* menu/skill_game_names.c */
void SkillCourseNamesDraw(Object *object);
void SkillCourseNamesUpdate(Object *object);
void SkillCourseNamesInit(struct SkillGameNames *o);

/* menu/skill_level_text.c */
void SkillCaptionInit(Object *arg);
void SkillLevelTextDraw(Object *arg);
void SkillLevelTextUpdate(Object *arg);
void SkillLevelTextInit(Object *arg);

/* menu/skill_menu.c */
void SkillMenuReturn(void);
void SkillMenuOpen(void);
void SkillMenuRun(void);
void SkillMenuLeave(void);
void SkillMenuFadeOut(void);

/* menu/skill_menu_captions.c */
void SkillMenuCursorDraw(struct MenuCursor *o);
void SkillMenuCursorUpdate(Object *arg);
void SkillMenuCursorInit(struct MenuCursor *o);
void SkillMenuHelpTextDraw(struct Caption *o);
void SkillMenuHelpTextUpdate(struct Caption *o);
void SkillMenuHelpTextInit(struct Caption *o);
void SkillMenuTitleDraw(struct Caption *o);
void SkillMenuTitleUpdate(struct Caption *o);
void SkillMenuTitleInit(struct Caption *o);
void SkillMenuMoneyDraw(struct Caption *o);
void SkillMenuMoneyUpdate(struct Caption *o);
void SkillMenuMoneyInit(struct Caption *o);

/* menu/skill_menu_entries.c */
void SkillMenuEntriesDraw(struct MenuEntries *arg);
void SkillMenuEntriesUpdate(struct MenuEntries *arg);
void SkillMenuEntriesInit(struct MenuEntries *o);
void SkillMenuHelpBoxDraw(struct HelpBox *o);
void SkillMenuHelpBoxUpdate(struct HelpBox *o);
void SkillMenuHelpBoxInit(struct HelpBox *o);

/* menu/skill_menu_panels.c */
void SkillMenuFirstPanelDraw(struct FirstPanel *o);
void SkillMenuFirstPanelUpdate(struct FirstPanel *o);
void SkillMenuFirstPanelInit(struct FirstPanel *o);
void SkillMenuSecondPanelDraw(struct MidPanel *o);
void SkillMenuSecondPanelUpdate(struct MidPanel *o);
void SkillMenuSecondPanelInit(struct MidPanel *o);
void SkillMenuThirdPanelDraw(struct MidPanel *o);
void SkillMenuThirdPanelUpdate(struct MidPanel *o);
void SkillMenuThirdPanelInit(struct MidPanel *o);
void SkillMenuBackPanelDraw(struct LastPanel *o);
void SkillMenuBackPanelUpdate(struct LastPanel *o);
void SkillMenuBackPanelInit(struct LastPanel *o);

/* menu/staff_roll.c */
void StaffRollDrawPage(struct StaffRoll *o);
void StaffRollDrawClosing(struct StaffRoll *o);
void StaffRollShowClosing(struct StaffRoll *o);
void StaffRollRun(struct StaffRoll *o);
void StaffRollInit(struct StaffRoll *o);

/* menu/start_prompt.c */
void StartPromptDraw(Object *o);
void StartPromptUpdate(Object *o);

/* menu/tap_rows.c */
s32 TapGoes(s32 first, s32 count, s32 cursor, s32 press);
void TapRowsTell(s32 count, s32 cursor, s32 x, s32 y, s32 pitch, s32 width, s32 press);
s32 TapRows(s32 count, s32 cursor, s32 x, s32 y, s32 pitch, s32 width, s32 press);
s32 TapColumns(s32 first, s32 count, s32 cursor, s32 x, s32 y, s32 pitch, s32 height, s32 press);
void TapScreen(s32 press);

/* menu/three_choice.c */
void ThreeChoiceDraw(Object *o);
void ThreeChoiceUpdate(Object *o);
void ThreeChoiceInit(Object *o);

/* menu/title.c */
void TitleToDemo(void);
void TitleSetup(void);
void TitleRun(void);
void TitleLeave(void);
void TitleSecondMenuSetup(void);
void TitleSecondMenuRun(void);
void TitleSecondMenuFade(void);
void TitleSecondMenuLeave(void);
void OptionsSetup(void);
void OptionsRun(void);
void OptionsFade(void);
void OptionsLeave(void);
s32 TitleCodeListen(void);

/* menu/title_menu.c */
s32 TitleRows(void);
s32 TitleRowsTop(void);
void TitleBackdropDraw(struct Backdrop *self);
void TitleBackdropRun(struct Backdrop *self);
void TitleBackdropInit(struct Backdrop *self);
void TitleChoicesDraw(struct TitleChoices *self);
void TitleRightsDraw(struct TitleChoices *self);
void TitleTmDraw(struct TitleChoices *self);
void TitleChoicesRun(struct TitleChoices *self);
void TitleChoicesInit(struct TitleChoices *self);
void TitleMarkDraw(struct ChoiceMark *self);
void TitleMarkRun(struct ChoiceMark *self);
void TitleMarkInit(struct ChoiceMark *self);

/* menu/title_twinkle.c */
void TitleTwinkleDraw(struct Twinkle *o);
void TitleTwinkleUpdate(struct Twinkle *o);
void TitleTwinkleInit(struct Twinkle *o);

/* menu/versus_settings.c */
void VersusSettingsDrawWindow(Object *o);
void VersusSettingsDrawLines(Object *o);
void VersusSettingsUpdate(Object *o);
void VersusSettingsInit(Object *o);

/* object/object_list.c */
void ObjectListInit(s32 mode);
void ObjectsRun(void);
void ObjectsRunFirstHalf(s32 last);
void ObjectsRunSecondHalf(void);
void ObjectNothing(void);
Object *ObjectMakeRaw(void (*update)(Object *), u16 pool, s32 priority);
Object *ObjectMakeWithArg(void (*update)(Object *), u16 pool, s32 priority, s32 arg);
void ObjectFree(Object *o);
void ObjectSetUpdate(Object *o, void (*update)(Object *));

/* object/object_make.c */
Object *ObjectMake(void (*update)(Object *), u16 pool, s32 priority);
Object *ObjectMakeRawWithArg(void (*update)(Object *), u16 pool, s32 priority, s32 arg);

/* race/blinking_mark.c */
void BlinkingMarkDraw(Object *o);
void BlinkingMarkUpdate(Object *o);

/* race/board_reverse.c */
void BoardReverseDraw(struct ReverseSign *o);
void BoardReverseUpdate(struct ReverseSign *o);
void BoardReverseInit(struct ReverseSign *o);

/* race/camera.c */
void CameraSetMode(u16 view, u16 mode);
void CameraForceMode(u16 view, u16 mode);
void CameraResetAll(void);
void CameraRunAll(void);
void CameraRunOne(s32 view);
void CameraViewByAngles(void);
void CameraViewByTarget(void);
void CameraViewByTargetChase(void);

/* race/camera_modes.c */
void CameraIdleInit(void);
void CameraIdleRun(void);
void CameraChaseInit(void);
void CameraChaseRun(void);
void CameraFrozenInit(void);
void CameraFrozenRun(void);
void CameraStartInit(void);
void CameraStartRun(void);
void CameraWatchInit(void);
void CameraWatchRun(void);
void CameraGoalInit(void);
void CameraGoalRun(void);
void CameraGoalOrbit(void);
void CameraRestInit(void);
void CameraRestRun(void);
void CameraFixedInit(void);
void CameraFixedRun(void);
void CameraSlideRun(void);

/* race/camera_shots.c */
void CameraStillInit(void);
void CameraShotInit(void);
void CameraShotRun(void);
void CameraCloseViewInit(void);
void CameraCloseViewRun(void);
void CameraSnowRideInit(void);
void CameraSnowRideRun(void);
void CameraHighViewInit(void);
void CameraHighViewRun(void);

/* race/circling_ghost.c */
void CirclingGhostDraw(CirclingGhost *o);
void CirclingGhostUpdate(CirclingGhost *o);

/* race/coins_banner.c */
void CoinsBannerDraw(struct CoinsBanner *o);
void CoinsBannerSlideOut(struct CoinsBanner *o);
void CoinsBannerStand(struct CoinsBanner *o);
void CoinsBannerSlideIn(struct CoinsBanner *o);
void CoinsBannerInit(struct CoinsBanner *o);
void CoinsBannerMake(s32 coins, s16 rider);

/* race/course_sign.c */
void CourseSignDraw(struct CourseSign *o);
void CourseSignUpdate(struct CourseSign *o);
void CourseSignInit(struct CourseSign *o);

/* race/fan_screen.c */
void FanScreenDrawTime(struct FanScreen *o);
void FanScreenDrawSums(struct FanScreen *o);
void FanScreenDrawBest(struct FanScreen *o);
void FanScreenDrawTimeHeading(struct FanScreen *o);
void FanScreenDrawHeadings(struct FanScreen *o);
void FanScreenBestEnd(struct FanScreen *o);
void FanScreenBestAwaitButton(struct FanScreen *o);
void FanScreenSumsEnd(struct FanScreen *o);
void FanScreenSumsAwaitButton(struct FanScreen *o);
void FanScreenPay(struct FanScreen *o);
void FanScreenShowAll(struct FanScreen *o);
void FanScreenShowMoney(struct FanScreen *o);
void FanScreenShowComplete(struct FanScreen *o);
void FanScreenShowPerfect(struct FanScreen *o);
void FanScreenShowFanPrize(struct FanScreen *o);
void FanScreenShowTimePrize(struct FanScreen *o);
void FanScreenShowTime(struct FanScreen *o);
void FanScreenFadeIn(struct FanScreen *o);
void FanScreenInit(struct FanScreen *o);

/* race/hit_screen.c */
void HitScreenDrawHits(struct HitScreen *o);
void HitScreenDrawSums(struct HitScreen *o);
void HitScreenDrawBest(struct HitScreen *o);
void HitScreenDrawTargets(struct HitScreen *o);
void HitScreenDrawHeadings(struct HitScreen *o);
void HitScreenDrawUnits(struct HitScreen *o);
void HitScreenBestEnd(struct HitScreen *o);
void HitScreenBestAwaitButton(struct HitScreen *o);
void HitScreenSumsEnd(struct HitScreen *o);
void HitScreenSumsAwaitButton(struct HitScreen *o);
void HitScreenPay(struct HitScreen *o);
void HitScreenShowAll(struct HitScreen *o);
void HitScreenShowMoney(struct HitScreen *o);
void HitScreenShowComplete(struct HitScreen *o);
void HitScreenShowPerfect(struct HitScreen *o);
void HitScreenShowHitPrize(struct HitScreen *o);
void HitScreenShowHits(struct HitScreen *o);
void HitScreenFadeIn(struct HitScreen *o);
void HitScreenInit(struct HitScreen *o);

/* race/item_flash.c */
void ItemFlashDraw(struct ItemFlash *o);
void ItemFlashUpdate(struct ItemFlash *o);
void ItemFlashInit(struct ItemFlash *o);
void ItemFlashMake(s32 x, s32 y, s16 view, s16 large, s16 second);

/* race/lap_choice.c */
void LapChoiceInit(void);
void LapChoiceRun(void);
void LapChoiceFadeOut(void);
void LapChoiceEnd(void);

/* race/lap_screen.c */
void LapScreenDrawTime(RaceTime *time, s32 x, s32 y, s32 colour);
void LapScreenDrawBest(struct LapScreen *o);
void LapScreenDrawLap(struct LapScreen *o);
void LapScreenDrawHeading(struct LapScreen *o);
void LapScreenEnd(struct LapScreen *o);
void LapScreenAwaitButton(struct LapScreen *o);
void LapScreenShowLap(struct LapScreen *o);
void LapScreenFadeLapIn(struct LapScreen *o);
void LapScreenFadeHeadingIn(struct LapScreen *o);
void LapScreenInit(struct LapScreen *o);

/* race/last_lap.c */
void LastLapSignDraw(struct LapSign *o);
void LastLapSignLeave(struct LapSign *o);
void LastLapSignStay(struct LapSign *o);
void LastLapSignEnter(struct LapSign *o);
void LastLapSignInit(struct LapSign *o);

/* race/net_race.c */
s32 ShownHere(s32 player);
Player *RiderHere(void);
s32 PlayerIsGone(s32 player);
s32 NetWindowOpen(void);
void NetViewsOpen(void);
u8 NetBoardDesign(s32 board);
void NetRaceBegin(void);
void NetRaceQuit(void);
s32 NetRaceTick(void);
void NetRaceWindowDraw(void *unused);
void NetRaceWatch(void);
void NetRaceDrop(void);
void NetRaceEnd(void);

/* race/place_picture.c */
void PlacePictureDraw(struct PlacePicture *o);
void PlacePictureUpdate(struct PlacePicture *o);

/* race/prize_screen.c */
void PrizeScreenDrawPlace(struct PrizeScreen *o);
void PrizeScreenDrawPrize(struct PrizeScreen *o);
void PrizeScreenDrawCoins(struct PrizeScreen *o);
void PrizeScreenDrawMoney(struct PrizeScreen *o);
void PrizeScreenDrawHeadings(struct PrizeScreen *o);
void PrizeScreenEnd(struct PrizeScreen *o);
void PrizeScreenAwaitButton(struct PrizeScreen *o);
void PrizeScreenPay(struct PrizeScreen *o);
void PrizeScreenShowMoney(struct PrizeScreen *o);
void PrizeScreenShowCoins(struct PrizeScreen *o);
void PrizeScreenShowPrize(struct PrizeScreen *o);
void PrizeScreenShowPlace(struct PrizeScreen *o);
void PrizeScreenFadeIn(struct PrizeScreen *o);
void PrizeScreenInit(struct PrizeScreen *o);

/* race/race_frame.c */
s32 RaceMayLeave(void);
void RaceLeave(s32 again);
void RaceEnd(void);
void RaceFrame(void);
void RaceFrameOutside(void);
void ReplayFrame(void);
s32 RaceIsOver(void);

/* race/race_order.c */
void RaceAlongGet(s32 rider, s32 *at, s32 *side);
void RaceOrderSort(void);
void RaceFinishCheck(Player *p);

/* race/race_panel.c */
void PanelInit(void);
void PanelTrickGameDraw(void *unused);
void PanelTrickGameWords(void *unused);
void PanelShotGameDraw(void *unused);
void PanelShotGameWords(void *unused);
void PanelSpeedGameDraw(void *unused);
void PanelSpeedGameWords(void *unused);
void PanelTimeAttackDraw(void *unused);
void PanelTimeAttackWords(void *unused);
void PanelHoldsTell(const Player *p);
void PanelOneDraw(void *unused);
void PanelOneWords(void *unused);
void PanelShortDraw(void *unused);
void PanelHalfDraw(void *unused);
void PanelHalfWords(void *unused);
void PanelQuarterDraw(void *unused);
void PanelQuarterWords(void *unused);
void PanelEmptyQuarterDraw(void *unused);
void ClockUpStep(void);
void ClockDownStep(void);
void ProgressMarkersDraw(void *unused);
void ProgressMarkersStep(void);
void PanelStep(void);
s32 TimeCompare(RaceTime *a, RaceTime *b, RaceTime *difference);

/* race/race_results.c */
void ResultJudge(void);
void ResultRecord(void);
void ResultWait(void);
void ResultFadeOut(void);

/* race/race_run.c */
void RaceWaitStart(void);
void RacePauseDraw(void *unused);
void RaceRun(void);
void RaceFindBest(void);

/* race/race_start.c */
void RaceInit(void);
void RaceFadeIn(void);
void RaceOpenViews(void);

/* race/record_banner.c */
void RecordBannerDraw(struct RecordBanner *o);
void RecordBannerSlideOut(struct RecordBanner *o);
void RecordBannerStand(struct RecordBanner *o);
void RecordBannerSlideIn(struct RecordBanner *o);
void RecordBannerInit(struct RecordBanner *o);

/* race/replay_moments.c */
void ReplayMomentsInit(void);
void ReplayMomentsKeep(void);
s32 ReplayMomentsNext(void);
s32 ReplayMomentsAny(void);

/* race/replay_show.c */
void ReplayInit(void);
void ReplayRun(void);
void ReplayFadeOut(void);

/* race/sliding_panels.c */
void NumberPanelDraw(struct Panel *o);
void NumberPanelSlideOut(struct Panel *o);
void NumberPanelStay(struct Panel *o);
void NumberPanelSlideIn(struct Panel *o);
void NumberPanelInit(struct Panel *o);
void NumberPanelMake(s32 number, s16 extra);
void PicturePanelDraw(struct Panel *o);
void PicturePanelSlideOut(struct Panel *o);
void PicturePanelStay(struct Panel *o);
void PicturePanelSlideIn(struct Panel *o);
void PicturePanelInit(struct Panel *o);

/* race/standings.c */
void StandingsDrawPictures(struct Standings *o);
void StandingsDrawWords(struct Standings *o);
void StandingsSort(struct Standings *o);
void StandingsEnd(struct Standings *o);
void StandingsAwaitButton(struct Standings *o);
void StandingsFadeIn(struct Standings *o);
void StandingsInit(struct Standings *o);

/* race/start_sign.c */
void StartSignDrawFirst(struct StartSign *o);
void StartSignDrawSecond(struct StartSign *o);
void StartSignCloseSecond(struct StartSign *o);
void StartSignShowSecond(struct StartSign *o);
void StartSignCloseFirst(struct StartSign *o);
void StartSignShowFirst(struct StartSign *o);
void StartSignWait(struct StartSign *o);
void StartSignsInit(struct StartSign *o);

/* race/start_signal.c */
void StartSignalDraw(struct StartSignal *o);
void StartSignalLeave(struct StartSignal *o);
void StartSignalCount(struct StartSignal *o);
void StartSignalDescend(struct StartSignal *o);
void StartSignalInit(struct StartSignal *o);

/* race/trick_screen.c */
void TrickScreenDrawPoints(struct TrickScreen *o);
void TrickScreenDrawSums(struct TrickScreen *o);
void TrickScreenDrawBest(struct TrickScreen *o);
void TrickScreenDrawPointHeadings(struct TrickScreen *o);
void TrickScreenDrawHeadings(struct TrickScreen *o);
void TrickScreenDrawUnits(struct TrickScreen *o);
void TrickScreenBestEnd(struct TrickScreen *o);
void TrickScreenBestAwaitButton(struct TrickScreen *o);
void TrickScreenSumsEnd(struct TrickScreen *o);
void TrickScreenSumsAwaitButton(struct TrickScreen *o);
void TrickScreenPay(struct TrickScreen *o);
void TrickScreenShowAll(struct TrickScreen *o);
void TrickScreenShowMoney(struct TrickScreen *o);
void TrickScreenShowComplete(struct TrickScreen *o);
void TrickScreenShowMakePrize(struct TrickScreen *o);
void TrickScreenShowTrickPrize(struct TrickScreen *o);
void TrickScreenShowPoints(struct TrickScreen *o);
void TrickScreenFadeIn(struct TrickScreen *o);
void TrickScreenInit(struct TrickScreen *o);

/* race/view_sign.c */
void ViewSignDraw(Object *o);
void ViewSignUpdate(Object *o);
void ViewSignInit(Object *o);

/* race/winner_view.c */
void WinnerViewMove(s32 number, s32 x0, s32 y0, s32 width0, s32 height0, s32 port_width0, s32 port_height0, f32 aspect0, s32 x1, s32 y1, s32 width1, s32 height1, s32 port_width1, s32 port_height1, f32 aspect1);
void WinnerViewGrow(void);

/* rider/animation.c */
void RiderMotionStart(Player *p, s32 id);
void RiderMotionFrameNext(Player *p);
void RiderMotionUpperFrameNext(Player *p);
void RiderMotionBlend(Player *p, s32 id, s32 amount, s32 whole);
void RiderMotionLowerBlend(Player *p, s32 id, s32 amount, s32 whole);
void RiderMotionUpperBlend(Player *p, s32 id, s32 amount, s32 whole);
void RiderMotionLoop(Player *p);
void RiderMotionUpperLoop(Player *p);
s32 RiderMotionOnce(Player *p);
s32 RiderMotionUpperOnce(Player *p);
void RiderJointsInit(Player *p);

/* rider/back_model.c */
void BackModelDraw(struct BackModel *o);
void BackModelUpdate(struct BackModel *o);
void BackModelInit(struct BackModel *o);

/* rider/computer_plan.c */
void ComputerPlanChoose(void);
void ComputerMarkCheck(Player *p);
s32 ComputerLaneFollow(s32 lane, s32 cell, s32 player);
s32 ComputerLaneOffset(s32 lane, s32 cell);

/* rider/dizzy_stars.c */
void DizzyStarDraw(struct Star *o);
void DizzyStarUpdate(struct Star *o);
void DizzyStarInit(struct Star *o);
void DizzyStarsMake(s16 rider);

/* rider/figure.c */
void FigureLoadMotions(void);
void FigureLoadOtherMotions(void);
void FigureInit(s32 index, s32 rider);
void FigureStartMotion(s32 index, s32 motion);
struct Figure *FigureFind(s32 index);
void FigureNextFrame(struct Figure *figure);
s32 FigurePlaying(s32 index);
s32 FigurePlayOnce(s32 index);
void FigurePlayLoop(s32 index);
void FigurePlace(s32 index, s32 x, s32 y, s32 z);
void FigureTurn(s32 index, s16 rx, s16 ry, s16 rz);
void FigurePose(struct Figure *figure);
void FigureUnusedFirst(void);
void FigureUnusedSecond(void);
void FigureDraw(struct Figure *figure);
void FigureDrawOnBoard(struct Figure *figure);
void FigureShow(s32 index);
void FigureShowOnBoard(s32 index, s32 board, s32 design);
void FigureShowOnBoardAgain(s32 index, s32 board, s32 design, s32 unused);
void FigureShowAgain(s32 index);
void FigureShowInView(s32 index, s32 view);
void FigureAssemble(struct Figure *figure);

/* rider/five_turns.c */
void TrickFiveSpins(Player *p);
void TrickFiveFlips(Player *p);

/* rider/flips.c */
void TrickFlip(Player *p);
void TrickFlipReversed(Player *p);
void TrickSpin(Player *p);
void TrickSpinReversed(Player *p);
void TrickFlipSpin(Player *p);
void TrickFlipSpinReversed(Player *p);
void TrickFlipReversedSpin(Player *p);
void TrickFlipReversedSpinReversed(Player *p);

/* rider/grabs.c */
void GrabReset(Player *p);
void GrabStep(Player *p);
void GrabWaitForButton(Player *p);
void GrabReachAndHold(Player *p);
void GrabLetGo(Player *p);
void GrabDone(Player *p);

/* rider/ground_contact.c */
s32 RiderGroundSettle(Player *p);

/* rider/hit_states.c */
void RiderSlideFree(Player *p);
void RiderLieHit(Player *p);
void RiderFallBack(Player *p);
void RiderBlownUp(Player *p);
void RiderSlideToFall(Player *p);
void RiderFrozen(Player *p);
void RiderFlattened(Player *p);
void RiderHaunted(Player *p);
void RiderParachute(Player *p);
void RiderSlideToFallLong(Player *p);

/* rider/hits_taken.c */
s32 HitAsk5(Player *p);
s32 HitAsk6(Player *p);
s32 HitAsk7(Player *p);
s32 HitAsk11(Player *p);
s32 HitAsk10(Player *p);
s32 HitAsk12(Player *p);
s32 HitAsk13(Player *p);
s32 HitAsk8(Player *p);
s32 HitAsk9(Player *p);
s32 HitAsk2(Player *p);
s32 HitAsk1(Player *p);
s32 HitAsk14(Player *p);
s32 HitAsk15(Player *p);
s32 HitAsk16(Player *p);
s32 HitAsk17(Player *p);
s32 HitAsk3(Player *p);
s32 HitAsk4(Player *p);
s32 HitAsk18(Player *p);
s32 HitAsk19(Player *p);
void HitsSettle(Player *p);
s32 RiderGroundIsSafe(Player *p);

/* rider/jumping.c */
void RiderFlyPlainJump(Player *p);
void RiderFlyOffEdge(Player *p);
void RiderJump(Player *p);
void RiderJumpBendDown(Player *p);
void RiderJumpHoldAndSpring(Player *p);

/* rider/knocked_down.c */
void RiderDrop(Player *p, s32 pull);
void RiderStagger(Player *p);
void RiderKnockedOff(Player *p);
void RiderLieDown(Player *p);
void RiderGetUp(Player *p);

/* rider/landing_spray.c */
void LandingSpeckDraw(struct Speck *o);
void LandingSpeckUpdate(struct Speck *o);
void LandingSpeckInit(struct Speck *o);
void LandingSprayMake(s16 rider, s16 ground);

/* rider/lift_ride.c */
void LiftStateStep(Player *p);
void LiftDrawToGate(Player *p);
void LiftCrouchAtGate(Player *p);
void LiftJumpAside(Player *p);
void LiftGlideCurve(Player *p);
void LiftGrabHold(Player *p);
void LiftCarryLevel(Player *p);
void LiftCarryUp(Player *p);
void LiftSetDown(Player *p);
s32 LiftTake(s16 player);

/* rider/motion_viewer.c */
void MotionViewerInit(void);
void MotionViewerTextDraw(void *unused);
void MotionViewerStep(void);

/* rider/overhead_mark.c */
void OverheadMarkDraw(struct OverheadMark *o);
void OverheadMarkUpdate(struct OverheadMark *o);
void OverheadMarkAwait(struct OverheadMark *o);

/* rider/past_the_goal.c */
void GoalStateStep(Player *p);
void GoalBrake(Player *p);
void GoalChooseMood(Player *p);
void GoalJoy(Player *p);
void GoalJoyFirst(Player *p);
void GoalJoySecond(Player *p);
void GoalJoyThird(Player *p);
void GoalJoyFourth(Player *p);
void GoalJoyFifth(Player *p);
void GoalJoySixth(Player *p);
void GoalGloom(Player *p);
void GoalGloomFirst(Player *p);
void GoalGloomSecond(Player *p);
void GoalGloomThird(Player *p);
void GoalGloomFourth(Player *p);
void GoalGloomFifth(Player *p);
void GoalGloomSixth(Player *p);

/* rider/put_back.c */
void RiderPutBackStuck(Player *p);
void RiderPutBackFallen(Player *p);
void RiderPutBackAhead(Player *p);

/* rider/rider_draw.c */
void RiderShadowDraw(Player *p);
void BoardDraw(Mtx *matrix, s16 board, u16 design);
void BoardClearDraw(Mtx *matrix, s16 board, u16 design);
void RiderDraw(Player *rider);
void RiderClearDraw(Player *rider);

/* rider/rider_frame.c */
void RidersFinishFrame(void);
void RiderSettle(Player *p);

/* rider/rider_input.c */
void RiderDemoRecord(Player *p);
void RiderDemoPlay(Player *p);
void RiderInputRecord(Player *p);
void RiderInputPlay(Player *p);
void RiderInputRead(Player *p);
s32 RiderStruggleCount(Player *p);

/* rider/rider_start.c */
void RidersSetUp(void);
void RiderSetStrengths(Player *p);
void RiderSetUp(Player *p);

/* rider/rider_step.c */
void RidersStep(void);
void RiderStep(Player *p);
void RiderBoardSound(Player *p);

/* rider/riding.c */
void RiderRide(Player *p);
void RiderCarriedBySlide(Player *p);

/* rider/rumble.c */
void RiderRumbleStep(Player *p);

/* rider/second_glints.c */
void SecondGlintsDraw(struct Glints *o);
void SecondGlintsUpdate(struct Glints *o);
void SecondGlintsInit(struct Glints *o);

/* rider/skeleton.c */
void RiderBodyBuild(Player *p);

/* rider/slope_pose.c */
s32 RiderStandOnSlope(Player *p);
s32 RiderLeanIntoTurn(Player *p, s32 speed, s16 steer);

/* rider/smoke.c */
void RiderSmokeDraw(struct Smoke *o);
void RiderSmokeUpdate(struct Smoke *o);
void RiderSmokeInit(struct Smoke *o);

/* rider/special_tricks.c */
void TrickDoubleSpinGrabRightDown(Player *p);
void TrickDoubleFlip(Player *p);
void TrickDoubleRoll(Player *p);
void TrickQuadSpinLyingBack(Player *p);
void TrickPoseEarlier(Player *p);
void TrickTripleFlipOneSpin(Player *p);
void TrickQuadSpinOneFlip(Player *p);
void TrickDoubleSpinGrabLeftUp(Player *p);
void TrickDoubleFlipSwingOut(Player *p);
void TrickFiveSpinsGrabDown(Player *p);
void TrickDoubleRollGrabRight(Player *p);
void TrickTripleSpinGrabRight(Player *p);
void TrickDoubleSpinGrabUpRight(Player *p);
void TrickTripleRollOneSpin(Player *p);
void TrickTripleFlip(Player *p);
void TrickDoubleRollAsideGrabRight(Player *p);
void TrickDoubleSpinGrabUpLeft(Player *p);
void TrickTripleRollAsideGrabRight(Player *p);
void TrickTripleSpinGrabDown(Player *p);
void TrickPoseTucked(Player *p);
void TrickSpinAndHalfGrabUpDown(Player *p);
void TrickPoseLater(Player *p);
void TrickFlipThenDoubleSpin(Player *p);
void TrickDoubleSpin(Player *p);

/* rider/state_ends.c */
void GroundOnly(Player *p);
void GroundLift(Player *p);
void GroundRiding(Player *p);
void LandingReward(Player *p);
void LandingThud(Player *p);
void GroundDropped(Player *p);
void GroundJumped(Player *p);
void GroundBeforeJump(Player *p);
void GroundStagger(Player *p);
void GroundBelt(Player *p);
void GroundPastGoal(Player *p);

/* rider/touching.c */
void RidersPushApart(void);
void TouchPushRiders(Vec3i *at, s32 radius, s32 height, u16 what);
void TouchPushRider(Vec3i *at, s32 radius, s32 height, u16 what, s16 rider);
void TouchPushSlowRiders(Vec3i *at, s32 radius, s32 height, s32 speed, s16 what);
void TouchPushRiderOnly(Vec3i *at, s32 radius, s32 height, s16 rider);
s32 TouchTestRider(Vec3i *at, s32 radius, s32 height, s16 rider);
void TouchBallRiders(Vec3i *at, s32 radius, s16 what);
s32 TouchBallRider(Vec3i *at, s32 radius, s16 what, s16 rider);

/* rider/trick_glints.c */
void TrickGlintsDraw(struct Glints *o);
void TrickGlintsUpdate(struct Glints *o);
void TrickGlintsInit(struct Glints *o);

/* rider/trick_input.c */
s32 TrickRunFollow(struct StickStep *run, Player *p, s16 slot);
void TrickRunsClear(Player *p);
s32 TrickInputRead(Player *p);

/* rider/velocity.c */
void RiderLimitSpeed(Vec3i *move, Player *p);
void RiderLimitSpeedHalf(Vec3i *move, Player *p);
void RiderMove(Player *p, s32 pull);
void RiderMoveOnSnow(Player *p);
void RiderFly(Player *p);
void RiderPushAndFriction(Player *p, s32 push, s32 boost, s32 across, s32 ahead, s32 back);
void RiderPushToSpring(Player *p, s32 push, s32 boost, s32 across, s32 ahead, s32 back);
void RiderPushAndFrictionPlain(Player *p, s32 push, s32 across, s32 ahead, s32 back);

/* rider/voice.c */
void RiderEarnMoney(Player *p, s32 amount);
void RiderShout(Player *p, s16 kind);
void RiderFindPointAbove(Player *p);

/* save/best_run.c */
s32 BestRunRate(void);
s32 BestRunPack(const u8 *in, s32 size, u16 *out);
s32 BestRunKeep(void);
void BestRunUnpack(void);

/* save/new_game.c */
void SaveNewGame(s32 pad);

/* sound/game_sound.c */
void SoundInit(void);
void SongHalt(s32 speed);
s32 SongLoadAndStart(s32 number);
s32 SoundQueuePut(void);
s32 SoundQueueTake(void);
void VoiceFree(struct Voice *voice);
struct Voice *VoiceTake(void);
s32 VoiceStart(void);
void SoundUpdate(void);
void SongPlay(s32 song);
void SongStop(s32 speed);
s32 SoundPlay(s16 sound, s16 priority);
s32 SoundPlayAtVolume(s16 sound, s16 volume, s16 priority);
void SoundsSilence(void);
void SoundFadeAll(void);
s32 SoundHeardVolume(Vec3i *at, s32 volume);
void SoundRiderLoop(s32 sound, s32 rider, s32 volume, f32 pitch);
void SoundRiderOnce(s32 sound, s32 rider, s32 volume, s32 least);
void SoundPlaceLoop(s16 sound, Vec3i *at, s16 volume);
void SongPlayForCourse(void);
s32 SoundAnyBusy(void);
s32 SongBusy(void);
void SoundRequestsClear(void);
void SoundRequestAdd(s16 sound, Vec3i *at, s16 volume, s16 priority, f32 pitch, s16 kind, s16 least);
void SoundRequestWithPitch(s16 sound, Vec3i *at, s16 volume, s16 priority, f32 pitch, s16 kind);
void SoundRequestOnce(s16 sound, Vec3i *at, s16 volume, s16 priority);
void SoundRequestForRider(s16 sound, Vec3i *at, s16 volume, s16 priority, s16 rider, s16 least);
void SoundRequestsPlay(void);

/* sound/music_commands.c */
const u8 *MusicCmdEnd(struct Channel *channel, const u8 *data);
const u8 *MusicCmdWave(struct Channel *channel, const u8 *data);
const u8 *MusicCmdSlideOn(struct Channel *channel, const u8 *data);
const u8 *MusicCmdSlideOff(struct Channel *channel, const u8 *data);
const u8 *MusicCmdEnvelope(struct Channel *channel, const u8 *data);
const u8 *MusicCmdTempo(struct Channel *channel, const u8 *data);
const u8 *MusicCmdEarlyEnd(struct Channel *channel, const u8 *data);
const u8 *MusicCmdCutoff(struct Channel *channel, const u8 *data);
const u8 *MusicCmdVibratoUp(struct Channel *channel, const u8 *data);
const u8 *MusicCmdVibratoDown(struct Channel *channel, const u8 *data);
const u8 *MusicCmdVibratoOff(struct Channel *channel, const u8 *data);
const u8 *MusicCmdFixedLength(struct Channel *channel, const u8 *data);
const u8 *MusicCmdOwnLength(struct Channel *channel, const u8 *data);
const u8 *MusicCmdTranspose(struct Channel *channel, const u8 *data);
const u8 *MusicCmdNotTransposed(struct Channel *channel, const u8 *data);
const u8 *MusicCmdDetune(struct Channel *channel, const u8 *data);
const u8 *MusicCmdSongEnvelope(struct Channel *channel, const u8 *data);
const u8 *MusicCmdEnvelopeOff(struct Channel *channel, const u8 *data);
const u8 *MusicCmdEnvelopeOn(struct Channel *channel, const u8 *data);
const u8 *MusicCmdTriggerOff(struct Channel *channel, const u8 *data);
const u8 *MusicCmdTriggerOn(struct Channel *channel, const u8 *data);
const u8 *MusicCmdLoopStart(struct Channel *channel, const u8 *data);
const u8 *MusicCmdLoopEnd(struct Channel *channel, const u8 *data);
const u8 *MusicCmdWobbleOn(struct Channel *channel, const u8 *data);
const u8 *MusicCmdWobbleOff(struct Channel *channel, const u8 *data);
const u8 *MusicCmdVelocityOn(struct Channel *channel, const u8 *data);
const u8 *MusicCmdVelocityOff(struct Channel *channel, const u8 *data);
const u8 *MusicCmdVelocity(struct Channel *channel, const u8 *data);
const u8 *MusicCmdPan(struct Channel *channel, const u8 *data);
const u8 *MusicCmdSkipTwo(struct Channel *channel, const u8 *data);
const u8 *MusicCmdDrumsOn(struct Channel *channel, const u8 *data);
const u8 *MusicCmdDrumsOff(struct Channel *channel, const u8 *data);
const u8 *MusicCmdNothing(struct Channel *channel, const u8 *data);
const u8 *MusicCmdGoto(struct Channel *channel, const u8 *data);
const u8 *MusicCmdReverb(struct Channel *channel, const u8 *data);
const u8 *MusicCmdRandomTranspose(struct Channel *channel, const u8 *data);
const u8 *MusicCmdRandomVolume(struct Channel *channel, const u8 *data);
const u8 *MusicCmdRandomPan(struct Channel *channel, const u8 *data);
const u8 *MusicCmdVolume(struct Channel *channel, const u8 *data);
const u8 *MusicCmdStartEffect(struct Channel *channel, const u8 *data);
const u8 *MusicCmdBendRange(struct Channel *channel, const u8 *data);

/* sound/music_player.c */
void MusicSetUp(const struct PlayerSetup *setup);
void MusicSetKindVolume(s32 kinds, s32 volume);
s32 MusicStartSong(const struct Song *song);
s32 MusicStartEffectPlain(s32 number);
s32 MusicStartEffect(s32 number, s32 volume, s32 pan, s32 restart, s32 priority);
void MusicStopKind(s32 kinds, s32 time);
s32 MusicCountKind(s32 kinds);
s32 MusicStop(s32 handle, s32 time);
s32 MusicCount(s32 handle);
s32 MusicSetVolume(s32 handle, s32 volume);
s32 MusicSetPan(s32 handle, s32 pan);
s32 MusicSetPitch(s32 handle, f32 pitch);
s32 MusicSetTempo(s32 handle, s32 tempo);
s32 MusicUpdate(void);
void ChannelNextNote(struct Channel *channel, s32 number);
void ChannelTellVolume(struct Channel *channel, s32 number);
void ChannelTellPitch(struct Channel *channel, s32 number);
void ChannelStartEnvelope(struct Channel *channel);
void ChannelRunEnvelope(struct Channel *channel);
void ChannelRunWobble(struct Channel *channel);
void ChannelRunVibrato(struct Channel *channel);
void ChannelReadVolume(struct Channel *channel);
void ChannelReadBend(struct Channel *channel);
f32 MusicPowerOfTwo(f32 power);
s32 MusicRandom(s32 range);
void ChannelReset(struct Channel *channel);
s32 ChannelFindFree(void);
s32 ChannelStartEffect(struct Channel *channel, s32 number, s32 volume, s32 pan, s32 priority);

/* sound/synth.c */
void SynthSetUp(const struct WaveBankFile *bank);
void SynthStartVoice(s32 number, const struct Wave *wave);
void SynthStopVoice(s32 number);
void SynthSetVolume(s32 number, s32 volume, s32 time);
void SynthSetPan(s32 number, s32 pan);
void SynthSetReverb(s32 number, s32 share);
void SynthSetPitch(s32 number, f32 speed);
void SoundMix(f32 *lr, s32 frames);

/* system/boot_flow.c */
void BootFlowInit(void);
void BootFlowWait(void);
void BootFlowChoose(void);
void BootFlowExtraScreen(void);
void BootFlowFirstScreen(void);
void BootFlowToTitle(void);

/* system/controller_pak.c */
void PakCheck(u16 pad);
void PakFindGame(u16 pad);
void PakLoadGame(u16 pad);
void PakSaveGame(u16 pad);
void PakRepair(u16 pad);
void PakListFiles(void);
void PakEraseFile(u16 file);
void PakMeasure(void);
u16 SaveValuesLookOver(s32 pad);
s32 SaveRecordsLookOver(s32 pad);

/* system/controllers.c */
void ControllersInit(void);
void ControllersRead(void);
void RumbleFind(u16 pad);
void RumbleRun(u16 pad);
void RumbleAsk(u16 pad);

/* system/data_slots.c */
void DataSlotsClear(void);
void DataSlotsFreeScene(void);

/* system/files.c */
const void *FileRecord(s32 file);
void FileLoad(s32 file, s32 slot);

/* system/game_tasks.c */
void TaskReset(void);
void TaskRunFrame(void);
void TaskDrawFrame(void);
GameTask *TaskAdd(s32 priority);
void TaskRemove(s32 id);
void TaskStart(s32 id, void (*step)(void), s32 priority);
void TaskEnd(s32 id);
void TaskSetStep(void (*step)(void), s32 which);
void TaskClearStep(s32 which);
void TaskPause(s32 id);
void TaskResume(s32 id);

/* system/main_thread.c */
void MainSetUp(void);
void TickSet(s32 hz);
void GameRun(void);

/* system/memory_blocks.c */
void MemoryInit(void);
s32 MemoryTake(u32 size);
s32 MemoryHold(const void *record);
s32 MemoryGive(s32 number);
void *MemoryAddress(s32 number);
const void *MemoryBlockTaken(s32 number, u32 *size);

/* system/return_to_title.c */
s32 AtTitle(void);
void TitleAgain(void);
void ReturnToTitle(void);

/* weapon/bomb_blast.c */
void BombBlastDraw(struct Blast *o);
void BombBlastUpdate(struct Blast *o);
void BombBlastInit(struct Blast *o);
void BombBlastMake(s32 x, s32 y, s32 z, s32 from);

/* weapon/fan.c */
void FanDraw(Fan *fan);
void FanStep(Player *p);
void FanGive(Player *p);

/* weapon/fan_lost.c */
void LostFanDraw(struct LostFan *o);
void LostFanFall(struct LostFan *o);
void LostFanInit(struct LostFan *o);
void LostFanMake(Player *p);

/* weapon/fire.c */
void RiderShotFire(Player *p);
void RiderItemUse(Player *p);

/* weapon/flying_pieces.c */
void PieceDrawIce(struct Piece *o);
void PieceDrawSnow(struct Piece *o);
void PieceFly(struct Piece *o);
void PieceInit(struct Piece *o);
void PieceMakeIce(s32 x, s32 y, s32 z, s16 piece);
void PieceMakeSnow(s32 x, s32 y, s32 z, s16 piece);

/* weapon/ghost_curse.c */
void GhostLeave(CirclingGhost *o);
void GhostRise(CirclingGhost *o);
void GhostInit(CirclingGhost *o);
void GhostMake(s16 rider);

/* weapon/hit_burst.c */
void HitBurstDraw(struct Burst *o);
void HitBurstUpdate(struct Burst *o);
void HitBurstInit(struct Burst *o);
void HitBurstMakeAtRider(s16 rider, s16 turn, s16 kind, s32 up, s32 forward);
void HitBurstMakeAtPlace(s32 x, s32 y, s32 z, s16 kind);

/* weapon/ice_block.c */
void IceBlockDraw(struct IceBlock *o);
void IceBlockUpdate(struct IceBlock *o);
void IceBlockInit(struct IceBlock *o);

/* weapon/muzzle_flash.c */
void MuzzleFlashDraw(struct Flash *o);
void MuzzleFlashUpdate(struct Flash *o);
void MuzzleFlashInit(struct Flash *o);

/* weapon/pan.c */
void PanDraw(struct Pan *o);
void PanBounce(struct Pan *o);
void PanFall(struct Pan *o);
void PanRise(struct Pan *o);
void PanInit(struct Pan *o);
void PanMakeAll(s16 from);

/* weapon/parachute.c */
void ParachuteDraw(struct Parachute *o);
void ParachuteUpdate(struct Parachute *o);
void ParachuteInit(struct Parachute *o);

/* weapon/rat_face.c */
void RatFaceSetStep(struct RatFace *o, struct FaceStep *step);
s32 RatFaceAdvance(struct RatFace *o);
void RatFaceDraw(struct RatFace *o);
void RatFaceLeave(struct RatFace *o);
void RatFaceTakeCoins(struct RatFace *o);
void RatFaceHop(struct RatFace *o);
void RatFaceHold(struct RatFace *o);
void RatFaceDrop(struct RatFace *o);
void RatFaceInit(struct RatFace *o);

/* weapon/rock.c */
void RockDraw(struct Rock *o);
void RockLie(struct Rock *o);
void RockFall(struct Rock *o);
void RockInit(struct Rock *o);

/* weapon/shot_trail.c */
void ShotTrailDraw(struct Puff *o);
void ShotTrailUpdate(struct Puff *o);
void ShotTrailInit(struct Puff *o);
void ShotTrailMake(s32 x, s32 y, s32 z, s16 index);

/* weapon/shots.c */
s32 ShotSeek(Vec3i *at, s32 reach, s16 heading, s16 owner, s16 *way);
void ShotPlainDraw(struct Shot *o);
void ShotPlainFly(struct Shot *o);
void ShotPlainInit(struct Shot *o);
void ShotIceDraw(struct Shot *o);
void ShotIceFly(struct Shot *o);
void ShotIceInit(struct Shot *o);
void ShotSnowmanDraw(struct Shot *o);
void ShotSnowmanFly(struct Shot *o);
void ShotSnowmanInit(struct Shot *o);
void SnowballDraw(struct Shot *o);
void SnowballFly(struct Shot *o);
void SnowballInit(struct Shot *o);
void SnowballThrow(s32 x, s32 y, s32 z, s16 segment, s16 heading);
void ShotBombDraw(struct Shot *o);
void ShotBombFly(struct Shot *o);
void ShotBombInit(struct Shot *o);
void ShotParachuteDraw(struct Shot *o);
void ShotParachuteFly(struct Shot *o);
void ShotParachuteInit(struct Shot *o);

/* weapon/snowman_shell.c */
void SnowmanShellDraw(struct Shell *o);
void SnowmanShellUpdate(struct Shell *o);
void SnowmanShellInit(struct Shell *o);

/* weapon/target_shot.c */
void TargetShotDraw(struct TargetShot *o);
void TargetShotFly(struct TargetShot *o);
void TargetShotInit(struct TargetShot *o);

#endif
