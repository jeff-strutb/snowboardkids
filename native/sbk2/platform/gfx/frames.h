/* frames.h: a tick's display list, kept so that it can be drawn more than once (frames.c). */
#ifndef SBK2_FRAMES_H
#define SBK2_FRAMES_H
#include <stddef.h>
#include <stdint.h>
#include "gbi.h"

/* What a list draws for one owner's part (GX_OF): the commands from its mark to the next. */
typedef struct FramePart {
    uint64_t key;               /* the same in every tick that has it */
    uint64_t first_key;         /* a matrix's: the key of the first use of it */
    const void *owner;          /* NULL: nobody's, it is not blended */
    uint32_t first, n;          /* its commands */
} FramePart;

typedef struct Frame {
    uint32_t serial;            /* counts the lists handed over, from 1; 0: nothing is in this place */
    uint32_t beat;              /* the retrace its tick began at */
    uint64_t made;              /* and the clock then (sbk_count) */
    float seen[4];              /* the window as the tick had it: left, top, right, bottom in dots */
    Gfx *list;                  /* its commands; what they point at that a later tick writes over
                                   is in room */
    uint32_t n, list_n;
    uint8_t *room;
    size_t room_n;
    FramePart *part;
    uint32_t parts, parts_n;
    uint32_t *mate;             /* each command's counterpart in the list before (index + 1), when it has
                                   one that it can be blended with; 0: none */
    int users;                  /* pictures being drawn from it (gfx.c) */
} Frame;

/* a piece of memory whose owners are not what they were in the tick before (DrawCut) */
typedef struct FrameCut {
    const uint8_t *start;
    size_t size;
} FrameCut;

/* keeps a list in f. before: the list handed over before it, or NULL when nothing is to be
 * blended with it; cuts: the owners that are not to be */
void frame_keep(Frame *f, const Gfx *list, const Frame *before, const FrameCut *cuts, uint32_t cut_count);

#endif
