/* Sounds that belong to a place. In a race everything asks for its sounds with
 * the place they come from; in every tick the scene of the sound works out how
 * loud each is heard, from the ears (cameras) of that tick, and has it played.
 * With one ear a sound also comes from left or right. */
#include "music.h"

#define OUT_OF_HEARING 0xC800000
#define NO_SONG 0xFFFF
#define WHOLE_TURN 0x2000
#define EFFECTS 312
#define USUAL_PRIORITY 4
#define FORGOTTEN (-1)              /* no channel */

extern u8 *sound_effects[EFFECTS];              /* the sounds' tracks */
extern s32 sound_effect_priorities[EFFECTS];    /* their priorities */

SoundState *sound_state;

/*
 * @routine 80056080 SoundSceneBegin
 * WHAT IT DOES: Begins the scene that makes the sound.
 * HOW: Takes its memory and has the bank of waves loaded.
 * Entry: nothing. Exit: nothing.
 */
void SoundSceneBegin(void) {
    sound_state = SceneGetMemory(sizeof(SoundState));
    sound_state->wave_bank = LoadPacked(FILE_PLACED_SOUND_BANK);
    SceneRunStep(SoundSceneSetUp);
}

/*
 * @routine 8005610C SoundSceneSetUp
 * WHAT IT DOES: Starts the music player and empties everything here.
 * HOW: Makes the task that looks after the song and lets the mixer set out.
 * Entry: nothing. Exit: nothing.
 */
void SoundSceneSetUp(void) {
    PlayerSetup setup;
    s32 i;

    SceneMakeTasks(1, 0, 0, 0, 0, 0, 0, 0);
    setup.bank = sound_state->wave_bank;
    setup.effects = sound_effects;
    setup.effect_priorities = sound_effect_priorities;
    MachineSoundLock();
    PlayerStart(&setup);
    MachineSoundUnlock();
    sound_state->song_state = SONG_NONE;
    sound_state->song_wanted = NO_SONG;
    sound_state->song_loaded = NO_SONG;
    sound_state->song_fade = 0;
    TaskStart(SongTaskIdle, 0, 0, 100);
    sound_state->serial = 0;
    for (i = 0; i < SOUND_CHANNELS; i++) {
        sound_state->handles[i] = 0;
    }
    sound_state->request_count = 0;
    sound_state->ear_count = 0;
    sound_state->near = 0x20;
    sound_state->far = 0xC80;
    MusicThreadStart();
    SceneRunStep(SoundSceneUpdate);
}

/*
 * WHAT IT DOES: Plays a sound that was asked for as it is heard.
 * HOW: By what the request says: once, on a channel, or going on there.
 * Entry: the request, its volume, its pan, the echo of the ear that hears it. Exit:
 *   nothing.
 */
static void RequestPlay(const SoundRequest *request, s32 volume, s32 pan, s32 reverb) {
    if (request->channel < 0) {
        SoundOnce(request->sound, volume, pan, request->priority, reverb);
    } else if (request->pitched != 0) {
        ChannelKeepPitched(request->sound, volume, pan, request->pitch, request->priority, request->channel, reverb);
    } else {
        ChannelPlay(request->sound, volume, pan, request->priority, request->channel, reverb);
    }
}

/*
 * WHAT IT DOES: How loud a sound is between the two ends of the fall.
 * Entry: its volume close by, how far off it is. Exit: the volume.
 */
static s32 VolumeAt(s32 volume, s32 distance) {
    s32 left;

    left = (sound_state->far - sound_state->near) - (distance - sound_state->near);
    return volume * left / (sound_state->far - sound_state->near);
}

/*
 * WHAT IT DOES: Where a place lies for an ear, from left to right.
 * HOW: By its angle; before and behind are alike.
 * Entry: the way there from the ear, the ear. Exit: 0 to 0x100, 0x80 in the middle.
 */
static s32 PanOfPlace(Vec3i *away, Xform *ear) {
    Vec3i seen;
    s32 angle;

    PointTurnBack(away, ear, &seen);
    angle = (-DirectionOfLine(seen.x, seen.z) + WHOLE_TURN / 4) & (WHOLE_TURN - 1);
    if (angle > WHOLE_TURN / 2) {
        angle = WHOLE_TURN - angle;
    }
    return angle >> 4;
}

/*
 * WHAT IT DOES: The way from an ear to a place, when that is not farther than a limit
 *   along any axis.
 * Entry: the place, the ear, the limit, where to put the way. Exit: 1, or 0 when it is
 *   too far.
 */
static s32 WithinReach(const Vec3i *at, const Xform *ear, s32 limit, Vec3i *away) {
    away->x = at->x - ear->t.x;
    away->y = at->y - ear->t.y;
    away->z = at->z - ear->t.z;
    return away->x < limit && away->x > -limit && away->y < limit && away->y > -limit && away->z < limit && away->z > -limit;
}

/*
 * WHAT IT DOES: Plays a sound as the only ear hears it.
 * HOW: Close by it comes the more from the middle the nearer it is. One that goes on is
 *   told to stop when nothing of it is left.
 * Entry: the request. Exit: nothing.
 */
static void HearWithOne(const SoundRequest *request) {
    Xform *ear = &sound_state->ears[0];
    s32 reverb = sound_state->ear_reverbs[0];
    Vec3i away;
    s32 distance;
    s32 volume;
    s32 pan;

    distance = OUT_OF_HEARING;
    if (WithinReach(&request->at, ear, OUT_OF_HEARING, &away)) {
        distance = LengthOfLine(away.x, away.y, away.z) >> 16;
    }
    if (distance < sound_state->near) {
        pan = PanOfPlace(&away, ear) - 0x80;
        pan = pan * distance / sound_state->near - 0x80;
        RequestPlay(request, request->volume, pan, reverb);
    } else if (distance < sound_state->far) {
        volume = VolumeAt(request->volume, distance);
        if (volume != 0) {
            RequestPlay(request, volume, PanOfPlace(&away, ear), reverb);
        } else if (request->pitched != 0) {
            MusicStopChannel(request->channel, 0);
        }
    }
}

/*
 * WHAT IT DOES: Plays a sound as several ears hear it.
 * HOW: The nearest one counts, and the sound comes from the middle.
 * Entry: the request. Exit: nothing.
 */
static void HearWithSeveral(const SoundRequest *request) {
    Vec3i away;
    s32 distance;
    s32 nearest;
    s32 reverb;
    s32 i;

    nearest = OUT_OF_HEARING;
    reverb = 0;
    for (i = 0; i < sound_state->ear_count; i++) {
        if (WithinReach(&request->at, &sound_state->ears[i], nearest, &away)) {
            distance = LengthOfLine(away.x, away.y, away.z);
            if (distance < nearest) {
                nearest = distance;
                reverb = sound_state->ear_reverbs[i];
            }
        }
    }
    nearest >>= 16;
    if (nearest < sound_state->near) {
        RequestPlay(request, request->volume, AS_WRITTEN, reverb);
    } else if (nearest < sound_state->far) {
        RequestPlay(request, VolumeAt(request->volume, nearest), AS_WRITTEN, reverb);
    }
}

/*
 * @routine 8005628C SoundSceneUpdate
 * WHAT IT DOES: Plays the tick's sounds as they are heard from the ears.
 * HOW: Forgets the channels that have fallen silent. Every sound's volume falls from near to far. A sound that goes on is told to stop when it is too far to be heard, but only with one ear. Runs in every tick: a sound that goes on follows its place.
 * Entry: nothing. Exit: nothing; the requests and ears are used up.
 */
void SoundSceneUpdate(void) {
    s32 i;

    if (MusicCountSounds() == 0) {
        sound_state->serial = 0;
    }
    for (i = 0; i < SOUND_CHANNELS; i++) {
        if (sound_state->handles[i] != 0 && MusicIsPlaying(sound_state->handles[i]) == 0) {
            sound_state->handles[i] = 0;
        }
    }
    if (sound_state->ear_count != 0) {
        for (i = 0; i < sound_state->request_count; i++) {
            if (sound_state->ear_count == 1) {
                HearWithOne(&sound_state->requests[i]);
            } else {
                HearWithSeveral(&sound_state->requests[i]);
            }
        }
    }
    sound_state->request_count = 0;
    sound_state->ear_count = 0;
}

/*
 * WHAT IT DOES: Puts an ear up in the next free place, if there is one.
 * Entry: the ear's turn and place, its echo, its number. Exit: nothing.
 */
static void EarPut(const Xform *ear, s32 reverb, s8 id) {
    s32 number = sound_state->ear_count;

    if (number < SOUND_EARS) {
        sound_state->ear_ids[number] = id;
        sound_state->ears[number] = *ear;
        sound_state->ear_reverbs[number] = reverb;
        sound_state->ear_count++;
    }
}

/*
 * WHAT IT DOES: Moves the ear with a number, if it is up.
 * Entry: the ear's turn and place, its number. Exit: 1, or 0 when it is not up.
 */
static s32 EarMove(const Xform *ear, s8 id) {
    s32 i;

    for (i = 0; i < sound_state->ear_count; i++) {
        if (sound_state->ear_ids[i] == id) {
            sound_state->ears[i] = *ear;
            return 1;
        }
    }
    return 0;
}

/*
 * @routine 80056914 SoundAddEar
 * WHAT IT DOES: Puts an ear up for this tick, one that has no number.
 * HOW: Copies it to the next free place, if there is one.
 * Entry: the ear's turn and place. Exit: nothing.
 */
void SoundAddEar(Xform *ear) {
    EarPut(ear, 0, -1);
}

/*
 * @routine 80056990 SoundSetReach
 * WHAT IT DOES: Sets how far sounds are heard.
 * HOW: Stores both ends of the fall.
 * Entry: up to where they have full volume, from where on they are not heard. Exit: nothing.
 */
void SoundSetReach(s32 near, s32 far) {
    sound_state->far = far;
    sound_state->near = near;
}

/*
 * @routine 800569A4 SoundPutEar
 * WHAT IT DOES: Puts an ear up for this tick, or moves it when it is up already.
 * HOW: Looks its number up first.
 * Entry: the ear's turn and place, its number. Exit: nothing.
 */
void SoundPutEar(Xform *ear, s8 id) {
    if (!EarMove(ear, id)) {
        EarPut(ear, 0, id);
    }
}

/*
 * @routine 80056A88 SoundPutEarWithEcho
 * WHAT IT DOES: Puts an ear up for this tick that hears an echo, or moves it.
 * HOW: As SoundPutEar; moving it leaves its echo as it was.
 * Entry: the ear's turn and place, its echo, its number. Exit: nothing.
 */
void SoundPutEarWithEcho(Xform *ear, u8 reverb, s8 id) {
    if (!EarMove(ear, id)) {
        EarPut(ear, reverb, id);
    }
}

/*
 * WHAT IT DOES: Fills the next request, if there is room for one more.
 * Entry: the place, the sound, its priority, its channel, whether it goes on, its pitch,
 *   its volume. Exit: nothing.
 */
static void RequestAdd(const Vec3i *at, s32 sound, s32 priority, s32 channel, s32 pitched, f32 pitch, s32 volume) {
    SoundRequest *request;

    if (sound_state->request_count < SOUND_REQUESTS) {
        request = &sound_state->requests[sound_state->request_count++];
        request->at = *at;
        request->sound = sound;
        request->channel = channel;
        request->priority = priority;
        request->pitched = pitched;
        request->pitch = pitch;
        request->volume = volume;
    }
}

/*
 * @routine 80056B7C SoundAt
 * WHAT IT DOES: Asks for a sound at a place, once.
 * HOW: Fills the next request, if there is room for one more. Priority 4, full volume.
 * Entry: the place, the sound. Exit: nothing.
 */
void SoundAt(Vec3i *at, s32 sound) {
    RequestAdd(at, sound, USUAL_PRIORITY, FORGOTTEN, 0, 0.0f, AS_WRITTEN);
}

/*
 * @routine 80056C6C SoundAtOnChannel
 * WHAT IT DOES: Asks for a sound at a place on a channel of its own. Nothing is known to call it.
 * HOW: Fills the next request, if there is room for one more. Priority 4, full volume.
 * Entry: the place, the sound, the channel. Exit: nothing.
 */
void SoundAtOnChannel(Vec3i *at, s32 sound, s32 channel) {
    RequestAdd(at, sound, USUAL_PRIORITY, channel, 0, 0.0f, AS_WRITTEN);
}

/*
 * @routine 80056D64 SoundAtWithPriority
 * WHAT IT DOES: Asks for a sound at a place on a channel, with a priority. The riders' voices come this way.
 * HOW: Fills the next request, if there is room for one more.
 * Entry: the place, the sound, its priority, the channel. Exit: nothing.
 */
void SoundAtWithPriority(Vec3i *at, s32 sound, s32 priority, s32 channel) {
    RequestAdd(at, sound, priority, channel, 0, 0.0f, AS_WRITTEN);
}

/*
 * @routine 80056E64 SoundAtPitched
 * WHAT IT DOES: Asks for a sound at a place that goes on, at a pitch. Nothing is known to call it.
 * HOW: Fills the next request, if there is room for one more. Full volume.
 * Entry: the place, the sound, its pitch, its priority, the channel. Exit: nothing.
 */
void SoundAtPitched(Vec3i *at, s32 sound, f32 pitch, s32 priority, s32 channel) {
    RequestAdd(at, sound, priority, channel, 1, pitch, AS_WRITTEN);
}

/*
 * @routine 80056F8C SoundAtPitchedWithVolume
 * WHAT IT DOES: Asks for a sound at a place that goes on, at a pitch and a volume.
 * HOW: Fills the next request, if there is room for one more.
 * Entry: the place, the sound, its pitch, its priority, the channel, its volume. Exit: nothing.
 */
void SoundAtPitchedWithVolume(Vec3i *at, s32 sound, f32 pitch, s32 priority, s32 channel, s32 volume) {
    RequestAdd(at, sound, priority, channel, 1, pitch, volume);
}

/*
 * @routine 800570BC SoundCountStarted
 * WHAT IT DOES: Counts a sound that was started.
 * HOW: The count is added to the priority of the next one, below its top byte.
 * Entry: nothing. Exit: nothing.
 */
void SoundCountStarted(void) {
    sound_state->serial = (sound_state->serial + 1) & 0xFFFFFF;
}
