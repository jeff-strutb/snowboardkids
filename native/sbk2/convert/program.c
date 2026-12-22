/* program.c: whether the program's data is whole once all else has been converted.
 *
 * What the program has of its own to draw with are thirteen lists, each made native in
 * its place by conv_program_list (lists.c) with the two small pictures they load, and rows
 * of vertices, which os/lift.c turns as any other data. Every other picture and palette
 * comes from a file. */
#include "convert.h"
#include "sbk_syms.h"

/* those the converter alone knows have no address on the cartridge */
static void ConvertedCheck(void) {
    const u8 *bytes;
    s32 i;
    u32 j;

    for (i = 0; i < sbk_nobjs; i++) {
        if (sbk_objs[i].addr != 0) {
            continue;
        }
        bytes = sbk_objs[i].nat;
        for (j = 0; j < sbk_objs[i].size && bytes[j] == 0; j++) {
        }
        if (j == sbk_objs[i].size) {
            conv_stop("%s is CONVERTED and nothing sets it", sbk_objs[i].name);
        }
    }
}

void conv_program(void) {
    ConvertedCheck();
}
