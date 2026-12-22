# A thing of course 0 that leaps out of one of four places after rests
# of chance.

.set noreorder
.set noat
.set nomacro

# @routine 910BB814 LeapingModelLoad
# WHAT IT DOES: Loads the leaping model.
# HOW: The first leap comes after 60 frames.
# Entry: the task. Exit: nothing.
.section .text.LeapingModelLoad, "ax", @progbits
.globl LeapingModelLoad
LeapingModelLoad:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    jal CourseThirdRecord
     lbu $a0, 0x5C($s0)
    addiu $v0, $v0, 0xB0
    sw $v0, 0x20($s1)
    jal CourseLoadPlainFile
     lbu $a0, 0x5C($s0)
    sw $v0, 0x24($s1)
    jal CourseLoadThirdFile
     lbu $a0, 0x5C($s0)
    lui $a0, %hi(LeapingModelEnd)
    addiu $a0, $a0, %lo(LeapingModelEnd)
    sw $v0, 0x28($s1)
    li $v0, 0x3C
    sw $zero, 0x2C($s1)
    jal TaskSetEnd
     sh $v0, 0x4C($s1)
    lui $a0, %hi(LeapingModelWait)
    jal TaskSetStep
     addiu $a0, $a0, %lo(LeapingModelWait)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 910BB890 LeapingModelWait
# WHAT IT DOES: Waits, then starts a leap from one of the four places.
# HOW: A leap takes 60 frames over the ground and starts at 0x300000 upward.
# Entry: the task. Exit: nothing.
.section .text.LeapingModelWait, "ax", @progbits
.globl LeapingModelWait
LeapingModelWait:
    addiu $sp, $sp, -0x30
    sw $s1, 0x24($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x28($sp)
    sw $s0, 0x20($sp)
    lh $v0, 0x4C($s1)
    beq $v0, $zero, 1f
     addu $v1, $v0, $zero
    addiu $v0, $v1, -0x1
    j 2f
     sh $v0, 0x4C($s1)
1:
    addu $a0, $s1, $zero
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    jal memcpy
     li $a2, 0x20
    jal RandomNext
     nop
    andi $s0, $v0, 0x3
    sll $s0, $s0, 3
    lui $v1, %hi(leap_ends)
    addu $v1, $v1, $s0
    lw $v1, %lo(leap_ends)($v1)
    lui $v0, %hi(leap_starts)
    addu $v0, $v0, $s0
    lw $v0, %lo(leap_starts)($v0)
    lui $a0, 0x8888                      # 0x88888889
    ori $a0, $a0, 0x8889
    subu $v1, $v1, $v0
    mult $v1, $a0
    mfhi $t2
    addu $v0, $t2, $v1
    sra $v0, $v0, 5
    sra $v1, $v1, 31
    subu $v0, $v0, $v1
    sw $v0, 0x40($s1)
    lui $v0, %hi(leap_ends+0x4)
    addu $v0, $v0, $s0
    lw $v0, %lo(leap_ends+0x4)($v0)
    lui $v1, %hi(leap_starts+0x4)
    addu $v1, $v1, $s0
    lw $v1, %lo(leap_starts+0x4)($v1)
    subu $v0, $v0, $v1
    mult $v0, $a0
    mfhi $v1
    addu $v1, $v1, $v0
    sra $v1, $v1, 5
    sra $v0, $v0, 31
    subu $v1, $v1, $v0
    sw $v1, 0x44($s1)
    lui $a0, %hi(leap_ends)
    addu $a0, $a0, $s0
    lw $a0, %lo(leap_ends)($a0)
    lui $a1, %hi(leap_ends+0x4)
    addu $a1, $a1, $s0
    lw $a1, %lo(leap_ends+0x4)($a1)
    lui $a2, %hi(leap_starts)
    addu $a2, $a2, $s0
    lw $a2, %lo(leap_starts)($a2)
    lui $a3, %hi(leap_starts+0x4)
    addu $a3, $a3, $s0
    jal DirectionBetween
     lw $a3, %lo(leap_starts+0x4)($a3)
    lw $v1, 0x40($s1)
    mult $v1, $v1
    lw $v1, 0x44($s1)
    mfhi $a0
    mflo $a1
    nop
    nop
    mult $v1, $v1
    sh $v0, 0x4E($s1)
    mfhi $t0
    mflo $t1
    sw $t0, 0x18($sp)
    sw $t1, 0x1C($sp)
    lui $v1, %hi(leap_starts)
    addu $v1, $v1, $s0
    lw $v1, %lo(leap_starts)($v1)
    lui $v0, 0x243D                      # 0x243D1AC3
    ori $v0, $v0, 0x1AC3
    sw $v0, 0x18($s1)
    sw $v1, 0x14($s1)
    lui $v0, %hi(leap_starts+0x4)
    addu $v0, $v0, $s0
    lw $v0, %lo(leap_starts+0x4)($v0)
    sw $v0, 0x1C($s1)
    lw $t0, 0x18($sp)
    lw $t1, 0x1C($sp)
    addu $a1, $a1, $t1
    sltu $v0, $a1, $t1
    addu $a0, $a0, $t0
    jal SquareRootLong
     addu $a0, $a0, $v0
    lui $a0, %hi(LeapingModelLeap)
    addiu $a0, $a0, %lo(LeapingModelLeap)
    sw $v0, 0x48($s1)
    lui $v0, 0x30                        # 0x00300000
    jal TaskRunStep
     sw $v0, 0x3C($s1)
2:
    lw $ra, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 910BBA34 LeapingModelLeap
# WHAT IT DOES: Leaps and draws the model.
# HOW: Its nose follows the curve. It loses 0x19999 upward a frame; the leap is over when it falls quicker than it
#   rose.
# Entry: the task. Exit: nothing.
.section .text.LeapingModelLeap, "ax", @progbits
.globl LeapingModelLeap
LeapingModelLeap:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    sw $s0, 0x10($sp)
    lw $a1, 0x48($s1)
    lw $a0, 0x3C($s1)
    jal DirectionOfLine
     subu $a1, $zero, $a1
    lhu $a2, 0x4E($s1)
    addu $a0, $s1, $zero
    jal TurnXY
     andi $a1, $v0, 0xFFFF
    lui $t1, 0xFFFE                      # 0xFFFE0000
    lw $v0, 0x14($s1)
    lw $a2, 0x40($s1)
    lw $a0, 0x1C($s1)
    lw $a3, 0x44($s1)
    lw $a1, 0x18($s1)
    lw $t0, 0x3C($s1)
    lw $v1, 0x3C($s1)
    ori $t1, $t1, 0x6667
    addu $v0, $v0, $a2
    addu $a0, $a0, $a3
    addu $a1, $a1, $t0
    addu $v1, $v1, $t1
    sw $v0, 0x14($s1)
    lui $v0, 0xFFD0                      # 0xFFD00000
    sw $v1, 0x3C($s1)
    slt $v1, $v1, $v0
    sw $a0, 0x1C($s1)
    beq $v1, $zero, 1f
     sw $a1, 0x18($s1)
    jal RandomNext
     nop
    andi $v0, $v0, 0x7
    sll $v0, $v0, 1
    lui $at, %hi(leap_rests)
    addu $at, $at, $v0
    lhu $v0, %lo(leap_rests)($at)
    lui $a0, %hi(LeapingModelWait)
    addiu $a0, $a0, %lo(LeapingModelWait)
    jal TaskRunStep
     sh $v0, 0x4C($s1)
1:
    addu $s0, $zero, $zero
    addu $a0, $s0, $zero
2:
    jal SeenModelShow
     addu $a1, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 2b
     addu $a0, $s0, $zero
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 910BBB18 LeapingModelEnd
# WHAT IT DOES: Gives back the memory of the leaping model.
# HOW: Frees the shapes and the pictures.
# Entry: the task. Exit: nothing.
.section .text.LeapingModelEnd, "ax", @progbits
.globl LeapingModelEnd
LeapingModelEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x24($s0)
    lw $a0, 0x28($s0)
    jal BlockFree
     sw $v0, 0x24($s0)
    sw $v0, 0x28($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
