/* Choosing a course: the scene with the list of courses, the view that flies over
 * the one under the cursor, and the page that tells what a special course asks. */
#include "sbk2.h"
#include "menu.h"

enum { BUTTON_A = 0x8000, BUTTON_B = 0x4000, BUTTON_START = 0x1000 };
#define PRESS_UP 0x10800 /* the pad or the stick */
#define PRESS_DOWN 0x20400
#define PRESS_RIGHT 0x40100
#define PRESS_LEFT 0x80200

#define SOLO 0
#define BATTLE 1
#define SOLO_COURSES 12
#define BATTLE_COURSES 15
#define MOST_LAPS 9
#define STEPS_TO_SETTLE 3 /* a course is loaded once the cursor has stood this long */
#define STEPS_TO_SHOW 6
#define STEPS_IN_USE 5    /* how long the pictures may still show what was given back */

enum { SOUND_MOVE = 0x2B, SOUND_ACCEPT = 0x2C, SOUND_DECIDE = 0x2D, SOUND_BACK = 0x2E };

/* what the player wants */
enum { LEAVE_ON = 1, LEAVE_BACK = 2 };

enum {
    COURSE_CHOOSE = 0,
    COURSE_TURN = 1,       /* the pictures turn over */
    COURSE_CONFIRM = 2,
    COURSE_LAPS = 3,
    COURSE_LOOK = 5,       /* a special course, seen before its page */
    COURSE_LOOK_ENDS = 6,
    COURSE_PAGE_OPENS = 7,
    COURSE_PAGE = 8,
    COURSE_PAGE_SHUTS = 9
};

extern u8 course_rider_colors[];       /* the colour the rider wears, by course */
extern u16 frame_counter;     /* counts the steps */
extern s32 pads_pressed[];      /* the buttons pressed since the last step, by pad */

/*
 * @routine 8001E590 CourseSelectOpenSingle
 * WHAT IT DOES: Opens the course scene for one course that is chosen already.
 * HOW: Sets single, which leaves the list out and adds the page about the course.
 * Entry: nothing. Exit: nothing.
 */
void CourseSelectOpenSingle(void) {
    CourseSelect *scene;

    scene = SceneGetMemory(sizeof(CourseSelect));
    scene->single = 1;
    SceneSetStep(CourseSelectInit);
}

/*
 * @routine 8001E5C0 CourseSelectOpenList
 * WHAT IT DOES: Opens the course scene with the list to choose from.
 * HOW: Clears single.
 * Entry: nothing. Exit: nothing.
 */
void CourseSelectOpenList(void) {
    CourseSelect *scene;

    scene = SceneGetMemory(sizeof(CourseSelect));
    scene->single = 0;
    SceneSetStep(CourseSelectInit);
}

/*
 * @routine 8001E5EC CourseSelectInit
 * WHAT IT DOES: Sets the course scene up.
 * HOW: Loads its files, makes its views and the tasks that draw in them, lists the open courses and puts the cursor on the one played last. A single course gets the two tasks of its page as well.
 * Entry: nothing. Exit: nothing.
 */
void CourseSelectInit(void) {
    Xform place;
    CourseSelect *scene;
    s32 i;

    scene = SceneMemory();
    SongPlay(3);
    SceneMakeTasks(0x44, 20, 0, 0, 0, 0, 0, 0);
    place = identity_matrix;
    scene->timer = 0;
    scene->leaving = 0;
    scene->cursor = 0;
    scene->shown = 0;
    scene->direction = 0;
    scene->state = COURSE_CHOOSE;
    scene->old_course = 0;
    scene->course = 0;
    scene->loading = 0;
    scene->load_started = 0;
    scene->files[0] = LoadPacked(FILE_COURSE_PICTURES);
    scene->files[1] = LoadPacked(FILE_COURSE_SELECT_BACKDROP);
    scene->files[2] = LoadPacked(FILE_CHOICE_BACKGROUND);
    scene->files[3] = LettersLoad(1);
    scene->files[4] = CourseThingsLoadFirstSmall();
    MenuViewFullScreen(&scene->views[0], 9, 20, 0);
    /* down to the screen's edge, a border more than the console's: so its middle stays where the flat signs have
     * theirs in a window of any shape, and the picture that turns over lies where the still one did */
    ViewSetPlace(&scene->views[0], 0, -8, -152, -112, 151, 127);
    XformOrbit(&place, 0, 0, 0x800000, 0, 0, 0);
    ViewGroupSetCamera(scene->views[0].group, &place);
    MenuViewFullScreen(&scene->views[1], 8, 15, 1);
    ViewSetPlace(&scene->views[1], 0, -8, -152, -112, 151, 111);
    MenuViewFullScreen(&scene->views[5], 10, 3, 1);
    ViewAdd(&scene->views[3], &scene->views[0], 4, 5, 1);
    ViewAdd(&scene->views[2], &scene->views[3], 0, 10, 1);
    ViewSetGroup(&scene->views[3], 101);
    ViewSetGroup(&scene->views[2], 100);
    ViewSetPlace(&scene->views[2], 0, 0, -92, -34, 92, 88);
    ViewSetPlace(&scene->views[3], 0, 0, -92, -34, 92, 88);
    ViewSetLens(&scene->views[2], 70.0f, 1.4375f, 20.0f, 4000.0f);
    ViewSetLens(&scene->views[3], 70.0f, 1.4375f, 20.0f, 10000.0f);
    ViewFade(NULL, 0xFF, 0);
    ViewFade(&scene->views[3], 0, 0);
    ViewFade(&scene->views[2], 0xFF, 0);
    TaskStart(CourseSignsInit, 1, 0, 0x5A);
    TaskStart(CourseMapInit, 1, 0, 0x5A);
    TaskStart(CoursePictureInit, 1, 0, 0x5B);
    TaskStart(CourseRiderInit, 1, 0, 0x5B);
    TaskStart(CourseQuestionInit, 1, 0, 0x5A);
    if (session->choose_laps != 0 && session->mode == BATTLE) {
        TaskStart(LapsWindowInit, 1, 0, 0x5A);
    }
    scene->count = CourseSelectListOpen(scene->courses);
    for (i = 0; i < scene->count; i++) {
        if (session->course == scene->courses[i]) {
            break;
        }
    }
    scene->cursor = i;
    scene->old_course = scene->course = session->course;
    scene->laps = session->laps;
    if (scene->single != 0) {
        scene->pose = 0;
        scene->state = COURSE_LOOK;
        scene->cursor = session->course;
        scene->courses[scene->cursor] = session->course;
        TaskStart(CoursePagePatternInit, 1, 0, 0x64);
        TaskStart(CoursePageTextInit, 1, 0, 0x64);
    }
    SceneSetStep(CourseSelectWaitLoad);
}

/*
 * @routine 8001EAB0 CourseSelectWaitLoad
 * WHAT IT DOES: Waits until everything is loaded, then lets the picture come up.
 * HOW: At least three steps, and no loading left in hand.
 * Entry: nothing. Exit: nothing.
 */
void CourseSelectWaitLoad(void) {
    CourseSelect *scene;

    if (!TickWhole()) {
        return;
    }
    scene = SceneMemory();
    scene->timer++;
    if (scene->timer >= 3) {
        scene->timer = 2;
        if (RomLoadsLeft() == 0) {
            scene->timer = 0;
            ViewFade(NULL, 0, 14);
            SceneSetStep(CourseSelectWaitFade);
        }
    }
}

/*
 * @routine 8001EB1C CourseSelectWaitFade
 * WHAT IT DOES: Waits until the picture is bright, then lets the player choose.
 * HOW: Asks the fade.
 * Entry: nothing. Exit: nothing.
 */
void CourseSelectWaitFade(void) {
    if (TickWhole() && ViewFadeLeft(NULL) == 0) {
        SceneSetStep(CourseSelectUpdate);
    }
}

/*
 * @routine 8001EB4C CourseSelectUpdate
 * WHAT IT DOES: Runs the choice of a course.
 * HOW: By state, in whole steps. Every pad in the game may move the cursor, but only the first to do so in a step counts. After a move the old course's tasks end, and nothing new is loaded until some steps after their last loading, so that no memory still in use is given away. A game for several players may choose the laps too.
 * Entry: nothing. Exit: nothing.
 */
void CourseSelectUpdate(void) {
    CourseSelect *scene;
    s32 i;
    u8 old;

    scene = SceneMemory();
    if (scene->state == COURSE_LOOK || scene->state == COURSE_PAGE) {
        MachineTouchScreen(TOUCH_MENU, 0);      /* nothing to tap, but a way back */
    }
    if (!TickWhole()) {
        return;
    }
    switch (scene->state) {
    case COURSE_CHOOSE:
        old = scene->cursor;
        for (i = 0; i < session->players; i++) {
            if (old == scene->cursor) {
                if (pads_pressed[i] & PRESS_UP) {
                    scene->cursor--;
                    scene->direction = 0;
                    if (scene->cursor < 0) {
                        scene->cursor = scene->count - 1;
                    }
                } else if (pads_pressed[i] & PRESS_DOWN) {
                    scene->cursor++;
                    scene->direction = 1;
                    if (scene->cursor > scene->count - 1) {
                        scene->cursor = 0;
                    }
                }
            }
        }
        if (old != scene->cursor) {
            SoundOnceFullLowEcho(SOUND_MOVE);
            scene->state = COURSE_TURN;
            scene->timer = 0;
            scene->old_course = scene->courses[old];
            scene->course = scene->courses[scene->cursor];
            if (scene->shown >= STEPS_TO_SETTLE) {
                scene->shown = 0;
                TaskEndKind(0);
                scene->loading = 1;
                scene->load_started = frame_counter;
                ViewFade(&scene->views[3], 0xFF, 0);
                ViewFade(&scene->views[2], 0xFF, 0);
            } else {
                scene->shown = 0;
            }
        } else {
            CourseSelectShowCourse();
            for (i = 0; i < session->players; i++) {
                if (scene->state == COURSE_CHOOSE && scene->leaving != LEAVE_BACK) {
                    if (pads_pressed[i] & (BUTTON_A | BUTTON_START)) {
                        if (session->choose_laps != 0 && session->mode == BATTLE) {
                            scene->state = COURSE_LAPS;
                            scene->laps = session->laps;
                        } else {
                            scene->state = COURSE_CONFIRM;
                        }
                    } else if (pads_pressed[i] & BUTTON_B) {
                        SoundOnceFullLowEcho(SOUND_BACK);
                        scene->leaving = LEAVE_BACK;
                    }
                }
            }
        }
        break;
    case COURSE_CONFIRM:
        CourseSelectShowCourse();
        for (i = 0; i < session->players; i++) {
            if (scene->state == COURSE_CONFIRM && scene->leaving != LEAVE_ON) {
                if (pads_pressed[i] & BUTTON_B) {
                    SoundOnceFullLowEcho(SOUND_BACK);
                    scene->state = COURSE_CHOOSE;
                } else if (pads_pressed[i] & (BUTTON_A | BUTTON_START)) {
                    scene->leaving = LEAVE_ON;
                    session->course = scene->courses[scene->cursor];
                    if (session->mode == SOLO) {
                        session->colors[0] = course_rider_colors[session->course];
                    }
                    CourseSelectSetLaps();
                    ChannelPlayFullLowEcho(SOUND_DECIDE, 0);
                }
            }
        }
        break;
    case COURSE_LOOK:
        CourseSelectShowCourse();
        if (pads_pressed[0] & (BUTTON_A | BUTTON_START)) {
            SoundOnceFullLowEcho(SOUND_ACCEPT);
            ViewFade(&scene->views[2], 0xFF, 8);
            scene->state = COURSE_LOOK_ENDS;
        } else if (pads_pressed[0] & BUTTON_B) {
            SoundOnceFullLowEcho(SOUND_BACK);
            scene->leaving = LEAVE_BACK;
        }
        break;
    case COURSE_LOOK_ENDS:
        if (ViewFadeLeft(&scene->views[2]) == 0) {
            TaskEndKind(0);
            scene->loading = 1;
            scene->load_started = frame_counter;
            scene->state = COURSE_PAGE_OPENS;
            ViewAdd(&scene->views[4], &scene->views[0], 11, 18, 0);
            ViewSetGroup(&scene->views[4], 12);
            ViewSetPlace(&scene->views[4], 0, 0, -92, -34, 92, 88);
            ViewFade(&scene->views[4], 0xFF, 0);
            ViewFade(&scene->views[4], 0, 8);
        }
        break;
    case COURSE_PAGE_OPENS:
        if (ViewFadeLeft(&scene->views[4]) == 0) {
            scene->state = COURSE_PAGE;
            scene->pose = 1;
        }
        break;
    case COURSE_PAGE_SHUTS:
        if (ViewFadeLeft(&scene->views[4]) == 0) {
            ViewRemove(&scene->views[4]);
            scene->state = COURSE_LOOK;
            scene->pose = 2;
        }
        break;
    case COURSE_PAGE:
        if (pads_pressed[0] & BUTTON_B) {
            SoundOnceFullLowEcho(SOUND_BACK);
            ViewFade(&scene->views[4], 0xFF, 8);
            scene->state = COURSE_PAGE_SHUTS;
            scene->shown = 0;
        } else if (pads_pressed[0] & (BUTTON_A | BUTTON_START)) {
            scene->leaving = LEAVE_ON;
            session->colors[0] = course_rider_colors[session->course];
            SoundOnceFullLowEcho(SOUND_DECIDE);
        }
        break;
    case COURSE_LAPS:
        CourseSelectShowCourse();
        old = scene->laps;
        for (i = 0; i < session->players; i++) {
            if (old == scene->laps) {
                if (pads_pressed[i] & PRESS_RIGHT) {
                    scene->laps++;
                    if (scene->laps > MOST_LAPS) {
                        scene->laps = 1;
                    }
                } else if (pads_pressed[i] & PRESS_LEFT) {
                    scene->laps--;
                    if (scene->laps == 0) {
                        scene->laps = MOST_LAPS;
                    }
                }
            }
        }
        if (old != scene->laps) {
            SoundOnceFullLowEcho(SOUND_MOVE);
        } else {
            for (i = 0; i < session->players; i++) {
                if (scene->state == COURSE_LAPS) {
                    if (pads_pressed[i] & (BUTTON_A | BUTTON_START)) {
                        scene->state = COURSE_CONFIRM;
                    } else if (pads_pressed[i] & BUTTON_B) {
                        SoundOnceFullLowEcho(SOUND_BACK);
                        scene->state = COURSE_CHOOSE;
                    }
                }
            }
        }
        break;
    }
    if (scene->loading != 0 && TaskRoom(0) == 0x44) {
        if ((u16)(frame_counter - scene->load_started) > STEPS_IN_USE) {
            scene->loading = 0;
        }
    }
    if (scene->leaving != 0) {
        SongFadeOut(10);
        if (scene->leaving == LEAVE_BACK) {
            ViewFade(NULL, 0xFF, 8);
        } else {
            ViewFade(NULL, 0xFF, 16);
        }
        SceneSetStep(CourseSelectClose);
    }
}

/*
 * @routine 8001F25C CourseSelectClose
 * WHAT IT DOES: Closes the course scene once it is dark.
 * HOW: Ends its views and gives its files back. leaving tells the result.
 * Entry: nothing. Exit: nothing.
 */
void CourseSelectClose(void) {
    CourseSelect *scene;

    scene = SceneMemory();
    if (TickWhole() && ViewFadeLeft(NULL) == 0) {
        ViewRemove(&scene->views[0]);
        ViewRemove(&scene->views[2]);
        ViewRemove(&scene->views[3]);
        ViewRemove(&scene->views[1]);
        ViewRemove(&scene->views[5]);
        scene->files[0] = BlockFree(scene->files[0]);
        scene->files[1] = BlockFree(scene->files[1]);
        scene->files[2] = BlockFree(scene->files[2]);
        scene->files[3] = BlockFree(scene->files[3]);
        scene->files[4] = BlockFree(scene->files[4]);
        if (scene->leaving == LEAVE_ON) {
            SceneEnd(CourseSelectReturnOn);
            if (scene->single != 0) {
                ViewRemove(&scene->views[4]);
            }
        } else {
            SceneEnd(CourseSelectReturnBack);
        }
    }
}

/*
 * @routine 8001F33C CourseSelectReturnOn
 * WHAT IT DOES: Tells the scene that opened this one that a course is chosen.
 * HOW: Its result is 1.
 * Entry: nothing. Exit: nothing.
 */
void CourseSelectReturnOn(void) {
    SceneSetResult(1);
}

/*
 * @routine 8001F358 CourseSelectReturnBack
 * WHAT IT DOES: Tells the scene that opened this one that the player went back.
 * HOW: Its result is 0xFF.
 * Entry: nothing. Exit: nothing.
 */
void CourseSelectReturnBack(void) {
    SceneSetResult(0xFF);
}

/*
 * @routine 8001F374 CourseSelectSetLaps
 * WHAT IT DOES: Writes down how many laps the chosen course is raced for.
 * HOW: Alone it is three, and one on every fourth course and on the special ones; otherwise what was chosen.
 * Entry: nothing. Exit: nothing.
 */
void CourseSelectSetLaps(void) {
    CourseSelect *scene;
    u8 course;

    scene = SceneMemory();
    course = session->course;
    if (session->mode == SOLO) {
        if (course == 3 || course == 7 || course == 11 || course >= 12) {
            session->laps = 1;
            session->players = 1;
        } else {
            session->laps = 3;
            session->players = 1;
        }
    } else {
        session->laps = scene->laps;
        session->chosen_laps = scene->laps;
    }
}

/*
 * @routine 8001F42C CourseSelectShowCourse
 * WHAT IT DOES: Brings the course under the cursor into its view.
 * HOW: Nothing for three steps, then it sets the view's light, depth and fog for the course and starts the flight over it, and once everything is loaded the view fades in.
 * Entry: nothing. Exit: nothing.
 */
void CourseSelectShowCourse(void) {
    CourseSelect *scene;
    const CourseFacts *look;
    u8 shown;
    u8 course;

    scene = SceneMemory();
    if (scene->loading == 0) {
        shown = scene->shown;
        if (shown < STEPS_TO_SETTLE) {
            scene->shown = shown + 1;
            if (scene->shown == STEPS_TO_SETTLE) {
                course = scene->courses[scene->cursor];
                look = CourseFactsFind(course);
                ViewGroupSetLights(100, 1, &look->light, look->shade);
                if (course == 11) {
                    ViewSetLens(&scene->views[2], 50.0f, 1.3333334f, 10.0f, 1000.0f);
                    ViewGroupSetFog(100, 900, 999, look->fog_red, look->fog_green, look->fog_blue);
                    SnowfallMakeForScene(&scene->views[2]);
                } else {
                    ViewSetLens(&scene->views[2], 50.0f, 1.3333334f, 10.0f, 4000.0f);
                    ViewGroupSetFog(100, 995, 999, look->fog_red, look->fog_green, look->fog_blue);
                }
                TaskStart(CourseFlightInit, 0, 0, 0x5B);
                CourseSceneryMake(course);
                scene->shown++;
            }
        } else if (shown < STEPS_TO_SHOW) {
            scene->shown = shown + 1;
        } else if (RomLoadsLeft() == 0) {
            ViewFade(&scene->views[3], 0, 0);
            ViewFade(&scene->views[2], 0, 20);
        }
    }
}

/*
 * @routine 8001F5EC CourseSelectListOpen
 * WHAT IT DOES: Lists the courses that are open.
 * HOW: Alone from the first twelve, by what the player has reached; for several players from fifteen, by a table of its own. A course that is closed writes a 0 at its own place, which the next open one or nothing overwrites.
 * Entry: room for sixteen numbers. Exit: how many are open.
 */
s32 CourseSelectListOpen(u8 *list) {
    s32 i;
    s32 last;
    u8 count;

    count = 0;
    last = session->mode != SOLO ? BATTLE_COURSES : SOLO_COURSES;
    for (i = 0; i < last; i++) {
        if (session->mode == SOLO) {
            if (saved_game->courses[i] != 0) {
                list[count] = i;
                count++;
            } else {
                list[i] = 0;
            }
        } else {
            if (saved_game->battle_courses[i] != 0) {
                list[count] = i;
                count++;
            } else {
                list[i] = 0;
            }
        }
    }
    return count;
}
