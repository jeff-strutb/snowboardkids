/* Seven posts of one course that turn on the spot. One a rider runs into throws
 * back all who are near, shoots up to twice its height and sinks back. */
#include "course_things.h"

typedef struct SpringPost {
    /* 0x00 */ Model post;
    /* 0x3C */ Model top;      /* a second model above it, which keeps its size */
    /* 0x78 */ s16 height;     /* 0x2000 at rest */
    /* 0x7A */ s16 turn;
    /* 0x7C */ u8 number;
} SpringPost;
TASK_FITS(SpringPost);

enum { REST_HEIGHT = 0x2000, HIT_HEIGHT = 0x4000 };

extern Vec3i spring_post_places[7];     /* where the posts stand */

/*
 * @routine 8A0BBC28 SpringPostSetUp
 * WHAT IT DOES: Sets up a post.
 * HOW: Takes its place from the table by its number and lifts it by 0x100000, its top by 0x180000 more.
 * Entry: the post. Exit: nothing.
 */
void SpringPostSetUp(SpringPost *post) {
    post->post.shapes = CourseLoadPlainFile(8);
    post->post.pictures = CourseLoadThirdFile(8);
    post->post.paint = NULL;
    post->post.at.t = spring_post_places[post->number];
    post->post.at.t.y += 0x100000;
    post->top.paint = NULL;
    post->top.shapes = post->post.shapes;
    post->top.pictures = post->post.pictures;
    TurnY(&post->top.at, 0);
    post->height = REST_HEIGHT;
    post->top.at.t.x = post->post.at.t.x;
    post->top.at.t.y = post->post.at.t.y + 0x180000;
    post->top.at.t.z = post->post.at.t.z;
    TaskSetEnd(SpringPostEnd);
    TaskSetStep(SpringPostRun);
}

/*
 * @routine 8A0BBCFC SpringPostRun
 * WHAT IT DOES: Runs a post and draws it in the four views.
 * HOW: The first rider within 0x200000 sets it off: everyone within 0x500000 is pushed and it jumps to double height. It sinks by 0x800 a step; both models have a lit look until it is at rest.
 * Entry: the post. Exit: nothing.
 */
void SpringPostRun(SpringPost *post) {
    Race *race;
    s32 i;

    race = SceneMemory();
    for (i = 0; i < race->rider_count; i++) {
        if (TouchPushByBall(&post->post.at.t, 0x200000, &race->riders[i]) != 0) {
            break;
        }
    }
    if (i != race->rider_count && post->height == REST_HEIGHT) {
        for (i = 0; i < race->rider_count; i++) {
            TouchThrowByBall(&post->post.at.t, 0x500000, &race->riders[i]);
        }
        post->height = HIT_HEIGHT;
        SoundAt(&post->post.at.t, 0x4E);
    }
    post->turn += TickPart(0x100);
    TurnY(&post->post.at, post->turn);
    if (post->height != REST_HEIGHT) {
        if (race->paused == 0) {
            post->height -= TickPart(0x800);
        }
        TurnScale(&post->post.at, post->height, REST_HEIGHT, post->height);
    }
    if (post->height == REST_HEIGHT) {
        post->post.lists = CourseThirdRecord(8) + 13;
        post->top.lists = CourseThirdRecord(8) + 14;
    } else {
        post->post.lists = CourseThirdRecord(8) + 12;
        post->top.lists = CourseThirdRecord(8) + 15;
    }
    for (i = 0; i < VIEWS; i++) {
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
