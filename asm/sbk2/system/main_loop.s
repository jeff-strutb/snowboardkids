# The game's main thread: it is told of the retraces and of the pictures that
# are done, runs the scenes once for every second retrace and has their picture
# drawn.

.set noreorder
.set noat
.set nomacro

# @routine 8006DA40 MainThread
# WHAT IT DOES: The main thread: sets the game's parts up, then runs the game
#   for ever.
# HOW: Each time it waits for a message and takes all that have come.
#   Pictures that are done free their display list; when no retrace came with
#   them the picture that waits is sent off at once. For a retrace the pads
#   are read, the loading and the scenes run and the picture is built. Once
#   the reset button is pressed the sound fades, no scene runs any more and
#   only the pads' motors are still seen to, so that they stop. The loop
#   never ends: the words after it, a stack frame's end that nothing reaches,
#   are the compiler's.
# Entry: nothing. Exit: never.
.section .text.MainThread, "ax", @progbits
.globl MainThread
MainThread:
    lui $v1, %hi(tv_kind)
    lw $v1, %lo(tv_kind)($v1)
    addiu $sp, $sp, -0x38
    sw $s1, 0x1C($sp)
    addu $s1, $zero, $zero
    li $v0, 0x1
    sw $ra, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s0, 0x18($sp)
    bne $v1, $v0, 1f
     li $a0, 0x1E
    li $a0, 0x2
1:
    jal SchedulerStart
     li $s5, 0x5
    jal PadsInit
     li $s4, 0xA
    jal BlockReset
     li $s3, -0x1
    jal PictureInit
     nop
    jal RomLoadsInit
     nop
    jal SceneListReset
     nop
    lui $s0, %hi(main_queue)
    addiu $s0, $s0, %lo(main_queue)
    addu $a0, $s0, $zero
    lui $a1, %hi(main_messages)
    addiu $a1, $a1, %lo(main_messages)
    jal osCreateMesgQueue
     li $a2, 0x20
    lui $a0, %hi(main_client)
    addiu $a0, $a0, %lo(main_client)
    addu $a1, $s0, $zero
    jal SchedulerAddClient
     li $a2, 0x2
    lui $a0, %hi(FirstSceneStart)
    addiu $a0, $a0, %lo(FirstSceneStart)
    jal SceneStart
     li $a1, 0x64
    lui $a0, %hi(SoundSceneBegin)
    addiu $a0, $a0, %lo(SoundSceneBegin)
    jal SceneStart
     li $a1, 0xFA
2:
    lui $a0, %hi(main_queue)
    addiu $a0, $a0, %lo(main_queue)
    addiu $a1, $sp, 0x10
    jal osRecvMesg
     li $a2, 0x1
    addu $s0, $zero, $zero
3:
    lhu $v1, 0x10($sp)
    beq $v1, $s5, 5f
     slti $v0, $v1, 0x6
    beq $v0, $zero, 4f
     slti $v0, $v1, 0x2
    beq $v0, $zero, 8f
     nop
    bltz $v1, 8f
     nop
    j 7f
     nop
4:
    beql $v1, $s4, 6f
     li $s1, 0x1
    j 8f
     nop
5:
    lw $s2, 0x10($sp)
    j 8f
     li $s0, 0x1
6:
    jal MusicStopForGood
     li $a0, 0x14
    j 8f
     nop
7:
    jal PictureDone
     lhu $a0, 0x10($sp)
    bne $s0, $zero, 8f
     nop
    jal PictureSendWaiting
     nop
8:
    lui $a0, %hi(main_queue)
    addiu $a0, $a0, %lo(main_queue)
    addiu $a1, $sp, 0x10
    jal osRecvMesg
     addu $a2, $zero, $zero
    bne $v0, $s3, 3b
     nop
    beq $s0, $zero, 2b
     nop
    bne $s1, $zero, 9f
     li $v0, 0x1
    jal PadsTakeRead
     nop
    jal PadsAskRead
     nop
    lui $v0, %hi(frame_counter)
    lhu $v0, %lo(frame_counter)($v0)
    addiu $v0, $v0, 0x1
    lui $at, %hi(frame_counter)
    jal BlockSweep
     sh $v0, %lo(frame_counter)($at)
    jal SceneRunAll
     nop
    jal RumbleFrame
     nop
    jal PictureBuild
     andi $a0, $s2, 0xFFFF
    j 2b
     nop
9:
    lui $at, %hi(reset_seen)
    jal RumbleStopAll
     sb $v0, %lo(reset_seen)($at)
    jal RumbleFrame
     nop
    j 2b
     nop
    lw $ra, 0x30($sp)
    lw $s5, 0x2C($sp)
    lw $s4, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x38
