/* A cutscene's script: 16 tracks, each a list of events in order of time.
 * All events lie in one array and are linked by their numbers; the ones not
 * used are in a list of their own. Much of this file was for the editor: to
 * put in, cut, copy and paste events, and to load and save the script. */
#include "sbk2.h"
#include "cutscene.h"
#include <stdio.h>

#define LAST_FRAME 0x8000
#define PLACES 16
#define LISTS 3
#define NOT_YET -1            /* what the file routines say while they work */
#define KIND_FIGURE 1
#define KIND_NO_FIGURE -1

/* The scripts that belong to one place, in three lists. */
typedef struct ScriptList {
    const PackedFile *files;
    s16 count;
} ScriptList;

typedef struct PlaceScripts {
    ScriptList lists[LISTS];
} PlaceScripts;

extern const PlaceScripts cutscene_places[PLACES];
extern CutsceneScript *cutscene_script;     /* the one that is played */
extern s32 cutscene_script_size;
extern CutsceneEvent cutscene_copy;         /* what was cut or copied, */
extern u8 cutscene_copy_full;
extern s16 cutscene_cut_track;              /* and where it was cut out */
extern s16 cutscene_cut_frame;
extern s8 cutscene_cut_undo;

/* the mark every script begins with */
static const char script_mark[8] = { 'E', 'D', 'A', 'T', '0', '0', '0', '1' };

/*
 * @routine 860B3360 CutsceneScriptCount
 * WHAT IT DOES: Tells how many scripts one of a place's three lists has.
 * HOW: Looks it up in the table of places.
 * Entry: the place, the list. Exit: how many, 0 when there is no such list.
 */
s16 CutsceneScriptCount(s16 place, s16 list) {
    if (list < 0 || list >= LISTS || place >= PLACES) {
        return 0;
    }
    return cutscene_places[place].lists[list].count;
}

/*
 * @routine 860B3420 CutsceneScriptMark
 * WHAT IT DOES: Finds the mark the script begins with. Nothing is known to reach it.
 * HOW: It is the second thing in the script.
 * Entry: nothing. Exit: the mark.
 */
char *CutsceneScriptMark(void) {
    return cutscene_script->mark;
}

/*
 * @routine 860B3430 CutsceneScriptMarkVersion
 * WHAT IT DOES: Finds the second half of the script's mark, "0001". Nothing is known to reach it.
 * HOW: It is four bytes on.
 * Entry: nothing. Exit: the version's text.
 */
char *CutsceneScriptMarkVersion(void) {
    return &cutscene_script->mark[4];
}

/*
 * @routine 860B3440 CutsceneScriptUsed
 * WHAT IT DOES: Tells how many events are in use. Nothing is known to reach it.
 * HOW: Reads it from the script.
 * Entry: nothing. Exit: how many.
 */
u16 CutsceneScriptUsed(void) {
    return cutscene_script->used;
}

/*
 * @routine 860B3450 CutsceneScriptDataSize
 * WHAT IT DOES: Tells the size of an event's settings. Nothing is known to reach it.
 * HOW: Reads it from the script.
 * Entry: nothing. Exit: the size.
 */
u8 CutsceneScriptDataSize(void) {
    return cutscene_script->data_size;
}

/*
 * @routine 860B3460 CutsceneScriptTracks
 * WHAT IT DOES: Tells how many tracks the script has.
 * HOW: Reads it from the script.
 * Entry: nothing. Exit: how many.
 */
u8 CutsceneScriptTracks(void) {
    return cutscene_script->tracks_used;
}

/*
 * @routine 860B3470 CutsceneScriptMagic
 * WHAT IT DOES: Reads a number of the script that is always 0x8000. Nothing is known to reach it.
 * HOW: Reads it from the script.
 * Entry: nothing. Exit: the number.
 */
u16 CutsceneScriptMagic(void) {
    return cutscene_script->unk14;
}

/*
 * @routine 860B3480 CutsceneScriptEvents
 * WHAT IT DOES: Tells how many events there is room for. Nothing is known to reach it.
 * HOW: Reads it from the script.
 * Entry: nothing. Exit: how many.
 */
u16 CutsceneScriptEvents(void) {
    return cutscene_script->events_size;
}

/*
 * @routine 860B3490 CutsceneScriptSet
 * WHAT IT DOES: Tells which set the cutscene plays in.
 * HOW: Reads it from the script.
 * Entry: nothing. Exit: the set.
 */
s16 CutsceneScriptSet(void) {
    return cutscene_script->set;
}

/*
 * @routine 860B34A0 CutsceneScriptSetPut
 * WHAT IT DOES: Changes the set the cutscene plays in. Nothing is known to reach it.
 * HOW: Writes it to the script.
 * Entry: the set. Exit: nothing.
 */
void CutsceneScriptSetPut(s16 set) {
    cutscene_script->set = set;
}

/*
 * @routine 860B34B0 CutsceneTrackFind
 * WHAT IT DOES: Finds a track of the script.
 * HOW: Looks it up in the script.
 * Entry: the track's number. Exit: the track.
 */
CutsceneTrack *CutsceneTrackFind(s32 track) {
    return &cutscene_script->tracks[track];
}

/*
 * @routine 860B34D0 CutsceneScriptLength
 * WHAT IT DOES: Tells how many frames the cutscene has.
 * HOW: Reads it from the script.
 * Entry: nothing. Exit: the frames.
 */
s16 CutsceneScriptLength(void) {
    return cutscene_script->length;
}

/*
 * @routine 860B34E0 CutsceneScriptLengthPut
 * WHAT IT DOES: Changes how many frames the cutscene has. Nothing is known to reach it.
 * HOW: Writes it to the script.
 * Entry: the frames. Exit: nothing.
 */
void CutsceneScriptLengthPut(s16 length) {
    cutscene_script->length = length;
}

/*
 * @routine 860B34F0 CutsceneScriptTitle
 * WHAT IT DOES: Tells which title the cutscene shows.
 * HOW: Reads it from the script.
 * Entry: nothing. Exit: the title.
 */
u8 CutsceneScriptTitle(void) {
    return cutscene_script->title;
}

/*
 * @routine 860B3500 CutsceneScriptTitlePut
 * WHAT IT DOES: Changes which title the cutscene shows. Nothing is known to reach it.
 * HOW: Writes it to the script.
 * Entry: the title. Exit: nothing.
 */
void CutsceneScriptTitlePut(u8 title) {
    cutscene_script->title = title;
}

/*
 * @routine 860B3510 CutsceneScriptEmptyFirst
 * WHAT IT DOES: Hands the script to EmptyResultFirst. Nothing is known to reach it.
 * HOW: That routine is empty, so nothing comes of it.
 * Entry: nothing. Exit: 1.
 */
s32 CutsceneScriptEmptyFirst(void) {
    EmptyResultFirst();
    return 1;
}

/*
 * @routine 860B3540 CutsceneScriptEmptySecond
 * WHAT IT DOES: Hands the script to EmptyResultSecond. Nothing is known to reach it.
 * HOW: That routine is empty, so nothing comes of it.
 * Entry: nothing. Exit: 1.
 */
s32 CutsceneScriptEmptySecond(void) {
    EmptyResultSecond();
    return 1;
}

/*
 * @routine 860B3570 CutsceneScriptLoad
 * WHAT IT DOES: Loads one of a place's scripts.
 * HOW: Keeps the list's number within 0 to 2 and finds the file.
 * Entry: the place, the list, which one. Exit: the file in memory, or NULL when there is none.
 */
CutsceneScript *CutsceneScriptLoad(s16 place, s16 list, s16 number) {
    const ScriptList *scripts;

    if (list >= LISTS) {
        list = LISTS - 1;
    } else if (list < 0) {
        list = 0;
    }
    if (place < PLACES) {
        scripts = &cutscene_places[place].lists[list];
        if (number < scripts->count) {
            return LoadPacked(scripts->files[number].file);
        }
    }
    return NULL;
}

/*
 * @routine 860B36C0 CutsceneScriptTake
 * WHAT IT DOES: Makes a loaded file the script and gives the file back.
 * HOW: Copies it when its mark is the right one.
 * Entry: the file. Exit: 1 when it was taken, else 0.
 */
s32 CutsceneScriptTake(CutsceneScript *file) {
    s32 taken = 1;

    if (memcmp(cutscene_script->mark, file->mark, sizeof file->mark) == 0) {
        *cutscene_script = *file;
    } else {
        taken = 0;
    }
    BlockFree(file);
    return taken;
}

/*
 * @routine 860B3734 CutsceneScriptSave
 * WHAT IT DOES: Saves the script. Nothing is known to reach it.
 * HOW: Asks for it and waits for an answer. The routine that is asked was emptied, so nothing is saved.
 * Entry: nothing. Exit: the answer.
 */
s32 CutsceneScriptSave(void) {
    s32 answer;

    PakSaveAsk();
    do {
        answer = PakSaveAnswer();
    } while (answer == NOT_YET);
    return answer;
}

/*
 * @routine 860B3790 CutsceneScriptRestore
 * WHAT IT DOES: Loads a saved script. Nothing is known to reach it.
 * HOW: Asks for it, waits for the answer, and takes it over when all went well and its mark is right. The routine that is asked was emptied, so the file stays blank and is never taken.
 * Entry: nothing. Exit: the answer, 0 when all went well.
 */
s32 CutsceneScriptRestore(void) {
    CutsceneScript *file;
    s32 answer;

    file = TaskGetBlock(cutscene_script_size);
    PakLoadAsk();
    do {
        answer = PakLoadAnswer();
    } while (answer == NOT_YET);
    if (answer == 0 && memcmp(cutscene_script->mark, file->mark, sizeof file->mark) == 0) {
        *cutscene_script = *file;
    }
    BlockFree(file);
    return answer;
}

/*
 * @routine 860B384C CutsceneEventTake
 * WHAT IT DOES: Takes an event out of the list of free ones.
 * HOW: Takes the first and makes the next one the first.
 * Entry: nothing. Exit: the event's number.
 */
u16 CutsceneEventTake(void) {
    u16 event;

    event = cutscene_script->free_first;
    cutscene_script->free_first = cutscene_script->events[event].next;
    return event;
}

/*
 * @routine 860B386C CutsceneEventClear
 * WHAT IT DOES: Clears an event's settings.
 * HOW: Sets all bytes of them to 0.
 * Entry: the event. Exit: nothing.
 */
void CutsceneEventClear(CutsceneEvent *event) {
    memset(&event->data, 0, sizeof event->data);
}

/*
 * @routine 860B388C CutsceneEventReset
 * WHAT IT DOES: Clears an event: its settings, frame and command, but not its links.
 * HOW: Uses CutsceneEventClear for the settings.
 * Entry: the event's number. Exit: nothing.
 */
void CutsceneEventReset(s32 event) {
    CutsceneEventClear(&cutscene_script->events[event]);
    cutscene_script->events[event].frame = 0;
    cutscene_script->events[event].group = 0;
    cutscene_script->events[event].command = 0;
}

/*
 * @routine 860B38E4 CutsceneScriptInit
 * WHAT IT DOES: Makes an empty script.
 * HOW: Links all events as free ones, writes the mark and the sizes, and gives each track one event of the empty command at frame 0.
 * Entry: the player. Exit: nothing; cutscene_script is the script.
 */
void CutsceneScriptInit(CutscenePlayer *player) {
    s32 i;
    u16 event;

    cutscene_script_size = sizeof(CutsceneScript);
    cutscene_script = TaskGetBlock(cutscene_script_size);
    for (i = 0; i < CUTSCENE_EVENTS; i++) {
        cutscene_script->events[i].next = i + 1;
        cutscene_script->events[i].prev = i - 1;
        CutsceneEventReset(i);
    }
    cutscene_script->events[0].prev = CUTSCENE_NO_EVENT;
    cutscene_script->events[CUTSCENE_EVENTS - 1].next = CUTSCENE_NO_EVENT;
    cutscene_script->unk0 = 0;
    memcpy(cutscene_script->mark, script_mark, sizeof script_mark);
    cutscene_script->free_last = CUTSCENE_EVENTS - 1;
    cutscene_script->free_first = 0;
    cutscene_script->used = 0;
    cutscene_script->data_size = sizeof cutscene_script->events[0].data;
    cutscene_script->tracks_used = CUTSCENE_TRACKS;
    cutscene_script->unk14 = 0x8000;
    cutscene_script->events_size = CUTSCENE_EVENTS;
    cutscene_script->set = 0;
    cutscene_script->length = 100;
    cutscene_script->title = 0;
    for (i = 0; i < CUTSCENE_TRACKS;) {
        cutscene_script->used++;
        event = CutsceneEventTake();
        cutscene_script->tracks[i].first = event;
        cutscene_script->tracks[i].model = -1;
        cutscene_script->tracks[i].unk6 = 0;
        cutscene_script->tracks[i].unk7 = -1;
        cutscene_script->tracks[i].unk8 = 0;
        cutscene_script->tracks[i].unk9 = -1;
        cutscene_script->events[event].next = CUTSCENE_NO_EVENT;
        cutscene_script->events[event].prev = CUTSCENE_NO_EVENT;
        CutsceneEventSetCommand(&cutscene_script->events[event], player, 0, 0, i++);
    }
    cutscene_copy_full = 0;
    cutscene_cut_track = -1;
    cutscene_cut_frame = -1;
    cutscene_cut_undo = 0;
}

/*
 * @routine 860B3B40 CutsceneScriptFree
 * WHAT IT DOES: Gives the script's memory back.
 * HOW: Does nothing when there is none.
 * Entry: nothing. Exit: nothing.
 */
void CutsceneScriptFree(void) {
    if (cutscene_script != NULL) {
        BlockFree(cutscene_script);
    }
}

/*
 * @routine 860B3B68 CutsceneTrackSearch
 * WHAT IT DOES: Finds an event of a track by its frame, or the one a new event would come after.
 * HOW: Goes along the list while the next event is not later than the frame.
 * Entry: the track, the frame, 1 to find the place for a new event or 0 to find an event of just that frame. Exit: the event's number; CUTSCENE_NO_EVENT when the frame is taken already, or when no event has it.
 */
u16 CutsceneTrackSearch(u8 track, u16 frame, u8 insert) {
    u16 event;
    u16 next;

    event = cutscene_script->tracks[track].first;
    next = CutsceneEventFind(event)->next;
    while (next != CUTSCENE_NO_EVENT) {
        if (CutsceneEventFind(event)->frame == frame && insert) {
            return CUTSCENE_NO_EVENT;
        }
        if (frame < CutsceneEventFind(next)->frame) {
            break;
        }
        event = next;
        next = CutsceneEventFind(next)->next;
    }
    if (!insert && CutsceneEventFind(event)->frame != frame) {
        return CUTSCENE_NO_EVENT;
    }
    return event;
}

/*
 * @routine 860B3C7C CutsceneTrackEventAt
 * WHAT IT DOES: Finds the event a track has at a frame.
 * HOW: Goes along the list until it is past the frame.
 * Entry: the track, the frame. Exit: the event's number, or CUTSCENE_NO_EVENT.
 */
u16 CutsceneTrackEventAt(u8 track, u16 frame) {
    u16 event;

    event = cutscene_script->tracks[track].first;
    while (event != CUTSCENE_NO_EVENT) {
        if (frame < CutsceneEventFind(event)->frame) {
            break;
        }
        if (CutsceneEventFind(event)->frame == frame) {
            return event;
        }
        event = CutsceneEventFind(event)->next;
    }
    return CUTSCENE_NO_EVENT;
}

/*
 * @routine 860B3D24 CutsceneTrackInsert
 * WHAT IT DOES: Puts a new event into a track. Only the editor's paste reaches it.
 * HOW: Finds its place in time, takes a free event and links it in.
 * Entry: the track, the frame. Exit: the event's number, or CUTSCENE_NO_EVENT when the frame is taken or there is no room.
 */
u16 CutsceneTrackInsert(u8 track, u16 frame) {
    u16 before;
    u16 after;
    u16 event;

    if (cutscene_script->used >= CUTSCENE_EVENTS) {
        return CUTSCENE_NO_EVENT;
    }
    before = CutsceneTrackSearch(track, frame, 1);
    if (before == CUTSCENE_NO_EVENT || CutsceneEventFind(before)->frame == frame) {
        return CUTSCENE_NO_EVENT;
    }
    event = CutsceneEventTake();
    after = cutscene_script->events[before].next;
    cutscene_script->events[before].next = event;
    if (after != CUTSCENE_NO_EVENT) {
        cutscene_script->events[after].prev = event;
    }
    cutscene_script->events[event].prev = before;
    cutscene_script->events[event].next = after;
    CutsceneEventReset(event);
    cutscene_script->used++;
    if (event != CUTSCENE_NO_EVENT) {
        CutsceneEventFind(event)->frame = frame;
        CutsceneEventFind(event)->group = 0;
        CutsceneEventFind(event)->command = 0;
    }
    return event;
}

/*
 * @routine 860B3E58 CutsceneEventsMove
 * WHAT IT DOES: Moves a run of events behind another event. Nothing is known to reach it.
 * HOW: Closes the gap and links the run in. The first event's link back is not set: a bug.
 * Entry: the first and the last event of the run, the event to put them behind. Exit: nothing.
 */
void CutsceneEventsMove(u16 first, u16 last, u16 to) {
    u16 next;
    u16 prev;

    CutsceneEventFind(to);
    CutsceneEventFind(first);
    CutsceneEventFind(last);
    next = cutscene_script->events[last].next;
    prev = cutscene_script->events[first].prev;
    if (next != CUTSCENE_NO_EVENT) {
        cutscene_script->events[next].prev = prev;
    }
    if (prev != CUTSCENE_NO_EVENT) {
        cutscene_script->events[prev].next = next;
    }
    next = cutscene_script->events[to].next;
    cutscene_script->events[to].next = first;
    cutscene_script->events[last].next = next;
    if (next != CUTSCENE_NO_EVENT) {
        cutscene_script->events[next].prev = last;
    }
}

/*
 * @routine 860B3F48 CutsceneEventFind
 * WHAT IT DOES: Finds an event by its number.
 * HOW: Looks it up in the script.
 * Entry: the number. Exit: the event.
 */
CutsceneEvent *CutsceneEventFind(u16 event) {
    return &cutscene_script->events[event];
}

/*
 * @routine 860B3F64 CutsceneEditorTracksColor
 * WHAT IT DOES: Colours the rows of tracks on the editor's screen. Nothing is known to reach it.
 * HOW: The chosen track's row gets another colour.
 * Entry: the window, the chosen track. Exit: nothing.
 */
void CutsceneEditorTracksColor(struct LetterWindow *window, s16 chosen) {
    s32 i;

    for (i = 0; i < cutscene_script->tracks_used; i++) {
        if (i == chosen) {
            LetterWindowSetRowPalette(window, i + 3, 7);
        } else {
            LetterWindowSetRowPalette(window, i + 3, 3);
        }
    }
}

/*
 * @routine 860B3FFC CutsceneEditorTracksPrint
 * WHAT IT DOES: Prints the editor's table: a row for each track, a column for each of five frames, with the commands' short names. Nothing is known to reach it.
 * HOW: Prints each row empty first and the names over it. The rows begin at line 3, the first frame at column 10; a frame takes 6 letters.
 *   It goes on for two frames more than the heading shows.
 * Entry: the window, the first frame shown. Exit: nothing.
 */
void CutsceneEditorTracksPrint(struct LetterWindow *window, u16 frame) {
    char text[64];
    s32 i;
    s32 left;
    s32 top;
    s32 x;
    s32 y;
    s32 column;
    const char *code;
    CutsceneTrack *track;
    CutsceneEvent *event;
    CutsceneEvent *next;

    left = 4;
    top = 3;
    sprintf(text, " TRK      %5d %5d %5d %5d %5d", frame, frame + 1, frame + 2, frame + 3, frame + 4);
    y = 2;
    LetterWindowPutColouredText(window, 0, y, text, 2);
    if (cutscene_script->tracks_used != 0) {
        i = 0;
        do {
            sprintf(text, " %2d%s----- ----- ----- ----- ----- ", i, ActorKindName(CutsceneTrackFind(i)->model));
            LetterWindowPutText(window, 0, top + i, text);
            track = &cutscene_script->tracks[i];
            event = CutsceneEventFind(track->first);
            column = event->frame;
            while (column <= frame + 6) {
                if (column - frame >= 0) {
                    x = (column - frame) * 6 + 6;
                    x += left;
                    y = top + i;
                    code = CutsceneCommandCode(event->group, event->command);
                    LetterWindowPutText(window, x, y, code);
                }
                if (event->next == CUTSCENE_NO_EVENT) {
                    break;
                }
                next = CutsceneEventFind(event->next);
                if (event->next == CUTSCENE_NO_EVENT) {
                    break;
                }
                event = next;
                column = event->frame;
            }
            i++;
        } while (i < cutscene_script->tracks_used);
    }
}

/*
 * @routine 860B41E0 CutsceneScriptLastFrame
 * WHAT IT DOES: Finds the frame of the last event of all tracks. Nothing is known to reach it.
 * HOW: Takes the greatest of the tracks' last frames.
 * Entry: nothing. Exit: the frame.
 */
u16 CutsceneScriptLastFrame(void) {
    u16 i;
    u16 frame;
    u16 last;

    last = 0;
    for (i = 0; i < CutsceneScriptTracks(); i++) {
        frame = CutsceneEventFind(CutsceneTrackSearch(i, LAST_FRAME, 1))->frame;
        if (last < frame) {
            last = frame;
        }
    }
    return last;
}

/*
 * @routine 860B4258 CutsceneTrackLastFrame
 * WHAT IT DOES: Finds the frame of a track's last event. Nothing is known to reach it.
 * HOW: Looks for the event before a frame that no event reaches.
 * Entry: the track. Exit: the frame.
 */
u16 CutsceneTrackLastFrame(u8 track) {
    return CutsceneEventFind(CutsceneTrackSearch(track, LAST_FRAME, 1))->frame;
}

/*
 * @routine 860B4288 CutsceneScriptStart
 * WHAT IT DOES: Tells where the script begins in memory. Nothing is known to reach it.
 * HOW: Reads the global.
 * Entry: nothing. Exit: the address.
 */
CutsceneScript *CutsceneScriptStart(void) {
    return cutscene_script;
}

/*
 * @routine 860B4294 CutsceneScriptEnd
 * WHAT IT DOES: Tells where the script's last byte is in memory. Nothing is known to reach it.
 * HOW: Adds the size less one.
 * Entry: nothing. Exit: the address.
 */
char *CutsceneScriptEnd(void) {
    return (char *)cutscene_script + cutscene_script_size - 1;
}

/*
 * @routine 860B42B0 CutsceneCutTrack
 * WHAT IT DOES: Tells which track an event was cut from. Nothing is known to reach it.
 * HOW: Gives back what it was given when nothing was cut.
 * Entry: a track. Exit: the track.
 */
u16 CutsceneCutTrack(u16 track) {
    if (cutscene_cut_undo && cutscene_cut_track != -1) {
        return cutscene_cut_track;
    }
    return track;
}

/*
 * @routine 860B42E8 CutsceneCutFrame
 * WHAT IT DOES: Tells which frame an event was cut from. Nothing is known to reach it.
 * HOW: Gives back what it was given when nothing was cut.
 * Entry: a frame. Exit: the frame.
 */
u16 CutsceneCutFrame(u16 frame) {
    if (cutscene_cut_undo && cutscene_cut_frame != -1) {
        return cutscene_cut_frame;
    }
    return frame;
}

/*
 * @routine 860B4320 CutsceneCutUndo
 * WHAT IT DOES: Puts the event that was cut back where it was. Nothing is known to reach it.
 * HOW: Pastes it at its old track and frame, once.
 * Entry: nothing. Exit: nothing.
 */
void CutsceneCutUndo(void) {
    if (cutscene_cut_undo && cutscene_cut_track != -1 && cutscene_cut_frame != -1) {
        CutsceneEventPaste(cutscene_cut_track, cutscene_cut_frame);
    }
    cutscene_cut_undo = 0;
}

/*
 * @routine 860B4378 CutsceneEventCut
 * WHAT IT DOES: Cuts an event out of a track. Nothing is known to reach it.
 * HOW: Copies it, links its neighbours and puts it at the end of the free list. The event at frame 0 stays.
 * Entry: the track, the frame. Exit: nothing.
 */
void CutsceneEventCut(u8 track, u16 frame) {
    u16 event;
    u16 next;
    u16 prev;

    event = CutsceneTrackSearch(track, frame, 0);
    if (event != CUTSCENE_NO_EVENT && CutsceneEventFind(event)->frame != 0) {
        cutscene_copy = *CutsceneEventFind(event);
        next = cutscene_script->events[event].next;
        prev = cutscene_script->events[event].prev;
        cutscene_script->events[cutscene_script->free_last].next = event;
        cutscene_script->free_last = event;
        if (prev != CUTSCENE_NO_EVENT) {
            cutscene_script->events[prev].next = next;
        }
        if (next != CUTSCENE_NO_EVENT) {
            cutscene_script->events[next].prev = prev;
        }
        cutscene_copy_full = 1;
        cutscene_cut_track = track;
        cutscene_cut_frame = frame;
        cutscene_cut_undo = 1;
        cutscene_script->used--;
    }
}

/*
 * @routine 860B44A8 CutsceneEventCopy
 * WHAT IT DOES: Copies an event so that it can be pasted. Nothing is known to reach it.
 * HOW: Copies the settings and the command, not the links or the frame.
 * Entry: the track, the frame. Exit: nothing.
 */
void CutsceneEventCopy(u8 track, u16 frame) {
    u16 number;
    CutsceneEvent *event;

    number = CutsceneTrackEventAt(track, frame);
    if (number != CUTSCENE_NO_EVENT) {
        event = CutsceneEventFind(number);
        cutscene_copy.data = event->data;
        cutscene_copy.group = event->group;
        cutscene_copy.command = event->command;
        cutscene_copy_full = 1;
        cutscene_cut_undo = 0;
    }
}

/*
 * @routine 860B4534 CutsceneEventPaste
 * WHAT IT DOES: Pastes the copied event into a track. Only the undoing of a cut reaches it.
 * HOW: Puts a new event in when the frame has none; when the script is full nothing is pasted. A command that needs a figure is not pasted to a track without one.
 * Entry: the track, the frame. Exit: nothing.
 */
void CutsceneEventPaste(u8 track, u16 frame) {
    s32 wrong;
    u16 number;
    CutsceneEvent *event;

    wrong = CutsceneTrackFind(track)->model == -1 ? KIND_FIGURE : KIND_NO_FIGURE;
    if (cutscene_copy_full && CutsceneGroupKind(cutscene_copy.group) != wrong) {
        number = CutsceneTrackEventAt(track, frame);
        if (number == CUTSCENE_NO_EVENT) {
            number = CutsceneTrackInsert(track, frame);
        }
        if (number != CUTSCENE_NO_EVENT) {
            event = CutsceneEventFind(number);
            event->data = cutscene_copy.data;
            event->group = cutscene_copy.group;
            event->command = cutscene_copy.command;
        }
        cutscene_cut_undo = 0;
    }
}

/*
 * @routine 860B462C CutsceneEventShift
 * WHAT IT DOES: Moves an event to an earlier or later frame. Nothing is known to reach it.
 * HOW: Adds to its frame and does not look at its neighbours.
 * Entry: the track, the event's frame, how many frames to move it. Exit: nothing.
 */
void CutsceneEventShift(u8 track, u16 frame, s32 frames) {
    u16 event;

    event = CutsceneTrackSearch(track, frame, 0);
    if (event != CUTSCENE_NO_EVENT) {
        CutsceneEventFind(event)->frame += frames;
    }
}
