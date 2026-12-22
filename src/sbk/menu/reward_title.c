/* The reward scene's title, CONGRATULATIONS, that swings into the screen, and
 * the line below it: which pass was won. */
#include "sbk.h"

#define FILE_REWARD_WORDS 34
#define TITLE_VIEW 2         /* the view all of it is drawn in */
#define TITLE_WIDTH 216
#define TITLE_HEIGHT 16
#define SWING_END 0x3F0
#define SINE_ONE 0x1000

typedef struct Title {
    OBJECT_HEAD(Title);
    Vec3i pos;
    s32 pad24[3];
    s32 time;                 /* also the angle it has swung through */
    s16 turn;
    s16 alpha;
} Title;

typedef struct TitleShine {
    OBJECT_HEAD(TitleShine);
    s16 time;
    s16 step;
} TitleShine;

typedef struct RewardLine {
    OBJECT_HEAD(RewardLine); /* arg: which of the three lines */
    s16 wait;
    s16 alpha;
} RewardLine;

extern Gfx *gfx_next;          /* where the frame's next drawing command goes */
extern Mtx *billboard_mtx;          /* the current view's matrix */
extern Xform xform_identity;         /* no turn, no move */
extern u8 first_view_of_frame;            /* the frame's first view is being drawn */
extern u8 view_number;                   /* the view being drawn */
extern Gfx circling_ghost_setup_dl[];                /* sets up: a sprite in one colour, see-through */
extern Gfx flat_dl[];                /* back to how pictures are drawn by default */
extern Vtx reward_title_square[];                /* the square the title is drawn on */
extern s16 title_shine_palettes[];                /* the palettes of the shine */
extern s16 reward_line_palettes[4];               /* the palettes the line's end flickers in */
extern s16 loaded_blocks[];                /* the loaded files' handles */
extern s16 frame_counter;                  /* counts frames */
extern void *front_draw_list;
extern void *view_front_draw_list;
extern void *scene_draw_list_5;

void RewardTitleShineUpdate(TitleShine *o);
void *MemoryAddress(s32 handle);
void SpriteFind(void *file, u16 index, void **image, void **palette);
void SpriteDraw(s16 x, s16 y, void *file, u16 index);
void SpriteDrawRecoloured(s16 x, s16 y, void *file, u16 index, s32 palette);
void DrawQueueAdd(void **layer, void (*draw)(), void *o);
void ObjectFree(void *o);
void ObjectSetUpdate(void *o, void (*update)());
Mtx *MatrixMake(Xform *place);
void *ObjectMake(void (*update)(), u16 pool, s32 priority);
s16 Sine(s16 angle);
void TurnZ(Xform *place, s16 turn);

/*
 * @routine 80054B98 RewardTitleDraw
 * WHAT IT DOES: Draws the title, or one of the fading copies behind it.
 * HOW: A square with a 216 by 16 image, turned and see-through.
 * Entry: the title or the copy. Exit: nothing.
 */
void RewardTitleDraw(Title *o) {
    void *image;
    void *palette;
    Xform place;
    Mtx *mtx;

    if (view_number == TITLE_VIEW) {
        SpriteFind(MemoryAddress(loaded_blocks[FILE_REWARD_WORDS]), 0, &image, &palette);
        TurnZ(&place, o->turn);
        place.x = o->pos.x;
        place.y = o->pos.y;
        place.z = o->pos.z;
        mtx = MatrixMake(&place);
        if (mtx != NULL) {
            gSPDisplayList(gfx_next++, circling_ghost_setup_dl);
            gDPSetPrimColor(gfx_next++, 0, 0, 255, 255, 255, o->alpha);
            gDPLoadTextureTile_4b(gfx_next++, image, G_IM_FMT_CI, TITLE_WIDTH, TITLE_HEIGHT, 0, 0, TITLE_WIDTH, TITLE_HEIGHT, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
            gDPLoadTLUT_pal16(gfx_next++, 0, palette);
            gSPMatrix(gfx_next++, mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
            gSPMatrix(gfx_next++, billboard_mtx, G_MTX_NOPUSH | G_MTX_MUL | G_MTX_MODELVIEW);
            gSPVertex(gfx_next++, reward_title_square, 4, 0);
            gSP2Triangles(gfx_next++, 3, 2, 1, 3, 1, 0);
        }
    }
}

/*
 * @routine 80054E70 RewardTitleCopyUpdate
 * WHAT IT DOES: Runs a copy the title left behind until it has faded.
 * HOW: 0x20 less alpha each frame.
 * Entry: the copy. Exit: nothing.
 */
void RewardTitleCopyUpdate(Title *o) {
    o->alpha -= 0x20;
    if (o->alpha == 0) {
        ObjectFree(o);
        return;
    }
    DrawQueueAdd(&scene_draw_list_5, RewardTitleDraw, o);
}

/*
 * @routine 80054EC4 RewardTitleSwing
 * WHAT IT DOES: Swings the title into place, leaving a copy each frame. When it
 *   is there a flat picture that shines takes its place.
 * HOW: Height and turn follow sines of the time, depth grows evenly. It is not
 *   tested whether there was room for the copy: with a full pool its fields
 *   are written at address 0 and on.
 * Entry: the title. Exit: nothing.
 */
void RewardTitleSwing(Title *o) {
    Title *copy;

    o->pos.y = (s64)-0x400000 * Sine(o->time + 0x400) / SINE_ONE + 0x700000;
    o->pos.z = (s64)-0x9F0000 * o->time / 0x400 + 0xEC0000;
    o->turn = (s64)0x5000 * Sine(o->time) / SINE_ONE;
    if (o->time < SWING_END) {
        copy = ObjectMake(RewardTitleCopyUpdate, 0, 0x65);
        copy->pos = o->pos;
        copy->turn = o->turn;
        copy->alpha = 0xC0;
        o->time += 0x10;
    } else {
        ObjectMake(RewardTitleShineUpdate, 0, 0x63);
        ObjectFree(o);
        return;
    }
    DrawQueueAdd(&scene_draw_list_5, RewardTitleDraw, o);
}

/*
 * @routine 8005502C RewardTitleInit
 * WHAT IT DOES: Starts the title.
 * HOW: Sets where its swing begins.
 * Entry: the title. Exit: nothing.
 */
void RewardTitleInit(Title *o) {
    o->alpha = 0xFF;
    o->time = 0;
    o->pos.x = 0;
    o->pos.y = 0x300000;
    o->pos.z = 0xEC0000;
    o->turn = 0;
    ObjectSetUpdate(o, RewardTitleSwing);
}

/*
 * @routine 80055074 RewardTitleShineDraw
 * WHAT IT DOES: Draws the title in its place, shining.
 * HOW: The shine runs through it by palettes.
 * Entry: the shine. Exit: nothing.
 */
void RewardTitleShineDraw(TitleShine *o) {
    if (view_number == TITLE_VIEW) {
        SpriteDrawRecoloured(-0x6C, -0x48, MemoryAddress(loaded_blocks[FILE_REWARD_WORDS]), 0, title_shine_palettes[o->step]);
    }
}

/*
 * @routine 800550E0 RewardTitleShineUpdate
 * WHAT IT DOES: Runs the shine: about once a second, ten frames long.
 * HOW: Counts to 60 and starts again.
 * Entry: the shine. Exit: nothing.
 */
void RewardTitleShineUpdate(TitleShine *o) {
    o->time++;
    if (o->time > 60) {
        o->time = 0;
    }
    if (o->time < 10) {
        o->step = o->time;
    } else {
        o->step = 0;
    }
    DrawQueueAdd(&view_front_draw_list, RewardTitleShineDraw, o);
}

/*
 * @routine 80055148 RewardLineDraw
 * WHAT IT DOES: Draws the line below the title: a beginning all three share and
 *   an end of its own.
 * HOW: Each is placed so that the whole stands in the middle. The end changes
 *   its palette every frame.
 * Entry: the line. Exit: nothing.
 */
void RewardLineDraw(RewardLine *o) {
    gDPPipeSync(gfx_next++);
    gDPSetCombine(gfx_next++, 0x119623, 0xFF2FFFFF);
    gDPSetRenderMode(gfx_next++, G_RM_XLU_SURF, G_RM_XLU_SURF2);
    gDPSetPrimColor(gfx_next++, 0, 0, 255, 255, 255, o->alpha);
    switch (o->arg) {
    case 0:
        SpriteDraw(-0x8C, 0x38, MemoryAddress(loaded_blocks[FILE_REWARD_WORDS]), 1);
        SpriteDrawRecoloured(-0x10, 0x38, MemoryAddress(loaded_blocks[FILE_REWARD_WORDS]), 2, reward_line_palettes[frame_counter & 3]);
        break;
    case 1:
        SpriteDraw(-0x89, 0x38, MemoryAddress(loaded_blocks[FILE_REWARD_WORDS]), 1);
        SpriteDrawRecoloured(-0xD, 0x38, MemoryAddress(loaded_blocks[FILE_REWARD_WORDS]), 3, reward_line_palettes[frame_counter & 3]);
        break;
    case 2:
        SpriteDraw(-0x7E, 0x38, MemoryAddress(loaded_blocks[FILE_REWARD_WORDS]), 1);
        SpriteDrawRecoloured(-2, 0x38, MemoryAddress(loaded_blocks[FILE_REWARD_WORDS]), 4, reward_line_palettes[frame_counter & 3]);
        break;
    }
    gSPDisplayList(gfx_next++, flat_dl);
}

/*
 * @routine 8005537C RewardLineUpdate
 * WHAT IT DOES: Runs the line: it waits, then fades in and stays.
 * HOW: 0x20 more alpha each frame up to 0xFF.
 * Entry: the line. Exit: nothing.
 */
void RewardLineUpdate(RewardLine *o) {
    if (o->wait != 0) {
        o->wait--;
    } else {
        o->alpha += 0x20;
        if (o->alpha > 0xFF) {
            o->alpha = 0xFF;
        }
        DrawQueueAdd(&front_draw_list, RewardLineDraw, o);
    }
}

/*
 * @routine 800553E0 RewardLineInit
 * WHAT IT DOES: Starts the line.
 * HOW: 80 frames before it shows.
 * Entry: the line. Exit: nothing.
 */
void RewardLineInit(RewardLine *o) {
    o->wait = 0x50;
    o->alpha = 0;
    ObjectSetUpdate(o, RewardLineUpdate);
}
