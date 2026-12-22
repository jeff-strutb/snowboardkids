/* The motions of models with joints: each bone goes from key to key, a turn about
 * an axis and a place to be at after so many frames. A model's own record of a bone
 * comes in two kinds: Motion, which points at its key, and BoneMotion, which counts
 * its keys. Every routine has a twin that changes left and right over. */
#include "sbk2.h"

#define ONE 0x2000         /* 1.0 in a turn */
#define KEY_NEW 0x8000     /* the key has not begun yet */
#define PART_ALL 512       /* all of the way, for the routines that go a part of it */
#define PLACE_SHIFT 10     /* from a place in the file to one in the game */

/* What a bone comes to, and in how many frames; one of 0 frames ends the row. */
typedef struct MotionKey {
    /* 0x00 */ u16 time;
    /* 0x02 */ s16 axis_x;  /* two angles that give the axis */
    /* 0x04 */ s16 axis_y;
    /* 0x06 */ s16 angle;   /* the turn about it */
    /* 0x08 */ u16 place;   /* into the file's places */
} MotionKey; /* 0x0A */

typedef struct Motion {
    /* 0x00 */ Xform from;  /* at the start of the key */
    /* 0x20 */ Xform now;
    /* 0x40 */ MotionKey *key;
    /* 0x44 */ Vec3s *places;
    /* 0x48 */ u16 left;       /* frames of the key still to come */
    /* 0x4A */ u16 angle_left; /* of its turn */
} Motion; /* 0x4C */

typedef struct BoneMotion {
    /* 0x00 */ Xform from;
    /* 0x20 */ Xform now;
    /* 0x40 */ u16 left;
    /* 0x42 */ u16 angle_left;
    /* 0x44 */ u16 key;
} BoneMotion; /* 0x48 */

/* A file of motions begins with words that say how far into it things lie. */
typedef struct MotionFile {
    /* 0x00 */ s32 links;      /* how the bones hang together */
    /* 0x04 */ s32 places;
    /* 0x08 */ s32 motions[1]; /* as many as it has */
} MotionFile;
#define FILE_PLACES 1  /* the same, as numbers of words */
#define FILE_MOTIONS 2

/* What a motion begins with; for each bone follows how far its keys are from here. */
typedef struct MotionHead {
    /* 0x00 */ u16 bones;
    /* 0x02 */ u16 links;      /* where its own begin in the file's */
} MotionHead;

s32 Sine(s16 angle); /* sine */
s32 Cosine(s16 angle); /* cosine */
void TurnJoin(Xform *a, Xform *b, Xform *out);

/*
 * @routine 8005DE60 MotionPlacesFind
 * WHAT IT DOES: Finds the places in a file of motions.
 * HOW: Its second word says where they are.
 * Entry: the file. Exit: the places.
 */
Vec3s *MotionPlacesFind(s32 *file) {
    return (Vec3s *)((u8 *)file + file[FILE_PLACES]);
}

/*
 * @routine 8005DE6C MotionKeysFind
 * WHAT IT DOES: Finds the keys of one bone in a motion.
 * HOW: A motion begins with two halves, then has for each bone how far its keys are from the motion's start.
 * Entry: the file, the motion, the bone. Exit: its first key.
 */
MotionKey *MotionKeysFind(s32 *file, s16 motion, s16 bone) {
    u16 *start;

    start = (u16 *)((u8 *)file + file[motion + FILE_MOTIONS]);
    return (MotionKey *)((u8 *)start + start[bone + 2]);
}

/*
 * @routine 8005DE98 MotionStart
 * WHAT IT DOES: Starts a bone on a motion.
 * HOW: Finds its places and keys and marks the first key as new.
 * Entry: the file, the motion, the bone, the bone's record. Exit: the record.
 */
void MotionStart(s32 *file, s16 motion, s16 bone, Motion *m) {
    m->places = MotionPlacesFind(file);
    m->key = MotionKeysFind(file, motion, bone);
    m->left = m->key->time + KEY_NEW;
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
 * WHAT IT DOES: Takes a bone one frame on in its motion, once through. Nothing is known to reach it.
 * HOW: A new key first puts the bone where the key says at once. After that the turn and the way still to go are
 *   shared out over the frames left; at the end the next key is taken.
 * Entry: the bone's record. Exit: 1 when the motion is over.
 */
s32 MotionStepOnce(Motion *m) {
    Xform turn;

    if (m->left & KEY_NEW) {
        m->left &= ~KEY_NEW;
        TurnAboutAxis(m->key->axis_x, m->key->axis_y, m->key->angle, &m->from);
        m->from.t.x = m->places[m->key->place].x << PLACE_SHIFT;
        m->from.t.y = m->places[m->key->place].y << PLACE_SHIFT;
        m->from.t.z = m->places[m->key->place].z << PLACE_SHIFT;
        m->now = m->from;
        if (m->left != 0) {
            m->key++;
            m->angle_left = m->key->angle;
        }
    } else {
        if (m->left == 0) {
            return 1;
        }
        m->angle_left -= m->angle_left / m->left;
        if (m->key->angle != m->angle_left) {
            TurnAboutAxis(m->key->axis_x, m->key->axis_y, m->key->angle - m->angle_left, &turn);
            TurnJoin(&m->from, &turn, &m->now);
        }
        m->now.t.x += ((m->places[m->key->place].x << PLACE_SHIFT) - m->now.t.x) / m->left;
        m->now.t.y += ((m->places[m->key->place].y << PLACE_SHIFT) - m->now.t.y) / m->left;
        m->now.t.z += ((m->places[m->key->place].z << PLACE_SHIFT) - m->now.t.z) / m->left;
        m->left--;
        if (m->left == 0) {
            m->left = m->key->time;
            m->from = m->now;
            if (m->left == 0) {
                return 1;
            }
            m->key++;
            m->angle_left = m->key->angle;
        }
    }
    return 0;
}

/*
 * @routine 8005E500 MotionStepOnceMirrored
 * WHAT IT DOES: Takes a bone one frame on in its motion, once through with left and right changed over. Nothing is
 *   known to reach it.
 * HOW: As MotionStepOnce, but the axis is seen in a mirror, the turn goes the other way and x is negative.
 * Entry: the bone's record. Exit: 1 when the motion is over.
 */
s32 MotionStepOnceMirrored(Motion *m) {
    Xform turn;

    if (m->left & KEY_NEW) {
        m->left &= ~KEY_NEW;
        TurnAboutAxis(m->key->axis_x, -m->key->axis_y, -m->key->angle, &m->from);
        m->from.t.x = -m->places[m->key->place].x << PLACE_SHIFT;
        m->from.t.y = m->places[m->key->place].y << PLACE_SHIFT;
        m->from.t.z = m->places[m->key->place].z << PLACE_SHIFT;
        m->now = m->from;
        if (m->left != 0) {
            m->key++;
            m->angle_left = m->key->angle;
        }
    } else {
        if (m->left == 0) {
            return 1;
        }
        m->angle_left -= m->angle_left / m->left;
        if (m->key->angle != m->angle_left) {
            TurnAboutAxis(m->key->axis_x, -m->key->axis_y, m->angle_left - m->key->angle, &turn);
            TurnJoin(&m->from, &turn, &m->now);
        }
        m->now.t.x += ((-m->places[m->key->place].x << PLACE_SHIFT) - m->now.t.x) / m->left;
        m->now.t.y += ((m->places[m->key->place].y << PLACE_SHIFT) - m->now.t.y) / m->left;
        m->now.t.z += ((m->places[m->key->place].z << PLACE_SHIFT) - m->now.t.z) / m->left;
        m->left--;
        if (m->left == 0) {
            m->left = m->key->time;
            m->from = m->now;
            if (m->left == 0) {
                return 1;
            }
            m->key++;
            m->angle_left = m->key->angle;
        }
    }
    return 0;
}

/*
 * @routine 8005E800 MotionPart
 * WHAT IT DOES: Puts a bone part of the way through a key.
 * HOW: A new key is taken as the start and the one after it as the end; the turn and the place are taken in that part.
 * Entry: the bone's record, the part, in 512ths. Exit: the record.
 */
void MotionPart(Motion *m, u16 part) {
    Xform turn;

    if (m->left & KEY_NEW) {
        m->left &= ~KEY_NEW;
        TurnAboutAxis(m->key->axis_x, m->key->axis_y, m->key->angle, &m->from);
        m->from.t.x = m->places[m->key->place].x << PLACE_SHIFT;
        m->from.t.y = m->places[m->key->place].y << PLACE_SHIFT;
        m->from.t.z = m->places[m->key->place].z << PLACE_SHIFT;
        m->now = m->from;
        m->key++;
        m->angle_left = m->key->angle;
    }
    m->angle_left = m->key->angle * part / PART_ALL;
    if (m->angle_left != 0) {
        TurnAboutAxis(m->key->axis_x, m->key->axis_y, m->angle_left, &turn);
        TurnJoin(&m->from, &turn, &m->now);
    }
    m->now.t.x = ((m->places[m->key->place].x << PLACE_SHIFT) - m->from.t.x) * part / PART_ALL + m->from.t.x;
    m->now.t.y = ((m->places[m->key->place].y << PLACE_SHIFT) - m->from.t.y) * part / PART_ALL + m->from.t.y;
    m->now.t.z = ((m->places[m->key->place].z << PLACE_SHIFT) - m->from.t.z) * part / PART_ALL + m->from.t.z;
}

/*
 * @routine 8005EA44 MotionPartMirrored
 * WHAT IT DOES: Puts a bone part of the way through a key with left and right changed over. Nothing is known to reach
 *   it.
 * HOW: As MotionPart, but the axis is seen in a mirror, the turn goes the other way and x is negative.
 * Entry: the bone's record, the part, in 512ths. Exit: the record.
 */
void MotionPartMirrored(Motion *m, u16 part) {
    Xform turn;

    if (m->left & KEY_NEW) {
        m->left &= ~KEY_NEW;
        TurnAboutAxis(m->key->axis_x, -m->key->axis_y, -m->key->angle, &m->from);
        m->from.t.x = -m->places[m->key->place].x << PLACE_SHIFT;
        m->from.t.y = m->places[m->key->place].y << PLACE_SHIFT;
        m->from.t.z = m->places[m->key->place].z << PLACE_SHIFT;
        m->now = m->from;
        m->key++;
        m->angle_left = m->key->angle;
    }
    m->angle_left = m->key->angle * part / PART_ALL;
    if (m->angle_left != 0) {
        TurnAboutAxis(m->key->axis_x, -m->key->axis_y, -m->angle_left, &turn);
        TurnJoin(&m->from, &turn, &m->now);
    }
    m->now.t.x = ((-m->places[m->key->place].x << PLACE_SHIFT) - m->from.t.x) * part / PART_ALL + m->from.t.x;
    m->now.t.y = ((m->places[m->key->place].y << PLACE_SHIFT) - m->from.t.y) * part / PART_ALL + m->from.t.y;
    m->now.t.z = ((m->places[m->key->place].z << PLACE_SHIFT) - m->from.t.z) * part / PART_ALL + m->from.t.z;
}

/*
 * @routine 8005ECB8 MotionStepRepeat
 * WHAT IT DOES: Takes a bone one frame on in its motion, over and over.
 * HOW: Starts the motion again when its last key is through, then goes on as MotionStepOnce does.
 * Entry: the file, the motion, the bone, its record. Exit: 1 in the last frame of the motion.
 */
s32 MotionStepRepeat(s32 *file, s16 motion, s16 bone, Motion *m) {
    Xform turn;

    if (m->left < 2 && m->key->time == 0) {
        MotionStart(file, motion, bone, m);
    }
    if (m->left & KEY_NEW) {
        m->left &= ~KEY_NEW;
        TurnAboutAxis(m->key->axis_x, m->key->axis_y, m->key->angle, &m->from);
        m->from.t.x = m->places[m->key->place].x << PLACE_SHIFT;
        m->from.t.y = m->places[m->key->place].y << PLACE_SHIFT;
        m->from.t.z = m->places[m->key->place].z << PLACE_SHIFT;
        m->now = m->from;
        if (m->left != 0) {
            m->key++;
            m->angle_left = m->key->angle;
        }
    } else if (m->left != 0) {
        m->angle_left -= m->angle_left / m->left;
        if (m->key->angle != m->angle_left) {
            TurnAboutAxis(m->key->axis_x, m->key->axis_y, m->key->angle - m->angle_left, &turn);
            TurnJoin(&m->from, &turn, &m->now);
        }
        m->now.t.x += ((m->places[m->key->place].x << PLACE_SHIFT) - m->now.t.x) / m->left;
        m->now.t.y += ((m->places[m->key->place].y << PLACE_SHIFT) - m->now.t.y) / m->left;
        m->now.t.z += ((m->places[m->key->place].z << PLACE_SHIFT) - m->now.t.z) / m->left;
        m->left--;
        if (m->left == 0) {
            m->left = m->key->time;
            m->from = m->now;
            if (m->left != 0) {
                m->key++;
                m->angle_left = m->key->angle;
            }
        }
    }
    if (m->left == 1 && m->key->time == 0) {
        return 1;
    }
    return 0;
}

/*
 * @routine 8005EFC4 MotionStepRepeatMirrored
 * WHAT IT DOES: Takes a bone one frame on in its motion, over and over with left and right changed over. Nothing is
 *   known to reach it.
 * HOW: As MotionStepRepeat, but the axis is seen in a mirror, the turn goes the other way and x is negative.
 * Entry: the file, the motion, the bone, its record. Exit: 1 in the last frame of the motion.
 */
s32 MotionStepRepeatMirrored(s32 *file, s16 motion, s16 bone, Motion *m) {
    Xform turn;

    if (m->left < 2 && m->key->time == 0) {
        MotionStart(file, motion, bone, m);
    }
    if (m->left & KEY_NEW) {
        m->left &= ~KEY_NEW;
        TurnAboutAxis(m->key->axis_x, -m->key->axis_y, -m->key->angle, &m->from);
        m->from.t.x = -m->places[m->key->place].x << PLACE_SHIFT;
        m->from.t.y = m->places[m->key->place].y << PLACE_SHIFT;
        m->from.t.z = m->places[m->key->place].z << PLACE_SHIFT;
        m->now = m->from;
        if (m->left != 0) {
            m->key++;
            m->angle_left = m->key->angle;
        }
    } else if (m->left != 0) {
        m->angle_left -= m->angle_left / m->left;
        if (m->key->angle != m->angle_left) {
            TurnAboutAxis(m->key->axis_x, -m->key->axis_y, m->angle_left - m->key->angle, &turn);
            TurnJoin(&m->from, &turn, &m->now);
        }
        m->now.t.x += ((-m->places[m->key->place].x << PLACE_SHIFT) - m->now.t.x) / m->left;
        m->now.t.y += ((m->places[m->key->place].y << PLACE_SHIFT) - m->now.t.y) / m->left;
        m->now.t.z += ((m->places[m->key->place].z << PLACE_SHIFT) - m->now.t.z) / m->left;
        m->left--;
        if (m->left == 0) {
            m->left = m->key->time;
            m->from = m->now;
            if (m->left != 0) {
                m->key++;
                m->angle_left = m->key->angle;
            }
        }
    }
    if (m->left == 1 && m->key->time == 0) {
        return 1;
    }
    return 0;
}

/*
 * @routine 8005F2FC BoneMotionStart
 * WHAT IT DOES: Starts a bone on a motion.
 * HOW: Goes to key 0 and marks it as new.
 * Entry: the file, the motion, the bone, its record. Exit: the record.
 */
void BoneMotionStart(s32 *file, s16 motion, s16 bone, BoneMotion *b) {
    b->key = 0;
    b->left = MotionKeysFind(file, motion, bone)->time + KEY_NEW;
}

/*
 * @routine 8005F344 BoneStepOnce
 * WHAT IT DOES: Takes a bone one frame on in its motion, once through.
 * HOW: A new key first puts the bone where the key says at once. After that the turn and the way still to go are
 *   shared out over the frames left; at the end the next key is taken.
 * Entry: the file, the motion, the bone, its record. Exit: 1 when the motion is over.
 */
s32 BoneStepOnce(s32 *file, s16 motion, s16 bone, BoneMotion *b) {
    Xform turn;
    MotionKey *keys;
    Vec3s *places;

    keys = MotionKeysFind(file, motion, bone);
    places = MotionPlacesFind(file);
    if (b->left & KEY_NEW) {
        b->left &= ~KEY_NEW;
        TurnAboutAxis(keys[b->key].axis_x, keys[b->key].axis_y, keys[b->key].angle, &b->from);
        b->from.t.x = places[keys[b->key].place].x << PLACE_SHIFT;
        b->from.t.y = places[keys[b->key].place].y << PLACE_SHIFT;
        b->from.t.z = places[keys[b->key].place].z << PLACE_SHIFT;
        b->now = b->from;
        if (b->left != 0) {
            b->key++;
            b->angle_left = keys[b->key].angle;
        }
    } else {
        if (b->left == 0) {
            return 1;
        }
        b->angle_left -= b->angle_left / b->left;
        if (keys[b->key].angle != b->angle_left) {
            TurnAboutAxis(keys[b->key].axis_x, keys[b->key].axis_y, keys[b->key].angle - b->angle_left, &turn);
            TurnJoin(&b->from, &turn, &b->now);
        }
        b->now.t.x += ((places[keys[b->key].place].x << PLACE_SHIFT) - b->now.t.x) / b->left;
        b->now.t.y += ((places[keys[b->key].place].y << PLACE_SHIFT) - b->now.t.y) / b->left;
        b->now.t.z += ((places[keys[b->key].place].z << PLACE_SHIFT) - b->now.t.z) / b->left;
        b->left--;
        if (b->left == 0) {
            b->left = keys[b->key].time;
            b->from = b->now;
            if (b->left == 0) {
                return 1;
            }
            b->key++;
            b->angle_left = keys[b->key].angle;
        }
    }
    return 0;
}

/*
 * @routine 8005F6DC BoneStepOnceMirrored
 * WHAT IT DOES: Takes a bone one frame on in its motion, once through with left and right changed over.
 * HOW: As BoneStepOnce, but the axis is seen in a mirror, the turn goes the other way and x is negative.
 * Entry: the file, the motion, the bone, its record. Exit: 1 when the motion is over.
 */
s32 BoneStepOnceMirrored(s32 *file, s16 motion, s16 bone, BoneMotion *b) {
    Xform turn;
    MotionKey *keys;
    Vec3s *places;

    keys = MotionKeysFind(file, motion, bone);
    places = MotionPlacesFind(file);
    if (b->left & KEY_NEW) {
        b->left &= ~KEY_NEW;
        TurnAboutAxis(keys[b->key].axis_x, -keys[b->key].axis_y, -keys[b->key].angle, &b->from);
        b->from.t.x = -places[keys[b->key].place].x << PLACE_SHIFT;
        b->from.t.y = places[keys[b->key].place].y << PLACE_SHIFT;
        b->from.t.z = places[keys[b->key].place].z << PLACE_SHIFT;
        b->now = b->from;
        if (b->left != 0) {
            b->key++;
            b->angle_left = keys[b->key].angle;
        }
    } else {
        if (b->left == 0) {
            return 1;
        }
        b->angle_left -= b->angle_left / b->left;
        if (keys[b->key].angle != b->angle_left) {
            TurnAboutAxis(keys[b->key].axis_x, -keys[b->key].axis_y, b->angle_left - keys[b->key].angle, &turn);
            TurnJoin(&b->from, &turn, &b->now);
        }
        b->now.t.x += ((-places[keys[b->key].place].x << PLACE_SHIFT) - b->now.t.x) / b->left;
        b->now.t.y += ((places[keys[b->key].place].y << PLACE_SHIFT) - b->now.t.y) / b->left;
        b->now.t.z += ((places[keys[b->key].place].z << PLACE_SHIFT) - b->now.t.z) / b->left;
        b->left--;
        if (b->left == 0) {
            b->left = keys[b->key].time;
            b->from = b->now;
            if (b->left == 0) {
                return 1;
            }
            b->key++;
            b->angle_left = keys[b->key].angle;
        }
    }
    return 0;
}

/*
 * @routine 8005FAA0 BonePart
 * WHAT IT DOES: Puts a bone part of the way through a key.
 * HOW: A new key is taken as the start and the one after it as the end; the turn and the place are taken in that part.
 * Entry: the file, the motion, the bone, its record, the part, in 512ths. Exit: the record.
 */
void BonePart(s32 *file, s16 motion, s16 bone, BoneMotion *b, s16 part) {
    Xform turn;
    MotionKey *keys;
    Vec3s *places;

    keys = MotionKeysFind(file, motion, bone);
    places = MotionPlacesFind(file);
    if (b->left & KEY_NEW) {
        b->left &= ~KEY_NEW;
        TurnAboutAxis(keys[b->key].axis_x, keys[b->key].axis_y, keys[b->key].angle, &b->from);
        b->from.t.x = places[keys[b->key].place].x << PLACE_SHIFT;
        b->from.t.y = places[keys[b->key].place].y << PLACE_SHIFT;
        b->from.t.z = places[keys[b->key].place].z << PLACE_SHIFT;
        b->now = b->from;
        b->key++;
        b->angle_left = keys[b->key].angle;
    }
    b->angle_left = keys[b->key].angle * part / PART_ALL;
    if (b->angle_left != 0) {
        TurnAboutAxis(keys[b->key].axis_x, keys[b->key].axis_y, b->angle_left, &turn);
        TurnJoin(&b->from, &turn, &b->now);
    }
    b->now.t.x = ((places[keys[b->key].place].x << PLACE_SHIFT) - b->from.t.x) * part / PART_ALL + b->from.t.x;
    b->now.t.y = ((places[keys[b->key].place].y << PLACE_SHIFT) - b->from.t.y) * part / PART_ALL + b->from.t.y;
    b->now.t.z = ((places[keys[b->key].place].z << PLACE_SHIFT) - b->from.t.z) * part / PART_ALL + b->from.t.z;
}

/*
 * @routine 8005FDAC BonePartMirrored
 * WHAT IT DOES: Puts a bone part of the way through a key with left and right changed over.
 * HOW: As BonePart, but the axis is seen in a mirror, the turn goes the other way and x is negative.
 * Entry: the file, the motion, the bone, its record, the part, in 512ths. Exit: the record.
 */
void BonePartMirrored(s32 *file, s16 motion, s16 bone, BoneMotion *b, u16 part) {
    Xform turn;
    MotionKey *keys;
    Vec3s *places;

    keys = MotionKeysFind(file, motion, bone);
    places = MotionPlacesFind(file);
    if (b->left & KEY_NEW) {
        b->left &= ~KEY_NEW;
        TurnAboutAxis(keys[b->key].axis_x, -keys[b->key].axis_y, -keys[b->key].angle, &b->from);
        b->from.t.x = -places[keys[b->key].place].x << PLACE_SHIFT;
        b->from.t.y = places[keys[b->key].place].y << PLACE_SHIFT;
        b->from.t.z = places[keys[b->key].place].z << PLACE_SHIFT;
        b->now = b->from;
        b->key++;
        b->angle_left = keys[b->key].angle;
    }
    b->angle_left = keys[b->key].angle * part / PART_ALL;
    if (b->angle_left != 0) {
        TurnAboutAxis(keys[b->key].axis_x, -keys[b->key].axis_y, -b->angle_left, &turn);
        TurnJoin(&b->from, &turn, &b->now);
    }
    b->now.t.x = ((-places[keys[b->key].place].x << PLACE_SHIFT) - b->from.t.x) * part / PART_ALL + b->from.t.x;
    b->now.t.y = ((places[keys[b->key].place].y << PLACE_SHIFT) - b->from.t.y) * part / PART_ALL + b->from.t.y;
    b->now.t.z = ((places[keys[b->key].place].z << PLACE_SHIFT) - b->from.t.z) * part / PART_ALL + b->from.t.z;
}

/*
 * @routine 800600E4 BoneStepRepeat
 * WHAT IT DOES: Takes a bone one frame on in its motion, over and over.
 * HOW: Starts the motion again when its last key is through, then goes on as BoneStepOnce does.
 * Entry: the file, the motion, the bone, its record. Exit: 1 in the last frame of the motion.
 */
s32 BoneStepRepeat(s32 *file, s16 motion, s16 bone, BoneMotion *b) {
    Xform turn;
    MotionKey *keys;
    Vec3s *places;

    keys = MotionKeysFind(file, motion, bone);
    places = MotionPlacesFind(file);
    if (b->left < 2 && keys[b->key].time == 0) {
        BoneMotionStart(file, motion, bone, b);
        keys = MotionKeysFind(file, motion, bone);
    }
    if (b->left & KEY_NEW) {
        b->left &= ~KEY_NEW;
        TurnAboutAxis(keys[b->key].axis_x, keys[b->key].axis_y, keys[b->key].angle, &b->from);
        b->from.t.x = places[keys[b->key].place].x << PLACE_SHIFT;
        b->from.t.y = places[keys[b->key].place].y << PLACE_SHIFT;
        b->from.t.z = places[keys[b->key].place].z << PLACE_SHIFT;
        b->now = b->from;
        if (b->left != 0) {
            b->key++;
            b->angle_left = keys[b->key].angle;
        }
    } else if (b->left != 0) {
        b->angle_left -= b->angle_left / b->left;
        if (keys[b->key].angle != b->angle_left) {
            TurnAboutAxis(keys[b->key].axis_x, keys[b->key].axis_y, keys[b->key].angle - b->angle_left, &turn);
            TurnJoin(&b->from, &turn, &b->now);
        }
        b->now.t.x += ((places[keys[b->key].place].x << PLACE_SHIFT) - b->now.t.x) / b->left;
        b->now.t.y += ((places[keys[b->key].place].y << PLACE_SHIFT) - b->now.t.y) / b->left;
        b->now.t.z += ((places[keys[b->key].place].z << PLACE_SHIFT) - b->now.t.z) / b->left;
        b->left--;
        if (b->left == 0) {
            b->left = keys[b->key].time;
            b->from = b->now;
            if (b->left != 0) {
                b->key++;
                b->angle_left = keys[b->key].angle;
            }
        }
    }
    if (b->left == 1 && keys[b->key].time == 0) {
        return 1;
    }
    return 0;
}

/*
 * @routine 80060504 BoneStepRepeatMirrored
 * WHAT IT DOES: Takes a bone one frame on in its motion, over and over with left and right changed over.
 * HOW: As BoneStepRepeat, but the axis is seen in a mirror, the turn goes the other way and x is negative.
 * Entry: the file, the motion, the bone, its record. Exit: 1 in the last frame of the motion.
 */
s32 BoneStepRepeatMirrored(s32 *file, s16 motion, s16 bone, BoneMotion *b) {
    Xform turn;
    MotionKey *keys;
    Vec3s *places;

    keys = MotionKeysFind(file, motion, bone);
    places = MotionPlacesFind(file);
    if (b->left < 2 && keys[b->key].time == 0) {
        BoneMotionStart(file, motion, bone, b);
        keys = MotionKeysFind(file, motion, bone);
    }
    if (b->left & KEY_NEW) {
        b->left &= ~KEY_NEW;
        TurnAboutAxis(keys[b->key].axis_x, -keys[b->key].axis_y, -keys[b->key].angle, &b->from);
        b->from.t.x = -places[keys[b->key].place].x << PLACE_SHIFT;
        b->from.t.y = places[keys[b->key].place].y << PLACE_SHIFT;
        b->from.t.z = places[keys[b->key].place].z << PLACE_SHIFT;
        b->now = b->from;
        if (b->left != 0) {
            b->key++;
            b->angle_left = keys[b->key].angle;
        }
    } else if (b->left != 0) {
        b->angle_left -= b->angle_left / b->left;
        if (keys[b->key].angle != b->angle_left) {
            TurnAboutAxis(keys[b->key].axis_x, -keys[b->key].axis_y, b->angle_left - keys[b->key].angle, &turn);
            TurnJoin(&b->from, &turn, &b->now);
        }
        b->now.t.x += ((-places[keys[b->key].place].x << PLACE_SHIFT) - b->now.t.x) / b->left;
        b->now.t.y += ((places[keys[b->key].place].y << PLACE_SHIFT) - b->now.t.y) / b->left;
        b->now.t.z += ((places[keys[b->key].place].z << PLACE_SHIFT) - b->now.t.z) / b->left;
        b->left--;
        if (b->left == 0) {
            b->left = keys[b->key].time;
            b->from = b->now;
            if (b->left != 0) {
                b->key++;
                b->angle_left = keys[b->key].angle;
            }
        }
    }
    if (b->left == 1 && keys[b->key].time == 0) {
        return 1;
    }
    return 0;
}

/*
 * @routine 80060950 MotionLinksFind
 * WHAT IT DOES: Finds how the bones of a motion hang together.
 * HOW: The motion's second half says which of the file's links are its own.
 * Entry: the file, the motion. Exit: its first link.
 */
u16 *MotionLinksFind(s32 *file, s16 motion) {
    s32 *start;

    start = file + motion;
    return (u16 *)((u8 *)file + ((MotionFile *)file)->links) + ((MotionHead *)((u8 *)file + start[FILE_MOTIONS]))->links;
}

/*
 * @routine 8006097C MotionBoneCount
 * WHAT IT DOES: Tells how many bones a motion moves.
 * HOW: Reads the motion's first half.
 * Entry: the file, the motion. Exit: how many.
 */
s32 MotionBoneCount(s32 *file, s16 motion) {
    s32 *start;

    start = file + motion;
    return ((MotionHead *)((u8 *)file + start[FILE_MOTIONS]))->bones;
}
