/* sbk_syms.h: the tables tools/globals.py writes (gen/sbk_syms.c): the game's data,
 * where the cartridge has each piece of it and how its bytes lie there and here. Only
 * the converter (os/lift.c) and the pack (os/pack.c) use them. No value of the
 * cartridge's is in them. */
#ifndef SBK_SYMS_H
#define SBK_SYMS_H
#include <stdint.h>

enum {
    SBK_RUN_NUMBER,         /* size bytes, turned to the host's order */
    SBK_RUN_POINTER,        /* 4 bytes there, a native pointer here */
    SBK_RUN_MATRIX,         /* a Mtx: 16 whole halves then 16 fractions there, 16 numbers of 16.16 here */
    SBK_RUN_FILE,           /* where a file starts on the cartridge, its number (FileId) here */
    SBK_RUN_LIST            /* a Gfx: a command of 8 bytes there (conv_program_list) */
};

typedef struct SbkRun {     /* count units of one kind in an element of an object */
    uint32_t off, noff;     /* where the first is, there and here, from the element's start */
    uint32_t kind, size;    /* SBK_RUN_*; bytes there */
    uint32_t count;
    uint32_t stride, nstride;
    uint32_t want;          /* a pointer: 1 + CONV_* (convert.h) when it is to something the models hold */
} SbkRun;

/* The program is a main part and the overlays, which the console copied in, several of them
 * at the same addresses. So that each thing has an address of its own, an address here
 * carries the number of its part: 0x820B00C0 is 0x800B00C0 in overlay 2. */
typedef struct SbkPart {
    uint32_t rom;               /* where it starts on the cartridge */
    uint32_t va;                /* and in the console's memory; the ends there: */
    uint32_t text, end, bss;    /* of its code, its initialised data, its zeros */
    uint32_t sees;              /* the parts that are there when it is, a bit each */
} SbkPart;
#define SBK_PART_OF(addr) (((addr) >> 24) - 0x80)
#define SBK_REAL(addr)    (((addr) & 0xFFFFFF) | 0x80000000u)
#define SBK_ADDR(part, real) (((real) & 0xFFFFFF) | (0x80u + (part)) << 24)

typedef struct SbkObj {     /* a variable, or things without a name that the data points at */
    uint32_t addr, span;    /* its address there and its bytes; address 0: only the converter knows it */
    void *nat;              /* the native object */
    uint32_t size;          /* its bytes here */
    uint32_t count;         /* elements */
    uint32_t stride, nstride;
    uint32_t data;          /* 1: the cartridge has its value; 0: it starts out zero */
    uint32_t run0, nruns;   /* an element's units */
    const char *name;
} SbkObj;

typedef struct SbkFn {      /* a function the data points at */
    uint32_t addr;
    void *fn;
} SbkFn;

extern const uint64_t sbk_layout_hash;  /* of all the pack's bytes depend on (gen/layout.txt) */
extern const SbkRun sbk_runs[];
extern const SbkObj sbk_objs[];         /* by address, those without one last; no two overlap */
extern const int sbk_nobjs;
extern const SbkFn sbk_fns[];           /* by address */
extern const int sbk_nfns;
extern const SbkPart sbk_parts[];
extern const int sbk_nparts;
#endif
