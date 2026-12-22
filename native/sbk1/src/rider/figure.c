/* The riders' figures outside a race: a figure is a rider's fourteen parts
 * hung on one another, moved by the motions of one shared file. Each stands in
 * a memory block of its own and is known by its index, 0 to 5. */
#include <stdlib.h>
#include "figure.h"

#define PARTS FIGURE_PARTS
#define DRAWN_PARTS 13
#define ONE 4096
#define HALF_TURN 0x800
#define JOIN_PLACE (0x200 << 11) /* two motions join when no part jumps farther than this */
#define JOIN_TURN 0x200          /* nor turns farther */

/* Blocks, as places in loaded_blocks. */
#define FIGURE_BLOCK 0x2D   /* the figure itself, one for each index */
#define MODEL_BLOCK 0x33    /* the rider's model */
#define PICTURE_BLOCK 0x39  /* the pictures on it */
#define MOTION_BLOCK 0x3F   /* the motions */

extern Gfx *figure_part_lists[][DRAWN_PARTS]; /* the parts' display lists, by rider */
extern s16 *figure_standing_poses[];              /* the riders' standing poses */
extern u8 view_number;

/*
 * @routine 80041CC0 FigureLoadMotions
 * WHAT IT DOES: Loads one file of motions for the figures.
 * HOW: Puts it in the block the motions are read from.
 * Entry: nothing. Exit: nothing.
 */
void FigureLoadMotions(void) {
    FileLoad(FILE_ENDING_MOTIONS, MOTION_BLOCK);
}

/*
 * @routine 80041CF0 FigureLoadOtherMotions
 * WHAT IT DOES: Loads the other file of motions for the figures.
 * HOW: Puts it in the block the motions are read from.
 * Entry: nothing. Exit: nothing.
 */
void FigureLoadOtherMotions(void) {
    FileLoad(FILE_FIGURE_MOTIONS, MOTION_BLOCK);
}

#define FIGURES 6           /* the blocks from FIGURE_BLOCK to MODEL_BLOCK */

static Part part_whole[FIGURES][PARTS];     /* each figure's pose before its half step */

/*
 * WHAT IT DOES: Puts a figure back into the pose the frame began with.
 * HOW: Only when it took the first half of a step and the frame's second tick did not
 *   take the rest: another motion was begun, or it is only shown.
 * Entry: the figure. Exit: nothing.
 */
static void FigureStepUndone(Figure *figure) {
    s32 i;

    if (tick_hz != 30 && TICK_LAST && figure->halves != 0) {
        figure->halves = 0;
        for (i = 0; i < PARTS; i++) {
            figure->part[i] = part_whole[figure->index][i];
        }
    }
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

    FileLoad(FILE_RIDER_0_MODEL + rider, index + MODEL_BLOCK);
    FileLoad(FILE_RIDER_0_PICTURES + rider, index + PICTURE_BLOCK);
    loaded_blocks[index + FIGURE_BLOCK] = MemoryTake(sizeof(Figure));
    figure = MemoryAddress(loaded_blocks[index + FIGURE_BLOCK]);
    figure->index = index;
    figure->rider = rider;
    if (tick_hz != 30) {
        figure->halves = 0;
    }
    FigureAssemble(figure);
}

/*
 * @routine 80041DD4 FigureStartMotion
 * WHAT IT DOES: Starts a motion on a figure.
 * HOW: The motion file begins with a table of where each motion lies, counted in
 *   halfwords and two halfwords each, the high one first. A motion begins with its number of frames; one is added to the
 *   frames left for the step that comes before the first frame is taken.
 * Entry: index, which figure; motion, its number. Exit: nothing.
 */
void FigureStartMotion(s32 index, s32 motion) {
    const MotionFile *file;
    const s16 *data;
    Figure *figure;
    s32 frames;

    file = MemoryAddress(loaded_blocks[MOTION_BLOCK]);
    data = file->data + ((file->data[motion * 2] << 16) | (u16)file->data[motion * 2 + 1]);
    figure = MemoryAddress(loaded_blocks[index + FIGURE_BLOCK]);
    FigureStepUndone(figure);
    frames = *data;
    data++;
    figure->left = frames;
    figure->motion = data;
    figure->left++;
    figure->frame = data;
    figure->frames = frames;
    if (tick_hz != 30) {
        figure->halves = 0;
    }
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
    const s16 *data;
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
 * WHAT IT DOES: How far it is from one angle to another, the shorter way.
 */
static s32 TurnBetween(s32 from, s32 to) {
    return ((to - from + HALF_TURN) & (ONE - 1)) - HALF_TURN;
}

/*
 * WHAT IT DOES: The way from a part's turn to its next one, axis by axis.
 * HOW: The same turn can be written in two ways, the second with half a turn more
 *   about x and z and y mirrored, and a motion goes from one to the other as it
 *   likes. The nearer one is taken: the mean of the other two would be no turn
 *   between them.
 * Entry: the part, the next frame's three angles; way, for the result. Exit: nothing.
 */
static void PartTurnWay(const Part *part, const s16 *next, s32 *way) {
    s32 other[3];
    s32 i;

    way[0] = TurnBetween(part->rx, next[0]);
    way[1] = TurnBetween(part->ry, next[1]);
    way[2] = TurnBetween(part->rz, next[2]);
    other[0] = TurnBetween(part->rx, next[0] + HALF_TURN);
    other[1] = TurnBetween(part->ry, HALF_TURN - next[1]);
    other[2] = TurnBetween(part->rz, next[2] + HALF_TURN);
    if (abs(other[0]) + abs(other[1]) + abs(other[2]) < abs(way[0]) + abs(way[1]) + abs(way[2])) {
        for (i = 0; i < 3; i++) {
            way[i] = other[i];
        }
    }
}

/*
 * WHAT IT DOES: Whether a frame goes on from the pose a figure is in.
 * HOW: No part may jump or turn far. Asked only where a motion begins, or begins
 *   again: there it may be a cut.
 * Entry: the figure, the frame. Exit: 1 when it does, or 0.
 */
static s32 FigureJoins(const Figure *figure, const s16 *next) {
    const Part *part;
    s32 way[3];
    s32 i;

    for (i = 0; i < PARTS; i++) {
        part = &figure->part[i];
        if (abs((next[i * 3] << 11) - part->x) > JOIN_PLACE || abs((next[i * 3 + 1] << 11) - part->y) > JOIN_PLACE
            || abs((next[i * 3 + 2] << 11) - part->z) > JOIN_PLACE) {
            return 0;
        }
        PartTurnWay(part, &next[(PARTS + i) * 3], way);
        if (abs(way[0]) > JOIN_TURN || abs(way[1]) > JOIN_TURN || abs(way[2]) > JOIN_TURN) {
            return 0;
        }
    }
    return 1;
}

/*
 * WHAT IT DOES: Poses a figure for the first of a frame's two ticks.
 * HOW: Half the way to the frame that the second tick takes; over a cut it stays as
 *   it is. Moved a second time in the same tick, at double speed, it is that frame
 *   itself. Nothing of the motion is used up.
 * Entry: the figure, the coming frame; begins, 1 when that is the motion's first.
 *   Exit: nothing.
 */
static void FigureHalfFrame(Figure *figure, const s16 *next, s32 begins) {
    const s16 *frame;
    Part *part;
    s32 way[3];
    s32 i;

    if (figure->halves == 0) {
        for (i = 0; i < PARTS; i++) {
            part_whole[figure->index][i] = figure->part[i];
        }
    }
    figure->halves++;
    if (figure->halves > 1) {
        frame = figure->frame;
        figure->frame = next;
        FigureNextFrame(figure);
        figure->frame = frame;
        return;
    }
    if (begins && !FigureJoins(figure, next)) {
        return;
    }
    for (i = 0; i < PARTS; i++) {
        part = &figure->part[i];
        PartTurnWay(part, &next[(PARTS + i) * 3], way);
        part->x += ((next[i * 3] << 11) - part->x) / 2;
        part->y += ((next[i * 3 + 1] << 11) - part->y) / 2;
        part->z += ((next[i * 3 + 2] << 11) - part->z) / 2;
        part->rx += way[0] / 2;
        part->ry += way[1] / 2;
        part->rz += way[2] / 2;
    }
}

/*
 * WHAT IT DOES: Whether a motion played once goes on in this frame.
 * HOW: For what moves only while the motion runs, asked after FigurePlayOnce. That
 *   returns 0 in the first tick of the frame that ends the motion; here that tick
 *   counts to the end already, so both halves of a step are taken or none.
 * Entry: index, which figure. Exit: 1 when it goes on, 0 when it is at its end.
 */
s32 FigurePlaying(s32 index) {
    Figure *figure;

    figure = MemoryAddress(loaded_blocks[index + FIGURE_BLOCK]);
    if (!TICK_LAST) {
        return figure->left > 2;
    }
    return figure->left != 1;
}

/*
 * @routine 80041FB4 FigurePlayOnce
 * WHAT IT DOES: Moves a figure one frame on, in two ticks, and stops at the motion's
 *   end.
 * HOW: With one frame left nothing moves any more; otherwise takes the next, in the
 *   frame's second tick. The first tick only poses it half way there.
 * Entry: index, which figure. Exit: 1 when the motion is at its end, or 0.
 */
s32 FigurePlayOnce(s32 index) {
    Figure *figure;

    figure = MemoryAddress(loaded_blocks[index + FIGURE_BLOCK]);
    if (figure->left != 1) {
        if (!TICK_LAST) {
            FigureHalfFrame(figure, figure->frame, figure->left > figure->frames);
            return 0;
        }
        if (tick_hz != 30) {
            figure->halves = 0;
        }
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
 * WHAT IT DOES: Moves a figure one frame on, in two ticks, and begins the motion again
 *   at its end.
 * HOW: When no frame is left goes back to the first, then takes the next frame, in
 *   the frame's second tick. The first tick only poses it half way there.
 * Entry: index, which figure. Exit: nothing.
 */
void FigurePlayLoop(s32 index) {
    Figure *figure;

    figure = MemoryAddress(loaded_blocks[index + FIGURE_BLOCK]);
    if (!TICK_LAST) {
        if (figure->left <= 1) {
            FigureHalfFrame(figure, figure->motion, 1);
        } else {
            FigureHalfFrame(figure, figure->frame, figure->left > figure->frames);
        }
        return;
    }
    if (tick_hz != 30) {
        figure->halves = 0;
    }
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
    Xform whole;
    s16 turn[PARTS][3][3];
    Part *part;
    Xform *place;
    s32 i;
    s32 j;
    s32 k;
    s32 sin_x;
    s32 cos_x;
    s32 sin_y;
    s32 cos_y;
    s32 sin_z;
    s32 cos_z;

    FigureStepUndone(figure);
    for (i = 0; i < PARTS; i++) {
        part = &figure->part[i];
        sin_x = Sine(part->rx);
        cos_x = Cosine(part->rx);
        sin_y = Sine(part->ry);
        cos_y = Cosine(part->ry);
        sin_z = Sine(part->rz);
        cos_z = Cosine(part->rz);
        turn[i][0][0] = cos_y * cos_z / ONE;
        turn[i][0][1] = cos_y * sin_z / ONE;
        turn[i][0][2] = -sin_y;
        turn[i][1][0] = sin_x * sin_y / ONE * cos_z / ONE + cos_x * -sin_z / ONE;
        turn[i][1][1] = sin_x * sin_y / ONE * sin_z / ONE + cos_x * cos_z / ONE;
        turn[i][1][2] = sin_x * cos_y / ONE;
        turn[i][2][0] = cos_x * sin_y / ONE * cos_z / ONE + sin_x * sin_z / ONE;
        turn[i][2][1] = cos_x * sin_y / ONE * sin_z / ONE + -sin_x * cos_z / ONE;
        turn[i][2][2] = cos_x * cos_y / ONE;
    }
    TurnZXY(&whole, figure->rx, figure->ry, figure->rz);
    for (i = 0; i < PARTS; i++) {
        for (j = 0; j < 3; j++) {
            for (k = 0; k < 3; k++) {
                figure->place[i].m[j][k] = (turn[i][j][0] * whole.m[0][k] + turn[i][j][1] * whole.m[1][k] + turn[i][j][2] * whole.m[2][k]) / ONE;
            }
        }
    }
    for (i = 0; i < PARTS; i++) {
        part = &figure->part[i];
        place = &figure->place[i];
        place->x = (s32)(((s64)whole.m[0][0] * part->x + (s64)whole.m[1][0] * part->y + (s64)whole.m[2][0] * part->z) / ONE) + figure->x;
        place->y = (s32)(((s64)whole.m[0][1] * part->x + (s64)whole.m[1][1] * part->y + (s64)whole.m[2][1] * part->z) / ONE) + figure->y;
        place->z = (s32)(((s64)whole.m[0][2] * part->x + (s64)whole.m[1][2] * part->y + (s64)whole.m[2][2] * part->z) / ONE) + figure->z;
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
 * HOW: Only in the figure's own view. Draws parts 1 to 13, each under its own
 *   matrix; part 0 is the board and stays out. A part is left out when no matrix is to be had.
 * Entry: the figure. Exit: gfx_next is moved past the commands.
 */
void FigureDraw(Figure *figure) {
    Mtx *matrix;
    s32 i;

    if (figure->view == view_number) {
        gDPPipeSync(gfx_next++);
        for (i = 1; i < PARTS; i++) {
            matrix = MatrixMake(&figure->place[i]);
            if (matrix != NULL) {
                gSPMatrix(gfx_next++, matrix, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
                gSPDisplayList(gfx_next++, figure_part_lists[figure->rider][i - 1]);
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
void FigureDrawOnBoard(Figure *figure) {
    Mtx *matrix;
    s32 i;

    if (figure->view == view_number) {
        matrix = MatrixMake(&figure->place[0]);
        if (matrix != NULL) {
            BoardDraw(matrix, figure->board, figure->design);
        }
        gDPPipeSync(gfx_next++);
        for (i = 1; i < PARTS; i++) {
            matrix = MatrixMake(&figure->place[i]);
            if (matrix != NULL) {
                gSPMatrix(gfx_next++, matrix, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
                gSPDisplayList(gfx_next++, figure_part_lists[figure->rider][i - 1]);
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
