/* The commands a cutscene's script is written in. They come in groups; each
 * has a name for the editor and up to five routines. This file finds a command
 * and calls its routines. The editor itself is not in the game any more, and
 * what only it called is reached by nothing. */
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
    /* 0x14 */ s16 pad14;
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

/* A command the script knows, with its five routines. */
typedef struct Command {
    /* 0x00 */ char code[7];
    /* 0x07 */ u8 version;
    /* 0x08 */ char name[0x10];
    /* 0x18 */ void (*setup)(Event *event, CutscenePlayer *player);
    /* 0x1C */ s32 (*edit)(Event *event, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot);
    /* 0x20 */ void (*start)(Event *event, CutscenePlayer *player, s8 slot);
    /* 0x24 */ void (*step)(CutscenePlayer *player, s8 slot);
    /* 0x28 */ s16 (*last)(Event *event, CutscenePlayer *player);
} Command; /* 0x2C */

/* A group of commands. */
typedef struct CommandGroup {
    /* 0x00 */ Command *commands;
    /* 0x04 */ s16 count;
    /* 0x06 */ s16 kind;  /* 1: only for a track with a figure */
} CommandGroup;

#define KIND_FIGURE 1  /* only for a track with a figure */
#define KIND_ANY -1

extern CommandGroup cutscene_groups[];
extern u16 cutscene_group_count;

Command *CutsceneCommandFind(u8 group, u8 command);
void CutsceneEventClear(Event *event);
void LetterWindowFill();

/*
 * @routine 860B00C0 CutsceneCommandFind
 * WHAT IT DOES: Finds a command.
 * HOW: Looks it up in its group's list.
 * Entry: the group, the command. Exit: the command.
 */
Command *CutsceneCommandFind(u8 group, u8 command) {
    Command *commands;

    commands = cutscene_groups[group].commands;
    return &commands[command];
}

/*
 * @routine 860B00F4 CutsceneCommandCode
 * WHAT IT DOES: Finds the short name of a command, for the editor's table.
 * HOW: It is the first thing in the command.
 * Entry: the group, the command. Exit: the name.
 */
char *CutsceneCommandCode(u8 group, u8 command) {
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
char *CutsceneCommandName(u8 group, u8 command) {
    s32 none;
    char *name;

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
void CutsceneEventSetCommand(Event *event, CutscenePlayer *player, u8 group, u8 command, s8 slot) {
    void (*setup)();
    s32 allowed = 1;

    if ((group != 0 || command != 0) && event->group == group && event->command == command) {
        return;
    }
    CutsceneEventClear(event);
    event->group = group;
    event->command = command;
    setup = CutsceneCommandFind(group, command)->setup;
    if (setup != NULL) {
        if (player->actors[slot].figure == NULL) {
            if (cutscene_groups[group].kind == KIND_FIGURE) {
                allowed = 0;
            }
        }
        if (allowed) {
            setup(event, player, slot);
        }
    }
}

/*
 * @routine 860B043C CutsceneEventEdit
 * WHAT IT DOES: Lets the editor change an event's settings. Nothing is known to reach it.
 * HOW: Calls the command's edit, unless it needs a figure and the track has none.
 * Entry: the event, the player, three values for the command, the track. Exit: what the command says, or 0.
 */
s32 CutsceneEventEdit(Event *event, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    Command *command;
    s32 allowed = 1;

    command = CutsceneCommandFind(event->group, event->command);
    if (command->edit != NULL) {
        if (player->actors[slot].figure == NULL) {
            if (cutscene_groups[event->group].kind == KIND_FIGURE) {
                allowed = 0;
            }
        }
        if (allowed) {
            return command->edit(event, player, a, b, c, slot);
        }
    }
    return 0;
}

/*
 * @routine 860B0534 CutsceneEventStart
 * WHAT IT DOES: Carries an event out when its frame has come.
 * HOW: Notes the command with the track's actor, for the step routine, and calls the command's start, unless it needs a figure and the track has none.
 * Entry: the event, the player, the track. Exit: 1 when the command has a start, else 0.
 */
s32 CutsceneEventStart(Event *event, CutscenePlayer *player, s8 slot) {
    Command *command;
    Actor *actor;
    s32 found = 0;
    s32 allowed = 1;

    actor = &player->actors[slot];
    command = CutsceneCommandFind(event->group, event->command);
    if (command->start != NULL) {
        actor->group = event->group;
        actor->command = event->command;
        if (player->actors[slot].figure == NULL) {
            if (cutscene_groups[event->group].kind == KIND_FIGURE) {
                allowed = 0;
            }
        }
        if (allowed) {
            command->start(event, player, slot);
        }
        found = 1;
    }
    return found;
}

/*
 * @routine 860B0628 CutsceneActorStep
 * WHAT IT DOES: Goes on with the command a track is busy with.
 * HOW: Calls the step of the command noted with the actor, unless it needs a figure and the track has none.
 * Entry: the player, the track. Exit: 1 when there was a step, else 0.
 */
s32 CutsceneActorStep(CutscenePlayer *player, s8 slot) {
    void (*step)();
    Actor *actor;
    s32 found = 0;
    s32 allowed = 1;

    actor = &player->actors[slot];
    if (actor->busy) {
        step = CutsceneCommandFind(actor->group, actor->command)->step;
        if (step != NULL) {
            if (player->actors[slot].figure == NULL) {
                if (cutscene_groups[actor->group].kind == KIND_FIGURE) {
                    allowed = 0;
                }
            }
            if (allowed) {
                step(player, slot);
            }
            found = 1;
        }
    }
    return found;
}

/*
 * @routine 860B06FC CutsceneEventLast
 * WHAT IT DOES: Calls the fifth routine of an event's command. Nothing is known to reach it.
 * HOW: Leaves it out when the command needs a figure and the track has none.
 * Entry: the event, the player, the track. Exit: what the routine says, or 0.
 */
s16 CutsceneEventLast(Event *event, CutscenePlayer *player, s8 slot) {
    s16 (*last)();
    s32 allowed = 1;

    last = CutsceneCommandFind(event->group, event->command)->last;
    if (last != NULL) {
        if (player->actors[slot].figure == NULL) {
            if (cutscene_groups[event->group].kind == KIND_FIGURE) {
                allowed = 0;
            }
        }
        if (allowed) {
            return last(event, player, slot);
        }
    }
    return 0;
}

/*
 * @routine 860B07BC CutsceneCommandWindowClear
 * WHAT IT DOES: Hands a window to LetterWindowFill with fixed numbers, a part of the editor's screen. Nothing is known to reach it.
 * HOW: Column 2, row 20, colour 0x11, 8 rows of 32.
 * Entry: the window. Exit: nothing.
 */
void CutsceneCommandWindowClear(void *window) {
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
