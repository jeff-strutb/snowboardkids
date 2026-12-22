/* Puffs: small sprites that appear at a figure or a rider, move in a way of
 * their own and are gone after a while. Seven ways: still, growing and
 * shrinking, four in a ring, flying up, sinking, rising and fading, swinging. */
#include "sbk2.h"

#define PUFF_SHEET 0
#define ONE 0x10000
#define FULL_ALPHA 0xFF

enum { WAY_STILL = 0, WAY_GROW = 1, WAY_RING = 2, WAY_SPIN = 3, WAY_SINK = 4, WAY_FADE = 5, WAY_SWING = 6 };
enum { GROW_START = 0, GROW_UP = 1, GROW_SETTLE = 2, GROW_STAY = 3, GROW_UP_AGAIN = 4, GROW_SHRINK = 5 };

/* two numbers in 16.16, as far as 32 bits hold them */
#define MUL_FIX(a, b) (((a) >> 8) * ((b) >> 8))

typedef struct Animation {
    void *steps;
    s16 count;
    u8 pad06;
    u8 way;                     /* how a puff of it behaves */
} Animation;

typedef struct SheetKind {
    u8 *start;                  /* in the ROM */
    u8 *end;
    s32 size;                   /* unpacked */
    Animation *animations;
    s16 count;
} SheetKind;

/* a sprite that plays an animation (draw/billboard.c) */
typedef struct Sprite {
    u8 bytes[0x4C];
} Sprite;

/* a rider or a figure: its first bone, or where it stands */
typedef struct Figure {
    /* 0x00 */ Xform *bones;
    /* 0x04 */ u8 pad04[0x14];
    /* 0x18 */ Xform place;
} Figure;

typedef struct Puff {
    /* 0x00 */ Figure *figure;
    /* 0x04 */ s16 view;
    /* 0x06 */ s16 animation;
    /* 0x08 */ s16 time;        /* frames it stays; below 0 for ever */
    /* 0x0A */ u8 flip;
    /* 0x0B */ s8 state;
    /* 0x0C */ s32 scale;
    /* 0x10 */ Vec3i offset;    /* from the figure */
    /* 0x1C */ s16 roll;
    /* 0x1E */ s16 on_bone;     /* goes with the first bone */
    /* 0x20 */ Sprite sprite;
    /* 0x6C */ union {
        struct { s32 width, height, speed, ease; } grow;
        struct { s32 angle, radius; } ring;
        struct { s32 size; } spin;
        struct { s32 height; } sink;
        struct { s32 height; u8 alpha; } fade;
        struct { s32 height; s16 angle; } swing;
    } u;
} Puff;

extern SheetKind sheet_kinds[];

void *TaskStart(void (*update)(), u8 kind, u8 id, u8 priority);
void TaskSetStep();
void TaskSetEnd();
void TaskEnd();
s32 Sine(s16 angle);
s32 Cosine(s16 angle);
s32 SpriteOpen(Sprite *sprite, s16 kind);
void SpriteClose(Sprite *sprite);
void SpritePlay(Sprite *sprite, s32 speed, s16 animation, s32 times);
s32 SpriteAdvance(Sprite *sprite, s32 speed);
void SpriteDraw(Sprite *sprite, s32 view, s32 x, s32 y, s32 z, s32 scale_x, s32 scale_y, s16 roll, u8 flip);
void SpriteDrawFaded(Sprite *sprite, s32 view, s32 x, s32 y, s32 z, s32 scale_x, s32 scale_y, s16 roll, u8 flip, u8 alpha);
s32 SpriteWidth(Sprite *sprite);

s32 PuffMake(Figure *figure, s16 view, s16 animation, s16 time, Vec3i *offset, s32 scale, s8 flip, u8 kind, u8 id, s16 roll);
s32 PuffMakeOn(Figure *figure, s16 view, s16 animation, s16 time, Vec3i *offset, s32 scale, s8 flip, u8 kind, u8 id, s16 roll, s16 on_bone);
void PuffStillStart(Puff *work);
void PuffStillUpdate(Puff *work);
void PuffStillEnd(Puff *work);
void PuffGrowStart(Puff *work);
void PuffGrowUpdate(Puff *work);
void PuffGrowEnd(Puff *work);
void PuffRingStart(Puff *work);
void PuffRingUpdate(Puff *work);
void PuffRingEnd(Puff *work);
void PuffSpinStart(Puff *work);
void PuffSpinUpdate(Puff *work);
void PuffSpinEnd(Puff *work);
void PuffSinkStart(Puff *work);
void PuffSinkUpdate(Puff *work);
void PuffSinkEnd(Puff *work);
void PuffFadeStart(Puff *work);
void PuffFadeUpdate(Puff *work);
void PuffFadeEnd(Puff *work);
void PuffSwingStart(Puff *work);
void PuffSwingUpdate(Puff *work);
void PuffSwingEnd(Puff *work);

/* what every new puff is given */
#define FILL_PUFF()                     \
    puff->figure = figure;              \
    puff->view = view;                  \
    puff->animation = animation;        \
    puff->time = time;                  \
    puff->flip = flip;                  \
    puff->state = 0;                    \
    puff->offset.x = offset->x;         \
    puff->offset.y = offset->y;         \
    puff->offset.z = offset->z;         \
    puff->scale = scale;                \
    puff->roll = roll;                  \
    puff->on_bone = on_bone;

/*
 * @routine 8000A440 PuffMakePlain
 * WHAT IT DOES: Makes a puff that is not rolled. Nothing is known to reach it.
 * HOW: Hands on with task kind 0, id 0 and no roll.
 * Entry: the figure, the view, the animation, the time, the place from the figure, the size, the flip. Exit: 1 when one was made.
 */
s32 PuffMakePlain(Figure *figure, s16 view, s16 animation, s16 time, Vec3i *offset, s32 scale, s8 flip) {
    return PuffMake(figure, view, animation, time, offset, scale, flip, 0, 0, 0);
}

/*
 * @routine 8000A49C PuffMake
 * WHAT IT DOES: Makes a puff that stays with where a figure stands.
 * HOW: Hands on.
 * Entry: as PuffMakePlain, then the task's kind and id, the roll. Exit: 1 when one was made.
 */
s32 PuffMake(Figure *figure, s16 view, s16 animation, s16 time, Vec3i *offset, s32 scale, s8 flip, u8 kind, u8 id, s16 roll) {
    return PuffMakeOn(figure, view, animation, time, offset, scale, flip, kind, id, roll, 0);
}

/*
 * @routine 8000A510 PuffMakeOn
 * WHAT IT DOES: Makes a puff.
 * HOW: The animation's way chooses the task. When there is no task left for way 3 or 5 it goes on and tries the next way,
 *   which finds none either.
 * Entry: as PuffMake, then whether it goes with the figure's first bone. Exit: 1 when one was made, 0 when not.
 */
s32 PuffMakeOn(Figure *figure, s16 view, s16 animation, s16 time, Vec3i *offset, s32 scale, s8 flip, u8 kind, u8 id, s16 roll, s16 on_bone) {
    Animation *entry;
    s32 i;
    u8 way;

    entry = &sheet_kinds[PUFF_SHEET].animations[animation];
    way = entry->way;
    if (figure == NULL) {
        return 0;
    }
    switch (way) {
    case WAY_STILL: {
        Puff *puff;

        puff = TaskStart(PuffStillStart, kind, id, 0);
        if (puff != NULL) {
            FILL_PUFF();
            return 1;
        }
        break;
    }
    case WAY_GROW: {
        Puff *puff;

        puff = TaskStart(PuffGrowStart, kind, id, 0);
        if (puff != NULL) {
            FILL_PUFF();
            puff->u.grow.width = 1;
            puff->u.grow.height = 1;
            return 1;
        }
        break;
    }
    case WAY_RING:
        for (i = 0; i < 4; i++) {
            Puff *puff;

            puff = TaskStart(PuffRingStart, kind, id, 0);
            if (puff != NULL) {
                FILL_PUFF();
                puff->u.ring.angle = i << 11;
                puff->u.ring.radius = 0;
            }
        }
        return 1;
    case WAY_SPIN: {
        Puff *puff;

        puff = TaskStart(PuffSpinStart, kind, id, 0);
        if (puff != NULL) {
            FILL_PUFF();
            puff->u.spin.size = 0;
            return 1;
        }
    }
    case WAY_SINK: {
        Puff *puff;

        puff = TaskStart(PuffSinkStart, kind, id, 0);
        if (puff != NULL) {
            FILL_PUFF();
            puff->u.sink.height = 0;
            return 1;
        }
        break;
    }
    case WAY_FADE: {
        Puff *puff;

        puff = TaskStart(PuffFadeStart, kind, id, 0);
        if (puff != NULL) {
            FILL_PUFF();
            return 1;
        }
    }
    case WAY_SWING: {
        Puff *puff;

        puff = TaskStart(PuffSwingStart, kind, id, 0);
        if (puff != NULL) {
            FILL_PUFF();
            return 1;
        }
        break;
    }
    }
    return 0;
}

/*
 * @routine 8000A834 PuffBase
 * WHAT IT DOES: Finds what a puff goes with.
 * HOW: The figure's first bone when asked for and there, or where the figure stands.
 * Entry: the figure, whether it is the bone. Exit: the turn and place.
 */
Xform *PuffBase(Figure *figure, s16 on_bone) {
    if (on_bone != 0 && figure->bones != NULL) {
        return figure->bones;
    }
    return &figure->place;
}

/*
 * @routine 8000A854 PuffStillStart
 * WHAT IT DOES: Starts a puff that stays as it is.
 * HOW: Loads the sheet and begins its animation.
 * Entry: the task's work. Exit: nothing.
 */
void PuffStillStart(Puff *work) {
    SpriteOpen(&work->sprite, PUFF_SHEET);
    SpritePlay(&work->sprite, ONE, work->animation, -1);
    TaskSetEnd(PuffStillEnd);
    TaskSetStep(PuffStillUpdate);
}

/*
 * @routine 8000A8B8 PuffStillUpdate
 * WHAT IT DOES: Shows a still puff until its time is up or its animation has ended.
 * HOW: Draws it at its place from the figure.
 * Entry: the task's work. Exit: nothing.
 */
void PuffStillUpdate(Puff *work) {
    Xform *base;
    s32 x;
    s32 y;
    s32 z;

    if (work->time == 0 || SpriteAdvance(&work->sprite, ONE) == 2) {
        TaskEnd();
        return;
    }
    base = PuffBase(work->figure, work->on_bone);
    x = base->t.x + work->offset.x;
    y = base->t.y + work->offset.y;
    z = base->t.z + work->offset.z;
    SpriteDraw(&work->sprite, work->view, x, y, z, work->scale, work->scale, work->roll, work->flip);
    if (work->time > 0) {
        work->time--;
    }
}

/*
 * @routine 8000A988 PuffStillEnd
 * WHAT IT DOES: Gives back a still puff's sheet.
 * HOW: Hands the sprite on.
 * Entry: the task's work. Exit: nothing.
 */
void PuffStillEnd(Puff *work) {
    SpriteClose(&work->sprite);
}

/*
 * @routine 8000A9A4 PuffGrowStart
 * WHAT IT DOES: Starts a puff that grows and shrinks.
 * HOW: Loads the sheet and begins its animation.
 * Entry: the task's work. Exit: nothing.
 */
void PuffGrowStart(Puff *work) {
    SpriteOpen(&work->sprite, PUFF_SHEET);
    SpritePlay(&work->sprite, ONE, work->animation, -1);
    TaskSetEnd(PuffGrowEnd);
    TaskSetStep(PuffGrowUpdate);
}

/*
 * @routine 8000AA08 PuffGrowUpdate
 * WHAT IT DOES: Lets a puff spring up, settle, and at its end spring up again and shrink to nothing.
 * HOW: The width grows past the size by a half, eases back and waits; when the time is up it grows by two thirds and
 *   eases to nothing. A wider picture grows more slowly. The height nears the size by a quarter of what is left in each
 *   frame, and at the end grows a little all the time.
 * Entry: the task's work. Exit: nothing.
 */
void PuffGrowUpdate(Puff *work) {
    s32 width;
    s32 limit;
    s32 last_limit;
    s32 step;
    s32 last_step;
    s32 change;
    Xform *base;
    s32 x;
    s32 y;
    s32 z;

    switch (work->state) {
    case GROW_START:
        width = SpriteWidth(&work->sprite);
        if (width <= 16) {
            work->u.grow.speed = (work->scale >> 8) * 0xB3;
            work->u.grow.ease = 0xCCCC;
        } else if (width <= 32) {
            work->u.grow.speed = (work->scale >> 8) * 0x99;
            work->u.grow.ease = 0xB333;
        } else {
            work->u.grow.speed = (work->scale >> 8) * 0x66;
            work->u.grow.ease = 0x8000;
        }
        work->state = GROW_UP;
    case GROW_UP:
        work->u.grow.width += work->u.grow.speed;
        limit = work->scale * 3 / 2;
        if (work->u.grow.width > limit) {
            work->u.grow.width = limit;
            work->state = GROW_SETTLE;
        }
        break;
    case GROW_SETTLE:
        step = MUL_FIX(work->scale - work->u.grow.width, work->u.grow.ease);
        if (step == 0) {
            work->u.grow.width = work->scale;
            work->state = GROW_STAY;
        } else {
            work->u.grow.width += step;
        }
        break;
    case GROW_STAY:
        if (work->time == 0) {
            work->state = GROW_UP_AGAIN;
        }
        break;
    case GROW_UP_AGAIN:
        work->u.grow.width += work->u.grow.speed;
        last_limit = work->scale * 5 / 3;
        if (work->u.grow.width > last_limit) {
            work->u.grow.width = last_limit;
            work->state = GROW_SHRINK;
        }
        break;
    case GROW_SHRINK:
        last_step = MUL_FIX(0 - work->u.grow.width, work->u.grow.ease);
        if (last_step == 0) {
            TaskEnd();
            return;
        }
        work->u.grow.width += last_step;
        break;
    }
    if (work->time != 0) {
        change = (work->scale - work->u.grow.height) / 4;
        if (change != 0) {
            work->u.grow.height += change;
        } else {
            work->u.grow.height = work->scale;
        }
    } else {
        work->u.grow.height += work->scale / 48;
    }
    if (SpriteAdvance(&work->sprite, ONE) == 2) {
        TaskEnd();
        return;
    }
    base = PuffBase(work->figure, work->on_bone);
    x = base->t.x + work->offset.x;
    y = base->t.y + work->offset.y;
    z = base->t.z + work->offset.z;
    SpriteDraw(&work->sprite, work->view, x, y, z, work->u.grow.width, work->u.grow.height, work->roll, work->flip);
    if (work->time > 0) {
        work->time--;
    }
}

/*
 * @routine 8000AD08 PuffGrowEnd
 * WHAT IT DOES: Gives back the sheet of a puff that grew.
 * HOW: Hands the sprite on.
 * Entry: the task's work. Exit: nothing.
 */
void PuffGrowEnd(Puff *work) {
    SpriteClose(&work->sprite);
}

/*
 * @routine 8000AD24 PuffRingStart
 * WHAT IT DOES: Starts one of the four puffs of a ring.
 * HOW: Loads the sheet and begins its animation.
 * Entry: the task's work. Exit: nothing.
 */
void PuffRingStart(Puff *work) {
    SpriteOpen(&work->sprite, PUFF_SHEET);
    SpritePlay(&work->sprite, ONE, work->animation, -1);
    TaskSetEnd(PuffRingEnd);
    TaskSetStep(PuffRingUpdate);
}

/*
 * @routine 8000AD88 PuffRingUpdate
 * WHAT IT DOES: Moves one of four puffs round in a ring.
 * HOW: The ring opens by a quarter of what is left in each frame and closes at the end, when the puffs shrink with it. While it is
 *   open they bob up and down three times a round.
 * Entry: the task's work. Exit: nothing.
 */
void PuffRingUpdate(Puff *work) {
    Xform *base;
    s32 size;
    s32 full;
    s32 bob;
    s32 x;
    s32 y;
    s32 z;
    s32 dx;
    s32 dy;
    s32 dz;
    s32 step;

    size = work->scale;
    full = (work->scale >> 8) * 0x999;
    bob = (work->scale >> 8) * 0xF5;
    if (SpriteAdvance(&work->sprite, ONE) == 2) {
        TaskEnd();
        return;
    }
    base = PuffBase(work->figure, work->on_bone);
    x = base->t.x + work->offset.x;
    y = base->t.y + work->offset.y;
    z = base->t.z + work->offset.z;
    work->u.ring.angle = (work->u.ring.angle - 0xAA) & 0x1FFF;
    dx = MUL_FIX(work->u.ring.radius, Sine(work->u.ring.angle) << 3);
    dy = MUL_FIX(bob, Sine(work->u.ring.angle * 3) << 3);
    dz = MUL_FIX(work->u.ring.radius, Cosine(work->u.ring.angle) << 3);
    switch (work->state) {
    case 0:
        step = (full - work->u.ring.radius) / 4;
        if (step != 0) {
            work->u.ring.radius += step;
        } else {
            work->u.ring.radius = full;
            work->state = 1;
        }
        break;
    case 1:
        if (work->time == 0) {
            work->state = 2;
        }
        break;
    case 2:
        dy = 0;
        step = (0 - full) / 10;
        if (work->u.ring.radius <= 0) {
            TaskEnd();
            return;
        }
        size = work->scale * (work->u.ring.radius >> 8) / (full >> 8);
        work->u.ring.radius += step;
        break;
    }
    SpriteDraw(&work->sprite, work->view, x + dx, y + dy, z + dz, size, size, work->roll, work->flip);
    if (work->time > 0) {
        work->time--;
    }
}

/*
 * @routine 8000B028 PuffRingEnd
 * WHAT IT DOES: Gives back the sheet of a puff of a ring.
 * HOW: Hands the sprite on.
 * Entry: the task's work. Exit: nothing.
 */
void PuffRingEnd(Puff *work) {
    SpriteClose(&work->sprite);
}

/*
 * @routine 8000B044 PuffSpinStart
 * WHAT IT DOES: Starts a puff that spins.
 * HOW: Loads the sheet and begins its animation.
 * Entry: the task's work. Exit: nothing.
 */
void PuffSpinStart(Puff *work) {
    SpriteOpen(&work->sprite, PUFF_SHEET);
    SpritePlay(&work->sprite, ONE, work->animation, -1);
    TaskSetEnd(PuffSpinEnd);
    TaskSetStep(PuffSpinUpdate);
}

/*
 * @routine 8000B0A8 PuffSpinUpdate
 * WHAT IT DOES: Lets a puff grow to its full size and shrink away while it spins.
 * HOW: It grows by a fixed step and shrinks by 0.3 of what is left. The size and time it was made with are not used.
 * Entry: the task's work. Exit: nothing.
 */
void PuffSpinUpdate(Puff *work) {
    Xform *base;
    s32 x;
    s32 y;
    s32 z;

    work->roll -= 0x155;
    switch (work->state) {
    case 0:
        work->u.spin.size += 0x4CCC;
        if (work->u.spin.size > ONE) {
            work->state = 1;
        }
        break;
    case 1:
        work->u.spin.size += (-work->u.spin.size >> 8) * 0x4C;
        if (work->u.spin.size <= 0) {
            TaskEnd();
            return;
        }
        break;
    }
    base = PuffBase(work->figure, work->on_bone);
    x = base->t.x + work->offset.x;
    y = base->t.y + work->offset.y;
    z = base->t.z + work->offset.z;
    SpriteDraw(&work->sprite, work->view, x, y, z, work->u.spin.size, work->u.spin.size, work->roll, work->flip);
}

/*
 * @routine 8000B1B0 PuffSpinEnd
 * WHAT IT DOES: Gives back the sheet of a puff that spun.
 * HOW: Hands the sprite on.
 * Entry: the task's work. Exit: nothing.
 */
void PuffSpinEnd(Puff *work) {
    SpriteClose(&work->sprite);
}

/*
 * @routine 8000B1CC PuffSinkStart
 * WHAT IT DOES: Starts a puff that sinks.
 * HOW: Loads the sheet and begins its animation.
 * Entry: the task's work. Exit: nothing.
 */
void PuffSinkStart(Puff *work) {
    SpriteOpen(&work->sprite, PUFF_SHEET);
    SpritePlay(&work->sprite, ONE, work->animation, -1);
    TaskSetEnd(PuffSinkEnd);
    TaskSetStep(PuffSinkUpdate);
}

/*
 * @routine 8000B230 PuffSinkUpdate
 * WHAT IT DOES: Lets a puff sink a little, stay for its time and shrink away.
 * HOW: The size loses a quarter in each frame at the end. The animation is not moved on.
 * Entry: the task's work. Exit: nothing.
 */
void PuffSinkUpdate(Puff *work) {
    Xform *base;
    s32 x;
    s32 y;
    s32 z;
    s32 step;

    switch (work->state) {
    case 0:
        work->u.sink.height -= 0x51EB;
        if ((work->u.sink.height < 0 ? -work->u.sink.height : work->u.sink.height) > 0x66666) {
            work->state = 1;
        }
        break;
    case 1:
        if (work->time == 0) {
            work->state = 2;
        } else {
            work->time--;
        }
        break;
    case 2:
        step = -work->scale / 4;
        work->scale += step;
        if (step == 0) {
            TaskEnd();
            return;
        }
        break;
    }
    base = PuffBase(work->figure, work->on_bone);
    x = base->t.x + work->offset.x;
    y = base->t.y + work->offset.y + work->u.sink.height;
    z = base->t.z + work->offset.z;
    SpriteDraw(&work->sprite, work->view, x, y, z, work->scale, work->scale, work->roll, work->flip);
}

/*
 * @routine 8000B370 PuffSinkEnd
 * WHAT IT DOES: Gives back the sheet of a puff that sank.
 * HOW: Hands the sprite on.
 * Entry: the task's work. Exit: nothing.
 */
void PuffSinkEnd(Puff *work) {
    SpriteClose(&work->sprite);
}

/*
 * @routine 8000B38C PuffFadeStart
 * WHAT IT DOES: Starts a puff that stretches and fades.
 * HOW: Loads the sheet, begins its animation; flat, at the figure and fully seen.
 * Entry: the task's work. Exit: nothing.
 */
void PuffFadeStart(Puff *work) {
    SpriteOpen(&work->sprite, PUFF_SHEET);
    SpritePlay(&work->sprite, ONE, work->animation, -1);
    work->scale = 0;
    work->u.fade.height = 0;
    work->u.fade.alpha = FULL_ALPHA;
    TaskSetEnd(PuffFadeEnd);
    TaskSetStep(PuffFadeUpdate);
}

/*
 * @routine 8000B400 PuffFadeUpdate
 * WHAT IT DOES: Lets a puff sink and stretch to its full height, and fades it in its last frames.
 * HOW: The width is always full. It fades while fewer than eight frames are left.
 * Entry: the task's work. Exit: nothing.
 */
void PuffFadeUpdate(Puff *work) {
    Xform *base;
    s32 x;
    s32 y;
    s32 z;

    if (work->time < 0) {
        TaskEnd();
        return;
    }
    if (work->time < 8 && work->u.fade.alpha > 0x20) {
        work->u.fade.alpha -= 0x20;
    }
    work->time--;
    if (work->state == 0) {
        work->u.fade.height -= 0x6A7E;
        work->scale += 0xCCC;
        if (work->scale >= ONE) {
            work->scale = ONE;
            work->state = 1;
        }
    }
    base = PuffBase(work->figure, work->on_bone);
    x = base->t.x + work->offset.x;
    y = base->t.y + work->offset.y + work->u.fade.height;
    z = base->t.z + work->offset.z;
    SpriteDrawFaded(&work->sprite, work->view, x, y, z, ONE, work->scale, work->roll, work->flip, work->u.fade.alpha);
}

/*
 * @routine 8000B510 PuffFadeEnd
 * WHAT IT DOES: Gives back the sheet of a puff that faded.
 * HOW: Hands the sprite on.
 * Entry: the task's work. Exit: nothing.
 */
void PuffFadeEnd(Puff *work) {
    SpriteClose(&work->sprite);
}

/*
 * @routine 8000B52C PuffSwingStart
 * WHAT IT DOES: Starts a puff that swings up and down.
 * HOW: Loads the sheet and begins its animation.
 * Entry: the task's work. Exit: nothing.
 */
void PuffSwingStart(Puff *work) {
    TaskSetEnd(PuffSwingEnd);
    SpriteOpen(&work->sprite, PUFF_SHEET);
    SpritePlay(&work->sprite, ONE, work->animation, -1);
    work->u.swing.height = 0;
    work->u.swing.angle = 0;
    TaskSetStep(PuffSwingUpdate);
}

/*
 * @routine 8000B598 PuffSwingUpdate
 * WHAT IT DOES: Swings a puff up and down for its time.
 * HOW: The height is the sine of an angle that goes on in each frame.
 * Entry: the task's work. Exit: nothing.
 */
void PuffSwingUpdate(Puff *work) {
    Xform *base;
    s32 x;
    s32 y;
    s32 z;

    if (work->time < 0) {
        TaskEnd();
        return;
    }
    work->time--;
    work->u.swing.height = (Sine(work->u.swing.angle) << 3 >> 8) * 0x28F;
    work->u.swing.angle += 0x111;
    base = PuffBase(work->figure, work->on_bone);
    x = base->t.x + work->offset.x;
    y = base->t.y + work->offset.y + work->u.swing.height;
    z = base->t.z + work->offset.z;
    SpriteDrawFaded(&work->sprite, work->view, x, y, z, ONE, work->scale, work->roll, work->flip, FULL_ALPHA);
}

/*
 * @routine 8000B684 PuffSwingEnd
 * WHAT IT DOES: Gives back the sheet of a puff that swung.
 * HOW: Hands the sprite on.
 * Entry: the task's work. Exit: nothing.
 */
void PuffSwingEnd(Puff *work) {
    SpriteClose(&work->sprite);
}
