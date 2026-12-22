/* The post that is only a picture: a sprite with no model, which its action
 * changes or turns over. */
#include "sbk2.h"

#define POST_SHEET 9
#define POST_SIZE 0x13333

typedef struct Post {
    /* 0x00 */ Actor *figure;
    /* 0x04 */ WorldSprite sprite;
    /* 0x50 */ u8 flip;
} Post;
TASK_FITS(Post);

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
 * HOW: Actions 1 and 2 begin its first or second animation again in each step, 3 turns the picture over, any other sets it right.
 * Entry: the task's work. Exit: nothing.
 */
void PostPictureUpdate(Post *work) {
    s32 x;
    s32 y;
    s32 z;

    if (work->figure->ended == 1) {
        TaskEnd();
        return;
    }
    switch (work->figure->signal) {
    case 0:
    default:
        work->flip = 0;
        break;
    case 1:
        if (TickWhole()) {
            SpritePlay(&work->sprite, 0x10000, 0, -1);
        }
        break;
    case 2:
        if (TickWhole()) {
            SpritePlay(&work->sprite, 0x10000, 1, -1);
        }
        break;
    case 3:
        work->flip = 1;
        break;
    }
    x = work->figure->at.t.x;
    y = work->figure->at.t.y;
    z = work->figure->at.t.z;
    if (TickWhole()) {
        SpriteAdvance(&work->sprite, 0x10000);
    }
    if (work->figure->visible != 0 && work->figure->shown != 0) {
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
