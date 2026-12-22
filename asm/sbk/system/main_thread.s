# The threads the game starts with: the first one, which only starts the
# second; that one, which becomes the idle thread; and the game's own, which
# waits for messages and runs a game frame on every other retrace.

.set noreorder
.set noat
.set nomacro

# @routine 800996A0 MainEntry
# WHAT IT DOES: The first C code of the game: sets the machine up and starts
#   the first thread.
# HOW: The boot code jumps here. Starting the thread never comes back.
# Entry: what the boot code left in a0, handed on to the threads.
#   Exit: nothing.
.section .text.MainEntry, "ax", @progbits
.globl MainEntry
MainEntry:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    jal osInitialize
     sw $a0, 0x20($sp)
    lui $t6, %hi(idle_thread_stack_end)
    addiu $t6, $t6, %lo(idle_thread_stack_end)
    lui $a0, %hi(idle_thread)
    lui $a2, %hi(MainIdleThread)
    lw $a3, 0x20($sp)
    li $t7, 0xA
    sw $t7, 0x14($sp)
    addiu $a2, $a2, %lo(MainIdleThread)
    addiu $a0, $a0, %lo(idle_thread)
    sw $t6, 0x10($sp)
    jal osCreateThread
     li $a1, 0x1
    lui $a0, %hi(idle_thread)
    jal osStartThread
     addiu $a0, $a0, %lo(idle_thread)
    lw $ra, 0x1C($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 800996FC MainIdleThread
# WHAT IT DOES: The first thread: starts the cartridge manager and the game's
#   thread, then idles.
# HOW: Drops itself to the lowest priority and loops for good.
# Entry: arg, handed on. Exit: never.
.section .text.MainIdleThread, "ax", @progbits
.globl MainIdleThread
MainIdleThread:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $a0, 0x20($sp)
    lui $a1, %hi(cart_manager_queue)
    lui $a2, %hi(cart_manager_messages)
    addiu $a2, $a2, %lo(cart_manager_messages)
    addiu $a1, $a1, %lo(cart_manager_queue)
    li $a0, 0x96
    jal osCreatePiManager
     li $a3, 0xC8
    lui $t6, %hi(game_thread_stack_end)
    addiu $t6, $t6, %lo(game_thread_stack_end)
    lui $a0, %hi(game_thread)
    lui $a2, %hi(MainGameThread)
    lw $a3, 0x20($sp)
    li $t7, 0xA
    sw $t7, 0x14($sp)
    addiu $a2, $a2, %lo(MainGameThread)
    addiu $a0, $a0, %lo(game_thread)
    sw $t6, 0x10($sp)
    jal osCreateThread
     li $a1, 0x2
    lui $a0, %hi(game_thread)
    jal osStartThread
     addiu $a0, $a0, %lo(game_thread)
    move $a0, $zero
    jal osSetThreadPri
     move $a1, $zero
1:
    b 1b
     nop
    nop
    nop
    nop
    lw $ra, 0x1C($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 80099790 MainSetUp
# WHAT IT DOES: Sets everything up for the game: queues, scheduler, memory,
#   drawing, controllers, sound; and starts the first task.
# HOW: The video mode is the one for NTSC or, on any other television, the one
#   for MPAL.
# Entry: nothing. Exit: nothing.
.section .text.MainSetUp, "ax", @progbits
.globl MainSetUp
MainSetUp:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a0, %hi(cart_read_queue)
    lui $a1, %hi(cart_read_message)
    addiu $a1, $a1, %lo(cart_read_message)
    addiu $a0, $a0, %lo(cart_read_queue)
    jal osCreateMesgQueue
     li $a2, 0x1
    lui $a0, %hi(retrace_queue)
    lui $a1, %hi(game_retrace_messages)
    addiu $a1, $a1, %lo(game_retrace_messages)
    addiu $a0, $a0, %lo(retrace_queue)
    jal osCreateMesgQueue
     li $a2, 0x2
    lui $a0, %hi(pads_queue)
    lui $a1, %hi(pads_messages)
    addiu $a1, $a1, %lo(pads_messages)
    addiu $a0, $a0, %lo(pads_queue)
    jal osCreateMesgQueue
     li $a2, 0x8
    lui $a0, %hi(frame_done_queue)
    lui $a1, %hi(frame_done_messages)
    addiu $a1, $a1, %lo(frame_done_messages)
    addiu $a0, $a0, %lo(frame_done_queue)
    jal osCreateMesgQueue
     li $a2, 0x8
    lui $t6, %hi(television_kind)
    lw $t6, %lo(television_kind)($t6)
    li $at, 0x1
    bne $t6, $at, 1f
     lui $a0, %hi(main_scheduler)
    addiu $a0, $a0, %lo(main_scheduler)
    li $a1, 0x2
    jal SchedulerStart
     li $a2, 0x1
    b 2f
     nop
1:
    lui $a0, %hi(main_scheduler)
    addiu $a0, $a0, %lo(main_scheduler)
    li $a1, 0x1E
    jal SchedulerStart
     li $a2, 0x1
2:
    lui $a0, %hi(main_scheduler)
    lui $a1, %hi(game_client)
    lui $a2, %hi(retrace_queue)
    addiu $a2, $a2, %lo(retrace_queue)
    addiu $a1, $a1, %lo(game_client)
    jal SchedulerAddClient
     addiu $a0, $a0, %lo(main_scheduler)
    jal MemoryInit
     nop
    jal DataSlotsClear
     nop
    jal DrawQueueInit
     nop
    jal MatrixHeapInit
     nop
    jal TaskReset
     nop
    jal FrameSetUp
     nop
    jal ControllersInit
     nop
    jal ViewsReset
     nop
    jal SoundInit
     nop
    lui $a1, %hi(BootFlowInit)
    addiu $a1, $a1, %lo(BootFlowInit)
    move $a0, $zero
    jal TaskStart
     li $a2, 0x64
    lui $at, %hi(laps_choosable)
    sb $zero, %lo(laps_choosable)($at)
    lui $at, %hi(course_boxes_off)
    sb $zero, %lo(course_boxes_off)($at)
    lui $at, %hi(course_coins_off)
    sb $zero, %lo(course_coins_off)($at)
    lui $at, %hi(rumble_on)
    lw $ra, 0x14($sp)
    sb $zero, %lo(rumble_on)($at)
    lui $at, %hi(rumble_pads)
    sb $zero, %lo(rumble_pads)($at)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800998E4 MainGameThread
# WHAT IT DOES: The game's thread: a game frame on every other retrace, until
#   the reset button is pushed.
# HOW: Looks through its three queues in turn without sleeping. Every retrace
#   that is not skipped runs the tasks, the sound, the four Rumble Paks and
#   asks for the next reading of the controllers. A frame that has been drawn
#   is free again. After the reset button the sound fades out, the screen goes
#   black and the Rumble Paks are stopped, three times over at once and then
#   once each retrace, until the machine resets.
# Entry: arg, not used. Exit: never.
# @table 800E1A30 MainGameThread_table
.section .text.MainGameThread, "ax", @progbits
.globl MainGameThread
MainGameThread:
    addiu $sp, $sp, -0x40
    sw $ra, 0x2C($sp)
    sw $s5, 0x28($sp)
    sw $s4, 0x24($sp)
    sw $s3, 0x20($sp)
    sw $s2, 0x1C($sp)
    sw $s1, 0x18($sp)
    sw $s0, 0x14($sp)
    sw $a0, 0x40($sp)
    sw $zero, 0x3C($sp)
    move $s5, $zero
    jal MainSetUp
     sw $zero, 0x30($sp)
    lui $s4, %hi(frames_free)
    lui $s3, %hi(retrace_queue)
    lui $s2, %hi(pads_queue)
    lui $s1, %hi(frame_done_queue)
    addiu $s1, $s1, %lo(frame_done_queue)
    addiu $s2, $s2, %lo(pads_queue)
    addiu $s3, $s3, %lo(retrace_queue)
    addiu $s4, $s4, %lo(frames_free)
    addiu $s0, $sp, 0x3C
1:
    move $a0, $s1
2:
    move $a1, $s0
    jal osRecvMesg
     move $a2, $zero
    beq $v0, $zero, 3f
     move $a1, $s0
    move $a0, $s2
    jal osRecvMesg
     move $a2, $zero
    beq $v0, $zero, 3f
     move $a1, $s0
    move $a0, $s3
    jal osRecvMesg
     move $a2, $zero
    bne $v0, $zero, 1b
     nop
3:
    lw $t6, 0x3C($sp)
    nop
    lh $t7, 0x0($t6)
    nop
    addiu $t8, $t7, -0x1
    sltiu $at, $t8, 0x9
    beq $at, $zero, 10f
     sll $t8, $t8, 2
    lui $at, %hi(MainGameThread_table)
    addu $at, $at, $t8
    lw $t8, %lo(MainGameThread_table)($at)
    nop
    jr $t8
     nop
4:
    lui $t9, %hi(retrace_count)
    lhu $t9, %lo(retrace_count)($t9)
    lui $at, %hi(game_retrace_count)
    bne $s5, $zero, 5f
     sh $t9, %lo(game_retrace_count)($at)
    jal TaskRunFrame
     li $s5, 0x1
    jal SoundUpdate
     nop
    jal RumbleRun
     move $a0, $zero
    jal RumbleRun
     li $a0, 0x1
    jal RumbleRun
     li $a0, 0x2
    jal RumbleRun
     li $a0, 0x3
    jal ControllersReadStart
     nop
    b 11f
     lw $t9, 0x30($sp)
5:
    b 10f
     move $s5, $zero
6:
    lbu $t0, 0x0($s4)
    lui $t2, %hi(frames+0x66)
    addiu $t1, $t0, 0x1
    sb $t1, 0x0($s4)
    lbu $t2, %lo(frames+0x66)($t2)
    lui $at, %hi(frames+0x66)
    andi $t3, $t2, 0xFFFE
    b 10f
     sb $t3, %lo(frames+0x66)($at)
7:
    lbu $t4, 0x0($s4)
    lui $t6, %hi(frames+0x18686)
    addiu $t5, $t4, 0x1
    sb $t5, 0x0($s4)
    lbu $t6, %lo(frames+0x18686)($t6)
    lui $at, %hi(frames+0x18686)
    andi $t7, $t6, 0xFFFE
    b 10f
     sb $t7, %lo(frames+0x18686)($at)
8:
    li $t8, 0x1
    b 10f
     sw $t8, 0x30($sp)
9:
    jal ControllersReadTake
     nop
10:
    lw $t9, 0x30($sp)
11:
    nop
    beq $t9, $zero, 2b
     move $a0, $s1
    lui $s1, %hi(frame_done_queue)
    lui $s2, %hi(pads_queue)
    lui $s3, %hi(retrace_queue)
    addiu $s3, $s3, %lo(retrace_queue)
    addiu $s2, $s2, %lo(pads_queue)
    addiu $s1, $s1, %lo(frame_done_queue)
    jal SoundFadeAll
     addiu $s0, $sp, 0x3C
    jal osViBlack
     li $a0, 0x1
    jal RumbleFind
     move $a0, $zero
    jal RumbleFind
     li $a0, 0x1
    jal RumbleFind
     li $a0, 0x2
    jal RumbleFind
     li $a0, 0x3
    jal RumbleRun
     move $a0, $zero
    jal RumbleRun
     li $a0, 0x1
    jal RumbleRun
     li $a0, 0x2
    jal RumbleRun
     li $a0, 0x3
    jal RumbleFind
     move $a0, $zero
    jal RumbleFind
     li $a0, 0x1
    jal RumbleFind
     li $a0, 0x2
    jal RumbleFind
     li $a0, 0x3
    jal RumbleRun
     move $a0, $zero
    jal RumbleRun
     li $a0, 0x1
    jal RumbleRun
     li $a0, 0x2
    jal RumbleRun
     li $a0, 0x3
    jal RumbleFind
     move $a0, $zero
    jal RumbleFind
     li $a0, 0x1
    jal RumbleFind
     li $a0, 0x2
    jal RumbleFind
     li $a0, 0x3
    jal RumbleRun
     move $a0, $zero
    jal RumbleRun
     li $a0, 0x1
    jal RumbleRun
     li $a0, 0x2
    jal RumbleRun
     li $a0, 0x3
    li $s4, 0x1
    move $a0, $s1
12:
    move $a1, $s0
    jal osRecvMesg
     move $a2, $zero
    beq $v0, $zero, 13f
     move $a0, $s2
    move $a1, $s0
    jal osRecvMesg
     move $a2, $zero
    beq $v0, $zero, 13f
     move $a0, $s3
    move $a1, $s0
    jal osRecvMesg
     move $a2, $zero
    bne $v0, $zero, 12b
     move $a0, $s1
13:
    lw $t0, 0x3C($sp)
    nop
    lh $t1, 0x0($t0)
    nop
    bne $s4, $t1, 12b
     move $a0, $s1
    jal RumbleFind
     move $a0, $zero
    jal RumbleFind
     li $a0, 0x1
    jal RumbleFind
     li $a0, 0x2
    jal RumbleFind
     li $a0, 0x3
    jal RumbleRun
     move $a0, $zero
    jal RumbleRun
     li $a0, 0x1
    jal RumbleRun
     li $a0, 0x2
    jal RumbleRun
     li $a0, 0x3
    b 12b
     move $a0, $s1
    nop
    nop
    nop
    nop
    nop
    nop
    lw $ra, 0x2C($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    lw $s2, 0x1C($sp)
    lw $s3, 0x20($sp)
    lw $s4, 0x24($sp)
    lw $s5, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x40
.section .rodata.MainGameThread_table, "a", @progbits
MainGameThread_table:
    .word 4b
    .word 10b
    .word 8b
    .word 10b
    .word 6b
    .word 7b
    .word 10b
    .word 10b
    .word 9b

# @routine 80099C44 CartRead
# WHAT IT DOES: Reads from the cartridge into memory and waits for it.
# HOW: In pieces of 0x2000 bytes, sleeping while each is under way.
# Entry: from, the place in the cartridge; to, where it goes; size in bytes.
#   Exit: nothing.
.section .text.CartRead, "ax", @progbits
.globl CartRead
CartRead:
    addiu $sp, $sp, -0x68
    sw $s3, 0x34($sp)
    sw $s2, 0x30($sp)
    sw $s1, 0x2C($sp)
    move $s1, $a2
    move $s2, $a1
    move $s3, $a0
    sw $ra, 0x44($sp)
    sw $s6, 0x40($sp)
    sw $s5, 0x3C($sp)
    sw $s4, 0x38($sp)
    beq $a2, $zero, 4f
     sw $s0, 0x28($sp)
    lui $s4, %hi(cart_read_queue)
    addiu $s4, $s4, %lo(cart_read_queue)
    addiu $s6, $sp, 0x4C
    addiu $s5, $sp, 0x50
1:
    slti $at, $s1, 0x2001
    bne $at, $zero, 2f
     move $a0, $s2
    b 3f
     li $s0, 0x2000
2:
    move $s0, $s1
3:
    jal osInvalDCache
     move $a1, $s0
    move $a0, $s5
    move $a1, $zero
    move $a2, $zero
    move $a3, $s3
    sw $s2, 0x10($sp)
    sw $s0, 0x14($sp)
    jal osPiStartDma
     sw $s4, 0x18($sp)
    move $a0, $s4
    move $a1, $s6
    jal osRecvMesg
     li $a2, 0x1
    subu $s1, $s1, $s0
    addu $s3, $s3, $s0
    bne $s1, $zero, 1b
     addu $s2, $s2, $s0
4:
    lw $ra, 0x44($sp)
    lw $s0, 0x28($sp)
    lw $s1, 0x2C($sp)
    lw $s2, 0x30($sp)
    lw $s3, 0x34($sp)
    lw $s4, 0x38($sp)
    lw $s5, 0x3C($sp)
    lw $s6, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x68
