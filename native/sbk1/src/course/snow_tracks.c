/* The marks a board leaves on the ground: two strips behind each other, laid
 * from where the board's edge was to where it is. track_draw.c draws them. */
#include "sbk.h"
#include "snow_tracks.h"

#define SURFACE_NO_TRACK 4
#define ONE_SQUARED 0x100000000LL       /* 1.0 by 1.0 in 16.16 */

typedef struct Track {
    OBJECT_HEAD(Track); /* arg: what the ground is */
    Vec3i pos[2];
    TrackStrip strips[2];
    s16 age;    /* ticks */
    u8 *shapes; /* for each of the console's frames of its age, the first corner of its shape */
} Track;
OBJECT_FITS(Track);

extern s16 course;                  /* the course */
extern u8 *course_ground_kinds[];                /* per course: a ground's number to what it is */
extern Vtx track_shapes[];                /* four squares, each larger */
extern u8 track_growth_slow[];                 /* shapes for a board that moves slowly */
extern u8 track_growth_middle[];                 /* faster */
extern u8 track_growth_fast[];                 /* fastest */
extern u8 race_paused;                   /* the race is paused */

#define SQUARE(a) ((s64)(a) * (a))

/*
 * @routine 8004DB60 GroundSprayKind
 * WHAT IT DOES: Tells what kind of ground a number of the course's map stands for.
 * HOW: Each course has its own table.
 * Entry: the number. Exit: the kind, 4 when nothing is thrown up or marked.
 */
s32 GroundSprayKind(s32 ground) {
    u8 *kinds;

    kinds = course_ground_kinds[course];
    return kinds[ground];
}

/*
 * @routine 8004DB8C SnowTrackUpdate
 * WHAT IT DOES: Runs a track: hands its strips to the drawing for this tick
 *   and frees it after four of the console's frames.
 * HOW: The strips go on the list of their image, the shape picked by age. An
 *   image past the fourth counts as the first.
 * Entry: the track. Exit: nothing.
 */
void SnowTrackUpdate(Track *o) {
    s32 i;
    s32 image;

    if (race_paused == 0) {
        o->age++;
        if (o->age == TICKS(4) + 1) {
            ObjectFree((Object *)o);
            return;
        }
    }
    if (o->age == 0) {
        o->age++;
    }
    image = o->arg;
    if (image >= 4) {
        image = 0;
    }
    for (i = 0; i < 2; i++) {
        o->strips[i].next = track_lists[image];
        track_lists[image] = &o->strips[i];
        o->strips[i].shape = &track_shapes[o->shapes[FRAMES(o->age - 1)]];
        o->strips[i].pos = &o->pos[i];
    }
}

/*
 * @routine 8004DC6C SnowTrackInit
 * WHAT IT DOES: Starts a track.
 * HOW: Age 0, then its first tick at once.
 * Entry: the track. Exit: nothing.
 */
void SnowTrackInit(Track *o) {
    o->age = 0;
    SnowTrackUpdate(o);
    ObjectSetUpdate(o, SnowTrackUpdate);
}

/*
 * @routine 8004DCA0 SnowTrackMake
 * WHAT IT DOES: Leaves a mark on the ground between the last place of a board's
 *   edge and the present one. It is called once in each of the console's frames.
 * HOW: Takes the middle of the edge then and now, and makes the way of a tick
 *   that of a whole frame. Below a distance of 1 nothing is made; below 10 and
 *   below 6 the marks grow later. The two strips lie at random places along the
 *   edge.
 * Entry: the edge's two ends now, its two ends a tick ago, a number that is not
 *   used, the ground's number. Exit: nothing.
 */
void SnowTrackMake(Vec3i *a, Vec3i *b, Vec3i *old_a, Vec3i *old_b, s32 unused_arg, s16 ground) {
    Track *o;
    s32 i;
    s32 along;
    s64 distance;
    Vec3i middle;
    Vec3i old_middle;
    s32 dx;
    s32 dy;
    s32 dz;
    s16 kind;

    kind = GroundSprayKind(ground);
    if (kind != SURFACE_NO_TRACK) {
        middle.x = (a->x - b->x) / 2 + b->x;
        middle.y = (a->y - b->y) / 2 + b->y;
        middle.z = (a->z - b->z) / 2 + b->z;
        old_middle.x = (old_a->x - old_b->x) / 2 + old_b->x;
        old_middle.y = (old_a->y - old_b->y) / 2 + old_b->y;
        old_middle.z = (old_a->z - old_b->z) / 2 + old_b->z;
        dx = middle.x - old_middle.x;
        dy = middle.y - old_middle.y;
        dz = middle.z - old_middle.z;
        distance = (SQUARE(dx) + SQUARE(dy) + SQUARE(dz)) * SQUARE(tick_hz / 30);
        if (distance >= ONE_SQUARED) {
            o = (Track *)ObjectMakeRawWithArg(SnowTrackInit, 5, 0x32, kind);
            if (o != NULL) {
                o->shapes = track_growth_fast;
                if (distance < 10 * 10 * ONE_SQUARED) {
                    o->shapes = track_growth_middle;
                }
                if (distance < 6 * 6 * ONE_SQUARED) {
                    o->shapes = track_growth_slow;
                }
                for (i = 0; i < 2; i++) {
                    along = RandomDraw() & 0xF;
                    o->pos[i].x = (a->x - b->x) * along / 15 + b->x;
                    o->pos[i].y = (a->y - b->y) * along / 15 + b->y;
                    o->pos[i].z = (a->z - b->z) * along / 15 + b->z;
                }
            }
        }
    }
}
