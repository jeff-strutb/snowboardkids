/* A tool left in the game: moves the board shop's camera with the pad and
 * writes where it is. */
#include "sbk2.h"

#define TILT_UP 0x10
#define TILT_DOWN 0x20
#define RAISE 0x400
#define LOWER 0x800

typedef struct {
    /* 0x000 */ u8 pad000[0xDA];
    /* 0x0DA */ u16 id;
    /* 0x0DC */ u8 pad0DC[0xFC];
} View; /* 0x1D8 */

/* the scene's memory, in board_shop_scene.c */
typedef struct {
    /* 0x000 */ View views[3];
    /* 0x588 */ void *files[6];
    /* 0x5A0 */ Xform turned;
    /* 0x5C0 */ u16 timer;
    /* 0x5C2 */ u16 turn;
    /* 0x5C4 */ u8 pad5C4;
    /* 0x5C5 */ u8 state;
    /* 0x5C6 */ u8 scroll;    /* 1 to the left, 2 to the right */
    /* 0x5C7 */ u8 arrived;   /* how many boards have finished sliding */
    /* 0x5C8 */ s8 cursor;
    /* 0x5C9 */ u8 count;
    /* 0x5CA */ u8 boards[12]; /* the ones for sale, 0x80 added once sold */
    /* 0x5D6 */ u8 talk;      /* what the shopkeeper has to say, 0 once said */
    /* 0x5D7 */ u8 rows_open; /* how far the window of the board's strengths is open */
    /* 0x5D8 */ u8 greeting;  /* the shopkeeper's words are shown */
} Shop; /* 0x5E0 */

typedef struct {
    /* 0x0 */ s16 x;
    /* 0x2 */ s16 y;
    /* 0x4 */ s16 color;
    /* 0x8 */ u8 *text;
} TextLine; /* 0xC */

typedef struct {
    /* 0x00 */ TextLine height_line;
    /* 0x0C */ TextLine tilt_line;
    /* 0x18 */ s32 height;
    /* 0x1C */ s16 tilt;
    /* 0x1E */ u8 tilt_text[0x20];
    /* 0x3E */ u8 height_text[0x20];
} CameraTest;

extern s32 first_pad_pressed; /* the buttons pressed in this frame */
extern s32 pads_pressed[]; /* by pad */

void SmallLettersDraw();
void TaskSetStep();
void XformOrbit(Xform *to, s32 x, s32 y, s32 z, s32 unk4, s32 tilt, s32 unk6);
void ViewGroupSetCamera(u16 view, Xform *camera);
void DrawAdd(s32 view, s32 order, void (*draw)(), void *what);

void ShopCameraTestUpdate();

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
    t->height_line.color = 0;
    t->height_line.text = t->height_text;
    t->tilt_line.x = -0x80;
    t->tilt_line.y = -0x50;
    t->tilt_line.color = 0;
    t->tilt_line.text = t->tilt_text;
    TaskSetStep(ShopCameraTestUpdate);
}

/*
 * @routine 8002EDEC ShopCameraTestUpdate
 * WHAT IT DOES: Moves the shop's camera up, down and round with the pad and shows its values.
 * HOW: Makes the camera again each frame from the height and the tilt.
 * Entry: the task. Exit: nothing.
 */
void ShopCameraTestUpdate(CameraTest *t) {
    Xform camera;
    Shop *shop;

    shop = SceneMemory();
    if (first_pad_pressed & TILT_UP) {
        t->tilt++;
    } else if (first_pad_pressed & TILT_DOWN) {
        t->tilt--;
    }
    t->tilt &= 0x1FFF;
    if (pads_pressed[1] & LOWER) {
        t->height--;
    } else if (pads_pressed[1] & RAISE) {
        t->height++;
    }
    XformOrbit(&camera, 0, t->height << 16, 0x600000, 0, t->tilt, 0);
    ViewGroupSetCamera(shop->views[0].id, &camera);
    sprintf(t->height_text, "CAMERA Y = %d", t->height);
    sprintf(t->tilt_text, "CAMERA RX = %X", t->tilt);
    t->height_line.text = t->height_text;
    t->tilt_line.text = t->tilt_text;
    DrawAdd(8, 7, SmallLettersDraw, &t->height_line);
    DrawAdd(8, 7, SmallLettersDraw, &t->tilt_line);
}
