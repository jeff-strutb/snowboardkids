/* The course's name shown at the start of a race, which then fades. */
#include "sbk.h"

#define FILE_EFFECTS 28
#define FILE_NUMBERS 29
#define SIGN_LEFT 0x5D
#define SIGN_RIGHT 0x5E

typedef struct CourseSign {
    OBJECT_HEAD(CourseSign);
    s16 wait;   /* ticks */
    s16 alpha;
} CourseSign;
OBJECT_FITS(CourseSign);

extern Gfx flat_dl[];      /* back to how pictures are drawn by default */
extern s16 course_name_images[];      /* per course, the first of the two halves of its name */
extern s16 course;        /* the course */

/*
 * @routine 8005475C CourseSignDraw
 * WHAT IT DOES: Draws the sign and the name on it, both in two halves.
 * HOW: The colours are those of the images, the alpha is the sign's.
 * Entry: the sign. Exit: nothing.
 */
void CourseSignDraw(CourseSign *o) {
    gDPPipeSync(gfx_next++);
    gDPSetCombine(gfx_next++, 0x119623, 0xFF2FFFFF);
    gDPSetRenderMode(gfx_next++, G_RM_XLU_SURF, G_RM_XLU_SURF2);
    gDPSetPrimColor(gfx_next++, 0, 0, 255, 255, 255, o->alpha);
    SpriteDraw(-0x54, -0x10, MemoryAddress(loaded_blocks[FILE_EFFECTS]), SIGN_LEFT);
    SpriteDraw(4, -0x10, MemoryAddress(loaded_blocks[FILE_EFFECTS]), SIGN_RIGHT);
    SpriteDraw(-0x4C, -0xC, MemoryAddress(loaded_blocks[FILE_NUMBERS]), course_name_images[course]);
    SpriteDraw(4, -0xC, MemoryAddress(loaded_blocks[FILE_NUMBERS]), course_name_images[course] + 1);
    gSPDisplayList(gfx_next++, flat_dl);
}

/*
 * @routine 800548F4 CourseSignUpdate
 * WHAT IT DOES: Runs the sign: two seconds in full, then it fades.
 * HOW: 0x20 less alpha in each of the console's frames; at none it is freed.
 * Entry: the sign. Exit: nothing.
 */
void CourseSignUpdate(CourseSign *o) {
    if (o->wait != 0) {
        o->wait--;
    } else {
        o->alpha -= TickStep(0x20);
        if (o->alpha <= 0) {
            ObjectFree(o);
            return;
        }
    }
    DrawQueueAdd(&front_draw_list, CourseSignDraw, o);
}

/*
 * @routine 80054968 CourseSignInit
 * WHAT IT DOES: Starts the sign.
 * HOW: 62 of the console's frames before it fades.
 * Entry: the sign. Exit: nothing.
 */
void CourseSignInit(CourseSign *o) {
    o->wait = TICKS(62);
    o->alpha = 0xFF;
    ObjectSetUpdate(o, CourseSignUpdate);
}
