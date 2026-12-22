/* Clearing memory. */
#include "sbk2.h"

/*
 * @routine 800154A8 BytesClear
 * WHAT IT DOES: Clears a piece of memory.
 * HOW: Byte by byte.
 * Entry: the memory, its size. Exit: nothing.
 */
void BytesClear(u8 *at, u16 size) {
    s32 i;

    for (i = 0; i < size; i++) {
        at[i] = 0;
    }
}
