/* The album: a menu of five or six entries before a model that turns to the
 * viewer. The first five open a list each: the courses, the boards, the
 * special ones, the tunes, which can be played, and one more list of courses.
 * The sixth starts another scene. What the player has not won yet is dim. */
#include "sbk2.h"

enum { PAD_A = 0x8000, PAD_B = 0x4000 };
/* the cross and the stick */
enum { PAD_UP = 0x10800, PAD_DOWN = 0x20400, PAD_LEFT = 0x80200, PAD_RIGHT = 0x40100 };

enum { SOUND_OPEN = 0xD0, SOUND_CHOOSE = 0xD3, SOUND_CLOSE = 0xDB, SOUND_MOVE = 0x2B, SOUND_BACK = 0x2E, SOUND_REFUSE = 9 };

/* what the menu does */
enum {
    ALBUM_OPEN = 0, ALBUM_FADE_IN = 1, ALBUM_CHOOSE = 2, ALBUM_LEAVE_MENU = 3,
    ALBUM_IN_LIST = 4, ALBUM_CLOSE = 5, ALBUM_FADE_OUT = 6, ALBUM_OTHER_SCENE = 7
};

/* its entries; the first five are lists */
enum { LIST_COURSES = 0, LIST_BOARDS = 1, LIST_SPECIALS = 2, LIST_TUNES = 3, LIST_MORE_COURSES = 4, ENTRY_SCENE = 5 };

/* what a list does */
enum { LIST_OPEN = 0, LIST_FADE_IN = 1, LIST_CHOOSE = 2, LIST_CLOSE = 3, LIST_FADE_OUT = 4 };

enum { MENU_TUNE = 5, TUNE_DELAY = 40, FADE_FRAMES = 10, ENTRIES = 6, LINES = 27, STARS = 5 };
enum { TINT_FULL = 0xFF0000, TINT_LOW = 0x960000, TINT_STEP = 0xF0000 };  /* 16.16 */
enum { GLOW_LOW = 0x780000 };
enum { BRIGHT = 0xFF, NO_NUMBER = -1, NEEDS_NOTHING = -1, NEEDS_ALL = -2 };
enum { TEXT_LOCKED = 0xC };      /* the group of texts whose first says it is not won yet */

/* what the model does */
enum { MOTION_TURN = 0x90, MOTION_DANCE = 0x92, MOTION_NOD = 0x15A, MOTION_AWAY = 0x15B, MOTION_BACK = 0x15C };

/* a sprite of the draw queue, as it is */
typedef struct Sprite {
    /* 0x0 */ s16 x;
    /* 0x2 */ s16 y;
    /* 0x4 */ void *sheet;
    /* 0x8 */ s16 frame;
    /* 0xA */ u8 palette;
} Sprite; /* 0xC */

/* one with light on it */
typedef struct LitSprite {
    /* 0x0 */ s16 x;
    /* 0x2 */ s16 y;
    /* 0x4 */ void *sheet;
    /* 0x8 */ s16 frame;
    /* 0xA */ s16 bright;
    /* 0xC */ u8 flip;
    /* 0xD */ u8 palette;
    /* 0xE */ u8 alpha;
} LitSprite; /* 0x10 */

/* one of any size */
typedef struct ScaledSprite {
    /* 0x00 */ s16 x;
    /* 0x02 */ s16 y;
    /* 0x04 */ void *sheet;
    /* 0x08 */ s16 frame;
    /* 0x0A */ s16 scale_x;  /* 0x400 is its own size, less is bigger */
    /* 0x0C */ s16 scale_y;
    /* 0x0E */ s16 unkE;
    /* 0x10 */ s16 bright;
    /* 0x12 */ u8 flip;
    /* 0x13 */ u8 palette;
    /* 0x14 */ u8 alpha;
} ScaledSprite; /* 0x18 */

/* a short text in small letters, with light on it */
typedef struct LitText {
    /* 0x0 */ s16 x;
    /* 0x2 */ s16 y;
    /* 0x4 */ s16 palette;
    /* 0x6 */ s16 bright;
    /* 0x8 */ char *text;
} LitText; /* 0xC */

/* one without */
typedef struct SmallText {
    /* 0x0 */ s16 x;
    /* 0x2 */ s16 y;
    /* 0x4 */ s16 palette;
    /* 0x8 */ char *text;
} SmallText; /* 0xC */

typedef struct TileMap { u8 unk0[0x2C]; } TileMap;

typedef struct View {
    /* 0x00 */ u8 unk0[0xDA];
    /* 0xDA */ u16 id;
    /* 0xDC */ u8 padDC[0xFC];
} View; /* 0x1D8 */

typedef struct Light {
    /* 0x0 */ u8 red;
    /* 0x1 */ u8 green;
    /* 0x2 */ u8 blue;
    /* 0x3 */ u8 unk3;
    /* 0x4 */ s8 x;
    /* 0x5 */ s8 y;
    /* 0x6 */ s8 z;
    /* 0x7 */ u8 unk7;
} Light; /* 0x8 */

typedef struct Colour { u8 red, green, blue, unk3; } Colour;

typedef struct Model {
    /* 0x00 */ u8 unk0[0x16];
    /* 0x16 */ s16 motion;
} Model;

/* the memory of the scene */
typedef struct Album {
    /* 0x000 */ s8 state;
    /* 0x001 */ s8 cursor;
    /* 0x002 */ s8 menu;          /* which menu is shown: 0 with five entries, 1 with six */
    /* 0x003 */ s8 list_closed;
    /* 0x004 */ s32 text_tint;    /* 16.16 */
    /* 0x008 */ void *font;
    /* 0x00C */ void *texts;
    /* 0x010 */ s16 tune_wait;
    /* 0x012 */ s16 fade_wait;
    /* 0x014 */ s16 motion_arg;   /* the last argument of AlbumModelMove, not used again */
    /* 0x016 */ s8 scene_started;
    /* 0x018 */ void *sheet;
    /* 0x01C */ s32 pad1C;
    /* 0x020 */ View menu_view;
    /* 0x1F8 */ View list_view;
    /* 0x3D0 */ View model_view;
    /* 0x5A8 */ Light lights[3];
    /* 0x5C0 */ Colour ambient;
    /* 0x5C4 */ void *backdrop_file;
    /* 0x5C8 */ TileMap backdrop;
    /* 0x5F4 */ void *panel_file;
    /* 0x5F8 */ TileMap panel;
    /* 0x624 */ Model *model;
    /* 0x628 */ ScaledSprite icons[ENTRIES];
    /* 0x6B8 */ ScaledSprite labels[ENTRIES];
    /* 0x748 */ s32 tint[ENTRIES];         /* 16.16 */
    /* 0x760 */ s8 icon_step[ENTRIES];
    /* 0x766 */ s8 icon_wait[ENTRIES];
    /* 0x76C */ LitSprite pictures[LINES];
    /* 0x91C */ LitSprite covers[LINES];
    /* 0xACC */ LitSprite stars[STARS];
    /* 0xB1C */ LitSprite cursor_frame;
    /* 0xB2C */ LitSprite back_sign;
    /* 0xB3C */ Sprite button;
    /* 0xB48 */ Sprite note;
    /* 0xB54 */ LitText numbers[LINES];
    /* 0xC98 */ SmallText skills;
    /* 0xCA4 */ char skills_text[0x1C];
} Album; /* 0xCC0 */

/* the work of the task that shows a list */
typedef struct AlbumList {
    /* 0x00 */ s8 state;
    /* 0x01 */ s8 on_back;       /* the cursor is on the sign that leads back */
    /* 0x02 */ s8 index;
    /* 0x03 */ s8 from_top;      /* where up and down lead from the sign */
    /* 0x04 */ s8 from_bottom;
    /* 0x08 */ s32 glow;         /* the cursor's light, 16.16 */
    /* 0x0C */ s32 glow_step;
    /* 0x10 */ s32 back_glow;    /* the sign's */
    /* 0x14 */ s32 back_glow_step;
} AlbumList;

/* an entry of the menu */
typedef struct MenuEntry {
    /* 0x0 */ s16 x;
    /* 0x2 */ s16 y;
    /* 0x4 */ s8 unk4;
    /* 0x5 */ s8 palette;
    /* 0x6 */ s8 text;
    /* 0x7 */ s8 label;
} MenuEntry; /* 0x8 */

typedef struct Menu {
    /* 0x0 */ MenuEntry *entries;
    /* 0x4 */ s32 count;
} Menu;

/* a line of a list */
typedef struct ListLine {
    /* 0x0 */ s8 x;
    /* 0x1 */ s8 y;
    /* 0x2 */ s8 text_group;
    /* 0x3 */ s8 text;
    /* 0x4 */ s8 picture;
    /* 0x5 */ s8 number;         /* the number written on it, or -1 */
    /* 0x6 */ s8 value;          /* a course's stars, a tune's number */
    /* 0x7 */ s8 needs;          /* the course to be won for a tune */
    /* 0x8 */ u8 unk8[4];
} ListLine; /* 0xC */

typedef struct ListPage {
    /* 0x0 */ ListLine *lines;
    /* 0x4 */ s32 count;
} ListPage;

extern s16 album_tune;       /* the tune that plays */
extern Menu album_menus[2];
extern s8 album_icon_frames[4];     /* the frames of a chosen entry's picture */
extern s32 album_icon_frame_count;       /* how many */
extern s32 album_model_x;       /* the model's place */
extern s32 album_model_y;
extern s32 album_model_z;
extern s32 album_viewer_distance;       /* how far off the viewer is */
extern char *album_number_texts[];   /* the numbers' texts */
extern ListPage album_lists[5];
extern s32 album_number_palette;       /* the numbers' palette */
extern Xform identity_matrix;     /* no turn */
extern Xform unturned_place;     /* the same, whose place is set by who needs one */
extern u16 frame_counter;       /* counts frames */
extern Vec3i album_notes_place;     /* where the notes rise from the model */
extern s32 pads_pressed[4];    /* the buttons just pressed */

/* the pictures' places in the ROM */
extern u8 album_backdrop_file[];
extern u8 album_backdrop_file_end[];
extern u8 album_panel_file[];
extern u8 album_panel_file_end[];

s32 sprintf(char *to, const char *format, ...);
void ActorSetShadowHeight(Model *model, s32 height);
void ActorUseFlatShadow(Model *model);
void ActorSetPlace(Model *model, Xform *at);
Model *ActorMakePlain(s32 kind, View *view);
void ActorFree(Model *model);
void ActorPlayThen(Model *model, s16 first, s16 then, s8 times);
s32 ActorStep(Model *model);
void ActorDraw(Model *model);
void CutsceneChoose(s16 a, s16 b);
void CutsceneStart(void);
void *SpriteSheetLoad(s16 number);
void PuffMakeOn(Model *model, s32 a, s32 b, s32 c, Vec3i *from, s32 scale, s32 d, s32 e, s32 f, s32 g, s32 h);
void *MessageFileLoad(s16 number);
u16 *MessageFind(void *texts, s32 group, s32 line);
s16 MessageWidth(u16 *text);
u8 BoardFirstQuality(u8 board);
u8 BoardSecondQuality(u8 board);
u8 BoardThirdQuality(u8 board);
void LettersWrite(void *font, u16 *text, s16 x, s16 y, u8 bright, u8 alpha, u8 palette, u8 view, u8 layer);
void *LettersLoad(u8 number);
u8 ProgressCourseWon(u8 course);
u8 ProgressRiderOpen(u8 index);
u8 ProgressBoardOwned(u8 board);
u8 ProgressStoryOver(void);
void TileMapInit(TileMap *map, void *file);
void SongPlaySwelling(s32 tune, s32 volume, s32 fade);
void SongFadeOut(s32 frames);
void SoundOnceFullLowEcho(s32 sound);
void SceneStartChild(void (*update)(void), u8 priority);
void SceneEnd(void (*on_end)(void));
void SceneSetResult(s16 result);
void SceneSetStep(void (*update)(void));
void SceneMakeTasks(s32 kind0, s32 kind1, s32 kind2, s32 kind3, s32 kind4, s32 kind5, s32 kind6, s32 kind7);
void *TaskStart(void (*update)(AlbumList *), u8 kind, u8 id, u8 priority);
void TaskSetStep(void (*update)(AlbumList *));
void TaskSetEnd(void (*on_end)(void));
void TaskEnd(void);
void TaskEndKind(u8 kind);
void TurnY(Xform *turn, u16 angle);
void XformOrbit(Xform *to, s32 x, s32 y, s32 z, s32 distance, s32 pitch, s32 yaw);
s32 DirectionBetween(s32 x, s32 z, s32 to_x, s32 to_z);
void ViewSetPlace(View *view, s16 x, s16 y, s16 left, s16 top, s16 right, s16 bottom);
void ViewSetScale(View *view, f32 across, f32 down);
void ViewSetLens(View *view, f32 angle, f32 aspect, f32 near_plane, f32 far_plane);
void ViewAdd(View *view, View *parent, u16 number, u8 order, u8 depth);
void ViewGroupSetLights(u16 view, u16 count, Light *lights, Colour *ambient);
void ViewGroupSetCamera(u16 view, Xform *at);
void ViewFade(View *view, u8 level, u8 frames);
void ViewSetFadeColour(View *view, u8 red, u8 green, u8 blue);
void ViewSetGroup(View *view, u16 id);
void ViewRemove(View *view);
void DrawAdd(u16 view, s32 layer, void *draw, void *arg);

/* what draws a record of the queue */
void SheetSpriteDraw();
void SheetSpriteDrawScaledFaded();
void SheetSpriteDrawLit();
void TileMapDraw();
void SmallLettersDraw();
void SmallLettersDrawDark();

void AlbumSetUp(void);
void AlbumRun(void);
void AlbumEnd(void);
void AlbumListTask(AlbumList *list);
void AlbumListRun(AlbumList *list);
void AlbumListEnd(void);

/*
 * @routine 8000DB70 AlbumPlayTune
 * WHAT IT DOES: Plays a tune.
 * HOW: Keeps its number for the time the menu starts it again, and holds that off for 40 frames.
 * Entry: the album, the tune. Exit: nothing.
 */
void AlbumPlayTune(Album *album, s16 tune) {
    album_tune = tune;
    album->tune_wait = TUNE_DELAY;
    SongPlaySwelling(tune, 0x80, 0);
}

/*
 * @routine 8000DBA8 AlbumListFadeOut
 * WHAT IT DOES: Starts to fade the list's view out.
 * HOW: Ten frames, which the caller waits for with fade_wait.
 * Entry: the album. Exit: nothing.
 */
void AlbumListFadeOut(Album *album) {
    ViewFade(&album->list_view, 0xFF, FADE_FRAMES);
    album->fade_wait = FADE_FRAMES;
}

/*
 * @routine 8000DBE0 AlbumListFadeIn
 * WHAT IT DOES: Starts to fade the list's view in.
 * HOW: As AlbumListFadeOut.
 * Entry: the album. Exit: nothing.
 */
void AlbumListFadeIn(Album *album) {
    ViewFade(&album->list_view, 0, FADE_FRAMES);
    album->fade_wait = FADE_FRAMES;
}

/*
 * @routine 8000DC18 AlbumMenuCount
 * WHAT IT DOES: Tells how many entries the menu has.
 * HOW: From the table of the two menus.
 * Entry: the album. Exit: the count, 0 when there is no such menu.
 */
s32 AlbumMenuCount(Album *album) {
    if (album->menu < 2) {
        return album_menus[album->menu].count;
    }
    return 0;
}

/*
 * @routine 8000DC44 AlbumMenuEntry
 * WHAT IT DOES: Finds an entry of the menu.
 * HOW: From the table of the two menus.
 * Entry: the album, the entry's number. Exit: the entry, NULL when there is none.
 */
MenuEntry *AlbumMenuEntry(Album *album, s32 index) {
    MenuEntry *entry;
    Menu *menu;

    entry = NULL;
    if (album->menu < 2) {
        menu = &album_menus[album->menu];
        if (index < menu->count) {
            entry = &menu->entries[index];
        }
    }
    return entry;
}

/*
 * @routine 8000DC88 AlbumModelMove
 * WHAT IT DOES: Has the model do something.
 * HOW: Hands it on; the last argument is only kept.
 * Entry: the album, the motion, the one after it, how often, an argument nothing uses. Exit: nothing.
 */
void AlbumModelMove(Album *album, s16 first, s16 then, s8 times, s16 motion_arg) {
    ActorPlayThen(album->model, first, then, times);
    album->motion_arg = motion_arg;
}

/*
 * @routine 8000DCD8 AlbumShow
 * WHAT IT DOES: Shows the album in every frame: the model, the backdrop, and the menu while it is open.
 * HOW: Starts the tune once its wait is over. The model is turned to the viewer. The chosen entry is bigger, grows
 *   brighter and its picture moves; an entry that is left ends its move first.
 * Entry: the album. Exit: nothing.
 */
void AlbumShow(Album *album) {
    Xform eye;
    Xform turn;
    MenuEntry *entry;
    u16 *text;
    s32 x;
    s32 i;

    turn = identity_matrix;
    if (album->state == ALBUM_OTHER_SCENE) {
        return;
    }
    if (album->tune_wait == 0) {
        if (album->cursor != ENTRY_SCENE) {
            AlbumPlayTune(album, album_tune);
        }
    } else {
        album->tune_wait--;
    }
    XformOrbit(&eye, 0, 0, album_viewer_distance, 0, 0, 0);
    ViewGroupSetCamera(album->model_view.id, &eye);
    TurnY(&turn, DirectionBetween(album_model_x, album_model_z, eye.t.x, eye.t.z) + 0x1000);
    turn.t.x = album_model_x;
    turn.t.y = album_model_y;
    turn.t.z = album_model_z;
    ActorSetPlace(album->model, &turn);
    ActorUseFlatShadow(album->model);
    ActorSetShadowHeight(album->model, turn.t.y);
    ActorStep(album->model);
    ActorDraw(album->model);
    DrawAdd(1, 4, TileMapDraw, &album->backdrop);
    switch (album->state) {
    case ALBUM_FADE_IN:
    case ALBUM_CHOOSE:
    case ALBUM_LEAVE_MENU:
    case ALBUM_CLOSE:
    case ALBUM_FADE_OUT:
        text = MessageFind(album->texts, 0, 0);
        x = -(MessageWidth(text) / 2);
        LettersWrite(album->font, text, x, -0x48, 0xFF, album->text_tint >> 16, 5, 2, 0);
        entry = AlbumMenuEntry(album, album->cursor);
        text = MessageFind(album->texts, entry->text, 0);
        x = -(MessageWidth(text) / 2);
        LettersWrite(album->font, text, x, 0x30, 0xFF, album->text_tint >> 16, 5, 2, 0);
        for (i = 0; i < AlbumMenuCount(album); i++) {
            entry = AlbumMenuEntry(album, i);
            if (album->icon_wait[i] == 0) {
                album->icon_wait[i] = 4;
                if (i == album->cursor) {
                    album->icon_step[i]++;
                } else if (album->icon_step[i] != 0) {
                    album->icon_step[i]++;
                }
                if (album->icon_step[i] >= album_icon_frame_count) {
                    album->icon_step[i] = 0;
                }
                album->icons[i].frame = album_icon_frames[album->icon_step[i]];
            } else {
                album->icon_wait[i]--;
            }
            if (i == album->cursor) {
                album->icons[i].scale_x = album->icons[i].scale_y = 0x370;
                album->tint[i] += TINT_STEP;
                if (album->tint[i] > TINT_FULL) {
                    album->tint[i] = TINT_FULL;
                }
            } else {
                album->icons[i].scale_x = album->icons[i].scale_y = 0x400;
                album->tint[i] -= TINT_STEP;
                if (album->tint[i] < TINT_LOW) {
                    album->tint[i] = TINT_LOW;
                }
            }
            album->icons[i].x = entry->x;
            album->icons[i].y = entry->y;
            album->icons[i].palette = entry->palette;
            album->icons[i].alpha = album->tint[i] >> 16;
            album->icons[i].bright = album->icons[i].alpha;
            DrawAdd(2, 4, SheetSpriteDrawScaledFaded, &album->icons[i]);
            album->labels[i].x = entry->x;
            album->labels[i].y = entry->y;
            album->labels[i].palette = 0;
            album->labels[i].alpha = album->tint[i] >> 16;
            album->labels[i].bright = album->labels[i].alpha;
            album->labels[i].frame = entry->label;
            DrawAdd(2, 5, SheetSpriteDrawScaledFaded, &album->labels[i]);
        }
        break;
    }
}

/*
 * @routine 8000E154 AlbumFree
 * WHAT IT DOES: Gives back what the album holds.
 * HOW: Ends the model, frees the files and takes the three views off.
 * Entry: the album. Exit: nothing.
 */
void AlbumFree(Album *album) {
    ActorFree(album->model);
    album->sheet = BlockFree(album->sheet);
    album->texts = BlockFree(album->texts);
    album->font = BlockFree(album->font);
    album->backdrop_file = BlockFree(album->backdrop_file);
    album->panel_file = BlockFree(album->panel_file);
    ViewRemove(&album->model_view);
    ViewRemove(&album->menu_view);
    ViewRemove(&album->list_view);
}

/*
 * @routine 8000E1D0 AlbumOpen
 * WHAT IT DOES: Opens the album once its files are there.
 * HOW: Sets the two tile maps up, fades in and goes straight on to the menu.
 * Entry: the album. Exit: nothing.
 */
void AlbumOpen(Album *album) {
    TileMapInit(&album->backdrop, album->backdrop_file);
    TileMapInit(&album->panel, album->panel_file);
    ViewFade(NULL, 0, FADE_FRAMES);
    AlbumModelMove(album, MOTION_TURN, MOTION_TURN, -1, 0);
    album->fade_wait = FADE_FRAMES;
    album->state = ALBUM_CHOOSE;
}

/*
 * @routine 8000E240 AlbumFadeIn
 * WHAT IT DOES: Waits until the menu has faded in after a list.
 * HOW: The model comes back when it had turned away.
 * Entry: the album. Exit: nothing.
 */
void AlbumFadeIn(Album *album) {
    if (album->fade_wait == 0) {
        if (album->model->motion == MOTION_AWAY) {
            AlbumModelMove(album, MOTION_BACK, MOTION_TURN, 1, -1);
        }
        album->state = ALBUM_CHOOSE;
    } else {
        album->fade_wait--;
    }
}

/*
 * @routine 8000E2AC AlbumChoose
 * WHAT IT DOES: Lets the player choose in the menu.
 * HOW: The entries stand in two rows. The lower one has two entries in the first menu and three in the second, so the
 *   steps between the rows differ. B closes the album; the sixth entry also fades the tune out.
 * Entry: the album. Exit: nothing.
 */
void AlbumChoose(Album *album) {
    s8 before;

    before = album->cursor;
    if (pads_pressed[0] & PAD_B) {
        album->state = ALBUM_CLOSE;
        return;
    }
    if (pads_pressed[0] & PAD_A) {
        AlbumListFadeOut(album);
        if (album->cursor == ENTRY_SCENE) {
            SongFadeOut(10);
            ViewFade(NULL, 0xFF, FADE_FRAMES);
        }
        AlbumModelMove(album, MOTION_NOD, MOTION_AWAY, 1, 20);
        album->state = ALBUM_LEAVE_MENU;
        SoundOnceFullLowEcho(SOUND_CHOOSE);
        return;
    }
    if (pads_pressed[0] & PAD_LEFT) {
        switch (before) {
        case 1:
        case 2:
        case 4:
        case 5:
            album->cursor = before - 1;
            break;
        }
    } else if (pads_pressed[0] & PAD_RIGHT) {
        switch (album->cursor) {
        case 0:
        case 1:
        case 3:
        case 4:
            album->cursor = before + 1;
            break;
        }
    } else if (pads_pressed[0] & PAD_UP) {
        switch (before) {
        case 3:
        case 4:
        case 5:
            album->cursor = before - 2;
            if (album->menu != 0) {
                album->cursor = before - 3;
            }
            break;
        }
    } else if (pads_pressed[0] & PAD_DOWN) {
        switch (before) {
        case 1:
        case 2:
            if (album->menu == 0) {
                album->cursor = before - 1;
            }
        case 0:
            album->cursor += 3;
            break;
        }
    }
    if (album->cursor < 0) {
        album->cursor = 0;
    }
    if (album->cursor > AlbumMenuCount(album) - 1) {
        album->cursor = AlbumMenuCount(album) - 1;
    }
    if (album->cursor != before) {
        SoundOnceFullLowEcho(SOUND_MOVE);
    }
}

/*
 * @routine 8000E4CC AlbumLeaveMenu
 * WHAT IT DOES: Goes to what was chosen once the menu has faded out.
 * HOW: The sixth entry frees everything and starts its scene, any other makes the task of its list.
 * Entry: the album. Exit: nothing.
 */
void AlbumLeaveMenu(Album *album) {
    if (album->fade_wait == 0) {
        if (album->cursor == ENTRY_SCENE) {
            AlbumFree(album);
            CutsceneChoose(0, 2);
            SceneStartChild(CutsceneStart, 100);
            album->scene_started = 1;
            album->state = ALBUM_OTHER_SCENE;
        } else {
            TaskStart(AlbumListTask, 0, 0, 0);
            album->list_closed = 0;
            album->state = ALBUM_IN_LIST;
        }
    } else {
        album->fade_wait--;
    }
}

/*
 * @routine 8000E56C AlbumInList
 * WHAT IT DOES: Waits for the list to close and shows the menu again.
 * HOW: The list's end sets list_closed.
 * Entry: the album. Exit: nothing.
 */
void AlbumInList(Album *album) {
    if (album->list_closed != 0) {
        TaskEndKind(1);
        AlbumListFadeIn(album);
        album->state = ALBUM_FADE_IN;
    }
}

/*
 * @routine 8000E5B0 AlbumClose
 * WHAT IT DOES: Starts to close the album.
 * HOW: Fades the whole screen out while the model turns away.
 * Entry: the album. Exit: nothing.
 */
void AlbumClose(Album *album) {
    SoundOnceFullLowEcho(SOUND_CLOSE);
    ViewFade(NULL, 0xFF, FADE_FRAMES);
    AlbumModelMove(album, MOTION_NOD, MOTION_AWAY, 1, -1);
    album->fade_wait = FADE_FRAMES;
    album->state = ALBUM_FADE_OUT;
}

/*
 * @routine 8000E614 AlbumFadeOut
 * WHAT IT DOES: Ends the scene once the screen has faded out.
 * HOW: Two frames in, the tune starts to fade; at the end everything is given back.
 * Entry: the album. Exit: 1 when the scene has ended.
 */
s32 AlbumFadeOut(Album *album) {
    if (album->fade_wait == 8) {
        SongFadeOut(8);
    }
    if (album->fade_wait == 0) {
        AlbumFree(album);
        SceneEnd(AlbumEnd);
        return 1;
    }
    album->fade_wait--;
    return 0;
}

/*
 * @routine 8000E680 AlbumScene
 * WHAT IT DOES: The album's scene, first frame. It stands in a table of scenes.
 * HOW: Takes its memory and tasks and sets the menu's tune.
 * Entry: nothing. Exit: nothing.
 */
void AlbumScene(void) {
    SceneGetMemory(sizeof(Album));
    album_tune = MENU_TUNE;
    SceneMakeTasks(0x40, 4, 0, 0, 0, 0, 0, 0);
    SoundOnceFullLowEcho(SOUND_OPEN);
    SceneSetStep(AlbumSetUp);
}

/*
 * @routine 8000E6E0 AlbumSetUp
 * WHAT IT DOES: Sets the album up; also when the other scene is over.
 * HOW: Asks for its files, fills in every sprite of the menu and the lists, makes the model and three views: one for
 *   the model, one for the menu and one for the lists, and lights the model.
 * Entry: nothing. Exit: nothing.
 */
void AlbumSetUp(void) {
    Album *album;
    Xform eye;
    s32 i;

    album = SceneMemory();
    album->state = ALBUM_OPEN;
    album->cursor = 0;
    album->menu = ProgressStoryOver();
    album->text_tint = TINT_FULL;
    album->fade_wait = 0;
    album->list_closed = 0;
    album->motion_arg = -1;
    album->scene_started = 0;
    album->backdrop_file = LoadPacked(album_backdrop_file, album_backdrop_file_end, 0xC010);
    album->font = LettersLoad(1);
    album->texts = MessageFileLoad(4);
    album->sheet = SpriteSheetLoad(8);
    album->panel_file = LoadPacked(album_panel_file, album_panel_file_end, 0xD00);
    for (i = 0; i < ENTRIES; i++) {
        album->icons[i].x = 0;
        album->icons[i].y = 0;
        album->icons[i].sheet = album->sheet;
        album->icons[i].frame = 0;
        album->icons[i].scale_x = 0x400;
        album->icons[i].scale_y = 0x400;
        album->icons[i].unkE = 0;
        album->icons[i].bright = 0xFF;
        album->icons[i].flip = 0;
        album->icons[i].palette = 0;
        album->icons[i].alpha = 0x96;
        album->labels[i].x = 0;
        album->labels[i].y = 0;
        album->labels[i].sheet = album->sheet;
        album->labels[i].frame = 0;
        album->labels[i].scale_x = 0x400;
        album->labels[i].scale_y = 0x400;
        album->labels[i].unkE = 0;
        album->labels[i].bright = 0xFF;
        album->labels[i].flip = 0;
        album->labels[i].palette = 0;
        album->labels[i].alpha = 0x96;
        album->tint[i] = TINT_LOW;
        album->icon_step[i] = 0;
        album->icon_wait[i] = 4;
    }
    album->model = ActorMakePlain(0x2D, &album->model_view);
    unturned_place.t.x = 0x400000;
    unturned_place.t.y = -0x400000;
    unturned_place.t.z = 0;
    ActorSetPlace(album->model, &unturned_place);
    for (i = 0; i < LINES; i++) {
        album->pictures[i].x = 0;
        album->pictures[i].y = 0;
        album->pictures[i].sheet = album->sheet;
        album->pictures[i].frame = 0;
        album->pictures[i].bright = BRIGHT;
        album->pictures[i].flip = 0;
        album->pictures[i].palette = 0;
        album->covers[i].x = 0;
        album->covers[i].y = 0;
        album->covers[i].sheet = album->sheet;
        album->covers[i].frame = 0x1A;
        album->covers[i].bright = BRIGHT;
        album->covers[i].flip = 0;
        album->covers[i].palette = 0;
    }
    for (i = 0; i < STARS; i++) {
        album->stars[i].x = i * 16 - 8;
        album->stars[i].y = 0x2C;
        album->stars[i].sheet = album->sheet;
        album->stars[i].frame = 0x2F;
        album->stars[i].bright = BRIGHT;
        album->stars[i].flip = 0;
        album->stars[i].palette = 0;
    }
    album->cursor_frame.x = 0;
    album->cursor_frame.y = 0;
    album->cursor_frame.sheet = album->sheet;
    album->cursor_frame.frame = 0xA;
    album->cursor_frame.bright = BRIGHT;
    album->cursor_frame.flip = 0;
    album->cursor_frame.palette = 0;
    album->back_sign.x = -0x24;
    album->back_sign.y = -0x10;
    album->back_sign.sheet = album->sheet;
    album->back_sign.frame = 9;
    album->back_sign.bright = BRIGHT;
    album->back_sign.flip = 0;
    album->back_sign.palette = 0;
    album->button.x = 0x18;
    album->button.y = 0x28;
    album->button.sheet = album->sheet;
    album->button.frame = 0x25;
    album->note.x = 0x48;
    album->note.y = 0x28;
    album->note.sheet = album->sheet;
    album->note.frame = 0x30;
    album->skills.x = -0x68;
    album->skills.y = 0x20;
    album->skills.palette = 1;
    album->skills.text = album->skills_text;
    ViewAdd(&album->model_view, NULL, 0, 14, 1);
    ViewSetScale(&album->model_view, 1.0f, 1.0f);
    ViewSetGroup(&album->model_view, 1);
    ViewSetPlace(&album->model_view, 0, 0, -160, -120, 159, 119);
    ViewSetLens(&album->model_view, 40.0f, 4.0f / 3.0f, 10.0f, 10000.0f);
    XformOrbit(&eye, 0, 0, 0x1400000, 0, 0, 0);
    ViewGroupSetCamera(album->model_view.id, &eye);
    ViewAdd(&album->menu_view, NULL, 1, 10, 0);
    ViewSetScale(&album->menu_view, 1.0f, 1.0f);
    ViewSetGroup(&album->menu_view, 1);
    ViewSetPlace(&album->menu_view, 0, 0, -160, -120, 159, 119);
    ViewAdd(&album->list_view, NULL, 2, 12, 0);
    ViewSetScale(&album->list_view, 1.0f, 1.0f);
    ViewSetGroup(&album->list_view, 1);
    ViewSetPlace(&album->list_view, 0, 0, -111, -86, 110, 70);
    ViewFade(NULL, 0xFF, 0);
    ViewSetFadeColour(&album->model_view, 0, 0, 0);
    ViewFade(&album->model_view, 0, 0);
    ViewSetFadeColour(&album->menu_view, 0, 0, 0);
    ViewFade(&album->menu_view, 0, 0);
    ViewSetFadeColour(&album->list_view, 0, 0x70, 0x80);
    ViewFade(&album->list_view, 0, 0);
    album->lights[0].x = 0;
    album->lights[0].y = 0x7F;
    album->lights[0].z = 0x7F;
    album->lights[0].red = 0xFF;
    album->lights[0].green = 0xFF;
    album->lights[0].blue = 0xFF;
    album->lights[1].x = 0x7F;
    album->lights[1].y = 0x7F;
    album->lights[1].z = 0;
    album->lights[1].red = 0x3F;
    album->lights[1].green = 0x3F;
    album->lights[1].blue = 0x3F;
    album->lights[2].x = -0x7F;
    album->lights[2].y = 0x7F;
    album->lights[2].z = 0;
    album->lights[2].red = 0x7F;
    album->lights[2].green = 0x7F;
    album->lights[2].blue = 0x7F;
    album->ambient.red = 0xD2;
    album->ambient.green = 0xD2;
    album->ambient.blue = 0xD2;
    ViewGroupSetLights(album->model_view.id, 3, album->lights, &album->ambient);
    AlbumPlayTune(album, album_tune);
    SceneSetStep(AlbumRun);
}

/*
 * @routine 8000EC98 AlbumRun
 * WHAT IT DOES: Runs the album in every frame.
 * HOW: By its state, then shows it. After the other scene it sets everything up anew.
 * Entry: nothing. Exit: nothing.
 */
void AlbumRun(void) {
    Album *album;

    album = SceneMemory();
    switch (album->state) {
    case ALBUM_OPEN:
        AlbumOpen(album);
        break;
    case ALBUM_FADE_IN:
        AlbumFadeIn(album);
        break;
    case ALBUM_CHOOSE:
        AlbumChoose(album);
        break;
    case ALBUM_LEAVE_MENU:
        AlbumLeaveMenu(album);
        break;
    case ALBUM_IN_LIST:
        AlbumInList(album);
        break;
    case ALBUM_CLOSE:
    default:
        AlbumClose(album);
        break;
    case ALBUM_FADE_OUT:
        if (AlbumFadeOut(album) != 0) {
            return;
        }
        break;
    case ALBUM_OTHER_SCENE:
        if (SceneTakeResult() != 0) {
            SceneSetStep(AlbumSetUp);
        }
        return;
    }
    AlbumShow(album);
}

/*
 * @routine 8000ED88 AlbumEnd
 * WHAT IT DOES: Tells the parent scene that the album is closed.
 * HOW: Leaves 1 as its result and sets the tune back.
 * Entry: nothing. Exit: nothing.
 */
void AlbumEnd(void) {
    album_tune = MENU_TUNE;
    SceneSetResult(1);
}

/*
 * @routine 8000EDB0 AlbumLineWon
 * WHAT IT DOES: Tells whether the player has won a line of the list.
 * HOW: Each list asks the saved game in its own way. A tune needs a course, everything, or nothing.
 * Entry: the line's number. Exit: 1 or 0.
 */
u8 AlbumLineWon(u8 index) {
    Album *album;
    ListLine *line;

    album = SceneMemory();
    line = &album_lists[album->cursor].lines[index];
    switch (album->cursor) {
    case LIST_BOARDS:
        return ProgressBoardOwned(index);
    case LIST_SPECIALS:
        return ProgressRiderOpen(index);
    case LIST_TUNES:
        if (line->needs == NEEDS_NOTHING) {
            break;
        }
        if (line->needs == NEEDS_ALL) {
            return ProgressStoryOver();
        }
        return ProgressCourseWon(line->needs);
    case LIST_COURSES:
    case LIST_MORE_COURSES:
        return ProgressCourseWon(index);
    case ENTRY_SCENE:
        return ProgressStoryOver();
    }
    return 1;
}

/*
 * @routine 8000EE88 AlbumListShow
 * WHAT IT DOES: Shows a list in every frame.
 * HOW: The cursor and the sign that leads back glow up and down, the one that is not chosen fades. Each line has a picture
 *   and most a number; the special ones have a cover too. Below stand the chosen line's name and its stars, its three
 *   skills or the buttons for its tune.
 * Entry: the list. Exit: nothing.
 */
void AlbumListShow(AlbumList *list) {
    Album *album;
    ListPage *page;
    ListLine *line;
    s32 dx;
    s32 dy;
    s32 i;
    s32 group;
    s32 text;

    album = SceneMemory();
    page = &album_lists[album->cursor];
    switch (list->state) {
    case LIST_FADE_IN:
    case LIST_CHOOSE:
    case LIST_CLOSE:
    case LIST_FADE_OUT:
        list->back_glow += list->back_glow_step;
        if (list->back_glow > TINT_FULL) {
            list->back_glow = TINT_FULL;
            list->back_glow_step = -TINT_STEP;
        } else if (list->back_glow < GLOW_LOW) {
            list->back_glow = GLOW_LOW;
            list->back_glow_step = TINT_STEP;
        }
        list->glow += list->glow_step;
        if (list->glow > TINT_FULL) {
            list->glow = TINT_FULL;
            list->glow_step = -TINT_STEP;
        } else if (list->glow < GLOW_LOW) {
            list->glow = GLOW_LOW;
            list->glow_step = TINT_STEP;
        }
        if (list->on_back == 0) {
            list->back_glow_step = -TINT_STEP;
        } else {
            list->glow_step = -TINT_STEP;
        }
        if (album->cursor == LIST_TUNES) {
            dx = 7;
            dy = 7;
        } else {
            dx = 7;
            dy = 15;
        }
        for (i = 0; i < page->count; i++) {
            line = &page->lines[i];
            if (line->number != NO_NUMBER) {
                album->numbers[i].x = line->x + dx;
                album->numbers[i].y = line->y + dy;
                album->numbers[i].palette = album_number_palette;
                album->numbers[i].text = album_number_texts[line->number];
                if (AlbumLineWon(i)) {
                    album->numbers[i].bright = BRIGHT;
                } else {
                    album->numbers[i].bright = 100;
                }
                DrawAdd(2, 4, SmallLettersDrawDark, &album->numbers[i]);
            }
        }
        line = &page->lines[list->index];
        album->cursor_frame.bright = list->glow >> 16;
        album->cursor_frame.x = line->x;
        album->cursor_frame.y = line->y;
        if (album->cursor == LIST_TUNES) {
            album->cursor_frame.frame = 0xB;
        } else {
            album->cursor_frame.frame = 0xA;
        }
        if (list->on_back == 0) {
            DrawAdd(2, 4, SheetSpriteDrawLit, &album->cursor_frame);
        }
        if (album->cursor == LIST_SPECIALS) {
            dx = dy = 4;
        } else {
            dx = dy = 0;
        }
        for (i = 0; i < page->count; i++) {
            line = &page->lines[i];
            album->pictures[i].x = line->x + dx;
            album->pictures[i].y = line->y + dy;
            album->pictures[i].frame = line->picture;
            if (AlbumLineWon(i)) {
                album->pictures[i].bright = BRIGHT;
                album->pictures[i].palette = 0;
            } else if (album->cursor == LIST_SPECIALS) {
                album->pictures[i].palette = 20;
                album->pictures[i].bright = 150;
            } else {
                album->pictures[i].palette = 0;
                album->pictures[i].bright = 100;
            }
            DrawAdd(2, 4, SheetSpriteDrawLit, &album->pictures[i]);
            if (album->cursor == LIST_SPECIALS) {
                album->covers[i].x = line->x;
                album->covers[i].y = line->y;
                if (AlbumLineWon(i)) {
                    album->covers[i].bright = BRIGHT;
                } else {
                    album->covers[i].bright = 150;
                }
                DrawAdd(2, 4, SheetSpriteDrawLit, &album->covers[i]);
            }
        }
        album->back_sign.bright = list->back_glow >> 16;
        DrawAdd(2, 4, SheetSpriteDrawLit, &album->back_sign);
        line = &page->lines[list->index];
        if (list->on_back == 0) {
            if (AlbumLineWon(list->index)) {
                switch (album->cursor) {
                case LIST_COURSES:
                    for (i = 0; i < line->value; i++) {
                        DrawAdd(2, 4, SheetSpriteDrawLit, &album->stars[i]);
                    }
                    break;
                case LIST_BOARDS:
                    sprintf(album->skills_text, "SPEED=%2d TURN=%2d JUMP=%2d", BoardFirstQuality(list->index), BoardSecondQuality(list->index), BoardThirdQuality(list->index));
                    DrawAdd(2, 4, SmallLettersDraw, &album->skills);
                    break;
                case LIST_TUNES:
                    if (frame_counter & 8) {
                        album->note.frame = 0x30;
                    } else {
                        album->note.frame = 0x31;
                    }
                    DrawAdd(2, 4, SheetSpriteDraw, &album->note);
                    DrawAdd(2, 4, SheetSpriteDraw, &album->button);
                    break;
                }
                group = line->text_group;
                text = line->text;
            } else {
                group = TEXT_LOCKED;
                text = 0;
            }
            LettersWrite(album->font, MessageFind(album->texts, group, text), -0x68, 0xC, 0xFF, 0xFF, 5, 2, 3);
        }
        DrawAdd(2, 3, TileMapDraw, &album->panel);
        break;
    }
}

/*
 * @routine 8000F4BC AlbumListOpen
 * WHAT IT DOES: Opens a list.
 * HOW: Starts the fade and goes on to wait for it.
 * Entry: the list. Exit: nothing.
 */
void AlbumListOpen(AlbumList *list) {
    Album *album;

    album = SceneMemory();
    list->state = LIST_FADE_IN;
    AlbumListFadeIn(album);
}

/*
 * @routine 8000F4F0 AlbumListWaitOpen
 * WHAT IT DOES: Waits until the list has faded in.
 * HOW: As AlbumFadeIn, for the list.
 * Entry: the list. Exit: nothing.
 */
void AlbumListWaitOpen(AlbumList *list) {
    Album *album;

    album = SceneMemory();
    if (album->fade_wait == 0) {
        if (album->model->motion == MOTION_AWAY) {
            AlbumModelMove(album, MOTION_BACK, MOTION_TURN, 1, -1);
        }
        list->state = LIST_CHOOSE;
    } else {
        album->fade_wait--;
    }
}

/* Moves the cursor in a list whose upper row has one line more than the lower:
 * 0 to 7, and 8 to 14 below 1 to 7. Up from the upper row and down from the
 * lower lead to the sign; from_top and from_bottom say where to go from there. */
#define MOVE_IN_FIFTEEN(list)                                   \
    if (pads_pressed[0] & PAD_LEFT) {                             \
        if ((list)->index == 0) {                               \
            (list)->index = 14;                                 \
        } else {                                                \
            (list)->index--;                                    \
        }                                                       \
        SoundOnceFullLowEcho(SOUND_MOVE);                              \
    } else if (pads_pressed[0] & PAD_RIGHT) {                     \
        if ((list)->index == 14) {                              \
            (list)->index = 0;                                  \
        } else {                                                \
            (list)->index++;                                    \
        }                                                       \
        SoundOnceFullLowEcho(SOUND_MOVE);                              \
    } else if (pads_pressed[0] & PAD_UP) {                        \
        if ((list)->index >= 8 && (list)->index < 15) {         \
            (list)->index -= 7;                                 \
        } else {                                                \
            if ((list)->index == 0) {                           \
                (list)->from_top = (list)->index + 8;           \
                (list)->from_bottom = (list)->index;            \
            } else {                                            \
                (list)->from_top = (list)->index + 7;           \
                (list)->from_bottom = (list)->index;            \
            }                                                   \
            (list)->on_back = 1;                                \
        }                                                       \
        SoundOnceFullLowEcho(SOUND_MOVE);                              \
    } else if (pads_pressed[0] & PAD_DOWN) {                      \
        if ((list)->index == 0) {                               \
            (list)->index = 8;                                  \
        } else if ((list)->index >= 1 && (list)->index < 8) {   \
            (list)->index += 7;                                 \
        } else {                                                \
            (list)->from_top = (list)->index;                   \
            (list)->on_back = 1;                                \
            (list)->from_bottom = (list)->index - 7;            \
        }                                                       \
        SoundOnceFullLowEcho(SOUND_MOVE);                              \
    }

/*
 * @routine 8000F564 AlbumListMoveCourses
 * WHAT IT DOES: Moves the cursor in the list of courses.
 * HOW: Eight lines above and seven below; left and right go through all of them.
 * Entry: the list. Exit: nothing.
 */
void AlbumListMoveCourses(AlbumList *list) {
    MOVE_IN_FIFTEEN(list)
}

/*
 * @routine 8000F690 AlbumListMoveBoards
 * WHAT IT DOES: Moves the cursor in the list of boards.
 * HOW: Two rows of nine; left and right stay in the row.
 * Entry: the list. Exit: nothing.
 */
void AlbumListMoveBoards(AlbumList *list) {
    if (pads_pressed[0] & PAD_LEFT) {
        if (list->index == 0) {
            list->index = 8;
        } else if (list->index == 9) {
            list->index = 17;
        } else {
            list->index--;
        }
        SoundOnceFullLowEcho(SOUND_MOVE);
    } else if (pads_pressed[0] & PAD_RIGHT) {
        if (list->index == 8) {
            list->index = 0;
        } else if (list->index == 17) {
            list->index = 9;
        } else {
            list->index++;
        }
        SoundOnceFullLowEcho(SOUND_MOVE);
    } else if (pads_pressed[0] & PAD_UP) {
        if (list->index >= 9 && list->index < 18) {
            list->index -= 9;
        } else {
            list->from_top = list->index + 9;
            list->on_back = 1;
            list->from_bottom = list->index;
        }
        SoundOnceFullLowEcho(SOUND_MOVE);
    } else if (pads_pressed[0] & PAD_DOWN) {
        if (list->index >= 0 && list->index < 9) {
            list->index += 9;
        } else {
            list->from_top = list->index;
            list->on_back = 1;
            list->from_bottom = list->index - 9;
        }
        SoundOnceFullLowEcho(SOUND_MOVE);
    }
}

/*
 * @routine 8000F7B0 AlbumListMoveSpecials
 * WHAT IT DOES: Moves the cursor in the list of special boards.
 * HOW: One row of nine; up and down both lead to the sign.
 * Entry: the list. Exit: nothing.
 */
void AlbumListMoveSpecials(AlbumList *list) {
    if (pads_pressed[0] & PAD_LEFT) {
        if (list->index == 0) {
            list->index = 8;
        } else {
            list->index--;
        }
        SoundOnceFullLowEcho(SOUND_MOVE);
    } else if (pads_pressed[0] & PAD_RIGHT) {
        if (list->index == 8) {
            list->index = 0;
        } else {
            list->index++;
        }
        SoundOnceFullLowEcho(SOUND_MOVE);
    } else if (pads_pressed[0] & PAD_UP) {
        list->on_back = 1;
        list->from_top = list->index;
        list->from_bottom = list->index;
        SoundOnceFullLowEcho(SOUND_MOVE);
    } else if (pads_pressed[0] & PAD_DOWN) {
        list->on_back = 1;
        list->from_top = list->index;
        list->from_bottom = list->index;
        SoundOnceFullLowEcho(SOUND_MOVE);
    }
}

/*
 * @routine 8000F884 AlbumListMoveTunes
 * WHAT IT DOES: Moves the cursor in the list of tunes and plays the chosen one.
 * HOW: Three rows of nine; left and right go through all of them. A tune makes the model dance with notes about it; one
 *   that is not won yet is refused.
 * Entry: the list. Exit: nothing.
 */
void AlbumListMoveTunes(AlbumList *list) {
    Album *album;
    ListLine *line;
    Vec3i from;

    album = SceneMemory();
    line = &album_lists[album->cursor].lines[list->index];
    from = album_notes_place;
    if (pads_pressed[0] & PAD_A) {
        if (AlbumLineWon(list->index)) {
            AlbumPlayTune(album, line->value);
            if (album->model->motion != MOTION_DANCE) {
                PuffMakeOn(album->model, 0, 9, -1, &from, 0xCCCC, 0, 1, 0, 0, 1);
            }
            AlbumModelMove(album, MOTION_DANCE, MOTION_DANCE, -1, 0);
        } else {
            SoundOnceFullLowEcho(SOUND_REFUSE);
        }
    } else if (pads_pressed[0] & PAD_LEFT) {
        if (list->index == 0) {
            list->index = 26;
        } else {
            list->index--;
        }
        SoundOnceFullLowEcho(SOUND_MOVE);
    } else if (pads_pressed[0] & PAD_RIGHT) {
        if (list->index == 26) {
            list->index = 0;
        } else {
            list->index++;
        }
        SoundOnceFullLowEcho(SOUND_MOVE);
    } else if (pads_pressed[0] & PAD_UP) {
        if (list->index >= 9 && list->index < 27) {
            list->index -= 9;
        } else {
            list->from_top = list->index + 18;
            list->on_back = 1;
            list->from_bottom = list->index;
        }
        SoundOnceFullLowEcho(SOUND_MOVE);
    } else if (pads_pressed[0] & PAD_DOWN) {
        if (list->index >= 0 && list->index < 18) {
            list->index += 9;
        } else {
            list->from_top = list->index;
            list->on_back = 1;
            list->from_bottom = list->index - 18;
        }
        SoundOnceFullLowEcho(SOUND_MOVE);
    }
}

/*
 * @routine 8000FA90 AlbumListMoveMoreCourses
 * WHAT IT DOES: Moves the cursor in the last list.
 * HOW: The same as AlbumListMoveCourses.
 * Entry: the list. Exit: nothing.
 */
void AlbumListMoveMoreCourses(AlbumList *list) {
    MOVE_IN_FIFTEEN(list)
}

/*
 * @routine 8000FBBC AlbumListChoose
 * WHAT IT DOES: Lets the player go through a list.
 * HOW: Each list has its own way to move. On the sign, A leaves the list and up or down goes back into it. B leaves it from
 *   anywhere.
 * Entry: the list. Exit: nothing.
 */
void AlbumListChoose(AlbumList *list) {
    Album *album;

    album = SceneMemory();
    if (pads_pressed[0] & PAD_B) {
        AlbumModelMove(album, MOTION_TURN, MOTION_TURN, -1, -1);
        list->state = LIST_CLOSE;
        SoundOnceFullLowEcho(SOUND_BACK);
        return;
    }
    switch (list->on_back) {
    case 0:
        switch (album->cursor) {
        case LIST_COURSES:
            AlbumListMoveCourses(list);
            break;
        case LIST_BOARDS:
            AlbumListMoveBoards(list);
            break;
        case LIST_SPECIALS:
            AlbumListMoveSpecials(list);
            break;
        case LIST_TUNES:
            AlbumListMoveTunes(list);
            break;
        case LIST_MORE_COURSES:
            AlbumListMoveMoreCourses(list);
            break;
        }
        break;
    case 1:
        if (pads_pressed[0] & PAD_A) {
            list->state = LIST_CLOSE;
            AlbumModelMove(album, MOTION_TURN, MOTION_TURN, -1, -1);
            SoundOnceFullLowEcho(SOUND_BACK);
        } else if (pads_pressed[0] & PAD_UP) {
            list->on_back = 0;
            list->index = list->from_top;
            SoundOnceFullLowEcho(SOUND_MOVE);
        } else if (pads_pressed[0] & PAD_DOWN) {
            list->on_back = 0;
            list->index = list->from_bottom;
            SoundOnceFullLowEcho(SOUND_MOVE);
        }
        break;
    }
}

/*
 * @routine 8000FD1C AlbumListClose
 * WHAT IT DOES: Starts to close a list.
 * HOW: Starts the fade and goes on to wait for it.
 * Entry: the list. Exit: nothing.
 */
void AlbumListClose(AlbumList *list) {
    AlbumListFadeOut(SceneMemory());
    list->state = LIST_FADE_OUT;
}

/*
 * @routine 8000FD50 AlbumListWaitClose
 * WHAT IT DOES: Ends the list's task once it has faded out.
 * HOW: Counts the album's fade_wait down.
 * Entry: the list. Exit: 1 when the task has ended.
 */
s32 AlbumListWaitClose(AlbumList *list) {
    Album *album;

    album = SceneMemory();
    if (album->fade_wait == 0) {
        TaskEnd();
        return 1;
    }
    album->fade_wait--;
    return 0;
}

/*
 * @routine 8000FD98 AlbumListTask
 * WHAT IT DOES: A list's task, first frame.
 * HOW: The cursor starts on the first line at full light, the sign at its lowest.
 * Entry: the list. Exit: nothing.
 */
void AlbumListTask(AlbumList *list) {
    SceneMemory();
    TaskSetEnd(AlbumListEnd);
    list->back_glow = GLOW_LOW;
    list->back_glow_step = TINT_STEP;
    list->glow = TINT_FULL;
    list->state = LIST_OPEN;
    list->on_back = 0;
    list->index = 0;
    list->glow_step = -TINT_STEP;
    TaskSetStep(AlbumListRun);
}

/*
 * @routine 8000FE00 AlbumListRun
 * WHAT IT DOES: Runs a list in every frame.
 * HOW: By its state, then shows it.
 * Entry: the list. Exit: nothing.
 */
void AlbumListRun(AlbumList *list) {
    SceneMemory();
    switch (list->state) {
    case LIST_OPEN:
        AlbumListOpen(list);
        break;
    case LIST_FADE_IN:
        AlbumListWaitOpen(list);
        break;
    case LIST_CHOOSE:
        AlbumListChoose(list);
        break;
    case LIST_CLOSE:
        AlbumListClose(list);
        break;
    case LIST_FADE_OUT:
        if (AlbumListWaitClose(list) != 0) {
            return;
        }
        break;
    }
    AlbumListShow(list);
}

/*
 * @routine 8000FEA0 AlbumListEnd
 * WHAT IT DOES: Tells the menu that the list is closed.
 * HOW: Called when the list's task has ended.
 * Entry: nothing. Exit: nothing.
 */
void AlbumListEnd(void) {
    ((Album *)SceneMemory())->list_closed = 1;
}
