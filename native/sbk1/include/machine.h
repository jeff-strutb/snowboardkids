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
#define TAP_TAKES 0x8000        /* A: what a tap on a choice presses */
void MachineTap(s32 id, s32 way, s32 press, s32 x, s32 y, s32 w, s32 h);
/* 1 while a tap is on its way to that one: the menu puts its cursor there itself, before it
 * tells it, and the next press takes it */
s32 MachineTapGoes(s32 id);
void MachineTapBack(s32 ready);             /* B is the way back from here; 0 not heeded yet */
/* Told every tick by a screen where Escape and Backspace are the way back, B, instead of
 * opening the pause menu */
void MachineKeysBack(void);
/* 1 where the player uses his fingers: texts and lines may be made for them */
s32 MachineTouched(void);
/* The room there is for a menu: from the middle of the screen, free of cameras and bars; how much
 * of its upper left corner the arrow back takes. Exit: how high a line has to be for a finger,
 * 0 where the player does not use his */
s32 MachineTapRoom(s32 *left, s32 *top, s32 *right, s32 *bottom, s32 *corner);
/* 1 on a telephone or a tablet: one plays there, and others over the network alone */
s32 MachineOnePlayer(void);

/* the controllers: a bit for each port that has one; all four as they are now */
u8 MachinePadsPresent(void);
void MachinePadsRead(OSContPad pads[4]);
/* the motor in a pad. Every pad stands for one with a Rumble Pak in it, for there is
 * nothing to put into it; one without a motor just does not shake */
s32 MachineRumblePresent(s32 pad);
void MachineRumbleSet(s32 pad, s32 on);

/* The pause menu (os/controls.c), a tick of it. The game says whether it is at its title, and
 * is told whether the menu is open and the game to stand still, or to go to its title, or to
 * begin the race again or leave it, which are there while the game says so (PAUSE_MAY_). What is
 * on the menu: places from the middle of the screen, in the order it is drawn. */
enum { PAUSE_SHUT, PAUSE_OPEN, PAUSE_TO_TITLE, PAUSE_RACE_AGAIN, PAUSE_RACE_LEAVE };
enum { PAUSE_MAY_LEAVE = 1, PAUSE_MAY_RESTART = 2, PAUSE_MAY_LEAVE_GAME = 4 };
enum { PAUSE_HEADING, PAUSE_PLAYER, PAUSE_CONTROL, PAUSE_BUTTON };
#define PAUSE_ITEMS 28
typedef struct PauseItem {
    u8 kind;                    /* PAUSE_HEADING..: the heading, a player, a control, a button */
    u8 number;                  /* the player, 0 to 3 */
    u8 chosen;                  /* the cursor is on it */
    u8 on;                      /* the player: his controls are shown; a control: it waits */
    u8 faint;                   /* there is no controller for it */
    s16 x, y, w, h;
    char name[20];              /* (the heading's is what the player plays with) */
    char value[16];             /* the key or button; ON or OFF */
} PauseItem;
s32 MachinePauseRun(s32 at_title, s32 race);
s32 MachinePauseItems(const PauseItem **items, const char **hint);
/* 1 where START in a race opens it, 0 in a script of the console's pads alone, which has the
 * cartridge's own pause; and START was pressed by that player */
s32 MachinePauseThere(void);
void MachinePauseOpen(s32 player);
void MachinePauseShut(void);        /* at the end of a network race: the lobby would stand still behind it */
s32 MachineFps(void);           /* the pictures drawn a second; -1 when they are not to be shown */

/* The lines about the game controllers, in the small letters at the screen's upper left */
#define CONTROLS_TEXT 40
enum { CONTROLS_PLAIN, CONTROLS_TITLE };
typedef struct ControlsLine {
    s16 x, y;
    u8 look;                    /* CONTROLS_* */
    u8 text[CONTROLS_TEXT];
} ControlsLine;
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

/* Play over the local network (os/net.c). One machine has the game and up to three others join
 * it. In the lobby all see the same: who is there, his rider, the course. A race is run by
 * every machine for itself; what is sent are the controllers, and a tick is run once they are
 * all there. The lower a player's number, the longer he is there; the host has the first. */
#define NET_PLAYERS 4
#define NET_RIDERS 6
#define NET_BOARDS 15
#define NET_COURSES 11
#define NET_GAMES 8
enum { NET_OFF, NET_OPENS, NET_SEARCHES, NET_JOINS, NET_LOBBY, NET_RACE };
enum {                              /* why it ended, or did not begin */
    NET_WHY_NONE, NET_WHY_NO_NETWORK, NET_WHY_NO_ANSWER, NET_WHY_FULL, NET_WHY_RACING, NET_WHY_VERSION,
    NET_WHY_HOST_LEFT, NET_WHY_LOST, NET_WHY_OUT_OF_STEP, NET_WHYS
};
enum { NET_MAC, NET_WINDOWS, NET_LINUX, NET_IOS, NET_ANDROID, NET_MACHINES };
enum { NET_READY, NET_ALONE, NET_NOT_READY };
enum { NET_NEAR_NONE, NET_NEAR_ON, NET_NEAR_OFF, NET_NEAR_DENIED };
enum { NET_TICK_GOES, NET_TICK_WAITS, NET_TICK_STOPS };
typedef struct NetGame {            /* one that was found */
    u32 number;
    u8 players, racing;
    u8 character, machine;          /* the host's */
    u8 other;                       /* not the same version: it cannot be joined */
    char place[16];                 /* his address, or BLUETOOTH */
} NetGame;
typedef struct NetPlayer {
    u8 there, ready;
    u8 character, board;
    u8 machine;                     /* NET_MAC.. */
    u8 wins;                        /* races, since he came */
} NetPlayer;
typedef struct NetLobby {
    u8 me;                          /* the player who plays here */
    u8 players;
    u8 racing;
    u8 choosing;                    /* the host is looking for a course */
    u8 course, laps, boxes_off, coins_off;
    u8 delay;                       /* ticks from a press until it counts */
    u16 race;                       /* its number */
    NetPlayer player[NET_PLAYERS];
} NetLobby;
void MachineNetHost(s32 character, s32 board);          /* have a game */
void MachineNetSearch(void);                            /* look for games */
/* play without a network, over Bluetooth, which the telephones have among each other:
 * NET_NEAR_NONE: not here; _OFF: it is switched off; _DENIED: the player does not allow it */
s32 MachineNetNear(void);
s32 MachineNetGames(NetGame *games, s32 most);          /* those there are: how many */
void MachineNetJoin(u32 number, s32 character, s32 board);
void MachineNetLeave(void);         /* the end of any of it; of a host's game for all */
s32 MachineNetState(void);          /* NET_OFF.. */
s32 MachineNetWhy(void);            /* why it is NET_OFF, told once: NET_WHY_NONE.. */
void MachineNetLobby(NetLobby *lobby);
void MachineNetChoose(s32 character, s32 board, s32 ready);     /* what this player wants */
/* the board a rider gets who would like that one: the hidden one has three of his own, 12 to 14, and nobody else has those */
s32 MachineNetBoard(s32 character, s32 board);
/* the host's: the race that is to be; whether all are ready; and begin it, 1 when it does */
void MachineNetSet(s32 course, s32 laps, s32 boxes_off, s32 coins_off, s32 choosing);
s32 MachineNetReady(void);
s32 MachineNetStart(void);
/* The race: its first tick is the next. For each one: what is pressed here goes in, with a sum
 * of the riders as they are, and all four controllers for the tick come out, and who is gone,
 * by bits. NET_TICK_WAITS: not all are there yet, the tick is not to be run. NET_TICK_STOPS:
 * there will be no more */
void MachineNetRaceBegin(void);
s32 MachineNetRaceTick(const OSContPad *mine, OSContPad pads[4], u32 sum, s32 *gone);
void MachineNetRaceEnd(s32 winner);     /* it is over; who won, -1 for none of them */
/* the host's: the race is over for all, in the same tick (NET_TICK_STOPS), and they are in the lobby again */
void MachineNetRaceQuit(void);

/* The mixer's thread and the game's both use the sound's state: whoever does holds
 * this. It may be taken again by the thread that has it. */
void MachineSoundLock(void);
void MachineSoundUnlock(void);
/* the mixer's thread sets out: from now on it calls SoundMix (sound/synth.c) for the
 * time that passes */
void MachineSoundStart(void);

#endif
