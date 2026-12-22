/* The files of messages: loading one, finding a message in it, and measuring a
 * message. A message is a row of 16 bit codes; the high ones are commands. */
#include "sbk2.h"

#define LETTER_WIDTH 12
#define SPACE_WIDTH 4
#define FILE_COUNT 5

/* the speech balloons, the credits' song, the notes, the credits, the album */
static const FileId message_files[FILE_COUNT] = {
    FILE_MESSAGES_0, FILE_MESSAGES_1, FILE_MESSAGES_2, FILE_MESSAGES_3, FILE_MESSAGES_4
};

/*
 * @routine 8000B6A0 MessageFileTable
 * WHAT IT DOES: Gives the table of the message files.
 * HOW: Reads it.
 * Entry: nothing. Exit: the table.
 */
const FileId *MessageFileTable(void) {
    return message_files;
}

/*
 * @routine 8000B6AC MessageFileCount
 * WHAT IT DOES: Tells how many message files there are.
 * HOW: Reads it.
 * Entry: nothing. Exit: how many.
 */
s32 MessageFileCount(void) {
    return FILE_COUNT;
}

/*
 * @routine 8000B6B8 MessageFileLoad
 * WHAT IT DOES: Loads a file of messages.
 * HOW: The table names it.
 * Entry: its number. Exit: the file, or NULL when there is no such file.
 */
const MessageFile *MessageFileLoad(s16 number) {
    if (number < MessageFileCount()) {
        return LoadPacked(MessageFileTable()[number]);
    }
    return NULL;
}

/*
 * @routine 8000B714 MessageFind
 * WHAT IT DOES: Finds a message.
 * HOW: The group's entry leads to its messages. A button it names is told as the player has it.
 *   The credits ask for line -1 before the first: the cartridge gave them what lay before the table, which nothing draws.
 * Entry: the file, the group, the message's number in it. Exit: the message, or NULL when there is none.
 */
const u16 *MessageFind(const MessageFile *file, s32 group, s32 number) {
    if (group >= 0 && number >= 0 && group < file->count && number < file->groups[group].count) {
        return TextWithButtons(file->groups[group].texts[number]);
    }
    return NULL;
}

/*
 * @routine 8000B770 MessageLongestLine
 * WHAT IT DOES: Counts the letters of a message's longest line. Nothing is known to reach it.
 * HOW: Spaces count as letters; a command's value is left out.
 * Entry: the message. Exit: how many.
 */
s16 MessageLongestLine(const u16 *message) {
    s16 i;
    s16 length;
    s16 longest;

    i = 0;
    length = 0;
    longest = 0;
    while (message[i] != TEXT_END) {
        if (message[i] != TEXT_COLOUR) {
            if (message[i] == TEXT_NEW_LINE) {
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
s16 MessageWidth(const u16 *message) {
    s16 i;
    s16 width;
    s16 widest;

    i = 0;
    width = 0;
    widest = 0;
    while (message[i] != TEXT_END) {
        switch (message[i]) {
        case TEXT_COLOUR:
            i++;
            break;
        case TEXT_NEW_LINE:
            width = 0;
            break;
        case TEXT_THIN_SPACE:
        case TEXT_SPACE:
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
s16 MessageLineEnds(const u16 *message) {
    s16 i;
    s16 lines;

    i = 0;
    lines = 0;
    while (message[i] != TEXT_END) {
        if (message[i] == TEXT_NEW_LINE) {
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
s16 MessageGroupCount(const MessageFile *file, s32 group, s32 number) {
    if (group >= file->count) {
        return 0;
    }
    return file->groups[group].count;
}
