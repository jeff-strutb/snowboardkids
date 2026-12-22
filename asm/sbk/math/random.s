# Chance: a table of 256 bytes read in a ring from three places at once, so a
# recorded race draws the same numbers again.

.set noreorder
.set noat
.set nomacro

# @routine 800430D0 RandomDraw
# WHAT IT DOES: Draws a random number for things that do not touch the race.
# HOW: Steps its own place in the table by one, by two while frame_counter is 0.
# Entry: nothing. Exit: 0 to 255.
.section .text.RandomDraw, "ax", @progbits
.globl RandomDraw
RandomDraw:
    lui $v1, %hi(random_place)
    addiu $v1, $v1, %lo(random_place)
    lhu $t6, 0x0($v1)
    lui $t8, %hi(frame_counter)
    addiu $t7, $t6, 0x1
    sh $t7, 0x0($v1)
    lh $t8, %lo(frame_counter)($t8)
    addiu $t0, $t7, 0x1
    bne $t8, $zero, 1f
     nop
    sh $t0, 0x0($v1)
1:
    lhu $t1, 0x0($v1)
    lui $v0, %hi(random_table)
    andi $t2, $t1, 0xFF
    andi $t3, $t2, 0xFFFF
    sh $t2, 0x0($v1)
    addu $v0, $v0, $t3
    lbu $v0, %lo(random_table)($v0)
    jr $ra
     nop

# @routine 80043120 RandomDrawCourse
# WHAT IT DOES: Draws a random number for things on the course.
# HOW: Steps random_course_place round the table; every race starts it at 0.
# Entry: nothing. Exit: 0 to 255.
.section .text.RandomDrawCourse, "ax", @progbits
.globl RandomDrawCourse
RandomDrawCourse:
    lui $v1, %hi(random_course_place)
    addiu $v1, $v1, %lo(random_course_place)
    lhu $t6, 0x0($v1)
    lui $v0, %hi(random_table)
    addiu $t8, $t6, 0x1
    andi $t9, $t8, 0xFF
    sh $t8, 0x0($v1)
    andi $t0, $t9, 0xFFFF
    sh $t9, 0x0($v1)
    addu $v0, $v0, $t0
    lbu $v0, %lo(random_table)($v0)
    jr $ra
     nop

# @routine 80043154 RandomRestartCourse
# WHAT IT DOES: Starts the course's random numbers again.
# HOW: Sets their place to 0.
# Entry: nothing. Exit: nothing.
.section .text.RandomRestartCourse, "ax", @progbits
.globl RandomRestartCourse
RandomRestartCourse:
    lui $at, %hi(random_course_place)
    jr $ra
     sh $zero, %lo(random_course_place)($at)

# @routine 80043160 RandomDrawRider
# WHAT IT DOES: Draws a random number for one rider.
# HOW: Each rider steps a place of its own round the table, rider_random_place.
# Entry: the rider. Exit: 0 to 255.
.section .text.RandomDrawRider, "ax", @progbits
.globl RandomDrawRider
RandomDrawRider:
    lbu $t6, 0x518($a0)
    lui $v0, %hi(random_table)
    addiu $t7, $t6, 0x1
    andi $t8, $t7, 0xFF
    sb $t7, 0x518($a0)
    addu $v0, $v0, $t8
    lbu $v0, %lo(random_table)($v0)
    jr $ra
     nop

# @routine 80043184 RandomRestart
# WHAT IT DOES: Starts the random numbers again for a recorded race.
# HOW: Sets the frame count frame_counter and both places to 0.
# Entry: nothing. Exit: nothing.
.section .text.RandomRestart, "ax", @progbits
.globl RandomRestart
RandomRestart:
    lui $at, %hi(frame_counter)
    addiu $sp, $sp, -0x18
    sh $zero, %lo(frame_counter)($at)
    sw $ra, 0x14($sp)
    lui $at, %hi(random_place)
    jal RandomRestartCourse
     sh $zero, %lo(random_place)($at)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
