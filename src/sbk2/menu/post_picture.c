/* The post that is only a picture: a sprite with no model, which its action
 * changes or turns over. */
#include "sbk2.h"

#define POST_SHEET 9
#define POST_SIZE 0x13333

/* a sprite that plays an animation (draw/billboard.c) */
typedef struct Sprite {
    u8 bytes[0x4C];
} Sprite;

typedef struct View {
    /* 0x00 */ u8 pad00[0x16];
    /* 0x16 */ u16 number;
} View;

typedef struct Figure {
    /* 0x00 */ u8 pad00[0x10];
    /* 0x10 */ View *view;
    /* 0x14 */ u8 pad14[4];
    /* 0x18 */ Xform place;
    /* 0x38 */ u8 pad38[4];
    /* 0x3C */ s8 ended;
    /* 0x3D */ s8 action;
    /* 0x3E */ u8 pad3E;
    /* 0x3F */ s8 drawn;
    /* 0x40 */ u8 pad40[0x48];
    /* 0x88 */ s8 shown;
} Figure;

typedef struct Post {
    /* 0x00 */ Figure *figure;
    /* 0x04 */ Sprite sprite;
    /* 0x50 */ u8 flip;
} Post;

void TaskSetStep();
void TaskSetEnd();
void TaskEnd();
s32 SpriteOpen(Sprite *sprite, s16 kind);
void SpriteClose(Sprite *sprite);
void SpritePlay(Sprite *sprite, s32 speed, s16 animation, s32 times);
s32 SpriteAdvance(Sprite *sprite, s32 speed);
void SpriteDraw(Sprite *sprite, s32 view, s32 x, s32 y, s32 z, s32 scale_x, s32 scale_y, s16 roll, u8 flip);

void PostPictureUpdate(Post *work);
void PostPictureEnd(Post *work);

/*
 * @routine 80008310 PostPictureStart
 * WHAT IT DOES: Starts the post's picture.
 * HOW: Loads its sheet and begins the first animation.
 * Entry: the task's work. Exit: nothing.
 */
void PostPictureStart(Post *work) {
    work->flip = 0;
    SpriteOpen(&work->sprite, POST_SHEET);
    SpritePlay(&work->sprite, 0x10000, 0, -1);
    TaskSetEnd(PostPictureEnd);
    TaskSetStep(PostPictureUpdate);
}

/*
 * @routine 80008370 PostPictureUpdate
 * WHAT IT DOES: Draws the post.
 * HOW: Actions 1 and 2 begin its first or second animation again in each frame, 3 turns the picture over, any other sets it right.
 * Entry: the task's work. Exit: nothing.
 */
void PostPictureUpdate(Post *work) {
    s8 unused[2] = { 1, -1 };
    s32 x;
    s32 y;
    s32 z;

    if (work->figure->ended == 1) {
        TaskEnd();
        return;
    }
    switch (work->figure->action) {
    case 0:
    default:
        work->flip = 0;
        break;
    case 1:
        SpritePlay(&work->sprite, 0x10000, 0, -1);
        break;
    case 2:
        SpritePlay(&work->sprite, 0x10000, 1, -1);
        break;
    case 3:
        work->flip = 1;
        break;
    }
    x = work->figure->place.t.x;
    y = work->figure->place.t.y;
    z = work->figure->place.t.z;
    SpriteAdvance(&work->sprite, 0x10000);
    if (work->figure->shown != 0 && work->figure->drawn != 0) {
        SpriteDraw(&work->sprite, work->figure->view->number, x, y, z, POST_SIZE, POST_SIZE, 0, work->flip);
    }
}

/*
 * @routine 800084A8 PostPictureEnd
 * WHAT IT DOES: Gives back the post's sheet when it ends.
 * HOW: Hands the sprite on.
 * Entry: the task's work. Exit: nothing.
 */
void PostPictureEnd(Post *work) {
    SpriteClose(&work->sprite);
}
