/* The pieces that fly off the third boss when he is hit. */
#include "sbk2.h"

#define LIE_STEPS 150

typedef struct BossPiece {
    /* 0x00 */ const SpriteSheet *pictures;
    /* 0x04 */ WorldPicture sprite;
    /* 0x24 */ Player *rider;   /* the boss who threw it */
    /* 0x28 */ Vec3i speed;
    /* 0x34 */ u16 cell;        /* the piece of ground it is on */
    /* 0x36 */ s16 wait;
    /* 0x38 */ s16 owner;       /* the boss's number */
} BossPiece;

extern Vec3i boss_piece_throw;   /* the throw, before it is turned; its z is drawn by lot */

/*
 * @routine 8004B7F4 BossPieceLoad
 * WHAT IT DOES: Loads the pictures of the pieces that fly off the third boss.
 * HOW: They come from the file of the weapons' pictures.
 * Entry: the task. Exit: nothing.
 */
void BossPieceLoad(BossPiece *o) {
    o->pictures = EffectPicturesLoad();
    TaskSetEnd(BossPieceEnd);
    TaskRunStep(BossPieceThrow);
}

/*
 * @routine 8004B834 BossPieceThrow
 * WHAT IT DOES: A piece flies off the third boss.
 * HOW: One of three pictures, a random direction, a random throw forward and upward, and his own speed. The random part of the throw is stored in the table itself.
 * Entry: the task. Exit: nothing.
 */
void BossPieceThrow(BossPiece *o) {
    Race *race;
    s32 turn;

    race = SceneMemory();
    o->sprite.corners = &race->corners[0x140];
    WorldPictureSetFrame(&o->sprite, o->pictures, RandomNext() % 3 + 0x6B);
    o->sprite.at = o->rider->parts[0].at.t;
    o->sprite.at.y -= 0xF0000;
    o->cell = o->rider->ground_cell;
    o->owner = o->rider->rider_number;
    turn = RandomNext() * 32;
    turn += o->rider->turn;
    boss_piece_throw.z = RandomNext() * 0x700;
    PointTurnY(&boss_piece_throw, turn, &o->speed);
    o->speed.x += o->rider->speed.x;
    o->speed.y += o->rider->speed.y + RandomNext() * 0xA00;
    o->speed.z += o->rider->speed.z;
    TaskRunStep(BossPieceFly);
}

/*
 * @routine 8004B990 BossPieceFly
 * WHAT IT DOES: The piece flies until it lands or hits another rider.
 * HOW: Falls by 0x6000 more each step. Once it lies it stays for 150 steps.
 * Entry: the task. Exit: the state of a rider who is hit.
 */
void BossPieceFly(BossPiece *o) {
    Race *race;
    s32 floor;

    race = SceneMemory();
    if (race->paused == 0) {
        o->speed.y -= TickPart(0x6000);
        floor = LooseThingMove(&o->sprite, &o->speed, &o->cell);
        if (LooseThingTrip(&o->sprite, o->owner, 0)) {
            TaskEnd();
            return;
        }
        if (o->sprite.at.y < floor) {
            o->sprite.at.y = floor;
            o->wait = LIE_STEPS;
            TaskSetStep(BossPieceLie);
        }
    }
    LooseThingShow(&o->sprite);
}

/*
 * @routine 8004BB0C BossPieceLie
 * WHAT IT DOES: The piece lies on the course and trips the rider who runs into it.
 * HOW: The boss himself is spared. It blinks for its last 30 steps.
 * Entry: the task. Exit: the state of a rider who is hit.
 */
void BossPieceLie(BossPiece *o) {
    LooseThingCount(&o->wait);
    if (LooseThingTrip(&o->sprite, o->owner, 0xA0000)) {
        TaskEnd();
        return;
    }
    LooseThingShowLying(&o->sprite, o->wait);
}

/*
 * @routine 8004BC20 BossPieceEnd
 * WHAT IT DOES: Ends one of the third boss's pieces.
 * HOW: Gives back its place among the loose things and its pictures.
 * Entry: the task. Exit: the race's free places.
 */
void BossPieceEnd(BossPiece *o) {
    Race *race;

    race = SceneMemory();
    race->free_slots++;
    o->pictures = BlockFree(o->pictures);
}

/*
 * @routine 8004BC5C BossPieceMake
 * WHAT IT DOES: A piece flies off the third boss.
 * HOW: Makes its task and takes a place among the loose things, without asking whether one is free.
 * Entry: the boss. Exit: the race's free places.
 */
void BossPieceMake(Player *boss) {
    Race *race;
    BossPiece *o;

    race = SceneMemory();
    o = TaskStart(BossPieceLoad, 3, 0, 0xEF);
    if (o != NULL) {
        o->rider = boss;
        race->free_slots--;
    }
}
