/* The ground under everything that moves: a chain of four-sided cells laid along
 * the course, each split into triangles that carry the height and the kind of
 * ground. Finds the cell a place lies in, keeps things off the walls, and gives
 * the height. */
#include "sbk.h"

#define ONE 0x1000            /* 1.0 in 4.12 */
#define GROUND_SHEET 27
#define NO_GROUND (-0x40000000) /* no triangle lies there */

/* A cell's corners stand 0 1 on one end and 2 3 on the other: side 0 joins
 * corners 0 and 1, side 1 joins 2 and 3, side 2 joins 1 and 3, side 3 joins 0
 * and 2. */
typedef struct GroundCell {
    /* 0x00 */ s16 next[4];   /* the cell behind each side; below 0, a wall */
    /* 0x08 */ s16 corner[4]; /* into the points */
    /* 0x10 */ u8 pad10[4];
    /* 0x14 */ u16 first;     /* its triangles, */
    /* 0x16 */ u16 end;       /* up to but without this one */
    /* 0x18 */ u16 pad18;
    /* 0x1A */ u16 posts;     /* bit n: the walls end at corner n, which is round */
} GroundCell; /* 0x1C */

typedef struct GroundTriangle {
    /* 0x00 */ u16 a;
    /* 0x02 */ u16 b;
    /* 0x04 */ u16 c;
    /* 0x06 */ s8 kind;
    /* 0x07 */ u8 second; /* the other half of a pair: only one side need be tried */
} GroundTriangle; /* 0x08 */

typedef struct CourseInfo {
    /* 0x00 */ s16 end_segment;
    /* 0x02 */ u8 pad02[0x3A];
    /* 0x3C */ s16 lap_length;
    /* 0x3E */ s16 last_cell;
    /* 0x40 */ u8 pad40[8];
} CourseInfo; /* 0x48 */

extern CourseInfo course_info[];
extern s16 loaded_blocks[];           /* the segment each sheet was loaded to */
extern s16 course;             /* the course */
extern Vec3s *ground_points;          /* the points of the ground */
extern GroundTriangle *ground_triangles; /* its triangles */
extern GroundCell *ground_cells;     /* its cells */
extern s32 wall_place_x;             /* the place, seen from one end of a wall */
extern s32 wall_place_z;
extern s32 wall_x;             /* the wall, from that end to the other */
extern s32 wall_z;
extern s32 pushed_x;             /* the place as it is pushed about */
extern s32 pushed_z;

void *MemoryAddress(s32 segment);
s32 SquareRoot(s64 square);

/*
 * @routine 8007D190 GroundInit
 * WHAT IT DOES: Finds the parts of the course's ground data once it is loaded.
 * HOW: Points, triangles and cells follow each other, each with its count in
 *   front.
 * Entry: nothing. Exit: ground_points, ground_triangles, ground_cells.
 */
void GroundInit(void) {
    u16 *data;

    data = MemoryAddress(loaded_blocks[GROUND_SHEET]);
    ground_points = (Vec3s *)(data + 1);
    data = (u16 *)(ground_points + data[0]);
    ground_triangles = (GroundTriangle *)(data + 1);
    data = (u16 *)(ground_triangles + data[0]);
    ground_cells = (GroundCell *)(data + 1);
}

/*
 * @routine 8007D200 GroundCellFind
 * WHAT IT DOES: Finds the cell a place lies in, starting from where it was.
 * HOW: Steps over the first side the place lies outside of, until it lies inside
 *   all four or only walls are in the way. Which side is told by the sign of a
 *   cross product in 64 bits.
 * Entry: the cell to start from, x, z. Exit: the cell.
 */
s32 GroundCellFind(s32 cell, s32 x, s32 z) {
    s32 next;
    s32 here;
    s32 x0;
    s32 x1;
    s32 x2;
    s32 x3;
    s32 z0;
    s32 z1;
    s32 z2;
    s32 z3;

    here = cell;
    while (1) {
        x0 = ground_points[ground_cells[here].corner[0]].x << 17;
        x1 = ground_points[ground_cells[here].corner[1]].x << 17;
        x2 = ground_points[ground_cells[here].corner[2]].x << 17;
        x3 = ground_points[ground_cells[here].corner[3]].x << 17;
        z0 = ground_points[ground_cells[here].corner[0]].z << 17;
        z1 = ground_points[ground_cells[here].corner[1]].z << 17;
        z2 = ground_points[ground_cells[here].corner[2]].z << 17;
        z3 = ground_points[ground_cells[here].corner[3]].z << 17;
        if ((s64)(x0 - x1) * (z - z1) - (s64)(z0 - z1) * (x - x1) < 0) {
            next = ground_cells[here].next[0];
            if (next >= 0) {
                here = next;
                continue;
            }
        }
        if ((s64)(x3 - x2) * (z - z2) - (s64)(z3 - z2) * (x - x2) < 0) {
            next = ground_cells[here].next[1];
            if (next >= 0) {
                here = next;
                continue;
            }
        }
        if ((s64)(x2 - x0) * (z - z0) - (s64)(z2 - z0) * (x - x0) < 0) {
            next = ground_cells[here].next[3];
            if (next >= 0) {
                here = next;
                continue;
            }
        }
        if ((s64)(x1 - x3) * (z - z3) - (s64)(z1 - z3) * (x - x3) < 0) {
            next = ground_cells[here].next[2];
            if (next >= 0) {
                here = next;
                continue;
            }
        }
        break;
    }
    return here;
}

/*
 * @routine 8007D548 GroundCellSearch
 * WHAT IT DOES: Finds the cell a place lies in when nothing is known of it.
 *   Nothing is known to reach it.
 * HOW: Tries every cell of the course with the tests of GroundCellFind.
 * Entry: x, z. Exit: the cell, or 0 when it lies in none.
 */
s32 GroundCellSearch(s32 x, s32 z) {
    s32 next; /* not used here */
    s32 outside;
    s32 i;
    s32 x0;
    s32 x1;
    s32 x2;
    s32 x3;
    s32 z0;
    s32 z1;
    s32 z2;
    s32 z3;

    for (i = 0; i <= course_info[course].last_cell; i++) {
        outside = 0;
        x0 = ground_points[ground_cells[i].corner[0]].x << 17;
        x1 = ground_points[ground_cells[i].corner[1]].x << 17;
        x2 = ground_points[ground_cells[i].corner[2]].x << 17;
        x3 = ground_points[ground_cells[i].corner[3]].x << 17;
        z0 = ground_points[ground_cells[i].corner[0]].z << 17;
        z1 = ground_points[ground_cells[i].corner[1]].z << 17;
        z2 = ground_points[ground_cells[i].corner[2]].z << 17;
        z3 = ground_points[ground_cells[i].corner[3]].z << 17;
        if ((s64)(x0 - x1) * (z - z1) - (s64)(z0 - z1) * (x - x1) < 0) {
            outside = 1;
        }
        if ((s64)(x3 - x2) * (z - z2) - (s64)(z3 - z2) * (x - x2) < 0) {
            outside = 1;
        }
        if ((s64)(x2 - x0) * (z - z0) - (s64)(z2 - z0) * (x - x0) < 0) {
            outside = 1;
        }
        if ((s64)(x1 - x3) * (z - z3) - (s64)(z1 - z3) * (x - x3) < 0) {
            outside = 1;
        }
        if (outside == 0) {
            return i;
        }
    }
    return 0;
}

/*
 * @routine 8007D87C WallPushSpeed
 * WHAT IT DOES: Keeps a round thing off one straight wall and takes away the
 *   speed that leads into it.
 * HOW: Turns the place into the wall's axes. Nearer than its radius, the speed is
 *   turned too, its part across the wall made to lead away, and turned back;
 *   then the place is pushed out by what is missing.
 * Entry: the speed x and z, the radius; the wall in wall_x and wall_z,
 *   the place in wall_place_x and wall_place_z. Exit: the speed; pushed_x and
 *   pushed_z the place.
 */
void WallPushSpeed(s32 *speed_x, s32 *speed_z, s32 radius) {
    s32 speed_along;
    s32 speed_out;
    s32 dir_z;
    s32 dir_x;
    s32 length;

    length = SquareRoot((s64)wall_x * wall_x + (s64)wall_z * wall_z);
    dir_z = (s64)wall_z * ONE / length;
    dir_x = (s64)wall_x * ONE / length;
    wall_place_z = ((s64)-dir_z * wall_place_x + (s64)dir_x * wall_place_z) / ONE;
    if (-radius < wall_place_z) {
        speed_along = ((s64)dir_x * *speed_x + (s64)dir_z * *speed_z) / ONE;
        speed_out = ((s64)-dir_z * *speed_x + (s64)dir_x * *speed_z) / ONE;
        if (speed_out > 0) {
            speed_out = -speed_out;
        }
        *speed_x = ((s64)dir_x * speed_along - (s64)dir_z * speed_out) / ONE;
        *speed_z = ((s64)dir_z * speed_along + (s64)dir_x * speed_out) / ONE;
        wall_z = -radius - wall_place_z;
        pushed_x += (s64)-dir_z * wall_z / ONE;
        pushed_z += (s64)dir_x * wall_z / ONE;
    }
}

/*
 * @routine 8007DC38 GroundKindWallsPush
 * WHAT IT DOES: Keeps a round thing in a cell off the walls of one kind, and
 *   takes away the speed that leads into them.
 * HOW: As GroundWallsPushSpeed, but only for the sides that carry the number of the
 *   kind, kept negative in the cell.
 * Entry: the cell, x, z, the radius, the kind of wall, where the push goes, the
 *   speed x and z. Exit: the push and the speed.
 */
void GroundKindWallsPush(s32 cell, s32 x, s32 z, s32 radius, s8 wall, s32 *out_x, s32 *out_z, s32 *speed_x, s32 *speed_z) {
    s32 x0;
    s32 x1;
    s32 x2;
    s32 x3;
    s32 z0;
    s32 z1;
    s32 z2;
    s32 z3;
    s32 speed_along;
    s32 speed_out;
    s32 dir_z;
    s32 dir_x;
    s32 length;
    s32 along;
    s32 inside;
    s32 reach;
    s32 unused;

    wall = -wall;
    x0 = ground_points[ground_cells[cell].corner[0]].x << 17;
    x1 = ground_points[ground_cells[cell].corner[1]].x << 17;
    x2 = ground_points[ground_cells[cell].corner[2]].x << 17;
    x3 = ground_points[ground_cells[cell].corner[3]].x << 17;
    z0 = ground_points[ground_cells[cell].corner[0]].z << 17;
    z1 = ground_points[ground_cells[cell].corner[1]].z << 17;
    z2 = ground_points[ground_cells[cell].corner[2]].z << 17;
    z3 = ground_points[ground_cells[cell].corner[3]].z << 17;
    pushed_x = x;
    pushed_z = z;
    if (wall == ground_cells[cell].next[0]) {
        wall_x = x1 - x0;
        wall_z = z1 - z0;
        wall_place_x = pushed_x - x0;
        wall_place_z = pushed_z - z0;
        WallPushSpeed(speed_x, speed_z, radius);
    }
    if (wall == ground_cells[cell].next[1]) {
        wall_x = x2 - x3;
        wall_z = z2 - z3;
        wall_place_x = pushed_x - x3;
        wall_place_z = pushed_z - z3;
        WallPushSpeed(speed_x, speed_z, radius);
    }
    if (wall == ground_cells[cell].next[2]) {
        wall_x = x3 - x1;
        wall_z = z3 - z1;
        wall_place_x = pushed_x - x1;
        wall_place_z = pushed_z - z1;
        length = SquareRoot((s64)wall_x * wall_x + (s64)wall_z * wall_z);
        dir_z = (s64)wall_z * ONE / length;
        dir_x = (s64)wall_x * ONE / length;
        along = ((s64)dir_x * wall_place_x + (s64)dir_z * wall_place_z) / ONE;
        inside = ((s64)-dir_z * wall_place_x + (s64)dir_x * wall_place_z) / ONE;
        reach = ((s64)dir_x * wall_x + (s64)dir_z * wall_z) / ONE;
        if ((ground_cells[cell].posts & 2) && along < 0) {
            along = pushed_x - x1;
            inside = pushed_z - z1;
            length = SquareRoot((s64)along * along + (s64)inside * inside);
            if (length < radius) {
                along = (s64)along * radius / length;
                inside = (s64)inside * radius / length;
                pushed_x = along + x1;
                pushed_z = inside + z1;
            }
        } else if ((ground_cells[cell].posts & 8) && reach < along) {
            along = pushed_x - x3;
            inside = pushed_z - z3;
            length = SquareRoot((s64)along * along + (s64)inside * inside);
            if (length < radius) {
                along = (s64)along * radius / length;
                inside = (s64)inside * radius / length;
                pushed_x = along + x3;
                pushed_z = inside + z3;
            }
        } else if (-radius < inside) {
            speed_along = ((s64)dir_x * *speed_x + (s64)dir_z * *speed_z) / ONE;
            speed_out = ((s64)-dir_z * *speed_x + (s64)dir_x * *speed_z) / ONE;
            if (speed_out > 0) {
                speed_out = -speed_out;
            }
            *speed_x = ((s64)dir_x * speed_along - (s64)dir_z * speed_out) / ONE;
            *speed_z = ((s64)dir_z * speed_along + (s64)dir_x * speed_out) / ONE;
            wall_z = -radius - inside;
            pushed_x += (s64)-dir_z * wall_z / ONE;
            pushed_z += (s64)dir_x * wall_z / ONE;
        }
    }
    if (wall == ground_cells[cell].next[3]) {
        wall_x = x0 - x2;
        wall_z = z0 - z2;
        wall_place_x = pushed_x - x2;
        wall_place_z = pushed_z - z2;
        length = SquareRoot((s64)wall_x * wall_x + (s64)wall_z * wall_z);
        dir_z = (s64)wall_z * ONE / length;
        dir_x = (s64)wall_x * ONE / length;
        along = ((s64)dir_x * wall_place_x + (s64)dir_z * wall_place_z) / ONE;
        inside = ((s64)-dir_z * wall_place_x + (s64)dir_x * wall_place_z) / ONE;
        reach = ((s64)dir_x * wall_x + (s64)dir_z * wall_z) / ONE;
        if ((ground_cells[cell].posts & 4) && along < 0) {
            along = pushed_x - x2;
            inside = pushed_z - z2;
            length = SquareRoot((s64)along * along + (s64)inside * inside);
            if (length < radius) {
                along = (s64)along * radius / length;
                inside = (s64)inside * radius / length;
                pushed_x = along + x2;
                pushed_z = inside + z2;
            }
        } else if ((ground_cells[cell].posts & 1) && reach < along) {
            along = pushed_x - x0;
            inside = pushed_z - z0;
            length = SquareRoot((s64)along * along + (s64)inside * inside);
            if (length < radius) {
                along = (s64)along * radius / length;
                inside = (s64)inside * radius / length;
                pushed_x = along + x0;
                pushed_z = inside + z0;
            }
        } else if (-radius < inside) {
            speed_along = ((s64)dir_x * *speed_x + (s64)dir_z * *speed_z) / ONE;
            speed_out = ((s64)-dir_z * *speed_x + (s64)dir_x * *speed_z) / ONE;
            if (speed_out > 0) {
                speed_out = -speed_out;
            }
            *speed_x = ((s64)dir_x * speed_along - (s64)dir_z * speed_out) / ONE;
            *speed_z = ((s64)dir_z * speed_along + (s64)dir_x * speed_out) / ONE;
            wall_z = -radius - inside;
            pushed_x += (s64)-dir_z * wall_z / ONE;
            pushed_z += (s64)dir_x * wall_z / ONE;
        }
    }
    *out_x = pushed_x - x;
    *out_z = pushed_z - z;
}

/*
 * @routine 8007ECF4 GroundWallsPushSpeed
 * WHAT IT DOES: Keeps a round thing in a cell off all its walls, and takes away
 *   the speed that leads into them.
 * HOW: The sides at the ends go to WallPushSpeed. The long sides may end in a
 *   post: past the end of the wall the thing is pushed straight away from the
 *   post instead, and keeps its speed. Each side starts from where the last one
 *   pushed it to.
 * Entry: the cell, x, z, the radius, where the push goes, the speed x and z.
 *   Exit: the push and the speed.
 */
void GroundWallsPushSpeed(s32 cell, s32 x, s32 z, s32 radius, s32 *out_x, s32 *out_z, s32 *speed_x, s32 *speed_z) {
    s32 x0;
    s32 x1;
    s32 x2;
    s32 x3;
    s32 z0;
    s32 z1;
    s32 z2;
    s32 z3;
    s32 speed_along;
    s32 speed_out;
    s32 dir_z;
    s32 dir_x;
    s32 length;
    s32 along;
    s32 inside;
    s32 reach;
    s32 unused;

    x0 = ground_points[ground_cells[cell].corner[0]].x << 17;
    x1 = ground_points[ground_cells[cell].corner[1]].x << 17;
    x2 = ground_points[ground_cells[cell].corner[2]].x << 17;
    x3 = ground_points[ground_cells[cell].corner[3]].x << 17;
    z0 = ground_points[ground_cells[cell].corner[0]].z << 17;
    z1 = ground_points[ground_cells[cell].corner[1]].z << 17;
    z2 = ground_points[ground_cells[cell].corner[2]].z << 17;
    z3 = ground_points[ground_cells[cell].corner[3]].z << 17;
    pushed_x = x;
    pushed_z = z;
    if (ground_cells[cell].next[0] < 0) {
        wall_x = x1 - x0;
        wall_z = z1 - z0;
        wall_place_x = pushed_x - x0;
        wall_place_z = pushed_z - z0;
        WallPushSpeed(speed_x, speed_z, radius);
    }
    if (ground_cells[cell].next[1] < 0) {
        wall_x = x2 - x3;
        wall_z = z2 - z3;
        wall_place_x = pushed_x - x3;
        wall_place_z = pushed_z - z3;
        WallPushSpeed(speed_x, speed_z, radius);
    }
    if (ground_cells[cell].next[2] < 0) {
        wall_x = x3 - x1;
        wall_z = z3 - z1;
        wall_place_x = pushed_x - x1;
        wall_place_z = pushed_z - z1;
        length = SquareRoot((s64)wall_x * wall_x + (s64)wall_z * wall_z);
        dir_z = (s64)wall_z * ONE / length;
        dir_x = (s64)wall_x * ONE / length;
        along = ((s64)dir_x * wall_place_x + (s64)dir_z * wall_place_z) / ONE;
        inside = ((s64)-dir_z * wall_place_x + (s64)dir_x * wall_place_z) / ONE;
        reach = ((s64)dir_x * wall_x + (s64)dir_z * wall_z) / ONE;
        if ((ground_cells[cell].posts & 2) && along < 0) {
            along = pushed_x - x1;
            inside = pushed_z - z1;
            length = SquareRoot((s64)along * along + (s64)inside * inside);
            if (length < radius) {
                along = (s64)along * radius / length;
                inside = (s64)inside * radius / length;
                pushed_x = along + x1;
                pushed_z = inside + z1;
            }
        } else if ((ground_cells[cell].posts & 8) && reach < along) {
            along = pushed_x - x3;
            inside = pushed_z - z3;
            length = SquareRoot((s64)along * along + (s64)inside * inside);
            if (length < radius) {
                along = (s64)along * radius / length;
                inside = (s64)inside * radius / length;
                pushed_x = along + x3;
                pushed_z = inside + z3;
            }
        } else if (-radius < inside) {
            speed_along = ((s64)dir_x * *speed_x + (s64)dir_z * *speed_z) / ONE;
            speed_out = ((s64)-dir_z * *speed_x + (s64)dir_x * *speed_z) / ONE;
            if (speed_out > 0) {
                speed_out = -speed_out;
            }
            *speed_x = ((s64)dir_x * speed_along - (s64)dir_z * speed_out) / ONE;
            *speed_z = ((s64)dir_z * speed_along + (s64)dir_x * speed_out) / ONE;
            wall_z = -radius - inside;
            pushed_x += (s64)-dir_z * wall_z / ONE;
            pushed_z += (s64)dir_x * wall_z / ONE;
        }
    }
    if (ground_cells[cell].next[3] < 0) {
        wall_x = x0 - x2;
        wall_z = z0 - z2;
        wall_place_x = pushed_x - x2;
        wall_place_z = pushed_z - z2;
        length = SquareRoot((s64)wall_x * wall_x + (s64)wall_z * wall_z);
        dir_z = (s64)wall_z * ONE / length;
        dir_x = (s64)wall_x * ONE / length;
        along = ((s64)dir_x * wall_place_x + (s64)dir_z * wall_place_z) / ONE;
        inside = ((s64)-dir_z * wall_place_x + (s64)dir_x * wall_place_z) / ONE;
        reach = ((s64)dir_x * wall_x + (s64)dir_z * wall_z) / ONE;
        if ((ground_cells[cell].posts & 4) && along < 0) {
            along = pushed_x - x2;
            inside = pushed_z - z2;
            length = SquareRoot((s64)along * along + (s64)inside * inside);
            if (length < radius) {
                along = (s64)along * radius / length;
                inside = (s64)inside * radius / length;
                pushed_x = along + x2;
                pushed_z = inside + z2;
            }
        } else if ((ground_cells[cell].posts & 1) && reach < along) {
            along = pushed_x - x0;
            inside = pushed_z - z0;
            length = SquareRoot((s64)along * along + (s64)inside * inside);
            if (length < radius) {
                along = (s64)along * radius / length;
                inside = (s64)inside * radius / length;
                pushed_x = along + x0;
                pushed_z = inside + z0;
            }
        } else if (-radius < inside) {
            speed_along = ((s64)dir_x * *speed_x + (s64)dir_z * *speed_z) / ONE;
            speed_out = ((s64)-dir_z * *speed_x + (s64)dir_x * *speed_z) / ONE;
            if (speed_out > 0) {
                speed_out = -speed_out;
            }
            *speed_x = ((s64)dir_x * speed_along - (s64)dir_z * speed_out) / ONE;
            *speed_z = ((s64)dir_z * speed_along + (s64)dir_x * speed_out) / ONE;
            wall_z = -radius - inside;
            pushed_x += (s64)-dir_z * wall_z / ONE;
            pushed_z += (s64)dir_x * wall_z / ONE;
        }
    }
    *out_x = pushed_x - x;
    *out_z = pushed_z - z;
}

/*
 * @routine 8007FD88 WallPush
 * WHAT IT DOES: Keeps a round thing off one straight wall.
 * HOW: WallPushSpeed without the speed.
 * Entry: the radius; the wall and the place as there. Exit: pushed_x and
 *   pushed_z the place.
 */
void WallPush(s32 radius) {
    s32 dir_z;
    s32 dir_x;
    s32 length;

    length = SquareRoot((s64)wall_x * wall_x + (s64)wall_z * wall_z);
    dir_z = (s64)wall_z * ONE / length;
    dir_x = (s64)wall_x * ONE / length;
    wall_place_z = ((s64)-dir_z * wall_place_x + (s64)dir_x * wall_place_z) / ONE;
    if (-radius < wall_place_z) {
        wall_z = -radius - wall_place_z;
        pushed_x += (s64)-dir_z * wall_z / ONE;
        pushed_z += (s64)dir_x * wall_z / ONE;
    }
}

/*
 * @routine 8007FF88 GroundWallsPush
 * WHAT IT DOES: Keeps a round thing in a cell off all its walls.
 * HOW: GroundWallsPushSpeed without the speed.
 * Entry: the cell, x, z, the radius, where the push goes. Exit: the push.
 */
void GroundWallsPush(s32 cell, s32 x, s32 z, s32 radius, s32 *out_x, s32 *out_z) {
    s32 x0;
    s32 x1;
    s32 x2;
    s32 x3;
    s32 z0;
    s32 z1;
    s32 z2;
    s32 z3;
    s32 dir_z;
    s32 dir_x;
    s32 length;
    s32 along;
    s32 inside;
    s32 unused;
    s32 reach;

    x0 = ground_points[ground_cells[cell].corner[0]].x << 17;
    x1 = ground_points[ground_cells[cell].corner[1]].x << 17;
    x2 = ground_points[ground_cells[cell].corner[2]].x << 17;
    x3 = ground_points[ground_cells[cell].corner[3]].x << 17;
    z0 = ground_points[ground_cells[cell].corner[0]].z << 17;
    z1 = ground_points[ground_cells[cell].corner[1]].z << 17;
    z2 = ground_points[ground_cells[cell].corner[2]].z << 17;
    z3 = ground_points[ground_cells[cell].corner[3]].z << 17;
    pushed_x = x;
    pushed_z = z;
    if (ground_cells[cell].next[0] < 0) {
        wall_x = x1 - x0;
        wall_z = z1 - z0;
        wall_place_x = pushed_x - x0;
        wall_place_z = pushed_z - z0;
        WallPush(radius);
    }
    if (ground_cells[cell].next[1] < 0) {
        wall_x = x2 - x3;
        wall_z = z2 - z3;
        wall_place_x = pushed_x - x3;
        wall_place_z = pushed_z - z3;
        WallPush(radius);
    }
    if (ground_cells[cell].next[2] < 0) {
        wall_x = x3 - x1;
        wall_z = z3 - z1;
        wall_place_x = pushed_x - x1;
        wall_place_z = pushed_z - z1;
        length = SquareRoot((s64)wall_x * wall_x + (s64)wall_z * wall_z);
        dir_z = (s64)wall_z * ONE / length;
        dir_x = (s64)wall_x * ONE / length;
        along = ((s64)dir_x * wall_place_x + (s64)dir_z * wall_place_z) / ONE;
        inside = ((s64)-dir_z * wall_place_x + (s64)dir_x * wall_place_z) / ONE;
        reach = ((s64)dir_x * wall_x + (s64)dir_z * wall_z) / ONE;
        if ((ground_cells[cell].posts & 2) && along < 0) {
            along = pushed_x - x1;
            inside = pushed_z - z1;
            length = SquareRoot((s64)along * along + (s64)inside * inside);
            if (length < radius) {
                along = (s64)along * radius / length;
                inside = (s64)inside * radius / length;
                pushed_x = along + x1;
                pushed_z = inside + z1;
            }
        } else if ((ground_cells[cell].posts & 8) && reach < along) {
            along = pushed_x - x3;
            inside = pushed_z - z3;
            length = SquareRoot((s64)along * along + (s64)inside * inside);
            if (length < radius) {
                along = (s64)along * radius / length;
                inside = (s64)inside * radius / length;
                pushed_x = along + x3;
                pushed_z = inside + z3;
            }
        } else if (-radius < inside) {
            wall_z = -radius - inside;
            pushed_x += (s64)-dir_z * wall_z / ONE;
            pushed_z += (s64)dir_x * wall_z / ONE;
        }
    }
    if (ground_cells[cell].next[3] < 0) {
        wall_x = x0 - x2;
        wall_z = z0 - z2;
        wall_place_x = pushed_x - x2;
        wall_place_z = pushed_z - z2;
        length = SquareRoot((s64)wall_x * wall_x + (s64)wall_z * wall_z);
        dir_z = (s64)wall_z * ONE / length;
        dir_x = (s64)wall_x * ONE / length;
        along = ((s64)dir_x * wall_place_x + (s64)dir_z * wall_place_z) / ONE;
        inside = ((s64)-dir_z * wall_place_x + (s64)dir_x * wall_place_z) / ONE;
        reach = ((s64)dir_x * wall_x + (s64)dir_z * wall_z) / ONE;
        if ((ground_cells[cell].posts & 4) && along < 0) {
            along = pushed_x - x2;
            inside = pushed_z - z2;
            length = SquareRoot((s64)along * along + (s64)inside * inside);
            if (length < radius) {
                along = (s64)along * radius / length;
                inside = (s64)inside * radius / length;
                pushed_x = along + x2;
                pushed_z = inside + z2;
            }
        } else if ((ground_cells[cell].posts & 1) && reach < along) {
            along = pushed_x - x0;
            inside = pushed_z - z0;
            length = SquareRoot((s64)along * along + (s64)inside * inside);
            if (length < radius) {
                along = (s64)along * radius / length;
                inside = (s64)inside * radius / length;
                pushed_x = along + x0;
                pushed_z = inside + z0;
            }
        } else if (-radius < inside) {
            wall_z = -radius - inside;
            pushed_x += (s64)-dir_z * wall_z / ONE;
            pushed_z += (s64)dir_x * wall_z / ONE;
        }
    }
    *out_x = pushed_x - x;
    *out_z = pushed_z - z;
}

/*
 * @routine 80080CC4 GroundHeight
 * WHAT IT DOES: Gives the height of the ground at a place in a cell.
 * HOW: Takes the first of the cell's triangles the place is not outside of: two
 *   sides are tried, or one for the second of a pair, the third never. The
 *   height comes from the plane through the three points: the cross product of
 *   two sides, small numbers, against the way from the first point.
 * Entry: the cell, x, z. Exit: the height, or NO_GROUND.
 */
s32 GroundHeight(s32 cell, s32 x, s32 z) {
    s32 i;
    s16 cx;
    s16 cy;
    s16 cz;
    s16 bx;
    s16 by;
    s16 bz;
    s32 normal_x;
    s32 normal_y;
    s32 normal_z;
    s32 height;
    s32 dx;
    s32 dz;

    for (i = ground_cells[cell].first; i < ground_cells[cell].end; i++) {
        if (ground_triangles[i].second != 0 || (s64)((ground_points[ground_triangles[i].b].x << 17) - (ground_points[ground_triangles[i].a].x << 17)) * (z - (ground_points[ground_triangles[i].a].z << 17)) - (s64)((ground_points[ground_triangles[i].b].z << 17) - (ground_points[ground_triangles[i].a].z << 17)) * (x - (ground_points[ground_triangles[i].a].x << 17)) >= 0) {
            if ((s64)((ground_points[ground_triangles[i].c].x << 17) - (ground_points[ground_triangles[i].b].x << 17)) * (z - (ground_points[ground_triangles[i].b].z << 17)) - (s64)((ground_points[ground_triangles[i].c].z << 17) - (ground_points[ground_triangles[i].b].z << 17)) * (x - (ground_points[ground_triangles[i].b].x << 17)) >= 0) {
                cx = ground_points[ground_triangles[i].c].x - ground_points[ground_triangles[i].a].x;
                cy = ground_points[ground_triangles[i].c].y - ground_points[ground_triangles[i].a].y;
                cz = ground_points[ground_triangles[i].c].z - ground_points[ground_triangles[i].a].z;
                bx = ground_points[ground_triangles[i].b].x - ground_points[ground_triangles[i].a].x;
                by = ground_points[ground_triangles[i].b].y - ground_points[ground_triangles[i].a].y;
                bz = ground_points[ground_triangles[i].b].z - ground_points[ground_triangles[i].a].z;
                dx = x - (ground_points[ground_triangles[i].a].x << 17);
                dz = z - (ground_points[ground_triangles[i].a].z << 17);
                normal_x = cy * bz - cz * by;
                normal_y = cz * bx - cx * bz;
                normal_z = cx * by - cy * bx;
                height = (-((s64)normal_x * dx) - (s64)normal_z * dz) / normal_y;
                height += (ground_points[ground_triangles[i].a].y << 17);
                return height;
            }
        }
    }
    return NO_GROUND;
}

/*
 * @routine 80081124 GroundKind
 * WHAT IT DOES: Gives the kind of ground at a place in a cell.
 * HOW: The search of GroundHeight, its locals and all, though only the counter
 *   is used here.
 * Entry: the cell, x, z. Exit: the triangle's kind, or 0 when there is none.
 */
s32 GroundKind(s32 cell, s32 x, s32 z) {
    s32 i;
    s16 cx;
    s16 cy;
    s16 cz;
    s16 bx;
    s16 by;
    s16 bz;
    s32 normal_x;
    s32 normal_y;
    s32 normal_z;
    s32 height;
    s32 dx;
    s32 dz;

    for (i = ground_cells[cell].first; i < ground_cells[cell].end; i++) {
        if (ground_triangles[i].second != 0 || (s64)((ground_points[ground_triangles[i].b].x << 17) - (ground_points[ground_triangles[i].a].x << 17)) * (z - (ground_points[ground_triangles[i].a].z << 17)) - (s64)((ground_points[ground_triangles[i].b].z << 17) - (ground_points[ground_triangles[i].a].z << 17)) * (x - (ground_points[ground_triangles[i].a].x << 17)) >= 0) {
            if ((s64)((ground_points[ground_triangles[i].c].x << 17) - (ground_points[ground_triangles[i].b].x << 17)) * (z - (ground_points[ground_triangles[i].b].z << 17)) - (s64)((ground_points[ground_triangles[i].c].z << 17) - (ground_points[ground_triangles[i].b].z << 17)) * (x - (ground_points[ground_triangles[i].b].x << 17)) >= 0) {
                return ground_triangles[i].kind;
            }
        }
    }
    return 0;
}
