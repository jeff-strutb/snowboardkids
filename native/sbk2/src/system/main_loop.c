/* The run of the game: what is set up when it starts, and then a tick on every beat of the
 * machine's clock until the window is closed. */
#include "sbk2.h"

#define FADE_AT_END 20

extern u16 frame_counter;              /* rounds the scenes have run, 30 a second */

/*
 * @routine 8006DA40 MainThread
 * WHAT IT DOES: The game's thread: sets the game's parts up, then runs the game until the
 *   window is closed.
 * HOW: 60 times a second the pads are read, the scenes run and the picture is built. Two such
 *   ticks make a round of the console's; when only one does, every second beat is left out.
 *   In a race over the network a tick waits for the others' pads (net_play.c).
 *   At the end the sound fades and the pads' motors stop. What was saved is in its file already.
 * Entry: nothing. Exit: nothing; the run is over.
 */
void MainThread(void) {
    s32 skip;

    TickStart();
    PadsInit();
    BlockReset();
    PictureInit();
    RomLoadsInit();
    SceneListReset();
    SceneStart(FirstSceneStart, 100);
    SceneStart(SoundSceneBegin, 250);
    skip = FALSE;
    while (TRUE) {
        MachineTickWait();
        if (MachineRunEnds()) {
            break;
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
        PictureBuild();
        MachineStateLog();
    }
    MusicStopForGood(FADE_AT_END);
    RumbleStopAll();
}
