/* The small marks of the ending: little animated pictures that pop up beside
 * the riders. Each is an object of its own, made at a place or beside a rider,
 * that steps through its pictures and gives itself back. All are drawn from
 * the ending's set of small pictures. */
#include "menu.h"
#include "figure.h"
#include "ending.h"

#define MARK_PICTURES 33 /* the place of the set in loaded_blocks */
#define ONE 0x20 /* a picture at its own size */

/* A mark stands by this part of the rider's figure. */
#define BY_PART 7

/* The places in a rider's figure are 0x24000 to a point of the screen. */
#define SCREEN(n) ((n) / 0x24000)

#define MODULATE_PRIM_0 0x119623 /* picture times primitive colour, alpha too */
#define MODULATE_PRIM_1 0xFF2FFFFF

/* A mark that stays beside a rider. */
typedef struct RiderMark {
    OBJECT_HEAD(RiderMark);
    s16 rider_x; /* where the rider is on the screen */
    s16 rider_y;
    s16 x; /* from there */
    s16 y;
    u16 frame;
    u16 timer; /* the console's frames */
    u8 flip;
    u8 rider;
} RiderMark;
OBJECT_FITS(RiderMark);

/* A mark with a place of its own. arg is told to some by their maker. */
typedef struct Mark {
    OBJECT_HEAD(Mark);
    s16 x;
    s16 y;
    u16 frame;
    u16 timer; /* the console's frames */
} Mark;
OBJECT_FITS(Mark);

/* One picture that jumps between three places. */
typedef struct JumpMark {
    OBJECT_HEAD(JumpMark);
    s16 x[3];
    s16 y[3];
    u16 place;
    u16 timer; /* the console's frames */
} JumpMark;
OBJECT_FITS(JumpMark);

/* A small picture with a wide one above it that comes and goes. */
typedef struct PairMark {
    OBJECT_HEAD(PairMark);
    s16 x;
    s16 y;
    s16 wide_x;
    s16 wide_y;
    u16 frame;
    u16 timer; /* the console's frames */
    u16 rounds;
    u8 phase;
} PairMark;
OBJECT_FITS(PairMark);

extern u16 end_swing_mark_frames[4];
extern u16 end_drift_mark_frames[4];
extern Gfx flat_dl[];
extern u16 ending_step;    /* the scene's step */
extern u8 end_trail_off[5];  /* set to take away the marks that follow a rider */

/*
 * @routine 8003BEF0 EndBurstDraw
 * WHAT IT DOES: Draws a burst beside a rider.
 * HOW: Pictures 0x32 to 0x34 of the set, by its frame.
 * Entry: the mark. Exit: nothing.
 */
void EndBurstDraw(RiderMark *o) {
    SheetSpriteDraw(o->rider_x + o->x, o->rider_y + o->y, MemoryAddress(loaded_blocks[MARK_PICTURES]), o->frame + 0x32, ONE, ONE, o->flip, 0);
}

/*
 * @routine 8003BF7C EndBurstRun
 * WHAT IT DOES: Runs a burst beside a rider.
 * HOW: Follows the rider. Three pictures of three frames each, then it is
 *   given back.
 * Entry: the mark. Exit: nothing.
 */
void EndBurstRun(RiderMark *o) {
    Figure *model;

    model = FigureFind(o->rider);
    o->rider_x = SCREEN(model->place[BY_PART].x);
    o->rider_y = -SCREEN(model->place[BY_PART].y);
    o->timer += TICK_LAST;
    if (o->timer == 3) {
        o->timer = 0;
        o->frame++;
    }
    if (o->frame == 3) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, EndBurstDraw, o);
    }
}

/*
 * @routine 8003C078 EndBurstInit
 * WHAT IT DOES: Starts a burst beside a rider.
 * HOW: No picture shown yet.
 * Entry: the mark. Exit: nothing.
 */
void EndBurstInit(RiderMark *o) {
    o->timer = 0;
    o->frame = 0;
    ObjectSetUpdate(o, EndBurstRun);
}

/*
 * @routine 8003C0A4 EndBurstMake
 * WHAT IT DOES: Makes a burst beside a rider.
 * HOW: Does not look whether there was an object to be had.
 * Entry: its place from the rider, the rider, and whether the picture is
 *   flipped. Exit: nothing; menu_object_a is the object.
 */
void EndBurstMake(s16 x, s16 y, u8 rider, u8 flip) {
    RiderMark *o;

    menu_object_a = ObjectMake(EndBurstInit, 0, 99);
    o = (RiderMark *)menu_object_a;
    o->x = x;
    o->y = y;
    o->rider = rider;
    o->flip = flip;
}

/*
 * @routine 8003C118 EndJumpMarkDraw
 * WHAT IT DOES: Draws the picture that jumps between three places.
 * HOW: Picture 0xF of the set, at the place it has got to.
 * Entry: the mark. Exit: nothing.
 */
void EndJumpMarkDraw(JumpMark *o) {
    SheetSpriteDraw(o->x[o->place], o->y[o->place], MemoryAddress(loaded_blocks[MARK_PICTURES]), 0xF, ONE, ONE, 0, 0);
}

/*
 * @routine 8003C180 EndJumpMarkRun
 * WHAT IT DOES: Runs the picture that jumps between three places.
 * HOW: Goes on to the next place every 30 frames, stays at the last, and is
 *   given back after 105.
 * Entry: the mark. Exit: nothing.
 */
void EndJumpMarkRun(JumpMark *o) {
    o->timer += TICK_LAST;
    if (o->timer % 30 == 0 && TICK_LAST) {
        if (o->place < 2) {
            o->place++;
        }
    }
    if (o->timer == 105 && TICK_LAST) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, EndJumpMarkDraw, o);
    }
}

/*
 * @routine 8003C208 EndJumpMarkInit
 * WHAT IT DOES: Starts the picture that jumps between three places.
 * HOW: The places lie close together at the top left.
 * Entry: the mark. Exit: nothing.
 */
void EndJumpMarkInit(JumpMark *o) {
    o->x[2] = -0x38;
    o->y[2] = -0x5A;
    o->x[0] = -0x30;
    o->y[0] = -0x5D;
    o->x[1] = -0x28;
    o->y[1] = -0x56;
    o->timer = 0;
    o->place = 0;
    ObjectSetUpdate(o, EndJumpMarkRun);
}

/*
 * @routine 8003C264 EndSlowMarkDraw
 * WHAT IT DOES: Draws the slow mark beside a rider.
 * HOW: Pictures 0x10 to 0x13 of the set, by its frame.
 * Entry: the mark. Exit: nothing.
 */
void EndSlowMarkDraw(RiderMark *o) {
    SheetSpriteDraw(o->rider_x + o->x, o->rider_y + o->y, MemoryAddress(loaded_blocks[MARK_PICTURES]), o->frame + 0x10, ONE, ONE, 0, 0);
}

/*
 * @routine 8003C2EC EndSlowMarkRun
 * WHAT IT DOES: Runs the slow mark beside a rider.
 * HOW: Follows the rider. Four pictures of eight frames each, over and over
 *   until step 0x2F of the scene.
 * Entry: the mark. Exit: nothing.
 */
void EndSlowMarkRun(RiderMark *o) {
    Figure *model;

    model = FigureFind(o->rider);
    o->rider_x = SCREEN(model->place[BY_PART].x);
    o->rider_y = -SCREEN(model->place[BY_PART].y);
    o->timer += TICK_LAST;
    if (o->timer == 8) {
        o->timer = 0;
        o->frame++;
        o->frame &= 3;
    }
    if (ending_step == 0x2F && TICK_LAST) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, EndSlowMarkDraw, o);
    }
}

/*
 * @routine 8003C3F4 EndSlowMarkInit
 * WHAT IT DOES: Starts the slow mark beside a rider.
 * HOW: No picture shown yet.
 * Entry: the mark. Exit: nothing.
 */
void EndSlowMarkInit(RiderMark *o) {
    o->timer = 0;
    o->frame = 0;
    ObjectSetUpdate(o, EndSlowMarkRun);
}

/*
 * @routine 8003C420 EndSlowMarkMake
 * WHAT IT DOES: Makes the slow mark beside a rider.
 * HOW: Does not look whether there was an object to be had.
 * Entry: its place from the rider, and the rider. Exit: nothing; menu_object_a
 *   is the object.
 */
void EndSlowMarkMake(s16 x, s16 y, u8 rider) {
    RiderMark *o;

    menu_object_a = ObjectMake(EndSlowMarkInit, 0, 99);
    o = (RiderMark *)menu_object_a;
    o->x = x;
    o->y = y;
    o->rider = rider;
}

/*
 * @routine 8003C484 EndPairDraw
 * WHAT IT DOES: Draws the pair: a small picture and one drawn half as wide
 *   again, in two layers.
 * HOW: The first layer goes through a translucent mode of its own and is
 *   there from frame 1 on; the second, drawn plain, up to frame 11.
 *   Picture 0x31, the small one, is always there.
 * Entry: the mark. Exit: nothing.
 */
void EndPairDraw(PairMark *o) {
    gDPPipeSync(gfx_next++);
    gDPSetCombine(gfx_next++, MODULATE_PRIM_0, MODULATE_PRIM_1);
    gDPSetRenderMode(gfx_next++, G_RM_XLU_SURF, G_RM_XLU_SURF2);
    gDPSetPrimColor(gfx_next++, 0, 0, 0xFF, 0xFF, 0xFF, 0xA0);
    if (o->frame != 0) {
        SheetSpriteDraw(o->wide_x, o->wide_y, MemoryAddress(loaded_blocks[MARK_PICTURES]), o->frame + 0x24, 3 * ONE / 2, ONE, 0, 0);
    }
    gSPDisplayList(gfx_next++, flat_dl);
    if (o->frame < 12) {
        SheetSpriteDraw(o->wide_x, o->wide_y, MemoryAddress(loaded_blocks[MARK_PICTURES]), o->frame + 0x25, 3 * ONE / 2, ONE, 0, 0);
    }
    SheetSpriteDraw(o->x, o->y, MemoryAddress(loaded_blocks[MARK_PICTURES]), 0x31, ONE, ONE, 0, 0);
}

/*
 * @routine 8003C634 EndPairRun
 * WHAT IT DOES: Runs the pair.
 * HOW: A frame every third. The wide picture opens up to frame 4, goes
 *   three times through frames 4 to 7, and then on to frame 13, where the
 *   pair is given back.
 * Entry: the mark. Exit: nothing.
 */
void EndPairRun(PairMark *o) {
    o->timer += TICK_LAST;
    if (o->timer == 3) {
        o->timer = 0;
        o->frame++;
        switch (o->phase) {
        case 0:
            if (o->frame == 4) {
                o->phase++;
            }
            break;
        case 1:
            if (o->frame == 8) {
                o->rounds++;
                if (o->rounds == 3) {
                    o->phase++;
                } else {
                    o->frame = 4;
                }
            }
            break;
        case 2:
            break;
        }
    }
    if (o->frame == 13) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, EndPairDraw, o);
    }
}

/*
 * @routine 8003C728 EndPairInit
 * WHAT IT DOES: Starts the pair.
 * HOW: At the top left.
 * Entry: the mark. Exit: nothing.
 */
void EndPairInit(PairMark *o) {
    o->x = -0x3D;
    o->y = -0x63;
    o->wide_x = -0x4E;
    o->wide_y = -0x6C;
    o->timer = 0;
    o->rounds = 0;
    o->frame = 0;
    o->phase = 0;
    ObjectSetUpdate(o, EndPairRun);
}

/*
 * @routine 8003C77C EndFloatMarkDraw
 * WHAT IT DOES: Draws the mark that floats up.
 * HOW: Pictures 9 to 14 of the set, by its frame.
 * Entry: the mark. Exit: nothing.
 */
void EndFloatMarkDraw(Mark *o) {
    SheetSpriteDraw(o->x, o->y, MemoryAddress(loaded_blocks[MARK_PICTURES]), o->frame + 9, ONE, ONE, 0, 0);
}

/*
 * @routine 8003C7E4 EndFloatMarkRun
 * WHAT IT DOES: Runs the mark that floats up.
 * HOW: A point right and a point up every frame; six pictures of three
 *   frames each, then it is given back.
 * Entry: the mark. Exit: nothing.
 */
void EndFloatMarkRun(Mark *o) {
    o->x += TICK_LAST;
    o->y -= TICK_LAST;
    o->timer += TICK_LAST;
    if (o->timer == 3) {
        o->timer = 0;
        o->frame++;
    }
    if (o->frame == 6) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, EndFloatMarkDraw, o);
    }
}

/*
 * @routine 8003C870 EndFloatMarkInit
 * WHAT IT DOES: Starts the mark that floats up.
 * HOW: At a set place right of the middle.
 * Entry: the mark. Exit: nothing.
 */
void EndFloatMarkInit(Mark *o) {
    o->x = 0x3B;
    o->y = -0x38;
    o->timer = 0;
    o->frame = 0;
    ObjectSetUpdate(o, EndFloatMarkRun);
}

/*
 * @routine 8003C8AC EndSwingMarkDraw
 * WHAT IT DOES: Draws the swinging mark over the second rider.
 * HOW: Three pictures from 6 on, to and fro by a table of four frames.
 * Entry: the mark. Exit: nothing.
 */
void EndSwingMarkDraw(Mark *o) {
    SheetSpriteDraw(o->x - 0xE, o->y - 0x50, MemoryAddress(loaded_blocks[MARK_PICTURES]), end_swing_mark_frames[o->frame] + 6, ONE, ONE, 0, 0);
}

/*
 * @routine 8003C93C EndSwingMarkRun
 * WHAT IT DOES: Runs the swinging mark over the second rider.
 * HOW: Follows the rider in model slot 1, a frame every third, until step
 *   0x12 of the scene.
 * Entry: the mark. Exit: nothing.
 */
void EndSwingMarkRun(Mark *o) {
    Figure *model;

    model = FigureFind(1);
    o->x = SCREEN(model->place[BY_PART].x);
    o->y = -SCREEN(model->place[BY_PART].y);
    o->timer += TICK_LAST;
    if (o->timer == 3) {
        o->timer = 0;
        o->frame++;
        o->frame &= 3;
    }
    if (ending_step == 0x12 && TICK_LAST) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, EndSwingMarkDraw, o);
    }
}

/*
 * @routine 8003CA44 EndSwingMarkInit
 * WHAT IT DOES: Starts the swinging mark over the second rider.
 * HOW: No picture shown yet.
 * Entry: the mark. Exit: nothing.
 */
void EndSwingMarkInit(Mark *o) {
    o->timer = 0;
    o->frame = 0;
    ObjectSetUpdate(o, EndSwingMarkRun);
}

/*
 * @routine 8003CA70 EndFlashDraw
 * WHAT IT DOES: Draws the flash.
 * HOW: Pictures 0x14 to 0x18 of the set, by its frame.
 * Entry: the mark. Exit: nothing.
 */
void EndFlashDraw(Mark *o) {
    SheetSpriteDraw(o->x, o->y, MemoryAddress(loaded_blocks[MARK_PICTURES]), o->frame + 0x14, ONE, ONE, 0, 0);
}

/*
 * @routine 8003CAD8 EndFlashRun
 * WHAT IT DOES: Runs the flash.
 * HOW: Five pictures of two frames each, then it is given back.
 * Entry: the mark. Exit: nothing.
 */
void EndFlashRun(Mark *o) {
    o->timer += TICK_LAST;
    if (o->timer == 2) {
        o->timer = 0;
        o->frame++;
    }
    if (o->frame == 5) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, EndFlashDraw, o);
    }
}

/*
 * @routine 8003CB4C EndFlashInit
 * WHAT IT DOES: Starts the flash.
 * HOW: No picture shown yet.
 * Entry: the mark. Exit: nothing.
 */
void EndFlashInit(Mark *o) {
    o->timer = 0;
    o->frame = 0;
    ObjectSetUpdate(o, EndFlashRun);
}

/*
 * @routine 8003CB78 EndFlashMake
 * WHAT IT DOES: Makes the flash.
 * HOW: Does not look whether there was an object to be had.
 * Entry: its place on the screen. Exit: nothing; menu_object_a is the object.
 */
void EndFlashMake(s16 x, s16 y) {
    Mark *o;

    menu_object_a = ObjectMake(EndFlashInit, 0, 100);
    o = (Mark *)menu_object_a;
    o->x = x;
    o->y = y;
}

/*
 * @routine 8003CBCC EndTrailDraw
 * WHAT IT DOES: Draws the trail beside a rider.
 * HOW: Pictures 0x20 to 0x24 of the set, by its frame.
 * Entry: the mark. Exit: nothing.
 */
void EndTrailDraw(RiderMark *o) {
    SheetSpriteDraw(o->rider_x + o->x, o->rider_y + o->y, MemoryAddress(loaded_blocks[MARK_PICTURES]), o->frame + 0x20, ONE, ONE, o->flip, 0);
}

/*
 * @routine 8003CC58 EndTrailRun
 * WHAT IT DOES: Runs the trail beside a rider.
 * HOW: Follows the rider. Five pictures of four frames each, over and over
 *   until the flag of that rider is set.
 * Entry: the mark. Exit: nothing.
 */
void EndTrailRun(RiderMark *o) {
    Figure *model;

    model = FigureFind(o->rider);
    o->rider_x = SCREEN(model->place[BY_PART].x);
    o->rider_y = -SCREEN(model->place[BY_PART].y);
    o->timer += TICK_LAST;
    if (o->timer == 4) {
        o->timer = 0;
        o->frame++;
        if (o->frame == 5) {
            o->frame = 0;
        }
    }
    if (end_trail_off[o->rider] == 0 || !TICK_LAST) {
        DrawQueueAdd(&front_draw_list, EndTrailDraw, o);
    } else {
        ObjectFree(o);
    }
}

/*
 * @routine 8003CD70 EndTrailInit
 * WHAT IT DOES: Starts the trail beside a rider.
 * HOW: No picture shown yet.
 * Entry: the mark. Exit: nothing.
 */
void EndTrailInit(RiderMark *o) {
    o->timer = 0;
    o->frame = 0;
    ObjectSetUpdate(o, EndTrailRun);
}

/*
 * @routine 8003CD9C EndTrailMake
 * WHAT IT DOES: Makes the trail beside a rider.
 * HOW: Does not look whether there was an object to be had.
 * Entry: its place from the rider, the rider, and whether the picture is
 *   flipped. Exit: nothing; menu_object_a is the object.
 */
void EndTrailMake(s16 x, s16 y, u8 rider, u8 flip) {
    RiderMark *o;

    menu_object_a = ObjectMake(EndTrailInit, 0, 100);
    o = (RiderMark *)menu_object_a;
    o->x = x;
    o->y = y;
    o->rider = rider;
    o->flip = flip;
}

/*
 * @routine 8003CE10 EndStillTrailDraw
 * WHAT IT DOES: Draws the trail at a set place.
 * HOW: Pictures 0x20 to 0x24 of the set, by its frame.
 * Entry: the mark. Exit: nothing.
 */
void EndStillTrailDraw(Mark *o) {
    SheetSpriteDraw(o->x, o->y, MemoryAddress(loaded_blocks[MARK_PICTURES]), o->frame + 0x20, ONE, ONE, 0, 0);
}

/*
 * @routine 8003CE78 EndStillTrailRun
 * WHAT IT DOES: Runs the trail at a set place.
 * HOW: Five pictures of four frames each, over and over until step 7 of the
 *   scene.
 * Entry: the mark. Exit: nothing.
 */
void EndStillTrailRun(Mark *o) {
    o->timer += TICK_LAST;
    if (o->timer == 4) {
        o->timer = 0;
        o->frame++;
        if (o->frame == 5) {
            o->frame = 0;
        }
    }
    if (ending_step != 7 || !TICK_LAST) {
        DrawQueueAdd(&front_draw_list, EndStillTrailDraw, o);
    } else {
        ObjectFree(o);
    }
}

/*
 * @routine 8003CF00 EndStillTrailInit
 * WHAT IT DOES: Starts the trail at a set place. Nothing is known to reach
 *   it.
 * HOW: Above the middle of the screen.
 * Entry: the mark. Exit: nothing.
 */
void EndStillTrailInit(Mark *o) {
    o->x = -0x14;
    o->y = -0x59;
    o->timer = 0;
    o->frame = 0;
    ObjectSetUpdate(o, EndStillTrailRun);
}

/*
 * @routine 8003CF3C EndOpenMarkDraw
 * WHAT IT DOES: Draws the mark that opens and stays.
 * HOW: Pictures 0 to 5 of the set, by its frame.
 * Entry: the mark. Exit: nothing.
 */
void EndOpenMarkDraw(Mark *o) {
    SheetSpriteDraw(o->x, o->y, MemoryAddress(loaded_blocks[MARK_PICTURES]), o->frame, ONE, ONE, 0, 0);
}

/*
 * @routine 8003CF98 EndOpenMarkRun
 * WHAT IT DOES: Runs the mark that opens and stays.
 * HOW: A picture a frame up to the sixth, which stays 15 frames. When it is
 *   given back it sets the scene to step 3, whatever step that was at.
 * Entry: the mark. Exit: the scene step 3 at its end.
 */
void EndOpenMarkRun(Mark *o) {
    if (!TICK_LAST) {
        DrawQueueAdd(&front_draw_list, EndOpenMarkDraw, o);
        return;
    }
    if (o->frame < 5) {
        o->timer++;
        if (o->timer == 1) {
            o->timer = 0;
            o->frame++;
        }
    } else {
        o->timer++;
    }
    if (o->timer < 15) {
        DrawQueueAdd(&front_draw_list, EndOpenMarkDraw, o);
    } else {
        ObjectFree(o);
        ending_step = 3;
    }
}

/*
 * @routine 8003D03C EndOpenMarkInit
 * WHAT IT DOES: Starts the mark that opens and stays.
 * HOW: No picture shown yet.
 * Entry: the mark. Exit: nothing.
 */
void EndOpenMarkInit(Mark *o) {
    o->frame = 0;
    o->timer = 0;
    ObjectSetUpdate(o, EndOpenMarkRun);
}

/*
 * @routine 8003D068 EndOpenMarkMake
 * WHAT IT DOES: Makes the mark that opens and stays.
 * HOW: Does not look whether there was an object to be had.
 * Entry: its place on the screen. Exit: nothing; menu_object_a is the object.
 */
void EndOpenMarkMake(s16 x, s16 y) {
    Mark *o;

    menu_object_a = ObjectMake(EndOpenMarkInit, 0, 100);
    o = (Mark *)menu_object_a;
    o->x = x;
    o->y = y;
}

/*
 * @routine 8003D0BC EndLongMarkDraw
 * WHAT IT DOES: Draws the mark that opens and stays long.
 * HOW: Pictures 0x1C to 0x1F of the set, by its frame.
 * Entry: the mark. Exit: nothing.
 */
void EndLongMarkDraw(Mark *o) {
    SheetSpriteDraw(o->x, o->y, MemoryAddress(loaded_blocks[MARK_PICTURES]), o->frame + 0x1C, ONE, ONE, 0, 0);
}

/*
 * @routine 8003D124 EndLongMarkRun
 * WHAT IT DOES: Runs the mark that opens and stays long.
 * HOW: Four pictures, two frames to each step; the last stays 18 frames, or
 *   180 when its maker asked for it. At its end it moves the scene from
 *   step 3 to 4.
 * Entry: the mark. Exit: the scene step 4 at its end if it was 3.
 */
void EndLongMarkRun(Mark *o) {
    s32 stay;

    if (o->arg == 0) {
        stay = 18;
    } else {
        stay = 180;
    }
    if (!TICK_LAST) {
        DrawQueueAdd(&front_draw_list, EndLongMarkDraw, o);
        return;
    }
    if (o->frame < 3) {
        o->timer++;
        if (o->timer == 2) {
            o->timer = 0;
            o->frame++;
        }
    } else {
        o->timer++;
    }
    if (o->timer < stay) {
        DrawQueueAdd(&front_draw_list, EndLongMarkDraw, o);
    } else {
        if (ending_step == 3) {
            ending_step = 4;
        }
        ObjectFree(o);
    }
}

/*
 * @routine 8003D1EC EndLongMarkInit
 * WHAT IT DOES: Starts the mark that opens and stays long.
 * HOW: No picture shown yet.
 * Entry: the mark. Exit: nothing.
 */
void EndLongMarkInit(Mark *o) {
    o->frame = 0;
    o->timer = 0;
    ObjectSetUpdate(o, EndLongMarkRun);
}

/*
 * @routine 8003D218 EndLongMarkMake
 * WHAT IT DOES: Makes the mark that opens and stays long.
 * HOW: Does not look whether there was an object to be had.
 * Entry: its place on the screen; stay, 1 to stay long, 0 to go soon. Exit:
 *   nothing; menu_object_a is the object.
 */
void EndLongMarkMake(s16 x, s16 y, u8 stay) {
    Mark *o;

    menu_object_a = ObjectMake(EndLongMarkInit, 0, 100);
    o = (Mark *)menu_object_a;
    o->x = x;
    o->y = y;
    o->arg = stay;
}

/*
 * @routine 8003D27C EndDriftMarkDraw
 * WHAT IT DOES: Draws the swinging mark that drifts in.
 * HOW: Three pictures from 0x19 on, to and fro by a table of four frames.
 * Entry: the mark. Exit: nothing.
 */
void EndDriftMarkDraw(Mark *o) {
    SheetSpriteDraw(o->x, o->y, MemoryAddress(loaded_blocks[MARK_PICTURES]), end_drift_mark_frames[o->frame] + 0x19, ONE, ONE, 0, 0);
}

/*
 * @routine 8003D2F4 EndDriftMarkRun
 * WHAT IT DOES: Runs the swinging mark that drifts in.
 * HOW: A frame every seventh. A point right every frame up to 18; given
 *   back at step 4 of the scene.
 * Entry: the mark. Exit: nothing.
 */
void EndDriftMarkRun(Mark *o) {
    o->timer += TICK_LAST;
    if (o->timer == 7) {
        o->timer = 0;
        o->frame = (o->frame + 1) & 3;
    }
    if (o->x < 18) {
        o->x += TICK_LAST;
    }
    if (ending_step == 4) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, EndDriftMarkDraw, o);
    }
}

/*
 * @routine 8003D384 EndDriftMarkInit
 * WHAT IT DOES: Starts the swinging mark that drifts in.
 * HOW: Left of the screen, at the top.
 * Entry: the mark. Exit: nothing.
 */
void EndDriftMarkInit(Mark *o) {
    o->x = -0xA7;
    o->y = -0x61;
    o->timer = 0;
    o->frame = 0;
    ObjectSetUpdate(o, EndDriftMarkRun);
}
