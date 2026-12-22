/* save.c: the memory for saved games that the console's cartridge had (include/machine.h):
 * 512 bytes, in the file snowboardkids2.eep of the save folder. The bytes are the
 * cartridge's own, so a file that came from a cartridge can be put in its place, and this
 * one written back to one. A new one is all zeros, in which the game finds no saved game.
 *
 * Every change is written at once, to a file beside it that then takes its name, so that a
 * run stopped in the middle leaves the old file or the new one. Without a folder
 * (sbk_save_init(NULL): a scripted run) it is new and lasts as long as the run. */
#include <errno.h>
#include <stdio.h>
#include <string.h>
#include "host.h"
#include "machine.h"
#include "plat.h"

static char s_path[1100];               /* empty: it is kept in memory only */
static uint8_t s_b[MACHINE_SAVE_BYTES];
static int s_good = 1;                  /* it could be read, or is new */

void sbk_save_init(const char *dir)
{
    FILE *f;
    memset(s_b, 0, sizeof s_b);
    s_path[0] = 0;
    s_good = 1;
    if (!dir)
        return;
    snprintf(s_path, sizeof s_path, "%s/snowboardkids2.eep", dir);
    f = fopen(s_path, "rb");
    if (!f) {
        s_good = errno == ENOENT;       /* (one that is there and cannot be read is not written over) */
    } else {
        if (fread(s_b, 1, sizeof s_b, f) < sizeof s_b && ferror(f))
            s_good = 0;
        fclose(f);
    }
    if (!s_good)
        fprintf(stderr, "sbk: %s cannot be read: there are no saved games\n", s_path);
}

static int save_write(void)
{
    char tmp[1110];
    FILE *f;
    size_t n;
    if (!s_path[0])
        return 1;
    snprintf(tmp, sizeof tmp, "%s.tmp", s_path);
    if (!(f = fopen(tmp, "wb")))
        return 0;
    n = fwrite(s_b, 1, sizeof s_b, f);
    if (fclose(f) != 0 || n != sizeof s_b || !host_rename(tmp, s_path)) {
        remove(tmp);
        return 0;
    }
    return 1;
}

s32 MachineSavePresent(void) { return s_good; }

static int inside(s32 offset, s32 size)
{
    return s_good && offset >= 0 && size >= 0 && offset <= MACHINE_SAVE_BYTES && size <= MACHINE_SAVE_BYTES - offset;
}

s32 MachineSaveRead(s32 offset, s32 size, u8 *data)
{
    if (!inside(offset, size))
        return 1;
    memcpy(data, s_b + offset, (size_t)size);
    return 0;
}

s32 MachineSaveWrite(s32 offset, s32 size, const u8 *data)
{
    uint8_t was[MACHINE_SAVE_BYTES];
    if (!inside(offset, size))
        return 1;
    memcpy(was, s_b, sizeof was);
    memcpy(s_b + offset, data, (size_t)size);
    if (save_write())
        return 0;
    fprintf(stderr, "sbk: %s cannot be written\n", s_path);
    memcpy(s_b, was, sizeof was);
    return 1;
}
