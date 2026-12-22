# The sound

- `include/sound.h`: SoundRequest, SoundState, `sound_state`, and what the rest calls.
  `sbk2.h` should include it after Xform and before `functions.h`.
- The signatures of the calls are the original's. Only the sound's own files use the
  records of `src/sound/sound_data.h` and `src/sound/music.h`.
- A sound with a place needs an ear in the same tick: put ears up in every tick, not
  only on whole steps. A sound that starts once is asked for in one tick only.
- `SongSetVolume` and `SongPlaySwelling` count whole steps (30 a second). Fades count the
  player's updates (60 a second, its own clock).
- `SoundMix(f32 *lr, s32 frames)` (src/sound/synthesizer.c) is what the mixer's thread
  calls. The console's threads, command lists and read buffers have no counterpart.
