/* program.c: the pictures and palettes that lie in the program's own data, which the game
 * draws with by name; and whether every variable marked CONVERTED has been set. */
#include "convert.h"
#include "sbk_syms.h"

#define DARK_PALETTE 0x800D40B0     /* 16 colours of 16 bits */
#define WHITE_PALETTE 0x800B51D0
#define COLOURS 16
#define WHITE_TEXTURE 0x800B5F80    /* intensity, 4 bits a texel */
#define WHITE_WIDTH 16
#define WHITE_HEIGHT 8

/* The picture with a column and a row more than it has, as the game loads it. What lies
 * behind it is not a picture, so its last column and row are repeated. */
static SbkImage *WhiteMake(void) {
    SbkImage *image;
    const u8 *data;
    u32 texel;
    s32 x;
    s32 y;
    s32 from_x;
    s32 from_y;

    data = sbk_data_bytes(WHITE_TEXTURE, WHITE_WIDTH * WHITE_HEIGHT / 2);
    image = sbk_image_new(WHITE_WIDTH + 1, WHITE_HEIGHT + 1);
    for (y = 0; y <= WHITE_HEIGHT; y++) {
        for (x = 0; x <= WHITE_WIDTH; x++) {
            from_x = x < WHITE_WIDTH ? x : WHITE_WIDTH - 1;
            from_y = y < WHITE_HEIGHT ? y : WHITE_HEIGHT - 1;
            texel = data[(from_y * WHITE_WIDTH + from_x) / 2];
            texel = (from_x & 1) ? texel & 0xF : texel >> 4;
            texel *= 17;
            image->rgba[y * image->w + x] = sbk_rgba(texel, texel, texel, texel);
        }
    }
    return image;
}

/* those the converter alone knows have no address on the cartridge */
static void ConvertedCheck(void) {
    const u8 *bytes;
    s32 i;
    u32 j;

    for (i = 0; i < sbk_nobjs; i++) {
        if (sbk_objs[i].addr != 0) {
            continue;
        }
        bytes = sbk_objs[i].nat;
        for (j = 0; j < sbk_objs[i].size && bytes[j] == 0; j++) {
        }
        if (j == sbk_objs[i].size) {
            conv_stop("%s is CONVERTED and nothing sets it", sbk_objs[i].name);
        }
    }
}

void conv_program(void) {
    dark_palette = sbk_palette_n64(sbk_data_bytes(DARK_PALETTE, COLOURS * 2), COLOURS);
    white_palette = sbk_palette_n64(sbk_data_bytes(WHITE_PALETTE, COLOURS * 2), COLOURS);
    white_texture = WhiteMake();
    ConvertedCheck();
}
