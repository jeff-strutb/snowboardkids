/* Riders and things that touch. A rider is one ball, a boss several. Where two
 * overlap the push is as long as they overlap. All of it is tested in every tick; for
 * how hard a push is, it counts as that of a whole step (times tick_rate). Shots, bursts and the things on
 * the courses ask here which rider they meet: the riders that can be hit hang
 * themselves into a list for that. */
#include "ride.h"

#define HARD_PUSH 0x30000

/* what a rider is told is coming at him (warnings) */
enum { WARN_FAR = 1, WARN_NEAR = 2, WARN_NEXT = 8 };

/*
 * @routine 8005AB58 TouchRiders
 * WHAT IT DOES: Pushes a rider away from the riders he touches.
 * HOW: Both give way by half, for the other does the same in his turn; one who cannot be moved (NOT_PUSHED) leaves it all to the other.
 * Entry: the rider. Exit: nothing.
 */
void TouchRiders(Player *p) {
    Vec3i to;
    Race *race;
    Player *other;
    s32 reach;
    s32 distance;
    s32 i;

    race = SceneMemory();
    for (i = 0; i < race->rider_count; i++) {
        other = &race->riders[i];
        if (p->rider_number != other->rider_number && !(p->hurt_flags & HURT_FLAT) && !(other->hurt_flags & HURT_FLAT)) {
            to = other->body_middle;
            to.x += other->place.x;
            to.y += other->place.y;
            to.z += other->place.z;
            to.x -= p->place.x + p->body_middle.x;
            to.y -= p->place.y + p->body_middle.y;
            to.z -= p->place.z + p->body_middle.z;
            reach = other->ball_radius + p->ball_radius;
            if (to.x > -reach && to.x < reach && to.y > -reach && to.y < reach && to.z > -reach && to.z < reach) {
                distance = SquareRootLong((s64)to.x * to.x + (s64)to.y * to.y + (s64)to.z * to.z);
                if (distance < reach) {
                    if (distance == 0) {
                        distance = 1;
                    }
                    to.x = (s64)to.x * reach / distance - to.x;
                    to.y = (s64)to.y * reach / distance - to.y;
                    to.z = (s64)to.z * reach / distance - to.z;
                    if (!(p->rider_flags & NOT_PUSHED)) {
                        if (other->rider_flags & NOT_PUSHED) {
                            p->place.x -= to.x;
                            p->place.y -= to.y;
                            p->place.z -= to.z;
                        } else {
                            p->place.x -= to.x / 2;
                            p->place.y -= to.y / 2;
                            p->place.z -= to.z / 2;
                        }
                    }
                }
            }
        }
    }
}

/*
 * @routine 8005AE8C TouchBoss
 * WHAT IT DOES: Pushes a rider away from the boss.
 * HOW: The boss rides second and is made of several balls. While he STRIKES two of them do harm: the arms of the first boss, parts 1 and 2 of the third. The body of the second one also throws a rider back when he runs into it hard.
 * Entry: the rider. Exit: nothing.
 */
void TouchBoss(Player *p) {
    Vec3i to;
    Race *race;
    Player *boss;
    s32 reach;
    s32 distance;
    s32 i;

    race = SceneMemory();
    boss = &race->riders[1];
    if (p->rider_number != boss->rider_number && !(p->hurt_flags & HURT_FLAT) && !(boss->hurt_flags & HURT_FLAT)) {
        for (i = 0; i < boss->ball_count; i++) {
            to = boss->ball_middles[i];
            to.x += boss->place.x;
            to.y += boss->place.y;
            to.z += boss->place.z;
            to.x -= p->place.x + p->body_middle.x;
            to.y -= p->place.y + p->body_middle.y;
            to.z -= p->place.z + p->body_middle.z;
            reach = boss->ball_radii[i] + p->ball_radius;
            if (to.x > -reach && to.x < reach && to.y > -reach && to.y < reach && to.z > -reach && to.z < reach) {
                distance = SquareRootLong((s64)to.x * to.x + (s64)to.y * to.y + (s64)to.z * to.z);
                if (distance < reach) {
                    if ((boss->rider_flags & STRIKES) && ((boss->boss == KIND_BOSS_7 && (i == 4 || i == 5)) || (boss->boss == KIND_BOSS_11 && (i == 1 || i == 2)))) {
                        HitAskByBoss(p);
                    } else {
                        if (distance == 0) {
                            distance = 1;
                        }
                        to.x = (s64)to.x * reach / distance - to.x;
                        to.y = (s64)to.y * reach / distance - to.y;
                        to.z = (s64)to.z * reach / distance - to.z;
                        p->place.x -= to.x;
                        p->place.y -= to.y;
                        p->place.z -= to.z;
                        if (boss->boss == KIND_BOSS_3 && i == 0) {
                            distance = SquareRootLong((s64)to.x * to.x + (s64)to.z * to.z) * tick_rate;
                            if (distance > HARD_PUSH) {
                                HitAskPushBack(p, DirectionBetween(boss->place.x, boss->place.z, p->place.x, p->place.z), distance);
                            }
                        }
                    }
                }
            }
        }
    }
}

/*
 * @routine 8005B24C TouchFindRider
 * WHAT IT DOES: Finds the rider that a thing touches.
 * HOW: Goes through the targets; the first that is near enough counts.
 * Entry: the thing's place, a rider who does not count or -1, its radius. Exit: the rider, or NULL.
 */
Player *TouchFindRider(Vec3i *at, s32 rider, s32 radius) {
    Vec3i to;
    Race *race;
    HitTarget *target;
    s32 reach;

    race = SceneMemory();
    for (target = race->targets; target != NULL; target = target->next) {
        if (rider != target->rider) {
            to = target->offset;
            to.x += target->at->x;
            to.y += target->at->y;
            to.z += target->at->z;
            to.x -= at->x;
            to.y -= at->y;
            to.z -= at->z;
            reach = target->radius + radius;
            if (to.x > -reach && to.x < reach && to.y > -reach && to.y < reach && to.z > -reach && to.z < reach) {
                if (SquareRootLong((s64)to.x * to.x + (s64)to.y * to.y + (s64)to.z * to.z) < reach) {
                    return &race->riders[target->rider];
                }
            }
        }
    }
    return NULL;
}

/*
 * @routine 8005B400 TouchTestRider
 * WHAT IT DOES: Tells whether a rider touches a thing.
 * HOW: Two balls.
 * Entry: the rider, the thing's place, its radius. Exit: 1 when they touch, else 0.
 */
s32 TouchTestRider(Player *p, Vec3i *at, s32 radius) {
    Vec3i to;
    s32 reach;

    to = p->body_middle;
    to.x += p->place.x;
    to.y += p->place.y;
    to.z += p->place.z;
    to.x -= at->x;
    to.y -= at->y;
    to.z -= at->z;
    reach = p->ball_radius + radius;
    if (to.x > -reach && to.x < reach && to.y > -reach && to.y < reach && to.z > -reach && to.z < reach) {
        if (SquareRootLong((s64)to.x * to.x + (s64)to.y * to.y + (s64)to.z * to.z) < reach) {
            return 1;
        }
    }
    return 0;
}

/*
 * @routine 8005B548 TouchFindHit
 * WHAT IT DOES: Finds the rider that a shot hits.
 * HOW: As TouchFindRider, but passes over those who cannot be hit just now and those who cannot be seen.
 * Entry: the shot's place, the rider who fired it or -1, its radius. Exit: the rider, or NULL.
 */
Player *TouchFindHit(Vec3i *at, s32 rider, s32 radius) {
    Vec3i to;
    Race *race;
    HitTarget *target;
    s32 reach;

    race = SceneMemory();
    for (target = race->targets; target != NULL; target = target->next) {
        if (rider != target->rider && !(race->riders[target->rider].hurt_flags & HURT_FLAT) && race->riders[target->rider].unseen_time == 0) {
            to = target->offset;
            to.x += target->at->x;
            to.y += target->at->y;
            to.z += target->at->z;
            to.x -= at->x;
            to.y -= at->y;
            to.z -= at->z;
            reach = target->radius + radius;
            if (to.x > -reach && to.x < reach && to.y > -reach && to.y < reach && to.z > -reach && to.z < reach) {
                if (SquareRootLong((s64)to.x * to.x + (s64)to.y * to.y + (s64)to.z * to.z) < reach) {
                    return &race->riders[target->rider];
                }
            }
        }
    }
    return NULL;
}

/*
 * @routine 8005B730 TouchPushByBar
 * WHAT IT DOES: Pushes the riders out of a thing that is long and moves along its way.
 * HOW: A round bar: turned into its own way, a rider is touched when he is near enough to its line and to its middle. In front he is pushed out and thrown back, behind pushed out and hit with the push. Behind, the original takes target.radius where the test took ball_radius.
 * Entry: the bar's middle, its width, its length from the middle, its way. Exit: nothing.
 */
void TouchPushByBar(Vec3i *at, s32 width, s32 depth, s16 way) {
    Vec3i to;
    Vec3i turned;
    Race *race;
    Player *p;
    s32 reach;
    s32 i;

    race = SceneMemory();
    for (i = 0; i < race->rider_count; i++) {
        p = &race->riders[i];
        reach = width;
        if (width < depth) {
            reach = depth;
        }
        reach += p->ball_radius;
        to.x = p->body_middle.x + p->place.x - at->x;
        to.y = p->body_middle.y + p->place.y - at->y;
        to.z = p->body_middle.z + p->place.z - at->z;
        if (to.x < reach && to.x > -reach && to.y < reach && to.y > -reach && to.z < reach && to.z > -reach) {
            PointTurnY(&to, -way, &turned);
            if (SquareRootLong((s64)turned.x * turned.x + (s64)turned.y * turned.y) < width) {
                if (turned.z >= 0) {
                    if (turned.z < depth + p->ball_radius) {
                        to.x = to.y = 0;
                        to.z = depth + p->ball_radius - turned.z;
                        PointTurnY(&to, way, &turned);
                        p->place.x += turned.x;
                        p->place.y += turned.y;
                        p->place.z += turned.z;
                        HitAskPushBack(p, -way, to.z * tick_rate);
                    }
                } else {
                    if (turned.z > -(depth + p->ball_radius)) {
                        to.x = to.y = 0;
                        to.z = -(depth + p->target.radius) - turned.z;
                        PointTurnY(&to, way, &turned);
                        p->place.x += turned.x;
                        p->place.y += turned.y;
                        p->place.z += turned.z;
                        turned.x *= tick_rate;
                        turned.y *= tick_rate;
                        turned.z *= tick_rate;
                        HitAskHardPush(p, &turned);
                    }
                }
            }
        }
    }
}

/*
 * @routine 8005B9E4 TouchPushByPost
 * WHAT IT DOES: Pushes the riders away from a thing that stands upright, and throws the first who runs into it hard back.
 * HOW: A column: only those between its foot and its top count, and up and down does not.
 * Entry: the foot, its radius and height, a rider who does not count or -1. Exit: 1 when one was thrown back, else 0.
 */
s32 TouchPushByPost(Vec3i *at, s32 radius, s32 height, s16 rider) {
    Vec3i to;
    Race *race;
    Player *p;
    s32 reach;
    s32 distance;
    s32 i;

    race = SceneMemory();
    for (i = 0; i < race->rider_count; i++) {
        p = &race->riders[i];
        if (rider != p->rider_number) {
            to = p->body_middle;
            to.x += p->place.x;
            to.y += p->place.y;
            to.z += p->place.z;
            to.x -= at->x;
            to.y -= at->y;
            to.z -= at->z;
            if (to.y > 0 && to.y < height) {
                reach = p->ball_radius + radius;
                if (to.x > -reach && to.x < reach && to.z > -reach && to.z < reach) {
                    distance = SquareRootLong((s64)to.x * to.x + (s64)to.z * to.z);
                    if (distance < reach) {
                        if (distance == 0) {
                            distance = 1;
                        }
                        to.x = (s64)to.x * reach / distance - to.x;
                        to.z = (s64)to.z * reach / distance - to.z;
                        if (!(p->rider_flags & NOT_PUSHED)) {
                            p->place.x += to.x;
                            p->place.z += to.z;
                            distance = SquareRootLong((s64)to.x * to.x + (s64)to.z * to.z) * tick_rate;
                            if (distance > HARD_PUSH) {
                                HitAskPushBack(p, DirectionBetween(at->x, at->z, p->place.x, p->place.z), distance);
                                return 1;
                            }
                        }
                    }
                }
            }
        }
    }
    return 0;
}

/*
 * @routine 8005BCB8 TouchHitByPost
 * WHAT IT DOES: Pushes the riders away from a thing that stands upright, and hits those who run into it hard.
 * HOW: As TouchPushByPost, for all riders; they are hit with the push.
 * Entry: the foot, its radius and height. Exit: 0.
 */
s32 TouchHitByPost(Vec3i *at, s32 radius, s32 height) {
    Vec3i to;
    Race *race;
    Player *p;
    s32 reach;
    s32 distance;
    s32 i;

    race = SceneMemory();
    for (i = 0; i < race->rider_count; i++) {
        p = &race->riders[i];
        to = p->body_middle;
        to.x += p->place.x;
        to.y += p->place.y;
        to.z += p->place.z;
        to.x -= at->x;
        to.y -= at->y;
        to.z -= at->z;
        if (to.y > 0 && to.y < height) {
            reach = p->ball_radius + radius;
            if (to.x > -reach && to.x < reach && to.z > -reach && to.z < reach) {
                distance = SquareRootLong((s64)to.x * to.x + (s64)to.z * to.z);
                if (distance < reach) {
                    if (distance == 0) {
                        distance = 1;
                    }
                    to.x = (s64)to.x * reach / distance - to.x;
                    to.z = (s64)to.z * reach / distance - to.z;
                    if (!(p->rider_flags & NOT_PUSHED)) {
                        p->place.x += to.x;
                        p->place.z += to.z;
                        to.x *= tick_rate;
                        to.z *= tick_rate;
                        if (SquareRootLong((s64)to.x * to.x + (s64)to.z * to.z) > 0x40000) {
                            to.y = 0;
                            HitAskHardPush(p, &to);
                        }
                    }
                }
            }
        }
    }
    return 0;
}

/*
 * @routine 8005BF50 TouchAimAtNearest
 * WHAT IT DOES: Finds the way a shot must turn to get at the nearest rider before it.
 * HOW: Those within a quarter turn to either side count. They are warned: the near ones, the far ones, and the one that is chosen once he is within four and a half times the length given.
 * Entry: the shot's place, its way, the rider who fired it, how far it sees, the length for the warning. Exit: the turn, 0 for none.
 */
s16 TouchAimAtNearest(Vec3i *at, s16 way, s32 rider, s32 reach, s32 near) {
    Vec3i to;
    Race *race;
    HitTarget *target;
    s32 nearest;
    s32 distance;
    s16 turn;
    s16 found;
    s16 who;

    found = 0;
    race = SceneMemory();
    nearest = reach + 10;
    who = -1;
    for (target = race->targets; target != NULL; target = target->next) {
        if (rider != target->rider && race->riders[target->rider].unseen_time == 0) {
            to = target->offset;
            to.x += target->at->x;
            to.y += target->at->y;
            to.z += target->at->z;
            to.x -= at->x;
            to.y -= at->y;
            to.z -= at->z;
            if (to.x < reach && to.x > -reach && to.y < reach && to.y > -reach && to.z < reach && to.z > -reach) {
                turn = DirectionOfLine(to.x, to.z);
                turn -= way;
                turn &= TURN_MASK;
                if (turn < 0x800 || turn > 0x1800) {
                    distance = SquareRootLong((s64)to.x * to.x + (s64)to.y * to.y + (s64)to.z * to.z);
                    if (distance < reach) {
                        if (distance < 0x1400000) {
                            race->riders[target->rider].warnings |= WARN_NEAR;
                        } else {
                            race->riders[target->rider].warnings |= WARN_FAR;
                        }
                        if (distance < nearest) {
                            found = turn;
                            nearest = distance;
                            who = target->rider;
                        }
                    }
                }
            }
        }
    }
    if (who >= 0 && nearest < near * 4 + near / 2) {
        race->riders[who].warnings |= WARN_NEXT;
    }
    return found;
}

/*
 * @routine 8005C250 TouchBurst
 * WHAT IT DOES: Throws all riders that a burst reaches.
 * HOW: As TouchFindHit, but goes on after the first; the push is how they lie from the burst.
 * Entry: the burst's place, a rider who does not count or -1, its radius. Exit: 1 when it reached any, else 0.
 */
s32 TouchBurst(Vec3i *at, s32 rider, s32 radius) {
    Vec3i to;
    Race *race;
    HitTarget *target;
    s32 reach;
    s32 any;

    race = SceneMemory();
    any = 0;
    for (target = race->targets; target != NULL; target = target->next) {
        if (rider != target->rider && !(race->riders[target->rider].hurt_flags & HURT_FLAT) && race->riders[target->rider].unseen_time == 0) {
            to = target->offset;
            to.x += target->at->x;
            to.y += target->at->y;
            to.z += target->at->z;
            to.x -= at->x;
            to.y -= at->y;
            to.z -= at->z;
            reach = target->radius + radius;
            if (to.x > -reach && to.x < reach && to.y > -reach && to.y < reach && to.z > -reach && to.z < reach) {
                if (SquareRootLong((s64)to.x * to.x + (s64)to.y * to.y + (s64)to.z * to.z) < reach) {
                    any = 1;
                    HitAskThrown(&race->riders[target->rider], &to);
                }
            }
        }
    }
    return any;
}

/*
 * @routine 8005C454 TouchFindHitAndWay
 * WHAT IT DOES: Finds the rider that a thing hits and how he lies from it.
 * HOW: As TouchFindHit; the way to him is left with the caller, that of the last one looked at when there is none.
 * Entry: the thing's place, a rider who does not count or -1, its radius, room for the way. Exit: the rider, or NULL.
 */
Player *TouchFindHitAndWay(Vec3i *at, s32 rider, s32 radius, Vec3i *to) {
    Race *race;
    HitTarget *target;
    s32 reach;

    race = SceneMemory();
    for (target = race->targets; target != NULL; target = target->next) {
        if (rider != target->rider && !(race->riders[target->rider].hurt_flags & HURT_FLAT) && race->riders[target->rider].unseen_time == 0) {
            *to = target->offset;
            to->x += target->at->x;
            to->y += target->at->y;
            to->z += target->at->z;
            to->x -= at->x;
            to->y -= at->y;
            to->z -= at->z;
            reach = target->radius + radius;
            if (to->x > -reach && to->x < reach && to->y > -reach && to->y < reach && to->z > -reach && to->z < reach) {
                if (LengthOfLine(to->x, to->y, to->z) < reach) {
                    return &race->riders[target->rider];
                }
            }
        }
    }
    return NULL;
}

/*
 * @routine 8005C60C TouchPushByBall
 * WHAT IT DOES: Pushes a rider away from a thing.
 * HOW: Two balls; the thing stays where it is.
 * Entry: the thing's place, its radius, the rider. Exit: 1 when they touched, else 0.
 */
s32 TouchPushByBall(Vec3i *at, s32 radius, Player *p) {
    Vec3i to;
    s32 reach;
    s32 distance;

    to = *at;
    to.x -= p->place.x + p->body_middle.x;
    to.y -= p->place.y + p->body_middle.y;
    to.z -= p->place.z + p->body_middle.z;
    reach = radius + p->ball_radius;
    if (to.x > -reach && to.x < reach && to.y > -reach && to.y < reach && to.z > -reach && to.z < reach) {
        distance = SquareRootLong((s64)to.x * to.x + (s64)to.y * to.y + (s64)to.z * to.z);
        if (distance < reach) {
            if (distance == 0) {
                distance = 1;
            }
            to.x = (s64)to.x * reach / distance - to.x;
            to.y = (s64)to.y * reach / distance - to.y;
            to.z = (s64)to.z * reach / distance - to.z;
            p->place.x -= to.x;
            p->place.y -= to.y;
            p->place.z -= to.z;
            return 1;
        }
    }
    return 0;
}

/*
 * WHAT IT DOES: Throws a rider away from a thing, once.
 * HOW: As TouchPushByBall. That one is asked in every tick and pushes by what they overlap then, which makes the speed of a whole step.
 *   This push comes in one tick alone, and what it moves him is his speed for a step, as on the console, not for a tick.
 * Entry: the thing's place, its radius, the rider. Exit: 1 when they touched, else 0.
 */
s32 TouchThrowByBall(Vec3i *at, s32 radius, Player *p) {
    Vec3i way;

    way = p->place;
    if (TouchPushByBall(at, radius, p) == 0) {
        return 0;
    }
    way.x = p->place.x - way.x;
    way.y = p->place.y - way.y;
    way.z = p->place.z - way.z;
    p->last_place.x += way.x - way.x / tick_rate;
    p->last_place.y += way.y - way.y / tick_rate;
    p->last_place.z += way.z - way.z / tick_rate;
    p->step_in_air = 0;             /* his speed is that of this tick, also when he comes down in it */
    return 1;
}

/*
 * @routine 8005C838 TouchAddTarget
 * WHAT IT DOES: Hangs a rider into the list of those that can be hit.
 * HOW: At its head.
 * Entry: what of him can be hit. Exit: nothing.
 */
void TouchAddTarget(HitTarget *target) {
    Race *race;

    race = SceneMemory();
    target->next = race->targets;
    race->targets = target;
}
