# The music thread: all calls of the music player are made there. Who wants
# something of it fills an order, sends a command and waits for the answer. The
# many ways to start a sound are here too: with and without a pan, a volume, a
# priority, a channel (which stops what it played before) and an echo.

.set noreorder
.set noat
.set nomacro

# @routine 8005758C MusicThreadStart
# WHAT IT DOES: Starts the music thread.
# HOW: Makes the queue for commands and the one for answers, then the thread, with priority 6.
# Entry: nothing. Exit: nothing.
.section .text.MusicThreadStart, "ax", @progbits
.globl MusicThreadStart
MusicThreadStart:
    addiu $sp, $sp, -0x20
    lui $a0, %hi(music_commands)
    addiu $a0, $a0, %lo(music_commands)
    lui $a1, %hi(music_command_room)
    addiu $a1, $a1, %lo(music_command_room)
    li $a2, 0x1
    sw $ra, 0x1C($sp)
    jal osCreateMesgQueue
     sw $s0, 0x18($sp)
    lui $a0, %hi(music_answers)
    addiu $a0, $a0, %lo(music_answers)
    lui $a1, %hi(music_answer_room)
    addiu $a1, $a1, %lo(music_answer_room)
    jal osCreateMesgQueue
     li $a2, 0x1
    lui $s0, %hi(music_thread)
    addiu $s0, $s0, %lo(music_thread)
    addu $a0, $s0, $zero
    li $a1, 0xB
    lui $a2, %hi(MusicThreadMain)
    addiu $a2, $a2, %lo(MusicThreadMain)
    lui $v0, %hi(music_commands)
    addiu $v0, $v0, %lo(music_commands)
    sw $v0, 0x10($sp)
    li $v0, 0x6
    addu $a3, $zero, $zero
    jal osCreateThread
     sw $v0, 0x14($sp)
    jal osStartThread
     addu $a0, $s0, $zero
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80057614 MusicThreadMain
# WHAT IT DOES: The music thread: does what it is told, one command after the other.
# HOW: Every command is answered; where there is no result the answer is the one before.
# Entry: nothing is made of it. Exit: never.
# @table 8009E998 MusicThreadMain_table
.section .text.MusicThreadMain, "ax", @progbits
.globl MusicThreadMain
MusicThreadMain:
    addiu $sp, $sp, -0x38
    sw $s2, 0x28($sp)
    lui $s2, %hi(music_order+0xC)
    addiu $s2, $s2, %lo(music_order+0xC)
    sw $s1, 0x24($sp)
    addiu $s1, $s2, 0x10
    sw $s3, 0x2C($sp)
    addiu $s3, $s2, -0x8
    sw $ra, 0x30($sp)
    sw $s0, 0x20($sp)
1:
    lui $a0, %hi(music_commands)
    addiu $a0, $a0, %lo(music_commands)
    addiu $a1, $sp, 0x18
    jal osRecvMesg
     li $a2, 0x1
    lw $v1, 0x18($sp)
    sltiu $v0, $v1, 0xF
    beq $v0, $zero, 19f
     sll $v0, $v1, 2
    lui $at, %hi(MusicThreadMain_table)
    addu $at, $at, $v0
    lw $v0, %lo(MusicThreadMain_table)($at)
    jr $v0
     nop
2:
    j 18f
     li $a0, 0x3
3:
    lw $a0, 0x0($s2)
    lw $a1, 0x8($s2)
    lw $a2, 0xC($s2)
    lw $v0, 0x4($s2)
    addu $a3, $zero, $zero
    jal EffectPlayWith
     sw $v0, 0x10($sp)
    lw $a1, 0x1C($s2)
    j 14f
     addu $s0, $v0, $zero
4:
    lw $a0, 0x0($s1)
    jal SoundFadeOut
     addu $a1, $zero, $zero
    lw $a0, -0x10($s1)
    lw $a1, -0x8($s1)
    lw $a2, -0x4($s1)
    lw $v0, -0xC($s1)
    addu $a3, $zero, $zero
    jal EffectPlayWith
     sw $v0, 0x10($sp)
    lw $a1, 0xC($s1)
    j 14f
     addu $s0, $v0, $zero
5:
    lui $a0, %hi(music_order+0x1C)
    lw $a0, %lo(music_order+0x1C)($a0)
    jal SoundFadeOut
     addu $a1, $zero, $zero
    j 19f
     addu $s0, $v0, $zero
6:
    lw $a0, 0x0($s1)
    jal SoundFadeOut
     addu $a1, $zero, $zero
    lw $a0, -0x10($s1)
    lw $a1, -0x8($s1)
    lw $a2, -0x4($s1)
    lw $v0, -0xC($s1)
    addu $a3, $zero, $zero
    jal EffectPlayWith
     sw $v0, 0x10($sp)
    lw $a1, 0x8($s1)
    addu $s0, $v0, $zero
    jal SoundPitchSet
     addu $a0, $s0, $zero
    lw $a1, 0xC($s1)
    j 14f
     nop
7:
    lw $a0, 0x0($s1)
    jal SoundVolumeSet
     lw $a1, -0x8($s1)
    lw $a0, 0x0($s1)
    jal SoundPanSet
     lw $a1, -0x4($s1)
    lw $a0, 0x0($s1)
    jal SoundPitchSet
     lw $a1, 0x8($s1)
    lw $a1, 0xC($s1)
    beq $a1, $zero, 19f
     nop
    jal SoundReverbSet
     lw $a0, 0x0($s1)
    j 19f
     nop
8:
    lui $a1, %hi(music_order+0x20)
    lw $a1, %lo(music_order+0x20)($a1)
    jal PlayerStop
     li $a0, 0x1
    j 19f
     nop
9:
    lw $a0, 0x0($s1)
    jal SoundFadeOut
     lw $a1, 0x4($s1)
    j 19f
     addu $s0, $v0, $zero
10:
    j 18f
     li $a0, 0x1
11:
    lui $a0, %hi(music_order+0x1C)
    jal SoundCount
     lw $a0, %lo(music_order+0x1C)($a0)
    j 19f
     addu $s0, $v0, $zero
12:
    lw $a0, 0x0($s3)
    jal BankLoad
     lw $a1, 0x4($s3)
    j 19f
     nop
13:
    lw $a0, 0x0($s3)
    jal SongPlayFromBank
     lw $a1, -0x4($s3)
    lw $a1, 0x24($s3)
    addu $s0, $v0, $zero
14:
    beq $a1, $zero, 19f
     nop
    jal SoundReverbSet
     addu $a0, $s0, $zero
    j 19f
     nop
15:
    lw $a0, 0x0($s1)
    jal SoundVolumeSet
     lw $a1, -0x8($s1)
    j 19f
     nop
16:
    lui $a1, %hi(music_order+0x20)
    lw $a1, %lo(music_order+0x20)($a1)
    jal PlayerStop
     li $a0, 0x3
    j 19f
     nop
17:
    li $a0, 0x2
18:
    jal PlayerCount
     nop
    addu $s0, $v0, $zero
19:
    lui $a0, %hi(music_answers)
    addiu $a0, $a0, %lo(music_answers)
    addu $a1, $s0, $zero
    jal osSendMesg
     li $a2, 0x1
    j 1b
     nop
    lw $ra, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x38
.section .rodata.MusicThreadMain_table, "a", @progbits
MusicThreadMain_table:
    .word 2b
    .word 3b
    .word 4b
    .word 5b
    .word 6b
    .word 7b
    .word 8b
    .word 9b
    .word 10b
    .word 11b
    .word 12b
    .word 13b
    .word 15b
    .word 16b
    .word 17b

# @routine 80057870 MusicStopForGood
# WHAT IT DOES: Fades everything out for good; the main thread does so before a reset.
# HOW: Once only, and only when the thread runs.
# Entry: how slowly. Exit: nothing.
.section .text.MusicStopForGood, "ax", @progbits
.globl MusicStopForGood
MusicStopForGood:
    lui $v0, %hi(music_thread_runs)
    lbu $v0, %lo(music_thread_runs)($v0)
    addiu $sp, $sp, -0x20
    addu $v1, $a0, $zero
    beq $v0, $zero, 1f
     sw $ra, 0x18($sp)
    lui $v0, %hi(music_stopped_for_good)
    lbu $v0, %lo(music_stopped_for_good)($v0)
    bne $v0, $zero, 1f
     addiu $v0, $v0, 0x1
    lui $a0, %hi(music_commands)
    addiu $a0, $a0, %lo(music_commands)
    li $a1, 0xD
    lui $at, %hi(music_stopped_for_good)
    sb $v0, %lo(music_stopped_for_good)($at)
    lui $at, %hi(music_order+0x20)
    sw $v1, %lo(music_order+0x20)($at)
    jal osSendMesg
     li $a2, 0x1
    lui $a0, %hi(music_answers)
    addiu $a0, $a0, %lo(music_answers)
    addiu $a1, $sp, 0x10
    jal osRecvMesg
     li $a2, 0x1
1:
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800578DC MusicStop
# WHAT IT DOES: Stops one sound or song.
# HOW: By its handle.
# Entry: the handle, how slowly it fades. Exit: nothing.
.section .text.MusicStop, "ax", @progbits
.globl MusicStop
MusicStop:
    addiu $sp, $sp, -0x20
    lui $at, %hi(music_order+0x1C)
    sw $a0, %lo(music_order+0x1C)($at)
    lui $a0, %hi(music_commands)
    addiu $a0, $a0, %lo(music_commands)
    lui $at, %hi(music_order+0x20)
    sw $a1, %lo(music_order+0x20)($at)
    li $a1, 0x7
    sw $ra, 0x18($sp)
    jal osSendMesg
     li $a2, 0x1
    lui $a0, %hi(music_answers)
    addiu $a0, $a0, %lo(music_answers)
    addiu $a1, $sp, 0x10
    jal osRecvMesg
     li $a2, 0x1
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80057928 MusicSetVolume
# WHAT IT DOES: Sets the volume of one sound or song.
# HOW: By its handle.
# Entry: the handle, the volume. Exit: nothing.
.section .text.MusicSetVolume, "ax", @progbits
.globl MusicSetVolume
MusicSetVolume:
    addiu $sp, $sp, -0x20
    lui $at, %hi(music_order+0x1C)
    sw $a0, %lo(music_order+0x1C)($at)
    lui $a0, %hi(music_commands)
    addiu $a0, $a0, %lo(music_commands)
    lui $at, %hi(music_order+0x14)
    sw $a1, %lo(music_order+0x14)($at)
    li $a1, 0xC
    sw $ra, 0x18($sp)
    jal osSendMesg
     li $a2, 0x1
    lui $a0, %hi(music_answers)
    addiu $a0, $a0, %lo(music_answers)
    addiu $a1, $sp, 0x10
    jal osRecvMesg
     li $a2, 0x1
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80057974 MusicStartSong
# WHAT IT DOES: Starts a song.
# HOW: Its bank must be known to the player.
# Entry: the bank, the song, its echo or 0. Exit: its handle, or 0.
.section .text.MusicStartSong, "ax", @progbits
.globl MusicStartSong
MusicStartSong:
    addiu $sp, $sp, -0x20
    lui $at, %hi(music_order+0x4)
    sw $a0, %lo(music_order+0x4)($at)
    lui $a0, %hi(music_commands)
    addiu $a0, $a0, %lo(music_commands)
    lui $at, %hi(music_order)
    sw $a1, %lo(music_order)($at)
    li $a1, 0xB
    lui $at, %hi(music_order+0x28)
    sw $a2, %lo(music_order+0x28)($at)
    sw $ra, 0x18($sp)
    jal osSendMesg
     li $a2, 0x1
    lui $a0, %hi(music_answers)
    addiu $a0, $a0, %lo(music_answers)
    addiu $a1, $sp, 0x10
    jal osRecvMesg
     li $a2, 0x1
    lw $v0, 0x10($sp)
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800579CC MusicStartSongDry
# WHAT IT DOES: Starts a song without an echo. Nothing is known to call it.
# HOW: As MusicStartSong.
# Entry: the bank, the song. Exit: its handle, or 0.
.section .text.MusicStartSongDry, "ax", @progbits
.globl MusicStartSongDry
MusicStartSongDry:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal MusicStartSong
     addu $a2, $zero, $zero
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800579E8 MusicSetBank
# WHAT IT DOES: Tells the player about a bank that was loaded.
# HOW: It makes its places in the cartridge into places in memory.
# Entry: the bank, where its waves lie in the cartridge. Exit: nothing.
.section .text.MusicSetBank, "ax", @progbits
.globl MusicSetBank
MusicSetBank:
    addiu $sp, $sp, -0x20
    lui $at, %hi(music_order+0x4)
    sw $a0, %lo(music_order+0x4)($at)
    lui $a0, %hi(music_commands)
    addiu $a0, $a0, %lo(music_commands)
    lui $at, %hi(music_order+0x8)
    sw $a1, %lo(music_order+0x8)($at)
    li $a1, 0xA
    sw $ra, 0x18($sp)
    jal osSendMesg
     li $a2, 0x1
    lui $a0, %hi(music_answers)
    addiu $a0, $a0, %lo(music_answers)
    addiu $a1, $sp, 0x10
    jal osRecvMesg
     li $a2, 0x1
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80057A34 MusicIsPlaying
# WHAT IT DOES: Asks whether a sound or song still plays.
# HOW: By its handle.
# Entry: the handle. Exit: on how many channels, 0 when it has ended.
.section .text.MusicIsPlaying, "ax", @progbits
.globl MusicIsPlaying
MusicIsPlaying:
    addiu $sp, $sp, -0x20
    lui $at, %hi(music_order+0x1C)
    sw $a0, %lo(music_order+0x1C)($at)
    lui $a0, %hi(music_commands)
    addiu $a0, $a0, %lo(music_commands)
    li $a1, 0x9
    sw $ra, 0x18($sp)
    jal osSendMesg
     li $a2, 0x1
    lui $a0, %hi(music_answers)
    addiu $a0, $a0, %lo(music_answers)
    addiu $a1, $sp, 0x10
    jal osRecvMesg
     li $a2, 0x1
    lw $v0, 0x10($sp)
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80057A7C MusicCountSounds
# WHAT IT DOES: Asks whether any sound still plays.
# HOW: Songs do not count.
# Entry: nothing. Exit: on how many channels.
.section .text.MusicCountSounds, "ax", @progbits
.globl MusicCountSounds
MusicCountSounds:
    addiu $sp, $sp, -0x20
    lui $a0, %hi(music_commands)
    addiu $a0, $a0, %lo(music_commands)
    li $a1, 0x8
    sw $ra, 0x18($sp)
    jal osSendMesg
     li $a2, 0x1
    lui $a0, %hi(music_answers)
    addiu $a0, $a0, %lo(music_answers)
    addiu $a1, $sp, 0x10
    jal osRecvMesg
     li $a2, 0x1
    lw $v0, 0x10($sp)
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80057ABC MusicStopChannel
# WHAT IT DOES: Stops what plays on a channel.
# HOW: By the handle kept for it.
# Entry: the channel, how slowly it fades. Exit: nothing.
.section .text.MusicStopChannel, "ax", @progbits
.globl MusicStopChannel
MusicStopChannel:
    lui $v0, %hi(sound_state)
    lw $v0, %lo(sound_state)($v0)
    addiu $sp, $sp, -0x20
    sll $a0, $a0, 2
    sw $ra, 0x18($sp)
    addu $a0, $a0, $v0
    lw $v0, 0x24($a0)
    li $a2, 0x1
    lui $a0, %hi(music_commands)
    addiu $a0, $a0, %lo(music_commands)
    lui $at, %hi(music_order+0x20)
    sw $a1, %lo(music_order+0x20)($at)
    lui $at, %hi(music_order+0x1C)
    sw $v0, %lo(music_order+0x1C)($at)
    jal osSendMesg
     li $a1, 0x7
    lui $a0, %hi(music_answers)
    addiu $a0, $a0, %lo(music_answers)
    addiu $a1, $sp, 0x10
    jal osRecvMesg
     li $a2, 0x1
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80057B1C MusicStopSounds
# WHAT IT DOES: Stops all sounds, but not the song.
# HOW: Forgets this frame's requests and ears too.
# Entry: how slowly they fade. Exit: nothing.
.section .text.MusicStopSounds, "ax", @progbits
.globl MusicStopSounds
MusicStopSounds:
    addiu $sp, $sp, -0x20
    lui $at, %hi(music_order+0x20)
    sw $a0, %lo(music_order+0x20)($at)
    lui $a0, %hi(music_commands)
    addiu $a0, $a0, %lo(music_commands)
    li $a1, 0x6
    sw $ra, 0x18($sp)
    jal osSendMesg
     li $a2, 0x1
    lui $a0, %hi(music_answers)
    addiu $a0, $a0, %lo(music_answers)
    addiu $a1, $sp, 0x10
    jal osRecvMesg
     li $a2, 0x1
    lui $v0, %hi(sound_state)
    lw $v0, %lo(sound_state)($v0)
    sw $zero, 0x84($v0)
    lw $ra, 0x18($sp)
    sw $zero, 0x408($v0)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80057B70 ChannelKeepPitched
# WHAT IT DOES: Keeps a sound with a pitch going on a channel.
# HOW: A sound that is there already is only changed; another is stopped and this one started. At volume 0 the channel falls silent.
# Entry: the sound, its volume, pan, pitch and priority, the channel, its echo or 0. Exit: nothing.
.section .text.ChannelKeepPitched, "ax", @progbits
.globl ChannelKeepPitched
ChannelKeepPitched:
    addiu $sp, $sp, -0x28
    sw $s1, 0x1C($sp)
    lw $s1, 0x3C($sp)
    mtc1 $a3, $f0
    lui $a3, %hi(sound_state)
    lw $a3, %lo(sound_state)($a3)
    lw $v1, 0x38($sp)
    lw $t0, 0x40($sp)
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x24($sp)
    sw $s2, 0x20($sp)
    sll $s2, $s1, 2
    addu $a0, $s2, $a3
    lw $v0, 0x24($a0)
    lui $at, %hi(music_order+0x1C)
    sw $v0, %lo(music_order+0x1C)($at)
    blezl $a1, 3f
     li $a1, 0x3
    lui $at, %hi(music_order+0x18)
    sw $a2, %lo(music_order+0x18)($at)
    lui $at, %hi(music_order+0x14)
    sw $a1, %lo(music_order+0x14)($at)
    lui $at, %hi(music_order+0x24)
    swc1 $f0, %lo(music_order+0x24)($at)
    lui $at, %hi(music_order+0x28)
    sw $t0, %lo(music_order+0x28)($at)
    lw $v0, 0x24($a0)
    beq $v0, $zero, 1f
     sll $v0, $s1, 1
    addu $v0, $v0, $a3
    lh $v0, 0x64($v0)
    beq $v0, $s0, 2f
     nop
1:
    lui $a0, %hi(music_commands)
    addiu $a0, $a0, %lo(music_commands)
    li $a1, 0x4
    lui $at, %hi(music_order+0xC)
    sw $s0, %lo(music_order+0xC)($at)
    lw $v0, 0x20($a3)
    sll $v1, $v1, 24
    addu $v0, $v0, $v1
    lui $at, %hi(music_order+0x10)
    sw $v0, %lo(music_order+0x10)($at)
    jal osSendMesg
     li $a2, 0x1
    lui $a0, %hi(music_answers)
    addiu $a0, $a0, %lo(music_answers)
    addiu $a1, $sp, 0x10
    jal osRecvMesg
     li $a2, 0x1
    lui $a0, %hi(sound_state)
    lw $a0, %lo(sound_state)($a0)
    lw $v1, 0x10($sp)
    addu $v0, $s2, $a0
    sw $v1, 0x24($v0)
    sll $v0, $s1, 1
    addu $v0, $v0, $a0
    jal SoundCountStarted
     sh $s0, 0x64($v0)
    j 5f
     nop
2:
    lui $a0, %hi(music_commands)
    addiu $a0, $a0, %lo(music_commands)
    j 4f
     li $a1, 0x5
3:
    lui $a0, %hi(music_commands)
    addiu $a0, $a0, %lo(music_commands)
4:
    jal osSendMesg
     li $a2, 0x1
    lui $a0, %hi(music_answers)
    addiu $a0, $a0, %lo(music_answers)
    addiu $a1, $sp, 0x10
    jal osRecvMesg
     li $a2, 0x1
5:
    lw $ra, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80057CB4 ChannelKeepPitchedEcho
# WHAT IT DOES: Keeps a sound with a pitch going on a channel, with some echo. Nothing is known to call it.
# HOW: As ChannelKeepPitched, echo 12.
# Entry: as there, without the echo. Exit: nothing.
.section .text.ChannelKeepPitchedEcho, "ax", @progbits
.globl ChannelKeepPitchedEcho
ChannelKeepPitchedEcho:
    addiu $sp, $sp, -0x28
    lw $v0, 0x38($sp)
    lw $t0, 0x3C($sp)
    li $v1, 0xC
    sw $ra, 0x20($sp)
    sw $v1, 0x18($sp)
    sw $v0, 0x10($sp)
    jal ChannelKeepPitched
     sw $t0, 0x14($sp)
    lw $ra, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80057CE4 ChannelPlay
# WHAT IT DOES: Plays a sound on a channel, in place of what plays there.
# HOW: At volume 0 the channel only falls silent.
# Entry: the sound, its volume, pan and priority, the channel, its echo or 0. Exit: nothing.
.section .text.ChannelPlay, "ax", @progbits
.globl ChannelPlay
ChannelPlay:
    addiu $sp, $sp, -0x28
    sw $s2, 0x20($sp)
    lw $s2, 0x38($sp)
    lui $t1, %hi(sound_state)
    lw $t1, %lo(sound_state)($t1)
    lw $v1, 0x3C($sp)
    sw $ra, 0x24($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    sll $s0, $s2, 2
    addu $v0, $s0, $t1
    lw $v0, 0x24($v0)
    addu $t0, $a1, $zero
    lui $at, %hi(music_order+0x1C)
    sw $v0, %lo(music_order+0x1C)($at)
    blez $t0, 1f
     addu $s1, $a0, $zero
    lui $a0, %hi(music_commands)
    addiu $a0, $a0, %lo(music_commands)
    li $a1, 0x2
    lui $at, %hi(music_order+0xC)
    sw $s1, %lo(music_order+0xC)($at)
    lui $at, %hi(music_order+0x14)
    sw $t0, %lo(music_order+0x14)($at)
    lui $at, %hi(music_order+0x18)
    sw $a2, %lo(music_order+0x18)($at)
    lui $at, %hi(music_order+0x28)
    sw $v1, %lo(music_order+0x28)($at)
    lw $v0, 0x20($t1)
    sll $v1, $a3, 24
    addu $v0, $v0, $v1
    lui $at, %hi(music_order+0x10)
    sw $v0, %lo(music_order+0x10)($at)
    jal osSendMesg
     li $a2, 0x1
    lui $a0, %hi(music_answers)
    addiu $a0, $a0, %lo(music_answers)
    addiu $a1, $sp, 0x10
    jal osRecvMesg
     li $a2, 0x1
    lui $a0, %hi(sound_state)
    lw $a0, %lo(sound_state)($a0)
    lw $v1, 0x10($sp)
    addu $v0, $s0, $a0
    sw $v1, 0x24($v0)
    sll $v0, $s2, 1
    addu $v0, $v0, $a0
    jal SoundCountStarted
     sh $s1, 0x64($v0)
    j 2f
     nop
1:
    lui $a0, %hi(music_commands)
    addiu $a0, $a0, %lo(music_commands)
    li $a1, 0x3
    jal osSendMesg
     li $a2, 0x1
    lui $a0, %hi(music_answers)
    addiu $a0, $a0, %lo(music_answers)
    addiu $a1, $sp, 0x10
    jal osRecvMesg
     li $a2, 0x1
2:
    lw $ra, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80057DF0 ChannelPlayEcho
# WHAT IT DOES: Plays a sound on a channel with some echo.
# HOW: As ChannelPlay, echo 12.
# Entry: as there, without the echo. Exit: nothing.
.section .text.ChannelPlayEcho, "ax", @progbits
.globl ChannelPlayEcho
ChannelPlayEcho:
    addiu $sp, $sp, -0x20
    lw $v1, 0x30($sp)
    li $v0, 0xC
    sw $ra, 0x18($sp)
    sw $v0, 0x14($sp)
    jal ChannelPlay
     sw $v1, 0x10($sp)
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80057E18 ChannelPlayMiddle
# WHAT IT DOES: Plays a sound on a channel, from the middle.
# HOW: At volume 0 the channel only falls silent.
# Entry: the sound, its volume and priority, the channel, its echo or 0. Exit: nothing.
.section .text.ChannelPlayMiddle, "ax", @progbits
.globl ChannelPlayMiddle
ChannelPlayMiddle:
    addiu $sp, $sp, -0x28
    sw $s1, 0x1C($sp)
    addu $s1, $a3, $zero
    lui $v1, %hi(sound_state)
    lw $v1, %lo(sound_state)($v1)
    lw $a3, 0x38($sp)
    sw $s0, 0x18($sp)
    sll $s0, $s1, 2
    sw $ra, 0x24($sp)
    sw $s2, 0x20($sp)
    addu $v0, $s0, $v1
    lw $v0, 0x24($v0)
    addu $s2, $a0, $zero
    lui $at, %hi(music_order+0x1C)
    sw $v0, %lo(music_order+0x1C)($at)
    blez $a1, 1f
     addu $t0, $a2, $zero
    lui $a0, %hi(music_commands)
    addiu $a0, $a0, %lo(music_commands)
    li $v0, 0x80
    lui $at, %hi(music_order+0xC)
    sw $s2, %lo(music_order+0xC)($at)
    lui $at, %hi(music_order+0x14)
    sw $a1, %lo(music_order+0x14)($at)
    lui $at, %hi(music_order+0x18)
    sw $v0, %lo(music_order+0x18)($at)
    lw $v1, 0x20($v1)
    li $a1, 0x2
    sll $v0, $t0, 24
    lui $at, %hi(music_order+0x28)
    sw $a3, %lo(music_order+0x28)($at)
    addu $v1, $v1, $v0
    lui $at, %hi(music_order+0x10)
    sw $v1, %lo(music_order+0x10)($at)
    jal osSendMesg
     li $a2, 0x1
    lui $a0, %hi(music_answers)
    addiu $a0, $a0, %lo(music_answers)
    addiu $a1, $sp, 0x10
    jal osRecvMesg
     li $a2, 0x1
    lui $a0, %hi(sound_state)
    lw $a0, %lo(sound_state)($a0)
    lw $v1, 0x10($sp)
    addu $v0, $s0, $a0
    sw $v1, 0x24($v0)
    sll $v0, $s1, 1
    addu $v0, $v0, $a0
    jal SoundCountStarted
     sh $s2, 0x64($v0)
    j 2f
     nop
1:
    lui $a0, %hi(music_commands)
    addiu $a0, $a0, %lo(music_commands)
    li $a1, 0x3
    jal osSendMesg
     li $a2, 0x1
    lui $a0, %hi(music_answers)
    addiu $a0, $a0, %lo(music_answers)
    addiu $a1, $sp, 0x10
    jal osRecvMesg
     li $a2, 0x1
2:
    lw $ra, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80057F28 ChannelPlayMiddleEcho
# WHAT IT DOES: Plays a sound on a channel, from the middle, with some echo. Nothing is known to call it.
# HOW: As ChannelPlayMiddle, echo 12.
# Entry: as there, without the echo. Exit: nothing.
.section .text.ChannelPlayMiddleEcho, "ax", @progbits
.globl ChannelPlayMiddleEcho
ChannelPlayMiddleEcho:
    addiu $sp, $sp, -0x20
    li $v0, 0xC
    sw $ra, 0x18($sp)
    jal ChannelPlayMiddle
     sw $v0, 0x10($sp)
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80057F48 ChannelPlayMiddleLow
# WHAT IT DOES: Plays a sound on a channel, from the middle, with the least priority.
# HOW: At volume 0 the channel only falls silent.
# Entry: the sound, its volume, the channel, its echo or 0. Exit: nothing.
.section .text.ChannelPlayMiddleLow, "ax", @progbits
.globl ChannelPlayMiddleLow
ChannelPlayMiddleLow:
    lui $v1, %hi(sound_state)
    lw $v1, %lo(sound_state)($v1)
    addiu $sp, $sp, -0x28
    sw $s1, 0x1C($sp)
    addu $s1, $a2, $zero
    sw $s0, 0x18($sp)
    sll $s0, $s1, 2
    sw $ra, 0x24($sp)
    sw $s2, 0x20($sp)
    addu $v0, $s0, $v1
    lw $v0, 0x24($v0)
    lui $at, %hi(music_order+0x1C)
    sw $v0, %lo(music_order+0x1C)($at)
    blez $a1, 1f
     addu $s2, $a0, $zero
    lui $a0, %hi(music_commands)
    addiu $a0, $a0, %lo(music_commands)
    li $v0, 0x80
    lui $at, %hi(music_order+0xC)
    sw $s2, %lo(music_order+0xC)($at)
    lui $at, %hi(music_order+0x14)
    sw $a1, %lo(music_order+0x14)($at)
    lui $at, %hi(music_order+0x18)
    sw $v0, %lo(music_order+0x18)($at)
    lw $v0, 0x20($v1)
    li $a1, 0x2
    lui $at, %hi(music_order+0x28)
    sw $a3, %lo(music_order+0x28)($at)
    lui $at, %hi(music_order+0x10)
    sw $v0, %lo(music_order+0x10)($at)
    jal osSendMesg
     li $a2, 0x1
    lui $a0, %hi(music_answers)
    addiu $a0, $a0, %lo(music_answers)
    addiu $a1, $sp, 0x10
    jal osRecvMesg
     li $a2, 0x1
    lui $a0, %hi(sound_state)
    lw $a0, %lo(sound_state)($a0)
    lw $v1, 0x10($sp)
    addu $v0, $s0, $a0
    sw $v1, 0x24($v0)
    sll $v0, $s1, 1
    addu $v0, $v0, $a0
    jal SoundCountStarted
     sh $s2, 0x64($v0)
    j 2f
     nop
1:
    lui $a0, %hi(music_commands)
    addiu $a0, $a0, %lo(music_commands)
    li $a1, 0x3
    jal osSendMesg
     li $a2, 0x1
    lui $a0, %hi(music_answers)
    addiu $a0, $a0, %lo(music_answers)
    addiu $a1, $sp, 0x10
    jal osRecvMesg
     li $a2, 0x1
2:
    lw $ra, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80058048 ChannelPlayMiddleLowEcho
# WHAT IT DOES: Plays a sound on a channel, from the middle, with the least priority, with some echo. Nothing is known to call it.
# HOW: As ChannelPlayMiddleLow, echo 12.
# Entry: as there, without the echo. Exit: nothing.
.section .text.ChannelPlayMiddleLowEcho, "ax", @progbits
.globl ChannelPlayMiddleLowEcho
ChannelPlayMiddleLowEcho:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal ChannelPlayMiddleLow
     li $a3, 0xC
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80058064 ChannelPlayFull
# WHAT IT DOES: Plays a sound on a channel at full volume, from the middle.
# HOW: In place of what plays there.
# Entry: the sound, its priority, the channel, its echo or 0. Exit: nothing.
.section .text.ChannelPlayFull, "ax", @progbits
.globl ChannelPlayFull
ChannelPlayFull:
    addiu $sp, $sp, -0x28
    sw $s2, 0x20($sp)
    addu $s2, $a0, $zero
    lui $v1, %hi(sound_state)
    lw $v1, %lo(sound_state)($v1)
    li $v0, 0x80
    lui $a0, %hi(music_commands)
    addiu $a0, $a0, %lo(music_commands)
    sll $a1, $a1, 24
    sw $s0, 0x18($sp)
    addu $s0, $a2, $zero
    sw $ra, 0x24($sp)
    sw $s1, 0x1C($sp)
    lui $at, %hi(music_order+0xC)
    sw $s2, %lo(music_order+0xC)($at)
    lui $at, %hi(music_order+0x14)
    sw $v0, %lo(music_order+0x14)($at)
    lui $at, %hi(music_order+0x18)
    sw $v0, %lo(music_order+0x18)($at)
    lw $v0, 0x20($v1)
    sll $s1, $s0, 2
    addu $v1, $s1, $v1
    addu $v0, $v0, $a1
    lui $at, %hi(music_order+0x10)
    sw $v0, %lo(music_order+0x10)($at)
    lw $v0, 0x24($v1)
    li $a2, 0x1
    lui $at, %hi(music_order+0x28)
    sw $a3, %lo(music_order+0x28)($at)
    lui $at, %hi(music_order+0x1C)
    sw $v0, %lo(music_order+0x1C)($at)
    jal osSendMesg
     li $a1, 0x2
    lui $a0, %hi(music_answers)
    addiu $a0, $a0, %lo(music_answers)
    addiu $a1, $sp, 0x10
    jal osRecvMesg
     li $a2, 0x1
    lui $v1, %hi(sound_state)
    lw $v1, %lo(sound_state)($v1)
    lw $v0, 0x10($sp)
    sll $s0, $s0, 1
    addu $s1, $s1, $v1
    addu $s0, $s0, $v1
    sw $v0, 0x24($s1)
    jal SoundCountStarted
     sh $s2, 0x64($s0)
    lw $ra, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80058138 ChannelPlayFullEcho
# WHAT IT DOES: Plays a sound on a channel at full volume with some echo. Nothing is known to call it.
# HOW: As ChannelPlayFull, echo 12.
# Entry: as there, without the echo. Exit: nothing.
.section .text.ChannelPlayFullEcho, "ax", @progbits
.globl ChannelPlayFullEcho
ChannelPlayFullEcho:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal ChannelPlayFull
     li $a3, 0xC
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80058154 ChannelPlayFullLow
# WHAT IT DOES: Plays a sound on a channel at full volume, with the least priority.
# HOW: In place of what plays there.
# Entry: the sound, the channel, its echo or 0. Exit: nothing.
.section .text.ChannelPlayFullLow, "ax", @progbits
.globl ChannelPlayFullLow
ChannelPlayFullLow:
    lui $v1, %hi(sound_state)
    lw $v1, %lo(sound_state)($v1)
    addiu $sp, $sp, -0x28
    sw $s2, 0x20($sp)
    addu $s2, $a0, $zero
    sw $s1, 0x1C($sp)
    addu $s1, $a1, $zero
    li $v0, 0x80
    sw $ra, 0x24($sp)
    sw $s0, 0x18($sp)
    lui $at, %hi(music_order+0xC)
    sw $s2, %lo(music_order+0xC)($at)
    lui $at, %hi(music_order+0x14)
    sw $v0, %lo(music_order+0x14)($at)
    lui $at, %hi(music_order+0x18)
    sw $v0, %lo(music_order+0x18)($at)
    lw $v0, 0x20($v1)
    sll $s0, $s1, 2
    addu $v1, $s0, $v1
    lui $at, %hi(music_order+0x10)
    sw $v0, %lo(music_order+0x10)($at)
    lw $v0, 0x24($v1)
    lui $a0, %hi(music_commands)
    addiu $a0, $a0, %lo(music_commands)
    li $a1, 0x2
    lui $at, %hi(music_order+0x28)
    sw $a2, %lo(music_order+0x28)($at)
    lui $at, %hi(music_order+0x1C)
    sw $v0, %lo(music_order+0x1C)($at)
    jal osSendMesg
     li $a2, 0x1
    lui $a0, %hi(music_answers)
    addiu $a0, $a0, %lo(music_answers)
    addiu $a1, $sp, 0x10
    jal osRecvMesg
     li $a2, 0x1
    lui $v1, %hi(sound_state)
    lw $v1, %lo(sound_state)($v1)
    lw $v0, 0x10($sp)
    sll $s1, $s1, 1
    addu $s0, $s0, $v1
    addu $s1, $s1, $v1
    sw $v0, 0x24($s0)
    jal SoundCountStarted
     sh $s2, 0x64($s1)
    lw $ra, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80058220 ChannelPlayFullLowEcho
# WHAT IT DOES: Plays a sound on a channel at full volume, with the least priority, with some echo.
# HOW: As ChannelPlayFullLow, echo 12.
# Entry: as there, without the echo. Exit: nothing.
.section .text.ChannelPlayFullLowEcho, "ax", @progbits
.globl ChannelPlayFullLowEcho
ChannelPlayFullLowEcho:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal ChannelPlayFullLow
     li $a2, 0xC
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8005823C SoundOnceMiddle
# WHAT IT DOES: Plays a sound once, from the middle.
# HOW: Started and forgotten.
# Entry: the sound, its volume, its priority, its echo or 0. Exit: nothing.
.section .text.SoundOnceMiddle, "ax", @progbits
.globl SoundOnceMiddle
SoundOnceMiddle:
    lui $v1, %hi(sound_state)
    lw $v1, %lo(sound_state)($v1)
    addiu $sp, $sp, -0x20
    lui $at, %hi(music_order+0xC)
    sw $a0, %lo(music_order+0xC)($at)
    lui $a0, %hi(music_commands)
    addiu $a0, $a0, %lo(music_commands)
    lui $at, %hi(music_order+0x14)
    sw $a1, %lo(music_order+0x14)($at)
    li $a1, 0x1
    li $v0, 0x80
    sw $ra, 0x18($sp)
    lui $at, %hi(music_order+0x18)
    sw $v0, %lo(music_order+0x18)($at)
    lw $v0, 0x20($v1)
    sll $v1, $a2, 24
    lui $at, %hi(music_order+0x28)
    sw $a3, %lo(music_order+0x28)($at)
    addu $v0, $v0, $v1
    lui $at, %hi(music_order+0x10)
    sw $v0, %lo(music_order+0x10)($at)
    jal osSendMesg
     li $a2, 0x1
    lui $a0, %hi(music_answers)
    addiu $a0, $a0, %lo(music_answers)
    addiu $a1, $sp, 0x10
    jal osRecvMesg
     li $a2, 0x1
    jal SoundCountStarted
     nop
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800582C0 SoundOnceMiddleEcho
# WHAT IT DOES: Plays a sound once, from the middle, with some echo. Nothing is known to call it.
# HOW: As SoundOnceMiddle, echo 12.
# Entry: as there, without the echo. Exit: nothing.
.section .text.SoundOnceMiddleEcho, "ax", @progbits
.globl SoundOnceMiddleEcho
SoundOnceMiddleEcho:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SoundOnceMiddle
     li $a3, 0xC
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800582DC SoundOnce
# WHAT IT DOES: Plays a sound once.
# HOW: Started and forgotten.
# Entry: the sound, its volume, pan and priority, its echo or 0. Exit: nothing.
.section .text.SoundOnce, "ax", @progbits
.globl SoundOnce
SoundOnce:
    addiu $sp, $sp, -0x20
    lw $v1, 0x30($sp)
    lui $v0, %hi(sound_state)
    lw $v0, %lo(sound_state)($v0)
    lui $at, %hi(music_order+0xC)
    sw $a0, %lo(music_order+0xC)($at)
    lui $a0, %hi(music_commands)
    addiu $a0, $a0, %lo(music_commands)
    lui $at, %hi(music_order+0x14)
    sw $a1, %lo(music_order+0x14)($at)
    li $a1, 0x1
    sw $ra, 0x18($sp)
    lui $at, %hi(music_order+0x18)
    sw $a2, %lo(music_order+0x18)($at)
    lw $v0, 0x20($v0)
    sll $a3, $a3, 24
    lui $at, %hi(music_order+0x28)
    sw $v1, %lo(music_order+0x28)($at)
    addu $v0, $v0, $a3
    lui $at, %hi(music_order+0x10)
    sw $v0, %lo(music_order+0x10)($at)
    jal osSendMesg
     li $a2, 0x1
    lui $a0, %hi(music_answers)
    addiu $a0, $a0, %lo(music_answers)
    addiu $a1, $sp, 0x10
    jal osRecvMesg
     li $a2, 0x1
    jal SoundCountStarted
     nop
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80058360 SoundOnceEcho
# WHAT IT DOES: Plays a sound once with some echo.
# HOW: As SoundOnce, echo 12.
# Entry: as there, without the echo. Exit: nothing.
.section .text.SoundOnceEcho, "ax", @progbits
.globl SoundOnceEcho
SoundOnceEcho:
    addiu $sp, $sp, -0x20
    li $v0, 0xC
    sw $ra, 0x18($sp)
    jal SoundOnce
     sw $v0, 0x10($sp)
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80058380 SoundOnceLow
# WHAT IT DOES: Plays a sound once with the least priority.
# HOW: Started and forgotten.
# Entry: the sound, its volume and pan, its echo or 0. Exit: nothing.
.section .text.SoundOnceLow, "ax", @progbits
.globl SoundOnceLow
SoundOnceLow:
    lui $v0, %hi(sound_state)
    lw $v0, %lo(sound_state)($v0)
    addiu $sp, $sp, -0x20
    lui $at, %hi(music_order+0xC)
    sw $a0, %lo(music_order+0xC)($at)
    lui $a0, %hi(music_commands)
    addiu $a0, $a0, %lo(music_commands)
    sw $ra, 0x18($sp)
    lui $at, %hi(music_order+0x14)
    sw $a1, %lo(music_order+0x14)($at)
    lui $at, %hi(music_order+0x18)
    sw $a2, %lo(music_order+0x18)($at)
    lw $v0, 0x20($v0)
    li $a1, 0x1
    lui $at, %hi(music_order+0x28)
    sw $a3, %lo(music_order+0x28)($at)
    lui $at, %hi(music_order+0x10)
    sw $v0, %lo(music_order+0x10)($at)
    jal osSendMesg
     li $a2, 0x1
    lui $a0, %hi(music_answers)
    addiu $a0, $a0, %lo(music_answers)
    addiu $a1, $sp, 0x10
    jal osRecvMesg
     li $a2, 0x1
    jal SoundCountStarted
     nop
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800583F8 SoundOnceLowEcho
# WHAT IT DOES: Plays a sound once with the least priority, with some echo. Nothing is known to call it.
# HOW: As SoundOnceLow, echo 12.
# Entry: as there, without the echo. Exit: nothing.
.section .text.SoundOnceLowEcho, "ax", @progbits
.globl SoundOnceLowEcho
SoundOnceLowEcho:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SoundOnceLow
     li $a3, 0xC
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80058414 SoundOnceMiddleLow
# WHAT IT DOES: Plays a sound once from the middle, with the least priority.
# HOW: Started and forgotten.
# Entry: the sound, its volume, its echo or 0. Exit: nothing.
.section .text.SoundOnceMiddleLow, "ax", @progbits
.globl SoundOnceMiddleLow
SoundOnceMiddleLow:
    lui $v0, %hi(sound_state)
    lw $v0, %lo(sound_state)($v0)
    addiu $sp, $sp, -0x20
    li $v1, 0x80
    sw $ra, 0x18($sp)
    lui $at, %hi(music_order+0xC)
    sw $a0, %lo(music_order+0xC)($at)
    lui $at, %hi(music_order+0x14)
    sw $a1, %lo(music_order+0x14)($at)
    lui $at, %hi(music_order+0x18)
    sw $v1, %lo(music_order+0x18)($at)
    lw $v0, 0x20($v0)
    lui $a0, %hi(music_commands)
    addiu $a0, $a0, %lo(music_commands)
    li $a1, 0x1
    lui $at, %hi(music_order+0x28)
    sw $a2, %lo(music_order+0x28)($at)
    lui $at, %hi(music_order+0x10)
    sw $v0, %lo(music_order+0x10)($at)
    jal osSendMesg
     li $a2, 0x1
    lui $a0, %hi(music_answers)
    addiu $a0, $a0, %lo(music_answers)
    addiu $a1, $sp, 0x10
    jal osRecvMesg
     li $a2, 0x1
    jal SoundCountStarted
     nop
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80058490 SoundOnceMiddleLowEcho
# WHAT IT DOES: Plays a sound once from the middle, with the least priority, with some echo. Nothing is known to call it.
# HOW: As SoundOnceMiddleLow, echo 12.
# Entry: as there, without the echo. Exit: nothing.
.section .text.SoundOnceMiddleLowEcho, "ax", @progbits
.globl SoundOnceMiddleLowEcho
SoundOnceMiddleLowEcho:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SoundOnceMiddleLow
     li $a2, 0xC
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800584AC SoundOnceFull
# WHAT IT DOES: Plays a sound once at full volume.
# HOW: Started and forgotten.
# Entry: the sound, its priority, its echo or 0. Exit: nothing.
.section .text.SoundOnceFull, "ax", @progbits
.globl SoundOnceFull
SoundOnceFull:
    lui $v1, %hi(sound_state)
    lw $v1, %lo(sound_state)($v1)
    addiu $sp, $sp, -0x20
    lui $at, %hi(music_order+0xC)
    sw $a0, %lo(music_order+0xC)($at)
    lui $a0, %hi(music_commands)
    addiu $a0, $a0, %lo(music_commands)
    li $v0, 0x80
    sw $ra, 0x18($sp)
    lui $at, %hi(music_order+0x14)
    sw $v0, %lo(music_order+0x14)($at)
    lui $at, %hi(music_order+0x18)
    sw $v0, %lo(music_order+0x18)($at)
    lw $v0, 0x20($v1)
    sll $v1, $a1, 24
    li $a1, 0x1
    lui $at, %hi(music_order+0x28)
    sw $a2, %lo(music_order+0x28)($at)
    addu $v0, $v0, $v1
    lui $at, %hi(music_order+0x10)
    sw $v0, %lo(music_order+0x10)($at)
    jal osSendMesg
     li $a2, 0x1
    lui $a0, %hi(music_answers)
    addiu $a0, $a0, %lo(music_answers)
    addiu $a1, $sp, 0x10
    jal osRecvMesg
     li $a2, 0x1
    jal SoundCountStarted
     nop
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80058530 SoundOnceFullEcho
# WHAT IT DOES: Plays a sound once at full volume with some echo.
# HOW: As SoundOnceFull, echo 12.
# Entry: as there, without the echo. Exit: nothing.
.section .text.SoundOnceFullEcho, "ax", @progbits
.globl SoundOnceFullEcho
SoundOnceFullEcho:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SoundOnceFull
     li $a2, 0xC
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8005854C SoundOnceFullLow
# WHAT IT DOES: Plays a sound once at full volume, with the least priority.
# HOW: Started and forgotten.
# Entry: the sound, its echo or 0. Exit: nothing.
.section .text.SoundOnceFullLow, "ax", @progbits
.globl SoundOnceFullLow
SoundOnceFullLow:
    lui $v0, %hi(sound_state)
    lw $v0, %lo(sound_state)($v0)
    addiu $sp, $sp, -0x20
    li $v1, 0x80
    sw $ra, 0x18($sp)
    lui $at, %hi(music_order+0xC)
    sw $a0, %lo(music_order+0xC)($at)
    lui $at, %hi(music_order+0x14)
    sw $v1, %lo(music_order+0x14)($at)
    lui $at, %hi(music_order+0x18)
    sw $v1, %lo(music_order+0x18)($at)
    lw $v0, 0x20($v0)
    lui $a0, %hi(music_commands)
    addiu $a0, $a0, %lo(music_commands)
    li $a2, 0x1
    lui $at, %hi(music_order+0x28)
    sw $a1, %lo(music_order+0x28)($at)
    lui $at, %hi(music_order+0x10)
    sw $v0, %lo(music_order+0x10)($at)
    jal osSendMesg
     li $a1, 0x1
    lui $a0, %hi(music_answers)
    addiu $a0, $a0, %lo(music_answers)
    addiu $a1, $sp, 0x10
    jal osRecvMesg
     li $a2, 0x1
    jal SoundCountStarted
     nop
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800585C8 SoundOnceFullLowEcho
# WHAT IT DOES: Plays a sound once at full volume, with the least priority, with some echo.
# HOW: As SoundOnceFullLow, echo 12.
# Entry: as there, without the echo. Exit: nothing.
.section .text.SoundOnceFullLowEcho, "ax", @progbits
.globl SoundOnceFullLowEcho
SoundOnceFullLowEcho:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SoundOnceFullLow
     li $a1, 0xC
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800585E4 MusicCountAll
# WHAT IT DOES: Asks whether anything still plays. Nothing is known to call it.
# HOW: Before the thread runs the answer is none.
# Entry: nothing. Exit: on how many channels.
.section .text.MusicCountAll, "ax", @progbits
.globl MusicCountAll
MusicCountAll:
    lui $v0, %hi(music_thread_runs)
    lbu $v0, %lo(music_thread_runs)($v0)
    addiu $sp, $sp, -0x20
    bne $v0, $zero, 1f
     sw $ra, 0x18($sp)
    j 2f
     addu $v0, $zero, $zero
1:
    lui $a0, %hi(music_commands)
    addiu $a0, $a0, %lo(music_commands)
    addu $a1, $zero, $zero
    jal osSendMesg
     li $a2, 0x1
    lui $a0, %hi(music_answers)
    addiu $a0, $a0, %lo(music_answers)
    addiu $a1, $sp, 0x10
    jal osRecvMesg
     li $a2, 0x1
    lw $v0, 0x10($sp)
2:
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80058638 MusicCountSongs
# WHAT IT DOES: Asks whether a song still plays.
# HOW: Before the thread runs the answer is none.
# Entry: nothing. Exit: on how many channels.
.section .text.MusicCountSongs, "ax", @progbits
.globl MusicCountSongs
MusicCountSongs:
    lui $v0, %hi(music_thread_runs)
    lbu $v0, %lo(music_thread_runs)($v0)
    addiu $sp, $sp, -0x20
    bne $v0, $zero, 1f
     sw $ra, 0x18($sp)
    j 2f
     addu $v0, $zero, $zero
1:
    lui $a0, %hi(music_commands)
    addiu $a0, $a0, %lo(music_commands)
    li $a1, 0xE
    jal osSendMesg
     li $a2, 0x1
    lui $a0, %hi(music_answers)
    addiu $a0, $a0, %lo(music_answers)
    addiu $a1, $sp, 0x10
    jal osRecvMesg
     li $a2, 0x1
    lw $v0, 0x10($sp)
2:
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20
