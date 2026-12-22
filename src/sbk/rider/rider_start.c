/* Setting the riders up for a race: their strengths, where each stands, and
 * what the ending scenes change. */
#include "sbk.h"

/* A row of strengths; the character's and the board's are added up. */
typedef struct RiderStats {
    s16 top_speed;
    s16 gravity;
    s16 air_gravity;
    s16 steering;
    s16 grip;
    s16 turn_sharp;
    s16 turn_wide;
    s16 friction;
    s16 back_friction;
} RiderStats; /* 0x12 */

typedef struct StartPlace {
    Vec3i place;
    s16 path;
    s16 heading;
} StartPlace; /* 0x10 */

extern RiderStats board_strengths[];   /* boards */
extern RiderStats character_strengths[];   /* characters */
extern RiderStats board_strengths_staged[];   /* boards, in the staged scenes */
extern RiderStats character_strengths_staged[];   /* characters, in the staged scenes */
extern StartPlace staged_places[11][4];
extern u8 menu_mode;
extern s16 course;
extern s8 rider_count;
extern u8 replay_on;
extern u8 opening_scene_on;
extern u8 lesson_tried;
extern u8 lesson_shown;
extern u8 skill_game;

s32 RandomDraw(void);
void OverheadMarkAwait(Object *o);
void BoardReverseInit(Object *o);
void CameraSetMode(u16 view, u16 mode);
Object *ObjectMakeWithArg();
Object *ObjectMakeRawWithArg();
s32 GroundCellFind(s32 path, s32 x, s32 z);
s32 GroundHeight(s32 path, s32 x, s32 z);
void RiderMotionStart(Player *p, s32 animation);
void RiderJointsInit(Player *p);
void RiderSetUp(Player *p);

/*
 * @routine 8008BEB0 RidersSetUp
 * WHAT IT DOES: Numbers the four riders and sets up those that take part.
 * HOW: A rider takes part when its takes_part is set.
 * Entry: nothing. Exit: nothing.
 */
void RidersSetUp(void) {
    riders[0].number = 0;
    riders[1].number = 1;
    riders[2].number = 2;
    riders[3].number = 3;
    if (riders[0].takes_part != 0) {
        RiderSetUp(&riders[0]);
    }
    if (riders[1].takes_part != 0) {
        RiderSetUp(&riders[1]);
    }
    if (riders[2].takes_part != 0) {
        RiderSetUp(&riders[2]);
    }
    if (riders[3].takes_part != 0) {
        RiderSetUp(&riders[3]);
    }
}

/*
 * @routine 8008BF5C RiderSetStrengths
 * WHAT IT DOES: Works out a rider's strengths from its character and its board.
 * HOW: Adds the character's row to the board's row and scales each sum. The
 *   staged scenes have tables of their own.
 * Entry: the rider. Exit: top_speed_own to friction_back and speed_limit.
 */
void RiderSetStrengths(Player *p) {
    RiderStats *board;
    RiderStats *character;

    if (opening_scene_on != 0 || lesson_shown != 0) {
        board = board_strengths_staged;
        character = character_strengths_staged;
    } else {
        board = board_strengths;
        character = character_strengths;
    }
    p->top_speed_own = (board[p->board].top_speed + character[p->character].top_speed) * 0x100;
    p->speed_limit = p->top_speed_own;
    p->gravity = (board[p->board].gravity + character[p->character].gravity) * 0x10;
    p->air_gravity = (board[p->board].air_gravity + character[p->character].air_gravity) * 0x10;
    p->steering = board[p->board].steering + character[p->character].steering;
    p->friction_across = (board[p->board].grip + character[p->character].grip) * 0x10;
    p->turn_circle_sharp = (board[p->board].turn_sharp + character[p->character].turn_sharp) * 0x10;
    p->turn_circle_wide = (board[p->board].turn_wide + character[p->character].turn_wide) * 0x10;
    p->friction_ahead = (board[p->board].friction + character[p->character].friction) * 0x10;
    p->friction_back = (board[p->board].back_friction + character[p->character].back_friction) * 0x10;
}

/*
 * @routine 8008C098 RiderSetUp
 * WHAT IT DOES: Sets one rider up: clears its record, puts it on the start line
 *   or at its place in a staged scene, and gives it the shots and items the
 *   mode starts with.
 * HOW: Clears everything after the first 0x1C bytes. lesson_tried picks a staged
 *   place with its own heading and path, lesson_shown a demonstration: what the
 *   rider holds, then its place from a table. Then finds the path piece and the
 *   ground's height there, and starts the objects that go with the rider.
 * Entry: the rider. Exit: nothing.
 */
void RiderSetUp(Player *p) {
    u8 *clear;
    u32 size;
    u32 i;

    clear = (u8 *)&p->pos;
    size = (u8 *)(p + 1) - clear;
    for (i = 0; i < size; i++) { clear[i] = 0; }
    p->board_sound_pitch = 0.0f;
    RiderJointsInit(p);
    RiderMotionStart(p, 1);
    if (rider_count == 4) {
        switch (p->number) {
        case 0:
            p->pos.x = -0xC0000;
            break;
        case 1:
            p->pos.x = 0xC0000;
            break;
        case 2:
            p->pos.x = -0x240000;
            break;
        case 3:
            p->pos.x = 0x240000;
            break;
        }
    }
    p->pos.z = -0x200000;
    p->last_pos = p->pos;
    p->stance_height = 0x40000;
    p->width = 0x80000;
    p->height = 0xE0000;
    RiderSetStrengths(p);
    if (p->by_computer != 0) {
        p->friction_across = 0x10000;
    }
    if (p->by_computer != 0 && p->character == 5) {
        p->friction_across = 0xC0000;
    }
    if (menu_mode == 2) {
        p->item = 1;
    }
    if (p->by_computer == 0) {
        p->start_boost_time = 6;
    }
    if (menu_mode == 1 && skill_game == 1) {
        p->shots_left = 10;
    }
    if (course == 9) {
        p->pos.z = 0xFF430000;
    }
    p->body_height = 0xC0000;
    if (p->by_computer == 0 && p->is_ghost == 0 && replay_on == 0 && p->friction_ahead != p->friction_back) {
        ObjectMakeRawWithArg(BoardReverseInit, 0, 0x64, p->number);
    }
    if (opening_scene_on == 1) {
        if (p->number == 0) {
            p->shot = 3;
            p->shot_count = 3;
        } else {
            p->shot = 5;
            p->shot_count = 3;
        }
        p->item = 1;
    }
    switch (lesson_tried) {
    case 1:
        p->heading = 0x57E;
        p->pos.x = 0xDB870B2D;
        p->pos.z = 0xE72C26D8;
        p->path_piece = 0x34;
        break;
    case 2:
    case 3:
    case 4:
    case 5:
        p->heading = 0xFD5;
        p->pos.x = 0xAE2B01F4;
        p->pos.z = 0xD6C4D18A;
        p->path_piece = 0x96;
        break;
    case 6:
        p->heading = 0x993;
        p->pos.x = 0xC183C5F9;
        p->pos.z = 0xCE51B844;
        p->path_piece = 0xAE;
        break;
    case 7:
    case 8:
        switch (p->number) {
        case 0:
            p->heading = 0xF7D;
            p->pos.x = 0x008FC2BA;
            p->pos.z = 0xFC4A83D8;
            p->path_piece = 4;
            break;
        case 2:
            p->heading = 0x102;
            p->pos.x = 0x012FA8E0;
            p->pos.z = 0xF9850FD2;
            p->path_piece = 8;
            break;
        case 3:
            p->heading = 0x8F;
            p->pos.x = 0x00C2C658;
            p->pos.z = 0xFA155B82;
            p->path_piece = 7;
            break;
        case 1:
            p->heading = 0x8F;
            p->pos.x = 0x017C2FC4;
            p->pos.z = 0xFA1B250E;
            p->path_piece = 7;
            break;
        }
        break;
    case 9:
        p->heading = 0x235;
        p->pos.x = 0xFEAFF7CD;
        p->pos.z = 0xF62C899D;
        p->path_piece = 0xE;
        break;
    }
    switch (lesson_shown) {
    case 1:
        p->shot = 1;
        p->shot_count = 3;
        break;
    case 2:
        p->shot = 2;
        p->shot_count = 3;
        break;
    case 3:
        p->shot = 3;
        p->shot_count = 3;
        break;
    case 4:
        p->shot = 4;
        p->shot_count = 3;
        break;
    case 5:
        p->shot = 5;
        p->shot_count = 3;
        break;
    case 6:
        p->item = 1;
        break;
    case 7:
        p->item = 2;
        break;
    case 8:
        p->item = 3;
        break;
    case 9:
        p->item = 4;
        break;
    case 10:
        p->item = 5;
        if (p->number != 0) {
            p->coins = 5000;
        }
        break;
    case 11:
        p->item = 6;
        if (p->number == 2) {
            p->item = 3;
        }
        p->shot = 1;
        p->shot_count = 3;
        break;
    }
    if (lesson_shown != 0) {
        p->pos = staged_places[0][(lesson_shown - 1) * 4 + p->number].place;
        p->heading = staged_places[0][(lesson_shown - 1) * 4 + p->number].heading;
        p->path_piece = staged_places[0][(lesson_shown - 1) * 4 + p->number].path;
    }
    p->path_piece = GroundCellFind(p->path_piece, p->pos.x, p->pos.z);
    p->pos.y = GroundHeight(p->path_piece, p->pos.x, p->pos.z);
    if (opening_scene_on == 0) {
        p->pos.y += 0x40000;
    }
    p->last_pos = p->pos;
    p->rider_random_place = RandomDraw();
    CameraSetMode(p->number, 1);
    if (opening_scene_on == 0 && menu_mode == 0) {
        ObjectMakeWithArg(OverheadMarkAwait, 0, 1, p->number);
    }
}
