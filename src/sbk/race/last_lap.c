/* The sign that slides through a rider's view when the last lap begins. */
#include "sbk.h"

#define FILE_ICONS 31
#define SIGN_LAST_LAP 0x76
#define SPEED_MAX 0x38
#define FAR_LEFT (-0x1A4)     /* from there it stands in the middle at speed 0 */

typedef struct LapSign {
    OBJECT_HEAD(LapSign); /* arg: the rider */
    s32 x;                    /* from the middle, in half dots */
    s32 pad1C[2];
    s32 speed;
    u16 wait;
} LapSign;

/* a view of the split screen; only its start is used here */
typedef struct {
    s8 active;
    u8 pad01[0xAF];
} Display;

extern Display views[4];
extern s16 loaded_blocks[];      /* the loaded files' handles */
extern u8 view_number;         /* the view being drawn */
extern void *view_front_draw_list;

void *MemoryAddress(s32 handle);
void SpriteDraw(s16 x, s16 y, void *file, u16 index);
void DrawQueueAdd(void **layer, void (*draw)(), void *o);
void ObjectFree(void *o);
void ObjectSetUpdate(void *o, void (*update)());

/*
 * @routine 8005499C LastLapSignDraw
 * WHAT IT DOES: Draws the sign, in its own rider's view only.
 * HOW: x is in half dots.
 * Entry: the sign. Exit: nothing.
 */
void LastLapSignDraw(LapSign *o) {
    if (view_number == o->arg) {
        SpriteDraw((o->x >> 1) - 0x38, -8, MemoryAddress(loaded_blocks[FILE_ICONS]), SIGN_LAST_LAP);
    }
}

/*
 * @routine 80054A04 LastLapSignLeave
 * WHAT IT DOES: Slides the sign out to the right, faster and faster, and frees it.
 * HOW: Gone at the speed it came in with.
 * Entry: the sign. Exit: nothing.
 */
void LastLapSignLeave(LapSign *o) {
    o->x += o->speed;
    o->speed += 4;
    if (o->speed == SPEED_MAX) {
        ObjectFree(o);
        return;
    }
    DrawQueueAdd(&view_front_draw_list, LastLapSignDraw, o);
}

/*
 * @routine 80054A64 LastLapSignStay
 * WHAT IT DOES: Holds the sign in the middle for half a second or so.
 * HOW: Counts down, then LastLapSignLeave runs it.
 * Entry: the sign. Exit: nothing.
 */
void LastLapSignStay(LapSign *o) {
    o->wait--;
    if (o->wait == 0) {
        ObjectSetUpdate(o, LastLapSignLeave);
    }
    DrawQueueAdd(&view_front_draw_list, LastLapSignDraw, o);
}

/*
 * @routine 80054AC0 LastLapSignEnter
 * WHAT IT DOES: Slides the sign in from the left, slower and slower.
 * HOW: 4 less speed each frame; at 0 it has come to the middle.
 * Entry: the sign. Exit: nothing.
 */
void LastLapSignEnter(LapSign *o) {
    o->x += o->speed;
    o->speed -= 4;
    if (o->speed == 0) {
        o->wait = 0x1E;
        ObjectSetUpdate(o, LastLapSignStay);
    }
    DrawQueueAdd(&view_front_draw_list, LastLapSignDraw, o);
}

/*
 * @routine 80054B2C LastLapSignInit
 * WHAT IT DOES: Starts the sign, if the rider's display is shown.
 * HOW: Frees itself if not.
 * Entry: the sign. Exit: nothing.
 */
void LastLapSignInit(LapSign *o) {
    if (views[o->arg].active != 0) {
        o->speed = SPEED_MAX;
        o->x = FAR_LEFT;
        ObjectSetUpdate(o, LastLapSignEnter);
    } else {
        ObjectFree(o);
    }
}
