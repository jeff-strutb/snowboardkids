/* The files of messages: loading one, finding a message in it, and measuring a
 * message. A message is a row of 16 bit codes; the high ones are commands. */
#include "sbk2.h"

enum {
    CODE_SPACE = 0xFFFB,
    CODE_WITH_VALUE = 0xFFFC,   /* the next code is its value */
    CODE_NEW_LINE = 0xFFFD,
    CODE_SPACE_2 = 0xFFFE,
    CODE_END = 0xFFFF
};

#define LETTER_WIDTH 12
#define SPACE_WIDTH 4

typedef struct MessageFile {
    u8 *start;                  /* in the ROM */
    u8 *end;
    s32 size;                   /* unpacked */
} MessageFile;

/* a file as loaded: all places in it are from its start */
typedef struct Messages {
    s32 groups;
    s32 count;                  /* where the number of groups stands */
} Messages;

typedef struct MessageGroup {
    s32 messages;
    s32 count;
} MessageGroup;

extern MessageFile *message_files;
extern s32 message_file_count;

/*
 * @routine 8000B6A0 MessageFileTable
 * WHAT IT DOES: Gives the table of the message files.
 * HOW: Reads it.
 * Entry: nothing. Exit: the table.
 */
MessageFile *MessageFileTable(void) {
    return message_files;
}

/*
 * @routine 8000B6AC MessageFileCount
 * WHAT IT DOES: Tells how many message files there are.
 * HOW: Reads it.
 * Entry: nothing. Exit: how many.
 */
s32 MessageFileCount(void) {
    return message_file_count;
}

/*
 * @routine 8000B6B8 MessageFileLoad
 * WHAT IT DOES: Loads a file of messages.
 * HOW: The table gives its place in the ROM.
 * Entry: its number. Exit: the file, or NULL when there is no such file.
 */
void *MessageFileLoad(s16 number) {
    MessageFile *file;

    if (number < MessageFileCount()) {
        file = &MessageFileTable()[number];
        return LoadPacked(file->start, file->end, file->size);
    }
    return NULL;
}

/*
 * @routine 8000B714 MessageFind
 * WHAT IT DOES: Finds a message.
 * HOW: The group's entry leads to its messages, that to the message.
 * Entry: the file, the group, the message's number in it. Exit: the message, or NULL when there is none.
 */
u16 *MessageFind(Messages *file, s32 group, s32 number) {
    MessageGroup *entry;

    if (group < *(s32 *)(file->count + (s32)file)) {
        entry = (MessageGroup *)(file->groups + group * sizeof(MessageGroup) + (s32)file);
        if (number < entry->count) {
            return (u16 *)(((s32 *)(entry->messages + (s32)file))[number] + (s32)file);
        }
    }
    return NULL;
}

/*
 * @routine 8000B770 MessageLongestLine
 * WHAT IT DOES: Counts the letters of a message's longest line. Nothing is known to reach it.
 * HOW: Spaces count as letters; a command's value is left out.
 * Entry: the message. Exit: how many.
 */
s16 MessageLongestLine(u16 *message) {
    s16 i;
    s16 length;
    s16 longest;

    i = 0;
    length = 0;
    longest = 0;
    while (message[i] != CODE_END) {
        if (message[i] != CODE_WITH_VALUE) {
            if (message[i] == CODE_NEW_LINE) {
                length = 0;
            } else {
                length++;
            }
        } else {
            i++;
        }
        if (length > longest) {
            longest = length;
        }
        i++;
    }
    return longest;
}

/*
 * @routine 8000B7FC MessageWidth
 * WHAT IT DOES: Measures a message's widest line in dots.
 * HOW: A letter's top four bits are its width, 0 for the usual one.
 * Entry: the message. Exit: the width.
 */
s16 MessageWidth(u16 *message) {
    s16 i;
    s16 width;
    s16 widest;

    i = 0;
    width = 0;
    widest = 0;
    while (message[i] != CODE_END) {
        switch (message[i]) {
        case CODE_WITH_VALUE:
            i++;
            break;
        case CODE_NEW_LINE:
            width = 0;
            break;
        case CODE_SPACE:
        case CODE_SPACE_2:
            width += SPACE_WIDTH;
            break;
        default:
            if (message[i] >> 12 == 0) {
                width += LETTER_WIDTH;
            } else {
                width += message[i] >> 12;
            }
            break;
        }
        if (width > widest) {
            widest = width;
        }
        i++;
    }
    return widest;
}

/*
 * @routine 8000B8D8 MessageLineEnds
 * WHAT IT DOES: Counts the line ends of a message. Nothing is known to reach it.
 * HOW: Goes through it to its end.
 * Entry: the message. Exit: how many.
 */
s16 MessageLineEnds(u16 *message) {
    s16 i;
    s16 lines;

    i = 0;
    lines = 0;
    while (message[i] != CODE_END) {
        if (message[i] == CODE_NEW_LINE) {
            lines++;
        }
        i++;
    }
    return lines;
}

/*
 * @routine 8000B934 MessageGroupCount
 * WHAT IT DOES: Tells how many messages a group has.
 * HOW: Reads the group's entry.
 * Entry: the file, the group, a message's number, which is not looked at. Exit: how many, 0 when there is no such group.
 */
s16 MessageGroupCount(Messages *file, s32 group, s32 number) {
    MessageGroup *entry;

    if (group >= *(s32 *)(file->count + (s32)file)) {
        return 0;
    }
    entry = (MessageGroup *)(file->groups + group * sizeof(MessageGroup) + (s32)file);
    return entry->count;
}
