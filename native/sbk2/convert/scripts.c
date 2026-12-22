/* scripts.c: the scripts of the cutscenes. A script is one record the game copies and plays
 * from; it keeps the console's layout, with its numbers turned to the host's order. What an
 * event is given depends on its command. */
#include "records.h"
#include "cutscene_data.h"

#define USED 0x78C0             /* bytes of a script that count; what lies behind is left over from the tool that made it */
#define TRACKS_AT 0x20
#define TRACK 0x0A              /* bytes of each on the cartridge */
#define EVENTS_AT 0xC0
#define EVENT 0x40
#define DATA 0x38

/* What each command is given, field by field as cutscene_data.h has it: b a byte, h a
 * halfword, w a word, . a byte that is not used. By group and command. */
typedef struct CommandFields {
    u8 group;
    u8 command;
    const char *fields;
} CommandFields;

#define PLACE_FIELDS "wwwhhbbhb.hh"
#define MOVE_FIELDS "wwwhhhbbhbb"
#define ANIME_FIELDS "hbbh"
#define SWITCH_FIELDS "bbh"
#define SIX_FIELDS "hhhhhh"

static const CommandFields commands[] = {
    {0, 0, ""},                 /* INIT TRACK */
    {1, 0, "b"},                /* the system's */
    {1, 1, "bbb"},
    {1, 2, "bbb"},
    {1, 3, "hbbbbbbbb"},
    {1, 4, "b"},
    {1, 5, "bbb"},
    {1, 6, "h"},
    {1, 7, "wh"},
    {1, 8, "bbbbbbb"},
    {2, 0, PLACE_FIELDS},       /* the actors' */
    {2, 1, MOVE_FIELDS},
    {2, 2, ANIME_FIELDS},
    {2, 3, SWITCH_FIELDS},
    {2, 4, SWITCH_FIELDS},
    {2, 5, SIX_FIELDS},
    {2, 6, MOVE_FIELDS},
    {2, 7, "wh"},
    {2, 8, MOVE_FIELDS},
    {2, 9, SIX_FIELDS},
    {2, 10, SIX_FIELDS},
    {2, 11, "wwwhh"},
    {2, 12, MOVE_FIELDS},
    {2, 13, "wwwh"},
    {2, 14, MOVE_FIELDS},
    {2, 15, "b"},
    {2, 16, ANIME_FIELDS},
    {2, 17, MOVE_FIELDS},
    {2, 18, SWITCH_FIELDS},
    {2, 19, "wwwhhhbbh..ww"},
    {2, 20, "bbbbh"},
    {2, 21, PLACE_FIELDS},
    {2, 22, SIX_FIELDS},
    {2, 23, "h"},
    {3, 0, "hhwww"},            /* the camera's */
    {3, 1, "hhwwh..w"},
    {3, 2, "hh"},
    {3, 3, "hh"},
    {4, 0, SIX_FIELDS},         /* the sounds' */
    {4, 1, SIX_FIELDS},
    {4, 2, "hh"},
    {5, 0, "wwwhhhbbhh"},       /* the effects' */
    {5, 1, "h"},
    {5, 2, "h"},
    {5, 3, "h..wwwh"},
    {5, 4, "hh"},
    {6, 0, "hhh"},              /* the music's */
    {6, 1, "h"},
    {6, 2, "hh"},
    {8, 0, "hhhhbb"},           /* the screen's */
    {8, 1, "hhh"},
};

static const char *CommandFieldsFind(s32 file, s32 event, u8 group, u8 command) {
    u32 i;

    for (i = 0; i < COUNT(commands); i++) {
        if (commands[i].group == group && commands[i].command == command) {
            return commands[i].fields;
        }
    }
    conv_stop("script %d: event %d has command %d of group %d", file, event, command, group);
}

static void EventDataConvert(s32 file, s32 event, u8 *to, const u8 *from, const char *fields) {
    const char *field;
    u32 word;
    u16 half;
    s32 at;

    at = 0;
    for (field = fields; *field != '\0'; field++) {
        switch (*field) {
        case 'w':
            word = sbk_rd32(from + at);
            memcpy(to + at, &word, 4);
            at += 4;
            break;
        case 'h':
            half = sbk_rd16(from + at);
            memcpy(to + at, &half, 2);
            at += 2;
            break;
        case 'b':
            to[at] = from[at];
            at++;
            break;
        default:
            if (from[at] != 0) {
                conv_stop("script %d: event %d has %02X at %d, where nothing is known to be", file, event, from[at], at);
            }
            at++;
            break;
        }
    }
    for (; at < DATA; at++) {
        if (from[at] != 0) {
            conv_stop("script %d: event %d has %02X at %d, behind its command's last field", file, event, from[at], at);
        }
    }
}

void ScriptConvert(s32 file) {
    static u8 seen[CUTSCENE_EVENTS];
    const u8 *data;
    const u8 *from;
    CutsceneScript *out;
    CutsceneTrack *track;
    CutsceneEvent *event;
    u32 size;
    u16 number;
    u16 before;
    s32 i;

    _Static_assert(sizeof(((CutsceneEvent *)0)->data) == DATA, "an event's data has the console's size");
    data = RecordBytes(file, USED, &size);
    if (memcmp(data + 4, "EDAT0001", 8) != 0 || data[0x12] != DATA || data[0x13] != CUTSCENE_TRACKS ||
        sbk_rd16(data + 0x16) != CUTSCENE_EVENTS) {
        conv_stop("file %d is not a script", file);
    }
    sbk_pack_begin(file);
    out = sbk_pack_alloc(sizeof(*out));
    out->unk0 = sbk_rd32(data);
    memcpy(out->mark, data + 4, sizeof(out->mark));
    out->free_first = sbk_rd16(data + 0x0C);
    out->free_last = sbk_rd16(data + 0x0E);
    out->used = sbk_rd16(data + 0x10);
    out->data_size = data[0x12];
    out->tracks_used = data[0x13];
    out->unk14 = sbk_rd16(data + 0x14);
    out->events_size = sbk_rd16(data + 0x16);
    out->set = sbk_rd16(data + 0x18);
    out->length = sbk_rd16(data + 0x1A);
    out->title = data[0x1C];

    /* the links of all events, those that are free too */
    for (i = 0; i < CUTSCENE_EVENTS; i++) {
        from = data + EVENTS_AT + i * EVENT;
        event = &out->events[i];
        event->next = sbk_rd16(from + DATA);
        event->prev = sbk_rd16(from + DATA + 2);
        event->frame = sbk_rd16(from + DATA + 4);
        event->group = from[DATA + 6];
        event->command = from[DATA + 7];
        if ((event->next >= CUTSCENE_EVENTS && event->next != CUTSCENE_NO_EVENT) ||
            (event->prev >= CUTSCENE_EVENTS && event->prev != CUTSCENE_NO_EVENT)) {
            conv_stop("script %d: event %d stands between %d and %d", file, i, event->prev, event->next);
        }
    }

    /* the events of the tracks; what a free one still holds is of no use */
    memset(seen, 0, sizeof(seen));
    for (i = 0; i < CUTSCENE_TRACKS; i++) {
        from = data + TRACKS_AT + i * TRACK;
        track = &out->tracks[i];
        track->first = sbk_rd16(from);
        track->pad02 = sbk_rd16(from + 2);
        track->model = sbk_rd16(from + 4);
        track->unk6 = from[6];
        track->unk7 = from[7];
        track->unk8 = from[8];
        track->unk9 = from[9];
        before = CUTSCENE_NO_EVENT;
        for (number = track->first; number != CUTSCENE_NO_EVENT; number = event->next) {
            if (number >= CUTSCENE_EVENTS || seen[number] || out->events[number].prev != before) {
                conv_stop("script %d: track %d breaks off at event %d", file, i, number);
            }
            seen[number] = 1;
            event = &out->events[number];
            EventDataConvert(file, number, (u8 *)&event->data, data + EVENTS_AT + number * EVENT,
                             CommandFieldsFind(file, number, event->group, event->command));
            before = number;
        }
    }
    sbk_pack_end(out);
}
