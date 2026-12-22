# The music player: songs and sound effects. Each has some channels, a channel
# reads a track of notes and commands (music_commands.c) and two smaller
# streams, volume and pitch bend, and drives one voice of the synthesizer. The
# game only starts, stops and sets things here; the sound thread calls the
# update once for each frame of the television.

.set noreorder
.set noat
.set nomacro

# @routine 80072030 PlayerStart
# WHAT IT DOES: Starts the music player: memory, channels, voices, waves and
#   the thread that makes the sound.
# HOW: The memory it is given is cleared and everything taken from it. A PAL
#   television gives 50 updates a second, any other 60. The synthesizer is
#   told to call the update (PlayerUpdate).
# Entry: the settings. Exit: how much of the memory is used.
.section .text.PlayerStart, "ax", @progbits
.globl PlayerStart
PlayerStart:
    addiu $sp, $sp, -0x78
    sw $s3, 0x6C($sp)
    addu $s3, $a0, $zero
    sw $ra, 0x70($sp)
    sw $s2, 0x68($sp)
    sw $s1, 0x64($sp)
    sw $s0, 0x60($sp)
    lw $v0, 0x0($s3)
    lw $v1, 0x4($s3)
    lw $a0, 0x1C($s3)
    lw $a1, 0x20($s3)
    lui $a2, %hi(tv_kind)
    lw $a2, %lo(tv_kind)($a2)
    lui $at, %hi(player_flags)
    sw $v0, %lo(player_flags)($at)
    lui $at, %hi(channel_count)
    sw $v1, %lo(channel_count)($at)
    lui $at, %hi(effect_tracks)
    sw $a0, %lo(effect_tracks)($at)
    lui $at, %hi(effect_priority_table)
    sw $a1, %lo(effect_priority_table)($at)
    bne $a2, $zero, 1f
     li $v0, 0x3C
    li $v0, 0x32
1:
    lui $at, %hi(player_rate)
    sw $v0, %lo(player_rate)($at)
    lui $v1, %hi(player_rate)
    lw $v1, %lo(player_rate)($v1)
    lui $v0, 0xF                         # 0x000F4240
    ori $v0, $v0, 0x4240
    div $zero, $v0, $v1
    bne $v1, $zero, 2f
     nop
    break 7
2:
    li $at, -0x1
    bne $v1, $at, 3f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 3f
     nop
    break 6
3:
    mflo $v0
    lw $a0, 0xC($s3)
    lw $a2, 0x10($s3)
    lui $at, %hi(player_period)
    sw $v0, %lo(player_period)($at)
    jal PlayerFill
     addu $a1, $zero, $zero
    lw $a1, 0xC($s3)
    lw $a2, 0x10($s3)
    lui $s0, %hi(player_heap)
    addiu $s0, $s0, %lo(player_heap)
    jal alHeapInit
     addu $a0, $s0, $zero
    addu $a0, $zero, $zero
    addu $a1, $zero, $zero
    lui $v1, %hi(channel_count)
    lw $v1, %lo(channel_count)($v1)
    addu $a2, $s0, $zero
    li $a3, 0x1
    sll $v0, $v1, 3
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    jal alHeapDBAlloc
     sw $v0, 0x10($sp)
    addu $a0, $zero, $zero
    addu $a1, $zero, $zero
    lui $v1, %hi(channel_count)
    lw $v1, %lo(channel_count)($v1)
    addu $a2, $s0, $zero
    li $a3, 0x1
    lui $at, %hi(channel_voices)
    sw $v0, %lo(channel_voices)($at)
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    jal alHeapDBAlloc
     sw $v0, 0x10($sp)
    lw $a0, 0x24($s3)
    lui $at, %hi(player_channels)
    jal PlayerQueueMake
     sw $v0, %lo(player_channels)($at)
    lui $v0, %hi(channel_count)
    lw $v0, %lo(channel_count)($v0)
    lui $a0, %hi(channel_voices)
    lw $a0, %lo(channel_voices)($a0)
    addu $a1, $zero, $zero
    sll $a2, $v0, 3
    subu $a2, $a2, $v0
    jal PlayerFill
     sll $a2, $a2, 2
    lui $v0, %hi(channel_count)
    lw $v0, %lo(channel_count)($v0)
    lui $a0, %hi(player_channels)
    lw $a0, %lo(player_channels)($a0)
    addu $a1, $zero, $zero
    sll $a2, $v0, 2
    addu $a2, $a2, $v0
    sll $a2, $a2, 2
    subu $a2, $a2, $v0
    sll $a2, $a2, 2
    addu $a2, $a2, $v0
    jal PlayerFill
     sll $a2, $a2, 2
    lw $a0, 0x14($s3)
    beq $a0, $zero, 4f
     nop
    jal BankPlace
     lw $a1, 0x18($s3)
    lw $v0, 0x14($s3)
    lui $at, %hi(bank_now)
    sw $v0, %lo(bank_now)($at)
    lui $at, %hi(bank_usual)
    j 5f
     sw $v0, %lo(bank_usual)($at)
4:
    lui $at, %hi(bank_usual)
    sw $zero, %lo(bank_usual)($at)
5:
    lui $v0, %hi(channel_count)
    lw $v0, %lo(channel_count)($v0)
    sw $v0, 0x20($sp)
    sw $v0, 0x24($sp)
    lw $v1, 0x2C($s3)
    li $v0, 0x2
    sb $v0, 0x3C($sp)
    lui $v0, %hi(player_heap)
    addiu $v0, $v0, %lo(player_heap)
    sw $zero, 0x30($sp)
    sw $zero, 0x38($sp)
    sw $v0, 0x34($sp)
    sw $v1, 0x28($sp)
    lw $v0, 0x30($s3)
    sw $v0, 0x48($sp)
    lw $v0, 0x38($s3)
    sw $v0, 0x4C($sp)
    lw $v0, 0x34($s3)
    sw $v0, 0x50($sp)
    lw $v1, 0x40($s3)
    lui $v0, %hi(player_rate)
    lw $v0, %lo(player_rate)($v0)
    addiu $a0, $sp, 0x20
    sw $v0, 0x14($sp)
    sw $v1, 0x10($sp)
    lw $a1, 0x8($s3)
    lw $a3, 0x3C($s3)
    li $v0, 0x2
    lui $at, %hi(reverb_kind)
    sw $v0, %lo(reverb_kind)($at)
    jal SoundMakerStart
     addiu $a2, $sp, 0x48
    li $a0, 0x3
    jal PlayerVolumeSet
     li $a1, 0x7FFF
    lui $v1, 0x1234                      # 0x12345678
    ori $v1, $v1, 0x5678
    lui $a0, %hi(sound_synthesizer)
    addiu $a0, $a0, %lo(sound_synthesizer)
    lui $a1, %hi(player_client)
    addiu $a1, $a1, %lo(player_client)
    li $v0, 0x1
    lui $at, %hi(sound_next_handle)
    sw $v0, %lo(sound_next_handle)($at)
    lui $v0, %hi(PlayerUpdate)
    addiu $v0, $v0, %lo(PlayerUpdate)
    lui $at, %hi(player_random_state)
    sw $v1, %lo(player_random_state)($at)
    sw $zero, 0x0($a1)
    lui $at, %hi(player_client+0x8)
    sw $v0, %lo(player_client+0x8)($at)
    lui $at, %hi(player_client+0x4)
    sw $a1, %lo(player_client+0x4)($at)
    jal alSynAddPlayer
     addu $s1, $zero, $zero
    lui $v0, %hi(channel_count)
    lw $v0, %lo(channel_count)($v0)
    blez $v0, 7f
     nop
    addu $s2, $zero, $zero
    addu $s0, $zero, $zero
6:
    lui $v0, %hi(player_channels)
    lw $v0, %lo(player_channels)($v0)
    addu $v0, $s0, $v0
    sb $zero, 0xC5($v0)
    lui $a0, %hi(player_channels)
    lw $a0, %lo(player_channels)($a0)
    addiu $s1, $s1, 0x1
    jal ChannelReset
     addu $a0, $a0, $s0
    sb $zero, 0x1C($sp)
    lw $v0, 0x8($s3)
    lui $a1, %hi(channel_voices)
    lw $a1, %lo(channel_voices)($a1)
    lui $a0, %hi(sound_synthesizer)
    addiu $a0, $a0, %lo(sound_synthesizer)
    addiu $a2, $sp, 0x18
    sh $zero, 0x1A($sp)
    addu $a1, $a1, $s2
    jal alSynAllocVoice
     sh $v0, 0x18($sp)
    lui $v0, %hi(channel_count)
    lw $v0, %lo(channel_count)($v0)
    addiu $s0, $s0, 0x134
    slt $v0, $s1, $v0
    bne $v0, $zero, 6b
     addiu $s2, $s2, 0x1C
7:
    lui $v1, %hi(player_heap+0x4)
    lw $v1, %lo(player_heap+0x4)($v1)
    lui $v0, %hi(player_heap)
    lw $v0, %lo(player_heap)($v0)
    subu $v0, $v1, $v0
    lw $ra, 0x70($sp)
    lw $s3, 0x6C($sp)
    lw $s2, 0x68($sp)
    lw $s1, 0x64($sp)
    lw $s0, 0x60($sp)
    jr $ra
     addiu $sp, $sp, 0x78

# @routine 8007239C PlayerVolumeSet
# WHAT IT DOES: Sets the volume of all sound effects, of all songs, or both.
# HOW: The channels take it at their next update.
# Entry: kinds, 1 effects and 2 songs; the volume, up to 0x7FFF. Exit:
#   nothing.
.section .text.PlayerVolumeSet, "ax", @progbits
.globl PlayerVolumeSet
PlayerVolumeSet:
    andi $v0, $a0, 0x1
    beq $v0, $zero, 1f
     andi $v0, $a0, 0x2
    lui $at, %hi(effects_volume)
    sh $a1, %lo(effects_volume)($at)
1:
    beq $v0, $zero, 2f
     nop
    lui $at, %hi(songs_volume)
    sh $a1, %lo(songs_volume)($at)
2:
    jr $ra
     nop

# @routine 800723C8 PlayerSongStart
# WHAT IT DOES: Starts a song.
# HOW: The first time the offsets in it are made into addresses. Then each of
#   its tracks gets a channel, all under one handle and held, and a command
#   to the sound thread lets them go together. A channel can be taken from
#   another sound (ChannelFind), so this always starts.
# Entry: the song. Exit: its handle.
.section .text.PlayerSongStart, "ax", @progbits
.globl PlayerSongStart
PlayerSongStart:
    addiu $sp, $sp, -0x38
    sw $s1, 0x1C($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s0, 0x18($sp)
    lw $v0, 0x4($s1)
    lw $s5, 0x0($s1)
    sltiu $v0, $v0, 0x400
    beq $v0, $zero, 1f
     addiu $a0, $s1, 0x4
    addu $a1, $s1, $zero
    jal OffsetsPlace
     li $a2, 0x5
    lw $a0, 0x4($s1)
    addu $a1, $s1, $zero
    jal OffsetsPlace
     addu $a2, $s5, $zero
    lw $a0, 0x8($s1)
    addu $a1, $s1, $zero
    jal OffsetsPlace
     addu $a2, $s5, $zero
    lw $a0, 0xC($s1)
    addu $a1, $s1, $zero
    jal OffsetsPlace
     addu $a2, $s5, $zero
1:
    lui $v1, %hi(sound_next_handle)
    lw $v1, %lo(sound_next_handle)($v1)
    addu $s3, $zero, $zero
    addiu $v0, $v1, 0x1
    lui $at, %hi(sound_next_handle)
    sw $v0, %lo(sound_next_handle)($at)
    blez $s5, 4f
     addu $s4, $v1, $zero
2:
    lw $v0, 0x4($s1)
    sll $s2, $s3, 2
    addu $v0, $s2, $v0
    lw $v0, 0x0($v0)
    beql $v0, $zero, 3f
     addiu $s3, $s3, 0x1
    addu $a0, $s1, $zero
    jal ChannelFind
     addu $a1, $s3, $zero
    sll $v1, $v0, 2
    addu $v1, $v1, $v0
    sll $v1, $v1, 2
    subu $v1, $v1, $v0
    sll $v1, $v1, 2
    lui $s0, %hi(player_channels)
    lw $s0, %lo(player_channels)($s0)
    addu $v1, $v1, $v0
    sll $v1, $v1, 2
    addu $s0, $s0, $v1
    jal ChannelReset
     addu $a0, $s0, $zero
    lw $v0, 0x0($s0)
    sw $s1, 0x74($s0)
    ori $v0, $v0, 0x1
    sw $v0, 0x0($s0)
    lw $v0, 0x8($s1)
    addu $v0, $s2, $v0
    lw $v0, 0x0($v0)
    sw $v0, 0x88($s0)
    sw $v0, 0x38($s0)
    lw $v0, 0xC($s1)
    addu $v0, $s2, $v0
    lw $v0, 0x0($v0)
    sw $v0, 0x84($s0)
    sw $v0, 0x34($s0)
    lw $v0, 0x4($s1)
    addu $v0, $s2, $v0
    lw $v0, 0x0($v0)
    sw $s4, 0x44($s0)
    sw $v0, 0x7C($s0)
    sw $v0, 0x4($s0)
    addiu $s3, $s3, 0x1
3:
    slt $v0, $s3, $s5
    bne $v0, $zero, 2b
     nop
4:
    jal SoundRelease
     addu $a0, $s4, $zero
    addu $v0, $s4, $zero
    lw $ra, 0x30($sp)
    lw $s5, 0x2C($sp)
    lw $s4, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 80072540 EffectPlay
# WHAT IT DOES: Starts a sound effect as it was written.
# HOW: On the first free channel. When there is none, on the effect's channel
#   of the lowest priority, as long as that is lower than its own.
# Entry: its number. Exit: its handle, 0 when no channel was to be had.
.section .text.EffectPlay, "ax", @progbits
.globl EffectPlay
EffectPlay:
    addu $a1, $a0, $zero
    lui $v1, %hi(effect_priority_table)
    lw $v1, %lo(effect_priority_table)($v1)
    lui $a0, %hi(player_channels)
    lw $a0, %lo(player_channels)($a0)
    addiu $sp, $sp, -0x28
    sll $v0, $a1, 2
    sw $ra, 0x20($sp)
    addu $v0, $v0, $v1
    lw $t1, 0x0($v0)
    lui $v0, %hi(channel_count)
    lw $v0, %lo(channel_count)($v0)
    addu $a3, $zero, $zero
    blez $v0, 3f
     addiu $t0, $t1, 0x1
    addu $t2, $v0, $zero
    addu $a2, $a0, $zero
1:
    lw $v0, 0x4($a2)
    beql $v0, $zero, 5f
     sw $t1, 0x10($sp)
    lhu $v0, 0xA2($a2)
    beq $v0, $zero, 2f
     addiu $a3, $a3, 0x1
    lw $v1, 0x48($a2)
    slt $v0, $v1, $t0
    beq $v0, $zero, 2f
     nop
    addu $t0, $v1, $zero
    addu $t3, $a2, $zero
2:
    addiu $a2, $a2, 0x134
    slt $v0, $a3, $t2
    bne $v0, $zero, 1b
     addiu $a0, $a0, 0x134
3:
    slt $v0, $t0, $t1
    bnel $v0, $zero, 4f
     sw $t1, 0x10($sp)
    j 6f
     addu $v0, $zero, $zero
4:
    addu $a0, $t3, $zero
5:
    li $a2, 0x80
    jal ChannelStartEffect
     li $a3, 0x80
6:
    lw $ra, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 800725F4 EffectPlayWith
# WHAT IT DOES: Starts a sound effect.
# HOW: With restart set, first on a channel that already plays the same
#   effect. Then on the first free one, and when there is none on the
#   effect's channel of the lowest priority, as long as that is lower than
#   this one's.
# Entry: its number; volume and pan, 0x80 as written; restart; priority, -1
#   for its own. Exit: its handle, 0 when no channel was to be had.
.section .text.EffectPlayWith, "ax", @progbits
.globl EffectPlayWith
EffectPlayWith:
    addiu $sp, $sp, -0x30
    addu $t1, $a0, $zero
    addu $t3, $a1, $zero
    lw $t0, 0x40($sp)
    addu $t4, $a2, $zero
    li $v0, -0x1
    bne $t0, $v0, 1f
     sw $ra, 0x28($sp)
    lui $v1, %hi(effect_priority_table)
    lw $v1, %lo(effect_priority_table)($v1)
    sll $v0, $t1, 2
    addu $v0, $v0, $v1
    lw $t0, 0x0($v0)
1:
    beql $a3, $zero, 4f
     addiu $a3, $t0, 0x1
    lui $v0, %hi(channel_count)
    lw $v0, %lo(channel_count)($v0)
    lui $a0, %hi(player_channels)
    lw $a0, %lo(player_channels)($a0)
    blez $v0, 3f
     addu $a2, $zero, $zero
    addu $v1, $v0, $zero
2:
    lhu $v0, 0xA2($a0)
    beq $v0, $t1, 8f
     addiu $a2, $a2, 0x1
    slt $v0, $a2, $v1
    bne $v0, $zero, 2b
     addiu $a0, $a0, 0x134
3:
    addiu $a3, $t0, 0x1
4:
    lui $v0, %hi(channel_count)
    lw $v0, %lo(channel_count)($v0)
    lui $a0, %hi(player_channels)
    lw $a0, %lo(player_channels)($a0)
    blez $v0, 7f
     addu $a2, $zero, $zero
    addu $t2, $v0, $zero
    addu $a1, $a0, $zero
5:
    lw $v0, 0x4($a1)
    beql $v0, $zero, 10f
     sw $t0, 0x10($sp)
    lhu $v0, 0xA2($a1)
    beq $v0, $zero, 6f
     addiu $a2, $a2, 0x1
    lw $v1, 0x48($a1)
    slt $v0, $v1, $a3
    beq $v0, $zero, 6f
     nop
    addu $a3, $v1, $zero
    addu $t5, $a1, $zero
6:
    addiu $a1, $a1, 0x134
    slt $v0, $a2, $t2
    bne $v0, $zero, 5b
     addiu $a0, $a0, 0x134
7:
    slt $v0, $a3, $t0
    bnel $v0, $zero, 9f
     sw $t0, 0x10($sp)
    j 11f
     addu $v0, $zero, $zero
8:
    j 10f
     sw $t0, 0x10($sp)
9:
    addu $a0, $t5, $zero
10:
    addu $a1, $t1, $zero
    addu $a2, $t3, $zero
    jal ChannelStartEffect
     addu $a3, $t4, $zero
11:
    lw $ra, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80072704 EffectPlayInPlace
# WHAT IT DOES: Starts a sound effect in place of another. Nothing is known
#   to reach it.
# HOW: As EffectPlayWith, but the channel tried first is the one that plays
#   the given handle.
# Entry: its number; volume and pan, 0x80 as written; the handle to take
#   over, 0 for none; priority, -1 for its own. Exit: its handle, 0 when no
#   channel was to be had.
.section .text.EffectPlayInPlace, "ax", @progbits
.globl EffectPlayInPlace
EffectPlayInPlace:
    addiu $sp, $sp, -0x30
    addu $t1, $a0, $zero
    addu $t3, $a1, $zero
    lw $t0, 0x40($sp)
    addu $t4, $a2, $zero
    li $v0, -0x1
    bne $t0, $v0, 1f
     sw $ra, 0x28($sp)
    lui $v1, %hi(effect_priority_table)
    lw $v1, %lo(effect_priority_table)($v1)
    sll $v0, $t1, 2
    addu $v0, $v0, $v1
    lw $t0, 0x0($v0)
1:
    beql $a3, $zero, 4f
     addiu $a3, $t0, 0x1
    lui $v0, %hi(channel_count)
    lw $v0, %lo(channel_count)($v0)
    lui $a0, %hi(player_channels)
    lw $a0, %lo(player_channels)($a0)
    blez $v0, 3f
     addu $a2, $zero, $zero
    addu $v1, $v0, $zero
2:
    lw $v0, 0x44($a0)
    beq $v0, $a3, 8f
     addiu $a2, $a2, 0x1
    slt $v0, $a2, $v1
    bne $v0, $zero, 2b
     addiu $a0, $a0, 0x134
3:
    addiu $a3, $t0, 0x1
4:
    lui $v0, %hi(channel_count)
    lw $v0, %lo(channel_count)($v0)
    lui $a0, %hi(player_channels)
    lw $a0, %lo(player_channels)($a0)
    blez $v0, 7f
     addu $a2, $zero, $zero
    addu $t2, $v0, $zero
    addu $a1, $a0, $zero
5:
    lw $v0, 0x4($a1)
    beql $v0, $zero, 10f
     sw $t0, 0x10($sp)
    lhu $v0, 0xA2($a1)
    beq $v0, $zero, 6f
     addiu $a2, $a2, 0x1
    lw $v1, 0x48($a1)
    slt $v0, $v1, $a3
    beq $v0, $zero, 6f
     nop
    addu $a3, $v1, $zero
    addu $t5, $a1, $zero
6:
    addiu $a1, $a1, 0x134
    slt $v0, $a2, $t2
    bne $v0, $zero, 5b
     addiu $a0, $a0, 0x134
7:
    slt $v0, $a3, $t0
    bnel $v0, $zero, 9f
     sw $t0, 0x10($sp)
    j 11f
     addu $v0, $zero, $zero
8:
    j 10f
     sw $t0, 0x10($sp)
9:
    addu $a0, $t5, $zero
10:
    addu $a1, $t1, $zero
    addu $a2, $t3, $zero
    jal ChannelStartEffect
     addu $a3, $t4, $zero
11:
    lw $ra, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80072814 PlayerStop
# WHAT IT DOES: Stops all sound effects, all songs, or both, fading them out.
# HOW: Each channel counts down and frees itself. One that is still held goes
#   at once. A channel that is being stopped already is left alone.
# Entry: kinds, 1 effects and 2 songs; time, the updates the fade takes.
#   Exit: nothing.
.section .text.PlayerStop, "ax", @progbits
.globl PlayerStop
PlayerStop:
    addiu $sp, $sp, -0x8
    bne $a1, $zero, 1f
     addu $t0, $a1, $zero
    li $t0, 0x1
1:
    lui $v0, %hi(channel_count)
    lw $v0, %lo(channel_count)($v0)
    lui $a2, %hi(player_channels)
    lw $a2, %lo(player_channels)($a2)
    blez $v0, 8f
     addu $a3, $zero, $zero
    andi $t2, $a0, 0x1
    andi $a0, $a0, 0x2
    li $t5, -0x1
    li $t4, 0x1
    li $t3, -0x2
    addu $t1, $v0, $zero
    addiu $v1, $a2, 0x10
2:
    lhu $v0, 0x92($v1)
    beq $v0, $zero, 3f
     nop
    bne $t2, $zero, 4f
     nop
    j 7f
     addiu $a3, $a3, 0x1
3:
    beql $a0, $zero, 7f
     addiu $a3, $a3, 0x1
4:
    lw $v0, -0xC($v1)
    beql $v0, $zero, 7f
     addiu $a3, $a3, 0x1
    lw $v0, 0x0($v1)
    bnel $v0, $t5, 7f
     addiu $a3, $a3, 0x1
    lw $v0, 0x0($a2)
    andi $v0, $v0, 0x1
    beql $v0, $zero, 5f
     sw $t0, 0xC($v1)
    sw $t4, 0xC($v1)
    sw $zero, 0x0($v1)
    lw $v0, 0x0($a2)
    and $v0, $v0, $t3
    j 6f
     sw $v0, 0x0($a2)
5:
    sw $a1, 0x0($v1)
6:
    addiu $a3, $a3, 0x1
7:
    addiu $v1, $v1, 0x134
    slt $v0, $a3, $t1
    bne $v0, $zero, 2b
     addiu $a2, $a2, 0x134
8:
    addiu $sp, $sp, 0x8
    jr $ra
     nop

# @routine 800728E0 PlayerCount
# WHAT IT DOES: Counts the channels that play sound effects, songs, or both.
# HOW: A channel plays while it has something to read.
# Entry: kinds, 1 effects and 2 songs. Exit: how many.
.section .text.PlayerCount, "ax", @progbits
.globl PlayerCount
PlayerCount:
    addiu $sp, $sp, -0x8
    addu $a2, $zero, $zero
    lui $v0, %hi(channel_count)
    lw $v0, %lo(channel_count)($v0)
    lui $v1, %hi(player_channels)
    lw $v1, %lo(player_channels)($v1)
    blez $v0, 5f
     addu $a1, $zero, $zero
    andi $t0, $a0, 0x1
    andi $a0, $a0, 0x2
    addu $a3, $v0, $zero
    addiu $v1, $v1, 0xA2
1:
    lw $v0, -0x9E($v1)
    beql $v0, $zero, 4f
     addiu $a2, $a2, 0x1
    lhu $v0, 0x0($v1)
    beq $v0, $zero, 2f
     nop
    bnel $t0, $zero, 3f
     addiu $a1, $a1, 0x1
    j 4f
     addiu $a2, $a2, 0x1
2:
    beql $a0, $zero, 4f
     addiu $a2, $a2, 0x1
    addiu $a1, $a1, 0x1
3:
    addiu $a2, $a2, 0x1
4:
    slt $v0, $a2, $a3
    bne $v0, $zero, 1b
     addiu $v1, $v1, 0x134
5:
    addu $v0, $a1, $zero
    jr $ra
     addiu $sp, $sp, 0x8

# @routine 80072960 SoundFadeOut
# WHAT IT DOES: Stops one sound or song, fading it out.
# HOW: All channels under the handle count down and free themselves; held
#   ones go at once.
# Entry: its handle; time, the updates the fade takes. Exit: how many
#   channels it has that were not being stopped already, 0 for handle 0.
.section .text.SoundFadeOut, "ax", @progbits
.globl SoundFadeOut
SoundFadeOut:
    bne $a0, $zero, 1f
     addiu $sp, $sp, -0x8
    j 8f
     addu $v0, $zero, $zero
1:
    bne $a1, $zero, 2f
     addu $t1, $a1, $zero
    li $t1, 0x1
2:
    addu $t0, $zero, $zero
    lui $v0, %hi(channel_count)
    lw $v0, %lo(channel_count)($v0)
    lui $a2, %hi(player_channels)
    lw $a2, %lo(player_channels)($a2)
    blez $v0, 7f
     addu $a3, $zero, $zero
    li $t5, -0x1
    li $t4, 0x1
    li $t3, -0x2
    addu $t2, $v0, $zero
    addiu $v1, $a2, 0x10
3:
    lw $v0, 0x34($v1)
    bnel $v0, $a0, 6f
     addiu $t0, $t0, 0x1
    lw $v0, 0x0($v1)
    bnel $v0, $t5, 6f
     addiu $t0, $t0, 0x1
    lw $v0, 0x0($a2)
    andi $v0, $v0, 0x1
    beql $v0, $zero, 4f
     sw $t1, 0xC($v1)
    sw $t4, 0xC($v1)
    sw $zero, 0x0($v1)
    lw $v0, 0x0($a2)
    and $v0, $v0, $t3
    j 5f
     sw $v0, 0x0($a2)
4:
    sw $a1, 0x0($v1)
5:
    addiu $a3, $a3, 0x1
    addiu $t0, $t0, 0x1
6:
    addiu $v1, $v1, 0x134
    slt $v0, $t0, $t2
    bne $v0, $zero, 3b
     addiu $a2, $a2, 0x134
7:
    addu $v0, $a3, $zero
8:
    jr $ra
     addiu $sp, $sp, 0x8

# @routine 80072A14 SoundCount
# WHAT IT DOES: Counts the channels that still play a sound or song.
# HOW: A channel gives up its handle when it ends.
# Entry: the handle. Exit: how many, 0 for handle 0.
.section .text.SoundCount, "ax", @progbits
.globl SoundCount
SoundCount:
    bne $a0, $zero, 1f
     addiu $sp, $sp, -0x8
    j 4f
     addu $v0, $zero, $zero
1:
    addu $a2, $zero, $zero
    lui $a3, %hi(channel_count)
    lw $a3, %lo(channel_count)($a3)
    lui $v1, %hi(player_channels)
    lw $v1, %lo(player_channels)($v1)
    blez $a3, 3f
     addu $a1, $zero, $zero
2:
    lw $v0, 0x44($v1)
    addiu $a2, $a2, 0x1
    xor $v0, $v0, $a0
    sltiu $v0, $v0, 0x1
    addu $a1, $a1, $v0
    slt $v0, $a2, $a3
    bne $v0, $zero, 2b
     addiu $v1, $v1, 0x134
3:
    addu $v0, $a1, $zero
4:
    jr $ra
     addiu $sp, $sp, 0x8

# @routine 80072A6C SoundVolumeSet
# WHAT IT DOES: Sets the volume of one sound or song.
# HOW: On top of what it sets for itself.
# Entry: the handle; the volume, 0x80 as written. Exit: how many channels it
#   has, 0 for handle 0.
.section .text.SoundVolumeSet, "ax", @progbits
.globl SoundVolumeSet
SoundVolumeSet:
    bne $a0, $zero, 1f
     addiu $sp, $sp, -0x8
    j 5f
     addu $v0, $zero, $zero
1:
    addu $a3, $zero, $zero
    lui $v0, %hi(channel_count)
    lw $v0, %lo(channel_count)($v0)
    lui $v1, %hi(player_channels)
    lw $v1, %lo(player_channels)($v1)
    blez $v0, 4f
     addu $a2, $zero, $zero
    addu $t0, $v0, $zero
    addiu $v1, $v1, 0x9A
2:
    lw $v0, -0x56($v1)
    bne $v0, $a0, 3f
     addiu $a3, $a3, 0x1
    sh $a1, 0x0($v1)
    addiu $a2, $a2, 0x1
3:
    slt $v0, $a3, $t0
    bne $v0, $zero, 2b
     addiu $v1, $v1, 0x134
4:
    addu $v0, $a2, $zero
5:
    jr $ra
     addiu $sp, $sp, 0x8

# @routine 80072ACC SoundPanSet
# WHAT IT DOES: Sets where one sound or song is heard, left to right.
# HOW: Its own pan is multiplied by it; the voice is told at the next update.
# Entry: the handle; the pan, 0x80 as written. Exit: how many channels it
#   has, 0 for handle 0.
.section .text.SoundPanSet, "ax", @progbits
.globl SoundPanSet
SoundPanSet:
    bne $a0, $zero, 1f
     addiu $sp, $sp, -0x8
    j 5f
     addu $v0, $zero, $zero
1:
    addu $a3, $zero, $zero
    lui $v0, %hi(channel_count)
    lw $v0, %lo(channel_count)($v0)
    lui $v1, %hi(player_channels)
    lw $v1, %lo(player_channels)($v1)
    blez $v0, 4f
     addu $a2, $zero, $zero
    li $t0, 0xFF
    addiu $v1, $v1, 0xBA
2:
    lw $v0, -0x76($v1)
    bne $v0, $a0, 3f
     nop
    addiu $a2, $a2, 0x1
    sh $a1, -0xE($v1)
    sb $t0, 0x0($v1)
3:
    lui $v0, %hi(channel_count)
    lw $v0, %lo(channel_count)($v0)
    addiu $a3, $a3, 0x1
    slt $v0, $a3, $v0
    bne $v0, $zero, 2b
     addiu $v1, $v1, 0x134
4:
    addu $v0, $a2, $zero
5:
    jr $ra
     addiu $sp, $sp, 0x8

# @routine 80072B3C SoundPitchSet
# WHAT IT DOES: Moves the pitch of one sound or song.
# HOW: Added to every note, next to the channel's own detuning.
# Entry: the handle; the pitch in semitones, 0 as written. Exit: how many
#   channels it has, 0 for handle 0.
.section .text.SoundPitchSet, "ax", @progbits
.globl SoundPitchSet
SoundPitchSet:
    mtc1 $a1, $f2
    nop
    bne $a0, $zero, 1f
     addiu $sp, $sp, -0x8
    j 5f
     addu $v0, $zero, $zero
1:
    addu $a2, $zero, $zero
    lui $v0, %hi(channel_count)
    lw $v0, %lo(channel_count)($v0)
    lui $v1, %hi(player_channels)
    lw $v1, %lo(player_channels)($v1)
    blez $v0, 4f
     addu $a1, $zero, $zero
    addu $a3, $v0, $zero
    addiu $v1, $v1, 0x30
2:
    lw $v0, 0x14($v1)
    bne $v0, $a0, 3f
     addiu $a2, $a2, 0x1
    lwc1 $f0, 0x5C($v1)
    add.s $f0, $f2, $f0
    addiu $a1, $a1, 0x1
    swc1 $f0, 0x0($v1)
3:
    slt $v0, $a2, $a3
    bne $v0, $zero, 2b
     addiu $v1, $v1, 0x134
4:
    addu $v0, $a1, $zero
5:
    jr $ra
     addiu $sp, $sp, 0x8

# @routine 80072BAC SoundTempoSet
# WHAT IT DOES: Sets the tempo of one sound or song. Nothing is known to
#   reach it.
# HOW: Kept between 1 and 0x100, and used on the tempo it has set for itself.
# Entry: the handle; the tempo, 0x80 as written. Exit: how many channels it
#   has, 0 for handle 0.
.section .text.SoundTempoSet, "ax", @progbits
.globl SoundTempoSet
SoundTempoSet:
    bne $a0, $zero, 1f
     addiu $sp, $sp, -0x8
    j 7f
     addu $v0, $zero, $zero
1:
    bgtz $a1, 2f
     slti $v0, $a1, 0x101
    j 3f
     li $a1, 0x1
2:
    beql $v0, $zero, 3f
     li $a1, 0x100
3:
    addu $a3, $zero, $zero
    lui $v0, %hi(channel_count)
    lw $v0, %lo(channel_count)($v0)
    lui $v1, %hi(player_channels)
    lw $v1, %lo(player_channels)($v1)
    blez $v0, 6f
     addu $a2, $zero, $zero
    addu $t0, $v0, $zero
    addiu $v1, $v1, 0x98
4:
    lw $v0, -0x54($v1)
    bne $v0, $a0, 5f
     addiu $a3, $a3, 0x1
    lhu $v0, 0xC($v1)
    mult $v0, $a1
    mflo $v0
    addiu $a2, $a2, 0x1
    sh $a1, -0x4($v1)
    sra $v0, $v0, 7
    sh $v0, 0x0($v1)
5:
    slt $v0, $a3, $t0
    bne $v0, $zero, 4b
     addiu $v1, $v1, 0x134
6:
    addu $v0, $a2, $zero
7:
    jr $ra
     addiu $sp, $sp, 0x8

# @routine 80072C38 SoundReverbSet
# WHAT IT DOES: Sets the reverb one sound or song has at least.
# HOW: Kept between 0 and 0x7F. Its own reverb fills what is left above it;
#   the voice is told at the next note.
# Entry: the handle; the reverb. Exit: how many channels it has, 0 for handle
#   0.
.section .text.SoundReverbSet, "ax", @progbits
.globl SoundReverbSet
SoundReverbSet:
    bne $a0, $zero, 1f
     addiu $sp, $sp, -0x8
    j 7f
     addu $v0, $zero, $zero
1:
    bgez $a1, 2f
     slti $v0, $a1, 0x80
    j 3f
     addu $a1, $zero, $zero
2:
    beql $v0, $zero, 3f
     li $a1, 0x7F
3:
    addu $a3, $zero, $zero
    lui $v0, %hi(channel_count)
    lw $v0, %lo(channel_count)($v0)
    lui $v1, %hi(player_channels)
    lw $v1, %lo(player_channels)($v1)
    blez $v0, 6f
     addu $a2, $zero, $zero
    li $t0, 0xFF
    addiu $v1, $v1, 0xC8
4:
    lw $v0, -0x84($v1)
    bne $v0, $a0, 5f
     nop
    addiu $a2, $a2, 0x1
    sb $a1, -0x1($v1)
    sb $t0, 0x0($v1)
5:
    lui $v0, %hi(channel_count)
    lw $v0, %lo(channel_count)($v0)
    addiu $a3, $a3, 0x1
    slt $v0, $a3, $v0
    bne $v0, $zero, 4b
     addiu $v1, $v1, 0x134
6:
    addu $v0, $a2, $zero
7:
    jr $ra
     addiu $sp, $sp, 0x8

# @routine 80072CC0 BankLoad
# WHAT IT DOES: Makes a newly loaded bank of waves ready.
# HOW: What the player's start does with its own bank.
# Entry: the bank; where in the cartridge the waves' data begins. Exit:
#   nothing.
.section .text.BankLoad, "ax", @progbits
.globl BankLoad
BankLoad:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal BankPlace
     nop
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80072CDC SongPlayFromBank
# WHAT IT DOES: Starts a song with the waves of a given bank.
# HOW: The bank is the current one for the length of the call, if it has been
#   made ready.
# Entry: the bank, NULL for the usual one; the song. Exit: the song's handle.
.section .text.SongPlayFromBank, "ax", @progbits
.globl SongPlayFromBank
SongPlayFromBank:
    addiu $sp, $sp, -0x18
    beq $a0, $zero, 1f
     sw $ra, 0x10($sp)
    lw $v0, 0x10($a0)
    bgez $v0, 1f
     nop
    lui $at, %hi(bank_now)
    sw $a0, %lo(bank_now)($at)
1:
    jal PlayerSongStart
     addu $a0, $a1, $zero
    lui $v1, %hi(bank_usual)
    lw $v1, %lo(bank_usual)($v1)
    lui $at, %hi(bank_now)
    sw $v1, %lo(bank_now)($at)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80072D20 EffectPlayFromBank
# WHAT IT DOES: Starts a sound effect as it was written with the waves of a
#   given bank. Nothing is known to reach it.
# HOW: As SongPlayFromBank does for a song.
# Entry: the bank, NULL for the usual one; the effect's number. Exit: its
#   handle, 0 when it was not started.
.section .text.EffectPlayFromBank, "ax", @progbits
.globl EffectPlayFromBank
EffectPlayFromBank:
    addiu $sp, $sp, -0x18
    beq $a0, $zero, 1f
     sw $ra, 0x10($sp)
    lw $v0, 0x10($a0)
    bgez $v0, 1f
     nop
    lui $at, %hi(bank_now)
    sw $a0, %lo(bank_now)($at)
1:
    jal EffectPlay
     addu $a0, $a1, $zero
    lui $v1, %hi(bank_usual)
    lw $v1, %lo(bank_usual)($v1)
    lui $at, %hi(bank_now)
    sw $v1, %lo(bank_now)($at)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80072D64 EffectPlayFromBankWith
# WHAT IT DOES: Starts a sound effect with the waves of a given bank. Nothing
#   is known to reach it.
# HOW: As SongPlayFromBank does for a song.
# Entry: the bank, NULL for the usual one; then as EffectPlayWith. Exit: the
#   effect's handle, 0 when it was not started.
.section .text.EffectPlayFromBankWith, "ax", @progbits
.globl EffectPlayFromBankWith
EffectPlayFromBankWith:
    addiu $sp, $sp, -0x20
    lw $v1, 0x34($sp)
    beq $a0, $zero, 1f
     sw $ra, 0x18($sp)
    lw $v0, 0x10($a0)
    bgezl $v0, 2f
     addu $a0, $a1, $zero
    lui $at, %hi(bank_now)
    sw $a0, %lo(bank_now)($at)
1:
    addu $a0, $a1, $zero
2:
    addu $a1, $a2, $zero
    addu $a2, $a3, $zero
    lw $a3, 0x30($sp)
    jal EffectPlayWith
     sw $v1, 0x10($sp)
    lui $v1, %hi(bank_usual)
    lw $v1, %lo(bank_usual)($v1)
    lui $at, %hi(bank_now)
    sw $v1, %lo(bank_now)($at)
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80072DBC SoundBank
# WHAT IT DOES: Tells which bank a sound or song plays from. Nothing is known
#   to reach it.
# HOW: The bank of the first channel under the handle.
# Entry: the handle. Exit: the bank, NULL for handle 0 or when nothing plays
#   under it.
.section .text.SoundBank, "ax", @progbits
.globl SoundBank
SoundBank:
    bne $a0, $zero, 2f
     addiu $sp, $sp, -0x8
    j 5f
     addu $v0, $zero, $zero
1:
    lw $v0, 0x78($a1)
    j 5f
     nop
2:
    lui $v0, %hi(channel_count)
    lw $v0, %lo(channel_count)($v0)
    lui $a1, %hi(player_channels)
    lw $a1, %lo(player_channels)($a1)
    blez $v0, 4f
     addu $v1, $zero, $zero
    addu $a2, $v0, $zero
3:
    lw $v0, 0x44($a1)
    beq $v0, $a0, 1b
     addiu $v1, $v1, 0x1
    slt $v0, $v1, $a2
    bne $v0, $zero, 3b
     addiu $a1, $a1, 0x134
4:
    addu $v0, $zero, $zero
5:
    jr $ra
     addiu $sp, $sp, 0x8

# @routine 80072E18 SoundHold
# WHAT IT DOES: Holds a sound or song where it is. Nothing is known to reach
#   it.
# HOW: A command for the sound thread.
# Entry: the handle. Exit: 1, or 0 when the queue is full.
.section .text.SoundHold, "ax", @progbits
.globl SoundHold
SoundHold:
    addiu $sp, $sp, -0x20
    sw $a0, 0x14($sp)
    addiu $a0, $sp, 0x10
    sw $ra, 0x18($sp)
    jal PlayerCommandPut
     sb $zero, 0x10($sp)
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80072E3C SoundRelease
# WHAT IT DOES: Lets a held sound or song go.
# HOW: A command for the sound thread, so that all its channels start in the
#   same update.
# Entry: the handle. Exit: 1, or 0 when the queue is full.
.section .text.SoundRelease, "ax", @progbits
.globl SoundRelease
SoundRelease:
    addiu $sp, $sp, -0x20
    li $v0, 0x1
    sw $a0, 0x14($sp)
    addiu $a0, $sp, 0x10
    sw $ra, 0x18($sp)
    jal PlayerCommandPut
     sb $v0, 0x10($sp)
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80072E64 ReverbKindSet
# WHAT IT DOES: Chooses the kind of reverb.
# HOW: Remembered, and a command for the sound thread.
# Entry: the kind. Exit: 1, or 0 when the queue is full.
.section .text.ReverbKindSet, "ax", @progbits
.globl ReverbKindSet
ReverbKindSet:
    addiu $sp, $sp, -0x20
    li $v0, 0x2
    sw $a0, 0x14($sp)
    lui $at, %hi(reverb_kind)
    sw $a0, %lo(reverb_kind)($at)
    addiu $a0, $sp, 0x10
    sw $ra, 0x18($sp)
    jal PlayerCommandPut
     sb $v0, 0x10($sp)
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80072E94 ReverbAllowSongs
# WHAT IT DOES: Lets songs change the reverb, or not. Nothing is known to
#   reach it.
# HOW: When they no longer may, the kind the game asked for last is set
#   first.
# Entry: 1: they may, 0: they may not. Exit: 1, or 0 when the queue is full;
#   then nothing changes.
.section .text.ReverbAllowSongs, "ax", @progbits
.globl ReverbAllowSongs
ReverbAllowSongs:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    li $v0, 0x1
    bne $s0, $zero, 1f
     sw $ra, 0x14($sp)
    lui $a0, %hi(reverb_kind)
    jal ReverbKindSet
     lw $a0, %lo(reverb_kind)($a0)
1:
    beq $v0, $zero, 2f
     nop
    lui $at, %hi(reverb_songs_allowed)
    sw $s0, %lo(reverb_songs_allowed)($at)
2:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80072ED8 PlayerQueueMake
# WHAT IT DOES: Makes the queue of commands for the sound thread.
# HOW: Between 0x40 and 0x400 places, from the player's memory.
# Entry: how many places are asked for. Exit: nothing.
.section .text.PlayerQueueMake, "ax", @progbits
.globl PlayerQueueMake
PlayerQueueMake:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    slti $v0, $s0, 0x40
    beq $v0, $zero, 1f
     sw $ra, 0x1C($sp)
    j 2f
     li $s0, 0x40
1:
    slti $v0, $s0, 0x401
    beql $v0, $zero, 2f
     li $s0, 0x400
2:
    sll $v0, $s0, 3
    addu $a0, $zero, $zero
    addu $a1, $zero, $zero
    lui $a2, %hi(player_heap)
    addiu $a2, $a2, %lo(player_heap)
    li $a3, 0x1
    jal alHeapDBAlloc
     sw $v0, 0x10($sp)
    lui $at, %hi(player_queue)
    sw $v0, %lo(player_queue)($at)
    lui $at, %hi(player_queue_size)
    sw $s0, %lo(player_queue_size)($at)
    lui $at, %hi(player_queue_write)
    sw $zero, %lo(player_queue_write)($at)
    lui $at, %hi(player_queue_read)
    sw $zero, %lo(player_queue_read)($at)
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80072F54 PlayerQueueRun
# WHAT IT DOES: Carries out the commands that wait.
# HOW: Reads on until it has caught up with the writer; the queue goes round.
# Entry: nothing. Exit: nothing.
.section .text.PlayerQueueRun, "ax", @progbits
.globl PlayerQueueRun
PlayerQueueRun:
    lui $v1, %hi(player_queue_read)
    lw $v1, %lo(player_queue_read)($v1)
    lui $v0, %hi(player_queue_write)
    lw $v0, %lo(player_queue_write)($v0)
    addiu $sp, $sp, -0x18
    beq $v1, $v0, 3f
     sw $ra, 0x10($sp)
1:
    lui $a0, %hi(player_queue_read)
    lw $a0, %lo(player_queue_read)($a0)
    lui $v0, %hi(player_queue)
    lw $v0, %lo(player_queue)($v0)
    sll $a0, $a0, 3
    jal PlayerCommandRun
     addu $a0, $v0, $a0
    lui $v0, %hi(player_queue_read)
    lw $v0, %lo(player_queue_read)($v0)
    lui $v1, %hi(player_queue_size)
    lw $v1, %lo(player_queue_size)($v1)
    addiu $v0, $v0, 0x1
    lui $at, %hi(player_queue_read)
    bne $v0, $v1, 2f
     sw $v0, %lo(player_queue_read)($at)
    lui $at, %hi(player_queue_read)
    sw $zero, %lo(player_queue_read)($at)
2:
    lui $v1, %hi(player_queue_read)
    lw $v1, %lo(player_queue_read)($v1)
    lui $v0, %hi(player_queue_write)
    lw $v0, %lo(player_queue_write)($v0)
    bne $v1, $v0, 1b
     nop
3:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80072FD8 PlayerCommandRun
# WHAT IT DOES: Carries out one command: hold, let go, or change the reverb.
# HOW: The first two set and clear the mark in every channel of the handle.
# Entry: the command. Exit: nothing.
.section .text.PlayerCommandRun, "ax", @progbits
.globl PlayerCommandRun
PlayerCommandRun:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lbu $v1, 0x0($a0)
    li $v0, 0x1
    beq $v1, $v0, 3f
     slti $v0, $v1, 0x2
    beql $v0, $zero, 1f
     li $v0, 0x2
    beq $v1, $zero, 2f
     li $a1, -0x2
    j 5f
     nop
1:
    beq $v1, $v0, 4f
     nop
    j 5f
     nop
2:
    lw $a0, 0x4($a0)
    jal SoundFlagsSet
     li $a2, 0x1
    j 5f
     nop
3:
    lw $a0, 0x4($a0)
    li $a1, -0x2
    jal SoundFlagsSet
     addu $a2, $zero, $zero
    j 5f
     nop
4:
    jal EchoChange
     lw $a0, 0x4($a0)
5:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80073058 PlayerCommandPut
# WHAT IT DOES: Puts a command in the queue.
# HOW: One place always stays empty, so that a full queue does not look like
#   an empty one. The place counts only once the command is in it.
# Entry: the command. Exit: 1, or 0 when the queue is full.
.section .text.PlayerCommandPut, "ax", @progbits
.globl PlayerCommandPut
PlayerCommandPut:
    lui $a1, %hi(player_queue_write)
    lw $a1, %lo(player_queue_write)($a1)
    lui $v1, %hi(player_queue_size)
    lw $v1, %lo(player_queue_size)($v1)
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addiu $v0, $a1, 0x1
    div $zero, $v0, $v1
    bne $v1, $zero, 1f
     nop
    break 7
1:
    li $at, -0x1
    bne $v1, $at, 2f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 2f
     nop
    break 6
2:
    mfhi $s0
    lui $v0, %hi(player_queue_read)
    lw $v0, %lo(player_queue_read)($v0)
    beq $s0, $v0, 3f
     sw $ra, 0x14($sp)
    lui $v0, %hi(player_queue)
    lw $v0, %lo(player_queue)($v0)
    sll $a1, $a1, 3
    li $a2, 0x8
    jal PlayerCopy
     addu $a1, $v0, $a1
    lui $at, %hi(player_queue_write)
    sw $s0, %lo(player_queue_write)($at)
    j 4f
     li $v0, 0x1
3:
    addu $v0, $zero, $zero
4:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800730EC PlayerUpdate
# WHAT IT DOES: One update of the player: moves every channel on.
# HOW: Carries out the waiting commands. Then, for each channel that is not
#   held: starts the wave the last update left to be started, reads the notes
#   that have come due, then the volume and bend streams. A channel that is
#   being stopped counts down, and at the end is freed and its voice
#   silenced. While a voice sounds, its envelope, sweep, vibrato, wobble,
#   pitch and volume are worked out.
# Entry: argument, not used. Exit: the microseconds until the next update.
.section .text.PlayerUpdate, "ax", @progbits
.globl PlayerUpdate
PlayerUpdate:
    addiu $sp, $sp, -0x38
    sw $ra, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    sdc1 $f20, 0x30($sp)
    jal PlayerQueueRun
     addu $s2, $zero, $zero
    lui $v0, %hi(channel_count)
    lw $v0, %lo(channel_count)($v0)
    lui $s1, %hi(player_channels)
    blez $v0, 16f
     lw $s1, %lo(player_channels)($s1)
    li $s4, -0x1
    addiu $s0, $s1, 0xA6
    addu $s3, $zero, $zero
1:
    lw $v0, -0xA2($s0)
    beql $v0, $zero, 15f
     addiu $s3, $s3, 0x1C
    lw $v0, 0x0($s1)
    andi $v0, $v0, 0x1
    bnel $v0, $zero, 15f
     addiu $s3, $s3, 0x1C
    lw $v0, -0x9E($s0)
    beq $v0, $zero, 2f
     addu $a0, $s1, $zero
    jal ChannelStartWave
     addu $a1, $s2, $zero
2:
    lhu $v1, -0xE($s0)
    lw $v0, -0x9A($s0)
    lhu $a0, -0x10($s0)
    addu $v1, $v0, $v1
    li $v0, 0x7FFF
    beq $a0, $v0, 5f
     sw $v1, -0x9A($s0)
    lw $v0, -0x6A($s0)
    sltu $v0, $v0, $v1
    beq $v0, $zero, 4f
     nop
3:
    lw $v0, -0xA2($s0)
    beq $v0, $zero, 14f
     addu $a0, $s1, $zero
    jal ChannelReadNote
     addu $a1, $s2, $zero
    lw $v0, -0x6A($s0)
    lw $v1, -0x9A($s0)
    sltu $v0, $v0, $v1
    bne $v0, $zero, 3b
     nop
4:
    lw $v0, -0xA2($s0)
    beql $v0, $zero, 15f
     addiu $s3, $s3, 0x1C
5:
    lw $v0, -0x6E($s0)
    beq $v0, $zero, 6f
     nop
    lw $v0, -0x92($s0)
    lw $v1, -0x9A($s0)
    sltu $v0, $v0, $v1
    beq $v0, $zero, 6f
     nop
    jal ChannelReadVolume
     addu $a0, $s1, $zero
6:
    lw $v0, -0x72($s0)
    beq $v0, $zero, 7f
     nop
    lw $v0, -0x8E($s0)
    lw $v1, -0x9A($s0)
    sltu $v0, $v0, $v1
    beq $v0, $zero, 7f
     nop
    jal ChannelReadBend
     addu $a0, $s1, $zero
7:
    lw $v0, -0x96($s0)
    beq $v0, $s4, 8f
     addiu $v0, $v0, -0x1
    bne $v0, $s4, 8f
     sw $v0, -0x96($s0)
    addu $a0, $s1, $zero
    jal MusicTrackEnd
     addu $a1, $zero, $zero
    lbu $v1, 0x1F($s0)
    beq $v1, $zero, 13f
     sw $v0, -0xA2($s0)
    sb $zero, 0x1F($s0)
    lui $a1, %hi(channel_voices)
    lw $a1, %lo(channel_voices)($a1)
    lui $a0, %hi(sound_synthesizer)
    addiu $a0, $a0, %lo(sound_synthesizer)
    jal alSynStopVoice
     addu $a1, $a1, $s3
8:
    lbu $v0, 0x1F($s0)
    beq $v0, $zero, 13f
     nop
    lbu $v0, 0x19($s0)
    beq $v0, $zero, 9f
     nop
    jal ChannelMoveEnvelope
     addu $a0, $s1, $zero
9:
    lbu $v0, 0x2A($s0)
    beq $v0, $zero, 10f
     nop
    lw $v0, -0x16($s0)
    lw $v1, -0x9A($s0)
    sltu $v0, $v0, $v1
    beq $v0, $zero, 10f
     nop
    jal ChannelMoveSweep
     addu $a0, $s1, $zero
10:
    lbu $v0, 0x2B($s0)
    beq $v0, $zero, 11f
     lwc1 $f20, -0x76($s0)
    jal ChannelMoveVibrato
     addu $a0, $s1, $zero
    add.s $f20, $f20, $f0
11:
    lbu $v0, 0x24($s0)
    beq $v0, $zero, 12f
     nop
    jal ChannelMoveWobble
     addu $a0, $s1, $zero
    add.s $f20, $f20, $f0
12:
    lw $v0, -0x9E($s0)
    bne $v0, $zero, 13f
     addu $a0, $s1, $zero
    mfc1 $a2, $f20
    nop
    jal ChannelTellPitch
     addu $a1, $s2, $zero
    addu $a0, $s1, $zero
    jal ChannelTellVolume
     addu $a1, $s2, $zero
13:
    lw $v0, -0x9A($s0)
    lw $v1, -0x66($s0)
    subu $v0, $v0, $v1
    srl $v0, $v0, 8
    sh $v0, 0x0($s0)
14:
    addiu $s3, $s3, 0x1C
15:
    addiu $s2, $s2, 0x1
    lui $v0, %hi(channel_count)
    lw $v0, %lo(channel_count)($v0)
    addiu $s0, $s0, 0x134
    slt $v0, $s2, $v0
    bne $v0, $zero, 1b
     addiu $s1, $s1, 0x134
16:
    lui $v0, %hi(player_period)
    lw $v0, %lo(player_period)($v0)
    lw $ra, 0x2C($sp)
    lw $s4, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    ldc1 $f20, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 8007335C ChannelReadNote
# WHAT IT DOES: Reads a channel's next note, with the commands before it, and
#   starts it.
# HOW: Commands are carried out until a byte below 0x80 comes, which is the
#   note. After it its velocity and its length, where they are not set for
#   all notes. Note 0x60 is a pause: the note before is let go. With a drum
#   set the note stands for an entry of it, which brings wave, pan, envelope
#   and the real note. A voice that still sounds is first told to be silent
#   and gets its new wave in the next update, so that it does not click. When
#   the track has ended the voice is silenced.
# Entry: the channel, its number. Exit: nothing.
.section .text.ChannelReadNote, "ax", @progbits
.globl ChannelReadNote
ChannelReadNote:
    addiu $sp, $sp, -0x28
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sw $s3, 0x1C($sp)
    addu $s3, $a1, $zero
    sw $ra, 0x24($sp)
    sw $s4, 0x20($sp)
    sw $s1, 0x14($sp)
    sw $s0, 0x10($sp)
    lw $a1, 0x4($s2)
    beql $a1, $zero, 16f
     sw $a1, 0x4($s2)
1:
    lbu $a0, 0x0($a1)
    andi $v0, $a0, 0xFF
    sltiu $v0, $v0, 0x80
    bne $v0, $zero, 2f
     andi $v0, $a0, 0x7F
    sll $v0, $v0, 2
    lui $at, %hi(track_commands)
    addu $at, $at, $v0
    lw $v0, %lo(track_commands)($at)
    addu $a0, $s2, $zero
    jalr $v0
     addiu $a1, $a1, 0x1
    addu $a1, $v0, $zero
    bne $a1, $zero, 1b
     nop
2:
    beq $a1, $zero, 16f
     sw $a1, 0x4($s2)
    lwc1 $f0, 0x50($s2)
    lw $a0, 0x4($s2)
    lbu $v1, 0xCE($s2)
    addiu $v0, $a0, 0x1
    swc1 $f0, 0x4C($s2)
    sw $v0, 0x4($s2)
    lbu $s0, 0x0($a0)
    beq $v1, $zero, 3f
     addiu $v0, $a0, 0x2
    sw $v0, 0x4($s2)
    lbu $v0, 0x1($a0)
    j 4f
     sb $v0, 0xB7($s2)
3:
    lbu $v0, 0xCF($s2)
    sb $v0, 0xB7($s2)
4:
    lhu $v1, 0xA8($s2)
    beq $v1, $zero, 5f
     nop
    lbu $v0, 0xB3($s2)
    beql $v0, $zero, 7f
     sh $v1, 0x96($s2)
    lw $v1, 0x4($s2)
    sb $zero, 0xB3($s2)
    addiu $v0, $v1, 0x1
    sw $v0, 0x4($s2)
    lbu $a0, 0x0($v1)
    andi $v0, $a0, 0xFF
    sltiu $v0, $v0, 0x80
    bnel $v0, $zero, 7f
     sh $a0, 0x96($s2)
    j 6f
     addiu $v0, $v1, 0x2
5:
    lw $v1, 0x4($s2)
    addiu $v0, $v1, 0x1
    sw $v0, 0x4($s2)
    lbu $a0, 0x0($v1)
    andi $v0, $a0, 0xFF
    sltiu $v0, $v0, 0x80
    beq $v0, $zero, 6f
     addiu $v0, $v1, 0x2
    j 7f
     sh $a0, 0x96($s2)
6:
    sw $v0, 0x4($s2)
    lbu $v1, 0x1($v1)
    andi $v0, $a0, 0x7F
    sll $v0, $v0, 8
    addu $v1, $v1, $v0
    sh $v1, 0x96($s2)
7:
    lw $v0, 0x3C($s2)
    lw $v1, 0x3C($s2)
    lbu $a0, 0xCB($s2)
    sw $v0, 0x40($s2)
    lhu $v0, 0x96($s2)
    sh $zero, 0xA6($s2)
    sb $zero, 0xCD($s2)
    sb $a0, 0xCC($s2)
    sll $v0, $v0, 8
    addu $v1, $v1, $v0
    li $v0, 0x60
    beq $s0, $v0, 15f
     sw $v1, 0x3C($s2)
    lw $v0, 0x80($s2)
    lw $s4, 0x78($s2)
    beq $v0, $zero, 8f
     addu $a0, $s2, $zero
    sll $s0, $s0, 2
    addu $v0, $s0, $v0
    lbu $v1, 0x0($v0)
    lw $v0, 0x80($s2)
    addu $v0, $s0, $v0
    sh $v1, 0xAA($s2)
    lbu $v0, 0x2($v0)
    lw $v1, 0x80($s2)
    lw $a1, 0x74($s2)
    srl $v0, $v0, 1
    addu $v1, $s0, $v1
    sb $v0, 0xB9($s2)
    lbu $v0, 0x1($v1)
    lw $v1, 0x10($a1)
    sll $a1, $v0, 3
    subu $a1, $a1, $v0
    jal MusicEnvelopeSet
     addu $a1, $v1, $a1
    lw $v0, 0x80($s2)
    addu $s0, $s0, $v0
    lbu $s0, 0x3($s0)
8:
    lbu $v0, 0xD2($s2)
    bne $v0, $zero, 9f
     nop
    jal ChannelStartEnvelope
     addu $a0, $s2, $zero
9:
    lbu $v0, 0xD0($s2)
    beq $v0, $zero, 10f
     nop
    jal ChannelStartSweep
     addu $a0, $s2, $zero
10:
    lbu $v0, 0xD3($s2)
    lhu $s1, 0xAA($s2)
    bne $v0, $zero, 12f
     sll $v0, $s1, 2
    lw $v1, 0x2C($s4)
    addu $v0, $v0, $v1
    lw $v0, 0x0($v0)
    lbu $v1, 0xC5($s2)
    beq $v1, $zero, 11f
     sw $v0, 0x8($s2)
    lhu $v0, 0x9C($s2)
    beq $v0, $zero, 11f
     addu $a2, $zero, $zero
    lui $a3, %hi(player_period)
    lw $a3, %lo(player_period)($a3)
    lui $a0, %hi(sound_synthesizer)
    addiu $a0, $a0, %lo(sound_synthesizer)
    sll $a1, $s3, 3
    lui $v0, %hi(channel_voices)
    lw $v0, %lo(channel_voices)($v0)
    subu $a1, $a1, $s3
    sll $a1, $a1, 2
    sh $zero, 0x9C($s2)
    jal alSynSetVol
     addu $a1, $v0, $a1
    j 12f
     nop
11:
    addu $a0, $s2, $zero
    jal ChannelStartWave
     addu $a1, $s3, $zero
12:
    lw $a2, 0x28($s4)
    sll $a0, $s1, 2
    lbu $a1, 0xB6($s2)
    lbu $v1, 0xB5($s2)
    li $v0, 0x1
    subu $v0, $v0, $a1
    mult $v1, $v0
    mflo $v1
    addu $a0, $a0, $a2
    lwc1 $f2, 0x0($a0)
    mtc1 $s0, $f0
    nop
    cvt.s.w $f0, $f0
    add.s $f2, $f0, $f2
    addu $a0, $v1, $zero
    andi $v1, $v1, 0x80
    beq $v1, $zero, 13f
     swc1 $f2, 0x2C($s2)
    andi $v0, $a0, 0xFF
    j 14f
     addiu $v0, $v0, -0x100
13:
    andi $v0, $a0, 0xFF
14:
    mtc1 $v0, $f0
    nop
    cvt.s.w $f0, $f0
    add.s $f0, $f2, $f0
    swc1 $f0, 0x2C($s2)
    lbu $a1, 0xC6($s2)
    lbu $v0, 0xC8($s2)
    andi $v1, $a1, 0xFF
    beq $v1, $v0, 17f
     li $v0, 0x80
    lbu $a2, 0xC7($s2)
    subu $v0, $v0, $a2
    mult $v0, $v1
    mflo $v0
    lui $a0, %hi(sound_synthesizer)
    addiu $a0, $a0, %lo(sound_synthesizer)
    sb $a1, 0xC8($s2)
    sll $a1, $s3, 3
    lui $v1, %hi(channel_voices)
    lw $v1, %lo(channel_voices)($v1)
    subu $a1, $a1, $s3
    sll $a1, $a1, 2
    addu $a1, $v1, $a1
    sra $v0, $v0, 7
    addu $a2, $a2, $v0
    jal alSynSetFXMix
     andi $a2, $a2, 0xFF
    j 17f
     nop
15:
    lbu $v0, 0xBF($s2)
    sltiu $v0, $v0, 0x4
    beq $v0, $zero, 17f
     li $v0, 0x4
    lw $v1, 0xC($s2)
    lbu $a0, 0xC0($s2)
    sb $v0, 0xBF($s2)
    li $v0, 0x1
    sb $v0, 0xC1($s2)
    sw $v1, 0x54($s2)
    j 17f
     sb $a0, 0xC9($s2)
16:
    lbu $v0, 0xC5($s2)
    beq $v0, $zero, 17f
     addu $a2, $zero, $zero
    lui $s1, %hi(sound_synthesizer)
    addiu $s1, $s1, %lo(sound_synthesizer)
    addu $a0, $s1, $zero
    sb $zero, 0xC5($s2)
    lui $a3, %hi(player_period)
    lw $a3, %lo(player_period)($a3)
    sll $s0, $s3, 3
    lui $a1, %hi(channel_voices)
    lw $a1, %lo(channel_voices)($a1)
    subu $s0, $s0, $s3
    sll $s0, $s0, 2
    jal alSynSetVol
     addu $a1, $a1, $s0
    lui $a1, %hi(channel_voices)
    lw $a1, %lo(channel_voices)($a1)
    addu $a0, $s1, $zero
    jal alSynStopVoice
     addu $a1, $a1, $s0
17:
    lw $ra, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80073738 ChannelStartWave
# WHAT IT DOES: Starts the wave a channel's note asked for.
# HOW: The voice is stopped first when it sounds.
# Entry: the channel, its number. Exit: nothing.
.section .text.ChannelStartWave, "ax", @progbits
.globl ChannelStartWave
ChannelStartWave:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    sw $s0, 0x10($sp)
    lbu $v0, 0xC5($s1)
    beq $v0, $zero, 1f
     addu $s0, $a1, $zero
    lui $a0, %hi(sound_synthesizer)
    addiu $a0, $a0, %lo(sound_synthesizer)
    sll $a1, $s0, 3
    lui $v0, %hi(channel_voices)
    lw $v0, %lo(channel_voices)($v0)
    subu $a1, $a1, $s0
    sll $a1, $a1, 2
    jal alSynStopVoice
     addu $a1, $v0, $a1
1:
    lui $a0, %hi(sound_synthesizer)
    addiu $a0, $a0, %lo(sound_synthesizer)
    li $v0, 0x1
    sll $a1, $s0, 3
    subu $a1, $a1, $s0
    sb $v0, 0xC5($s1)
    lui $v0, %hi(channel_voices)
    lw $v0, %lo(channel_voices)($v0)
    lw $a2, 0x8($s1)
    sll $a1, $a1, 2
    jal alSynStartVoice
     addu $a1, $v0, $a1
    sw $zero, 0x8($s1)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800737C4 ChannelTellVolume
# WHAT IT DOES: Works out a channel's volume and pan and tells its voice.
# HOW: The volume is the product of the channel's own, the envelope, the
#   velocity, the one set from outside, that of all songs or all effects, and
#   the fade when it is being stopped. The voice is told only what changed,
#   and takes one update to get there. The channel's own pan is compared with
#   the one worked out last, so with a pan set from outside it is told every
#   time, a slip of the original.
# Entry: the channel, its number. Exit: nothing.
.section .text.ChannelTellVolume, "ax", @progbits
.globl ChannelTellVolume
ChannelTellVolume:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    lbu $v0, 0xB8($s0)
    lbu $v1, 0xC0($s0)
    mult $v0, $v1
    mflo $v0
    lbu $v1, 0xB7($s0)
    nop
    mult $v0, $v1
    mflo $v0
    lh $v1, 0x9A($s0)
    nop
    mult $v0, $v1
    mflo $v0
    srl $v1, $v0, 13
    li $v0, 0x7FFF
    sltu $v0, $v0, $v1
    beq $v0, $zero, 1f
     addu $s1, $a1, $zero
    li $v1, 0x7FFF
1:
    lhu $v0, 0xA2($s0)
    bne $v0, $zero, 2f
     nop
    lui $v0, %hi(songs_volume)
    j 3f
     lhu $v0, %lo(songs_volume)($v0)
2:
    lui $v0, %hi(effects_volume)
    lhu $v0, %lo(effects_volume)($v0)
3:
    nop
    mult $v1, $v0
    mflo $v1
    lw $a0, 0x10($s0)
    li $v0, -0x1
    beq $a0, $v0, 5f
     srl $v1, $v1, 15
    nop
    mult $v1, $a0
    mflo $v1
    lw $v0, 0x1C($s0)
    nop
    divu $zero, $v1, $v0
    bne $v0, $zero, 4f
     nop
    break 7
4:
    mflo $v1
5:
    lhu $v0, 0x9C($s0)
    nop
    beq $v1, $v0, 6f
     sll $a2, $v1, 16
    lui $a0, %hi(sound_synthesizer)
    addiu $a0, $a0, %lo(sound_synthesizer)
    sra $a2, $a2, 16
    sll $a1, $s1, 3
    lui $v0, %hi(channel_voices)
    lw $v0, %lo(channel_voices)($v0)
    lui $a3, %hi(player_period)
    lw $a3, %lo(player_period)($a3)
    subu $a1, $a1, $s1
    sll $a1, $a1, 2
    sh $v1, 0x9C($s0)
    jal alSynSetVol
     addu $a1, $v0, $a1
6:
    lbu $v1, 0xB9($s0)
    lbu $v0, 0xBA($s0)
    beq $v1, $v0, 7f
     sll $a1, $s1, 3
    lh $v0, 0xAC($s0)
    mult $v1, $v0
    mflo $v0
    lui $a0, %hi(sound_synthesizer)
    addiu $a0, $a0, %lo(sound_synthesizer)
    sra $v0, $v0, 7
    andi $v1, $v0, 0x7F
    addu $a2, $v1, $zero
    sb $a2, 0xBA($s0)
    lui $v0, %hi(channel_voices)
    lw $v0, %lo(channel_voices)($v0)
    subu $a1, $a1, $s1
    sll $a1, $a1, 2
    jal alSynSetPan
     addu $a1, $v0, $a1
7:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80073928 ChannelTellPitch
# WHAT IT DOES: Works out a channel's pitch and tells its voice.
# HOW: In semitones: the note, or where a slide from the last note has got
#   to, then what is added and the bend. An octave doubles the speed the wave
#   is played at; the same variable holds that speed from there on. More than
#   twice the speed cannot be played: then the note is made silent. The voice
#   is told only when the pitch changed.
# Entry: the channel, its number, what vibrato, wobble and detuning add.
#   Exit: nothing.
.section .text.ChannelTellPitch, "ax", @progbits
.globl ChannelTellPitch
ChannelTellPitch:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    lbu $v0, 0xB4($s0)
    lwc1 $f6, 0x2C($s0)
    mtc1 $a2, $f8
    andi $v1, $v0, 0xFF
    beq $v1, $zero, 1f
     addu $s1, $a1, $zero
    lhu $a0, 0xA6($s0)
    sltu $v0, $v0, $a0
    bnel $v0, $zero, 1f
     swc1 $f6, 0x50($s0)
    lwc1 $f4, 0x4C($s0)
    sub.s $f0, $f6, $f4
    mtc1 $v1, $f2
    nop
    cvt.s.w $f2, $f2
    div.s $f0, $f0, $f2
    mtc1 $a0, $f2
    nop
    cvt.s.w $f2, $f2
    mul.s $f0, $f0, $f2
    add.s $f6, $f4, $f0
    swc1 $f6, 0x50($s0)
1:
    lwc1 $f0, 0x24($s0)
    add.s $f0, $f8, $f0
    add.s $f6, $f6, $f0
    lwc1 $f0, 0x28($s0)
    c.eq.s $f6, $f0
    nop
    bc1t 3f
     nop
    lui $at, %hi(D_8009EAA8)
    ldc1 $f0, %lo(D_8009EAA8)($at)       # 0.08333333333333333
    cvt.d.s $f12, $f6
    mul.d $f12, $f12, $f0
    swc1 $f6, 0x28($s0)
    jal PowerOfTwo
     cvt.s.d $f12, $f12
    lui $at, %hi(D_8009EAB0)
    ldc1 $f2, %lo(D_8009EAB0)($at)       # 2.0
    mov.s $f6, $f0
    cvt.d.s $f0, $f6
    c.lt.d $f2, $f0
    nop
    nop
    bc1f 2f
     sll $a1, $s1, 3
    lui $at, 0x4000                      # 2f
    mtc1 $at, $f6
    sb $zero, 0xB7($s0)
2:
    subu $a1, $a1, $s1
    sll $a1, $a1, 2
    lui $v0, %hi(channel_voices)
    lw $v0, %lo(channel_voices)($v0)
    lui $a0, %hi(sound_synthesizer)
    addiu $a0, $a0, %lo(sound_synthesizer)
    mfc1 $a2, $f6
    nop
    jal alSynSetPitch
     addu $a1, $v0, $a1
3:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80073A3C ChannelStartEnvelope
# WHAT IT DOES: Starts a note's envelope and settles when the note is let go.
# HOW: A number of ticks after its start, when that is set, or before its
#   end; an endless note never.
# Entry: the channel. Exit: nothing.
.section .text.ChannelStartEnvelope, "ax", @progbits
.globl ChannelStartEnvelope
ChannelStartEnvelope:
    addu $a1, $a0, $zero
    lhu $v1, 0x96($a1)
    li $v0, 0x7FFF
    beql $v1, $v0, 2f
     lui $v0, 0x7FFF                      # 0x7FFF0000
    lhu $v1, 0xAE($a1)
    beq $v1, $zero, 1f
     sll $v1, $v1, 8
    lw $v0, 0x40($a1)
    j 3f
     addu $v0, $v0, $v1
1:
    lhu $v0, 0xB0($a1)
    lw $v1, 0x3C($a1)
    sll $v0, $v0, 8
    subu $v1, $v1, $v0
    j 4f
     sw $v1, 0x54($a1)
2:
    ori $v0, $v0, 0xFFFF
3:
    sw $v0, 0x54($a1)
4:
    lbu $v0, 0xBC($a1)
    lbu $a0, 0xBB($a1)
    li $v1, 0x1
    sb $v1, 0xBF($a1)
    sb $v0, 0xC0($a1)
    jr $ra
     sb $a0, 0xC1($a1)

# @routine 80073AA4 ChannelMoveEnvelope
# WHAT IT DOES: Moves a channel's envelope on.
# HOW: Once in envelope_speed updates. The attack goes in a straight line
#   from the first level to the peak, the decay from there to the sustain
#   level, where it stays; from the time the note is let go the release goes
#   down to nothing from wherever it was.
# Entry: the channel. Exit: nothing.
.section .text.ChannelMoveEnvelope, "ax", @progbits
.globl ChannelMoveEnvelope
ChannelMoveEnvelope:
    addu $a1, $a0, $zero
    lw $v0, 0xC($a1)
    lw $v1, 0x54($a1)
    sltu $v0, $v0, $v1
    bne $v0, $zero, 1f
     nop
    lbu $v0, 0xBF($a1)
    sltiu $v0, $v0, 0x4
    beq $v0, $zero, 1f
     li $v1, 0x4
    lbu $v0, 0xC0($a1)
    sb $v1, 0xBF($a1)
    li $v1, 0x1
    sb $v1, 0xC1($a1)
    sb $v0, 0xC9($a1)
1:
    lbu $v0, 0xC1($a1)
    addiu $v0, $v0, -0x1
    sb $v0, 0xC1($a1)
    andi $v0, $v0, 0xFF
    bne $v0, $zero, 11f
     nop
    lbu $a2, 0xBF($a1)
    lbu $v0, 0xBB($a1)
    andi $v1, $a2, 0xFF
    sb $v0, 0xC1($a1)
    li $v0, 0x2
    beq $v1, $v0, 5f
     slti $v0, $v1, 0x3
    beq $v0, $zero, 2f
     li $v0, 0x1
    beq $v1, $v0, 3f
     nop
    j 11f
     nop
2:
    li $v0, 0x3
    beq $v1, $v0, 11f
     li $v0, 0x4
    beq $v1, $v0, 9f
     nop
    j 11f
     nop
3:
    lw $v0, 0xC($a1)
    lw $v1, 0x40($a1)
    lw $a0, 0x64($a1)
    subu $v0, $v0, $v1
    srl $v0, $v0, 8
    mult $v0, $a0
    mflo $v0
    lbu $v1, 0xC2($a1)
    srl $v0, $v0, 10
    slt $v1, $v0, $v1
    beq $v1, $zero, 4f
     nop
    lwc1 $f0, 0x58($a1)
    mtc1 $v0, $f2
    nop
    cvt.s.w $f2, $f2
    lbu $v0, 0xBC($a1)
    j 6f
     mul.s $f0, $f0, $f2
4:
    lbu $v1, 0xBD($a1)
    j 8f
     addiu $v0, $a2, 0x1
5:
    lw $v0, 0xC($a1)
    lw $v1, 0x40($a1)
    subu $v0, $v0, $v1
    lbu $v1, 0xC2($a1)
    lw $a0, 0x64($a1)
    srl $v0, $v0, 8
    subu $v0, $v0, $v1
    mult $v0, $a0
    mflo $v0
    lbu $v1, 0xC3($a1)
    srl $v0, $v0, 10
    slt $v1, $v0, $v1
    beql $v1, $zero, 7f
     addiu $v0, $a2, 0x1
    lwc1 $f0, 0x5C($a1)
    mtc1 $v0, $f2
    nop
    cvt.s.w $f2, $f2
    mul.s $f0, $f0, $f2
    lbu $v0, 0xBD($a1)
6:
    trunc.w.s $f2, $f0
    mfc1 $v1, $f2
    nop
    addu $v0, $v0, $v1
    j 11f
     sb $v0, 0xC0($a1)
7:
    lbu $v1, 0xBE($a1)
8:
    sb $v0, 0xBF($a1)
    j 11f
     sb $v1, 0xC0($a1)
9:
    lw $v0, 0xC($a1)
    lw $v1, 0x54($a1)
    lw $a0, 0x64($a1)
    subu $v0, $v0, $v1
    srl $v0, $v0, 8
    mult $v0, $a0
    mflo $v0
    lbu $v1, 0xC4($a1)
    srl $v0, $v0, 10
    slt $v1, $v0, $v1
    beql $v1, $zero, 10f
     addiu $v0, $a2, 0x1
    lwc1 $f0, 0x60($a1)
    mtc1 $v0, $f2
    nop
    cvt.s.w $f2, $f2
    mul.s $f0, $f0, $f2
    lbu $v0, 0xC9($a1)
    mtc1 $v0, $f2
    nop
    cvt.s.w $f2, $f2
    mul.s $f0, $f0, $f2
    trunc.w.s $f2, $f0
    mfc1 $v1, $f2
    nop
    subu $v0, $v0, $v1
    j 11f
     sb $v0, 0xC0($a1)
10:
    sb $v0, 0xBF($a1)
    sb $zero, 0xC0($a1)
11:
    jr $ra
     nop

# @routine 80073C98 ChannelStartSweep
# WHAT IT DOES: Starts a channel's move from side to side with a new note.
# HOW: From where the pan is, and toward the farther side.
# Entry: the channel. Exit: nothing.
.section .text.ChannelStartSweep, "ax", @progbits
.globl ChannelStartSweep
ChannelStartSweep:
    lw $v1, 0x40($a0)
    lbu $v0, 0xB9($a0)
    sb $zero, 0xD5($a0)
    andi $v0, $v0, 0x40
    sw $v1, 0x90($a0)
    jr $ra
     sb $v0, 0xD6($a0)

# @routine 80073CB4 ChannelMoveSweep
# WHAT IT DOES: Moves a channel from side to side.
# HOW: One step for each tick, in 64ths; at either side it turns round.
# Entry: the channel. Exit: nothing; its pan.
.section .text.ChannelMoveSweep, "ax", @progbits
.globl ChannelMoveSweep
ChannelMoveSweep:
    lbu $a2, 0xD0($a0)
    li $t0, 0x7F
    li $a3, 0x1
1:
    lbu $v0, 0xD5($a0)
    lw $v1, 0x90($a0)
    addu $a1, $v0, $a2
    addiu $v1, $v1, 0x100
    sltiu $v0, $a1, 0x40
    beq $v0, $zero, 2f
     sw $v1, 0x90($a0)
    j 4f
     sb $a1, 0xD5($a0)
2:
    lbu $v1, 0xD6($a0)
    andi $v0, $a1, 0x3F
    srl $a1, $a1, 6
    bne $v1, $zero, 3f
     sb $v0, 0xD5($a0)
    lbu $v0, 0xB9($a0)
    addu $v0, $v0, $a1
    sb $v0, 0xB9($a0)
    andi $v0, $v0, 0xFF
    sltiu $v0, $v0, 0x80
    bne $v0, $zero, 4f
     nop
    sb $t0, 0xB9($a0)
    j 4f
     sb $a3, 0xD6($a0)
3:
    lbu $v0, 0xB9($a0)
    subu $v0, $v0, $a1
    sb $v0, 0xB9($a0)
    andi $v0, $v0, 0xFF
    sltiu $v1, $v0, 0x80
    xori $v1, $v1, 0x1
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    beq $v1, $zero, 4f
     nop
    sb $zero, 0xB9($a0)
    sb $zero, 0xD6($a0)
4:
    lw $v0, 0x90($a0)
    lw $v1, 0xC($a0)
    sltu $v0, $v0, $v1
    bne $v0, $zero, 1b
     nop
    jr $ra
     nop

# @routine 80073D6C ChannelMoveWobble
# WHAT IT DOES: Moves a channel's wobble on: the pitch jumps off the note and
#   back.
# HOW: Two counts take turns.
# Entry: the channel. Exit: the wobble in semitones.
.section .text.ChannelMoveWobble, "ax", @progbits
.globl ChannelMoveWobble
ChannelMoveWobble:
    lbu $v0, 0xCC($a0)
    addiu $v0, $v0, -0x1
    sb $v0, 0xCC($a0)
    andi $v0, $v0, 0xFF
    bne $v0, $zero, 2f
     nop
    lb $v0, 0xCD($a0)
    bne $v0, $zero, 1f
     nop
    lbu $v0, 0xD4($a0)
    lbu $v1, 0xCA($a0)
    sb $v0, 0xCD($a0)
    j 2f
     sb $v1, 0xCC($a0)
1:
    lbu $v0, 0xCB($a0)
    sb $zero, 0xCD($a0)
    sb $v0, 0xCC($a0)
2:
    lb $v0, 0xCD($a0)
    mtc1 $v0, $f0
    nop
    jr $ra
     cvt.s.w $f0, $f0

# @routine 80073DC4 ChannelMoveVibrato
# WHAT IT DOES: Moves a channel's vibrato on.
# HOW: A sine that goes round once in vibrato_speed ticks, from vibrato_delay
#   ticks into the note.
# Entry: the channel. Exit: the vibrato in semitones.
.section .text.ChannelMoveVibrato, "ax", @progbits
.globl ChannelMoveVibrato
ChannelMoveVibrato:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lhu $v1, 0xA6($s0)
    lbu $v0, 0xB2($s0)
    subu $v1, $v1, $v0
    blez $v1, 1f
     nop
    lwc1 $f0, 0xD8($s0)
    mtc1 $v1, $f12
    nop
    cvt.s.w $f12, $f12
    jal sinf
     mul.s $f12, $f12, $f0
    lwc1 $f2, 0x20($s0)
    mul.s $f0, $f0, $f2
    swc1 $f0, 0x68($s0)
1:
    lwc1 $f0, 0x68($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80073E20 ChannelReadVolume
# WHAT IT DOES: Reads a channel's volume stream up to now.
# HOW: One step for each tick. A byte is a volume; with its top bit set it
#   lasts longer than a tick, and one or two bytes more say how long.
# Entry: the channel. Exit: nothing; its volume.
.section .text.ChannelReadVolume, "ax", @progbits
.globl ChannelReadVolume
ChannelReadVolume:
    addu $a2, $a0, $zero
    li $a3, 0x1
1:
    lhu $v1, 0x9E($a2)
    lw $v0, 0x14($a2)
    addiu $v1, $v1, -0x1
    addiu $v0, $v0, 0x100
    sh $v1, 0x9E($a2)
    andi $v1, $v1, 0xFFFF
    bne $v1, $zero, 4f
     sw $v0, 0x14($a2)
    lw $v1, 0x38($a2)
    addiu $v0, $v1, 0x1
    sw $v0, 0x38($a2)
    lbu $a1, 0x0($v1)
    andi $v0, $a1, 0xFF
    sltiu $v0, $v0, 0x80
    bnel $v0, $zero, 3f
     sb $a1, 0xB8($a2)
    lw $v1, 0x38($a2)
    andi $v0, $a1, 0x7F
    sb $v0, 0xB8($a2)
    addiu $v0, $v1, 0x1
    sw $v0, 0x38($a2)
    lbu $a1, 0x0($v1)
    andi $v0, $a1, 0xFF
    sltiu $v0, $v0, 0x80
    bne $v0, $zero, 2f
     addiu $v0, $a1, 0x2
    lw $a0, 0x38($a2)
    andi $v1, $a1, 0x7F
    sll $v1, $v1, 8
    sh $v1, 0x9E($a2)
    addiu $v0, $a0, 0x1
    sw $v0, 0x38($a2)
    lbu $v0, 0x0($a0)
    addiu $v1, $v1, 0x2
    addu $v0, $v0, $v1
    j 4f
     sh $v0, 0x9E($a2)
2:
    j 4f
     sh $v0, 0x9E($a2)
3:
    sh $a3, 0x9E($a2)
4:
    lw $v0, 0x14($a2)
    lw $v1, 0xC($a2)
    sltu $v0, $v0, $v1
    bne $v0, $zero, 1b
     nop
    jr $ra
     nop

# @routine 80073EE4 ChannelReadBend
# WHAT IT DOES: Reads a channel's pitch bend stream up to now.
# HOW: As ChannelReadVolume reads the volume. A byte of 0x40 is no bend.
# Entry: the channel. Exit: nothing; its bend, and what that is in semitones.
.section .text.ChannelReadBend, "ax", @progbits
.globl ChannelReadBend
ChannelReadBend:
    addu $a1, $a0, $zero
    lui $at, %hi(D_8009EAB8)
    ldc1 $f4, %lo(D_8009EAB8)($at)       # 64.0
    li $a2, 0x1
1:
    lhu $v1, 0xA0($a1)
    lw $v0, 0x18($a1)
    addiu $v1, $v1, -0x1
    addiu $v0, $v0, 0x100
    sh $v1, 0xA0($a1)
    andi $v1, $v1, 0xFFFF
    bne $v1, $zero, 4f
     sw $v0, 0x18($a1)
    lw $v0, 0x34($a1)
    addiu $v1, $v0, 0x1
    sw $v1, 0x34($a1)
    lbu $v1, 0x0($v0)
    andi $a0, $v1, 0xFF
    sltiu $v0, $a0, 0x80
    bne $v0, $zero, 3f
     andi $v0, $v1, 0x7F
    mtc1 $v0, $f0
    nop
    cvt.s.w $f0, $f0
    cvt.d.s $f0, $f0
    sub.d $f0, $f0, $f4
    lwc1 $f2, 0x6C($a1)
    cvt.s.d $f0, $f0
    mul.s $f2, $f0, $f2
    lw $v1, 0x34($a1)
    addiu $v0, $v1, 0x1
    sw $v0, 0x34($a1)
    swc1 $f0, 0x70($a1)
    swc1 $f2, 0x24($a1)
    lbu $v1, 0x0($v1)
    andi $v0, $v1, 0xFF
    sltiu $v0, $v0, 0x80
    bne $v0, $zero, 2f
     addiu $v0, $v1, 0x2
    lw $a0, 0x34($a1)
    andi $v1, $v1, 0x7F
    sll $v1, $v1, 8
    sh $v1, 0xA0($a1)
    addiu $v0, $a0, 0x1
    sw $v0, 0x34($a1)
    lbu $v0, 0x0($a0)
    addiu $v1, $v1, 0x2
    addu $v0, $v0, $v1
    j 4f
     sh $v0, 0xA0($a1)
2:
    j 4f
     sh $v0, 0xA0($a1)
3:
    mtc1 $a0, $f0
    nop
    cvt.s.w $f0, $f0
    cvt.d.s $f0, $f0
    sub.d $f0, $f0, $f4
    lwc1 $f2, 0x6C($a1)
    cvt.s.d $f0, $f0
    mul.s $f2, $f0, $f2
    sh $a2, 0xA0($a1)
    swc1 $f0, 0x70($a1)
    swc1 $f2, 0x24($a1)
4:
    lw $v0, 0x18($a1)
    lw $v1, 0xC($a1)
    sltu $v0, $v0, $v1
    bne $v0, $zero, 1b
     nop
    jr $ra
     nop

# @routine 80073FF8 PowerOfTwo
# WHAT IT DOES: Two to a power.
# HOW: The first seven terms of the series, for a negative power one over the
#   result for the positive one.
# Entry: the power. Exit: the result.
.section .text.PowerOfTwo, "ax", @progbits
.globl PowerOfTwo
PowerOfTwo:
    mtc1 $zero, $f0
    mov.s $f6, $f12
    c.eq.s $f6, $f0
    nop
    bc1f 1f
     nop
    lui $at, 0x3F80                      # 1f
    mtc1 $at, $f0
    j 4f
     nop
1:
    c.lt.s $f0, $f6
    nop
    nop
    bc1tl 2f
     mul.s $f16, $f6, $f6
    neg.s $f6, $f6
    mul.s $f16, $f6, $f6
    lui $at, %hi(D_8009EAC0)
    ldc1 $f0, %lo(D_8009EAC0)($at)       # 0.693147180559945
    cvt.d.s $f2, $f6
    mul.d $f2, $f2, $f0
    lui $at, %hi(D_8009EAC8)
    ldc1 $f0, %lo(D_8009EAC8)($at)       # 0.240226506959101
    cvt.d.s $f14, $f16
    mul.d $f14, $f14, $f0
    nop
    mul.s $f8, $f16, $f6
    nop
    mul.s $f4, $f16, $f16
    lui $at, %hi(D_8009EAD0)
    ldc1 $f0, %lo(D_8009EAD0)($at)       # 0.0555041086648216
    cvt.d.s $f8, $f8
    mul.d $f8, $f8, $f0
    lui $at, %hi(D_8009EAD8)
    ldc1 $f0, %lo(D_8009EAD8)($at)       # 0.00961812910762848
    cvt.d.s $f12, $f4
    mul.d $f12, $f12, $f0
    nop
    mul.s $f6, $f4, $f6
    nop
    mul.s $f4, $f4, $f16
    lui $at, %hi(D_8009EAE0)
    ldc1 $f0, %lo(D_8009EAE0)($at)       # 1.0
    lui $at, %hi(D_8009EAE8)
    ldc1 $f10, %lo(D_8009EAE8)($at)      # 0.00133335581464284
    add.d $f2, $f2, $f0
    cvt.d.s $f6, $f6
    mul.d $f6, $f6, $f10
    add.d $f2, $f2, $f14
    add.d $f2, $f2, $f8
    lui $at, %hi(D_8009EAF0)
    ldc1 $f8, %lo(D_8009EAF0)($at)       # 0.000154035303933816
    cvt.d.s $f4, $f4
    mul.d $f4, $f4, $f8
    add.d $f2, $f2, $f12
    add.d $f2, $f2, $f6
    add.d $f2, $f2, $f4
    j 3f
     div.d $f0, $f0, $f2
2:
    lui $at, %hi(D_8009EAF8)
    ldc1 $f2, %lo(D_8009EAF8)($at)       # 0.693147180559945
    cvt.d.s $f0, $f6
    mul.d $f0, $f0, $f2
    lui $at, %hi(D_8009EB00)
    ldc1 $f2, %lo(D_8009EB00)($at)       # 0.240226506959101
    cvt.d.s $f12, $f16
    mul.d $f12, $f12, $f2
    nop
    mul.s $f8, $f16, $f6
    lui $at, %hi(D_8009EB08)
    ldc1 $f2, %lo(D_8009EB08)($at)       # 0.0555041086648216
    cvt.d.s $f8, $f8
    mul.d $f8, $f8, $f2
    nop
    mul.s $f2, $f16, $f16
    lui $at, %hi(D_8009EB10)
    ldc1 $f4, %lo(D_8009EB10)($at)       # 0.00961812910762848
    cvt.d.s $f10, $f2
    mul.d $f10, $f10, $f4
    nop
    mul.s $f6, $f2, $f6
    lui $at, %hi(D_8009EB18)
    ldc1 $f4, %lo(D_8009EB18)($at)       # 1.0
    mul.s $f2, $f2, $f16
    add.d $f0, $f0, $f4
    lui $at, %hi(D_8009EB20)
    ldc1 $f4, %lo(D_8009EB20)($at)       # 0.00133335581464284
    cvt.d.s $f6, $f6
    mul.d $f6, $f6, $f4
    add.d $f0, $f0, $f12
    lui $at, %hi(D_8009EB28)
    ldc1 $f4, %lo(D_8009EB28)($at)       # 0.000154035303933816
    add.d $f0, $f0, $f8
    cvt.d.s $f2, $f2
    mul.d $f2, $f2, $f4
    add.d $f0, $f0, $f10
    add.d $f0, $f0, $f6
    add.d $f0, $f0, $f2
3:
    cvt.s.d $f0, $f0
4:
    jr $ra
     nop

# @routine 8007418C BankPlace
# WHAT IT DOES: Makes a bank of waves ready to be played.
# HOW: Offsets in the bank become addresses, and each wave's data a place in
#   the cartridge, unless it is marked as lying in the disk drive's ROM. The
#   signed byte that stands for a wave's detuning becomes a number of
#   semitones, with the note it was recorded at added. A bank or wave that
#   was done before is left as it is.
# Entry: the bank as loaded; where in the cartridge the waves' data begins.
#   Exit: nothing.
.section .text.BankPlace, "ax", @progbits
.globl BankPlace
BankPlace:
    addiu $sp, $sp, -0x30
    sw $s1, 0x24($sp)
    addu $s1, $a0, $zero
    sw $s0, 0x20($sp)
    addu $s0, $s1, $zero
    sw $ra, 0x2C($sp)
    sw $s2, 0x28($sp)
    lw $v0, 0x10($s0)
    addu $s2, $a1, $zero
    bltz $v0, 8f
     lui $v1, 0x8000                      # 0x80000000
    addiu $a0, $s0, 0x24
    addu $a1, $s0, $zero
    li $a2, 0x3
    or $v0, $v0, $v1
    jal OffsetsPlace
     sw $v0, 0x10($s0)
    lw $a0, 0x2C($s0)
    lw $a2, 0x20($s0)
    jal OffsetsPlace
     addu $a1, $s0, $zero
    lw $v0, 0x20($s0)
    blez $v0, 7f
     addu $a2, $zero, $zero
    lui $at, %hi(D_8009EB30)
    ldc1 $f4, %lo(D_8009EB30)($at)       # 100.0
    lui $a3, 0xFF00                      # 0xFF000000
    li $t0, 0x1
    addu $a1, $zero, $zero
1:
    lw $v0, 0x28($s0)
    addu $a0, $v0, $a1
    lbu $v1, 0x0($a0)
    andi $v0, $v1, 0x80
    beq $v0, $zero, 2f
     andi $v0, $v1, 0xFF
    addiu $v0, $v0, -0x100
2:
    mtc1 $v0, $f2
    nop
    cvt.s.w $f2, $f2
    cvt.d.s $f0, $f2
    div.d $f0, $f0, $f4
    cvt.s.d $f0, $f0
    swc1 $f0, 0x0($a0)
    lw $v0, 0x24($s0)
    addu $v0, $v0, $a2
    lbu $v0, 0x0($v0)
    addiu $v0, $v0, -0x30
    addu $v1, $v0, $zero
    andi $v0, $v0, 0x80
    beq $v0, $zero, 3f
     andi $v0, $v1, 0xFF
    addiu $v0, $v0, -0x100
3:
    mtc1 $v0, $f2
    nop
    cvt.s.w $f2, $f2
    lwc1 $f0, 0x0($a0)
    add.s $f0, $f0, $f2
    swc1 $f0, 0x0($a0)
    lw $v0, 0x2C($s0)
    addu $v0, $a1, $v0
    lw $a0, 0x0($v0)
    lbu $v0, 0x9($a0)
    bne $v0, $zero, 6f
     nop
    lw $v1, 0x0($a0)
    and $v0, $v1, $a3
    beq $v0, $a3, 4f
     addu $v1, $v1, $s2
    sw $v1, 0x0($a0)
4:
    lw $v0, 0x2C($s0)
    addu $v0, $a1, $v0
    lw $v0, 0x0($v0)
    sb $t0, 0x9($v0)
    lw $v0, 0x2C($s0)
    addu $v0, $a1, $v0
    lw $v1, 0x0($v0)
    lw $v0, 0xC($v1)
    beq $v0, $zero, 5f
     addu $v0, $v0, $s1
    sw $v0, 0xC($v1)
5:
    lw $v0, 0x2C($s0)
    addu $v0, $a1, $v0
    lw $v1, 0x0($v0)
    lbu $v0, 0x8($v1)
    bne $v0, $zero, 6f
     nop
    lw $v0, 0x10($v1)
    addu $v0, $v0, $s1
    sw $v0, 0x10($v1)
6:
    lw $v0, 0x20($s0)
    addiu $a2, $a2, 0x1
    slt $v0, $a2, $v0
    bne $v0, $zero, 1b
     addiu $a1, $a1, 0x4
7:
    jal osWritebackDCacheAll
     nop
8:
    lw $ra, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80074324 PlayerRandom
# WHAT IT DOES: A random number for the commands that want one.
# HOW: The state is moved up eight bits, each new bit set when exactly the
#   0x08000000 bit, or that and the 0x40000000 bit, was on. The state is
#   signed, so half of the results are negative.
# Entry: the range. Exit: a number between minus and plus half of it.
.section .text.PlayerRandom, "ax", @progbits
.globl PlayerRandom
PlayerRandom:
    addu $a2, $zero, $zero
    lui $a3, 0x4800                      # 0x48000000
    lui $t0, 0x800                       # 0x08000000
1:
    lui $v0, %hi(player_random_state)
    lw $v0, %lo(player_random_state)($v0)
    sll $a1, $v0, 1
    and $v0, $v0, $a3
    xor $v1, $v0, $a3
    sltiu $v1, $v1, 0x1
    xor $v0, $v0, $t0
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    lui $at, %hi(player_random_state)
    sw $a1, %lo(player_random_state)($at)
    beq $v1, $zero, 2f
     addiu $a2, $a2, 0x1
    ori $v0, $a1, 0x1
    lui $at, %hi(player_random_state)
    sw $v0, %lo(player_random_state)($at)
2:
    slti $v0, $a2, 0x8
    bne $v0, $zero, 1b
     nop
    lui $at, 0x4780                      # 65536f
    mtc1 $at, $f0
    lui $at, %hi(player_random_state)
    lwc1 $f2, %lo(player_random_state)($at)
    cvt.s.w $f2, $f2
    div.s $f2, $f2, $f0
    div.s $f2, $f2, $f0
    mtc1 $a0, $f0
    nop
    cvt.s.w $f0, $f0
    mul.s $f0, $f0, $f2
    trunc.w.s $f2, $f0
    mfc1 $v0, $f2
    jr $ra
     nop

# @routine 800743B8 ChannelReset
# WHAT IT DOES: Puts a channel back to how a track finds it.
# HOW: All zero, then what is not zero: 120 beats a minute, full volume, the
#   middle. Only whether its voice sounds is kept, and the old values are
#   ones that never come, so that the voice is told everything.
# Entry: the channel. Exit: nothing.
.section .text.ChannelReset, "ax", @progbits
.globl ChannelReset
ChannelReset:
    addu $a2, $a0, $zero
    lbu $a3, 0xC5($a2)
    addu $v1, $zero, $zero
    sw $zero, 0x4($a2)
1:
    sb $zero, 0x0($a0)
    addiu $v1, $v1, 0x1
    sltiu $v0, $v1, 0x134
    bne $v0, $zero, 1b
     addiu $a0, $a0, 0x1
    li $a1, 0xFF
    sb $a1, 0xC8($a2)
    sb $a1, 0xBA($a2)
    lui $v0, %hi(player_rate)
    lw $v0, %lo(player_rate)($v0)
    li $a0, 0x6000
    div $zero, $a0, $v0
    bne $v0, $zero, 2f
     nop
    break 7
2:
    li $at, -0x1
    bne $v0, $at, 3f
     lui $at, 0x8000                      # 0x80000000
    bne $a0, $at, 3f
     nop
    break 6
3:
    mflo $a0
    lui $at, 0x42C7                      # 0x42C7CCCD
    ori $at, $at, 0xCCCD
    mtc1 $at, $f0
    lui $at, 0x3D00                      # 0.03125f
    mtc1 $at, $f2
    lui $at, 0x3F80                      # 1f
    mtc1 $at, $f4
    lui $at, 0x3B80                      # 0x3B808081
    ori $at, $at, 0x8081
    mtc1 $at, $f6
    lui $at, 0x3D88                      # 0x3D888889
    ori $at, $at, 0x8889
    mtc1 $at, $f8
    li $v1, 0x7F
    sb $zero, 0xCE($a2)
    sb $v1, 0xCF($a2)
    sb $v1, 0xB8($a2)
    sb $v1, 0xBD($a2)
    sb $a1, 0xC3($a2)
    sb $v1, 0xBE($a2)
    li $v0, 0x40
    sb $v0, 0xB9($a2)
    li $v0, 0x1
    sb $v0, 0xBB($a2)
    sb $v0, 0xC2($a2)
    li $v0, 0xF
    sb $v0, 0xC4($a2)
    lui $v1, %hi(bank_now)
    lw $v1, %lo(bank_now)($v1)
    ori $v0, $zero, 0xFFFF
    sh $v0, 0x9C($a2)
    li $v0, 0x1
    sh $v0, 0x96($a2)
    sh $v0, 0x9E($a2)
    sh $v0, 0xA0($a2)
    li $v0, -0x1
    sw $v0, 0x10($a2)
    li $v0, 0x80
    sh $v0, 0x9A($a2)
    sh $v0, 0xAC($a2)
    sh $v0, 0x94($a2)
    sb $a3, 0xC5($a2)
    swc1 $f0, 0x28($a2)
    swc1 $f2, 0x6C($a2)
    swc1 $f4, 0x58($a2)
    swc1 $f6, 0x5C($a2)
    swc1 $f8, 0x60($a2)
    sw $v1, 0x78($a2)
    sh $a0, 0xA4($a2)
    jr $ra
     sh $a0, 0x98($a2)

# @routine 800744EC ChannelFind
# WHAT IT DOES: Finds a channel for a song's track.
# HOW: A free one if there is one. Then the sound effect of the lowest
#   priority. Then a channel that plays another song, and one that plays the
#   same track of this one. If all else fails the one that has the track's
#   number. The third search never steps to the next channel, a slip of the
#   original: it looks at the first one every time.
# Entry: the song and the track. Exit: the channel's number.
.section .text.ChannelFind, "ax", @progbits
.globl ChannelFind
ChannelFind:
    addiu $sp, $sp, -0x20
    lui $v0, %hi(channel_count)
    lw $v0, %lo(channel_count)($v0)
    lui $v1, %hi(player_channels)
    lw $v1, %lo(player_channels)($v1)
    blez $v0, 2f
     addu $a2, $zero, $zero
    addu $a3, $v0, $zero
1:
    lw $v0, 0x4($v1)
    beq $v0, $zero, 14f
     addu $v0, $a2, $zero
    addiu $a2, $a2, 0x1
    slt $v0, $a2, $a3
    bne $v0, $zero, 1b
     addiu $v1, $v1, 0x134
    lui $v1, %hi(player_channels)
    lw $v1, %lo(player_channels)($v1)
2:
    lui $t1, 0x7FFF                      # 0x7FFFFFFF
    ori $t1, $t1, 0xFFFF
    lui $v0, %hi(channel_count)
    lw $v0, %lo(channel_count)($v0)
    li $t0, -0x1
    blez $v0, 5f
     addu $a2, $zero, $zero
    addu $t2, $v0, $zero
    addiu $a3, $v1, 0x48
3:
    lhu $v0, 0x5A($a3)
    beql $v0, $zero, 4f
     addiu $a2, $a2, 0x1
    lw $v1, 0x0($a3)
    slt $v0, $t1, $v1
    bnel $v0, $zero, 4f
     addiu $a2, $a2, 0x1
    addu $t1, $v1, $zero
    addu $t0, $a2, $zero
    addiu $a2, $a2, 0x1
4:
    slt $v0, $a2, $t2
    bne $v0, $zero, 3b
     addiu $a3, $a3, 0x134
5:
    li $v0, -0x1
    bne $t0, $v0, 14f
     addu $v0, $t0, $zero
    lui $v0, %hi(channel_count)
    lw $v0, %lo(channel_count)($v0)
    lui $v1, %hi(player_channels)
    lw $v1, %lo(player_channels)($v1)
    blez $v0, 8f
     addu $a2, $zero, $zero
    lhu $t0, 0xA2($v1)
    addu $a3, $v0, $zero
6:
    bnel $t0, $zero, 7f
     addiu $a2, $a2, 0x1
    lw $v0, 0x74($v1)
    bne $v0, $a0, 14f
     addu $v0, $a2, $zero
    addiu $a2, $a2, 0x1
7:
    slt $v0, $a2, $a3
    bne $v0, $zero, 6b
     nop
    lui $v0, %hi(channel_count)
    lw $v0, %lo(channel_count)($v0)
    lui $v1, %hi(player_channels)
    lw $v1, %lo(player_channels)($v1)
8:
    blez $v0, 11f
     addu $a2, $zero, $zero
    sll $t1, $a1, 2
    addu $t0, $v0, $zero
    addiu $a3, $v1, 0x7C
9:
    lw $v0, -0x8($a3)
    bnel $v0, $a0, 10f
     addiu $a2, $a2, 0x1
    lw $v0, 0x4($a0)
    addu $v0, $t1, $v0
    lw $v1, 0x0($v0)
    lw $v0, 0x0($a3)
    beq $v1, $v0, 14f
     addu $v0, $a2, $zero
    addiu $a2, $a2, 0x1
10:
    slt $v0, $a2, $t0
    bne $v0, $zero, 9b
     addiu $a3, $a3, 0x134
11:
    lui $v1, %hi(channel_count)
    lw $v1, %lo(channel_count)($v1)
    div $zero, $a1, $v1
    bne $v1, $zero, 12f
     nop
    break 7
12:
    li $at, -0x1
    bne $v1, $at, 13f
     lui $at, 0x8000                      # 0x80000000
    bne $a1, $at, 13f
     nop
    break 6
13:
    mfhi $v0
14:
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8007466C PlayerFill
# WHAT IT DOES: Fills memory with one value.
# HOW: Byte by byte.
# Entry: where; the value; how many bytes. Exit: nothing.
.section .text.PlayerFill, "ax", @progbits
.globl PlayerFill
PlayerFill:
    addiu $sp, $sp, -0x8
    beq $a2, $zero, 2f
     addiu $v0, $a2, -0x1
    li $v1, -0x1
1:
    sb $a1, 0x0($a0)
    addiu $v0, $v0, -0x1
    bne $v0, $v1, 1b
     addiu $a0, $a0, 0x1
2:
    addiu $sp, $sp, 0x8
    jr $ra
     nop

# @routine 80074698 PlayerCopy
# WHAT IT DOES: Copies memory.
# HOW: Byte by byte.
# Entry: from where; to where; how many bytes. Exit: nothing.
.section .text.PlayerCopy, "ax", @progbits
.globl PlayerCopy
PlayerCopy:
    addiu $sp, $sp, -0x8
    beq $a2, $zero, 2f
     addiu $v1, $a2, -0x1
    li $a2, -0x1
1:
    lbu $v0, 0x0($a0)
    addiu $a0, $a0, 0x1
    addiu $v1, $v1, -0x1
    sb $v0, 0x0($a1)
    bne $v1, $a2, 1b
     addiu $a1, $a1, 0x1
2:
    addiu $sp, $sp, 0x8
    jr $ra
     nop

# @routine 800746CC OffsetsPlace
# WHAT IT DOES: Makes offsets into addresses.
# HOW: An offset of 0 stands for nothing and stays 0.
# Entry: the offsets; what they count from; how many. Exit: nothing.
.section .text.OffsetsPlace, "ax", @progbits
.globl OffsetsPlace
OffsetsPlace:
    addiu $sp, $sp, -0x8
    blez $a2, 3f
     addu $v1, $zero, $zero
1:
    lw $v0, 0x0($a0)
    beq $v0, $zero, 2f
     addiu $v1, $v1, 0x1
    addu $v0, $v0, $a1
    sw $v0, 0x0($a0)
2:
    slt $v0, $v1, $a2
    bne $v0, $zero, 1b
     addiu $a0, $a0, 0x4
3:
    addiu $sp, $sp, 0x8
    jr $ra
     nop

# @routine 80074704 ChannelStartEffect
# WHAT IT DOES: Puts a sound effect on a channel.
# HOW: The channel is put back to the start and gets a new handle.
# Entry: the channel; the effect's number; volume and pan, 0x80 as written;
#   the priority. Exit: the handle.
.section .text.ChannelStartEffect, "ax", @progbits
.globl ChannelStartEffect
ChannelStartEffect:
    addiu $sp, $sp, -0x28
    sw $s4, 0x20($sp)
    lw $s4, 0x38($sp)
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a1, $zero
    sw $s2, 0x18($sp)
    addu $s2, $a2, $zero
    sw $s3, 0x1C($sp)
    sw $ra, 0x24($sp)
    jal ChannelReset
     addu $s3, $a3, $zero
    lui $v0, %hi(sound_next_handle)
    lw $v0, %lo(sound_next_handle)($v0)
    lui $v1, %hi(effect_tracks)
    lw $v1, %lo(effect_tracks)($v1)
    sh $s1, 0xA2($s0)
    sll $s1, $s1, 2
    sh $s2, 0x9A($s0)
    sh $s3, 0xAC($s0)
    addu $s1, $s1, $v1
    sw $v0, 0x44($s0)
    sw $s4, 0x48($s0)
    lw $v1, 0x0($s1)
    addiu $v0, $v0, 0x1
    lui $at, %hi(sound_next_handle)
    sw $v0, %lo(sound_next_handle)($at)
    lw $v0, 0x44($s0)
    sw $v1, 0x7C($s0)
    sw $v1, 0x4($s0)
    lw $ra, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 800747A0 SoundFlagsSet
# WHAT IT DOES: Changes the flags of all channels of a sound or song.
# HOW: Some are kept, some set.
# Entry: the handle; the flags to keep; the flags to set. Exit: nothing.
.section .text.SoundFlagsSet, "ax", @progbits
.globl SoundFlagsSet
SoundFlagsSet:
    addiu $sp, $sp, -0x8
    lui $v0, %hi(channel_count)
    lw $v0, %lo(channel_count)($v0)
    lui $v1, %hi(player_channels)
    lw $v1, %lo(player_channels)($v1)
    blez $v0, 3f
     addu $a3, $zero, $zero
    addu $t0, $v0, $zero
1:
    lw $v0, 0x44($v1)
    bne $v0, $a0, 2f
     addiu $a3, $a3, 0x1
    lw $v0, 0x0($v1)
    and $v0, $v0, $a1
    or $v0, $v0, $a2
    sw $v0, 0x0($v1)
2:
    slt $v0, $a3, $t0
    bne $v0, $zero, 1b
     addiu $v1, $v1, 0x134
3:
    addiu $sp, $sp, 0x8
    jr $ra
     nop
