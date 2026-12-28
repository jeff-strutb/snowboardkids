/* romdata.c: the cartridge's data, for the conversion alone (packrt.h). --convert reads
 * it from the file SBK_ROMDATA names, else romdata.bin beside the game, as
 * tools/assets.py wrote it: ROM 0x85420 to its end, in the cartridge's byte order. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "host.h"
#include "packrt.h"
#include "sbk_core.h"
#include "sbk_syms.h"

#define ROM_FIRST 0x85420u              /* where the program's initialised data starts */
#define ROM_END   0x1000000u

const uint8_t *sbk_romdata, *sbk_romdata_end;

int sbk_romdata_load(void)
{
    char path[1100];
    const char *e = getenv("SBK_ROMDATA");
    uint8_t *p;
    size_t n;
    FILE *f;
    if (e)
        snprintf(path, sizeof path, "%s", e);
    else
        snprintf(path, sizeof path, "%s/romdata.bin", host_resource_dir());
    f = fopen(path, "rb");
    if (!f) {
        fprintf(stderr, "snowboardkids2: no cartridge data at %s\n", path);
        return 0;
    }
    p = (uint8_t *)malloc(ROM_END - ROM_FIRST + 1);
    n = p ? fread(p, 1, ROM_END - ROM_FIRST + 1, f) : 0;
    fclose(f);
    if (!sbk_romdata_use(p, n)) {
        fprintf(stderr, "snowboardkids2: %s is not the cartridge's data (tools/assets.py makes it)\n", path);
        free(p);
        return 0;
    }
    return 1;
}

int sbk_romdata_use(const uint8_t *p, size_t n)
{
    if (!p || n != ROM_END - ROM_FIRST)
        return 0;
    sbk_romdata = p;
    sbk_romdata_end = p + n;
    return 1;
}

const uint8_t *sbk_rom_bytes(uint32_t rom, uint32_t n)
{
    if (!sbk_romdata || rom < ROM_FIRST || rom > ROM_END || n > ROM_END - rom) {
        fprintf(stderr, "snowboardkids2: convert: ROM %X, %u bytes: not in the cartridge's data\n", rom, n);
        sbk_convert_stop();
    }
    return sbk_romdata + (rom - ROM_FIRST);
}

void sbk_rom_read(uint32_t rom, void *dst, uint32_t n)
{
    memcpy(dst, sbk_rom_bytes(rom, n), n);
}

/* ---- the program's addresses ------------------------------------------------------- */
static uint32_t s_from;                 /* the part that addresses without one are seen from */

void sbk_address_from(uint32_t part) { s_from = part; }

static int holds(uint32_t part, uint32_t real)
{
    const SbkPart *p = &sbk_parts[part];
    return real >= p->va && real < (p->bss > p->end ? p->bss : p->end);
}

uint32_t sbk_address(uint32_t addr)
{
    uint32_t i, found = 0, first = 0;
    int all;
    if (addr < 0x80000000u || SBK_PART_OF(addr) >= (uint32_t)sbk_nparts)
        return 0;
    if (SBK_PART_OF(addr))
        return holds(SBK_PART_OF(addr), SBK_REAL(addr)) ? addr : 0;
    /* one of the parts that are there when this one is; else the only one that has it */
    for (all = 0; all < 2 && !found; all++)
        for (i = 0; i < (uint32_t)sbk_nparts; i++)
            if ((all || sbk_parts[s_from].sees >> i & 1) && holds(i, addr) && !found++)
                first = i;
    return found == 1 ? SBK_ADDR(first, addr) : 0;
}

const uint8_t *sbk_data_bytes(uint32_t addr, uint32_t n)
{
    uint32_t a = sbk_address(addr), real = SBK_REAL(a);
    const SbkPart *p = a ? &sbk_parts[SBK_PART_OF(a)] : NULL;
    if (!p || real < p->text || real >= p->end || n > p->end - real) {
        fprintf(stderr, "snowboardkids2: convert: %08X, %u bytes: not in the program's initialised data\n", addr, n);
        sbk_convert_stop();
    }
    return sbk_rom_bytes(real - p->va + p->rom, n);
}

uint32_t sbk_data_word(uint32_t addr)
{
    return sbk_rd32(sbk_data_bytes(addr, 4));
}
