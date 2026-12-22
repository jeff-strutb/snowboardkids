# The game's tasks: what runs once a game frame. A task is one part of the
# game that goes on (a menu, the race, the pause window), with up to three
# routines to call each frame. Also here: the readings of the controllers as
# the game sees them, and the wait for a free frame to draw.

.set noreorder
.set noat
.set nomacro

# @routine 80098D80 TaskReset
# WHAT IT DOES: Empties the task list, forgets the controllers' readings and
#   marks both frames free. Runs once, at the start.
# HOW: Every task goes on the free stack; then all counters and readings are
#   zeroed and the drawing lists emptied.
# Entry: nothing. Exit: nothing.
.section .text.TaskReset, "ax", @progbits
.globl TaskReset
TaskReset:
    lui $a1, %hi(task_list)
    addiu $a1, $a1, %lo(task_list)
    addiu $sp, $sp, -0x18
    lui $v1, %hi(task_free_stack)
    lui $v0, %hi(task_pool)
    lui $a0, %hi(task_count)
    sw $ra, 0x14($sp)
    sw $zero, 0x4($a1)
    sb $zero, 0x14($a1)
    addiu $a0, $a0, %lo(task_count)
    addiu $v0, $v0, %lo(task_pool)
    addiu $v1, $v1, %lo(task_free_stack)
1:
    sw $v0, 0x0($v1)
    addiu $v0, $v0, 0x28
    sltu $at, $v0, $a0
    bne $at, $zero, 1b
     addiu $v1, $v1, 0x4
    lui $at, %hi(task_count)
    sb $zero, %lo(task_count)($at)
    lui $at, %hi(frame_counter)
    sh $zero, %lo(frame_counter)($at)
    lui $at, %hi(frames_free)
    li $t6, 0x2
    sb $t6, %lo(frames_free)($at)
    lui $at, %hi(drawing_off)
    sb $zero, %lo(drawing_off)($at)
    lui $at, %hi(frame_next)
    sb $zero, %lo(frame_next)($at)
    lui $at, %hi(buttons_held)
    sw $zero, %lo(buttons_held)($at)
    lui $at, %hi(buttons_held_before)
    sw $zero, %lo(buttons_held_before)($at)
    lui $at, %hi(buttons_pressed)
    sw $zero, %lo(buttons_pressed)($at)
    lui $at, %hi(pad_stick_x)
    sb $zero, %lo(pad_stick_x)($at)
    lui $at, %hi(pad_stick_y)
    sb $zero, %lo(pad_stick_y)($at)
    lui $at, %hi(buttons_held+0x4)
    sw $zero, %lo(buttons_held+0x4)($at)
    lui $at, %hi(buttons_held_before+0x4)
    sw $zero, %lo(buttons_held_before+0x4)($at)
    lui $at, %hi(buttons_pressed+0x4)
    sw $zero, %lo(buttons_pressed+0x4)($at)
    lui $at, %hi(pad_stick_x+0x1)
    sb $zero, %lo(pad_stick_x+0x1)($at)
    lui $at, %hi(pad_stick_y+0x1)
    sb $zero, %lo(pad_stick_y+0x1)($at)
    lui $at, %hi(buttons_held+0x8)
    sw $zero, %lo(buttons_held+0x8)($at)
    lui $at, %hi(buttons_held_before+0x8)
    sw $zero, %lo(buttons_held_before+0x8)($at)
    lui $at, %hi(buttons_pressed+0x8)
    sw $zero, %lo(buttons_pressed+0x8)($at)
    lui $at, %hi(pad_stick_x+0x2)
    sb $zero, %lo(pad_stick_x+0x2)($at)
    lui $at, %hi(pad_stick_y+0x2)
    sb $zero, %lo(pad_stick_y+0x2)($at)
    lui $at, %hi(buttons_held+0xC)
    sw $zero, %lo(buttons_held+0xC)($at)
    lui $at, %hi(buttons_held_before+0xC)
    sw $zero, %lo(buttons_held_before+0xC)($at)
    lui $at, %hi(buttons_pressed+0xC)
    sw $zero, %lo(buttons_pressed+0xC)($at)
    lui $at, %hi(pad_stick_x+0x3)
    sb $zero, %lo(pad_stick_x+0x3)($at)
    lui $at, %hi(pad_stick_y+0x3)
    jal DrawQueueEmpty
     sb $zero, %lo(pad_stick_y+0x3)($at)
    jal DrawListsEmpty
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80098EAC TaskRunFrame
# WHAT IT DOES: One frame of the game: takes the controllers' readings, runs
#   every task and has the frame drawn.
# HOW: The stick is cut to 45, made even by a table and turned into four more
#   buttons, which come on past 26 and go off below 8. A held button repeats
#   each frame once anything has been held for 9 frames. Tasks made in the last
#   frame are let in first, then each running one has its steps called.
# Entry: nothing. Exit: nothing; buttons_held to buttons_repeating hold the readings,
#   current_task is the running task while its steps run.
.section .text.TaskRunFrame, "ax", @progbits
.globl TaskRunFrame
TaskRunFrame:
    lui $v0, %hi(frame_counter)
    addiu $v0, $v0, %lo(frame_counter)
    lh $t6, 0x0($v0)
    addiu $sp, $sp, -0x20
    addiu $t7, $t6, 0x1
    sw $ra, 0x1C($sp)
    andi $t8, $t7, 0xFFF
    sw $s0, 0x18($sp)
    jal DrawQueueEmpty
     sh $t8, 0x0($v0)
    jal DrawListsEmpty
     nop
    jal SoundRequestsClear
     nop
    lui $t2, %hi(buttons_held_before)
    lui $a0, %hi(buttons_held)
    lui $a1, %hi(controllers_pads)
    lui $a3, %hi(pad_stick_x)
    lui $t0, %hi(pad_stick_y)
    lui $t3, %hi(buttons_pressed)
    lui $t1, %hi(buttons_held_time)
    lui $a2, %hi(buttons_repeating)
    lui $t4, %hi(stick_curve)
    addiu $t4, $t4, %lo(stick_curve)
    addiu $a2, $a2, %lo(buttons_repeating)
    addiu $t1, $t1, %lo(buttons_held_time)
    addiu $t3, $t3, %lo(buttons_pressed)
    addiu $t0, $t0, %lo(pad_stick_y)
    addiu $a3, $a3, %lo(pad_stick_x)
    addiu $a1, $a1, %lo(controllers_pads)
    addiu $a0, $a0, %lo(buttons_held)
    addiu $t2, $t2, %lo(buttons_held_before)
    lui $s0, 0xFFFF                      # 0xFFFF0000
    li $ra, -0x2D
    li $t5, 0x2D
1:
    lw $v0, 0x0($a0)
    lhu $t7, 0x0($a1)
    lb $v1, 0x2($a1)
    and $t9, $v0, $s0
    sw $t9, 0x0($a0)
    or $t8, $t9, $t7
    slti $at, $v1, 0x2E
    sw $t8, 0x0($a0)
    bne $at, $zero, 2f
     sw $v0, 0x0($t2)
    sb $t5, 0x2($a1)
    lb $v1, 0x2($a1)
    nop
2:
    slti $at, $v1, -0x2D
    beq $at, $zero, 3f
     nop
    sb $ra, 0x2($a1)
3:
    lb $v0, 0x3($a1)
    nop
    slti $at, $v0, 0x2E
    bne $at, $zero, 4f
     slti $at, $v0, -0x2D
    sb $t5, 0x3($a1)
    lb $v0, 0x3($a1)
    nop
    slti $at, $v0, -0x2D
4:
    beq $at, $zero, 5f
     nop
    sb $ra, 0x3($a1)
    lb $v0, 0x3($a1)
    nop
5:
    lb $v1, 0x2($a1)
    addiu $a1, $a1, 0x6
    bltz $v1, 6f
     subu $t7, $t4, $v1
    addu $t9, $t4, $v1
    lb $t6, 0x0($t9)
    b 7f
     sb $t6, 0x0($a3)
6:
    lb $t8, 0x0($t7)
    nop
    subu $t9, $zero, $t8
    sb $t9, 0x0($a3)
7:
    bltz $v0, 8f
     subu $t8, $t4, $v0
    addu $t6, $t4, $v0
    lb $t7, 0x0($t6)
    b 9f
     sb $t7, 0x0($t0)
8:
    lb $t9, 0x0($t8)
    nop
    subu $t6, $zero, $t9
    sb $t6, 0x0($t0)
9:
    lb $v0, 0x0($a3)
    addiu $a3, $a3, 0x1
    slti $at, $v0, 0x1B
    bne $at, $zero, 10f
     slti $at, $v0, -0x1A
    lw $t7, 0x0($a0)
    lui $at, 0x4                         # 0x00040000
    or $t8, $t7, $at
    sw $t8, 0x0($a0)
    slti $at, $v0, -0x1A
10:
    beq $at, $zero, 11f
     nop
    lw $t9, 0x0($a0)
    lui $at, 0x8                         # 0x00080000
    or $t6, $t9, $at
    sw $t6, 0x0($a0)
11:
    lb $v1, 0x0($t0)
    addiu $t0, $t0, 0x1
    slti $at, $v1, 0x1B
    bne $at, $zero, 12f
     slti $at, $v1, -0x1A
    lw $t7, 0x0($a0)
    lui $at, 0x1                         # 0x00010000
    or $t8, $t7, $at
    sw $t8, 0x0($a0)
    slti $at, $v1, -0x1A
12:
    beq $at, $zero, 13f
     slti $at, $v0, 0x8
    lw $t9, 0x0($a0)
    lui $at, 0x2                         # 0x00020000
    or $t6, $t9, $at
    sw $t6, 0x0($a0)
    slti $at, $v0, 0x8
13:
    beq $at, $zero, 14f
     slti $at, $v0, -0x7
    lw $t7, 0x0($a0)
    lui $at, 0xFFFB                      # 0xFFFBFFFF
    ori $at, $at, 0xFFFF
    and $t8, $t7, $at
    sw $t8, 0x0($a0)
    slti $at, $v0, -0x7
14:
    bne $at, $zero, 15f
     slti $at, $v1, 0x8
    lw $t9, 0x0($a0)
    lui $at, 0xFFF7                      # 0xFFF7FFFF
    ori $at, $at, 0xFFFF
    and $t6, $t9, $at
    sw $t6, 0x0($a0)
    slti $at, $v1, 0x8
15:
    beq $at, $zero, 16f
     slti $at, $v1, -0x7
    lw $t7, 0x0($a0)
    lui $at, 0xFFFE                      # 0xFFFEFFFF
    ori $at, $at, 0xFFFF
    and $t8, $t7, $at
    sw $t8, 0x0($a0)
    slti $at, $v1, -0x7
16:
    bne $at, $zero, 17f
     nop
    lw $t9, 0x0($a0)
    lui $at, 0xFFFD                      # 0xFFFDFFFF
    ori $at, $at, 0xFFFF
    and $t6, $t9, $at
    sw $t6, 0x0($a0)
17:
    lw $t7, 0x0($t2)
    lw $v0, 0x0($a0)
    nor $t8, $t7, $zero
    and $t9, $t8, $v0
    bne $v0, $zero, 18f
     sw $t9, 0x0($t3)
    sb $zero, 0x0($t1)
    b 20f
     sw $v0, 0x0($a2)
18:
    lbu $v1, 0x0($t1)
    nop
    slti $at, $v1, 0x9
    bne $at, $zero, 19f
     addiu $t6, $v1, 0x1
    b 20f
     sw $v0, 0x0($a2)
19:
    lw $t7, 0x0($t3)
    sb $t6, 0x0($t1)
    sw $t7, 0x0($a2)
20:
    lui $t8, %hi(buttons_held_time)
    addiu $t8, $t8, %lo(buttons_held_time)
    addiu $a2, $a2, 0x4
    addiu $t2, $t2, 0x4
    addiu $a0, $a0, 0x4
    addiu $t3, $t3, 0x4
    bne $a2, $t8, 1b
     addiu $t1, $t1, 0x1
    lui $t9, %hi(task_list+0x4)
    lw $v0, %lo(task_list+0x4)($t9)
    lui $s0, %hi(current_task)
    addiu $s0, $s0, %lo(current_task)
    beq $v0, $zero, 23f
     sw $v0, 0x0($s0)
    li $v1, 0x2
21:
    lhu $t6, 0x16($v0)
    nop
    bne $v1, $t6, 22f
     nop
    sh $zero, 0x16($v0)
    lw $v0, 0x0($s0)
    nop
22:
    lw $t7, 0x4($v0)
    nop
    sw $t7, 0x0($s0)
    bne $t7, $zero, 21b
     move $v0, $t7
    lui $t8, %hi(task_list+0x4)
    lw $t8, %lo(task_list+0x4)($t8)
    nop
    sw $t8, 0x0($s0)
23:
    lw $v0, 0x0($s0)
    nop
    beq $v0, $zero, 28f
     nop
24:
    lhu $t9, 0x16($v0)
    nop
    bne $t9, $zero, 27f
     nop
    lw $v1, 0x8($v0)
    nop
    beq $v1, $zero, 25f
     nop
    jalr $v1
     nop
    lw $v0, 0x0($s0)
    nop
25:
    lw $v1, 0xC($v0)
    nop
    beq $v1, $zero, 26f
     nop
    jalr $v1
     nop
    lw $v0, 0x0($s0)
    nop
26:
    lw $v1, 0x10($v0)
    nop
    beq $v1, $zero, 27f
     nop
    jalr $v1
     nop
    lw $v0, 0x0($s0)
    nop
27:
    lw $t6, 0x4($v0)
    nop
    sw $t6, 0x0($s0)
    bne $t6, $zero, 24b
     move $v0, $t6
28:
    jal TaskDrawFrame
     nop
    jal SoundRequestsPlay
     nop
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80099288 TaskDrawFrame
# WHAT IT DOES: Has the frame drawn, if it is time and one is free to build.
# HOW: Builds nothing while draw_wait counts down or drawing_off is set. After
#   one is built the other frame is next.
# Entry: nothing. Exit: 0 when the frame it wanted was still in use, else 1
#   (the caller does not look).
.section .text.TaskDrawFrame, "ax", @progbits
.globl TaskDrawFrame
TaskDrawFrame:
    lui $a1, %hi(draw_wait)
    addiu $a1, $a1, %lo(draw_wait)
    lbu $v0, 0x0($a1)
    addiu $sp, $sp, -0x18
    bne $v0, $zero, 4f
     sw $ra, 0x14($sp)
    lui $t6, %hi(drawing_off)
    lbu $t6, %lo(drawing_off)($t6)
    lui $v0, %hi(frame_next)
    bne $t6, $zero, 5f
     addiu $v0, $v0, %lo(frame_next)
    lbu $a0, 0x0($v0)
    lui $t8, %hi(frames+0x66)
    sll $t7, $a0, 2
    subu $t7, $t7, $a0
    sll $t7, $t7, 4
    addu $t7, $t7, $a0
    sll $t7, $t7, 2
    subu $t7, $t7, $a0
    sll $t7, $t7, 4
    addu $t7, $t7, $a0
    sll $t7, $t7, 5
    addu $t8, $t8, $t7
    lbu $t8, %lo(frames+0x66)($t8)
    lui $v1, %hi(frames_free)
    bne $t8, $zero, 3f
     addiu $v1, $v1, %lo(frames_free)
    lbu $t9, 0x0($v1)
    nop
    blez $t9, 2f
     nop
    jal FrameBuild
     nop
    lui $v1, %hi(frames_free)
    addiu $v1, $v1, %lo(frames_free)
    lui $v0, %hi(frame_next)
    lbu $t1, 0x0($v1)
    addiu $v0, $v0, %lo(frame_next)
    lui $t0, %hi(draw_wait_length)
    lbu $t0, %lo(draw_wait_length)($t0)
    lbu $t3, 0x0($v0)
    lui $a1, %hi(draw_wait)
    addiu $a1, $a1, %lo(draw_wait)
    addiu $t2, $t1, -0x1
    sb $t2, 0x0($v1)
    beq $t3, $zero, 1f
     sb $t0, 0x0($a1)
    b 5f
     sb $zero, 0x0($v0)
1:
    li $t4, 0x1
    b 5f
     sb $t4, 0x0($v0)
2:
    b 6f
     move $v0, $zero
3:
    b 6f
     move $v0, $zero
4:
    addiu $t5, $v0, -0x1
    sb $t5, 0x0($a1)
5:
    li $v0, 0x1
6:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80099384 TaskAdd
# WHAT IT DOES: Takes a free task and puts it on the list.
# HOW: Cleared byte by byte, then linked in after the last task of its
#   priority or higher.
# Entry: its priority, which the caller has still to write into it.
#   Exit: the task, or NULL when all eight are in use.
.section .text.TaskAdd, "ax", @progbits
.globl TaskAdd
TaskAdd:
    lui $a3, %hi(task_count)
    addiu $a3, $a3, %lo(task_count)
    lbu $v0, 0x0($a3)
    move $a1, $a0
    slti $at, $v0, 0x8
    bne $at, $zero, 1f
     sll $t6, $v0, 2
    jr $ra
     move $v0, $zero
1:
    lui $v1, %hi(task_free_stack)
    addu $v1, $v1, $t6
    lw $v1, %lo(task_free_stack)($v1)
    move $a0, $zero
    li $v0, 0x28
    move $a2, $v1
2:
    addiu $a0, $a0, 0x4
    sb $zero, 0x0($a2)
    sb $zero, 0x1($a2)
    sb $zero, 0x2($a2)
    sb $zero, 0x3($a2)
    bne $a0, $v0, 2b
     addiu $a2, $a2, 0x4
    lbu $t7, 0x0($a3)
    lui $v0, %hi(task_list)
    addiu $t8, $t7, 0x1
    addiu $a0, $v0, %lo(task_list)
    sb $t8, 0x0($a3)
    lw $t9, 0x4($a0)
    lui $t0, %hi(task_list)
    beq $t9, $zero, 4f
     addiu $t0, $t0, %lo(task_list)
    lw $v0, 0x4($t0)
    nop
3:
    lbu $t1, 0x14($v0)
    nop
    slt $at, $t1, $a1
    bne $at, $zero, 4f
     nop
    move $a0, $v0
    lw $v0, 0x4($v0)
    nop
    bne $v0, $zero, 3b
     nop
4:
    sw $a0, 0x0($v1)
    lw $t2, 0x4($a0)
    nop
    sw $t2, 0x4($v1)
    lw $v0, 0x4($a0)
    nop
    beq $v0, $zero, 5f
     nop
    sw $v1, 0x0($v0)
5:
    sw $v1, 0x4($a0)
    move $v0, $v1
    jr $ra
     nop

# @routine 80099464 TaskRemove
# WHAT IT DOES: Takes every task with an id off the list.
# HOW: Unlinks each and pushes it on the free stack. Its own links stay, so
#   the walk goes on from it.
# Entry: the id. Exit: nothing.
.section .text.TaskRemove, "ax", @progbits
.globl TaskRemove
TaskRemove:
    lui $v0, %hi(task_list+0x4)
    lw $v0, %lo(task_list+0x4)($v0)
    lui $a2, %hi(task_free_stack)
    beq $v0, $zero, 4f
     addiu $a2, $a2, %lo(task_free_stack)
    lui $a1, %hi(task_count)
    addiu $a1, $a1, %lo(task_count)
1:
    lbu $t6, 0x15($v0)
    nop
    bne $a0, $t6, 3f
     nop
    lw $t7, 0x4($v0)
    lw $t8, 0x0($v0)
    nop
    sw $t7, 0x4($t8)
    lw $v1, 0x4($v0)
    nop
    beq $v1, $zero, 2f
     nop
    lw $t9, 0x0($v0)
    nop
    sw $t9, 0x0($v1)
2:
    lbu $t0, 0x0($a1)
    nop
    addiu $t1, $t0, -0x1
    andi $t2, $t1, 0xFF
    sll $t3, $t2, 2
    addu $t4, $a2, $t3
    sb $t1, 0x0($a1)
    sw $v0, 0x0($t4)
3:
    lw $v0, 0x4($v0)
    nop
    bne $v0, $zero, 1b
     nop
4:
    jr $ra
     nop

# @routine 800994F4 TaskStart
# WHAT IT DOES: Starts a task; it runs from the next frame on.
# HOW: Does nothing when all eight are in use.
# Entry: its id, its first step, its priority. Exit: nothing.
.section .text.TaskStart, "ax", @progbits
.globl TaskStart
TaskStart:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    sw $a1, 0x1C($sp)
    sw $a2, 0x20($sp)
    jal TaskAdd
     move $a0, $a2
    beq $v0, $zero, 1f
     lw $ra, 0x14($sp)
    lw $t6, 0x18($sp)
    li $t9, 0x2
    sb $t6, 0x15($v0)
    lw $t7, 0x1C($sp)
    nop
    sw $t7, 0x8($v0)
    lw $t8, 0x20($sp)
    sh $t9, 0x16($v0)
    sb $t8, 0x14($v0)
    lw $ra, 0x14($sp)
1:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8009954C TaskEnd
# WHAT IT DOES: Ends every task with an id.
# HOW: Passes it on to TaskRemove.
# Entry: the id. Exit: nothing.
.section .text.TaskEnd, "ax", @progbits
.globl TaskEnd
TaskEnd:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal TaskRemove
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8009956C TaskSetStep
# WHAT IT DOES: Sets one of the running task's three steps.
# HOW: Any other number is ignored.
# Entry: the routine; which step, 0 to 2. Exit: nothing.
.section .text.TaskSetStep, "ax", @progbits
.globl TaskSetStep
TaskSetStep:
    beq $a1, $zero, 1f
     lui $t6, %hi(current_task)
    li $at, 0x1
    beq $a1, $at, 2f
     lui $t7, %hi(current_task)
    li $at, 0x2
    beq $a1, $at, 3f
     lui $t8, %hi(current_task)
    jr $ra
     nop
1:
    lw $t6, %lo(current_task)($t6)
    jr $ra
     sw $a0, 0x8($t6)
2:
    lw $t7, %lo(current_task)($t7)
    jr $ra
     sw $a0, 0xC($t7)
3:
    lw $t8, %lo(current_task)($t8)
    nop
    sw $a0, 0x10($t8)
    jr $ra
     nop

# @routine 800995C0 TaskClearStep
# WHAT IT DOES: Takes away one of the running task's three steps. Nothing is
#   known to reach it.
# HOW: Any other number is ignored.
# Entry: which step, 0 to 2. Exit: nothing.
.section .text.TaskClearStep, "ax", @progbits
.globl TaskClearStep
TaskClearStep:
    beq $a0, $zero, 1f
     lui $t6, %hi(current_task)
    li $at, 0x1
    beq $a0, $at, 2f
     lui $t7, %hi(current_task)
    li $at, 0x2
    beq $a0, $at, 3f
     lui $t8, %hi(current_task)
    jr $ra
     nop
1:
    lw $t6, %lo(current_task)($t6)
    jr $ra
     sw $zero, 0x8($t6)
2:
    lw $t7, %lo(current_task)($t7)
    jr $ra
     sw $zero, 0xC($t7)
3:
    lw $t8, %lo(current_task)($t8)
    nop
    sw $zero, 0x10($t8)
    jr $ra
     nop

# @routine 80099614 TaskPause
# WHAT IT DOES: Pauses a task.
# HOW: Only the first one with the id.
# Entry: the id. Exit: nothing.
.section .text.TaskPause, "ax", @progbits
.globl TaskPause
TaskPause:
    lui $v0, %hi(task_list+0x4)
    lw $v0, %lo(task_list+0x4)($v0)
    li $t7, 0x1
    beq $v0, $zero, 3f
     nop
1:
    lbu $t6, 0x15($v0)
    nop
    bne $a0, $t6, 2f
     nop
    jr $ra
     sh $t7, 0x16($v0)
2:
    lw $v0, 0x4($v0)
    nop
    bne $v0, $zero, 1b
     nop
3:
    jr $ra
     nop

# @routine 80099658 TaskResume
# WHAT IT DOES: Lets a paused task go on, from the next frame.
# HOW: Only the first one with the id.
# Entry: the id. Exit: nothing.
.section .text.TaskResume, "ax", @progbits
.globl TaskResume
TaskResume:
    lui $v0, %hi(task_list+0x4)
    lw $v0, %lo(task_list+0x4)($v0)
    li $t7, 0x2
    beq $v0, $zero, 3f
     nop
1:
    lbu $t6, 0x15($v0)
    nop
    bne $a0, $t6, 2f
     nop
    jr $ra
     sh $t7, 0x16($v0)
2:
    lw $v0, 0x4($v0)
    nop
    bne $v0, $zero, 1b
     nop
3:
    jr $ra
     nop
