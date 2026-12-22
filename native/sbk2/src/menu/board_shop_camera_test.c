/* A tool left in the game: moves the board shop's camera with the pad and
 * writes where it is. */
#include "sbk2.h"
#include "shop.h"

#define TILT_UP 0x10
#define TILT_DOWN 0x20
#define RAISE 0x400
#define LOWER 0x800

typedef struct CameraTest {
    /* 0x00 */ Label height_line;
    /* 0x0C */ Label tilt_line;
    /* 0x18 */ s32 height;
    /* 0x1C */ s16 tilt;
    /* 0x1E */ char tilt_text[0x20];
    /* 0x3E */ char height_text[0x20];
} CameraTest;
TASK_FITS(CameraTest);

extern s32 pads_pressed[]; /* the buttons pressed in this step, by pad */

/*
 * @routine 8002ED90 ShopCameraTestStart
 * WHAT IT DOES: Starts the camera test. Nothing is known to reach it.
 * HOW: Sets both to 0 and places the two lines of text.
 * Entry: the task. Exit: nothing.
 */
void ShopCameraTestStart(CameraTest *t) {
    t->height = 0;
    t->tilt = 0;
    t->height_line.x = -0x80;
    t->height_line.y = -0x58;
    t->height_line.palette = 0;
    t->height_line.text = t->height_text;
    t->tilt_line.x = -0x80;
    t->tilt_line.y = -0x50;
    t->tilt_line.palette = 0;
    t->tilt_line.text = t->tilt_text;
    TaskSetStep(ShopCameraTestUpdate);
}

/*
 * @routine 8002EDEC ShopCameraTestUpdate
 * WHAT IT DOES: Moves the shop's camera up, down and round with the pad and shows its values.
 * HOW: Makes the camera again each time from the height and the tilt.
 * Entry: the task. Exit: nothing.
 */
void ShopCameraTestUpdate(CameraTest *t) {
    Xform camera;
    Shop *shop;

    shop = SceneMemory();
    if (pads_pressed[0] & TILT_UP) {
        t->tilt++;
    } else if (pads_pressed[0] & TILT_DOWN) {
        t->tilt--;
    }
    t->tilt &= 0x1FFF;
    if (pads_pressed[1] & LOWER) {
        t->height--;
    } else if (pads_pressed[1] & RAISE) {
        t->height++;
    }
    XformOrbit(&camera, 0, t->height << 16, 0x600000, 0, t->tilt, 0);
    ViewGroupSetCamera(shop->views[0].group, &camera);
    sprintf(t->height_text, "CAMERA Y = %d", t->height);
    sprintf(t->tilt_text, "CAMERA RX = %X", t->tilt);
    t->height_line.text = t->height_text;
    t->tilt_line.text = t->tilt_text;
    DrawAdd(8, 7, SmallLettersDraw, &t->height_line);
    DrawAdd(8, 7, SmallLettersDraw, &t->tilt_line);
}
