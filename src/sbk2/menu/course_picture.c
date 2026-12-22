/* The picture of the course under the cursor, in two halves that turn over when the
 * cursor moves, and the two words beside it. */
#include "sbk2.h"

#define COURSE_TURN 1 /* the scene's state while the picture turns over */
#define WHOLE_TURN 0x2000

typedef struct View {
    /* 0x000 */ u8 pad000[0xDA];
    /* 0x0DA */ u16 id;
    /* 0x0DC */ u8 pad0DC[0xFC];
} View; /* 0x1D8 */

/* the course scene, as far as it is read here */
typedef struct CourseSelect {
    /* 0x000 */ View views[6];
    /* 0xB10 */ u8 padB10[0x1C];
    /* 0xB2C */ s8 cursor;
    /* 0xB2D */ u8 padB2D[2];
    /* 0xB2F */ u8 state;
    /* 0xB30 */ u8 course;
    /* 0xB31 */ u8 old_course;
    /* 0xB32 */ u8 direction;
    /* 0xB33 */ u8 courses[16];
    /* 0xB43 */ u8 padB43[2];
    /* 0xB45 */ u8 single;    /* only one course, with a page about it */
    /* 0xB46 */ u8 laps;
    /* 0xB47 */ u8 pose;      /* what the rider on the page shall do */
} CourseSelect;

typedef struct Sprite {
    /* 0x0 */ s16 x;
    /* 0x2 */ s16 y;
    /* 0x4 */ void *sheet;
    /* 0x8 */ u16 frame;
} Sprite; /* 0xC */

typedef struct Picture {
    /* 0x0 */ void *pixels;
    /* 0x4 */ void *palette;
    /* 0x8 */ u16 width;
    /* 0xA */ u16 height;
} Picture; /* 0xC */

typedef struct Half {
    /* 0x00 */ Vtx *corners;
    /* 0x04 */ Xform place;
    /* 0x24 */ void *pixels;
    /* 0x28 */ void *palette;
    /* 0x2C */ u8 width;
    /* 0x2D */ u8 height;
    /* 0x2E */ u8 alpha;
    /* 0x2F */ u8 pad2F[5];
} Half; /* 0x34 */

/* halves 0 and 1 face the player at first, 2 and 3 away from him */
typedef struct CoursePicture {
    /* 0x00 */ Sprite words[2];
    /* 0x18 */ Half halves[4];
    /* 0xE8 */ u16 frames[4];
    /* 0xF0 */ u16 turns[4];
    /* 0xF8 */ void *sheet;
} CoursePicture;

extern Vtx course_picture_corners[][4]; /* the corners of the left and the right half */
extern u16 course_picture_frames[];    /* the first of a course's two pictures in the sheet */
extern Xform identity_matrix;    /* no turn, no move */
extern u8 course_picture_file[], course_picture_file_end[];

void SheetSpriteDraw();
void SheetFindPicture(void *sheet, u16 frame, Picture *found);
void TurnedPictureShow(u16 view, Half *half);
void TaskSetStep();
void TaskRunStep();
void TaskSetEnd();
void TurnX(Xform *to, s16 angle);
void DrawAdd(u16 view, s32 order, void (*draw)(), void *what);
void CoursePictureSetUp(CoursePicture *self);
void CoursePictureShow(CoursePicture *self);
void CoursePictureTurnStart(CoursePicture *self);
void CoursePictureTurn(CoursePicture *self);
void CoursePictureEnd(CoursePicture *self);

/*
 * @routine 800206B4 CoursePictureInit
 * WHAT IT DOES: Starts the task of the course's picture.
 * HOW: Asks for the sheet and waits for it.
 * Entry: the task's work. Exit: nothing.
 */
void CoursePictureInit(CoursePicture *self) {
    Picture unused;

    self->sheet = LoadPacked(course_picture_file, course_picture_file_end, 0xB198);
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
    Xform unused;
    Picture picture;
    CourseSelect *scene;
    s32 i;
    s32 j;
    s32 which;

    scene = SceneMemory();
    for (i = 0; i < 2; i++) {
        for (j = 0; j < 2; j++) {
            which = i * 2 + j;
            self->halves[which].place = identity_matrix;
            self->turns[which] = i * (WHOLE_TURN / 2);
            self->halves[which].place.t.x = 0;
            self->halves[which].place.t.y = 0x3A0000;
            self->halves[which].place.t.z = -0x900000;
            self->halves[which].corners = course_picture_corners[j];
            self->frames[which] = course_picture_frames[scene->course] + j;
            SheetFindPicture(self->sheet, self->frames[which], &picture);
            self->halves[which].pixels = picture.pixels;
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
 * HOW: The scene's state tells when; the turning begins in the same frame.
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
    Picture picture;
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
        self->halves[i].pixels = picture.pixels;
        self->halves[i].palette = picture.palette;
    }
    TaskRunStep(CoursePictureTurn);
}

/*
 * @routine 80020A00 CoursePictureTurn
 * WHAT IT DOES: Turns the four halves and draws them.
 * HOW: A sixteenth of a turn in a frame, up or down as the cursor went. After half a turn the words change and the scene may go on.
 * Entry: the task's work. Exit: nothing.
 */
void CoursePictureTurn(CoursePicture *self) {
    CourseSelect *scene;
    s32 i;
    s32 speed;

    scene = SceneMemory();
    speed = scene->direction == 0 ? -0x200 : 0x200;
    for (i = 0; i < 4; i++) {
        self->turns[i] = (self->turns[i] + speed) & (WHOLE_TURN - 1);
        TurnX(&self->halves[i].place, self->turns[i]);
        TurnedPictureShow(9, &self->halves[i]);
    }
    if (self->turns[0] == 0 || self->turns[0] == WHOLE_TURN / 2) {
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
