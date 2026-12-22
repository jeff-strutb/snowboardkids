/* The places the menus' and scenes' actors stand in (a town, a mountain, a
 * beach): the ground and sky models, their light, and the small things that
 * move in them. */
#include "sbk2.h"

#define ONE 0x10000

typedef struct View {
    u8 pad00[0x16];
    /* 0x16 */ u16 number;
    u8 pad18[0xC2];
    /* 0xDA */ u16 id;
} View;

/* A model's display lists, by the order they are drawn in. */
typedef struct ModelLists {
    s32 unk0;
    void *solid;
    void *clear;
    void *over;
} ModelLists;

typedef struct ModelPart {
    /* 0x00 */ Xform at;
    /* 0x20 */ ModelLists *lists;
    /* 0x24 */ void *display;
    /* 0x28 */ void *texture;
    /* 0x2C */ void *palette;
    /* 0x30 */ void *matrix;
    /* 0x34 */ u8 pad34[7];
    /* 0x3B */ u8 alpha;
} ModelPart; /* 0x3C */

/* A model whose texture slides over it. */
typedef struct SlidingPart {
    /* 0x00 */ ModelPart part;
    /* 0x3C */ void *pictures;
    /* 0x40 */ s32 pad40;
    /* 0x44 */ s16 s;
    /* 0x46 */ s16 t;
    /* 0x48 */ s16 step_s;
    /* 0x4A */ s16 step_t;
    /* 0x4C */ s16 picture;
    /* 0x4E */ s16 is_8bit;
    /* 0x50 */ s16 palette;
} SlidingPart;

typedef struct Sprite {
    void *pictures;
    s16 kind;
    u8 unk6;
    u8 pad07[0x45];
} Sprite; /* 0x4C */

typedef struct Light {
    u8 color[4];
    s8 dir[4];
} Light;

/* A thing that moves in a place. What kind, step and limit mean is up to its
 * routine. */
typedef struct PlaceThing {
    /* 0x00 */ void (*update)();
    /* 0x04 */ ModelLists *lists;
    /* 0x08 */ s32 x;
    /* 0x0C */ s32 y;
    /* 0x10 */ s32 z;
    /* 0x14 */ s32 kind;
    /* 0x18 */ s32 step;
    /* 0x1C */ s32 limit;
    /* 0x20 */ s32 pad20;
} PlaceThing; /* 0x24 */

typedef struct PlaceKind {
    /* 0x00 */ char name[8];
    /* 0x08 */ s32 display_rom;
    /* 0x0C */ s32 display_end;
    /* 0x10 */ s32 texture_rom;
    /* 0x14 */ s32 texture_end;
    /* 0x18 */ s32 texture_size;
    /* 0x1C */ ModelLists *ground;
    /* 0x20 */ s32 pad20;
    /* 0x24 */ ModelLists *sky;
    /* 0x28 */ s32 pad28;
    /* 0x2C */ PlaceThing *things;
    /* 0x30 */ s16 thing_count;
    /* 0x32 */ u16 has_model;
    /* 0x34 */ u8 light[4];
    /* 0x38 */ u8 ambient[4];
} PlaceKind; /* 0x3C */

typedef struct Place {
    /* 0x00 */ View *view;
    /* 0x04 */ void *display;
    /* 0x08 */ void *texture;
    /* 0x0C */ ModelPart ground;
    /* 0x48 */ ModelPart sky;
    /* 0x84 */ s16 kind;
    /* 0x86 */ s8 ended;
    /* 0x87 */ s8 shown;
} Place; /* 0x88 */

/* the tasks */
typedef struct ModelThing {
    /* 0x00 */ Place *place;
    /* 0x04 */ s8 index;
    /* 0x05 */ s8 state;
    /* 0x08 */ ModelPart part;
    /* 0x44 */ s16 angle;
} ModelThing;

typedef struct SlidingThing {
    /* 0x00 */ Place *place;
    /* 0x04 */ s8 index;
    /* 0x05 */ s8 state;
    /* 0x08 */ SlidingPart slide;
} SlidingThing;

typedef struct SpriteThing {
    /* 0x00 */ Place *place;
    /* 0x04 */ s8 index;
    /* 0x05 */ s8 state;
    /* 0x08 */ Sprite sprite;
    /* 0x54 */ s16 wait;
} SpriteThing;

typedef struct Puff {
    /* 0x00 */ Place *place;
    /* 0x04 */ s8 index;
    /* 0x05 */ s8 state;
    /* 0x08 */ Sprite sprite;
    /* 0x54 */ Vec3i at;
    /* 0x60 */ s32 size;
} Puff;

extern PlaceKind place_kinds[];
extern s32 place_puff_sizes[4]; /* the sizes of a puff */
extern Xform identity_matrix;  /* no turn, at the origin */

void *TaskStart();
void TaskSetStep();
void TaskSetEnd();
void TaskEnd(void);
u8 RandomNext(void);
void SpriteOpen(Sprite *sprite, s16 kind);
void *SpriteSheetLoad(s16 kind);
void SpriteClose(Sprite *sprite);
void SpritePlay(Sprite *sprite, s32 speed, s16 row, s16 times);
s32 SpriteAdvance(Sprite *sprite, s32 speed);
void SpriteDraw(Sprite *sprite, u16 view, s32 x, s32 y, s32 z, s32 wide, s32 high, s16 angle, u8 flip);
void SlidingAdd(u16 view, SlidingPart *part);
void FullModelShow(u16 view, ModelPart *part);
void ModelShow(u16 view, ModelPart *part);
void TurnY(Xform *to, u16 angle);
void TurnZ(Xform *to, u16 angle);
void XformJoin(Xform *a, Xform *b, Xform *to);
void PointThroughXform(Vec3i *v, Xform *by, Vec3i *to);
void ViewGroupSetLights(u16 view, s32 count, Light *lights, u8 *ambient);

void PlaceDrawModel(Place *place, ModelPart *part);
void PlaceSpinnerUpdate();
void PlaceSpinnerEnd();
void PlaceSwingUpdate();
void PlaceSwingEnd();
void PlacePictureUpdate();
void PlacePictureEnd();
void PlaceStillUpdate();
void PlaceStillEnd();
void PlaceSlidingUpdate();
void PlaceSlidingEnd();
void PlacePuffSourceUpdate();
void PlacePuffSourceEnd();
void PlacePuffStart();
void PlacePuffUpdate();
void PlacePuffEnd();

/*
 * @routine 80000450 PlaceShow
 * WHAT IT DOES: Shows a place or hides it.
 * HOW: Sets its mark.
 * Entry: the place, 1 or 0. Exit: nothing.
 */
void PlaceShow(Place *place, s8 shown) {
    place->shown = shown;
}

/*
 * @routine 80000458 PlaceKindCount
 * WHAT IT DOES: Tells how many kinds of place there are. Nothing is known to reach it.
 * HOW: A constant; the table's last one, OPENING, has no model.
 * Entry: nothing. Exit: 14.
 */
s32 PlaceKindCount(void) {
    return 14;
}

/*
 * @routine 80000460 PlaceLight
 * WHAT IT DOES: Lights a view as its place asks.
 * HOW: Three lights of the place's colour: a full one, one at a quarter of its brightness and one at half, both without colour. The table gives the ambient light.
 * Entry: the place, room for the lights, room for the ambient colour. Exit: both filled.
 */
void PlaceLight(Place *place, Light *lights, u8 *ambient) {
    PlaceKind *kind;
    s32 mean;
    s32 quarter;
    s32 half;

    kind = &place_kinds[place->kind];
    mean = (kind->light[0] + kind->light[1] + kind->light[2]) / 3;
    half = mean / 2;
    quarter = mean / 4;
    lights[0].dir[0] = 0;
    lights[0].dir[1] = 0x7F;
    lights[0].dir[2] = 0x7F;
    lights[0].color[0] = kind->light[0];
    lights[0].color[1] = kind->light[1];
    lights[0].color[2] = kind->light[2];
    lights[1].color[0] = quarter;
    lights[1].color[1] = quarter;
    lights[1].color[2] = quarter;
    lights[1].dir[0] = 0x7F;
    lights[1].dir[1] = 0x7F;
    lights[1].dir[2] = 0;
    lights[2].dir[0] = -0x7F;
    lights[2].dir[1] = 0x7F;
    lights[2].dir[2] = 0;
    lights[2].color[0] = half;
    lights[2].color[1] = half;
    lights[2].color[2] = half;
    ambient[0] = kind->ambient[0];
    ambient[1] = kind->ambient[1];
    ambient[2] = kind->ambient[2];
    ViewGroupSetLights(place->view->id, 3, lights, ambient);
}

/*
 * @routine 8000056C PlaceOpen
 * WHAT IT DOES: Sets a place up: loads its models and makes the tasks of the things that move in it.
 * HOW: Ground and sky share the loaded files. A kind whose mark is not 0xFFFF gets no model; no kind in the table is like that.
 * Entry: the place, its kind, the view it is drawn in. Exit: 0, or 1 when it got no model.
 */
s32 PlaceOpen(Place *place, s16 which, View *view) {
    PlaceKind *kind;
    ModelThing *thing;
    s32 i;

    kind = &place_kinds[which];
    place->kind = which;
    place->shown = 1;
    place->view = view;
    place->ended = 0;
    if (kind->has_model == 0xFFFF) {
        place->display = LoadPlain(kind->display_rom, kind->display_end);
        place->texture = LoadPacked(kind->texture_rom, kind->texture_end, kind->texture_size);
        place->ground.at = identity_matrix;
        place->ground.display = place->display;
        place->ground.texture = place->texture;
        place->ground.palette = NULL;
        place->ground.lists = kind->ground;
        if (kind->sky != NULL) {
            place->sky.at = identity_matrix;
            place->sky.display = place->display;
            place->sky.texture = place->texture;
            place->sky.lists = kind->sky;
        } else {
            place->sky.lists = NULL;
            place->sky.texture = NULL;
            place->sky.display = NULL;
        }
        place->sky.palette = NULL;
        for (i = 0; i < kind->thing_count; i++) {
            thing = TaskStart(kind->things[i].update, 0, 0, 200);
            if (thing != NULL) {
                thing->place = place;
                thing->index = i;
                thing->state = 0;
            }
        }
    } else {
        place->display = NULL;
        place->texture = NULL;
        place->ground.display = NULL;
        place->ground.texture = NULL;
        place->ground.palette = NULL;
        place->ground.lists = NULL;
        place->sky.display = NULL;
        place->sky.texture = NULL;
        place->sky.lists = NULL;
        place->sky.palette = NULL;
        return 1;
    }
    return 0;
}

/*
 * @routine 80000710 PlaceClose
 * WHAT IT DOES: Gives a place's memory back and ends the things in it.
 * HOW: Frees both files; the tasks see the mark and end themselves.
 * Entry: the place. Exit: nothing.
 */
void PlaceClose(Place *place) {
    if (place->display != NULL) {
        place->texture = BlockFree(place->texture);
        place->display = BlockFree(place->display);
    }
    place->ended = 1;
}

/*
 * @routine 80000760 PlaceDraw
 * WHAT IT DOES: Draws a place's ground and sky.
 * HOW: Asks for each in the place's view, if it is loaded and the place is shown.
 * Entry: the place. Exit: nothing.
 */
void PlaceDraw(Place *place) {
    if (place->shown) {
        if (place->ground.display != NULL) {
            ModelShow(place->view->number, &place->ground);
        }
        if (place->sky.display != NULL) {
            FullModelShow(place->view->number, &place->sky);
        }
    }
}

/*
 * @routine 800007C4 PlaceDrawModel
 * WHAT IT DOES: Draws a model that stands in a place.
 * HOW: Asks for it in the place's view, if the place is shown.
 * Entry: the place, the model. Exit: nothing.
 */
void PlaceDrawModel(Place *place, ModelPart *part) {
    if (place->shown) {
        ModelShow(place->view->number, part);
    }
}

/*
 * @routine 800007F0 PlaceSpinnerStart
 * WHAT IT DOES: Starts a thing in the town that turns round and round.
 * HOW: Takes its model and spot from the place's table and loads the place's files for itself.
 * Entry: the task. Exit: nothing.
 */
void PlaceSpinnerStart(ModelThing *t) {
    PlaceKind *kind;
    PlaceThing *thing;

    kind = &place_kinds[t->place->kind];
    thing = &kind->things[t->index];
    TaskSetEnd(PlaceSpinnerEnd);
    t->part.at = identity_matrix;
    t->part.display = LoadPlain(kind->display_rom, kind->display_end);
    t->part.texture = LoadPacked(kind->texture_rom, kind->texture_end, kind->texture_size);
    t->part.palette = NULL;
    t->part.lists = thing->lists;
    t->part.at.t.x = thing->x;
    t->part.at.t.y = thing->y;
    t->part.at.t.z = thing->z;
    t->angle = 0;
    TaskSetStep(PlaceSpinnerUpdate);
}

/*
 * @routine 800008D0 PlaceSpinnerUpdate
 * WHAT IT DOES: Turns such a thing and draws it, until its place ends.
 * HOW: The table gives the angle it turns by in a frame.
 * Entry: the task. Exit: nothing.
 */
void PlaceSpinnerUpdate(ModelThing *t) {
    PlaceThing *thing;

    thing = &place_kinds[t->place->kind].things[t->index];
    if (t->place->ended) {
        TaskEnd();
    }
    t->angle += thing->kind;
    TurnY(&t->part.at, t->angle);
    PlaceDrawModel(t->place, &t->part);
}

/*
 * @routine 80000968 PlaceSpinnerEnd
 * WHAT IT DOES: Gives back the memory of a thing that turned.
 * HOW: Frees both files.
 * Entry: the task. Exit: nothing.
 */
void PlaceSpinnerEnd(ModelThing *t) {
    t->part.texture = BlockFree(t->part.texture);
    t->part.display = BlockFree(t->part.display);
}

/*
 * @routine 800009A0 PlaceSwingStart
 * WHAT IT DOES: Starts a thing in the town that swings to and fro, as a sign does.
 * HOW: As PlaceSpinnerStart; its spot is set when it is drawn.
 * Entry: the task. Exit: nothing.
 */
void PlaceSwingStart(ModelThing *t) {
    PlaceKind *kind;
    PlaceThing *thing;

    kind = &place_kinds[t->place->kind];
    thing = &kind->things[t->index];
    TaskSetEnd(PlaceSwingEnd);
    t->part.at = identity_matrix;
    t->part.display = LoadPlain(kind->display_rom, kind->display_end);
    t->part.texture = LoadPacked(kind->texture_rom, kind->texture_end, kind->texture_size);
    t->part.palette = NULL;
    t->part.lists = thing->lists;
    t->angle = 0;
    TaskSetStep(PlaceSwingUpdate);
}

/*
 * @routine 80000A68 PlaceSwingUpdate
 * WHAT IT DOES: Swings such a thing and draws it, until its place ends.
 * HOW: State 0 swings away until the angle passes the limit, state 1 back until it passes the other one. A step below 0 starts to the other side.
 * Entry: the task. Exit: nothing.
 */
void PlaceSwingUpdate(ModelThing *t) {
    Xform facing;
    Xform swing;
    PlaceThing *thing;

    thing = &place_kinds[t->place->kind].things[t->index];
    if (t->place->ended) {
        TaskEnd();
    }
    switch (t->state) {
    case 0:
        t->angle += thing->step;
        if (thing->step > 0) {
            if (t->angle > thing->limit) {
                t->state = 1;
            }
        } else {
            if (t->angle < -thing->limit) {
                t->state = 1;
            }
        }
        break;
    case 1:
        t->angle -= thing->step;
        if (thing->step > 0) {
            if (t->angle < -thing->limit) {
                t->state = 0;
            }
        } else {
            if (t->angle > thing->limit) {
                t->state = 0;
            }
        }
        break;
    }
    TurnY(&facing, thing->kind);
    TurnZ(&swing, t->angle);
    XformJoin(&swing, &facing, &t->part.at);
    t->part.at.t.x = thing->x;
    t->part.at.t.y = thing->y;
    t->part.at.t.z = thing->z;
    PlaceDrawModel(t->place, &t->part);
}

/*
 * @routine 80000BF4 PlaceSwingEnd
 * WHAT IT DOES: Gives back the memory of a thing that swung.
 * HOW: Frees both files.
 * Entry: the task. Exit: nothing.
 */
void PlaceSwingEnd(ModelThing *t) {
    t->part.texture = BlockFree(t->part.texture);
    t->part.display = BlockFree(t->part.display);
}

/*
 * @routine 80000C2C PlacePictureStart
 * WHAT IT DOES: Starts the moving picture that stands in the mountain place.
 * HOW: Loads the sprite the place's table names.
 * Entry: the task. Exit: nothing.
 */
void PlacePictureStart(SpriteThing *t) {
    PlaceThing *thing;

    thing = &place_kinds[t->place->kind].things[t->index];
    TaskSetEnd(PlacePictureEnd);
    SpriteOpen(&t->sprite, thing->kind);
    TaskSetStep(PlacePictureUpdate);
}

/*
 * @routine 80000CAC PlacePictureUpdate
 * WHAT IT DOES: Plays that picture over and over and draws it, until its place ends.
 * HOW: State 0 starts the row the table names, state 1 steps it.
 * Entry: the task. Exit: nothing.
 */
void PlacePictureUpdate(SpriteThing *t) {
    PlaceThing *thing;

    thing = &place_kinds[t->place->kind].things[t->index];
    if (t->place->ended) {
        TaskEnd();
    }
    switch (t->state) {
    case 0:
        SpritePlay(&t->sprite, ONE, thing->step, -1);
        t->state = 1;
        break;
    case 1:
        SpriteAdvance(&t->sprite, ONE);
        break;
    }
    if (t->place->shown) {
        SpriteDraw(&t->sprite, t->place->view->number, thing->x, thing->y, thing->z, thing->limit, thing->limit, 0, 0);
    }
}

/*
 * @routine 80000DA4 PlacePictureEnd
 * WHAT IT DOES: Gives back that picture's memory.
 * HOW: Hands the sprite on.
 * Entry: the task. Exit: nothing.
 */
void PlacePictureEnd(SpriteThing *t) {
    SpriteClose(&t->sprite);
}

/*
 * @routine 80000DC0 PlaceStillStart
 * WHAT IT DOES: Starts a thing in the jungle that stands still.
 * HOW: As PlaceSwingStart, without an angle.
 * Entry: the task. Exit: nothing.
 */
void PlaceStillStart(ModelThing *t) {
    PlaceKind *kind;
    PlaceThing *thing;

    kind = &place_kinds[t->place->kind];
    thing = &kind->things[t->index];
    TaskSetEnd(PlaceStillEnd);
    t->part.at = identity_matrix;
    t->part.display = LoadPlain(kind->display_rom, kind->display_end);
    t->part.texture = LoadPacked(kind->texture_rom, kind->texture_end, kind->texture_size);
    t->part.palette = NULL;
    t->part.lists = thing->lists;
    TaskSetStep(PlaceStillUpdate);
}

/*
 * @routine 80000E84 PlaceStillUpdate
 * WHAT IT DOES: Draws such a thing, until its place ends.
 * HOW: Sets its spot from the table each time.
 * Entry: the task. Exit: nothing.
 */
void PlaceStillUpdate(ModelThing *t) {
    PlaceThing *thing;

    thing = &place_kinds[t->place->kind].things[t->index];
    if (t->place->ended) {
        TaskEnd();
    }
    t->part.at.t.x = thing->x;
    t->part.at.t.y = thing->y;
    t->part.at.t.z = thing->z;
    PlaceDrawModel(t->place, &t->part);
}

/*
 * @routine 80000F14 PlaceStillEnd
 * WHAT IT DOES: Gives back the memory of a thing that stood still.
 * HOW: Frees both files.
 * Entry: the task. Exit: nothing.
 */
void PlaceStillEnd(ModelThing *t) {
    t->part.texture = BlockFree(t->part.texture);
    t->part.display = BlockFree(t->part.display);
}

/*
 * @routine 80000F4C PlaceSlidingStart
 * WHAT IT DOES: Starts a thing in the jungle whose texture slides over it, as on running water.
 * HOW: Loads the place's files and the pictures the table names; step and limit there are the texture's speed.
 * Entry: the task. Exit: nothing.
 */
void PlaceSlidingStart(SlidingThing *t) {
    PlaceKind *kind;
    PlaceThing *thing;

    kind = &place_kinds[t->place->kind];
    thing = &kind->things[t->index];
    TaskSetEnd(PlaceSlidingEnd);
    t->slide.part.at = identity_matrix;
    t->slide.part.display = LoadPlain(kind->display_rom, kind->display_end);
    t->slide.part.texture = LoadPacked(kind->texture_rom, kind->texture_end, kind->texture_size);
    t->slide.part.palette = NULL;
    t->slide.part.lists = thing->lists;
    t->slide.pictures = SpriteSheetLoad(thing->kind);
    t->slide.s = 0;
    t->slide.t = 0;
    t->slide.step_s = thing->step;
    t->slide.step_t = thing->limit;
    t->slide.picture = 0;
    t->slide.is_8bit = 0;
    t->slide.palette = 0;
    TaskSetStep(PlaceSlidingUpdate);
}

/*
 * @routine 80001040 PlaceSlidingUpdate
 * WHAT IT DOES: Slides that texture on and draws the thing, until its place ends.
 * HOW: The texture's place wraps at 256, 64 dots.
 * Entry: the task. Exit: nothing.
 */
void PlaceSlidingUpdate(SlidingThing *t) {
    PlaceThing *thing;

    thing = &place_kinds[t->place->kind].things[t->index];
    if (t->place->ended) {
        TaskEnd();
    }
    t->slide.s += t->slide.step_s;
    t->slide.t += t->slide.step_t;
    t->slide.s &= 0xFF;
    t->slide.t &= 0xFF;
    t->slide.part.at.t.x = thing->x;
    t->slide.part.at.t.y = thing->y;
    t->slide.part.at.t.z = thing->z;
    if (t->place->shown) {
        SlidingAdd(t->place->view->number, &t->slide);
    }
}

/*
 * @routine 80001114 PlaceSlidingEnd
 * WHAT IT DOES: Gives the memory of the thing with the sliding texture back.
 * HOW: Frees the pictures and both files.
 * Entry: the task. Exit: nothing.
 */
void PlaceSlidingEnd(SlidingThing *t) {
    t->slide.pictures = BlockFree(t->slide.pictures);
    t->slide.part.texture = BlockFree(t->slide.part.texture);
    t->slide.part.display = BlockFree(t->slide.part.display);
}

/*
 * @routine 80001158 PlacePuffSourceStart
 * WHAT IT DOES: Starts the place in the jungle that puffs rise from.
 * HOW: Loads their sprite, so that it stays while puffs come and go.
 * Entry: the task. Exit: nothing.
 */
void PlacePuffSourceStart(SpriteThing *t) {
    PlaceThing *thing;

    thing = &place_kinds[t->place->kind].things[t->index];
    TaskSetEnd(PlacePuffSourceEnd);
    SpriteOpen(&t->sprite, thing->kind);
    t->wait = 0;
    TaskSetStep(PlacePuffSourceUpdate);
}

/*
 * @routine 800011DC PlacePuffSourceUpdate
 * WHAT IT DOES: Makes puffs, until its place ends.
 * HOW: One each time the wait is over. The wait is only ever set to 0, so it makes one a frame as long as there are tasks.
 * Entry: the task. Exit: nothing.
 */
void PlacePuffSourceUpdate(SpriteThing *t) {
    Puff *puff;

    if (t->place->ended) {
        TaskEnd();
    }
    if (t->wait <= 0) {
        puff = TaskStart(PlacePuffStart, 0, 0, 200);
        if (puff != NULL) {
            puff->place = t->place;
            puff->index = t->index;
            puff->state = 0;
        } else {
            t->wait = 0;
        }
    } else {
        t->wait--;
    }
}

/*
 * @routine 80001264 PlacePuffSourceEnd
 * WHAT IT DOES: Gives back the sprite of the place puffs rise from.
 * HOW: Hands the sprite on.
 * Entry: the task. Exit: nothing.
 */
void PlacePuffSourceEnd(SpriteThing *t) {
    SpriteClose(&t->sprite);
}

/*
 * @routine 80001280 PlacePuffStart
 * WHAT IT DOES: Starts a puff.
 * HOW: Picks a spot along a line of 32 units, turns that line, adds the table's place, and picks one of four sizes.
 * Entry: the task. Exit: nothing.
 */
void PlacePuffStart(Puff *t) {
    Vec3i spot;
    Xform turn;
    PlaceThing *thing;

    thing = &place_kinds[t->place->kind].things[t->index];
    turn = identity_matrix;
    TaskSetEnd(PlacePuffEnd);
    SpriteOpen(&t->sprite, thing->kind);
    spot.x = ((RandomNext() & 0x1F) - 16) << 16;
    spot.y = ((RandomNext() & 1) - 4) << 16;
    spot.z = 0;
    TurnY(&turn, 0x1D83);
    PointThroughXform(&spot, &turn, &t->at);
    t->at.x += thing->x;
    t->at.y += thing->y;
    t->at.z += thing->z;
    t->size = place_puff_sizes[RandomNext() & 3];
    TaskSetStep(PlacePuffUpdate);
}

/*
 * @routine 800013B8 PlacePuffUpdate
 * WHAT IT DOES: Plays a puff once and draws it.
 * HOW: State 0 starts the row the table names, state 1 steps it and ends the task when it is over.
 * Entry: the task. Exit: nothing.
 */
void PlacePuffUpdate(Puff *t) {
    PlaceThing *thing;

    thing = &place_kinds[t->place->kind].things[t->index];
    if (t->place->ended) {
        TaskEnd();
    }
    switch (t->state) {
    case 0:
        SpritePlay(&t->sprite, ONE, thing->step, -1);
        t->state = 1;
        break;
    case 1:
        if (SpriteAdvance(&t->sprite, ONE)) {
            TaskEnd();
            return;
        }
        break;
    }
    if (t->place->shown) {
        SpriteDraw(&t->sprite, t->place->view->number, t->at.x, t->at.y, t->at.z, t->size, t->size, 0, 0);
    }
}

/*
 * @routine 800014C8 PlacePuffEnd
 * WHAT IT DOES: Gives a puff's memory back.
 * HOW: Hands the sprite on.
 * Entry: the task. Exit: nothing.
 */
void PlacePuffEnd(Puff *t) {
    SpriteClose(&t->sprite);
}
