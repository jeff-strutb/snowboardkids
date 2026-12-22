/* unpack.c: a packed file, unpacked. It begins with its full size, a byte that tells
 * the kind, and the counts the Huffman code is built from; under the code the bytes
 * lie as they are, or with repeats named: a pair of bytes whose first is 0 is the
 * second one, any other is a length (4 bits) and how far back to copy from (12 bits).
 * (system/unpack.c of the game, over bytes in place of the cartridge.) */
#include <stdlib.h>
#include "convert.h"

#define NONE -1
#define HEADER_BYTES 5
#define NODES 512

/* One node of the code's tree. */
typedef struct Node {
    s16 weight;     /* as wide as the game has it */
    s16 zero;       /* where a 0 bit leads */
    s16 one;        /* where a 1 bit leads */
    s16 value;      /* the byte it stands for, NONE when it has branches */
} Node;

typedef struct Packed {
    const u8 *at;
    const u8 *end;
    u32 bits;       /* the byte the bits are taken from, highest first */
    s32 left;       /* bits left in it */
    Node nodes[NODES];
    s32 node_count;
    s16 waiting[NODES]; /* the nodes to be joined, the heaviest first */
    s32 waiting_count;
} Packed;

static u32 NextByte(Packed *p) {
    if (p->at >= p->end) {
        conv_stop("a packed file ends too early");
    }
    return *p->at++;
}

static u32 NextBit(Packed *p) {
    if (p->left == 0) {
        p->bits = NextByte(p);
        p->left = 8;
    }
    p->left--;
    return (p->bits >> p->left) & 1;
}

/* a new node, waiting behind every one as heavy as it */
static void NodeAdd(Packed *p, s32 weight, s32 zero, s32 one, s32 value) {
    Node *node;
    s32 at;
    s32 i;

    if (p->node_count == NODES) {
        conv_stop("a packed file's code has too many nodes");
    }
    node = &p->nodes[p->node_count];
    node->weight = weight;
    node->zero = zero;
    node->one = one;
    node->value = value;
    for (at = 0; at < p->waiting_count; at++) {
        if (p->nodes[p->waiting[at]].weight < node->weight) {
            break;
        }
    }
    for (i = p->waiting_count; i > at; i--) {
        p->waiting[i] = p->waiting[i - 1];
    }
    p->waiting[at] = p->node_count;
    p->waiting_count++;
    p->node_count++;
}

/* the counts, in runs of bytes that follow each other, then the tree: the two
 * lightest are joined until one is left */
static void TreeBuild(Packed *p) {
    s32 first;
    s32 last;
    s32 i;
    s32 runs;
    s32 light;
    s32 heavy;

    for (runs = 0;; runs++) {
        first = NextByte(p);
        if (runs != 0 && first == 0) {
            break;
        }
        last = NextByte(p);
        for (i = first; i <= last; i++) {
            NodeAdd(p, NextByte(p), NONE, NONE, i);
        }
    }
    if (p->waiting_count == 0) {
        conv_stop("a packed file has no code");
    }
    while (p->waiting_count >= 2) {
        light = p->waiting[--p->waiting_count];
        heavy = p->waiting[--p->waiting_count];
        NodeAdd(p, p->nodes[light].weight + p->nodes[heavy].weight, heavy, light, NONE);
    }
}

static u32 NextValue(Packed *p) {
    s32 at;

    at = p->node_count - 1;
    while (p->nodes[at].value == NONE) {
        at = NextBit(p) ? p->nodes[at].one : p->nodes[at].zero;
    }
    return p->nodes[at].value;
}

u8 *conv_unpack(const u8 *packed, u32 packed_size, u32 *size) {
    static Packed state;
    Packed *p;
    u8 *out;
    u32 full;
    u32 at;
    u32 pair;
    u32 back;
    u32 i;

    p = &state;
    memset(p, 0, sizeof(*p));
    if (packed_size <= HEADER_BYTES) {
        conv_stop("a packed file of %u bytes", packed_size);
    }
    full = sbk_rd32(packed);
    if (full == 0 || full > 0x800000) {
        conv_stop("a packed file says it holds %u bytes", full);
    }
    p->at = packed + HEADER_BYTES;
    p->end = packed + packed_size;
    TreeBuild(p);
    out = malloc(full);
    if (out == NULL) {
        conv_stop("out of memory");
    }
    at = 0;
    while (at < full) {
        if (packed[4] == 0) {
            out[at++] = NextValue(p);
            continue;
        }
        pair = NextValue(p) << 8;
        pair |= NextValue(p);
        if (pair < 0x100) {
            out[at++] = pair;
            continue;
        }
        back = pair & 0xFFF;
        if (back == 0 || back > at) {
            conv_stop("a packed file repeats what lies before its start");
        }
        for (i = 0; i < pair >> 12 && at < full; i++, at++) {
            out[at] = out[at - back];
        }
    }
    *size = full;
    return out;
}
