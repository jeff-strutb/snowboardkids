/* The motions of models with joints: each bone goes from key to key, a turn about
 * an axis and a place to be at after so many steps. An actor's joints and a rider's
 * bones are the same record; a joint keeps its keys, and a bone is told its file each
 * time. Every routine has a twin that changes left and right over.
 *
 * They are called in every tick. The first of two ticks shows the pose half way to the
 * one of the step, the last one brings it there to the bit and counts the step. A key
 * that is new shows at once and stays for the rest of its step. That a motion is over
 * is told in the last tick of a step only. */
#include "sbk2.h"

#define ONE 0x2000         /* 1.0 in a turn */
#define KEY_NEW 0x8000     /* the key has not begun yet */
#define PART_ALL 512       /* all of the way, for the routines that go a part of it */
#define PLACE_SHIFT 10     /* from a place in the file to one in the game */

/* BoneStep.half: what the first tick of a step has done; the last one sets it back */
enum {
    HALF_NONE = 0,
    HALF_GONE = 1,         /* half of the step, and the way in rest is to come */
    HALF_HELD = 2          /* it took a new key, which is all of this step */
};

/* The turn of a key, or a part of it, as a matrix; the place is left as it is. */
static void KeyTurn(const MotionKey *key, s32 angle, s32 mirrored, Xform *out) {
    if (mirrored) {
        TurnAboutAxis(key->axis_x, -key->axis_y, -angle, out);
    } else {
        TurnAboutAxis(key->axis_x, key->axis_y, angle, out);
    }
}

/* The place of a key. */
static void KeyPlace(const BoneStep *b, const MotionKey *key, s32 mirrored, Vec3i *out) {
    const Vec3s *place;

    place = &b->places[key->place];
    out->x = (mirrored ? -place->x : place->x) << PLACE_SHIFT;
    out->y = place->y << PLACE_SHIFT;
    out->z = place->z << PLACE_SHIFT;
}

/* Puts a bone where its new key says. */
static void KeyTake(BoneStep *b, s32 mirrored) {
    const MotionKey *key;

    b->left &= ~KEY_NEW;
    key = &b->keys[b->key];
    KeyTurn(key, key->angle, mirrored, &b->from);
    KeyPlace(b, key, mirrored, &b->from.t);
    b->now = b->from;
}

/* Goes on to the next key, for which left has been set. */
static void KeyNext(BoneStep *b) {
    b->key++;
    b->angle_left = b->keys[b->key].angle;
}

/* Turns a bone as far as is right with so much of the key's turn left. */
static void BoneTurnTo(BoneStep *b, u16 angle_left, s32 mirrored) {
    const MotionKey *key;
    Xform turn;

    key = &b->keys[b->key];
    if (key->angle != angle_left) {
        KeyTurn(key, key->angle - angle_left, mirrored, &turn);
        TurnJoin(&b->from, &turn, &b->now);
    }
}

/* What a bone goes in this step: its share of the way that is left. */
static void BoneWay(BoneStep *b, s32 mirrored, Vec3i *way) {
    KeyPlace(b, &b->keys[b->key], mirrored, way);
    way->x = (way->x - b->now.t.x) / b->left;
    way->y = (way->y - b->now.t.y) / b->left;
    way->z = (way->z - b->now.t.z) / b->left;
}

/* The first tick of a step in which a bone goes on: half of it, and nothing is counted. */
static void BoneGoHalf(BoneStep *b, s32 mirrored) {
    Vec3i way;

    BoneTurnTo(b, b->angle_left - TickPart(b->angle_left / b->left), mirrored);
    BoneWay(b, mirrored, &way);
    b->rest.x = way.x - TickPart(way.x);
    b->rest.y = way.y - TickPart(way.y);
    b->rest.z = way.z - TickPart(way.z);
    b->now.t.x += TickPart(way.x);
    b->now.t.y += TickPart(way.y);
    b->now.t.z += TickPart(way.z);
    b->half = HALF_GONE;
}

/* The last tick of it: the pose of the whole step, and the next key when this one is through.
 * left is 0 after it when there is none. */
static void BoneGo(BoneStep *b, s32 mirrored) {
    Vec3i way;

    b->angle_left -= b->angle_left / b->left;
    BoneTurnTo(b, b->angle_left, mirrored);
    if (b->half == HALF_GONE) {
        way = b->rest;
    } else {
        BoneWay(b, mirrored, &way);
    }
    b->half = HALF_NONE;
    b->now.t.x += way.x;
    b->now.t.y += way.y;
    b->now.t.z += way.z;
    b->left--;
    if (b->left == 0) {
        b->left = b->keys[b->key].time;
        b->from = b->now;
        if (b->left != 0) {
            KeyNext(b);
        }
    }
}

/* Takes a new key and goes on to the one after it, if there is one. */
static void BoneBegin(BoneStep *b, s32 mirrored) {
    KeyTake(b, mirrored);
    if (b->left != 0) {
        KeyNext(b);
    }
    b->half = TickLast() ? HALF_NONE : HALF_HELD;
}

/* One tick of a motion that is played once. Gives 1 when it is over. */
static s32 BoneOnce(BoneStep *b, s32 mirrored) {
    if (TickWhole()) {
        b->half = HALF_NONE;
    }
    if (b->half == HALF_HELD) {
        b->half = HALF_NONE;
        return 0;
    }
    if (b->left & KEY_NEW) {
        BoneBegin(b, mirrored);
        return 0;
    }
    if (b->left != 0) {
        if (!TickLast()) {
            BoneGoHalf(b, mirrored);
            return 0;
        }
        BoneGo(b, mirrored);
    }
    return TickLast() && b->left == 0;
}

/* One tick of a motion that is played over and over. Gives 1 in its last step. Where it starts again
 * the first tick still goes towards the last key, which is where a round begins. The new round is
 * the given motion's, which need not be the one that is through. */
static s32 BoneRepeat(const MotionFile *file, s16 motion, s16 bone, BoneStep *b, s32 mirrored) {
    s32 over;

    if (TickWhole()) {
        b->half = HALF_NONE;
    }
    if (b->half == HALF_HELD) {
        b->half = HALF_NONE;
    } else {
        over = b->left < 2 && b->keys[b->key].time == 0;
        if (over && b->left != 0 && !TickLast()) {
            BoneGoHalf(b, mirrored);
        } else {
            if (over) {
                MotionStart(file, motion, bone, b);
            }
            if (b->left & KEY_NEW) {
                BoneBegin(b, mirrored);
            } else if (b->left != 0) {
                if (TickLast()) {
                    BoneGo(b, mirrored);
                } else {
                    BoneGoHalf(b, mirrored);
                }
            }
        }
    }
    return TickLast() && b->left == 1 && b->keys[b->key].time == 0;
}

/* Puts a bone part of the way from its key to the next. */
static void BoneAt(BoneStep *b, s32 part, s32 mirrored) {
    const MotionKey *key;
    Xform turn;
    Vec3i to;

    if (b->left & KEY_NEW) {
        KeyTake(b, mirrored);
        KeyNext(b);
    }
    b->half = HALF_NONE;
    key = &b->keys[b->key];
    b->angle_left = key->angle * part / PART_ALL;
    if (b->angle_left != 0) {
        KeyTurn(key, b->angle_left, mirrored, &turn);
        TurnJoin(&b->from, &turn, &b->now);
    }
    KeyPlace(b, key, mirrored, &to);
    b->now.t.x = (to.x - b->from.t.x) * part / PART_ALL + b->from.t.x;
    b->now.t.y = (to.y - b->from.t.y) * part / PART_ALL + b->from.t.y;
    b->now.t.z = (to.z - b->from.t.z) * part / PART_ALL + b->from.t.z;
}

/* Finds the keys and places of a rider's bone, whose record may have come from a file. */
static void BoneFind(const MotionFile *file, s16 motion, s16 bone, BoneMotion *b) {
    b->keys = MotionKeysFind(file, motion, bone);
    b->places = MotionPlacesFind(file);
}

/*
 * @routine 8005DE60 MotionPlacesFind
 * WHAT IT DOES: Finds the places in a file of motions.
 * HOW: The file has them.
 * Entry: the file. Exit: the places.
 */
const Vec3s *MotionPlacesFind(const MotionFile *file) {
    return file->places;
}

/*
 * @routine 8005DE6C MotionKeysFind
 * WHAT IT DOES: Finds the keys of one bone in a motion.
 * HOW: A motion has a row of keys for each bone.
 * Entry: the file, the motion, the bone. Exit: its first key.
 */
const MotionKey *MotionKeysFind(const MotionFile *file, s16 motion, s16 bone) {
    return file->motions[motion].keys[bone];
}

/*
 * @routine 8005DE98 MotionStart
 * WHAT IT DOES: Starts a joint on a motion.
 * HOW: Finds its places and keys and marks the first key as new.
 * Entry: the file, the motion, the bone, the joint's record. Exit: the record.
 */
void MotionStart(const MotionFile *file, s16 motion, s16 bone, BoneStep *m) {
    BoneFind(file, motion, bone, m);
    m->key = 0;
    m->left = m->keys[0].time + KEY_NEW;
    m->half = HALF_NONE;
}

/*
 * @routine 8005DF10 TurnAboutAxis
 * WHAT IT DOES: Makes the matrix of a turn about any axis.
 * HOW: The axis comes from two angles; the nine numbers are the usual ones of a turn about an axis of length 1.
 * Entry: the two angles of the axis, the turn, where the matrix goes. Exit: the matrix; the place is left as it is.
 */
void TurnAboutAxis(s16 axis_x, s16 axis_y, s16 angle, Xform *out) {
    Vec3i axis;
    s32 sin_x;
    s32 sin_y;
    s32 cos_x;
    s32 cos_y;
    s32 sine;
    s32 cosine;
    s32 rest;
    s32 xy;
    s32 yz;
    s32 zx;
    s32 square;
    s32 part;

    sin_x = Sine(-axis_x);
    sin_y = Sine(-axis_y);
    cos_x = Cosine(-axis_x);
    cos_y = Cosine(-axis_y);
    sine = Sine(angle);
    cosine = Cosine(angle);
    axis.x = sin_x * sin_y / ONE;
    axis.y = cos_x;
    axis.z = sin_x * cos_y / ONE;
    rest = ONE - cosine;
    xy = axis.x * axis.y / ONE * rest / ONE;
    yz = axis.y * axis.z / ONE * rest / ONE;
    zx = axis.z * axis.x / ONE * rest / ONE;
    square = axis.x * axis.x / ONE;
    part = axis.x * sine / ONE;
    out->m[0][0] = square + cosine * (ONE - square) / ONE;
    out->m[2][1] = yz - part;
    out->m[1][2] = yz + part;
    square = axis.y * axis.y / ONE;
    part = axis.y * sine / ONE;
    out->m[1][1] = square + cosine * (ONE - square) / ONE;
    out->m[2][0] = zx + part;
    out->m[0][2] = zx - part;
    square = axis.z * axis.z / ONE;
    part = axis.z * sine / ONE;
    out->m[2][2] = square + cosine * (ONE - square) / ONE;
    out->m[1][0] = xy - part;
    out->m[0][1] = xy + part;
}

/*
 * @routine 8005E22C MotionStepOnce
 * WHAT IT DOES: Takes a joint one tick on in its motion, once through. Nothing is known to reach it.
 * HOW: A new key first puts the joint where the key says at once. After that the turn and the way still to go are
 *   shared out over the steps left; at the end the next key is taken.
 * Entry: the joint's record. Exit: 1 when the motion is over.
 */
s32 MotionStepOnce(BoneStep *m) {
    return BoneOnce(m, FALSE);
}

/*
 * @routine 8005E500 MotionStepOnceMirrored
 * WHAT IT DOES: Takes a joint one tick on in its motion, once through with left and right changed over. Nothing is
 *   known to reach it.
 * HOW: As MotionStepOnce, but the axis is seen in a mirror, the turn goes the other way and x is negative.
 * Entry: the joint's record. Exit: 1 when the motion is over.
 */
s32 MotionStepOnceMirrored(BoneStep *m) {
    return BoneOnce(m, TRUE);
}

/*
 * @routine 8005E800 MotionPart
 * WHAT IT DOES: Puts a joint part of the way through a key.
 * HOW: A new key is taken as the start and the one after it as the end; the turn and the place are taken in that part.
 * Entry: the joint's record, the part, in 512ths. Exit: the record.
 */
void MotionPart(BoneStep *m, u16 part) {
    BoneAt(m, part, FALSE);
}

/*
 * @routine 8005EA44 MotionPartMirrored
 * WHAT IT DOES: Puts a joint part of the way through a key with left and right changed over. Nothing is known to reach
 *   it.
 * HOW: As MotionPart, but the axis is seen in a mirror, the turn goes the other way and x is negative.
 * Entry: the joint's record, the part, in 512ths. Exit: the record.
 */
void MotionPartMirrored(BoneStep *m, u16 part) {
    BoneAt(m, part, TRUE);
}

/*
 * @routine 8005ECB8 MotionStepRepeat
 * WHAT IT DOES: Takes a joint one tick on in its motion, over and over.
 * HOW: Starts the motion again when its last key is through, then goes on as MotionStepOnce does.
 * Entry: the file, the motion, the bone, its record. Exit: 1 in the last step of the motion.
 */
s32 MotionStepRepeat(const MotionFile *file, s16 motion, s16 bone, BoneStep *m) {
    return BoneRepeat(file, motion, bone, m, FALSE);
}

/*
 * @routine 8005EFC4 MotionStepRepeatMirrored
 * WHAT IT DOES: Takes a joint one tick on in its motion, over and over with left and right changed over. Nothing is
 *   known to reach it.
 * HOW: As MotionStepRepeat, but the axis is seen in a mirror, the turn goes the other way and x is negative.
 * Entry: the file, the motion, the bone, its record. Exit: 1 in the last step of the motion.
 */
s32 MotionStepRepeatMirrored(const MotionFile *file, s16 motion, s16 bone, BoneStep *m) {
    return BoneRepeat(file, motion, bone, m, TRUE);
}

/*
 * @routine 8005F2FC BoneMotionStart
 * WHAT IT DOES: Starts a bone on a motion.
 * HOW: Goes to key 0 and marks it as new.
 * Entry: the file, the motion, the bone, its record. Exit: the record.
 */
void BoneMotionStart(const MotionFile *file, s16 motion, s16 bone, BoneMotion *b) {
    MotionStart(file, motion, bone, b);
}

/*
 * @routine 8005F344 BoneStepOnce
 * WHAT IT DOES: Takes a bone one tick on in its motion, once through.
 * HOW: As MotionStepOnce, with the keys of the file and the motion given.
 * Entry: the file, the motion, the bone, its record. Exit: 1 when the motion is over.
 */
s32 BoneStepOnce(const MotionFile *file, s16 motion, s16 bone, BoneMotion *b) {
    BoneFind(file, motion, bone, b);
    return BoneOnce(b, FALSE);
}

/*
 * @routine 8005F6DC BoneStepOnceMirrored
 * WHAT IT DOES: Takes a bone one tick on in its motion, once through with left and right changed over.
 * HOW: As BoneStepOnce, but the axis is seen in a mirror, the turn goes the other way and x is negative.
 * Entry: the file, the motion, the bone, its record. Exit: 1 when the motion is over.
 */
s32 BoneStepOnceMirrored(const MotionFile *file, s16 motion, s16 bone, BoneMotion *b) {
    BoneFind(file, motion, bone, b);
    return BoneOnce(b, TRUE);
}

/*
 * @routine 8005FAA0 BonePart
 * WHAT IT DOES: Puts a bone part of the way through a key.
 * HOW: As MotionPart, with the keys of the file and the motion given.
 * Entry: the file, the motion, the bone, its record, the part, in 512ths. Exit: the record.
 */
void BonePart(const MotionFile *file, s16 motion, s16 bone, BoneMotion *b, s16 part) {
    BoneFind(file, motion, bone, b);
    BoneAt(b, part, FALSE);
}

/*
 * @routine 8005FDAC BonePartMirrored
 * WHAT IT DOES: Puts a bone part of the way through a key with left and right changed over.
 * HOW: As BonePart, but the axis is seen in a mirror, the turn goes the other way and x is negative.
 * Entry: the file, the motion, the bone, its record, the part, in 512ths. Exit: the record.
 */
void BonePartMirrored(const MotionFile *file, s16 motion, s16 bone, BoneMotion *b, u16 part) {
    BoneFind(file, motion, bone, b);
    BoneAt(b, part, TRUE);
}

/*
 * @routine 800600E4 BoneStepRepeat
 * WHAT IT DOES: Takes a bone one tick on in its motion, over and over.
 * HOW: As MotionStepRepeat, with the keys of the file and the motion given.
 * Entry: the file, the motion, the bone, its record. Exit: 1 in the last step of the motion.
 */
s32 BoneStepRepeat(const MotionFile *file, s16 motion, s16 bone, BoneMotion *b) {
    BoneFind(file, motion, bone, b);
    return BoneRepeat(file, motion, bone, b, FALSE);
}

/*
 * @routine 80060504 BoneStepRepeatMirrored
 * WHAT IT DOES: Takes a bone one tick on in its motion, over and over with left and right changed over.
 * HOW: As BoneStepRepeat, but the axis is seen in a mirror, the turn goes the other way and x is negative.
 * Entry: the file, the motion, the bone, its record. Exit: 1 in the last step of the motion.
 */
s32 BoneStepRepeatMirrored(const MotionFile *file, s16 motion, s16 bone, BoneMotion *b) {
    BoneFind(file, motion, bone, b);
    return BoneRepeat(file, motion, bone, b, TRUE);
}

/*
 * @routine 80060950 MotionLinksFind
 * WHAT IT DOES: Finds how the bones of a motion hang together.
 * HOW: The motion has them.
 * Entry: the file, the motion. Exit: its first link.
 */
const PartLink *MotionLinksFind(const MotionFile *file, s16 motion) {
    return file->motions[motion].links;
}

/*
 * @routine 8006097C MotionBoneCount
 * WHAT IT DOES: Tells how many bones a motion moves.
 * HOW: The motion has it.
 * Entry: the file, the motion. Exit: how many.
 */
s32 MotionBoneCount(const MotionFile *file, s16 motion) {
    return file->motions[motion].bone_count;
}
