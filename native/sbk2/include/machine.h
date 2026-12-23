/* machine.h: what the game asks of the machine it runs on (platform/). */
#ifndef MACHINE_H
#define MACHINE_H
#include "types.h"
#include "gbi.h"

/* ---- the run (platform/os/thread.c) ----
 * The machine's clock beats 60 times a second. The game waits for the next beat and runs a
 * tick (system/main_loop.c). The display is another thread's: it draws between the last two
 * ticks at every refresh of the screen, whatever its rate. */
void MachineTickWait(void);
/* not 0 once the window was closed: the run is to come to its end */
s32 MachineRunEnds(void);
/* how many ticks make a step of the console's: 2, or 1 with SBK2_TICK=30 */
s32 MachineTickRate(void);
/* a tick was run: its state is written down, when that was asked for (os/statelog.c) */
void MachineStateLog(void);

/* ---- the picture (platform/gfx) ----
 * draw a finished display list, one a tick. The list and the matrices, lights, viewports, palettes
 * and vertices it points at are copied before this returns; the images it names, and the lists
 * it calls with all they name, are the pack's or stay for good. The display is not waited for.
 * The window's shape (ScreenLeft and the others, gbi.h) is taken anew for the next tick */
void MachineFrameDraw(const Gfx *list);
/* the window's shape: left, top, right, bottom in dots, for gxShape */
void MachinePictureShape(float seen[4]);
/* what the window shows, in the console's dots, rounded outwards: 0, 0, 320, 240 at 4 by 3 */
void MachinePictureEdges(s32 *left, s32 *top, s32 *right, s32 *bottom);
/* how many dots at the top and at the bottom lie under a phone's camera and its bar, while it is
 * held upright; else 0 */
void MachinePictureHidden(s32 *top, s32 *bottom);

/* ---- the controllers (platform/os/si.c) ----
 * a bit for each port that has one; all four as they are now */
u8 MachinePadsPresent(void);
void MachinePadsRead(OSContPad pads[4]);
/* the motor in a pad. Every pad stands for one with a Rumble Pak in it, for there is
 * nothing to put into it; one without a motor just does not shake */
s32 MachineRumblePresent(s32 pad);
void MachineRumbleSet(s32 pad, s32 on);

/* ---- the players' own controls (platform/os/si.c) ----
 * Which keys and which buttons of the game controllers are the console pad's. An input is one
 * of its buttons or one of its stick's four ways, in the order the console's pad is told
 * below. Players 0 and 1 have keys, all four a controller's buttons. */
enum { CONTROLS = 18 };                 /* A B Z START L R, the C buttons, the cross, the stick */
enum {
    CONTROL_A, CONTROL_B, CONTROL_Z, CONTROL_START, CONTROL_L, CONTROL_R,
    CONTROL_C_UP, CONTROL_C_DOWN, CONTROL_C_LEFT, CONTROL_C_RIGHT,
    CONTROL_CROSS_UP, CONTROL_CROSS_DOWN, CONTROL_CROSS_LEFT, CONTROL_CROSS_RIGHT,
    CONTROL_STICK_UP, CONTROL_STICK_DOWN, CONTROL_STICK_LEFT, CONTROL_STICK_RIGHT
};
enum { CONTROL_SET, CONTROL_WAITING, CONTROL_REFUSED };
enum { CONTROL_BY_NONE, CONTROL_BY_KEYS, CONTROL_BY_PAD };
enum { PROMPT_NONE = -1, PROMPT_KEY, PROMPT_BUTTON };
/* how many can play at this machine: four on a desktop; on a phone or a tablet one, and more over the network only */
s32 MachineLocalPlayers(void);
s32 MachineControlsShown(void);         /* 0 in a scripted run: only the cartridge's screens */
void MachineControlKeys(s32 player, s32 input, char *text, s32 size);
void MachineControlButtons(s32 player, s32 input, char *text, s32 size);
void MachineControlsReset(s32 player);  /* the defaults again */
/* the next key or button this player presses is the input's, Escape leaves it as it was. Until
 * then, and until all is let go, the pads are at rest */
void MachineControlWait(s32 player, s32 input);
s32 MachineControlWaiting(void);        /* CONTROL_REFUSED: another input needs the one pressed; still waiting */
void MachineControlCancel(void);        /* it is not waited for any more */
s32 MachineControlDevice(s32 player);   /* CONTROL_BY_: what he plays with, player 0 what he used last */
/* what player 0 presses for a button of the console's, by the device used last */
s32 MachineControlPrompt(u16 button, char *name, s32 size);
/* the name a pad's maker gave it; 0 when none is there */
s32 MachinePadName(s32 pad, char *name, s32 size);
/* the same of a controller that is plugged in, also while fingers play */
s32 MachineControllerName(s32 pad, char *name, s32 size);

/* ---- the pause menu's keys, buttons and mouse (platform/os/si.c) ----
 * They are the same whatever the players have chosen: the arrows, Return and Escape, the cross,
 * the stick and the lowest button. While it is open the pads are at rest. */
enum {
    MENU_UP = 1, MENU_DOWN = 2, MENU_LEFT = 4, MENU_RIGHT = 8, MENU_CHOOSE = 16, MENU_BACK = 32,
    MENU_BEFORE = 64, MENU_NEXT = 128   /* the player before, the next one */
};
enum { MENU_POINT_NONE, MENU_POINT_MOVED, MENU_POINT_CLICK };
s32 MachineMenuAsked(void);             /* Escape or a View button was pressed since this was last asked */
void MachineMenuOpen(s32 on);           /* what shuts it is nothing in the game until it is let go */
u32 MachineMenuRead(void);              /* what is held, of all devices */
s32 MachineMenuPoint(s32 *x, s32 *y);   /* where the mouse went or a finger tapped, in dots */

/* ---- the window (platform/os/main.c, platform/gfx/gfx.c) ---- */
s32 MachineWindowKinds(void);           /* 1: it can be full screen and the game can be quit; 0 on a phone */
s32 MachineWindowFull(void);
void MachineWindowFullSet(s32 on);
s32 MachineFpsShown(void);              /* the pictures a second are to be shown; kept in display.cfg */
void MachineFpsShow(s32 on);
s32 MachineFps(void);
void MachineRunEnd(void);               /* quit the game */

/* ---- the touch screen (platform/os/touch.c) ----
 * What fingers do depends on what the game shows. A menu names what can be tapped in each tick
 * while it draws (draw/taps.c); a tap or a swipe is then pressed on player 0's pad as a quick
 * thumb would. A race has a joystick on the left and its own few buttons on the right. All of it holds
 * for the picture of this tick only, and does nothing where nobody touches a screen. */
enum {
    TOUCH_MENU,         /* taps, swipes and a button for B; a tap is A and START where nothing is named */
    TOUCH_SCENE,        /* a scene is played: a tap is A, the button at the top START, which ends it */
    TOUCH_WALK,         /* the town: the joystick, a tap is A */
    TOUCH_RACE          /* the joystick and the race's buttons */
};
enum {                  /* what the buttons show */
    TOUCH_CAN_GRAB = 1, /* in the air and in no flip: JUMP and the joystick take hold of the board */
    TOUCH_HAS_ITEM = 2,
    TOUCH_HAS_SHOTS = 4,
    TOUCH_IN_AIR = 16,  /* the jump button shows a hand */
    TOUCH_NO_BACK = 8   /* a menu in which B does nothing: no button for it */
};
void MachineTouchScreen(s32 kind, s32 shows);
/* what the red and the blue button of a race show: the rider's weapon and item, as he has them, and how many shots */
void MachineTouchHolds(s32 weapon, s32 item, s32 count);
s32 MachineTouchShown(void);     /* the touch screen is what player 0 plays on: small lines are drawn larger */
/* The part of the screen a menu may use then, from its middle, and how high the way back in its upper left corner is.
 * Exit: how high a line has to be for a finger, 0 while no screen is touched. */
s32 MachineTapRoom(s32 *left, s32 *top, s32 *right, s32 *bottom, s32 *corner);
/* a place on the console's screen of 320 by 240, which a wide window goes beyond: a tap on it
 * presses `buttons`. With a row the cursor goes there first: from `cursor`, which the next ticks
 * tell anew, by the buttons `back` and `on`, one press at a time */
typedef struct TapPlace {
    s16 left;
    s16 top;
    s16 right;
    s16 bottom;
    u16 buttons;        /* pressed on the place itself, 0 for nothing */
    s16 row;            /* -1: no row */
    s16 cursor;
    u16 back;           /* what takes the cursor to a lower row */
    u16 on;             /* and to a higher one */
} TapPlace;
void MachineTapPlace(const TapPlace *place);
/* 1 while a tap is on its way to that row: a menu then puts its cursor there itself, at once, and
 * names the row with it there. (A menu that does not is walked there, one press at a time) */
s32 MachineTapGoes(const TapPlace *place);
/* told in each tick of a screen where Escape and Backspace are the way back, B, and Escape does
 * not open the pause menu (platform/os/si.c) */
void MachineKeysBack(void);

/* ---- the cartridge's own memory, 512 bytes (platform/os/save.c) ----
 * It is a file in the player's folder with the bytes a cartridge holds. */
#define MACHINE_SAVE_BYTES 0x200
s32 MachineSavePresent(void);       /* not 0: it can be read and written */
s32 MachineSaveRead(s32 offset, s32 size, u8 *data);            /* 0 when it was done */
s32 MachineSaveWrite(s32 offset, s32 size, const u8 *data);     /* 0 once it is on the disk */

/* ---- the Controller Pak in a pad (platform/os/io.c) ----
 * 16 notes in 123 pages of 256 bytes, laid out as a real one is, in a file of its own. It
 * lies beside the Rumble Pak, not in its place. Each call gives 0 when it was done, else
 * what was wrong. */
enum {
    MACHINE_PAK_NONE = 1,       /* no pad there, or no file can be made for it */
    MACHINE_PAK_FAILED = 4,     /* it could not be written */
    MACHINE_PAK_INVALID = 5,    /* no such note */
    MACHINE_PAK_EMPTY = 6,      /* the note was made and never written */
    MACHINE_PAK_NO_PAGES = 7,
    MACHINE_PAK_NO_NOTES = 8,
    MACHINE_PAK_EXISTS = 9,
    MACHINE_PAK_DAMAGED = 10    /* it cannot be read until it is repaired */
};

typedef struct PakNote {
    u32 file_size;              /* in bytes, whole pages */
    u32 game_code;              /* four letters */
    u16 company_code;           /* two letters, 0 for an empty place */
    u8 ext_name[4];             /* in the paks' own letters */
    u8 game_name[16];
} PakNote;

s32 MachinePakOpen(s32 pad);        /* look what is there; before the others, each time */
s32 MachinePakRepair(s32 pad);      /* make a damaged one good, empty if need be */
/* the note with these codes and names (file_size is not looked at) */
s32 MachinePakFind(s32 pad, const PakNote *note, s32 *number);
s32 MachinePakMake(s32 pad, const PakNote *note, s32 *number);
s32 MachinePakErase(s32 pad, const PakNote *note);
s32 MachinePakState(s32 pad, s32 number, PakNote *note);    /* note is left alone for no note */
s32 MachinePakRead(s32 pad, s32 number, s32 offset, s32 size, u8 *data);
s32 MachinePakWrite(s32 pad, s32 number, s32 offset, s32 size, const u8 *data);
s32 MachinePakNotes(s32 pad, s32 *most, s32 *used);
s32 MachinePakSpace(s32 pad, s32 *bytes);                   /* what is free */

/* ---- the sound (platform/os/thread.c) ----
 * The mixer's thread and the game's both use the sound's state: whoever does holds
 * this. It may be taken again by the thread that has it. */
void MachineSoundLock(void);
void MachineSoundUnlock(void);
/* the mixer's thread sets out: from now on it calls SoundMix (src/sound) for the time
 * that passes */
void MachineSoundStart(void);

/* ---- the overlays (platform/os/overlays.c) ----
 * The parts of the program that the console copied in when they were needed. All their code
 * is here all the time; to enter one puts its variables back to their first values, as
 * copying it in did. The numbers are those of tools/sbk2/rom.py. */
enum {
    OVERLAY_NONE = 0,
    OVERLAY_COUNTERS = 1,       /* random_overlay_rom */
    OVERLAY_RACE = 2,           /* race_code_rom */
    OVERLAY_RIDER_CHOICE = 3,   /* rider_choice_overlay_rom */
    OVERLAY_PLAYER_COUNT = 4,   /* player_count_overlay_rom */
    OVERLAY_CREDITS = 5,        /* credits_overlay_rom */
    OVERLAY_CUTSCENE = 6,       /* cutscene_overlay_rom */
    OVERLAY_COURSE_5 = 7,       /* the courses' own, in the cartridge's order */
    OVERLAY_COURSE_7,
    OVERLAY_COURSE_13,
    OVERLAY_COURSE_8,
    OVERLAY_COURSE_9,
    OVERLAY_COURSE_11,
    OVERLAY_COURSE_10,
    OVERLAY_COURSE_12,
    OVERLAY_COURSE_3,
    OVERLAY_COURSE_2,
    OVERLAY_COURSE_0,
    OVERLAY_COURSE_4,
    OVERLAY_COURSE_15,
    OVERLAY_COURSE_6,
    OVERLAYS
};
void OverlayEnter(s32 overlay);         /* OVERLAY_NONE does nothing */
s32 OverlayOfCourse(s32 course);        /* OVERLAY_NONE for courses 1 and 14, which have none */

#endif
