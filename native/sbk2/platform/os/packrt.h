/* packrt.h: the pack's own machinery (os/pack.c, os/lift.c, os/romdata.c, os/packos.c);
 * what the game and the converter use of it is pack.h. */
#ifndef SBK_PACKRT_H
#define SBK_PACKRT_H
#include <stddef.h>
#include <stdint.h>

#define SBK_PACK_NAME "sbkdata.bin"         /* beside the game (host_resource_dir; Android: in its package's
                                             * assets), when it is not inside it */
#define SBK_PACK_ENV  "SBK_DATA"            /* names another file */

/* snowboardkids2 --convert OUT (OUT a file, or a folder the pack is made in), and its
 * second run, --convert-pass2 TMP; 0 when done */
int sbk_convert(const char *out, int pass2);
/* play: the pack in place, its objects and files; 1 when it is */
int sbk_pack_load(void);

/* play: the overlays' variables as the pack has them, kept for OverlayEnter (os/overlays.c);
 * 0: no memory for them */
int sbk_overlays_keep(void);

#ifdef __ANDROID__
/* play: a file of the package's assets, in malloc's memory (host/android); NULL: there is none */
uint8_t *host_asset_read(const char *name, size_t *n);
#endif

/* convert: the cartridge's data (os/romdata.c); 1 when it is there */
int sbk_romdata_load(void);
/* convert: the program's initialised data into the game's objects (os/lift.c) */
void sbk_lift(void);

/* the operating system's side (os/packos.c, compiled with the system's headers) */
void *pkos_reserve(size_t n, uintptr_t hint);       /* n bytes of address space, zeroed, committed by pkos_commit; NULL */
int   pkos_commit(void *base, size_t from, size_t to);
int   pkos_exe_path(char *path, size_t n);          /* this program's file; 0 when unknown */
int   pkos_is_dir(const char *path);
void  pkos_setenv(const char *name, const char *value);
intptr_t pkos_spawn(const char *exe, const char *const *argv);   /* a process running (0: could not start) */
int   pkos_wait(intptr_t proc);                     /* its exit status (-1: it did not exit) */
#endif
