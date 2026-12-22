/* pack.h: the cartridge's data made native once, when the game is built (snowboardkids2
 * --convert), and carried in it as the pack. */
#ifndef SBK_PACK_H
#define SBK_PACK_H
#include <stddef.h>
#include <stdint.h>

extern int sbk_converting;                  /* 1 while --convert runs, 0 in play */

/* convert: n bytes of the pack, zeroed, aligned to 16 */
void *sbk_pack_alloc(size_t n);
/* convert: what is allocated from here to sbk_pack_end is of file id (its FileId), and root
 * is its record. The program's own data and what many files share is allocated outside any */
void sbk_pack_begin(uint32_t id);
void sbk_pack_end(void *root);

/* file id's record: in play, and while converting once it has been ended; NULL if there is none */
void *sbk_pack_root(uint32_t id);
/* whether p points into the pack's data, which nothing in play writes to */
int sbk_pack_has(const void *p);
#endif
