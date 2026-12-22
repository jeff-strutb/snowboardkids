/* touch_art.h: the pictures of the controls on a screen that is touched (touch_art.c). All of it
 * is the pictures' thread's */
#ifndef SBK_TOUCH_ART_H
#define SBK_TOUCH_ART_H

enum {
    ART_JUMP, ART_HAND, ART_RED, ART_BLUE, ART_RING, ART_KNOB, ART_PAUSE, ART_BACK,
    ART_WAY,                                /* a small arrow: up, down, left, right */
    ART_GOODS = ART_WAY + 4,                /* what is held, by its number in the panel's sheet */
    ARTS = ART_GOODS + 40
};

/* once a picture: they are wanted k pixels to a unit */
void touch_art_turn(float k);
/* a picture's texture, 0: not there yet; how many units wide and high it is, and how many texels */
int  touch_art(int which, float units[2], int texels[2]);

#endif
