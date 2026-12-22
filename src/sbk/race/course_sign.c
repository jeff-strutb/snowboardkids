/* The course's name shown at the start of a race, which then fades. */
#include "sbk.h"

#define FILE_EFFECTS 28
#define FILE_NUMBERS 29
#define SIGN_LEFT 0x5D
#define SIGN_RIGHT 0x5E

typedef struct CourseSign {
    OBJECT_HEAD(CourseSign);
    s16 wait;
    s16 alpha;
} CourseSign;

extern Gfx *gfx_next;       /* where the frame's next drawing command goes */
extern Gfx flat_dl[];      /* back to how pictures are drawn by default */
extern s16 loaded_blocks[];      /* the loaded files' handles */
extern s16 course_name_images[];      /* per course, the first of the two halves of its name */
extern s16 course;        /* the course */
extern void *front_draw_list;

void *MemoryAddress(s32 handle);
void SpriteDraw(s16 x, s16 y, void *file, u16 index);
void DrawQueueAdd(void **layer, void (*draw)(), void *o);
void ObjectFree(void *o);
void ObjectSetUpdate(void *o, void (*update)());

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
 * WHAT IT DOES: Runs the sign: a second or so in full, then it fades.
 * HOW: 0x20 less alpha each frame; at none it is freed.
 * Entry: the sign. Exit: nothing.
 */
void CourseSignUpdate(CourseSign *o) {
    if (o->wait != 0) {
        o->wait--;
    } else {
        o->alpha -= 0x20;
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
 * HOW: 62 frames before it fades.
 * Entry: the sign. Exit: nothing.
 */
void CourseSignInit(CourseSign *o) {
    o->wait = 0x3E;
    o->alpha = 0xFF;
    ObjectSetUpdate(o, CourseSignUpdate);
}
