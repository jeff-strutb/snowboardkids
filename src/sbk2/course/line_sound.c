/* A sound that is heard when the first rider of each lap comes past one part of
 * the course. */
#include "sbk2.h"

typedef struct Race {
    /* 0x00 */ u8 pad00[0x10];
    /* 0x10 */ Player *riders;
    /* 0x14 */ u8 pad14[0x4B];
    /* 0x5F */ u8 rider_count;
} Race;

typedef struct LineSound {
    /* 0x0 */ s16 lap;   /* the lap that still waits for its sound */
} LineSound;

void TaskSetStep(void (*update)());
void SoundOnceFullEcho(s32 sound, s32 priority);

void LineSoundRun(LineSound *task);

/*
 * @routine 870BBAF8 LineSoundSetUp
 * WHAT IT DOES: Sets up the sound of the passing riders.
 * HOW: Waits for the first lap.
 * Entry: the task. Exit: nothing.
 */
void LineSoundSetUp(LineSound *task) {
    task->lap = 0;
    TaskSetStep(LineSoundRun);
}

/*
 * @routine 870BBB1C LineSoundRun
 * WHAT IT DOES: Plays the sound when a rider on the awaited lap comes to ground cells 0x95 to 0xA1.
 * HOW: Goes through the riders and counts the lap on at once, so that the sound comes once a lap.
 * Entry: the task. Exit: nothing.
 */
void LineSoundRun(LineSound *task) {
    Race *race;
    s32 i;

    race = SceneMemory();
    for (i = 0; i < race->rider_count; i++) {
        if (race->riders[i].lap == task->lap && race->riders[i].ground_cell >= 0x95 && race->riders[i].ground_cell < 0xA2) {
            task->lap++;
            SoundOnceFullEcho(0x4D, 6);
        }
    }
}
