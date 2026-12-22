/* The boards that turn in the players' windows on the board menu: the one under
 * the cursor, and the one that takes its place when the cursor moves. */
#include "menu.h"

enum {
    BOARD_ENTER, BOARD_HOLD, BOARD_CHANGE, BOARD_FLASH, BOARD_TAKEN,
    BOARD_DRIVE_OUT, BOARD_OUT, BOARD_STILL, BOARD_RETURN, BOARD_DONE
};
enum { FLOW_LEAVE = 9, FLOW_LEFT = 11 };

#define PLAYERS 4
#define KINDS 3
#define STEP 0x200000
#define TURN_STEP 0x20
#define TURN_MASK 0xFFF
#define CHARACTER_OWN_BOARDS 5

extern u8 board_menu_leave_frames;
extern u8 board_scroll_step[PLAYERS];     /* 0 still, odd while the cursor moves */
extern u16 board_design_tried;             /* the painting to show instead, from 1 */
extern s32 board_list_offset[PLAYERS];    /* how far the boards have to move, up or down */
extern u8 board_list[PLAYERS][4];  /* the boards in the list, by place */
extern u8 player_count;
extern s32 scene_signal;            /* not 0 once the menu is left */
extern MenuFlow *current_task;
extern u8 view_number;              /* the player whose window is drawn */

/*
 * @routine 80023880 BoardModelsDraw
 * WHAT IT DOES: Draws the board under a player's cursor in his window.
 * HOW: Runs once a window. With a single player who tries paintings (board_design_tried is
 *   set) window 1 is player 0's as well. While the list moves it draws the board
 *   that comes in; when it blinks it draws every second frame. The character with
 *   boards of his own has them after the twelve others, in one painting.
 * Entry: the object. Exit: nothing.
 */
void BoardModelsDraw(Object *arg) {
    BoardModels *o = (BoardModels *)arg;
    u16 player;
    Xform at;
    u8 board;
    u8 painting;

    if (board_design_tried != 0 && view_number == 1) {
        player = 0;
    } else {
        player = view_number;
    }
    if ((board_scroll_step[player] == 0 || (board_scroll_step[player] & 1)) && (o->blink[player] == 0 || (FRAMES(o->blink[player]) & 1))) {
        if (board_scroll_step[player] == 1) {
            board = o->shown[player];
        } else {
            board = riders[player].chosen_board;
        }
        if (board >= 12) {
            painting = save_records[player].extras;     /* (the byte after the twelve, as on the console) */
        } else if (save_records[player].boards[board] == -1) {
            painting = 9;
        } else {
            painting = save_records[player].boards[board];
        }
        if (board_design_tried != 0 && view_number == 1) {
            painting = board_design_tried - 1;
        }
        if (riders[view_number].chosen_character == CHARACTER_OWN_BOARDS) {
            painting = 0;
            board = board % KINDS + 12;
        }
        if (riders[view_number].chosen_board >= 9) {
            painting = 0;
        }
        XformJoin(&o->view, &o->model[player], &at);
        o->matrix = MatrixMake(&at);
        if (o->matrix != NULL) {
            BoardDraw(o->matrix, board, painting);
        }
    }
}

/*
 * @routine 80023A68 BoardModelsUpdate
 * WHAT IT DOES: Runs the boards under the cursors: in from the side, turning,
 *   up or down with the list, blinking when chosen, out when the menu ends.
 * HOW: The menu can set a player's state, blink and turn through board_menu; they are
 *   taken over when the state there differs. On a move the board that comes in is
 *   the kind before or after this one; place 3 of the list holds the special board
 *   and 8 stands for the last kind. A blink of 15 frames ends the choice.
 * Entry: the object. Exit: nothing; it frees itself and clears menu_object_b.
 */
void BoardModelsUpdate(Object *arg) {
    BoardModels *o = (BoardModels *)arg;
    Vec3i at;
    s32 i;
    s32 step;

    for (i = 0; i < player_count; i++) {
        if (board_menu.board_state[i] != o->state[i]) {
            o->state[i] = board_menu.board_state[i];
            o->blink[i] = board_menu.board_blink[i];
            o->turn[i] = board_menu.board_turn[i];
            board_menu.board_blink[i] = 0;
            board_menu.board_turn[i] = 0;
        }
        if (scene_signal != 0 && o->state[i] < BOARD_DRIVE_OUT) {
            o->state[i] = BOARD_TAKEN;
            o->turn[i] = 0;
        }
        switch (o->state[i]) {
        case BOARD_ENTER:
            o->place[i].x -= TickStep(STEP);
            if (o->place[i].x <= 0) {
                o->place[i].x = 0;
                o->state[i] = BOARD_HOLD;
            }
            break;
        case BOARD_HOLD:
            if (board_scroll_step[i] & 1) {
                if (board_list_offset[i] < 0) {
                    if (riders[i].board >= 9) {
                        o->shown[i] = 2;
                    } else {
                        o->shown[i] = riders[i].chosen_board % KINDS - 1;
                    }
                } else {
                    o->shown[i] = riders[i].chosen_board % KINDS + 1;
                }
                if (o->shown[i] < 0) {
                    o->shown[i] = 2;
                }
                if (o->shown[i] == 3) {
                    o->shown[i] = board_list[i][3];
                }
                if (o->shown[i] == 8) {
                    o->shown[i] = 2;
                }
                if (board_scroll_step[i] == 3) {
                    o->place[i].y = -board_list_offset[i];
                }
                o->state[i] = BOARD_CHANGE;
            } else if (current_task->flow == FLOW_LEAVE) {
                o->state[i] = BOARD_RETURN;
            }
            break;
        case BOARD_CHANGE:
            step = TickStep(STEP);
            if (board_list_offset[i] < 0) {
                step = -step;
            }
            o->place[i].y += step;
            if (board_list_offset[i] - step == 0) {
                o->state[i] = BOARD_HOLD;
            }
            break;
        case BOARD_FLASH:
            o->blink[i]++;
            if (board_menu_leave_frames != 0) {
                board_menu_leave_frames = TICKS(1);
            }
            if (o->blink[i] == TICKS(0xF)) {
                o->blink[i] = 0;
                o->state[i] = BOARD_TAKEN;
                if (player_count == 1) {
                    riders[0].menu_stage = 3;
                    board_menu_leave_frames = TICKS(0x10);
                }
            }
            break;
        case BOARD_TAKEN:
            if (riders[i].menu_stage == 3) {
                o->state[i] = BOARD_DRIVE_OUT;
            }
            break;
        case BOARD_DRIVE_OUT:
            o->place[i].x += TickStep(STEP);
            if (o->place[i].x == 0x1000000) {
                o->state[i] = BOARD_OUT;
            }
            break;
        case BOARD_OUT:
            riders[i].menu_stage = 4;
            if (i == 2 && player_count == 3) {
                riders[3].menu_stage = 4;
            }
            break;
        case BOARD_STILL:
            if (riders[i].menu_stage == 3) {
                o->state[i] = BOARD_DRIVE_OUT;
            } else if (current_task->flow == FLOW_LEAVE) {
                o->state[i] = BOARD_RETURN;
            }
            break;
        case BOARD_RETURN:
            o->place[i].x += TickStep(STEP);
            if (o->place[i].x == 0xC00000) {
                o->state[i] = BOARD_DONE;
            }
            break;
        case BOARD_DONE:
            break;
        }
        if (o->state[i] && o->state[i] < BOARD_FLASH) {
            o->turn[i] += TickStep(TURN_STEP);
            o->turn[i] &= TURN_MASK;
        }
        TurnY(&o->model[i], o->turn[i]);
        TurnPoint(&o->model[i], &o->place[i], &at);
        o->model[i].x = at.x;
        o->model[i].y = at.y;
        o->model[i].z = at.z;
        board_menu.board_state[i] = o->state[i];
    }
    if (riders[0].menu_stage == 4 || o->state[0] == BOARD_DONE) {
        ObjectFree(arg);
        BoardMenuPartEnded(1);
        menu_object_b = NULL;
    } else {
        DrawQueueAdd(scene_draw_lists, BoardModelsDraw, arg);
    }
}

/*
 * @routine 80024050 BoardModelsInit
 * WHAT IT DOES: Starts the boards under the cursors, all four out at the side.
 * HOW: Sets each player's place and turn and the slant all are seen at.
 * Entry: the object. Exit: nothing.
 */
void BoardModelsInit(Object *arg) {
    BoardModels *o = (BoardModels *)arg;
    Vec3i at;
    s32 i;

    for (i = 0; i < PLAYERS; i++) {
        o->place[i].x = 0xC00000;
        o->place[i].y = 0;
        o->place[i].z = 0;
        o->turn[i] = 0;
        TurnY(&o->model[i], o->turn[i]);
        TurnPoint(&o->model[i], &o->place[i], &at);
        o->model[i].x = at.x;
        o->model[i].y = at.y;
        o->model[i].z = at.z;
        o->state[i] = BOARD_ENTER;
    }
    o->view.x = 0;
    o->view.y = 0;
    o->view.z = 0;
    TurnYX(&o->view, 0x400, 0x280);
    ObjectSetUpdate(arg, BoardModelsUpdate);
}

/*
 * @routine 80024168 BoardNextModelsDraw
 * WHAT IT DOES: Draws the second board of a player's window, the one that is
 *   seen only while the list moves.
 * HOW: As BoardModelsDraw, with the two boards' parts exchanged: this one is on while
 *   board_scroll_step is not 0 and shows the coming board when it is 3.
 * Entry: the object. Exit: nothing.
 */
void BoardNextModelsDraw(Object *arg) {
    BoardModels *o = (BoardModels *)arg;
    u16 player;
    Xform at;
    u8 board;
    u8 painting;

    if (board_design_tried != 0 && view_number == 1) {
        player = 0;
    } else {
        player = view_number;
    }
    if ((board_scroll_step[player] == 2 || (board_scroll_step[player] & 1)) && (o->blink[player] == 0 || (FRAMES(o->blink[player]) & 1))) {
        if (board_scroll_step[player] == 3) {
            board = o->shown[player];
        } else {
            board = riders[player].chosen_board;
        }
        if (board >= 12) {
            painting = save_records[player].extras;     /* (as above) */
        } else if (save_records[player].boards[board] == -1) {
            painting = 9;
        } else {
            painting = save_records[player].boards[board];
        }
        if (board_design_tried != 0 && view_number == 1) {
            painting = board_design_tried - 1;
        }
        if (riders[view_number].chosen_character == CHARACTER_OWN_BOARDS) {
            painting = 0;
            board = board % KINDS + 12;
        }
        if (riders[view_number].chosen_board >= 9) {
            painting = 0;
        }
        XformJoin(&o->view, &o->model[player], &at);
        o->matrix = MatrixMake(&at);
        if (o->matrix != NULL) {
            BoardDraw(o->matrix, board, painting);
        }
    }
}

/*
 * @routine 80024380 BoardNextModelsUpdate
 * WHAT IT DOES: Runs the second boards, in step with BoardModelsUpdate.
 * HOW: The same steps with the second half of board_menu. This one also wears board_list_offset
 *   down as the list moves and steps board_scroll_step on when it stands again, and tells the
 *   flow when it has left.
 * Entry: the object. Exit: nothing; it frees itself and clears menu_object_c.
 */
void BoardNextModelsUpdate(Object *arg) {
    BoardModels *o = (BoardModels *)arg;
    Vec3i at;
    s32 i;
    s32 step;

    for (i = 0; i < player_count; i++) {
        if (board_menu.next_state[i] != o->state[i]) {
            o->state[i] = board_menu.next_state[i];
            o->blink[i] = board_menu.next_blink[i];
            o->turn[i] = board_menu.next_turn[i];
            board_menu.next_blink[i] = 0;
            board_menu.next_turn[i] = 0;
        }
        if (scene_signal != 0 && o->state[i] < BOARD_DRIVE_OUT) {
            o->state[i] = BOARD_TAKEN;
            o->turn[i] = 0;
        }
        switch (o->state[i]) {
        case BOARD_ENTER:
            break;
        case BOARD_HOLD:
            if (board_scroll_step[i] & 1) {
                if (board_list_offset[i] < 0) {
                    if (riders[i].board >= 9) {
                        o->shown[i] = 2;
                    } else {
                        o->shown[i] = riders[i].chosen_board % KINDS - 1;
                    }
                } else {
                    o->shown[i] = riders[i].chosen_board % KINDS + 1;
                }
                if (o->shown[i] < 0) {
                    o->shown[i] = 2;
                }
                if (o->shown[i] == 3) {
                    o->shown[i] = board_list[i][3];
                }
                if (o->shown[i] == 8) {
                    o->shown[i] = 2;
                }
                if (board_scroll_step[i] == 1) {
                    o->place[i].y = -board_list_offset[i];
                }
                o->state[i] = BOARD_CHANGE;
            } else if (current_task->flow == FLOW_LEAVE) {
                o->state[i] = BOARD_RETURN;
            }
            break;
        case BOARD_CHANGE:
            step = TickStep(STEP);
            if (board_list_offset[i] < 0) {
                step = -step;
            }
            o->place[i].y += step;
            board_list_offset[i] -= step;
            if (board_list_offset[i] == 0) {
                o->state[i] = BOARD_HOLD;
                board_scroll_step[i]++;
                board_scroll_step[i] &= 3;
            }
            break;
        case BOARD_FLASH:
            o->blink[i]++;
            if (board_menu_leave_frames != 0) {
                board_menu_leave_frames = TICKS(1);
            }
            if (o->blink[i] == TICKS(0xF)) {
                o->blink[i] = 0;
                o->state[i] = BOARD_TAKEN;
                if (player_count == 1) {
                    riders[0].menu_stage = 3;
                    board_menu_leave_frames = TICKS(0x10);
                }
            }
            break;
        case BOARD_TAKEN:
            if (riders[i].menu_stage == 3) {
                o->state[i] = BOARD_DRIVE_OUT;
            }
            break;
        case BOARD_DRIVE_OUT:
            o->place[i].x += TickStep(STEP);
            if (o->place[i].x == 0x1000000) {
                o->state[i] = BOARD_OUT;
            }
            break;
        case BOARD_OUT:
            riders[i].menu_stage = 4;
            if (i == 2 && player_count == 3) {
                riders[3].menu_stage = 4;
            }
            break;
        case BOARD_STILL:
            if (riders[i].menu_stage == 3) {
                o->state[i] = BOARD_DRIVE_OUT;
            } else if (current_task->flow == FLOW_LEAVE) {
                o->state[i] = BOARD_RETURN;
            }
            break;
        case BOARD_RETURN:
            o->place[i].x += TickStep(STEP);
            if (o->place[i].x == 0xC00000) {
                o->state[i] = BOARD_DONE;
                current_task->flow = FLOW_LEFT;
            }
            break;
        case BOARD_DONE:
            break;
        }
        if (o->state[i] < BOARD_FLASH) {
            o->turn[i] += TickStep(TURN_STEP);
            o->turn[i] &= TURN_MASK;
        }
        TurnY(&o->model[i], o->turn[i]);
        TurnPoint(&o->model[i], &o->place[i], &at);
        o->model[i].x = at.x;
        o->model[i].y = at.y;
        o->model[i].z = at.z;
        board_menu.next_state[i] = o->state[i];
    }
    if (riders[0].menu_stage == 4 || o->state[0] == BOARD_DONE) {
        ObjectFree(arg);
        BoardMenuPartEnded(2);
        menu_object_c = NULL;
    } else {
        DrawQueueAdd(scene_draw_lists, BoardNextModelsDraw, arg);
    }
}

/*
 * @routine 80024968 BoardNextModelsInit
 * WHAT IT DOES: Starts the second boards, one place away from the first.
 * HOW: As BoardModelsInit, but they stand at once and the menu's copy of the states is
 *   set too.
 * Entry: the object. Exit: nothing.
 */
void BoardNextModelsInit(Object *arg) {
    BoardModels *o = (BoardModels *)arg;
    Vec3i at;
    s32 i;

    for (i = 0; i < PLAYERS; i++) {
        o->place[i].x = 0;
        o->place[i].y = 0x800000;
        o->place[i].z = 0;
        o->turn[i] = 0;
        TurnY(&o->model[i], o->turn[i]);
        TurnPoint(&o->model[i], &o->place[i], &at);
        o->model[i].x = at.x;
        o->model[i].y = at.y;
        o->model[i].z = at.z;
        o->state[i] = BOARD_HOLD;
        board_menu.next_state[i] = BOARD_HOLD;
    }
    o->view.x = 0;
    o->view.y = 0;
    o->view.z = 0;
    TurnYX(&o->view, 0x400, 0x280);
    ObjectSetUpdate(arg, BoardNextModelsUpdate);
}
