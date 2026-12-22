/* frames.h: a game frame's list kept, so that it can be drawn more than once (frames.c). */
#ifndef SBK_FRAMES_H
#define SBK_FRAMES_H
#include <stddef.h>
#include <stdint.h>
#include "gbi.h"

/* What a frame's list draws for one thing (GX_MARK): the commands from its mark to the next. */
typedef struct FramePart {
    uint64_t key;               /* the thing's, the same in every frame that has it */
    uint32_t first, n;          /* its commands */
    int has_box;
    float box[4];               /* what its rectangles cover together: left, top, right, bottom */
} FramePart;

/* Rectangles of a thing that touch, such as a panel and what is written on it. */
typedef struct FrameGroup {
    float box[4];               /* what they cover together; of one that lies on another group that
                                   reaches out of the screen: the other's, so that they go as one */
    float own[4];
    uint32_t space;             /* the part of the screen it is on: its number */
    float at[4];                /* and where that lies */
} FrameGroup;

typedef struct Frame {
    uint32_t serial;            /* counts the frames kept, from 1; 0: this place is empty */
    uint32_t retrace;           /* the retrace the game began it at */
    uint32_t lasts;             /* how many retraces on the next is due */
    uint64_t made;              /* the clock when it was finished (sbk_count) */
    Gfx *list;                  /* its commands; what they point at that the game would write over
                                   is in room */
    uint32_t n, list_n;
    uint8_t *room;
    size_t room_n;
    FramePart *part;
    uint32_t parts, parts_n;
    uint32_t *part_of;          /* each command's part (index) */
    FrameGroup *group;
    uint32_t groups, groups_n;
    uint32_t *group_of;         /* each rectangle's group (index) */
    uint32_t *mate;             /* each command's counterpart in the frame before (index + 1), when it
                                   has one that it can be blended with; 0: none */
    float page;                 /* over 0: a scene in a strip as wide as the screen, and names below it: the
                                   line between them (GX_SPACE_INSET), on the console's screen */
    int cut;                    /* its camera is elsewhere than in the frame before: nothing lies between */
    void *state;                /* the drawer's state as the list finds it (drawer.c) */
    int has_state;
} Frame;

/* keeps a list in f; before: the frame before it, or NULL when nothing is to be blended */
void frame_keep(Frame *f, const Gfx *list, const Frame *before);

#endif
