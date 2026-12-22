/* What the rest of the game asks of the ground under a place. */
#include "sbk2.h"

typedef struct Ground Ground;

s32 GroundFloorHeight(Ground *ground, u16 cell, Vec3i *at);
s32 GroundFloorPlane(Ground *ground, u16 cell, Vec3i *at, Vec3i *normal);
s32 GroundRoofRoom(Ground *ground, u16 cell, Vec3i *at, s32 height);
void GroundFloorKind(Ground *ground, u16 cell, Vec3i *at, u8 *kind, u8 *mark);

/*
 * @routine 8005CFC0 GroundHeightGet
 * WHAT IT DOES: Tells how high the ground lies at a place.
 * HOW: Hands it on.
 * Entry: the ground, the cell the place lies in, the place. Exit: the height.
 */
s32 GroundHeightGet(Ground *ground, u16 cell, Vec3i *at) {
    return GroundFloorHeight(ground, cell, at);
}

/*
 * @routine 8005CFDC GroundHeightAndNormal
 * WHAT IT DOES: Tells how high the ground lies at a place, and which way it faces.
 * HOW: Hands it on without the fourth parameter, which is not used.
 * Entry: the ground, the cell, the place, a word, where the direction goes. Exit: the height, the direction.
 */
s32 GroundHeightAndNormal(Ground *ground, u16 cell, Vec3i *at, s32 unused, Vec3i *normal) {
    return GroundFloorPlane(ground, cell, at, normal);
}

/*
 * @routine 8005CFFC GroundKindGet
 * WHAT IT DOES: Tells what kind of ground lies at a place.
 * HOW: Hands it on.
 * Entry: the ground, the cell, the place, where the two answers go. Exit: the answers.
 */
void GroundKindGet(Ground *ground, u16 cell, Vec3i *at, u8 *kind, u8 *mark) {
    GroundFloorKind(ground, cell, at, kind, mark);
}

/*
 * @routine 8005D020 GroundRoomAbove
 * WHAT IT DOES: Tells how much room there is above a place, up to what hangs over the ground.
 * HOW: Hands it on.
 * Entry: the ground, the cell, the place, the height to measure from. Exit: the room.
 */
s32 GroundRoomAbove(Ground *ground, u16 cell, Vec3i *at, s32 height) {
    return GroundRoofRoom(ground, cell, at, height);
}
