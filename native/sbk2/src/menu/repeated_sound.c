/* Sounds a cutscene plays several times, one task for each. */
#include "sbk2.h"

typedef struct RepeatedSound {
    /* 0x0 */ s16 sound;
    /* 0x2 */ s16 volume;
    /* 0x4 */ s16 pan;
    /* 0x6 */ s16 count;
    /* 0x8 */ s16 length;
    /* 0xA */ s16 interval;
    /* 0xC */ s16 frame;
} RepeatedSound;
TASK_FITS(RepeatedSound);

typedef struct RepeatedSoundAt {
    /* 0x0 */ s16 sound;
    /* 0x2 */ s16 volume;
    /* 0x4 */ s16 count;
    /* 0x6 */ s16 length;
    /* 0x8 */ s16 interval;
    /* 0xA */ s16 frame;
    /* 0xC */ Actor *figure;
} RepeatedSoundAt;
TASK_FITS(RepeatedSoundAt);

extern s8 repeated_sounds_stop;     /* 1: all of them are to end */

/*
 * @routine 860B57E0 RepeatedSoundStopAll
 * WHAT IT DOES: Stops all repeated sounds. Nothing is known to reach it.
 * HOW: Sets a mark their tasks look at.
 * Entry: nothing. Exit: nothing.
 */
void RepeatedSoundStopAll(void) {
    repeated_sounds_stop = 1;
}

/*
 * @routine 860B57F0 RepeatedSoundMake
 * WHAT IT DOES: Plays a sound several times.
 * HOW: Makes a task for it.
 * Entry: the sound, its volume, its side, how many times, its length or 0, the steps from one to the next. Exit: nothing.
 */
void RepeatedSoundMake(s16 sound, s16 volume, s16 pan, s16 count, s16 length, s16 interval) {
    RepeatedSound *repeat;

    if (interval < 1) {
        interval = 1;
    }
    repeat = TaskStart(RepeatedSoundInit, 0, 0, 0);
    if (repeat != NULL) {
        repeat->sound = sound;
        repeat->volume = volume;
        repeat->pan = pan;
        repeat->count = count;
        repeat->length = length;
        repeat->interval = interval;
        repeat->frame = 0;
    }
}

/*
 * @routine 860B5898 RepeatedSoundInit
 * WHAT IT DOES: Starts a repeated sound's task.
 * HOW: Takes the mark to stop back.
 * Entry: nothing it uses. Exit: nothing.
 */
void RepeatedSoundInit(void *task) {
    TaskSetEnd(RepeatedSoundFree);
    repeated_sounds_stop = 0;
    TaskSetStep(RepeatedSoundUpdate);
}

/*
 * @routine 860B58D0 RepeatedSoundUpdate
 * WHAT IT DOES: Plays a repeated sound when it is due.
 * HOW: Counts steps and plays when the interval goes into them; ends after the last time or when all are to stop.
 * Entry: the repeated sound. Exit: nothing.
 */
void RepeatedSoundUpdate(RepeatedSound *repeat) {
    if (repeat->count == 0 || repeated_sounds_stop) {
        TaskEnd();
        return;
    }
    if (!TickWhole()) {
        return;     /* it is due by whole steps only */
    }
    if (repeat->frame % repeat->interval == 0) {
        CutsceneSoundPlay(repeat->sound, repeat->volume, repeat->pan, repeat->length);
        repeat->count--;
    }
    repeat->frame++;
}

/*
 * @routine 860B5984 RepeatedSoundFree
 * WHAT IT DOES: What a repeated sound does when its task ends: nothing.
 * HOW: Empty.
 * Entry: nothing it uses. Exit: nothing.
 */
void RepeatedSoundFree(void *task) {
}

/*
 * @routine 860B598C RepeatedSoundMakeAt
 * WHAT IT DOES: Plays a sound several times where a figure stands.
 * HOW: Makes a task for it.
 * Entry: the sound, its volume, how many times, its length or 0, the steps from one to the next, the figure. Exit: nothing.
 */
void RepeatedSoundMakeAt(s16 sound, s16 volume, s16 count, s16 length, s16 interval, Actor *figure) {
    RepeatedSoundAt *repeat;

    if (interval < 1) {
        interval = 1;
    }
    repeat = TaskStart(RepeatedSoundInitAt, 0, 0, 0);
    if (repeat != NULL) {
        repeat->sound = sound;
        repeat->volume = volume;
        repeat->count = count;
        repeat->length = length;
        repeat->interval = interval;
        repeat->frame = 0;
        repeat->figure = figure;
    }
}

/*
 * @routine 860B5A34 RepeatedSoundInitAt
 * WHAT IT DOES: Starts the task of a repeated sound at a figure.
 * HOW: Takes the mark to stop back.
 * Entry: nothing it uses. Exit: nothing.
 */
void RepeatedSoundInitAt(void *task) {
    TaskSetEnd(RepeatedSoundFreeAt);
    repeated_sounds_stop = 0;
    TaskSetStep(RepeatedSoundUpdateAt);
}

/*
 * @routine 860B5A6C RepeatedSoundUpdateAt
 * WHAT IT DOES: Plays a repeated sound at a figure when it is due.
 * HOW: As RepeatedSoundUpdate.
 * Entry: the repeated sound. Exit: nothing.
 */
void RepeatedSoundUpdateAt(RepeatedSoundAt *repeat) {
    if (repeat->count == 0 || repeated_sounds_stop) {
        TaskEnd();
        return;
    }
    if (!TickWhole()) {
        return;     /* it is due by whole steps only */
    }
    if (repeat->frame % repeat->interval == 0) {
        CutsceneSoundPlayAt(repeat->sound, repeat->volume, repeat->length, repeat->figure);
        repeat->count--;
    }
    repeat->frame++;
}

/*
 * @routine 860B5B20 RepeatedSoundFreeAt
 * WHAT IT DOES: What a repeated sound at a figure does when its task ends: nothing.
 * HOW: Empty.
 * Entry: nothing it uses. Exit: nothing.
 */
void RepeatedSoundFreeAt(void *task) {
}
