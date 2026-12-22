/* figure.h: a rider's figure outside a race (rider/figure.c): fourteen parts hung on
 * one another. The ending places its marks and the thing passed around by it. */
#ifndef FIGURE_H
#define FIGURE_H
#include "sbk.h"

#define FIGURE_PARTS 14

typedef struct Part {
    s8 parent;              /* the part it hangs on, -1 for none */
    s8 pad01;
    s16 rx, ry, rz;
    s32 x, y, z;
} Part;

typedef struct Figure {
    u16 index;
    u16 rider;
    s16 board;              /* which board, when it is drawn with one */
    s16 design;             /* which design is on the board */
    u16 view;               /* the view it is drawn in */
    u16 pad0A;
    const s16 *motion;      /* the motion's first frame */
    const s16 *frame;       /* its next frame */
    s16 left;               /* the console's frames left of it */
    s16 frames;             /* frames in it */
    s32 halves;             /* at 60 ticks: how often it was moved in a frame's first tick */
    Part part[FIGURE_PARTS];
    s32 x, y, z;            /* where the figure stands */
    s16 rx, ry, rz;         /* how it is turned */
    s16 pad146;
    Xform place[FIGURE_PARTS]; /* the parts turned and placed for drawing */
} Figure;

#endif
