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
/* the conversion cannot go on, for a reason already said on stderr */
void sbk_convert_stop(void) __attribute__((noreturn));
/* play: the pack in place, its objects and files; 1 when it is */
int sbk_pack_load(void);

/* play: the overlays' variables as the pack has them, kept for OverlayEnter (os/overlays.c);
 * 0: no memory for them */
int sbk_overlays_keep(void);

#ifdef __ANDROID__
/* play: a file of the package's assets, in malloc's memory (host/android); NULL: there is none */
uint8_t *host_asset_read(const char *name, size_t *n);
#endif

#ifdef SBK_FIRST_LAUNCH
/* the conversion in this process and in one run, as a release makes it (setup/setup.c): rom is romdata.bin's bytes; the
 * pack and its size, or NULL. The program can go on to play; it converts once at the most */
uint8_t *sbk_convert_here(const uint8_t *rom, size_t rom_size, size_t *size);
/* the pack that sbk_pack_load is to take, malloc'd: it frees it */
void sbk_pack_give(uint8_t *p, size_t n);
/* what is known of the pack since the release was built (setup/sites.py): the places of its pointers, its MD5, its size */
extern const uint64_t sbk_pack_sites[], sbk_pack_nsites, sbk_pack_size;
extern const char sbk_pack_md5[33];
#endif

/* convert: the cartridge's data (os/romdata.c), from its file or given; 1 when it is there */
int sbk_romdata_load(void);
int sbk_romdata_use(const uint8_t *p, size_t n);
/* convert: the program's initialised data into the game's objects (os/lift.c) */
void sbk_lift(void);

/* the operating system's side (os/packos.c, compiled with the system's headers) */
void *pkos_reserve(size_t n, uintptr_t hint);       /* n bytes of address space, zeroed, committed by pkos_commit; NULL */
void  pkos_release(void *base, size_t n);
int   pkos_commit(void *base, size_t from, size_t to);
int   pkos_exe_path(char *path, size_t n);          /* this program's file; 0 when unknown */
int   pkos_is_dir(const char *path);
void  pkos_setenv(const char *name, const char *value);
intptr_t pkos_spawn(const char *exe, const char *const *argv);   /* a process running (0: could not start) */
int   pkos_wait(intptr_t proc);                     /* its exit status (-1: it did not exit) */
#endif
