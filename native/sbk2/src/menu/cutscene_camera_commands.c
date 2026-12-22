/* A cutscene's commands for the camera. */
#include "sbk2.h"
#include "cutscene.h"

/*
 * @routine 860B08C0 CutsceneCameraResetSetup
 * WHAT IT DOES: Readies a new CAMERA RESET event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneCameraResetSetup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B08C8 CutsceneCameraResetEdit
 * WHAT IT DOES: Would let a cutscene's editor change a CAMERA RESET event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneCameraResetEdit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B08D0 CutsceneCameraResetStart
 * WHAT IT DOES: Puts the camera somewhere at once.
 * HOW: Hands the settings to the camera. What the views show is not blended with the picture before.
 * Entry: the event, the player. Exit: nothing.
 */
void CutsceneCameraResetStart(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    CameraReset *event = &data->camera_reset;

    CutsceneCameraReset(player->camera, event->turn, event->tilt, event->y, event->z, event->x);
    DrawCut(player->view);
    DrawCut(player->view2);
    DrawCut(player->view3);
}

/*
 * @routine 860B0910 CutsceneCameraMoveSetup
 * WHAT IT DOES: Readies a new CAMERA MOVE event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneCameraMoveSetup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B0918 CutsceneCameraMoveEdit
 * WHAT IT DOES: Would let a cutscene's editor change a CAMERA MOVE event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneCameraMoveEdit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B0920 CutsceneCameraMoveStart
 * WHAT IT DOES: Starts moving the camera to a new place and turn.
 * HOW: Sets each of the five values on its way, in the same number of frames.
 * Entry: the event, the player. Exit: nothing.
 */
void CutsceneCameraMoveStart(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    CameraMove *event = &data->camera_move;

    CutsceneCameraTurn(player->camera, event->turn, event->frames);
    CutsceneCameraTilt(player->camera, event->tilt, event->frames);
    CutsceneCameraMoveX(player->camera, event->x, event->frames);
    CutsceneCameraMoveY(player->camera, event->y, event->frames);
    CutsceneCameraMoveZ(player->camera, event->z, event->frames);
}

/*
 * @routine 860B099C CutsceneCameraMoveLast
 * WHAT IT DOES: The fifth routine of the CAMERA MOVE command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s16 CutsceneCameraMoveLast(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    return 0;
}

/*
 * @routine 860B09A4 CutsceneCameraJishinSetup
 * WHAT IT DOES: Readies a new CAMERA JISHIN event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneCameraJishinSetup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B09AC CutsceneCameraJishinEdit
 * WHAT IT DOES: Would let a cutscene's editor change a CAMERA JISHIN event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneCameraJishinEdit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B09B4 CutsceneCameraJishinStart
 * WHAT IT DOES: Shakes the camera as in an earthquake (jishin).
 * HOW: The setting counts in steps of 0.64.
 * Entry: the event, the player. Exit: nothing.
 */
void CutsceneCameraJishinStart(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    CameraShake *event = &data->camera_shake;

    CutsceneCameraShake(player->camera, event->size * 0xA3D7, event->frames);
}

/*
 * @routine 860B09F4 CutsceneCameraRotateSetup
 * WHAT IT DOES: Readies a new CAMERA ROTATE event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneCameraRotateSetup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B09FC CutsceneCameraRotateEdit
 * WHAT IT DOES: Would let a cutscene's editor change a CAMERA ROTATE event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneCameraRotateEdit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B0A04 CutsceneCameraRotateStart
 * WHAT IT DOES: Turns the camera on at an even speed.
 * HOW: Hands the settings to the camera.
 * Entry: the event, the player. Exit: nothing.
 */
void CutsceneCameraRotateStart(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    CameraRotate *event = &data->camera_rotate;

    CutsceneCameraRotate(player->camera, event->speed, event->frames);
}

/*
 * @routine 860B0A2C CutsceneCameraRotateLast
 * WHAT IT DOES: The fifth routine of the CAMERA ROTATE command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s16 CutsceneCameraRotateLast(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    return 0;
}
