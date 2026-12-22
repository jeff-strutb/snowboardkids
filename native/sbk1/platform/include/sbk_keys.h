/* sbk_keys.h: which keys and game controller buttons are the console pad's (os/si.c).
 *
 * An input is one of the console pad's buttons or one of its stick's four ways. Player 1
 * has a set of keys, player 2 another while no second game controller is there; the
 * buttons are the same for every game controller. Each has up to two keys and two
 * buttons. They are kept in the save folder, in keys.cfg, which is written with these
 * defaults when it is missing; a line that is left out keeps its default. Escape is nobody's:
 * it opens and shuts the pause menu (os/controls.c). */
#ifndef SBK_KEYS_H
#define SBK_KEYS_H
#include <stdint.h>

enum {
    SBK_IN_A, SBK_IN_B, SBK_IN_Z, SBK_IN_START, SBK_IN_L, SBK_IN_R,
    SBK_IN_C_UP, SBK_IN_C_DOWN, SBK_IN_C_LEFT, SBK_IN_C_RIGHT,
    SBK_IN_UP, SBK_IN_DOWN, SBK_IN_LEFT, SBK_IN_RIGHT,                  /* the cross */
    SBK_IN_STICK_UP, SBK_IN_STICK_DOWN, SBK_IN_STICK_LEFT, SBK_IN_STICK_RIGHT,
    SBK_INPUTS
};

/* the game controllers' buttons, host_pad's numbering */
enum {
    SBK_PAD_A, SBK_PAD_B, SBK_PAD_X, SBK_PAD_Y, SBK_PAD_LB, SBK_PAD_RB, SBK_PAD_VIEW, SBK_PAD_MENU,
    SBK_PAD_L3, SBK_PAD_R3, SBK_PAD_LT, SBK_PAD_RT, SBK_PAD_UP, SBK_PAD_RIGHT, SBK_PAD_DOWN, SBK_PAD_LEFT,
    SBK_PAD_BUTTONS
};

/* keys that are not a letter or a digit (those are their own character), Win32's
 * virtual keys, which is what the hosts' key events carry; 0 is none */
enum {
    SBK_KEY_BACKSPACE = 0x08, SBK_KEY_TAB = 0x09, SBK_KEY_RETURN = 0x0D, SBK_KEY_SHIFT = 0x10, SBK_KEY_CTRL = 0x11,
    SBK_KEY_ALT = 0x12, SBK_KEY_ESCAPE = 0x1B, SBK_KEY_SPACE = 0x20, SBK_KEY_PAGEUP = 0x21, SBK_KEY_PAGEDOWN = 0x22,
    SBK_KEY_END = 0x23, SBK_KEY_HOME = 0x24, SBK_KEY_LEFT = 0x25, SBK_KEY_UP = 0x26, SBK_KEY_RIGHT = 0x27,
    SBK_KEY_DOWN = 0x28, SBK_KEY_INSERT = 0x2D, SBK_KEY_DELETE = 0x2E, SBK_KEY_NUM0 = 0x60,
    SBK_KEY_NUMTIMES = 0x6A, SBK_KEY_NUMPLUS = 0x6B, SBK_KEY_NUMMINUS = 0x6D, SBK_KEY_NUMPOINT = 0x6E,
    SBK_KEY_NUMSLASH = 0x6F, SBK_KEY_F1 = 0x70, SBK_KEY_SEMICOLON = 0xBA, SBK_KEY_EQUALS = 0xBB, SBK_KEY_COMMA = 0xBC,
    SBK_KEY_MINUS = 0xBD, SBK_KEY_POINT = 0xBE, SBK_KEY_SLASH = 0xBF, SBK_KEY_GRAVE = 0xC0, SBK_KEY_LBRACKET = 0xDB,
    SBK_KEY_BACKSLASH = 0xDC, SBK_KEY_RBRACKET = 0xDD, SBK_KEY_QUOTE = 0xDE
};
#define SBK_NUM(n) (SBK_KEY_NUM0 + (n))

typedef struct SbkInput {
    const char *name;           /* as keys.cfg and the scripts call it */
    uint16_t button;            /* the console pad's; 0 for the stick's ways */
    uint8_t key[2][2];          /* player 1's keys, player 2's */
    int8_t pad[2];              /* the game controllers' buttons, -1 none */
} SbkInput;
extern const SbkInput sbk_inputs[SBK_INPUTS];

#endif
