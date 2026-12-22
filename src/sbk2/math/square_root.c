/* Square roots of whole numbers, and the lengths they are for. */
#include "sbk2.h"

s32 SquareRootLong(u64 number);

/*
 * @routine 8006C3F0 SquareRoot
 * WHAT IT DOES: The square root of a 32-bit number, cut to a whole one.
 * HOW: Two bits of the number and one of the root at a time, from the top. double_root holds twice the root so far; a bit
 *   fits when what is left of the number reaches double_root + 1 at that place, and is taken off then.
 * Entry: the number. Exit: its root.
 */
s32 SquareRoot(u32 number) {
    s32 shift;
    u32 double_root;
    s32 root;

    root = double_root = 0;
    for (shift = 30; shift >= 0; shift -= 2) {
        double_root <<= 1;
        root <<= 1;
        if (double_root < (number >> shift)) {
            double_root++;
            number -= double_root << shift;
            double_root++;
            root++;
        }
    }
    return root;
}

/*
 * @routine 8006C438 SquareRootLong
 * WHAT IT DOES: The square root of a 64-bit number, cut to a whole one.
 * HOW: Finds first how high the number reaches, two bits at a time. If the high half is empty SquareRoot does it, else
 *   the same way with 64 bits.
 * Entry: the number. Exit: its root.
 */
s32 SquareRootLong(u64 number) {
    u64 double_root;
    u64 above;
    s32 root;
    s32 shift;
    s32 i;

    double_root = 0;
    above = 0xFFFFFFFF00000000ULL;
    root = 0;
    shift = 30;
    for (i = 0; i < 16; i++) {
        if ((number & above) == 0) {
            break;
        }
        above <<= 2;
        shift += 2;
    }
    if (i != 0) {
        for (i = shift; i >= 0; i -= 2) {
            double_root <<= 1;
            root <<= 1;
            if (double_root < (number >> i)) {
                double_root++;
                number -= double_root << i;
                double_root++;
                root++;
            }
        }
        return root;
    }
    return SquareRoot(number);
}

/*
 * @routine 8006C590 LengthFlat
 * WHAT IT DOES: The length of a line in the plane.
 * HOW: The root of the sum of the squares, which are 64 bits wide.
 * Entry: its two sides. Exit: its length.
 */
s32 LengthFlat(s32 x, s32 y) {
    return SquareRootLong((s64)x * x + (s64)y * y);
}

/*
 * @routine 8006C5E0 LengthOfLine
 * WHAT IT DOES: The length of a line in space.
 * HOW: As LengthFlat, with a third side.
 * Entry: its three sides. Exit: its length.
 */
s32 LengthOfLine(s32 x, s32 y, s32 z) {
    return SquareRootLong((s64)x * x + (s64)y * y + (s64)z * z);
}
