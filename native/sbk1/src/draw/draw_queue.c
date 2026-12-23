/* The draw queue: while the objects run they leave a note of what to draw, and
 * the notes are worked off when the picture is put together. The notes come out
 * of a heap that is empty again each tick. */
#define SBK_RAW_NAMES
#include "sbk.h"
#include "frame.h"

extern u8 view_number;               /* the view being drawn */

#define NOTES_SIZE 0x40000

static _Alignas(16) u8 notes[NOTES_SIZE];
static u32 notes_used;

/* The routines whose pictures stay at the sides of the screen when the window is wider or
 * higher than the console's: a race's panels. All others' stay together in the middle. */
typedef struct SidePictures {
    void (*draw)(void *);
    u8 place;               /* GX_PLACE_* */
} SidePictures;

static const SidePictures side_pictures[] = {
    { PanelOneDraw, GX_PLACE_EACH },
    { PanelOneWords, GX_PLACE_EACH },
    { PanelShortDraw, GX_PLACE_EACH },
    { PanelHalfDraw, GX_PLACE_EACH },
    { PanelHalfWords, GX_PLACE_EACH },
    { PanelQuarterDraw, GX_PLACE_EACH },
    { PanelQuarterWords, GX_PLACE_EACH },
    { PanelTimeAttackDraw, GX_PLACE_EACH },
    { PanelTimeAttackWords, GX_PLACE_EACH },
    { PanelSpeedGameDraw, GX_PLACE_EACH },
    { PanelSpeedGameWords, GX_PLACE_EACH },
    { PanelShotGameDraw, GX_PLACE_EACH },
    { PanelShotGameWords, GX_PLACE_EACH },
    { PanelTrickGameDraw, GX_PLACE_EACH },
    { PanelTrickGameWords, GX_PLACE_EACH },
    { ProgressMarkersDraw, GX_PLACE_SIDE_MIDDLE },
    { (void (*)(void *))ItemFlashDraw, GX_PLACE_SIDE },
};

/*
 * WHAT IT DOES: Tells the drawer what comes next is a note's: whose it is, by which it
 *   finds the same in the frame before, and where its pictures go.
 * Entry: the note, the list it is on. Exit: nothing.
 */
static void NoteMark(const DrawNote *note, DrawNote **list) {
    u32 i;

    gxMark(gfx_next++, view_number, note->arg);
    gxMarkAlso(gfx_next++, note->draw);
    gxMarkAlso(gfx_next++, list);
    for (i = 0; i < sizeof(side_pictures) / sizeof(side_pictures[0]); i++) {
        if (side_pictures[i].draw == note->draw) {
            gxPlace(gfx_next++, side_pictures[i].place);
        }
    }
}

/*
 * WHAT IT DOES: Empties the notes' heap, once a frame.
 */
void DrawQueueEmpty(void) {
    notes_used = 0;
}

/*
 * WHAT IT DOES: Takes room from the notes' heap.
 * HOW: Nothing is ever given back but by emptying it.
 * Entry: the bytes wanted. Exit: the room, or NULL when it is full.
 */
void *DrawQueueAlloc(u32 size) {
    u8 *start;

    size = (size + 15) & ~15u;
    if (size > NOTES_SIZE - notes_used) {
        return NULL;
    }
    start = notes + notes_used;
    notes_used += size;
    return start;
}

/*
 * WHAT IT DOES: Notes something to be drawn this frame.
 * HOW: Puts the note in front of its list, so the last one noted is drawn
 *   first. Without room it is left out.
 * Entry: the list, the routine that draws, what it is given. Exit: nothing.
 */
void DrawQueueAdd(DrawNote **list, void (*draw)(void *), void *arg) {
    DrawNote *note;

    note = DrawQueueAlloc(sizeof(DrawNote));
    if (note != NULL) {
        note->next = *list;
        note->draw = draw;
        note->arg = arg;
        *list = note;
    }
}

/*
 * WHAT IT DOES: Draws everything on a list of notes.
 * HOW: Calls each note's routine, and stops early when the display list is
 *   nearly full.
 * Entry: the list. Exit: nothing.
 */
void DrawQueueRun(DrawNote **list) {
    DrawNote *note;

    for (note = *list; note != NULL; note = note->next) {
        if (gfx_next - frame_work->list > LIST_FULL) {
            return;
        }
        NoteMark(note, list);
        MenuZoomBegin(note->draw);
        if (note->draw == PanelEmptyQuarterDraw) {      /* (it stands in the view nobody has) */
            gxSpace(gfx_next++, GX_SPACE_VIEW, 0, 161, 121, 305, 225);
            note->draw(note->arg);
            gxSpace(gfx_next++, GX_SPACE_SCREEN, 0, 16, 16, 304, 224);
        } else {
            note->draw(note->arg);
        }
        MenuZoomEnd();
    }
}
