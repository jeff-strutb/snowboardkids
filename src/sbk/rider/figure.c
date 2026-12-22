/* The riders' figures outside a race: a figure is a rider's fourteen parts
 * hung on one another, moved by the motions of one shared file. Each stands in
 * a memory block of its own and is known by its index, 0 to 5. */
#include "sbk.h"

#define PARTS 14
#define DRAWN_PARTS 13
#define ONE 4096

/* Blocks, as places in loaded_blocks. */
#define FIGURE_BLOCK 0x2D   /* the figure itself, one for each index */
#define MODEL_BLOCK 0x33    /* the rider's model */
#define PICTURE_BLOCK 0x39  /* the pictures on it */
#define MOTION_BLOCK 0x3F   /* the motions */

typedef struct Part {
    s8 parent; /* the part it hangs on, -1 for none */
    s8 pad01;
    s16 rx, ry, rz;
    s32 x, y, z;
} Part; /* 0x14 */

typedef struct Place {
    s16 m[3][3];
    s32 pos[3];
} Place; /* 0x20 */

typedef struct Figure {
    u16 index;
    u16 rider;
    s16 board;       /* 0x04 which board, when it is drawn with one */
    s16 design;      /* 0x06 which design is on the board */
    u16 view;        /* 0x08 the view it is drawn in */
    u16 pad0A;
    s16 *motion;     /* 0x0C the motion's first frame */
    s16 *frame;      /* 0x10 its next frame */
    s16 left;        /* 0x14 frames left of it */
    s16 frames;      /* 0x16 frames in it */
    s32 pad18;
    Part part[PARTS]; /* 0x01C */
    s32 x, y, z;      /* 0x134 where the figure stands */
    s16 rx, ry, rz;   /* 0x140 how it is turned */
    s16 pad146;
    Place place[PARTS]; /* 0x148 the parts turned and placed for drawing */
} Figure; /* 0x308 */

extern u8 figure_motions_file[];
extern u8 course_0_ground_file[];
extern u8 ending_motions_file[];
extern u8 ending_sprites_file[];

extern Gfx *figure_part_lists[][DRAWN_PARTS]; /* the parts' display lists, by rider */
extern s16 *figure_standing_poses[];              /* the riders' standing poses */
extern u8 *rider_model_rom_files[12];             /* the riders' models in the ROM: a start and an end each */
extern u8 *rider_picture_rom_files[12];             /* and their pictures */
extern s16 loaded_blocks[];
extern Gfx *gfx_next;
extern void *scene_draw_list_2;
extern u8 view_number;

void FigureNextFrame(Figure *figure);
void FigureAssemble(Figure *figure);
void FileLoadPacked(u8 *start, u8 *end, s32 slot);
void FileLoad(u8 *start, u8 *end, s32 slot);
s32 MemoryTake(u32 size);
void *MemoryAddress(s32 block);
void DrawQueueAdd(void *list, void (*draw)(Figure *), Figure *figure);
Mtx *MatrixMake(Place *place);
void BoardDraw(Mtx *matrix, s32 board, s32 design);
s32 Sine(s32 angle);
s32 Cosine(s32 angle);
void TurnZXY(Place *place, s16 rx, s16 ry, s16 rz);

/*
 * @routine 80041CC0 FigureLoadMotions
 * WHAT IT DOES: Loads one file of motions for the figures.
 * HOW: Unpacks ROM 0x5E34A0 into the block the motions are read from.
 * Entry: nothing. Exit: nothing.
 */
void FigureLoadMotions(void) {
    FileLoadPacked(ending_motions_file, ending_sprites_file, MOTION_BLOCK);
}

/*
 * @routine 80041CF0 FigureLoadOtherMotions
 * WHAT IT DOES: Loads the other file of motions for the figures.
 * HOW: Unpacks ROM 0x215BE0 into the block the motions are read from.
 * Entry: nothing. Exit: nothing.
 */
void FigureLoadOtherMotions(void) {
    FileLoadPacked(figure_motions_file, course_0_ground_file, MOTION_BLOCK);
}

/*
 * @routine 80041D20 FigureInit
 * WHAT IT DOES: Makes a figure of a rider.
 * HOW: Loads the rider's model and pictures, takes a block for the figure and puts
 *   it into the standing pose.
 * Entry: index, which figure; rider, who it is. Exit: nothing.
 */
void FigureInit(s32 index, s32 rider) {
    Figure *figure;

    FileLoad(rider_model_rom_files[rider * 2], rider_model_rom_files[rider * 2 + 1], index + MODEL_BLOCK);
    FileLoadPacked(rider_picture_rom_files[rider * 2], rider_picture_rom_files[rider * 2 + 1], index + PICTURE_BLOCK);
    loaded_blocks[index + FIGURE_BLOCK] = MemoryTake(sizeof(Figure));
    figure = MemoryAddress(loaded_blocks[index + FIGURE_BLOCK]);
    figure->index = index;
    figure->rider = rider;
    FigureAssemble(figure);
}

/*
 * @routine 80041DD4 FigureStartMotion
 * WHAT IT DOES: Starts a motion on a figure.
 * HOW: The motion file begins with a table of where each motion lies, counted in
 *   halfwords. A motion begins with its number of frames; one is added to the
 *   frames left for the step that comes before the first frame is taken.
 * Entry: index, which figure; motion, its number. Exit: nothing.
 */
void FigureStartMotion(s32 index, s32 motion) {
    s32 *table;
    s16 *data;
    Figure *figure;
    s32 frames;

    table = MemoryAddress(loaded_blocks[MOTION_BLOCK]);
    data = (s16 *)table + table[motion];
    figure = MemoryAddress(loaded_blocks[index + FIGURE_BLOCK]);
    frames = *data;
    data++;
    figure->left = frames;
    figure->motion = data;
    figure->left++;
    figure->frame = data;
    figure->frames = frames;
}

/*
 * @routine 80041E60 FigureFind
 * WHAT IT DOES: Finds a figure's record.
 * HOW: The address of its memory block.
 * Entry: index, which figure. Exit: the figure.
 */
Figure *FigureFind(s32 index) {
    return MemoryAddress(loaded_blocks[index + FIGURE_BLOCK]);
}

/*
 * @routine 80041E90 FigureNextFrame
 * WHAT IT DOES: Takes the next frame of a figure's motion.
 * HOW: A frame is the fourteen parts' places, then their fourteen turns, three
 *   halfwords each; the places are kept 2048 times as large.
 * Entry: the figure. Exit: nothing.
 */
void FigureNextFrame(Figure *figure) {
    s16 *data;
    s32 i;

    data = figure->frame;
    for (i = 0; i < PARTS; i++) {
        figure->part[i].x = data[0] << 11;
        figure->part[i].y = data[1] << 11;
        figure->part[i].z = data[2] << 11;
        data += 3;
    }
    for (i = 0; i < PARTS; i++) {
        figure->part[i].rx = data[0];
        figure->part[i].ry = data[1];
        figure->part[i].rz = data[2];
        data += 3;
    }
    figure->frame = data;
}

/*
 * @routine 80041FB4 FigurePlayOnce
 * WHAT IT DOES: Moves a figure one frame on and stops at the motion's end.
 * HOW: With one frame left nothing moves any more; otherwise takes the next.
 * Entry: index, which figure. Exit: 1 when the motion is at its end, or 0.
 */
s32 FigurePlayOnce(s32 index) {
    s32 unused;
    s32 unused2;
    Figure *figure;

    figure = MemoryAddress(loaded_blocks[index + FIGURE_BLOCK]);
    if (figure->left != 1) {
        figure->left--;
        FigureNextFrame(figure);
        if (figure->left == 1) {
            return 1;
        }
    } else {
        return 1;
    }
    return 0;
}

/*
 * @routine 80042034 FigurePlayLoop
 * WHAT IT DOES: Moves a figure one frame on and begins the motion again at its end.
 * HOW: When no frame is left goes back to the first, then takes the next frame.
 * Entry: index, which figure. Exit: nothing.
 */
void FigurePlayLoop(s32 index) {
    Figure *figure;

    figure = MemoryAddress(loaded_blocks[index + FIGURE_BLOCK]);
    figure->left--;
    if (figure->left <= 0) {
        figure->left = figure->frames;
        figure->frame = figure->motion;
    }
    FigureNextFrame(figure);
}

/*
 * @routine 8004209C FigurePlace
 * WHAT IT DOES: Puts a figure at a place.
 * HOW: Stores the three coordinates.
 * Entry: index, which figure; the place. Exit: nothing.
 */
void FigurePlace(s32 index, s32 x, s32 y, s32 z) {
    Figure *figure;

    figure = MemoryAddress(loaded_blocks[index + FIGURE_BLOCK]);
    figure->x = x;
    figure->y = y;
    figure->z = z;
}

/*
 * @routine 800420FC FigureTurn
 * WHAT IT DOES: Turns a figure.
 * HOW: Stores the three angles.
 * Entry: index, which figure; the angles, 4096 to a turn. Exit: nothing.
 */
void FigureTurn(s32 index, s16 rx, s16 ry, s16 rz) {
    Figure *figure;

    figure = MemoryAddress(loaded_blocks[index + FIGURE_BLOCK]);
    figure->rx = rx;
    figure->ry = ry;
    figure->rz = rz;
}

/*
 * @routine 8004215C FigurePose
 * WHAT IT DOES: Works out where each part of a figure is drawn.
 * HOW: Makes a matrix from each part's three angles and one from the figure's,
 *   multiplies each part's by the figure's, and turns each part's place by the
 *   figure's matrix before adding the figure's place. All in 4.12 fixed point.
 * Entry: the figure. Exit: its place records are set.
 */
void FigurePose(Figure *figure) {
    Place whole;
    Place turn[PARTS];
    Figure *next;
    s32 i;
    s32 j;
    s32 k;
    s32 sin_x;
    s32 cos_x;
    s32 sin_y;
    s32 cos_y;
    s32 sin_z;
    s32 cos_z;

    /* next moves on by one part, so that its first part is each part in turn */
    for (i = 0, next = figure; i != PARTS; i++, next = (Figure *)((s32)next + sizeof(Part))) {
        sin_x = Sine(next->part[0].rx);
        cos_x = Cosine(next->part[0].rx);
        sin_y = Sine(next->part[0].ry);
        cos_y = Cosine(next->part[0].ry);
        sin_z = Sine(next->part[0].rz);
        cos_z = Cosine(next->part[0].rz);
        turn[i].m[0][0] = cos_y * cos_z / ONE;
        turn[i].m[0][1] = cos_y * sin_z / ONE;
        turn[i].m[0][2] = -sin_y;
        turn[i].m[1][0] = sin_x * sin_y / ONE * cos_z / ONE + cos_x * -sin_z / ONE;
        turn[i].m[1][1] = sin_x * sin_y / ONE * sin_z / ONE + cos_x * cos_z / ONE;
        turn[i].m[1][2] = sin_x * cos_y / ONE;
        turn[i].m[2][0] = cos_x * sin_y / ONE * cos_z / ONE + sin_x * sin_z / ONE;
        turn[i].m[2][1] = cos_x * sin_y / ONE * sin_z / ONE + -sin_x * cos_z / ONE;
        turn[i].m[2][2] = cos_x * cos_y / ONE;
    }
    TurnZXY(&whole, figure->rx, figure->ry, figure->rz);
    whole.pos[0] = figure->x;
    whole.pos[1] = figure->y;
    whole.pos[2] = figure->z;
    for (i = 0; i < PARTS; i++) {
        for (j = 0; j < 3; j++) {
            for (k = 0; k < 3; k++) {
                figure->place[i].m[j][k] = (turn[i].m[j][0] * whole.m[0][k] + turn[i].m[j][1] * whole.m[1][k] + turn[i].m[j][2] * whole.m[2][k]) / ONE;
            }
        }
    }
    for (i = 0; i < PARTS; i++) {
        for (j = 0; j < 3; j++) {
            figure->place[i].pos[j] = ((s64)whole.m[0][j] * figure->part[i].x + (s64)whole.m[1][j] * figure->part[i].y + (s64)whole.m[2][j] * figure->part[i].z) / ONE;
            figure->place[i].pos[j] += whole.pos[j];
        }
    }
}

/*
 * @routine 80042564 FigureUnusedFirst
 * WHAT IT DOES: Nothing. Nothing is known to reach it.
 * HOW: Returns.
 * Entry: nothing. Exit: nothing.
 */
void FigureUnusedFirst(void) {
}

/*
 * @routine 8004256C FigureUnusedSecond
 * WHAT IT DOES: Nothing. Nothing is known to reach it.
 * HOW: Returns.
 * Entry: nothing. Exit: nothing.
 */
void FigureUnusedSecond(void) {
}

/*
 * @routine 80042574 FigureDraw
 * WHAT IT DOES: Draws a figure, from the list of things to draw.
 * HOW: Only in the figure's own view. Points segment 2 at the model and 3 at the
 *   pictures, then draws parts 1 to 13, each under its own matrix; part 0 is
 *   the board and stays out. A part is left out when no matrix is to be had.
 * Entry: the figure. Exit: gfx_next is moved past the commands.
 */
void FigureDraw(Object *arg) {
    Figure *figure = (Figure *)arg;
    Mtx *matrix;
    s32 i;

    if (figure->view == view_number) {
        gDPPipeSync(gfx_next++);
        gSPSegment(gfx_next++, 2, MemoryAddress(loaded_blocks[figure->index + MODEL_BLOCK]));
        gSPSegment(gfx_next++, 3, MemoryAddress(loaded_blocks[figure->index + PICTURE_BLOCK]));
        for (i = 1; i < PARTS; i++) {
            matrix = MatrixMake(&figure->place[i]);
            if (matrix != NULL) {
                gSPMatrix(gfx_next++, matrix, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
                gSPDisplayList(gfx_next++, figure_part_lists[0][figure->rider * DRAWN_PARTS + i - 1]);
            }
        }
    }
}

/*
 * @routine 8004270C FigureDrawOnBoard
 * WHAT IT DOES: Draws a figure on its board.
 * HOW: Under part 0's matrix BoardDraw draws the board; the rest is as in
 *   FigureDraw.
 * Entry: the figure. Exit: gfx_next is moved past the commands.
 */
void FigureDrawOnBoard(Object *arg) {
    Figure *figure = (Figure *)arg;
    Mtx *matrix;
    s32 i;

    if (figure->view == view_number) {
        matrix = MatrixMake(&figure->place[0]);
        if (matrix != NULL) {
            BoardDraw(matrix, figure->board, figure->design);
        }
        gDPPipeSync(gfx_next++);
        gSPSegment(gfx_next++, 2, MemoryAddress(loaded_blocks[figure->index + MODEL_BLOCK]));
        gSPSegment(gfx_next++, 3, MemoryAddress(loaded_blocks[figure->index + PICTURE_BLOCK]));
        for (i = 1; i < PARTS; i++) {
            matrix = MatrixMake(&figure->place[i]);
            if (matrix != NULL) {
                gSPMatrix(gfx_next++, matrix, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
                gSPDisplayList(gfx_next++, figure_part_lists[0][figure->rider * DRAWN_PARTS + i - 1]);
            }
        }
    }
}

/*
 * @routine 800428C8 FigureShow
 * WHAT IT DOES: Has a figure drawn this frame, in view 0.
 * HOW: Places its parts and puts FigureDraw on the list scene_draw_list_2.
 * Entry: index, which figure. Exit: nothing.
 */
void FigureShow(s32 index) {
    Figure *figure;

    figure = MemoryAddress(loaded_blocks[index + FIGURE_BLOCK]);
    FigurePose(figure);
    figure->view = 0;
    DrawQueueAdd(&scene_draw_list_2, FigureDraw, figure);
}

/*
 * @routine 80042920 FigureShowOnBoard
 * WHAT IT DOES: Has a figure drawn this frame on a board, in view 0.
 * HOW: As FigureShow, but by FigureDrawOnBoard.
 * Entry: index, which figure; the board; its design. Exit: nothing.
 */
void FigureShowOnBoard(s32 index, s32 board, s32 design) {
    Figure *figure;

    figure = MemoryAddress(loaded_blocks[index + FIGURE_BLOCK]);
    FigurePose(figure);
    figure->view = 0;
    figure->board = board;
    figure->design = design;
    DrawQueueAdd(&scene_draw_list_2, FigureDrawOnBoard, figure);
}

/*
 * @routine 8004298C FigureShowOnBoardAgain
 * WHAT IT DOES: The same as FigureShowOnBoard with one parameter more.
 * HOW: The last parameter is never read.
 * Entry: index, which figure; the board; its design; one unused. Exit: nothing.
 */
void FigureShowOnBoardAgain(s32 index, s32 board, s32 design, s32 unused) {
    Figure *figure;

    figure = MemoryAddress(loaded_blocks[index + FIGURE_BLOCK]);
    FigurePose(figure);
    figure->view = 0;
    figure->board = board;
    figure->design = design;
    DrawQueueAdd(&scene_draw_list_2, FigureDrawOnBoard, figure);
}

/*
 * @routine 80042A00 FigureShowAgain
 * WHAT IT DOES: The same as FigureShow.
 * HOW: The same code a second time.
 * Entry: index, which figure. Exit: nothing.
 */
void FigureShowAgain(s32 index) {
    Figure *figure;

    figure = MemoryAddress(loaded_blocks[index + FIGURE_BLOCK]);
    FigurePose(figure);
    figure->view = 0;
    DrawQueueAdd(&scene_draw_list_2, FigureDraw, figure);
}

/*
 * @routine 80042A58 FigureShowInView
 * WHAT IT DOES: Has a figure drawn this frame in a view of the caller's choice.
 * HOW: As FigureShow.
 * Entry: index, which figure; view, 0 to 3. Exit: nothing.
 */
void FigureShowInView(s32 index, s32 view) {
    Figure *figure;

    figure = MemoryAddress(loaded_blocks[index + FIGURE_BLOCK]);
    FigurePose(figure);
    figure->view = view;
    DrawQueueAdd(&scene_draw_list_2, FigureDraw, figure);
}

/*
 * @routine 80042AB4 FigureAssemble
 * WHAT IT DOES: Puts a figure together: which part hangs on which, and the pose it
 *   stands in.
 * HOW: The fourteen parents are written out; the places come from the rider's list
 *   in figure_standing_poses, with no turns.
 * Entry: the figure, its rider set. Exit: nothing.
 */
void FigureAssemble(Figure *figure) {
    s16 *data;
    s32 i;

    figure->part[0].parent = -1;
    figure->part[1].parent = -1;
    figure->part[2].parent = 1;
    figure->part[3].parent = 2;
    figure->part[4].parent = 1;
    figure->part[5].parent = 4;
    figure->part[6].parent = 1;
    figure->part[7].parent = 6;
    figure->part[8].parent = 6;
    figure->part[9].parent = 8;
    figure->part[10].parent = 6;
    figure->part[11].parent = 10;
    figure->part[12].parent = 3;
    figure->part[13].parent = 5;
    data = figure_standing_poses[figure->rider];
    for (i = 0; i < PARTS; i++) {
        figure->part[i].rx = figure->part[i].ry = figure->part[i].rz = 0;
        figure->part[i].x = data[0] << 16;
        figure->part[i].y = data[1] << 16;
        figure->part[i].z = data[2] << 16;
        data += 3;
    }
}
