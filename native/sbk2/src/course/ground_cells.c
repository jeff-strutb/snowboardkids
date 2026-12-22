/* The ground under everything that moves: a chain of four-sided cells laid along
 * the course, each split into triangles that carry the height and the kind of
 * ground. Finds the cell a place lies in, keeps things off the walls, and gives
 * the height of the ground and of what hangs over it. */
#include "sbk2.h"

#define ONE 0x2000              /* 1.0 in a direction */
#define NO_GROUND (-0x3E800000) /* no triangle lies there */
#define NO_ROOF 0x3E800000      /* nothing hangs over it */
#define CELL_TRIES 4            /* how many cells a place may cross at a time */
#define WALL_TRIES 2            /* how often a thing is pushed off the walls at a time */

/* GroundTriangle.flags: the edge is shared with the triangle before, which was tried already */
#define EDGE_AB_DONE 1
#define EDGE_BC_DONE 2
#define KIND_SHIFT 2            /* the rest is the kind of ground */

/*
 * @routine 800609A0 GroundInit
 * WHAT IT DOES: Finds the parts of a course's ground.
 * HOW: Takes them from its file.
 * Entry: the record, with the file. Exit: the rest of the record.
 */
void GroundInit(Ground *ground) {
    ground->points = ground->file->points;
    ground->triangles = ground->file->triangles;
    ground->cells = ground->file->cells;
    ground->cell_count = ground->file->cell_count;
}

/*
 * @routine 800609E8 GroundLineSide
 * WHAT IT DOES: Tells on which side of a line a place lies, seen from above.
 * HOW: The cross product of the line and the way to the place.
 * Entry: the place, the line's two ends. Exit: above 0 on one side, below on the other, 0 on the line.
 */
s64 GroundLineSide(s32 x, s32 z, s32 x0, s32 z0, s32 x1, s32 z1) {
    return (s64)(x1 - x0) * (z - z0) - (s64)(z1 - z0) * (x - x0);
}

/*
 * @routine 80060A3C GroundCellFind
 * WHAT IT DOES: Finds the cell a place lies in, starting from where it was.
 * HOW: Steps over any side the place lies beyond into the cell behind it, four cells at most. A wall stops it.
 * Entry: the ground, the old cell, the place. Exit: the cell.
 */
u16 GroundCellFind(const Ground *ground, u16 cell, const Vec3i *at) {
    s32 ax;
    s32 bx;
    s32 az;
    s32 bz;
    s32 cx;
    s32 dx;
    s32 cz;
    s32 dz;
    s16 next;
    s16 i;

    for (i = 0; i < CELL_TRIES; i++) {
        ax = ground->points[ground->cells[cell].a].x << 16;
        az = ground->points[ground->cells[cell].a].z << 16;
        bx = ground->points[ground->cells[cell].b].x << 16;
        bz = ground->points[ground->cells[cell].b].z << 16;
        if (GroundLineSide(at->x, at->z, bx, bz, ax, az) > 0) {
            next = ground->cells[cell].next[0];
            if (next >= 0) {
                cell = next;
                continue;
            }
        }
        cx = ground->points[ground->cells[cell].c].x << 16;
        cz = ground->points[ground->cells[cell].c].z << 16;
        dx = ground->points[ground->cells[cell].d].x << 16;
        dz = ground->points[ground->cells[cell].d].z << 16;
        if (GroundLineSide(at->x, at->z, cx, cz, dx, dz) > 0) {
            next = ground->cells[cell].next[1];
            if (next >= 0) {
                cell = next;
                continue;
            }
        }
        if (GroundLineSide(at->x, at->z, dx, dz, bx, bz) > 0) {
            next = ground->cells[cell].next[2];
            if (next >= 0) {
                cell = next;
                continue;
            }
        }
        if (GroundLineSide(at->x, at->z, ax, az, cx, cz) > 0) {
            next = ground->cells[cell].next[3];
            if (next >= 0) {
                cell = next;
                continue;
            }
        }
        break;
    }
    return cell;
}

/* Pushes the place straight off the wall at a side and finds the cell it lies in then. */
#define PUSH_OFF(side)                                                  \
{                                                                       \
    off = -radius - off;                                                \
    wall = ground->cells[cell].next[side];                              \
    place.x += (s64)off * -dir_z / ONE;                                 \
    place.z += (s64)off * dir_x / ONE;                                  \
    pushed = 1;                                                         \
    cell = GroundCellFind(ground, cell, &place);                         \
}

/*
 * @routine 80060CDC GroundWallsPush
 * WHAT IT DOES: Keeps a round thing in a cell off the walls.
 * HOW: Tries the four sides that have no cell behind them. One that is nearer than the thing's radius pushes it off
 *   straight; at sides 2 and 3 the ends of the wall count as round. When something has pushed, all is tried once more.
 * Entry: the ground, the cell, the place, the radius, where the push goes. Exit: the push in x and z; the wall that
 *   pushed last, as the number behind that side, or 0.
 */
s32 GroundWallsPush(const Ground *ground, u16 cell, const Vec3i *at, s32 radius, Vec3i *push) {
    Vec3i place;
    s32 ax;
    s32 cx;
    s32 bx;
    s32 dx;
    s32 az;
    s32 bz;
    s32 cz;
    s32 dz;
    s32 wall_x;
    s32 wall_z;
    s32 from_x;
    s32 from_z;
    s32 length;
    s32 along;
    s32 off;
    s16 tries;
    u16 pushed;
    s32 wall;
    s16 dir_x;
    s16 dir_z;

    tries = 0;
    wall = 0;
    place.x = at->x;
    place.z = at->z;
    while (TRUE) {
        pushed = 0;
        cx = ground->points[ground->cells[cell].c].x << 16;
        cz = ground->points[ground->cells[cell].c].z << 16;
        dx = ground->points[ground->cells[cell].d].x << 16;
        dz = ground->points[ground->cells[cell].d].z << 16;
        if (ground->cells[cell].next[1] < 0) {
            wall_x = dx - cx;
            wall_z = dz - cz;
            from_x = place.x - cx;
            from_z = place.z - cz;
            length = SquareRootLong((s64)wall_x * wall_x + (s64)wall_z * wall_z);
            dir_z = (s64)wall_z * ONE / length;
            dir_x = (s64)wall_x * ONE / length;
            off = ((s64)from_x * -dir_z + (s64)from_z * dir_x) / ONE;
            if (-radius < off) {
                PUSH_OFF(1);
            }
        }
        ax = ground->points[ground->cells[cell].a].x << 16;
        az = ground->points[ground->cells[cell].a].z << 16;
        bx = ground->points[ground->cells[cell].b].x << 16;
        bz = ground->points[ground->cells[cell].b].z << 16;
        if (ground->cells[cell].next[0] < 0) {
            wall_x = ax - bx;
            wall_z = az - bz;
            from_x = place.x - bx;
            from_z = place.z - bz;
            length = SquareRootLong((s64)wall_x * wall_x + (s64)wall_z * wall_z);
            dir_z = (s64)wall_z * ONE / length;
            dir_x = (s64)wall_x * ONE / length;
            off = ((s64)from_x * -dir_z + (s64)from_z * dir_x) / ONE;
            if (-radius < off) {
                PUSH_OFF(0);
            }
        }
        if (ground->cells[cell].next[2] < 0) {
            wall_x = bx - dx;
            wall_z = bz - dz;
            from_x = place.x - dx;
            from_z = place.z - dz;
            length = SquareRootLong((s64)wall_x * wall_x + (s64)wall_z * wall_z);
            dir_z = (s64)wall_z * ONE / length;
            dir_x = (s64)wall_x * ONE / length;
            along = ((s64)from_x * dir_x + (s64)from_z * dir_z) / ONE;
            off = ((s64)from_x * -dir_z + (s64)from_z * dir_x) / ONE;
            if (-radius < off) {
                if ((along > 0 && along < length) || off >= 0) {
                    PUSH_OFF(2);
                } else if (along < 0) {
                    if ((s64)along * along + (s64)off * off < (s64)radius * radius) {
                        PUSH_OFF(2);
                    }
                } else {
                    if ((s64)(length - along) * (length - along) + (s64)off * off < (s64)radius * radius) {
                        PUSH_OFF(2);
                    }
                }
            }
        }
        if (ground->cells[cell].next[3] < 0) {
            wall_x = cx - ax;
            wall_z = cz - az;
            from_x = place.x - ax;
            from_z = place.z - az;
            length = SquareRootLong((s64)wall_x * wall_x + (s64)wall_z * wall_z);
            dir_z = (s64)wall_z * ONE / length;
            dir_x = (s64)wall_x * ONE / length;
            along = ((s64)from_x * dir_x + (s64)from_z * dir_z) / ONE;
            off = ((s64)from_x * -dir_z + (s64)from_z * dir_x) / ONE;
            if (-radius < off) {
                if ((along > 0 && along < length) || off >= 0) {
                    PUSH_OFF(3);
                } else if (along < 0) {
                    if ((s64)along * along + (s64)off * off < (s64)radius * radius) {
                        PUSH_OFF(3);
                    }
                } else {
                    if ((s64)(length - along) * (length - along) + (s64)off * off < (s64)radius * radius) {
                        PUSH_OFF(3);
                    }
                }
            }
        }
        tries++;
        if (pushed != 1 || tries == WALL_TRIES) {
            break;
        }
    }
    push->x = place.x - at->x;
    push->z = place.z - at->z;
    return wall;
}

/*
 * @routine 80061A64 GroundFloorHeight
 * WHAT IT DOES: Gives the height of the ground at a place in a cell.
 * HOW: Finds the triangle under it and takes the height of that plane. Edges that were tried with the triangle before
 *   are passed over.
 * Entry: the ground, the cell, the place. Exit: the height; NO_GROUND when there is none.
 */
s32 GroundFloorHeight(const Ground *ground, u16 cell, const Vec3i *at) {
    s32 i;
    s32 x0;
    s32 z0;
    s32 x1;
    s32 z1;
    s32 x2;
    s32 z2;
    s32 y1;
    s32 y2;
    s32 normal_x;
    s32 normal_y;
    s32 normal_z;

    for (i = ground->cells[cell].floor; i < ground->cells[cell].floor + ground->cells[cell].floor_count; i++) {
        x0 = ground->points[ground->triangles[i].a].x;
        z0 = ground->points[ground->triangles[i].a].z;
        x1 = ground->points[ground->triangles[i].b].x;
        z1 = ground->points[ground->triangles[i].b].z;
        x2 = ground->points[ground->triangles[i].c].x;
        z2 = ground->points[ground->triangles[i].c].z;
        if (!(ground->triangles[i].flags & EDGE_AB_DONE) && GroundLineSide(at->x, at->z, x0 << 16, z0 << 16, x1 << 16, z1 << 16) < 0) {
            continue;
        }
        if (!(ground->triangles[i].flags & EDGE_BC_DONE) && GroundLineSide(at->x, at->z, x1 << 16, z1 << 16, x2 << 16, z2 << 16) < 0) {
            continue;
        }
        if (GroundLineSide(at->x, at->z, x2 << 16, z2 << 16, x0 << 16, z0 << 16) < 0) {
            continue;
        }
        x1 -= x0;
        y1 = ground->points[ground->triangles[i].b].y - ground->points[ground->triangles[i].a].y;
        z1 -= z0;
        x2 -= x0;
        y2 = ground->points[ground->triangles[i].c].y - ground->points[ground->triangles[i].a].y;
        z2 -= z0;
        x0 = at->x - (x0 << 16);
        z0 = at->z - (z0 << 16);
        normal_x = y2 * z1 - z2 * y1;
        normal_y = z2 * x1 - x2 * z1;
        normal_z = x2 * y1 - y2 * x1;
        return (-((s64)normal_x * x0) - (s64)normal_z * z0) / normal_y + (ground->points[ground->triangles[i].a].y << 16);
    }
    return NO_GROUND;
}

/*
 * @routine 80061D6C GroundFloorPlane
 * WHAT IT DOES: Gives the height of the ground at a place in a cell, and which way the ground faces there.
 * HOW: As GroundFloorHeight; the direction is the plane's normal, as long as the triangle is large.
 * Entry: the ground, the cell, the place, where the direction goes. Exit: the height, the direction; NO_GROUND, and no
 *   direction, when there is none.
 */
s32 GroundFloorPlane(const Ground *ground, u16 cell, const Vec3i *at, Vec3i *normal) {
    s32 i;
    s32 x0;
    s32 z0;
    s32 x1;
    s32 z1;
    s32 x2;
    s32 z2;
    s32 y1;
    s32 y2;

    for (i = ground->cells[cell].floor; i < ground->cells[cell].floor + ground->cells[cell].floor_count; i++) {
        x0 = ground->points[ground->triangles[i].a].x;
        z0 = ground->points[ground->triangles[i].a].z;
        x1 = ground->points[ground->triangles[i].b].x;
        z1 = ground->points[ground->triangles[i].b].z;
        x2 = ground->points[ground->triangles[i].c].x;
        z2 = ground->points[ground->triangles[i].c].z;
        if (!(ground->triangles[i].flags & EDGE_AB_DONE) && GroundLineSide(at->x, at->z, x0 << 16, z0 << 16, x1 << 16, z1 << 16) < 0) {
            continue;
        }
        if (!(ground->triangles[i].flags & EDGE_BC_DONE) && GroundLineSide(at->x, at->z, x1 << 16, z1 << 16, x2 << 16, z2 << 16) < 0) {
            continue;
        }
        if (GroundLineSide(at->x, at->z, x2 << 16, z2 << 16, x0 << 16, z0 << 16) < 0) {
            continue;
        }
        x1 -= x0;
        y1 = ground->points[ground->triangles[i].b].y - ground->points[ground->triangles[i].a].y;
        z1 -= z0;
        x2 -= x0;
        y2 = ground->points[ground->triangles[i].c].y - ground->points[ground->triangles[i].a].y;
        z2 -= z0;
        x0 = at->x - (x0 << 16);
        z0 = at->z - (z0 << 16);
        normal->x = y2 * z1 - z2 * y1;
        normal->y = z2 * x1 - x2 * z1;
        normal->z = x2 * y1 - y2 * x1;
        return (-((s64)normal->x * x0) - (s64)normal->z * z0) / normal->y + (ground->points[ground->triangles[i].a].y << 16);
    }
    return NO_GROUND;
}

/*
 * @routine 800620D0 GroundCellAlong
 * WHAT IT DOES: Tells how far along the course a place lies in its cell.
 * HOW: Measures it from the middle of side 1 along the line to the middle of side 0, in whole numbers.
 * Entry: the ground, the cell, the place. Exit: the distance.
 */
s16 GroundCellAlong(const Ground *ground, u16 cell, const Vec3i *at) {
    s32 x;
    s32 z;
    s32 length;
    s32 dir_x;
    s32 dir_z;

    x = ground->points[ground->cells[cell].middle_0].x - ground->points[ground->cells[cell].middle_1].x;
    z = ground->points[ground->cells[cell].middle_0].z - ground->points[ground->cells[cell].middle_1].z;
    length = SquareRootLong(x * x + z * z);
    dir_x = (x << 13) / length;
    dir_z = (z << 13) / length;
    x = (at->x >> 16) - ground->points[ground->cells[cell].middle_1].x;
    z = (at->z >> 16) - ground->points[ground->cells[cell].middle_1].z;
    return (dir_x * x + dir_z * z) / ONE;
}

/*
 * @routine 80062254 GroundCellNumber
 * WHAT IT DOES: Gives the number of a cell, how many it is to the goal.
 * HOW: Reads it.
 * Entry: the ground, the cell. Exit: the number.
 */
s16 GroundCellNumber(const Ground *ground, u16 cell) {
    return ground->cells[cell].left;
}

/*
 * @routine 80062274 GroundRoofRoom
 * WHAT IT DOES: Tells how much room there is above a height at a place in a cell.
 * HOW: Finds the triangle that hangs over the place, whose corners go the other way round, and takes the height of that
 *   plane.
 * Entry: the ground, the cell, the place, the height. Exit: the room; NO_ROOF less the height when nothing hangs there.
 */
s32 GroundRoofRoom(const Ground *ground, u16 cell, const Vec3i *at, s32 height) {
    s32 i;
    s32 x0;
    s32 z0;
    s32 x1;
    s32 z1;
    s32 x2;
    s32 z2;
    s32 y1;
    s32 y2;
    s32 normal_x;
    s32 normal_y;
    s32 normal_z;

    for (i = ground->cells[cell].roof; i < ground->cells[cell].roof + ground->cells[cell].roof_count; i++) {
        x0 = ground->points[ground->triangles[i].a].x;
        z0 = ground->points[ground->triangles[i].a].z;
        x1 = ground->points[ground->triangles[i].c].x;
        z1 = ground->points[ground->triangles[i].c].z;
        x2 = ground->points[ground->triangles[i].b].x;
        z2 = ground->points[ground->triangles[i].b].z;
        if (GroundLineSide(at->x, at->z, x0 << 16, z0 << 16, x1 << 16, z1 << 16) < 0) {
            continue;
        }
        if (GroundLineSide(at->x, at->z, x1 << 16, z1 << 16, x2 << 16, z2 << 16) < 0) {
            continue;
        }
        if (GroundLineSide(at->x, at->z, x2 << 16, z2 << 16, x0 << 16, z0 << 16) < 0) {
            continue;
        }
        x1 -= x0;
        y1 = ground->points[ground->triangles[i].c].y - ground->points[ground->triangles[i].a].y;
        z1 -= z0;
        x2 -= x0;
        y2 = ground->points[ground->triangles[i].b].y - ground->points[ground->triangles[i].a].y;
        z2 -= z0;
        x0 = at->x - (x0 << 16);
        z0 = at->z - (z0 << 16);
        normal_x = y2 * z1 - z2 * y1;
        normal_y = z2 * x1 - x2 * z1;
        normal_z = x2 * y1 - y2 * x1;
        return (s32)((-((s64)normal_x * x0) - (s64)normal_z * z0) / normal_y) + (ground->points[ground->triangles[i].a].y << 16) - height;
    }
    return NO_ROOF - height;
}

/*
 * @routine 800625A4 GroundChainEnd
 * WHAT IT DOES: Gives the far end of the chain of cells: its place, and the way the course goes there.
 * HOW: Goes from cell 0 over side 0 until a wall comes. The angle is that from the middle of side 0 to that of side 1,
 *   less a quarter turn.
 * Entry: the ground, where the place goes. Exit: the place, the angle.
 */
u16 GroundChainEnd(const Ground *ground, Vec3i *out) {
    s16 next;
    s32 cell;

    cell = 0;
    while (TRUE) {
        next = ground->cells[cell].next[0];
        if (next < 0) {
            break;
        }
        cell = next;
    }
    out->x = ground->points[ground->cells[cell].middle_1].x << 16;
    out->y = ground->points[ground->cells[cell].middle_1].y << 16;
    out->z = ground->points[ground->cells[cell].middle_1].z << 16;
    return DirectionBetween(ground->points[ground->cells[cell].middle_0].x, ground->points[ground->cells[cell].middle_0].z,
                         ground->points[ground->cells[cell].middle_1].x, ground->points[ground->cells[cell].middle_1].z) - 0x1000;
}

/*
 * @routine 800626C4 GroundCellSearch
 * WHAT IT DOES: Finds the cell a place lies in when nothing is known of it. Nothing is known to reach it.
 * HOW: Tries them all in turn.
 * Entry: the ground, the place. Exit: the cell; 0 when it lies in none.
 */
u16 GroundCellSearch(const Ground *ground, const Vec3i *at) {
    s32 ax;
    s32 bx;
    s32 cx;
    s32 dx;
    s32 az;
    s32 bz;
    s32 cz;
    s32 dz;
    s16 cell;

    for (cell = 0; cell < ground->file->cell_count; cell++) {
        ax = ground->points[ground->cells[cell].a].x << 16;
        az = ground->points[ground->cells[cell].a].z << 16;
        bx = ground->points[ground->cells[cell].b].x << 16;
        bz = ground->points[ground->cells[cell].b].z << 16;
        cx = ground->points[ground->cells[cell].c].x << 16;
        cz = ground->points[ground->cells[cell].c].z << 16;
        dx = ground->points[ground->cells[cell].d].x << 16;
        dz = ground->points[ground->cells[cell].d].z << 16;
        if (GroundLineSide(at->x, at->z, bx, bz, ax, az) <= 0 && GroundLineSide(at->x, at->z, cx, cz, dx, dz) <= 0
            && GroundLineSide(at->x, at->z, dx, dz, bx, bz) <= 0 && GroundLineSide(at->x, at->z, ax, az, cx, cz) <= 0) {
            return cell;
        }
    }
    return 0;
}

/*
 * @routine 80062918 GroundFloorKind
 * WHAT IT DOES: Gives the kind of ground at a place in a cell.
 * HOW: Finds the triangle under it as GroundFloorHeight does.
 * Entry: the ground, the cell, the place, where the kind and the triangle's other mark go. Exit: both; they are left as
 *   they are when no triangle lies there.
 */
void GroundFloorKind(const Ground *ground, u16 cell, const Vec3i *at, u8 *kind, u8 *mark) {
    s32 i;
    s32 x0;
    s32 z0;
    s32 x1;
    s32 z1;
    s32 x2;
    s32 z2;

    for (i = ground->cells[cell].floor; i < ground->cells[cell].floor + ground->cells[cell].floor_count; i++) {
        x0 = ground->points[ground->triangles[i].a].x;
        z0 = ground->points[ground->triangles[i].a].z;
        x1 = ground->points[ground->triangles[i].b].x;
        z1 = ground->points[ground->triangles[i].b].z;
        x2 = ground->points[ground->triangles[i].c].x;
        z2 = ground->points[ground->triangles[i].c].z;
        if (!(ground->triangles[i].flags & EDGE_AB_DONE) && GroundLineSide(at->x, at->z, x0 << 16, z0 << 16, x1 << 16, z1 << 16) < 0) {
            continue;
        }
        if (!(ground->triangles[i].flags & EDGE_BC_DONE) && GroundLineSide(at->x, at->z, x1 << 16, z1 << 16, x2 << 16, z2 << 16) < 0) {
            continue;
        }
        if (GroundLineSide(at->x, at->z, x2 << 16, z2 << 16, x0 << 16, z0 << 16) < 0) {
            continue;
        }
        *kind = ground->triangles[i].flags >> KIND_SHIFT;
        *mark = ground->triangles[i].mark;
        break;
    }
}

/*
 * @routine 80062B1C GroundCellEnds
 * WHAT IT DOES: Gives the two ends of a cell and the way the course goes there.
 * HOW: The middles of sides 0 and 1; the angle is that from the first to the second, less a quarter turn.
 * Entry: the ground, the cell, where the two places go. Exit: the places, the angle.
 */
u16 GroundCellEnds(const Ground *ground, u16 cell, Vec3i *start, Vec3i *end) {
    start->x = ground->points[ground->cells[cell].middle_0].x << 16;
    start->y = ground->points[ground->cells[cell].middle_0].y << 16;
    start->z = ground->points[ground->cells[cell].middle_0].z << 16;
    end->x = ground->points[ground->cells[cell].middle_1].x << 16;
    end->y = ground->points[ground->cells[cell].middle_1].y << 16;
    end->z = ground->points[ground->cells[cell].middle_1].z << 16;
    return DirectionBetween(ground->points[ground->cells[cell].middle_0].x, ground->points[ground->cells[cell].middle_0].z,
                         ground->points[ground->cells[cell].middle_1].x, ground->points[ground->cells[cell].middle_1].z) - 0x1000;
}

/*
 * @routine 80062C98 GroundCellNext
 * WHAT IT DOES: Gives the next cell along the course.
 * HOW: The one behind side 0; at the end of the course, the cell itself.
 * Entry: the ground, the cell. Exit: the next one.
 */
u16 GroundCellNext(const Ground *ground, u16 cell) {
    s16 next;

    next = ground->cells[cell].next[0];
    if (next >= 0) {
        cell = next;
    }
    return cell;
}

/*
 * @routine 80062CD0 GroundKindGroup
 * WHAT IT DOES: Tells how a kind of ground behaves.
 * HOW: Kinds 1 and 2 behave alike, as 1; the others as themselves.
 * Entry: the kind; only its low four bits count. Exit: how it behaves.
 */
s32 GroundKindGroup(s32 kind) {
    kind &= 0xF;
    if (kind == 1) {
        return 1;
    }
    if (kind == 2) {
        return 1;
    }
    return kind;
}
