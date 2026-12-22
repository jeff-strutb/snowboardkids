/* ground.c: the courses' grounds, the motions and the recorded inputs. */
#include "convert.h"

#define COURSES 10
#define RIDERS 6
#define DEMOS 5
#define LESSONS 12
#define POINT 6                 /* bytes of each on the cartridge */
#define TRIANGLE 8
#define CELL 0x1C

/* where count records of size bytes lie, behind their number (a halfword) */
static const u8 *Records(s32 file, const u8 *data, u32 length, u32 *at, u32 size, s32 *count) {
    const u8 *from;

    if (*at + 2 > length) {
        conv_stop("ground %d ends too early", file);
    }
    *count = sbk_rd16(data + *at);
    from = data + *at + 2;
    *at += 2 + *count * size;
    if (*at > length) {
        conv_stop("ground %d ends too early", file);
    }
    return from;
}

static void GroundConvert(s32 file) {
    const u8 *data;
    const u8 *from;
    GroundFile *ground;
    Vec3s *points;
    GroundTriangle *triangles;
    GroundCell *cells;
    u32 size;
    u32 at;
    s32 i;
    s32 j;

    data = conv_file(file, &size);
    at = 0;
    sbk_pack_begin(file);
    ground = sbk_pack_alloc(sizeof(*ground));

    from = Records(file, data, size, &at, POINT, &ground->point_count);
    ground->points = points = sbk_pack_alloc(ground->point_count * sizeof(*points));
    for (i = 0; i < ground->point_count; i++, from += POINT) {
        points[i].x = sbk_rd16(from);
        points[i].y = sbk_rd16(from + 2);
        points[i].z = sbk_rd16(from + 4);
    }

    from = Records(file, data, size, &at, TRIANGLE, &ground->triangle_count);
    ground->triangles = triangles = sbk_pack_alloc(ground->triangle_count * sizeof(*triangles));
    for (i = 0; i < ground->triangle_count; i++, from += TRIANGLE) {
        triangles[i].a = sbk_rd16(from);
        triangles[i].b = sbk_rd16(from + 2);
        triangles[i].c = sbk_rd16(from + 4);
        triangles[i].kind = from[6];
        triangles[i].second = from[7];
    }

    from = Records(file, data, size, &at, CELL, &ground->cell_count);
    ground->cells = cells = sbk_pack_alloc(ground->cell_count * sizeof(*cells));
    for (i = 0; i < ground->cell_count; i++, from += CELL) {
        for (j = 0; j < 4; j++) {
            cells[i].next[j] = sbk_rd16(from + j * 2);
            cells[i].corner[j] = sbk_rd16(from + 8 + j * 2);
        }
        cells[i].way_corner = sbk_rd16(from + 0x10);
        cells[i].angle = sbk_rd16(from + 0x12);
        cells[i].first = sbk_rd16(from + 0x14);
        cells[i].end = sbk_rd16(from + 0x16);
        cells[i].pad18 = sbk_rd16(from + 0x18);
        cells[i].posts = sbk_rd16(from + 0x1A);
    }
    if (at != size) {
        conv_stop("ground %d has %u bytes and uses %u", file, size, at);
    }
    sbk_pack_end(ground);
}

/* halfwords all through, the table at the start as well */
static void MotionConvert(s32 file) {
    const u8 *data;
    MotionFile *motion;
    s16 *numbers;
    u32 size;
    s32 i;

    data = conv_file(file, &size);
    if (size & 1) {
        conv_stop("motion file %d has %u bytes", file, size);
    }
    sbk_pack_begin(file);
    motion = sbk_pack_alloc(sizeof(*motion));
    motion->count = size / 2;
    motion->data = numbers = sbk_pack_alloc(size);
    for (i = 0; i < motion->count; i++) {
        numbers[i] = sbk_rd16(data + i * 2);
    }
    sbk_pack_end(motion);
}

/* bytes all through: the buttons and the stick of four riders, frame by frame */
static void InputsConvert(s32 file) {
    const u8 *data;
    DemoInputs *inputs;
    u32 size;

    data = conv_file(file, &size);
    if (size != sizeof(DemoInputs)) {
        conv_stop("recorded inputs %d have %u bytes, not %u", file, size, (u32)sizeof(DemoInputs));
    }
    sbk_pack_begin(file);
    inputs = sbk_pack_alloc(sizeof(*inputs));
    memcpy(inputs, data, sizeof(*inputs));
    sbk_pack_end(inputs);
}

void conv_ground(void) {
    s32 i;

    for (i = 0; i < COURSES; i++) {
        GroundConvert(FILE_COURSE_0_GROUND + i);
    }
    for (i = 0; i < RIDERS; i++) {
        MotionConvert(FILE_RIDER_0_MOTIONS + i);
    }
    MotionConvert(FILE_FIGURE_MOTIONS);
    MotionConvert(FILE_ENDING_MOTIONS);
    InputsConvert(FILE_OPENING_SCENE_INPUTS);
    for (i = 0; i < DEMOS; i++) {
        InputsConvert(FILE_DEMO_RACE_0_INPUTS + i);
    }
    for (i = 1; i < LESSONS; i++) {     /* lesson 0 has none */
        InputsConvert(FILE_LESSON_0_INPUTS + i);
    }
}
