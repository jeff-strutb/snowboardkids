/* snow_tracks.h: the marks boards leave on the ground, as snow_tracks.c hands them
 * to track_draw.c. */
#ifndef SNOW_TRACKS_H
#define SNOW_TRACKS_H

/* one strip in the list of its image */
typedef struct TrackStrip {
    struct TrackStrip *next;
    Vec3i *pos;
    Vtx *shape;
    Mtx *mtx;
    u8 moved; /* its matrix must be made again */
} TrackStrip;

extern TrackStrip *track_lists[4];       /* per image, the strips to draw */

#endif
