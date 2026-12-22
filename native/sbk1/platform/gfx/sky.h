/* sky.h: a sky's coarse sphere as a fine one with even colours (sky.c). */
#ifndef SBK_SKY_H
#define SBK_SKY_H
#include "gbi.h"

#define SKY_ROWS 41         /* from straight down to straight up, 4.5 degrees apart */
#define SKY_COLS 80         /* all around, the same */

typedef struct {
    const Gfx *list;        /* the sky it was made from */
    Vtx v[SKY_ROWS][SKY_COLS + 1];      /* (the last column is the first again) */
} Sky;

/* the sky a list of the pack's draws, made the first time it is asked for; NULL for none */
const Sky *sbk_sky(const Gfx *list);

#endif
