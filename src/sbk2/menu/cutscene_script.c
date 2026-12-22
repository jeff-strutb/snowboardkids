/* A cutscene's script: 16 tracks, each a list of events in order of time.
 * All events lie in one array and are linked by their numbers; the ones not
 * used are in a list of their own. Much of this file was for the editor: to
 * put in, cut, copy and paste events, and to load and save the script. */
#include "sbk2.h"

/* A view: a part of the screen with its own list of things to draw. */
typedef struct View {
    /* 0x00 */ u8 pad00[0x16];
    /* 0x16 */ s16 number;
    /* 0x18 */ u8 pad18[0xC2];
    /* 0xDA */ u16 light;
} View;

/* A figure of a cutscene, animated and drawn from its parts. */
typedef struct Figure {
    /* 0x00 */ struct Part *parts;
    /* 0x04 */ u8 pad04[0xC];
    /* 0x10 */ View *view;
    /* 0x14 */ s16 last_motion;
    /* 0x16 */ s16 pad16;
    /* 0x18 */ Xform m;
} Figure;

/* How an actor is being moved. */
typedef struct Mover {
    /* 0x00 */ s8 kind;
    /* 0x01 */ u8 pad01[3];
    /* 0x04 */ Xform m;
    /* 0x24 */ Vec3i at;
    /* 0x30 */ u8 pad30[0x5E];
    /* 0x8E */ s16 blend;
    /* 0x90 */ u8 pad90[0x18];
} Mover; /* 0xA8 */

/* An actor: what one track of the script plays on. The first part is the
 * memory of the command that is going on over several frames. */
typedef struct Actor {
    /* 0x00 */ s32 work[0x10];
    /* 0x40 */ s16 model;
    /* 0x42 */ u8 group;
    /* 0x43 */ u8 command;
    /* 0x44 */ u8 busy;
    /* 0x45 */ u8 pad45;
    /* 0x46 */ u8 pad46[2];
    /* 0x48 */ Figure *figure;
    /* 0x4C */ Mover mover;
} Actor; /* 0xF4 */

/* A text for SmallLettersDraw to draw. */
typedef struct Label {
    /* 0x00 */ s16 x;
    /* 0x02 */ s16 y;
    /* 0x04 */ s16 color;
    /* 0x06 */ s16 pad06;
    /* 0x08 */ char *text;
} Label; /* 0x0C */

/* A running cutscene. */
typedef struct CutscenePlayer {
    /* 0x0000 */ View *view;
    /* 0x0004 */ void *unk4;
    /* 0x0008 */ void *unk8;
    /* 0x000C */ struct Camera *camera;
    /* 0x0010 */ u8 set[0x88];
    /* 0x0098 */ u16 frame;
    /* 0x009A */ u16 play_to;  /* the frame to come to in this update */
    /* 0x009C */ u16 length;
    /* 0x009E */ u8 pad9E[2];
    /* 0x00A0 */ char text[8];
    /* 0x00A8 */ Actor actors[16];
    /* 0x0FE8 */ Label label;
    /* 0x0FF4 */ s8 show_frame;
    /* 0x0FF5 */ s8 display;
    /* 0x0FF6 */ s8 padFF6;
    /* 0x0FF7 */ s8 waiting;
    /* 0x0FF8 */ u8 wipe[0x220];
    /* 0x1218 */ View *view2;
    /* 0x121C */ View *view3;
    /* 0x1220 */ s32 curtain;  /* how far it is open, 1.0 is all */
} CutscenePlayer;

#define NO_EVENT 0xFFFF
#define EVENT_DATA 0x38

/* An event: a command on a track at a frame, with its settings. */
typedef struct Event {
    /* 0x00 */ u8 data[EVENT_DATA];
    /* 0x38 */ u16 next;
    /* 0x3A */ u16 prev;
    /* 0x3C */ u16 frame;
    /* 0x3E */ u8 group;
    /* 0x3F */ u8 command;
} Event; /* 0x40 */

/* A track: what one actor does, a list of events in order of time. */
typedef struct Track {
    /* 0x00 */ u16 first;
    /* 0x02 */ u16 pad02;
    /* 0x04 */ s16 model;
    /* 0x06 */ s8 unk6;
    /* 0x07 */ s8 unk7;
    /* 0x08 */ s8 unk8;
    /* 0x09 */ s8 unk9;
} Track; /* 0x0A */

#define TRACKS 16
#define EVENTS 480
#define SCRIPT_SIZE 0x78E0
#define FILE_SIZE 0x78C0      /* a file has two events less */
#define LAST_FRAME 0x8000
#define PLACES 16
#define NOT_YET -1            /* what the file routines say while they work */
#define KIND_FIGURE 1
#define KIND_NO_FIGURE -1

/* The mark a script begins with, "EDAT0001". */
typedef union ScriptMark {
    u8 text[8];
    s32 word[2];
} ScriptMark;

typedef struct Script {
    /* 0x0000 */ s32 unk0;
    /* 0x0004 */ ScriptMark mark;
    /* 0x000C */ u16 free_first;
    /* 0x000E */ u16 free_last;
    /* 0x0010 */ u16 used;
    /* 0x0012 */ u8 data_size;
    /* 0x0013 */ u8 tracks_used;
    /* 0x0014 */ u16 fixed_number;
    /* 0x0016 */ u16 events_size;
    /* 0x0018 */ s16 set;
    /* 0x001A */ s16 length;
    /* 0x001C */ u8 title;
    /* 0x001D */ u8 pad1D[3];
    /* 0x0020 */ Track tracks[TRACKS];
    /* 0x00C0 */ Event events[EVENTS];
} Script;

/* A script in the ROM. */
typedef struct ScriptFile {
    /* 0x0 */ s32 start;
    /* 0x4 */ s32 end;
    /* 0x8 */ s32 size;
} ScriptFile;

typedef struct ScriptList {
    /* 0x0 */ ScriptFile *files;
    /* 0x4 */ s16 count;
} ScriptList;

/* The scripts that belong to one place, in three lists. */
typedef struct PlaceScripts {
    ScriptList lists[3];
} PlaceScripts;

/* What the file routines are asked to read or write. */
typedef struct FileRequest {
    /* 0x00 */ s32 size;
    /* 0x04 */ u8 pad04[0x1C];
    /* 0x20 */ void *data;
} FileRequest;

extern PlaceScripts cutscene_places[PLACES];
extern FileRequest cutscene_file_request;
extern u8 cutscene_copy_full;
extern s16 cutscene_cut_frame;
extern s8 cutscene_cut_undo;
extern s32 cutscene_script_size;
extern Script *cutscene_script;
extern s16 cutscene_cut_track;
extern Event cutscene_copy;

s32 sprintf(char *to, const char *format, ...);
char *ActorKindName();
void EmptyResultFirst();
void EmptyResultSecond();
void PakLoadAsk();
s32 PakLoadAnswer(void);
void PakSaveAsk();
s32 PakSaveAnswer(void);
void CutsceneEventSetCommand(Event *event, CutscenePlayer *player, u8 group, u8 command, s8 slot);
s32 CutsceneGroupKind(u8 group);
char *CutsceneCommandCode(u8 group, u8 command);
Event *CutsceneEventFind(u16 event);
void CutsceneEventPaste(u8 track, u16 frame);
void LetterWindowSetRowPalette(void *window, s16 y, s32 color);
void LetterWindowPutText(void *window, s16 x, s16 y, char *text);
void LetterWindowPutColouredText();

/*
 * @routine 860B3360 CutsceneScriptCount
 * WHAT IT DOES: Tells how many scripts one of a place's three lists has.
 * HOW: Looks it up in the table of places.
 * Entry: the place, the list. Exit: how many, 0 when there is no such list.
 */
s16 CutsceneScriptCount(s16 place, s16 list) {
    s16 count;

    if (list < 0 || list > 2) {
        return 0;
    }
    if (place >= PLACES) {
        return 0;
    }
    if (list == 0) {
        count = cutscene_places[place].lists[0].count;
    } else if (list == 1) {
        count = cutscene_places[place].lists[1].count;
    }
    if (list == 2) {
        count = cutscene_places[place].lists[2].count;
    }
    return count;
}

/*
 * @routine 860B3420 CutsceneScriptMark
 * WHAT IT DOES: Finds the mark the script begins with. Nothing is known to reach it.
 * HOW: It is the second thing in the script.
 * Entry: nothing. Exit: the mark.
 */
u8 *CutsceneScriptMark(void) {
    return cutscene_script->mark.text;
}

/*
 * @routine 860B3430 CutsceneScriptMarkVersion
 * WHAT IT DOES: Finds the second half of the script's mark, "0001". Nothing is known to reach it.
 * HOW: It is four bytes on.
 * Entry: nothing. Exit: the version's text.
 */
u8 *CutsceneScriptMarkVersion(void) {
    return &cutscene_script->mark.text[4];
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
    return cutscene_script->fixed_number;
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
Track *CutsceneTrackFind(s32 track) {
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
 * HOW: Gives its address, its size and 0.
 * Entry: nothing. Exit: 1.
 */
s32 CutsceneScriptEmptyFirst(void) {
    EmptyResultFirst(cutscene_script, cutscene_script_size, 0);
    return 1;
}

/*
 * @routine 860B3540 CutsceneScriptEmptySecond
 * WHAT IT DOES: Hands the script to EmptyResultSecond. Nothing is known to reach it.
 * HOW: Gives its address, its size and 0.
 * Entry: nothing. Exit: 1.
 */
s32 CutsceneScriptEmptySecond(void) {
    EmptyResultSecond(cutscene_script, cutscene_script_size, 0);
    return 1;
}

/*
 * @routine 860B3570 CutsceneScriptLoad
 * WHAT IT DOES: Loads one of a place's scripts from the ROM.
 * HOW: Keeps the list's number within 0 to 2, finds the file and unpacks it.
 * Entry: the place, the list, which one. Exit: the file in memory, or NULL when there is none.
 */
void *CutsceneScriptLoad(s16 place, s16 list, s16 number) {
    ScriptFile *file;
    PlaceScripts *scripts;
    s16 which;

    file = NULL;
    if (list > 2) {
        which = 2;
    } else {
        which = list < 0 ? 0 : list;
    }
    if (place < PLACES) {
        scripts = &cutscene_places[place];
        if (which == 0) {
            if (number < scripts->lists[0].count) {
                file = &cutscene_places[place].lists[0].files[number];
            }
        } else if (which == 1) {
            if (number < scripts->lists[1].count) {
                file = &cutscene_places[place].lists[1].files[number];
            }
        }
        if (which == 2) {
            if (number < scripts->lists[2].count) {
                file = &cutscene_places[place].lists[2].files[number];
            }
        }
        if (file != NULL) {
            return LoadPacked(file->start, file->end, file->size);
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
s32 CutsceneScriptTake(Script *file) {
    s32 taken = 1;

    if (cutscene_script->mark.word[0] == file->mark.word[0] && cutscene_script->mark.word[1] == file->mark.word[1]) {
        memcpy(cutscene_script, file, FILE_SIZE);
    } else {
        taken = 0;
    }
    BlockFree(file);
    return taken;
}

/*
 * @routine 860B3734 CutsceneScriptSave
 * WHAT IT DOES: Saves the script. Nothing is known to reach it.
 * HOW: Starts PakSaveAsk on it and waits until PakSaveAnswer has an answer.
 * Entry: nothing. Exit: the answer.
 */
s32 CutsceneScriptSave(void) {
    s32 answer;

    cutscene_file_request.size = cutscene_script_size;
    cutscene_file_request.data = cutscene_script;
    PakSaveAsk(0, &cutscene_file_request);
    do {
        answer = PakSaveAnswer();
    } while (answer == NOT_YET);
    return answer;
}

/*
 * @routine 860B3790 CutsceneScriptRestore
 * WHAT IT DOES: Loads a saved script. Nothing is known to reach it.
 * HOW: Reads it to memory of its own, waits for the answer, and takes it over when all went well and its mark is right.
 * Entry: nothing. Exit: the answer, 0 when all went well.
 */
s32 CutsceneScriptRestore(void) {
    Script *file;
    s32 answer;

    file = TaskGetBlock(cutscene_script_size);
    cutscene_file_request.size = cutscene_script_size;
    cutscene_file_request.data = file;
    PakLoadAsk(0, &cutscene_file_request);
    do {
        answer = PakLoadAnswer();
    } while (answer == NOT_YET);
    if (answer == 0) {
        if (cutscene_script->mark.word[0] == file->mark.word[0] && cutscene_script->mark.word[1] == file->mark.word[1]) {
            memcpy(cutscene_script, file, FILE_SIZE);
        }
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
 * HOW: Sets all bytes of them to 0, from the last to the first.
 * Entry: the event. Exit: nothing.
 */
void CutsceneEventClear(Event *event) {
    s32 i;

    for (i = EVENT_DATA - 1; i >= 0; i--) {
        event->data[i] = 0;
    }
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

    cutscene_script_size = SCRIPT_SIZE;
    cutscene_script = TaskGetBlock(SCRIPT_SIZE);
    for (i = 0; i < EVENTS; i++) {
        cutscene_script->events[i].next = i + 1;
        cutscene_script->events[i].prev = i - 1;
        CutsceneEventReset(i);
    }
    cutscene_script->events[0].prev = NO_EVENT;
    cutscene_script->events[EVENTS - 1].next = NO_EVENT;
    cutscene_script->unk0 = 0;
    cutscene_script->mark.text[0] = 'E';
    cutscene_script->mark.text[1] = 'D';
    cutscene_script->mark.text[2] = 'A';
    cutscene_script->mark.text[3] = 'T';
    cutscene_script->mark.text[4] = '0';
    cutscene_script->mark.text[5] = '0';
    cutscene_script->mark.text[6] = '0';
    cutscene_script->mark.text[7] = '1';
    cutscene_script->free_last = EVENTS - 1;
    cutscene_script->free_first = 0;
    cutscene_script->used = 0;
    cutscene_script->data_size = EVENT_DATA;
    cutscene_script->tracks_used = TRACKS;
    cutscene_script->fixed_number = 0x8000;
    cutscene_script->events_size = EVENTS;
    cutscene_script->set = 0;
    cutscene_script->length = 100;
    cutscene_script->title = 0;
    for (i = 0; i < TRACKS;) {
        cutscene_script->used++;
        event = CutsceneEventTake();
        cutscene_script->tracks[i].first = event;
        cutscene_script->tracks[i].model = -1;
        cutscene_script->tracks[i].unk6 = 0;
        cutscene_script->tracks[i].unk7 = -1;
        cutscene_script->tracks[i].unk8 = 0;
        cutscene_script->tracks[i].unk9 = -1;
        cutscene_script->events[event].next = NO_EVENT;
        cutscene_script->events[event].prev = NO_EVENT;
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
 * Entry: the track, the frame, 1 to find the place for a new event or 0 to find an event of just that frame. Exit: the event's number; NO_EVENT when the frame is taken already, or when no event has it.
 */
u16 CutsceneTrackSearch(u8 track, u16 frame, u8 insert) {
    u16 event;
    u16 next;

    event = cutscene_script->tracks[track].first;
    next = CutsceneEventFind(event)->next;
    while (next != NO_EVENT) {
        if (CutsceneEventFind(event)->frame == frame && insert) {
            return NO_EVENT;
        }
        if (frame < CutsceneEventFind(next)->frame) {
            break;
        }
        event = next;
        next = CutsceneEventFind(next)->next;
    }
    if (!insert && CutsceneEventFind(event)->frame != frame) {
        return NO_EVENT;
    }
    return event;
}

/*
 * @routine 860B3C7C CutsceneTrackEventAt
 * WHAT IT DOES: Finds the event a track has at a frame.
 * HOW: Goes along the list until it is past the frame.
 * Entry: the track, the frame. Exit: the event's number, or NO_EVENT.
 */
u16 CutsceneTrackEventAt(u8 track, u16 frame) {
    u16 event;

    event = cutscene_script->tracks[track].first;
    while (event != NO_EVENT) {
        if (frame < CutsceneEventFind(event)->frame) {
            break;
        }
        if (CutsceneEventFind(event)->frame == frame) {
            return event;
        }
        event = CutsceneEventFind(event)->next;
    }
    return NO_EVENT;
}

/*
 * @routine 860B3D24 CutsceneTrackInsert
 * WHAT IT DOES: Puts a new event into a track. Only the editor's paste reaches it.
 * HOW: Finds its place in time, takes a free event and links it in.
 * Entry: the track, the frame. Exit: the event's number, or NO_EVENT when the frame is taken or there is no room.
 */
u16 CutsceneTrackInsert(u8 track, u16 frame) {
    u16 before;
    u16 after;
    u16 event;

    if (cutscene_script->used >= EVENTS) {
        return NO_EVENT;
    }
    before = CutsceneTrackSearch(track, frame, 1);
    if (before == NO_EVENT || CutsceneEventFind(before)->frame == frame) {
        return NO_EVENT;
    }
    event = CutsceneEventTake();
    after = cutscene_script->events[before].next;
    cutscene_script->events[before].next = event;
    if (after != NO_EVENT) {
        cutscene_script->events[after].prev = event;
    }
    cutscene_script->events[event].prev = before;
    cutscene_script->events[event].next = after;
    CutsceneEventReset(event);
    cutscene_script->used++;
    if (event != NO_EVENT) {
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
    if (next != NO_EVENT) {
        cutscene_script->events[next].prev = prev;
    }
    if (prev != NO_EVENT) {
        cutscene_script->events[prev].next = next;
    }
    next = cutscene_script->events[to].next;
    cutscene_script->events[to].next = first;
    cutscene_script->events[last].next = next;
    if (next != NO_EVENT) {
        cutscene_script->events[next].prev = last;
    }
}

/*
 * @routine 860B3F48 CutsceneEventFind
 * WHAT IT DOES: Finds an event by its number.
 * HOW: Looks it up in the script.
 * Entry: the number. Exit: the event.
 */
Event *CutsceneEventFind(u16 event) {
    return &cutscene_script->events[event];
}

/*
 * @routine 860B3F64 CutsceneEditorTracksColor
 * WHAT IT DOES: Colours the rows of tracks on the editor's screen. Nothing is known to reach it.
 * HOW: The chosen track's row gets another colour.
 * Entry: the window, the chosen track. Exit: nothing.
 */
void CutsceneEditorTracksColor(void *window, s16 chosen) {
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
void CutsceneEditorTracksPrint(void *window, u16 frame) {
    char text[64];
    s32 i;
    s32 left;
    s32 top;
    s32 x;
    s32 y;
    s32 column;
    char *code;
    Track *track;
    Event *event;
    Event *next;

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
                if (event->next == NO_EVENT) {
                    break;
                }
                next = CutsceneEventFind(event->next);
                if (event->next == NO_EVENT) {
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
Script *CutsceneScriptStart(void) {
    return cutscene_script;
}

/*
 * @routine 860B4294 CutsceneScriptEnd
 * WHAT IT DOES: Tells where the script's last byte is in memory. Nothing is known to reach it.
 * HOW: Adds the size less one.
 * Entry: nothing. Exit: the address.
 */
u8 *CutsceneScriptEnd(void) {
    return (u8 *)cutscene_script + cutscene_script_size - 1;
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
    if (event != NO_EVENT && CutsceneEventFind(event)->frame != 0) {
        memcpy(&cutscene_copy, CutsceneEventFind(event), sizeof(Event));
        next = cutscene_script->events[event].next;
        prev = cutscene_script->events[event].prev;
        cutscene_script->events[cutscene_script->free_last].next = event;
        cutscene_script->free_last = event;
        if (prev != NO_EVENT) {
            cutscene_script->events[prev].next = next;
        }
        if (next != NO_EVENT) {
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
    s32 i;
    u16 number;
    Event *event;
    Event *copy;

    number = CutsceneTrackEventAt(track, frame);
    if (number != NO_EVENT) {
        event = CutsceneEventFind(number);
        copy = &cutscene_copy;
        for (i = 0; i < EVENT_DATA; i++) {
            copy->data[i] = event->data[i];
        }
        copy->group = event->group;
        copy->command = event->command;
        cutscene_copy_full = 1;
        cutscene_cut_undo = 0;
    }
}

/*
 * @routine 860B4534 CutsceneEventPaste
 * WHAT IT DOES: Pastes the copied event into a track. Only the undoing of a cut reaches it.
 * HOW: Puts a new event in when the frame has none. A command that needs a figure is not pasted to a track without one.
 * Entry: the track, the frame. Exit: nothing.
 */
void CutsceneEventPaste(u8 track, u16 frame) {
    s32 i;
    s32 wrong;
    u16 number;
    Event *event;
    Event *copy = &cutscene_copy;

    wrong = CutsceneTrackFind(track)->model == -1 ? KIND_FIGURE : KIND_NO_FIGURE;
    if (cutscene_copy_full && CutsceneGroupKind(cutscene_copy.group) != wrong) {
        number = CutsceneTrackEventAt(track, frame);
        if (number == NO_EVENT) {
            number = CutsceneTrackInsert(track, frame);
        }
        event = CutsceneEventFind(number);
        for (i = 0; i < EVENT_DATA; i++) {
            event->data[i] = copy->data[i];
        }
        event->group = copy->group;
        event->command = copy->command;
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
    if (event != NO_EVENT) {
        CutsceneEventFind(event)->frame += frames;
    }
}
