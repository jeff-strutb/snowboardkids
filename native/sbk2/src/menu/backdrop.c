/* The places the menus' and scenes' actors stand in (a town, a mountain, a
 * beach): the ground and sky models, their light, and the small things that
 * move in them. */
#include "sbk2.h"
#include "cutscene.h"

#define ONE 0x10000
#define HAS_MODEL 0xFFFF

/* A thing that moves in a place. What kind, step and limit mean is up to its
 * routine. */
typedef struct PlaceThing {
    /* 0x00 */ void (*update)(void *task);
    /* 0x04 */ ModelLists *lists;
    /* 0x08 */ s32 x;
    /* 0x0C */ s32 y;
    /* 0x10 */ s32 z;
    /* 0x14 */ s32 kind;
    /* 0x18 */ s32 step;
    /* 0x1C */ s32 limit;
    /* 0x20 */ s32 spare;        /* 0 for every one */
} PlaceThing; /* 0x24 */

typedef struct PlaceKind {
    /* 0x00 */ char name[8];
    /* 0x08 */ RawFile display;
    /* 0x10 */ PackedFile texture;
    /* 0x1C */ ModelLists *ground;
    /* 0x20 */ s32 ground_scale; /* 1 in 16.16; not read, nor is the sky's */
    /* 0x24 */ ModelLists *sky;
    /* 0x28 */ s32 sky_scale;
    /* 0x2C */ PlaceThing *things;
    /* 0x30 */ s16 thing_count;
    /* 0x32 */ u16 has_model;    /* HAS_MODEL, or nothing of it is loaded */
    /* 0x34 */ u8 light[4];
    /* 0x38 */ u8 ambient[4];
} PlaceKind; /* 0x3C */

/* the tasks */
typedef struct ModelThing {
    /* 0x00 */ Backdrop *place;
    /* 0x04 */ s8 index;
    /* 0x05 */ s8 state;
    /* 0x08 */ Model part;
    /* 0x44 */ s16 angle;
} ModelThing;
TASK_FITS(ModelThing);

typedef struct SlidingThing {
    /* 0x00 */ Backdrop *place;
    /* 0x04 */ s8 index;
    /* 0x05 */ s8 state;
    /* 0x08 */ SlidingPart slide;
} SlidingThing;
TASK_FITS(SlidingThing);

typedef struct SpriteThing {
    /* 0x00 */ Backdrop *place;
    /* 0x04 */ s8 index;
    /* 0x05 */ s8 state;
    /* 0x08 */ WorldSprite sprite;
    /* 0x54 */ s16 wait;
} SpriteThing;
TASK_FITS(SpriteThing);

typedef struct Puff {
    /* 0x00 */ Backdrop *place;
    /* 0x04 */ s8 index;
    /* 0x05 */ s8 state;
    /* 0x08 */ WorldSprite sprite;
    /* 0x54 */ Vec3i at;
    /* 0x60 */ s32 size;
} Puff;
TASK_FITS(Puff);

extern PlaceKind place_kinds[];
extern s32 place_puff_sizes[4]; /* the sizes of a puff */
extern s16 sprite_ways[4][2];  /* for each turn of a tile the way across, then down */
extern Gfx sprite_setup_list[]; /* sets the drawing up for sprites */

/*
 * @routine 80000450 PlaceShow
 * WHAT IT DOES: Shows a place or hides it.
 * HOW: Sets its mark.
 * Entry: the place, 1 or 0. Exit: nothing.
 */
void PlaceShow(Backdrop *place, s8 shown) {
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
void PlaceLight(Backdrop *place, LightSource *lights, u8 *ambient) {
    PlaceKind *kind;
    s32 mean;
    s32 quarter;
    s32 half;

    kind = &place_kinds[place->kind];
    mean = (kind->light[0] + kind->light[1] + kind->light[2]) / 3;
    half = mean / 2;
    quarter = mean / 4;
    lights[0].direction[0] = 0;
    lights[0].direction[1] = 0x7F;
    lights[0].direction[2] = 0x7F;
    lights[0].colour[0] = kind->light[0];
    lights[0].colour[1] = kind->light[1];
    lights[0].colour[2] = kind->light[2];
    lights[1].colour[0] = quarter;
    lights[1].colour[1] = quarter;
    lights[1].colour[2] = quarter;
    lights[1].direction[0] = 0x7F;
    lights[1].direction[1] = 0x7F;
    lights[1].direction[2] = 0;
    lights[2].direction[0] = -0x7F;
    lights[2].direction[1] = 0x7F;
    lights[2].direction[2] = 0;
    lights[2].colour[0] = half;
    lights[2].colour[1] = half;
    lights[2].colour[2] = half;
    ambient[0] = kind->ambient[0];
    ambient[1] = kind->ambient[1];
    ambient[2] = kind->ambient[2];
    ViewGroupSetLights(place->view->group, 3, lights, ambient);
}

/*
 * @routine 8000056C PlaceOpen
 * WHAT IT DOES: Sets a place up: loads its models and makes the tasks of the things that move in it.
 * HOW: Ground and sky share the loaded files. A kind whose mark is not 0xFFFF gets no model; no kind in the table is like that.
 * Entry: the place, its kind, the view it is drawn in. Exit: 0, or 1 when it got no model.
 */
s32 PlaceOpen(Backdrop *place, s16 which, View *view) {
    PlaceKind *kind;
    ModelThing *thing;
    s32 i;

    kind = &place_kinds[which];
    place->kind = which;
    place->shown = 1;
    place->view = view;
    place->ended = 0;
    if (kind->has_model == HAS_MODEL) {
        place->display = LoadPlain(kind->display.file);
        place->texture = LoadPacked(kind->texture.file);
        place->ground.at = identity_matrix;
        place->ground.shapes = place->display;
        place->ground.pictures = place->texture;
        place->ground.paint = NULL;
        place->ground.lists = kind->ground;
        if (kind->sky != NULL) {
            place->sky.at = identity_matrix;
            place->sky.shapes = place->display;
            place->sky.pictures = place->texture;
            place->sky.lists = kind->sky;
        } else {
            place->sky.lists = NULL;
            place->sky.pictures = NULL;
            place->sky.shapes = NULL;
        }
        place->sky.paint = NULL;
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
        place->ground.shapes = NULL;
        place->ground.pictures = NULL;
        place->ground.paint = NULL;
        place->ground.lists = NULL;
        place->sky.shapes = NULL;
        place->sky.pictures = NULL;
        place->sky.lists = NULL;
        place->sky.paint = NULL;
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
void PlaceClose(Backdrop *place) {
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
void PlaceDraw(Backdrop *place) {
    if (place->shown) {
        if (place->ground.shapes != NULL) {
            ModelShow(place->view->number, &place->ground);
        }
        if (place->sky.shapes != NULL) {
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
void PlaceDrawModel(Backdrop *place, Model *part) {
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
    t->part.shapes = LoadPlain(kind->display.file);
    t->part.pictures = LoadPacked(kind->texture.file);
    t->part.paint = NULL;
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
 * HOW: The table gives the angle it turns by in a step.
 * Entry: the task. Exit: nothing.
 */
void PlaceSpinnerUpdate(ModelThing *t) {
    PlaceThing *thing;

    thing = &place_kinds[t->place->kind].things[t->index];
    if (t->place->ended) {
        TaskEnd();
    }
    t->angle += TickPart(thing->kind);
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
    t->part.pictures = BlockFree(t->part.pictures);
    t->part.shapes = BlockFree(t->part.shapes);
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
    t->part.shapes = LoadPlain(kind->display.file);
    t->part.pictures = LoadPacked(kind->texture.file);
    t->part.paint = NULL;
    t->part.lists = thing->lists;
    t->angle = 0;
    TaskSetStep(PlaceSwingUpdate);
}

/*
 * @routine 80000A68 PlaceSwingUpdate
 * WHAT IT DOES: Swings such a thing and draws it, until its place ends.
 * HOW: State 0 swings away until the angle passes the limit, state 1 back until it passes the other one; which is looked at once a step. A step below 0 starts to the other side.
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
        t->angle += TickPart(thing->step);
        if (!TickLast()) {
            break;
        }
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
        t->angle -= TickPart(thing->step);
        if (!TickLast()) {
            break;
        }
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
    t->part.pictures = BlockFree(t->part.pictures);
    t->part.shapes = BlockFree(t->part.shapes);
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
        if (TickWhole()) {
            SpriteAdvance(&t->sprite, ONE);
        }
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
    t->part.shapes = LoadPlain(kind->display.file);
    t->part.pictures = LoadPacked(kind->texture.file);
    t->part.paint = NULL;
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
    t->part.pictures = BlockFree(t->part.pictures);
    t->part.shapes = BlockFree(t->part.shapes);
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
    t->slide.part.shapes = LoadPlain(kind->display.file);
    t->slide.part.pictures = LoadPacked(kind->texture.file);
    t->slide.part.paint = NULL;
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
    t->slide.s += TickPart(t->slide.step_s);
    t->slide.t += TickPart(t->slide.step_t);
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
    t->slide.part.pictures = BlockFree(t->slide.part.pictures);
    t->slide.part.shapes = BlockFree(t->slide.part.shapes);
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
 * HOW: One each time the wait is over. The wait is only ever set to 0, so it makes one a step as long as there are tasks.
 * Entry: the task. Exit: nothing.
 */
void PlacePuffSourceUpdate(SpriteThing *t) {
    Puff *puff;

    if (t->place->ended) {
        TaskEnd();
    }
    if (!TickWhole()) {
        return;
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
        if (!TickWhole()) {
            return;
        }
        SpritePlay(&t->sprite, ONE, thing->step, -1);
        t->state = 1;
        break;
    case 1:
        if (TickWhole() && SpriteAdvance(&t->sprite, ONE)) {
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

/* a / b, rounded down for a below 0 too */
static s32 DivideDown(s32 a, s32 b) {
    return a >= 0 ? a / b : -((b - 1 - a) / b);
}

/* One of the ways a tile is cut and turned, across or down. */
typedef struct TileSpan {
    s32 from;                   /* on the screen */
    s32 to;
    s32 texel;                  /* the first that is read */
    s32 step;                   /* 1 or -1 */
} TileSpan;

/* Where a tile lies in one copy of the map, and how it is read there. A mirrored copy shows it from its other end. */
static TileSpan TileSpanFind(s32 copy_at, s32 length, s32 tile_at, s32 tile_length, s32 way, s32 mirrored) {
    TileSpan span;
    s32 shown;
    s32 first;

    shown = length - tile_at < tile_length ? length - tile_at : tile_length;
    if (mirrored) {
        span.from = copy_at + length - tile_at - shown;
        first = shown - 1;
    } else {
        span.from = copy_at + tile_at;
        first = 0;
    }
    span.to = span.from + shown;
    span.texel = way < 0 ? tile_length - 1 - first : first;
    span.step = mirrored ? -way : way;
    return span;
}

/*
 * WHAT IT DOES: Draws one copy of a tile map, all of it.
 * HOW: Tile by tile; one that sticks out at the right or the lower end is cut there. The view cuts the rest.
 * Entry: the map, the copy's left upper corner on the screen, the map's size in dots, 1 to mirror it across, 1 down. Exit: nothing.
 */
static void TilesCopy(const TileMap *map, s32 left, s32 top, s32 width, s32 height, s32 mirror_x, s32 mirror_y) {
    const TileMapFile *file;
    const Tile *tile;
    TileSpan across;
    TileSpan down;
    s32 number;
    s32 loaded;
    s32 column;
    s32 row;

    file = map->file;
    loaded = -1;
    for (row = 0; row * map->tile_height < height; row++) {
        for (column = 0; column * map->tile_width < width; column++) {
            number = file->map[column + row * map->columns];
            if (number == 0) {
                continue;
            }
            tile = &file->tiles[number];
            across = TileSpanFind(left, width, column * map->tile_width, map->tile_width, sprite_ways[tile->turn][0], mirror_x);
            down = TileSpanFind(top, height, row * map->tile_height, map->tile_height, sprite_ways[tile->turn][1], mirror_y);
            if (tile->palette != loaded) {
                loaded = tile->palette;
                if (map->full_palette == 0) {
                    gDPLoadTLUT_pal16(draw_list_end++, 0, &file->palettes[loaded]);
                } else {
                    gDPLoadTLUT_pal256(draw_list_end++, &file->palettes[loaded]);
                }
            }
            if (map->full_palette == 0) {
                gDPLoadTextureTile_4b(draw_list_end++, file->pictures[tile->picture - 1], G_IM_FMT_CI, map->tile_width, map->tile_height, 0, 0,
                                      map->tile_width - 1, map->tile_height - 1, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
            } else {
                gDPLoadTextureTile_8b(draw_list_end++, file->pictures[tile->picture - 1], G_IM_FMT_CI, map->tile_width, map->tile_height, 0, 0,
                                      map->tile_width - 1, map->tile_height - 1, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
            }
            gSPTextureRectangle(draw_list_end++, across.from << 2, down.from << 2, across.to << 2, down.to << 2, 0,
                                across.texel << 5, down.texel << 5, across.step << 10, down.step << 10);
        }
    }
}

/*
 * WHAT IT DOES: Draws a tile map over the whole of the running view, whatever the window's shape.
 * HOW: Copies of it side by side, as many as reach the edges. For one that slides there is a tile more at each side:
 *   between two ticks they move together, as the map does.
 * Entry: the map, how much of it is one copy, in dots, 1 to mirror every other copy. Exit: nothing.
 */
static void TilesCover(const TileMap *map, s32 width, s32 height, s32 mirrored) {
    s32 left;
    s32 top;
    s32 margin;
    s32 last_x;
    s32 last_y;
    s32 x;
    s32 y;

    left = map->window_x - map->x;
    top = map->window_y - map->y;
    margin = mirrored ? 0 : map->tile_width;
    last_x = DivideDown(clip_edges.right + margin - left, width);
    last_y = DivideDown(clip_edges.bottom + margin - top, height);
    gSPDisplayList(draw_list_end++, sprite_setup_list);
    gxTilesOf(draw_list_end++, map, 0, left, top, mirrored ? 0 : width, mirrored ? 0 : height);
    for (y = DivideDown(clip_edges.top - margin - top, height); y <= last_y; y++) {
        for (x = DivideDown(clip_edges.left - margin - left, width); x <= last_x; x++) {
            TilesCopy(map, left + x * width, top + y * height, width, height, mirrored && (x & 1), mirrored && (y & 1));
        }
    }
    drawn_last = -1;
}

/* whether the view that is drawn shows more than the console's screen */
static s32 WindowReachesFurther(void) {
    return clip_edges.left < 0 || clip_edges.top < 0 || clip_edges.right > 320 || clip_edges.bottom > 240;
}

#define NET_COLUMNS 21          /* a point every 16 dots */
#define NET_INSIDE 6            /* the rows before the one at the edge, */
#define NET_OUTSIDE 8           /* those after it until all is one colour, */
#define NET_ROWS (NET_INSIDE + 1 + NET_OUTSIDE + 1) /* and the last at the window's end */
#define NET_AROUND 64           /* a point's colour is the picture's this far to both sides, */
#define NET_DEPTH 16            /* and this far in from the edge */
#define NET_INTO 36             /* so far into the picture it is seen */
#define NET_EVEN 70             /* so far out it has become one colour */

/* From 0 to 1 without a corner at either end. */
static f32 Eased(f32 part) {
    return part * part * (3.0f - 2.0f * part);
}

/* The colours of the picture near its upper or lower edge, about a column of dots, added up. */
static void EdgeColour(const TileMap *map, s32 middle, s32 around, s32 from, u8 *colour) {
    const TileMapFile *file;
    const Tile *tile;
    const SbkImage *image;
    const SbkPalette *palette;
    u32 sum[3];
    u32 count;
    u32 seen;
    s32 x;
    s32 y;
    s32 s;
    s32 t;

    file = map->file;
    sum[0] = sum[1] = sum[2] = count = 0;
    for (y = from; y < from + NET_DEPTH; y += 2) {
        for (x = middle > around ? middle - around : 0; x < middle + around && x < map->window_width; x += 2) {
            tile = &file->tiles[file->map[x / map->tile_width + y / map->tile_height * map->columns]];
            if (tile->picture == 0) {
                continue;
            }
            s = x % map->tile_width;
            t = y % map->tile_height;
            if (sprite_ways[tile->turn & 3][0] < 0) {
                s = map->tile_width - 1 - s;
            }
            if (sprite_ways[tile->turn & 3][1] < 0) {
                t = map->tile_height - 1 - t;
            }
            image = file->pictures[tile->picture - 1];
            palette = &file->palettes[tile->palette];
            if (image->idx[t * image->w + s] >= palette->n) {
                continue;
            }
            seen = palette->c[image->idx[t * image->w + s]];
            sum[0] += sbk_rgba_r(seen);
            sum[1] += sbk_rgba_g(seen);
            sum[2] += sbk_rgba_b(seen);
            count++;
        }
    }
    for (s = 0; s < 3; s++) {
        colour[s] = count != 0 ? sum[s] / count : 0;
    }
}

/* The colour of the edge as a whole: the one that half the columns are brighter than. A cabin or a tree in a corner
 * does not count so, as it would in what they are together. */
static void EvenColour(const u8 (*own)[3], u8 *colour) {
    s32 light[NET_COLUMNS];
    s32 below;
    s32 i;
    s32 j;

    for (i = 0; i < NET_COLUMNS; i++) {
        light[i] = (own[i][0] * 2 + own[i][1] * 5 + own[i][2]) * NET_COLUMNS + i;     /* (no two are the same) */
    }
    for (i = 0; i < NET_COLUMNS; i++) {
        below = 0;
        for (j = 0; j < NET_COLUMNS; j++) {
            below += light[j] < light[i];
        }
        if (below == NET_COLUMNS / 2) {
            memcpy(colour, own[i], 3);
        }
    }
}

/*
 * WHAT IT DOES: Lets the picture go on softly past its upper or its lower edge.
 * HOW: By a net of points in the colours the picture has at that edge. It begins see-through a little inside, is
 *   solid from the edge on and runs out into the one colour of the whole edge.
 * Entry: the map, 1 for the lower edge. Exit: nothing.
 */
static void PictureRunOut(const TileMap *map, s32 lower) {
    Vtx *net;
    Vtx_t *point;
    u8 even[3];
    u8 own[NET_COLUMNS][3];
    f32 part;
    s32 reach;
    s32 y;
    s32 edge;
    s32 end;
    s32 way;
    s32 from;
    s32 row;
    s32 column;
    s32 i;

    net = PictureAlloc(NET_COLUMNS * NET_ROWS * sizeof(Vtx));
    if (net == NULL) {
        return;
    }
    edge = lower ? map->window_y + map->window_height : map->window_y;
    end = lower ? clip_edges.bottom + 1 : clip_edges.top;
    way = lower ? 1 : -1;
    from = lower ? map->window_height - NET_DEPTH : 0;
    reach = (end - edge) * way;
    for (column = 0; column < NET_COLUMNS; column++) {
        EdgeColour(map, column * map->window_width / (NET_COLUMNS - 1), NET_AROUND, from, own[column]);
    }
    EvenColour(own, even);
    memset(net, 0, NET_COLUMNS * NET_ROWS * sizeof(Vtx));
    for (column = 0; column < NET_COLUMNS; column++) {
        for (row = 0; row < NET_ROWS; row++) {
            point = &net[row * NET_COLUMNS + column].v;
            point->cn[3] = 0xFF;
            if (row <= NET_INSIDE) {
                y = (row - NET_INSIDE) * NET_INTO / NET_INSIDE;
                point->cn[3] = 255.0f * Eased((f32)row / NET_INSIDE);
                part = 0.0f;
            } else {
                part = row == NET_ROWS - 1 ? 1.0f : Eased((f32)(row - NET_INSIDE) / NET_OUTSIDE);
                y = row == NET_ROWS - 1 ? reach : (row - NET_INSIDE) * NET_EVEN / NET_OUTSIDE;
                y = y < reach ? y : reach;
            }
            point->ob[0] = map->window_x + column * map->window_width / (NET_COLUMNS - 1);
            point->ob[1] = edge + way * y;
            for (i = 0; i < 3; i++) {
                point->cn[i] = own[column][i] + (even[i] - own[column][i]) * part;
            }
        }
    }
    gxShades(draw_list_end++, net, NET_COLUMNS, NET_ROWS);
}

/*
 * WHAT IT DOES: Draws a tiled picture that fills the screen, a room or a sky, so that it fills a window of any shape.
 * HOW: The middle of the window shows it as the console did. Past its sides it goes on mirrored, which leaves no seam.
 *   Above and below it does not, for a room or a hill upside down is none: there its colours run out.
 *   The last rows of its tiles that lie below the screen are no part of it.
 * Entry: the map, from TileMapInit, not moved. Exit: nothing.
 */
void BackdropPictureDraw(TileMap *map) {
    if (clip_edges.top < 0 || clip_edges.bottom > 240) {
        TileMapDraw(map);
        PictureRunOut(map, 0);
        PictureRunOut(map, 1);
    } else if (WindowReachesFurther()) {
        TilesCover(map, map->window_width, map->window_height, 1);
    } else {
        TileMapDraw(map);
    }
    drawn_last = -1;
}

/*
 * WHAT IT DOES: The same for a pattern, which goes on past its edges from its other side.
 * HOW: It starts over after the map's wrap_columns and wrap_rows. It may slide: so its tiles are drawn as one whatever the
 *   window's shape. One by one they would jump between two ticks whenever one has left the screen.
 * Entry: the map, from TileMapInit. Exit: nothing.
 */
void BackdropPatternDraw(TileMap *map) {
    TilesCover(map, map->wrap_columns * map->tile_width, map->wrap_rows * map->tile_height, 0);
}
