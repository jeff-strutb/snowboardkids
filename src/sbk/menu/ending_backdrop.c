/* What stands behind the ending's riders: two far pictures that scroll with
 * the ride, and a third in front of them that comes down at the start and
 * goes up at the end. */
#include "sbk.h"

#define PICTURE_WIDTH 0x140

/* A big picture and the part of it that is shown. The rest is filled in by
 * TileMapOpen from the head of the picture's data. */
typedef struct Picture {
    s16 scroll_x;
    s16 scroll_y;
    u16 width;
    u16 height;
    s16 place_x; /* 0x08 */
    s16 place_y;
    u8 pad0C[0x1C];
} Picture; /* 0x28 */

typedef struct Backdrop {
    OBJECT_HEAD(Backdrop);
    s16 x; /* 0x18 */
    s16 y;
    u16 timer;
    u16 pad1E;
    Picture picture; /* 0x20 */
} Backdrop;

extern s16 screen_dark; /* how dark the screen is */
extern u16 ending_step; /* the scene's step */
extern u8 backdrop_speed;  /* how fast the near backdrop scrolls */
extern s16 backdrop_scroll; /* where it has got to */
extern u16 backdrop_run_out_time; /* how long it took to run out */
extern s16 background_block; /* the two pictures' data, as memory handles */
extern s16 ending_front_block;
extern void *back_draw_list; /* lists of things to draw */
extern void *front_draw_list;

void TileMapDraw(Picture *picture, s32 mode, s32 x, s32 y);
void TileMapOpen(Picture *picture, void *data);
void *MemoryAddress(s32 handle);
void DrawQueueAdd();
void ObjectSetUpdate();
void SlowBackdropWait(Backdrop *o);

/*
 * @routine 8003D3C0 BackdropDraw
 * WHAT IT DOES: Draws the first backdrop.
 * HOW: The picture at its place, in mode 1.
 * Entry: the backdrop. Exit: nothing.
 */
void BackdropDraw(Backdrop *o) {
    TileMapDraw(&o->picture, 1, o->x, o->y);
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
    Picture *picture = &o->picture;

    if (picture->scroll_x > 0) {
        picture->scroll_x -= backdrop_speed;
        backdrop_scroll = picture->scroll_x;
        if (picture->scroll_x <= 0) {
            picture->scroll_x = PICTURE_WIDTH - picture->scroll_x;
        }
    }
    DrawQueueAdd(&back_draw_list, BackdropDraw, o);
    if (ending_step == 0x3A) {
        ObjectSetUpdate(o, BackdropStandLast);
    }
}

/*
 * @routine 8003D4C0 BackdropLastRide
 * WHAT IT DOES: The first backdrop, scrolling back through its last ride.
 * HOW: As BackdropLastRideEnd; at step 0x39 it is moved right and shows the top of
 *   the picture.
 * Entry: the backdrop. Exit: backdrop_scroll is where it has got to.
 */
void BackdropLastRide(Backdrop *o) {
    s32 unused;
    Picture *picture = &o->picture;

    if (picture->scroll_x > 0) {
        picture->scroll_x -= backdrop_speed;
        backdrop_scroll = picture->scroll_x;
        if (picture->scroll_x <= 0) {
            picture->scroll_x = PICTURE_WIDTH - picture->scroll_x;
        }
    }
    DrawQueueAdd(&back_draw_list, BackdropDraw, o);
    if (ending_step == 0x39) {
        ObjectSetUpdate(o, BackdropLastRideEnd);
        o->x = 0x28;
        picture->scroll_y = 0x10;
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
    Picture *picture = &o->picture;

    DrawQueueAdd(&back_draw_list, BackdropDraw, o);
    if (ending_step == 0x33) {
        ObjectSetUpdate(o, BackdropLastRide);
        backdrop_speed = 8;
        if (picture->scroll_x == 0) {
            picture->scroll_x = PICTURE_WIDTH;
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
    Picture *picture = &o->picture;

    if (picture->scroll_x > 0) {
        picture->scroll_x -= 8;
        backdrop_scroll = picture->scroll_x;
        if (picture->scroll_x == 0) {
            picture->scroll_x = PICTURE_WIDTH;
        }
    }
    DrawQueueAdd(&back_draw_list, BackdropDraw, o);
    if (ending_step == 0x2A) {
        ObjectSetUpdate(o, BackdropWaitLastRide);
    }
}

/*
 * @routine 8003D68C BackdropBackToStart
 * WHAT IT DOES: The first backdrop, scrolling back to its start.
 * HOW: 8 points a frame to 0; there it is moved left and goes round from then
 *   on.
 * Entry: the backdrop. Exit: backdrop_scroll is where it has got to.
 */
void BackdropBackToStart(Backdrop *o) {
    s32 unused;
    Picture *picture = &o->picture;

    if (picture->scroll_x > 0) {
        picture->scroll_x -= 8;
        backdrop_scroll = picture->scroll_x;
    }
    DrawQueueAdd(&back_draw_list, BackdropDraw, o);
    if (picture->scroll_x == 0) {
        o->x = 0x14;
        picture->scroll_x = PICTURE_WIDTH;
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
    Picture *picture = &o->picture;

    if (picture->scroll_x < PICTURE_WIDTH) {
        picture->scroll_x += backdrop_speed;
        backdrop_scroll = picture->scroll_x;
        backdrop_run_out_time++;
    }
    DrawQueueAdd(&back_draw_list, BackdropDraw, o);
    if (ending_step == 0x20) {
        ObjectSetUpdate(o, BackdropBackToStart);
    }
}

/*
 * @routine 8003D7C0 BackdropRoundOn
 * WHAT IT DOES: The first backdrop, scrolling round and round the other way.
 * HOW: By the speed, back by a width when the end is passed. At step 0x13 it is
 *   moved right and starts from 0.
 * Entry: the backdrop. Exit: backdrop_scroll is where it has got to.
 */
void BackdropRoundOn(Backdrop *o) {
    s32 unused;
    Picture *picture = &o->picture;

    picture->scroll_x += backdrop_speed;
    if (picture->scroll_x >= PICTURE_WIDTH) {
        picture->scroll_x -= PICTURE_WIDTH;
    }
    backdrop_scroll = picture->scroll_x;
    DrawQueueAdd(&back_draw_list, BackdropDraw, o);
    if (ending_step == 0x13) {
        ObjectSetUpdate(o, BackdropRunOut);
        o->x = 0x28;
        picture->scroll_x = 0;
        backdrop_scroll = picture->scroll_x;
    }
}

/*
 * @routine 8003D88C BackdropWaitFirstRide
 * WHAT IT DOES: The first backdrop, standing still before the first ride.
 * HOW: At step 0x10 it is moved left, shows a lower part of the picture and
 *   gets its speed.
 * Entry: the backdrop. Exit: backdrop_speed is the speed, 20.
 */
void BackdropWaitFirstRide(Backdrop *o) {
    Picture *picture = &o->picture;

    DrawQueueAdd(&back_draw_list, BackdropDraw, o);
    if (ending_step == 0x10) {
        ObjectSetUpdate(o, BackdropRoundOn);
        o->x = 0x14;
        picture->scroll_x = 0;
        picture->scroll_y = 0x100;
        backdrop_speed = 20;
    }
}

/*
 * @routine 8003D908 BackdropInit
 * WHAT IT DOES: Starts the first backdrop.
 * HOW: At the place the picture's own data gives.
 * Entry: the backdrop. Exit: backdrop_run_out_time is 0.
 */
void BackdropInit(Backdrop *o) {
    TileMapOpen(&o->picture, MemoryAddress(background_block));
    o->picture.scroll_y = 0x10;
    o->x = o->picture.place_x;
    o->y = o->picture.place_y;
    backdrop_run_out_time = 0;
    ObjectSetUpdate(o, BackdropWaitFirstRide);
}

/*
 * @routine 8003D974 SlowBackdropDraw
 * WHAT IT DOES: Draws the second backdrop.
 * HOW: The picture at its place, in mode 1.
 * Entry: the backdrop. Exit: nothing.
 */
void SlowBackdropDraw(Backdrop *o) {
    TileMapDraw(&o->picture, 1, o->x, o->y);
}

/*
 * @routine 8003D9A8 SlowBackdropBack
 * WHAT IT DOES: The second backdrop, scrolling slowly back.
 * HOW: A point a frame, from the picture's end again below 0; at step 0x2A or
 *   0x3A it stops.
 * Entry: the backdrop. Exit: nothing.
 */
void SlowBackdropBack(Backdrop *o) {
    o->picture.scroll_x--;
    if (o->picture.scroll_x < 0) {
        o->picture.scroll_x = PICTURE_WIDTH;
    }
    DrawQueueAdd(&back_draw_list, SlowBackdropDraw, o);
    if (ending_step == 0x2A || ending_step == 0x3A) {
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
    o->picture.scroll_x++;
    if (o->picture.scroll_x == PICTURE_WIDTH) {
        o->picture.scroll_x = 0;
    }
    DrawQueueAdd(&back_draw_list, SlowBackdropDraw, o);
    if (ending_step == 0x14) {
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
    if (ending_step == 0x10) {
        ObjectSetUpdate(o, SlowBackdropOn);
    }
    if (ending_step == 0x20 || ending_step == 0x33) {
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
    TileMapOpen(&o->picture, MemoryAddress(background_block));
    o->picture.scroll_x = 0;
    o->picture.scroll_y = 0x1F0;
    o->x = 0x14;
    o->y = o->picture.place_y;
    ObjectSetUpdate(o, SlowBackdropWait);
}

/*
 * @routine 8003DB84 FrontPictureDraw
 * WHAT IT DOES: Draws the front picture.
 * HOW: The picture at its place, in mode 0.
 * Entry: the backdrop. Exit: nothing.
 */
void FrontPictureDraw(Backdrop *o) {
    TileMapDraw(&o->picture, 0, o->x, o->y);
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
    Picture *picture = &o->picture;

    o->timer++;
    o->timer &= 1;
    if (o->timer == 0) {
        picture->scroll_y--;
        if (picture->scroll_y == 0x10) {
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
    if (ending_step == 0x42) {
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
    Picture *picture = &o->picture;

    if (screen_dark == 0) {
        o->timer++;
        if (o->timer >= 120 && (o->timer & 1) == 0) {
            picture->scroll_y++;
            if (picture->scroll_y == 0x60) {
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
 * HOW: At the place the picture's own data gives. The timer is not set: it
 *   counts from the 0 a new object has.
 * Entry: the backdrop. Exit: nothing.
 */
void FrontPictureInit(Backdrop *o) {
    TileMapOpen(&o->picture, MemoryAddress(ending_front_block));
    o->picture.scroll_x = 0;
    o->picture.scroll_y = 0x10;
    o->x = o->picture.place_x;
    o->y = o->picture.place_y;
    ObjectSetUpdate(o, FrontPictureLeave);
}
