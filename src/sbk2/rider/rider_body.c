/* A rider's body in this frame: each part put where it belongs, the pictures put
 * on the draw lists, the sound of his board, and the snow it throws up. */
#include "sbk2.h"

#define UNIT 0x2000
#define PART_BOARD 0x10   /* in the bones' list: the board, which hangs on nothing */
#define NO_PARENT 0xFF
#define VIEWS 4
#define BOARD_POINTS 4
#define PLAYING 0x80      /* full loudness */
#define SPRAY_REACH 0x20000 /* a point this far above the snow still throws some up */
#define SEARCH_HEIGHT 0x100000
#define SPRAY_MOST 8

/* rider_flags */
enum { TURNED_ROUND = 0x8, TILTED = 0x800, NO_SPRAY = 0x2000, HELD = 0x10000, SQUASHED = 0x800000 };
/* hurt_flags */
enum { TUMBLES = 0x6, SHRUNK = 0x10, SEE_THROUGH = 0x80 };
/* the sound of the board, by the ground */
enum {
    SOUND_SNOW = 1, SOUND_GROUND_3 = 2, SOUND_GROUND_4 = 3, SOUND_GROUND_5 = 4, SOUND_GROUND_6 = 5, SOUND_TUMBLE = 6, SOUND_HIT_1 = 0x1B,
    SOUND_HIT_5 = 0x24
};
/* the shaking of the controller */
enum { SHAKE_GROUND_6 = 7, SHAKE_TUMBLE = 8, SHAKE_HIT_1 = 9, SHAKE_HIT_5 = 0xA };

/* the scene of the race, as far as it is used here */
typedef struct Race {
    /* 0x00 */ u8 pad00[0x30];
    /* 0x30 */ s32 ground[5];
    /* 0x44 */ u8 pad44[0x1B];
    /* 0x5F */ u8 human_count;
    /* 0x60 */ u8 pad60[0x16];
    /* 0x76 */ u8 paused;
} Race;

/* a part of the body as it is drawn */
typedef struct BodyPart {
    /* 0x00 */ Xform place;
    /* 0x20 */ u8 pad20[0x1C];
} BodyPart; /* 0x3C */

/* how a part is turned against the one it hangs on; the board has the last one */
typedef struct Joint {
    /* 0x00 */ u8 pad00[0x20];
    /* 0x20 */ Xform turn;
    /* 0x40 */ u8 pad40[8];
} Joint; /* 0x48 */

/* a rider's record again, with the parts of it that player.h leaves out */
typedef struct RiderBody {
    /* 0x000 */ u8 pad000[0x38];
    /* 0x038 */ BodyPart parts[17];
    /* 0x434 */ u8 pad434[0x54];
    /* 0x488 */ Joint joints[17];
    /* 0x950 */ Xform root;
    /* 0x970 */ Xform turn;
    /* 0x990 */ Xform tilt;
    /* 0x9B0 */ Xform lean;
    /* 0x9D0 */ Xform roll;
    /* 0x9F0 */ Xform turned;
} RiderBody;
#define BODY(p) ((RiderBody *)(p))

/* the body's parts in the order they are put together, and what each hangs on */
typedef struct Bone {
    u8 part;
    u8 parent;
} Bone;

/* the light on a rider by the shade of the ground */
typedef struct Shade {
    /* 0x00 */ u8 light[3];
    /* 0x03 */ u8 pad03;
    /* 0x04 */ u8 dark[3];
    /* 0x07 */ u8 pad07;
} Shade; /* 0x08 */

extern Xform turn_scratch;
extern s32 frame_made;       /* the frame's number */
extern Shade rider_shades[];
extern Vec3i spray_corners[BOARD_POINTS]; /* the corners of the board: two on either edge */

void RiderModelsSet();
Bone *MotionLinksFind();
void XformJoin();
void TurnY(Xform *turn, u16 angle);
void TurnScale(Xform *turn, s16 x, s16 y, s16 z);
void ModelShow();
void ModelRowShow();
void LitSingleShow();
void LitModelShow();
void MusicStopChannel();
void SoundAtPitchedWithVolume(void *at, s32 sound, f32 pitch, s32 pad0C, s32 rider, s32 volume);
void RumbleKeep();
s32 SquareRootLong(s64 square);
s16 DirectionOfLine();
void PointThroughXform();
s32 GroundFindCell();
s32 GroundHeightGet();
u8 RandomNext(void);
void BoardSprayMake();

/* a point somewhere between two others */
#define POINT_BETWEEN(out, a, b)                               \
    i = RandomNext();                                       \
    (out).x = (b).x + (s64)((a).x - (b).x) * i / 0xFF;         \
    (out).y = (b).y + (s64)((a).y - (b).y) * i / 0xFF;         \
    (out).z = (b).z + (s64)((a).z - (b).z) * i / 0xFF

/*
 * @routine 820B8894 RiderBuildBody
 * WHAT IT DOES: Builds a rider's body for this frame, has it drawn in every view, gives his board its sound and lets it throw up snow.
 * HOW: The turns of the whole rider are joined into the root, which squash_height may shrink; then each part is joined to the one it hangs on, in
 *   the order the bones' list gives. While unseen_time runs only his board is drawn, with blinking at its beginning and its end; in a shade of
 *   the ground both lights are changed. The sound goes by what he does and then by the ground under him, its loudness by his speed, and for
 *   snow its pitch by how far the board stands across his way. Snow comes from two points picked at random on the edges that touch the
 *   ground.
 * Entry: the rider. Exit: nothing.
 */
void RiderBuildBody(Player *p) {
    Xform a;
    Xform b;
    Vec3i corner[BOARD_POINTS];
    Vec3i from;
    Vec3i to;
    Race *race;
    Bone *bones;
    s32 i; /* a counter, and at the end how far a point lies along the edge */
    s32 view;
    s16 flags; /* first whether he is hidden now, then the corners of the board that touch the snow */
    s32 shade;
    s32 speed;
    s32 volume;
    s32 angle;
    s16 segment;

    race = SceneMemory();
    RiderModelsSet(p);
    bones = MotionLinksFind(p->motions, p->pose);
    if (p->rider_flags & TURNED_ROUND) {
        XformJoin(&BODY(p)->tilt, &BODY(p)->turn, &BODY(p)->turned);
        XformJoin(&BODY(p)->lean, &BODY(p)->turned, &a);
        TurnY(&turn_scratch, 0x1000);
        if (p->rider_flags & TILTED) {
            XformJoin(&turn_scratch, &a, &b);
            XformJoin(&BODY(p)->roll, &b, &BODY(p)->root);
        } else {
            XformJoin(&turn_scratch, &a, &BODY(p)->root);
        }
    } else {
        XformJoin(&BODY(p)->tilt, &BODY(p)->turn, &BODY(p)->turned);
        if (p->rider_flags & TILTED) {
            XformJoin(&BODY(p)->lean, &BODY(p)->turned, &a);
            XformJoin(&BODY(p)->roll, &a, &BODY(p)->root);
        } else {
            XformJoin(&BODY(p)->lean, &BODY(p)->turned, &BODY(p)->root);
        }
    }
    if (p->hurt_flags & SHRUNK) {
        p->body_up_x = p->body_up_x * p->squash_height / UNIT;
        p->body_up_y = p->body_up_y * p->squash_height / UNIT;
        p->body_up_z = p->body_up_z * p->squash_height / UNIT;
    }
    for (i = 0; i < p->limb_count; i++) {
        if (bones[i].parent == NO_PARENT) {
            if (bones[i].part == PART_BOARD) {
                a = BODY(p)->joints[PART_BOARD].turn;
                if (p->rider_flags & SQUASHED) {
                    TurnScale(&a, p->stretch_width, p->stretch_height, p->stretch_width);
                }
                XformJoin(&a, &BODY(p)->root, &BODY(p)->parts[bones[i].part]);
            } else {
                XformJoin(&BODY(p)->joints[bones[i].part].turn, &BODY(p)->root, &BODY(p)->parts[bones[i].part]);
            }
        } else {
            XformJoin(&BODY(p)->joints[bones[i].part].turn, &BODY(p)->parts[bones[i].parent], &BODY(p)->parts[bones[i].part]);
        }
    }
    if (p->rider_flags & TURNED_ROUND) {
        a = BODY(p)->parts[PART_BOARD].place;
        XformJoin(&turn_scratch, &a, &BODY(p)->parts[PART_BOARD]);
    }
    flags = 0;
    if (p->unseen_time != 0) {
        flags = 1;
        if (p->unseen_time >= 0x8F) {
            if (frame_made & 1) {
                flags = 0;
            }
        }
        if (p->unseen_time < 8) {
            if (frame_made & 1) {
                flags = 0;
            }
        }
    }
    if (!(p->rider_flags & SQUASHED) || (p->stretch_width != 0 && p->stretch_height != 0)) {
        shade = p->ground_tint >> 4;
        if (shade == 0) {
            if ((p->hurt_flags & SEE_THROUGH) || flags != 0) {
                for (view = 0; view < VIEWS; view++) {
                    ModelShow(view, &BODY(p)->parts[PART_BOARD]);
                }
            } else {
                for (view = 0; view < VIEWS; view++) {
                    ModelRowShow(view, BODY(p)->parts, p->limb_count);
                }
            }
        } else if ((p->hurt_flags & SEE_THROUGH) || flags != 0) {
            p->board_light_red = rider_shades[shade].light[0];
            p->board_light_green = rider_shades[shade].light[1];
            p->board_light_blue = rider_shades[shade].light[2];
            p->board_shade_red = rider_shades[shade].dark[0];
            p->board_shade_green = rider_shades[shade].dark[1];
            p->board_shade_blue = rider_shades[shade].dark[2];
            for (view = 0; view < VIEWS; view++) {
                LitSingleShow(view, &BODY(p)->parts[PART_BOARD]);
            }
        } else {
            p->body_light_red = rider_shades[shade].light[0];
            p->body_light_green = rider_shades[shade].light[1];
            p->body_light_blue = rider_shades[shade].light[2];
            p->body_shade_red = rider_shades[shade].dark[0];
            p->body_shade_green = rider_shades[shade].dark[1];
            p->body_shade_blue = rider_shades[shade].dark[2];
            for (view = 0; view < VIEWS; view++) {
                LitModelShow(view, BODY(p)->parts, p->limb_count);
            }
        }
    }
    if (race->paused != 0) {
        MusicStopChannel(p->rider_number, 0);
        return;
    }
    if (p->back_helper != 0) {
        switch (p->back_helper) {
        case 1:
        case 2:
            SoundAtPitchedWithVolume(&p->place_x, SOUND_HIT_1, 0.0f, 2, p->rider_number, PLAYING);
            if (p->helper_time >= 0x78) {
                RumbleKeep(p, SHAKE_HIT_1);
            }
            break;
        case 5:
        case 6:
        case 7:
        case 8:
            if (p->helper_time != 0) {
                SoundAtPitchedWithVolume(&p->place_x, SOUND_HIT_5, 0.0f, 2, p->rider_number, PLAYING);
            }
            if (p->helper_time >= 0x1E) {
                RumbleKeep(p, SHAKE_HIT_5);
            }
            break;
        }
    } else if (!(p->rider_flags & HELD) || (p->ground_tint & 0xF) == 4) {
        if (p->hurt_flags & TUMBLES) {
            RumbleKeep(p, SHAKE_TUMBLE);
            SoundAtPitchedWithVolume(&p->place_x, SOUND_TUMBLE, 0.0f, 2, p->rider_number, PLAYING);
        } else {
            volume = SquareRootLong((s64)p->speed_x * p->speed_x + (s64)p->speed_y * p->speed_y + (s64)p->speed_z * p->speed_z);
            if (race->human_count == 1) {
                volume >>= 12;
                if (volume > 0x80) {
                    volume = 0x80;
                }
                if (p->by_computer != 0) {
                    volume -= 0x40;
                    if (volume < 0) {
                        volume = 0;
                    }
                }
            } else {
                volume /= 3000;
                if (volume > 0x60) {
                    volume = 0x60;
                }
            }
            switch (p->ground_tint & 0xF) {
            case 0:
            case 1:
            case 2:
            case 7:
            case 8:
            case 9:
            default:
                angle = DirectionOfLine(-p->speed_x, -p->speed_z);
                angle = (angle - ((s16)p->turn + (s16)p->board_tilt)) & 0xFFF;
                if (angle > 0x800) {
                    angle = 0x1000 - angle;
                }
                SoundAtPitchedWithVolume(&p->place_x, SOUND_SNOW, -(angle / 256.0), 2, p->rider_number, volume);
                break;
            case 3:
            case 11:
                SoundAtPitchedWithVolume(&p->place_x, SOUND_GROUND_3, 0.0f, 2, p->rider_number, volume);
                break;
            case 4:
            case 10:
                SoundAtPitchedWithVolume(&p->place_x, SOUND_GROUND_4, 0.0f, 2, p->rider_number, volume);
                break;
            case 5:
                SoundAtPitchedWithVolume(&p->place_x, SOUND_GROUND_5, 0.0f, 2, p->rider_number, volume);
                break;
            case 6:
                if (volume > 0x40) {
                    RumbleKeep(p, SHAKE_GROUND_6);
                }
                SoundAtPitchedWithVolume(&p->place_x, SOUND_GROUND_6, 0.0f, 2, p->rider_number, volume);
                break;
            }
        }
    } else {
        MusicStopChannel(p->rider_number, 0);
    }
    if (!(p->rider_flags & NO_SPRAY)) {
        flags = 0;
        for (i = 0; i < BOARD_POINTS; i++) {
            PointThroughXform(&spray_corners[i], &BODY(p)->parts[PART_BOARD], &corner[i]);
            segment = GroundFindCell(p, race->ground, p->ground_cell, &corner[i]);
            if (GroundHeightGet(race->ground, segment, &corner[i], SEARCH_HEIGHT) > corner[i].y - SPRAY_REACH) {
                flags |= 1 << i;
            }
        }
        speed = SquareRootLong((s64)p->speed_x * p->speed_x + (s64)p->speed_y * p->speed_y + (s64)p->speed_z * p->speed_z) >> 16;
        if (speed != 0) {
            speed--;
            if (speed > SPRAY_MOST) {
                speed = SPRAY_MOST;
            }
            if (flags & 3) {
                if (flags & 0xC) {
                    POINT_BETWEEN(from, corner[0], corner[1]);
                    POINT_BETWEEN(to, corner[2], corner[3]);
                } else {
                    POINT_BETWEEN(from, corner[0], corner[1]);
                    POINT_BETWEEN(to, corner[0], corner[1]);
                }
            } else if (flags & 0xC) {
                POINT_BETWEEN(from, corner[2], corner[3]);
                POINT_BETWEEN(to, corner[2], corner[3]);
            } else {
                return;
            }
            BoardSprayMake(&from, &to, &p->speed_x, speed, p->ground_tint & 0xF);
        }
    }
}
