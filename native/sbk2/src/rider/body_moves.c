/* What a rider's body does: the move it plays, the models it wears and the way the
 * stick points, turned into numbers the states can use. */
#include "ride.h"

#define PART_COUNT 16   /* without the board */

/* For each part of the body the one on the other side; behind it lie the directions of a
 * computer rider's tricks: a row for each trick from 1, a direction for each spin of the jump. */
typedef struct MirrorsAndTricks {
    u8 part[PART_COUNT];
    s8 trick_ways[7][8];
} MirrorsAndTricks;

extern u8 face_heads[][5];      /* for a rider: the head he wears with each face, from 1; 0 is none */
extern MirrorsAndTricks mirrored_parts;

/* A rider who has turned round starts his move again on the other side, and a new move
 * starts all his bones. */
static void MoveBegin(Player *p, s16 move) {
    s32 i;

    if (p->rider_flags & BACKWARDS) {
        if (!(p->rider_flags & MIRROR_ON)) {
            p->pose = NEW_POSE;
            p->rider_flags |= MIRROR_ON;
        }
    } else if (p->rider_flags & MIRROR_ON) {
        p->pose = NEW_POSE;
        p->rider_flags &= ~MIRROR_ON;
    }
    if (p->pose != move) {
        p->pose = move;
        p->limb_count = MotionBoneCount(p->motions, move);
        for (i = 0; i < p->limb_count; i++) {
            BoneMotionStart(p->motions, p->pose, i, &p->bones[i]);
        }
    }
}

/*
 * @routine 8005D03C RiderSpeedLimit
 * WHAT IT DOES: Keeps a rider's speed from going over his top speed.
 * HOW: Takes the length of the speed; when it is over, all three parts are cut down alike.
 * Entry: the rider. Exit: his speed, in speed.x, speed.y and speed.z.
 */
void RiderSpeedLimit(Player *p) {
    s32 speed;

    speed = SquareRootLong((s64)p->speed.x * p->speed.x + (s64)p->speed.y * p->speed.y + (s64)p->speed.z * p->speed.z);
    if (p->top_speed_goal < speed) {
        p->speed.x = (s64)p->speed.x * p->top_speed_goal / speed;
        p->speed.y = (s64)p->speed.y * p->top_speed_goal / speed;
        p->speed.z = (s64)p->speed.z * p->top_speed_goal / speed;
    }
}

/*
 * @routine 8005D180 RiderMoveRepeat
 * WHAT IT DOES: Plays a rider's move one tick on, over and over.
 * HOW: When the rider has turned round, the move starts again on the other side. A new move starts all his bones.
 *   Then each bone goes on.
 * Entry: the rider, the move. Exit: 1 in the last tick of the move's last step.
 */
s32 RiderMoveRepeat(Player *p, s16 move) {
    s32 done;
    s32 i;

    done = 0;
    MoveBegin(p, move);
    if (p->rider_flags & MIRROR_ON) {
        for (i = 0; i < p->limb_count; i++) {
            done |= BoneStepRepeatMirrored(p->motions, p->pose, i, &p->bones[i]);
        }
    } else {
        for (i = 0; i < p->limb_count; i++) {
            done |= BoneStepRepeat(p->motions, p->pose, i, &p->bones[i]);
        }
    }
    return done && TickLast();
}

/*
 * @routine 8005D308 RiderMoveOnce
 * WHAT IT DOES: Plays a rider's move one tick on, once through.
 * HOW: When the rider has turned round, the move starts again on the other side. A new move starts all his bones.
 *   Then each bone goes on. Only the last bone is asked whether the move is over.
 * Entry: the rider, the move. Exit: 1 when the move is over, in the last tick of a step.
 */
s32 RiderMoveOnce(Player *p, s16 move) {
    s32 done;
    s32 i;

    done = 0;
    MoveBegin(p, move);
    if (p->rider_flags & MIRROR_ON) {
        for (i = 0; i < p->limb_count; i++) {
            done = BoneStepOnceMirrored(p->motions, p->pose, i, &p->bones[i]);
        }
    } else {
        for (i = 0; i < p->limb_count; i++) {
            done = BoneStepOnce(p->motions, p->pose, i, &p->bones[i]);
        }
    }
    return done && TickLast();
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

    MoveBegin(p, move);
    if (p->rider_flags & MIRROR_ON) {
        for (i = 0; i < p->limb_count; i++) {
            BonePartMirrored(p->motions, p->pose, i, &p->bones[i], part);
        }
    } else {
        for (i = 0; i < p->limb_count; i++) {
            BonePart(p->motions, p->pose, i, &p->bones[i], part);
        }
    }
}

/*
 * @routine 8005D61C RiderModelsSet
 * WHAT IT DOES: Gives a rider's parts their models for this tick.
 * HOW: Each part takes its model, or that of the part on the other side when he stands the other way round. The head is
 *   the one of the face he makes, if the heads are loaded.
 * Entry: the rider. Exit: his parts' models, and what the head's model lies on in parts[BODY_HEAD].
 */
void RiderModelsSet(Player *p) {
    const ModelLists *lists;
    Race *race;
    s32 i;
    s32 head;

    race = SceneMemory();
    if (race->mode == MODE_INTRO) {
        lists = RiderPlainListsFind(p->body_kind, p->body_dress);
    } else {
        lists = RiderListsFind(p->body_kind, p->body_dress);
    }
    if (p->rider_flags & MIRROR_ON) {
        p->rider_flags |= MODELS_MIRRORED;
        for (i = 0; i < PART_COUNT; i++) {
            p->parts[i].lists = lists + mirrored_parts.part[i];
        }
    } else {
        p->rider_flags &= ~MODELS_MIRRORED;
        for (i = 0; i < PART_COUNT; i++) {
            p->parts[i].lists = lists + i;
        }
    }
    head = face_heads[p->body_kind][p->face];
    if (head == 0 || p->face_shapes == NULL) {
        p->parts[BODY_HEAD].shapes = p->body_shapes;
        p->parts[BODY_HEAD].pictures = p->body_pictures;
    } else {
        p->parts[BODY_HEAD].shapes = p->face_shapes;
        p->parts[BODY_HEAD].pictures = p->face_pictures;
        p->parts[BODY_HEAD].lists = FaceListsFind(p->body_kind, p->body_dress) + head - 1;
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
 *   computer rider's comes from a table, by his rider and the trick he has chosen.
 * Entry: the rider. Exit: the direction, or -1 for none.
 */
s16 RiderTrickDirection(Player *p) {
    s16 way;

    way = -1;
    if (p->is_computer != 0) {
        if ((p->computer_trick & 7) != 0) {
            return mirrored_parts.trick_ways[(p->computer_trick & 7) - 1][p->jump_spin_count];
        }
    } else {
        if (p->stick_along == STICK_FULL) {
            way = 0;
        }
        if (p->stick_along == -STICK_FULL) {
            way = 1;
        }
        if (p->stick_across == STICK_FULL) {
            way = 2;
        }
        if (p->stick_across == -STICK_FULL) {
            way = 3;
        }
        if (p->stick_across == STICK_FULL && p->stick_along == STICK_FULL) {
            way = 4;
        }
        if (p->stick_across == -STICK_FULL && p->stick_along == STICK_FULL) {
            way = 5;
        }
        if (p->stick_across == STICK_FULL && p->stick_along == -STICK_FULL) {
            way = 6;
        }
        if (p->stick_across == -STICK_FULL && p->stick_along == -STICK_FULL) {
            way = 7;
        }
    }
    return way;
}

/*
 * @routine 8005D8C8 RiderStruggle
 * WHAT IT DOES: Tells how hard a rider struggles to get free or up again in this step.
 * HOW: Asked in the last tick of a step. 1, and 1 more for each way the stick has come all the way over since the step
 *   before and for button A or B. A computer rider has 2 in one step of four, by chance.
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
        if (p->stick_across == STICK_FULL && p->stick_across_last != STICK_FULL) {
            effort++;
        }
        if (p->stick_across == -STICK_FULL && p->stick_across_last != -STICK_FULL) {
            effort++;
        }
        if (p->stick_along == STICK_FULL && p->stick_along_last != STICK_FULL) {
            effort++;
        }
        if (p->stick_along == -STICK_FULL && p->stick_along_last != -STICK_FULL) {
            effort++;
        }
        if (p->buttons_held & ~p->buttons_last & (BUTTON_A | BUTTON_B)) {
            effort++;
        }
    }
    return effort;
}
