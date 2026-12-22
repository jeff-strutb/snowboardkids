# The scheduler: two threads that share the signal processor between the
# picture and the sound, tell their clients of every retrace, and show a frame
# when it is due. The sound goes first: a picture that is under way is stopped
# for it and taken up again after.

.set noreorder
.set noat
.set nomacro

# @routine 8009C270 SchedulerStart
# WHAT IT DOES: Sets the scheduler up and starts its two threads.
# HOW: Makes the queues, sets the video mode with the screen black, and has the
#   machine's interrupts sent as messages: the retrace, the end of a task, the
#   reset button, and to a queue of its own the end of the drawing.
# Entry: the scheduler; which of the video modes; how many retraces make one
#   message. Exit: nothing.
.section .text.SchedulerStart, "ax", @progbits
.globl SchedulerStart
SchedulerStart:
    addiu $sp, $sp, -0x30
    sw $ra, 0x24($sp)
    sw $s1, 0x20($sp)
    sw $s0, 0x1C($sp)
    sw $a1, 0x34($sp)
    sw $a2, 0x38($sp)
    li $t6, 0x1
    li $t7, 0x1
    li $t8, 0x3
    sw $zero, 0x76C($a0)
    sw $zero, 0x770($a0)
    sw $zero, 0x768($a0)
    sw $t6, 0x774($a0)
    sh $t7, 0x0($a0)
    sh $t8, 0x2($a0)
    lui $at, %hi(picture_stop_result)
    sw $zero, %lo(picture_stop_result)($at)
    lui $at, %hi(picture_stop_asked)
    sw $zero, %lo(picture_stop_asked)($at)
    lui $at, %hi(rsp_running)
    sw $zero, %lo(rsp_running)($at)
    move $s0, $a0
    lui $at, %hi(sound_task_taken)
    addiu $s1, $a0, 0xB4
    sb $zero, %lo(sound_task_taken)($at)
    move $a0, $s1
    addiu $a1, $s0, 0xCC
    jal osCreateMesgQueue
     li $a2, 0x20
    addiu $a0, $s0, 0x1A4
    sw $a0, 0x28($sp)
    addiu $a1, $s0, 0x1BC
    jal osCreateMesgQueue
     li $a2, 0x10
    addiu $a0, $s0, 0x5C
    addiu $a1, $s0, 0x74
    jal osCreateMesgQueue
     li $a2, 0x10
    addiu $a0, $s0, 0x4
    addiu $a1, $s0, 0x1C
    jal osCreateMesgQueue
     li $a2, 0x10
    addiu $a0, $s0, 0x1FC
    addiu $a1, $s0, 0x214
    jal osCreateMesgQueue
     li $a2, 0x10
    addiu $a0, $s0, 0x14C
    addiu $a1, $s0, 0x164
    jal osCreateMesgQueue
     li $a2, 0x10
    jal osCreateViManager
     li $a0, 0xFE
    lbu $t9, 0x37($sp)
    lui $t1, %hi(video_modes)
    sll $t0, $t9, 2
    addu $t0, $t0, $t9
    sll $t0, $t0, 4
    addiu $t1, $t1, %lo(video_modes)
    jal osViSetMode
     addu $a0, $t0, $t1
    jal osViBlack
     li $a0, 0x1
    lbu $a2, 0x3B($sp)
    move $a0, $s1
    jal osViSetEvent
     li $a1, 0x29A
    li $a0, 0x4
    move $a1, $s1
    jal osSetEventMesg
     li $a2, 0x29B
    li $a0, 0xE
    move $a1, $s1
    jal osSetEventMesg
     li $a2, 0x29D
    lw $a1, 0x28($sp)
    li $a0, 0x9
    jal osSetEventMesg
     li $a2, 0x29C
    lui $t2, %hi(scheduler_picture_stack)
    addiu $t2, $t2, %lo(scheduler_picture_stack)
    addiu $a0, $s0, 0x258
    lui $a2, %hi(SchedulerEventThread)
    li $t3, 0x78
    sw $t3, 0x14($sp)
    addiu $a2, $a2, %lo(SchedulerEventThread)
    sw $a0, 0x2C($sp)
    sw $t2, 0x10($sp)
    li $a1, 0x6
    jal osCreateThread
     move $a3, $s0
    lw $a0, 0x2C($sp)
    jal osStartThread
     nop
    lui $t4, %hi(rsp_running)
    addiu $t4, $t4, %lo(rsp_running)
    addiu $a0, $s0, 0x408
    lui $a2, %hi(SchedulerPictureThread)
    li $t5, 0x64
    sw $t5, 0x14($sp)
    addiu $a2, $a2, %lo(SchedulerPictureThread)
    sw $a0, 0x2C($sp)
    sw $t4, 0x10($sp)
    li $a1, 0x5
    jal osCreateThread
     move $a3, $s0
    lw $a0, 0x2C($sp)
    jal osStartThread
     nop
    lw $ra, 0x24($sp)
    lw $s0, 0x1C($sp)
    lw $s1, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 8009C434 SchedulerSoundQueue
# WHAT IT DOES: Where sound tasks are sent.
# HOW: The address of the queue.
# Entry: the scheduler. Exit: the queue.
.section .text.SchedulerSoundQueue, "ax", @progbits
.globl SchedulerSoundQueue
SchedulerSoundQueue:
    jr $ra
     addiu $v0, $a0, 0x4

# @routine 8009C43C SchedulerPictureQueue
# WHAT IT DOES: Where picture tasks are sent.
# HOW: The address of the queue.
# Entry: the scheduler. Exit: the queue.
.section .text.SchedulerPictureQueue, "ax", @progbits
.globl SchedulerPictureQueue
SchedulerPictureQueue:
    jr $ra
     addiu $v0, $a0, 0x5C

# @routine 8009C444 SchedulerEventThread
# WHAT IT DOES: The first thread: decides what runs on the signal processor.
# HOW: On a retrace it starts a waiting sound task and tells the clients, or
#   leaves that until the sound is done. At a task's end it knows by the bits
#   which one ended; the picture's end is passed on to the second thread. A
#   picture that comes while a sound task is there waits for it. After the
#   reset button all goes on for 22 frames, then the screen goes black.
# Entry: the scheduler. Exit: never.
.section .text.SchedulerEventThread, "ax", @progbits
.globl SchedulerEventThread
SchedulerEventThread:
    addiu $sp, $sp, -0x58
    sw $s6, 0x2C($sp)
    lui $s6, %hi(frames_since_reset)
    sw $s7, 0x30($sp)
    sw $s3, 0x20($sp)
    sw $s1, 0x18($sp)
    addiu $s6, $s6, %lo(frames_since_reset)
    sw $s5, 0x28($sp)
    sw $s4, 0x24($sp)
    sw $s2, 0x1C($sp)
    sw $s0, 0x14($sp)
    lui $s1, %hi(rsp_running)
    lui $s3, %hi(retrace_count)
    lui $s7, %hi(sound_task_taken)
    addiu $a3, $a0, 0xB4
    move $s0, $a0
    sw $ra, 0x34($sp)
    move $s4, $zero
    move $s5, $zero
    move $s2, $zero
    sw $zero, 0x48($sp)
    sw $zero, 0x0($s6)
    sw $a3, 0x40($sp)
    addiu $s7, $s7, %lo(sound_task_taken)
    addiu $s3, $s3, %lo(retrace_count)
    addiu $s1, $s1, %lo(rsp_running)
1:
    lw $a0, 0x40($sp)
2:
    addiu $a1, $sp, 0x48
    jal osRecvMesg
     li $a2, 0x1
    lw $t6, 0x48($sp)
    li $at, 0x1
    beq $t6, $at, 12f
     li $at, 0x29A
    beq $t6, $at, 3f
     li $at, 0x29B
    beq $t6, $at, 8f
     li $at, 0x29D
    beq $t6, $at, 14f
     move $a0, $s0
    b 2b
     lw $a0, 0x40($sp)
3:
    lhu $t7, 0x0($s3)
    nop
    addiu $t9, $t7, 0x1
    sh $t9, 0x0($s3)
    andi $t0, $t9, 0xFFF
    beq $s4, $zero, 4f
     sh $t0, 0x0($s3)
    lw $t1, 0x0($s6)
    nop
    slti $at, $t1, 0x16
    beq $at, $zero, 6f
     nop
4:
    jal SchedulerTakeSound
     move $a0, $s0
    lbu $t2, 0x0($s7)
    move $s2, $zero
    beq $t2, $zero, 5f
     move $a0, $s0
    b 7f
     li $s2, 0x1
5:
    jal SchedulerTellClients
     move $a1, $s0
    b 7f
     nop
6:
    jal osViBlack
     li $a0, 0x1
7:
    beq $s4, $zero, 2b
     lw $a0, 0x40($sp)
    lw $v0, 0x0($s6)
    nop
    slti $at, $v0, 0x16
    beq $at, $zero, 1b
     addiu $t3, $v0, 0x1
    b 1b
     sw $t3, 0x0($s6)
8:
    lw $v0, 0x0($s1)
    li $at, -0x3
    andi $t4, $v0, 0x2
    beq $t4, $zero, 10f
     andi $t8, $v0, 0x1
    and $t5, $v0, $at
    sw $t5, 0x0($s1)
    jal SchedulerSoundDone
     move $a0, $s0
    beq $s2, $zero, 9f
     move $a0, $s0
    move $s2, $zero
    jal SchedulerTellClients
     move $a1, $s0
9:
    beq $s5, $zero, 2b
     lw $a0, 0x40($sp)
    jal osWritebackDCacheAll
     move $s5, $zero
    lw $t6, 0x0($s1)
    nop
    ori $t7, $t6, 0x1
    sw $t7, 0x0($s1)
    lw $a0, 0x76C($s0)
    jal osSpTaskLoad
     addiu $a0, $a0, 0x10
    lw $a0, 0x76C($s0)
    jal osSpTaskStartGo
     addiu $a0, $a0, 0x10
    b 2b
     lw $a0, 0x40($sp)
10:
    beq $t8, $zero, 1b
     lui $t9, %hi(picture_stop_asked)
    lw $t9, %lo(picture_stop_asked)($t9)
    li $at, -0x2
    beq $t9, $zero, 11f
     and $t0, $v0, $at
    jal SchedulerRunSound
     move $a0, $s0
    b 2b
     lw $a0, 0x40($sp)
11:
    sw $t0, 0x0($s1)
    addiu $a0, $s0, 0x14C
    move $a1, $s0
    jal osSendMesg
     li $a2, 0x1
    b 2b
     lw $a0, 0x40($sp)
12:
    lbu $t1, 0x0($s7)
    nop
    bne $t1, $zero, 13f
     nop
    jal osWritebackDCacheAll
     nop
    lw $t2, 0x0($s1)
    nop
    ori $t3, $t2, 0x1
    sw $t3, 0x0($s1)
    lw $a0, 0x76C($s0)
    jal osSpTaskLoad
     addiu $a0, $a0, 0x10
    lw $a0, 0x76C($s0)
    jal osSpTaskStartGo
     addiu $a0, $a0, 0x10
    b 2b
     lw $a0, 0x40($sp)
13:
    b 1b
     li $s5, 0x1
14:
    li $s4, 0x1
    jal SchedulerTellClients
     addiu $a1, $s0, 0x2
    b 2b
     lw $a0, 0x40($sp)
    nop
    nop
    nop
    nop
    nop
    nop
    lw $ra, 0x34($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    lw $s2, 0x1C($sp)
    lw $s3, 0x20($sp)
    lw $s4, 0x24($sp)
    lw $s5, 0x28($sp)
    lw $s6, 0x2C($sp)
    lw $s7, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x58

# @routine 8009C6DC SchedulerTakeSound
# WHAT IT DOES: Takes the next sound task, if there is one, and gets it going.
# HOW: A picture that runs is told to stop first; its end then starts the
#   sound. Nothing happens while an earlier sound task is not done.
# Entry: the scheduler. Exit: nothing; sound_task_taken is 1 when one was taken.
.section .text.SchedulerTakeSound, "ax", @progbits
.globl SchedulerTakeSound
SchedulerTakeSound:
    lui $t6, %hi(sound_task_taken)
    lbu $t6, %lo(sound_task_taken)($t6)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    bne $t6, $zero, 2f
     move $a3, $a0
    addiu $a0, $a0, 0x4
    addiu $a1, $a3, 0x770
    move $a2, $zero
    jal osRecvMesg
     sw $a3, 0x18($sp)
    li $at, -0x1
    beq $v0, $at, 3f
     lw $ra, 0x14($sp)
    jal osWritebackDCacheAll
     nop
    li $v0, 0x1
    lui $at, %hi(sound_task_taken)
    sb $v0, %lo(sound_task_taken)($at)
    lui $v1, %hi(picture_stop_asked)
    lui $at, %hi(picture_stop_result)
    addiu $v1, $v1, %lo(picture_stop_asked)
    sw $zero, %lo(picture_stop_result)($at)
    sw $zero, 0x0($v1)
    lui $t7, %hi(rsp_running)
    lw $t7, %lo(rsp_running)($t7)
    lw $a0, 0x18($sp)
    andi $t8, $t7, 0x1
    beq $t8, $zero, 1f
     nop
    jal osSpTaskYield
     sw $v0, 0x0($v1)
    b 3f
     lw $ra, 0x14($sp)
1:
    jal SchedulerRunSound
     nop
2:
    lw $ra, 0x14($sp)
3:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8009C77C SchedulerRunSound
# WHAT IT DOES: Starts the sound task.
# HOW: When the picture had been told to stop, notes whether it did or came to
#   its end before.
# Entry: the scheduler. Exit: nothing; picture_stop_result.
.section .text.SchedulerRunSound, "ax", @progbits
.globl SchedulerRunSound
SchedulerRunSound:
    lui $v0, %hi(picture_stop_asked)
    addiu $v0, $v0, %lo(picture_stop_asked)
    lw $t6, 0x0($v0)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    beq $t6, $zero, 2f
     sw $a0, 0x18($sp)
    sw $zero, 0x0($v0)
    lw $a0, 0x76C($a0)
    jal osSpTaskYielded
     addiu $a0, $a0, 0x10
    beq $v0, $zero, 1f
     li $t9, 0x2
    li $t8, 0x1
    lui $at, %hi(picture_stop_result)
    b 2f
     sw $t8, %lo(picture_stop_result)($at)
1:
    lui $at, %hi(picture_stop_result)
    sw $t9, %lo(picture_stop_result)($at)
2:
    lui $v0, %hi(rsp_running)
    addiu $v0, $v0, %lo(rsp_running)
    lw $t0, 0x0($v0)
    nop
    ori $t1, $t0, 0x2
    jal osWritebackDCacheAll
     sw $t1, 0x0($v0)
    lw $t2, 0x18($sp)
    nop
    lw $a0, 0x770($t2)
    jal osSpTaskLoad
     addiu $a0, $a0, 0x10
    lw $t3, 0x18($sp)
    nop
    lw $a0, 0x770($t3)
    jal osSpTaskStartGo
     addiu $a0, $a0, 0x10
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8009C81C SchedulerSoundDone
# WHAT IT DOES: The sound task is done: takes the picture up again and tells
#   the sound's thread.
# HOW: A picture that ended before it could be stopped is only now passed on
#   as done. The message for that is the address of a local, but nobody reads
#   it.
# Entry: the scheduler. Exit: nothing.
.section .text.SchedulerSoundDone, "ax", @progbits
.globl SchedulerSoundDone
SchedulerSoundDone:
    addiu $sp, $sp, -0x20
    sw $ra, 0x14($sp)
    sw $a0, 0x20($sp)
    jal osWritebackDCacheAll
     sw $zero, 0x1C($sp)
    lui $v0, %hi(picture_stop_result)
    lw $v0, %lo(picture_stop_result)($v0)
    li $at, 0x1
    bne $v0, $at, 1f
     li $at, 0x2
    lw $t6, 0x20($sp)
    nop
    lw $a0, 0x76C($t6)
    jal osSpTaskLoad
     addiu $a0, $a0, 0x10
    lw $t7, 0x20($sp)
    nop
    lw $a0, 0x76C($t7)
    jal osSpTaskStartGo
     addiu $a0, $a0, 0x10
    b 3f
     lw $t0, 0x20($sp)
    li $at, 0x2
1:
    bne $v0, $at, 2f
     addiu $a1, $sp, 0x1C
    lui $v0, %hi(rsp_running)
    addiu $v0, $v0, %lo(rsp_running)
    lw $t8, 0x0($v0)
    lw $a0, 0x20($sp)
    li $at, -0x2
    and $t9, $t8, $at
    sw $t9, 0x0($v0)
    li $a2, 0x1
    jal osSendMesg
     addiu $a0, $a0, 0x14C
2:
    lw $t0, 0x20($sp)
3:
    li $a2, 0x1
    lw $v0, 0x770($t0)
    nop
    lw $a0, 0x50($v0)
    lw $a1, 0x54($v0)
    jal osSendMesg
     nop
    lw $ra, 0x14($sp)
    lui $at, %hi(sound_task_taken)
    sb $zero, %lo(sound_task_taken)($at)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8009C8DC SchedulerPictureThread
# WHAT IT DOES: The second thread: sees each picture through, one at a time,
#   and shows it when it is due.
# HOW: Waits until the picture's framebuffer is not on the screen, has the
#   first thread start it, waits for the processor and the rasteriser, tells
#   whoever sent it, waits for its retrace and swaps. A retrace counts as past
#   when it lies up to 0x800 back in the 12-bit counter. The task is left alone
#   after its sender is told, so what is needed is read before.
# Entry: the scheduler. Exit: never.
.section .text.SchedulerPictureThread, "ax", @progbits
.globl SchedulerPictureThread
SchedulerPictureThread:
    addiu $sp, $sp, -0x68
    sw $s2, 0x20($sp)
    sw $fp, 0x38($sp)
    sw $s7, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s1, 0x1C($sp)
    lui $s2, %hi(retrace_count)
    addiu $t6, $a0, 0x1A4
    move $s1, $a0
    sw $ra, 0x3C($sp)
    sw $s3, 0x24($sp)
    sw $s0, 0x18($sp)
    sw $zero, 0x64($sp)
    sw $t6, 0x44($sp)
    addiu $s2, $s2, %lo(retrace_count)
    addiu $s4, $sp, 0x64
    addiu $s5, $a0, 0x5C
    addiu $s6, $a0, 0x76C
    addiu $s7, $a0, 0xB4
    addiu $fp, $a0, 0x14C
    move $a0, $s5
1:
    move $a1, $s6
    jal osRecvMesg
     li $a2, 0x1
    lw $a1, 0x76C($s1)
    jal SchedulerWaitForBuffer
     move $a0, $s1
    move $a0, $s7
    li $a1, 0x1
    jal osSendMesg
     li $a2, 0x1
    move $a0, $fp
    move $a1, $s4
    jal osRecvMesg
     li $a2, 0x1
    lw $a0, 0x44($sp)
    move $a1, $s4
    jal osRecvMesg
     li $a2, 0x1
    lw $v0, 0x76C($s1)
    nop
    lw $t7, 0x8($v0)
    nop
    andi $t8, $t7, 0x40
    beq $t8, $zero, 1b
     move $a0, $s5
    lw $s3, 0xC($v0)
    lh $s0, 0x58($v0)
    lw $a0, 0x50($v0)
    lw $a1, 0x54($v0)
    jal osSendMesg
     li $a2, 0x1
    lhu $t9, 0x0($s2)
    nop
    subu $t0, $t9, $s0
    andi $t1, $t0, 0xFFF
    slti $at, $t1, 0x801
    bne $at, $zero, 3f
     nop
2:
    jal SchedulerWaitRetrace
     move $a0, $s1
    lhu $t2, 0x0($s2)
    nop
    subu $t3, $t2, $s0
    andi $t4, $t3, 0xFFF
    slti $at, $t4, 0x801
    beq $at, $zero, 2b
     nop
3:
    lw $t5, 0x774($s1)
    nop
    beq $t5, $zero, 4f
     nop
    jal osViBlack
     move $a0, $zero
    sw $zero, 0x774($s1)
4:
    jal osViSwapBuffer
     move $a0, $s3
    b 1b
     move $a0, $s5
    nop
    nop
    nop
    nop
    lw $ra, 0x3C($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    lw $s5, 0x2C($sp)
    lw $s6, 0x30($sp)
    lw $s7, 0x34($sp)
    lw $fp, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x68

# @routine 8009CA60 SchedulerAddClient
# WHAT IT DOES: Adds a client, to be told of every retrace and of the reset
#   button.
# HOW: Goes first on the list, with interrupts off.
# Entry: the scheduler, the client's record, its queue. Exit: nothing.
.section .text.SchedulerAddClient, "ax", @progbits
.globl SchedulerAddClient
SchedulerAddClient:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    sw $a2, 0x20($sp)
    li $a0, 0x1
    jal osSetIntMask
     sw $a1, 0x1C($sp)
    lw $v1, 0x18($sp)
    lw $a1, 0x1C($sp)
    lw $t6, 0x20($sp)
    move $a0, $v0
    sw $t6, 0x4($a1)
    lw $t7, 0x768($v1)
    nop
    sw $t7, 0x0($a1)
    jal osSetIntMask
     sw $a1, 0x768($v1)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8009CAB4 SchedulerRemoveClient
# WHAT IT DOES: Takes a client off the list.
# HOW: With interrupts off. A client that is not on it changes nothing.
# Entry: the scheduler, the client's record. Exit: nothing.
.section .text.SchedulerRemoveClient, "ax", @progbits
.globl SchedulerRemoveClient
SchedulerRemoveClient:
    addiu $sp, $sp, -0x20
    sw $ra, 0x14($sp)
    sw $a0, 0x20($sp)
    lw $v1, 0x768($a0)
    sw $zero, 0x18($sp)
    sw $a1, 0x24($sp)
    li $a0, 0x1
    jal osSetIntMask
     sw $v1, 0x1C($sp)
    lw $v1, 0x1C($sp)
    lw $a1, 0x24($sp)
    lw $a2, 0x18($sp)
    beq $v1, $zero, 4f
     move $a0, $v0
1:
    bne $v1, $a1, 3f
     nop
    beq $a2, $zero, 2f
     nop
    lw $t7, 0x0($a1)
    b 4f
     sw $t7, 0x0($a2)
2:
    lw $t8, 0x0($a1)
    lw $t9, 0x20($sp)
    b 4f
     sw $t8, 0x768($t9)
3:
    move $a2, $v1
    lw $v1, 0x0($v1)
    nop
    bne $v1, $zero, 1b
     nop
4:
    jal osSetIntMask
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 8009CB44 SchedulerTellClients
# WHAT IT DOES: Tells every client something.
# HOW: A client whose queue is full misses it.
# Entry: the scheduler, the message. Exit: nothing.
.section .text.SchedulerTellClients, "ax", @progbits
.globl SchedulerTellClients
SchedulerTellClients:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s1, 0x18($sp)
    sw $s0, 0x14($sp)
    lw $s0, 0x768($a0)
    move $s1, $a1
    beq $s0, $zero, 2f
     lw $ra, 0x1C($sp)
1:
    lw $a0, 0x4($s0)
    move $a1, $s1
    jal osSendMesg
     move $a2, $zero
    lw $s0, 0x0($s0)
    nop
    bne $s0, $zero, 1b
     nop
    lw $ra, 0x1C($sp)
2:
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8009CB98 SchedulerWaitForBuffer
# WHAT IT DOES: Waits until a picture's framebuffer is off the screen.
# HOW: Looks again after every retrace, as a client for as long as each wait
#   lasts.
# Entry: the scheduler, the picture's task. Exit: nothing.
.section .text.SchedulerWaitForBuffer, "ax", @progbits
.globl SchedulerWaitForBuffer
SchedulerWaitForBuffer:
    addiu $sp, $sp, -0x48
    sw $ra, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    sw $zero, 0x44($sp)
    lw $s3, 0xC($a1)
    jal osViGetCurrentFramebuffer
     move $s1, $a0
    beq $v0, $s3, 1f
     addiu $s2, $sp, 0x3C
    jal osViGetNextFramebuffer
     nop
    bne $v0, $s3, 2f
     addiu $s2, $sp, 0x3C
1:
    addiu $s0, $s1, 0x1FC
    addiu $s4, $sp, 0x44
    move $a2, $s0
    move $a1, $s2
    jal SchedulerAddClient
     move $a0, $s1
    move $a0, $s0
    move $a1, $s4
    jal osRecvMesg
     li $a2, 0x1
    move $a0, $s1
    jal SchedulerRemoveClient
     move $a1, $s2
    jal osViGetCurrentFramebuffer
     nop
    beq $v0, $s3, 1b
     addiu $s2, $sp, 0x3C
    jal osViGetNextFramebuffer
     nop
    beq $v0, $s3, 1b
     addiu $s2, $sp, 0x3C
2:
    lw $ra, 0x2C($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 8009CC50 SchedulerWaitRetrace
# WHAT IT DOES: Waits for the next retrace.
# HOW: As a client for this once.
# Entry: the scheduler. Exit: nothing.
.section .text.SchedulerWaitRetrace, "ax", @progbits
.globl SchedulerWaitRetrace
SchedulerWaitRetrace:
    addiu $sp, $sp, -0x28
    sw $ra, 0x14($sp)
    addiu $a3, $a0, 0x1FC
    sw $zero, 0x24($sp)
    move $a2, $a3
    sw $a3, 0x18($sp)
    addiu $a1, $sp, 0x1C
    jal SchedulerAddClient
     sw $a0, 0x28($sp)
    lw $a0, 0x18($sp)
    addiu $a1, $sp, 0x24
    jal osRecvMesg
     li $a2, 0x1
    lw $a0, 0x28($sp)
    jal SchedulerRemoveClient
     addiu $a1, $sp, 0x1C
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop
