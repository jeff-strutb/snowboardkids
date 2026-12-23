/* functions.h: every function of the game, once, as it is defined.
 * Written by tools/fork.py --protos from the definitions in src; do not edit.
 * A record of a file's own is named by its tag. */
#ifndef SBK2_FUNCTIONS_H
#define SBK2_FUNCTIONS_H

struct Album;
struct AlbumList;
struct ArrowPairs;
struct BackLight;
struct Backdrop;
struct Background;
struct Banner;
struct Bell;
struct BlinkingPair;
struct BoardLights;
struct Boards;
struct BobbingSprite;
struct Boom;
struct BorderTask;
struct BorderWindow;
struct BossBomb;
struct BossGauge;
struct BossPiece;
struct BossRock;
struct Box;
struct BoxBurst;
struct BoxFlash;
struct Burst;
struct Bus;
struct Butterfly;
struct CameraTest;
struct Candle;
struct Car;
struct Channel;
struct CharacterModel;
struct Chase;
struct Clock;
struct CoinBanner;
struct CoinPanel;
struct CoinThief;
struct Coins;
struct CornerSign;
struct CornersFile;
struct CountCorners;
struct CountNumber;
struct CountPanel;
struct CourseMap;
struct CoursePicture;
struct CourseRider;
struct CourseSigns;
struct Crab;
struct Credits;
struct CreditsWalker;
struct CutsceneActor;
struct CutsceneCamera;
struct CutsceneCommand;
struct CutsceneEvent;
struct CutscenePlayer;
struct CutsceneScript;
struct CutsceneTrack;
struct DesignList;
struct Dish;
struct DoorSign;
struct Drop;
struct DroppedCoin;
struct DroppedDesign;
struct DroppedItem;
struct Duo;
struct EndPuff;
struct EntryList;
struct FadingRow;
struct FadingSheet;
struct FallingWeight;
struct FarModel;
struct Flake;
struct FlakeMaker;
struct Flame;
struct Flight;
struct Flyer;
struct FlyerMaker;
struct Ghost;
struct GhostMaker;
struct GoalClock;
struct GoalGate;
struct GoodsPanel;
struct Greeting;
struct GrowingLight;
struct GrowingMark;
struct Gun;
struct HauntingGhost;
struct HeldModel;
struct Helicopter;
struct HelpWindow;
struct Hopper;
struct IrisTask;
struct ItemBox;
struct ItemBoxes;
struct ItemNames;
struct ItemPanel;
struct Keeper;
struct KindNames;
struct LaidRock;
struct LapPanel;
struct LapsWindow;
struct Leaner;
struct Leaning;
struct Leaper;
struct LeapingSprite;
struct Lessons;
struct LetterTask;
struct LetterWindow;
struct LiftFlyer;
struct LiftGate;
struct LiftSeat;
struct LightSpot;
struct LineSound;
struct Logos;
struct LyingItems;
struct MenuEntry;
struct MenuLines;
struct MessageFile;
struct Mix;
struct ModelThing;
struct MotionFile;
struct MotionKey;
struct NoteWindow;
struct OptionsFrames;
struct OptionsNames;
struct OptionsScene;
struct OptionsSwitches;
struct OptionsTitle;
struct Orbit;
struct OverheadMark;
struct OverheadSign;
struct PakFile;
struct PakWindow;
struct PartLink;
struct PassingMaker;
struct PassingSprite;
struct PathMaker;
struct Pattern;
struct PausePanel;
struct PictureBoards;
struct PictureRow;
struct PlaceFinder;
struct PlacePanel;
struct PlaceTask;
struct PlayerMarks;
struct PlayerSetup;
struct PointPanel;
struct Post;
struct Price;
struct PrizePanel;
struct ProgressBar;
struct Prompt;
struct Puff;
struct PushStart;
struct QualityBars;
struct QualityMarks;
struct QualityNames;
struct QualityNumbers;
struct QuestionPointer;
struct QuestionWindow;
struct Rabbit;
struct Radio;
struct RepeatedSound;
struct RepeatedSoundAt;
struct Resampler;
struct Reveal;
struct RiderModel;
struct RiderPuff;
struct RiderSelect;
struct Ring;
struct RocketFan;
struct Roller;
struct RollerMaker;
struct RowPicture;
struct RowTask;
struct Rumble;
struct ScrollingStrip;
struct SheetPicture;
struct ShopArrows;
struct ShopBoard;
struct ShopMoney;
struct ShopRoom;
struct ShotCamera;
struct ShotCount;
struct ShownBoard;
struct ShownRider;
struct SignWatch;
struct Slab;
struct SlidingDoor;
struct SlidingThing;
struct SlotArrows;
struct SlotHelp;
struct SlotLabel;
struct SlotMoney;
struct SlotNumbers;
struct SlotRow;
struct Snatcher;
struct Snowfall;
struct SongFile;
struct SongWordsFile;
struct Sparks;
struct SpeechBalloon;
struct Spray;
struct SpringPost;
struct SpriteSheet;
struct SpriteThing;
struct StartGate;
struct StartSignal;
struct Strengths;
struct SynthTables;
struct ThiefStep;
struct Thrower;
struct Thrown;
struct ThrownMaker;
struct TileMapFile;
struct TimePanel;
struct Title;
struct TitleBackdrop;
struct TitleRider;
struct TownCamera;
struct TownDoor;
struct TownFigure;
struct TownPeople;
struct TownWalk;
struct Townsperson;
struct TrackDraw;
struct TrailPuff;
struct TrickBanner;
struct TrickTrail;
struct TurningModel;
struct TwinFlash;
struct TwinGlow;
struct Ufo;
struct UnfoldingSign;
struct WakingLights;
struct WakingSound;
struct Walker;
struct Wave;
struct WaveBankFile;
struct WayOutArrow;
struct WaysOut;
struct Wheel;
struct WornFan;
struct WornModel;
struct WornRocket;
union CutsceneData;

/* course/blinking_pair.c */
void BlinkingPairSetUp(struct BlinkingPair *task);
void BlinkingPairRun(struct BlinkingPair *task);
void BlinkingPairEnd(struct BlinkingPair *task);

/* course/bouncing_rollers.c */
void RollerDraw(struct Roller *roller);
void RollerHitRiders(struct Roller *roller);
void RollerSetUp(struct Roller *roller);
void RollerRunHigh(struct Roller *roller);
void RollerRunLow(struct Roller *roller);
void RollerEnd(struct Roller *roller);
void RollerMakerSetUp(struct RollerMaker *maker);
void RollerMakerRun(struct RollerMaker *maker);

/* course/clinging_ghosts.c */
void ClingingGhostDraw(struct Ghost *o);
void ClingingGhostStart(struct Ghost *o);
void ClingingGhostEnd(struct Ghost *o);
s32 ClingingGhostMove(struct Ghost *o);
void ClingingGhostAppear(struct Ghost *o);
void ClingingGhostDrift(struct Ghost *o);
void ClingingGhostFade(struct Ghost *o);
void ClingingGhostMakerStart(struct GhostMaker *o);
void ClingingGhostMakerRun(struct GhostMaker *o);

/* course/course_files.c */
const CourseFacts *CourseFactsFind(s32 course);
const GroundFile *CourseLoadFirstFile(s32 course);
const struct SpriteSheet *CourseLoadSecondFile(s32 course);
const void *CourseLoadPlainFile(s32 course);
const void *CourseLoadThirdFile(s32 course);
const ModelLists *CourseFirstRecord(s32 course);
const ModelLists *CourseSecondRecord(s32 course);
const ModelLists *CourseThirdRecord(s32 course);
const void *CommonLoadPlainFile(void);
const void *CommonLoadPackedFile(void);
const struct SpriteSheet *CourseThingsLoadLargeFile(void);
const struct SpriteSheet *CourseThingsLoadSecondSmall(void);
const struct SpriteSheet *CourseThingsLoadThirdSmall(void);
const struct SpriteSheet *CourseThingsLoadFourthSmall(void);
const struct SpriteSheet *CourseThingsLoadFirstSmall(void);

/* course/course_gun.c */
void CourseGunLoad(struct Gun *o);
void CourseGunRun(struct Gun *o);
void CourseGunEnd(struct Gun *o);
void SnatchersAndGunMake(void);

/* course/course_setup.c */
void CourseSceneryMake(s32 course);
void CourseLeapingSpriteMake(void);
void CourseCoinsMake(s32 course);
void CourseItemBoxesMake(s32 course);
void CourseThingsMake(s32 course, s32 rider_count);

/* course/drifting_sprites.c */
void PassingSpriteStart(struct PassingSprite *o);
void PassingSpriteEnd(struct PassingSprite *o);
void PassingSpriteFly(struct PassingSprite *o);
void PassingSpriteMakerStart(struct PassingMaker *o);
void PassingSpriteMakerRun(struct PassingMaker *o);
void BobbingSpriteStart(struct BobbingSprite *o);
void BobbingSpriteRun(struct BobbingSprite *o);
void BobbingSpriteEnd(struct BobbingSprite *o);
void BobbingSpritesMake(s32 which);

/* course/fading_sheet.c */
void LightSheetSetUp(struct FadingSheet *sheet);
void LightSheetShow(struct FadingSheet *sheet);
void LightSheetFadeIn(struct FadingSheet *sheet);
void LightSheetStay(struct FadingSheet *sheet);
void LightSheetFadeOut(struct FadingSheet *sheet);
void LightSheetEnd(struct FadingSheet *sheet);
void LightSheetPictureLoad(struct FadingSheet *sheet);
void LightSheetDrawSolid(struct FadingSheet *sheet);
void LightSheetDrawEdges(struct FadingSheet *sheet);
void LightSheetDrawClear(struct FadingSheet *sheet);
void LightSheetMake(s16 gate);

/* course/flapping_wings.c */
void FlappingWingsDraw(struct LiftFlyer *flier);
void FlappingWingsInit(struct LiftFlyer *flier);

/* course/goal_gate.c */
void GoalGateLoad(struct GoalGate *o);
void GoalGateReady(struct GoalGate *o);
void GoalGateDraw(struct GoalGate *o);
void GoalGateFree(struct GoalGate *o);
void GoalGateMake(s32 rider);

/* course/ground_cells.c */
void GroundInit(Ground *ground);
s64 GroundLineSide(s32 x, s32 z, s32 x0, s32 z0, s32 x1, s32 z1);
u16 GroundCellFind(const Ground *ground, u16 cell, const Vec3i *at);
s32 GroundWallsPush(const Ground *ground, u16 cell, const Vec3i *at, s32 radius, Vec3i *push);
s32 GroundFloorHeight(const Ground *ground, u16 cell, const Vec3i *at);
s32 GroundFloorPlane(const Ground *ground, u16 cell, const Vec3i *at, Vec3i *normal);
s16 GroundCellAlong(const Ground *ground, u16 cell, const Vec3i *at);
s16 GroundCellNumber(const Ground *ground, u16 cell);
s32 GroundRoofRoom(const Ground *ground, u16 cell, const Vec3i *at, s32 height);
u16 GroundChainEnd(const Ground *ground, Vec3i *out);
u16 GroundCellSearch(const Ground *ground, const Vec3i *at);
void GroundFloorKind(const Ground *ground, u16 cell, const Vec3i *at, u8 *kind, u8 *mark);
u16 GroundCellEnds(const Ground *ground, u16 cell, Vec3i *start, Vec3i *end);
u16 GroundCellNext(const Ground *ground, u16 cell);
s32 GroundKindGroup(s32 kind);

/* course/ground_lookup.c */
s32 GroundHeightGet(const Ground *ground, u16 cell, const Vec3i *at);
s32 GroundHeightAndNormal(const Ground *ground, u16 cell, const Vec3i *at, s32 unused, Vec3i *normal);
void GroundKindGet(const Ground *ground, u16 cell, const Vec3i *at, u8 *kind, u8 *mark);
s32 GroundRoomAbove(const Ground *ground, u16 cell, const Vec3i *at, s32 height);

/* course/hoppers.c */
void HopperDraw(struct Hopper *o);
void HopperPushRiders(struct Hopper *o);
void HopperStart(struct Hopper *o);
void HopperRest(struct Hopper *o);
void HopperHopHigh(struct Hopper *o);
void HopperHopLow(struct Hopper *o);
void HopperEnd(struct Hopper *o);
void HoppersMake(void);

/* course/leaping_model.c */
void LeapingModelLoad(struct Leaper *o);
void LeapingModelWait(struct Leaper *o);
void LeapingModelLeap(struct Leaper *o);
void LeapingModelEnd(struct Leaper *o);

/* course/leaping_sprite.c */
void LeapingSpriteLoad(struct LeapingSprite *o);
void LeapingSpritePlace(struct LeapingSprite *o);
void LeapingSpriteDraw(struct LeapingSprite *o);
void LeapingSpriteWait(struct LeapingSprite *o);
void LeapingSpriteLeap(struct LeapingSprite *o);
void LeapingSpriteFree(struct LeapingSprite *o);

/* course/lift_flyer.c */
void LiftFlyerCarryLevel(struct LiftFlyer *o);
void LiftFlyerClimb(struct LiftFlyer *o);
void LiftFlyerToTop(struct LiftFlyer *o);
void LiftFlyerArrive(struct LiftFlyer *o);
void LiftFlyerHover(struct LiftFlyer *o);
void LiftFlyerDrop(struct LiftFlyer *o);
void LiftFlyerFree(struct LiftFlyer *o);
struct LiftFlyer *LiftFlyerMake(Player *rider);

/* course/lift_gate.c */
void LiftGateLoad(struct LiftGate *o);
void LiftGateDraw(struct LiftGate *o);
void LiftGateFree(struct LiftGate *o);

/* course/lift_seat.c */
void LiftSeatLoad(struct LiftSeat *o);
void LiftSeatLeave(struct LiftSeat *o);
void LiftSeatRise(struct LiftSeat *o);
void LiftSeatToTop(struct LiftSeat *o);
void LiftSeatComeUp(struct LiftSeat *o);
void LiftSeatPassTop(struct LiftSeat *o);
void LiftSeatSwing(struct LiftSeat *o);
void LiftSeatGoBack(struct LiftSeat *o);
void LiftSeatSink(struct LiftSeat *o);
void LiftSeatFree(struct LiftSeat *o);

/* course/line_sound.c */
void LineSoundSetUp(struct LineSound *task);
void LineSoundRun(struct LineSound *task);

/* course/passing_car.c */
void PassingCarLoad(struct Car *o);
void PassingCarWait(struct Car *o);
void PassingCarDrive(struct Car *o);
void PassingCarEnd(struct Car *o);

/* course/path_flyer.c */
void PathFlyerStart(struct Flyer *o);
void PathFlyerFly(struct Flyer *o);
void PathFlyerEnd(struct Flyer *o);
void PathFlyerMakerStart(struct FlyerMaker *o);
void PathFlyerMakerRun(struct FlyerMaker *o);

/* course/picture_boards.c */
void PictureBoardsLoad(struct PictureBoards *o);
void PictureBoardsSetOut(struct PictureBoards *o);
void PictureBoardsRun(struct PictureBoards *o);
void PictureBoardsFree(struct PictureBoards *o);
void PictureBoardsDraw(struct PictureBoards *o);
void PictureBoardsMake(s32 course, s32 set);

/* course/placed_coins.c */
void PlacedCoinsLoad(struct Coins *o);
void PlacedCoinsSetOut(struct Coins *o);
void PlacedCoinsRun(struct Coins *o);
void PlacedCoinsFree(struct Coins *o);
void PlacedCoinsLook(void *task);
void PlacedCoinsDraw(struct Coins *o);
void PlacedCoinsMake(s32 set);

/* course/ridden_slabs.c */
void RiddenSlabInit(struct Slab *slab);
void RiddenSlabCarry(struct Slab *slab);
void RiddenSlabFree(struct Slab *slab);
void RiddenSlabMake(s32 number);

/* course/scrolling_strip.c */
void ScrollingStripLoad(struct ScrollingStrip *o);
void ScrollingStripRun(struct ScrollingStrip *o);
void ScrollingStripFree(struct ScrollingStrip *o);
void ScrollingStripPicture(struct ScrollingStrip *o);
void ScrollingStripDrawSolid(struct ScrollingStrip *o);
void ScrollingStripDrawCutOut(struct ScrollingStrip *o);
void ScrollingStripDrawClear(struct ScrollingStrip *o);
void ScrollingStripMake(const ModelLists *lists, s32 course, s32 speed_s, s32 speed_t, s32 picture, s32 many_colors);

/* course/sliding_doors.c */
void SlidingDoorSetUp(struct SlidingDoor *door);
void SlidingDoorRun(struct SlidingDoor *door);
void SlidingDoorEnd(struct SlidingDoor *door);
void SlidingDoorsMake(void);

/* course/snatching_arms.c */
void SnatcherStart(struct Snatcher *o);
void SnatcherDraw(struct Snatcher *o);
void SnatcherLurk(struct Snatcher *o);
void SnatcherSink(struct Snatcher *o);
void SnatcherStayAway(struct Snatcher *o);
void SnatcherEnd(struct Snatcher *o);

/* course/snowfall.c */
void SnowfallInit(struct Snowfall *snow);
void SnowfallStrew(struct Snowfall *snow);
void SnowfallRun(struct Snowfall *snow);
void SnowfallFree(struct Snowfall *snow);
void SnowfallMakeForRace(void);
void SnowfallMakeForScene(View *view);

/* course/spring_posts.c */
void SpringPostSetUp(struct SpringPost *post);
void SpringPostRun(struct SpringPost *post);
void SpringPostEnd(struct SpringPost *post);
void SpringPostsMake(void);

/* course/start_gate.c */
void StartGateInit(struct StartGate *gate);
void StartGateRun(struct StartGate *gate);
void StartGateFree(struct StartGate *gate);

/* course/swinging_bell.c */
void SwingingBellLoad(struct Bell *o);
void SwingingBellRun(struct Bell *o);
void SwingingBellEnd(struct Bell *o);

/* course/swinging_thrower.c */
void SwingingThrowerLoad(struct Thrower *o);
void SwingingThrowerRun(struct Thrower *o);
void SwingingThrowerEnd(struct Thrower *o);

/* course/target_boards.c */
void TargetBoardsLoad(struct Boards *boards);
void TargetBoardsSetUp(struct Boards *boards);
void TargetBoardsRun(struct Boards *boards);
void TargetBoardsEnd(struct Boards *boards);
s32 TargetBoardsHitTest(const Vec3i *at, s32 radius);
void TargetBoardsDraw(struct Boards *boards);
void TargetBoardsMake(s16 kind);

/* course/thrown_things.c */
void ThrownThingStart(struct Thrown *o);
void ThrownThingRun(struct Thrown *o);
void ThrownThingEnd(struct Thrown *o);
void ThrownThingMakerStart(struct ThrownMaker *o);
void ThrownThingMakerRun(struct ThrownMaker *o);

/* course/track_draw.c */
void TrackLoad(struct TrackDraw *o);
void TrackChooseDraw(struct TrackDraw *o);
void TrackDrawPlain(struct TrackDraw *o);
void TrackDrawWithCave(struct TrackDraw *o);
void TrackFree(struct TrackDraw *o);
void TrackMake(s32 course);

/* course/tumbling_flyers.c */
void TumblingFlyerSetUp(struct Flyer *flyer);
void TumblingFlyerCross(struct Flyer *flyer);
void TumblingFlyerMeet(struct Flyer *flyer);
void TumblingFlyerBurst(struct Flyer *flyer);
void TumblingFlyerEnd(struct Flyer *flyer);
void TumblingFlyerMakerSetUp(struct FlyerMaker *maker);
void TumblingFlyerMakerRun(struct FlyerMaker *maker);

/* course/turning_model.c */
void TurningModelSetUp(struct TurningModel *task);
void TurningModelRun(struct TurningModel *task);
void TurningModelEnd(struct TurningModel *task);

/* course/waking_lights.c */
void WakingLightsLoad(struct WakingLights *o);
void WakingLightsPlace(struct WakingLights *o);
void WakingLightsRun(struct WakingLights *o);
void WakingLightsEnd(struct WakingLights *o);
void WakingLightsDraw(struct WakingLights *o);
void WakingLightsSoundStart(struct WakingSound *o);
void WakingLightsSoundRun(struct WakingSound *o);

/* course/wheel_model.c */
void WheelModelLoad(struct Wheel *o);
void WheelModelRun(struct Wheel *o);
void WheelModelEnd(struct Wheel *o);

/* draw/billboard.c */
s32 SheetKindCount(void);
s32 SheetAnimationCount(s32 kind);
u8 SheetAnimationWay(s32 kind, s32 animation);
void BillboardDraw(Billboard *work);
void BillboardDrawFaded(Billboard *work);
void BillboardDrawTurned(Billboard *work);
void BillboardAdd(s32 view, Billboard *board);
void BillboardAddFaded(s32 view, Billboard *board);
void BillboardAddTurned(s32 view, Billboard *board);
void SpriteSetFirstMark(WorldSprite *sprite);
void SpriteClearFirstMark(WorldSprite *sprite);
s32 SpriteHasFirstMark(WorldSprite *sprite);
void SpriteSetSecondMark(WorldSprite *sprite);
void SpriteClearSecondMark(WorldSprite *sprite);
s32 SpriteHasSecondMark(WorldSprite *sprite);
s32 SpriteOpen(WorldSprite *sprite, s16 kind);
const struct SpriteSheet *SpriteSheetLoad(s16 kind);
void SpriteClose(WorldSprite *sprite);
void SpritePlay(WorldSprite *sprite, s32 speed, s16 animation, s32 times);
s32 SpriteAdvance(WorldSprite *sprite, s32 speed);
void SpriteDraw(WorldSprite *sprite, s32 view, s32 x, s32 y, s32 z, s32 scale_x, s32 scale_y, s16 roll, u8 flip);
void SpriteDrawFaded(WorldSprite *sprite, s32 view, s32 x, s32 y, s32 z, s32 scale_x, s32 scale_y, s16 roll, u8 flip, u8 alpha);
void SpriteDrawTinted(WorldSprite *sprite, s32 view, s32 x, s32 y, s32 z, s32 scale_x, s32 scale_y, s16 roll, u8 flip, u8 alpha, s16 palette);
s32 SpriteWidth(WorldSprite *sprite);

/* draw/camera_model.c */
void CameraModelDraw(Model *model);
void CameraModelShow(u16 view, Model *model);

/* draw/empty_window_part.c */
s32 EmptyWindowPartAnswer(void);

/* draw/frame_build.c */
void PictureInit(void);
void PictureBuild(void);
void PictureBuildPaused(void);

/* draw/frame_memory.c */
void PictureMemoryTake(void);
void PictureMemoryEmpty(s32 which);
void *PictureAlloc(u32 size);
void NodeMemoryTake(void);
void NodeMemoryEmpty(void);
void *NodeAlloc(u32 size);
void *NodeAllocAny(u32 size);
s32 NodeMemoryHas(const void *place);
const void *DrawOwner(const void *record);
void DrawListMemoryTake(void);
void DrawListBegin(s32 which);
s32 DrawListFull(void);

/* draw/iris.c */
void IrisShapeBegin(struct IrisTask *work);
void IrisBlackDraw(struct IrisTask *work);
void IrisAddBlack(struct IrisTask *work);
void IrisAddShape(struct IrisTask *work);
void IrisTurnOn(Iris *iris);
void IrisTurnOff(Iris *iris);
void IrisSetPlace(Iris *iris, const Vec3i *place);
void IrisSetSize(Iris *iris, s32 size);
void IrisSetShape(Iris *iris, s32 shape);
void IrisSetColor(Iris *iris, s32 red, s32 green, s32 blue);
void IrisSizeTo(Iris *iris, s32 size, s16 time);
void IrisMoveTo(Iris *iris, const Vec3i *place, s16 time);
void IrisOpen(Iris *iris, u16 number, u8 priority, u16 id, u8 shape, u16 kind, u16 task_id);
void IrisClose(Iris *iris);
void IrisLoad(struct IrisTask *work);
void IrisUpdate(struct IrisTask *work);
void IrisEnd(struct IrisTask *work);

/* draw/letter_sheets.c */
const struct SpriteSheet *LettersLoad(u8 which);

/* draw/letter_window.c */
u8 LetterWindowIsShown(struct LetterWindow *window);
void LetterWindowMake(struct LetterWindow *window, View *view, s16 x, s16 y, u16 column_count, u16 row_count);
void LetterWindowClose(struct LetterWindow *window);
void LetterWindowSetRowPalette(struct LetterWindow *window, s16 row, u16 palette);
void LetterWindowPutLetter(struct LetterWindow *window, s16 column, s16 row, u8 letter);
void LetterWindowPutText(struct LetterWindow *window, s16 column, s16 row, const char *text);
void LetterWindowPutColouredText(struct LetterWindow *window, s16 column, s16 row, const char *text, u16 palette);
void LetterWindowFill(struct LetterWindow *window, s16 column, s16 row, u16 width, u16 height, u8 letter);
void LetterWindowMoveCursor(struct LetterWindow *window, s16 column, s16 row);
void LetterWindowSetCursorPalette(struct LetterWindow *window, u8 palette);
void LetterWindowSetCursorLetters(struct LetterWindow *window, const char *text);
void LetterWindowSetShown(struct LetterWindow *window, u8 shown);
void LetterWindowStart(struct LetterTask *o);
void LetterWindowDraw(struct LetterTask *o);
void LetterWindowEnd(struct LetterTask *o);

/* draw/letters.c */
void LettersWrite(const struct SpriteSheet *sheet, const u16 *text, s16 x, s16 y, u8 shade, u8 alpha, u8 palette, u8 view, u8 layer);
void LettersDrawLine(Letters *line);
void LettersDrawLineStart(Letters *line);
void LettersWriteStart(const struct SpriteSheet *sheet, const u16 *text, s16 x, s16 y, u8 shade, u8 alpha, u8 palette, u8 limit, u8 view, u8 layer);
void LettersDrawOne(s16 x, s16 y, u16 picture, s32 shade, u16 alpha, u16 palette, const struct SpriteSheet *sheet);
void LettersWritePlain(const struct SpriteSheet *sheet, const u16 *text, s16 x, s16 y, u8 shade, u8 palette, u8 view, u8 layer);

/* draw/lit_models.c */
void LitModelDrawThird(Model *parts);
void LitModelShow(s32 view, Model *parts, s32 count);

/* draw/mark_text.c */
void MarkTextDraw(const char *text, s16 x, s16 y, s16 alpha, const struct SpriteSheet *sheet, s16 view, s16 layer);

/* draw/menu_room.c */
void MenuRoomBegin(s32 menu);
void MenuRoomEnd(void);
s32 MenuRoomNow(void);
void MenuRoomDraw(s32 menu, s32 before);
void MenuRoomPlace(s32 *x, s32 *y, s32 *width, s32 *height);
void MenuPieceBegin(s32 piece, s32 x, s32 y, s32 k, s32 to_x, s32 to_y);

/* draw/message_files.c */
const FileId *MessageFileTable(void);
s32 MessageFileCount(void);
const struct MessageFile *MessageFileLoad(s16 number);
const u16 *MessageFind(const struct MessageFile *file, s32 group, s32 number);
s16 MessageLongestLine(const u16 *message);
s16 MessageWidth(const u16 *message);
s16 MessageLineEnds(const u16 *message);
s16 MessageGroupCount(const struct MessageFile *file, s32 group, s32 number);

/* draw/model_draw.c */
void ModelLightsSet(const u8 *light, const u8 *shade);
s32 ModelMirror(const ModelLists *lists, const Xform *at);
void ModelFilesSet(const Model *model);
void FullModelSetUp(Model *model);
void FullModelDrawFirst(Model *model);
void FullModelDrawSecond(Model *model);
void FullModelDrawThird(Model *model);
void FullModelShow(s32 view, Model *model);
void ModelSetUp(Model *model);
void ModelDrawFirst(Model *model);
void ModelDrawSecond(Model *model);
void ModelDrawThird(Model *model);
void ModelShow(s32 view, Model *model);
void SeenModelDrawFirst(Model *model);
void SeenModelDrawSecond(Model *model);
void SeenModelDrawThird(Model *model);
void SeenModelShow(s32 view, Model *model);
void FadedModelDrawFirst(Model *model);
void FadedModelDrawSecond(Model *model);
void FadedModelDrawThird(Model *model);
void FadedModelShow(s32 view, Model *model);
void FacingModelSetUp(Model *model);
void FacingModelDrawFirst(Model *model);
void FacingModelDrawSecond(Model *model);
void FacingModelDrawThird(Model *model);
void FacingModelShow(s32 view, Model *model);
void ModelRowSetUp(Model *models);
void ModelRowMemberSetUp(Model *models, s32 i);
void ModelRowDrawFirst(Model *models);
void ModelRowDrawSecond(Model *models);
void ModelRowDrawThird(Model *models);
void ModelRowShow(s32 view, Model *models, s32 count);
void LitSingleSetUp(Model *model);
void LitSingleDrawFirst(Model *model);
void LitSingleDrawSecond(Model *model);
void LitSingleDrawThird(Model *model);
void LitSingleShow(s32 view, Model *model);
void LitModelDrawFirst(Model *models);
void LitModelDrawSecond(Model *models);

/* draw/palette_tint.c */
void PaletteTintOpen(PaletteTint *tint, const struct SpriteSheet *sheet);
void PaletteTintReset(PaletteTint *tint);
void PaletteTintApply(PaletteTint *tint, s32 red, s32 green, s32 blue, s32 percent);

/* draw/puffs.c */
s32 PuffMakePlain(Actor *figure, s16 view, s16 animation, s16 time, const Vec3i *offset, s32 scale, s8 flip);
s32 PuffMake(Actor *figure, s16 view, s16 animation, s16 time, const Vec3i *offset, s32 scale, s8 flip, u8 kind, u8 id, s16 roll);
s32 PuffMakeOn(Actor *figure, s16 view, s16 animation, s16 time, const Vec3i *offset, s32 scale, s8 flip, u8 kind, u8 id, s16 roll, s16 on_bone);
Xform *PuffBase(Actor *figure, s16 on_bone);
void PuffStillStart(struct Puff *work);
void PuffStillUpdate(struct Puff *work);
void PuffStillEnd(struct Puff *work);
void PuffGrowStart(struct Puff *work);
void PuffGrowUpdate(struct Puff *work);
void PuffGrowEnd(struct Puff *work);
void PuffRingStart(struct Puff *work);
void PuffRingUpdate(struct Puff *work);
void PuffRingEnd(struct Puff *work);
void PuffSpinStart(struct Puff *work);
void PuffSpinUpdate(struct Puff *work);
void PuffSpinEnd(struct Puff *work);
void PuffSinkStart(struct Puff *work);
void PuffSinkUpdate(struct Puff *work);
void PuffSinkEnd(struct Puff *work);
void PuffFadeStart(struct Puff *work);
void PuffFadeUpdate(struct Puff *work);
void PuffFadeEnd(struct Puff *work);
void PuffSwingStart(struct Puff *work);
void PuffSwingUpdate(struct Puff *work);
void PuffSwingEnd(struct Puff *work);

/* draw/sliding_texture.c */
void SlidingTextureLoad(SlidingPart *m);
void SlidingDrawSolid(SlidingPart *m);
void SlidingDrawClear(SlidingPart *m);
void SlidingDrawLast(SlidingPart *m);
void SlidingAdd(u16 view, SlidingPart *m);
void SlidingFadedTextureLoad(SlidingPart *m);
void SlidingFadedDrawSolid(SlidingPart *m);
void SlidingFadedDrawClear(SlidingPart *m);
void SlidingFadedDrawLast(SlidingPart *m);
void SlidingFadedAdd(u16 view, SlidingPart *m);

/* draw/small_letters.c */
void SmallLettersSet(const struct SpriteSheet *sheet);
s32 SmallLettersThere(void);
void SmallLettersDraw(Label *label);
void SmallLettersShow(s16 x, s16 y, u16 palette, const char *text, s32 view, s32 layer);
void SmallLettersDrawDark(Label *label);

/* draw/sprite_sheet.c */
void SheetFindPicture(const struct SpriteSheet *sheet, u16 number, FoundPicture *found);
void SheetFindRecolored(const struct SpriteSheet *sheet, u16 number, u8 palette, FoundPicture *found);

/* draw/sprites.c */
const SbkPalette *SheetPalette(const struct SpriteSheet *sheet, const struct SheetPicture *picture, s32 number);
void SheetSpriteBegin(void);
void SheetSpriteBind(const struct SpriteSheet *sheet, const struct SheetPicture *picture, s32 palette);
void SheetSpriteDraw(Sprite *s);
void SheetSpriteDrawPalette(Sprite *s);
void SheetSpriteDrawHalf(Sprite *s);
void SheetSpriteDrawHalfPalette(Sprite *s);
void SheetSpriteDrawPart(PartSprite *s);
void SheetSpriteDrawScaledLit(ScaledSprite *s);
void SheetSpriteDrawScaledFaded(ScaledSprite *s);
void SheetSpriteDrawLit(LitSprite *s);
void SheetSpriteDrawFaded(LitSprite *s);
void SheetSpriteDrawBlended(BlendedSprite *s);
void SheetSpriteDrawFlash(LitSprite *s);
void SheetSpriteDrawRow(ScaledSprite *s);
void SheetSpriteLoadTexture(const struct SheetPicture *picture);
void SheetSpriteMakeWhitePalette(void);

/* draw/taps.c */
void TapButton(u16 view, s32 x, s32 y, s32 width, s32 height, u16 buttons);
s32 TapRow(u16 view, s32 x, s32 y, s32 width, s32 height, s32 row, s32 cursor, u16 buttons);
s32 TapColumn(u16 view, s32 x, s32 y, s32 width, s32 height, s32 column, s32 cursor, u16 buttons);

/* draw/tile_map.c */
void TileMapDraw(TileMap *map);
void TileMapInit(TileMap *map, const struct TileMapFile *file);

/* draw/twin_flash.c */
void TwinFlashLoad(struct TwinFlash *work);
void TwinFlashUpdate(struct TwinFlash *work);
void TwinFlashEnd(struct TwinFlash *work);
void TwinFlashMake(const Vec3i *first, const Vec3i *second, const Vec3i *speed, s32 kind);
const struct SpriteSheet *FlashSheetLoad(void);
const struct CornersFile *FlashCornersLoad(void);
void *FlashSheetFree(const struct SpriteSheet *sheet);
void *FlashCornersFree(const void *corners);

/* draw/twin_glow.c */
void TwinGlowLoad(struct TwinGlow *work);
void TwinGlowUpdate(struct TwinGlow *work);
void TwinGlowEnd(struct TwinGlow *work);
void TwinGlowMake(const Vec3i *first, const Vec3i *second, const Vec3i *speed);

/* draw/views.c */
void ScreenShift(void);
void ViewReset(void);
void ViewPlaceAll(void);
void ViewMiddle(u16 number, s32 *x, s32 *y);
s32 ViewFromLeft(u16 number, s32 x);
s32 ViewFromRight(u16 number, s32 x);
s32 ViewFromTop(u16 number, s32 y);
s32 ViewFromBottom(u16 number, s32 y);
void ViewSetPlace(View *view, s16 x, s16 y, s16 left, s16 top, s16 right, s16 bottom);
void ViewSetScale(View *view, f32 width, f32 height);
void ViewSetLens(View *view, f32 fov, f32 aspect, f32 near, f32 far);
void ViewEmpty(View *view);
void ViewAdd(View *view, View *parent, u16 number, u8 priority, u8 kind);
void ViewNothing(void);
void ViewGroupSetLights(u16 group, u16 count, const LightSource *sources, const u8 *ambient);
void ViewGroupSetCamera(u16 group, const Xform *camera);
void ViewFade(View *view, u8 target, u8 steps);
void ViewFadeById(u16 number, u8 target, u8 steps);
u8 ViewFadeLeft(View *view);
void ViewSetFadeColour(View *view, u8 red, u8 green, u8 blue);
void ViewGroupSetFog(u16 group, s16 near, s16 far, u8 red, u8 green, u8 blue);
void ViewClearColour(View *view, u8 red, u8 green, u8 blue);
void ViewKeepColour(View *view);
void ViewClearDepth(View *view);
void ViewKeepDepth(View *view);
void ViewSetGroup(View *view, u16 group);
void ViewRemove(View *view);
void DrawAdd(u16 number, u8 layer, void (*draw)(void *), void *arg);
void ViewLook(u16 number, void (*look)(void *), void *arg);
void DrawAddToView(View *view, u8 layer, void (*draw)(void *), void *arg);
void DrawAddToGroup(u16 group, u8 layer, void (*draw)(void *), void *arg);
s32 PlaceTooFar(const Vec3i *place);
s32 PlaceWasTooFar(const Vec3i *place);

/* draw/window_border.c */
void WindowBorderMake(struct BorderWindow *window, View *view, s16 x, s16 y, u16 width, u16 height, u8 red, u8 green, u8 blue);
void WindowBorderSetPlace(struct BorderWindow *window, s16 x, s16 y, u16 width, u16 height);
void WindowBorderSetCorners(struct BorderWindow *window, s32 left, s32 top, s32 right, s32 bottom);
void WindowBorderSetColour(struct BorderWindow *window, u8 red, u8 green, u8 blue);
void WindowBorderShow(struct BorderWindow *window);
void WindowBorderHide(struct BorderWindow *window);
void WindowBorderThirdState(struct BorderWindow *window);
void WindowBorderStart(struct BorderTask *o);
void WindowBorderDraw(struct BorderTask *o);
void WindowBorderEnd(struct BorderTask *o);

/* draw/window_frame.c */
void RectFill(FillRect *rect);
void WindowFrameDrawColour(const struct SpriteSheet *sheet, s16 x, s16 y, s16 width, s16 height, u8 cursor, u8 brightness, u8 red, u8 green, u8 blue, u8 alpha, u8 view, u8 layer);
void WindowFrameDraw(const struct SpriteSheet *sheet, s16 x, s16 y, s16 width, s16 height, u8 cursor, u8 brightness, u8 alpha, u8 view, u8 layer);
void RectFillFlat(FillRect *rect);

/* draw/world_pictures.c */
void WorldPictureDraw(WorldPicture *picture);
void WorldPictureShow(u16 view, WorldPicture *picture);
void TurnedPictureDraw(TurnedPicture *picture);
void TurnedPictureShow(u16 view, TurnedPicture *picture);
void WidePictureDraw(WorldPicture *picture);
void WidePictureShow(u16 view, WorldPicture *picture);
void FadedPictureDraw(WorldPicture *picture);
void FadedPictureShow(u16 view, WorldPicture *picture);
void SmallFadedPictureDraw(WorldPicture *picture);
void SmallFadedPictureShow(u16 view, WorldPicture *picture);
void WorldPictureSetFrame(WorldPicture *picture, const struct SpriteSheet *sheet, u16 frame);
void WorldPictureSetFrameColours(WorldPicture *picture, const struct SpriteSheet *sheet, u16 frame, u8 palette);

/* math/direction.c */
s32 DirectionOfLine(s32 x, s32 z);
s16 DirectionBetween(s32 from_x, s32 from_z, s32 to_x, s32 to_z);

/* math/look_at.c */
void XformLookAt(const Vec3i *from, const Vec3i *to, Xform *out);
void MirrorDirections(const Xform *eye, const Xform *model, f32 *at_x, f32 *at_y, f32 *at_z, f32 *up_x, f32 *up_y, f32 *up_z);

/* math/matrix_words.c */
void MatrixFromXform(const Xform *from, Mtx *to);
void MatrixFromXformSmall(const Xform *from, Mtx *to);
void MatrixFromXformSmallest(const Xform *from, Mtx *to);

/* math/perspective.c */
void PerspectiveMake(Mtx *out, f32 height, f32 aspect, f32 nearest, f32 farthest, f32 wide, f32 tall);
void LookAtMake(LookAt *look, f32 at_x, f32 at_y, f32 at_z, f32 up_x, f32 up_y, f32 up_z);

/* math/random_bytes.c */
void RandomRestart(void);
u8 RandomNext(void);
u8 RandomNextSecond(void);
u8 RandomAt(u8 at);

/* math/screen_place.c */
void ScreenPlaceFind(s32 *column, s32 *row, const Vec3i *place);

/* math/sine.c */
f32 SineOf(f32 angle);
f32 CosineOf(f32 angle);
s16 SineTable(u16 angle);
s16 CosineTable(u16 angle);

/* math/square_root.c */
s32 SquareRoot(u32 number);
s32 SquareRootLong(u64 number);
s32 LengthFlat(s32 x, s32 y);
s32 LengthOfLine(s32 x, s32 y, s32 z);

/* math/turns.c */
s32 Sine(s16 angle);
s32 Cosine(s16 angle);
void TurnX(Xform *out, s16 angle);
void TurnY(Xform *out, u16 angle);
void TurnZ(Xform *out, u16 angle);
void TurnXY(Xform *out, u16 x, u16 y);
void TurnYX(Xform *out, u16 y, u16 x);
void TurnZX(Xform *out, u16 z, u16 x);
void TurnZY(Xform *out, u16 z, u16 y);
void TurnXYZ(Xform *out, u16 x, u16 y, u16 z);
void TurnZXY(Xform *out, u16 z, u16 x, u16 y);
void XformSetPlace(Xform *out, s32 x, s32 y, s32 z);
void TurnScale(Xform *out, s16 x, s16 y, s16 z);
void XformJoin(const Xform *a, const Xform *b, Xform *out);
void PointThroughXform(const Vec3i *in, const Xform *by, Vec3i *out);
void PointTurn(const Vec3i *in, const Xform *turn, Vec3i *out);
void PointTurnBack(const Vec3i *in, const Xform *turn, Vec3i *out);
void PointSeenFrom(const Vec3i *in, const Xform *by, Vec3i *out);
void PointTurnY(const Vec3i *in, s16 angle, Vec3i *out);
void TurnJoin(const Xform *a, const Xform *b, Xform *out);
void TurnJoinBack(const Xform *a, const Xform *b, Xform *out);
void XformOrbit(Xform *out, s32 x, s32 y, s32 z, s32 distance, s32 pitch, u16 heading);

/* menu/actor_bus.c */
void BusWheelsStart(struct Bus *t);
void BusWheelsUpdate(struct Bus *t);
void BusWheelsEnd(struct Bus *t);

/* menu/actor_ghost_box.c */
void GhostFadeStart(struct Ghost *t);
void GhostFadeUpdate(struct Ghost *t);
void GhostFadeEnd(struct Ghost *t);
void ItemBoxRockStart(struct Box *t);
void ItemBoxRockUpdate(struct Box *t);
void ItemBoxRockEnd(struct Box *t);

/* menu/actor_motion.c */
s16 ActorMotionFrames(ActorMover *motion);
s16 ActorTurnDistance(ActorMover *motion, s16 way, s16 to, s16 from);
void ActorMotionClear(ActorMover *motion);
void ActorShapeMake(ActorMover *motion);
void ActorSizeSet(ActorMover *motion, s32 x, s32 y, s32 z);
void ActorMoveByPad(ActorMover *motion, struct CutsceneCamera *view);
void ActorTurnStart(ActorMover *motion, s16 pace);
void ActorTurnStartSlow(ActorMover *motion);
void ActorPutUpright(ActorMover *motion, s32 x, s32 y, s32 z, s16 turn);
void ActorPut(ActorMover *motion, s32 x, s32 y, s32 z, s16 turn, s16 pitch, s16 roll);
void ActorWalkEvenly(ActorMover *motion, Actor *model, s32 x, s32 y, s32 z, s16 frames, s16 turn);
s32 ActorWalkTo(ActorMover *motion, Actor *model, s32 x, s32 y, s32 z, s16 frames, s16 turn, s8 how, s8 ease);
s32 ActorWalkTurning(ActorMover *motion, Actor *model, s32 x, s32 y, s32 z, s16 frames, s16 turn);
void ActorWalkAndSlide(ActorMover *motion, Actor *model, s32 x, s32 y, s32 z, s16 frames, s16 last_turn, s16 pose, s8 turn_step, s8 slowing);
s32 ActorTurnTo(ActorMover *motion, Actor *model, s16 turn);
s32 ActorTurnInFrames(ActorMover *motion, Actor *model, s16 turn, s16 way, s16 frames);
s32 ActorSpin(ActorMover *motion, Actor *model, s16 turn, s16 way, s16 frames, s16 pace);
void ActorCircle(ActorMover *motion, s32 step, s16 frames, s16 mode);
void ActorGrowX(ActorMover *motion, s32 size, s16 frames);
void ActorGrowY(ActorMover *motion, s32 size, s16 frames);
void ActorGrowZ(ActorMover *motion, s32 size, s16 frames);
void ActorJump(ActorMover *motion, s32 speed, s32 climb, s32 pull);
void ActorWalkBackward(ActorMover *motion, s32 x, s32 y, s32 z, s16 frames);
void ActorSlideTo(ActorMover *motion, Actor *model, s32 x, s32 y, s32 z, s16 frames);
void ActorThrow(ActorMover *motion, Vec3i *to, s16 frames, s32 climb, s32 pull);
s16 ActorSnowFly(ActorMover *motion, Actor *model);
s16 ActorWalkStep(ActorMover *motion, Actor *model);
s16 ActorSpinStep(ActorMover *motion, Actor *model);
s16 ActorSlideStep(ActorMover *motion, Actor *model);
s16 ActorGlideStep(ActorMover *motion, Actor *model);
s16 ActorCircleStep(ActorMover *motion, Actor *model);
void ActorGrowStep(ActorMover *motion, Actor *model);
s16 ActorJumpStep(ActorMover *motion, Actor *model);
s16 ActorThrownStep(ActorMover *motion, Actor *model);
s16 ActorMotionRun(ActorMover *motion, Actor *model);

/* menu/actor_radio.c */
void RadioRockStart(struct Radio *t);
void RadioRockUpdate(struct Radio *t);
void RadioRockEnd(struct Radio *t);

/* menu/actor_sprites.c */
void ActorDropStart(struct Drop *t);
void ActorDropUpdate(struct Drop *t);
void ActorDropEnd(struct Drop *t);
void ButterflyStart(struct Butterfly *t);
void ButterflyUpdate(struct Butterfly *t);
void ButterflyEnd(struct Butterfly *t);
void BombFlameStart(struct Flame *t);
void BombFlameUpdate(struct Flame *t);
void BombFlameEnd(struct Flame *t);

/* menu/actor_ufo.c */
void UfoStart(struct Ufo *t);
void UfoUpdate(struct Ufo *t);
void UfoEnd(struct Ufo *t);

/* menu/album.c */
void AlbumPlayTune(struct Album *album, s16 tune);
void AlbumListFadeOut(struct Album *album);
void AlbumListFadeIn(struct Album *album);
s32 AlbumMenuCount(struct Album *album);
struct MenuEntry *AlbumMenuEntry(struct Album *album, s32 index);
void AlbumModelMove(struct Album *album, s16 first, s16 then, s8 times, s16 motion_arg);
void AlbumShow(struct Album *album);
void AlbumFree(struct Album *album);
void AlbumOpen(struct Album *album);
void AlbumFadeIn(struct Album *album);
void AlbumChoose(struct Album *album);
void AlbumLeaveMenu(struct Album *album);
void AlbumInList(struct Album *album);
void AlbumClose(struct Album *album);
s32 AlbumFadeOut(struct Album *album);
void AlbumScene(void);
void AlbumSetUp(void);
void AlbumRun(void);
void AlbumEnd(void);
u8 AlbumLineWon(u8 index);
void AlbumListShow(struct AlbumList *list);
void AlbumListOpen(struct AlbumList *list);
void AlbumListWaitOpen(struct AlbumList *list);
void AlbumListMoveCourses(struct AlbumList *list);
void AlbumListMoveBoards(struct AlbumList *list);
void AlbumListMoveSpecials(struct AlbumList *list);
void AlbumListMoveTunes(struct AlbumList *list);
void AlbumListMoveMoreCourses(struct AlbumList *list);
void AlbumListChoose(struct AlbumList *list);
void AlbumListClose(struct AlbumList *list);
s32 AlbumListWaitClose(struct AlbumList *list);
void AlbumListTask(struct AlbumList *list);
void AlbumListRun(struct AlbumList *list);
void AlbumListEnd(void *task);

/* menu/backdrop.c */
void PlaceShow(struct Backdrop *place, s8 shown);
s32 PlaceKindCount(void);
void PlaceLight(struct Backdrop *place, LightSource *lights, u8 *ambient);
s32 PlaceOpen(struct Backdrop *place, s16 which, View *view);
void PlaceClose(struct Backdrop *place);
void PlaceDraw(struct Backdrop *place);
void PlaceDrawModel(struct Backdrop *place, Model *part);
void PlaceSpinnerStart(struct ModelThing *t);
void PlaceSpinnerUpdate(struct ModelThing *t);
void PlaceSpinnerEnd(struct ModelThing *t);
void PlaceSwingStart(struct ModelThing *t);
void PlaceSwingUpdate(struct ModelThing *t);
void PlaceSwingEnd(struct ModelThing *t);
void PlacePictureStart(struct SpriteThing *t);
void PlacePictureUpdate(struct SpriteThing *t);
void PlacePictureEnd(struct SpriteThing *t);
void PlaceStillStart(struct ModelThing *t);
void PlaceStillUpdate(struct ModelThing *t);
void PlaceStillEnd(struct ModelThing *t);
void PlaceSlidingStart(struct SlidingThing *t);
void PlaceSlidingUpdate(struct SlidingThing *t);
void PlaceSlidingEnd(struct SlidingThing *t);
void PlacePuffSourceStart(struct SpriteThing *t);
void PlacePuffSourceUpdate(struct SpriteThing *t);
void PlacePuffSourceEnd(struct SpriteThing *t);
void PlacePuffStart(struct Puff *t);
void PlacePuffUpdate(struct Puff *t);
void PlacePuffEnd(struct Puff *t);
void BackdropPictureDraw(TileMap *map);
void BackdropPatternDraw(TileMap *map);

/* menu/board_shop.c */
void BoardShopStart(void);
void BoardShopWaitLoad(void);
void BoardShopOpen(void);
void BoardShopUpdate(void);
void BoardShopGoodbye(void);
void BoardShopFade(void);
void BoardShopClose(void);
void BoardShopTell(void);
u8 BoardShopCountOwned(void);
void BoardShopRollRow(void);

/* menu/board_shop_boards.c */
void BoardShopBoardStart(struct ShopBoard *b);
void BoardShopBoardStand(struct ShopBoard *b);
void BoardShopBoardUnload(struct ShopBoard *b);
void BoardShopBoardLoad(struct ShopBoard *b);
void BoardShopBoardSlide(struct ShopBoard *b);
void BoardShopBoardWait(struct ShopBoard *b);
void BoardShopBoardEnd(struct ShopBoard *b);
void BoardShopSpareStart(struct ShopBoard *b);
void BoardShopSpareWait(struct ShopBoard *b);
void BoardShopSpareShow(struct ShopBoard *b);
void BoardShopSpareSlide(struct ShopBoard *b);
void BoardShopSpareRest(void *task);
void BoardShopSpareEnd(struct ShopBoard *b);

/* menu/board_shop_camera_test.c */
void ShopCameraTestStart(struct CameraTest *t);
void ShopCameraTestUpdate(struct CameraTest *t);

/* menu/board_shop_keeper.c */
void BoardShopKeeperStart(struct Keeper *k);
void BoardShopKeeperFirst(struct Keeper *k);
void BoardShopKeeperUpdate(struct Keeper *k);
void BoardShopKeeperEnd(struct Keeper *k);

/* menu/board_shop_labels.c */
void BoardShopArrowsStart(struct ShopArrows *a);
void BoardShopArrowsDraw(struct ShopArrows *a);
void BoardShopArrowsEnd(struct ShopArrows *a);
void BoardShopNameStart(LitSprite *s);
void BoardShopNameDraw(LitSprite *s);
void BoardShopNameEnd(LitSprite *s);
void BoardShopLevelStart(LitSprite *s);
void BoardShopLevelDraw(LitSprite *s);
void BoardShopLevelEnd(LitSprite *s);
void BoardShopQuestionStart(Sprite *s);
void BoardShopQuestionDraw(Sprite *s);
void BoardShopQuestionEnd(Sprite *s);

/* menu/board_shop_prices.c */
void BoardShopMoneyStart(struct ShopMoney *t);
void BoardShopMoneyDraw(struct ShopMoney *t);
void BoardShopMoneyEnd(struct ShopMoney *t);
void BoardShopPriceStart(struct Price *t);
void BoardShopPriceDraw(struct Price *t);
void BoardShopPriceEnd(struct Price *t);

/* menu/board_shop_room.c */
void BoardShopRoomLoad(struct ShopRoom *r);
void BoardShopRoomReady(struct ShopRoom *r);
void BoardShopRoomDraw(struct ShopRoom *r);
void BoardShopRoomEnd(struct ShopRoom *r);

/* menu/board_shop_scene.c */
void BoardSaleInit(void);
void BoardSaleWaitLoad(void);
void BoardSaleGreet(void);
void BoardSaleGreeted(void);
void BoardSaleEmptyWait(void);
void BoardSaleChoose(void);
void BoardSaleGoodbye(void);
void BoardSaleClose(void);
void BoardSaleReturn(void);

/* menu/board_shop_windows.c */
void BoardShopStrengthsStart(struct Strengths *w);
void BoardShopStrengthsDraw(struct Strengths *w);
void BoardShopStrengthsEnd(struct Strengths *w);
void BoardShopSoldStart(Sprite *s);
void BoardShopSoldDraw(Sprite *s);
void BoardShopSoldEnd(Sprite *s);
void BoardShopGreetingStart(struct Greeting *w);
void BoardShopGreetingDraw(struct Greeting *w);
void BoardShopGreetingEnd(struct Greeting *w);
u8 BoardShopListBoards(u8 *boards);

/* menu/box_burst.c */
void TownBoxBurstDraw(struct BoxBurst *work);
void TownBoxBurstLoad(struct BoxBurst *work);
void TownBoxBurstReady(struct BoxBurst *work);
void TownBoxBurstUpdate(struct BoxBurst *work);
void TownBoxBurstEnd(struct BoxBurst *work);

/* menu/cake_candles.c */
void CakeCandlesStart(struct Candle *work);
void CakeCandlesWait(struct Candle *work);
void CakeCandlesEnd(struct Candle *work);
void CandleFlameStart(struct Candle *work);
void CandleFlameBurn(struct Candle *work);
void CandleFlameEnd(struct Candle *work);

/* menu/character_marks.c */
void CharacterMarksRank(void);
void CharacterMarkPlace(LitSprite *mark, u8 player);
void CharacterModelStart(struct CharacterModel *work);
void CharacterModelFirstFrame(struct CharacterModel *work);
void CharacterModelBegin(struct CharacterModel *work);
void CharacterModelWait(struct CharacterModel *work);
void CharacterModelChosen(struct CharacterModel *work);
void CharacterModelGoBack(struct CharacterModel *work);
void CharacterModelEnd(struct CharacterModel *work);
void CharacterMarksStart(struct PlayerMarks *work);
void CharacterMarksUpdate(struct PlayerMarks *work);
void CharacterMarksEnd(struct PlayerMarks *work);
void PlaceFinderStart(struct PlaceFinder *work);
void PlaceFinderUpdate(struct PlaceFinder *work);
void CharacterBackgroundEnd(struct Background *work);
void CharacterBackgroundLoad(struct Background *work);
void CharacterBackgroundSetUp(struct Background *work);
void CharacterBackgroundDraw(struct Background *work);
void CharacterReadySignStart(Sprite *work);
void CharacterReadySignDraw(Sprite *work);
void CharacterReadySignEnd(Sprite *work);
void CharacterAskedSignStart(Sprite *work);
void CharacterAskedSignDraw(Sprite *work);
void CharacterAskedSignEnd(Sprite *work);
void CharacterSceneryStart(Model *work);
void CharacterSceneryDraw(Model *work);
void CharacterSceneryEnd(Model *work);

/* menu/choice_models.c */
void ChoiceBoardInit(struct ShownBoard *w);
void ChoiceBoardShow(struct ShownBoard *w);
void ChoiceBoardReload(struct ShownBoard *w);
void ChoiceBoardReplace(struct ShownBoard *w);
void ChoiceBoardSlideIn(struct ShownBoard *w);
void ChoiceBoardWaitMoveOver(struct ShownBoard *w);
void ChoiceBoardEnd(struct ShownBoard *w);
void ChoiceOldBoardInit(struct ShownBoard *w);
void ChoiceOldBoardSlideOut(struct ShownBoard *w);
void ChoiceOldBoardEnd(struct ShownBoard *w);
void ChoiceRiderInit(struct ShownRider *w);
void ChoiceRiderFirstFrame(struct ShownRider *w);
void ChoiceRiderTurn(struct ShownRider *w);
void ChoiceRiderPickColor(struct ShownRider *w);
void ChoiceRiderRemake(struct ShownRider *w);
void ChoiceRiderRecolor(struct ShownRider *w);
void ChoiceRiderSetAside(struct ShownRider *w);
void ChoiceRiderSlideIn(struct ShownRider *w);
void ChoiceRiderWaitMoveOver(struct ShownRider *w);
void ChoiceRiderEnd(struct ShownRider *w);
void ChoiceOldRiderInit(struct ShownRider *w);
void ChoiceOldRiderFirstFrame(struct ShownRider *w);
void ChoiceOldRiderSlideOut(struct ShownRider *w);
void ChoiceOldRiderEnd(struct ShownRider *w);

/* menu/choice_panels.c */
s32 BoardQuality(s32 board, s32 which);
void QualityBarsInit(struct QualityBars *w);
void QualityBarsWait(struct QualityBars *w);
void QualityBarsGrow(struct QualityBars *w);
void QualityBarsFollow(struct QualityBars *w);
void QualityBarsEnd(struct QualityBars *w);
void QualityMarksInit(struct QualityMarks *w);
void QualityMarksDraw(struct QualityMarks *w);
void QualityMarksUnknown(struct QualityMarks *w);
void QualityMarksTaken(struct QualityMarks *w);
void QualityMarksEnd(struct QualityMarks *w);
void ChoiceEntriesInit(struct EntryList *w);
void ChoiceEntriesDraw(struct EntryList *w);
void ChoiceEntriesFlash(struct EntryList *w);
void ChoiceEntriesEnd(struct EntryList *w);
void QualityNamesInit(struct QualityNames *w);
void QualityNamesDraw(struct QualityNames *w);
void QualityNamesEnd(struct QualityNames *w);
void BoardArrowsInit(struct ArrowPairs *w);
void BoardArrowsDraw(struct ArrowPairs *w);
void BoardArrowsEnd(struct ArrowPairs *w);
void ColorArrowsInit(struct ArrowPairs *w);
void ColorArrowsDraw(struct ArrowPairs *w);
void ColorArrowsEnd(struct ArrowPairs *w);
void BoardKindNamesInit(struct KindNames *w);
void BoardKindNamesDraw(struct KindNames *w);
void BoardKindNamesEnd(struct KindNames *w);
void BoardNamesInit(struct ItemNames *w);
void BoardNamesDraw(struct ItemNames *w);
void BoardNamesEnd(struct ItemNames *w);
void WindowMarksInit(struct PlayerMarks *w);
void WindowMarksDraw(struct PlayerMarks *w);
void WindowMarksEnd(struct PlayerMarks *w);
void BoardKindPictureInit(Sprite *w);
void BoardKindPictureDraw(Sprite *w);
void BoardKindPictureEnd(Sprite *w);
void DropWindowInit(struct HelpWindow *w);
void DropWindowWait(struct HelpWindow *w);
void DropWindowPlace(struct HelpWindow *w);
void DropWindowComeDown(struct HelpWindow *w);
void DropWindowGoUp(struct HelpWindow *w);
void DropWindowEnd(struct HelpWindow *w);
void QualityNumbersInit(struct QualityNumbers *w);
void QualityNumbersDraw(struct QualityNumbers *w);
void QualityNumbersEnd(struct QualityNumbers *w);
void ChoiceBackgroundInit(struct Background *w);
void ChoiceBackgroundSetUp(struct Background *w);
void ChoiceBackgroundSlide(struct Background *w);
void ChoiceBackgroundEnd(struct Background *w);
void MiddlePictureInit(ScaledSprite *w);
void MiddlePictureDraw(ScaledSprite *w);
void MiddlePictureEnd(ScaledSprite *w);
void ChoiceBoardSetLight(struct ShownBoard *w, u8 player);
u8 BoardFirstQuality(u8 board);
u8 BoardSecondQuality(u8 board);
u8 BoardThirdQuality(u8 board);

/* menu/course_flyover.c */
void CourseFlightInit(struct Flight *self);
void CourseFlightPlace(struct Flight *self);
void CourseFlightDown(struct Flight *self);
void CourseFlightRestLow(struct Flight *self);
void CourseFlightTurnBack(struct Flight *self);
void CourseFlightUp(struct Flight *self);
void CourseFlightRestHigh(struct Flight *self);
void CourseFlightEnd(struct Flight *self);
s32 CourseFlightGroundTop(struct Flight *self);

/* menu/course_intro_text.c */
void CoursePagePatternInit(struct Pattern *self);
void CoursePagePatternStart(struct Pattern *self);
void CoursePagePatternSlide(struct Pattern *self);
void CoursePagePatternEnd(struct Pattern *self);
void CoursePageTextInit(Letters *self);
void CoursePageTextDraw(Letters *self);
void CoursePageTextEnd(Letters *self);

/* menu/course_laps.c */
void LapsWindowInit(struct LapsWindow *self);
void LapsWindowDraw(struct LapsWindow *self);
void LapsWindowEnd(struct LapsWindow *self);

/* menu/course_openings.c */
void CourseOpenNext(void);

/* menu/course_picture.c */
void CoursePictureInit(struct CoursePicture *self);
void CoursePictureSetUp(struct CoursePicture *self);
void CoursePictureShow(struct CoursePicture *self);
void CoursePictureTurnStart(struct CoursePicture *self);
void CoursePictureTurn(struct CoursePicture *self);
void CoursePictureEnd(struct CoursePicture *self);

/* menu/course_rider.c */
void CourseRiderInit(struct CourseRider *self);
void CourseRiderStart(struct CourseRider *self);
void CourseRiderUpdate(struct CourseRider *self);
void CourseRiderEnd(struct CourseRider *self);
void CourseRiderSetPose(u8 pose, struct CourseRider *self);
void CourseRiderNextMotion(struct CourseRider *self);

/* menu/course_select.c */
void CourseSelectOpenSingle(void);
void CourseSelectOpenList(void);
void CourseSelectInit(void);
void CourseSelectWaitLoad(void);
void CourseSelectWaitFade(void);
void CourseSelectUpdate(void);
void CourseSelectClose(void);
void CourseSelectReturnOn(void);
void CourseSelectReturnBack(void);
void CourseSelectSetLaps(void);
void CourseSelectShowCourse(void);
s32 CourseSelectListOpen(u8 *list);

/* menu/course_signs.c */
void CourseSignsInit(struct CourseSigns *self);
void CourseSignsDraw(struct CourseSigns *self);
void CourseSignsEnd(struct CourseSigns *self);
void CourseQuestionInit(Sprite *self);
void CourseQuestionDraw(Sprite *self);
void CourseQuestionEnd(Sprite *self);
void CourseMapInit(struct CourseMap *self);
void CourseMapStart(struct CourseMap *self);
void CourseMapDraw(struct CourseMap *self);
void CourseMapEnd(struct CourseMap *self);

/* menu/crab_tilt.c */
void CrabTiltStart(struct Crab *work);
void CrabTiltUpdate(struct Crab *work);
void CrabTiltEnd(struct Crab *work);

/* menu/credits.c */
void CreditsLight(struct Credits *w);
void CreditsSetUp(void);
void CreditsRun(void);
void CreditsFadeOut(void);
void CreditsOver(void);
void CreditsSendWalker(struct Credits *w);
void CreditsWalkerStart(struct CreditsWalker *t);
void CreditsWalkerUpdate(struct CreditsWalker *t);
void CreditsWalkerEnd(struct CreditsWalker *t);

/* menu/credits_end.c */
void CreditsEndPicturesStart(struct Credits *credits);
void CreditsEndPicturesUpdate(struct Credits *credits);

/* menu/credits_song.c */
void CreditsSongStart(struct Credits *credits);
void CreditsSongUpdate(struct Credits *credits);

/* menu/cutscene.c */
void CutsceneChoose(s16 course, s16 scene);
s32 CutsceneAnswerNo(void);
void CutsceneNoteScript(s16 course, s16 scene, s16 part);
void CutsceneStart(void);
void CutsceneSetUp(void);
void CutsceneNextPart(void);
void CutscenePlayPart(void);
void CutsceneWaitAnswer(void);
void CutsceneOver(void);
void CutsceneTestStart(void);
void CutsceneTestShow(void);
void CutsceneTestWait(void);
void CutsceneTestLeave(void);

/* menu/cutscene_actor_commands.c */
void CutsceneChrPositionSetup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneChrPositionEdit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneChrPositionStart(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s16 CutsceneChrPositionLast(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneChrMoveSetup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneChrMoveEdit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneChrMoveStart(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s16 CutsceneChrMoveLast(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneChrAnimeSetup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneChrAnimeEdit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneChrAnimeStart(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s16 CutsceneChrAnimeLast(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneChrDispSetup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneChrDispEdit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneChrDispStart(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneChrItemSetup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneChrItemEdit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneChrItemStart(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneChrTurnSetup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneChrTurnEdit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneChrTurnStart(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneChrMove2Setup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneChrMove2Edit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneChrMove2Start(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s16 CutsceneChrMove2Last(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneChrZoomSetup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneChrZoomEdit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneChrZoomStart(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s16 CutsceneChrZoomLast(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneChrBoardMoveSetup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneChrBoardMoveEdit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneChrBoardMoveStart(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s16 CutsceneChrBoardMoveLast(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneChrTurn2Setup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneChrTurn2Edit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneChrTurn2Start(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneChrRotateSetup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneChrRotateEdit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneChrRotateStart(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s16 CutsceneChrRotateLast(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneChrHopSetup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneChrHopEdit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneChrHopStart(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneChrBackSetup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneChrBackEdit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneChrBackStart(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s16 CutsceneChrBackLast(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneChrZoom2Setup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneChrZoom2Edit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneChrZoom2Start(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s16 CutsceneChrZoom2Last(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneChrUpdownSetup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneChrUpdownEdit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneChrUpdownStart(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s16 CutsceneChrUpdownLast(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneChrFaceSetup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneChrFaceEdit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneChrFaceStart(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneChrAnime2Setup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneChrAnime2Edit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneChrAnime2Start(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s16 CutsceneChrAnime2Last(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneChrMove3Setup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneChrMove3Edit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneChrMove3Start(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s16 CutsceneChrMove3Last(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneChrModelDispSetup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneChrModelDispEdit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneChrModelDispStart(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneChrMoveSightSetup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneChrMoveSightEdit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneChrMoveSightStart(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s16 CutsceneChrMoveSightLast(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneChrAlphaSetup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneChrAlphaEdit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneChrAlphaStart(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneChrAlphaStep(struct CutscenePlayer *player, s8 slot);
s16 CutsceneChrAlphaLast(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneChrPosition2Setup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneChrPosition2Edit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneChrPosition2Start(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s16 CutsceneChrPosition2Last(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneChrTurn3Setup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneChrTurn3Edit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneChrTurn3Start(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s16 CutsceneChrTurn3Last(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneChrKagedispSetup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneChrKagedispEdit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneChrKagedispStart(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);

/* menu/cutscene_camera.c */
void CutsceneCameraLock(struct CutsceneCamera *camera, s8 locked);
struct CutsceneCamera *CutsceneCameraMake(u16 view);
void CutsceneCameraInit(struct CutsceneCamera *camera, u16 view);
void CutsceneCameraFree(struct CutsceneCamera *camera);
void CutsceneCameraApply(struct CutsceneCamera *camera);
void CutsceneCameraSteer(struct CutsceneCamera *camera);
void CutsceneCameraPlace(struct CutsceneCamera *camera, s16 turn, s16 tilt, s32 y, s32 z);
void CutsceneCameraReset(struct CutsceneCamera *camera, s16 turn, s16 tilt, s32 y, s32 z, s32 x);
void CutsceneCameraFollow(struct CutsceneCamera *camera, Actor *actor);
void CutsceneCameraTurn(struct CutsceneCamera *camera, s16 turn, s16 frames);
void CutsceneCameraTilt(struct CutsceneCamera *camera, s16 tilt, s16 frames);
void CutsceneCameraMoveX(struct CutsceneCamera *camera, s32 x, s16 frames);
void CutsceneCameraMoveY(struct CutsceneCamera *camera, s32 y, s16 frames);
void CutsceneCameraMoveZ(struct CutsceneCamera *camera, s32 z, s16 frames);
void CutsceneCameraRotate(struct CutsceneCamera *camera, s16 speed, s16 frames);
void CutsceneCameraShake(struct CutsceneCamera *camera, s32 size, s16 frames);
s32 CutsceneCameraMoveUpdate(struct CutsceneCamera *camera);
s32 CutsceneCameraRotateUpdate(struct CutsceneCamera *camera);
s16 CutsceneCameraUpdate(struct CutsceneCamera *camera);

/* menu/cutscene_camera_commands.c */
void CutsceneCameraResetSetup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneCameraResetEdit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneCameraResetStart(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneCameraMoveSetup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneCameraMoveEdit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneCameraMoveStart(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s16 CutsceneCameraMoveLast(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneCameraJishinSetup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneCameraJishinEdit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneCameraJishinStart(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneCameraRotateSetup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneCameraRotateEdit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneCameraRotateStart(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s16 CutsceneCameraRotateLast(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);

/* menu/cutscene_commands.c */
const struct CutsceneCommand *CutsceneCommandFind(u8 group, u8 command);
const char *CutsceneCommandCode(u8 group, u8 command);
u8 CutsceneCommandVersion(u8 group, u8 command);
const char *CutsceneCommandName(u8 group, u8 command);
u8 CutsceneCommandNext(u8 group, u8 command);
u8 CutsceneCommandPrevious(u8 group, u8 command);
u8 CutsceneCommandLimit(u8 group, u8 command);
u8 CutsceneGroupNext(u8 group, s16 kind);
u8 CutsceneGroupPrevious(u8 group, s16 kind);
void CutsceneEventSetCommand(struct CutsceneEvent *event, struct CutscenePlayer *player, u8 group, u8 command, s8 slot);
s32 CutsceneEventEdit(struct CutsceneEvent *event, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
s32 CutsceneEventStart(struct CutsceneEvent *event, struct CutscenePlayer *player, s8 slot);
s32 CutsceneActorStep(struct CutscenePlayer *player, s8 slot);
s16 CutsceneEventLast(struct CutsceneEvent *event, struct CutscenePlayer *player, s8 slot);
void CutsceneCommandWindowClear(struct LetterWindow *window);
s32 CutsceneGroupKind(u8 group);

/* menu/cutscene_effect_commands.c */
void CutsceneEffectDispSetup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneEffectDispEdit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneEffectDispStart(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s16 CutsceneEffectDispLast(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneEffectFanSetup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneEffectFanEdit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneEffectFanStart(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s16 CutsceneEffectFanLast(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneEffectRocketSetup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneEffectRocketEdit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneEffectRocketStart(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s16 CutsceneEffectRocketLast(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneEffectMlightSetup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneEffectMlightEdit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneEffectMlightStart(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneEffectNothing(void);
void CutsceneEffectTrickSetup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneEffectTrickEdit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneEffectTrickStart(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneEffectTrickStep(struct CutscenePlayer *player, s8 slot);
s16 CutsceneEffectLast(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneInitTrackSetup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneInitTrackEdit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneInitTrackStart(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);

/* menu/cutscene_music_commands.c */
void CutsceneBgmPlaySetup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneBgmPlayEdit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneBgmPlayStart(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneBgmFadeOutSetup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneBgmFadeOutEdit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneBgmFadeOutStart(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneBgmVolumeSetup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneBgmVolumeEdit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneBgmVolumeStart(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);

/* menu/cutscene_player.c */
void CutscenePlayerWait(struct CutscenePlayer *player);
void CutscenePlayerGoOnWithA(struct CutscenePlayer *player);
void CutsceneActorSetBusy(struct CutscenePlayer *player, s16 slot);
void CutsceneActorSetDone(struct CutscenePlayer *player, s16 slot);
struct CutsceneActor *CutsceneActorWork(struct CutscenePlayer *player, s16 slot);
void CutscenePlayerInit(struct CutscenePlayer *player, View *view, View *view2, View *view3);
void CutscenePlayerFree(struct CutscenePlayer *player);
void CutsceneFiguresDisplayOff(struct CutscenePlayer *player);
void CutsceneFiguresDisplayOn(struct CutscenePlayer *player);
void CutsceneFiguresReset(struct CutscenePlayer *player);
void CutsceneFiguresPlace(struct CutscenePlayer *player);
void CutscenePlayerStart(struct CutscenePlayer *player, View *view, const LightSource *lights, const u8 *ambient, u16 play_to, s8 show_frame);
s32 CutscenePlayerUpdate(struct CutscenePlayer *player);

/* menu/cutscene_screen_commands.c */
void CutsceneSys2WipeSetup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneSys2WipeEdit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneSys2WipeStart(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s16 CutsceneSys2WipeLast(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneSys2WaitSetup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneSys2WaitEdit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneSys2WaitStart(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);

/* menu/cutscene_script.c */
s16 CutsceneScriptCount(s16 place, s16 list);
char *CutsceneScriptMark(void);
char *CutsceneScriptMarkVersion(void);
u16 CutsceneScriptUsed(void);
u8 CutsceneScriptDataSize(void);
u8 CutsceneScriptTracks(void);
u16 CutsceneScriptMagic(void);
u16 CutsceneScriptEvents(void);
s16 CutsceneScriptSet(void);
void CutsceneScriptSetPut(s16 set);
struct CutsceneTrack *CutsceneTrackFind(s32 track);
s16 CutsceneScriptLength(void);
void CutsceneScriptLengthPut(s16 length);
u8 CutsceneScriptTitle(void);
void CutsceneScriptTitlePut(u8 title);
s32 CutsceneScriptEmptyFirst(void);
s32 CutsceneScriptEmptySecond(void);
struct CutsceneScript *CutsceneScriptLoad(s16 place, s16 list, s16 number);
s32 CutsceneScriptTake(struct CutsceneScript *file);
s32 CutsceneScriptSave(void);
s32 CutsceneScriptRestore(void);
u16 CutsceneEventTake(void);
void CutsceneEventClear(struct CutsceneEvent *event);
void CutsceneEventReset(s32 event);
void CutsceneScriptInit(struct CutscenePlayer *player);
void CutsceneScriptFree(void);
u16 CutsceneTrackSearch(u8 track, u16 frame, u8 insert);
u16 CutsceneTrackEventAt(u8 track, u16 frame);
u16 CutsceneTrackInsert(u8 track, u16 frame);
void CutsceneEventsMove(u16 first, u16 last, u16 to);
struct CutsceneEvent *CutsceneEventFind(u16 event);
void CutsceneEditorTracksColor(struct LetterWindow *window, s16 chosen);
void CutsceneEditorTracksPrint(struct LetterWindow *window, u16 frame);
u16 CutsceneScriptLastFrame(void);
u16 CutsceneTrackLastFrame(u8 track);
struct CutsceneScript *CutsceneScriptStart(void);
char *CutsceneScriptEnd(void);
u16 CutsceneCutTrack(u16 track);
u16 CutsceneCutFrame(u16 frame);
void CutsceneCutUndo(void);
void CutsceneEventCut(u8 track, u16 frame);
void CutsceneEventCopy(u8 track, u16 frame);
void CutsceneEventPaste(u8 track, u16 frame);
void CutsceneEventShift(u8 track, u16 frame, s32 frames);

/* menu/cutscene_sound.c */
s16 CutsceneSoundCount(void);
s16 CutsceneSoundNumber(s16 sound);
void CutsceneSoundPlay(s16 sound, s16 volume, s16 pan, s16 channel);
void CutsceneSoundPlayAt(s16 sound, s16 volume, s16 channel, Actor *actor);
void CutsceneSoundPreview(s16 sound);
void CutsceneSoundStop(void);

/* menu/cutscene_sound_commands.c */
void CutsceneSoundTry(s32 sound);
void CutsceneSePlaySetup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneSePlayEdit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneSePlayStart(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneSe3dPlaySetup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneSe3dPlayEdit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneSe3dPlayStart(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneSeStopSetup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneSeStopEdit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneSeStopStart(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);

/* menu/cutscene_system_commands.c */
void CutsceneSysDispSetup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneSysDispEdit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneSysDispStart(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneSysFadeInSetup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneSysFadeInEdit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneSysFadeInStart(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s16 CutsceneSysFadeInLast(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneSysFadeOutSetup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneSysFadeOutEdit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneSysFadeOutStart(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s16 CutsceneSysFadeOutLast(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneSysFlashSetup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneSysFlashEdit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneSysFlashStart(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneSysFlashStep(struct CutscenePlayer *player, s8 slot);
s16 CutsceneSysFlashLast(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneSysIntmodeSetup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneSysIntmodeEdit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneSysIntmodeStart(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneSysWipeColorSetup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneSysWipeColorEdit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneSysWipeColorStart(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneWaitForA(struct NoteWindow *task);
void CutsceneSysWaitSetup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneSysWaitEdit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneSysWaitStart(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneSysCurtainSetup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneSysCurtainEdit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneSysCurtainStart(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneSysCurtainStep(struct CutscenePlayer *player, s8 slot);
s16 CutsceneSysCurtainLast(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
void CutsceneSysFilterSetup(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s32 CutsceneSysFilterEdit(union CutsceneData *data, struct CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
void CutsceneSysFilterStart(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);
s16 CutsceneSysFilterLast(union CutsceneData *data, struct CutscenePlayer *player, s8 slot);

/* menu/cutscene_title.c */
const struct SpriteSheet *CutsceneTitleLoad(s8 number);
void CutsceneTitleShow(s32 view, s8 number, s16 hold);
void CutsceneTitleInit(struct Title *title);
void CutsceneTitleUpdate(struct Title *title);
void CutsceneTitleFree(struct Title *title);

/* menu/door_signs.c */
void DoorSignsInit(struct SignWatch *watch);
void DoorSignsWatch(struct SignWatch *watch);
void DoorSignInit(struct DoorSign *sign);
void DoorSignRun(struct DoorSign *sign);
void DoorSignEnd(struct DoorSign *sign);
void TownExitArrowInit(struct WayOutArrow *arrow);
void TownExitArrowDraw(struct WayOutArrow *arrow);
void TownExitArrowEnd(struct WayOutArrow *arrow);
void TownExitWatchInit(struct WaysOut *ways);
void TownExitWatchRun(struct WaysOut *ways);
void DoorSignTextShift(s16 *x, s16 *y, const u16 *text);

/* menu/duo_riders.c */
void DuoCreate(struct Duo *d);
void DuoWaitMenu(struct Duo *d);
void DuoNothing(void);
void DuoEnd(struct Duo *d);
void DuoTalkRun(struct Duo *d);
void DuoTalkUpdate(struct Duo *d);
void DuoTurnBack(struct Duo *d);
void DuoLastRankScript(struct Duo *d, s32 i);

/* menu/duo_scenes.c */
void DuoSameStart(struct Duo *d);
void DuoSameRun(struct Duo *d);
void DuoChatStart(struct Duo *d);
void DuoChatRun(struct Duo *d);
void DuoShowStart(struct Duo *d);
void DuoShowRun(struct Duo *d);
void DuoMarksStart(struct Duo *d);
void DuoMarksRun(struct Duo *d);
void DuoRaceStart(struct Duo *d);
void DuoRaceRun(struct Duo *d);
void DuoNoticeStart(struct Duo *d);
void DuoNoticeRun(struct Duo *d);
void DuoGameStart(struct Duo *d);
void DuoGameRun(struct Duo *d);
void DuoCrossStart(struct Duo *d);
void DuoCrossRun(struct Duo *d);
void DuoStopForTalk(struct Duo *d);

/* menu/empty_house.c */
void EmptyHouseStart(void);
void EmptyHouseWait(void);
void EmptyHouseTell(void);

/* menu/empty_routines.c */
void EmptyRoutine(void);
s32 EmptyResultFirst(void);
s32 EmptyResultSecond(void);

/* menu/extra_course_flow.c */
void ExtraCourseStart(void);
void ExtraCourseFirstOpen(void);
void ExtraCourseFirstDone(void);
void ExtraCourseSecondOpen(void);
void ExtraCourseSecondDone(void);
void ExtraCourseSceneOpen(void);
void ExtraCourseSceneDone(void);
void ExtraCourseRaceOpen(void);
void ExtraCourseRaceDone(void);
void ExtraCourseEarnedOpen(void);
void ExtraCourseEarnedDone(void);
void ExtraCourseTell(void);

/* menu/fading_row.c */
void FadingRowStart(struct FadingRow *row);
void FadingRowSheetLoad(const struct SpriteSheet **sheet);
void FadingRowSheetFree(const struct SpriteSheet **sheet);
void FadingRowPictureSetUp(struct RowPicture *task);
void FadingRowPictureLeave(struct RowPicture *task);
void FadingRowPictureShow(struct RowPicture *task);
void FadingRowPictureEnd(struct RowPicture *task);
void FadingRowSetUp(struct RowTask *task);
void FadingRowRun(struct RowTask *task);
void FadingRowEnd(struct RowTask *task);

/* menu/growing_light.c */
void GrowingLightMake(u16 view, Xform *at, s16 frames, s32 full_size);
void GrowingLightInit(struct GrowingLight *light);
void GrowingLightUpdate(struct GrowingLight *light);
void GrowingLightFree(struct GrowingLight *light);

/* menu/helicopter_flight.c */
void HelicopterStart(struct Helicopter *work);
void HelicopterUpdate(struct Helicopter *work);
void HelicopterEnd(struct Helicopter *work);
void FigureLeanStart(void);
void FigureLeanUpdate(struct Leaner *work);
void FigureLeanEnd(struct Leaner *work);

/* menu/house_name.c */
void HouseNameStart(Label *title);
void HouseNameDraw(Label *title);

/* menu/house_visit.c */
void HouseVisitStart(void);
void HouseVisitWait(void);
void HouseVisitTell(void);

/* menu/light_spot.c */
void LightSpotMake(u16 view, Xform *at, s16 frames, s16 kind);
void LightSpotInit(struct LightSpot *light);
void LightSpotUpdate(struct LightSpot *light);
void LightSpotFree(struct LightSpot *light);

/* menu/logo_screens.c */
void LogoFadeOut(struct Logos *logos);
void LogoFadeIn(struct Logos *logos);
void LogoReady(struct Logos *logos);
void LogoFirstBegin(struct Logos *logos);
void LogoFirstShow(struct Logos *logos);
void LogoSecondBegin(struct Logos *logos);
void LogoSecondShow(struct Logos *logos);
void LogoLettersCome(struct Logos *logos);
void LogoSecondEnd(struct Logos *logos);
void LogoSceneClose(struct Logos *logos);
void LogoSceneStart(void);
void LogoSceneOpen(void);
void LogoSceneUpdate(void);
void LogoSceneLeave(void);

/* menu/menu_views.c */
void MenuViewFullScreen(View *view, u8 id, u8 depth, u8 over);
void MenuViewsHalves(View *views, u8 id, u8 depth, u8 over);
void MenuViewsQuarters(View *views, u8 id, u8 depth, u8 over);

/* menu/named_place.c */
void NamedPlaceInit(void);
void NamedPlaceWait(void);
void NamedPlaceReturn(void);

/* menu/named_place_unused.c */
void NamedPlaceUnusedInit(void);
void NamedPlaceUnusedWait(void);
void NamedPlaceUnusedReturn(void);

/* menu/net_flow.c */
s32 NetFlowBegin(void);
void NetFlowInit(void);
void NetFlowMenu(void);
void NetFlowMenuDone(void);
void NetFlowLobby(void);
void NetFlowLobbyDone(void);
void NetFlowCourse(void);
void NetFlowCourseDone(void);
void NetFlowBoard(void);
void NetFlowBoardDone(void);
void NetFlowRaceEnter(void);
void NetFlowRaceSettle(void);
void NetFlowRaceDone(void);
void NetFlowRaceOver(void);
void NetFlowLeave(void);

/* menu/net_lobby.c */
void NetLobbyInit(void);
void NetLobbyComeUp(void);
s32 LobbyMayStart(u8 there, u8 back, u8 ready);
void NetLobbyRun(void);
void NetLobbyClose(void);
void NetLobbyTellRace(void);
void NetLobbyTellCourses(void);
void NetLobbyTellBoards(void);
void NetLobbyTellBack(void);

/* menu/net_menu.c */
void NetMenuSay(u8 why);
void NetMenuInit(void);
void NetMenuComeUp(void);
void NetMenuRun(void);
void NetMenuClose(void);
void NetMenuTellOn(void);
void NetMenuTellBack(void);

/* menu/net_panels.c */
s32 PanelTextWide(const char *text);
void PanelWrite(const struct SpriteSheet *letters, const char *text, s32 x, s32 y, s32 most, u8 glow, u8 palette, u8 view, u8 layer);
void PanelWriteMiddle(const struct SpriteSheet *letters, const char *text, s32 middle, s32 y, u8 glow, u8 palette, u8 view, u8 layer);
void PanelWriteSmall(const char *text, s32 x, s32 y, s32 most, u16 palette, s32 view, s32 layer);
void PanelWriteSmallMiddle(const char *text, s32 y, u16 palette, s32 view, s32 layer);
void PanelPicture(const struct SpriteSheet *sheet, s32 frame, s32 x, s32 y, u8 flip, u8 bright, u8 view, u8 layer);
void PanelPictureSized(const struct SpriteSheet *sheet, s32 frame, s32 x, s32 y, s32 size, u8 bright, u8 view, u8 layer);
void PanelBox(const struct SpriteSheet *boxes, const struct SpriteSheet *letters, s32 box, s32 x, s32 y, u8 palette, const char *word, u8 glow, u8 view, u8 layer);
void PanelFill(s32 x, s32 y, s32 width, s32 height, u32 colour, u8 view, u8 layer);
u8 PanelGlow(s32 clock);

/* menu/note_window.c */
void NoteWindowReady(struct NoteWindow *work);
void NoteWindowWiden(struct NoteWindow *work);
void NoteWindowHeighten(struct NoteWindow *work);
const u16 *NoteWindowRead(struct NoteWindow *work);
void NoteWindowLower(struct NoteWindow *work);
void NoteWindowNarrow(struct NoteWindow *work);
void NoteWindowOpen(struct NoteWindow *work);
void NoteWindowUpdate(struct NoteWindow *work);
void NoteWindowEnd(struct NoteWindow *work);

/* menu/options.c */
u8 *OptionsRowGlow(struct OptionsScene *scene, s32 row);
void OptionsInit(void);
void OptionsWaitFade(void);
void OptionsRun(void);
void OptionsClose(void);
void OptionsTellOver(void);

/* menu/options_panel.c */
void OptionsTitleInit(struct OptionsTitle *title);
void OptionsTitleDraw(struct OptionsTitle *title);
void OptionsTitleEnd(struct OptionsTitle *title);
void OptionsSwitchesInit(struct OptionsSwitches *switches);
void OptionsSwitchesDraw(struct OptionsSwitches *switches);
void OptionsSwitchesEnd(struct OptionsSwitches *switches);
void OptionsRowNamesInit(struct OptionsNames *names);
void OptionsRowNamesDraw(struct OptionsNames *names);
void OptionsRowNamesEnd(struct OptionsNames *names);
void OptionsFrameInit(struct OptionsFrames *frames);
void OptionsFrameDraw(struct OptionsFrames *frames);
void OptionsFrameEnd(struct OptionsFrames *frames);

/* menu/paint_shop_boards.c */
void PaintShopBoardStart(struct ShopBoard *b);
void PaintShopBoardWait(void *task);
void PaintShopBoardEnter(struct ShopBoard *b);
void PaintShopBoardStand(struct ShopBoard *b);
void PaintShopBoardLoadNext(struct ShopBoard *b);
void PaintShopBoardSlideIn(struct ShopBoard *b);
void PaintShopBoardUnpaint(struct ShopBoard *b);
void PaintShopBoardRepaint(struct ShopBoard *b);
void PaintShopBoardLeave(struct ShopBoard *b);
void PaintShopBoardEnd(struct ShopBoard *b);
void PaintShopOldBoardStart(struct ShopBoard *b);
void PaintShopOldBoardSlide(struct ShopBoard *b);
void PaintShopOldBoardEnd(struct ShopBoard *b);

/* menu/paint_shop_keeper.c */
void PaintShopKeeperStart(struct Keeper *k);
void PaintShopKeeperWait(struct Keeper *k);
void PaintShopKeeperUpdate(struct Keeper *k);
void PaintShopKeeperEnd(struct Keeper *k);

/* menu/paint_shop_labels.c */
void PaintShopArrowsStart(struct ShopArrows *a);
void PaintShopArrowsDraw(struct ShopArrows *a);
void PaintShopArrowsEnd(struct ShopArrows *a);
void PaintShopKindStart(LitSprite *s);
void PaintShopKindDraw(LitSprite *s);
void PaintShopKindEnd(LitSprite *s);
void PaintShopLevelStart(LitSprite *s);
void PaintShopLevelDraw(LitSprite *s);
void PaintShopLevelEnd(LitSprite *s);
void PaintShopQuestionStart(Sprite *s);
void PaintShopQuestionDraw(Sprite *s);
void PaintShopQuestionEnd(Sprite *s);

/* menu/paint_shop_list.c */
void PaintListStart(struct DesignList *t);
void PaintListDrop(struct DesignList *t);
void PaintListChoose(struct DesignList *t);
void PaintListTaken(struct DesignList *t);
void PaintListScrollStart(struct DesignList *t);
void PaintListScroll(struct DesignList *t);
void PaintListClose(struct DesignList *t);
void PaintListEnd(struct DesignList *t);
void PaintListLeaverStart(struct DroppedDesign *t);
void PaintListLeaverShow(struct DroppedDesign *t);
void PaintListLeaverMove(struct DroppedDesign *t);
void PaintListLeaverEnd(struct DroppedDesign *t);

/* menu/paint_shop_money.c */
void PaintShopMoneyStart(struct ShopMoney *t);
void PaintShopMoneyDraw(struct ShopMoney *t);
void PaintShopMoneyEnd(struct ShopMoney *t);

/* menu/paint_shop_reveal.c */
void PaintRevealStart(struct Reveal *r);
void PaintRevealWait(struct Reveal *r);
void PaintRevealClose(struct Reveal *r);
void PaintRevealEnd(struct Reveal *r);
void PaintSparksStart(struct Sparks *t);
void PaintSparksWait(struct Sparks *t);
void PaintSparksUpdate(struct Sparks *t);
void PaintSparksEnd(struct Sparks *t);

/* menu/paint_shop_room.c */
void PaintShopRoomLoad(struct ShopRoom *r);
void PaintShopRoomReady(struct ShopRoom *r);
void PaintShopRoomDraw(struct ShopRoom *r);
void PaintShopRoomEnd(struct ShopRoom *r);

/* menu/paint_shop_words.c */
void PaintShopWordsStart(Letters *w);
void PaintShopWordsDraw(Letters *w);
void PaintShopWordsEnd(Letters *w);
void PaintShopWindowStart(LitSprite *pieces);
void PaintShopWindowDraw(LitSprite *pieces);
void PaintShopWindowEnd(LitSprite *pieces);

/* menu/pause_menu.c */
void PauseMenuAsk(s32 player);
s32 PauseMenuShown(void);
s32 PauseMenuHolds(void);
void PauseMenuEnd(void);
void PauseMenuLook(void);
s32 PauseMenuLeft(void);
void PauseMenuRun(void);

/* menu/picture_row.c */
void PlaceDrawTaskMake(struct CutscenePlayer *stage, struct Backdrop *place);
void PlaceDrawTaskUpdate(struct PlaceTask *t);
void PictureRowsMake(struct CutscenePlayer *stage, u8 kind, s32 speed, u8 far_kind, s32 far_speed);
void PictureRowStart(struct PictureRow *row);
void PictureRowUpdate(struct PictureRow *row);
void PictureRowEnd(struct PictureRow *row);

/* menu/player_count.c */
void CountNumberStart(struct CountNumber *work);
void CountNumberUpdate(struct CountNumber *work);
void CountNumberEnd(struct CountNumber *work);
void CountCornersStart(struct CountCorners *work);
void CountCornersDraw(struct CountCorners *work);
void CountCornersEnd(struct CountCorners *work);
void CountLineStart(Sprite *work);
void CountLineDraw(Sprite *work);
void CountSignEnd(Sprite *work);
void CountSignStart(Sprite *work);
void CountSignDraw(Sprite *work);
void CountSpriteEndUnused(Sprite *work);
void CountAskedSignStart(Sprite *work);
void CountAskedSignDraw(Sprite *work);
void CountAskedSignEnd(Sprite *work);

/* menu/player_count_scene.c */
void PlayerCountInit(void);
void PlayerCountFiguresEnter(void);
void PlayerCountChoose(void);
void PlayerCountClose(void);
void PlayerCountReturnOn(void);
void PlayerCountReturnBack(void);

/* menu/player_money.c */
s32 PlayerMoneyGet(void);
void PlayerMoneyAdd(s32 amount);

/* menu/post_picture.c */
void PostPictureStart(struct Post *work);
void PostPictureUpdate(struct Post *work);
void PostPictureEnd(struct Post *work);

/* menu/rabbit_hop.c */
void RabbitHopStart(struct Rabbit *work);
void RabbitHopUpdate(struct Rabbit *work);
void RabbitHopEnd(struct Rabbit *work);

/* menu/repeated_sound.c */
void RepeatedSoundStopAll(void);
void RepeatedSoundMake(s16 sound, s16 volume, s16 pan, s16 count, s16 length, s16 interval);
void RepeatedSoundInit(void *task);
void RepeatedSoundUpdate(struct RepeatedSound *repeat);
void RepeatedSoundFree(void *task);
void RepeatedSoundMakeAt(s16 sound, s16 volume, s16 count, s16 length, s16 interval, Actor *figure);
void RepeatedSoundInitAt(void *task);
void RepeatedSoundUpdateAt(struct RepeatedSoundAt *repeat);
void RepeatedSoundFreeAt(void *task);

/* menu/rider_choice.c */
void RiderChoiceLoad(void);
void RiderChoiceStart(void);
void RiderChoiceWaitLoad(void);
void RiderChoiceBegin(void);
void RiderChoiceUpdate(void);
void RiderChoiceClose(void);
void RiderChoiceTellDone(void);
void RiderChoiceTellBack(void);
void RiderChoiceVoicesFree(void);
void RiderChoiceSkipClosed(s8 *at);

/* menu/rider_select.c */
void RiderSelectMenuPut(struct RiderSelect *scene, s32 entry);
void RiderSelectInit(void);
void BoardSelectInit(void);
void RiderSelectWaitLoad(void);
void RiderSelectWaitFade(void);
void RiderSelectUpdate(void);
void RiderSelectClose(void);
void RiderSelectReturnOn(void);
void RiderSelectReturnBack(void);
s32 RiderBoardsCount(u8 rider);

/* menu/rocket_fan.c */
void RocketFanInit(struct RocketFan *fan);
void RocketFanCarried(struct RocketFan *fan);
void RocketFanLoose(struct RocketFan *fan);
void RocketFanFree(struct RocketFan *fan);
void RocketFanMake(Actor *figure, s16 frames);

/* menu/save_slots.c */
void SaveSlotsInit(void);
void SaveSlotsMarkCurrent(void);
void SaveSlotsUpdate(void);
void SaveSlotsClose(void);
void SaveSlotsReturnOn(void);
void SaveSlotsReturnBack(void);
void SaveSlotsShakePanel(void);
void SaveSlotsCheckRead(u16 slot, s32 failed);
u8 SaveDataMend(SaveData *data);
void SaveSlotsVerifyWrite(void);
void SaveSlotsShutPanel(void);

/* menu/slot_panels.c */
void SlotMoneyInit(struct SlotMoney *money);
void SlotMoneyDraw(struct SlotMoney *money);
void SlotMoneyEnd(struct SlotMoney *money);
void SlotWaitPictureInit(Sprite *picture);
void SlotWaitPictureDraw(Sprite *picture);
void SlotWaitPictureEnd(Sprite *picture);
void SlotSparksInit(struct SlotArrows *arrows);
void SlotSparksDraw(struct SlotArrows *arrows);
void SlotSparksEnd(struct SlotArrows *arrows);
void SlotQuestionInit(struct QuestionWindow *window);
void SlotQuestionDraw(struct QuestionWindow *window);
void SlotQuestionEnd(struct QuestionWindow *window);
void SlotPointerInit(struct QuestionPointer *pointer);
void SlotPointerDraw(struct QuestionPointer *pointer);
void SlotPointerEnd(struct QuestionPointer *pointer);

/* menu/slot_rows.c */
void SlotLabelInit(struct SlotLabel *label);
void SlotLabelDraw(struct SlotLabel *label);
void SlotLabelEnd(struct SlotLabel *label);
void SlotPakWindowInit(struct PakWindow *window);
void SlotPakWindowDraw(struct PakWindow *window);
void SlotPakWindowEnd(struct PakWindow *window);
void SlotMarksInit(struct SlotRow *row);
void SlotMarksDraw(struct SlotRow *row);
void SlotMarksEnd(struct SlotRow *row);
void SlotEmptyInit(struct SlotRow *row);
void SlotEmptyDraw(struct SlotRow *row);
void SlotEmptyEnd(struct SlotRow *row);
void SlotNumbersInit(struct SlotNumbers *row);
void SlotNumbersDraw(struct SlotNumbers *row);
void SlotNumbersEnd(struct SlotNumbers *row);
void SlotTitleInit(struct SlotHelp *help);
void SlotTitleDraw(struct SlotHelp *help);
void SlotTitleEnd(struct SlotHelp *help);

/* menu/solo_race_flow.c */
void SoloFlowCourse(void);
void SoloFlowCourseDone(void);
void SoloFlowRider(void);
void SoloFlowRiderDone(void);
void SoloFlowReturnOn(void);
void SoloFlowReturnBack(void);

/* menu/song_words.c */
s32 SongWordsCount(const struct SongWordsFile *words);
s16 SongWordsFrame(const struct SongWordsFile *words, s32 line);
const u8 *SongWordsTimes(const struct SongWordsFile *words, s32 line);
s16 SongWordsLength(const struct SongWordsFile *words, s32 line);

/* menu/speech_balloon.c */
s32 BalloonStepOfSize(s32 size);
void BalloonCornersFitTo(struct SpeechBalloon *balloon, s32 width, s32 height);
void BalloonCornersFit(struct SpeechBalloon *balloon);
s32 BalloonPartsSetUp(struct SpeechBalloon *balloon);
s32 BalloonOpenStart(struct SpeechBalloon *balloon);
s32 BalloonOpen(struct SpeechBalloon *balloon);
s32 BalloonSpringBack(struct SpeechBalloon *balloon);
const u16 *BalloonPageTake(struct SpeechBalloon *balloon);
const u16 *BalloonPageWrite(struct SpeechBalloon *balloon);
void BalloonSetUp(struct SpeechBalloon *balloon);
void BalloonStep(struct SpeechBalloon *balloon);
void BalloonRun(struct SpeechBalloon *balloon);
void BalloonEnd(struct SpeechBalloon *balloon);

/* menu/staff_roll.c */
void StaffRollInit(struct Credits *roll);
void StaffRollUpdate(struct Credits *roll);

/* menu/story_flow.c */
void StoryFlowStart(void);
void StoryFlowSavesOpen(void);
void StoryFlowSavesDone(void);
void StoryFlowTownOpen(void);
void StoryFlowTownDone(void);
void StoryFlowCourseOpen(void);
void StoryFlowCourseDone(void);
void StoryFlowOpeningOpen(void);
void StoryFlowOpeningDone(void);
void StoryFlowBeforeRace(void);
void StoryFlowBeforeRaceDone(void);
void StoryFlowRaceOpen(void);
void StoryFlowRaceDone(void);
void StoryFlowAfterRace(void);
void StoryFlowAfterRaceDone(void);
void StoryFlowFirstRaceScene(void);
void StoryFlowFirstRaceDone(void);
void StoryFlowEarnedScene(void);
void StoryFlowEarnedDone(void);
void StoryFlowEndingOpen(void);
void StoryFlowEndingDone(void);
void StoryFlowKeepEnding(void);
void StoryFlowKeepDone(void);
void StoryFlowTitleAgain(void);
u8 TownEntryGet(void);
void TownEntrySet(u8 way);

/* menu/swaying_dish.c */
void DishSwayStart(struct Dish *work);
void DishSwayUpdate(struct Dish *work);
void DishSwayEnd(struct Dish *work);

/* menu/title_codes.c */
void TitleCodeShorter(void);
void TitleCodeLonger(void);
void ProgressOpenAll(void);
void ProgressOpenMost(void);

/* menu/title_menu.c */
void TitleMenuTell(void);
void TitleMenuLeave(void);
void TitleMenuSendBlock(void);
void TitleMenuUpdate(void);
void TitleMenuBegin(void);
void TitleMenuWaitLoad(void);
void TitleMenuStart(void);

/* menu/title_riders.c */
void TitleRiderStart(struct TitleRider *rider);
void TitleRiderReady(struct TitleRider *rider);
void TitleRiderUpdate(struct TitleRider *rider);
void TitleRiderBeforeFlight(struct TitleRider *rider);
void TitleRiderFlight(struct TitleRider *rider);
void TitleRiderBeforeAnswer(struct TitleRider *rider);
void TitleRiderAnswer(struct TitleRider *rider);
void TitleRiderEnd(struct TitleRider *rider);

/* menu/title_scenery.c */
void TitleBackdropEnd(struct TitleBackdrop *backdrop);
void TitleBackdropDraw(struct TitleBackdrop *backdrop);
void TitleBackdropReady(struct TitleBackdrop *backdrop);
void TitleBackdropStart(struct TitleBackdrop *backdrop);
s32 TitleSecondLines(void);
void TitleLinesStart(struct MenuLines *lines);
void TitleLinesDraw(struct MenuLines *lines);
void TitleLinesEnd(struct MenuLines *lines);
void TitleBlinkStart(struct Prompt *prompt);
void TitleBlinkUpdate(struct Prompt *prompt);
void TitleBlinkEnd(struct Prompt *prompt);
void TitlePlaceStart(struct Backdrop *place);
void TitlePlaceDraw(struct Backdrop *place);
void TitlePlaceEnd(struct Backdrop *place);

/* menu/town_camera.c */
void TownCameraStart(struct TownCamera *camera);
void TownCameraUpdate(struct TownCamera *camera);
void TownCameraNothing(void);

/* menu/town_clock_tower.c */
void ClockTowerStart(struct TownDoor *door);
void ClockTowerCheck(struct TownDoor *door);

/* menu/town_doors.c */
void TownDoorStart(struct TownDoor *door);
void TownDoorCheck(struct TownDoor *door);

/* menu/town_far_model.c */
void TownFarModelStart(struct FarModel *far_model);
void TownFarModelWait(struct FarModel *far_model);
void TownFarModelReady(struct FarModel *far_model);
void TownFarModelUpdate(struct FarModel *far_model);
void TownFarModelEnd(struct FarModel *far_model);

/* menu/town_figure.c */
void TownFigureStart(struct TownFigure *figure);
void TownFigureWait(struct TownFigure *figure);
void TownFigureReady(struct TownFigure *figure);
void TownFigureUpdate(struct TownFigure *figure);
void TownFigureEnd(struct TownFigure *figure);

/* menu/town_flow.c */
void TownFlowStart(void);
void TownFlowTownDone(void);
void TownFlowHouseDone(void);
void TownFlowSceneDone(void);
void TownFlowTellCourses(void);
void TownFlowTellBack(void);
void TownFlowTellFirst(void);

/* menu/town_newspaper.c */
void WallPaperStart(struct TownDoor *door);
void WallPaperCheck(struct TownDoor *door);

/* menu/town_obstacles.c */
s32 TownObstacleFind(s32 x, s32 z, s16 body_radius);
void TownObstaclePush(Vec3i *at, s16 body_radius, s32 hit);
s32 TownPersonFind(s32 x, s32 z, s32 person);
void TownPersonPush(struct TownWalk *walk, Vec3i *at, s32 hit);
s32 TownPersonMeets(s32 x, s32 z, u8 person);

/* menu/town_path_makers.c */
void PathMakerCircle(struct PathMaker *w);
void PathMakerSway(struct PathMaker *w);
void PathMakerLongRound(struct PathMaker *w);
void PathMakerTurnAbout(struct PathMaker *w);

/* menu/town_people.c */
void TownPersonInit(struct Townsperson *w);
void TownPersonReturn(struct Townsperson *w);
void TownPersonWaitTown(void *task);
void TownPersonStart(struct Townsperson *w);
void TownPersonLeave(struct Townsperson *w);
void TownPersonPause(struct Townsperson *w);
void TownPersonEnd(struct Townsperson *w);

/* menu/town_people_acts.c */
void TownActFaceStopInit(struct Townsperson *w);
void TownActFaceStop(struct Townsperson *w);
void TownActLongStopInit(struct Townsperson *w);
void TownActLongStop(struct Townsperson *w);
void TownActHurryInit(struct Townsperson *w);
void TownActHurry(struct Townsperson *w);
void TownActPausesInit(struct Townsperson *w);
void TownActPauses(struct Townsperson *w);
void TownActMarkedInit(struct Townsperson *w);
void TownActMarked(struct Townsperson *w);
void TownActWalkFaceInit(struct Townsperson *w);
void TownActWalkInit(struct Townsperson *w);
void TownActWalkInitAgain(struct Townsperson *w);
void TownActWalkMarkedInit(struct Townsperson *w);
void TownActWalkOtherMarkInit(struct Townsperson *w);
void TownActCallFaceInit(struct Townsperson *w);
void TownActCallInit(struct Townsperson *w);
void TownActCallInitSecond(struct Townsperson *w);
void TownActCallInitThird(struct Townsperson *w);
void TownActWalk(struct Townsperson *w);
void TownActThreeMovesInit(struct Townsperson *w);
void TownActThreeMoves(struct Townsperson *w);
void TownActThreeMovesSoundInit(struct Townsperson *w);
void TownActThreeMovesSound(struct Townsperson *w);
void TownActOtherMovesInit(struct Townsperson *w);
void TownActOtherMoves(struct Townsperson *w);
void TownPersonCall(struct Townsperson *w);
void TownPersonMoveSound(struct Townsperson *w);
void TownActSimpleInit(struct Townsperson *w);
void TownActSimple(struct Townsperson *w);
void TownActNothing(void);
void TownPersonTalk(struct Townsperson *w);
void TownPersonFirstFrame(struct Townsperson *w);
void TownPersonStepBegins(struct Townsperson *w, s16 turn);
void TownPersonShowPart(struct Townsperson *w, s16 turn);
void TownPersonShow(struct Townsperson *w);

/* menu/town_people_start.c */
void TownPeopleInit(struct TownPeople *w);
void TownPeopleWait(void *task);

/* menu/town_people_walk.c */
s32 TownPersonStep(struct Townsperson *w);
s32 TownPersonFollowPath(struct Walker *m, u8 act);
s32 TownPersonGoAround(struct Townsperson *w);
s32 TownPlayerInTheWay(s32 x, s32 z, s16 heading);
s16 TownPersonTurnStep(s16 to, s16 from);
void TownPersonTalkStep(struct Townsperson *w);
void TownPersonTurnBack(struct Townsperson *w);
s16 AngleDistance(s16 from, s16 to);
void TownPersonOwnWords(struct Townsperson *w);

/* menu/town_phone.c */
void PhoneBoxStart(struct TownDoor *door);
void PhoneBoxCheck(struct TownDoor *door);

/* menu/town_scene.c */
void TownStart(void);
void TownWaitLoad(void);
void TownUpdate(void);
void TownTellHouse(void);
void TownTellLeft(void);
void TownPlaceStart(struct Backdrop *place);
void TownPlaceReady(struct Backdrop *place);
void TownPlaceDraw(struct Backdrop *place);
void TownPlaceEnd(struct Backdrop *place);

/* menu/town_talk.c */
u8 TownTalkBegins(struct TownWalk *walk);
void TownTalkRun(struct TownWalk *walk);
void TownTalkSpecialLine(struct TownWalk *walk);

/* menu/town_trick_house.c */
void TrickHouseStart(struct TownDoor *door);
void TrickHouseCheck(struct TownDoor *door);

/* menu/town_walk.c */
void TownWalkWait(struct TownWalk *walk);
void TownWalkStart(struct TownWalk *walk);
void TownWalkUpdate(struct TownWalk *walk);
void TownWalkToDoor(struct TownWalk *walk);
void TownWalkThroughDoor(struct TownWalk *walk);
void TownWalkToPlace(struct TownWalk *walk);
void TownWalkIndoors(struct TownWalk *walk);
void TownWalkAtDoor(struct TownWalk *walk);
void TownWalkOutOfDoor(struct TownWalk *walk);
void TownWalkIntoTown(struct TownWalk *walk);
void TownWalkAway(struct TownWalk *walk);
void TownWalkGone(struct TownWalk *walk);
s32 NumberSize(s32 value);

/* menu/trick_trail.c */
void TrickTrailInit(struct TrickTrail *trail);
void TrickTrailUpdate(struct TrickTrail *trail);
void TrickTrailFree(struct TrickTrail *trail);
void TrickTrailMake(Actor *figure, s16 kind);

/* menu/versus_flow.c */
void VersusFlowInit(void);
void VersusFlowPlayers(void);
void VersusFlowPlayersDone(void);
void VersusFlowSaveSlots(void);
void VersusFlowSaveSlotsDone(void);
void VersusFlowGameKind(void);
void VersusFlowGameKindDone(void);
void VersusFlowCourse(void);
void VersusFlowCourseDone(void);
void VersusFlowRiders(void);
void VersusFlowRidersDone(void);
void VersusFlowInterlude(void);
void VersusFlowInterludeDone(void);
void VersusFlowRace(void);
void VersusFlowRaceDone(void);
void VersusFlowLeave(void);

/* race/bonus_panel.c */
void UnfoldingSignWait(struct UnfoldingSign *sign);
void UnfoldingSignShow(struct UnfoldingSign *sign);
void UnfoldingSignEnd(struct UnfoldingSign *sign);
void UnfoldingSignMake(s32 wait);
void BonusPanelInit(struct PrizePanel *panel);
void BonusPanelShow(struct PrizePanel *panel);
void BonusPanelEnd(struct PrizePanel *panel);

/* race/boss_gauge.c */
void BossGaugeInit(struct BossGauge *gauge);
void BossGaugeRun(struct BossGauge *gauge);
void BossGaugeEnd(struct BossGauge *gauge);

/* race/clock_panels.c */
void RaceClockInit(struct Clock *clock);
void RaceClockRun(struct Clock *clock);
void RaceClockEnd(struct Clock *clock);
void ItemBoxAloneInit(struct GoodsPanel *panel);
void ItemBoxAloneShow(struct GoodsPanel *panel);
void ItemBoxAloneEnd(struct GoodsPanel *panel);
void GoalClockInit(struct GoalClock *clock);
void GoalClockShow(struct GoalClock *clock);
void GoalClockEnd(struct GoalClock *clock);

/* race/falling_pictures.c */
void FallingPictureInit(struct Flake *flake);
void FallingPictureDrift(struct Flake *flake);
void FallingPictureSwing(struct Flake *flake);
void FallingPictureDrawFull(struct Flake *flake);
void FallingPictureDrawHalf(struct Flake *flake);
void FallingPictureEnd(struct Flake *flake);
void FallingPictureMakerRun(struct FlakeMaker *maker);
void FallingPictureMakerMake(s32 view, s32 is_small);

/* race/lesson_windows.c */
void LessonsLoad(struct Lessons *o);
void LessonsWait(struct Lessons *o);
void LessonsOpenWide(struct Lessons *o);
void LessonsTurnPage(struct Lessons *o);
void LessonsOpenHigh(struct Lessons *o);
void LessonsShowPage(struct Lessons *o);
void LessonsCloseLow(struct Lessons *o);
void LessonsCloseNarrow(struct Lessons *o);
void LessonsEnd(struct Lessons *o);

/* race/panel_places.c */
s16 PanelX(s32 player, s32 side, s32 x);
s16 PanelY(s32 player, s32 side, s32 y);
s32 PanelHalfWide(s32 player);
s32 PanelHalfHigh(s32 player);
s32 PanelSlide(s32 player, s32 turn);

/* race/pause_window.c */
void PauseWindowInit(struct PausePanel *panel);
void PauseWindowShow(struct PausePanel *panel);
void PauseWindowEnd(struct PausePanel *panel);

/* race/prize_panels.c */
void GoalPlaceInit(struct PlacePanel *panel);
void GoalPlaceShow(struct PlacePanel *panel);
void GoalPlaceEnd(struct PlacePanel *panel);
void PrizePanelClear(struct PrizePanel *panel);
void CoinsWonInit(struct PrizePanel *panel);
void CoinsWonShow(struct PrizePanel *panel);
void CoinsWonEnd(struct PrizePanel *panel);
void CoinTotalInit(struct PrizePanel *panel);
void CoinTotalShow(struct PrizePanel *panel);
void CoinTotalEnd(struct PrizePanel *panel);
void RoundsWonInit(struct PrizePanel *panel);
void RoundsWonShow(struct PrizePanel *panel);
void RoundsWonEnd(struct PrizePanel *panel);
void RoundsWonMake(Player *rider);

/* race/progress_bar.c */
void ProgressBarInit(struct ProgressBar *bar);
void ProgressBarRun(struct ProgressBar *bar);
void ProgressBarEnd(struct ProgressBar *bar);

/* race/push_start.c */
void PushStartInit(struct PushStart *words);
void PushStartShowPlain(struct PushStart *words);
void PushStartShowPulsing(struct PushStart *words);
void PushStartFree(struct PushStart *words);
void PushStartMake(s16 optional, s16 y, u8 kind, u8 id, s16 view, s16 layer);

/* race/race_cameras.c */
void ChaseCameraInit(struct Chase *cam);
void ChaseCameraFollow(struct Chase *cam);
void ChaseCameraMake(s32 player);
void StartCameraInit(struct Orbit *cam);
void StartCameraTurn(struct Orbit *cam);
void StartCameraMake(void);
void DemoShotInit(struct ShotCamera *cam);
void DemoShotMove(struct ShotCamera *cam);
void DemoShotMake(s32 shot);

/* race/race_panels.c */
void RacePanelsMake(void);

/* race/race_scene.c */
void RaceSceneInit(void);
void RaceSceneMakeViews(void);
void RaceSceneLoadGround(void);
void RaceSceneFindGround(void);
void RaceSceneLoadRiders(void);
void RaceSceneMakeTasks(void);
void RaceSceneShow(void);
void RaceSceneMakeSignals(void);
void RaceSceneStart(void);
void RaceSceneTakeSnapshot(void);
s32 RaceGoes(void);
void RaceForget(void);
s32 RaceMayLeave(void);
void RaceLeave(s32 again);
u32 RaceSum(u32 sum);
void RaceSceneRun(void);
void BossRaceEndCourse7(void);
void BossRaceEndOthers(void);
void BossRaceLeave(void);
void CoinGameEnd(void);
void CoinGameShowResults(void);
void CoinGameLeave(void);
void CoinGameLeaveLost(void);
void ShootingGameEnd(void);
void ShootingGameShowResults(void);
void ShootingGameLeave(void);
void ShootingGameLeaveLost(void);
void TrickGameEnd(void);
void TrickGameShowResults(void);
void TrickGameLeave(void);
void TrickGameLeaveLost(void);
void PlainRaceEnd(void);
void PlainRacePayPrize(void);
void PlainRaceLeave(void);
void VersusRaceEnd(void);
void VersusRaceLeave(void);
void LessonRaceEnd(void);
void LessonRaceLeave(void);
void RaceSceneTakeDown(void);
void RaceSceneTellResult(void);

/* race/rider_panels.c */
void PlacePanelInit(struct PlacePanel *panel);
void PlacePanelShow(struct PlacePanel *panel);
void PlacePanelEnd(struct PlacePanel *panel);
void ItemPanelInit(struct ItemPanel *panel);
void ItemPanelShowLarge(struct ItemPanel *panel);
void ItemPanelShowSmall(struct ItemPanel *panel);
void ItemPanelEnd(struct ItemPanel *panel);
void LapPanelInit(struct LapPanel *panel);
void LapPanelShowLarge(struct LapPanel *panel);
void LapPanelShowSmall(struct LapPanel *panel);
void LapPanelEnd(struct LapPanel *panel);
void CoinPanelInit(struct CoinPanel *panel);
void CoinPanelShowLarge(struct CoinPanel *panel);
void CoinPanelShowSmall(struct CoinPanel *panel);
void CoinPanelEnd(struct CoinPanel *panel);

/* race/shooting_counts.c */
void ShotCountInit(struct ShotCount *panel);
void ShotCountShow(struct ShotCount *panel);
void ShotCountEnd(struct ShotCount *panel);
void ShotCountMake(Player *rider);
void HitCountInit(struct CountPanel *panel);
void HitCountShow(struct CountPanel *panel);
void HitCountEnd(struct CountPanel *panel);
void HitCountMake(s16 at_goal);

/* race/sliding_banners.c */
void SlidingBannerInit(struct Banner *banner);
void SlidingBannerSlideIn(struct Banner *banner);
void SlidingBannerStand(struct Banner *banner);
void SlidingBannerSlideOut(struct Banner *banner);
void SlidingBannerEnd(struct Banner *banner);
void SlidingBannerMake(s32 view);
void StillBannerInit(struct Banner *banner);
void StillBannerShow(struct Banner *banner);
void StillBannerEnd(struct Banner *banner);
void StillBannerMake(s32 view, s32 which);
void CoinBannerInit(struct CoinBanner *banner);
void CoinBannerDraw(struct CoinBanner *banner);
void CoinBannerSlideIn(struct CoinBanner *banner);
void CoinBannerStand(struct CoinBanner *banner);
void CoinBannerSlideOut(struct CoinBanner *banner);
void CoinBannerEnd(struct CoinBanner *banner);
void CoinBannerMake(s32 view, s32 amount);

/* race/start_signal.c */
void StartSignalLoad(struct StartSignal *o);
void StartSignalBuild(struct StartSignal *o);
void StartSignalLower(struct StartSignal *o);
void StartSignalCount(struct StartSignal *o);
void StartSignalRaise(struct StartSignal *o);
void StartSignalFree(struct StartSignal *o);
void StartSignalMake(Player *rider);

/* race/time_left.c */
void TimeLeftInit(struct TimePanel *panel);
void TimeLeftRun(struct TimePanel *panel);
void TimeLeftEnd(struct TimePanel *panel);

/* race/trick_banner.c */
void TrickBannerInit(struct TrickBanner *banner);
void TrickBannerDraw(struct TrickBanner *banner);
void TrickBannerSlideIn(struct TrickBanner *banner);
void TrickBannerStand(struct TrickBanner *banner);
void TrickBannerSlideOut(struct TrickBanner *banner);
void TrickBannerEnd(struct TrickBanner *banner);
void TrickBannerMake(s32 points);

/* race/trick_points.c */
void TrickPointsInit(struct PointPanel *panel);
void TrickPointsShow(struct PointPanel *panel);
void TrickPointsEnd(struct PointPanel *panel);
void TrickPointsMake(s16 at_goal);
void CornerSignInit(struct CornerSign *sign);
void CornerSignShow(struct CornerSign *sign);
void CornerSignEnd(struct CornerSign *sign);

/* rider/actor.c */
void ActorEndTask(Actor *a);
void ActorSetShadowHeight(Actor *a, s32 y);
void ActorUseUsualShadow(Actor *a);
void ActorUseFlatShadow(Actor *a);
void ActorHideShadow(Actor *a);
void ActorShowShadow(Actor *a);
void ActorSetAlpha(Actor *a, u8 alpha);
u8 ActorGetAlpha(Actor *a);
void ActorSetPlace(Actor *a, Xform *at);
s32 ActorKindCount(void);
void ActorCut(Actor *a);
Xform *ActorGetPlace(Actor *a);
s16 ActorKindMotionCount(s16 kind);
s8 ActorKindPartCount(s16 kind);
void ActorSetSignal(Actor *a, s8 signal);
s8 ActorSignal(Actor *a);
s32 ActorFixedNumberFirst(void);
s32 ActorFixedNumberSecond(void);
s32 ActorFixedSixFirst(void);
s32 ActorFixedSixSecond(void);
void ActorSetVisible(Actor *a, s8 visible);
void ActorSetShown(Actor *a, s8 shown);
void ActorShowHeld(Actor *a, s8 shown);
s32 HeldThingCount(void);
void ActorSetShadowSize(Actor *a, s8 size);
s16 ActorLastMotionFrames(Actor *a);
void ActorSetLowFlag(Actor *a);
void ActorClearLowFlag(Actor *a);
s8 ActorGetFace(Actor *a);
s8 ActorFaceCount(Actor *a);
void ActorSetFace(Actor *a, s8 face);
void ActorShowPart(Actor *a, s32 part);
void ActorHidePart(Actor *a, s32 part);
const void *ActorFaceFile(s16 which, s16 set, s16 what);
int ActorIsSeen(Actor *a);
const void *ActorLoadExtra(Actor *a);
const void *ActorLoadLists(Actor *a);
const void *ActorLoadTextures(Actor *a);
s32 ActorHasBoard(Actor *a);
s32 ActorKindUsesRider(s16 kind);
char *ActorKindName(s32 kind);
void ActorStopMotion(Actor *a);
Actor *ActorMakePlain(s32 kind, View *view);
Actor *ActorMake(s32 kind, View *view, s8 set, s8 board, s8 colors, s16 held);
void ActorOpen(Actor *a, s32 which, View *view, s8 set, s8 board, s8 colors, s16 held);
void *ActorFree(Actor *a);
Actor *ActorClose(Actor *a);
void ActorDrawPart(Actor *a, s16 part);
void ActorPlay(Actor *a, s16 motion);
void ActorPlayThen(Actor *a, s16 motion, s16 next, s8 times);
void ActorPlayChain(Actor *a, s16 motion, s16 next, s8 times, s16 way);
void ActorStartMotion(Actor *a, s16 motion, s16 next, s8 times, s16 way, s8 forced);
s32 ActorStep(Actor *a);
s32 ActorStepShare(Actor *a, s16 share);
void ActorDraw(Actor *a);
void ActorDrawModel(Actor *a, Model *part);
s32 ActorBoardlessNumberFirst(Actor *a);
s32 ActorBoardlessNumberSecond(Actor *a);
void PictureInfoFill(TurnedPicture *to, const struct SpriteSheet *pictures, u16 picture);

/* rider/actor_lean.c */
void ActorLeanStart(struct Leaning *t);
void ActorLeanUpdate(struct Leaning *t);
void ActorLeanEnd(struct Leaning *t);

/* rider/actor_shadow.c */
void ActorShadowDraw(Actor *a);

/* rider/board_friction.c */
void BodyTumble(Player *p);
void BodyStraighten(Player *p);
void BodyStraightenInAir(Player *p);
s32 BoardFriction(Player *p, s32 ahead, s32 back, s32 across);

/* rider/body_moves.c */
void RiderSpeedLimit(Player *p);
s32 RiderMoveRepeat(Player *p, s16 move);
s32 RiderMoveOnce(Player *p, s16 move);
void RiderMovePart(Player *p, s16 move, s16 part);
void RiderModelsSet(Player *p);
void RiderFaceSet(Player *p, s32 face, s32 time);
void RiderNothing(void);
s16 RiderTrickDirection(Player *p);
s16 RiderStruggle(Player *p);

/* rider/bone_motion.c */
const Vec3s *MotionPlacesFind(const struct MotionFile *file);
const struct MotionKey *MotionKeysFind(const struct MotionFile *file, s16 motion, s16 bone);
void MotionStart(const struct MotionFile *file, s16 motion, s16 bone, BoneStep *m);
void TurnAboutAxis(s16 axis_x, s16 axis_y, s16 angle, Xform *out);
s32 MotionStepOnce(BoneStep *m);
s32 MotionStepOnceMirrored(BoneStep *m);
void MotionPart(BoneStep *m, u16 part);
void MotionPartMirrored(BoneStep *m, u16 part);
s32 MotionStepRepeat(const struct MotionFile *file, s16 motion, s16 bone, BoneStep *m);
s32 MotionStepRepeatMirrored(const struct MotionFile *file, s16 motion, s16 bone, BoneStep *m);
void BoneMotionStart(const struct MotionFile *file, s16 motion, s16 bone, BoneMotion *b);
s32 BoneStepOnce(const struct MotionFile *file, s16 motion, s16 bone, BoneMotion *b);
s32 BoneStepOnceMirrored(const struct MotionFile *file, s16 motion, s16 bone, BoneMotion *b);
void BonePart(const struct MotionFile *file, s16 motion, s16 bone, BoneMotion *b, s16 part);
void BonePartMirrored(const struct MotionFile *file, s16 motion, s16 bone, BoneMotion *b, u16 part);
s32 BoneStepRepeat(const struct MotionFile *file, s16 motion, s16 bone, BoneMotion *b);
s32 BoneStepRepeatMirrored(const struct MotionFile *file, s16 motion, s16 bone, BoneMotion *b);
const struct PartLink *MotionLinksFind(const struct MotionFile *file, s16 motion);
s32 MotionBoneCount(const struct MotionFile *file, s16 motion);

/* rider/boss_stance.c */
void BossLayOnGround(Player *p);
s16 CourseWayAt(Player *p);
void BossPutAtStart(Player *p, s32 x, s32 parts);
void BossSpeedRead(Player *p);
void BossTopSpeedSet(Player *p, s32 speed, s32 ghosts, s32 most);
void BossGoTo(Player *p, s32 state, s32 part);
void BossRollOn(Player *p);
void BossRideOn(Player *p, const Vec3i *push, s32 weight);
s32 BossTurnPart(s32 direction, s32 most);
void BossTurnsMake(Player *p, const Vec3i *middle, Xform *all);
void BossBallPlace(Player *p, s32 ball, const Vec3i *middle, s32 part);
void BossSettle(Player *p);
void BossBodyMake(Player *p);
void BossPartsShow(Player *p, s32 first, s32 count);
void BossShadowPlace(Player *p, const Vec3i *points);

/* rider/computer_aim.c */
void ComputerAim(Player *p);
void ComputerLaneEnd(Player *p, const Ground *ground, s16 segment, Vec3i *out);
void ComputerLaneStart(Player *p, const Ground *ground, s16 segment, Vec3i *out);
s32 ComputerChooseDeed(Player *p);

/* rider/course_boss.c */
void CourseBossRun(Player *rider);
s32 CourseBossSetUp(Player *rider);
s32 CourseBossRace(Player *rider);
s32 CourseBossWait(Player *rider);
s32 CourseBossRide(Player *rider);
s32 CourseBossRollOut(Player *rider);
s32 CourseBossHit(Player *rider);
s32 CourseBossSquashed(Player *rider);
s32 CourseBossThrown(Player *rider);
void CourseBossPlaceSettle(Player *rider);
void CourseBossLimbsMake(Player *rider);
void CourseBossDraw(Player *rider);
void CourseBossShadow(Player *rider);

/* rider/goal_reach.c */
s32 GoalReachLap(Player *p);
s32 GoalIsNear(Player *p);

/* rider/ground_contact.c */
u16 GroundFindCell(Player *p, Ground *ground, u16 cell, Vec3i *at);
s32 GroundKeepOffWalls(Player *p);
void GroundLayRider(Player *p);
void GroundKeepBelowCeiling(Player *p);

/* rider/growing_mark.c */
void GrowingMarkLoad(struct GrowingMark *work);
void GrowingMarkUpdate(struct GrowingMark *work);
void GrowingMarkFall(struct GrowingMark *work);
void GrowingMarkEnd(struct GrowingMark *work);
void GrowingMarkShow(Actor *figure, s16 time);
void GrowingMarkShowAs(Actor *figure, s16 time, u8 kind, u8 id, u8 priority);

/* rider/hit_requests.c */
void HitAskGround(Player *p, s32 state, Vec3i *push);
void HitAskLight(Player *p);
void HitAskPushBack(Player *p, s16 way, s32 push);
void HitAskFall(Player *p);
void HitAskHardPush(Player *p, Vec3i *push);
void HitAskByScatterShot(Player *p);
void HitAskByShotSecond(Player *p);
void HitAskByCommonShot(Player *p);
void HitAskByShotFourth(Player *p);
void HitAskByShotFifth(Player *p);
void HitAskThrown(Player *p, Vec3i *push);
void HitAskByBoss(Player *p);
void HitAskStrong(Player *p);
void HitAskStrongest(Player *p);

/* rider/hurt_states.c */
s32 HurtRun(Player *p);
void HurtByTrick(Player *p);
s32 HurtShoved(Player *p);
s32 HurtShovedBack(Player *p);
s32 HurtThrown(Player *p);
s32 HurtLie(Player *p);
s32 HurtGetUp(Player *p);
s32 HurtSlide(Player *p);
s32 HurtLoseBalance(Player *p);
s32 HurtThrownFar(Player *p);
s32 HurtLieLong(Player *p);
s32 HurtOffCourse(Player *p);
s32 HurtOffCourseLie(Player *p);
s32 HurtPutBack(Player *p);
s32 HurtSetDown(Player *p);
s32 HurtGetUpLate(Player *p);
s32 HurtParachute(Player *p);
s32 HurtHeld(Player *p);
s32 HurtDrop(Player *p);
s32 HurtWrapped(Player *p);
s32 HurtSlideOn(Player *p);
s32 HurtBlownAway(Player *p);
s32 HurtBlownSlide(Player *p);
s32 HurtCarriedUp(Player *p);
s32 HurtFlattened(Player *p);

/* rider/jumping.c */
s32 TurnRoundRun(Player *p);
s32 TurnRoundBegin(Player *p);
s32 TurnRoundStraighten(Player *p);
s32 TurnRoundSwap(Player *p);
s32 TurnRoundShow(Player *p);
s32 RideLand(Player *p);
s32 JumpRun(Player *p);
s32 JumpBegin(Player *p);
s32 JumpCrouch(Player *p);
s32 JumpGather(Player *p);
s32 JumpTakeOff(Player *p);

/* rider/lift_approach.c */
s32 LiftRun(Player *p);
void LiftTakeRider(Player *p);
s32 LiftApproachRun(Player *p);
s32 LiftApproachBegin(Player *p);
s32 LiftApproach(Player *p);
s32 LiftCrouch(Player *p);

/* rider/lift_ride.c */
s32 LiftRideGoToLift(Player *p);
s32 LiftRideGetOn(Player *p);
s32 LiftRideGoUp(Player *p);
s32 LiftRideComeOut(Player *p);
s32 LiftRideGetOff(Player *p);
s32 LiftRideCarrierCrouch(Player *p);
s32 LiftRideCarrierJump(Player *p);
s32 LiftRideCarrierLand(Player *p);
s32 LiftRideCarrierGoUp(Player *p);
s32 LiftRideCarrierGoOn(Player *p);
s32 LiftRideCarrierCrouchOff(Player *p);
s32 LiftRideCarrierJumpOff(Player *p);
s32 LiftRideSpinWait(Player *p);
s32 LiftRideSpinBegin(Player *p);
s32 LiftRideSpinFull(Player *p);
s32 LiftRideSpinVanish(Player *p);
s32 LiftRideSpinGone(Player *p);
s32 LiftRideSpinComeBack(Player *p);
s32 LiftRideSpinSlowDown(Player *p);
s32 LiftRideSpinCrouch(Player *p);
s32 LiftRideSpinJump(Player *p);

/* rider/overhead_mark.c */
void OverheadMarkInit(struct OverheadMark *mark);
void OverheadMarkWait(struct OverheadMark *mark);
void OverheadMarkShow(struct OverheadMark *mark);
void OverheadMarkFree(struct OverheadMark *mark);
void OverheadMarkMake(Player *rider);

/* rider/overhead_sign.c */
void OverheadSignLoad(struct OverheadSign *o);
void OverheadSignBuild(struct OverheadSign *o);
void OverheadSignLower(struct OverheadSign *o);
void OverheadSignHold(struct OverheadSign *o);
void OverheadSignRaise(struct OverheadSign *o);
void OverheadSignFree(struct OverheadSign *o);
void OverheadSignMake(Player *rider);

/* rider/past_goal.c */
s32 PastGoalRun(Player *p);
s32 PastGoalSlide(Player *p);
s32 PastGoalWait(Player *p);
s32 PastGoalGlad(Player *p);
s32 PastGoalSad(Player *p);

/* rider/puffs.c */
void ShotTrailInit(struct TrailPuff *puff);
void ShotTrailSetUp(struct TrailPuff *puff);
void ShotTrailRun(struct TrailPuff *puff);
void ShotTrailEnd(struct TrailPuff *puff);
void ShotTrailMake(const Vec3i *pos, const Vec3i *speed, s32 frame);
void BoardSprayInit(struct Spray *spray);
void BoardSprayRun(struct Spray *spray);
void BoardSprayEnd(struct Spray *spray);
void BoardSprayMake(const Vec3i *front, const Vec3i *back, const Vec3i *speed, s32 side, s32 ground);
void RiderPuffInit(struct RiderPuff *puff);
void RiderPuffSetUp(struct RiderPuff *puff);
void RiderPuffRun(struct RiderPuff *puff);
void RiderPuffEnd(struct RiderPuff *puff);
void RiderPuffMakeStar(Player *rider);
void RiderPuffMakeGround(Player *rider, s32 ground);
void ShotEndPuffInit(struct EndPuff *puff);
void ShotEndPuffSetUp(struct EndPuff *puff);
void ShotEndPuffRun(struct EndPuff *puff);
void ShotEndPuffEnd(struct EndPuff *puff);
void ShotEndPuffMake(const Vec3i *pos);
void BoxFlashInit(struct BoxFlash *flash);
void BoxFlashRun(struct BoxFlash *flash);
void BoxFlashEnd(struct BoxFlash *flash);
void BoxFlashMake(s32 x, s32 y, s32 is_item, s32 layer, s32 is_small);
void LongPuffsInit(struct Spray *spray);
void LongPuffsRun(struct Spray *spray);
void LongPuffsEnd(struct Spray *spray);
void LongPuffsMake(const Vec3i *left, const Vec3i *right, const Vec3i *speed, s32 frame);

/* rider/rider_body.c */
void RiderBuildBody(Player *p);

/* rider/rider_files.c */
void RiderFilesLoad(Player *p);
void RiderFilesFree(Player *p);

/* rider/rider_frame.c */
void RidersFinishFrame(void *task);

/* rider/rider_lights.c */
void BoardLightsInit(struct BoardLights *lights);
void BoardLightsRun(struct BoardLights *lights);
void BoardLightsEnd(struct BoardLights *lights);
void BoardLightsMake(Player *rider);
void BackLightInit(struct BackLight *light);
void BackLightRun(struct BackLight *light);
void BackLightEnd(struct BackLight *light);
void BackLightMake(Player *rider);
void RiderRingInit(struct Ring *ring);
void RiderRingSetUp(struct Ring *ring);
void RiderRingRun(struct Ring *ring);
void RiderRingEnd(struct Ring *ring);
void RiderRingMakeLight(Player *rider);
void RiderRingMakeGround(Player *rider, s32 ground);

/* rider/rider_settle.c */
void RiderSettle(Player *p);

/* rider/rider_shadow.c */
void RiderShadowDraw(Player *p);
void RiderShadowPlace(Player *p);

/* rider/rider_stats.c */
void RiderSetStats(Player *p);
s32 RiderTopSpeed(s32 rider, s32 board);

/* rider/riders_run.c */
void RidersRun(void *task);
void RiderRun(Player *p);
s32 RiderInit(Player *p);

/* rider/riding.c */
s32 RideRun(Player *p);
s32 RideWaitAtStart(Player *p);
s32 RideAlongWall(Player *p);
s32 RideOnSnow(Player *p);
s32 RideInAir(Player *p);
s32 RideMustTurnRound(Player *p, s32 along);

/* rider/rumble.c */
void RumbleStart(Player *p, s32 pattern);
void RumbleKeep(Player *p, s32 pattern);

/* rider/state_change.c */
void RiderSetState(Player *p, s32 state);
void RiderSetPart(Player *p, s32 part);
void RiderRideOn(Player *p);
void RiderMoveBoosted(Player *p);
void RiderMove(Player *p);
void RiderMoveFreely(Player *p);

/* rider/touching.c */
void TouchRiders(Player *p);
void TouchBoss(Player *p);
Player *TouchFindRider(Vec3i *at, s32 rider, s32 radius);
s32 TouchTestRider(Player *p, Vec3i *at, s32 radius);
Player *TouchFindHit(Vec3i *at, s32 rider, s32 radius);
void TouchPushByBar(Vec3i *at, s32 width, s32 depth, s16 way);
s32 TouchPushByPost(Vec3i *at, s32 radius, s32 height, s16 rider);
s32 TouchHitByPost(Vec3i *at, s32 radius, s32 height);
s16 TouchAimAtNearest(Vec3i *at, s16 way, s32 rider, s32 reach, s32 near);
s32 TouchBurst(Vec3i *at, s32 rider, s32 radius);
Player *TouchFindHitAndWay(Vec3i *at, s32 rider, s32 radius, Vec3i *to);
s32 TouchPushByBall(Vec3i *at, s32 radius, Player *p);
s32 TouchThrowByBall(Vec3i *at, s32 radius, Player *p);
void TouchAddTarget(HitTarget *target);

/* rider/tricks.c */
void TrickClear(Player *p);
void TrickCountSpin(Player *p, s8 kind);
void TrickCountGrab(Player *p, s8 kind);
s32 JumpLeaveGround(Player *p);
void JumpSteer(Player *p);
s32 JumpEnd(Player *p);
void JumpMove(Player *p);
s32 JumpFly(Player *p);
void SpinBegin(Player *p);
void SpinListen(Player *p, s32 kind);
s32 SpinFlip(Player *p);
s32 SpinFlipBack(Player *p);
s32 SpinTurn(Player *p);
s32 SpinTurnBack(Player *p);
s32 SpinBoth(Player *p);
s32 SpinBothSecond(Player *p);
s32 SpinBothThird(Player *p);
s32 SpinBothFourth(Player *p);
s32 GrabAsked(Player *p);
void GrabRun(Player *p);

/* rider/turret_boss.c */
void TurretBossRun(Player *rider);
s32 TurretBossSetUp(Player *rider);
s32 TurretBossRace(Player *rider);
s32 TurretBossWait(Player *rider);
s32 TurretBossRide(Player *rider);
void TurretBossLevel(Player *rider);
s32 TurretBossRollOut(Player *rider);
s32 TurretBossHit(Player *rider);
s32 TurretBossSquashed(Player *rider);
s32 TurretBossThrown(Player *rider);
s32 TurretBossBeaten(Player *rider);
void TurretBossPlaceSettle(Player *rider);
void TurretBossPartsMake(Player *rider);
void TurretBossDraw(Player *rider);
void TurretBossShadow(Player *rider);

/* rider/two_form_boss.c */
void TwoFormBossRun(Player *rider);
s32 TwoFormBossSetUp(Player *rider);
s32 TwoFormBossRace(Player *rider);
void TwoFormBossChange(Player *rider);
s32 TwoFormBossWait(Player *rider);
s32 TwoFormBossRide(Player *rider);
s32 TwoFormBossRollOut(Player *rider);
s32 TwoFormBossHit(Player *rider);
s32 TwoFormBossStagger(Player *rider);
s32 TwoFormBossThrown(Player *rider);
s32 TwoFormBossBeaten(Player *rider);
void TwoFormBossPlaceSettle(Player *rider);
void TwoFormBossLimbsMake(Player *rider);
void TwoFormBossDraw(Player *rider);
void TwoFormBossShadow(Player *rider);

/* rider/voices.c */
void VoiceOneOfThree(Player *p);
void VoiceWhenFreeFourth(Player *p);
void VoiceShotHit(Player *p);
void VoiceFastHelper(Player *p);
void VoiceWhenFreeSeventh(Player *p);
void VoiceOneOfTwo(Player *p);
void VoiceTenth(Player *p);
void VoiceEleventh(Player *p);
void VoiceTwelfth(Player *p);

/* save/eeprom.c */
void EepromLookAsk(void);
s32 EepromLookAnswer(void);
void EepromReadAsk(u8 slot, SaveData *data);
s32 EepromReadAnswer(void);
void EepromSaveAsk(u8 slot);
s32 EepromSaveAnswer(void);
void EepromWriteAllAsk(const void *data);
s32 EepromWriteAllAnswer(void);

/* save/new_progress.c */
void ProgressNew(void);

/* save/progress.c */
u8 ProgressCourseWon(u8 course);
u8 ProgressRiderOpen(u8 index);
u8 ProgressBoardOwned(u8 board);
u8 ProgressStoryOver(void);

/* save/rewards.c */
void RewardsForCourse(s16 told);
s32 RewardsHasFirstBoards(s32 count);
u8 RewardsAddBoard(u8 board);
void RewardsAddOther(u8 special);

/* sound/echo_effects.c */
void EchoStart(const struct SynthTables *tables);
s32 EchoChange(s32 number);
void EchoMix(struct Mix *mix, s32 count);

/* sound/music_commands.c */
const u8 *MusicTrackEnd(struct Channel *channel, const u8 *data);
const u8 *MusicWaveSet(struct Channel *channel, const u8 *data);
const u8 *MusicSlideStart(struct Channel *channel, const u8 *data);
const u8 *MusicSlideStop(struct Channel *channel, const u8 *data);
const u8 *MusicEnvelopeSet(struct Channel *channel, const u8 *data);
const u8 *MusicTempoSet(struct Channel *channel, const u8 *data);
const u8 *MusicEarlyEndSet(struct Channel *channel, const u8 *data);
const u8 *MusicCutoffSet(struct Channel *channel, const u8 *data);
const u8 *MusicVibratoUp(struct Channel *channel, const u8 *data);
const u8 *MusicVibratoDown(struct Channel *channel, const u8 *data);
const u8 *MusicVibratoStop(struct Channel *channel, const u8 *data);
const u8 *MusicFixedLengthSet(struct Channel *channel, const u8 *data);
const u8 *MusicFixedLengthSkip(struct Channel *channel, const u8 *data);
const u8 *MusicTransposeSet(struct Channel *channel, const u8 *data);
const u8 *MusicTransposeStop(struct Channel *channel, const u8 *data);
const u8 *MusicDetuneSet(struct Channel *channel, const u8 *data);
const u8 *MusicEnvelopeStored(struct Channel *channel, const u8 *data);
const u8 *MusicEnvelopeKeep(struct Channel *channel, const u8 *data);
const u8 *MusicEnvelopeRestart(struct Channel *channel, const u8 *data);
const u8 *MusicWaveKeep(struct Channel *channel, const u8 *data);
const u8 *MusicWaveRestart(struct Channel *channel, const u8 *data);
const u8 *MusicLoopStart(struct Channel *channel, const u8 *data);
const u8 *MusicLoopEnd(struct Channel *channel, const u8 *data);
const u8 *MusicWobbleStart(struct Channel *channel, const u8 *data);
const u8 *MusicWobbleStop(struct Channel *channel, const u8 *data);
const u8 *MusicVelocityRead(struct Channel *channel, const u8 *data);
const u8 *MusicVelocityStop(struct Channel *channel, const u8 *data);
const u8 *MusicVelocitySet(struct Channel *channel, const u8 *data);
const u8 *MusicPanSet(struct Channel *channel, const u8 *data);
const u8 *MusicNothing(struct Channel *channel, const u8 *data);
const u8 *MusicDrumsStart(struct Channel *channel, const u8 *data);
const u8 *MusicDrumsStop(struct Channel *channel, const u8 *data);
const u8 *MusicNothingLater(struct Channel *channel, const u8 *data);
const u8 *MusicJump(struct Channel *channel, const u8 *data);
const u8 *MusicReverbSet(struct Channel *channel, const u8 *data);
const u8 *MusicRandomTranspose(struct Channel *channel, const u8 *data);
const u8 *MusicRandomVolume(struct Channel *channel, const u8 *data);
const u8 *MusicRandomPan(struct Channel *channel, const u8 *data);
const u8 *MusicVolumeSet(struct Channel *channel, const u8 *data);
const u8 *MusicEffectStart(struct Channel *channel, const u8 *data);
const u8 *MusicBendRangeSet(struct Channel *channel, const u8 *data);
const u8 *MusicSweepSet(struct Channel *channel, const u8 *data);
const u8 *MusicReverbKindSet(struct Channel *channel, const u8 *data);

/* sound/music_player.c */
void PlayerStart(const struct PlayerSetup *setup);
void PlayerVolumeSet(s32 kinds, s32 volume);
s32 PlayerSongStart(const struct SongFile *song);
s32 EffectPlay(s32 number);
s32 EffectPlayWith(s32 number, s32 volume, s32 pan, s32 restart, s32 priority);
s32 EffectPlayInPlace(s32 number, s32 volume, s32 pan, s32 handle, s32 priority);
void PlayerStop(s32 kinds, s32 time);
s32 PlayerCount(s32 kinds);
s32 SoundFadeOut(s32 handle, s32 time);
s32 SoundCount(s32 handle);
s32 SoundVolumeSet(s32 handle, s32 volume);
s32 SoundPanSet(s32 handle, s32 pan);
s32 SoundPitchSet(s32 handle, f32 pitch);
s32 SoundTempoSet(s32 handle, s32 tempo);
s32 SoundReverbSet(s32 handle, s32 reverb);
s32 SongPlayFromBank(const struct WaveBankFile *bank, const struct SongFile *song);
s32 EffectPlayFromBank(const struct WaveBankFile *bank, s32 number);
s32 EffectPlayFromBankWith(const struct WaveBankFile *bank, s32 number, s32 volume, s32 pan, s32 restart, s32 priority);
const struct WaveBankFile *SoundBank(s32 handle);
s32 SoundHold(s32 handle);
s32 SoundRelease(s32 handle);
s32 ReverbKindSet(s32 type);
s32 ReverbAllowSongs(s32 allowed);
s32 PlayerUpdate(void);
void ChannelReadNote(struct Channel *channel, s32 number);
void ChannelStartWave(struct Channel *channel, s32 number);
void ChannelTellVolume(struct Channel *channel, s32 number);
void ChannelTellPitch(struct Channel *channel, s32 number, f32 pitch);
void ChannelStartEnvelope(struct Channel *channel);
void ChannelMoveEnvelope(struct Channel *channel);
void ChannelStartSweep(struct Channel *channel);
void ChannelMoveSweep(struct Channel *channel);
f32 ChannelMoveWobble(struct Channel *channel);
f32 ChannelMoveVibrato(struct Channel *channel);
void ChannelReadVolume(struct Channel *channel);
void ChannelReadBend(struct Channel *channel);
f32 PowerOfTwo(f32 power);
s32 PlayerRandom(s32 range);
void ChannelReset(struct Channel *channel);
s32 ChannelFind(const struct SongFile *song, s32 track);
s32 ChannelStartEffect(struct Channel *channel, s32 number, s32 volume, s32 pan, s32 priority);
void SoundFlagsSet(s32 handle, s32 mask, s32 bits);

/* sound/music_thread.c */
void MusicThreadStart(void);
void MusicStopForGood(s32 speed);
void MusicStop(s32 handle, s32 speed);
void MusicSetVolume(s32 handle, s32 volume);
s32 MusicStartSong(const struct WaveBankFile *bank, const struct SongFile *song, s32 reverb);
s32 MusicStartSongDry(const struct WaveBankFile *bank, const struct SongFile *song);
s32 MusicIsPlaying(s32 handle);
s32 MusicCountSounds(void);
void MusicStopChannel(s32 channel, s32 speed);
void MusicStopSounds(s32 speed);
void ChannelKeepPitched(s32 sound, s32 volume, s32 pan, f32 pitch, s32 priority, s32 channel, s32 reverb);
void ChannelKeepPitchedEcho(s32 sound, s32 volume, s32 pan, f32 pitch, s32 priority, s32 channel);
void ChannelPlay(s32 sound, s32 volume, s32 pan, s32 priority, s32 channel, s32 reverb);
void ChannelPlayEcho(s32 sound, s32 volume, s32 pan, s32 priority, s32 channel);
void ChannelPlayMiddle(s32 sound, s32 volume, s32 priority, s32 channel, s32 reverb);
void ChannelPlayMiddleEcho(s32 sound, s32 volume, s32 priority, s32 channel);
void ChannelPlayMiddleLow(s32 sound, s32 volume, s32 channel, s32 reverb);
void ChannelPlayMiddleLowEcho(s32 sound, s32 volume, s32 channel);
void ChannelPlayFull(s32 sound, s32 priority, s32 channel, s32 reverb);
void ChannelPlayFullEcho(s32 sound, s32 priority, s32 channel);
void ChannelPlayFullLow(s32 sound, s32 channel, s32 reverb);
void ChannelPlayFullLowEcho(s32 sound, s32 channel);
void SoundOnceMiddle(s32 sound, s32 volume, s32 priority, s32 reverb);
void SoundOnceMiddleEcho(s32 sound, s32 volume, s32 priority);
void SoundOnce(s32 sound, s32 volume, s32 pan, s32 priority, s32 reverb);
void SoundOnceEcho(s32 sound, s32 volume, s32 pan, s32 priority);
void SoundOnceLow(s32 sound, s32 volume, s32 pan, s32 reverb);
void SoundOnceLowEcho(s32 sound, s32 volume, s32 pan);
void SoundOnceMiddleLow(s32 sound, s32 volume, s32 reverb);
void SoundOnceMiddleLowEcho(s32 sound, s32 volume);
void SoundOnceFull(s32 sound, s32 priority, s32 reverb);
void SoundOnceFullEcho(s32 sound, s32 priority);
void SoundOnceFullLow(s32 sound, s32 reverb);
void SoundOnceFullLowEcho(s32 sound);
s32 MusicCountAll(void);
s32 MusicCountSongs(void);

/* sound/placed_sounds.c */
void SoundSceneBegin(void);
void SoundSceneSetUp(void);
void SoundSceneUpdate(void);
void SoundAddEar(Xform *ear);
void SoundSetReach(s32 near, s32 far);
void SoundPutEar(Xform *ear, s8 id);
void SoundPutEarWithEcho(Xform *ear, u8 reverb, s8 id);
void SoundAt(Vec3i *at, s32 sound);
void SoundAtOnChannel(Vec3i *at, s32 sound, s32 channel);
void SoundAtWithPriority(Vec3i *at, s32 sound, s32 priority, s32 channel);
void SoundAtPitched(Vec3i *at, s32 sound, f32 pitch, s32 priority, s32 channel);
void SoundAtPitchedWithVolume(Vec3i *at, s32 sound, f32 pitch, s32 priority, s32 channel, s32 volume);
void SoundCountStarted(void);

/* sound/songs.c */
void SongTaskIdle(void *task);
void SongTaskLoad(void *task);
void SongTaskSetBank(void *task);
void SongTaskStart(void *task);
void SongTaskPlaying(void *task);
void SongTaskFading(void *task);
void SongTaskStopped(void *task);
void SongDrop(s32 speed);
void SongPlay(s32 song);
void SongPlayWithEcho(s32 song, s32 reverb);
void SongPlaySwelling(s32 song, s32 volume, s32 steps);
void SongSetVolume(s32 volume, s32 steps);
void SongFadeOut(s32 speed);

/* sound/synthesizer.c */
void SynthesizerStart(const struct SynthTables *with, s32 echo);
void SynthStartVoice(s32 number, const struct Wave *wave);
void SynthStopVoice(s32 number);
void SynthSetVolume(s32 number, s32 volume, s32 time);
void SynthSetPan(s32 number, s32 pan);
void SynthSetReverb(s32 number, s32 share);
void SynthSetPitch(s32 number, f32 speed);
s32 ResamplerNeeds(const struct Resampler *r, s32 speed, s32 count);
void ResamplerRun(struct Resampler *r, f32 *in, s32 speed, f32 *out, s32 count);
f32 SampleHeld(f32 sample);
void SoundMix(f32 *lr, s32 frames);

/* system/clear_bytes.c */
void BytesClear(u8 *at, u16 size);

/* system/controller_pak.c */
void PakSetupAsk(void);
s32 PakSetupAnswer(void);
s32 PakSetup(u16 pad);
void PakLoadAsk(void);
s32 PakLoadAnswer(void);
s32 PakLoad(u16 pad, struct PakFile *file);
void PakSaveAsk(void);
s32 PakSaveAnswer(void);
s32 PakSave(u16 pad, struct PakFile *file);
void PakListAsk(void);
s32 PakListAnswer(void);
s32 PakList(u16 pad, struct PakFile *list);
void PakEraseListedAsk(void);
s32 PakEraseListedAnswer(void);
s32 PakEraseListed(u16 pad, u16 number, struct PakFile *list);
void PakEraseAsk(void);
s32 PakEraseAnswer(void);
s32 PakErase(u16 pad, struct PakFile *file);
void PakMeasureAsk(void);
s32 PakMeasureAnswer(void);
s32 PakMeasure(u16 pad);

/* system/controllers.c */
void PadsRest(void);
void PadsInit(void);
void PadsTakeRead(void);

/* system/files.c */
void RomLoadsInit(void);
const void *FileRecord(s32 file);
const void *FileHold(s32 file, s32 *held);
void FileRelease(const void *record);
void FileSweep(void);
s32 RomLoadsLeft(void);

/* system/first_scene.c */
void FirstSceneStart(void);
void FirstSceneReady(void);
void FirstSceneEndOnResult(void);
void FirstSceneNext(void);

/* system/front_flow.c */
void FrontFlowAgain(void);
s32 FrontTitleShown(void);
void FrontFlowStart(void);
void FrontFlowFromLogos(void);
void FrontFlowFromTitle(void);
void FrontFlowLogos(void);
void FrontFlowWaitLogos(void);
void FrontFlowFirstDemo(void);
void FrontFlowWaitFirstDemo(void);
void FrontFlowTitle(void);
void FrontFlowWaitTitle(void);
void FrontFlowDemo(void);
void FrontFlowWaitDemo(void);
void FrontFlowTraining(void);
void FrontFlowWaitTraining(void);
void FrontFlowOptions(void);
void FrontFlowWaitOptions(void);
void FrontFlowLeave(void);
void SessionReset(void);
void SessionClear(void);

/* system/main_loop.c */
void MainThread(void);

/* system/memory_blocks.c */
void BlockReset(void);
void BlockReleaseAll(void);
void *BlockGet(s32 size);
void *BlockRelease(const void *memory);
void BlockSweep(void);
const void *BlockTaken(s32 number, u32 *size);

/* system/model_files.c */
const void *RiderModelsLoad(s16 rider, s16 look);
const void *RiderPicturesLoad(s16 rider, s16 look);
const void *RiderMotionsLoad(s16 rider);
const ModelLists *RiderPlainListsFind(s16 rider, s16 look);
const ModelLists *RiderListsFind(s16 rider, s16 look);
const void *EffectPicturesLoad(void);
const void *TaskFileLoad(s32 number);
const void *BoardModelLoad(s16 board);
const void *BoardPicturesLoad(s16 board);
const void *BoardPaintLoad(s16 paint);
const ModelLists *BoardListsFind(s16 board);
const void *CourseRiderFileLoad(s32 course);
const void *RiderExtraFileLoad(s32 number);
const ModelLists *FaceListsFind(s16 rider, s16 look);
const void *FaceModelsLoad(s16 rider, s16 look);
const void *FacePicturesLoad(s16 rider, s16 look);

/* system/net_play.c */
s32 NetRaceOn(void);
s32 NetMe(void);
s32 NetPlayerGone(s32 player);
s32 NetRaceBroken(void);
u8 NetBoardDesign(u8 board);
void NetRaceExit(void);
void NetRaceSeed(void);
void NetRaceWins(u8 *wins);
s32 NetPauseLine(void);
void NetPauseLinePut(s32 line);
void NetRaceQuit(void);
void NetRaceLeave(void);
s32 NetTickReady(void);
u8 NetPadsRead(OSContPad pads[4]);
void NetTickDone(void);

/* system/pad_notes.c */
void PadNotesDraw(void);
const u16 *TextWithButtons(const u16 *text);

/* system/rumble_check.c */
void RumbleCheckStart(void);
void RumbleCheckAsk(void);
void RumbleCheckEnd(void);

/* system/rumble_pak.c */
void RumbleEmpty(void);
void RumbleFrame(void);
void RumblePadsRun(struct Rumble *rumble);
void RumbleAsk(u16 pad);
void RumbleStopAll(void);
void RumbleClear(void);
void RumbleLookAsk(u16 pad);
s32 RumbleLookAnswer(void);

/* system/scene_run.c */
void SceneListReset(void);
void SceneRunAll(void);
u8 SceneMark(void);
void *LoadPacked(s32 file);
void *LoadPlain(s32 file);
const void *LoadPackedInto(s32 file);

/* system/scenes.c */
void SceneStart(void (*update)(void), u8 priority);
void SceneStartChild(void (*update)(void), u8 priority);
void SceneEnd(void (*on_end)(void));
void SceneSetResult(s16 result);
s16 SceneTakeResult(void);
void SceneSetStep(void (*update)(void));
void SceneRunStep(void (*update)(void));
void *SceneGetMemory(s32 size);
void *SceneMemory(void);
void SceneSetMark(u8 mark);
void SceneMakeTasks(s32 kind0, s32 kind1, s32 kind2, s32 kind3, s32 kind4, s32 kind5, s32 kind6, s32 kind7);
void *TaskStart(void (*update)(void *), u8 kind, u8 id, u8 priority);
s16 TaskRoom(s32 kind);
void TaskRunAll(void);
void TaskSetStep(void (*update)(void *));
void TaskRunStep(void (*update)(void *));
void TaskSetEnd(void (*on_end)(void *));
void TaskEnd(void);
s32 TaskAnyLeft(void);
void TaskEndAll(void);
void TaskEndKind(u8 kind);
void TaskEndKindId(u8 kind, u8 id);
void *TaskGetBlock(s32 size);
void *BlockFree(const void *block);

/* system/tick.c */
void TickRateSet(s32 rate);
void TickStart(void);
void TickNext(void);
s32 TickKeep(s32 value, s32 keep);
s32 TickEase(s32 left, s32 share);
f32 TickKeepF(f32 value, f32 keep);

/* weapon/arcing_shot.c */
void ArcingShotFly(Shot *shot);
Shot *ArcingShotThrow(s32 owner);

/* weapon/boss_bombs.c */
void BossBombLoad(struct BossBomb *o);
void BossBombThrow(struct BossBomb *o);
void BossBombFly(struct BossBomb *o);
void BossBombLie(struct BossBomb *o);
void BossBombEnd(struct BossBomb *o);
void BossBombMake(Player *boss);

/* weapon/boss_pieces.c */
void BossPieceLoad(struct BossPiece *o);
void BossPieceThrow(struct BossPiece *o);
void BossPieceFly(struct BossPiece *o);
void BossPieceLie(struct BossPiece *o);
void BossPieceEnd(struct BossPiece *o);
void BossPieceMake(Player *boss);

/* weapon/boss_rocks.c */
void BossRockLoad(struct BossRock *o);
void BossRockThrow(struct BossRock *o);
void BossRockFly(struct BossRock *o);
void BossRockLie(struct BossRock *o);
void BossRockEnd(struct BossRock *o);
void BossRockMake(Player *boss);

/* weapon/box_burst.c */
void BoxBurstLoad(struct BoxBurst *o);
void BoxBurstBegin(struct BoxBurst *o);
void BoxBurstRun(struct BoxBurst *o);
void BoxBurstFree(struct BoxBurst *o);
void BoxBurstDraw(struct BoxBurst *o);
void BoxBurstMake(Xform *at, s32 kind);

/* weapon/coin_purse.c */
void PurseAddCoins(Player *p, s32 amount);
void PurseAddPoints(Player *p, s32 amount);
s32 PurseCountCoins(Player *p);

/* weapon/coin_thief.c */
s32 CoinThiefAnimateOnce(struct CoinThief *thief, struct ThiefStep *steps);
void CoinThiefAnimateRound(struct CoinThief *thief, struct ThiefStep *steps);
void CoinThiefShow(struct CoinThief *thief, Player *over);
void CoinThiefInit(struct CoinThief *thief);
void CoinThiefWait(struct CoinThief *thief);
void CoinThiefAppear(struct CoinThief *thief);
void CoinThiefFlyUp(struct CoinThief *thief);
void CoinThiefSwoop(struct CoinThief *thief);
void CoinThiefLinger(struct CoinThief *thief);
void CoinThiefVanish(struct CoinThief *thief);
void CoinThiefFree(struct CoinThief *thief);
struct CoinThief *CoinThiefSend(Player *rider, Player *target, s16 delay);

/* weapon/course_gun_shot.c */
void BurstingShotTryRider(Shot *shot);
void CourseGunShotInit(Shot *shot);
void CourseGunShotSetUp(Shot *shot);
void CourseGunShotFly(Shot *shot);
void CourseGunShotFire(s32 way, s32 speed);
void FallingShotInit(Shot *shot);
void FallingShotLaunch(Shot *shot);

/* weapon/course_shot.c */
void CourseShotBegin(Shot *shot);
void CourseShotSetUp(Shot *shot);
void CourseShotTryHit(Shot *shot);
void CourseShotLaunch(Shot *shot);
void CourseShotFly(Shot *shot);
Shot *CourseShotFire(s32 side, u16 way, Vec3i *from);

/* weapon/dropped_coins.c */
s32 LooseThingHold(WorldPicture *sprite, u16 *cell);
s32 LooseThingMove(WorldPicture *sprite, const Vec3i *speed, u16 *cell);
s32 LooseThingTrip(const WorldPicture *sprite, s16 spared, s32 lift);
void LooseThingShow(WorldPicture *sprite);
void LooseThingShowLying(WorldPicture *sprite, s16 wait);
void LooseThingCount(s16 *wait);
void DroppedCoinSpin(struct DroppedCoin *o);
void DroppedCoinLoad(struct DroppedCoin *o);
void DroppedCoinThrow(struct DroppedCoin *o);
void DroppedCoinFly(struct DroppedCoin *o);
void DroppedCoinLie(struct DroppedCoin *o);
void DroppedCoinEnd(struct DroppedCoin *o);
void DroppedCoinMake(Vec3i *at, s32 cell, Vec3i *speed);

/* weapon/dropped_items.c */
void DroppedItemLoad(struct DroppedItem *o);
void DroppedItemThrow(struct DroppedItem *o);
void DroppedItemFly(struct DroppedItem *o);
void DroppedItemLie(struct DroppedItem *o);
void DroppedItemEnd(struct DroppedItem *o);
s32 DroppedItemMake(Vec3i *at, s32 cell, Vec3i *speed, s32 kind, s32 item);

/* weapon/haunting_ghost.c */
void HauntingGhostNextPicture(struct HauntingGhost *ghost);
void HauntingGhostArrive(struct HauntingGhost *ghost);
void HauntingGhostShow(struct HauntingGhost *ghost);
void HauntingGhostAnimate(struct HauntingGhost *ghost);
void HauntingGhostInit(struct HauntingGhost *ghost);
void HauntingGhostAppear(struct HauntingGhost *ghost);
void HauntingGhostRise(struct HauntingGhost *ghost);
void HauntingGhostCrossOver(struct HauntingGhost *ghost);
void HauntingGhostCircle(struct HauntingGhost *ghost);
void HauntingGhostFree(struct HauntingGhost *ghost);
struct HauntingGhost *HauntingGhostSend(Player *rider, Player *target, s16 delay);
struct HauntingGhost *HauntingGhostSetOn(Player *target);

/* weapon/item_box.c */
s32 ItemBoxPickShot(Player *rider, struct ItemBoxes *o);
s32 ItemBoxPickItem(Player *rider, struct ItemBoxes *o);
void ItemBoxSell(struct ItemBox *box, struct ItemBoxes *o, Player *rider);
void ItemBoxRun(struct ItemBox *box, struct ItemBoxes *o);
void ItemBoxesLoad(struct ItemBoxes *o);
void ItemBoxPlaceOne(struct ItemBoxes *o, s32 i);
void ItemBoxesSetOut(struct ItemBoxes *o);
void ItemBoxesRun(struct ItemBoxes *o);
void ItemBoxesFree(struct ItemBoxes *o);
void ItemBoxesMake(s32 set);

/* weapon/item_use.c */
s32 ItemGiveFastHelper(Player *p);
s32 ItemGiveLongHelper(Player *p);
s32 ItemGiveSlowHelper(Player *p);
s32 ItemMakeUnseen(Player *p);
void ItemUseUpdate(Player *p);
s32 ItemWantsToFire(Player *p);
s32 ItemWantsToUse(Player *p);

/* weapon/laid_rock.c */
void LaidRockLoad(struct LaidRock *o);
void LaidRockBegin(struct LaidRock *o);
void LaidRockFall(struct LaidRock *o);
void LaidRockLie(struct LaidRock *o);
void LaidRockEnd(struct LaidRock *o);
struct LaidRock *LaidRockMake(Player *rider);

/* weapon/lying_items.c */
void LyingItemsLoad(struct LyingItems *o);
void LyingItemsSetOut(struct LyingItems *o);
void LyingItemsRun(struct LyingItems *o);
void LyingItemsFree(struct LyingItems *o);
void LyingItemsDraw(struct LyingItems *o);
void LyingItemsMake(s32 set);

/* weapon/random_shot.c */
void RandomShotBegin(Shot *shot);
void RandomShotSetUp(Shot *shot);
void RandomShotTryHit(Shot *shot);
void RandomShotLaunch(Shot *shot);
void RandomShotFly(Shot *shot);
void RandomShotEnd(Shot *shot);
Shot *RandomShotThrow(s32 owner);

/* weapon/rider_effects.c */
void EffectModelLoad(Model *model, const ModelLists *lists);
void EffectModelFree(Model *model);
s32 EffectSizeGrow(s32 size, s32 more);
void EffectModelShow(Model *model);
void LyingModelInit(struct RiderModel *fx);
void LyingModelFollow(struct RiderModel *fx);
void LyingModelShrink(struct RiderModel *fx);
void LyingModelFree(struct RiderModel *fx);
struct RiderModel *LyingModelMake(Player *rider);
void EnclosingModelInit(struct RiderModel *fx);
void EnclosingModelHold(struct RiderModel *fx);
void EnclosingModelFree(struct RiderModel *fx);
void EnclosingModelMake(Player *rider);
void EnclosingModelDrawSolid(struct RiderModel *fx);
void EnclosingModelDrawClear(struct RiderModel *fx);
void EnclosingModelDrawOverlay(struct RiderModel *fx);
void BurstInit(struct Burst *burst);
void BurstSetFlying(struct Burst *burst);
void BurstRun(struct Burst *burst);
void BurstFree(struct Burst *burst);
void BurstMakeBright(Vec3i *at);
void BurstMakeSmoke(Vec3i *at);
void HeldModelInit(struct HeldModel *fx);
void HeldModelFollow(struct HeldModel *fx);
void HeldModelFree(struct HeldModel *fx);
struct HeldModel *HeldModelMake(Player *rider);
void BlastBoomInit(struct Boom *boom);
void BlastBoomShow(struct Boom *boom);
void BlastBoomGrow(struct Boom *boom);
void BlastBoomFade(struct Boom *boom);
void BlastBoomFree(struct Boom *boom);
struct Boom *BlastBoomMakeForAll(Vec3i *at);
struct Boom *BlastBoomMakeForOwner(Vec3i *at, s32 owner);
void WhirlingModelInit(struct TurningModel *fx);
void WhirlingModelPlace(struct TurningModel *fx, s32 turn);
void WhirlingModelFollow(struct TurningModel *fx);
void WhirlingModelShrink(struct TurningModel *fx);
void WhirlingModelFree(struct TurningModel *fx);
struct TurningModel *WhirlingModelMake(Player *rider);
void FallingWeightInit(struct FallingWeight *weight);
void FallingWeightRise(struct FallingWeight *weight);
void FallingWeightDrop(struct FallingWeight *weight);
void FallingWeightBounceOff(struct FallingWeight *weight);
void FallingWeightFree(struct FallingWeight *weight);
struct FallingWeight *FallingWeightMake(Player *rider, Player *target, s16 delay);

/* weapon/seeking_shots.c */
void ShotSpeedSetLength(Vec3i *speed, s32 wanted);
void ShotShow(Shot *shot);
void ShotSetPicture(Shot *shot, u16 frame);
void ShotSetOff(Shot *shot, const Vec3i *spot, const Vec3i *behind, const Xform *part);
s32 ShotMove(Shot *shot, s32 x, s32 y, s32 z, Vec3i *push);
s32 ShotStayAbove(Shot *shot);
void ShotAge(Shot *shot);
void ShotSlide(Shot *shot, s32 length);
void ShotBounce(Shot *shot, s32 length);
void ShotSeek(Shot *shot, s32 reach, s32 near);
void ShotLearnToTurn(Shot *shot, s16 most, s16 more);
void ShotHasHit(Shot *shot);
void ShotSendBack(Shot *shot, Player *rider);
void ShotScatterCoins(Player *rider);
void ShotEndIfDone(Shot *shot, s32 sound);
void SlidingShotInit(Shot *shot);
void SlidingShotSetUp(Shot *shot);
void SlidingShotTryHit(Shot *shot);
void SlidingShotLaunch(Shot *shot);
void SlidingShotFly(Shot *shot);
void SeekingShotEnd(Shot *shot);
Shot *SlidingShotThrow(s32 owner);
void ParachuteShotInit(Shot *shot);
void ParachuteShotSetUp(Shot *shot);
void ParachuteShotTryHit(Shot *shot);
void ParachuteShotLaunch(Shot *shot);
void ParachuteShotFly(Shot *shot);
Shot *ParachuteShotThrow(s32 owner);
void HoldingShotInit(Shot *shot);
void HoldingShotSetUp(Shot *shot);
void HoldingShotTryHit(Shot *shot);
void HoldingShotLaunch(Shot *shot);
void HoldingShotFly(Shot *shot);
Shot *HoldingShotThrow(s32 owner);
void WrappingShotInit(Shot *shot);
void WrappingShotSetUp(Shot *shot);
void WrappingShotTryHit(Shot *shot);
void WrappingShotLaunch(Shot *shot);
void WrappingShotFly(Shot *shot);
void WrappingShotEnd(Shot *shot);
Shot *WrappingShotThrow(s32 owner);
void BurstingShotInit(Shot *shot);
void BurstingShotSetUp(Shot *shot);
void BurstingShotTryHit(Shot *shot);
void BurstingShotLaunch(Shot *shot);
void BurstingShotFly(Shot *shot);
Shot *BurstingShotThrow(s32 owner, s32 side);
void LiftingShotInit(Shot *shot);
void LiftingShotSetUp(Shot *shot);
void LiftingShotTryHit(Shot *shot);
void LiftingShotLaunch(Shot *shot);
void LiftingShotFly(Shot *shot);
Shot *LiftingShotThrow(s32 owner);
Shot *WeaponShotThrow(s32 which, s32 owner, s32 side);

/* weapon/target_shot.c */
void TargetShotBegin(Shot *shot);
void TargetShotSetUp(Shot *shot);
void TargetShotTryHit(Shot *shot);
void TargetShotLaunch(Shot *shot);
void TargetShotFly(Shot *shot);
Shot *TargetShotThrow(s32 owner);

/* weapon/worn_engines.c */
void WornFanPlaceBlades(struct WornFan *fan);
void WornFanInit(struct WornFan *fan);
void WornFanCarry(struct WornFan *fan);
void WornFanFallOff(struct WornFan *fan);
void WornFanFree(struct WornFan *fan);
struct WornFan *WornFanMake(Player *rider);
void WornRocketInit(struct WornRocket *rocket);
void WornRocketCarry(struct WornRocket *rocket);
void WornRocketFallOff(struct WornRocket *rocket);
void WornRocketFree(struct WornRocket *rocket);
struct WornRocket *WornRocketMake(Player *rider);

/* weapon/worn_model.c */
void WornThingFall(Model *body, s32 *fall);
void WornThingPlace(Model *body, Player *rider, s16 lean, s16 size);
void WornModelInit(struct WornModel *worn);
void WornModelCarry(struct WornModel *worn);
void WornModelFallOff(struct WornModel *worn);
void WornModelFree(struct WornModel *worn);
struct WornModel *WornModelMake(Player *rider);

#endif
