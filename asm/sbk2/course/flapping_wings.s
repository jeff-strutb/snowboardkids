# The thing with two wings at the start of a course: how it is set up, and how
# it flaps.

.set noreorder
.set noat
.set nomacro

# @routine 80044578 FlappingWingsDraw
# WHAT IT DOES: Flaps the wings and draws the thing.
# HOW: Each wing turns by a sine of the flap about its joint on the body, the right one the other way round.
# Entry: its work. Exit: nothing.
.section .text.FlappingWingsDraw, "ax", @progbits
.globl FlappingWingsDraw
FlappingWingsDraw:
    addiu $sp, $sp, -0x48
    sw $s3, 0x3C($sp)
    addu $s3, $a0, $zero
    sw $s1, 0x34($sp)
    lui $s1, 0xFFF9                      # 0xFFF98007
    ori $s1, $s1, 0x8007
    sw $ra, 0x40($sp)
    sw $s2, 0x38($sp)
    sw $s0, 0x30($sp)
    lhu $v0, 0xCA($s3)
    lui $s0, 0xC                         # 0x000CB326
    ori $s0, $s0, 0xB326
    addiu $v0, $v0, 0x100
    sll $a0, $v0, 16
    sra $a0, $a0, 16
    jal Sine
     sh $v0, 0xCA($s3)
    addiu $a0, $sp, 0x10
    sra $v0, $v0, 5
    jal TurnZ
     andi $a1, $v0, 0xFFFF
    lui $v0, 0xFFF7                      # 0xFFF7490A
    ori $v0, $v0, 0x490A
    addiu $a0, $sp, 0x10
    addu $a1, $s3, $zero
    addiu $a2, $s3, 0x3C
    sw $v0, 0x24($sp)
    sw $s1, 0x28($sp)
    jal XformJoin
     sw $s0, 0x2C($sp)
    lh $a0, 0xCA($s3)
    jal Sine
     addu $s2, $zero, $zero
    addiu $a0, $sp, 0x10
    sra $v0, $v0, 5
    subu $v0, $zero, $v0
    jal TurnZ
     andi $a1, $v0, 0xFFFF
    lui $v0, 0x8                         # 0x0008B6F6
    ori $v0, $v0, 0xB6F6
    addiu $a0, $sp, 0x10
    addu $a1, $s3, $zero
    addiu $a2, $s3, 0x78
    sw $v0, 0x24($sp)
    sw $s1, 0x28($sp)
    jal XformJoin
     sw $s0, 0x2C($sp)
    addu $a0, $s2, $zero
1:
    jal SeenModelShow
     addu $a1, $s3, $zero
    addu $a0, $s2, $zero
    jal SeenModelShow
     addiu $a1, $s3, 0x3C
    addu $a0, $s2, $zero
    jal SeenModelShow
     addiu $a1, $s3, 0x78
    addiu $s2, $s2, 0x1
    slti $v0, $s2, 0x4
    bne $v0, $zero, 1b
     addu $a0, $s2, $zero
    lw $ra, 0x40($sp)
    lw $s3, 0x3C($sp)
    lw $s2, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 80044684 FlappingWingsInit
# WHAT IT DOES: Puts the thing with wings at the start.
# HOW: The ground gives the height and the direction, the record of the course the place; from there it is moved by flapping_wings_offset in its own directions.
# Entry: its work. Exit: nothing.
.section .text.FlappingWingsInit, "ax", @progbits
.globl FlappingWingsInit
FlappingWingsInit:
    addiu $sp, $sp, -0x48
    sw $s0, 0x30($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x40($sp)
    sw $s3, 0x3C($sp)
    sw $s2, 0x38($sp)
    jal SceneMemory
     sw $s1, 0x34($sp)
    addu $s1, $v0, $zero
    addiu $a0, $s1, 0x30
    jal GroundChainEnd
     addiu $a1, $sp, 0x10
    lbu $a0, 0x5C($s1)
    jal CourseFactsFind
     addiu $s2, $v0, 0x800
    lbu $a0, 0x5C($s1)
    jal CourseThirdRecord
     addu $s3, $v0, $zero
    addiu $v0, $v0, 0x10
    sw $v0, 0x20($s0)
    jal CourseLoadPlainFile
     lbu $a0, 0x5C($s1)
    sw $v0, 0x24($s0)
    jal CourseLoadThirdFile
     lbu $a0, 0x5C($s1)
    sw $v0, 0x28($s0)
    sw $zero, 0x2C($s0)
    jal CourseThirdRecord
     lbu $a0, 0x5C($s1)
    lw $v1, 0x24($s0)
    lw $a0, 0x28($s0)
    addiu $v0, $v0, 0x90
    sw $v0, 0x5C($s0)
    sw $zero, 0x68($s0)
    sw $v1, 0x60($s0)
    sw $a0, 0x64($s0)
    jal CourseThirdRecord
     lbu $a0, 0x5C($s1)
    lw $v1, 0x24($s0)
    lw $a0, 0x28($s0)
    addiu $v0, $v0, 0xA0
    sw $v0, 0x98($s0)
    sw $zero, 0xA4($s0)
    sw $v1, 0x9C($s0)
    sw $a0, 0xA0($s0)
    lhu $v0, 0x8($s3)
    addu $a0, $s0, $zero
    addu $s2, $s2, $v0
    andi $a1, $s2, 0xFFFF
    jal TurnY
     sh $s2, 0xC8($s0)
    lui $a0, %hi(flapping_wings_offset)
    addiu $a0, $a0, %lo(flapping_wings_offset)
    addu $a1, $s0, $zero
    addiu $a2, $sp, 0x20
    jal PointTurn
     sh $zero, 0xC6($s0)
    lw $v0, 0x0($s3)
    lw $v1, 0x20($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x14($s0)
    lw $v0, 0x4($s3)
    lw $v1, 0x28($sp)
    addu $v0, $v0, $v1
    sw $v0, 0x1C($s0)
    lw $v1, 0x14($sp)
    lw $a1, 0x24($sp)
    lui $a0, %hi(LiftFlyerFree)
    addiu $a0, $a0, %lo(LiftFlyerFree)
    li $v0, 0x30
    sh $v0, 0xC4($s0)
    addu $v1, $v1, $a1
    jal TaskSetEnd
     sw $v1, 0x18($s0)
    lui $a0, %hi(LiftFlyerCarryLevel)
    jal TaskRunStep
     addiu $a0, $a0, %lo(LiftFlyerCarryLevel)
    lw $ra, 0x40($sp)
    lw $s3, 0x3C($sp)
    lw $s2, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x48
