/* A cutscene's commands for its actors: where they stand and go, how they
 * turn, grow and fade, and what they do meanwhile. Each command is a few
 * settings and a routine that hands them to the actor's mover and figure.
 * CHR in the commands' own names is an actor. */
#include "sbk2.h"
#include "cutscene.h"

/* What the mover says about the half turn it gave an actor at once: to which side. */
enum { TURN_ONE_WAY = 1, TURN_OTHER_WAY = 2 };

/*
 * WHAT IT DOES: Finds the motion that hides the half turn an actor was given at once.
 * Entry: the actor, what the mover said of its turn. Exit: the motion, -1 when there was no half turn.
 */
static s16 TurningMotion(Actor *actor, s32 turned) {
    switch (turned) {
    case TURN_ONE_WAY:
        ActorCut(actor);
        return ActorFixedNumberFirst();
    case TURN_OTHER_WAY:
        ActorCut(actor);
        return ActorFixedNumberSecond();
    }
    return -1;
}

/*
 * @routine 860B0A40 CutsceneChrPositionSetup
 * WHAT IT DOES: Readies a new CHR POSITION event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrPositionSetup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B0A48 CutsceneChrPositionEdit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR POSITION event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrPositionEdit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B0A50 CutsceneChrPositionStart
 * WHAT IT DOES: Puts an actor somewhere at once and sets its motion.
 * HOW: Sets the mover, builds its matrix and gives it to the figure.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrPositionStart(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    ActorPlace *event = &data->place;
    CutsceneActor *track;

    track = &player->actors[slot];
    ActorPutUpright(&track->mover, event->to.x, event->to.y, event->to.z, event->turn);
    ActorShapeMake(&track->mover);
    ActorSetPlace(track->actor, &track->mover.shape);
    ActorCut(track->actor);
    ActorStartMotion(track->actor, event->motion, event->next_motion, event->repeat, -1, event->lean);
    ActorSetSignal(track->actor, event->signal);
}

/*
 * @routine 860B0B08 CutsceneChrPositionLast
 * WHAT IT DOES: The fifth routine of the CHR POSITION command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s16 CutsceneChrPositionLast(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    return 0;
}

/*
 * @routine 860B0B10 CutsceneChrMoveSetup
 * WHAT IT DOES: Readies a new CHR MOVE event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrMoveSetup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B0B18 CutsceneChrMoveEdit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR MOVE event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrMoveEdit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B0B20 CutsceneChrMoveStart
 * WHAT IT DOES: Starts an actor on its way to a place.
 * HOW: When the mover turned it half round at once, a turning motion for that side goes before the event's own.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrMoveStart(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    ActorMove *event = &data->move;
    CutsceneActor *track;
    s16 turning;

    track = &player->actors[slot];
    turning = TurningMotion(track->actor, ActorWalkTo(&track->mover, track->actor, event->to.x, event->to.y, event->to.z, event->frames, event->turn, 0, 1));
    ActorStartMotion(track->actor, event->motion, event->next_motion, event->repeat, turning, event->option);
    ActorSetSignal(track->actor, event->signal);
}

/*
 * @routine 860B0C38 CutsceneChrMoveLast
 * WHAT IT DOES: The fifth routine of the CHR MOVE command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s16 CutsceneChrMoveLast(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    return 0;
}

/*
 * @routine 860B0C40 CutsceneChrAnimeSetup
 * WHAT IT DOES: Readies a new CHR ANIME event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrAnimeSetup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B0C48 CutsceneChrAnimeEdit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR ANIME event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrAnimeEdit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B0C50 CutsceneChrAnimeStart
 * WHAT IT DOES: Stops an actor where it is and gives it a motion.
 * HOW: Sets the mover to standing.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrAnimeStart(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    ActorAnime *event = &data->anime;
    CutsceneActor *track;

    track = &player->actors[slot];
    track->mover.state = 0;
    ActorStartMotion(track->actor, event->motion, event->next_motion, event->repeat, -1, -1);
    ActorSetSignal(track->actor, event->signal);
}

/*
 * @routine 860B0CCC CutsceneChrAnimeLast
 * WHAT IT DOES: The fifth routine of the CHR ANIME command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s16 CutsceneChrAnimeLast(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    return 0;
}

/*
 * @routine 860B0CD4 CutsceneChrDispSetup
 * WHAT IT DOES: Readies a new CHR DISP event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrDispSetup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B0CDC CutsceneChrDispEdit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR DISP event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrDispEdit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B0CE4 CutsceneChrDispStart
 * WHAT IT DOES: Shows or hides an actor.
 * HOW: Hands the setting to the figure.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrDispStart(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    ActorSwitch *event = &data->switched;

    ActorSetShown(player->actors[slot].actor, event->value);
}

/*
 * @routine 860B0D24 CutsceneChrItemSetup
 * WHAT IT DOES: Readies a new CHR ITEM event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrItemSetup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B0D2C CutsceneChrItemEdit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR ITEM event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrItemEdit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B0D34 CutsceneChrItemStart
 * WHAT IT DOES: Sets what an actor carries.
 * HOW: Hands the setting to the figure.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrItemStart(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    ActorSwitch *event = &data->switched;

    ActorShowHeld(player->actors[slot].actor, event->value);
}

/*
 * @routine 860B0D74 CutsceneChrTurnSetup
 * WHAT IT DOES: Readies a new CHR TURN event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrTurnSetup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B0D7C CutsceneChrTurnEdit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR TURN event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrTurnEdit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B0D84 CutsceneChrTurnStart
 * WHAT IT DOES: Turns an actor on the spot.
 * HOW: The mover says which way round is shorter; the figure gets the turning motion for that side first.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrTurnStart(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    ActorTurn *event = &data->turn;
    CutsceneActor *track;
    s16 turning;

    track = &player->actors[slot];
    turning = TurningMotion(track->actor, ActorTurnTo(&track->mover, track->actor, event->turn));
    ActorPlayChain(track->actor, event->motion, event->next_motion, -1, turning);
}

/*
 * @routine 860B0E5C CutsceneChrMove2Setup
 * WHAT IT DOES: Readies a new CHR MOVE2 event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrMove2Setup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B0E64 CutsceneChrMove2Edit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR MOVE2 event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrMove2Edit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B0E6C CutsceneChrMove2Start
 * WHAT IT DOES: Starts an actor on its way to a place, as CHR MOVE but gathering speed.
 * HOW: As CHR MOVE, with the mover's other way of moving.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrMove2Start(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    ActorMove *event = &data->move;
    CutsceneActor *track;
    s16 turning;

    track = &player->actors[slot];
    turning = TurningMotion(track->actor, ActorWalkTo(&track->mover, track->actor, event->to.x, event->to.y, event->to.z, event->frames, event->turn, 1, event->option));
    ActorStartMotion(track->actor, event->motion, event->next_motion, event->repeat, turning, event->option2);
    ActorSetSignal(track->actor, event->signal);
}

/*
 * @routine 860B0F88 CutsceneChrMove2Last
 * WHAT IT DOES: The fifth routine of the CHR MOVE2 command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s16 CutsceneChrMove2Last(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    return 0;
}

/*
 * @routine 860B0F90 CutsceneChrZoomSetup
 * WHAT IT DOES: Readies a new CHR ZOOM event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrZoomSetup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B0F98 CutsceneChrZoomEdit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR ZOOM event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrZoomEdit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B0FA0 CutsceneChrZoomStart
 * WHAT IT DOES: Makes an actor grow or shrink, the same in all directions.
 * HOW: Turns percent into 16.16 and sets it for x, y and z.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrZoomStart(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    ActorZoom *event = &data->zoom;
    ActorMover *mover;
    s32 size;

    mover = &player->actors[slot].mover;
    size = (event->percent << 16) / 100;
    ActorGrowX(mover, size, event->frames);
    ActorGrowY(mover, size, event->frames);
    ActorGrowZ(mover, size, event->frames);
}

/*
 * @routine 860B1048 CutsceneChrZoomLast
 * WHAT IT DOES: The fifth routine of the CHR ZOOM command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s16 CutsceneChrZoomLast(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    return 0;
}

/*
 * @routine 860B1050 CutsceneChrBoardMoveSetup
 * WHAT IT DOES: Readies a new CHR BOARD MOVE event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrBoardMoveSetup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B1058 CutsceneChrBoardMoveEdit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR BOARD MOVE event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrBoardMoveEdit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B1060 CutsceneChrBoardMoveStart
 * WHAT IT DOES: Starts an actor on its way to a place on its board.
 * HOW: Hands the settings to the mover and the figure.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrBoardMoveStart(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    ActorMove *event = &data->move;
    CutsceneActor *track;

    track = &player->actors[slot];
    ActorWalkAndSlide(&track->mover, track->actor, event->to.x, event->to.y, event->to.z, event->frames, event->turn, event->motion, event->option, event->option2);
    ActorPlayChain(track->actor, event->motion, event->next_motion, event->repeat, -1);
    ActorSetSignal(track->actor, event->signal);
}

/*
 * @routine 860B111C CutsceneChrBoardMoveLast
 * WHAT IT DOES: The fifth routine of the CHR BOARD MOVE command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s16 CutsceneChrBoardMoveLast(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    return 0;
}

/*
 * @routine 860B1124 CutsceneChrTurn2Setup
 * WHAT IT DOES: Readies a new CHR TURN2 event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrTurn2Setup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B112C CutsceneChrTurn2Edit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR TURN2 event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrTurn2Edit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B1134 CutsceneChrTurn2Start
 * WHAT IT DOES: Turns an actor on the spot, with two more settings than CHR TURN.
 * HOW: As CHR TURN.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrTurn2Start(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    ActorTurn *event = &data->turn;
    CutsceneActor *track;
    s16 turning;

    track = &player->actors[slot];
    turning = TurningMotion(track->actor, ActorTurnInFrames(&track->mover, track->actor, event->turn, event->way, event->frames));
    ActorPlayChain(track->actor, event->motion, event->next_motion, -1, turning);
}

/*
 * @routine 860B1218 CutsceneChrRotateSetup
 * WHAT IT DOES: Readies a new CHR ROTATE event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrRotateSetup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B1220 CutsceneChrRotateEdit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR ROTATE event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrRotateEdit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B1228 CutsceneChrRotateStart
 * WHAT IT DOES: Takes an actor round the middle of the scene in a circle.
 * HOW: Hands the settings to the mover and sets the motion.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrRotateStart(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    ActorTurn *event = &data->turn;
    CutsceneActor *track;

    track = &player->actors[slot];
    ActorCircle(&track->mover, event->turn, event->frames, event->way);
    ActorPlayThen(track->actor, event->motion, event->next_motion, -1);
}

/*
 * @routine 860B129C CutsceneChrRotateLast
 * WHAT IT DOES: The fifth routine of the CHR ROTATE command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s16 CutsceneChrRotateLast(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    return 0;
}

/*
 * @routine 860B12A4 CutsceneChrHopSetup
 * WHAT IT DOES: Readies a new CHR HOP event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrHopSetup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B12AC CutsceneChrHopEdit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR HOP event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrHopEdit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B12B4 CutsceneChrHopStart
 * WHAT IT DOES: Makes an actor hop.
 * HOW: Hands three settings to the mover and sets the motion, once.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrHopStart(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    ActorHop *event = &data->hop;
    CutsceneActor *track;

    track = &player->actors[slot];
    ActorJump(&track->mover, event->speed, event->climb, event->pull);
    ActorPlayThen(track->actor, event->motion, event->next_motion, 1);
}

/*
 * @routine 860B1328 CutsceneChrBackSetup
 * WHAT IT DOES: Readies a new CHR BACK event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrBackSetup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B1330 CutsceneChrBackEdit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR BACK event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrBackEdit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B1338 CutsceneChrBackStart
 * WHAT IT DOES: Takes an actor to a place without turning it.
 * HOW: Hands the settings to the mover and sets the motion.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrBackStart(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    ActorMove *event = &data->move;
    CutsceneActor *track;

    track = &player->actors[slot];
    ActorWalkBackward(&track->mover, event->to.x, event->to.y, event->to.z, event->frames);
    ActorPlayChain(track->actor, event->motion, event->next_motion, event->repeat, -1);
    ActorSetSignal(track->actor, event->signal);
}

/*
 * @routine 860B13C8 CutsceneChrBackLast
 * WHAT IT DOES: The fifth routine of the CHR BACK command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s16 CutsceneChrBackLast(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    return 0;
}

/*
 * @routine 860B13D0 CutsceneChrZoom2Setup
 * WHAT IT DOES: Readies a new CHR ZOOM2 event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrZoom2Setup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B13D8 CutsceneChrZoom2Edit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR ZOOM2 event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrZoom2Edit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B13E0 CutsceneChrZoom2Start
 * WHAT IT DOES: Stretches an actor, with a size of its own for x, y and z.
 * HOW: Turns each percent into 16.16 and sets it.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrZoom2Start(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    ActorZoom2 *event = &data->zoom2;
    ActorMover *mover;
    s32 x;
    s32 y;
    s32 z;

    mover = &player->actors[slot].mover;
    x = (event->percent_x << 16) / 100;
    y = (event->percent_y << 16) / 100;
    z = (event->percent_z << 16) / 100;
    ActorGrowX(mover, x, event->frames);
    ActorGrowY(mover, y, event->frames);
    ActorGrowZ(mover, z, event->frames);
}

/*
 * @routine 860B14CC CutsceneChrZoom2Last
 * WHAT IT DOES: The fifth routine of the CHR ZOOM2 command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s16 CutsceneChrZoom2Last(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    return 0;
}

/*
 * @routine 860B14D4 CutsceneChrUpdownSetup
 * WHAT IT DOES: Readies a new CHR UPDOWN event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrUpdownSetup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B14DC CutsceneChrUpdownEdit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR UPDOWN event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrUpdownEdit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B14E4 CutsceneChrUpdownStart
 * WHAT IT DOES: Takes an actor up or down to a place.
 * HOW: Hands the settings to the mover and sets the motion.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrUpdownStart(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    ActorMove *event = &data->move;
    CutsceneActor *track;

    track = &player->actors[slot];
    ActorSlideTo(&track->mover, track->actor, event->to.x, event->to.y, event->to.z, event->frames);
    ActorStartMotion(track->actor, event->motion, event->next_motion, event->repeat, -1, event->option);
    ActorSetSignal(track->actor, event->signal);
}

/*
 * @routine 860B1588 CutsceneChrUpdownLast
 * WHAT IT DOES: The fifth routine of the CHR UPDOWN command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s16 CutsceneChrUpdownLast(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    return 0;
}

/*
 * @routine 860B1590 CutsceneChrFaceSetup
 * WHAT IT DOES: Readies a new CHR FACE event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrFaceSetup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B1598 CutsceneChrFaceEdit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR FACE event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrFaceEdit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B15A0 CutsceneChrFaceStart
 * WHAT IT DOES: Gives an actor a face.
 * HOW: Hands the setting to the figure.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrFaceStart(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    ActorFace *event = &data->face;

    ActorSetFace(player->actors[slot].actor, event->face);
}

/*
 * @routine 860B15E0 CutsceneChrAnime2Setup
 * WHAT IT DOES: Readies a new CHR ANIME2 event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrAnime2Setup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B15E8 CutsceneChrAnime2Edit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR ANIME2 event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrAnime2Edit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B15F0 CutsceneChrAnime2Start
 * WHAT IT DOES: Gives an actor a motion while it goes on moving.
 * HOW: As CHR ANIME, but the mover stays under way.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrAnime2Start(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    ActorAnime *event = &data->anime;
    CutsceneActor *track;

    track = &player->actors[slot];
    track->mover.state = 1;
    ActorStartMotion(track->actor, event->motion, event->next_motion, event->repeat, -1, -1);
    ActorSetSignal(track->actor, event->signal);
}

/*
 * @routine 860B1670 CutsceneChrAnime2Last
 * WHAT IT DOES: The fifth routine of the CHR ANIME2 command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s16 CutsceneChrAnime2Last(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    return 0;
}

/*
 * @routine 860B1678 CutsceneChrMove3Setup
 * WHAT IT DOES: Readies a new CHR MOVE3 event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrMove3Setup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B1680 CutsceneChrMove3Edit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR MOVE3 event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrMove3Edit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B1688 CutsceneChrMove3Start
 * WHAT IT DOES: Starts an actor on its way to a place, with no turning motion first.
 * HOW: Hands the settings to the mover and sets the motion.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrMove3Start(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    ActorMove *event = &data->move;
    CutsceneActor *track;

    track = &player->actors[slot];
    ActorWalkTurning(&track->mover, track->actor, event->to.x, event->to.y, event->to.z, event->frames, event->turn);
    ActorStartMotion(track->actor, event->motion, event->next_motion, event->repeat, -1, event->option);
    ActorSetSignal(track->actor, event->signal);
}

/*
 * @routine 860B1734 CutsceneChrMove3Last
 * WHAT IT DOES: The fifth routine of the CHR MOVE3 command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s16 CutsceneChrMove3Last(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    return 0;
}

/*
 * @routine 860B173C CutsceneChrModelDispSetup
 * WHAT IT DOES: Readies a new CHR MODEL DISP event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrModelDispSetup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B1744 CutsceneChrModelDispEdit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR MODEL DISP event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrModelDispEdit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B174C CutsceneChrModelDispStart
 * WHAT IT DOES: Sets or clears the mark of one part of an actor, which says whether it is drawn.
 * HOW: The figure keeps a bit for each part.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrModelDispStart(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    ActorSwitch *event = &data->switched;
    CutsceneActor *track;

    track = &player->actors[slot];
    if (event->on != 0) {
        ActorShowPart(track->actor, event->value);
    } else {
        ActorHidePart(track->actor, event->value);
    }
}

/*
 * @routine 860B17B0 CutsceneChrMoveSightSetup
 * WHAT IT DOES: Readies a new CHR MOVE SIGHT event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrMoveSightSetup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B17B8 CutsceneChrMoveSightEdit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR MOVE SIGHT event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrMoveSightEdit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B17C0 CutsceneChrMoveSightStart
 * WHAT IT DOES: Starts an actor on a way for which the mover also gets a place and two more settings.
 * HOW: Hands the settings to the mover and sets the motion.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrMoveSightStart(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    ActorSight *event = &data->sight;
    CutsceneActor *track;

    track = &player->actors[slot];
    ActorThrow(&track->mover, &event->to, event->frames, event->climb, event->pull);
    ActorPlayThen(track->actor, event->motion, event->next_motion, event->repeat);
    ActorSetSignal(track->actor, event->signal);
}

/*
 * @routine 860B1860 CutsceneChrMoveSightLast
 * WHAT IT DOES: The fifth routine of the CHR MOVE SIGHT command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s16 CutsceneChrMoveSightLast(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    return 0;
}

/*
 * @routine 860B1868 CutsceneChrAlphaSetup
 * WHAT IT DOES: Readies a new CHR ALPHA event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrAlphaSetup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B1870 CutsceneChrAlphaEdit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR ALPHA event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrAlphaEdit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B1878 CutsceneChrAlphaStart
 * WHAT IT DOES: Starts an actor fading to another alpha.
 * HOW: Sets it at once when there are no frames for it or it has that alpha already, else works out the step and marks the actor busy. The colour is kept too but nothing uses it.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrAlphaStart(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    ActorAlpha *event = &data->alpha;
    AlphaWork *work;
    Actor *actor;
    u8 alpha;

    work = &CutsceneActorWork(player, slot)->work.alpha;
    actor = player->actors[slot].actor;
    work->frames = event->frames;
    alpha = ActorGetAlpha(actor);
    if (work->frames == 0 || event->alpha == alpha) {
        ActorSetAlpha(actor, event->alpha);
    } else {
        work->red = event->red << 16;
        work->green = event->green << 16;
        work->blue = event->blue << 16;
        work->to = event->alpha << 16;
        work->alpha = alpha << 16;
        work->step = (work->to - work->alpha) / work->frames;
        CutsceneActorSetBusy(player, slot);
    }
}

/*
 * @routine 860B19B8 CutsceneChrAlphaStep
 * WHAT IT DOES: Goes on with an actor's fading.
 * HOW: Sets the alpha, then moves it on, in every tick; past the end no steps are left, and the next call ends it.
 * Entry: the player, the track. Exit: nothing.
 */
void CutsceneChrAlphaStep(CutscenePlayer *player, s8 slot) {
    AlphaWork *work;

    work = &CutsceneActorWork(player, slot)->work.alpha;
    if (work->frames > 0) {
        ActorSetAlpha(player->actors[slot].actor, (u8)(work->alpha >> 16));
        work->alpha += TickPart(work->step);
        if (TickLast()) {
            work->frames--;
            if (work->step == 0 || (work->step > 0 && work->to < work->alpha) ||
                (work->step < 0 && work->alpha < work->to)) {
                work->frames = 0;
            }
        }
    } else {
        CutsceneActorSetDone(player, slot);
    }
}

/*
 * @routine 860B1A88 CutsceneChrAlphaLast
 * WHAT IT DOES: The fifth routine of the CHR ALPHA command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s16 CutsceneChrAlphaLast(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    return 0;
}

/*
 * @routine 860B1A90 CutsceneChrPosition2Setup
 * WHAT IT DOES: Readies a new CHR POSITION2 event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrPosition2Setup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B1A98 CutsceneChrPosition2Edit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR POSITION2 event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrPosition2Edit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B1AA0 CutsceneChrPosition2Start
 * WHAT IT DOES: Puts an actor somewhere at once, with two more turns than CHR POSITION.
 * HOW: As CHR POSITION.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrPosition2Start(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    ActorPlace *event = &data->place;
    CutsceneActor *track;

    track = &player->actors[slot];
    ActorPut(&track->mover, event->to.x, event->to.y, event->to.z, event->turn, event->pitch, event->roll);
    ActorShapeMake(&track->mover);
    ActorSetPlace(track->actor, &track->mover.shape);
    ActorCut(track->actor);
    ActorStartMotion(track->actor, event->motion, event->next_motion, event->repeat, -1, event->lean);
    ActorSetSignal(track->actor, event->signal);
}

/*
 * @routine 860B1B68 CutsceneChrPosition2Last
 * WHAT IT DOES: The fifth routine of the CHR POSITION2 command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s16 CutsceneChrPosition2Last(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    return 0;
}

/*
 * @routine 860B1B70 CutsceneChrTurn3Setup
 * WHAT IT DOES: Readies a new CHR TURN3 event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrTurn3Setup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B1B78 CutsceneChrTurn3Edit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR TURN3 event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrTurn3Edit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B1B80 CutsceneChrTurn3Start
 * WHAT IT DOES: Turns an actor on the spot, with three more settings than CHR TURN and no turning motion.
 * HOW: Hands the settings to the mover and sets the motion.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrTurn3Start(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    ActorTurn *event = &data->turn;
    CutsceneActor *track;

    track = &player->actors[slot];
    ActorSpin(&track->mover, track->actor, event->turn, event->way, event->frames, event->pace);
    ActorPlayChain(track->actor, event->motion, event->next_motion, -1, -1);
}

/*
 * @routine 860B1C10 CutsceneChrTurn3Last
 * WHAT IT DOES: The fifth routine of the CHR TURN3 command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s16 CutsceneChrTurn3Last(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    return 0;
}

/*
 * @routine 860B1C18 CutsceneChrKagedispSetup
 * WHAT IT DOES: Readies a new CHR KAGEDISP event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrKagedispSetup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B1C20 CutsceneChrKagedispEdit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR KAGEDISP event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrKagedispEdit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B1C28 CutsceneChrKagedispStart
 * WHAT IT DOES: Switches an actor's shadow (kage) on or off.
 * HOW: Two routines of the figure, one for each.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrKagedispStart(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    ActorShadow *event = &data->shadow;
    CutsceneActor *track;

    track = &player->actors[slot];
    if (event->on != 0) {
        ActorShowShadow(track->actor);
    } else {
        ActorHideShadow(track->actor);
    }
}
