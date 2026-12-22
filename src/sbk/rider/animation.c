/* A rider's animations: the turns of the joints read from packed frames, a step
 * at a time or blended between two animations.
 *
 * An animation is a count of frames, then the frames. A frame is the places of
 * the first two joints (three halfwords each) and the turns of twelve joints
 * (two halfwords each: three angles of eight bits and three low bits). */
#include "sbk.h"

#define JOINTS 12               /* what an animation moves */
#define UPPER 6                 /* the joints from here on can move by themselves */
#define FRAME_TIME 1

extern s16 rider_motion_files[];        /* each rider's animation file */
extern Vec3i blend_places[2][2];  /* the two frames being blended: places */
extern Vec3i blend_turns[2][14]; /* and turns */
extern u8 joint_counts[];         /* each character's count of joints */
extern u8 *joint_parents[];        /* what each joint hangs on */
extern u8 *joint_mirrors[];        /* each joint's twin on the other side */
extern Vec3s *joint_places[];     /* where each joint sits */

void *MemoryAddress(s32 file);

/*
 * @routine 80081E40 RiderMotionStart
 * WHAT IT DOES: Starts an animation for a rider.
 * HOW: The file opens with a table of offsets in halfwords. The count of frames
 *   is kept one higher than it is, for the step RiderMotionLoop takes first.
 * Entry: the rider; id, the animation. Exit: nothing.
 */
void RiderMotionStart(Player *p, s32 id) {
    s16 *data;
    u16 *table;
    s32 count;

    table = MemoryAddress(rider_motion_files[p->number]);
    data = (s16 *)(table[id] + table);
    count = *data;
    p->motion_frames_left = count;
    p->motion_frames_left++;
    p->motion_frames = count;
    data++;
    p->motion_at = p->motion_start = (s32)data - (s32)MemoryAddress(rider_motion_files[p->number]);
    p->motion_frame_wait = 0;
    p->motion = id;
}

/*
 * @routine 80081EF4 RiderMotionFrameNext
 * WHAT IT DOES: Puts the next frame of a rider's animation on the joints.
 * HOW: Unpacks two places and twelve turns, moves the reading place on, and
 *   gives joints 12 and 13 the first joint's turn.
 * Entry: the rider. Exit: nothing.
 */
void RiderMotionFrameNext(Player *p) {
    s16 *data;
    s32 i;
    s32 a;
    s32 b;

    data = (s16 *)((s32)MemoryAddress(rider_motion_files[p->number]) + p->motion_at);
    p->motion_frame_wait = p->motion_frame_time = FRAME_TIME;
    for (i = 0; i < 2; i++) {
        p->joints[i].x = *data++ << 14;
        p->joints[i].y = *data++ << 14;
        p->joints[i].z = *data++ << 14;
    }
    for (i = 0; i < JOINTS; i++) {
        a = *data++;
        b = *data++;
        p->joints[i].rx = (a >> 4) & 0xFF0;
        p->joints[i].ry = (a << 4) & 0xFF0;
        p->joints[i].rz = (b >> 4) & 0xFF0;
        if (b & 1) {
            p->joints[i].rx += 8;
        }
        if (b & 2) {
            p->joints[i].ry += 8;
        }
        if (b & 4) {
            p->joints[i].rz += 8;
        }
    }
    p->motion_at = (s32)data - (s32)MemoryAddress(rider_motion_files[p->number]);
    p->joints[12].rx = p->joints[13].rx = p->joints[0].rx;
    p->joints[12].ry = p->joints[13].ry = p->joints[0].ry;
    p->joints[12].rz = p->joints[13].rz = p->joints[0].rz;
}

/*
 * @routine 80082070 RiderMotionUpperFrameNext
 * WHAT IT DOES: Puts the next frame of an animation on the upper joints only.
 * HOW: As RiderMotionFrameNext, but skips the places and the first six turns.
 * Entry: the rider. Exit: nothing.
 */
void RiderMotionUpperFrameNext(Player *p) {
    s16 *data;
    s32 i;
    s32 a;
    s32 b;

    data = (s16 *)((s32)MemoryAddress(rider_motion_files[p->number]) + p->motion_at);
    p->motion_frame_wait = p->motion_frame_time = FRAME_TIME;
    data += 2 * 3 + UPPER * 2;
    for (i = UPPER; i < JOINTS; i++) {
        a = *data++;
        b = *data++;
        p->joints[i].rx = (a >> 4) & 0xFF0;
        p->joints[i].ry = (a << 4) & 0xFF0;
        p->joints[i].rz = (b >> 4) & 0xFF0;
        if (b & 1) {
            p->joints[i].rx += 8;
        }
        if (b & 2) {
            p->joints[i].ry += 8;
        }
        if (b & 4) {
            p->joints[i].rz += 8;
        }
    }
    p->motion_at = (s32)data - (s32)MemoryAddress(rider_motion_files[p->number]);
}

/*
 * @routine 80082184 RiderMotionBlend
 * WHAT IT DOES: Sets all twelve joints between the first two frames of an
 *   animation. Nothing is known to reach it.
 * HOW: Unpacks both frames, then adds amount / whole of the way from one to the
 *   other, turns the short way round.
 * Entry: the rider; id, the animation; amount, whole, how far. Exit: nothing.
 */
void RiderMotionBlend(Player *p, s32 id, s32 amount, s32 whole) {
    s16 *data;
    u16 *table;
    s32 i;
    s32 frame;
    s32 a;
    s32 b;
    s32 turn;

    table = MemoryAddress(rider_motion_files[p->number]);
    data = (s16 *)(table[id] + table);
    data++;
    for (frame = 0; frame < 2; frame++) {
        for (i = 0; i < 2; i++) {
            blend_places[frame][i].x = *data++ << 14;
            blend_places[frame][i].y = *data++ << 14;
            blend_places[frame][i].z = *data++ << 14;
        }
        for (i = 0; i < JOINTS; i++) {
            a = *data++;
            b = *data++;
            blend_turns[frame][i].x = (a >> 4) & 0xFF0;
            blend_turns[frame][i].y = (a << 4) & 0xFF0;
            blend_turns[frame][i].z = (b >> 4) & 0xFF0;
            if (b & 1) {
                blend_turns[frame][i].x += 8;
            }
            if (b & 2) {
                blend_turns[frame][i].y += 8;
            }
            if (b & 4) {
                blend_turns[frame][i].z += 8;
            }
        }
    }
    for (i = 0; i < JOINTS; i++) {
        turn = blend_turns[1][i].x - blend_turns[0][i].x;
        turn &= 0xFFF;
        if (turn > 0x800) {
            turn -= 0x1000;
        }
        p->joints[i].rx = blend_turns[0][i].x + turn * amount / whole;
        turn = blend_turns[1][i].y - blend_turns[0][i].y;
        turn &= 0xFFF;
        if (turn > 0x800) {
            turn -= 0x1000;
        }
        p->joints[i].ry = blend_turns[0][i].y + turn * amount / whole;
        turn = blend_turns[1][i].z - blend_turns[0][i].z;
        turn &= 0xFFF;
        if (turn > 0x800) {
            turn -= 0x1000;
        }
        p->joints[i].rz = blend_turns[0][i].z + turn * amount / whole;
    }
    p->joints[0].x = (blend_places[1][0].x - blend_places[0][0].x) * amount / whole + blend_places[0][0].x;
    p->joints[0].y = (blend_places[1][0].y - blend_places[0][0].y) * amount / whole + blend_places[0][0].y;
    p->joints[0].z = (blend_places[1][0].z - blend_places[0][0].z) * amount / whole + blend_places[0][0].z;
    p->joints[1].x = (blend_places[1][1].x - blend_places[0][1].x) * amount / whole + blend_places[0][1].x;
    p->joints[1].y = (blend_places[1][1].y - blend_places[0][1].y) * amount / whole + blend_places[0][1].y;
    p->joints[1].z = (blend_places[1][1].z - blend_places[0][1].z) * amount / whole + blend_places[0][1].z;
    p->joints[12].rx = p->joints[13].rx = p->joints[0].rx;
    p->joints[12].ry = p->joints[13].ry = p->joints[0].ry;
    p->joints[12].rz = p->joints[13].rz = p->joints[0].rz;
}

/*
 * @routine 80082664 RiderMotionLowerBlend
 * WHAT IT DOES: Sets the first five joints between the first two frames of an
 *   animation, the way a rider leans or crouches by degrees.
 * HOW: As RiderMotionBlend, but steps over the turns of the other seven joints.
 * Entry: the rider; id, the animation; amount, whole, how far. Exit: nothing.
 */
void RiderMotionLowerBlend(Player *p, s32 id, s32 amount, s32 whole) {
    s16 *data;
    u16 *table;
    s32 i;
    s32 frame;
    s32 a;
    s32 b;
    s32 turn;

    table = MemoryAddress(rider_motion_files[p->number]);
    data = (s16 *)(table[id] + table);
    data++;
    for (frame = 0; frame < 2; frame++) {
        for (i = 0; i < 2; i++) {
            blend_places[frame][i].x = *data++ << 14;
            blend_places[frame][i].y = *data++ << 14;
            blend_places[frame][i].z = *data++ << 14;
        }
        for (i = 0; i < 5; i++) {
            a = *data++;
            b = *data++;
            blend_turns[frame][i].x = (a >> 4) & 0xFF0;
            blend_turns[frame][i].y = (a << 4) & 0xFF0;
            blend_turns[frame][i].z = (b >> 4) & 0xFF0;
            if (b & 1) {
                blend_turns[frame][i].x += 8;
            }
            if (b & 2) {
                blend_turns[frame][i].y += 8;
            }
            if (b & 4) {
                blend_turns[frame][i].z += 8;
            }
        }
        for (i = 5; i < JOINTS; i++) {
            data += 2;
        }
    }
    for (i = 0; i < 5; i++) {
        turn = blend_turns[1][i].x - blend_turns[0][i].x;
        turn &= 0xFFF;
        if (turn > 0x800) {
            turn -= 0x1000;
        }
        p->joints[i].rx = blend_turns[0][i].x + turn * amount / whole;
        turn = blend_turns[1][i].y - blend_turns[0][i].y;
        turn &= 0xFFF;
        if (turn > 0x800) {
            turn -= 0x1000;
        }
        p->joints[i].ry = blend_turns[0][i].y + turn * amount / whole;
        turn = blend_turns[1][i].z - blend_turns[0][i].z;
        turn &= 0xFFF;
        if (turn > 0x800) {
            turn -= 0x1000;
        }
        p->joints[i].rz = blend_turns[0][i].z + turn * amount / whole;
    }
    p->joints[0].x = (blend_places[1][0].x - blend_places[0][0].x) * amount / whole + blend_places[0][0].x;
    p->joints[0].y = (blend_places[1][0].y - blend_places[0][0].y) * amount / whole + blend_places[0][0].y;
    p->joints[0].z = (blend_places[1][0].z - blend_places[0][0].z) * amount / whole + blend_places[0][0].z;
    p->joints[1].x = (blend_places[1][1].x - blend_places[0][1].x) * amount / whole + blend_places[0][1].x;
    p->joints[1].y = (blend_places[1][1].y - blend_places[0][1].y) * amount / whole + blend_places[0][1].y;
    p->joints[1].z = (blend_places[1][1].z - blend_places[0][1].z) * amount / whole + blend_places[0][1].z;
    p->joints[12].rx = p->joints[13].rx = p->joints[0].rx;
    p->joints[12].ry = p->joints[13].ry = p->joints[0].ry;
    p->joints[12].rz = p->joints[13].rz = p->joints[0].rz;
}

/*
 * @routine 80082B58 RiderMotionUpperBlend
 * WHAT IT DOES: Sets the upper joints, 6 to 11, between the first two frames of
 *   an animation.
 * HOW: As RiderMotionBlend, without the places and the first six turns.
 * Entry: the rider; id, the animation; amount, whole, how far. Exit: nothing.
 */
void RiderMotionUpperBlend(Player *p, s32 id, s32 amount, s32 whole) {
    s16 *data;
    u16 *table;
    s32 i;
    s32 frame;
    s32 a;
    s32 b;
    s32 turn;

    table = MemoryAddress(rider_motion_files[p->number]);
    data = (s16 *)(table[id] + table);
    data++;
    for (frame = 0; frame < 2; frame++) {
        data += 2 * 3 + UPPER * 2;
        for (i = UPPER; i < JOINTS; i++) {
            a = *data++;
            b = *data++;
            blend_turns[frame][i].x = (a >> 4) & 0xFF0;
            blend_turns[frame][i].y = (a << 4) & 0xFF0;
            blend_turns[frame][i].z = (b >> 4) & 0xFF0;
            if (b & 1) {
                blend_turns[frame][i].x += 8;
            }
            if (b & 2) {
                blend_turns[frame][i].y += 8;
            }
            if (b & 4) {
                blend_turns[frame][i].z += 8;
            }
        }
    }
    for (i = UPPER; i < JOINTS; i++) {
        turn = blend_turns[1][i].x - blend_turns[0][i].x;
        turn &= 0xFFF;
        if (turn > 0x800) {
            turn -= 0x1000;
        }
        p->joints[i].rx = blend_turns[0][i].x + turn * amount / whole;
        turn = blend_turns[1][i].y - blend_turns[0][i].y;
        turn &= 0xFFF;
        if (turn > 0x800) {
            turn -= 0x1000;
        }
        p->joints[i].ry = blend_turns[0][i].y + turn * amount / whole;
        turn = blend_turns[1][i].z - blend_turns[0][i].z;
        turn &= 0xFFF;
        if (turn > 0x800) {
            turn -= 0x1000;
        }
        p->joints[i].rz = blend_turns[0][i].z + turn * amount / whole;
    }
}

/*
 * @routine 80082DD0 RiderMotionLoop
 * WHAT IT DOES: Runs a rider's animation over and over.
 * HOW: When the frame's time is up, goes to the next frame, back to the first
 *   after the last.
 * Entry: the rider. Exit: nothing.
 */
void RiderMotionLoop(Player *p) {
    if (p->motion_frame_wait == 0) {
        p->motion_frames_left--;
        if (p->motion_frames_left <= 0) {
            p->motion_frames_left = p->motion_frames;
            p->motion_at = p->motion_start;
        }
        RiderMotionFrameNext(p);
    }
    p->motion_frame_wait--;
}

/*
 * @routine 80082E48 RiderMotionUpperLoop
 * WHAT IT DOES: Runs an animation of the upper joints over and over.
 * HOW: As RiderMotionLoop, with RiderMotionUpperFrameNext.
 * Entry: the rider. Exit: nothing.
 */
void RiderMotionUpperLoop(Player *p) {
    if (p->motion_frame_wait == 0) {
        p->motion_frames_left--;
        if (p->motion_frames_left <= 0) {
            p->motion_frames_left = p->motion_frames;
            p->motion_at = p->motion_start;
        }
        RiderMotionUpperFrameNext(p);
    }
    p->motion_frame_wait--;
}

/*
 * @routine 80082EC0 RiderMotionOnce
 * WHAT IT DOES: Runs a rider's animation once and stays on its last frame.
 * HOW: As RiderMotionLoop, but stops when one frame is left.
 * Entry: the rider. Exit: 1 when the animation is over, else 0.
 */
s32 RiderMotionOnce(Player *p) {
    if (p->motion_frame_wait == 0) {
        if (p->motion_frames_left != 1) {
            p->motion_frames_left--;
            RiderMotionFrameNext(p);
            if (p->motion_frames_left == 1) {
                return 1;
            }
        } else {
            return 1;
        }
    }
    p->motion_frame_wait--;
    return 0;
}

/*
 * @routine 80082F44 RiderMotionUpperOnce
 * WHAT IT DOES: Runs an animation of the upper joints once.
 * HOW: As RiderMotionOnce, with RiderMotionUpperFrameNext.
 * Entry: the rider. Exit: 1 when the animation is over, else 0.
 */
s32 RiderMotionUpperOnce(Player *p) {
    if (p->motion_frame_wait == 0) {
        if (p->motion_frames_left != 1) {
            p->motion_frames_left--;
            RiderMotionUpperFrameNext(p);
            if (p->motion_frames_left == 1) {
                return 1;
            }
        } else {
            return 1;
        }
    }
    p->motion_frame_wait--;
    return 0;
}

/*
 * @routine 80082FC8 RiderJointsInit
 * WHAT IT DOES: Puts a rider's joints together, all straight.
 * HOW: By the character: how many, what each hangs on, its twin, its place.
 * Entry: the rider. Exit: nothing.
 */
void RiderJointsInit(Player *p) {
    s32 i;
    u8 *parent;
    u8 *mirror;
    Vec3s *place;

    p->part_count = joint_counts[p->character];
    parent = joint_parents[p->character];
    mirror = joint_mirrors[p->character];
    for (i = 0; i < p->part_count; i++) {
        p->joints[i].parent = *parent++;
        p->joints[i].mirror = *mirror++;
    }
    place = joint_places[p->character];
    for (i = 0; i < p->part_count; i++) {
        p->joints[i].rx = p->joints[i].ry = p->joints[i].rz = 0;
        p->joints[i].x = place->x << 14;
        p->joints[i].y = place->y << 14;
        p->joints[i].z = place->z << 14;
        place++;
    }
}
