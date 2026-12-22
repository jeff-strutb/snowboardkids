# The scheduler: who may use the signal processor and when a picture is shown.
# One thread hears the machine's retraces and tells its clients, one runs the
# tasks, one brings it the sound's tasks and one takes the pictures through:
# drawn, waited for, and shown when they are due. A picture that is being drawn
# is stopped for a sound task and taken up again after it.

.set noreorder
.set noat
.set nomacro

# @routine 800701B0 SchedulerStart
# WHAT IT DOES: Sets the scheduler up and starts its four threads.
# HOW: Sets the video mode with the screen black, makes the queues, and has
#   the machine's interrupts sent as messages: the retrace and the reset
#   button to one thread, the end of a task to another, and to a queue of its
#   own the end of the drawing.
# Entry: which of the video modes. Exit: nothing.
.section .text.SchedulerStart, "ax", @progbits
.globl SchedulerStart
SchedulerStart:
    addiu $sp, $sp, -0x30
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    li $a0, 0xFE
    sw $ra, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    jal osCreateViManager
     sw $s1, 0x1C($sp)
    andi $s0, $s0, 0xFF
    sll $a0, $s0, 2
    addu $a0, $a0, $s0
    sll $a0, $a0, 4
    lui $v0, %hi(video_modes)
    addiu $v0, $v0, %lo(video_modes)
    jal osViSetMode
     addu $a0, $a0, $v0
    jal osViBlack
     li $a0, 0x1
    jal osViSetSpecialFeatures
     li $a0, 0x6A
    lui $s0, %hi(event_queue)
    addiu $s0, $s0, %lo(event_queue)
    addu $a0, $s0, $zero
    lui $a1, %hi(event_messages)
    addiu $a1, $a1, %lo(event_messages)
    li $v0, 0x1E
    lui $at, %hi(retrace_count)
    sh $zero, %lo(retrace_count)($at)
    lui $at, %hi(black_retraces)
    sh $v0, %lo(black_retraces)($at)
    lui $at, %hi(retrace_clients)
    sw $zero, %lo(retrace_clients)($at)
    jal osCreateMesgQueue
     li $a2, 0x4
    addu $a0, $s0, $zero
    lui $a1, %hi(event_retrace)
    addiu $a1, $a1, %lo(event_retrace)
    jal osViSetEvent
     li $a2, 0x1
    li $a0, 0xE
    lui $a2, %hi(event_reset)
    addiu $a2, $a2, %lo(event_reset)
    jal osSetEventMesg
     addu $a1, $s0, $zero
    lui $s3, %hi(event_thread)
    addiu $s3, $s3, %lo(event_thread)
    addu $a0, $s3, $zero
    li $a1, 0x4
    lui $a2, %hi(SchedulerEventThread)
    addiu $a2, $a2, %lo(SchedulerEventThread)
    addu $a3, $zero, $zero
    lui $v0, %hi(task_thread)
    addiu $v0, $v0, %lo(task_thread)
    sw $v0, 0x10($sp)
    li $v0, 0x9
    jal osCreateThread
     sw $v0, 0x14($sp)
    lui $s0, %hi(task_queue)
    addiu $s0, $s0, %lo(task_queue)
    addu $a0, $s0, $zero
    lui $a1, %hi(task_messages)
    addiu $a1, $a1, %lo(task_messages)
    jal osCreateMesgQueue
     li $a2, 0x8
    li $a0, 0x4
    lui $a2, %hi(event_processor_done)
    addiu $a2, $a2, %lo(event_processor_done)
    jal osSetEventMesg
     addu $a1, $s0, $zero
    lui $s2, %hi(task_thread)
    addiu $s2, $s2, %lo(task_thread)
    addu $a0, $s2, $zero
    li $a1, 0xA
    lui $a2, %hi(SchedulerTaskThread)
    addiu $a2, $a2, %lo(SchedulerTaskThread)
    addu $a3, $zero, $zero
    lui $v0, %hi(picture_thread)
    addiu $v0, $v0, %lo(picture_thread)
    sw $v0, 0x10($sp)
    li $v0, 0x8
    jal osCreateThread
     sw $v0, 0x14($sp)
    lui $a0, %hi(picture_done_queue)
    addiu $a0, $a0, %lo(picture_done_queue)
    lui $a1, %hi(picture_done_messages)
    addiu $a1, $a1, %lo(picture_done_messages)
    jal osCreateMesgQueue
     li $a2, 0x4
    lui $a0, %hi(picture_queue)
    addiu $a0, $a0, %lo(picture_queue)
    lui $a1, %hi(picture_messages)
    addiu $a1, $a1, %lo(picture_messages)
    jal osCreateMesgQueue
     li $a2, 0x20
    lui $s0, %hi(rasteriser_queue)
    addiu $s0, $s0, %lo(rasteriser_queue)
    addu $a0, $s0, $zero
    lui $a1, %hi(rasteriser_messages)
    addiu $a1, $a1, %lo(rasteriser_messages)
    jal osCreateMesgQueue
     li $a2, 0x4
    li $a0, 0x9
    lui $a2, %hi(event_rasteriser_done)
    addiu $a2, $a2, %lo(event_rasteriser_done)
    jal osSetEventMesg
     addu $a1, $s0, $zero
    lui $a0, %hi(swap_queue)
    addiu $a0, $a0, %lo(swap_queue)
    lui $a1, %hi(swap_messages)
    addiu $a1, $a1, %lo(swap_messages)
    jal osCreateMesgQueue
     li $a2, 0x1
    lui $s1, %hi(picture_thread)
    addiu $s1, $s1, %lo(picture_thread)
    addu $a0, $s1, $zero
    li $a1, 0x5
    lui $a2, %hi(SchedulerPictureThread)
    addiu $a2, $a2, %lo(SchedulerPictureThread)
    addu $a3, $zero, $zero
    lui $v0, %hi(sound_task_thread)
    addiu $v0, $v0, %lo(sound_task_thread)
    sw $v0, 0x10($sp)
    li $v0, 0x4
    jal osCreateThread
     sw $v0, 0x14($sp)
    lui $a0, %hi(sound_done_queue)
    addiu $a0, $a0, %lo(sound_done_queue)
    lui $a1, %hi(sound_done_messages)
    addiu $a1, $a1, %lo(sound_done_messages)
    jal osCreateMesgQueue
     li $a2, 0x4
    lui $a0, %hi(sound_task_queue)
    addiu $a0, $a0, %lo(sound_task_queue)
    lui $a1, %hi(sound_task_messages)
    addiu $a1, $a1, %lo(sound_task_messages)
    jal osCreateMesgQueue
     li $a2, 0x8
    lui $s0, %hi(sound_task_thread)
    addiu $s0, $s0, %lo(sound_task_thread)
    addu $a0, $s0, $zero
    li $a1, 0x9
    lui $a2, %hi(SchedulerSoundThread)
    addiu $a2, $a2, %lo(SchedulerSoundThread)
    addu $a3, $zero, $zero
    lui $v0, %hi(event_queue)
    addiu $v0, $v0, %lo(event_queue)
    sw $v0, 0x10($sp)
    li $v0, 0x7
    jal osCreateThread
     sw $v0, 0x14($sp)
    jal osStartThread
     addu $a0, $s3, $zero
    jal osStartThread
     addu $a0, $s2, $zero
    jal osStartThread
     addu $a0, $s0, $zero
    jal osStartThread
     addu $a0, $s1, $zero
    lw $ra, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80070448 SchedulerEventThread
# WHAT IT DOES: The first thread: counts the retraces and tells the clients.
# HOW: A client is told once in its period, by a message that is itself the
#   news and the count; one whose queue is full misses it. The reset button
#   is passed on to all of them and makes the screen black; from then on the
#   retraces that are left are counted down. The loop never ends: the words
#   after it, a stack frame's end that nothing reaches, are the compiler's.
# Entry: arg, not used. Exit: never.
.section .text.SchedulerEventThread, "ax", @progbits
.globl SchedulerEventThread
SchedulerEventThread:
    addiu $sp, $sp, -0x40
    sw $s3, 0x34($sp)
    lui $s3, 0xA                         # 0x000A0000
    sw $s2, 0x30($sp)
    lui $s2, 0xFFFF                      # 0xFFFF0000
    sw $ra, 0x38($sp)
    sw $s1, 0x2C($sp)
    sw $s0, 0x28($sp)
1:
    lui $a0, %hi(event_queue)
    addiu $a0, $a0, %lo(event_queue)
    addiu $a1, $sp, 0x10
    jal osRecvMesg
     li $a2, 0x1
    lw $v0, 0x10($sp)
    lw $v1, 0x0($v0)
    li $v0, 0x5
    beq $v1, $v0, 4f
     li $v0, 0xA
    bne $v1, $v0, 1b
     nop
    andi $s1, $s1, 0xFFFF
    or $s1, $s1, $s3
    lui $v0, %hi(retrace_count)
    lhu $v0, %lo(retrace_count)($v0)
    lui $s0, %hi(retrace_clients)
    lw $s0, %lo(retrace_clients)($s0)
    and $s1, $s1, $s2
    beq $s0, $zero, 3f
     or $s1, $s1, $v0
2:
    lw $a0, 0x8($s0)
    addu $a1, $s1, $zero
    jal osSendMesg
     addu $a2, $zero, $zero
    lw $s0, 0x4($s0)
    bne $s0, $zero, 2b
     nop
3:
    jal osViBlack
     li $a0, 0x1
    li $v0, 0x1
    lui $at, %hi(reset_pressed)
    j 1b
     sw $v0, %lo(reset_pressed)($at)
4:
    lui $v0, %hi(retrace_count)
    lhu $v0, %lo(retrace_count)($v0)
    lui $v1, %hi(reset_pressed)
    lw $v1, %lo(reset_pressed)($v1)
    addiu $v0, $v0, 0x1
    andi $v0, $v0, 0xFFF
    lui $at, %hi(retrace_count)
    sh $v0, %lo(retrace_count)($at)
    beql $v1, $zero, 6f
     andi $s1, $s1, 0xFFFF
    lui $v0, %hi(reset_retraces_left)
    lw $v0, %lo(reset_retraces_left)($v0)
    beq $v0, $zero, 5f
     addiu $v0, $v0, -0x1
    lui $at, %hi(reset_retraces_left)
    sw $v0, %lo(reset_retraces_left)($at)
5:
    andi $s1, $s1, 0xFFFF
6:
    lui $v0, 0x5                         # 0x00050000
    or $s1, $s1, $v0
    lui $v0, %hi(retrace_count)
    lhu $v0, %lo(retrace_count)($v0)
    lui $s0, %hi(retrace_clients)
    lw $s0, %lo(retrace_clients)($s0)
    and $s1, $s1, $s2
    beq $s0, $zero, 10f
     or $s1, $s1, $v0
7:
    lh $v0, 0xC($s0)
    beq $v0, $zero, 8f
     addu $v1, $v0, $zero
    addiu $v0, $v1, -0x1
    j 9f
     sh $v0, 0xC($s0)
8:
    lw $a0, 0x8($s0)
    lhu $v0, 0xE($s0)
    addu $a1, $s1, $zero
    addu $a2, $zero, $zero
    jal osSendMesg
     sh $v0, 0xC($s0)
9:
    lw $s0, 0x4($s0)
    bne $s0, $zero, 7b
     nop
10:
    lui $v0, %hi(black_retraces)
    lh $v0, %lo(black_retraces)($v0)
    beq $v0, $zero, 1b
     addu $v1, $v0, $zero
    addiu $v0, $v1, -0x1
    lui $at, %hi(black_retraces)
    j 1b
     sh $v0, %lo(black_retraces)($at)
    lw $ra, 0x38($sp)
    lw $s3, 0x34($sp)
    lw $s2, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 800705D0 SchedulerAddClient
# WHAT IT DOES: Adds a client, to be told of the retraces and of the reset
#   button.
# HOW: Goes first on the list, with interrupts off.
# Entry: the client's record, its queue, how many retraces make one message.
#   Exit: nothing.
.section .text.SchedulerAddClient, "ax", @progbits
.globl SchedulerAddClient
SchedulerAddClient:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a1, $zero
    sw $s2, 0x18($sp)
    addu $s2, $a2, $zero
    sw $ra, 0x1C($sp)
    jal osSetIntMask
     li $a0, 0x1
    lui $v1, %hi(retrace_clients)
    lw $v1, %lo(retrace_clients)($v1)
    bnel $v1, $zero, 1f
     sw $s0, 0x0($v1)
1:
    lui $v1, %hi(retrace_clients)
    lw $v1, %lo(retrace_clients)($v1)
    addu $a0, $v0, $zero
    addiu $v0, $s2, -0x1
    sw $zero, 0x0($s0)
    sw $s1, 0x8($s0)
    sh $zero, 0xC($s0)
    sh $v0, 0xE($s0)
    lui $at, %hi(retrace_clients)
    sw $s0, %lo(retrace_clients)($at)
    jal osSetIntMask
     sw $v1, 0x4($s0)
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80070650 SchedulerRemoveClient
# WHAT IT DOES: Takes a client off the list. Nothing is known to reach it.
# HOW: With interrupts off.
# Entry: the client's record. Exit: nothing.
.section .text.SchedulerRemoveClient, "ax", @progbits
.globl SchedulerRemoveClient
SchedulerRemoveClient:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal osSetIntMask
     li $a0, 0x1
    lw $v1, 0x0($s0)
    beq $v1, $zero, 1f
     addu $a0, $v0, $zero
    lw $v0, 0x4($s0)
    j 2f
     sw $v0, 0x4($v1)
1:
    lw $v0, 0x4($s0)
    lui $at, %hi(retrace_clients)
    sw $v0, %lo(retrace_clients)($at)
2:
    lw $v1, 0x4($s0)
    beq $v1, $zero, 3f
     nop
    lw $v0, 0x0($s0)
    sw $v0, 0x0($v1)
3:
    jal osSetIntMask
     nop
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800706B8 SchedulerTaskThread
# WHAT IT DOES: The second thread: decides what runs on the signal processor.
# HOW: Two kinds of tasks come, pictures and sound, and at the end of each
#   the processor's own message. A picture waits while a sound task runs. A
#   sound task has a running picture stopped; whether that stopped or came to
#   its end before is seen when the message comes, and it is taken up again
#   after the sound. Once the reset button is pressed no picture starts any
#   more, and with fewer than five retraces left no sound. The loop never
#   ends: the words after it, a stack frame's end that nothing reaches, are
#   the compiler's.
# Entry: arg, not used. Exit: never.
.section .text.SchedulerTaskThread, "ax", @progbits
.globl SchedulerTaskThread
SchedulerTaskThread:
    addiu $sp, $sp, -0x30
    sw $s1, 0x1C($sp)
    addu $s1, $zero, $zero
    sw $ra, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s0, 0x18($sp)
1:
    lui $a0, %hi(task_queue)
    addiu $a0, $a0, %lo(task_queue)
    addiu $a1, $sp, 0x10
    jal osRecvMesg
     li $a2, 0x1
    lw $a0, 0x10($sp)
    lw $v1, 0x0($a0)
    li $v0, 0x7
    beq $v1, $v0, 3f
     sltiu $v0, $v1, 0x8
    beq $v0, $zero, 2f
     li $v0, 0x6
    beq $v1, $v0, 7f
     andi $v0, $s1, 0x2
    j 1b
     nop
2:
    li $v0, 0xB
    beq $v1, $v0, 5f
     nop
    j 1b
     nop
3:
    lui $v0, %hi(reset_pressed)
    lw $v0, %lo(reset_pressed)($v0)
    bne $v0, $zero, 1b
     andi $v0, $s1, 0x2
    lw $s2, 0x4($a0)
    beql $v0, $zero, 4f
     ori $s1, $s1, 0x1
    j 1b
     ori $s1, $s1, 0x4
4:
    jal osSetIntMask
     li $a0, 0x1
    jal osWritebackDCacheAll
     addu $s0, $v0, $zero
    jal osSetIntMask
     addu $a0, $s0, $zero
    jal osSpTaskLoad
     addu $a0, $s2, $zero
    jal osSpTaskStartGo
     addu $a0, $s2, $zero
    j 1b
     nop
5:
    lui $v0, %hi(reset_retraces_left)
    lw $v0, %lo(reset_retraces_left)($v0)
    slti $v0, $v0, 0x5
    bne $v0, $zero, 1b
     andi $v0, $s1, 0x1
    lw $s3, 0x8($a0)
    beq $v0, $zero, 6f
     nop
    jal osSpTaskYield
     ori $s1, $s1, 0x8
    j 1b
     nop
6:
    jal osSetIntMask
     li $a0, 0x1
    jal osWritebackDCacheAll
     addu $s0, $v0, $zero
    jal osSetIntMask
     addu $a0, $s0, $zero
    jal osSpTaskLoad
     addu $a0, $s3, $zero
    jal osSpTaskStartGo
     addu $a0, $s3, $zero
    j 1b
     ori $s1, $s1, 0x2
7:
    beq $v0, $zero, 11f
     li $v0, -0x3
    and $s1, $s1, $v0
    andi $v0, $s1, 0x4
    beq $v0, $zero, 9f
     andi $v0, $s1, 0x10
    lui $v0, %hi(reset_pressed)
    lw $v0, %lo(reset_pressed)($v0)
    bne $v0, $zero, 8f
     li $v0, -0x5
    jal osSetIntMask
     li $a0, 0x1
    jal osWritebackDCacheAll
     addu $s0, $v0, $zero
    jal osSetIntMask
     addu $a0, $s0, $zero
    jal osSpTaskLoad
     addu $a0, $s2, $zero
    jal osSpTaskStartGo
     addu $a0, $s2, $zero
    ori $s1, $s1, 0x1
    li $v0, -0x5
8:
    and $s1, $s1, $v0
    andi $v0, $s1, 0x10
9:
    beq $v0, $zero, 10f
     nop
    jal osSpTaskLoad
     addu $a0, $s2, $zero
    jal osSpTaskStartGo
     addu $a0, $s2, $zero
    li $v0, -0x11
    and $s1, $s1, $v0
    ori $s1, $s1, 0x1
10:
    lui $a0, %hi(sound_done_queue)
    addiu $a0, $a0, %lo(sound_done_queue)
    j 14f
     li $a1, 0x6
11:
    andi $v0, $s1, 0x1
    beq $v0, $zero, 1b
     li $v0, -0x2
    and $s1, $s1, $v0
    andi $v0, $s1, 0x8
    beql $v0, $zero, 13f
     ori $s1, $s1, 0x20
    jal osSpTaskYielded
     addu $a0, $s2, $zero
    beql $v0, $zero, 12f
     ori $s1, $s1, 0x20
    ori $s1, $s1, 0x10
12:
    jal osSetIntMask
     li $a0, 0x1
    jal osWritebackDCacheAll
     addu $s0, $v0, $zero
    jal osSetIntMask
     addu $a0, $s0, $zero
    jal osSpTaskLoad
     addu $a0, $s3, $zero
    jal osSpTaskStartGo
     addu $a0, $s3, $zero
    li $v0, -0x9
    and $s1, $s1, $v0
    ori $s1, $s1, 0x2
13:
    andi $v0, $s1, 0x20
    beq $v0, $zero, 1b
     li $v0, -0x21
    and $s1, $s1, $v0
    lui $a0, %hi(picture_done_queue)
    addiu $a0, $a0, %lo(picture_done_queue)
    li $a1, 0x6
14:
    jal osSendMesg
     li $a2, 0x1
    j 1b
     nop
    lw $ra, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 8007091C SchedulerSoundThread
# WHAT IT DOES: The third thread: sees the sound's tasks through, one at a
#   time.
# HOW: Passes each on to the thread that runs them, waits until it has run
#   and tells whoever sent it. The loop never ends: the words after it, a
#   stack frame's end that nothing reaches, are the compiler's.
# Entry: arg, not used. Exit: never.
.section .text.SchedulerSoundThread, "ax", @progbits
.globl SchedulerSoundThread
SchedulerSoundThread:
    addiu $sp, $sp, -0x30
    li $v0, 0xB
    sw $ra, 0x28($sp)
    sw $v0, 0x10($sp)
1:
    lui $a0, %hi(sound_task_queue)
    addiu $a0, $a0, %lo(sound_task_queue)
    addiu $a1, $sp, 0x18
    jal osRecvMesg
     li $a2, 0x1
    lui $a0, %hi(task_queue)
    addiu $a0, $a0, %lo(task_queue)
    addiu $a1, $sp, 0x10
    jal osSendMesg
     li $a2, 0x1
    lui $a0, %hi(sound_done_queue)
    addiu $a0, $a0, %lo(sound_done_queue)
    addiu $a1, $sp, 0x20
    jal osRecvMesg
     li $a2, 0x1
    lw $v0, 0x18($sp)
    lw $a0, 0x40($v0)
    lw $a1, 0x44($v0)
    jal osSendMesg
     li $a2, 0x1
    j 1b
     nop
    lw $ra, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80070990 SchedulerSendSound
# WHAT IT DOES: Hands a sound task to the scheduler.
# HOW: Waits when there is no room in the queue.
# Entry: the task. Exit: nothing.
.section .text.SchedulerSendSound, "ax", @progbits
.globl SchedulerSendSound
SchedulerSendSound:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    addu $a1, $a0, $zero
    lui $a0, %hi(sound_task_queue)
    addiu $a0, $a0, %lo(sound_task_queue)
    jal osSendMesg
     li $a2, 0x1
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800709B8 SchedulerPictureThread
# WHAT IT DOES: The fourth thread: sees each picture through and shows it
#   when it is due.
# HOW: Waits until the picture's framebuffer is not on the screen, has the
#   task run, waits for the processor and the rasteriser. After a picture's
#   last task it tells whoever sent it and swaps. A due time that has passed
#   is first moved up to now; one that lies more than half a counter ahead is
#   waited for. The task is left alone after its sender is told, so what is
#   needed is read before. The first picture shown ends the black screen,
#   once its time is over. The loop never ends: the words after it, a stack
#   frame's end that nothing reaches, are the compiler's.
# Entry: arg, not used. Exit: never.
.section .text.SchedulerPictureThread, "ax", @progbits
.globl SchedulerPictureThread
SchedulerPictureThread:
    addiu $sp, $sp, -0x50
    sw $s2, 0x40($sp)
    li $s2, 0x1
    li $v0, 0x7
    addiu $a0, $sp, 0x20
    lui $a1, %hi(swap_queue)
    addiu $a1, $a1, %lo(swap_queue)
    li $a2, 0x1
    sw $ra, 0x48($sp)
    sw $s3, 0x44($sp)
    sw $s1, 0x3C($sp)
    sw $s0, 0x38($sp)
    jal SchedulerAddClient
     sw $v0, 0x10($sp)
    addiu $s3, $sp, 0x34
1:
    lui $a0, %hi(picture_queue)
    addiu $a0, $a0, %lo(picture_queue)
    addiu $a1, $sp, 0x14
    jal osRecvMesg
     li $a2, 0x1
    lw $v0, 0x14($sp)
    lhu $s0, 0x4C($v0)
    lw $s1, 0x48($v0)
2:
    jal osViGetCurrentFramebuffer
     nop
    beq $v0, $s1, 3f
     nop
    jal osViGetNextFramebuffer
     nop
    bne $v0, $s1, 4f
     addiu $a1, $sp, 0x10
3:
    lui $a0, %hi(swap_queue)
    addiu $a0, $a0, %lo(swap_queue)
    addiu $a1, $sp, 0x30
    jal osRecvMesg
     li $a2, 0x1
    j 2b
     nop
4:
    lui $a0, %hi(task_queue)
    addiu $a0, $a0, %lo(task_queue)
    jal osSendMesg
     li $a2, 0x1
    lui $a0, %hi(picture_done_queue)
    addiu $a0, $a0, %lo(picture_done_queue)
    addu $a1, $s3, $zero
    jal osRecvMesg
     li $a2, 0x1
    lui $a0, %hi(rasteriser_queue)
    addiu $a0, $a0, %lo(rasteriser_queue)
    addu $a1, $s3, $zero
    jal osRecvMesg
     li $a2, 0x1
    lw $v1, 0x14($sp)
    lhu $v0, 0x4E($v1)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 1b
     nop
    lw $a0, 0x40($v1)
    lw $a1, 0x44($v1)
    jal osSendMesg
     li $a2, 0x1
    lui $a0, %hi(retrace_count)
    lh $a0, %lo(retrace_count)($a0)
    j 6f
     sll $v0, $s0, 16
5:
    addu $s0, $v0, $zero
    sll $v0, $v0, 16
6:
    sra $v0, $v0, 16
    subu $v0, $a0, $v0
    andi $v0, $v0, 0xFFF
    sltu $v1, $zero, $v0
    slti $v0, $v0, 0x800
    and $v1, $v1, $v0
    bne $v1, $zero, 5b
     addiu $v0, $s0, 0x1
    lui $v0, %hi(retrace_count)
    lh $v0, %lo(retrace_count)($v0)
    sll $v1, $s0, 16
    sra $v1, $v1, 16
    subu $v0, $v0, $v1
    andi $v0, $v0, 0xFFF
    slti $v0, $v0, 0x801
    bne $v0, $zero, 8f
     nop
    addu $s0, $v1, $zero
7:
    lui $a0, %hi(swap_queue)
    addiu $a0, $a0, %lo(swap_queue)
    addiu $a1, $sp, 0x30
    jal osRecvMesg
     li $a2, 0x1
    lui $v0, %hi(retrace_count)
    lh $v0, %lo(retrace_count)($v0)
    subu $v0, $v0, $s0
    andi $v0, $v0, 0xFFF
    slti $v0, $v0, 0x801
    beq $v0, $zero, 7b
     nop
8:
    jal osViSwapBuffer
     addu $a0, $s1, $zero
    andi $v0, $s2, 0xFF
    beq $v0, $zero, 1b
     nop
    lui $v0, %hi(black_retraces)
    lh $v0, %lo(black_retraces)($v0)
    bne $v0, $zero, 1b
     nop
    lui $v0, %hi(reset_pressed)
    lw $v0, %lo(reset_pressed)($v0)
    bne $v0, $zero, 1b
     addiu $s2, $s2, -0x1
    jal osViBlack
     addu $a0, $zero, $zero
    j 1b
     nop
    lw $ra, 0x48($sp)
    lw $s3, 0x44($sp)
    lw $s2, 0x40($sp)
    lw $s1, 0x3C($sp)
    lw $s0, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @routine 80070B9C SchedulerSendPicture
# WHAT IT DOES: Hands a picture's task to the scheduler.
# HOW: Waits when there is no room in the queue.
# Entry: the task. Exit: nothing.
.section .text.SchedulerSendPicture, "ax", @progbits
.globl SchedulerSendPicture
SchedulerSendPicture:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    addu $a1, $a0, $zero
    lui $a0, %hi(picture_queue)
    addiu $a0, $a0, %lo(picture_queue)
    jal osSendMesg
     li $a2, 0x1
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
