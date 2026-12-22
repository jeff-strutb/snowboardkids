/* cutscene.h: the scenes of the story: the player that runs a script, its camera, and the
 * windows with words that a script opens. The script itself (CutsceneScript, its tracks and
 * events) is a file's record, in files_records.h; what an event holds is in cutscene_data.h. */
#ifndef CUTSCENE_H
#define CUTSCENE_H
#include "types.h"
#include "draw.h"
#include "actor.h"
#include "files.h"
#include "cutscene_data.h"

/* A place with its ground, its sky and what moves in it (src/menu/backdrop.c). The town
 * and the title have one too. */
typedef struct Backdrop {
    /* 0x00 */ View *view;
    /* 0x04 */ const void *display;
    /* 0x08 */ const void *texture;
    /* 0x0C */ Model ground;
    /* 0x48 */ Model sky;
    /* 0x84 */ s16 kind;
    /* 0x86 */ s8 ended;
    /* 0x87 */ s8 shown;
} Backdrop; /* 0x88 */

/* The camera of a cutscene (src/menu/cutscene_camera.c). */
typedef struct CutsceneCamera {
    /* 0x00 */ Xform m;
    /* 0x20 */ s16 turn;
    /* 0x22 */ s16 tilt;
    /* 0x24 */ s16 turn_to;
    /* 0x26 */ s16 tilt_to;
    /* 0x28 */ s16 turn_step;
    /* 0x2A */ s16 tilt_step;
    /* 0x2C */ s16 turn_frames;             /* all the steps it takes, */
    /* 0x2E */ s16 tilt_frames;
    /* 0x30 */ s16 turn_left;               /* and how many are left */
    /* 0x32 */ s16 tilt_left;
    /* 0x34 */ s32 x;
    /* 0x38 */ s32 y;
    /* 0x3C */ s32 z;
    /* 0x40 */ s32 x_to;
    /* 0x44 */ s32 y_to;
    /* 0x48 */ s32 z_to;
    /* 0x4C */ s32 x_step;
    /* 0x50 */ s32 y_step;
    /* 0x54 */ s32 z_step;
    /* 0x58 */ s16 x_frames;
    /* 0x5A */ s16 y_frames;
    /* 0x5C */ s16 z_frames;
    /* 0x5E */ s16 x_left;
    /* 0x60 */ s16 y_left;
    /* 0x62 */ s16 z_left;
    /* 0x64 */ s32 shake;
    /* 0x68 */ s32 shake_size;
    /* 0x6C */ s16 shake_left;
    /* 0x6E */ u16 view;                    /* the group of views it moves */
    /* 0x70 */ s8 mode;
    /* 0x71 */ s8 locked;                   /* 1: its height is fixed */
    s16 turn_move;                          /* what the running step adds to each */
    s16 tilt_move;
    s32 x_move;
    s32 y_move;
    s32 z_move;
} CutsceneCamera; /* 0x74 */

/* What a command that goes on over several steps remembers. */
typedef struct AlphaWork {
    /* 0x00 */ s16 frames;
    /* 0x10 */ s32 alpha;
    /* 0x14 */ s32 red;
    /* 0x18 */ s32 green;
    /* 0x1C */ s32 blue;
    /* 0x20 */ s32 to;
    /* 0x24 */ s32 step;
} AlphaWork;

typedef struct TrickWork {
    /* 0x0 */ s16 frames;
    /* 0x2 */ s16 kind;
} TrickWork;

typedef struct FlashWork {
    /* 0x0 */ s16 frames;
    /* 0x2 */ FlashColor colors[2];
    /* 0xA */ u8 phase;                     /* 0xFF for the first colour, 0 for the second */
} FlashWork;

typedef struct CurtainWork {
    /* 0x0 */ s32 to;
    /* 0x4 */ s32 step;
    /* 0x8 */ u16 frames;
} CurtainWork;

/* An actor of a cutscene: what one track of the script plays on. */
typedef struct CutsceneActor {
    /* 0x00 */ union {
        AlphaWork alpha;
        TrickWork trick;
        FlashWork flash;
        CurtainWork curtain;
    } work;                                 /* of the command that is going on */
    /* 0x40 */ s16 model;
    /* 0x42 */ u8 group;
    /* 0x43 */ u8 command;
    /* 0x44 */ u8 busy;
    /* 0x45 */ u8 unk45;
    /* 0x48 */ Actor *actor;
    /* 0x4C */ ActorMover mover;
} CutsceneActor; /* 0xF4 */

/* What an event is given, by its group and command. */
static inline CutsceneData *CutsceneEventData(CutsceneEvent *event) { return (CutsceneData *)&event->data; }

/* A running cutscene. */
typedef struct CutscenePlayer {
    /* 0x0000 */ View *view;
    /* 0x0004 */ const LightSource *lights; /* three */
    /* 0x0008 */ const u8 *ambient;
    /* 0x000C */ CutsceneCamera *camera;
    /* 0x0010 */ Backdrop set;
    /* 0x0098 */ u16 frame;
    /* 0x009A */ u16 play_to;               /* the frame to come to in this step */
    /* 0x009C */ u16 length;
    /* 0x00A0 */ char text[8];
    /* 0x00A8 */ CutsceneActor actors[16];
    /* 0x0FE8 */ Label label;
    /* 0x0FF4 */ s8 show_frame;
    /* 0x0FF5 */ s8 display;                /* 0: nothing of it is drawn */
    /* 0x0FF7 */ s8 waiting;                /* a window is open; clearing it closes a balloon */
    s8 running;                             /* the time goes on in this step */
    /* 0x0FF8 */ Iris wipe;
    /* 0x1218 */ View *view2;
    /* 0x121C */ View *view3;
    /* 0x1220 */ s32 curtain;               /* how far it is open, 0x10000 is all */
    FillRect bars[2];                       /* what it covers above and below */
} CutscenePlayer; /* 0x1228 */

/* A balloon with an actor's words, a task (src/menu/speech_balloon.c). Who starts it gives
 * story, speaker, x, y and speech. */
typedef struct SpeechBalloon {
    /* 0x00 */ CutscenePlayer *story;
    /* 0x04 */ Actor *speaker;
    /* 0x08 */ const SpriteSheet *sheet;
    /* 0x0C */ const MessageFile *texts;
    /* 0x10 */ s16 x;
    /* 0x12 */ s16 y;
    /* 0x14 */ ScaledSprite corners[4];
    /* 0x74 */ s32 width;                   /* 0x10000 for 1 */
    /* 0x78 */ s32 height;
    /* 0x7C */ s32 ease;
    /* 0x80 */ s32 growth;
    /* 0x84 */ s16 state;
    /* 0x86 */ s16 speech;
    /* 0x88 */ s16 page;
    /* 0x8C */ Letters writing;
    /* 0xA0 */ const SpriteSheet *letters;
    /* 0xA4 */ Sprite mark;                 /* asks for the button */
    /* 0xB0 */ u16 blink;
    s32 fit_width;                       /* the size its corners have after this step, */
    s32 fit_height;
    s32 last_width;                      /* and had before it */
    s32 last_height;
    u8 shows;                            /* its corners are drawn in this step, */
    u8 shows_text;                       /* and its text */
} SpeechBalloon;

/* A window with a message, a task (src/menu/note_window.c). Who starts it gives scene and
 * group. */
typedef struct NoteWindow {
    /* 0x00 */ CutscenePlayer *scene;
    /* 0x04 */ const SpriteSheet *frame;    /* the pictures of the window's frame */
    /* 0x08 */ const MessageFile *messages;
    /* 0x0C */ s16 step;
    /* 0x0E */ s16 group;                   /* the message */
    /* 0x10 */ s16 number;
    /* 0x14 */ Letters words;
    /* 0x28 */ const SpriteSheet *font;
    /* 0x2C */ s32 left;
    /* 0x30 */ s32 top;
    /* 0x34 */ s32 width;
    /* 0x38 */ s32 height;
    /* 0x3C */ s16 light;
    /* 0x3E */ s16 alpha;
    u8 open;                             /* it is read: its text shows */
} NoteWindow;

/* What a row of pictures that fade in and its maker share (src/menu/fading_row.c). */
typedef struct FadingRow {
    /* 0x0 */ s8 ended;                     /* the row is gone */
    /* 0x1 */ s8 shown;                     /* how many pictures there are */
    /* 0x2 */ s8 left;                      /* how many are still to come */
    /* 0x3 */ s8 leaving;                   /* tells the pictures to fade out */
} FadingRow;

#endif
