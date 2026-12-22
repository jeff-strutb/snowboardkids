/* Files out of the ROM: as they are, or packed by a Huffman code, with or
 * without repeats named under it. A packed file begins with its full size, a
 * byte that tells the kind, and the counts the code is built from. */
#include "sbk.h"

#define NONE -1
#define SPARE_BLOCK 0x20
#define HEADER_BYTES 5

/* One node of the code's tree. While it waits to be joined with another it
 * also stands in a list, the heaviest first. */
typedef struct Node {
    s16 next;   /* the next lighter one */
    s16 prev;
    s16 weight;
    s16 zero;   /* where a 0 bit leads */
    s16 one;    /* where a 1 bit leads */
    s16 value;  /* the byte it stands for, NONE when it has branches */
} Node; /* 0xC */

typedef struct PackHeader {
    s32 size;   /* unpacked */
    u8 repeats; /* 0 for the code alone */
    u8 pad05[3];
} PackHeader;

extern s16 unpack_heaviest;          /* the heaviest node of the list */
extern s16 unpack_lightest;          /* the lightest */
extern s16 unpack_waiting;          /* how many there are */
extern PackHeader pack_header;
extern Node unpack_nodes[512];
extern s32 unpack_node_count;          /* nodes made */
extern s16 loaded_blocks[];

s32 MemoryTake(s32 size);
s32 MemoryGive(s32 block);
u8 *MemoryAddress(s32 block);
void CartRead(u8 *rom, void *to, s32 size);

/*
 * @routine 800431B0 UnpackListAdd
 * WHAT IT DOES: Puts a node into the list, behind every node as heavy as it.
 * HOW: Walks from the heaviest to the first lighter one and links it in before.
 * Entry: the node's number. Exit: nothing.
 */
void UnpackListAdd(s16 node) {
    s32 at;

    unpack_waiting++;
    at = unpack_heaviest;
    if (at == NONE) {
        unpack_nodes[node].next = unpack_lightest;
        unpack_nodes[node].prev = unpack_heaviest;
        unpack_heaviest = node;
        unpack_lightest = node;
    } else {
        while (at >= 0) {
            if (unpack_nodes[at].weight < unpack_nodes[node].weight) {
                break;
            }
            at = unpack_nodes[at].next;
        }
        if (at == NONE) {
            unpack_nodes[unpack_lightest].next = node;
            unpack_nodes[node].next = NONE;
            unpack_nodes[node].prev = unpack_lightest;
            unpack_lightest = node;
        } else {
            unpack_nodes[node].next = at;
            unpack_nodes[node].prev = unpack_nodes[at].prev;
            unpack_nodes[at].prev = node;
            if (unpack_nodes[node].prev == NONE) {
                unpack_heaviest = node;
            } else {
                unpack_nodes[unpack_nodes[node].prev].next = node;
            }
        }
    }
}

/*
 * @routine 8004331C UnpackListRemove
 * WHAT IT DOES: Takes a node out of the list.
 * HOW: Joins its neighbours, or moves the list's ends.
 * Entry: the node's number. Exit: nothing.
 */
void UnpackListRemove(s16 node) {
    if (unpack_heaviest != NONE) {
        unpack_waiting--;
        if (unpack_nodes[node].prev != NONE) {
            unpack_nodes[unpack_nodes[node].prev].next = unpack_nodes[node].next;
        } else {
            unpack_heaviest = unpack_nodes[node].next;
        }
        if (unpack_nodes[node].next != NONE) {
            unpack_nodes[unpack_nodes[node].next].prev = unpack_nodes[node].prev;
        } else {
            unpack_lightest = unpack_nodes[node].prev;
        }
    }
}

/*
 * @routine 800433D8 UnpackData
 * WHAT IT DOES: Unpacks a file.
 * HOW: Reads the counts, in runs of a first and a last value and a count for each,
 *   up to a first value of 0; a last value below the first starts the run anew.
 *   Joins the two lightest nodes until one is left, the tree's root. Then each
 *   value is the way from the root to a leaf, bit by bit, high bits first. With
 *   repeats the values come in pairs: a first of 0 gives the second as it is,
 *   any other gives four bits of length and twelve of distance.
 * Entry: repeats, the header's kind; in, just behind the header; out; size, how
 *   many bytes to make. Exit: nothing.
 */
void UnpackData(u8 repeats, u8 *in, u8 *out, s32 size) {
    u8 *data;
    s32 taken;
    s32 first;
    s32 last;
    s32 i;
    s32 j;
    s32 bit;
    s32 root;
    s32 test;
    s32 made;
    s32 length;
    s32 from;
    u8 high;
    u8 low;

    unpack_heaviest = NONE;
    unpack_lightest = NONE;
    unpack_waiting = 0;
    unpack_node_count = 0;
    taken = 0;
    data = in;
    while (1) {
        first = data[taken];
        taken++;
        if (taken != 1 && first == 0) {
            break;
        }
        last = data[taken];
        taken++;
        for (i = first; i <= last; i++) {
            unpack_nodes[unpack_node_count].weight = data[taken];
            taken++;
            unpack_nodes[unpack_node_count].zero = NONE;
            unpack_nodes[unpack_node_count].one = NONE;
            unpack_nodes[unpack_node_count].value = i;
            UnpackListAdd(unpack_node_count);
            unpack_node_count++;
        }
    }
    while (1) {
        if (unpack_waiting < 2) {
            break;
        }
        first = unpack_lightest;
        UnpackListRemove(unpack_lightest);
        last = unpack_lightest;
        UnpackListRemove(unpack_lightest);
        unpack_nodes[unpack_node_count].weight = unpack_nodes[last].weight + unpack_nodes[first].weight;
        unpack_nodes[unpack_node_count].zero = last;
        unpack_nodes[unpack_node_count].one = first;
        unpack_nodes[unpack_node_count].value = NONE;
        UnpackListAdd(unpack_node_count);
        unpack_node_count++;
    }
    bit = 0;
    made = 0;
    if (repeats == 0) {
        do {
            i = unpack_node_count - 1;
            while (1) {
                if (unpack_nodes[i].value != NONE) {
                    high = unpack_nodes[i].value;
                    break;
                }
                if (bit == 8) {
                    taken++;
                    bit = 0;
                }
                test = data[taken] & (1 << (7 - bit));
                bit++;
                if (test == 0) {
                    i = unpack_nodes[i].zero;
                } else {
                    i = unpack_nodes[i].one;
                }
            }
            out[made] = high;
            made++;
        } while (made != size);
    } else {
        while (1) {
            root = unpack_node_count - 1;
            i = root;
            while (1) {
                if (unpack_nodes[i].value != NONE) {
                    high = unpack_nodes[i].value;
                    break;
                }
                if (bit == 8) {
                    taken++;
                    bit = 0;
                }
                test = data[taken] & (1 << (7 - bit));
                bit++;
                if (test == 0) {
                    i = unpack_nodes[i].zero;
                } else {
                    i = unpack_nodes[i].one;
                }
            }
            i = root;
            while (1) {
                if (unpack_nodes[i].value != NONE) {
                    low = unpack_nodes[i].value;
                    break;
                }
                if (bit == 8) {
                    taken++;
                    bit = 0;
                }
                test = data[taken] & (1 << (7 - bit));
                bit++;
                if (test == 0) {
                    i = unpack_nodes[i].zero;
                } else {
                    i = unpack_nodes[i].one;
                }
            }
            if (high == 0) {
                out[made] = low;
                made++;
            } else {
                length = (high >> 4) & 0xF;
                from = made - (((high << 8) | low) & 0xFFF);
                for (j = 0; j < length; made++, j++) {
                    out[made] = out[from + j];
                }
            }
            if (made >= size) {
                break;
            }
        }
    }
}

/*
 * @routine 800437F0 FileLoadPacked
 * WHAT IT DOES: Loads a packed file into a block of its own.
 * HOW: Reads the header for the size, takes a block for the file and one for its
 *   packed form, reads that, unpacks it and gives its block back.
 * Entry: where the file starts and ends in the ROM; the place in loaded_blocks that
 *   is to hold the block's number. Exit: nothing.
 */
void FileLoadPacked(u8 *start, u8 *end, s32 slot) {
    u8 *packed;
    u8 *data;
    u8 *file;

    CartRead(start, &pack_header, sizeof(PackHeader));
    loaded_blocks[slot] = MemoryTake(pack_header.size);
    loaded_blocks[SPARE_BLOCK] = MemoryTake(end - start);
    packed = MemoryAddress(loaded_blocks[SPARE_BLOCK]);
    CartRead(start, packed, end - start);
    data = MemoryAddress(loaded_blocks[SPARE_BLOCK]) + HEADER_BYTES;
    file = MemoryAddress(loaded_blocks[slot]);
    UnpackData(pack_header.repeats, data, file, pack_header.size);
    MemoryAddress(loaded_blocks[slot]);
    loaded_blocks[SPARE_BLOCK] = MemoryGive(loaded_blocks[SPARE_BLOCK]);
}

/*
 * @routine 800438EC FileLoad
 * WHAT IT DOES: Loads a file that is not packed into a block of its own.
 * HOW: Takes a block of the file's size and reads the ROM into it.
 * Entry: where the file starts and ends in the ROM; the place in loaded_blocks that
 *   is to hold the block's number. Exit: nothing.
 */
void FileLoad(u8 *start, u8 *end, s32 slot) {
    u8 *file;
    s32 unused1;
    s32 unused2;

    loaded_blocks[slot] = MemoryTake(end - start);
    file = MemoryAddress(loaded_blocks[slot]);
    CartRead(start, file, end - start);
}
