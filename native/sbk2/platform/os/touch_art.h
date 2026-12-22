/* touch_art.h: the pictures of the buttons on a touch screen (touch_art.c). All of it is the pictures' thread's. */
#ifndef SBK_TOUCH_ART_H
#define SBK_TOUCH_ART_H

enum {
    ART_JUMP, ART_HAND, ART_RED, ART_BLUE, ART_RING, ART_KNOB, ART_KNOB_HELD, ART_PAUSE, ART_LOOK, ART_SKIP, ART_BACK,
    ART_GOODS,                              /* what is held: the frames of FILE_ITEM_PICTURES_LARGE */
    ART_DIGITS = ART_GOODS + 18,            /* 0 to 9 */
    ARTS = ART_DIGITS + 10
};

/* once a picture: they are wanted k pixels to a point */
void touch_art_turn(float k);
/* a picture's texture, 0: not there yet; how many points wide and high it is, and how many texels */
int  touch_art(int which, float points[2], int texels[2]);

#endif
