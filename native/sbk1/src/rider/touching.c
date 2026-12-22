/* Riders that touch: one another, and things that stand or fly. A touch pushes
 * the rider away, or only leaves a bit in touches for the hit to be settled by.
 * width is a rider's width, height his height, takes_part whether he is there. */
#include "sbk.h"

/*
 * WHAT IT DOES: Moves a rider out of another's way, for a whole one of the console's frames.
 * HOW: The way comes back as his speed. At 60 a tick's way counts twice there, so half
 *   of it is taken out again through last_pos.
 * Entry: the rider, the way. Exit: his place.
 */
static void RiderGiveWay(Player *p, s32 x, s32 z) {
    p->pos.x += x;
    p->pos.z += z;
    if (tick_hz != 30) {
        p->last_pos.x += x / 2;
        p->last_pos.z += z / 2;
    }
}

/*
 * @routine 80087EFC RidersPushApart
 * WHAT IT DOES: Pushes riders apart who ride into one another.
 * HOW: Every pair once: near enough in height, then on each axis, then really.
 *   Each gives way by half; a rider who is down (flag 0x1000) stays and the other
 *   gives way by the whole. Only in the last tick of one of the console's frames:
 *   each push halves what one rider drives into another who is held to his top speed,
 *   and twice as many would carry that one half as far.
 * Entry: nothing. Exit: nothing.
 */
void RidersPushApart(void) {
    s32 i;
    s32 j;
    s32 dist;
    s32 high;
    s32 reach;
    s32 dx;
    s32 dz;
    s32 sine;
    s32 cosine;
    s32 push_x;
    s32 push_z;
    s16 way;

    if (!TICK_LAST) {
        return;
    }
    for (i = 0; i < 3; i++) {
        for (j = i + 1; j < 4; j++) {
            if (riders[i].takes_part != 0 && riders[j].takes_part != 0 && riders[i].is_ghost == 0 && riders[j].is_ghost == 0 && !(riders[i].flags & 0x200000) && !(riders[j].flags & 0x200000)) {
                dist = riders[i].feet_y - riders[j].feet_y;
                if (dist < 0) {
                    high = riders[i].height;
                    dist = -dist;
                } else {
                    high = riders[j].height;
                }
                if (dist <= high) {
                    reach = riders[i].width + riders[j].width;
                    dx = riders[i].pos.x - riders[j].pos.x;
                    if (dx < 0) {
                        dx = -dx;
                    }
                    if (dx < reach) {
                        dz = riders[i].pos.z - riders[j].pos.z;
                        if (dz < 0) {
                            dz *= -1;
                        }
                        if (dz < reach) {
                            dist = SquareRoot((s64)dx * dx + (s64)dz * dz);
                            if (dist < reach) {
                                dist = (reach - dist) * -1;
                                dist /= 2;
                                way = DirectionBetween(riders[i].pos.x, riders[i].pos.z, riders[j].pos.x, riders[j].pos.z);
                                sine = Sine(way);
                                cosine = Cosine(way);
                                push_x = (s64)-sine * dist / 0x1000;
                                push_z = (s64)cosine * dist / 0x1000;
                                if (riders[i].flags & 0x1000) {
                                    if (!(riders[j].flags & 0x1000)) {
                                        RiderGiveWay(&riders[j], -push_x * 2, push_z * 2);
                                    }
                                } else if (riders[j].flags & 0x1000) {
                                    RiderGiveWay(&riders[i], push_x * 2, -push_z * 2);
                                } else {
                                    RiderGiveWay(&riders[i], push_x, -push_z);
                                    RiderGiveWay(&riders[j], -push_x, push_z);
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

/*
 * @routine 80088294 TouchPushRiders
 * WHAT IT DOES: Lets a thing push away every rider who runs into it, and throw
 *   him back.
 * HOW: Moves him out along the line between them. His push (rebound_x, rebound_z) is
 *   turned to that line, the part into the thing made to point away, and turned
 *   back.
 * Entry: at, the thing's place; radius, height, its size; what, the bits to
 *   leave in touches. Exit: nothing.
 */
void TouchPushRiders(Vec3i *at, s32 radius, s32 height, u16 what) {
    s32 i;
    s32 dist;
    s32 high;
    s32 reach;
    s32 dx;
    s32 dz;
    s32 sine;
    s32 cosine;
    s32 push_x;
    s32 push_z;
    s16 way;
    s32 along;
    s32 into;

    for (i = 0; i < 4; i++) {
        if (riders[i].takes_part != 0) {
            dist = at->y - riders[i].feet_y;
            high = height;
            if (dist < 0) {
                dist = -dist;
            } else {
                high = riders[i].height;
            }
            if (dist <= high) {
                reach = riders[i].width + radius;
                dx = at->x - riders[i].pos.x;
                if (dx < 0) {
                    dx = -dx;
                }
                if (dx < reach) {
                    dz = at->z - riders[i].pos.z;
                    if (dz < 0) {
                        dz = -dz;
                    }
                    if (dz < reach) {
                        dist = SquareRoot((s64)dx * dx + (s64)dz * dz);
                        if (dist < reach) {
                            way = DirectionBetween(at->x, at->z, riders[i].pos.x, riders[i].pos.z);
                            sine = Sine(way);
                            cosine = Cosine(way);
                            dist = (reach - dist) * -1;
                            push_x = (s64)-sine * dist / 0x1000;
                            push_z = (s64)cosine * dist / 0x1000;
                            riders[i].pos.x -= push_x;
                            riders[i].pos.z += push_z;
                            along = ((s64)cosine * riders[i].rebound_x - (s64)sine * riders[i].rebound_z) / 0x1000;
                            into = ((s64)sine * riders[i].rebound_x + (s64)cosine * riders[i].rebound_z) / 0x1000;
                            if (into > 0) {
                                into = -into;
                            }
                            riders[i].rebound_x = ((s64)cosine * along + (s64)sine * into) / 0x1000;
                            riders[i].rebound_z = ((s64)-sine * along + (s64)cosine * into) / 0x1000;
                            riders[i].touches |= what;
                        }
                    }
                }
            }
        }
    }
}

/*
 * @routine 80088664 TouchPushRider
 * WHAT IT DOES: Lets a thing push away one rider and throw him back.
 * HOW: As TouchPushRiders, for one.
 * Entry: at, radius, height, what, as there; rider. Exit: nothing.
 */
void TouchPushRider(Vec3i *at, s32 radius, s32 height, u16 what, s16 rider) {
    s32 dist;
    s32 high;
    s32 reach;
    s32 dx;
    s32 dz;
    s32 sine;
    s32 cosine;
    s32 push_x;
    s32 push_z;
    s16 way;
    s32 along;
    s32 into;

    if (riders[rider].takes_part != 0) {
        dist = at->y - riders[rider].feet_y;
        high = height;
        if (dist < 0) {
            dist = -dist;
        } else {
            high = riders[rider].height;
        }
        if (dist <= high) {
            reach = riders[rider].width + radius;
            dx = at->x - riders[rider].pos.x;
            if (dx < 0) {
                dx = -dx;
            }
            if (dx < reach) {
                dz = at->z - riders[rider].pos.z;
                if (dz < 0) {
                    dz = -dz;
                }
                if (dz < reach) {
                    dist = SquareRoot((s64)dx * dx + (s64)dz * dz);
                    if (dist < reach) {
                        way = DirectionBetween(at->x, at->z, riders[rider].pos.x, riders[rider].pos.z);
                        sine = Sine(way);
                        cosine = Cosine(way);
                        dist = (reach - dist) * -1;
                        push_x = (s64)-sine * dist / 0x1000;
                        push_z = (s64)cosine * dist / 0x1000;
                        riders[rider].pos.x -= push_x;
                        riders[rider].pos.z += push_z;
                        along = ((s64)cosine * riders[rider].rebound_x - (s64)sine * riders[rider].rebound_z) / 0x1000;
                        into = ((s64)sine * riders[rider].rebound_x + (s64)cosine * riders[rider].rebound_z) / 0x1000;
                        if (into > 0) {
                            into = -into;
                        }
                        riders[rider].rebound_x = ((s64)cosine * along + (s64)sine * into) / 0x1000;
                        riders[rider].rebound_z = ((s64)-sine * along + (s64)cosine * into) / 0x1000;
                        riders[rider].touches |= what;
                    }
                }
            }
        }
    }
}

/*
 * @routine 80088A1C TouchPushSlowRiders
 * WHAT IT DOES: Lets a thing push away slow riders and hit fast ones.
 * HOW: One slower than speed is moved out along the line between them; any other
 *   gets the bits.
 * Entry: at, the thing's place; radius, height, its size; speed; what, the bits
 *   for touches. Exit: nothing.
 */
void TouchPushSlowRiders(Vec3i *at, s32 radius, s32 height, s32 speed, s16 what) {
    s32 i;
    s32 dist;
    s32 high;
    s32 reach;
    s32 dx;
    s32 dz;
    s32 sine;
    s32 cosine;
    s32 push_x;
    s32 push_z;
    s16 way;

    for (i = 0; i < 4; i++) {
        if (riders[i].takes_part != 0) {
            dist = at->y - riders[i].feet_y;
            high = height;
            if (dist < 0) {
                dist = -dist;
            } else {
                high = riders[i].height;
            }
            if (dist <= high) {
                reach = riders[i].width + radius;
                dx = at->x - riders[i].pos.x;
                if (dx < 0) {
                    dx = -dx;
                }
                if (dx < reach) {
                    dz = at->z - riders[i].pos.z;
                    if (dz < 0) {
                        dz = -dz;
                    }
                    if (dz < reach) {
                        dist = SquareRoot((s64)dx * dx + (s64)dz * dz);
                        if (dist < reach) {
                            if (riders[i].ground_speed < speed) {
                                way = DirectionBetween(at->x, at->z, riders[i].pos.x, riders[i].pos.z);
                                sine = Sine(way);
                                cosine = Cosine(way);
                                dist = reach - dist;
                                push_x = (s64)-sine * -dist / 0x1000;
                                push_z = (s64)cosine * -dist / 0x1000;
                                riders[i].pos.x -= push_x;
                                riders[i].pos.z += push_z;
                            } else {
                                riders[i].touches |= what;
                            }
                        }
                    }
                }
            }
        }
    }
}

/*
 * @routine 80088C80 TouchPushRiderOnly
 * WHAT IT DOES: Lets a thing push away one rider, no more.
 * HOW: Moves him out along the line between them.
 * Entry: at, the thing's place; radius, height, its size; rider. Exit: nothing.
 */
void TouchPushRiderOnly(Vec3i *at, s32 radius, s32 height, s16 rider) {
    s32 dist;
    s32 high;
    s32 reach;
    s32 dx;
    s32 dz;
    s32 sine;
    s32 cosine;
    s32 push_x;
    s32 push_z;
    s16 way;

    if (riders[rider].takes_part != 0) {
        dist = at->y - riders[rider].feet_y;
        high = height;
        if (dist < 0) {
            dist = -dist;
        } else {
            high = riders[rider].height;
        }
        if (dist <= high) {
            reach = riders[rider].width + radius;
            dx = at->x - riders[rider].pos.x;
            if (dx < 0) {
                dx = -dx;
            }
            if (dx < reach) {
                dz = at->z - riders[rider].pos.z;
                if (dz < 0) {
                    dz = -dz;
                }
                if (dz < reach) {
                    dist = SquareRoot((s64)dx * dx + (s64)dz * dz);
                    if (dist < reach) {
                        way = DirectionBetween(at->x, at->z, riders[rider].pos.x, riders[rider].pos.z);
                        sine = Sine(way);
                        cosine = Cosine(way);
                        dist = (reach - dist) * -1;
                        push_x = (s64)-sine * dist / 0x1000;
                        push_z = (s64)cosine * dist / 0x1000;
                        riders[rider].pos.x -= push_x;
                        riders[rider].pos.z += push_z;
                    }
                }
            }
        }
    }
}

/*
 * @routine 80088E98 TouchTestRider
 * WHAT IT DOES: Says whether a rider touches a thing.
 * HOW: The tests of TouchPushRiders alone.
 * Entry: at, the thing's place; radius, height, its size; rider. Exit: 1 or 0.
 */
s32 TouchTestRider(Vec3i *at, s32 radius, s32 height, s16 rider) {
    s32 dist;
    s32 high;
    s32 reach;
    s32 dx;
    s32 dz;
    s16 touched;

    touched = 0;
    if (riders[rider].takes_part == 0) {
        return 0;
    }
    dist = at->y - riders[rider].feet_y;
    high = height;
    if (dist < 0) {
        dist = -dist;
    } else {
        high = riders[rider].height;
    }
    if (dist < high) {
        reach = riders[rider].width + radius;
        dx = at->x - riders[rider].pos.x;
        if (dx < 0) {
            dx = -dx;
        }
        if (dx < reach) {
            dz = at->z - riders[rider].pos.z;
            if (dz < 0) {
                dz = -dz;
            }
            if (dz < reach) {
                dist = SquareRoot((s64)dx * dx + (s64)dz * dz);
                if (dist < reach) {
                    touched = 1;
                }
            }
        }
    }
    return touched;
}

/*
 * @routine 80089000 TouchBallRiders
 * WHAT IT DOES: Leaves bits with every rider inside a ball.
 * HOW: Measures from the middle of the rider, his width above his feet.
 * Entry: at, the ball's middle; its radius; what, the bits for touches.
 *   Exit: nothing.
 */
void TouchBallRiders(Vec3i *at, s32 radius, s16 what) {
    s32 i;
    s32 dist;
    s32 reach;
    s32 dx;
    s32 dy;
    s32 dz;

    for (i = 0; i < 4; i++) {
        if (riders[i].takes_part != 0) {
            reach = riders[i].width + radius;
            dx = riders[i].pos.x - at->x;
            if (dx < 0) {
                dx = -dx;
            }
            if (dx < reach) {
                dy = riders[i].feet_y - at->y + riders[i].width;
                if (dy < 0) {
                    dy = -dy;
                }
                if (dy < reach) {
                    dz = riders[i].pos.z - at->z;
                    if (dz < 0) {
                        dz = -dz;
                    }
                    if (dz < reach) {
                        dist = SquareRoot((s64)dx * dx + (s64)dy * dy + (s64)dz * dz);
                        if (dist < reach) {
                            riders[i].touches |= what;
                        }
                    }
                }
            }
        }
    }
}

/*
 * @routine 800891B8 TouchBallRider
 * WHAT IT DOES: Leaves bits with one rider if he is inside a ball, and says so.
 * HOW: As TouchBallRiders, for one; never while his flicker_timer counts.
 * Entry: at, radius, what, as there; rider. Exit: 1 if he was hit, else 0.
 */
s32 TouchBallRider(Vec3i *at, s32 radius, s16 what, s16 rider) {
    s32 dist;
    s32 reach;
    s32 dx;
    s32 dy;
    s32 dz;

    if (riders[rider].takes_part == 0) {
        return 0;
    }
    if (riders[rider].flicker_timer != 0) {
        return 0;
    }
    reach = riders[rider].width + radius;
    dx = riders[rider].pos.x - at->x;
    if (dx < 0) {
        dx = -dx;
    }
    if (dx < reach) {
        dy = riders[rider].feet_y + riders[rider].width - at->y;
        if (dy < 0) {
            dy = -dy;
        }
        if (dy < reach) {
            dz = riders[rider].pos.z - at->z;
            if (dz < 0) {
                dz = -dz;
            }
            if (dz < reach) {
                dist = SquareRoot((s64)dx * dx + (s64)dy * dy + (s64)dz * dz);
                if (dist < reach) {
                    riders[rider].touches |= what;
                    return 1;
                }
            }
        }
    }
    return 0;
}
