/* What the riders shout. Each of the nine has a voice of his own, and a table
 * for each occasion says which sound it is. It comes from where he is, on a
 * channel of his own. */
#include "sbk2.h"

#define VOICES 9
#define VOICE_PRIORITY 5
#define FIRST_VOICE_CHANNEL 4

extern u16 voice_first_of_three[10];
extern u16 voice_second_of_three[10];
extern u16 voice_third_of_three[10];
extern u16 voices_fourth[10];
extern u16 voice_shot_hit[10];
extern u16 voice_fast_helper[10];
extern u16 voices_seventh[10];
extern u16 voices_eighth[10];
extern u16 voices_ninth[10];
extern u16 voices_tenth[10];
extern u16 voices_eleventh[10];
extern u16 voices_twelfth[10];

u8 RandomNext(void);
void SoundAtWithPriority(Vec3i *at, s32 sound, s32 priority, s32 channel);
void RiderFaceSet(Player *p, s32 face, s32 frames);

/*
 * @routine 80059ADC VoiceOneOfThree
 * WHAT IT DOES: Has a rider shout one of three things, by lot.
 * HOW: Three tables; riders without a voice stay silent.
 * Entry: the rider. Exit: nothing.
 */
void VoiceOneOfThree(Player *p) {
    if (p->body_kind < VOICES) {
        switch (RandomNext() % 3) {
        case 0:
            SoundAtWithPriority((Vec3i *)&p->place_x, voice_first_of_three[p->body_kind], VOICE_PRIORITY, p->rider_number + FIRST_VOICE_CHANNEL);
            break;
        case 1:
            SoundAtWithPriority((Vec3i *)&p->place_x, voice_second_of_three[p->body_kind], VOICE_PRIORITY, p->rider_number + FIRST_VOICE_CHANNEL);
            break;
        case 2:
            SoundAtWithPriority((Vec3i *)&p->place_x, voice_third_of_three[p->body_kind], VOICE_PRIORITY, p->rider_number + FIRST_VOICE_CHANNEL);
            break;
        }
    }
}

/*
 * @routine 80059BD4 VoiceWhenFreeFourth
 * WHAT IT DOES: Has a rider shout on the fourth occasion.
 * HOW: Only when nothing is happening to him.
 * Entry: the rider. Exit: nothing.
 */
void VoiceWhenFreeFourth(Player *p) {
    if (p->body_kind < VOICES && p->hurt_flags == 0) {
        SoundAtWithPriority((Vec3i *)&p->place_x, voices_fourth[p->body_kind], VOICE_PRIORITY, p->rider_number + FIRST_VOICE_CHANNEL);
    }
}

/*
 * @routine 80059C24 VoiceShotHit
 * WHAT IT DOES: Has a rider shout because his shot hit.
 * HOW: Only when nothing is happening to him. He pulls a face for 15 frames too.
 * Entry: the rider. Exit: nothing.
 */
void VoiceShotHit(Player *p) {
    if (p->body_kind < VOICES && p->hurt_flags == 0) {
        SoundAtWithPriority((Vec3i *)&p->place_x, voice_shot_hit[p->body_kind], VOICE_PRIORITY, p->rider_number + FIRST_VOICE_CHANNEL);
        RiderFaceSet(p, 1, 15);
    }
}

/*
 * @routine 80059C90 VoiceFastHelper
 * WHAT IT DOES: Has a rider shout as the fast helper takes hold of him.
 * HOW: Only when nothing is happening to him.
 * Entry: the rider. Exit: nothing.
 */
void VoiceFastHelper(Player *p) {
    if (p->body_kind < VOICES && p->hurt_flags == 0) {
        SoundAtWithPriority((Vec3i *)&p->place_x, voice_fast_helper[p->body_kind], VOICE_PRIORITY, p->rider_number + FIRST_VOICE_CHANNEL);
    }
}

/*
 * @routine 80059CE0 VoiceWhenFreeSeventh
 * WHAT IT DOES: Has a rider shout on the seventh occasion.
 * HOW: Only when nothing is happening to him.
 * Entry: the rider. Exit: nothing.
 */
void VoiceWhenFreeSeventh(Player *p) {
    if (p->body_kind < VOICES && p->hurt_flags == 0) {
        SoundAtWithPriority((Vec3i *)&p->place_x, voices_seventh[p->body_kind], VOICE_PRIORITY, p->rider_number + FIRST_VOICE_CHANNEL);
    }
}

/*
 * @routine 80059D30 VoiceOneOfTwo
 * WHAT IT DOES: Has a rider shout one of two things, by lot.
 * HOW: Two tables.
 * Entry: the rider. Exit: nothing.
 */
void VoiceOneOfTwo(Player *p) {
    if (p->body_kind < VOICES) {
        if (RandomNext() & 1) {
            SoundAtWithPriority((Vec3i *)&p->place_x, voices_eighth[p->body_kind], VOICE_PRIORITY, p->rider_number + FIRST_VOICE_CHANNEL);
        } else {
            SoundAtWithPriority((Vec3i *)&p->place_x, voices_ninth[p->body_kind], VOICE_PRIORITY, p->rider_number + FIRST_VOICE_CHANNEL);
        }
    }
}

/*
 * @routine 80059DB8 VoiceTenth
 * WHAT IT DOES: Has a rider shout on the tenth occasion.
 * HOW: One table; riders without a voice stay silent.
 * Entry: the rider. Exit: nothing.
 */
void VoiceTenth(Player *p) {
    if (p->body_kind < VOICES) {
        SoundAtWithPriority((Vec3i *)&p->place_x, voices_tenth[p->body_kind], VOICE_PRIORITY, p->rider_number + FIRST_VOICE_CHANNEL);
    }
}

/*
 * @routine 80059DFC VoiceEleventh
 * WHAT IT DOES: Has a rider shout on the eleventh occasion.
 * HOW: One table; riders without a voice stay silent.
 * Entry: the rider. Exit: nothing.
 */
void VoiceEleventh(Player *p) {
    if (p->body_kind < VOICES) {
        SoundAtWithPriority((Vec3i *)&p->place_x, voices_eleventh[p->body_kind], VOICE_PRIORITY, p->rider_number + FIRST_VOICE_CHANNEL);
    }
}

/*
 * @routine 80059E40 VoiceTwelfth
 * WHAT IT DOES: Has a rider shout on the twelfth occasion.
 * HOW: One table; riders without a voice stay silent.
 * Entry: the rider. Exit: nothing.
 */
void VoiceTwelfth(Player *p) {
    if (p->body_kind < VOICES) {
        SoundAtWithPriority((Vec3i *)&p->place_x, voices_twelfth[p->body_kind], VOICE_PRIORITY, p->rider_number + FIRST_VOICE_CHANNEL);
    }
}
