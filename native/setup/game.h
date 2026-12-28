/* game.h: which of the two games this setup is for (SBK_GAME, 1 or 2, from the game's link.sh): its names, its ROM and
 * what is kept of that. Everything else in this folder is the same for both. */
#ifndef SBK_SETUP_GAME_H
#define SBK_SETUP_GAME_H

#if SBK_GAME == 1
#define SETUP_PRODUCT  "Snowboard Kids"
#define SETUP_EXE      "snowboardkids"
#define SETUP_ROM_MB   8
#define SETUP_ROM_MD5  "eb31f4f9c1fe26a3a663f74e9790516e"       /* No-Intro's, in the cartridge's byte order */
#define SETUP_ROM_CODE "NSK"                    /* the ROM's own name for the game; the letter after it is the region */
#define SETUP_ROM_DATA 0xB19D0u                 /* where the program's code ends in the ROM (sbk1/tools/assets.py) */
#define SETUP_KEPT_MD5 "141f491b7884dfd9b7cd6e3e3453dd41"       /* of romdata.bin */
#define SETUP_SPACE    "about 25 MB"
#define SETUP_OTHER    "Snowboard Kids 2"
#define SETUP_OTHER_CODE "NK2"
#elif SBK_GAME == 2
#define SETUP_PRODUCT  "Snowboard Kids 2"
#define SETUP_EXE      "snowboardkids2"
#define SETUP_ROM_MB   16
#define SETUP_ROM_MD5  "08e1152e9d9742e9bbf6c224b6958f2d"
#define SETUP_ROM_CODE "NK2"
#define SETUP_ROM_DATA 0x85420u                 /* (sbk2/tools/assets.py) */
#define SETUP_KEPT_MD5 "0f8c0aa25914d0e20ca58b6d86212d18"
#define SETUP_SPACE    "about 60 MB"
#define SETUP_OTHER    "Snowboard Kids"
#define SETUP_OTHER_CODE "NSK"
#else
#error SBK_GAME is 1 or 2
#endif

#define SETUP_ROM_NAME SETUP_PRODUCT " (USA)"
#define SETUP_TEXT_(x) #x
#define SETUP_TEXT(x)  SETUP_TEXT_(x)
#define SETUP_ROM_KIND "a " SETUP_TEXT(SETUP_ROM_MB) " MB N64 ROM"
#define SETUP_KEYS     "Game controllers work as they are connected, up to four. On the keyboard the arrows are the stick, X is A, Z is B, " \
                       "Space is Z and Return is START. Escape opens the menu that changes them."
#endif
