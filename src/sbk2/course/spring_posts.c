/* Seven posts of one course that turn on the spot. One a rider runs into throws
 * back all who are near, shoots up to twice its height and sinks back. */
#include "sbk2.h"

/* A model that stands somewhere, as the course's drawing takes it. */
typedef struct Body {
    /* 0x00 */ Xform place;
    /* 0x20 */ u8 *model;
    /* 0x24 */ void *shapes;    /* the model's file */
    /* 0x28 */ void *pictures;  /* its textures' file */
    /* 0x2C */ s32 more_pictures;
    /* 0x30 */ s32 matrix;      /* made when it is first drawn in a frame */
    /* 0x34 */ s32 pad34;
    /* 0x38 */ s32 pad38;
} Body; /* 0x3C */

typedef struct Race {
    /* 0x00 */ u8 pad00[0x10];
    /* 0x10 */ Player *riders;
    /* 0x14 */ u8 pad14[0x4A];
    /* 0x5E */ u8 rider_count;
    /* 0x5F */ u8 pad5F[0x17];
    /* 0x76 */ u8 paused;
} Race;

typedef struct SpringPost {
    /* 0x00 */ Body post;
    /* 0x3C */ Body top;       /* a second model above it, which keeps its size */
    /* 0x78 */ s16 height;     /* 0x2000 at rest */
    /* 0x7A */ s16 turn;
    /* 0x7C */ u8 number;
} SpringPost;

enum { REST_HEIGHT = 0x2000, HIT_HEIGHT = 0x4000 };

extern Vec3i spring_post_places[7];     /* where the posts stand */

void *TaskStart(void (*update)(), u8 kind, u8 id, u8 priority);
void TaskSetStep(void (*update)());
void TaskSetEnd(void (*on_end)());
void *CourseLoadPlainFile(s32 course);
void *CourseLoadThirdFile(s32 course);
u8 *CourseThirdRecord(s32 course);
void SeenModelShow(s32 view, Body *body);
void SoundAt(Vec3i *at, s32 sound);
s32 TouchPushByBall(Vec3i *at, s32 radius, Player *rider);
void TurnY(Xform *m, u16 turn);
void TurnScale(Xform *m, s16 x, s16 y, s16 z);

void SpringPostRun(SpringPost *post);
void SpringPostEnd(SpringPost *post);

/*
 * @routine 8A0BBC28 SpringPostSetUp
 * WHAT IT DOES: Sets up a post.
 * HOW: Takes its place from the table by its number and lifts it by 0x100000, its top by 0x180000 more.
 * Entry: the post. Exit: nothing.
 */
void SpringPostSetUp(SpringPost *post) {
    post->post.shapes = CourseLoadPlainFile(8);
    post->post.pictures = CourseLoadThirdFile(8);
    post->post.more_pictures = 0;
    post->post.place.t = spring_post_places[post->number];
    post->post.place.t.y += 0x100000;
    post->top.more_pictures = 0;
    post->top.shapes = post->post.shapes;
    post->top.pictures = post->post.pictures;
    TurnY(&post->top.place, 0);
    post->height = REST_HEIGHT;
    post->top.place.t.x = post->post.place.t.x;
    post->top.place.t.y = post->post.place.t.y + 0x180000;
    post->top.place.t.z = post->post.place.t.z;
    TaskSetEnd(SpringPostEnd);
    TaskSetStep(SpringPostRun);
}

/*
 * @routine 8A0BBCFC SpringPostRun
 * WHAT IT DOES: Runs a post and draws it in the four views.
 * HOW: The first rider within 0x200000 sets it off: everyone within 0x500000 is pushed and it jumps to double height. It sinks by 0x800 a frame; both models have a lit look until it is at rest.
 * Entry: the post. Exit: nothing.
 */
void SpringPostRun(SpringPost *post) {
    Race *race;
    s32 i;

    race = SceneMemory();
    for (i = 0; i < race->rider_count; i++) {
        if (TouchPushByBall(&post->post.place.t, 0x200000, &race->riders[i]) != 0) {
            break;
        }
    }
    if (i != race->rider_count && post->height == REST_HEIGHT) {
        for (i = 0; i < race->rider_count; i++) {
            TouchPushByBall(&post->post.place.t, 0x500000, &race->riders[i]);
        }
        post->height = HIT_HEIGHT;
        SoundAt(&post->post.place.t, 0x4E);
    }
    post->turn += 0x100;
    TurnY(&post->post.place, post->turn);
    if (post->height != REST_HEIGHT) {
        if (race->paused == 0) {
            post->height -= 0x800;
        }
        TurnScale(&post->post.place, post->height, REST_HEIGHT, post->height);
    }
    if (post->height == REST_HEIGHT) {
        post->post.model = CourseThirdRecord(8) + 0xD0;
        post->top.model = CourseThirdRecord(8) + 0xE0;
    } else {
        post->post.model = CourseThirdRecord(8) + 0xC0;
        post->top.model = CourseThirdRecord(8) + 0xF0;
    }
    for (i = 0; i < 4; i++) {
        SeenModelShow(i, &post->post);
        SeenModelShow(i, &post->top);
    }
}

/*
 * @routine 8A0BBEA0 SpringPostEnd
 * WHAT IT DOES: Ends a post.
 * HOW: Gives the model's two files back.
 * Entry: the task. Exit: nothing.
 */
void SpringPostEnd(SpringPost *post) {
    post->post.shapes = BlockFree(post->post.shapes);
    post->post.pictures = BlockFree(post->post.pictures);
}

/*
 * @routine 8A0BBED8 SpringPostsMake
 * WHAT IT DOES: Makes the seven posts.
 * HOW: One task for each, with its number.
 * Entry: nothing. Exit: nothing.
 */
void SpringPostsMake(void) {
    SpringPost *post;
    s32 i;

    for (i = 0; i < 7; i++) {
        post = TaskStart(SpringPostSetUp, 0, 0, 0x32);
        if (post != NULL) {
            post->number = i;
        }
    }
}
