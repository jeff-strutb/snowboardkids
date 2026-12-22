# The music player: plays songs and sound effects on a number of channels, each
# with one voice of the synthesizer. The synthesizer calls it at a steady pace,
# once for each field of the television; it moves every channel on by one step
# and tells the voices what changed.

.set noreorder
.set noat
.set nomacro

# @routine 8009D5A8 MusicSetUp
# WHAT IT DOES: Starts the music player: memory, channels, voices, waves and
#   the thread that makes the sound.
# HOW: The memory it is given is cleared and everything taken from it. A PAL
#   television gives 50 updates a second, any other 60. The synthesizer is
#   told to call MusicUpdate.
# Entry: the settings. Exit: how much of the memory is used.
.section .text.MusicSetUp, "ax", @progbits
.globl MusicSetUp
MusicSetUp:
    addiu $sp, $sp, -0x98
    sw $fp, 0x48($sp)
    sw $ra, 0x4C($sp)
    sw $s7, 0x44($sp)
    sw $s6, 0x40($sp)
    sw $s5, 0x3C($sp)
    sw $s4, 0x38($sp)
    sw $s3, 0x34($sp)
    sw $s2, 0x30($sp)
    sw $s1, 0x2C($sp)
    sw $s0, 0x28($sp)
    lw $t6, 0x0($a0)
    lui $fp, %hi(channel_count)
    addiu $fp, $fp, %lo(channel_count)
    sw $t6, 0x0($fp)
    lw $t7, 0x1C($a0)
    lui $at, %hi(music_wave_keys)
    sw $t7, %lo(music_wave_keys)($at)
    lw $t8, 0x20($a0)
    lui $at, %hi(music_wave_detunes)
    sw $t8, %lo(music_wave_detunes)($at)
    lw $t9, 0x24($a0)
    lui $at, %hi(effect_tracks)
    lui $t1, %hi(television_kind)
    sw $t9, %lo(effect_tracks)($at)
    lw $t0, 0x28($a0)
    lw $t1, %lo(television_kind)($t1)
    lui $at, %hi(music_effect_priorities)
    move $s5, $a0
    bne $t1, $zero, 1f
     sw $t0, %lo(music_effect_priorities)($at)
    lui $s2, %hi(music_updates_a_second)
    addiu $s2, $s2, %lo(music_updates_a_second)
    li $t2, 0x32
    b 2f
     sw $t2, 0x0($s2)
1:
    lui $s2, %hi(music_updates_a_second)
    addiu $s2, $s2, %lo(music_updates_a_second)
    li $t3, 0x3C
    sw $t3, 0x0($s2)
2:
    lw $a0, 0xC($s5)
    lw $a2, 0x10($s5)
    jal MusicFill
     move $a1, $zero
    lui $a0, %hi(sound_heap)
    lw $a1, 0xC($s5)
    lw $a2, 0x10($s5)
    jal alHeapInit
     addiu $a0, $a0, %lo(sound_heap)
    lw $t4, 0x0($fp)
    li $s0, 0x1C
    multu $t4, $s0
    lui $a2, %hi(sound_heap)
    addiu $a2, $a2, %lo(sound_heap)
    move $a0, $zero
    move $a1, $zero
    li $a3, 0x1
    mflo $t5
    sw $t5, 0x10($sp)
    jal alHeapDBAlloc
     nop
    lw $t6, 0x0($fp)
    li $s1, 0x11C
    multu $t6, $s1
    lui $s7, %hi(channel_voices)
    addiu $s7, $s7, %lo(channel_voices)
    lui $a2, %hi(sound_heap)
    sw $v0, 0x0($s7)
    addiu $a2, $a2, %lo(sound_heap)
    move $a0, $zero
    move $a1, $zero
    li $a3, 0x1
    mflo $t7
    sw $t7, 0x10($sp)
    jal alHeapDBAlloc
     nop
    lw $t8, 0x0($fp)
    lui $s3, %hi(music_channels)
    multu $t8, $s0
    addiu $s3, $s3, %lo(music_channels)
    lw $a0, 0x0($s7)
    sw $v0, 0x0($s3)
    move $a1, $zero
    mflo $a2
    jal MusicFill
     nop
    lw $t9, 0x0($fp)
    lw $a0, 0x0($s3)
    multu $t9, $s1
    move $a1, $zero
    mflo $a2
    jal MusicFill
     nop
    lw $v0, 0x0($fp)
    lui $t2, %hi(sound_heap)
    sw $v0, 0x6C($sp)
    sw $v0, 0x70($sp)
    lw $t0, 0x2C($s5)
    li $t1, 0x2
    addiu $t2, $t2, %lo(sound_heap)
    sw $zero, 0x7C($sp)
    sb $t1, 0x88($sp)
    sw $zero, 0x84($sp)
    sw $t2, 0x80($sp)
    sw $t0, 0x74($sp)
    lw $t3, 0x30($s5)
    lw $t8, 0x0($s2)
    sw $t3, 0x60($sp)
    lw $t4, 0x38($s5)
    addiu $a1, $sp, 0x6C
    sw $t4, 0x64($sp)
    lw $t5, 0x34($s5)
    addiu $a3, $sp, 0x60
    sw $t5, 0x68($sp)
    lw $t6, 0x3C($s5)
    lw $a2, 0x8($s5)
    lw $a0, 0x4($s5)
    sw $t6, 0x10($sp)
    lw $t7, 0x40($s5)
    sw $t8, 0x18($sp)
    jal SoundThreadSetUp
     sw $t7, 0x14($sp)
    lw $a0, 0x14($s5)
    lw $a1, 0x18($s5)
    jal MusicSetBank
     nop
    li $a0, 0x3
    jal MusicSetKindVolume
     li $a1, 0x7FFF
    lui $at, %hi(music_update_count)
    sw $zero, %lo(music_update_count)($at)
    lui $at, %hi(music_next_handle)
    li $t9, 0x1
    sw $t9, %lo(music_next_handle)($at)
    lui $t0, 0x1234                      # 0x12345678
    lui $a1, %hi(music_player)
    ori $t0, $t0, 0x5678
    lui $at, %hi(music_random_state)
    addiu $a1, $a1, %lo(music_player)
    lui $s6, %hi(music_synthesizer)
    sw $t0, %lo(music_random_state)($at)
    lui $t1, %hi(MusicUpdate)
    addiu $s6, $s6, %lo(music_synthesizer)
    addiu $t1, $t1, %lo(MusicUpdate)
    sw $zero, 0x0($a1)
    sw $t1, 0x8($a1)
    sw $a1, 0x4($a1)
    jal alSynAddPlayer
     move $a0, $s6
    lw $t2, 0x0($fp)
    move $s1, $zero
    blez $t2, 4f
     move $s0, $zero
    move $s2, $zero
    addiu $s4, $sp, 0x90
3:
    lw $t3, 0x0($s3)
    nop
    addu $t4, $t3, $s0
    sb $zero, 0xE4($t4)
    lw $t5, 0x0($s3)
    jal ChannelReset
     addu $a0, $s0, $t5
    sb $zero, 0x94($sp)
    lw $t6, 0x8($s5)
    lw $t7, 0x0($s7)
    sh $zero, 0x92($sp)
    move $a0, $s6
    move $a2, $s4
    sh $t6, 0x90($sp)
    jal alSynAllocVoice
     addu $a1, $s2, $t7
    lw $t8, 0x0($fp)
    addiu $s1, $s1, 0x1
    slt $at, $s1, $t8
    addiu $s0, $s0, 0x11C
    bne $at, $zero, 3b
     addiu $s2, $s2, 0x1C
4:
    lui $t9, %hi(sound_heap+0x4)
    lui $t0, %hi(sound_heap)
    lw $t0, %lo(sound_heap)($t0)
    lw $t9, %lo(sound_heap+0x4)($t9)
    lw $ra, 0x4C($sp)
    lw $s0, 0x28($sp)
    lw $s1, 0x2C($sp)
    lw $s2, 0x30($sp)
    lw $s3, 0x34($sp)
    lw $s4, 0x38($sp)
    lw $s5, 0x3C($sp)
    lw $s6, 0x40($sp)
    lw $s7, 0x44($sp)
    lw $fp, 0x48($sp)
    addiu $sp, $sp, 0x98
    jr $ra
     subu $v0, $t9, $t0

# @routine 8009D8B0 MusicSetKindVolume
# WHAT IT DOES: Sets the volume of all sound effects, of all songs, or both.
# HOW: The channels take it at their next update.
# Entry: kinds, 1 effects and 2 songs; the volume, up to 0x7FFF. Exit: nothing.
.section .text.MusicSetKindVolume, "ax", @progbits
.globl MusicSetKindVolume
MusicSetKindVolume:
    andi $t6, $a0, 0x1
    beq $t6, $zero, 1f
     andi $t7, $a0, 0x2
    lui $at, %hi(effects_volume)
    sh $a1, %lo(effects_volume)($at)
1:
    beq $t7, $zero, 2f
     lui $at, %hi(songs_volume)
    sh $a1, %lo(songs_volume)($at)
2:
    jr $ra
     nop

# @routine 8009D8D8 MusicStartSong
# WHAT IT DOES: Starts a song.
# HOW: The first time the offsets in it are made into addresses. Then each of
#   its tracks gets a free channel, all under one handle; when there are not
#   enough nothing starts. Should no channel be found after all it says so and
#   goes on with channel -1, a slip of the original that the count before
#   keeps from happening.
# Entry: the song. Exit: its handle, 0 when it was not started.
.section .text.MusicStartSong, "ax", @progbits
.globl MusicStartSong
MusicStartSong:
    addiu $sp, $sp, -0x48
    sw $ra, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    lw $t6, 0x4($a0)
    lw $s4, 0x0($a0)
    sltiu $at, $t6, 0x400
    beq $at, $zero, 9f
     move $s3, $a0
    sll $v0, $s4, 2
    subu $v0, $v0, $s4
    addiu $a2, $v0, 0x5
    blez $a2, 9f
     move $s1, $zero
    addiu $a1, $v0, 0x5
    andi $t7, $a1, 0x3
    beq $t7, $zero, 3f
     move $a0, $t7
    sll $t8, $zero, 2
    addu $v1, $s3, $t8
    addiu $v1, $v1, 0x4
1:
    lw $v0, 0x0($v1)
    addiu $s1, $s1, 0x1
    beq $v0, $zero, 2f
     addu $t9, $v0, $s3
    sw $t9, 0x0($v1)
2:
    bne $a0, $s1, 1b
     addiu $v1, $v1, 0x4
    beq $s1, $a2, 9f
3:
     sll $s2, $s1, 2
    addu $v1, $s3, $s2
    addiu $v1, $v1, 0x4
    sll $a0, $a2, 2
4:
    lw $v0, 0x0($v1)
    addiu $s2, $s2, 0x10
    beq $v0, $zero, 5f
     addu $t0, $v0, $s3
    sw $t0, 0x0($v1)
5:
    lw $v0, 0x4($v1)
    nop
    beq $v0, $zero, 6f
     addu $t1, $v0, $s3
    sw $t1, 0x4($v1)
6:
    lw $v0, 0x8($v1)
    nop
    beq $v0, $zero, 7f
     addu $t2, $v0, $s3
    sw $t2, 0x8($v1)
7:
    lw $v0, 0xC($v1)
    nop
    beq $v0, $zero, 8f
     addu $t3, $v0, $s3
    sw $t3, 0xC($v1)
8:
    bne $s2, $a0, 4b
     addiu $v1, $v1, 0x10
9:
    move $v1, $zero
    blez $s4, 19f
     move $s1, $zero
    andi $a1, $s4, 0x3
    beq $a1, $zero, 12f
     move $a0, $a1
    lw $t4, 0x4($s3)
    sll $t5, $zero, 2
    addu $v0, $t4, $t5
10:
    lw $t6, 0x0($v0)
    addiu $s1, $s1, 0x1
    beq $t6, $zero, 11f
     nop
    addiu $v1, $v1, 0x1
11:
    bne $a0, $s1, 10b
     addiu $v0, $v0, 0x4
    beq $s1, $s4, 18f
     nop
12:
    lw $t7, 0x4($s3)
    sll $s2, $s1, 2
    sll $a0, $s4, 2
    addu $v0, $t7, $s2
13:
    lw $t8, 0x0($v0)
    addiu $s2, $s2, 0x10
    beq $t8, $zero, 14f
     nop
    addiu $v1, $v1, 0x1
14:
    lw $t9, 0x4($v0)
    nop
    beq $t9, $zero, 15f
     nop
    addiu $v1, $v1, 0x1
15:
    lw $t0, 0x8($v0)
    nop
    beq $t0, $zero, 16f
     nop
    addiu $v1, $v1, 0x1
16:
    lw $t1, 0xC($v0)
    nop
    beq $t1, $zero, 17f
     nop
    addiu $v1, $v1, 0x1
17:
    bne $s2, $a0, 13b
     addiu $v0, $v0, 0x10
18:
    move $s1, $zero
19:
    lui $a0, %hi(channel_count)
    lw $a0, %lo(channel_count)($a0)
    lui $s0, %hi(music_channels)
    lw $s0, %lo(music_channels)($s0)
    blez $a0, 22f
     move $v0, $zero
20:
    lw $t2, 0x58($s0)
    addiu $s1, $s1, 0x1
    bne $t2, $zero, 21f
     slt $at, $s1, $a0
    addiu $v0, $v0, 0x1
21:
    bne $at, $zero, 20b
     addiu $s0, $s0, 0x11C
22:
    slt $at, $v0, $v1
    beq $at, $zero, 23f
     lui $v1, %hi(music_next_handle)
    b 28f
     move $v0, $zero
23:
    addiu $v1, $v1, %lo(music_next_handle)
    lw $v0, 0x0($v1)
    move $s1, $zero
    addiu $t3, $v0, 0x1
    sw $t3, 0x0($v1)
    blez $s4, 27f
     sw $v0, 0x40($sp)
    move $s2, $zero
24:
    lw $t4, 0x4($s3)
    move $a0, $s3
    addu $t5, $t4, $s2
    lw $t6, 0x0($t5)
    nop
    beq $t6, $zero, 26f
     nop
    jal ChannelFindFree
     move $a1, $s1
    li $at, -0x1
    bne $v0, $at, 25f
     move $v1, $v0
    lui $a0, %hi(D_800E1A60)
    addiu $a0, $a0, %lo(D_800E1A60)
    jal osSyncPrintf
     sw $v0, 0x34($sp)
    lw $v1, 0x34($sp)
    nop
25:
    sll $t7, $v1, 3
    addu $t7, $t7, $v1
    sll $t7, $t7, 3
    lui $t8, %hi(music_channels)
    lw $t8, %lo(music_channels)($t8)
    subu $t7, $t7, $v1
    sll $t7, $t7, 2
    addu $s0, $t7, $t8
    jal ChannelReset
     move $a0, $s0
    sw $s3, 0x54($s0)
    lw $t9, 0x8($s3)
    nop
    addu $t0, $t9, $s2
    lw $v0, 0x0($t0)
    nop
    sw $v0, 0x64($s0)
    sw $v0, 0x60($s0)
    lw $t1, 0xC($s3)
    nop
    addu $t2, $t1, $s2
    lw $v0, 0x0($t2)
    nop
    sw $v0, 0x6C($s0)
    sw $v0, 0x68($s0)
    lw $t3, 0x4($s3)
    nop
    addu $t4, $t3, $s2
    lw $v0, 0x0($t4)
    nop
    sw $v0, 0x5C($s0)
    sw $v0, 0x58($s0)
    lw $t5, 0x40($sp)
    nop
    sw $t5, 0x14($s0)
26:
    addiu $s1, $s1, 0x1
    bne $s1, $s4, 24b
     addiu $s2, $s2, 0x4
27:
    lw $v0, 0x40($sp)
    nop
28:
    lw $ra, 0x2C($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 8009DBE4 MusicStartEffectPlain
# WHAT IT DOES: Starts a sound effect as it was written. Nothing is known to
#   reach it.
# HOW: On the first free channel, with its own priority.
# Entry: its number. Exit: its handle, 0 when no channel is free.
.section .text.MusicStartEffectPlain, "ax", @progbits
.globl MusicStartEffectPlain
MusicStartEffectPlain:
    lui $t6, %hi(music_effect_priorities)
    lw $t6, %lo(music_effect_priorities)($t6)
    addiu $sp, $sp, -0x28
    sw $s0, 0x20($sp)
    sll $t7, $a0, 2
    lui $v1, %hi(channel_count)
    lw $v1, %lo(channel_count)($v1)
    sw $ra, 0x24($sp)
    lui $s0, %hi(music_channels)
    addu $t8, $t6, $t7
    lw $t0, 0x0($t8)
    lw $s0, %lo(music_channels)($s0)
    move $a1, $a0
    blez $v1, 3f
     move $v0, $zero
1:
    lw $t9, 0x58($s0)
    addiu $v0, $v0, 0x1
    bne $t9, $zero, 2f
     slt $at, $v0, $v1
    move $a0, $s0
    li $a2, 0x80
    li $a3, 0x80
    jal ChannelStartEffect
     sw $t0, 0x10($sp)
    b 4f
     lw $ra, 0x24($sp)
2:
    bne $at, $zero, 1b
     addiu $s0, $s0, 0x11C
3:
    move $v0, $zero
    lw $ra, 0x24($sp)
4:
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8009DC68 MusicStartEffect
# WHAT IT DOES: Starts a sound effect.
# HOW: On the first free channel; with restart set, first on one that already
#   plays the same effect. It never takes a channel from another sound, the
#   priority is only kept.
# Entry: its number; volume and pan, 0x80 as written; restart; priority, -1 for
#   its own. Exit: its handle, 0 when no channel is free.
.section .text.MusicStartEffect, "ax", @progbits
.globl MusicStartEffect
MusicStartEffect:
    addiu $sp, $sp, -0x28
    lw $t6, 0x38($sp)
    sw $s0, 0x20($sp)
    li $at, -0x1
    move $s0, $a0
    sw $ra, 0x24($sp)
    sw $a1, 0x2C($sp)
    bne $t6, $at, 1f
     sw $a2, 0x30($sp)
    lui $t7, %hi(music_effect_priorities)
    lw $t7, %lo(music_effect_priorities)($t7)
    sll $t8, $a0, 2
    addu $t9, $t7, $t8
    lw $t0, 0x0($t9)
    nop
    sw $t0, 0x38($sp)
1:
    lw $t0, 0x38($sp)
    beq $a3, $zero, 4f
     lui $a0, %hi(music_channels)
    lui $v1, %hi(channel_count)
    lw $v1, %lo(channel_count)($v1)
    lw $a0, %lo(music_channels)($a0)
    blez $v1, 4f
     move $v0, $zero
2:
    lhu $t1, 0xBE($a0)
    addiu $v0, $v0, 0x1
    bne $s0, $t1, 3f
     slt $at, $v0, $v1
    lw $a2, 0x2C($sp)
    lw $a3, 0x30($sp)
    move $a1, $s0
    jal ChannelStartEffect
     sw $t0, 0x10($sp)
    b 8f
     lw $ra, 0x24($sp)
3:
    bne $at, $zero, 2b
     addiu $a0, $a0, 0x11C
4:
    lui $v1, %hi(channel_count)
    lw $v1, %lo(channel_count)($v1)
    lui $a0, %hi(music_channels)
    lw $a0, %lo(music_channels)($a0)
    blez $v1, 7f
     move $v0, $zero
5:
    lw $t2, 0x58($a0)
    addiu $v0, $v0, 0x1
    bne $t2, $zero, 6f
     slt $at, $v0, $v1
    lw $a2, 0x2C($sp)
    lw $a3, 0x30($sp)
    move $a1, $s0
    jal ChannelStartEffect
     sw $t0, 0x10($sp)
    b 8f
     lw $ra, 0x24($sp)
6:
    bne $at, $zero, 5b
     addiu $a0, $a0, 0x11C
7:
    move $v0, $zero
    lw $ra, 0x24($sp)
8:
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8009DD5C MusicStopKind
# WHAT IT DOES: Stops all sound effects, all songs, or both, fading them out.
# HOW: Each channel counts down and frees itself.
# Entry: kinds, 1 effects and 2 songs; time, the updates the fade takes.
#   Exit: nothing.
.section .text.MusicStopKind, "ax", @progbits
.globl MusicStopKind
MusicStopKind:
    addiu $sp, $sp, -0x8
    sw $s0, 0x4($sp)
    beq $a1, $zero, 1f
     move $s0, $a0
    b 2f
     move $v0, $a1
1:
    li $v0, 0x1
2:
    lui $a2, %hi(channel_count)
    lw $a2, %lo(channel_count)($a2)
    lui $a0, %hi(music_channels)
    lw $a0, %lo(music_channels)($a0)
    blez $a2, 8f
     move $v1, $zero
3:
    lhu $a3, 0xBE($a0)
    addiu $v1, $v1, 0x1
    beq $a3, $zero, 4f
     andi $t6, $s0, 0x1
    bne $t6, $zero, 5f
     nop
4:
    bne $a3, $zero, 6f
     andi $t7, $s0, 0x2
    beq $t7, $zero, 7f
     slt $at, $v1, $a2
5:
    sw $a1, 0x18($a0)
    sw $v0, 0x1C($a0)
    lui $a2, %hi(channel_count)
    lw $a2, %lo(channel_count)($a2)
    nop
6:
    slt $at, $v1, $a2
7:
    bne $at, $zero, 3b
     addiu $a0, $a0, 0x11C
8:
    lw $s0, 0x4($sp)
    jr $ra
     addiu $sp, $sp, 0x8

# @routine 8009DDE4 MusicCountKind
# WHAT IT DOES: Counts the channels that play sound effects, songs, or both.
# HOW: A channel plays while it has something to read.
# Entry: kinds, 1 effects and 2 songs. Exit: how many.
.section .text.MusicCountKind, "ax", @progbits
.globl MusicCountKind
MusicCountKind:
    lui $a2, %hi(channel_count)
    lw $a2, %lo(channel_count)($a2)
    lui $v1, %hi(music_channels)
    lw $v1, %lo(music_channels)($v1)
    move $a3, $a0
    move $v0, $zero
    blez $a2, 5f
     move $a1, $zero
1:
    lw $t6, 0x58($v1)
    addiu $v0, $v0, 0x1
    beq $t6, $zero, 4f
     slt $at, $v0, $a2
    lhu $a0, 0xBE($v1)
    andi $t7, $a3, 0x1
    beq $a0, $zero, 2f
     nop
    bne $t7, $zero, 3f
     nop
2:
    bne $a0, $zero, 4f
     andi $t8, $a3, 0x2
    beq $t8, $zero, 4f
     nop
3:
    addiu $a1, $a1, 0x1
4:
    bne $at, $zero, 1b
     addiu $v1, $v1, 0x11C
5:
    jr $ra
     move $v0, $a1

# @routine 8009DE50 MusicStop
# WHAT IT DOES: Stops one sound or song, fading it out.
# HOW: All channels under the handle count down and free themselves.
# Entry: its handle; time, the updates the fade takes. Exit: how many channels
#   it has, 0 for handle 0.
.section .text.MusicStop, "ax", @progbits
.globl MusicStop
MusicStop:
    bne $a0, $zero, 1f
     move $v1, $zero
    jr $ra
     move $v0, $zero
1:
    beq $a1, $zero, 2f
     lui $a2, %hi(music_channels)
    b 3f
     move $v0, $a1
2:
    li $v0, 0x1
3:
    lui $t0, %hi(channel_count)
    lw $t0, %lo(channel_count)($t0)
    lw $a2, %lo(music_channels)($a2)
    blez $t0, 6f
     move $a3, $zero
4:
    lw $t6, 0x14($a2)
    addiu $v1, $v1, 0x1
    bne $a0, $t6, 5f
     slt $at, $v1, $t0
    sw $a1, 0x18($a2)
    sw $v0, 0x1C($a2)
    lui $t0, %hi(channel_count)
    lw $t0, %lo(channel_count)($t0)
    addiu $a3, $a3, 0x1
    slt $at, $v1, $t0
5:
    bne $at, $zero, 4b
     addiu $a2, $a2, 0x11C
6:
    move $v0, $a3
    jr $ra
     nop

# @routine 8009DEC4 MusicCount
# WHAT IT DOES: Counts the channels that still play a sound or song.
# HOW: A channel gives up its handle when it ends.
# Entry: the handle. Exit: how many, 0 for handle 0.
.section .text.MusicCount, "ax", @progbits
.globl MusicCount
MusicCount:
    bne $a0, $zero, 1f
     move $v0, $zero
    jr $ra
     move $v0, $zero
1:
    lui $a2, %hi(channel_count)
    lw $a2, %lo(channel_count)($a2)
    lui $v1, %hi(music_channels)
    lw $v1, %lo(music_channels)($v1)
    blez $a2, 4f
     move $a1, $zero
2:
    lw $t6, 0x14($v1)
    addiu $v0, $v0, 0x1
    bne $a0, $t6, 3f
     slt $at, $v0, $a2
    addiu $a1, $a1, 0x1
3:
    bne $at, $zero, 2b
     addiu $v1, $v1, 0x11C
4:
    move $v0, $a1
    jr $ra
     nop

# @routine 8009DF14 MusicSetVolume
# WHAT IT DOES: Sets the volume of one sound or song.
# HOW: On top of what it sets for itself.
# Entry: the handle; the volume, 0x80 as written. Exit: how many channels it
#   has, 0 for handle 0.
.section .text.MusicSetVolume, "ax", @progbits
.globl MusicSetVolume
MusicSetVolume:
    bne $a0, $zero, 1f
     move $a3, $a1
    jr $ra
     move $v0, $zero
1:
    lui $a2, %hi(channel_count)
    lw $a2, %lo(channel_count)($a2)
    lui $v1, %hi(music_channels)
    lw $v1, %lo(music_channels)($v1)
    move $v0, $zero
    blez $a2, 4f
     move $a1, $zero
2:
    lw $t6, 0x14($v1)
    addiu $v0, $v0, 0x1
    bne $a0, $t6, 3f
     slt $at, $v0, $a2
    sh $a3, 0xB0($v1)
    lui $a2, %hi(channel_count)
    lw $a2, %lo(channel_count)($a2)
    addiu $a1, $a1, 0x1
    slt $at, $v0, $a2
3:
    bne $at, $zero, 2b
     addiu $v1, $v1, 0x11C
4:
    move $v0, $a1
    jr $ra
     nop

# @routine 8009DF78 MusicSetPan
# WHAT IT DOES: Sets where one sound or song is heard, left to right. Nothing
#   is known to reach it.
# HOW: Its own pan is multiplied by it.
# Entry: the handle; the pan, 0x80 as written. Exit: how many channels it has,
#   0 for handle 0.
.section .text.MusicSetPan, "ax", @progbits
.globl MusicSetPan
MusicSetPan:
    bne $a0, $zero, 1f
     move $a3, $a1
    jr $ra
     move $v0, $zero
1:
    lui $a2, %hi(channel_count)
    lw $a2, %lo(channel_count)($a2)
    lui $v1, %hi(music_channels)
    lw $v1, %lo(music_channels)($v1)
    move $v0, $zero
    blez $a2, 4f
     move $a1, $zero
2:
    lw $t6, 0x14($v1)
    addiu $v0, $v0, 0x1
    bne $a0, $t6, 3f
     slt $at, $v0, $a2
    sh $a3, 0xB2($v1)
    lui $a2, %hi(channel_count)
    lw $a2, %lo(channel_count)($a2)
    addiu $a1, $a1, 0x1
    slt $at, $v0, $a2
3:
    bne $at, $zero, 2b
     addiu $v1, $v1, 0x11C
4:
    move $v0, $a1
    jr $ra
     nop

# @routine 8009DFDC MusicSetPitch
# WHAT IT DOES: Moves the pitch of one sound or song.
# HOW: Added to every note.
# Entry: the handle; the pitch in semitones, 0 as written. Exit: how many
#   channels it has, 0 for handle 0.
.section .text.MusicSetPitch, "ax", @progbits
.globl MusicSetPitch
MusicSetPitch:
    mtc1 $a1, $f12
    bne $a0, $zero, 1f
     move $v0, $zero
    jr $ra
     move $v0, $zero
1:
    lui $a2, %hi(channel_count)
    lw $a2, %lo(channel_count)($a2)
    lui $v1, %hi(music_channels)
    lw $v1, %lo(music_channels)($v1)
    blez $a2, 4f
     move $a1, $zero
2:
    lw $t6, 0x14($v1)
    addiu $v0, $v0, 0x1
    bne $a0, $t6, 3f
     slt $at, $v0, $a2
    swc1 $f12, 0x50($v1)
    lui $a2, %hi(channel_count)
    lw $a2, %lo(channel_count)($a2)
    addiu $a1, $a1, 0x1
    slt $at, $v0, $a2
3:
    bne $at, $zero, 2b
     addiu $v1, $v1, 0x11C
4:
    move $v0, $a1
    jr $ra
     nop

# @routine 8009E040 MusicSetTempo
# WHAT IT DOES: Sets the tempo of one sound or song. Nothing is known to reach
#   it.
# HOW: Kept between 1 and 0x100, and used on the tempo it has set for itself.
# Entry: the handle; the tempo, 0x80 as written. Exit: how many channels it
#   has, 0 for handle 0.
.section .text.MusicSetTempo, "ax", @progbits
.globl MusicSetTempo
MusicSetTempo:
    bne $a0, $zero, 1f
     move $v0, $zero
    jr $ra
     move $v0, $zero
1:
    bgtz $a1, 2f
     lui $v1, %hi(music_channels)
    b 3f
     li $a1, 0x1
2:
    slti $at, $a1, 0x101
    bne $at, $zero, 3f
     nop
    li $a1, 0x100
3:
    lui $a3, %hi(channel_count)
    lw $a3, %lo(channel_count)($a3)
    lw $v1, %lo(music_channels)($v1)
    blez $a3, 6f
     move $a2, $zero
4:
    lw $t6, 0x14($v1)
    addiu $v0, $v0, 0x1
    bne $a0, $t6, 5f
     slt $at, $v0, $a3
    lhu $t7, 0xBA($v1)
    sh $a1, 0xB4($v1)
    multu $t7, $a1
    lui $a3, %hi(channel_count)
    addiu $a2, $a2, 0x1
    mflo $t8
    sra $t9, $t8, 7
    sh $t9, 0xB8($v1)
    lw $a3, %lo(channel_count)($a3)
    nop
    slt $at, $v0, $a3
5:
    bne $at, $zero, 4b
     addiu $v1, $v1, 0x11C
6:
    move $v0, $a2
    jr $ra
     nop

# @routine 8009E0D4 MusicUpdate
# WHAT IT DOES: One update of the player: moves every channel on.
# HOW: Reads the notes that have come due, then the volume and bend streams. A
#   channel that is being stopped counts down, and at the end is freed and its
#   voice silenced. While a voice sounds, its envelope, vibrato, wobble, pitch
#   and volume are worked out.
# Entry: argument, not used. Exit: the microseconds until the next update.
.section .text.MusicUpdate, "ax", @progbits
.globl MusicUpdate
MusicUpdate:
    addiu $sp, $sp, -0x30
    sw $s0, 0x14($sp)
    lui $v0, %hi(channel_count)
    lw $v0, %lo(channel_count)($v0)
    lui $s0, %hi(music_channels)
    sw $s1, 0x18($sp)
    lw $s0, %lo(music_channels)($s0)
    sw $ra, 0x2C($sp)
    sw $s5, 0x28($sp)
    sw $s4, 0x24($sp)
    sw $s3, 0x20($sp)
    sw $s2, 0x1C($sp)
    sw $a0, 0x30($sp)
    blez $v0, 12f
     move $s1, $zero
    lui $s5, %hi(channel_voices)
    addiu $s5, $s5, %lo(channel_voices)
    li $s4, 0x1C
    li $s3, 0x7FFF
    li $s2, -0x1
1:
    lw $t6, 0x58($s0)
    nop
    beq $t6, $zero, 10f
     nop
    lw $t7, 0x0($s0)
    lhu $t8, 0xB8($s0)
    lhu $t0, 0xBC($s0)
    addu $t9, $t7, $t8
    beq $s3, $t0, 3f
     sw $t9, 0x0($s0)
    lw $t1, 0xC($s0)
    nop
    sltu $at, $t1, $t9
    beq $at, $zero, 3f
     nop
    lw $t3, 0x58($s0)
    nop
    beq $t3, $zero, 3f
     nop
2:
    move $a0, $s0
    jal ChannelNextNote
     move $a1, $s1
    lw $t4, 0xC($s0)
    lw $t5, 0x0($s0)
    nop
    sltu $at, $t4, $t5
    beq $at, $zero, 3f
     nop
    lw $t6, 0x58($s0)
    nop
    bne $t6, $zero, 2b
     nop
3:
    lw $t7, 0x58($s0)
    lui $v0, %hi(channel_count)
    bne $t7, $zero, 4f
     nop
    lw $v0, %lo(channel_count)($v0)
    b 11f
     addiu $s1, $s1, 0x1
4:
    lw $t8, 0x60($s0)
    nop
    beq $t8, $zero, 5f
     nop
    jal ChannelReadVolume
     move $a0, $s0
5:
    lw $t9, 0x68($s0)
    nop
    beq $t9, $zero, 6f
     nop
    jal ChannelReadBend
     move $a0, $s0
6:
    lw $v0, 0x18($s0)
    nop
    beq $s2, $v0, 7f
     addiu $t0, $v0, -0x1
    bne $s2, $t0, 7f
     sw $t0, 0x18($s0)
    move $a0, $s0
    jal MusicCmdEnd
     move $a1, $zero
    lbu $t2, 0xE4($s0)
    sw $v0, 0x58($s0)
    beq $t2, $zero, 7f
     nop
    multu $s1, $s4
    sb $zero, 0xE4($s0)
    lw $t4, 0x0($s5)
    lui $a0, %hi(music_synthesizer)
    addiu $a0, $a0, %lo(music_synthesizer)
    mflo $t3
    addu $a1, $t3, $t4
    jal alSynStopVoice
     nop
7:
    lbu $t5, 0xE4($s0)
    nop
    beq $t5, $zero, 8f
     nop
    jal ChannelRunEnvelope
     move $a0, $s0
    jal ChannelRunVibrato
     move $a0, $s0
    jal ChannelRunWobble
     move $a0, $s0
    move $a0, $s0
    jal ChannelTellPitch
     move $a1, $s1
    move $a0, $s0
    jal ChannelTellVolume
     move $a1, $s1
8:
    lw $t6, 0x0($s0)
    lw $t7, 0x10($s0)
    lui $v0, %hi(channel_count)
    subu $t8, $t6, $t7
    srl $t9, $t8, 8
    andi $t0, $t9, 0xFFFF
    mtc1 $t0, $f4
    sh $t9, 0xC6($s0)
    bgez $t0, 9f
     cvt.s.w $f6, $f4
    lui $at, 0x4F80                      # 4.2949673e+09f
    mtc1 $at, $f8
    nop
    add.s $f6, $f6, $f8
9:
    swc1 $f6, 0x40($s0)
    lw $v0, %lo(channel_count)($v0)
    nop
10:
    addiu $s1, $s1, 0x1
11:
    slt $at, $s1, $v0
    bne $at, $zero, 1b
     addiu $s0, $s0, 0x11C
12:
    lui $v1, %hi(music_update_count)
    addiu $v1, $v1, %lo(music_update_count)
    lw $t1, 0x0($v1)
    lui $t3, %hi(music_updates_a_second)
    addiu $t2, $t1, 0x1
    sw $t2, 0x0($v1)
    lw $t3, %lo(music_updates_a_second)($t3)
    lui $t4, 0xF                         # 0x000F4240
    ori $t4, $t4, 0x4240
    div $zero, $t4, $t3
    lw $ra, 0x2C($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    lw $s2, 0x1C($sp)
    lw $s3, 0x20($sp)
    lw $s4, 0x24($sp)
    lw $s5, 0x28($sp)
    bne $t3, $zero, 13f
     nop
    break 7
13:
    li $at, -0x1
    bne $t3, $at, 14f
     lui $at, 0x8000                      # 0x80000000
    bne $t4, $at, 14f
     nop
    break 6
14:
    addiu $sp, $sp, 0x30
    mflo $v0
    jr $ra
     nop

# @routine 8009E354 ChannelNextNote
# WHAT IT DOES: Reads a channel's next note, with the commands before it, and
#   starts it.
# HOW: Commands are carried out until a byte below 0x80 comes, which is the
#   note. After it its velocity and its length, where they are not set for all
#   notes. Note 0 is a pause: the note before is let go. With a drum set the
#   note stands for an entry of it, which brings wave, pan, envelope and the
#   real note. A wave the bank does not have becomes wave 0. When the track has
#   ended the voice is silenced.
# Entry: the channel, its number. Exit: nothing.
.section .text.ChannelNextNote, "ax", @progbits
.globl ChannelNextNote
ChannelNextNote:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s1, 0x18($sp)
    sw $s0, 0x14($sp)
    sw $a1, 0x24($sp)
    lw $s0, 0x58($a0)
    move $s1, $a0
    beq $s0, $zero, 2f
     nop
    lbu $a2, 0x0($s0)
    nop
    slti $at, $a2, 0x80
    bne $at, $zero, 2f
     andi $t6, $a2, 0x7F
1:
    sll $t7, $t6, 2
    lui $t9, %hi(music_commands)
    addu $t9, $t9, $t7
    lw $t9, %lo(music_commands)($t9)
    move $a0, $s1
    jalr $t9
     addiu $a1, $s0, 0x1
    beq $v0, $zero, 2f
     move $s0, $v0
    lbu $a2, 0x0($v0)
    nop
    slti $at, $a2, 0x80
    beq $at, $zero, 1b
     andi $t6, $a2, 0x7F
2:
    beq $s0, $zero, 19f
     sw $s0, 0x58($s1)
    lwc1 $f4, 0x4C($s1)
    lbu $t1, 0xED($s1)
    swc1 $f4, 0x3C($s1)
    lbu $t8, 0x0($s0)
    addiu $t0, $s0, 0x1
    sw $t0, 0x58($s1)
    beq $t1, $zero, 3f
     sb $t8, 0xFE($s1)
    lbu $t2, 0x0($t0)
    lui $t3, %hi(velocity_curve)
    addu $t3, $t3, $t2
    lbu $t3, %lo(velocity_curve)($t3)
    addiu $t4, $t0, 0x1
    sw $t4, 0x58($s1)
    b 4f
     sb $t3, 0x108($s1)
3:
    lbu $t5, 0xEE($s1)
    lui $t6, %hi(velocity_curve)
    addu $t6, $t6, $t5
    lbu $t6, %lo(velocity_curve)($t6)
    nop
    sb $t6, 0x108($s1)
4:
    lhu $v1, 0xC0($s1)
    nop
    beq $v1, $zero, 6f
     move $a0, $v1
    andi $v0, $v1, 0xFFFF
    mtc1 $v0, $f6
    sh $v0, 0xBC($s1)
    bgez $v0, 5f
     cvt.s.w $f8, $f6
    lui $at, 0x4F80                      # 4.2949673e+09f
    mtc1 $at, $f10
    nop
    add.s $f8, $f8, $f10
5:
    swc1 $f8, 0x28($s1)
6:
    lbu $t7, 0xE6($s1)
    nop
    bne $t7, $zero, 7f
     nop
    bne $a0, $zero, 11f
     nop
7:
    lw $v0, 0x58($s1)
    sb $zero, 0xE6($s1)
    lbu $v1, 0x0($v0)
    addiu $t9, $v0, 0x1
    slti $at, $v1, 0x80
    sw $t9, 0x58($s1)
    beq $at, $zero, 9f
     move $a2, $v1
    mtc1 $v1, $f16
    sh $v1, 0xBC($s1)
    bgez $v1, 8f
     cvt.s.w $f18, $f16
    lui $at, 0x4F80                      # 4.2949673e+09f
    mtc1 $at, $f4
    nop
    add.s $f18, $f18, $f4
8:
    b 11f
     swc1 $f18, 0x28($s1)
9:
    andi $t8, $a2, 0x7F
    lw $v0, 0x58($s1)
    sll $t1, $t8, 8
    sh $t1, 0xBC($s1)
    lbu $t2, 0x0($v0)
    addiu $t5, $v0, 0x1
    addu $t3, $t1, $t2
    andi $t4, $t3, 0xFFFF
    mtc1 $t4, $f6
    sh $t3, 0xBC($s1)
    bgez $t4, 10f
     cvt.s.w $f10, $f6
    lui $at, 0x4F80                      # 4.2949673e+09f
    mtc1 $at, $f8
    nop
    add.s $f10, $f10, $f8
10:
    swc1 $f10, 0x28($s1)
    sw $t5, 0x58($s1)
11:
    lhu $t6, 0xBC($s1)
    lw $v0, 0xC($s1)
    mtc1 $zero, $f16
    lbu $t8, 0x106($s1)
    lbu $v1, 0xFE($s1)
    sll $t7, $t6, 8
    addu $t9, $v0, $t7
    sw $t9, 0xC($s1)
    sh $zero, 0xC6($s1)
    sb $zero, 0x11A($s1)
    sw $v0, 0x10($s1)
    swc1 $f16, 0x40($s1)
    beq $v1, $zero, 18f
     sb $t8, 0x107($s1)
    lw $a2, 0x70($s1)
    sll $t0, $v1, 2
    beq $a2, $zero, 13f
     addu $v0, $a2, $t0
    lbu $t1, -0x30($v0)
    lw $t6, 0x54($s1)
    sh $t1, 0xCC($s1)
    lbu $t2, -0x2E($v0)
    move $a0, $s1
    bgez $t2, 12f
     sra $t3, $t2, 1
    addiu $at, $t2, 0x1
    sra $t3, $at, 1
12:
    sb $t3, 0xF2($s1)
    lbu $t4, -0x2F($v0)
    lw $t7, 0x10($t6)
    sll $t5, $t4, 3
    subu $t5, $t5, $t4
    jal MusicCmdEnvelope
     addu $a1, $t5, $t7
    lbu $t8, 0xFE($s1)
    lw $t9, 0x70($s1)
    sll $t0, $t8, 2
    addu $t1, $t9, $t0
    lbu $t2, -0x2D($t1)
    nop
    sb $t2, 0xFE($s1)
13:
    lui $t3, %hi(wave_count)
    lw $t3, %lo(wave_count)($t3)
    lhu $v0, 0xCC($s1)
    nop
    slt $at, $v0, $t3
    bne $at, $zero, 14f
     move $s0, $v0
    b 14f
     move $s0, $zero
14:
    lbu $t4, 0xE5($s1)
    nop
    bne $t4, $zero, 16f
     nop
    lbu $t6, 0xE4($s1)
    lui $a0, %hi(music_synthesizer)
    beq $t6, $zero, 15f
     addiu $a0, $a0, %lo(music_synthesizer)
    lw $t5, 0x24($sp)
    lui $t8, %hi(channel_voices)
    sll $t7, $t5, 3
    lw $t8, %lo(channel_voices)($t8)
    subu $t7, $t7, $t5
    sll $t7, $t7, 2
    jal alSynStopVoice
     addu $a1, $t7, $t8
15:
    li $t9, 0x1
    ori $t0, $zero, 0xFFFF
    li $t1, 0xFF
    sb $t9, 0xE4($s1)
    sh $t0, 0xB6($s1)
    sb $t1, 0xE3($s1)
    lw $t2, 0x24($sp)
    lui $t6, %hi(music_waves)
    lw $t6, %lo(music_waves)($t6)
    lui $t4, %hi(channel_voices)
    sll $t5, $s0, 2
    sll $t3, $t2, 3
    lw $t4, %lo(channel_voices)($t4)
    subu $t3, $t3, $t2
    addu $t7, $t6, $t5
    lw $a2, 0x0($t7)
    sll $t3, $t3, 2
    lui $a0, %hi(music_synthesizer)
    addiu $a0, $a0, %lo(music_synthesizer)
    jal alSynStartVoice
     addu $a1, $t3, $t4
16:
    lui $t8, %hi(music_wave_keys)
    lw $t8, %lo(music_wave_keys)($t8)
    lbu $t1, 0xFE($s1)
    addu $t9, $t8, $s0
    lbu $t0, 0x0($t9)
    lbu $t4, 0xE8($s1)
    addu $t2, $t0, $t1
    addiu $t3, $t2, -0x5
    bne $t4, $zero, 17f
     sb $t3, 0xFF($s1)
    lbu $t6, 0xF5($s1)
    sb $zero, 0xF8($s1)
    move $a0, $s1
    jal ChannelStartEnvelope
     sb $t6, 0xF9($s1)
17:
    lw $a1, 0x24($sp)
    jal ChannelTellPitch
     move $a0, $s1
    lw $a1, 0x24($sp)
    jal ChannelTellVolume
     move $a0, $s1
    lbu $a2, 0xF3($s1)
    lbu $t5, 0xE2($s1)
    lui $a0, %hi(music_synthesizer)
    beq $t5, $a2, 20f
     addiu $a0, $a0, %lo(music_synthesizer)
    sb $a2, 0xE2($s1)
    lw $t7, 0x24($sp)
    lui $t9, %hi(channel_voices)
    sll $t8, $t7, 3
    lw $t9, %lo(channel_voices)($t9)
    subu $t8, $t8, $t7
    sll $t8, $t8, 2
    jal alSynSetFXMix
     addu $a1, $t8, $t9
    b 21f
     lw $ra, 0x1C($sp)
18:
    lbu $t0, 0xF8($s1)
    li $t1, 0x4
    slti $at, $t0, 0x4
    beq $at, $zero, 20f
     li $t3, 0x1
    lw $t2, 0x0($s1)
    lbu $t4, 0xF9($s1)
    sb $t1, 0xF8($s1)
    sb $t3, 0xFA($s1)
    sw $t2, 0x100($s1)
    b 20f
     sb $t4, 0x104($s1)
19:
    lbu $t6, 0xE4($s1)
    lui $a0, %hi(music_synthesizer)
    beq $t6, $zero, 20f
     addiu $a0, $a0, %lo(music_synthesizer)
    sb $zero, 0xE4($s1)
    lw $t5, 0x24($sp)
    lui $t8, %hi(channel_voices)
    sll $t7, $t5, 3
    lw $t8, %lo(channel_voices)($t8)
    subu $t7, $t7, $t5
    sll $t7, $t7, 2
    jal alSynStopVoice
     addu $a1, $t7, $t8
20:
    lw $ra, 0x1C($sp)
21:
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8009E76C ChannelTellVolume
# WHAT IT DOES: Works out a channel's volume and pan and tells its voice.
# HOW: The volume is the product of the channel's own, the envelope, the
#   velocity, the one set from outside, that of all songs or all effects, and
#   the fade when it is being stopped. The voice is told only what changed, and
#   takes one update to get there.
# Entry: the channel, its number. Exit: nothing.
.section .text.ChannelTellVolume, "ax", @progbits
.globl ChannelTellVolume
ChannelTellVolume:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    sw $a1, 0x24($sp)
    lbu $t7, 0xF9($a0)
    lbu $t6, 0xEF($a0)
    lbu $t9, 0x108($a0)
    multu $t6, $t7
    lh $t1, 0xB0($a0)
    ori $at, $zero, 0x8000
    move $s0, $a0
    mflo $t8
    nop
    nop
    multu $t8, $t9
    mflo $t0
    nop
    nop
    multu $t0, $t1
    mflo $v0
    srl $t2, $v0, 13
    sltu $at, $t2, $at
    bne $at, $zero, 1f
     move $v0, $t2
    li $v0, 0x7FFF
1:
    lhu $t3, 0xBE($s0)
    li $at, -0x1
    bne $t3, $zero, 2f
     nop
    lui $t4, %hi(songs_volume)
    lhu $t4, %lo(songs_volume)($t4)
    nop
    multu $v0, $t4
    mflo $v0
    b 3f
     lw $v1, 0x18($s0)
2:
    lui $t5, %hi(effects_volume)
    lhu $t5, %lo(effects_volume)($t5)
    nop
    multu $v0, $t5
    mflo $v0
    nop
    nop
    lw $v1, 0x18($s0)
3:
    srl $t6, $v0, 15
    beq $v1, $at, 5f
     move $v0, $t6
    multu $v1, $v0
    lw $t8, 0x1C($s0)
    mflo $t7
    nop
    nop
    divu $zero, $t7, $t8
    bne $t8, $zero, 4f
     nop
    break 7
4:
    mflo $v0
    nop
    nop
5:
    lhu $t9, 0xB6($s0)
    lui $t4, %hi(music_updates_a_second)
    beq $v0, $t9, 8f
     lui $t5, 0xF                         # 0x000F4240
    sh $v0, 0xB6($s0)
    lw $t4, %lo(music_updates_a_second)($t4)
    ori $t5, $t5, 0x4240
    div $zero, $t5, $t4
    lw $t0, 0x24($sp)
    lui $t2, %hi(channel_voices)
    sll $t1, $t0, 3
    lw $t2, %lo(channel_voices)($t2)
    sll $a2, $v0, 16
    subu $t1, $t1, $t0
    sll $t1, $t1, 2
    sra $t3, $a2, 16
    lui $a0, %hi(music_synthesizer)
    addiu $a0, $a0, %lo(music_synthesizer)
    move $a2, $t3
    addu $a1, $t1, $t2
    bne $t4, $zero, 6f
     nop
    break 7
6:
    li $at, -0x1
    bne $t4, $at, 7f
     lui $at, 0x8000                      # 0x80000000
    bne $t5, $at, 7f
     nop
    break 6
7:
    mflo $a3
    jal alSynSetVol
     nop
8:
    lbu $t6, 0xF2($s0)
    lh $t7, 0xB2($s0)
    lbu $t0, 0xE3($s0)
    multu $t6, $t7
    lui $a0, %hi(music_synthesizer)
    addiu $a0, $a0, %lo(music_synthesizer)
    lui $t3, %hi(channel_voices)
    mflo $v0
    sra $t8, $v0, 7
    andi $t9, $t8, 0x7F
    beq $t9, $t0, 9f
     andi $a2, $t9, 0xFF
    sb $t9, 0xE3($s0)
    lw $t1, 0x24($sp)
    lw $t3, %lo(channel_voices)($t3)
    sll $t2, $t1, 3
    subu $t2, $t2, $t1
    sll $t2, $t2, 2
    jal alSynSetPan
     addu $a1, $t2, $t3
9:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8009E938 ChannelTellPitch
# WHAT IT DOES: Works out a channel's pitch and tells its voice.
# HOW: In semitones: the key, or where a slide from the last note has got to,
#   then vibrato, transposing, detuning, wobble, what the wave is off by, the
#   bend and what was set from outside. An octave doubles the speed the wave
#   is played at; the same variable holds that speed from there on. More than
#   twice the speed cannot be played: then the note is made silent. The voice
#   is told only when the pitch changed.
# Entry: the channel, its number. Exit: nothing.
.section .text.ChannelTellPitch, "ax", @progbits
.globl ChannelTellPitch
ChannelTellPitch:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a1, 0x1C($sp)
    lbu $v0, 0xFF($a0)
    li $t3, 0x1
    andi $t6, $v0, 0x80
    beq $t6, $zero, 1f
     subu $t7, $zero, $v0
    li $t8, -0x100
    subu $t9, $t8, $t7
    mtc1 $t9, $f4
    b 2f
     cvt.s.w $f2, $f4
1:
    mtc1 $v0, $f6
    nop
    cvt.s.w $f2, $f6
2:
    lbu $v0, 0xEA($a0)
    lui $t6, %hi(music_wave_detunes)
    beq $v0, $zero, 4f
     nop
    lhu $t0, 0xC6($a0)
    nop
    slt $at, $v0, $t0
    bne $at, $zero, 4f
     nop
    lwc1 $f12, 0x3C($a0)
    mtc1 $v0, $f10
    sub.s $f8, $f2, $f12
    bgez $v0, 3f
     cvt.s.w $f16, $f10
    lui $at, 0x4F80                      # 4.2949673e+09f
    mtc1 $at, $f18
    nop
    add.s $f16, $f16, $f18
3:
    nop
    div.s $f0, $f8, $f16
    lwc1 $f4, 0x40($a0)
    nop
    mul.s $f0, $f0, $f4
    add.s $f2, $f12, $f0
4:
    lbu $t2, 0xE7($a0)
    lb $t1, 0x118($a0)
    subu $t4, $t3, $t2
    mtc1 $t4, $f18
    mtc1 $t1, $f6
    cvt.s.w $f8, $f18
    lwc1 $f4, 0x48($a0)
    lb $t5, 0x11A($a0)
    cvt.s.w $f10, $f6
    lwc1 $f18, 0x2C($a0)
    lhu $t8, 0xCC($a0)
    mul.s $f16, $f10, $f8
    mtc1 $t5, $f8
    swc1 $f2, 0x4C($a0)
    sb $zero, 0xE7($a0)
    add.s $f6, $f4, $f16
    lw $t6, %lo(music_wave_detunes)($t6)
    cvt.s.w $f4, $f8
    lbu $t0, 0xF1($a0)
    sll $t7, $t8, 2
    add.s $f10, $f6, $f18
    addu $t9, $t6, $t7
    add.s $f16, $f10, $f4
    lwc1 $f6, 0x0($t9)
    add.s $f2, $f2, $f16
    mtc1 $t0, $f18
    mtc1 $zero, $f16
    add.s $f2, $f2, $f6
    bgez $t0, 5f
     cvt.s.w $f8, $f18
    lui $at, 0x4F80                      # 4.2949673e+09f
    mtc1 $at, $f10
    nop
    add.s $f8, $f8, $f10
5:
    lui $at, 0x3F90                      # 0.015625, a double
    mtc1 $at, $f17
    lbu $t1, 0xF0($a0)
    cvt.d.s $f4, $f8
    mtc1 $t1, $f18
    mul.d $f6, $f4, $f16
    mtc1 $zero, $f16
    lui $at, 0x4F80                      # 0x4F800000
    bgez $t1, 6f
     cvt.s.w $f10, $f18
    mtc1 $at, $f8
    nop
    add.s $f10, $f10, $f8
6:
    lui $at, 0x4050                      # 3.25f
    mtc1 $at, $f17
    cvt.d.s $f4, $f10
    sub.d $f18, $f4, $f16
    lwc1 $f16, 0x50($a0)
    mul.d $f8, $f6, $f18
    cvt.d.s $f10, $f2
    lwc1 $f6, 0x24($a0)
    lui $at, %hi(D_800E1A70)
    add.d $f4, $f10, $f8
    cvt.s.d $f2, $f4
    add.s $f2, $f2, $f16
    c.eq.s $f2, $f6
    nop
    bc1t 9f
     lw $ra, 0x14($sp)
    swc1 $f2, 0x24($a0)
    lwc1 $f10, %lo(D_800E1A74)($at)      # 1.46601547e+13f
    lwc1 $f11, %lo(D_800E1A70)($at)      # 1.41666663f
    cvt.d.s $f18, $f2
    mul.d $f8, $f18, $f10
    sw $a0, 0x18($sp)
    jal MusicPowerOfTwo
     cvt.s.d $f12, $f8
    mtc1 $zero, $f12
    lw $a0, 0x18($sp)
    c.lt.s $f0, $f12
    mov.s $f2, $f0
    bc1f 7f
     lui $at, 0x4000                      # 2.0, a double
    mov.s $f2, $f12
7:
    mtc1 $at, $f5
    mtc1 $zero, $f4
    cvt.d.s $f16, $f2
    c.lt.d $f4, $f16
    lui $at, 0x4000                      # 2f
    bc1f 8f
     lui $t4, %hi(channel_voices)
    mtc1 $at, $f2
    sb $zero, 0x108($a0)
8:
    lw $t3, 0x1C($sp)
    lw $t4, %lo(channel_voices)($t4)
    sll $t2, $t3, 3
    subu $t2, $t2, $t3
    sll $t2, $t2, 2
    lui $a0, %hi(music_synthesizer)
    mfc1 $a2, $f2
    addiu $a0, $a0, %lo(music_synthesizer)
    jal alSynSetPitch
     addu $a1, $t2, $t4
    lw $ra, 0x14($sp)
9:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8009EB6C ChannelStartEnvelope
# WHAT IT DOES: Starts a note's envelope and settles when the note is let go.
# HOW: A number of ticks after its start, when that is set, or before its end;
#   an endless note never.
# Entry: the channel. Exit: nothing.
.section .text.ChannelStartEnvelope, "ax", @progbits
.globl ChannelStartEnvelope
ChannelStartEnvelope:
    lhu $t6, 0xBC($a0)
    li $at, 0x7FFF
    beq $t6, $at, 2f
     lui $t4, 0x7FFF                      # 0x7FFF0000
    lhu $v0, 0xC2($a0)
    nop
    beq $v0, $zero, 1f
     nop
    lw $t7, 0x10($a0)
    sll $t8, $v0, 8
    addu $t9, $t7, $t8
    b 3f
     sw $t9, 0x100($a0)
1:
    lhu $t1, 0xC4($a0)
    lw $t0, 0xC($a0)
    sll $t2, $t1, 8
    subu $t3, $t0, $t2
    b 3f
     sw $t3, 0x100($a0)
2:
    ori $t4, $t4, 0xFFFF
    sw $t4, 0x100($a0)
3:
    lbu $t5, 0xF5($a0)
    lbu $t6, 0xF4($a0)
    li $t7, 0x1
    sb $t7, 0xF8($a0)
    sb $t5, 0xF9($a0)
    jr $ra
     sb $t6, 0xFA($a0)

# @routine 8009EBDC ChannelRunEnvelope
# WHAT IT DOES: Moves a channel's envelope on.
# HOW: Once in envelope_speed updates. The attack goes in a straight line from
#   the first level to the peak, the decay from there to the sustain level,
#   where it stays; from the time the note is let go the release goes down to
#   nothing from wherever it was.
# Entry: the channel. Exit: nothing.
.section .text.ChannelRunEnvelope, "ax", @progbits
.globl ChannelRunEnvelope
ChannelRunEnvelope:
    lbu $v0, 0xF8($a0)
    nop
    beq $v0, $zero, 17f
     nop
    lw $t6, 0x0($a0)
    lw $t7, 0x100($a0)
    nop
    sltu $at, $t6, $t7
    bne $at, $zero, 1f
     slti $at, $v0, 0x4
    beq $at, $zero, 1f
     nop
    lbu $t0, 0xF9($a0)
    li $t8, 0x4
    li $t9, 0x1
    sb $t8, 0xF8($a0)
    sb $t9, 0xFA($a0)
    sb $t0, 0x104($a0)
1:
    lbu $t1, 0xFA($a0)
    li $at, 0x1
    addiu $t2, $t1, -0x1
    andi $t3, $t2, 0xFF
    bne $t3, $zero, 17f
     sb $t2, 0xFA($a0)
    lbu $v1, 0xF4($a0)
    lbu $v0, 0xF8($a0)
    sb $v1, 0xFA($a0)
    beq $v0, $at, 2f
     move $a1, $v0
    li $at, 0x2
    beq $a1, $at, 7f
     nop
    li $at, 0x3
    beq $a1, $at, 17f
     li $at, 0x4
    beq $a1, $at, 12f
     nop
    jr $ra
     nop
2:
    lw $t4, 0x0($a0)
    lw $t5, 0x10($a0)
    lbu $t7, 0xFB($a0)
    subu $a1, $t4, $t5
    srl $t6, $a1, 8
    divu $zero, $t6, $v1
    move $a1, $t6
    bne $v1, $zero, 3f
     nop
    break 7
3:
    addiu $t2, $v0, 0x1
    mflo $a1
    sltu $at, $a1, $t7
    beq $at, $zero, 6f
     nop
    lbu $v0, 0xF5($a0)
    lbu $t8, 0xF6($a0)
    lwc1 $f6, 0x30($a0)
    subu $t9, $t8, $v0
    mtc1 $t9, $f4
    mtc1 $a1, $f8
    cvt.s.w $f0, $f4
    mtc1 $v0, $f18
    lui $at, 0x4F80                      # 0x4F800000
    mul.s $f0, $f0, $f6
    bgez $a1, 4f
     cvt.s.w $f10, $f8
    mtc1 $at, $f16
    nop
    add.s $f10, $f10, $f16
4:
    mul.s $f0, $f0, $f10
    lui $at, 0x4F80                      # 0x4F800000
    bgez $v0, 5f
     cvt.s.w $f4, $f18
    mtc1 $at, $f6
    nop
    add.s $f4, $f4, $f6
5:
    add.s $f8, $f4, $f0
    cfc1 $t0, $31
    nop
    ori $at, $t0, 0x3
    xori $at, $at, 0x2
    ctc1 $at, $31
    nop
    cvt.w.s $f16, $f8
    mfc1 $t1, $f16
    ctc1 $t0, $31
    jr $ra
     sb $t1, 0xF9($a0)
6:
    lbu $t3, 0xF6($a0)
    sb $t2, 0xF8($a0)
    jr $ra
     sb $t3, 0xF9($a0)
7:
    lw $t4, 0x0($a0)
    lw $t5, 0x10($a0)
    lbu $t8, 0xFB($a0)
    subu $t6, $t4, $t5
    srl $t7, $t6, 8
    subu $a1, $t7, $t8
    divu $zero, $a1, $v1
    lbu $t9, 0xFC($a0)
    bne $v1, $zero, 8f
     nop
    break 7
8:
    addiu $t4, $v0, 0x1
    mflo $a1
    sltu $at, $a1, $t9
    beq $at, $zero, 11f
     nop
    lbu $v0, 0xF6($a0)
    lbu $t0, 0xF7($a0)
    lwc1 $f18, 0x34($a0)
    subu $t1, $t0, $v0
    mtc1 $t1, $f10
    mtc1 $a1, $f6
    cvt.s.w $f0, $f10
    mtc1 $v0, $f16
    lui $at, 0x4F80                      # 0x4F800000
    mul.s $f0, $f0, $f18
    bgez $a1, 9f
     cvt.s.w $f4, $f6
    mtc1 $at, $f8
    nop
    add.s $f4, $f4, $f8
9:
    mul.s $f0, $f0, $f4
    lui $at, 0x4F80                      # 0x4F800000
    bgez $v0, 10f
     cvt.s.w $f10, $f16
    mtc1 $at, $f18
    nop
    add.s $f10, $f10, $f18
10:
    add.s $f6, $f10, $f0
    cfc1 $t2, $31
    nop
    ori $at, $t2, 0x3
    xori $at, $at, 0x2
    ctc1 $at, $31
    nop
    cvt.w.s $f8, $f6
    mfc1 $t3, $f8
    ctc1 $t2, $31
    jr $ra
     sb $t3, 0xF9($a0)
11:
    lbu $t5, 0xF7($a0)
    sb $t4, 0xF8($a0)
    jr $ra
     sb $t5, 0xF9($a0)
12:
    lw $t6, 0x0($a0)
    lw $t7, 0x100($a0)
    lbu $t9, 0xFD($a0)
    subu $a1, $t6, $t7
    srl $t8, $a1, 8
    divu $zero, $t8, $v1
    move $a1, $t8
    bne $v1, $zero, 13f
     nop
    break 7
13:
    addiu $t3, $v0, 0x1
    mflo $a1
    sltu $at, $a1, $t9
    beq $at, $zero, 16f
     nop
    lbu $t0, 0x104($a0)
    lui $at, 0x4F80                      # 0x4F800000
    mtc1 $t0, $f4
    bgez $t0, 14f
     cvt.s.w $f2, $f4
    mtc1 $at, $f16
    nop
    add.s $f2, $f2, $f16
14:
    lwc1 $f18, 0x38($a0)
    mtc1 $a1, $f10
    mul.s $f0, $f2, $f18
    lui $at, 0x4F80                      # 0x4F800000
    bgez $a1, 15f
     cvt.s.w $f6, $f10
    mtc1 $at, $f8
    nop
    add.s $f6, $f6, $f8
15:
    mul.s $f0, $f0, $f6
    sub.s $f4, $f2, $f0
    cfc1 $t1, $31
    nop
    ori $at, $t1, 0x3
    xori $at, $at, 0x2
    ctc1 $at, $31
    nop
    cvt.w.s $f16, $f4
    mfc1 $t2, $f16
    ctc1 $t1, $31
    jr $ra
     sb $t2, 0xF9($a0)
16:
    sb $t3, 0xF8($a0)
    sb $zero, 0xF9($a0)
17:
    jr $ra
     nop

# @routine 8009EEE8 ChannelRunWobble
# WHAT IT DOES: Moves a channel's wobble on: the pitch jumps off the note and
#   back.
# HOW: Two counts take turns. The count goes round from 0 to 255 while there is
#   no wobble.
# Entry: the channel. Exit: nothing; the wobble in semitones.
.section .text.ChannelRunWobble, "ax", @progbits
.globl ChannelRunWobble
ChannelRunWobble:
    lbu $t6, 0x107($a0)
    nop
    addiu $t7, $t6, -0x1
    andi $t8, $t7, 0xFF
    bne $t8, $zero, 2f
     sb $t7, 0x107($a0)
    lbu $v0, 0xEB($a0)
    nop
    beq $v0, $zero, 2f
     nop
    lb $t9, 0x11A($a0)
    nop
    bne $t9, $zero, 1f
     nop
    lb $t0, 0x119($a0)
    sb $v0, 0x107($a0)
    jr $ra
     sb $t0, 0x11A($a0)
1:
    lbu $t1, 0x106($a0)
    sb $zero, 0x11A($a0)
    sb $t1, 0x107($a0)
2:
    jr $ra
     nop

# @routine 8009EF44 ChannelRunVibrato
# WHAT IT DOES: Moves a channel's vibrato on.
# HOW: A sine that goes round once in vibrato_speed ticks, from vibrato_delay
#   ticks into the note.
# Entry: the channel. Exit: nothing; the vibrato in semitones.
.section .text.ChannelRunVibrato, "ax", @progbits
.globl ChannelRunVibrato
ChannelRunVibrato:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lbu $v0, 0xE9($a0)
    nop
    beq $v0, $zero, 2f
     lw $ra, 0x14($sp)
    lhu $t6, 0xC6($a0)
    lbu $t7, 0x105($a0)
    nop
    subu $v1, $t6, $t7
    blez $v1, 2f
     lw $ra, 0x14($sp)
    mtc1 $v1, $f4
    mtc1 $v0, $f8
    cvt.s.w $f6, $f4
    bgez $v0, 1f
     cvt.s.w $f10, $f8
    lui $at, 0x4F80                      # 4.2949673e+09f
    mtc1 $at, $f16
    nop
    add.s $f10, $f10, $f16
1:
    nop
    div.s $f18, $f6, $f10
    lui $at, 0x4000                      # 2f
    mtc1 $at, $f4
    lui $at, %hi(D_800E1A7C)
    lwc1 $f7, %lo(D_800E1A78)($at)       # 2.142699f
    lwc1 $f6, %lo(D_800E1A7C)($at)       # 153978016f
    sw $a0, 0x18($sp)
    mul.s $f8, $f18, $f4
    cvt.d.s $f16, $f8
    mul.d $f10, $f16, $f6
    jal sinf
     cvt.s.d $f12, $f10
    lw $a0, 0x18($sp)
    nop
    lwc1 $f18, 0x44($a0)
    nop
    mul.s $f2, $f0, $f18
    swc1 $f2, 0x48($a0)
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8009EFF4 ChannelReadVolume
# WHAT IT DOES: Reads a channel's volume stream up to now.
# HOW: One step for each tick. A byte is a volume; with its top bit set it lasts
#   longer than a tick, and one or two bytes more say how long.
# Entry: the channel. Exit: nothing; its volume.
.section .text.ChannelReadVolume, "ax", @progbits
.globl ChannelReadVolume
ChannelReadVolume:
    lw $v0, 0x4($a0)
    lw $t6, 0x0($a0)
    li $a2, 0x1
    sltu $at, $v0, $t6
    beq $at, $zero, 5f
     nop
1:
    lhu $t8, 0xC8($a0)
    addiu $t7, $v0, 0x100
    addiu $t9, $t8, -0x1
    andi $t0, $t9, 0xFFFF
    sw $t7, 0x4($a0)
    bne $t0, $zero, 4f
     sh $t9, 0xC8($a0)
    lw $v1, 0x60($a0)
    nop
    lbu $v0, 0x0($v1)
    addiu $t1, $v1, 0x1
    slti $at, $v0, 0x80
    sw $t1, 0x60($a0)
    bne $at, $zero, 3f
     move $a1, $v0
    andi $t2, $a1, 0x7F
    sb $t2, 0xEF($a0)
    lbu $v0, 0x0($t1)
    addiu $t3, $t1, 0x1
    slti $at, $v0, 0x80
    sw $t3, 0x60($a0)
    bne $at, $zero, 2f
     move $a1, $v0
    andi $t4, $v0, 0x7F
    sll $t6, $t4, 8
    sh $t6, 0xC8($a0)
    lbu $t7, 0x0($t3)
    addiu $t0, $t3, 0x1
    addu $t8, $t6, $t7
    addiu $t9, $t8, 0x2
    sh $t9, 0xC8($a0)
    b 4f
     sw $t0, 0x60($a0)
2:
    addiu $t1, $a1, 0x2
    b 4f
     sh $t1, 0xC8($a0)
3:
    sb $v0, 0xEF($a0)
    sh $a2, 0xC8($a0)
4:
    lw $v0, 0x4($a0)
    lw $t2, 0x0($a0)
    nop
    sltu $at, $v0, $t2
    bne $at, $zero, 1b
     nop
5:
    jr $ra
     nop

# @routine 8009F0C4 ChannelReadBend
# WHAT IT DOES: Reads a channel's pitch bend stream up to now.
# HOW: As ChannelReadVolume reads the volume.
# Entry: the channel. Exit: nothing; its bend.
.section .text.ChannelReadBend, "ax", @progbits
.globl ChannelReadBend
ChannelReadBend:
    lw $v0, 0x8($a0)
    lw $t6, 0x0($a0)
    li $a2, 0x1
    sltu $at, $v0, $t6
    beq $at, $zero, 5f
     nop
1:
    lhu $t8, 0xCA($a0)
    addiu $t7, $v0, 0x100
    addiu $t9, $t8, -0x1
    andi $t0, $t9, 0xFFFF
    sw $t7, 0x8($a0)
    bne $t0, $zero, 4f
     sh $t9, 0xCA($a0)
    lw $v1, 0x68($a0)
    nop
    lbu $v0, 0x0($v1)
    addiu $t1, $v1, 0x1
    slti $at, $v0, 0x80
    sw $t1, 0x68($a0)
    bne $at, $zero, 3f
     move $a1, $v0
    andi $t2, $a1, 0x7F
    sb $t2, 0xF0($a0)
    lbu $v0, 0x0($t1)
    addiu $t3, $t1, 0x1
    slti $at, $v0, 0x80
    sw $t3, 0x68($a0)
    bne $at, $zero, 2f
     move $a1, $v0
    andi $t4, $v0, 0x7F
    sll $t6, $t4, 8
    sh $t6, 0xCA($a0)
    lbu $t7, 0x0($t3)
    addiu $t0, $t3, 0x1
    addu $t8, $t6, $t7
    addiu $t9, $t8, 0x2
    sh $t9, 0xCA($a0)
    b 4f
     sw $t0, 0x68($a0)
2:
    addiu $t1, $a1, 0x2
    b 4f
     sh $t1, 0xCA($a0)
3:
    sb $v0, 0xF0($a0)
    sh $a2, 0xCA($a0)
4:
    lw $v0, 0x8($a0)
    lw $t2, 0x0($a0)
    nop
    sltu $at, $v0, $t2
    bne $at, $zero, 1b
     nop
5:
    jr $ra
     nop

# @routine 8009F194 MusicPowerOfTwo
# WHAT IT DOES: Two to a power.
# HOW: The first seven terms of the series, for a negative power one over the
#   result for the positive one.
# Entry: the power. Exit: the result.
.section .text.MusicPowerOfTwo, "ax", @progbits
.globl MusicPowerOfTwo
MusicPowerOfTwo:
    mtc1 $zero, $f0
    lui $at, 0x3F80                      # 1f
    c.eq.s $f12, $f0
    nop
    bc1f 1f
     nop
    mtc1 $at, $f0
    jr $ra
     nop
1:
    c.lt.s $f0, $f12
    lui $at, 0x3FF0                      # 0x3FF00000
    bc1f 2f
     nop
    mul.s $f2, $f12, $f12
    lui $at, 0x3FF0                      # 1.875f
    mtc1 $at, $f17
    lui $at, %hi(D_800E1A84)
    mul.s $f14, $f2, $f2
    lwc1 $f7, %lo(D_800E1A80)($at)       # 1.79828668f
    lwc1 $f6, %lo(D_800E1A84)($at)       # -1.66303873e+38f
    lui $at, %hi(D_800E1A88)
    cvt.d.s $f4, $f12
    mul.d $f8, $f4, $f6
    lwc1 $f4, %lo(D_800E1A8C)($at)       # nanf
    lwc1 $f5, %lo(D_800E1A88)($at)       # 1.61522639f
    cvt.d.s $f18, $f2
    mtc1 $zero, $f16
    mul.d $f6, $f18, $f4
    add.d $f10, $f8, $f16
    lui $at, %hi(D_800E1A90)
    mul.s $f18, $f2, $f12
    add.d $f8, $f10, $f6
    lwc1 $f10, %lo(D_800E1A94)($at)      # -1.45825984e+14f
    lwc1 $f11, %lo(D_800E1A90)($at)      # 1.34701633f
    cvt.d.s $f4, $f18
    mul.d $f6, $f4, $f10
    lui $at, %hi(D_800E1A9C)
    lwc1 $f11, %lo(D_800E1A98)($at)      # 1.02889001f
    lwc1 $f10, %lo(D_800E1A9C)($at)      # 1.15318159e+29f
    lui $at, %hi(D_800E1AA0)
    add.d $f18, $f8, $f6
    cvt.d.s $f4, $f14
    mul.d $f8, $f4, $f10
    add.d $f6, $f18, $f8
    lwc1 $f18, %lo(D_800E1AA4)($at)      # -1.30717736e+24f
    mul.s $f4, $f14, $f12
    lwc1 $f19, %lo(D_800E1AA0)($at)      # 0.835334718f
    lui $at, %hi(D_800E1AA8)
    cvt.d.s $f10, $f4
    mul.d $f8, $f10, $f18
    add.d $f4, $f6, $f8
    lwc1 $f6, %lo(D_800E1AAC)($at)       # 2.45162224e-10f
    mul.s $f10, $f14, $f2
    lwc1 $f7, %lo(D_800E1AA8)($at)       # 0.641366065f
    cvt.d.s $f18, $f10
    mul.d $f8, $f18, $f6
    add.d $f10, $f4, $f8
    jr $ra
     cvt.s.d $f0, $f10
2:
    neg.s $f12, $f12
    mul.s $f2, $f12, $f12
    mtc1 $at, $f17
    lui $at, %hi(D_800E1AB4)
    lwc1 $f7, %lo(D_800E1AB0)($at)       # 1.79828668f
    mul.s $f14, $f2, $f2
    lwc1 $f6, %lo(D_800E1AB4)($at)       # -1.66303873e+38f
    cvt.d.s $f18, $f12
    lui $at, %hi(D_800E1AB8)
    mul.d $f4, $f18, $f6
    lwc1 $f18, %lo(D_800E1ABC)($at)      # nanf
    lwc1 $f19, %lo(D_800E1AB8)($at)      # 1.61522639f
    cvt.d.s $f10, $f2
    mtc1 $zero, $f16
    mul.d $f6, $f10, $f18
    add.d $f8, $f4, $f16
    lui $at, %hi(D_800E1AC0)
    mul.s $f10, $f2, $f12
    add.d $f4, $f8, $f6
    lwc1 $f8, %lo(D_800E1AC4)($at)       # -1.45825984e+14f
    lwc1 $f9, %lo(D_800E1AC0)($at)       # 1.34701633f
    cvt.d.s $f18, $f10
    mul.d $f6, $f18, $f8
    lui $at, %hi(D_800E1ACC)
    lwc1 $f9, %lo(D_800E1AC8)($at)       # 1.02889001f
    lwc1 $f8, %lo(D_800E1ACC)($at)       # 1.15318159e+29f
    lui $at, %hi(D_800E1AD0)
    add.d $f10, $f4, $f6
    cvt.d.s $f18, $f14
    mul.d $f4, $f18, $f8
    add.d $f6, $f10, $f4
    lwc1 $f10, %lo(D_800E1AD4)($at)      # -1.30717736e+24f
    mul.s $f18, $f14, $f12
    lwc1 $f11, %lo(D_800E1AD0)($at)      # 0.835334718f
    lui $at, %hi(D_800E1AD8)
    cvt.d.s $f8, $f18
    mul.d $f4, $f8, $f10
    add.d $f18, $f6, $f4
    lwc1 $f6, %lo(D_800E1ADC)($at)       # 2.45162224e-10f
    mul.s $f8, $f14, $f2
    lwc1 $f7, %lo(D_800E1AD8)($at)       # 0.641366065f
    cvt.d.s $f10, $f8
    mul.d $f4, $f10, $f6
    add.d $f8, $f18, $f4
    nop
    div.d $f10, $f16, $f8
    cvt.s.d $f0, $f10
    jr $ra
     nop

# @routine 8009F344 MusicSetBank
# WHAT IT DOES: Makes the list of the bank's waves.
# HOW: Offsets in the bank become addresses, and each wave's data a place in
#   the cartridge. A wave that was done before is left as it is.
# Entry: the bank; where in the cartridge the waves' data begins. Exit: nothing.
.section .text.MusicSetBank, "ax", @progbits
.globl MusicSetBank
MusicSetBank:
    addiu $sp, $sp, -0x28
    lui $t0, %hi(wave_bank)
    addiu $t0, $t0, %lo(wave_bank)
    sw $ra, 0x24($sp)
    sw $s1, 0x20($sp)
    sw $s0, 0x1C($sp)
    sw $a0, 0x0($t0)
    lw $t7, 0x10($a0)
    lui $t1, %hi(wave_count)
    addiu $t1, $t1, %lo(wave_count)
    move $s0, $a0
    move $s1, $a1
    lui $a2, %hi(sound_heap)
    sll $t9, $t7, 2
    sw $t9, 0x10($sp)
    addiu $a2, $a2, %lo(sound_heap)
    move $a1, $zero
    move $a0, $zero
    li $a3, 0x1
    jal alHeapDBAlloc
     sw $t7, 0x0($t1)
    lui $t1, %hi(wave_count)
    addiu $t1, $t1, %lo(wave_count)
    lw $t2, 0x0($t1)
    lui $a1, %hi(music_waves)
    addiu $a1, $a1, %lo(music_waves)
    lui $t0, %hi(wave_bank)
    addiu $t0, $t0, %lo(wave_bank)
    sw $v0, 0x0($a1)
    blez $t2, 4f
     move $a2, $zero
    move $a0, $zero
    li $a3, 0x1
1:
    lw $v1, 0x0($t0)
    lw $t6, 0x0($a1)
    addu $t3, $v1, $a0
    lw $t4, 0x14($t3)
    addu $t7, $t6, $a0
    addu $t5, $t4, $v1
    sw $t5, 0x0($t7)
    lw $t8, 0x0($a1)
    nop
    addu $t9, $t8, $a0
    lw $v0, 0x0($t9)
    nop
    lbu $t2, 0x9($v0)
    nop
    bne $t2, $zero, 3f
     nop
    lw $t3, 0x0($v0)
    nop
    addu $t4, $t3, $s1
    sw $t4, 0x0($v0)
    lw $t6, 0x0($a1)
    nop
    addu $t5, $t6, $a0
    lw $t7, 0x0($t5)
    nop
    sb $a3, 0x9($t7)
    lw $t8, 0x0($a1)
    nop
    addu $t9, $t8, $a0
    lw $v0, 0x0($t9)
    nop
    lw $v1, 0xC($v0)
    nop
    beq $v1, $zero, 2f
     nop
    lw $t2, 0x0($t0)
    nop
    addu $t3, $v1, $t2
    sw $t3, 0xC($v0)
    lw $t4, 0x0($a1)
    nop
    addu $t6, $t4, $a0
    lw $v0, 0x0($t6)
    nop
2:
    lbu $t5, 0x8($v0)
    nop
    bne $t5, $zero, 3f
     nop
    lw $t7, 0x10($v0)
    nop
    addu $t8, $t7, $s0
    sw $t8, 0x10($v0)
3:
    lw $t9, 0x0($t1)
    addiu $a2, $a2, 0x1
    slt $at, $a2, $t9
    bne $at, $zero, 1b
     addiu $a0, $a0, 0x4
4:
    jal osWritebackDCacheAll
     nop
    lw $ra, 0x24($sp)
    lw $s0, 0x1C($sp)
    lw $s1, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8009F4C8 MusicRandom
# WHAT IT DOES: A random number for the commands that want one.
# HOW: The state is moved up eight bits, each new bit set when exactly the
#   0x08000000 bit, or that and the 0x40000000 bit, was on. The state is signed,
#   so half of the results are negative.
# Entry: the range. Exit: a number between minus and plus half of it.
.section .text.MusicRandom, "ax", @progbits
.globl MusicRandom
MusicRandom:
    lui $a2, %hi(music_random_state)
    move $a1, $a0
    addiu $a2, $a2, %lo(music_random_state)
    move $v0, $zero
    li $t1, 0x8
    lui $t0, 0x800                       # 0x08000000
    lui $a3, 0x4800                      # 0x48000000
1:
    lw $a0, 0x0($a2)
    addiu $v0, $v0, 0x4
    and $v1, $a0, $a3
    sll $t6, $a0, 1
    beq $v1, $a3, 2f
     sw $t6, 0x0($a2)
    bne $v1, $t0, 3f
     nop
2:
    lw $t7, 0x0($a2)
    nop
    ori $t8, $t7, 0x1
    sw $t8, 0x0($a2)
3:
    lw $a0, 0x0($a2)
    nop
    and $v1, $a0, $a3
    sll $t9, $a0, 1
    beq $v1, $a3, 4f
     sw $t9, 0x0($a2)
    bne $v1, $t0, 5f
     nop
4:
    lw $t2, 0x0($a2)
    nop
    ori $t3, $t2, 0x1
    sw $t3, 0x0($a2)
5:
    lw $a0, 0x0($a2)
    nop
    and $v1, $a0, $a3
    sll $t4, $a0, 1
    beq $v1, $a3, 6f
     sw $t4, 0x0($a2)
    bne $v1, $t0, 7f
     nop
6:
    lw $t5, 0x0($a2)
    nop
    ori $t6, $t5, 0x1
    sw $t6, 0x0($a2)
7:
    lw $a0, 0x0($a2)
    nop
    and $v1, $a0, $a3
    sll $t7, $a0, 1
    beq $v1, $a3, 8f
     sw $t7, 0x0($a2)
    bne $v1, $t0, 9f
     nop
8:
    lw $t8, 0x0($a2)
    nop
    ori $t9, $t8, 0x1
    sw $t9, 0x0($a2)
9:
    bne $v0, $t1, 1b
     nop
    lw $t2, 0x0($a2)
    lui $at, 0x4780                      # 65536f
    mtc1 $t2, $f4
    mtc1 $at, $f2
    cvt.s.w $f6, $f4
    mtc1 $a1, $f8
    div.s $f0, $f6, $f2
    cvt.s.w $f10, $f8
    nop
    div.s $f0, $f0, $f2
    mul.s $f16, $f10, $f0
    cfc1 $t3, $31
    nop
    ori $at, $t3, 0x3
    xori $at, $at, 0x2
    ctc1 $at, $31
    nop
    cvt.w.s $f18, $f16
    mfc1 $v0, $f18
    ctc1 $t3, $31
    jr $ra
     nop

# @routine 8009F604 ChannelReset
# WHAT IT DOES: Puts a channel back to how a track finds it.
# HOW: All zero, then what is not zero: 120 beats a minute, full volume, the
#   middle. Only whether its voice sounds is kept, and the old values are ones
#   that never come, so that the voice is told everything.
# Entry: the channel. Exit: nothing.
.section .text.ChannelReset, "ax", @progbits
.globl ChannelReset
ChannelReset:
    lbu $v0, 0xE4($a0)
    sw $zero, 0x58($a0)
    move $v1, $a0
    move $a1, $zero
    li $a2, 0x11C
1:
    addiu $a1, $a1, 0x4
    sb $zero, 0x1($v1)
    sb $zero, 0x2($v1)
    sb $zero, 0x3($v1)
    addiu $v1, $v1, 0x4
    bne $a1, $a2, 1b
     sb $zero, -0x4($v1)
    li $a1, 0xFF
    ori $t6, $zero, 0xFFFF
    sh $t6, 0xB6($a0)
    sb $a1, 0xE2($a0)
    sb $a1, 0xE3($a0)
    lui $at, %hi(D_800E1AE0)
    lwc1 $f4, %lo(D_800E1AE0)($at)       # 99.9000015f
    lui $t7, %hi(music_updates_a_second)
    swc1 $f4, 0x24($a0)
    lw $t7, %lo(music_updates_a_second)($t7)
    li $t8, 0x6000
    div $zero, $t8, $t7
    li $a2, 0x1
    li $t1, 0x80
    li $a3, 0x7F
    li $t0, 0x40
    li $t2, 0x2
    li $t3, -0x1
    bne $t7, $zero, 2f
     nop
    break 7
2:
    li $at, -0x1
    bne $t7, $at, 3f
     lui $at, 0x8000                      # 0x80000000
    bne $t8, $at, 3f
     nop
    break 6
3:
    sh $a2, 0xBC($a0)
    sb $zero, 0xED($a0)
    sb $a3, 0xEE($a0)
    sb $a3, 0xEF($a0)
    sb $t0, 0xF0($a0)
    sb $t2, 0xF1($a0)
    sb $t0, 0xF2($a0)
    sh $a2, 0xC8($a0)
    sh $a2, 0xCA($a0)
    sw $t3, 0x18($a0)
    sh $t1, 0xB0($a0)
    mflo $v1
    andi $t9, $v1, 0xFFFF
    move $v1, $t9
    sh $t9, 0xBA($a0)
    sh $t9, 0xB8($a0)
    sh $t1, 0xB2($a0)
    sh $t1, 0xB4($a0)
    sb $v0, 0xE4($a0)
    jr $ra
     sh $zero, 0xBE($a0)

# @routine 8009F6F4 ChannelFindFree
# WHAT IT DOES: Finds a free channel for a song's track.
# HOW: The first one that has nothing to read; what it is for plays no part.
# Entry: the song and the track, neither used. Exit: the channel's number, -1
#   when there is none.
.section .text.ChannelFindFree, "ax", @progbits
.globl ChannelFindFree
ChannelFindFree:
    sw $a0, 0x0($sp)
    lui $a0, %hi(channel_count)
    lw $a0, %lo(channel_count)($a0)
    lui $v0, %hi(music_channels)
    lw $v0, %lo(music_channels)($v0)
    sw $a1, 0x4($sp)
    blez $a0, 3f
     move $v1, $zero
1:
    lw $t6, 0x58($v0)
    nop
    bne $t6, $zero, 2f
     nop
    jr $ra
     move $v0, $v1
2:
    addiu $v1, $v1, 0x1
    slt $at, $v1, $a0
    bne $at, $zero, 1b
     addiu $v0, $v0, 0x11C
3:
    li $v0, -0x1
    jr $ra
     nop

# @routine 8009F748 MusicFill
# WHAT IT DOES: Fills memory with one value.
# HOW: Byte by byte.
# Entry: where; the value; how many bytes. Exit: nothing.
.section .text.MusicFill, "ax", @progbits
.globl MusicFill
MusicFill:
    move $v1, $a2
    sw $a1, 0x4($sp)
    andi $t6, $a1, 0xFF
    move $a1, $t6
    move $v0, $a0
    beq $a2, $zero, 2f
     addiu $a2, $a2, -0x1
1:
    move $v1, $a2
    sb $a1, 0x0($v0)
    addiu $v0, $v0, 0x1
    bne $a2, $zero, 1b
     addiu $a2, $a2, -0x1
2:
    jr $ra
     nop

# @routine 8009F780 ChannelStartEffect
# WHAT IT DOES: Puts a sound effect on a channel.
# HOW: The channel is put back to the start and gets a new handle.
# Entry: the channel; the effect's number; volume and pan, 0x80 as written; the
#   priority. Exit: the handle.
.section .text.ChannelStartEffect, "ax", @progbits
.globl ChannelStartEffect
ChannelStartEffect:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a1, 0x1C($sp)
    sw $a2, 0x20($sp)
    sw $a3, 0x24($sp)
    jal ChannelReset
     sw $a0, 0x18($sp)
    lw $a0, 0x18($sp)
    lw $a2, 0x1C($sp)
    lui $a1, %hi(music_next_handle)
    sh $a2, 0xBE($a0)
    lw $t6, 0x20($sp)
    addiu $a1, $a1, %lo(music_next_handle)
    sh $t6, 0xB0($a0)
    lw $t7, 0x24($sp)
    lui $t2, %hi(effect_tracks)
    sh $t7, 0xB2($a0)
    lw $t8, 0x0($a1)
    sll $t3, $a2, 2
    sw $t8, 0x14($a0)
    lw $t9, 0x0($a1)
    lw $t1, 0x28($sp)
    addiu $t0, $t9, 0x1
    sw $t0, 0x0($a1)
    sw $t1, 0x20($a0)
    lw $t2, %lo(effect_tracks)($t2)
    lw $v0, 0x14($a0)
    addu $t4, $t2, $t3
    lw $v1, 0x0($t4)
    nop
    sw $v1, 0x5C($a0)
    sw $v1, 0x58($a0)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
