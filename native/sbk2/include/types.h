/* types.h: the plain types the game is written in, the same size on every host,
 * and the controller's reading. */
#ifndef SBK_TYPES_H
#define SBK_TYPES_H
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

typedef signed char s8;
typedef unsigned char u8;
typedef signed short s16;
typedef unsigned short u16;
typedef signed int s32;
typedef unsigned int u32;
typedef signed long long s64;
typedef unsigned long long u64;
typedef float f32;
typedef double f64;

#ifndef TRUE
#define TRUE 1
#define FALSE 0
#endif

/* one controller as last read; the buttons' bits are A 0x8000, B 0x4000, Z 0x2000,
 * START 0x1000, the cross 0x0F00, L 0x20, R 0x10, the yellow buttons 0x000F */
typedef struct {
    u16 button;
    s8 stick_x;
    s8 stick_y;
    u8 errno_;              /* not 0: nothing was read */
} OSContPad;

/* A variable the build's converter makes (convert/): it has no counterpart of the
 * same kind on the cartridge. tools/globals.py gives it storage and the pack keeps
 * what the converter put in it. */
#ifdef SBK_TOOLS
#define CONVERTED extern __attribute__((annotate("converted")))
#else
#define CONVERTED extern
#endif

#endif
