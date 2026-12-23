/* controls.h: what the pause menu and the lines about the game controllers (controls.c)
 * take from the input (si.c). A player is 0 to 3; an input is one of SBK_IN_*; an input has
 * up to two keys and two buttons, n is 0 or 1. */
#ifndef SBK_CONTROLS_H
#define SBK_CONTROLS_H
#include <stddef.h>
#include "sbk_keys.h"

#define SBK_KEY_PLAYERS 2                       /* these have keys; every player has buttons */
enum { SBK_BIND_KEY, SBK_BIND_PAD };

int  sbk_bind(int player, int in, int kind, int n);         /* a key (0 none) or a button (-1 none) */
/* it alone; an input that had it gets what this one had. 0: not done, for A, B or START would
 * have none then */
int  sbk_bind_set(int player, int in, int kind, int code);
void sbk_bind_stick(int player, int in);                    /* no button: its stick alone does it */
void sbk_bind_defaults(int player);
int  sbk_button_free(int player, int button);               /* 1: no input of the player's has it */
int  sbk_key_free(int vk);
void sbk_key_name(int vk, char *out, size_t n);

int  sbk_devices(void);                         /* 0: a script that has only the console's pads */
int  sbk_key_back(int vk);                      /* that key is the way back on this screen, and does it: 1 */
int  sbk_key_pop(void);                         /* the next key that went down, 0 when there was none */
/* the player's own game controller: 0 when there is none; its buttons as they are held
 * (SBK_PAD_*, a bit each), the left stick's four ways among them as the cross's; and the stick
 * that is pushed over, 0 for none */
enum { SBK_LEFT_STICK = 1, SBK_RIGHT_STICK };
int  sbk_controller(int player, unsigned *buttons, int *stick);
int  sbk_controller_name(int player, char *out, size_t n);
/* what is held now is kept from the game until it is let go */
void sbk_input_quiet(void);

#endif
