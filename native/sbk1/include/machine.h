/* machine.h: what the game asks of the machine it runs on (platform/). */
#ifndef MACHINE_H
#define MACHINE_H
#include "types.h"
#include "gbi.h"

/* the display: wait for its next retrace, 60 a second */
void MachineRetraceWait(void);
/* not 0 once the window was closed: the run is to come to its end */
s32 MachineRunEnds(void);
/* a game frame was run: its state is written down, when that was asked for (os/statelog.c) */
void MachineStateLog(void);
/* draw a finished display list; it is on the screen from the next retrace. The list and
 * all it points at have been read when this returns */
void MachineFrameDraw(const Gfx *list);
/* When the picture fills the window (gx_fills, gbi.h): what of the plane the screen lies in
 * the window shows, in the screen's pixels; and how many times as far across and down as the
 * console's a view shows there, 1 or more. They are for what is drawn alone: the game must
 * play the same in every window. */
void MachinePictureEdges(s32 *left, s32 *top, s32 *right, s32 *bottom);
void MachineViewOpens(f32 *across, f32 *down);

/* A screen that is touched (os/touch.c). What goes on, told every tick that it does: somebody
 * rides, and has the controls over the picture; a race goes on, with nobody at them; it is
 * paused. Anything else is a menu */
enum { SCENE_MENU, SCENE_RIDES, SCENE_RACE, SCENE_PAUSED };
void MachineScene(s32 scene);
/* what he who rides has to use, with the red button and with the blue one: its picture in
 * the panel's sheet, 0 for nothing; and whether he is in the air */
void MachineHolds(s32 red, s32 blue, s32 air);
/* What a menu has to tap, told every tick that it can be taken: its number in the menu; the
 * button that moves the cursor a step closer, 0 when it is there; the buttons that take it
 * then, 0 while the menu does not heed them yet; and where it is, from the middle of the
 * screen. None of it does anything elsewhere */
void MachineTap(s32 id, s32 way, s32 press, s32 x, s32 y, s32 w, s32 h);
void MachineTapBack(s32 ready);             /* B is the way back from here; 0 not heeded yet */
/* 1 where the player uses his fingers: texts and lines may be made for them */
s32 MachineTouched(void);

/* the controllers: a bit for each port that has one; all four as they are now */
u8 MachinePadsPresent(void);
void MachinePadsRead(OSContPad pads[4]);
/* the motor in a pad. Every pad stands for one with a Rumble Pak in it, for there is
 * nothing to put into it; one without a motor just does not shake */
s32 MachineRumblePresent(s32 pad);
void MachineRumbleSet(s32 pad, s32 on);

/* The controls page and the lines about the game controllers (os/controls.c), a tick of them:
 * 1 while the page is open; and what they say, in the small letters, places from the middle
 * of the screen. The page has all of the screen, the lines its upper left. */
#define CONTROLS_TEXT 40
enum { CONTROLS_PLAIN, CONTROLS_TITLE, CONTROLS_CHOSEN };
typedef struct ControlsLine {
    s16 x, y;
    u8 look;                    /* CONTROLS_* */
    u8 text[CONTROLS_TEXT];
} ControlsLine;
s32 MachineControlsRun(void);
/* What the first player presses for one of the console's buttons, by what he used last: the
 * name in capitals, a shorter one when brief. 0x000F: all four C buttons */
enum { BUTTON_AS_IT_IS, BUTTON_IS_KEY, BUTTON_IS_PADS };
s32 MachineButtonName(s32 button, char *name, s32 size, s32 brief);
s32 MachineControlsLines(const ControlsLine **lines);

/* The Controller Pak in a pad: 16 notes in 123 pages of 256 bytes, laid out as a real
 * one is, in a file of its own. It lies beside the Rumble Pak, not in its place. Each
 * call gives 0 when it was done, else what was wrong. */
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

typedef struct PakFile {
    u32 file_size;              /* in bytes, whole pages */
    u32 game_code;              /* four letters */
    u16 company_code;           /* two letters, 0 for an empty place */
    u8 ext_name[4];             /* in the paks' own letters */
    u8 game_name[16];
} PakFile;

s32 MachinePakOpen(s32 pad);        /* look what is there; before the others, each time */
s32 MachinePakRepair(s32 pad);      /* make a damaged one good, empty if need be */
/* the note with these codes and names (file_size is not looked at) */
s32 MachinePakFind(s32 pad, const PakFile *file, s32 *number);
s32 MachinePakMake(s32 pad, const PakFile *file, s32 *number);
s32 MachinePakErase(s32 pad, const PakFile *file);
s32 MachinePakState(s32 pad, s32 number, PakFile *file);    /* file is left alone for no note */
s32 MachinePakRead(s32 pad, s32 number, s32 offset, s32 size, u8 *data);
s32 MachinePakWrite(s32 pad, s32 number, s32 offset, s32 size, const u8 *data);
s32 MachinePakNotes(s32 pad, s32 *most, s32 *used);
s32 MachinePakSpace(s32 pad, s32 *bytes);                   /* what is free */

/* The mixer's thread and the game's both use the sound's state: whoever does holds
 * this. It may be taken again by the thread that has it. */
void MachineSoundLock(void);
void MachineSoundUnlock(void);
/* the mixer's thread sets out: from now on it calls SoundMix (sound/synth.c) for the
 * time that passes */
void MachineSoundStart(void);

#endif
