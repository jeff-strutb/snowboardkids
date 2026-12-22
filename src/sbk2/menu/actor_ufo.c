/* The flying saucer among the actors: its body, the ring that spins around it
 * and the beam it lets down. */
#include "sbk2.h"

enum { FULL = 0x2000, BEAM_HIGH = 0x4000 };
enum {
    SIGNAL_WHOLE = 0, SIGNAL_NONE = 1, SIGNAL_GROW = 2, SIGNAL_VANISH = 3, SIGNAL_RING_OFF = 4,
    SIGNAL_RING_ON = 5, SIGNAL_BEAM_ON = 6, SIGNAL_BEAM_OFF = 7, SIGNAL_BOB = 8, SIGNAL_STILL = 9
};
enum { BODY_SHRINKS = 1, BODY_GROWS = 2, BODY_GONE = 3 };
enum { BEAM_OPENS = 1, BEAM_CLOSES = 2 };

typedef struct View {
    u8 pad00[0x16];
    /* 0x16 */ u16 number;
} View;

typedef struct Actor {
    u8 pad000[0xC];
    /* 0x00C */ s16 kind;
    u8 pad00E[2];
    /* 0x010 */ View *view;
    u8 pad014[4];
    /* 0x018 */ Xform at;
    u8 pad038[4];
    /* 0x03C */ s8 ended;
    /* 0x03D */ s8 signal;    /* what this task is told to do */
    /* 0x03E */ s8 times;
    /* 0x03F */ s8 shown;
    /* 0x040 */ s32 pad40;
    /* 0x044 */ s32 lift;
    u8 pad048[0x40];
    /* 0x088 */ s8 visible;
    u8 pad089[0x67];
    /* 0x0F0 */ Xform tilt;
} Actor;

/* A model's display lists, by the order they are drawn in. */
typedef struct ModelLists {
    s32 unk0;
    void *solid;
    void *clear;
    void *over;
} ModelLists;

typedef struct ModelPart {
    /* 0x00 */ Xform at;
    /* 0x20 */ ModelLists *lists;
    /* 0x24 */ void *display;
    /* 0x28 */ void *texture;
    /* 0x2C */ void *palette;
    /* 0x30 */ void *matrix;
    /* 0x34 */ u8 pad34[7];
    /* 0x3B */ u8 alpha;
} ModelPart; /* 0x3C */

/* A model whose texture slides over it. */
typedef struct SlidingPart {
    /* 0x00 */ ModelPart part;
    /* 0x3C */ void *pictures;
    /* 0x40 */ s32 pad40;
    /* 0x44 */ s16 s;
    /* 0x46 */ s16 t;
    /* 0x48 */ s16 step_s;
    /* 0x4A */ s16 step_t;
    /* 0x4C */ s16 picture;
    /* 0x4E */ s16 is_8bit;
    /* 0x50 */ s16 palette;
} SlidingPart; /* 0x54 */

/* the task */
typedef struct Ufo {
    /* 0x00 */ Actor *actor;
    /* 0x04 */ ModelPart body;
    /* 0x40 */ ModelPart ring;
    /* 0x7C */ s32 body_high;
    /* 0x80 */ s16 ring_angle;
    /* 0x82 */ s8 ring_off;
    /* 0x83 */ s8 beam_state;
    /* 0x84 */ s32 beam_high;
    /* 0x88 */ s32 beam_wide;
    /* 0x8C */ s32 lift;
    /* 0x90 */ s16 bob_angle;
    /* 0x92 */ s8 bobs;
    /* 0x93 */ s8 body_state;
    /* 0x94 */ SlidingPart beam;
} Ufo; /* 0xE8 */

extern ModelLists ufo_body_lists;  /* the body */
extern ModelLists ufo_ring_lists;  /* the ring */
extern ModelLists ufo_beam_lists;  /* the beam */
extern Xform identity_matrix;       /* no turn, at the origin */

s32 ActorIsSeen(Actor *a);
void *ActorLoadExtra(Actor *a);
void *ActorLoadLists(Actor *a);
void *ActorLoadTextures(Actor *a);
void ActorDrawModel(Actor *a, ModelPart *part);
void SlidingAdd(u16 view, SlidingPart *part);
void TaskSetStep();
void TaskSetEnd();
void TaskEnd(void);
s32 Sine(s16 angle);
void TurnY(Xform *to, u16 angle);
void TurnScale(Xform *at, s16 x, s16 y, s16 z);
void XformJoin(Xform *a, Xform *b, Xform *to);

void UfoUpdate();
void UfoEnd();

/*
 * @routine 80005808 UfoStart
 * WHAT IT DOES: Starts the flying saucer's own task.
 * HOW: Loads the actor's files once for each of the three models, and the pictures of the beam.
 * Entry: the task. Exit: nothing.
 */
void UfoStart(Ufo *t) {
    t->body.at = identity_matrix;
    t->body.display = ActorLoadLists(t->actor);
    t->body.texture = ActorLoadTextures(t->actor);
    t->body.palette = NULL;
    t->body.lists = &ufo_body_lists;
    t->ring.at = identity_matrix;
    t->ring.display = ActorLoadLists(t->actor);
    t->ring.texture = ActorLoadTextures(t->actor);
    t->ring.palette = NULL;
    t->ring.lists = &ufo_ring_lists;
    t->beam.part.at = identity_matrix;
    t->beam.part.display = ActorLoadLists(t->actor);
    t->beam.part.texture = ActorLoadTextures(t->actor);
    t->beam.part.palette = NULL;
    t->beam.part.lists = &ufo_beam_lists;
    t->body_high = FULL;
    t->ring_angle = 0;
    t->ring_off = 0;
    t->beam_state = 0;
    t->beam_high = 0;
    t->beam_wide = 0;
    t->beam.pictures = ActorLoadExtra(t->actor);
    t->beam.s = 0;
    t->beam.t = 0;
    t->beam.step_s = 0;
    t->beam.step_t = -16;
    t->beam.picture = 0;
    t->beam.is_8bit = 0;
    t->beam.palette = 0;
    t->bobs = 0;
    t->bob_angle = 0;
    t->lift = 0;
    t->body_state = 0;
    TaskSetEnd(UfoEnd);
    TaskSetStep(UfoUpdate);
}

/*
 * @routine 8000595C UfoUpdate
 * WHAT IT DOES: Runs and draws the flying saucer, until its actor ends.
 * HOW: The actor's signal says what changes: how high the body is, whether the ring is there, the beam, and whether it all bobs up and down. The beam opens to twice its height and closes again while its texture runs down. Nothing makes the body shrink, though the code for it is there.
 * Entry: the task. Exit: nothing.
 */
void UfoUpdate(Ufo *t) {
    Xform turn;
    Xform spin;
    s32 bob;

    turn = identity_matrix;
    spin = identity_matrix;
    bob = 0;
    if (t->actor->ended == 1) {
        TaskEnd();
        return;
    }
    switch (t->actor->signal) {
    case SIGNAL_WHOLE:
    default:
        t->body_high = FULL;
        t->body_state = 0;
        break;
    case SIGNAL_NONE:
        break;
    case SIGNAL_GROW:
        t->body_state = BODY_GROWS;
        break;
    case SIGNAL_VANISH:
        t->body_state = BODY_GONE;
        t->body_high = 0;
        break;
    case SIGNAL_RING_OFF:
        t->ring_off = 1;
        break;
    case SIGNAL_RING_ON:
        t->ring_off = 0;
        break;
    case SIGNAL_BEAM_ON:
        t->beam_state = BEAM_OPENS;
        break;
    case SIGNAL_BEAM_OFF:
        t->beam_state = BEAM_CLOSES;
        break;
    case SIGNAL_BOB:
        if (t->bobs == 0) {
            t->bob_angle = 0;
        }
        t->bobs = 1;
        break;
    case SIGNAL_STILL:
        t->bobs = 0;
        break;
    }
    switch (t->body_state) {
    case BODY_SHRINKS:
        t->body_high -= 0x111;
        if (t->body_high < 0) {
            t->body_high = 0;
        }
        break;
    case BODY_GROWS:
        t->body_high += 0x111;
        if (t->body_high > FULL) {
            t->body_high = FULL;
        }
        break;
    }
    t->bob_angle += 0x88;
    if (t->bobs) {
        bob = 1;
    } else {
        t->lift = 0;
        t->bob_angle = 0;
    }
    if (bob) {
        t->lift = (Sine(t->bob_angle) * 4 >> 8) << 11;
    }
    t->actor->lift = t->lift;
    switch (t->beam_state) {
    case BEAM_OPENS:
        t->beam_high += 0x222;
        t->beam_wide += 0x111;
        if (t->beam_high > BEAM_HIGH) {
            t->beam_high = BEAM_HIGH;
        }
        if (t->beam_wide > FULL) {
            t->beam_wide = FULL;
        }
        break;
    case BEAM_CLOSES:
        t->beam_high -= 0x222;
        t->beam_wide -= 0x111;
        if (t->beam_high < 0) {
            t->beam_high = 0;
        }
        if (t->beam_wide < 0) {
            t->beam_wide = 0;
        }
        if (t->beam_high == 0 && t->beam_wide == 0) {
            t->beam_state = 0;
        }
        break;
    }
    TurnY(&turn, 0x400);
    XformJoin(&turn, &t->actor->at, &t->body.at);
    t->body.at.t = t->actor->at.t;
    t->body.at.t.y += t->lift;
    TurnScale(&t->body.at, FULL, t->body_high, FULL);
    if (t->body_high != 0) {
        ActorDrawModel(t->actor, &t->body);
    }
    if (t->ring_off == 0) {
        t->ring_angle -= 15;
        TurnY(&spin, t->ring_angle);
        XformJoin(&spin, &t->actor->at, &t->ring.at);
        t->ring.at.t.y += 0x166666;
        t->ring.at.t.y += t->lift;
        ActorDrawModel(t->actor, &t->ring);
    }
    if (t->beam_state && ActorIsSeen(t->actor)) {
        t->beam.part.at = t->actor->at;
        t->beam.part.at.t.y += t->lift;
        TurnScale(&t->beam.part.at, t->beam_wide, t->beam_high, t->beam_wide);
        t->beam.s += t->beam.step_s;
        t->beam.t += t->beam.step_t;
        t->beam.s &= 0xFF;
        t->beam.t &= 0xFF;
        SlidingAdd(t->actor->view->number, &t->beam);
    }
}

/*
 * @routine 80005D30 UfoEnd
 * WHAT IT DOES: Gives the flying saucer's memory back.
 * HOW: Frees the pictures and the files of all three models.
 * Entry: the task. Exit: nothing.
 */
void UfoEnd(Ufo *t) {
    t->beam.pictures = BlockFree(t->beam.pictures);
    t->beam.part.display = BlockFree(t->beam.part.display);
    t->beam.part.texture = BlockFree(t->beam.part.texture);
    t->body.display = BlockFree(t->body.display);
    t->body.texture = BlockFree(t->body.texture);
    t->ring.display = BlockFree(t->ring.display);
    t->ring.texture = BlockFree(t->ring.texture);
}
