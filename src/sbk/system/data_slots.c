/* The numbers of the loaded data blocks: 64 slots, one for each kind of thing
 * the game loads (fonts, sprite sheets, models, scratch buffers). */
#include "sbk.h"

#define SLOTS 64
#define FIRST_SCENE_SLOT 7      /* the ones before it stay loaded for good */
#define EMPTY -1

extern s16 loaded_blocks[SLOTS];

s32 MemoryGive(s32 block);

/*
 * @routine 800458E0 DataSlotsClear
 * WHAT IT DOES: Marks every data slot empty, when the game starts.
 * HOW: Sets all 64 to -1.
 * Entry: nothing. Exit: nothing.
 */
void DataSlotsClear(void) {
    s32 i;

    for (i = 0; i < SLOTS; i++) loaded_blocks[i] = EMPTY;
}

/*
 * @routine 80045914 DataSlotsFreeScene
 * WHAT IT DOES: Gives back all the data a scene loaded, before the next one.
 * HOW: Frees each block from slot 7 on; the slot becomes what the free
 *   returns, -1.
 * Entry: nothing. Exit: nothing.
 */
void DataSlotsFreeScene(void) {
    s32 i;

    for (i = FIRST_SCENE_SLOT; i < SLOTS; i++) {
        if (loaded_blocks[i] != EMPTY) {
            loaded_blocks[i] = MemoryGive(loaded_blocks[i]);
        }
    }
}
