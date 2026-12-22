/* What stands behind the ending's riders: two far pictures that scroll with
 * the ride, and a third in front of them that comes down at the start and
 * goes up at the end. */
#include "sbk.h"
#include "ending.h"

#define PICTURE_WIDTH 0x140

/* the two pictures, as places in loaded_blocks */
#define BACKGROUND_FILE 38
#define FRONT_FILE 39

typedef struct Backdrop {
    OBJECT_HEAD(Backdrop);
    s16 columns;        /* the picture starts over after so many */
    s16 rows;
    u16 timer;          /* the console's frames; of the first, where it stood when the frame began */
    TileMap picture;
} Backdrop;
OBJECT_FITS(Backdrop);

extern s16 screen_dark; /* how dark the screen is */
extern u16 ending_step; /* the scene's step */
extern u8 backdrop_speed;  /* how fast the near backdrop scrolls */
extern s16 backdrop_scroll; /* where it has got to */
extern u16 backdrop_run_out_time; /* how long it took to run out, in the console's frames */

/*
 * WHAT IT DOES: The first backdrop in the first of a frame's two ticks: half way on.
 * HOW: Keeps where it stood and shows the picture half a step on, round its end if
 *   need be. The second tick puts it back (BackdropPutBack) and takes the whole step,
 *   so that it goes round where the console's did.
 * Entry: the backdrop, the frame's whole step. Exit: nothing.
 */
static void BackdropHalfWay(Backdrop *o, s32 step) {
    TileMap *picture = &o->picture;

    o->timer = picture->x;
    picture->x += step >> 1;
    if (picture->x < 0) {
        picture->x += o->columns * picture->tile_width;
    }
}

/*
 * WHAT IT DOES: Puts the first backdrop back to where the frame began.
 * Entry: the backdrop. Exit: nothing.
 */
static void BackdropPutBack(Backdrop *o) {
    if (tick_hz != 30) {
        o->picture.x = o->timer;
    }
}

/*
 * @routine 8003D3C0 BackdropDraw
 * WHAT IT DOES: Draws the first backdrop.
 * HOW: The picture from the part it has scrolled to, with 256 colours.
 * Entry: the backdrop. Exit: nothing.
 */
void BackdropDraw(Backdrop *o) {
    if (gx_fills) {
        EndingSceneFill(&o->picture, o->columns);
        return;
    }
    TileMapDraw(&o->picture, 1, o->columns, o->rows);
}

/*
 * @routine 8003D3F4 BackdropStandLast
 * WHAT IT DOES: The first backdrop after its last ride: stands still.
 * HOW: Drawn every frame; no routine follows.
 * Entry: the backdrop. Exit: nothing.
 */
void BackdropStandLast(Backdrop *o) {
    DrawQueueAdd(&back_draw_list, BackdropDraw, o);
}

/*
 * @routine 8003D424 BackdropLastRideEnd
 * WHAT IT DOES: The first backdrop, scrolling to the end of its last ride.
 * HOW: Scrolls back by the speed while it is not at 0, and round when it
 *   passes it; at step 0x3A of the scene it stops.
 * Entry: the backdrop. Exit: backdrop_scroll is where it has got to.
 */
void BackdropLastRideEnd(Backdrop *o) {
    TileMap *picture = &o->picture;

    if (!TICK_LAST) {
        BackdropHalfWay(o, picture->x > 0 ? -backdrop_speed : 0);
    } else {
        BackdropPutBack(o);
        if (picture->x > 0) {
            picture->x -= backdrop_speed;
            backdrop_scroll = picture->x;
            if (picture->x <= 0) {
                picture->x = PICTURE_WIDTH - picture->x;
            }
        }
    }
    DrawQueueAdd(&back_draw_list, BackdropDraw, o);
    if (ending_step == 0x3A && TICK_LAST) {
        ObjectSetUpdate(o, BackdropStandLast);
    }
}

/*
 * @routine 8003D4C0 BackdropLastRide
 * WHAT IT DOES: The first backdrop, scrolling back through its last ride.
 * HOW: As BackdropLastRideEnd; at step 0x39 it starts over after 40 columns and
 *   shows the top of the picture.
 * Entry: the backdrop. Exit: backdrop_scroll is where it has got to.
 */
void BackdropLastRide(Backdrop *o) {
    TileMap *picture = &o->picture;

    if (!TICK_LAST) {
        BackdropHalfWay(o, picture->x > 0 ? -backdrop_speed : 0);
    } else {
        BackdropPutBack(o);
        if (picture->x > 0) {
            picture->x -= backdrop_speed;
            backdrop_scroll = picture->x;
            if (picture->x <= 0) {
                picture->x = PICTURE_WIDTH - picture->x;
            }
        }
    }
    DrawQueueAdd(&back_draw_list, BackdropDraw, o);
    if (ending_step == 0x39 && TICK_LAST) {
        ObjectSetUpdate(o, BackdropLastRideEnd);
        o->columns = 0x28;
        picture->y = 0x10;
    }
}

/*
 * @routine 8003D580 BackdropWaitLastRide
 * WHAT IT DOES: The first backdrop, standing still before its last ride.
 * HOW: At step 0x33 it gets its speed, and starts from the picture's end when
 *   it stood at 0.
 * Entry: the backdrop. Exit: backdrop_speed is the speed, 8.
 */
void BackdropWaitLastRide(Backdrop *o) {
    TileMap *picture = &o->picture;

    DrawQueueAdd(&back_draw_list, BackdropDraw, o);
    if (ending_step == 0x33 && TICK_LAST) {
        ObjectSetUpdate(o, BackdropLastRide);
        backdrop_speed = 8;
        if (picture->x == 0) {
            picture->x = PICTURE_WIDTH;
        }
    }
}

/*
 * @routine 8003D5F8 BackdropRoundBack
 * WHAT IT DOES: The first backdrop, scrolling round and round.
 * HOW: 8 points a frame, from the end again when it comes to 0; at step 0x2A
 *   it stops.
 * Entry: the backdrop. Exit: backdrop_scroll is where it has got to.
 */
void BackdropRoundBack(Backdrop *o) {
    TileMap *picture = &o->picture;

    if (!TICK_LAST) {
        BackdropHalfWay(o, picture->x > 0 ? -8 : 0);
    } else {
        BackdropPutBack(o);
        if (picture->x > 0) {
            picture->x -= 8;
            backdrop_scroll = picture->x;
            if (picture->x == 0) {
                picture->x = PICTURE_WIDTH;
            }
        }
    }
    DrawQueueAdd(&back_draw_list, BackdropDraw, o);
    if (ending_step == 0x2A && TICK_LAST) {
        ObjectSetUpdate(o, BackdropWaitLastRide);
    }
}

/*
 * @routine 8003D68C BackdropBackToStart
 * WHAT IT DOES: The first backdrop, scrolling back to its start.
 * HOW: 8 points a frame to 0; there it starts over after 20 columns and
 *   goes round from then on.
 * Entry: the backdrop. Exit: backdrop_scroll is where it has got to.
 */
void BackdropBackToStart(Backdrop *o) {
    TileMap *picture = &o->picture;

    if (!TICK_LAST) {
        BackdropHalfWay(o, picture->x > 0 ? -8 : 0);
    } else {
        BackdropPutBack(o);
        if (picture->x > 0) {
            picture->x -= 8;
            backdrop_scroll = picture->x;
        }
    }
    DrawQueueAdd(&back_draw_list, BackdropDraw, o);
    if (picture->x == 0 && TICK_LAST) {
        o->columns = 0x14;
        picture->x = PICTURE_WIDTH;
        ObjectSetUpdate(o, BackdropRoundBack);
    }
}

/*
 * @routine 8003D720 BackdropRunOut
 * WHAT IT DOES: The first backdrop, running out to its end at the riders' stop.
 * HOW: Scrolls on by the speed until the picture's end shows, and stays there
 *   until step 0x20.
 * Entry: the backdrop. Exit: backdrop_scroll is where it has got to, backdrop_run_out_time how
 *   many frames it has moved.
 */
void BackdropRunOut(Backdrop *o) {
    TileMap *picture = &o->picture;

    if (!TICK_LAST) {
        BackdropHalfWay(o, picture->x < PICTURE_WIDTH ? backdrop_speed : 0);
    } else {
        BackdropPutBack(o);
        if (picture->x < PICTURE_WIDTH) {
            picture->x += backdrop_speed;
            backdrop_scroll = picture->x;
            backdrop_run_out_time++;
        }
    }
    DrawQueueAdd(&back_draw_list, BackdropDraw, o);
    if (ending_step == 0x20 && TICK_LAST) {
        ObjectSetUpdate(o, BackdropBackToStart);
    }
}

/*
 * @routine 8003D7C0 BackdropRoundOn
 * WHAT IT DOES: The first backdrop, scrolling round and round the other way.
 * HOW: By the speed, back by a width when the end is passed. At step 0x13 it
 *   starts over after 40 columns and from 0.
 * Entry: the backdrop. Exit: backdrop_scroll is where it has got to.
 */
void BackdropRoundOn(Backdrop *o) {
    TileMap *picture = &o->picture;

    if (!TICK_LAST) {
        BackdropHalfWay(o, backdrop_speed);
    } else {
        BackdropPutBack(o);
        picture->x += backdrop_speed;
        if (picture->x >= PICTURE_WIDTH) {
            picture->x -= PICTURE_WIDTH;
        }
        backdrop_scroll = picture->x;
    }
    DrawQueueAdd(&back_draw_list, BackdropDraw, o);
    if (ending_step == 0x13 && TICK_LAST) {
        ObjectSetUpdate(o, BackdropRunOut);
        o->columns = 0x28;
        picture->x = 0;
        backdrop_scroll = picture->x;
    }
}

/*
 * @routine 8003D88C BackdropWaitFirstRide
 * WHAT IT DOES: The first backdrop, standing still before the first ride.
 * HOW: At step 0x10 it starts over after 20 columns, shows a lower part of
 *   the picture and gets its speed.
 * Entry: the backdrop. Exit: backdrop_speed is the speed, 20.
 */
void BackdropWaitFirstRide(Backdrop *o) {
    TileMap *picture = &o->picture;

    DrawQueueAdd(&back_draw_list, BackdropDraw, o);
    if (ending_step == 0x10 && TICK_LAST) {
        ObjectSetUpdate(o, BackdropRoundOn);
        o->columns = 0x14;
        picture->x = 0;
        picture->y = 0x100;
        backdrop_speed = 20;
    }
}

/*
 * @routine 8003D908 BackdropInit
 * WHAT IT DOES: Starts the first backdrop.
 * HOW: As many columns and rows as the picture has.
 * Entry: the backdrop. Exit: backdrop_run_out_time is 0.
 */
void BackdropInit(Backdrop *o) {
    TileMapOpen(&o->picture, MemoryAddress(loaded_blocks[BACKGROUND_FILE]));
    o->picture.y = 0x10;
    o->columns = o->picture.columns;
    o->rows = o->picture.rows;
    backdrop_run_out_time = 0;
    ObjectSetUpdate(o, BackdropWaitFirstRide);
}

/*
 * @routine 8003D974 SlowBackdropDraw
 * WHAT IT DOES: Draws the second backdrop.
 * HOW: The picture from the part it has scrolled to, with 256 colours.
 * Entry: the backdrop. Exit: nothing.
 */
void SlowBackdropDraw(Backdrop *o) {
    if (gx_fills) {
        EndingPeaksFill(&o->picture);
        return;
    }
    TileMapDraw(&o->picture, 1, o->columns, o->rows);
}

/*
 * @routine 8003D9A8 SlowBackdropBack
 * WHAT IT DOES: The second backdrop, scrolling slowly back.
 * HOW: A point a frame, from the picture's end again below 0; at step 0x2A or
 *   0x3A it stops.
 * Entry: the backdrop. Exit: nothing.
 */
void SlowBackdropBack(Backdrop *o) {
    o->picture.x -= TICK_LAST;
    if (o->picture.x < 0) {
        o->picture.x = PICTURE_WIDTH;
    }
    DrawQueueAdd(&back_draw_list, SlowBackdropDraw, o);
    if ((ending_step == 0x2A || ending_step == 0x3A) && TICK_LAST) {
        ObjectSetUpdate(o, SlowBackdropWait);
    }
}

/*
 * @routine 8003DA24 SlowBackdropOn
 * WHAT IT DOES: The second backdrop, scrolling slowly on.
 * HOW: A point a frame, from 0 again at the picture's end; at step 0x14 it
 *   stops.
 * Entry: the backdrop. Exit: nothing.
 */
void SlowBackdropOn(Backdrop *o) {
    o->picture.x += TICK_LAST;
    if (o->picture.x == PICTURE_WIDTH) {
        o->picture.x = 0;
    }
    DrawQueueAdd(&back_draw_list, SlowBackdropDraw, o);
    if (ending_step == 0x14 && TICK_LAST) {
        ObjectSetUpdate(o, SlowBackdropWait);
    }
}

/*
 * @routine 8003DA98 SlowBackdropWait
 * WHAT IT DOES: The second backdrop, standing still between two rides.
 * HOW: Scrolls on from step 0x10, and back from steps 0x20 and 0x33.
 * Entry: the backdrop. Exit: nothing.
 */
void SlowBackdropWait(Backdrop *o) {
    DrawQueueAdd(&back_draw_list, SlowBackdropDraw, o);
    if (ending_step == 0x10 && TICK_LAST) {
        ObjectSetUpdate(o, SlowBackdropOn);
    }
    if ((ending_step == 0x20 || ending_step == 0x33) && TICK_LAST) {
        ObjectSetUpdate(o, SlowBackdropBack);
    }
}

/*
 * @routine 8003DB1C SlowBackdropInit
 * WHAT IT DOES: Starts the second backdrop.
 * HOW: Another part of the first one's picture, further down.
 * Entry: the backdrop. Exit: nothing.
 */
void SlowBackdropInit(Backdrop *o) {
    TileMapOpen(&o->picture, MemoryAddress(loaded_blocks[BACKGROUND_FILE]));
    o->picture.x = 0;
    o->picture.y = 0x1F0;
    o->columns = 0x14;
    o->rows = o->picture.rows;
    ObjectSetUpdate(o, SlowBackdropWait);
}

/*
 * @routine 8003DB84 FrontPictureDraw
 * WHAT IT DOES: Draws the front picture.
 * HOW: The picture from the part it has scrolled to, with 16 colours.
 * Entry: the backdrop. Exit: nothing.
 */
void FrontPictureDraw(Backdrop *o) {
    if (gx_fills) {
        EndingCurtainFill(&o->picture);
        return;
    }
    TileMapDraw(&o->picture, 0, o->columns, o->rows);
}

/*
 * @routine 8003DBB8 FrontPictureStandLast
 * WHAT IT DOES: The front picture back where it started: stands still.
 * HOW: Drawn every frame; no routine follows.
 * Entry: the backdrop. Exit: nothing.
 */
void FrontPictureStandLast(Backdrop *o) {
    DrawQueueAdd(&front_draw_list, FrontPictureDraw, o);
}

/*
 * @routine 8003DBE8 FrontPictureReturn
 * WHAT IT DOES: The front picture, going back at the end of the scene.
 * HOW: A line every other frame until the part first shown is reached, which
 *   brings on the closing picture.
 * Entry: the backdrop. Exit: the scene step 0x43.
 */
void FrontPictureReturn(Backdrop *o) {
    TileMap *picture = &o->picture;

    o->timer += TICK_LAST;
    o->timer &= 1;
    if (o->timer == 0 && TICK_LAST) {
        picture->y--;
        if (picture->y == 0x10) {
            ObjectSetUpdate(o, FrontPictureStandLast);
            ending_step = 0x43;
        }
    }
    DrawQueueAdd(&front_draw_list, FrontPictureDraw, o);
}

/*
 * @routine 8003DC70 FrontPictureWait
 * WHAT IT DOES: The front picture, standing still while the riders act.
 * HOW: Until step 0x42 of the scene.
 * Entry: the backdrop. Exit: nothing.
 */
void FrontPictureWait(Backdrop *o) {
    DrawQueueAdd(&front_draw_list, FrontPictureDraw, o);
    if (ending_step == 0x42 && TICK_LAST) {
        o->timer = 0;
        ObjectSetUpdate(o, FrontPictureReturn);
    }
}

/*
 * @routine 8003DCCC FrontPictureLeave
 * WHAT IT DOES: The front picture, making way at the start of the scene.
 * HOW: 120 frames after the screen has come up from black it moves a line
 *   every other frame, 80 lines in all.
 * Entry: the backdrop. Exit: nothing.
 */
void FrontPictureLeave(Backdrop *o) {
    TileMap *picture = &o->picture;

    if (screen_dark == 0 && TICK_LAST) {
        o->timer++;
        if (o->timer >= 120 && (o->timer & 1) == 0) {
            picture->y++;
            if (picture->y == 0x60) {
                o->timer = 0;
                ObjectSetUpdate(o, FrontPictureWait);
            }
        }
    }
    DrawQueueAdd(&front_draw_list, FrontPictureDraw, o);
}

/*
 * @routine 8003DD64 FrontPictureInit
 * WHAT IT DOES: Starts the front picture.
 * HOW: As many columns and rows as the picture has. The timer is not set: it
 *   counts from the 0 a new object has.
 * Entry: the backdrop. Exit: nothing.
 */
void FrontPictureInit(Backdrop *o) {
    TileMapOpen(&o->picture, MemoryAddress(loaded_blocks[FRONT_FILE]));
    o->picture.x = 0;
    o->picture.y = 0x10;
    o->columns = o->picture.columns;
    o->rows = o->picture.rows;
    ObjectSetUpdate(o, FrontPictureLeave);
}
