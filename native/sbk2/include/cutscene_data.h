/* cutscene_data.h: what the commands of a cutscene are given (CutsceneEvent.data). A
 * script comes from the cartridge, so each record has the cartridge's fields, order and
 * sizes; which one an event holds is said by its group and command, as
 * src/menu/cutscene_commands.c lists them. The converter turns each field round by the
 * same table (build-notes/menu.md). */
#ifndef CUTSCENE_DATA_H
#define CUTSCENE_DATA_H
#include "types.h"

/* the actors' commands */
typedef struct ActorPlace {
    /* 0x00 */ Vec3i to;
    /* 0x0C */ s16 turn;
    /* 0x0E */ s16 motion;
    /* 0x10 */ s8 signal;
    /* 0x11 */ s8 repeat;
    /* 0x12 */ s16 next_motion;
    /* 0x14 */ s8 lean;
    /* 0x16 */ s16 pitch;
    /* 0x18 */ s16 roll;
} ActorPlace;

typedef struct ActorMove {
    /* 0x00 */ Vec3i to;
    /* 0x0C */ s16 turn;
    /* 0x0E */ s16 frames;
    /* 0x10 */ s16 motion;
    /* 0x12 */ s8 signal;
    /* 0x13 */ s8 repeat;
    /* 0x14 */ s16 next_motion;
    /* 0x16 */ s8 option;                   /* what they mean is the command's */
    /* 0x17 */ s8 option2;
} ActorMove;

typedef struct ActorAnime {
    /* 0x0 */ s16 motion;
    /* 0x2 */ s8 signal;
    /* 0x3 */ s8 repeat;
    /* 0x4 */ s16 next_motion;
} ActorAnime;

typedef struct ActorSwitch {
    /* 0x0 */ s8 unk0;
    /* 0x1 */ s8 value;
    /* 0x2 */ s16 on;
} ActorSwitch;

typedef struct ActorTurn {
    /* 0x0 */ s16 turn;
    /* 0x2 */ s16 motion;
    /* 0x4 */ s16 next_motion;
    /* 0x6 */ s16 frames;
    /* 0x8 */ s16 way;
    /* 0xA */ s16 pace;
} ActorTurn;

typedef struct ActorZoom {
    /* 0x0 */ s32 percent;
    /* 0x4 */ s16 frames;
} ActorZoom;

typedef struct ActorZoom2 {
    /* 0x0 */ s32 percent_x;
    /* 0x4 */ s32 percent_y;
    /* 0x8 */ s32 percent_z;
    /* 0xC */ s16 frames;
} ActorZoom2;

typedef struct ActorHop {
    /* 0x0 */ s32 speed;
    /* 0x4 */ s32 climb;
    /* 0x8 */ s32 pull;
    /* 0xC */ s16 motion;
    /* 0xE */ s16 next_motion;
} ActorHop;

typedef struct ActorSight {
    /* 0x00 */ Vec3i to;
    /* 0x0C */ s16 unkC;
    /* 0x0E */ s16 frames;
    /* 0x10 */ s16 motion;
    /* 0x12 */ s8 signal;
    /* 0x13 */ s8 repeat;
    /* 0x14 */ s16 next_motion;
    /* 0x18 */ s32 climb;
    /* 0x1C */ s32 pull;
} ActorSight;

typedef struct ActorAlpha {
    /* 0x0 */ u8 red;
    /* 0x1 */ u8 green;
    /* 0x2 */ u8 blue;
    /* 0x3 */ u8 alpha;
    /* 0x4 */ s16 frames;
} ActorAlpha;

typedef struct ActorFace {
    /* 0x0 */ s8 face;
} ActorFace;

typedef struct ActorShadow {
    /* 0x0 */ s16 on;
} ActorShadow;

typedef struct ActorWait {
    /* 0x0 */ s16 speech;
    /* 0x2 */ s16 x;
    /* 0x4 */ s16 y;
} ActorWait;

/* the camera's */
typedef struct CameraReset {
    /* 0x0 */ s16 turn;
    /* 0x2 */ s16 tilt;
    /* 0x4 */ s32 y;
    /* 0x8 */ s32 z;
    /* 0xC */ s32 x;
} CameraReset;

typedef struct CameraMove {
    /* 0x00 */ s16 turn;
    /* 0x02 */ s16 tilt;
    /* 0x04 */ s32 y;
    /* 0x08 */ s32 z;
    /* 0x0C */ s16 frames;
    /* 0x10 */ s32 x;
} CameraMove;

typedef struct CameraShake {
    /* 0x0 */ s16 size;
    /* 0x2 */ s16 frames;
} CameraShake;

typedef struct CameraRotate {
    /* 0x0 */ s16 speed;
    /* 0x2 */ s16 frames;
} CameraRotate;

/* the effects' */
typedef struct EffectShow {
    /* 0x00 */ Vec3i at;
    /* 0x0C */ s16 unkC;
    /* 0x0E */ s16 unkE;
    /* 0x10 */ s16 percent;
    /* 0x12 */ s8 unk12;
    /* 0x13 */ s8 flip;
    /* 0x14 */ s16 roll_angle;
    /* 0x16 */ s16 on_bone;
} EffectShow;

typedef struct EffectFrames {
    /* 0x0 */ s16 frames;
} EffectFrames;

typedef struct EffectLight {
    /* 0x00 */ s16 frames;
    /* 0x04 */ Vec3i at;
    /* 0x10 */ s16 kind;
} EffectLight;

typedef struct EffectTrick {
    /* 0x0 */ s16 frames;
    /* 0x2 */ s16 kind;
} EffectTrick;

/* the music's and the sounds' */
typedef struct MusicPlay {
    /* 0x0 */ s16 song;
    /* 0x2 */ u16 unk2;
    /* 0x4 */ u16 unk4;
} MusicPlay;

typedef struct MusicFade {
    /* 0x0 */ s16 frames;
} MusicFade;

typedef struct MusicVolume {
    /* 0x0 */ u16 unk0;
    /* 0x2 */ u16 unk2;
} MusicVolume;

typedef struct SoundPlay {
    /* 0x0 */ s16 sound;
    /* 0x2 */ s16 volume;
    /* 0x4 */ s16 count;
    /* 0x6 */ s16 interval;
    /* 0x8 */ s16 frames;
    /* 0xA */ s16 pan;
} SoundPlay;

typedef struct SoundStop {
    /* 0x0 */ s16 frames;
    /* 0x2 */ s16 channel;
} SoundStop;

/* the screen's and the system's */
typedef struct Wipe {
    /* 0x0 */ s16 percent;
    /* 0x2 */ s16 frames;
    /* 0x4 */ s16 x;
    /* 0x6 */ s16 y;
    /* 0x8 */ s8 unk8;
    /* 0x9 */ s8 kind;
} Wipe;

typedef struct WipeColor {
    /* 0x0 */ u8 red;
    /* 0x1 */ u8 green;
    /* 0x2 */ u8 blue;
} WipeColor;

typedef struct SystemDisplay {
    /* 0x0 */ u8 on;
} SystemDisplay;

typedef struct FadeIn {
    /* 0x0 */ u8 unk0;
    /* 0x1 */ u8 frames;
    /* 0x2 */ s8 color;
} FadeIn;

typedef struct FadeOut {
    /* 0x0 */ u8 unk0;
    /* 0x1 */ u8 frames;
    /* 0x2 */ u8 color;
} FadeOut;

typedef struct FlashColor {
    u8 red, green, blue, pad;
} FlashColor;

typedef struct Flash {
    /* 0x0 */ s16 frames;
    /* 0x2 */ FlashColor first;
    /* 0x6 */ FlashColor second;
} Flash;

typedef struct InterlaceMode {
    /* 0x0 */ s8 mode;
} InterlaceMode;

typedef struct SystemWait {
    /* 0x0 */ s16 text;
} SystemWait;

typedef struct Curtain {
    /* 0x0 */ s32 percent;
    /* 0x4 */ u16 frames;
} Curtain;

typedef struct Filter {
    /* 0x0 */ u8 unk0;
    /* 0x1 */ u8 frames;
    /* 0x2 */ u8 unk2;
    /* 0x3 */ u8 alpha;
    /* 0x4 */ u8 red;
    /* 0x5 */ u8 green;
    /* 0x6 */ u8 blue;
} Filter;

/* CutsceneEvent.data */
typedef union CutsceneData {
    u8 bytes[0x38];
    ActorPlace place;
    ActorMove move;
    ActorAnime anime;
    ActorSwitch switched;
    ActorTurn turn;
    ActorZoom zoom;
    ActorZoom2 zoom2;
    ActorHop hop;
    ActorSight sight;
    ActorAlpha alpha;
    ActorFace face;
    ActorShadow shadow;
    ActorWait wait;
    CameraReset camera_reset;
    CameraMove camera_move;
    CameraShake camera_shake;
    CameraRotate camera_rotate;
    EffectShow effect;
    EffectFrames effect_frames;
    EffectLight effect_light;
    EffectTrick trick;
    MusicPlay music;
    MusicFade music_fade;
    MusicVolume music_volume;
    SoundPlay sound;
    SoundStop sound_stop;
    Wipe wipe;
    WipeColor wipe_color;
    SystemDisplay display;
    FadeIn fade_in;
    FadeOut fade_out;
    Flash flash;
    InterlaceMode interlace;
    SystemWait system_wait;
    Curtain curtain;
    Filter filter;
} CutsceneData; /* 0x38 */
_Static_assert(sizeof(CutsceneData) == 0x38, "an event's data has the cartridge's size");

#endif
