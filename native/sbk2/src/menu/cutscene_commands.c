/* The commands a cutscene's script is written in. They come in groups; each
 * has a name for the editor and up to five routines. This file finds a command
 * and calls its routines. The editor itself is not in the game any more, and
 * what only it called is reached by nothing. */
#include "sbk2.h"
#include "cutscene.h"

/* A command. setup readies a new event, edit lets the editor change it, start carries it out,
 * step goes on with it while its track is busy; last is empty in all that have one. */
typedef struct CutsceneCommand {
    char code[7];                   /* its short name, for the editor's table */
    u8 version;
    char name[16];
    void (*setup)(CutsceneData *data, CutscenePlayer *player, s8 slot);
    s32 (*edit)(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
    void (*start)(CutsceneData *data, CutscenePlayer *player, s8 slot);
    void (*step)(CutscenePlayer *player, s8 slot);
    s16 (*last)(CutsceneData *data, CutscenePlayer *player, s8 slot);
} CutsceneCommand;

typedef struct CutsceneCommandGroup {
    const CutsceneCommand *commands;
    s16 count;
    s16 kind;                       /* KIND_FIGURE, or another */
} CutsceneCommandGroup;

extern const CutsceneCommandGroup cutscene_groups[];
extern const u16 cutscene_group_count;

#define KIND_FIGURE 1  /* only for a track with a figure */
#define KIND_ANY -1

/*
 * WHAT IT DOES: Tells whether a track may have a command: one that needs a figure is not for a track without one.
 * Entry: the player, the track, the command's group. Exit: 1 or 0.
 */
static s32 CommandAllowed(const CutscenePlayer *player, s8 slot, u8 group) {
    return player->actors[slot].actor != NULL || cutscene_groups[group].kind != KIND_FIGURE;
}

/*
 * @routine 860B00C0 CutsceneCommandFind
 * WHAT IT DOES: Finds a command.
 * HOW: Looks it up in its group's list.
 * Entry: the group, the command. Exit: the command.
 */
const CutsceneCommand *CutsceneCommandFind(u8 group, u8 command) {
    return &cutscene_groups[group].commands[command];
}

/*
 * @routine 860B00F4 CutsceneCommandCode
 * WHAT IT DOES: Finds the short name of a command, for the editor's table.
 * HOW: It is the first thing in the command.
 * Entry: the group, the command. Exit: the name.
 */
const char *CutsceneCommandCode(u8 group, u8 command) {
    return CutsceneCommandFind(group, command)->code;
}

/*
 * @routine 860B0114 CutsceneCommandVersion
 * WHAT IT DOES: Reads the version of a command. Nothing is known to reach it.
 * HOW: Reads the byte after its short name.
 * Entry: the group, the command. Exit: the version.
 */
u8 CutsceneCommandVersion(u8 group, u8 command) {
    return CutsceneCommandFind(group, command)->version;
}

/*
 * @routine 860B0138 CutsceneCommandName
 * WHAT IT DOES: Finds the full name of a command. Nothing is known to reach it.
 * HOW: Gives blanks when group or command is 0xFF, none.
 * Entry: the group, the command. Exit: the name.
 */
const char *CutsceneCommandName(u8 group, u8 command) {
    s32 none;
    const char *name;

    none = group == 0xFF || command == 0xFF;
    if (!none) {
        name = CutsceneCommandFind(group, command)->name;
    } else {
        name = "               ";
    }
    return name;
}

/*
 * @routine 860B0184 CutsceneCommandNext
 * WHAT IT DOES: Finds the command after one in its group. Nothing is known to reach it.
 * HOW: Goes round at the end.
 * Entry: the group, the command. Exit: the next one.
 */
u8 CutsceneCommandNext(u8 group, u8 command) {
    command++;
    if (command >= cutscene_groups[group].count) {
        command = 0;
    }
    return command;
}

/*
 * @routine 860B01B4 CutsceneCommandPrevious
 * WHAT IT DOES: Finds the command before one in its group. Nothing is known to reach it.
 * HOW: 0 less 1 is 255, which is past the end and becomes the last one.
 * Entry: the group, the command. Exit: the one before.
 */
u8 CutsceneCommandPrevious(u8 group, u8 command) {
    command--;
    if (command >= cutscene_groups[group].count) {
        command = cutscene_groups[group].count - 1;
    }
    return command;
}

/*
 * @routine 860B01F0 CutsceneCommandLimit
 * WHAT IT DOES: Keeps a command number within its group. Nothing is known to reach it.
 * HOW: Takes the last one for any past the end.
 * Entry: the group, the command. Exit: the command.
 */
u8 CutsceneCommandLimit(u8 group, u8 command) {
    if (command >= cutscene_groups[group].count) {
        command = cutscene_groups[group].count - 1;
    }
    return command;
}

/*
 * @routine 860B0228 CutsceneGroupNext
 * WHAT IT DOES: Finds the group after one, leaving out those of a kind. Nothing is known to reach it.
 * HOW: Goes round at the end, and on while the group is of that kind.
 * Entry: the group, the kind to leave out or -1. Exit: the next group.
 */
u8 CutsceneGroupNext(u8 group, s16 kind) {
    group++;
    if (group >= cutscene_group_count) {
        group = 0;
    }
    if (kind != KIND_ANY) {
        while (cutscene_groups[group].kind == kind) {
            group++;
            if (group >= cutscene_group_count) {
                group = 0;
            }
        }
    }
    return group;
}

/*
 * @routine 860B02B4 CutsceneGroupPrevious
 * WHAT IT DOES: Finds the group before one, leaving out those of a kind. Nothing is known to reach it.
 * HOW: Goes round at the start. It steps over one group only, so the second of two such in a row is not left out.
 * Entry: the group, the kind to leave out or -1. Exit: the group before.
 */
u8 CutsceneGroupPrevious(u8 group, s16 kind) {
    group--;
    if (group == 0xFF) {
        group = cutscene_group_count - 1;
    }
    if (kind != KIND_ANY && cutscene_groups[group].kind == kind) {
        group--;
        if (group == 0xFF) {
            group = cutscene_group_count - 1;
        }
    }
    return group;
}

/*
 * @routine 860B0328 CutsceneEventSetCommand
 * WHAT IT DOES: Gives an event its command and readies its settings.
 * HOW: Clears the settings and calls the command's setup, unless the event has that command already, or the command needs a figure and the track has none.
 * Entry: the event, the player, the group, the command, the track. Exit: nothing.
 */
void CutsceneEventSetCommand(CutsceneEvent *event, CutscenePlayer *player, u8 group, u8 command, s8 slot) {
    const CutsceneCommand *new;

    if ((group != 0 || command != 0) && event->group == group && event->command == command) {
        return;
    }
    CutsceneEventClear(event);
    event->group = group;
    event->command = command;
    new = CutsceneCommandFind(group, command);
    if (new->setup != NULL && CommandAllowed(player, slot, group)) {
        new->setup(CutsceneEventData(event), player, slot);
    }
}

/*
 * @routine 860B043C CutsceneEventEdit
 * WHAT IT DOES: Lets the editor change an event's settings. Nothing is known to reach it.
 * HOW: Calls the command's edit, unless it needs a figure and the track has none.
 * Entry: the event, the player, three values for the command, the track. Exit: what the command says, or 0.
 */
s32 CutsceneEventEdit(CutsceneEvent *event, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    const CutsceneCommand *command;

    command = CutsceneCommandFind(event->group, event->command);
    if (command->edit != NULL && CommandAllowed(player, slot, event->group)) {
        return command->edit(CutsceneEventData(event), player, a, b, c, slot);
    }
    return 0;
}

/*
 * @routine 860B0534 CutsceneEventStart
 * WHAT IT DOES: Carries an event out when its frame has come.
 * HOW: Notes the command with the track's actor, for the step routine, and calls the command's start, unless it needs a figure and the track has none.
 * Entry: the event, the player, the track. Exit: 1 when the command has a start, else 0.
 */
s32 CutsceneEventStart(CutsceneEvent *event, CutscenePlayer *player, s8 slot) {
    const CutsceneCommand *command;
    CutsceneActor *track;

    track = &player->actors[slot];
    command = CutsceneCommandFind(event->group, event->command);
    if (command->start == NULL) {
        return 0;
    }
    track->group = event->group;
    track->command = event->command;
    if (CommandAllowed(player, slot, event->group)) {
        command->start(CutsceneEventData(event), player, slot);
    }
    return 1;
}

/*
 * @routine 860B0628 CutsceneActorStep
 * WHAT IT DOES: Goes on with the command a track is busy with, in every tick.
 * HOW: Calls the step of the command noted with the actor, unless it needs a figure and the track has none.
 * Entry: the player, the track. Exit: 1 when there was a step, else 0.
 */
s32 CutsceneActorStep(CutscenePlayer *player, s8 slot) {
    const CutsceneCommand *command;
    CutsceneActor *track;

    track = &player->actors[slot];
    if (!track->busy) {
        return 0;
    }
    command = CutsceneCommandFind(track->group, track->command);
    if (command->step == NULL) {
        return 0;
    }
    if (CommandAllowed(player, slot, track->group)) {
        command->step(player, slot);
    }
    return 1;
}

/*
 * @routine 860B06FC CutsceneEventLast
 * WHAT IT DOES: Calls the fifth routine of an event's command. Nothing is known to reach it.
 * HOW: Leaves it out when the command needs a figure and the track has none.
 * Entry: the event, the player, the track. Exit: what the routine says, or 0.
 */
s16 CutsceneEventLast(CutsceneEvent *event, CutscenePlayer *player, s8 slot) {
    const CutsceneCommand *command;

    command = CutsceneCommandFind(event->group, event->command);
    if (command->last != NULL && CommandAllowed(player, slot, event->group)) {
        return command->last(CutsceneEventData(event), player, slot);
    }
    return 0;
}

/*
 * @routine 860B07BC CutsceneCommandWindowClear
 * WHAT IT DOES: Hands a window to LetterWindowFill with fixed numbers, a part of the editor's screen. Nothing is known to reach it.
 * HOW: Column 2, row 20, colour 0x11, 8 rows of 32.
 * Entry: the window. Exit: nothing.
 */
void CutsceneCommandWindowClear(struct LetterWindow *window) {
    LetterWindowFill(window, 2, 0x14, 0x11, 8, 0x20);
}

/*
 * @routine 860B07F0 CutsceneGroupKind
 * WHAT IT DOES: Tells the kind of a group: whether its commands need a figure.
 * HOW: Reads it from the group.
 * Entry: the group. Exit: the kind.
 */
s32 CutsceneGroupKind(u8 group) {
    return cutscene_groups[group].kind;
}
