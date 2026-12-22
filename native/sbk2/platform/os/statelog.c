/* statelog.c: the game's state after every tick, written down for a comparison with the
 * original's.
 * Nothing in play uses this.
 *
 *   SBK_STATELOG=FILE     where it goes, a pipe as a rule; not set: nothing is written
 *   SBK_STATELOG_OF=LIST  what of: lines of OFFSET SIZE, a variable's place from MainThread's
 *
 * A tick is the retrace, the number of pieces, and the pieces of 64 bytes that are not as
 * they were a tick before: each its number, then its bytes. The variables lie one after
 * the other, each from a new piece on. Then come the memory blocks the game has taken: how
 * many, and each one's address, size and bytes. */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "machine.h"
#include "plat.h"

void MainThread(void);
const void *BlockTaken(s32 number, u32 *size);  /* src/system/memory_blocks.c */

#define PIECE 64

typedef struct Part {
    const uint8_t *at;
    uint32_t size, first;               /* its bytes, its first piece */
} Part;
static Part *s_part;
static int s_parts;
static uint8_t *s_last;                 /* what was written last */
static uint32_t s_pieces;
static FILE *s_out;

static void put32(uint32_t v) { fwrite(&v, 4, 1, s_out); }

static void begin(const char *to)
{
    const char *of = getenv("SBK_STATELOG_OF");
    FILE *f = of ? fopen(of, "r") : NULL;
    long long offset;
    unsigned size;
    if (!f || !(s_out = fopen(to, "wb"))) {
        fprintf(stderr, "sbk: SBK_STATELOG: no %s\n", f ? to : "SBK_STATELOG_OF");
        exit(1);
    }
    setvbuf(s_out, NULL, _IOFBF, 1 << 20);
    while (fscanf(f, "%lld %u", &offset, &size) == 2) {
        s_part = (Part *)realloc(s_part, (size_t)(s_parts + 1) * sizeof(Part));
        s_part[s_parts].at = (const uint8_t *)((intptr_t)MainThread + (intptr_t)offset);
        s_part[s_parts].size = size;
        s_part[s_parts++].first = s_pieces;
        s_pieces += (size + PIECE - 1) / PIECE;
    }
    fclose(f);
    s_last = (uint8_t *)calloc(s_pieces, PIECE);
}

void MachineStateLog(void)
{
    static int on = -1;
    static uint32_t *changed;
    uint32_t n = 0, i, size;
    int k;
    if (on < 0) {
        const char *to = getenv("SBK_STATELOG");
        on = to != NULL && *to != 0;
        if (on) {
            begin(to);
            changed = (uint32_t *)malloc((s_pieces + 1) * sizeof *changed);
        }
    }
    if (!on)
        return;
    for (k = 0; k < s_parts; k++) {
        const Part *p = &s_part[k];
        for (i = 0; i < p->size; i += PIECE) {
            uint32_t len = p->size - i < PIECE ? p->size - i : PIECE, piece = p->first + i / PIECE;
            if (memcmp(s_last + (size_t)piece * PIECE, p->at + i, len)) {
                memcpy(s_last + (size_t)piece * PIECE, p->at + i, len);
                changed[n++] = piece;
            }
        }
    }
    put32(sbk_frame());
    put32(n);
    for (i = 0; i < n; i++) {
        put32(changed[i]);
        fwrite(s_last + (size_t)changed[i] * PIECE, PIECE, 1, s_out);
    }
    for (n = 0; BlockTaken((s32)n, &size) != NULL; n++)
        ;
    put32(n);
    for (i = 0; i < n; i++) {
        const void *at = BlockTaken((s32)i, &size);
        uint64_t where = (uint64_t)(uintptr_t)at;
        fwrite(&where, 8, 1, s_out);
        put32(size);
        fwrite(at, 1, size, s_out);
    }
    fflush(s_out);
}
