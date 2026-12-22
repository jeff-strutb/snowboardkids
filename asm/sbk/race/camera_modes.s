# The camera's modes: the ride behind a rider, the view before the start, the
# turn around him at the goal, and the slides between two given views. Each
# mode has a routine that starts it; most run the mode's own routine at once
# and leave it in the camera for the next frames.

.set noreorder
.set noat
.set nomacro

# @routine 8006E2B4 CameraIdleInit
# WHAT IT DOES: Mode 0: the camera is left as it is.
# HOW: Empty; it is the first entry of the table of modes.
# Entry: nothing. Exit: nothing.
.section .text.CameraIdleInit, "ax", @progbits
.globl CameraIdleInit
CameraIdleInit:
    jr $ra
     nop

# @routine 8006E2BC CameraIdleRun
# WHAT IT DOES: Nothing. Nothing is known to reach it.
# HOW: Empty, like the routine before it.
# Entry: nothing. Exit: nothing.
.section .text.CameraIdleRun, "ax", @progbits
.globl CameraIdleRun
CameraIdleRun:
    jr $ra
     nop

# @routine 8006E2C4 CameraChaseInit
# WHAT IT DOES: Mode 1: puts the camera behind the rider and follows him.
# HOW: The eye goes 0x400000 back from the rider, turned as he is; with bit
#   10 of flags he rides the other way round and it goes to the other side.
#   Then the following routine is set and run once.
# Entry: the camera in current_camera. Exit: nothing.
.section .text.CameraChaseInit, "ax", @progbits
.globl CameraChaseInit
CameraChaseInit:
    addiu $sp, $sp, -0x58
    lui $v1, %hi(current_camera)
    addiu $v1, $v1, %lo(current_camera)
    lw $v0, 0x0($v1)
    lui $t6, 0x40                        # 0x00400000
    sw $ra, 0x14($sp)
    sw $zero, 0x30($sp)
    sw $zero, 0x2C($sp)
    sw $t6, 0x34($sp)
    lhu $t7, 0x0($v0)
    li $t0, 0x60C
    multu $t7, $t0
    lui $a3, %hi(riders)
    addiu $a3, $a3, %lo(riders)
    lui $t2, 0xFFC0                      # 0xFFC00000
    mflo $t8
    addu $a2, $a3, $t8
    lw $t9, 0x2FC($a2)
    nop
    andi $t1, $t9, 0x400
    beq $t1, $zero, 1f
     nop
    sw $t2, 0x34($sp)
    lhu $t3, 0x0($v0)
    nop
    sll $t4, $t3, 2
    subu $t4, $t4, $t3
    sll $t4, $t4, 5
    addu $t4, $t4, $t3
    sll $t4, $t4, 2
    subu $t4, $t4, $t3
    sll $t4, $t4, 2
    addu $a2, $a3, $t4
1:
    lh $a1, 0x2EC($a2)
    jal TurnY
     addiu $a0, $sp, 0x38
    addiu $a0, $sp, 0x38
    addiu $a1, $sp, 0x2C
    jal TurnPoint
     addiu $a2, $sp, 0x20
    lui $v1, %hi(current_camera)
    addiu $v1, $v1, %lo(current_camera)
    lw $v0, 0x0($v1)
    li $t0, 0x60C
    lhu $t5, 0x0($v0)
    lui $a3, %hi(riders)
    multu $t5, $t0
    addiu $a3, $a3, %lo(riders)
    mflo $t6
    addu $t7, $a3, $t6
    lw $t8, 0x290($t7)
    nop
    sw $t8, 0xC($v0)
    lw $v0, 0x0($v1)
    nop
    lhu $t9, 0x0($v0)
    nop
    multu $t9, $t0
    mflo $t1
    addu $t2, $a3, $t1
    lw $t3, 0x294($t2)
    nop
    sw $t3, 0x10($v0)
    lw $v0, 0x0($v1)
    nop
    lhu $t4, 0x0($v0)
    nop
    multu $t4, $t0
    mflo $t5
    addu $t6, $a3, $t5
    lw $t7, 0x298($t6)
    nop
    sw $t7, 0x14($v0)
    lw $v0, 0x0($v1)
    lw $t3, 0x20($sp)
    lhu $t8, 0x0($v0)
    nop
    multu $t8, $t0
    mflo $t9
    addu $t1, $a3, $t9
    lw $t2, 0x290($t1)
    nop
    addu $t4, $t2, $t3
    sw $t4, 0x18($v0)
    lw $v0, 0x0($v1)
    lw $t9, 0x24($sp)
    lhu $t5, 0x0($v0)
    nop
    multu $t5, $t0
    mflo $t6
    addu $t7, $a3, $t6
    lw $t8, 0x294($t7)
    nop
    addu $t1, $t8, $t9
    sw $t1, 0x1C($v0)
    lw $v0, 0x0($v1)
    lw $t6, 0x28($sp)
    lhu $t2, 0x0($v0)
    nop
    multu $t2, $t0
    mflo $t3
    addu $t4, $a3, $t3
    lw $t5, 0x298($t4)
    nop
    addu $t7, $t5, $t6
    sw $t7, 0x20($v0)
    lw $v0, 0x0($v1)
    nop
    lhu $t8, 0x0($v0)
    nop
    multu $t8, $t0
    mflo $t9
    addu $t1, $a3, $t9
    lw $t2, 0x1C($t1)
    nop
    sw $t2, 0x94($v0)
    lw $v0, 0x0($v1)
    nop
    lhu $t3, 0x0($v0)
    nop
    multu $t3, $t0
    lui $t3, 0x12C                       # 0x012C0000
    mflo $t4
    addu $t5, $a3, $t4
    lw $t6, 0x20($t5)
    lui $t5, %hi(CameraChaseRun)
    sw $t6, 0x98($v0)
    lw $v0, 0x0($v1)
    addiu $t5, $t5, %lo(CameraChaseRun)
    lhu $t7, 0x0($v0)
    nop
    multu $t7, $t0
    mflo $t8
    addu $t9, $a3, $t8
    lw $t1, 0x24($t9)
    nop
    sw $t1, 0x9C($v0)
    lw $t2, 0x0($v1)
    nop
    sw $zero, 0x24($t2)
    lw $t4, 0x0($v1)
    nop
    sw $t3, 0x28($t4)
    lw $t6, 0x0($v1)
    nop
    sw $t5, 0x2C($t6)
    lw $t7, 0x0($v1)
    nop
    lw $t9, 0x2C($t7)
    nop
    jalr $t9
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x58
    jr $ra
     nop

# @routine 8006E534 CameraChaseRun
# WHAT IT DOES: Follows the rider like something pulled on a string.
# HOW: The target goes half the way to the rider. The eye stays where it is
#   unless it is too close or too far: first it is kept 0x400000 away along
#   the ground, then between 0x458000 and 0x460000 in all, less what nearer
#   takes off. It is held 0x40000 under the ground's height at least, unless
#   bit 12 of flags is set. With bit 11 set, raise sinks to 0 and nearer
#   grows to 0x280000, a sixth of the way each frame.
# Entry: the camera in current_camera. Exit: nothing.
.section .text.CameraChaseRun, "ax", @progbits
.globl CameraChaseRun
CameraChaseRun:
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    addiu $sp, $sp, -0x78
    sw $ra, 0x1C($sp)
    bne $t6, $zero, 12f
     sw $s0, 0x18($sp)
    lui $s0, %hi(current_camera)
    addiu $s0, $s0, %lo(current_camera)
    lw $t0, 0x0($s0)
    lui $t9, %hi(riders+0x290)
    lhu $t7, 0x0($t0)
    lw $v0, 0xC($t0)
    sll $t8, $t7, 2
    subu $t8, $t8, $t7
    sll $t8, $t8, 5
    addu $t8, $t8, $t7
    sll $t8, $t8, 2
    subu $t8, $t8, $t7
    sll $t8, $t8, 2
    addu $t9, $t9, $t8
    lw $t9, %lo(riders+0x290)($t9)
    nop
    subu $t6, $t9, $v0
    sra $t7, $t6, 1
    addu $t8, $v0, $t7
    sw $t8, 0xC($t0)
    lw $t0, 0x0($s0)
    lui $t7, %hi(riders+0x294)
    lhu $t9, 0x0($t0)
    lw $v1, 0x10($t0)
    sll $t6, $t9, 2
    subu $t6, $t6, $t9
    sll $t6, $t6, 5
    addu $t6, $t6, $t9
    sll $t6, $t6, 2
    subu $t6, $t6, $t9
    sll $t6, $t6, 2
    addu $t7, $t7, $t6
    lw $t7, %lo(riders+0x294)($t7)
    nop
    subu $t8, $t7, $v1
    sra $t9, $t8, 1
    addu $t6, $v1, $t9
    sw $t6, 0x10($t0)
    lw $t0, 0x0($s0)
    lui $t9, %hi(riders+0x298)
    lhu $t7, 0x0($t0)
    lw $t1, 0x14($t0)
    sll $t8, $t7, 2
    subu $t8, $t8, $t7
    sll $t8, $t8, 5
    addu $t8, $t8, $t7
    sll $t8, $t8, 2
    subu $t8, $t8, $t7
    sll $t8, $t8, 2
    addu $t9, $t9, $t8
    lw $t9, %lo(riders+0x298)($t9)
    nop
    subu $t6, $t9, $t1
    sra $t7, $t6, 1
    addu $t8, $t1, $t7
    sw $t8, 0x14($t0)
    lw $t0, 0x0($s0)
    nop
    lw $t2, 0x18($t0)
    nop
    sw $t2, 0x64($sp)
    lw $t3, 0x1C($t0)
    nop
    sw $t3, 0x60($sp)
    lw $t4, 0x20($t0)
    nop
    sw $t4, 0x5C($sp)
    lw $t6, 0x10($t0)
    lw $t9, 0xC($t0)
    subu $t7, $t6, $t3
    sw $t7, 0x6C($sp)
    lw $t8, 0x14($t0)
    subu $a3, $t9, $t2
    sra $a2, $a3, 31
    subu $t5, $t8, $t4
    sw $t5, 0x68($sp)
    sw $a2, 0x30($sp)
    move $a0, $a2
    sw $a3, 0x34($sp)
    jal __ll_mul
     move $a1, $a3
    lw $a3, 0x68($sp)
    sw $v0, 0x48($sp)
    sra $a2, $a3, 31
    sw $a2, 0x28($sp)
    move $a0, $a2
    sw $v1, 0x4C($sp)
    sw $a3, 0x2C($sp)
    jal __ll_mul
     move $a1, $a3
    lw $t7, 0x4C($sp)
    lw $t6, 0x48($sp)
    addu $a1, $v1, $t7
    sltu $at, $a1, $t7
    addu $a0, $at, $v0
    jal SquareRoot
     addu $a0, $a0, $t6
    bne $v0, $zero, 1f
     move $t1, $v0
    li $t8, 0x0
    li $t9, 0x1
    li $t1, 0x1
    sw $t9, 0x2C($sp)
    sw $t8, 0x28($sp)
1:
    lui $at, 0x40                        # 0x00400000
    slt $at, $t1, $at
    beq $at, $zero, 2f
     lw $a3, 0x6C($sp)
    lw $a0, 0x30($sp)
    lw $a1, 0x34($sp)
    li $a2, 0x0
    lui $a3, 0x40                        # 0x00400000
    jal __ll_mul
     sw $t1, 0x58($sp)
    lw $a3, 0x58($sp)
    move $a0, $v0
    sra $a2, $a3, 31
    sw $a2, 0x30($sp)
    move $a1, $v1
    jal __ll_div
     sw $a3, 0x34($sp)
    lw $a0, 0x28($sp)
    lw $a1, 0x2C($sp)
    sw $v1, 0x70($sp)
    li $a2, 0x0
    jal __ll_mul
     lui $a3, 0x40                        # 0x00400000
    lw $a2, 0x30($sp)
    lw $a3, 0x34($sp)
    move $a0, $v0
    jal __ll_div
     move $a1, $v1
    lw $t0, 0x0($s0)
    lw $a1, 0x70($sp)
    lw $t9, 0xC($t0)
    nop
    subu $t6, $t9, $a1
    sw $t6, 0x64($sp)
    lw $t7, 0x14($t0)
    sra $t6, $a1, 31
    subu $t8, $t7, $v1
    sw $t8, 0x5C($sp)
    sra $t8, $v1, 31
    sw $t8, 0x28($sp)
    sw $t6, 0x30($sp)
    sw $v1, 0x2C($sp)
    sw $a1, 0x34($sp)
    lw $a3, 0x6C($sp)
2:
    nop
    sra $a2, $a3, 31
    sw $a2, 0x20($sp)
    move $a0, $a2
    sw $a3, 0x24($sp)
    jal __ll_mul
     move $a1, $a3
    lw $a2, 0x30($sp)
    lw $a3, 0x34($sp)
    sw $v0, 0x40($sp)
    sw $v1, 0x44($sp)
    move $a0, $a2
    jal __ll_mul
     move $a1, $a3
    lw $a2, 0x28($sp)
    lw $a3, 0x2C($sp)
    sw $v0, 0x48($sp)
    sw $v1, 0x4C($sp)
    move $a0, $a2
    jal __ll_mul
     move $a1, $a3
    lw $t7, 0x4C($sp)
    lw $t6, 0x48($sp)
    addu $t9, $v1, $t7
    sltu $at, $t9, $t7
    lw $t7, 0x44($sp)
    addu $t8, $at, $v0
    addu $t8, $t8, $t6
    addu $a1, $t9, $t7
    lw $t6, 0x40($sp)
    sltu $at, $a1, $t7
    addu $a0, $at, $t8
    jal SquareRoot
     addu $a0, $a0, $t6
    lw $t0, 0x0($s0)
    lui $t8, 0x46                        # 0x00460000
    lw $a0, 0x24($t0)
    move $t1, $v0
    subu $t2, $t8, $a0
    slt $at, $t2, $v0
    beq $at, $zero, 3f
     lui $t9, 0x45                        # 0x00450000
    lw $a0, 0x30($sp)
    lw $a1, 0x34($sp)
    move $a3, $t2
    sra $a2, $t2, 31
    jal __ll_mul
     sw $t1, 0x58($sp)
    lw $a3, 0x58($sp)
    move $a0, $v0
    sra $a2, $a3, 31
    sw $a2, 0x30($sp)
    move $a1, $v1
    jal __ll_div
     sw $a3, 0x34($sp)
    lw $t8, 0x0($s0)
    sw $v1, 0x70($sp)
    lw $t6, 0x24($t8)
    lui $t7, 0x46                        # 0x00460000
    lw $a0, 0x20($sp)
    lw $a1, 0x24($sp)
    subu $a3, $t7, $t6
    jal __ll_mul
     sra $a2, $a3, 31
    lw $a2, 0x30($sp)
    lw $a3, 0x34($sp)
    move $a0, $v0
    jal __ll_div
     move $a1, $v1
    lw $t7, 0x0($s0)
    sw $v1, 0x6C($sp)
    lw $t6, 0x24($t7)
    lui $t9, 0x46                        # 0x00460000
    lw $a0, 0x28($sp)
    lw $a1, 0x2C($sp)
    subu $a3, $t9, $t6
    jal __ll_mul
     sra $a2, $a3, 31
    lw $a2, 0x30($sp)
    lw $a3, 0x34($sp)
    move $a0, $v0
    jal __ll_div
     move $a1, $v1
    lw $t0, 0x0($s0)
    lw $t9, 0x70($sp)
    lw $t7, 0xC($t0)
    nop
    subu $t6, $t7, $t9
    sw $t6, 0x64($sp)
    lw $t7, 0x6C($sp)
    lw $t8, 0x10($t0)
    nop
    subu $t9, $t8, $t7
    sw $t9, 0x60($sp)
    lw $t6, 0x14($t0)
    nop
    subu $t7, $t6, $v1
    b 4f
     sw $t7, 0x5C($sp)
3:
    ori $t9, $t9, 0x8000
    subu $t2, $t9, $a0
    slt $at, $v0, $t2
    beq $at, $zero, 4f
     move $a3, $t2
    lw $a0, 0x30($sp)
    lw $a1, 0x34($sp)
    sra $a2, $t2, 31
    jal __ll_mul
     sw $t1, 0x58($sp)
    lw $a3, 0x58($sp)
    move $a0, $v0
    sra $a2, $a3, 31
    sw $a2, 0x30($sp)
    move $a1, $v1
    jal __ll_div
     sw $a3, 0x34($sp)
    lw $t9, 0x0($s0)
    sw $v1, 0x70($sp)
    lw $t6, 0x24($t9)
    lui $t7, 0x45                        # 0x00458000
    ori $t7, $t7, 0x8000
    lw $a0, 0x20($sp)
    lw $a1, 0x24($sp)
    subu $a3, $t7, $t6
    jal __ll_mul
     sra $a2, $a3, 31
    lw $a2, 0x30($sp)
    lw $a3, 0x34($sp)
    move $a0, $v0
    jal __ll_div
     move $a1, $v1
    lw $t7, 0x0($s0)
    sw $v1, 0x6C($sp)
    lw $t6, 0x24($t7)
    lui $t8, 0x45                        # 0x00458000
    ori $t8, $t8, 0x8000
    lw $a0, 0x28($sp)
    lw $a1, 0x2C($sp)
    subu $a3, $t8, $t6
    jal __ll_mul
     sra $a2, $a3, 31
    lw $a2, 0x30($sp)
    lw $a3, 0x34($sp)
    move $a0, $v0
    jal __ll_div
     move $a1, $v1
    lw $t0, 0x0($s0)
    lw $t8, 0x70($sp)
    lw $t7, 0xC($t0)
    nop
    subu $t6, $t7, $t8
    sw $t6, 0x64($sp)
    lw $t7, 0x6C($sp)
    lw $t9, 0x10($t0)
    nop
    subu $t8, $t9, $t7
    sw $t8, 0x60($sp)
    lw $t6, 0x14($t0)
    nop
    subu $t7, $t6, $v1
    sw $t7, 0x5C($sp)
4:
    lhu $t8, 0x0($t0)
    li $t1, 0x60C
    multu $t8, $t1
    lui $a3, %hi(riders)
    addiu $a3, $a3, %lo(riders)
    lw $a1, 0x64($sp)
    lw $a2, 0x5C($sp)
    mflo $t6
    addu $v0, $a3, $t6
    lw $t9, 0x2FC($v0)
    nop
    andi $t7, $t9, 0x1000
    bne $t7, $zero, 5f
     nop
    lh $a0, 0x502($v0)
    jal GroundCellFind
     nop
    sll $a0, $v0, 16
    sra $t8, $a0, 16
    lw $a1, 0x64($sp)
    lw $a2, 0x5C($sp)
    jal GroundHeight
     move $a0, $t8
    lw $t6, 0x60($sp)
    lui $at, 0xFFFC                      # 0xFFFC0000
    addu $a0, $v0, $at
    slt $at, $t6, $a0
    beq $at, $zero, 5f
     nop
    sw $a0, 0x60($sp)
5:
    lw $t0, 0x0($s0)
    lw $t9, 0x64($sp)
    lw $t2, 0x18($t0)
    li $t1, 0x60C
    addu $t7, $t2, $t9
    subu $t8, $t7, $t2
    sw $t8, 0x18($t0)
    lw $t0, 0x0($s0)
    lw $t6, 0x60($sp)
    lw $t3, 0x1C($t0)
    lui $a3, %hi(riders)
    addu $t9, $t3, $t6
    subu $t7, $t9, $t3
    sw $t7, 0x1C($t0)
    lw $t0, 0x0($s0)
    lw $t8, 0x5C($sp)
    lw $t4, 0x20($t0)
    addiu $a3, $a3, %lo(riders)
    addu $t6, $t4, $t8
    subu $t9, $t6, $t4
    sw $t9, 0x20($t0)
    lw $t0, 0x0($s0)
    lui $v0, 0x12C                       # 0x012C0000
    lhu $t7, 0x0($t0)
    lui $at, 0x9                         # 0x00090000
    multu $t7, $t1
    mflo $t8
    addu $t6, $a3, $t8
    lw $t9, 0x2FC($t6)
    nop
    andi $t7, $t9, 0x800
    beq $t7, $zero, 6f
     nop
    move $v0, $zero
6:
    lw $v1, 0x28($t0)
    ori $at, $at, 0x6001
    subu $v0, $v0, $v1
    slt $at, $v0, $at
    bne $at, $zero, 7f
     nop
    lui $v0, 0x9                         # 0x00096000
    ori $v0, $v0, 0x6000
7:
    bgez $v0, 8f
     li $at, 0x6
    div $zero, $v0, $at
    mflo $v0
    nop
    nop
8:
    addu $t6, $v1, $v0
    sw $t6, 0x28($t0)
    lw $t0, 0x0($s0)
    move $v0, $zero
    lhu $t9, 0x0($t0)
    lui $v1, 0xFFFE                      # 0xFFFE0000
    multu $t9, $t1
    mflo $t7
    addu $t8, $a3, $t7
    lw $t6, 0x2FC($t8)
    nop
    andi $t9, $t6, 0x800
    beq $t9, $zero, 9f
     nop
    lui $v0, 0x28                        # 0x00280000
9:
    lw $a0, 0x24($t0)
    ori $v1, $v1, 0xC000
    subu $v0, $v0, $a0
    slt $at, $v0, $v1
    beq $at, $zero, 10f
     nop
    move $v0, $v1
10:
    blez $v0, 11f
     li $at, 0x6
    div $zero, $v0, $at
    mflo $v0
    nop
    nop
11:
    addu $t8, $a0, $v0
    sw $t8, 0x24($t0)
12:
    lui $s0, %hi(current_camera)
    addiu $s0, $s0, %lo(current_camera)
    lw $t0, 0x0($s0)
    li $t1, 0x60C
    lhu $t6, 0x0($t0)
    lui $a3, %hi(riders)
    multu $t6, $t1
    addiu $a3, $a3, %lo(riders)
    mflo $t9
    addu $t7, $a3, $t9
    lw $t8, 0x1C($t7)
    nop
    sw $t8, 0x94($t0)
    lw $t0, 0x0($s0)
    nop
    lhu $t6, 0x0($t0)
    nop
    multu $t6, $t1
    mflo $t9
    addu $t7, $a3, $t9
    lw $t8, 0x20($t7)
    nop
    sw $t8, 0x98($t0)
    lw $t0, 0x0($s0)
    nop
    lhu $t6, 0x0($t0)
    nop
    multu $t6, $t1
    mflo $t9
    addu $t7, $a3, $t9
    lw $t8, 0x24($t7)
    jal CameraViewByTargetChase
     sw $t8, 0x9C($t0)
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x78

# @routine 8006EC64 CameraFrozenInit
# WHAT IT DOES: Mode 2: the camera is left as it is.
# HOW: Empty; it is the third entry of the table of modes.
# Entry: nothing. Exit: nothing.
.section .text.CameraFrozenInit, "ax", @progbits
.globl CameraFrozenInit
CameraFrozenInit:
    jr $ra
     nop

# @routine 8006EC6C CameraFrozenRun
# WHAT IT DOES: Nothing. Nothing is known to reach it.
# HOW: Empty, like the routine before it.
# Entry: nothing. Exit: nothing.
.section .text.CameraFrozenRun, "ax", @progbits
.globl CameraFrozenRun
CameraFrozenRun:
    jr $ra
     nop

# @routine 8006EC74 CameraStartInit
# WHAT IT DOES: Mode 3: starts the camera's way to its place at the start.
# HOW: Sets the routine and runs it once.
# Entry: the camera in current_camera. Exit: nothing.
.section .text.CameraStartInit, "ax", @progbits
.globl CameraStartInit
CameraStartInit:
    lui $v0, %hi(current_camera)
    addiu $v0, $v0, %lo(current_camera)
    lw $t7, 0x0($v0)
    addiu $sp, $sp, -0x18
    lui $t6, %hi(CameraStartRun)
    sw $ra, 0x14($sp)
    addiu $t6, $t6, %lo(CameraStartRun)
    sw $t6, 0x2C($t7)
    lw $t8, 0x0($v0)
    nop
    lw $t9, 0x2C($t8)
    nop
    jalr $t9
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8006ECBC CameraStartRun
# WHAT IT DOES: Moves the camera to the course's place, looking at the rider.
# HOW: The target goes half the way to him; raise goes toward 0x640000 by
#   0x10000 at most, the eye by 0xC000 at most along each axis.
# Entry: the camera in current_camera. Exit: nothing.
.section .text.CameraStartRun, "ax", @progbits
.globl CameraStartRun
CameraStartRun:
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    addiu $sp, $sp, -0x18
    bne $t6, $zero, 9f
     sw $ra, 0x14($sp)
    lui $t2, %hi(current_camera)
    addiu $t2, $t2, %lo(current_camera)
    lw $v0, 0x0($t2)
    li $t0, 0x60C
    lhu $t7, 0x0($v0)
    lui $a3, %hi(riders)
    multu $t7, $t0
    addiu $a3, $a3, %lo(riders)
    lw $a0, 0xC($v0)
    lui $at, 0x1                         # 0x00010001
    ori $at, $at, 0x1
    mflo $t8
    addu $t9, $a3, $t8
    lw $t5, 0x290($t9)
    nop
    subu $t6, $t5, $a0
    sra $t7, $t6, 1
    addu $t8, $a0, $t7
    sw $t8, 0xC($v0)
    lw $v0, 0x0($t2)
    lui $a0, 0xFFFF                      # 0xFFFF0000
    lhu $t9, 0x0($v0)
    lw $a1, 0x10($v0)
    multu $t9, $t0
    mflo $t5
    addu $t6, $a3, $t5
    lw $t7, 0x294($t6)
    nop
    subu $t8, $t7, $a1
    sra $t9, $t8, 1
    addu $t5, $a1, $t9
    sw $t5, 0x10($v0)
    lw $v0, 0x0($t2)
    nop
    lhu $t6, 0x0($v0)
    lw $a2, 0x14($v0)
    multu $t6, $t0
    lui $t0, %hi(course)
    addiu $t0, $t0, %lo(course)
    mflo $t7
    addu $t8, $a3, $t7
    lw $t9, 0x298($t8)
    lui $t8, 0x64                        # 0x00640000
    subu $t5, $t9, $a2
    sra $t6, $t5, 1
    addu $t7, $a2, $t6
    sw $t7, 0x14($v0)
    lw $v0, 0x0($t2)
    lui $a2, 0xFFFF                      # 0xFFFF4000
    lw $t1, 0x28($v0)
    ori $a2, $a2, 0x4000
    subu $v1, $t8, $t1
    slt $at, $v1, $at
    bne $at, $zero, 1f
     slt $at, $v1, $a0
    lui $v1, 0x1                         # 0x00010000
    slt $at, $v1, $a0
1:
    beq $at, $zero, 2f
     addu $t9, $t1, $v1
    move $v1, $a0
    addu $t9, $t1, $v1
2:
    sw $t9, 0x28($v0)
    lh $t5, 0x0($t0)
    li $t3, 0x48
    multu $t5, $t3
    lui $a3, %hi(course_info)
    lw $v0, 0x0($t2)
    addiu $a3, $a3, %lo(course_info)
    lw $a0, 0x18($v0)
    ori $t4, $zero, 0xC001
    mflo $t6
    addu $t7, $a3, $t6
    lw $t8, 0x2C($t7)
    nop
    subu $v1, $t8, $a0
    slt $at, $v1, $t4
    bne $at, $zero, 3f
     slt $at, $v1, $a2
    ori $v1, $zero, 0xC000
    slt $at, $v1, $a2
3:
    beq $at, $zero, 4f
     addu $t9, $a0, $v1
    move $v1, $a2
    addu $t9, $a0, $v1
4:
    sw $t9, 0x18($v0)
    lh $t5, 0x0($t0)
    lw $v0, 0x0($t2)
    multu $t5, $t3
    lw $a1, 0x1C($v0)
    mflo $t6
    addu $t7, $a3, $t6
    lw $t8, 0x30($t7)
    nop
    subu $v1, $t8, $a1
    slt $at, $v1, $t4
    bne $at, $zero, 5f
     slt $at, $v1, $a2
    ori $v1, $zero, 0xC000
    slt $at, $v1, $a2
5:
    beq $at, $zero, 6f
     addu $t9, $a1, $v1
    move $v1, $a2
    addu $t9, $a1, $v1
6:
    sw $t9, 0x1C($v0)
    lh $t5, 0x0($t0)
    lw $v0, 0x0($t2)
    multu $t5, $t3
    lw $a0, 0x20($v0)
    mflo $t6
    addu $t7, $a3, $t6
    lw $t8, 0x34($t7)
    nop
    subu $v1, $t8, $a0
    slt $at, $v1, $t4
    bne $at, $zero, 7f
     slt $at, $v1, $a2
    ori $v1, $zero, 0xC000
    slt $at, $v1, $a2
7:
    beq $at, $zero, 8f
     addu $t9, $a0, $v1
    move $v1, $a2
    addu $t9, $a0, $v1
8:
    sw $t9, 0x20($v0)
9:
    jal CameraViewByTarget
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8006EED4 CameraWatchInit
# WHAT IT DOES: Mode 4: the camera stops and only turns after the rider.
# HOW: Sets the routine and runs it once.
# Entry: the camera in current_camera. Exit: nothing.
.section .text.CameraWatchInit, "ax", @progbits
.globl CameraWatchInit
CameraWatchInit:
    lui $v0, %hi(current_camera)
    addiu $v0, $v0, %lo(current_camera)
    lw $t7, 0x0($v0)
    addiu $sp, $sp, -0x18
    lui $t6, %hi(CameraWatchRun)
    sw $ra, 0x14($sp)
    addiu $t6, $t6, %lo(CameraWatchRun)
    sw $t6, 0x2C($t7)
    lw $t8, 0x0($v0)
    nop
    lw $t9, 0x2C($t8)
    nop
    jalr $t9
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8006EF1C CameraWatchRun
# WHAT IT DOES: Looks after the rider from where the camera stands.
# HOW: The target goes half the way to him each frame.
# Entry: the camera in current_camera. Exit: nothing.
.section .text.CameraWatchRun, "ax", @progbits
.globl CameraWatchRun
CameraWatchRun:
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    addiu $sp, $sp, -0x18
    bne $t6, $zero, 1f
     sw $ra, 0x14($sp)
    lui $a2, %hi(current_camera)
    addiu $a2, $a2, %lo(current_camera)
    lw $v0, 0x0($a2)
    li $t0, 0x60C
    lhu $t7, 0x0($v0)
    lui $a3, %hi(riders)
    multu $t7, $t0
    addiu $a3, $a3, %lo(riders)
    lw $v1, 0xC($v0)
    mflo $t8
    addu $t9, $a3, $t8
    lw $t1, 0x290($t9)
    nop
    subu $t2, $t1, $v1
    sra $t3, $t2, 1
    addu $t4, $v1, $t3
    sw $t4, 0xC($v0)
    lw $v0, 0x0($a2)
    nop
    lhu $t5, 0x0($v0)
    lw $a0, 0x10($v0)
    multu $t5, $t0
    mflo $t6
    addu $t7, $a3, $t6
    lw $t8, 0x294($t7)
    nop
    subu $t9, $t8, $a0
    sra $t1, $t9, 1
    addu $t2, $a0, $t1
    sw $t2, 0x10($v0)
    lw $v0, 0x0($a2)
    nop
    lhu $t3, 0x0($v0)
    lw $a1, 0x14($v0)
    multu $t3, $t0
    mflo $t4
    addu $t5, $a3, $t4
    lw $t6, 0x298($t5)
    nop
    subu $t7, $t6, $a1
    sra $t8, $t7, 1
    addu $t9, $a1, $t8
    sw $t9, 0x14($v0)
1:
    jal CameraViewByTarget
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8006EFF4 CameraGoalInit
# WHAT IT DOES: Mode 5: the view of a rider at the goal.
# HOW: Sets the routine and runs it once. The timer is set to 150, but the
#   routine never looks at it.
# Entry: the camera in current_camera. Exit: nothing.
.section .text.CameraGoalInit, "ax", @progbits
.globl CameraGoalInit
CameraGoalInit:
    lui $v0, %hi(current_camera)
    addiu $v0, $v0, %lo(current_camera)
    lw $t7, 0x0($v0)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, 0x96
    sh $t6, 0xA0($t7)
    lw $t9, 0x0($v0)
    lui $t8, %hi(CameraGoalRun)
    addiu $t8, $t8, %lo(CameraGoalRun)
    sw $t8, 0x2C($t9)
    lw $t0, 0x0($v0)
    nop
    lw $t9, 0x2C($t0)
    nop
    jalr $t9
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8006F048 CameraGoalRun
# WHAT IT DOES: Goes around the rider to a side where nobody is in the way.
# HOW: Marks the eighths of the circle in which other riders stand within
#   0x3C0000. Then it takes the first of eight turns that is free, the first
#   being an eighth and a quarter off his back, and goes there by 0x20 a
#   frame at most, half the way to a distance of 0x300000. If none were free
#   it would read past the table; three others cannot fill it. Bit 5 of the
#   race's flags starts the turn around him.
# Entry: the camera in current_camera. Exit: nothing.
.section .text.CameraGoalRun, "ax", @progbits
.globl CameraGoalRun
CameraGoalRun:
    addiu $sp, $sp, -0x88
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    sw $ra, 0x3C($sp)
    sw $fp, 0x38($sp)
    sw $s7, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    bne $t6, $zero, 11f
     sw $s0, 0x18($sp)
    lui $t1, %hi(current_camera)
    lw $t1, %lo(current_camera)($t1)
    li $fp, 0x60C
    lhu $t7, 0x0($t1)
    lui $s7, %hi(riders)
    multu $t7, $fp
    addiu $s7, $s7, %lo(riders)
    lw $v0, 0xC($t1)
    lui $s4, %hi(rider_count)
    addiu $s4, $s4, %lo(rider_count)
    move $s3, $zero
    move $s0, $zero
    mflo $t8
    addu $t9, $s7, $t8
    lw $t2, 0x290($t9)
    nop
    subu $t3, $t2, $v0
    sra $t4, $t3, 1
    addu $t5, $v0, $t4
    sw $t5, 0xC($t1)
    lui $t1, %hi(current_camera)
    lw $t1, %lo(current_camera)($t1)
    nop
    lhu $t6, 0x0($t1)
    lw $v1, 0x10($t1)
    multu $t6, $fp
    mflo $t7
    addu $t8, $s7, $t7
    lw $t9, 0x294($t8)
    nop
    subu $t2, $t9, $v1
    sra $t3, $t2, 1
    addu $t4, $v1, $t3
    sw $t4, 0x10($t1)
    lui $t1, %hi(current_camera)
    lw $t1, %lo(current_camera)($t1)
    nop
    lhu $t5, 0x0($t1)
    lw $a0, 0x14($t1)
    multu $t5, $fp
    mflo $t6
    addu $t7, $s7, $t6
    lw $t8, 0x298($t7)
    nop
    subu $t9, $t8, $a0
    sra $t2, $t9, 1
    addu $t3, $a0, $t2
    sw $t3, 0x14($t1)
    lui $t1, %hi(current_camera)
    lw $t1, %lo(current_camera)($t1)
    lb $t9, 0x0($s4)
    lhu $t4, 0x0($t1)
    nop
    multu $t4, $fp
    mflo $t5
    addu $t6, $s7, $t5
    lh $s6, 0x2EC($t6)
    nop
    addiu $s6, $s6, -0x300
    sll $t7, $s6, 16
    blez $t9, 5f
     sra $s6, $t7, 16
    li $s5, 0x60C
1:
    lhu $t0, 0x0($t1)
    nop
    beq $s0, $t0, 3f
     nop
    multu $t0, $fp
    mflo $t2
    addu $v0, $s7, $t2
    lw $t4, 0x1C($v0)
    multu $s0, $s5
    lw $t6, 0x24($v0)
    mflo $t3
    addu $v1, $s7, $t3
    lw $t5, 0x1C($v1)
    lw $t7, 0x24($v1)
    subu $s1, $t4, $t5
    sra $a2, $s1, 31
    sw $a2, 0x40($sp)
    move $a0, $a2
    sw $s1, 0x44($sp)
    move $a1, $s1
    move $a3, $s1
    jal __ll_mul
     subu $s2, $t6, $t7
    sra $a2, $s2, 31
    sw $a2, 0x40($sp)
    move $a0, $a2
    sw $v0, 0x58($sp)
    sw $v1, 0x5C($sp)
    sw $s2, 0x44($sp)
    move $a1, $s2
    jal __ll_mul
     move $a3, $s2
    lw $t9, 0x5C($sp)
    lw $t8, 0x58($sp)
    addu $t3, $v1, $t9
    sltu $at, $t3, $t9
    addu $t2, $at, $v0
    addu $t2, $t2, $t8
    slti $at, $t2, 0xE11
    beq $at, $zero, 3f
     slti $at, $t2, 0xE10
    bne $at, $zero, 2f
     move $a0, $s1
    b 4f
     lb $t7, 0x0($s4)
2:
    jal DirectionOfLine
     move $a1, $s2
    addiu $t6, $v0, 0x800
    subu $t7, $t6, $s6
    addiu $t8, $t7, 0x100
    andi $t9, $t8, 0xFFF
    sra $t2, $t9, 9
    sll $t3, $t2, 16
    sra $t4, $t3, 16
    li $t5, 0x1
    sllv $t6, $t5, $t4
    or $s3, $s3, $t6
3:
    lb $t7, 0x0($s4)
4:
    addiu $s0, $s0, 0x1
    lui $t1, %hi(current_camera)
    lw $t1, %lo(current_camera)($t1)
    slt $at, $s0, $t7
    bne $at, $zero, 1b
     nop
    move $s0, $zero
5:
    lui $v0, %hi(camera_goal_eighths)
    addiu $v0, $v0, %lo(camera_goal_eighths)
    li $v1, 0x8
6:
    lbu $t8, 0x0($v0)
    li $t9, 0x1
    sllv $t2, $t9, $t8
    and $t3, $t2, $s3
    beq $t3, $zero, 7f
     sll $t5, $s0, 1
    addiu $s0, $s0, 0x1
    bne $s0, $v1, 6b
     addiu $v0, $v0, 0x1
    sll $t5, $s0, 1
7:
    lui $t4, %hi(camera_goal_turns)
    addu $t4, $t4, $t5
    lh $t4, %lo(camera_goal_turns)($t4)
    lw $a0, 0xC($t1)
    addu $s6, $s6, $t4
    sll $t6, $s6, 16
    lw $a1, 0x14($t1)
    lw $a2, 0x18($t1)
    lw $a3, 0x20($t1)
    jal DirectionBetween
     sra $s6, $t6, 16
    subu $a0, $s6, $v0
    andi $t8, $a0, 0xFFF
    sll $a1, $t8, 16
    sll $t0, $v0, 16
    sll $s0, $t8, 16
    sra $t3, $a1, 16
    sra $t9, $t0, 16
    sra $t2, $s0, 16
    slti $at, $t3, 0x801
    move $t0, $t9
    bne $at, $zero, 8f
     move $s0, $t2
    addiu $s0, $t3, -0x1000
    sll $t5, $s0, 16
    sra $s0, $t5, 16
8:
    slti $at, $s0, 0x21
    bne $at, $zero, 9f
     lui $t9, %hi(current_camera)
    li $s0, 0x20
9:
    slti $at, $s0, -0x20
    beq $at, $zero, 10f
     lui $t1, %hi(current_camera)
    li $s0, -0x20
10:
    addu $s0, $s0, $t0
    lw $t9, %lo(current_camera)($t9)
    sll $t6, $s0, 16
    sra $s0, $t6, 16
    sh $s0, 0x92($t9)
    lw $t1, %lo(current_camera)($t1)
    nop
    lw $t8, 0x18($t1)
    lw $t2, 0xC($t1)
    lw $t3, 0x20($t1)
    lw $t5, 0x14($t1)
    subu $a3, $t8, $t2
    sra $a2, $a3, 31
    sw $a2, 0x40($sp)
    move $a0, $a2
    sw $a3, 0x44($sp)
    move $a1, $a3
    jal __ll_mul
     subu $s2, $t3, $t5
    sra $a2, $s2, 31
    sw $a2, 0x40($sp)
    move $a0, $a2
    sw $v0, 0x50($sp)
    sw $v1, 0x54($sp)
    sw $s2, 0x44($sp)
    move $a1, $s2
    jal __ll_mul
     move $a3, $s2
    lw $t5, 0x54($sp)
    lw $t4, 0x50($sp)
    addu $a1, $v1, $t5
    sltu $at, $a1, $t5
    addu $a0, $at, $v0
    jal SquareRoot
     addu $a0, $a0, $t4
    lui $t6, 0x30                        # 0x00300000
    subu $t7, $t6, $v0
    sll $a0, $s0, 16
    sra $t8, $t7, 1
    sra $t9, $a0, 16
    addu $s1, $t8, $v0
    jal Sine
     move $a0, $t9
    sll $a0, $s0, 16
    sra $t2, $a0, 16
    move $s2, $v0
    jal Cosine
     move $a0, $t2
    subu $a3, $zero, $s1
    sra $a2, $a3, 31
    move $s0, $v0
    sw $a2, 0x40($sp)
    sw $a3, 0x44($sp)
    move $a1, $s2
    jal __ll_mul
     sra $a0, $s2, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lui $t1, %hi(current_camera)
    lw $t1, %lo(current_camera)($t1)
    move $a1, $s0
    lw $t6, 0xC($t1)
    sra $a0, $s0, 31
    addu $t3, $v1, $t6
    sw $t3, 0x18($t1)
    lw $a3, 0x44($sp)
    lw $a2, 0x40($sp)
    jal __ll_mul
     nop
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lui $t1, %hi(current_camera)
    lw $t1, %lo(current_camera)($t1)
    lui $t7, 0x96                        # 0x00960000
    lw $t4, 0x14($t1)
    nop
    addu $t9, $v1, $t4
    sw $t9, 0x20($t1)
    lui $t1, %hi(current_camera)
    lw $t1, %lo(current_camera)($t1)
    nop
    lw $a0, 0x1C($t1)
    lw $t2, 0x10($t1)
    nop
    subu $t3, $t2, $a0
    sra $t4, $t3, 1
    addu $t6, $a0, $t4
    sw $t6, 0x1C($t1)
    lui $t1, %hi(current_camera)
    lw $t1, %lo(current_camera)($t1)
    lui $t2, %hi(scene_signal)
    lw $a1, 0x28($t1)
    lui $t6, %hi(current_camera)
    subu $t8, $t7, $a1
    sra $t9, $t8, 1
    addu $t5, $a1, $t9
    sw $t5, 0x28($t1)
    lw $t2, %lo(scene_signal)($t2)
    lui $t4, %hi(CameraGoalOrbit)
    andi $t3, $t2, 0x20
    beq $t3, $zero, 11f
     nop
    lw $t6, %lo(current_camera)($t6)
    addiu $t4, $t4, %lo(CameraGoalOrbit)
    sw $t4, 0x2C($t6)
11:
    lui $t1, %hi(current_camera)
    lw $t1, %lo(current_camera)($t1)
    li $fp, 0x60C
    lhu $t7, 0x0($t1)
    lui $s7, %hi(riders)
    multu $t7, $fp
    addiu $s7, $s7, %lo(riders)
    mflo $t8
    addu $t9, $s7, $t8
    lw $t5, 0x1C($t9)
    nop
    sw $t5, 0x94($t1)
    lui $t1, %hi(current_camera)
    lw $t1, %lo(current_camera)($t1)
    nop
    lhu $t2, 0x0($t1)
    nop
    multu $t2, $fp
    mflo $t3
    addu $t4, $s7, $t3
    lw $t6, 0x20($t4)
    nop
    sw $t6, 0x98($t1)
    lui $t1, %hi(current_camera)
    lw $t1, %lo(current_camera)($t1)
    nop
    lhu $t7, 0x0($t1)
    nop
    multu $t7, $fp
    mflo $t8
    addu $t9, $s7, $t8
    lw $t5, 0x24($t9)
    jal CameraViewByTarget
     sw $t5, 0x9C($t1)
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
     addiu $sp, $sp, 0x88

# @routine 8006F5B0 CameraGoalOrbit
# WHAT IT DOES: Turns slowly around the rider.
# HOW: The angle grows by 8 each frame, once around in 512. The distance
#   goes a sixteenth of the way to 0x400000, the height to 0x100000 over
#   the target.
# Entry: the camera in current_camera. Exit: nothing.
.section .text.CameraGoalOrbit, "ax", @progbits
.globl CameraGoalOrbit
CameraGoalOrbit:
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    addiu $sp, $sp, -0x60
    sw $ra, 0x1C($sp)
    bne $t6, $zero, 1f
     sw $s0, 0x18($sp)
    lui $s0, %hi(current_camera)
    addiu $s0, $s0, %lo(current_camera)
    lw $t0, 0x0($s0)
    li $t4, 0x60C
    lhu $t7, 0x0($t0)
    lui $t3, %hi(riders)
    multu $t7, $t4
    addiu $t3, $t3, %lo(riders)
    lw $v0, 0xC($t0)
    mflo $t8
    addu $t9, $t3, $t8
    lw $t5, 0x290($t9)
    nop
    subu $t6, $t5, $v0
    sra $t7, $t6, 1
    addu $t8, $v0, $t7
    sw $t8, 0xC($t0)
    lw $t0, 0x0($s0)
    nop
    lhu $t9, 0x0($t0)
    lw $v1, 0x10($t0)
    multu $t9, $t4
    mflo $t5
    addu $t6, $t3, $t5
    lw $t7, 0x294($t6)
    nop
    subu $t8, $t7, $v1
    sra $t9, $t8, 1
    addu $t5, $v1, $t9
    sw $t5, 0x10($t0)
    lw $t0, 0x0($s0)
    nop
    lhu $t6, 0x0($t0)
    lw $t1, 0x14($t0)
    multu $t6, $t4
    mflo $t7
    addu $t8, $t3, $t7
    lw $t9, 0x298($t8)
    nop
    subu $t5, $t9, $t1
    sra $t6, $t5, 1
    addu $t7, $t1, $t6
    sw $t7, 0x14($t0)
    lw $t0, 0x0($s0)
    nop
    lw $t8, 0x18($t0)
    lw $t9, 0xC($t0)
    lw $t5, 0x20($t0)
    lw $t6, 0x14($t0)
    subu $a3, $t8, $t9
    sra $a2, $a3, 31
    subu $t7, $t5, $t6
    sw $t7, 0x50($sp)
    sw $a2, 0x20($sp)
    move $a0, $a2
    sw $a3, 0x24($sp)
    jal __ll_mul
     move $a1, $a3
    lw $a3, 0x50($sp)
    sw $v0, 0x28($sp)
    sra $a2, $a3, 31
    sw $a2, 0x20($sp)
    move $a0, $a2
    sw $v1, 0x2C($sp)
    sw $a3, 0x24($sp)
    jal __ll_mul
     move $a1, $a3
    lw $t7, 0x2C($sp)
    lw $t6, 0x28($sp)
    addu $a1, $v1, $t7
    sltu $at, $a1, $t7
    addu $a0, $at, $v0
    jal SquareRoot
     addu $a0, $a0, $t6
    lui $t5, 0x40                        # 0x00400000
    subu $t8, $t5, $v0
    sra $t9, $t8, 4
    lw $t0, 0x0($s0)
    addu $t6, $t9, $v0
    sw $t6, 0x48($sp)
    lh $t7, 0x92($t0)
    nop
    addiu $t5, $t7, 0x8
    sh $t5, 0x92($t0)
    lw $t8, 0x0($s0)
    nop
    lh $a0, 0x92($t8)
    jal Sine
     nop
    lw $t9, 0x0($s0)
    sw $v0, 0x44($sp)
    lh $a0, 0x92($t9)
    jal Cosine
     nop
    lw $t7, 0x48($sp)
    lw $a1, 0x44($sp)
    subu $a3, $zero, $t7
    sra $a2, $a3, 31
    sw $v0, 0x40($sp)
    sw $a2, 0x20($sp)
    sw $a3, 0x24($sp)
    jal __ll_mul
     sra $a0, $a1, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lw $t0, 0x0($s0)
    nop
    lw $t6, 0xC($t0)
    nop
    addu $t7, $v1, $t6
    sw $t7, 0x18($t0)
    lw $a1, 0x40($sp)
    lw $a3, 0x24($sp)
    lw $a2, 0x20($sp)
    jal __ll_mul
     sra $a0, $a1, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lw $t0, 0x0($s0)
    lui $at, 0x10                        # 0x00100000
    lw $t9, 0x14($t0)
    nop
    addu $t9, $v1, $t9
    sw $t9, 0x20($t0)
    lw $t0, 0x0($s0)
    nop
    lw $a0, 0x1C($t0)
    lw $t6, 0x10($t0)
    nop
    subu $t7, $t6, $a0
    addu $t8, $t7, $at
    sra $t9, $t8, 4
    addu $t5, $a0, $t9
    sw $t5, 0x1C($t0)
    lw $t0, 0x0($s0)
    lui $t6, 0x96                        # 0x00960000
    lw $a1, 0x28($t0)
    nop
    subu $t7, $t6, $a1
    sra $t8, $t7, 1
    addu $t9, $a1, $t8
    sw $t9, 0x28($t0)
1:
    lui $s0, %hi(current_camera)
    addiu $s0, $s0, %lo(current_camera)
    lw $t0, 0x0($s0)
    li $v1, 0x60C
    lhu $t5, 0x0($t0)
    lui $v0, %hi(riders)
    multu $t5, $v1
    addiu $v0, $v0, %lo(riders)
    mflo $t6
    addu $t7, $v0, $t6
    lw $t8, 0x1C($t7)
    nop
    sw $t8, 0x94($t0)
    lw $t0, 0x0($s0)
    nop
    lhu $t9, 0x0($t0)
    nop
    multu $t9, $v1
    mflo $t5
    addu $t6, $v0, $t5
    lw $t7, 0x20($t6)
    nop
    sw $t7, 0x98($t0)
    lw $t0, 0x0($s0)
    nop
    lhu $t8, 0x0($t0)
    nop
    multu $t8, $v1
    mflo $t9
    addu $t5, $v0, $t9
    lw $t6, 0x24($t5)
    jal CameraViewByTarget
     sw $t6, 0x9C($t0)
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x60

# @routine 8006F8AC CameraRestInit
# WHAT IT DOES: Mode 6: the camera is left as it is.
# HOW: Empty; it is the seventh entry of the table of modes.
# Entry: nothing. Exit: nothing.
.section .text.CameraRestInit, "ax", @progbits
.globl CameraRestInit
CameraRestInit:
    jr $ra
     nop

# @routine 8006F8B4 CameraRestRun
# WHAT IT DOES: Nothing. Nothing is known to reach it.
# HOW: Empty, like the routine before it.
# Entry: nothing. Exit: nothing.
.section .text.CameraRestRun, "ax", @progbits
.globl CameraRestRun
CameraRestRun:
    jr $ra
     nop

# @routine 8006F8BC CameraFixedInit
# WHAT IT DOES: Mode 7: puts the camera at a place given from outside.
# HOW: Takes the place from camera_fixed_x on, hears from there too, then sets
#   the routine and runs it once.
# Entry: the camera in current_camera. Exit: nothing.
.section .text.CameraFixedInit, "ax", @progbits
.globl CameraFixedInit
CameraFixedInit:
    lui $v1, %hi(current_camera)
    addiu $v1, $v1, %lo(current_camera)
    lui $t6, %hi(camera_fixed_x)
    lw $t6, %lo(camera_fixed_x)($t6)
    lw $t7, 0x0($v1)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $t6, 0x18($t7)
    lw $v0, 0x0($v1)
    lui $t9, %hi(camera_fixed_y)
    lw $t8, 0x18($v0)
    lui $t2, %hi(camera_fixed_z)
    sw $t8, 0x94($v0)
    lw $t0, 0x0($v1)
    lw $t9, %lo(camera_fixed_y)($t9)
    lui $t7, %hi(CameraFixedRun)
    sw $t9, 0x1C($t0)
    lw $v0, 0x0($v1)
    addiu $t7, $t7, %lo(CameraFixedRun)
    lw $t1, 0x1C($v0)
    nop
    sw $t1, 0x98($v0)
    lw $t3, 0x0($v1)
    lw $t2, %lo(camera_fixed_z)($t2)
    nop
    sw $t2, 0x20($t3)
    lw $v0, 0x0($v1)
    nop
    lw $t4, 0x20($v0)
    nop
    sw $t4, 0x9C($v0)
    lw $t5, 0x0($v1)
    nop
    sw $zero, 0x24($t5)
    lw $t6, 0x0($v1)
    nop
    sw $zero, 0x28($t6)
    lw $t8, 0x0($v1)
    nop
    sw $t7, 0x2C($t8)
    lw $t9, 0x0($v1)
    nop
    lw $t9, 0x2C($t9)
    nop
    jalr $t9
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8006F984 CameraFixedRun
# WHAT IT DOES: Looks straight at the rider from where the camera stands.
# HOW: The target is his own place, with no delay; paused or not.
# Entry: the camera in current_camera. Exit: nothing.
.section .text.CameraFixedRun, "ax", @progbits
.globl CameraFixedRun
CameraFixedRun:
    lui $v1, %hi(current_camera)
    addiu $v1, $v1, %lo(current_camera)
    lw $v0, 0x0($v1)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lhu $t6, 0x0($v0)
    li $a1, 0x60C
    multu $t6, $a1
    lui $a0, %hi(riders)
    addiu $a0, $a0, %lo(riders)
    mflo $t7
    addu $t8, $a0, $t7
    lw $t9, 0x290($t8)
    nop
    sw $t9, 0xC($v0)
    lw $v0, 0x0($v1)
    nop
    lhu $t0, 0x0($v0)
    nop
    multu $t0, $a1
    mflo $t1
    addu $t2, $a0, $t1
    lw $t3, 0x294($t2)
    nop
    sw $t3, 0x10($v0)
    lw $v0, 0x0($v1)
    nop
    lhu $t4, 0x0($v0)
    nop
    multu $t4, $a1
    mflo $t5
    addu $t6, $a0, $t5
    lw $t7, 0x298($t6)
    jal CameraViewByTarget
     sw $t7, 0x14($v0)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8006FA20 CameraSlideRun
# WHAT IT DOES: Slides the camera from one given view to another.
# HOW: Place, pitch and yaw go in a straight line over the slide's frames,
#   the angles by the shorter way round; at the end it stands still, though
#   the timer goes on. Runs while paused too.
# Entry: the camera in current_camera, its mode 8 or more. Exit: nothing.
.section .text.CameraSlideRun, "ax", @progbits
.globl CameraSlideRun
CameraSlideRun:
    addiu $sp, $sp, -0x50
    sw $s0, 0x14($sp)
    lui $s0, %hi(current_camera)
    addiu $s0, $s0, %lo(current_camera)
    lw $t0, 0x0($s0)
    sw $ra, 0x24($sp)
    sw $s3, 0x20($sp)
    sw $s2, 0x1C($sp)
    sw $s1, 0x18($sp)
    lhu $t6, 0x2($t0)
    li $s2, 0x24
    multu $t6, $s2
    lui $s1, %hi(camera_slides)
    addiu $s1, $s1, %lo(camera_slides)
    lh $s3, 0xA0($t0)
    mflo $t7
    addu $t1, $s1, $t7
    lh $v0, -0x120($t1)
    nop
    slt $at, $v0, $s3
    beq $at, $zero, 1f
     nop
    sll $s3, $v0, 16
    sra $t8, $s3, 16
    move $s3, $t8
1:
    lw $t9, -0x10C($t1)
    lw $t2, -0x11C($t1)
    sra $a2, $s3, 31
    subu $a1, $t9, $t2
    sra $a0, $a1, 31
    sw $a2, 0x28($sp)
    sw $s3, 0x2C($sp)
    jal __ll_mul
     move $a3, $s3
    lw $t6, 0x0($s0)
    move $a0, $v0
    lhu $t7, 0x2($t6)
    move $a1, $v1
    multu $t7, $s2
    mflo $t8
    addu $t9, $s1, $t8
    lh $a3, -0x120($t9)
    jal __ll_div
     sra $a2, $a3, 31
    lw $t0, 0x0($s0)
    nop
    lhu $t3, 0x2($t0)
    nop
    multu $t3, $s2
    mflo $t4
    addu $t5, $s1, $t4
    lw $t6, -0x11C($t5)
    nop
    addu $t3, $t6, $v1
    sw $t3, 0x18($t0)
    lw $t4, 0x0($s0)
    lw $a3, 0x2C($sp)
    lhu $t5, 0x2($t4)
    lw $a2, 0x28($sp)
    multu $t5, $s2
    mflo $t6
    addu $t1, $s1, $t6
    lw $t8, -0x108($t1)
    lw $t9, -0x118($t1)
    nop
    subu $a1, $t8, $t9
    jal __ll_mul
     sra $a0, $a1, 31
    lw $t3, 0x0($s0)
    move $a0, $v0
    lhu $t7, 0x2($t3)
    move $a1, $v1
    multu $t7, $s2
    mflo $t4
    addu $t5, $s1, $t4
    lh $a3, -0x120($t5)
    jal __ll_div
     sra $a2, $a3, 31
    lw $t0, 0x0($s0)
    nop
    lhu $t8, 0x2($t0)
    nop
    multu $t8, $s2
    mflo $t9
    addu $t2, $s1, $t9
    lw $t3, -0x118($t2)
    nop
    addu $t7, $t3, $v1
    sw $t7, 0x1C($t0)
    lw $t9, 0x0($s0)
    lw $a3, 0x2C($sp)
    lhu $t2, 0x2($t9)
    lw $a2, 0x28($sp)
    multu $t2, $s2
    mflo $t3
    addu $t1, $s1, $t3
    lw $t4, -0x104($t1)
    lw $t5, -0x114($t1)
    nop
    subu $a1, $t4, $t5
    jal __ll_mul
     sra $a0, $a1, 31
    lw $t7, 0x0($s0)
    move $a0, $v0
    lhu $t8, 0x2($t7)
    move $a1, $v1
    multu $t8, $s2
    mflo $t9
    addu $t2, $s1, $t9
    lh $a3, -0x120($t2)
    jal __ll_div
     sra $a2, $a3, 31
    lw $t0, 0x0($s0)
    nop
    lhu $t4, 0x2($t0)
    nop
    multu $t4, $s2
    mflo $t5
    addu $t6, $s1, $t5
    lw $t7, -0x114($t6)
    nop
    addu $t3, $t7, $v1
    sw $t3, 0x20($t0)
    lw $t0, 0x0($s0)
    move $t4, $t3
    lhu $t5, 0x2($t0)
    nop
    multu $t5, $s2
    mflo $t6
    addu $t1, $s1, $t6
    lh $a1, -0x110($t1)
    lh $t7, -0x100($t1)
    nop
    subu $a0, $t7, $a1
    andi $t8, $a0, 0xFFF
    sll $t9, $t8, 16
    sra $t2, $t9, 16
    slti $at, $t2, 0x801
    bne $at, $zero, 2f
     move $a0, $t2
    addiu $a0, $a0, -0x1000
    sll $t3, $a0, 16
    sra $t4, $t3, 16
    move $a0, $t4
2:
    multu $a0, $s3
    lh $t6, -0x120($t1)
    mflo $t5
    nop
    nop
    div $zero, $t5, $t6
    bne $t6, $zero, 3f
     nop
    break 7
3:
    li $at, -0x1
    bne $t6, $at, 4f
     lui $at, 0x8000                      # 0x80000000
    bne $t5, $at, 4f
     nop
    break 6
4:
    mflo $a0
    sll $t7, $a0, 16
    sra $t8, $t7, 16
    addu $t9, $a1, $t8
    sh $t9, 0x4($t0)
    lw $t0, 0x0($s0)
    nop
    lhu $t2, 0x2($t0)
    nop
    multu $t2, $s2
    mflo $t3
    addu $t1, $s1, $t3
    lh $v0, -0x10E($t1)
    lh $t4, -0xFE($t1)
    nop
    subu $a0, $t4, $v0
    andi $t5, $a0, 0xFFF
    sll $t6, $t5, 16
    sra $t7, $t6, 16
    slti $at, $t7, 0x801
    bne $at, $zero, 5f
     move $a0, $t7
    addiu $a0, $a0, -0x1000
    sll $t8, $a0, 16
    sra $t9, $t8, 16
    move $a0, $t9
5:
    multu $a0, $s3
    lh $t3, -0x120($t1)
    mflo $t2
    nop
    nop
    div $zero, $t2, $t3
    bne $t3, $zero, 6f
     nop
    break 7
6:
    li $at, -0x1
    bne $t3, $at, 7f
     lui $at, 0x8000                      # 0x80000000
    bne $t2, $at, 7f
     nop
    break 6
7:
    mflo $t5
    addu $t6, $v0, $t5
    sh $t6, 0x6($t0)
    lw $t0, 0x0($s0)
    nop
    lw $t7, 0x18($t0)
    nop
    sw $t7, 0x94($t0)
    lw $t0, 0x0($s0)
    nop
    lw $t8, 0x1C($t0)
    nop
    sw $t8, 0x98($t0)
    lw $t0, 0x0($s0)
    nop
    lw $t9, 0x20($t0)
    nop
    sw $t9, 0x9C($t0)
    lw $t0, 0x0($s0)
    nop
    lh $t2, 0xA0($t0)
    nop
    addiu $t3, $t2, 0x1
    jal CameraViewByAngles
     sh $t3, 0xA0($t0)
    lw $ra, 0x24($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    lw $s2, 0x1C($sp)
    lw $s3, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x50
