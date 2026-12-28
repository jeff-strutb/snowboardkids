/* romdata.c: the cartridge's data, for the conversion alone (packrt.h). --convert reads
 * it from the file SBK_ROMDATA names, else romdata.bin beside the game, as
 * tools/assets.py wrote it: ROM 0xB19D0 to its end, in the cartridge's byte order. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "host.h"
#include "packrt.h"
#include "sbk_core.h"

#define ROM_FIRST 0xB19D0u              /* where the program's initialised data starts */
#define ROM_END   0x800000u
#define DATA_ADDR 0x800B0DD0u           /* and where it lies in the console's memory */
#define DATA_END  0x800E29C0u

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
        fprintf(stderr, "snowboardkids: no cartridge data at %s\n", path);
        return 0;
    }
    p = (uint8_t *)malloc(ROM_END - ROM_FIRST + 1);
    n = p ? fread(p, 1, ROM_END - ROM_FIRST + 1, f) : 0;
    fclose(f);
    if (!sbk_romdata_use(p, n)) {
        fprintf(stderr, "snowboardkids: %s is not the cartridge's data (tools/assets.py makes it)\n", path);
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
        fprintf(stderr, "snowboardkids: convert: ROM %X, %u bytes: not in the cartridge's data\n", rom, n);
        sbk_convert_stop();
    }
    return sbk_romdata + (rom - ROM_FIRST);
}

void sbk_rom_read(uint32_t rom, void *dst, uint32_t n)
{
    memcpy(dst, sbk_rom_bytes(rom, n), n);
}

const uint8_t *sbk_data_bytes(uint32_t addr, uint32_t n)
{
    if (addr < DATA_ADDR || addr > DATA_END || n > DATA_END - addr) {
        fprintf(stderr, "snowboardkids: convert: %08X, %u bytes: not in the program's initialised data\n", addr, n);
        sbk_convert_stop();
    }
    return sbk_rom_bytes(addr - DATA_ADDR + ROM_FIRST, n);
}

uint32_t sbk_data_word(uint32_t addr)
{
    return sbk_rd32(sbk_data_bytes(addr, 4));
}
