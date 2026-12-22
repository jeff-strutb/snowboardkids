/* The run of the game: what is set up when it starts, and then a tick on every beat of the
 * machine's clock until the window is closed. */
#include "sbk2.h"
#include "net.h"

#define FADE_AT_END 20
#define FADE_AT_TITLE 4

extern u16 frame_counter;              /* rounds the scenes have run, 30 a second */
extern u8 reset_seen;                  /* 1: the motors are left alone */

/*
 * WHAT IT DOES: Sets the scenes up, and the memory they draw and load with.
 */
static void GameBegin(void) {
    PictureInit();
    RomLoadsInit();
    SceneListReset();
    SceneStart(FirstSceneStart, 100);
    SceneStart(SoundSceneBegin, 250);
}

/*
 * WHAT IT DOES: Leaves whatever is played and begins again at the title.
 * HOW: As when the game starts, but its memory goes only when the last picture made from it is gone, and
 *   the front of the game leaves the logos out.
 */
static void GameToTitle(void) {
    NetView net;

    NetRaceExit();
    NetLook(&net);
    if (net.phase != NET_OFF) {
        NetLeave();
    }
    RumbleStopAll();
    reset_seen = 1;
    MusicStopSounds(FADE_AT_TITLE);
    SongDrop(FADE_AT_TITLE);
    RaceForget();
    FrontFlowAgain();
    PadsRest();
    TickRateSet(2);
    BlockReleaseAll();
    SmallLettersSet(NULL);
    GameBegin();
}

/*
 * @routine 8006DA40 MainThread
 * WHAT IT DOES: The game's thread: sets the game's parts up, then runs the game until the
 *   window is closed.
 * HOW: 60 times a second the pads are read, the scenes run and the picture is built. Two such
 *   ticks make a round of the console's; when only one does, every second beat is left out.
 *   In a race over the network a tick waits for the others' pads (net_play.c). While the pause menu holds the game
 *   there are no ticks: only the menu runs, over the last picture (menu/pause_menu.c).
 *   At the end the sound fades and the pads' motors stop. What was saved is in its file already.
 * Entry: nothing. Exit: nothing; the run is over.
 */
void MainThread(void) {
    s32 skip;

    TickStart();
    PadsInit();
    BlockReset();
    GameBegin();
    skip = FALSE;
    while (TRUE) {
        MachineTickWait();
        if (MachineRunEnds()) {
            break;
        }
        if (PauseMenuHolds()) {
            PauseMenuRun();
            PictureBuildPaused();
            if (PauseMenuLeft()) {
                GameToTitle();
            }
            continue;
        }
        if (skip) {
            skip = FALSE;
            continue;
        }
        if (!NetTickReady()) {
            continue;
        }
        TickNext();
        skip = tick_rate == 1;
        PadsTakeRead();
        BlockSweep();
        if (TickWhole()) {
            frame_counter++;
            FileSweep();
        }
        SceneRunAll();
        NetTickDone();
        RumbleFrame();
        PauseMenuRun();
        PictureBuild();
        MachineStateLog();
        if (PauseMenuLeft()) {
            GameToTitle();
        }
        PauseMenuLook();
    }
    MusicStopForGood(FADE_AT_END);
    RumbleStopAll();
}
