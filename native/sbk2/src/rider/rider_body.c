/* A rider's body in this tick: each part put where it belongs, the pictures put
 * on the draw lists, the sound of his board, and the snow it throws up. */
#include "sbk2.h"

#define UNIT 0x2000
#define VIEWS 4
#define BOARD_POINTS 4
#define PLAYING 0x80      /* full loudness */
#define SPRAY_REACH 0x20000 /* a point this far above the snow still throws some up */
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

extern u16 frame_counter;    /* the steps, as the race counts them */
extern Xform turn_scratch;
extern RiderShade rider_shades[];
extern Vec3i spray_corners[BOARD_POINTS]; /* the corners of the board: two on either edge */

/* A point somewhere between two others. */
static void PointBetween(Vec3i *out, const Vec3i *a, const Vec3i *b) {
    s32 along;

    along = RandomNext();
    out->x = b->x + (s64)(a->x - b->x) * along / 0xFF;
    out->y = b->y + (s64)(a->y - b->y) * along / 0xFF;
    out->z = b->z + (s64)(a->z - b->z) * along / 0xFF;
}

/* Lights a part, and those drawn with it, as the ground's tint has it. */
static void PartTint(Model *part, const RiderShade *tint) {
    part->light[0] = tint->light[0];
    part->light[1] = tint->light[1];
    part->light[2] = tint->light[2];
    part->shade[0] = tint->dark[0];
    part->shade[1] = tint->dark[1];
    part->shade[2] = tint->dark[2];
}

/* Snow from the edges of the board, in every step. */
static void BodyThrowSnow(Player *p) {
    Vec3i corner[BOARD_POINTS];
    Vec3i from;
    Vec3i to;
    Race *race;
    s32 i;
    s32 touching;   /* the corners of the board that touch the snow */
    s32 speed;
    s16 cell;

    race = SceneMemory();
    touching = 0;
    for (i = 0; i < BOARD_POINTS; i++) {
        PointThroughXform(&spray_corners[i], &p->parts[BODY_BOARD].at, &corner[i]);
        cell = GroundFindCell(p, &race->ground, p->ground_cell, &corner[i]);
        if (GroundHeightGet(&race->ground, cell, &corner[i]) > corner[i].y - SPRAY_REACH) {
            touching |= 1 << i;
        }
    }
    speed = SquareRootLong((s64)p->speed.x * p->speed.x + (s64)p->speed.y * p->speed.y + (s64)p->speed.z * p->speed.z) >> 16;
    if (speed == 0) {
        return;
    }
    speed--;
    if (speed > SPRAY_MOST) {
        speed = SPRAY_MOST;
    }
    if (touching & 3) {
        PointBetween(&from, &corner[0], &corner[1]);
        if (touching & 0xC) {
            PointBetween(&to, &corner[2], &corner[3]);
        } else {
            PointBetween(&to, &corner[0], &corner[1]);
        }
    } else if (touching & 0xC) {
        PointBetween(&from, &corner[2], &corner[3]);
        PointBetween(&to, &corner[2], &corner[3]);
    } else {
        return;
    }
    BoardSprayMake(&from, &to, &p->speed, speed, p->ground_tint & 0xF);
}

/*
 * @routine 820B8894 RiderBuildBody
 * WHAT IT DOES: Builds a rider's body for this tick, has it drawn in every view, gives his board its sound and lets it throw up snow.
 * HOW: The turns of the whole rider are joined into the root, which squash_height may shrink; then each part is joined to the one it hangs on, in
 *   the order the bones' list gives. While unseen_time runs only his board is drawn, with blinking at its beginning and its end; in a shade of
 *   the ground both lights are changed. The sound goes by what he does and then by the ground under him, its loudness by his speed, and for
 *   snow its pitch by how far the board stands across his way. Snow comes from two points picked at random on the edges that touch the
 *   ground.
 *   In a tick in which he changes sides nothing of him is drawn between the two poses.
 * Entry: the rider. Exit: nothing.
 */
void RiderBuildBody(Player *p) {
    Xform a;
    Xform b;
    Race *race;
    const PartLink *links;
    s32 i;
    s32 was_turned;
    s32 view;
    s32 hidden;
    s32 shade;
    s32 volume;
    s32 angle;

    race = SceneMemory();
    was_turned = p->rider_flags & TURNED_ROUND;
    RiderModelsSet(p);
    if ((p->rider_flags & TURNED_ROUND) != was_turned) {
        DrawCutRange(p->parts, sizeof(p->parts)); /* every part is now the one of his other side */
    }
    links = MotionLinksFind(p->motions, p->pose);
    if (p->rider_flags & TURNED_ROUND) {
        XformJoin(&p->slope, &p->heading, &p->stance);
        XformJoin(&p->lean, &p->stance, &a);
        TurnY(&turn_scratch, 0x1000);
        if (p->rider_flags & TILTED) {
            XformJoin(&turn_scratch, &a, &b);
            XformJoin(&p->flip, &b, &p->whole);
        } else {
            XformJoin(&turn_scratch, &a, &p->whole);
        }
    } else {
        XformJoin(&p->slope, &p->heading, &p->stance);
        if (p->rider_flags & TILTED) {
            XformJoin(&p->lean, &p->stance, &a);
            XformJoin(&p->flip, &a, &p->whole);
        } else {
            XformJoin(&p->lean, &p->stance, &p->whole);
        }
    }
    if (p->hurt_flags & SHRUNK) {
        p->whole.m[1][0] = p->whole.m[1][0] * p->squash_height / UNIT;
        p->whole.m[1][1] = p->whole.m[1][1] * p->squash_height / UNIT;
        p->whole.m[1][2] = p->whole.m[1][2] * p->squash_height / UNIT;
    }
    for (i = 0; i < p->limb_count; i++) {
        if (links[i].parent == PART_NO_PARENT) {
            if (links[i].part == BODY_BOARD) {
                a = p->bones[BODY_BOARD].now;
                if (p->rider_flags & SQUASHED) {
                    TurnScale(&a, p->stretch_width, p->stretch_height, p->stretch_width);
                }
                XformJoin(&a, &p->whole, &p->parts[links[i].part].at);
            } else {
                XformJoin(&p->bones[links[i].part].now, &p->whole, &p->parts[links[i].part].at);
            }
        } else {
            XformJoin(&p->bones[links[i].part].now, &p->parts[links[i].parent].at, &p->parts[links[i].part].at);
        }
    }
    if (p->rider_flags & TURNED_ROUND) {
        a = p->parts[BODY_BOARD].at;
        XformJoin(&turn_scratch, &a, &p->parts[BODY_BOARD].at);
    }
    hidden = FALSE;
    if (p->unseen_time != 0) {
        hidden = TRUE;
        if (p->unseen_time >= 0x8F) {
            if (frame_counter & 1) {
                hidden = FALSE;
            }
        }
        if (p->unseen_time < 8) {
            if (frame_counter & 1) {
                hidden = FALSE;
            }
        }
    }
    if (!(p->rider_flags & SQUASHED) || (p->stretch_width != 0 && p->stretch_height != 0)) {
        shade = p->ground_tint >> 4;
        if (shade == 0) {
            if ((p->hurt_flags & SEE_THROUGH) || hidden) {
                for (view = 0; view < VIEWS; view++) {
                    ModelShow(view, &p->parts[BODY_BOARD]);
                }
            } else {
                for (view = 0; view < VIEWS; view++) {
                    ModelRowShow(view, p->parts, p->limb_count);
                }
            }
        } else if ((p->hurt_flags & SEE_THROUGH) || hidden) {
            PartTint(&p->parts[BODY_BOARD], &rider_shades[shade]);
            for (view = 0; view < VIEWS; view++) {
                LitSingleShow(view, &p->parts[BODY_BOARD]);
            }
        } else {
            PartTint(&p->parts[0], &rider_shades[shade]);
            for (view = 0; view < VIEWS; view++) {
                LitModelShow(view, p->parts, p->limb_count);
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
            SoundAtPitchedWithVolume(&p->place, SOUND_HIT_1, 0.0f, 2, p->rider_number, PLAYING);
            if (p->helper_time >= 0x78) {
                RumbleKeep(p, SHAKE_HIT_1);
            }
            break;
        case 5:
        case 6:
        case 7:
        case 8:
            if (p->helper_time != 0) {
                SoundAtPitchedWithVolume(&p->place, SOUND_HIT_5, 0.0f, 2, p->rider_number, PLAYING);
            }
            if (p->helper_time >= 0x1E) {
                RumbleKeep(p, SHAKE_HIT_5);
            }
            break;
        }
    } else if (!(p->rider_flags & HELD) || (p->ground_tint & 0xF) == 4) {
        if (p->hurt_flags & TUMBLES) {
            RumbleKeep(p, SHAKE_TUMBLE);
            SoundAtPitchedWithVolume(&p->place, SOUND_TUMBLE, 0.0f, 2, p->rider_number, PLAYING);
        } else {
            volume = SquareRootLong((s64)p->speed.x * p->speed.x + (s64)p->speed.y * p->speed.y + (s64)p->speed.z * p->speed.z);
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
                angle = DirectionOfLine(-p->speed.x, -p->speed.z);
                angle = (angle - ((s16)p->turn + (s16)p->board_tilt)) & 0xFFF;
                if (angle > 0x800) {
                    angle = 0x1000 - angle;
                }
                SoundAtPitchedWithVolume(&p->place, SOUND_SNOW, -(angle / 256.0), 2, p->rider_number, volume);
                break;
            case 3:
            case 11:
                SoundAtPitchedWithVolume(&p->place, SOUND_GROUND_3, 0.0f, 2, p->rider_number, volume);
                break;
            case 4:
            case 10:
                SoundAtPitchedWithVolume(&p->place, SOUND_GROUND_4, 0.0f, 2, p->rider_number, volume);
                break;
            case 5:
                SoundAtPitchedWithVolume(&p->place, SOUND_GROUND_5, 0.0f, 2, p->rider_number, volume);
                break;
            case 6:
                if (volume > 0x40) {
                    RumbleKeep(p, SHAKE_GROUND_6);
                }
                SoundAtPitchedWithVolume(&p->place, SOUND_GROUND_6, 0.0f, 2, p->rider_number, volume);
                break;
            }
        }
    } else {
        MusicStopChannel(p->rider_number, 0);
    }
    if (TickWhole() && !(p->rider_flags & NO_SPRAY)) {
        BodyThrowSnow(p);
    }
}
