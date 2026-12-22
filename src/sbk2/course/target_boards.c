/* The boards of the shooting course: flat pictures that turn to the view, change
 * their picture when a shot hits them for the first time and are counted. */
#include "sbk2.h"

typedef struct BoardPlace {
    /* 0x0 */ s8 state;    /* 0 whole, 1 hit; the picture too. Less than 0 ends the list */
    /* 0x4 */ Vec3i at;
} BoardPlace; /* 0x10 */

typedef struct Boards {
    /* 0x00 */ Mtx *matrices;       /* one for each board */
    /* 0x04 */ Vtx *corners;
    /* 0x08 */ BoardPlace *places;
    /* 0x0C */ void *sheet;
    /* 0x10 */ s32 *file;           /* starts with the offset of the places */
    /* 0x14 */ s16 kind;
    /* 0x16 */ s16 count;
} Boards;

typedef struct Race {
    /* 0x00 */ u8 pad00[0x10];
    /* 0x10 */ Player *riders;
    /* 0x14 */ u8 pad14[0x10];
    /* 0x24 */ Boards *boards;
    /* 0x28 */ u8 pad28[0x32];
    /* 0x5A */ u8 boards_hit;
} Race;

typedef struct Picture {
    /* 0x0 */ void *dots;
    /* 0x4 */ void *palette;
    /* 0x8 */ u16 width;
    /* 0xA */ u16 height;
} Picture;

extern Vtx target_board_corners[];
extern Xform unturned_place;      /* a transform to be filled in and used at once */
extern Gfx picture_setup[];      /* set up for flat pictures */
extern Gfx *draw_list_end;       /* where the display list goes on */
extern Mtx *view_turn_matrix;       /* turns flat things to the view */
extern s16 drawn_last;        /* the picture that is loaded, -1 for none known */
extern u8 target_board_places_rom[];       /* the places in the ROM */
extern u8 target_board_places_rom_end[];

void *TaskStart(void (*update)(), u8 kind, u8 id, u8 priority);
void TaskSetStep(void (*update)());
void TaskSetEnd(void (*on_end)());
void SheetFindPicture(void *sheet, u16 number, Picture *picture);
void *CourseThingsLoadSecondSmall(void);
void VoiceWhenFreeFourth(Player *rider);
void TouchHitByPost(Vec3i *at, s32 radius, s32 height);
void MatrixFromXform(Xform *from, Mtx *to);
s32 LengthOfLine(s32 x, s32 y, s32 z);
void DrawAdd(u16 view, s32 list, void (*draw)(), void *work);
s32 PlaceTooFar(Vec3i *at);

void TargetBoardsSetUp(Boards *boards);
void TargetBoardsRun(Boards *boards);
void TargetBoardsEnd(Boards *boards);
void TargetBoardsDraw(Boards *boards);

/*
 * @routine 890BB2B0 TargetBoardsLoad
 * WHAT IT DOES: Loads what the boards need.
 * HOW: The sheet of their pictures and the list of their places; the rest is done when both are there.
 * Entry: the task. Exit: nothing.
 */
void TargetBoardsLoad(Boards *boards) {
    boards->sheet = CourseThingsLoadSecondSmall();
    boards->file = LoadPacked(target_board_places_rom, target_board_places_rom_end, 0x160);
    boards->matrices = NULL;
    TaskSetEnd(TargetBoardsEnd);
    TaskSetStep(TargetBoardsSetUp);
}

/*
 * @routine 890BB310 TargetBoardsSetUp
 * WHAT IT DOES: Sets the boards up.
 * HOW: Counts the places, makes a matrix for each and lets the race know the boards.
 * Entry: the task. Exit: nothing.
 */
void TargetBoardsSetUp(Boards *boards) {
    Race *race;
    s32 i;

    race = SceneMemory();
    boards->corners = target_board_corners;
    boards->places = (BoardPlace *)((u8 *)boards->file + boards->file[0]);
    boards->count = 0;
    while (boards->places[boards->count].state >= 0) {
        boards->count++;
    }
    boards->matrices = TaskGetBlock(boards->count * sizeof(Mtx));
    for (i = 0; i < boards->count; i++) {
        boards->places[i].state = 0;
        unturned_place.t = boards->places[i].at;
        MatrixFromXform(&unturned_place, &boards->matrices[i]);
    }
    race->boards = boards;
    TaskSetStep(TargetBoardsRun);
}

/*
 * @routine 890BB428 TargetBoardsRun
 * WHAT IT DOES: Lets the boards block the riders and draws them in the four views.
 * HOW: Each is a post of radius 0x180000 and height 0x300000.
 * Entry: the task. Exit: nothing.
 */
void TargetBoardsRun(Boards *boards) {
    s32 i;

    for (i = 0; i < boards->count; i++) {
        TouchHitByPost(&boards->places[i].at, 0x180000, 0x300000);
    }
    for (i = 0; i < 4; i++) {
        DrawAdd(i, 4, TargetBoardsDraw, boards);
    }
}

/*
 * @routine 890BB4B8 TargetBoardsEnd
 * WHAT IT DOES: Ends the boards.
 * HOW: Takes them from the race and gives their memory back.
 * Entry: the task. Exit: nothing.
 */
void TargetBoardsEnd(Boards *boards) {
    Race *race;

    race = SceneMemory();
    race->boards = NULL;
    boards->matrices = BlockFree(boards->matrices);
    boards->sheet = BlockFree(boards->sheet);
    boards->file = BlockFree(boards->file);
}

/*
 * @routine 890BB504 TargetBoardsHitTest
 * WHAT IT DOES: Tells whether a shot hits a board, and counts it when it is the first hit.
 * HOW: The middle of a board is 0x180000 above its place. A box is tried before the distance.
 * Entry: the shot's place, its radius. Exit: 0 for no hit, 1 for a board hit for the first time, 2 for one that was hit before.
 */
s32 TargetBoardsHitTest(Vec3i *at, s32 radius) {
    Race *race;
    Boards *boards;
    Vec3i away;
    s32 reach;
    s32 i;

    race = SceneMemory();
    boards = race->boards;
    if (boards == NULL) {
        return 0;
    }
    reach = radius + 0x140000;
    for (i = 0; i < boards->count; i++) {
        away = *at;
        away.x -= boards->places[i].at.x;
        away.y -= boards->places[i].at.y + 0x180000;
        away.z -= boards->places[i].at.z;
        if (-reach < away.x && away.x < reach && -reach < away.y && away.y < reach && -reach < away.z && away.z < reach) {
            if (LengthOfLine(away.x, away.y, away.z) < reach) {
                if (boards->places[i].state == 0) {
                    boards->places[i].state = 1;
                    race->boards_hit++;
                    VoiceWhenFreeFourth(race->riders);
                    return 1;
                }
                return 2;
            }
        }
    }
    return 0;
}

/*
 * @routine 890BB690 TargetBoardsDraw
 * WHAT IT DOES: Draws the boards that can be seen.
 * HOW: A picture and its palette are loaded only when they differ from the last board's.
 * Entry: the task. Exit: nothing.
 */
void TargetBoardsDraw(Boards *boards) {
    Picture picture;
    s32 last;
    s32 i;

    last = -1;
    gSPDisplayList(draw_list_end++, picture_setup);
    drawn_last = -1;
    for (i = 0; i < boards->count; i++) {
        if (PlaceTooFar(&boards->places[i].at) == 0) {
            if (last != boards->places[i].state) {
                last = boards->places[i].state;
                SheetFindPicture(boards->sheet, last, &picture);
                gDPLoadTextureBlock_4b(draw_list_end++, picture.dots, G_IM_FMT_CI, picture.width, picture.height, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
                gDPLoadTLUT_pal16(draw_list_end++, 0, picture.palette);
            }
            gSPMatrix(draw_list_end++, &boards->matrices[i], G_MTX_LOAD);
            gSPMatrix(draw_list_end++, view_turn_matrix, G_MTX_MUL);
            gSPVertex(draw_list_end++, boards->corners, 4, 0);
            gSP2Triangles(draw_list_end++, 0, 3, 2, 2, 1, 0);
        }
    }
}

/*
 * @routine 890BBA50 TargetBoardsMake
 * WHAT IT DOES: Makes the boards of the shooting course.
 * HOW: Makes their task and leaves it a number nothing here reads.
 * Entry: the number. Exit: nothing.
 */
void TargetBoardsMake(s16 kind) {
    Boards *boards;

    boards = TaskStart(TargetBoardsLoad, 0, 0, 0x32);
    if (boards != NULL) {
        boards->kind = kind;
    }
}
