/* What a rider's body does in a frame: the move it plays, the models it wears and
 * the way the stick points, turned into numbers the states can use. */
#include "sbk2.h"

#define MIRROR_WANTED 2 /* of rider_flags: the rider stands the other way round */
#define MIRROR_ON 4     /* and his bones already do */
#define MODELS_MIRRORED 8
#define NO_MOVE 0xFFFF
#define PART_COUNT 16
#define PLAIN_MODELS_COURSE 11 /* the course where the riders wear the first set of models */
#define STICK_FULL 7

/* What a model is drawn from: which of the three passes it has a list for. */
typedef struct ModelLists {
    s32 flags;
    Gfx *pass[3];
} ModelLists; /* 0x10 */

typedef struct ModelPart {
    /* 0x00 */ Xform turn;
    /* 0x20 */ ModelLists *lists;
    /* 0x24 */ u8 pad24[0x18];
} ModelPart; /* 0x3C */

typedef struct BoneMotion {
    u8 pad00[0x48];
} BoneMotion; /* 0x48 */

/* The rows of parts and bones in a rider's record. */
typedef struct RiderBody {
    /* 0x000 */ u8 pad000[0x38];
    /* 0x038 */ ModelPart parts[PART_COUNT];
    /* 0x3F8 */ u8 pad3F8[0x90];
    /* 0x488 */ BoneMotion bones[PART_COUNT];
} RiderBody;
#define PARTS(p) (((RiderBody *)(p))->parts)
#define BONES(p) (((RiderBody *)(p))->bones)

/* The move being played, as this file has it: from 0 to 0xFFFF. */
typedef struct MoveNumber { u16 number; } MoveNumber;
#define MOVE_NOW(p) (((MoveNumber *)&(p)->pose)->number)

/* The buttons held, as this file has them. */
typedef struct ButtonsHeld { s16 bits; } ButtonsHeld;
#define HELD(p) (((ButtonsHeld *)&(p)->buttons_pressed)->bits)

/* The stick, from -7 to 7 each way; both ways at once as one number. */
typedef union Stick {
    struct { s8 up, side; } way;
    u16 both;
} Stick;
#define STICK(p) (*(Stick *)&(p)->stick_across)
#define STICK_BOTH(up, side) ((((up) & 0xFF) << 8) | ((side) & 0xFF))

/* The race's memory. */
typedef struct RaceMemory {
    /* 0x00 */ u8 pad00[0x7A];
    /* 0x7A */ u8 course;
} RaceMemory;

/* For a rider: the head he wears with each face, from 1; 0 is none. */
typedef struct FaceHeads { u8 head[5]; } FaceHeads;

extern FaceHeads face_heads[];
extern u8 mirrored_parts[];    /* the part on the other side of the body, for each part */
extern s8 computer_trick_directions[][8]; /* the direction of a computer rider's trick; row 0 lies over the end of mirrored_parts and is not used */

s32 SquareRootLong(s64 square);
s32 RandomNext(void);
s32 MotionBoneCount(s32 *motions, s16 move);
void BoneMotionStart(s32 *motions, s16 move, s16 bone, BoneMotion *b);
s32 BoneStepOnce(s32 *motions, s16 move, s16 bone, BoneMotion *b);
s32 BoneStepOnceMirrored(s32 *motions, s16 move, s16 bone, BoneMotion *b);
void BonePart(s32 *motions, s16 move, s16 bone, BoneMotion *b, s16 part);
void BonePartMirrored(s32 *motions, s16 move, s16 bone, BoneMotion *b, u16 part);
s32 BoneStepRepeat(s32 *motions, s16 move, s16 bone, BoneMotion *b);
s32 BoneStepRepeatMirrored(s32 *motions, s16 move, s16 bone, BoneMotion *b);
ModelLists *RiderPlainListsFind(s16 rider, s16 look);
ModelLists *RiderListsFind(s16 rider, s16 look);
ModelLists *FaceListsFind(s16 rider, s16 look);

/*
 * @routine 8005D03C RiderSpeedLimit
 * WHAT IT DOES: Keeps a rider's speed from going over his top speed.
 * HOW: Takes the length of the speed; when it is over, all three parts are cut down alike.
 * Entry: the rider. Exit: his speed, in speed_x, speed_y and speed_z.
 */
void RiderSpeedLimit(Player *p) {
    s32 speed;

    speed = SquareRootLong((s64)p->speed_x * p->speed_x + (s64)p->speed_y * p->speed_y + (s64)p->speed_z * p->speed_z);
    if (p->top_speed_goal < speed) {
        p->speed_x = (s64)p->speed_x * p->top_speed_goal / speed;
        p->speed_y = (s64)p->speed_y * p->top_speed_goal / speed;
        p->speed_z = (s64)p->speed_z * p->top_speed_goal / speed;
    }
}

/*
 * @routine 8005D180 RiderMoveRepeat
 * WHAT IT DOES: Plays a rider's move one frame on, over and over.
 * HOW: When the rider has turned round, the move starts again on the other side. A new move starts all his bones.
 *   Then each bone goes one frame on.
 * Entry: the rider, the move. Exit: 1 in the last frame of the move.
 */
s32 RiderMoveRepeat(Player *p, s16 move) {
    s32 done;
    s32 i;

    done = 0;
    if (p->rider_flags & MIRROR_WANTED) {
        if (!(p->rider_flags & MIRROR_ON)) {
            MOVE_NOW(p) = NO_MOVE;
            p->rider_flags |= MIRROR_ON;
        }
    } else if (p->rider_flags & MIRROR_ON) {
        MOVE_NOW(p) = NO_MOVE;
        p->rider_flags &= ~MIRROR_ON;
    }
    if (MOVE_NOW(p) != move) {
        MOVE_NOW(p) = move;
        p->limb_count = MotionBoneCount((s32 *)p->motions, move);
        for (i = 0; i < p->limb_count; i++) {
            BoneMotionStart((s32 *)p->motions, MOVE_NOW(p), i, &BONES(p)[i]);
        }
    }
    if (p->rider_flags & MIRROR_ON) {
        for (i = 0; i < p->limb_count; i++) {
            done |= BoneStepRepeatMirrored((s32 *)p->motions, MOVE_NOW(p), i, &BONES(p)[i]);
        }
    } else {
        for (i = 0; i < p->limb_count; i++) {
            done |= BoneStepRepeat((s32 *)p->motions, MOVE_NOW(p), i, &BONES(p)[i]);
        }
    }
    return done;
}

/*
 * @routine 8005D308 RiderMoveOnce
 * WHAT IT DOES: Plays a rider's move one frame on, once through.
 * HOW: When the rider has turned round, the move starts again on the other side. A new move starts all his bones.
 *   Then each bone goes one frame on. Only the last bone is asked whether the move is over.
 * Entry: the rider, the move. Exit: 1 when the move is over.
 */
s32 RiderMoveOnce(Player *p, s16 move) {
    s32 done;
    s32 i;

    if (p->rider_flags & MIRROR_WANTED) {
        if (!(p->rider_flags & MIRROR_ON)) {
            MOVE_NOW(p) = NO_MOVE;
            p->rider_flags |= MIRROR_ON;
        }
    } else if (p->rider_flags & MIRROR_ON) {
        MOVE_NOW(p) = NO_MOVE;
        p->rider_flags &= ~MIRROR_ON;
    }
    if (MOVE_NOW(p) != move) {
        MOVE_NOW(p) = move;
        p->limb_count = MotionBoneCount((s32 *)p->motions, move);
        for (i = 0; i < p->limb_count; i++) {
            BoneMotionStart((s32 *)p->motions, MOVE_NOW(p), i, &BONES(p)[i]);
        }
    }
    if (p->rider_flags & MIRROR_ON) {
        for (i = 0; i < p->limb_count; i++) {
            done = BoneStepOnceMirrored((s32 *)p->motions, MOVE_NOW(p), i, &BONES(p)[i]);
        }
    } else {
        for (i = 0; i < p->limb_count; i++) {
            done = BoneStepOnce((s32 *)p->motions, MOVE_NOW(p), i, &BONES(p)[i]);
        }
    }
    return done;
}

/*
 * @routine 8005D48C RiderMovePart
 * WHAT IT DOES: Puts a rider part of the way into a move, such as a lean that follows the stick.
 * HOW: When the rider has turned round, the move starts again on the other side. A new move starts all his bones.
 *   Then each bone is put that far on.
 * Entry: the rider, the move, the part, in 512ths. Exit: his bones.
 */
void RiderMovePart(Player *p, s16 move, s16 part) {
    s32 i;

    if (p->rider_flags & MIRROR_WANTED) {
        if (!(p->rider_flags & MIRROR_ON)) {
            MOVE_NOW(p) = NO_MOVE;
            p->rider_flags |= MIRROR_ON;
        }
    } else if (p->rider_flags & MIRROR_ON) {
        MOVE_NOW(p) = NO_MOVE;
        p->rider_flags &= ~MIRROR_ON;
    }
    if (MOVE_NOW(p) != move) {
        MOVE_NOW(p) = move;
        p->limb_count = MotionBoneCount((s32 *)p->motions, move);
        for (i = 0; i < p->limb_count; i++) {
            BoneMotionStart((s32 *)p->motions, MOVE_NOW(p), i, &BONES(p)[i]);
        }
    }
    if (p->rider_flags & MIRROR_ON) {
        for (i = 0; i < p->limb_count; i++) {
            BonePartMirrored((s32 *)p->motions, MOVE_NOW(p), i, &BONES(p)[i], part);
        }
    } else {
        for (i = 0; i < p->limb_count; i++) {
            BonePart((s32 *)p->motions, MOVE_NOW(p), i, &BONES(p)[i], part);
        }
    }
}

/*
 * @routine 8005D61C RiderModelsSet
 * WHAT IT DOES: Gives a rider's parts their models for this frame.
 * HOW: Each part takes its model, or that of the part on the other side when he stands the other way round. The head is
 *   the one of the face he makes, if the heads are loaded.
 * Entry: the rider. Exit: his parts' models, and what the head's model lies on in head_shapes and head_pictures.
 */
void RiderModelsSet(Player *p) {
    RaceMemory *race;
    s32 i;
    s32 head;

    race = SceneMemory();
    if (race->course == PLAIN_MODELS_COURSE) {
        if (p->rider_flags & MIRROR_ON) {
            p->rider_flags |= MODELS_MIRRORED;
            for (i = 0; i < PART_COUNT; i++) {
                PARTS(p)[i].lists = RiderPlainListsFind(p->body_kind, p->body_dress) + mirrored_parts[i];
            }
        } else {
            p->rider_flags &= ~MODELS_MIRRORED;
            for (i = 0; i < PART_COUNT; i++) {
                PARTS(p)[i].lists = RiderPlainListsFind(p->body_kind, p->body_dress) + i;
            }
        }
    } else {
        if (p->rider_flags & MIRROR_ON) {
            p->rider_flags |= MODELS_MIRRORED;
            for (i = 0; i < PART_COUNT; i++) {
                PARTS(p)[i].lists = RiderListsFind(p->body_kind, p->body_dress) + mirrored_parts[i];
            }
        } else {
            p->rider_flags &= ~MODELS_MIRRORED;
            for (i = 0; i < PART_COUNT; i++) {
                PARTS(p)[i].lists = RiderListsFind(p->body_kind, p->body_dress) + i;
            }
        }
    }
    head = face_heads[p->body_kind].head[p->face];
    if (head == 0 || p->face_shapes == 0) {
        p->head_shapes = p->body_shapes;
        p->head_pictures = p->body_pictures;
    } else {
        p->head_shapes = p->face_shapes;
        p->head_pictures = p->face_pictures;
        p->head_lists = (s32)(FaceListsFind(p->body_kind, p->body_dress) + head - 1);
    }
}

/*
 * @routine 8005D804 RiderFaceSet
 * WHAT IT DOES: Sets the face a rider makes.
 * HOW: Stores it.
 * Entry: the rider, the face, for how long. Exit: nothing.
 */
void RiderFaceSet(Player *p, s32 face, s32 time) {
    p->face = face;
    p->face_time = time;
}

/*
 * @routine 8005D810 RiderNothing
 * WHAT IT DOES: Nothing; two of the rider's states still call it.
 * HOW: It is empty.
 * Entry: nothing. Exit: nothing.
 */
void RiderNothing(void) {
}

/*
 * @routine 8005D818 RiderTrickDirection
 * WHAT IT DOES: Tells which way a rider pushes for a trick.
 * HOW: A person's stick must be all the way over: 0 and 1 are the sides, 2 and 3 up and down, 4 to 7 the corners. A
 *   computer
 *   rider's comes from a table, by his rider and the trick he has chosen.
 * Entry: the rider. Exit: the direction, or -1 for none.
 */
s16 RiderTrickDirection(Player *p) {
    s16 way;

    way = -1;
    if (p->is_computer != 0) {
        if ((p->computer_trick & 7) != 0) {
            return computer_trick_directions[p->computer_trick & 7][p->jump_spin_count];
        }
    } else {
        if (STICK(p).way.side == STICK_FULL) {
            way = 0;
        }
        if (STICK(p).way.side == -STICK_FULL) {
            way = 1;
        }
        if (STICK(p).way.up == STICK_FULL) {
            way = 2;
        }
        if (STICK(p).way.up == -STICK_FULL) {
            way = 3;
        }
        if (STICK(p).both == STICK_BOTH(STICK_FULL, STICK_FULL)) {
            way = 4;
        }
        if (STICK(p).both == STICK_BOTH(-STICK_FULL, STICK_FULL)) {
            way = 5;
        }
        if (STICK(p).both == STICK_BOTH(STICK_FULL, -STICK_FULL)) {
            way = 6;
        }
        if (STICK(p).both == STICK_BOTH(-STICK_FULL, -STICK_FULL)) {
            way = 7;
        }
    }
    return way;
}

/*
 * @routine 8005D8C8 RiderStruggle
 * WHAT IT DOES: Tells how hard a rider struggles to get free or up again in this frame.
 * HOW: 1, and 1 more for each way the stick has come all the way over since the last frame and for button A or B. A
 *   computer rider has 2 in one frame of four, by chance.
 * Entry: the rider. Exit: how hard.
 */
s16 RiderStruggle(Player *p) {
    s32 effort;

    effort = 1;
    if (p->is_computer != 0) {
        if ((RandomNext() & 3) == 0) {
            effort++;
        }
    } else {
        if (STICK(p).way.up == STICK_FULL && p->stick_across_last != STICK_FULL) {
            effort++;
        }
        if (STICK(p).way.up == -STICK_FULL && p->stick_across_last != -STICK_FULL) {
            effort++;
        }
        if (STICK(p).way.side == STICK_FULL && p->stick_along_last != STICK_FULL) {
            effort++;
        }
        if (STICK(p).way.side == -STICK_FULL && p->stick_along_last != -STICK_FULL) {
            effort++;
        }
        if (HELD(p) & 0xC000) {
            effort++;
        }
    }
    return effort;
}
