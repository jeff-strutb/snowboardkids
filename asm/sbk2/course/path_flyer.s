# A thing that flies along course 10 on one of three paths, over and
# over, and knocks down the riders it meets.

.set noreorder
.set noat
.set nomacro

# @routine 8D0BB2B0 PathFlyerStart
# WHAT IT DOES: Starts a flyer at the first point of its path.
# HOW: Loads the model and turns it to the second point.
# Entry: the task, its path filled in. Exit: nothing.
.section .text.PathFlyerStart, "ax", @progbits
.globl PathFlyerStart
PathFlyerStart:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    addu $s1, $v0, $zero
    jal CourseThirdRecord
     lbu $a0, 0x5C($s1)
    addiu $v0, $v0, 0x90
    sw $v0, 0x20($s0)
    jal CourseLoadPlainFile
     lbu $a0, 0x5C($s1)
    sw $v0, 0x24($s0)
    jal CourseLoadThirdFile
     lbu $a0, 0x5C($s1)
    sh $zero, 0x6A($s0)
    lh $a1, 0x6A($s0)
    lw $v1, 0x5C($s0)
    addiu $a0, $s0, 0x50
    li $a2, 0xC
    sw $v0, 0x28($s0)
    sw $zero, 0x2C($s0)
    sh $zero, 0x6C($s0)
    sll $a1, $a1, 4
    addu $a1, $a1, $v1
    jal memcpy
     addiu $a1, $a1, 0x4
    lhu $v0, 0x6A($s0)
    lw $a2, 0x50($s0)
    lw $v1, 0x5C($s0)
    lw $a3, 0x58($s0)
    addiu $v0, $v0, 0x1
    sh $v0, 0x6A($s0)
    lh $v0, 0x6A($s0)
    sh $zero, 0x64($s0)
    sll $v0, $v0, 4
    addu $v0, $v0, $v1
    lw $a0, 0x4($v0)
    jal DirectionBetween
     lw $a1, 0xC($v0)
    addu $a0, $s0, $zero
    andi $a1, $v0, 0x1FFF
    jal TurnY
     sh $a1, 0x66($s0)
    lhu $a1, 0x64($s0)
    lhu $a2, 0x66($s0)
    jal TurnXY
     addiu $a0, $s0, 0x3C
    lui $a0, %hi(PathFlyerEnd)
    jal TaskSetEnd
     addiu $a0, $a0, %lo(PathFlyerEnd)
    lui $a0, %hi(PathFlyerFly)
    jal TaskSetStep
     addiu $a0, $a0, %lo(PathFlyerFly)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8D0BB3A0 PathFlyerFly
# WHAT IT DOES: Flies along the path and knocks down the riders it meets.
# HOW: Turns by at most 0x40 a frame in each direction to the next point and goes on to the one after it when it is
#   within 0x60000. It is drawn 0x280000 above its path, rolling as it goes. It ends at the last point.
# Entry: the task. Exit: nothing.
.section .text.PathFlyerFly, "ax", @progbits
.globl PathFlyerFly
PathFlyerFly:
    addiu $sp, $sp, -0xC8
    sw $s2, 0xB8($sp)
    addu $s2, $a0, $zero
    sw $ra, 0xC0($sp)
    sw $s3, 0xBC($sp)
    sw $s1, 0xB4($sp)
    jal SceneMemory
     sw $s0, 0xB0($sp)
    addu $s3, $v0, $zero
    lbu $v0, 0x76($s3)
    bnel $v0, $zero, 8f
     addiu $a0, $s2, 0x14
    addiu $s0, $s2, 0x3C
    addu $a1, $s0, $zero
    lh $v0, 0x6A($s2)
    lw $a0, 0x5C($s2)
    addiu $a2, $sp, 0x80
    sll $v0, $v0, 4
    addu $a0, $a0, $v0
    jal PointSeenFrom
     addiu $a0, $a0, 0x4
    lw $a0, 0x80($sp)
    lw $a1, 0x88($sp)
    subu $a0, $zero, $a0
    jal DirectionOfLine
     subu $a1, $zero, $a1
    andi $v1, $v0, 0x1FFF
    slti $v0, $v1, 0x1000
    bne $v0, $zero, 1f
     addu $a3, $v1, $zero
    ori $a3, $v1, 0xE000
1:
    sll $v0, $a3, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x41
    beql $v0, $zero, 2f
     li $a3, 0x40
2:
    sll $v0, $a3, 16
    sra $v0, $v0, 16
    slti $v0, $v0, -0x40
    bnel $v0, $zero, 3f
     li $a3, -0x40
3:
    lhu $v0, 0x66($s2)
    addu $v0, $v0, $a3
    andi $v0, $v0, 0x1FFF
    sh $v0, 0x66($s2)
    lw $a0, 0x80($sp)
    jal LengthFlat
     lw $a1, 0x88($sp)
    lw $a0, 0x84($sp)
    jal DirectionOfLine
     subu $a1, $zero, $v0
    andi $v1, $v0, 0x1FFF
    slti $v0, $v1, 0x1000
    bne $v0, $zero, 4f
     addu $a3, $v1, $zero
    ori $a3, $v1, 0xE000
4:
    sll $v0, $a3, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x41
    beql $v0, $zero, 5f
     li $a3, 0x40
5:
    sll $v0, $a3, 16
    sra $v0, $v0, 16
    slti $v0, $v0, -0x40
    bnel $v0, $zero, 6f
     li $a3, -0x40
6:
    addu $a0, $s2, $zero
    lhu $v1, 0x68($s2)
    lhu $a2, 0x66($s2)
    lhu $v0, 0x64($s2)
    addiu $v1, $v1, 0x100
    andi $a1, $v1, 0xFFFF
    addu $v0, $v0, $a3
    andi $v0, $v0, 0x1FFF
    sh $v0, 0x64($s2)
    jal TurnXY
     sh $v1, 0x68($s2)
    lhu $a1, 0x64($s2)
    lhu $a2, 0x66($s2)
    jal TurnXY
     addu $a0, $s0, $zero
    lui $a0, %hi(flyer_step)
    addiu $a0, $a0, %lo(flyer_step)
    addu $a1, $s0, $zero
    jal PointTurn
     addiu $a2, $sp, 0x70
    lw $v0, 0x50($s2)
    lw $v1, 0x70($sp)
    lw $a2, 0x58($s2)
    addu $v0, $v0, $v1
    sw $v0, 0x50($s2)
    lw $v0, 0x54($s2)
    lw $v1, 0x74($sp)
    lw $a0, 0x5C($s2)
    addu $v0, $v0, $v1
    sw $v0, 0x54($s2)
    lw $v1, 0x78($sp)
    lh $v0, 0x6A($s2)
    lw $a3, 0x50($s2)
    addu $a2, $a2, $v1
    sll $v0, $v0, 4
    addu $v0, $v0, $a0
    sw $a2, 0x58($s2)
    lw $a0, 0x4($v0)
    lw $v1, 0x54($s2)
    lw $a1, 0x8($v0)
    lw $v0, 0xC($v0)
    subu $a0, $a3, $a0
    subu $a1, $v1, $a1
    jal LengthOfLine
     subu $a2, $a2, $v0
    lui $v1, 0x6                         # 0x00060000
    slt $v1, $v1, $v0
    bne $v1, $zero, 8f
     addiu $a0, $s2, 0x14
    lh $a0, 0x6A($s2)
    lw $v1, 0x5C($s2)
    sll $v0, $a0, 4
    addu $v0, $v0, $v1
    lbu $v0, 0x0($v0)
    beq $v0, $zero, 7f
     addiu $v0, $a0, 0x1
    jal TaskEnd
     nop
    j 13f
     nop
7:
    sh $v0, 0x6A($s2)
    addiu $a0, $s2, 0x14
8:
    addiu $a1, $s2, 0x50
    jal memcpy
     li $a2, 0xC
    lw $v0, 0x18($s2)
    lui $v1, 0x28                        # 0x00280000
    addu $v0, $v0, $v1
    sw $v0, 0x18($s2)
    lbu $v0, 0x76($s3)
    bne $v0, $zero, 11f
     addu $s0, $zero, $zero
    lbu $v0, 0x5E($s3)
    blezl $v0, 12f
     addu $a0, $s0, $zero
    addu $s1, $zero, $zero
9:
    lw $a0, 0x10($s3)
    addiu $a1, $s2, 0x14
    lui $a2, 0x28                        # 0x00280000
    jal TouchTestRider
     addu $a0, $a0, $s1
    beq $v0, $zero, 10f
     nop
    lw $a0, 0x10($s3)
    jal HitAskByBoss
     addu $a0, $a0, $s1
10:
    lbu $v0, 0x5E($s3)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 9b
     addiu $s1, $s1, 0xBE8
    addu $s0, $zero, $zero
11:
    addu $a0, $s0, $zero
12:
    jal SeenModelShow
     addu $a1, $s2, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 12b
     addu $a0, $s0, $zero
13:
    lw $ra, 0xC0($sp)
    lw $s3, 0xBC($sp)
    lw $s2, 0xB8($sp)
    lw $s1, 0xB4($sp)
    lw $s0, 0xB0($sp)
    jr $ra
     addiu $sp, $sp, 0xC8

# @routine 8D0BB650 PathFlyerEnd
# WHAT IT DOES: Gives back the memory of a flyer.
# HOW: Frees the shapes and the pictures.
# Entry: the task. Exit: nothing.
.section .text.PathFlyerEnd, "ax", @progbits
.globl PathFlyerEnd
PathFlyerEnd:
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

# @routine 8D0BB688 PathFlyerMakerStart
# WHAT IT DOES: Starts the task that makes the flyers.
# HOW: The first comes after 120 frames, on the first path.
# Entry: the task. Exit: nothing.
.section .text.PathFlyerMakerStart, "ax", @progbits
.globl PathFlyerMakerStart
PathFlyerMakerStart:
    addiu $sp, $sp, -0x18
    li $v0, 0x78
    sw $ra, 0x10($sp)
    sh $v0, 0x0($a0)
    sh $zero, 0x2($a0)
    lui $a0, %hi(PathFlyerMakerRun)
    jal TaskSetStep
     addiu $a0, $a0, %lo(PathFlyerMakerRun)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8D0BB6B4 PathFlyerMakerRun
# WHAT IT DOES: Makes a flyer every 120 frames.
# HOW: The three paths take turns.
# Entry: the task. Exit: nothing.
.section .text.PathFlyerMakerRun, "ax", @progbits
.globl PathFlyerMakerRun
PathFlyerMakerRun:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    sw $ra, 0x1C($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 9f
     nop
    lh $v0, 0x0($s0)
    bne $v0, $zero, 7f
     addu $v1, $v0, $zero
    lui $a0, %hi(PathFlyerStart)
    addiu $a0, $a0, %lo(PathFlyerStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xD3
    addu $a0, $v0, $zero
    beq $a0, $zero, 6f
     li $v0, 0x1
    lh $v1, 0x2($s0)
    beq $v1, $v0, 3f
     slti $v0, $v1, 0x2
    beql $v0, $zero, 1f
     li $v0, 0x2
    beq $v1, $zero, 2f
     nop
    j 5f
     nop
1:
    beq $v1, $v0, 4f
     nop
    j 5f
     nop
2:
    lui $v0, %hi(flyer_path_first)
    addiu $v0, $v0, %lo(flyer_path_first)
    j 5f
     sw $v0, 0x5C($a0)
3:
    lui $v0, %hi(flyer_path_second)
    addiu $v0, $v0, %lo(flyer_path_second)
    j 5f
     sw $v0, 0x5C($a0)
4:
    lui $v0, %hi(flyer_path_third)
    addiu $v0, $v0, %lo(flyer_path_third)
    sw $v0, 0x5C($a0)
5:
    lhu $v0, 0x2($s0)
    addiu $v0, $v0, 0x1
    sh $v0, 0x2($s0)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    slti $v0, $v0, 0x3
    beql $v0, $zero, 6f
     sh $zero, 0x2($s0)
6:
    j 8f
     li $v0, 0x78
7:
    addiu $v0, $v1, -0x1
8:
    sh $v0, 0x0($s0)
9:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20
