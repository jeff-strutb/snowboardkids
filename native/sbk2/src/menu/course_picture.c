/* The picture of the course under the cursor, in two halves that turn over when the
 * cursor moves, and the two words beside it. */
#include "sbk2.h"
#include "menu.h"

#define COURSE_TURN 1 /* the scene's state while the picture turns over */
#define WHOLE_TURN 0x2000
#define STEP 0x200    /* how far it turns in a step */

/* halves 0 and 1 face the player at first, 2 and 3 away from him */
typedef struct CoursePicture {
    Sprite words[2];
    TurnedPicture halves[4];
    u16 frames[4];
    u16 turns[4];
    const SpriteSheet *sheet;
} CoursePicture;

TASK_FITS(CoursePicture);

extern Vtx course_picture_corners[][4]; /* the corners of the left and the right half */
extern u16 course_picture_frames[16];  /* the first of a course's two pictures in the sheet */

/*
 * @routine 800206B4 CoursePictureInit
 * WHAT IT DOES: Starts the task of the course's picture.
 * HOW: Asks for the sheet and waits for it. It is seen from the next step on, so this is done in the last tick of one.
 * Entry: the task's work. Exit: nothing.
 */
void CoursePictureInit(CoursePicture *self) {
    if (!TickLast()) {
        return;
    }
    self->sheet = LoadPacked(FILE_COURSE_PICTURES);
    TaskSetEnd(CoursePictureEnd);
    TaskSetStep(CoursePictureSetUp);
}

/*
 * @routine 80020708 CoursePictureSetUp
 * WHAT IT DOES: Sets the four halves and the two words up.
 * HOW: Two halves show the course in front and two more stand on their backs. All of them begin with the same course.
 * Entry: the task's work. Exit: nothing.
 */
void CoursePictureSetUp(CoursePicture *self) {
    FoundPicture picture;
    CourseSelect *scene;
    s32 i;
    s32 j;
    s32 which;

    if (!TickLast()) {
        return;
    }
    scene = SceneMemory();
    for (i = 0; i < 2; i++) {
        for (j = 0; j < 2; j++) {
            which = i * 2 + j;
            self->halves[which].at = identity_matrix;
            self->turns[which] = i * (WHOLE_TURN / 2);
            self->halves[which].at.t.x = 0;
            self->halves[which].at.t.y = 0x3A0000;
            self->halves[which].at.t.z = -0x900000;
            self->halves[which].corners = course_picture_corners[j];
            self->frames[which] = course_picture_frames[scene->course] + j;
            SheetFindPicture(self->sheet, self->frames[which], &picture);
            self->halves[which].image = picture.image;
            self->halves[which].palette = picture.palette;
            self->halves[which].width = picture.width;
            self->halves[which].height = picture.height;
            self->halves[which].alpha = 0xFF;
        }
        self->words[i].x = -104;
        self->words[i].y = i * 16 - 70;
        self->words[i].frame = course_picture_frames[scene->course] + i;
        self->words[i].sheet = self->sheet;
    }
    TaskSetStep(CoursePictureShow);
}

/*
 * @routine 800208AC CoursePictureShow
 * WHAT IT DOES: Draws the two words, or begins to turn the picture over.
 * HOW: The scene's state tells when, in the first tick of a step; the turning begins in the same one.
 * Entry: the task's work. Exit: nothing.
 */
void CoursePictureShow(CoursePicture *self) {
    CourseSelect *scene;
    s32 i;

    scene = SceneMemory();
    if (scene->state == COURSE_TURN) {
        TaskRunStep(CoursePictureTurnStart);
    } else {
        for (i = 0; i < 2; i++) {
            DrawAdd(8, 7, SheetSpriteDraw, &self->words[i]);
        }
    }
}

/*
 * @routine 80020924 CoursePictureTurnStart
 * WHAT IT DOES: Gives the halves the pictures they need for the turn.
 * HOW: The ones in front get the course that was left, the ones behind the course that comes.
 * Entry: the task's work. Exit: nothing.
 */
void CoursePictureTurnStart(CoursePicture *self) {
    FoundPicture picture;
    CourseSelect *scene;
    s32 i;
    s32 next;
    s32 last;

    scene = SceneMemory();
    next = course_picture_frames[scene->course];
    last = course_picture_frames[scene->old_course];
    for (i = 0; i < 4; i++) {
        if (self->turns[i] == 0) {
            SheetFindPicture(self->sheet, last + (i & 1), &picture);
        } else {
            SheetFindPicture(self->sheet, next + (i & 1), &picture);
        }
        self->halves[i].image = picture.image;
        self->halves[i].palette = picture.palette;
    }
    TaskRunStep(CoursePictureTurn);
}

/*
 * @routine 80020A00 CoursePictureTurn
 * WHAT IT DOES: Turns the four halves and draws them.
 * HOW: A sixteenth of a turn in a step, up or down as the cursor went. After half a turn the words change and the scene may go on.
 * Entry: the task's work. Exit: nothing.
 */
void CoursePictureTurn(CoursePicture *self) {
    CourseSelect *scene;
    s32 i;
    s32 speed;

    scene = SceneMemory();
    speed = TickPart(scene->direction == 0 ? -STEP : STEP);
    for (i = 0; i < 4; i++) {
        self->turns[i] = (self->turns[i] + speed) & (WHOLE_TURN - 1);
        TurnX(&self->halves[i].at, self->turns[i]);
        TurnedPictureShow(9, &self->halves[i]);
    }
    if (TickLast() && (self->turns[0] == 0 || self->turns[0] == WHOLE_TURN / 2)) {
        scene->state = 0;
        for (i = 0; i < 2; i++) {
            self->words[i].frame = course_picture_frames[scene->course] + i;
        }
        TaskSetStep(CoursePictureShow);
    }
}

/*
 * @routine 80020B18 CoursePictureEnd
 * WHAT IT DOES: Gives the sheet back when the task ends.
 * HOW: Nothing else to clear up.
 * Entry: the task's work. Exit: nothing.
 */
void CoursePictureEnd(CoursePicture *self) {
    self->sheet = BlockFree(self->sheet);
}
