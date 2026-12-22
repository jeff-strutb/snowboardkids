# Sounds that belong to a place. In a race everything asks for its sounds with
# the place they come from; once a frame the scene of the sound works out how
# loud each is heard, from the ears (cameras) of that frame, and has it played.
# With one ear a sound also comes from left or right.

.set noreorder
.set noat
.set nomacro

# @routine 80056080 SoundSceneBegin
# WHAT IT DOES: Begins the scene that makes the sound.
# HOW: Takes its memory, has the bank of waves loaded, and room for a song and a song's own waves.
# Entry: nothing. Exit: nothing.
.section .text.SoundSceneBegin, "ax", @progbits
.globl SoundSceneBegin
SoundSceneBegin:
    addiu $sp, $sp, -0x20
    sw $ra, 0x18($sp)
    jal SceneGetMemory
     li $a0, 0x53C
    lui $a0, 0x6B                        # 0x006B0000
    addiu $a0, $a0, -0x7C10
    lui $a1, 0x6B                        # 0x006B0000
    addiu $a1, $a1, 0x6410
    lui $at, %hi(sound_state)
    sw $v0, %lo(sound_state)($at)
    jal LoadPacked
     ori $a2, $zero, 0xCFD8
    addu $a0, $zero, $zero
    lui $v1, %hi(sound_state)
    lw $v1, %lo(sound_state)($v1)
    ori $a1, $zero, 0x9000
    addiu $a2, $sp, 0x10
    jal BlockGet
     sw $v0, 0x0($v1)
    addu $a0, $zero, $zero
    lui $v1, %hi(sound_state)
    lw $v1, %lo(sound_state)($v1)
    ori $a1, $zero, 0x8000
    addiu $a2, $sp, 0x10
    jal BlockGet
     sw $v0, 0x8($v1)
    lui $v1, %hi(sound_state)
    lw $v1, %lo(sound_state)($v1)
    lui $a0, %hi(SoundSceneSetUp)
    addiu $a0, $a0, %lo(SoundSceneSetUp)
    jal SceneRunStep
     sw $v0, 0x4($v1)
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8005610C SoundSceneSetUp
# WHAT IT DOES: Starts the music player and empties everything here.
# HOW: 24 channels, 22050 samples a second, a heap of its own. Makes the task that looks after the song and the music thread.
# Entry: nothing. Exit: nothing.
.section .text.SoundSceneSetUp, "ax", @progbits
.globl SoundSceneSetUp
SoundSceneSetUp:
    addiu $sp, $sp, -0x78
    li $a0, 0x1
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    addu $a3, $zero, $zero
    sw $ra, 0x70($sp)
    sw $zero, 0x10($sp)
    sw $zero, 0x14($sp)
    sw $zero, 0x18($sp)
    jal SceneMakeTasks
     sw $zero, 0x1C($sp)
    addu $a0, $zero, $zero
    lui $a1, 0x3                         # 0x00037A20
    ori $a1, $a1, 0x7A20
    addiu $a2, $sp, 0x68
    li $v0, 0x18
    sw $v0, 0x24($sp)
    li $v0, 0x5
    sw $zero, 0x20($sp)
    jal BlockGet
     sw $v0, 0x28($sp)
    lui $a0, %hi(sound_state)
    lw $a0, %lo(sound_state)($a0)
    lui $v1, 0x3                         # 0x00037A20
    ori $v1, $v1, 0x7A20
    sw $v0, 0x2C($sp)
    li $v0, 0x40
    sw $v1, 0x30($sp)
    sw $v0, 0x44($sp)
    lw $v1, 0x0($a0)
    lui $v0, 0x6C                        # 0x006C0000
    addiu $v0, $v0, 0x6300
    addiu $a0, $sp, 0x20
    sw $v0, 0x38($sp)
    lui $v0, %hi(sound_effects)
    addiu $v0, $v0, %lo(sound_effects)
    sw $v0, 0x3C($sp)
    lui $v0, %hi(sound_effect_priorities)
    addiu $v0, $v0, %lo(sound_effect_priorities)
    sw $v0, 0x40($sp)
    li $v0, 0x5622
    sw $v0, 0x50($sp)
    li $v0, 0x100
    sw $v0, 0x4C($sp)
    li $v0, 0x1000
    sw $v0, 0x54($sp)
    li $v0, 0x1
    sw $v0, 0x58($sp)
    li $v0, 0x64
    sw $v0, 0x5C($sp)
    li $v0, 0x400
    sw $v0, 0x60($sp)
    jal PlayerStart
     sw $v1, 0x34($sp)
    lui $a0, %hi(SongTaskIdle)
    addiu $a0, $a0, %lo(SongTaskIdle)
    addu $a1, $zero, $zero
    lui $v1, %hi(sound_state)
    lw $v1, %lo(sound_state)($v1)
    addu $a2, $zero, $zero
    li $v0, 0x1
    lui $at, %hi(music_thread_runs)
    sb $v0, %lo(music_thread_runs)($at)
    sb $zero, 0x1D($v1)
    lui $v0, %hi(sound_state)
    lw $v0, %lo(sound_state)($v0)
    li $a3, 0x64
    ori $v1, $zero, 0xFFFF
    sh $v1, 0x10($v0)
    sh $v1, 0x12($v0)
    jal TaskStart
     sh $zero, 0x14($v0)
    lui $v0, %hi(sound_state)
    lw $v0, %lo(sound_state)($v0)
    li $a0, 0xF
    addiu $v1, $v0, 0x3C
    sw $zero, 0x20($v0)
1:
    sw $zero, 0x24($v1)
    addiu $a0, $a0, -0x1
    bgez $a0, 1b
     addiu $v1, $v1, -0x4
    lui $v0, %hi(sound_state)
    lw $v0, %lo(sound_state)($v0)
    li $v1, 0x20
    sw $v1, 0x534($v0)
    li $v1, 0xC80
    sw $zero, 0x84($v0)
    sw $zero, 0x408($v0)
    jal MusicThreadStart
     sw $v1, 0x538($v0)
    lui $a0, %hi(SoundSceneUpdate)
    jal SceneRunStep
     addiu $a0, $a0, %lo(SoundSceneUpdate)
    lw $ra, 0x70($sp)
    jr $ra
     addiu $sp, $sp, 0x78

# @routine 8005628C SoundSceneUpdate
# WHAT IT DOES: Plays the frame's sounds as they are heard from the ears.
# HOW: Forgets the channels that have fallen silent. One ear: the volume falls from near to far, and the angle of the place seen from the ear gives the pan, before and behind alike. Several: the nearest ear counts and the sound comes from the middle. A sound that goes on is told to stop when it is too far to be heard, but only with one ear.
# Entry: nothing. Exit: nothing; the requests and ears are used up.
.section .text.SoundSceneUpdate, "ax", @progbits
.globl SoundSceneUpdate
SoundSceneUpdate:
    addiu $sp, $sp, -0x90
    sw $ra, 0x88($sp)
    sw $s5, 0x84($sp)
    sw $s4, 0x80($sp)
    sw $s3, 0x7C($sp)
    sw $s2, 0x78($sp)
    sw $s1, 0x74($sp)
    jal MusicCountSounds
     sw $s0, 0x70($sp)
    bne $v0, $zero, 1f
     addu $s3, $zero, $zero
    lui $v0, %hi(sound_state)
    lw $v0, %lo(sound_state)($v0)
    sw $zero, 0x20($v0)
1:
    lui $v0, %hi(sound_state)
    lw $v0, %lo(sound_state)($v0)
    sll $s0, $s3, 2
    addu $v0, $s0, $v0
    lw $a0, 0x24($v0)
    beq $a0, $zero, 2f
     addiu $s3, $s3, 0x1
    jal MusicIsPlaying
     nop
    bne $v0, $zero, 2f
     nop
    lui $v0, %hi(sound_state)
    lw $v0, %lo(sound_state)($v0)
    addu $v0, $s0, $v0
    sw $zero, 0x24($v0)
2:
    slti $v0, $s3, 0x10
    bne $v0, $zero, 1b
     li $v0, 0x1
    lui $a1, %hi(sound_state)
    lw $a1, %lo(sound_state)($a1)
    lw $v1, 0x408($a1)
    bne $v1, $v0, 20f
     nop
    lw $v0, 0x84($a1)
    blez $v0, 20f
     addu $s3, $zero, $zero
    lui $s4, 0xF380                      # 0xF3800000
    addu $s2, $zero, $zero
3:
    addu $a0, $a1, $s2
    lw $v1, 0x94($a0)
    lw $v0, 0x420($a1)
    subu $t0, $v1, $v0
    sw $t0, 0x20($sp)
    lw $v1, 0x98($a0)
    lw $v0, 0x424($a1)
    subu $a3, $v1, $v0
    sw $a3, 0x24($sp)
    lw $v1, 0x9C($a0)
    lw $v0, 0x428($a1)
    lui $s1, 0xC80                       # 0x0C800000
    subu $a2, $v1, $v0
    slt $v0, $t0, $s1
    beq $v0, $zero, 4f
     sw $a2, 0x28($sp)
    slt $v0, $s4, $t0
    beq $v0, $zero, 4f
     slt $v0, $a3, $s1
    beq $v0, $zero, 4f
     slt $v0, $s4, $a3
    beq $v0, $zero, 4f
     slt $v0, $a2, $s1
    beq $v0, $zero, 4f
     slt $v0, $s4, $a2
    beq $v0, $zero, 4f
     addu $a0, $t0, $zero
    jal LengthOfLine
     addu $a1, $a3, $zero
    sra $s1, $v0, 16
4:
    lui $a1, %hi(sound_state)
    lw $a1, %lo(sound_state)($a1)
    lw $a0, 0x534($a1)
    slt $v0, $s1, $a0
    beq $v0, $zero, 10f
     nop
    addiu $a0, $sp, 0x20
    addiu $a1, $a1, 0x40C
    jal PointTurnBack
     addiu $a2, $sp, 0x30
    lw $a0, 0x30($sp)
    jal DirectionOfLine
     lw $a1, 0x38($sp)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    subu $s0, $zero, $v0
    addiu $v0, $s0, 0x800
    andi $s0, $v0, 0x1FFF
    slti $v0, $s0, 0x1001
    bnel $v0, $zero, 5f
     sra $a2, $s0, 4
    li $v0, 0x2000
    subu $s0, $v0, $s0
    sra $a2, $s0, 4
5:
    addiu $a2, $a2, -0x80
    mult $a2, $s1
    mflo $v1
    lui $t0, %hi(sound_state)
    lw $t0, %lo(sound_state)($t0)
    lw $v0, 0x534($t0)
    div $zero, $v1, $v0
    bne $v0, $zero, 6f
     nop
    break 7
6:
    li $at, -0x1
    bne $v0, $at, 7f
     lui $at, 0x8000                      # 0x80000000
    bne $v1, $at, 7f
     nop
    break 6
7:
    mflo $a2
    addu $a3, $t0, $s2
    lh $v1, 0x8A($a3)
    bgez $v1, 8f
     addiu $a2, $a2, -0x80
    lh $a0, 0x88($a3)
    lh $a1, 0xA0($a3)
    lw $v0, 0x514($t0)
    j 14f
     lh $a3, 0x8C($a3)
8:
    lh $v0, 0x8E($a3)
    beq $v0, $zero, 9f
     nop
    lh $v0, 0x8C($a3)
    lh $a0, 0x88($a3)
    lh $a1, 0xA0($a3)
    sw $v0, 0x10($sp)
    lh $v0, 0x8A($a3)
    sw $v0, 0x14($sp)
    lw $v0, 0x514($t0)
    sw $v0, 0x18($sp)
    jal ChannelKeepPitched
     lw $a3, 0x90($a3)
    j 19f
     nop
9:
    lh $a0, 0x88($a3)
    lh $a1, 0xA0($a3)
    lh $a3, 0x8C($a3)
    sw $v1, 0x10($sp)
    j 17f
     lw $v0, 0x514($t0)
10:
    lw $a3, 0x538($a1)
    slt $v0, $s1, $a3
    beq $v0, $zero, 19f
     addu $a2, $a1, $s2
    lh $v1, 0xA0($a2)
    subu $s1, $a3, $s1
    mult $v1, $s1
    mflo $v1
    subu $v0, $a3, $a0
    nop
    div $zero, $v1, $v0
    bne $v0, $zero, 11f
     nop
    break 7
11:
    li $at, -0x1
    bne $v0, $at, 12f
     lui $at, 0x8000                      # 0x80000000
    bne $v1, $at, 12f
     nop
    break 6
12:
    mflo $s1
    nop
    nop
    beq $s1, $zero, 18f
     addiu $a0, $sp, 0x20
    addiu $a1, $a1, 0x40C
    jal PointTurnBack
     addiu $a2, $sp, 0x30
    lw $a0, 0x30($sp)
    jal DirectionOfLine
     lw $a1, 0x38($sp)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    subu $s0, $zero, $v0
    addiu $v0, $s0, 0x800
    andi $s0, $v0, 0x1FFF
    slti $v0, $s0, 0x1001
    bne $v0, $zero, 13f
     li $v0, 0x2000
    subu $s0, $v0, $s0
13:
    lui $v1, %hi(sound_state)
    lw $v1, %lo(sound_state)($v1)
    addu $a3, $v1, $s2
    lh $t0, 0x8A($a3)
    bgez $t0, 15f
     sra $a2, $s0, 4
    lh $a0, 0x88($a3)
    lh $a3, 0x8C($a3)
    lw $v0, 0x514($v1)
    addu $a1, $s1, $zero
14:
    jal SoundOnce
     sw $v0, 0x10($sp)
    j 19f
     nop
15:
    lh $v0, 0x8E($a3)
    beq $v0, $zero, 16f
     addu $a1, $s1, $zero
    lh $v0, 0x8C($a3)
    lh $a0, 0x88($a3)
    sw $v0, 0x10($sp)
    lh $v0, 0x8A($a3)
    sw $v0, 0x14($sp)
    lw $v0, 0x514($v1)
    sw $v0, 0x18($sp)
    lw $a3, 0x90($a3)
    jal ChannelKeepPitched
     addu $a1, $s1, $zero
    j 19f
     nop
16:
    lh $a0, 0x88($a3)
    lh $a3, 0x8C($a3)
    sw $t0, 0x10($sp)
    lw $v0, 0x514($v1)
17:
    jal ChannelPlay
     sw $v0, 0x14($sp)
    j 19f
     nop
18:
    lh $v0, 0x8E($a2)
    beq $v0, $zero, 19f
     nop
    lh $a0, 0x8A($a2)
    jal MusicStopChannel
     addu $a1, $zero, $zero
19:
    lui $a1, %hi(sound_state)
    lw $a1, %lo(sound_state)($a1)
    lw $v0, 0x84($a1)
    addiu $s3, $s3, 0x1
    slt $v0, $s3, $v0
    bne $v0, $zero, 3b
     addiu $s2, $s2, 0x1C
20:
    lui $v1, %hi(sound_state)
    lw $v1, %lo(sound_state)($v1)
    lw $v0, 0x408($v1)
    slti $v0, $v0, 0x2
    bne $v0, $zero, 36f
     nop
    lw $v0, 0x84($v1)
    blez $v0, 36f
     addu $s3, $zero, $zero
    addu $s4, $zero, $zero
21:
    lui $s1, 0xC80                       # 0x0C800000
    addu $s0, $zero, $zero
    lw $v0, 0x408($v1)
    addu $a0, $v1, $zero
    blez $v0, 24f
     addu $s2, $zero, $zero
    addu $s5, $s4, $zero
    addu $a1, $a0, $s5
22:
    sll $v1, $s0, 5
    addu $v1, $a0, $v1
    lw $a0, 0x94($a1)
    lw $v0, 0x420($v1)
    subu $a3, $a0, $v0
    sw $a3, 0x20($sp)
    lw $a0, 0x98($a1)
    lw $v0, 0x424($v1)
    subu $a2, $a0, $v0
    sw $a2, 0x24($sp)
    lw $a0, 0x9C($a1)
    lw $v0, 0x428($v1)
    subu $v1, $a0, $v0
    slt $v0, $a3, $s1
    beq $v0, $zero, 23f
     sw $v1, 0x28($sp)
    subu $a0, $zero, $s1
    slt $v0, $a0, $a3
    beq $v0, $zero, 23f
     slt $v0, $a2, $s1
    beq $v0, $zero, 23f
     slt $v0, $a0, $a2
    beq $v0, $zero, 23f
     slt $v0, $v1, $s1
    beq $v0, $zero, 23f
     slt $v0, $a0, $v1
    beq $v0, $zero, 23f
     mult $a3, $a3
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $a2, $a2
    mfhi $t2
    mflo $t3
    nop
    nop
    mult $v1, $v1
    sw $t2, 0x68($sp)
    sw $t3, 0x6C($sp)
    addu $a1, $a1, $t3
    sltu $a2, $a1, $t3
    addu $a0, $a0, $t2
    addu $a0, $a0, $a2
    mfhi $v0
    mflo $v1
    addu $a1, $a1, $v1
    sltu $a2, $a1, $v1
    addu $a0, $a0, $v0
    jal SquareRootLong
     addu $a0, $a0, $a2
    addu $a0, $v0, $zero
    slt $v0, $a0, $s1
    beq $v0, $zero, 23f
     sll $v0, $s0, 2
    lui $v1, %hi(sound_state)
    lw $v1, %lo(sound_state)($v1)
    addu $s1, $a0, $zero
    addu $v0, $v0, $v1
    lw $s2, 0x514($v0)
23:
    lui $a0, %hi(sound_state)
    lw $a0, %lo(sound_state)($a0)
    lw $v0, 0x408($a0)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 22b
     addu $a1, $a0, $s5
24:
    lui $v1, %hi(sound_state)
    lw $v1, %lo(sound_state)($v1)
    lw $a0, 0x534($v1)
    sra $s1, $s1, 16
    slt $v0, $s1, $a0
    beq $v0, $zero, 27f
     nop
    addu $v1, $v1, $s4
    lh $a3, 0x8A($v1)
    bgez $a3, 25f
     nop
    lh $a0, 0x88($v1)
    lh $a1, 0xA0($v1)
    j 30f
     lh $a2, 0x8C($v1)
25:
    lh $v0, 0x8E($v1)
    beq $v0, $zero, 26f
     nop
    lh $v0, 0x8C($v1)
    lh $a0, 0x88($v1)
    lh $a1, 0xA0($v1)
    sw $v0, 0x10($sp)
    lh $v0, 0x8A($v1)
    sw $s2, 0x18($sp)
    sw $v0, 0x14($sp)
    j 32f
     lw $a3, 0x90($v1)
26:
    lh $a0, 0x88($v1)
    lh $a1, 0xA0($v1)
    j 34f
     lh $a2, 0x8C($v1)
27:
    lw $a1, 0x538($v1)
    slt $v0, $s1, $a1
    beq $v0, $zero, 35f
     addu $a2, $v1, $s4
    lh $v1, 0xA0($a2)
    subu $s1, $a1, $s1
    mult $v1, $s1
    mflo $v1
    lh $a3, 0x8A($a2)
    subu $v0, $a1, $a0
    div $zero, $v1, $v0
    bne $v0, $zero, 28f
     nop
    break 7
28:
    li $at, -0x1
    bne $v0, $at, 29f
     lui $at, 0x8000                      # 0x80000000
    bne $v1, $at, 29f
     nop
    break 6
29:
    mflo $s1
    nop
    nop
    bgez $a3, 31f
     addu $a1, $s1, $zero
    lh $a0, 0x88($a2)
    lh $a2, 0x8C($a2)
30:
    jal SoundOnceMiddle
     addu $a3, $s2, $zero
    j 35f
     nop
31:
    lh $v0, 0x8E($a2)
    beql $v0, $zero, 33f
     addu $a1, $s1, $zero
    lh $v0, 0x8C($a2)
    lh $a0, 0x88($a2)
    sw $v0, 0x10($sp)
    lh $v0, 0x8A($a2)
    sw $s2, 0x18($sp)
    sw $v0, 0x14($sp)
    lw $a3, 0x90($a2)
32:
    jal ChannelKeepPitched
     li $a2, 0x80
    j 35f
     nop
33:
    lh $a0, 0x88($a2)
    lh $a2, 0x8C($a2)
34:
    jal ChannelPlayMiddle
     sw $s2, 0x10($sp)
35:
    lui $v1, %hi(sound_state)
    lw $v1, %lo(sound_state)($v1)
    lw $v0, 0x84($v1)
    addiu $s3, $s3, 0x1
    slt $v0, $s3, $v0
    bne $v0, $zero, 21b
     addiu $s4, $s4, 0x1C
36:
    lui $v0, %hi(sound_state)
    lw $v0, %lo(sound_state)($v0)
    sw $zero, 0x84($v0)
    sw $zero, 0x408($v0)
    lw $ra, 0x88($sp)
    lw $s5, 0x84($sp)
    lw $s4, 0x80($sp)
    lw $s3, 0x7C($sp)
    lw $s2, 0x78($sp)
    lw $s1, 0x74($sp)
    lw $s0, 0x70($sp)
    jr $ra
     addiu $sp, $sp, 0x90

# @routine 80056914 SoundAddEar
# WHAT IT DOES: Puts an ear up for this frame, one that has no number.
# HOW: Copies it to the next free place, if there is one.
# Entry: the ear's turn and place. Exit: nothing.
.section .text.SoundAddEar, "ax", @progbits
.globl SoundAddEar
SoundAddEar:
    lui $v1, %hi(sound_state)
    lw $v1, %lo(sound_state)($v1)
    addiu $sp, $sp, -0x18
    addu $a1, $a0, $zero
    sw $ra, 0x10($sp)
    lw $a0, 0x408($v1)
    slti $v0, $a0, 0x8
    beq $v0, $zero, 1f
     addu $v1, $v1, $a0
    li $v0, -0x1
    sb $v0, 0x50C($v1)
    lui $v0, %hi(sound_state)
    lw $v0, %lo(sound_state)($v0)
    lw $a0, 0x408($v0)
    li $a2, 0x20
    sll $a0, $a0, 5
    addu $a0, $a0, $v0
    jal memcpy
     addiu $a0, $a0, 0x40C
    lui $v1, %hi(sound_state)
    lw $v1, %lo(sound_state)($v1)
    lw $v0, 0x408($v1)
    sll $v0, $v0, 2
    addu $v0, $v0, $v1
    sw $zero, 0x514($v0)
    lw $v0, 0x408($v1)
    addiu $v0, $v0, 0x1
    sw $v0, 0x408($v1)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80056990 SoundSetReach
# WHAT IT DOES: Sets how far sounds are heard.
# HOW: Stores both ends of the fall.
# Entry: up to where they have full volume, from where on they are not heard. Exit: nothing.
.section .text.SoundSetReach, "ax", @progbits
.globl SoundSetReach
SoundSetReach:
    lui $v0, %hi(sound_state)
    lw $v0, %lo(sound_state)($v0)
    sw $a1, 0x538($v0)
    jr $ra
     sw $a0, 0x534($v0)

# @routine 800569A4 SoundPutEar
# WHAT IT DOES: Puts an ear up for this frame, or moves it when it is up already.
# HOW: Looks its number up first.
# Entry: the ear's turn and place, its number. Exit: nothing.
.section .text.SoundPutEar, "ax", @progbits
.globl SoundPutEar
SoundPutEar:
    lui $v0, %hi(sound_state)
    lw $v0, %lo(sound_state)($v0)
    addiu $sp, $sp, -0x20
    addu $a2, $a0, $zero
    sw $ra, 0x18($sp)
    lw $v0, 0x408($v0)
    addu $a0, $zero, $zero
    blez $v0, 3f
     addu $a3, $a1, $zero
    sll $v0, $a1, 24
    sra $a1, $v0, 24
1:
    lui $v1, %hi(sound_state)
    lw $v1, %lo(sound_state)($v1)
    addu $v0, $v1, $a0
    lb $v0, 0x50C($v0)
    bnel $v0, $a1, 2f
     addiu $a0, $a0, 0x1
    sll $a0, $a0, 5
    addu $a0, $a0, $v1
    addiu $a0, $a0, 0x40C
    addu $a1, $a2, $zero
    jal memcpy
     li $a2, 0x20
    j 4f
     nop
2:
    lw $v0, 0x408($v1)
    slt $v0, $a0, $v0
    bne $v0, $zero, 1b
     nop
3:
    lui $a0, %hi(sound_state)
    lw $a0, %lo(sound_state)($a0)
    lw $v1, 0x408($a0)
    slti $v0, $v1, 0x8
    beq $v0, $zero, 4f
     addu $v0, $a0, $v1
    sb $a3, 0x50C($v0)
    lui $v0, %hi(sound_state)
    lw $v0, %lo(sound_state)($v0)
    lw $a0, 0x408($v0)
    addu $a1, $a2, $zero
    li $a2, 0x20
    sll $a0, $a0, 5
    addu $a0, $a0, $v0
    jal memcpy
     addiu $a0, $a0, 0x40C
    lui $v1, %hi(sound_state)
    lw $v1, %lo(sound_state)($v1)
    lw $v0, 0x408($v1)
    sll $v0, $v0, 2
    addu $v0, $v0, $v1
    sw $zero, 0x514($v0)
    lw $v0, 0x408($v1)
    addiu $v0, $v0, 0x1
    sw $v0, 0x408($v1)
4:
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80056A88 SoundPutEarWithEcho
# WHAT IT DOES: Puts an ear up for this frame that hears an echo, or moves it.
# HOW: As SoundPutEar; moving it leaves its echo as it was.
# Entry: the ear's turn and place, its echo, its number. Exit: nothing.
.section .text.SoundPutEarWithEcho, "ax", @progbits
.globl SoundPutEarWithEcho
SoundPutEarWithEcho:
    addiu $sp, $sp, -0x20
    lui $v0, %hi(sound_state)
    lw $v0, %lo(sound_state)($v0)
    addu $a3, $a0, $zero
    addu $a0, $zero, $zero
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lw $v0, 0x408($v0)
    addu $s0, $a1, $zero
    blez $v0, 3f
     addu $t0, $a2, $zero
    sll $v0, $a2, 24
    sra $a1, $v0, 24
1:
    lui $v1, %hi(sound_state)
    lw $v1, %lo(sound_state)($v1)
    addu $v0, $v1, $a0
    lb $v0, 0x50C($v0)
    bnel $v0, $a1, 2f
     addiu $a0, $a0, 0x1
    sll $a0, $a0, 5
    addu $a0, $a0, $v1
    addiu $a0, $a0, 0x40C
    addu $a1, $a3, $zero
    jal memcpy
     li $a2, 0x20
    j 4f
     nop
2:
    lw $v0, 0x408($v1)
    slt $v0, $a0, $v0
    bne $v0, $zero, 1b
     nop
3:
    lui $a0, %hi(sound_state)
    lw $a0, %lo(sound_state)($a0)
    lw $v1, 0x408($a0)
    slti $v0, $v1, 0x8
    beq $v0, $zero, 4f
     addu $v0, $a0, $v1
    sb $t0, 0x50C($v0)
    lui $v0, %hi(sound_state)
    lw $v0, %lo(sound_state)($v0)
    lw $a0, 0x408($v0)
    addu $a1, $a3, $zero
    li $a2, 0x20
    sll $a0, $a0, 5
    addu $a0, $a0, $v0
    jal memcpy
     addiu $a0, $a0, 0x40C
    lui $a0, %hi(sound_state)
    lw $a0, %lo(sound_state)($a0)
    lw $v0, 0x408($a0)
    andi $v1, $s0, 0xFF
    sll $v0, $v0, 2
    addu $v0, $v0, $a0
    sw $v1, 0x514($v0)
    lw $v0, 0x408($a0)
    addiu $v0, $v0, 0x1
    sw $v0, 0x408($a0)
4:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80056B7C SoundAt
# WHAT IT DOES: Asks for a sound at a place, once.
# HOW: Fills the next request, if there is room for one more. Priority 4, full volume.
# Entry: the place, the sound. Exit: nothing.
.section .text.SoundAt, "ax", @progbits
.globl SoundAt
SoundAt:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a1, $zero
    lui $a1, %hi(sound_state)
    lw $a1, %lo(sound_state)($a1)
    sw $ra, 0x14($sp)
    lw $v1, 0x84($a1)
    slti $v0, $v1, 0x20
    beq $v0, $zero, 1f
     addu $a2, $a0, $zero
    sll $a0, $v1, 3
    subu $a0, $a0, $v1
    sll $a0, $a0, 2
    addu $a0, $a1, $a0
    addiu $a0, $a0, 0x94
    addu $a1, $a2, $zero
    jal memcpy
     li $a2, 0xC
    lui $a0, %hi(sound_state)
    lw $a0, %lo(sound_state)($a0)
    lw $v1, 0x84($a0)
    sll $v0, $v1, 3
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $a0, $v0
    sh $s0, 0x88($v0)
    lw $v1, 0x84($a0)
    sll $v0, $v1, 3
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $a0, $v0
    li $v1, -0x1
    sh $v1, 0x8A($v0)
    lw $v1, 0x84($a0)
    sll $v0, $v1, 3
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $a0, $v0
    li $v1, 0x4
    sh $v1, 0x8C($v0)
    lw $v1, 0x84($a0)
    sll $v0, $v1, 3
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $a0, $v0
    sh $zero, 0x8E($v0)
    lw $v1, 0x84($a0)
    sll $v0, $v1, 3
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $a0, $v0
    li $v1, 0x80
    sh $v1, 0xA0($v0)
    lw $v0, 0x84($a0)
    addiu $v0, $v0, 0x1
    sw $v0, 0x84($a0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80056C6C SoundAtOnChannel
# WHAT IT DOES: Asks for a sound at a place on a channel of its own. Nothing is known to call it.
# HOW: Fills the next request, if there is room for one more. Priority 4, full volume.
# Entry: the place, the sound, the channel. Exit: nothing.
.section .text.SoundAtOnChannel, "ax", @progbits
.globl SoundAtOnChannel
SoundAtOnChannel:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a1, $zero
    lui $a1, %hi(sound_state)
    lw $a1, %lo(sound_state)($a1)
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    lw $v1, 0x84($a1)
    addu $a3, $a0, $zero
    slti $v0, $v1, 0x20
    beq $v0, $zero, 1f
     addu $s1, $a2, $zero
    sll $a0, $v1, 3
    subu $a0, $a0, $v1
    sll $a0, $a0, 2
    addu $a0, $a1, $a0
    addiu $a0, $a0, 0x94
    addu $a1, $a3, $zero
    jal memcpy
     li $a2, 0xC
    lui $a0, %hi(sound_state)
    lw $a0, %lo(sound_state)($a0)
    lw $v1, 0x84($a0)
    sll $v0, $v1, 3
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $a0, $v0
    sh $s0, 0x88($v0)
    lw $v1, 0x84($a0)
    sll $v0, $v1, 3
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $a0, $v0
    sh $s1, 0x8A($v0)
    lw $v1, 0x84($a0)
    sll $v0, $v1, 3
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $a0, $v0
    li $v1, 0x4
    sh $v1, 0x8C($v0)
    lw $v1, 0x84($a0)
    sll $v0, $v1, 3
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $a0, $v0
    sh $zero, 0x8E($v0)
    lw $v1, 0x84($a0)
    sll $v0, $v1, 3
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $a0, $v0
    li $v1, 0x80
    sh $v1, 0xA0($v0)
    lw $v0, 0x84($a0)
    addiu $v0, $v0, 0x1
    sw $v0, 0x84($a0)
1:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80056D64 SoundAtWithPriority
# WHAT IT DOES: Asks for a sound at a place on a channel, with a priority. The riders' voices come this way.
# HOW: Fills the next request, if there is room for one more.
# Entry: the place, the sound, its priority, the channel. Exit: nothing.
.section .text.SoundAtWithPriority, "ax", @progbits
.globl SoundAtWithPriority
SoundAtWithPriority:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a1, $zero
    lui $a1, %hi(sound_state)
    lw $a1, %lo(sound_state)($a1)
    addu $t0, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    sw $s1, 0x14($sp)
    lw $v1, 0x84($a1)
    addu $s2, $a2, $zero
    slti $v0, $v1, 0x20
    beq $v0, $zero, 1f
     addu $s1, $a3, $zero
    sll $a0, $v1, 3
    subu $a0, $a0, $v1
    sll $a0, $a0, 2
    addu $a0, $a1, $a0
    addiu $a0, $a0, 0x94
    addu $a1, $t0, $zero
    jal memcpy
     li $a2, 0xC
    lui $a0, %hi(sound_state)
    lw $a0, %lo(sound_state)($a0)
    lw $v1, 0x84($a0)
    sll $v0, $v1, 3
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $a0, $v0
    sh $s0, 0x88($v0)
    lw $v1, 0x84($a0)
    sll $v0, $v1, 3
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $a0, $v0
    sh $s1, 0x8A($v0)
    lw $v1, 0x84($a0)
    sll $v0, $v1, 3
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $a0, $v0
    sh $s2, 0x8C($v0)
    lw $v1, 0x84($a0)
    sll $v0, $v1, 3
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $a0, $v0
    sh $zero, 0x8E($v0)
    lw $v1, 0x84($a0)
    sll $v0, $v1, 3
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $a0, $v0
    li $v1, 0x80
    sh $v1, 0xA0($v0)
    lw $v0, 0x84($a0)
    addiu $v0, $v0, 0x1
    sw $v0, 0x84($a0)
1:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80056E64 SoundAtPitched
# WHAT IT DOES: Asks for a sound at a place that goes on, at a pitch. Nothing is known to call it.
# HOW: Fills the next request, if there is room for one more. Full volume.
# Entry: the place, the sound, its pitch, its priority, the channel. Exit: nothing.
.section .text.SoundAtPitched, "ax", @progbits
.globl SoundAtPitched
SoundAtPitched:
    addiu $sp, $sp, -0x28
    sw $s0, 0x10($sp)
    addu $s0, $a1, $zero
    lui $a1, %hi(sound_state)
    lw $a1, %lo(sound_state)($a1)
    sw $s2, 0x18($sp)
    lw $s2, 0x38($sp)
    addu $t0, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s1, 0x14($sp)
    sdc1 $f20, 0x20($sp)
    lw $v1, 0x84($a1)
    mtc1 $a2, $f20
    slti $v0, $v1, 0x20
    beq $v0, $zero, 1f
     addu $s1, $a3, $zero
    sll $a0, $v1, 3
    subu $a0, $a0, $v1
    sll $a0, $a0, 2
    addu $a0, $a1, $a0
    addiu $a0, $a0, 0x94
    addu $a1, $t0, $zero
    jal memcpy
     li $a2, 0xC
    lui $a0, %hi(sound_state)
    lw $a0, %lo(sound_state)($a0)
    lw $v1, 0x84($a0)
    sll $v0, $v1, 3
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $a0, $v0
    sh $s0, 0x88($v0)
    lw $v1, 0x84($a0)
    sll $v0, $v1, 3
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $a0, $v0
    sh $s2, 0x8A($v0)
    lw $v1, 0x84($a0)
    sll $v0, $v1, 3
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $a0, $v0
    sh $s1, 0x8C($v0)
    lw $v1, 0x84($a0)
    sll $v0, $v1, 3
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $a0, $v0
    li $v1, 0x1
    sh $v1, 0x8E($v0)
    lw $v1, 0x84($a0)
    sll $v0, $v1, 3
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $a0, $v0
    swc1 $f20, 0x90($v0)
    lw $v1, 0x84($a0)
    sll $v0, $v1, 3
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $a0, $v0
    li $v1, 0x80
    sh $v1, 0xA0($v0)
    lw $v0, 0x84($a0)
    addiu $v0, $v0, 0x1
    sw $v0, 0x84($a0)
1:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    ldc1 $f20, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80056F8C SoundAtPitchedWithVolume
# WHAT IT DOES: Asks for a sound at a place that goes on, at a pitch and a volume.
# HOW: Fills the next request, if there is room for one more.
# Entry: the place, the sound, its pitch, its priority, the channel, its volume. Exit: nothing.
.section .text.SoundAtPitchedWithVolume, "ax", @progbits
.globl SoundAtPitchedWithVolume
SoundAtPitchedWithVolume:
    addiu $sp, $sp, -0x30
    sw $s0, 0x10($sp)
    addu $s0, $a1, $zero
    lui $a1, %hi(sound_state)
    lw $a1, %lo(sound_state)($a1)
    sw $s2, 0x18($sp)
    lw $s2, 0x40($sp)
    sw $s3, 0x1C($sp)
    lw $s3, 0x44($sp)
    addu $t0, $a0, $zero
    sw $ra, 0x20($sp)
    sw $s1, 0x14($sp)
    sdc1 $f20, 0x28($sp)
    lw $v1, 0x84($a1)
    mtc1 $a2, $f20
    slti $v0, $v1, 0x20
    beq $v0, $zero, 1f
     addu $s1, $a3, $zero
    sll $a0, $v1, 3
    subu $a0, $a0, $v1
    sll $a0, $a0, 2
    addu $a0, $a1, $a0
    addiu $a0, $a0, 0x94
    addu $a1, $t0, $zero
    jal memcpy
     li $a2, 0xC
    lui $a0, %hi(sound_state)
    lw $a0, %lo(sound_state)($a0)
    lw $v1, 0x84($a0)
    sll $v0, $v1, 3
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $a0, $v0
    sh $s0, 0x88($v0)
    lw $v1, 0x84($a0)
    sll $v0, $v1, 3
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $a0, $v0
    sh $s2, 0x8A($v0)
    lw $v1, 0x84($a0)
    sll $v0, $v1, 3
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $a0, $v0
    sh $s1, 0x8C($v0)
    lw $v1, 0x84($a0)
    sll $v0, $v1, 3
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $a0, $v0
    li $v1, 0x1
    sh $v1, 0x8E($v0)
    lw $v1, 0x84($a0)
    sll $v0, $v1, 3
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $a0, $v0
    swc1 $f20, 0x90($v0)
    lw $v1, 0x84($a0)
    sll $v0, $v1, 3
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $a0, $v0
    sh $s3, 0xA0($v0)
    lw $v0, 0x84($a0)
    addiu $v0, $v0, 0x1
    sw $v0, 0x84($a0)
1:
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    ldc1 $f20, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 800570BC SoundCountStarted
# WHAT IT DOES: Counts a sound that was started.
# HOW: The count is added to the priority of the next one, below its top byte.
# Entry: nothing. Exit: nothing.
.section .text.SoundCountStarted, "ax", @progbits
.globl SoundCountStarted
SoundCountStarted:
    lui $v0, %hi(sound_state)
    lw $v0, %lo(sound_state)($v0)
    lw $v1, 0x20($v0)
    lui $a0, 0xFF                        # 0x00FFFFFF
    ori $a0, $a0, 0xFFFF
    addiu $v1, $v1, 0x1
    and $v1, $v1, $a0
    jr $ra
     sw $v1, 0x20($v0)
