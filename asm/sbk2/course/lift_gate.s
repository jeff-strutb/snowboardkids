# The posts of the lift: the one at the goal, the one at the top, and on
# course 4 a turning piece above the first.

.set noreorder
.set noat
.set nomacro

# @routine 80046DCC LiftGateLoad
# WHAT IT DOES: Sets up the lift's posts.
# HOW: The first faces the goal, moved aside by a fixed step; the second is a copy of it at the top. Only course 4 has the wheel.
# Entry: the task. Exit: nothing.
.section .text.LiftGateLoad, "ax", @progbits
.globl LiftGateLoad
LiftGateLoad:
    addiu $sp, $sp, -0x38
    sw $s2, 0x28($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x30($sp)
    sw $s3, 0x2C($sp)
    sw $s1, 0x24($sp)
    jal SceneMemory
     sw $s0, 0x20($sp)
    addu $s3, $v0, $zero
    addiu $a0, $s3, 0x30
    jal GroundChainEnd
     addiu $a1, $sp, 0x10
    lbu $a0, 0x5C($s3)
    jal CourseFactsFind
     addiu $s0, $v0, 0x800
    lbu $a0, 0x5C($s3)
    jal CourseThirdRecord
     addu $s1, $v0, $zero
    sw $v0, 0x20($s2)
    jal CourseLoadPlainFile
     lbu $a0, 0x5C($s3)
    sw $v0, 0x24($s2)
    jal CourseLoadThirdFile
     lbu $a0, 0x5C($s3)
    sw $v0, 0x28($s2)
    sw $zero, 0x2C($s2)
    lhu $v0, 0x8($s1)
    addu $a0, $s2, $zero
    addu $s0, $s0, $v0
    jal TurnY
     andi $a1, $s0, 0xFFFF
    lui $a0, %hi(lift_gate_offset)
    addiu $a0, $a0, %lo(lift_gate_offset)
    lw $v0, 0x14($sp)
    addu $a1, $s2, $zero
    addiu $a2, $sp, 0x10
    jal PointTurn
     sw $v0, 0x18($s2)
    lw $v0, 0x0($s1)
    lw $v1, 0x10($sp)
    addiu $s0, $s2, 0x3C
    addu $a0, $s0, $zero
    addu $v0, $v0, $v1
    sw $v0, 0x14($s2)
    lw $v0, 0x4($s1)
    lw $v1, 0x18($sp)
    addu $a1, $s2, $zero
    li $a2, 0x3C
    addu $v0, $v0, $v1
    jal memcpy
     sw $v0, 0x1C($s2)
    lbu $a0, 0x5C($s3)
    jal CourseThirdRecord
     nop
    addu $a0, $s0, $zero
    li $a1, 0x1000
    addiu $v0, $v0, 0x20
    jal TurnY
     sw $v0, 0x5C($s2)
    lw $v0, 0xC($s1)
    sw $v0, 0x50($s2)
    lw $v0, 0x10($s1)
    sw $v0, 0x54($s2)
    lw $v0, 0x14($s1)
    sw $v0, 0x58($s2)
    lbu $v1, 0x5C($s3)
    li $v0, 0x4
    bne $v1, $v0, 1f
     addiu $a0, $s2, 0x78
    addu $a1, $s2, $zero
    jal memcpy
     li $a2, 0x3C
    lbu $a0, 0x5C($s3)
    jal CourseThirdRecord
     nop
    lw $v1, 0x90($s2)
    addiu $v0, $v0, 0x90
    sw $v0, 0x98($s2)
    lui $v0, 0xAB                        # 0x00AB0000
    addu $v1, $v1, $v0
    sw $v1, 0x90($s2)
1:
    lui $a0, %hi(LiftGateFree)
    jal TaskSetEnd
     addiu $a0, $a0, %lo(LiftGateFree)
    lui $a0, %hi(LiftGateDraw)
    jal TaskSetStep
     addiu $a0, $a0, %lo(LiftGateDraw)
    lw $ra, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 80046F44 LiftGateDraw
# WHAT IT DOES: Draws the lift's posts in all four views.
# HOW: On course 4 the wheel turns by 0x80 a frame.
# Entry: the task. Exit: nothing.
.section .text.LiftGateDraw, "ax", @progbits
.globl LiftGateDraw
LiftGateDraw:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s2, $v0, $zero
    addu $s0, $zero, $zero
    addu $a0, $s0, $zero
1:
    jal SeenModelShow
     addu $a1, $s1, $zero
    addu $a0, $s0, $zero
    jal SeenModelShow
     addiu $a1, $s1, 0x3C
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 1b
     addu $a0, $s0, $zero
    lbu $v1, 0x5C($s2)
    li $v0, 0x4
    bne $v1, $v0, 3f
     addiu $a0, $s1, 0x78
    lhu $v0, 0xB4($s1)
    addu $s0, $zero, $zero
    addiu $v0, $v0, 0x80
    andi $a1, $v0, 0xFFFF
    jal TurnY
     sh $v0, 0xB4($s1)
    addu $a0, $s0, $zero
2:
    jal ModelShow
     addiu $a1, $s1, 0x78
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 2b
     addu $a0, $s0, $zero
3:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80046FEC LiftGateFree
# WHAT IT DOES: Gives back the model of the lift's posts.
# HOW: Frees its two files.
# Entry: the task. Exit: nothing.
.section .text.LiftGateFree, "ax", @progbits
.globl LiftGateFree
LiftGateFree:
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
