# The moments of a run on a time trial that are shown again after it. Each
# course has a list of places on its way; when the rider gets to one, the frame
# and all of his record are kept, so the replay can cut to any of them.

.set noreorder
.set noat
.set nomacro

# @routine 80072E10 ReplayMomentsInit
# WHAT IT DOES: Makes the course's list ready for a run and takes memory for
#   the records.
# HOW: Marks every moment as not reached and counts them; one record each.
# Entry: the course in course. Exit: nothing.
.section .text.ReplayMomentsInit, "ax", @progbits
.globl ReplayMomentsInit
ReplayMomentsInit:
    lui $t6, %hi(course)
    lh $t6, %lo(course)($t6)
    lui $v0, %hi(replay_moments)
    sll $t7, $t6, 2
    addu $v0, $v0, $t7
    addiu $sp, $sp, -0x18
    lw $v0, %lo(replay_moments)($v0)
    sw $ra, 0x14($sp)
    move $v1, $zero
    li $a1, -0x1
    li $a0, -0x2
1:
    lh $t8, 0x0($v0)
    nop
    beq $a0, $t8, 2f
     nop
    sh $a1, 0x0($v0)
    addiu $v0, $v0, 0x10
    b 1b
     addiu $v1, $v1, 0x1
2:
    beq $v1, $zero, 3f
     sll $a0, $v1, 2
    subu $a0, $a0, $v1
    sll $a0, $a0, 5
    addu $a0, $a0, $v1
    sll $a0, $a0, 2
    subu $a0, $a0, $v1
    jal MemoryTake
     sll $a0, $a0, 2
    lui $at, %hi(loaded_blocks+0x58)
    sh $v0, %lo(loaded_blocks+0x58)($at)
3:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80072E98 ReplayMomentsKeep
# WHAT IT DOES: Keeps the moment when the first rider gets to one of the
#   places.
# HOW: Writes the run's frame into the list and copies the rider's whole
#   record. A moment is kept only the first time, and only while the run is
#   recorded.
# Entry: the course in course. Exit: nothing.
.section .text.ReplayMomentsKeep, "ax", @progbits
.globl ReplayMomentsKeep
ReplayMomentsKeep:
    addiu $sp, $sp, -0x38
    lui $t6, %hi(course)
    lh $t6, %lo(course)($t6)
    sw $s0, 0x18($sp)
    lui $s0, %hi(replay_moments)
    sll $t7, $t6, 2
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    addu $s0, $s0, $t7
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s1, 0x1C($sp)
    lui $s3, %hi(riders)
    lui $s4, %hi(loaded_blocks)
    lw $s0, %lo(replay_moments)($s0)
    sw $ra, 0x34($sp)
    sw $s2, 0x20($sp)
    move $s1, $zero
    addiu $s4, $s4, %lo(loaded_blocks)
    addiu $s3, $s3, %lo(riders)
    li $s5, -0x2
    li $s6, -0x1
1:
    lh $v0, 0x0($s0)
    nop
    beq $s5, $v0, 4f
     lw $ra, 0x34($sp)
    bne $s6, $v0, 3f
     nop
    lh $t8, 0x2($s0)
    lh $t9, 0x502($s3)
    nop
    bne $t8, $t9, 3f
     nop
    lh $a0, 0x56($s4)
    jal MemoryAddress
     nop
    lw $t0, 0x0($v0)
    sll $s2, $s1, 2
    slti $at, $t0, 0x1194
    beq $at, $zero, 3f
     subu $s2, $s2, $s1
    lw $t1, 0x0($v0)
    sll $s2, $s2, 5
    addu $s2, $s2, $s1
    sll $s2, $s2, 2
    sh $t1, 0x0($s0)
    lh $a0, 0x58($s4)
    subu $s2, $s2, $s1
    jal MemoryAddress
     sll $s2, $s2, 2
    addu $t2, $v0, $s2
    move $t5, $s3
    addiu $t4, $s3, 0x60C
2:
    lw $at, 0x0($t5)
    addiu $t5, $t5, 0xC
    sw $at, 0x0($t2)
    lw $at, -0x8($t5)
    addiu $t2, $t2, 0xC
    sw $at, -0x8($t2)
    lw $at, -0x4($t5)
    bne $t5, $t4, 2b
     sw $at, -0x4($t2)
3:
    addiu $s0, $s0, 0x10
    b 1b
     addiu $s1, $s1, 0x1
    lw $ra, 0x34($sp)
4:
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    lw $s5, 0x2C($sp)
    lw $s6, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 80072FC4 ReplayMomentsNext
# WHAT IT DOES: Cuts the replay to the next moment that was kept.
# HOW: Puts the rider's record back, winds the run to its frame, stands the
#   camera at its place and takes the moment off the list.
# Entry: the course in course. Exit: 1, or 0 when none is left.
.section .text.ReplayMomentsNext, "ax", @progbits
.globl ReplayMomentsNext
ReplayMomentsNext:
    lui $t6, %hi(course)
    lh $t6, %lo(course)($t6)
    lui $v1, %hi(replay_moments)
    sll $t7, $t6, 2
    addu $v1, $v1, $t7
    addiu $sp, $sp, -0x20
    lw $v1, %lo(replay_moments)($v1)
    sw $ra, 0x14($sp)
    move $a1, $zero
    li $a2, -0x1
    li $a0, -0x2
1:
    lh $v0, 0x0($v1)
    nop
    beq $a0, $v0, 4f
     nop
    beq $a2, $v0, 3f
     nop
    lui $a0, %hi(loaded_blocks+0x58)
    lh $a0, %lo(loaded_blocks+0x58)($a0)
    sw $v1, 0x18($sp)
    jal MemoryAddress
     sw $a1, 0x1C($sp)
    lw $a1, 0x1C($sp)
    lui $t8, %hi(riders)
    sll $t9, $a1, 2
    subu $t9, $t9, $a1
    sll $t9, $t9, 5
    addu $t9, $t9, $a1
    sll $t9, $t9, 2
    subu $t9, $t9, $a1
    sll $t9, $t9, 2
    addu $t0, $v0, $t9
    addiu $t3, $t0, 0x60C
    addiu $t8, $t8, %lo(riders)
2:
    lw $at, 0x0($t0)
    addiu $t0, $t0, 0xC
    sw $at, 0x0($t8)
    lw $at, -0x8($t0)
    addiu $t8, $t8, 0xC
    sw $at, -0x8($t8)
    lw $at, -0x4($t0)
    bne $t0, $t3, 2b
     sw $at, -0x4($t8)
    lui $a0, %hi(run_tape)
    lh $a0, %lo(run_tape)($a0)
    jal MemoryAddress
     nop
    lw $v1, 0x18($sp)
    li $a2, -0x1
    lh $t4, 0x0($v1)
    lui $at, %hi(camera_fixed_x)
    sw $t4, 0x0($v0)
    lw $t5, 0x4($v1)
    sh $a2, 0x0($v1)
    sw $t5, %lo(camera_fixed_x)($at)
    lw $t6, 0x8($v1)
    lui $at, %hi(camera_fixed_y)
    sw $t6, %lo(camera_fixed_y)($at)
    lw $t7, 0xC($v1)
    lui $at, %hi(camera_fixed_z)
    move $a0, $zero
    li $a1, 0x7
    jal CameraForceMode
     sw $t7, %lo(camera_fixed_z)($at)
    b 5f
     li $v0, 0x1
3:
    addiu $v1, $v1, 0x10
    b 1b
     addiu $a1, $a1, 0x1
4:
    move $v0, $zero
5:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 800730EC ReplayMomentsAny
# WHAT IT DOES: Whether any moment was kept.
# HOW: Goes through the list.
# Entry: the course in course. Exit: 1 or 0.
.section .text.ReplayMomentsAny, "ax", @progbits
.globl ReplayMomentsAny
ReplayMomentsAny:
    lui $t6, %hi(course)
    lh $t6, %lo(course)($t6)
    lui $v0, %hi(replay_moments)
    sll $t7, $t6, 2
    addu $v0, $v0, $t7
    lw $v0, %lo(replay_moments)($v0)
    li $a1, -0x1
    li $a0, -0x2
1:
    lh $v1, 0x0($v0)
    nop
    beq $a0, $v1, 3f
     nop
    beq $a1, $v1, 2f
     nop
    jr $ra
     li $v0, 0x1
2:
    b 1b
     addiu $v0, $v0, 0x10
3:
    move $v0, $zero
    jr $ra
     nop
