/* A cutscene's second group of commands for the screen: a wipe that closes on
 * an actor, and waiting while an actor speaks. */
#include "sbk2.h"
#include "cutscene.h"

/*
 * @routine 860B2800 CutsceneSys2WipeSetup
 * WHAT IT DOES: Readies a new SYS2 WIPE event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneSys2WipeSetup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B2808 CutsceneSys2WipeEdit
 * WHAT IT DOES: Would let a cutscene's editor change a SYS2 WIPE event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneSys2WipeEdit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B2810 CutsceneSys2WipeStart
 * WHAT IT DOES: Starts a wipe that opens or closes round an actor.
 * HOW: The middle is the actor's place, moved by the settings in steps of 0.2.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneSys2WipeStart(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    Wipe *event = &data->wipe;
    Vec3i at;

    at = player->actors[slot].mover.at;
    at.x += event->x * 0x33333;
    at.y += event->y * 0x33333;
    IrisTurnOn(&player->wipe);
    IrisSizeTo(&player->wipe, (event->percent << 16) / 100, event->frames);
    IrisMoveTo(&player->wipe, &at, event->frames);
    IrisSetShape(&player->wipe, event->kind);
}

/*
 * @routine 860B292C CutsceneSys2WipeLast
 * WHAT IT DOES: The fifth routine of the SYS2 WIPE command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s16 CutsceneSys2WipeLast(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    return 0;
}

/*
 * @routine 860B2934 CutsceneSys2WaitSetup
 * WHAT IT DOES: Readies a new SYS2 WAIT event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneSys2WaitSetup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B293C CutsceneSys2WaitEdit
 * WHAT IT DOES: Would let a cutscene's editor change a SYS2 WAIT event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneSys2WaitEdit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B2944 CutsceneSys2WaitStart
 * WHAT IT DOES: Stops a cutscene while an actor speaks.
 * HOW: Marks the player as waiting and opens the balloon, which takes the mark back when it closes; without a balloon the mark is taken back at once.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneSys2WaitStart(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    ActorWait *event = &data->wait;
    SpeechBalloon *balloon;

    CutscenePlayerWait(player);
    balloon = TaskStart(BalloonSetUp, 1, 0, 0x64);
    if (balloon != NULL) {
        balloon->story = player;
        balloon->speaker = player->actors[slot].actor;
        balloon->x = event->x;
        balloon->y = event->y;
        balloon->speech = event->speech;
    } else {
        player->waiting = 0;
    }
}
