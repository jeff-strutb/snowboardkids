/* unpack.c: a packed file, unpacked. It is read in pairs of bytes. A pair whose first
 * is 0 is its second one; any other is a length (4 bits) and how far back to copy from
 * (12 bits). There is no size in it: who loads it knows. (system/rom_loads.c of the
 * game, over bytes in place of the cartridge.) */
#include <stdlib.h>
#include "convert.h"

u8 *conv_unpack(const u8 *packed, u32 packed_size, u32 size) {
    u8 *out;
    u32 from;
    u32 at;
    u32 pair;
    u32 back;
    u32 i;

    out = malloc(size);
    if (out == NULL) {
        conv_stop("out of memory");
    }
    from = 0;
    at = 0;
    while (at < size) {
        if (from + 2 > packed_size) {
            conv_stop("a packed file ends too early, after %u of %u bytes", at, size);
        }
        pair = packed[from] << 8 | packed[from + 1];
        from += 2;
        if (pair < 0x100) {
            out[at++] = pair;
            continue;
        }
        back = pair & 0xFFF;
        if (back == 0 || back > at) {
            conv_stop("a packed file repeats what lies before its start");
        }
        for (i = 0; i < pair >> 12 && at < size; i++, at++) {
            out[at] = out[at - back];
        }
    }
    return out;
}
