/* Four routines that move something along a round line and write down where it has
 * been, in the form of the townspeople's paths. Nothing is known to use them. What they
 * write counts whole steps, so they work once a step. */
#include "sbk2.h"

typedef struct MadePath {
    /* 0x00 */ u16 count;
    /* 0x02 */ s16 points[503]; /* x and z by turns, as many as there is room for */
} MadePath;

typedef struct PathMaker {
    /* 0x00 */ Xform at;
} PathMaker;
TASK_FITS(PathMaker);

extern MadePath made_path; /* the path that is made */
extern s32 path_maker_frames;      /* how many steps it has taken */
extern s16 path_maker_sway;      /* the sway's place in its circle */
extern s32 path_maker_turned;      /* the line has been turned about */
extern Vec3i path_line_place;    /* the place on the line without the sway */

/*
 * @routine 8002B598 PathMakerCircle
 * WHAT IT DOES: Makes the path of a circle around the middle. Nothing is known to reach it.
 * HOW: Moves a little across the line to the middle each step, writes every eighth place down, and sets the count when the angle is that of the end.
 * Entry: what moves. Exit: the path in made_path.
 */
void PathMakerCircle(PathMaker *w) {
    Vec3i to;
    Vec3i from;
    s8 speed;
    s32 x;
    s32 z;
    s32 step;
    u16 angle;

    if (!TickWhole()) {
        return;
    }
    if ((path_maker_frames & 7) == 0) {
        made_path.points[path_maker_frames / 8 * 2] = w->at.t.x >> 16;
        made_path.points[path_maker_frames / 8 * 2 + 1] = w->at.t.z >> 16;
    }
    from = w->at.t;
    to = from;
    speed = 24;
    x = speed * (from.z >> 8);
    z = -speed * (from.x >> 8);
    step = x / 0x4D00;
    to.x += step << 12;
    step = z / 0x4D00;
    to.z += step << 12;
    w->at.t = to;
    path_maker_frames++;
    angle = DirectionOfLine(to.x, to.z);
    if (angle >= 0xBB0 && angle < 0x1000) {
        made_path.count = path_maker_frames / 8;
        if (path_maker_frames & 7) {
            made_path.points[path_maker_frames / 8 * 2 + 2] = w->at.t.x >> 16;
            made_path.points[path_maker_frames / 8 * 2 + 3] = w->at.t.z >> 16;
            made_path.count++;
        }
    }
}

/*
 * @routine 8002B760 PathMakerSway
 * WHAT IT DOES: Makes the path of a circle with a sway in it. Nothing is known to reach it.
 * HOW: As PathMakerCircle, but the circle is kept apart and a sine is added to its z.
 * Entry: what moves. Exit: the path in made_path.
 */
void PathMakerSway(PathMaker *w) {
    Vec3i to;
    s8 speed;
    s32 step;
    u16 angle;

    if (!TickWhole()) {
        return;
    }
    if ((path_maker_frames & 7) == 0) {
        made_path.points[path_maker_frames / 8 * 2] = w->at.t.x >> 16;
        made_path.points[path_maker_frames / 8 * 2 + 1] = w->at.t.z >> 16;
    }
    to = path_line_place;
    speed = 16;
    step = (to.z >> 8) * speed / 0x4000;
    path_line_place.x += step << 12;
    step = (to.x >> 8) * -speed / 0x4000;
    path_line_place.z += step << 12;
    to = path_line_place;
    step = Sine(path_maker_sway) / 2 << 8;
    to.z += step;
    path_maker_sway = (path_maker_sway + 0x40) & 0x1FFF;
    w->at.t = to;
    path_maker_frames++;
    angle = DirectionOfLine(path_line_place.x, path_line_place.z);
    if (angle >= 0xC18 && angle < 0x1000) {
        made_path.count = path_maker_frames / 8;
        if (path_maker_frames & 7) {
            made_path.points[path_maker_frames / 8 * 2 + 2] = w->at.t.x >> 16;
            made_path.points[path_maker_frames / 8 * 2 + 3] = w->at.t.z >> 16;
            made_path.count++;
        }
    }
}

/*
 * @routine 8002B94C PathMakerLongRound
 * WHAT IT DOES: Makes the path of a long round line. Nothing is known to reach it.
 * HOW: Writes every step's place down; the line goes further to the sides than along z, and is set 68 units back. It ends between 16 and 32 units to the side.
 * Entry: what moves. Exit: the path in made_path.
 */
void PathMakerLongRound(PathMaker *w) {
    Vec3i to;
    Vec3i from;
    s8 speed;
    s32 x;
    s32 z;
    s32 step;

    if (!TickWhole()) {
        return;
    }
    made_path.points[path_maker_frames * 2] = w->at.t.x >> 16;
    made_path.points[path_maker_frames * 2 + 1] = w->at.t.z >> 16;
    from = path_line_place;
    to = from;
    speed = 8;
    x = (from.z >> 8) * speed;
    z = (from.x >> 8) * -speed;
    step = x / 224;
    to.x += step << 12;
    step = z / 0x800;
    to.z += step << 12;
    path_line_place = to;
    w->at.t.x = to.x;
    w->at.t.z = to.z - 0x440000;
    path_maker_frames++;
    if (to.z > 0 && to.x > 0x100000 && to.x < 0x200000) {
        made_path.count = path_maker_frames;
        made_path.points[path_maker_frames * 2] = w->at.t.x >> 16;
        made_path.points[path_maker_frames * 2 + 1] = w->at.t.z >> 16;
    }
}

/*
 * @routine 8002BAEC PathMakerTurnAbout
 * WHAT IT DOES: Makes the path of a circle that is turned about once. Nothing is known to reach it.
 * HOW: As PathMakerCircle; near the angle 0 it goes the other way from then on.
 * Entry: what moves. Exit: the path in made_path, path_maker_turned set when it has turned about.
 */
void PathMakerTurnAbout(PathMaker *w) {
    Vec3i to;
    Vec3i from;
    s8 speed;
    s32 x;
    s32 z;
    s32 step;
    u16 angle;

    if (!TickWhole()) {
        return;
    }
    if ((path_maker_frames & 7) == 0) {
        made_path.points[path_maker_frames / 8 * 2] = w->at.t.x >> 16;
        made_path.points[path_maker_frames / 8 * 2 + 1] = w->at.t.z >> 16;
    }
    from = w->at.t;
    to = from;
    speed = 24;
    if (path_maker_turned) {
        speed = -24;
    }
    x = speed * (from.z >> 8);
    z = -speed * (from.x >> 8);
    step = x / 0x4D00;
    to.x += step << 12;
    step = z / 0x4D00;
    to.z += step << 12;
    w->at.t = to;
    path_maker_frames++;
    angle = DirectionOfLine(to.x, to.z);
    if (angle > 0x1000 && angle <= 0x1450) {
        made_path.count = path_maker_frames / 8;
        if (path_maker_frames & 7) {
            made_path.points[path_maker_frames / 8 * 2 + 2] = w->at.t.x >> 16;
            made_path.points[path_maker_frames / 8 * 2 + 3] = w->at.t.z >> 16;
            made_path.count++;
        }
    } else if (angle > 0x80 && angle < 0xA0) {
        path_maker_turned = 1;
    }
}
