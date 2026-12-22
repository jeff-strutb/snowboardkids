/* What a rider's buttons and stick say this frame: read from the controller or
 * played back from a recording, and recorded on the way. */
#include "sbk.h"

#define DEMO_FRAMES 2400
#define RUN_FRAMES 4500
#define TIP_AT 26               /* the stick tipped this far counts as a button */

/* The buttons as a recording keeps them. */
#define KEEP_UP 0x01
#define KEEP_DOWN 0x02
#define KEEP_LEFT 0x04
#define KEEP_RIGHT 0x08
#define KEEP_A 0x10
#define KEEP_B 0x20
#define KEEP_Z 0x40

/* The controller's buttons, and the stick's way as four more. */
#define C_RIGHT 0x0001
#define C_LEFT 0x0002
#define C_DOWN 0x0004
#define C_UP 0x0008
#define PAD_Z 0x2000
#define PAD_B 0x4000
#define PAD_A 0x8000
#define STICK_UP 0x10000
#define STICK_DOWN 0x20000
#define STICK_RIGHT 0x40000
#define STICK_LEFT 0x80000
#define STICK_WAYS 0xF0000

/* A frame of a demo; one runs for each rider. */
typedef struct DemoFrame {
    u8 buttons;
    s8 stick_x;
    s8 stick_y;
} DemoFrame;

/* One rider's whole run. */
typedef struct RunTape {
    s32 frame;                     /* 0x0000: the frame to read or write */
    s32 length;                 /* 0x0004 */
    s8 good;                    /* 0x0008: 0 when the run did not fit */
    s8 course;                  /* 0x0009 */
    s8 character;
    s8 board;
    s8 design;
    s8 stick_x[RUN_FRAMES];     /* 0x000D */
    s8 stick_y[RUN_FRAMES];     /* 0x11A1 */
    u8 buttons[RUN_FRAMES];     /* 0x2335 */
} RunTape;

extern s16 pak_run_tape;          /* the memory of the run read from a pak */
extern s16 run_tape;          /* the memory of the run being recorded */
extern s32 scene_signal;          /* the race's flags; 1 while nobody may ride */
extern s32 buttons_held[];        /* each controller's buttons */
extern s8 pad_stick_x[];         /* and its stick */
extern s8 pad_stick_y[];

void *MemoryAddress(s32 file);
s32 RandomDraw(void);

/*
 * @routine 80083D80 RiderDemoRecord
 * WHAT IT DOES: Records a rider's frame of a demo.
 * HOW: The stick as it is, seven buttons packed in a byte. Stops after
 *   DEMO_FRAMES.
 * Entry: the rider. Exit: nothing.
 */
void RiderDemoRecord(Player *p) {
    DemoFrame (*demo)[DEMO_FRAMES];

    demo = MemoryAddress(run_tape);
    if (p->demo_frame < DEMO_FRAMES) {
        demo[p->number][p->demo_frame].stick_x = p->stick_x;
        demo[p->number][p->demo_frame].stick_y = p->stick_y;
        demo[p->number][p->demo_frame].buttons = 0;
        if (p->pad_held & C_UP) {
            demo[p->number][p->demo_frame].buttons |= KEEP_UP;
        }
        if (p->pad_held & C_DOWN) {
            demo[p->number][p->demo_frame].buttons |= KEEP_DOWN;
        }
        if (p->pad_held & C_RIGHT) {
            demo[p->number][p->demo_frame].buttons |= KEEP_RIGHT;
        }
        if (p->pad_held & C_LEFT) {
            demo[p->number][p->demo_frame].buttons |= KEEP_LEFT;
        }
        if (p->pad_held & PAD_A) {
            demo[p->number][p->demo_frame].buttons |= KEEP_A;
        }
        if (p->pad_held & PAD_B) {
            demo[p->number][p->demo_frame].buttons |= KEEP_B;
        }
        if (p->pad_held & PAD_Z) {
            demo[p->number][p->demo_frame].buttons |= KEEP_Z;
        }
        p->demo_frame++;
    }
}

/*
 * @routine 8008409C RiderDemoPlay
 * WHAT IT DOES: Plays back a rider's frame of a demo.
 * HOW: The other way round from RiderDemoRecord. After the last frame the
 *   controller is at rest.
 * Entry: the rider. Exit: nothing.
 */
void RiderDemoPlay(Player *p) {
    DemoFrame (*demo)[DEMO_FRAMES];

    demo = MemoryAddress(run_tape);
    if (p->demo_frame < DEMO_FRAMES) {
        p->stick_x = demo[p->number][p->demo_frame].stick_x;
        p->stick_y = demo[p->number][p->demo_frame].stick_y;
        p->pad_held = 0;
        if (demo[p->number][p->demo_frame].buttons & KEEP_UP) {
            p->pad_held |= C_UP;
        }
        if (demo[p->number][p->demo_frame].buttons & KEEP_DOWN) {
            p->pad_held |= C_DOWN;
        }
        if (demo[p->number][p->demo_frame].buttons & KEEP_RIGHT) {
            p->pad_held |= C_RIGHT;
        }
        if (demo[p->number][p->demo_frame].buttons & KEEP_LEFT) {
            p->pad_held |= C_LEFT;
        }
        if (demo[p->number][p->demo_frame].buttons & KEEP_A) {
            p->pad_held |= PAD_A;
        }
        if (demo[p->number][p->demo_frame].buttons & KEEP_B) {
            p->pad_held |= PAD_B;
        }
        if (demo[p->number][p->demo_frame].buttons & KEEP_Z) {
            p->pad_held |= PAD_Z;
        }
        p->demo_frame++;
    } else {
        p->stick_x = 0;
        p->stick_y = 0;
        p->pad_held = 0;
    }
}

/*
 * @routine 8008431C RiderInputRecord
 * WHAT IT DOES: Records a rider's frame, of a demo or of a run to be kept.
 * HOW: run_recording 5 is a demo. A run that goes on past RUN_FRAMES is marked bad.
 * Entry: the rider. Exit: nothing.
 */
void RiderInputRecord(Player *p) {
    RunTape *tape;

    if (p->run_recording == 5) {
        RiderDemoRecord(p);
    } else {
        tape = MemoryAddress(run_tape);
        if (tape->frame >= RUN_FRAMES) {
            tape->good = 0;
        } else {
            tape->stick_x[tape->frame] = p->stick_x;
            tape->stick_y[tape->frame] = p->stick_y;
            tape->buttons[tape->frame] = 0;
            if (p->pad_held & C_UP) {
                tape->buttons[tape->frame] |= KEEP_UP;
            }
            if (p->pad_held & C_DOWN) {
                tape->buttons[tape->frame] |= KEEP_DOWN;
            }
            if (p->pad_held & C_RIGHT) {
                tape->buttons[tape->frame] |= KEEP_RIGHT;
            }
            if (p->pad_held & C_LEFT) {
                tape->buttons[tape->frame] |= KEEP_LEFT;
            }
            if (p->pad_held & PAD_A) {
                tape->buttons[tape->frame] |= KEEP_A;
            }
            if (p->pad_held & PAD_B) {
                tape->buttons[tape->frame] |= KEEP_B;
            }
            if (p->pad_held & PAD_Z) {
                tape->buttons[tape->frame] |= KEEP_Z;
            }
            tape->frame++;
            tape->length = tape->frame;
        }
    }
}

/*
 * @routine 80084510 RiderInputPlay
 * WHAT IT DOES: Plays back a rider's frame, of a demo or of a kept run.
 * HOW: run_playing 5 is a demo, 1 the run read from a pak, 2 the one just recorded; any other value
 *   leaves the tape unset. Past the end nothing changes, so the last frame
 *   stays.
 * Entry: the rider. Exit: nothing.
 */
void RiderInputPlay(Player *p) {
    RunTape *tape;

    if (p->run_playing == 5) {
        RiderDemoPlay(p);
    } else {
        if (p->run_playing == 1) {
            tape = MemoryAddress(pak_run_tape);
        }
        if (p->run_playing == 2) {
            tape = MemoryAddress(run_tape);
        }
        if (tape->good != 0) {
            if (tape->frame < RUN_FRAMES) {
                p->stick_x = tape->stick_x[tape->frame];
                p->stick_y = tape->stick_y[tape->frame];
                p->pad_held = 0;
                if (tape->buttons[tape->frame] & KEEP_UP) {
                    p->pad_held |= C_UP;
                }
                if (tape->buttons[tape->frame] & KEEP_DOWN) {
                    p->pad_held |= C_DOWN;
                }
                if (tape->buttons[tape->frame] & KEEP_RIGHT) {
                    p->pad_held |= C_RIGHT;
                }
                if (tape->buttons[tape->frame] & KEEP_LEFT) {
                    p->pad_held |= C_LEFT;
                }
                if (tape->buttons[tape->frame] & KEEP_A) {
                    p->pad_held |= PAD_A;
                }
                if (tape->buttons[tape->frame] & KEEP_B) {
                    p->pad_held |= PAD_B;
                }
                if (tape->buttons[tape->frame] & KEEP_Z) {
                    p->pad_held |= PAD_Z;
                }
                tape->frame++;
            }
        }
    }
}

/*
 * @routine 80084730 RiderInputRead
 * WHAT IT DOES: Reads a rider's controls for this frame.
 * HOW: From the controller, recorded if run_recording says so, or from a recording if
 *   run_playing does. The stick tipped far enough counts as one of four more buttons;
 *   the clearing of those near the middle does nothing, all four were cleared
 *   before. Before the start and after the finish nothing is pressed.
 * Entry: the rider. Exit: nothing; pad_held is what is held, pad_pressed what was just
 *   pressed, pad_before what was held the frame before.
 */
void RiderInputRead(Player *p) {
    if (!(scene_signal & 1) && !(p->flags & 0x40)) {
        p->pad_before = riders[p->number].pad_held;
        if (p->run_playing == 0) {
            p->pad_held = buttons_held[p->number];
            p->stick_x = pad_stick_x[p->number];
            p->stick_y = pad_stick_y[p->number];
            if (p->run_recording != 0) {
                RiderInputRecord(p);
            }
        } else {
            RiderInputPlay(p);
        }
        p->pad_held &= ~STICK_WAYS;
        if (p->stick_x > TIP_AT) {
            p->pad_held |= STICK_RIGHT;
        }
        if (p->stick_x < -TIP_AT) {
            p->pad_held |= STICK_LEFT;
        }
        if (p->stick_y > TIP_AT) {
            p->pad_held |= STICK_UP;
        }
        if (p->stick_y < -TIP_AT) {
            p->pad_held |= STICK_DOWN;
        }
        if (p->stick_x < 8) {
            p->pad_held &= ~STICK_RIGHT;
        }
        if (p->stick_x > -8) {
            p->pad_held &= ~STICK_LEFT;
        }
        if (p->stick_y < 8) {
            p->pad_held &= ~STICK_UP;
        }
        if (p->stick_y > -8) {
            p->pad_held &= ~STICK_DOWN;
        }
        p->pad_pressed = p->pad_held & ~p->pad_before;
    } else {
        p->pad_before = 0;
        p->pad_held = 0;
        p->pad_pressed = 0;
        p->stick_x = 0;
        p->stick_y = 0;
    }
}

/*
 * @routine 80084958 RiderStruggleCount
 * WHAT IT DOES: Counts what a rider newly presses this frame, for the states he
 *   gets out of by struggling.
 * HOW: One for a new tip of the stick, one for A or B. A computer rider gets
 *   one a quarter of the time, and else goes by his buttons as well.
 * Entry: the rider. Exit: 0 to 2.
 */
s32 RiderStruggleCount(Player *p) {
    s32 pressed;
    s32 count;

    count = 0;
    if (p->by_computer != 0) {
        if ((RandomDraw() & 3) == 0) {
            return 1;
        }
    }
    pressed = p->pad_held & ~p->pad_before;
    if (pressed & STICK_WAYS) {
        count = 1;
    }
    if (pressed & (PAD_A | PAD_B)) {
        count++;
    }
    return count;
}
