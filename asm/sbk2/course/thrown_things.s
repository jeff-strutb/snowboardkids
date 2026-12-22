# Things thrown onto course 4 from one place, in six directions; they
# fly in a bow, bounce once and fall away.

.set noreorder
.set noat
.set nomacro

# @routine 920BB458 ThrownThingStart
# WHAT IT DOES: Starts a thrown thing.
# HOW: Chance chooses one of two models. It takes 64 frames to the end of its lane.
# Entry: the task, its lane filled in. Exit: nothing.
.section .text.ThrownThingStart, "ax", @progbits
.globl ThrownThingStart
ThrownThingStart:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    jal CourseLoadPlainFile
     lbu $a0, 0x5C($s0)
    sw $v0, 0x24($s1)
    jal CourseLoadThirdFile
     lbu $a0, 0x5C($s0)
    sw $v0, 0x28($s1)
    sw $zero, 0x2C($s1)
    jal CourseThirdRecord
     lbu $a0, 0x5C($s0)
    jal RandomNext
     addu $s0, $v0, $zero
    lui $a0, 0x225B                      # 0x225BCB0C
    ori $a0, $a0, 0xCB0C
    lui $a1, 0x1E                        # 0x001E8000
    ori $a1, $a1, 0x8000
    lh $v1, 0x4C($s1)
    andi $v0, $v0, 0x1
    sll $v0, $v0, 4
    sw $a0, 0x14($s1)
    lh $a0, 0x4C($s1)
    addiu $v0, $v0, 0xB0
    addu $s0, $s0, $v0
    sw $s0, 0x20($s1)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    lui $at, %hi(thrown_thing_lanes+0x4)
    addu $at, $at, $v0
    lw $v0, %lo(thrown_thing_lanes+0x4)($at)
    lui $v1, 0xF14F                      # 0xF14F9599
    ori $v1, $v1, 0x9599
    sw $v1, 0x1C($s1)
    addu $v0, $v0, $a1
    sw $v0, 0x18($s1)
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 2
    lui $v1, %hi(thrown_thing_lanes)
    addu $v1, $v1, $v0
    lw $v1, %lo(thrown_thing_lanes)($v1)
    lw $v0, 0x14($s1)
    subu $v0, $v1, $v0
    bltzl $v0, 1f
     addiu $v0, $v0, 0x3F
1:
    lh $v1, 0x4C($s1)
    sra $v0, $v0, 6
    sw $v0, 0x3C($s1)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    lui $v1, %hi(thrown_thing_lanes+0x8)
    addu $v1, $v1, $v0
    lw $v1, %lo(thrown_thing_lanes+0x8)($v1)
    lw $v0, 0x1C($s1)
    subu $v0, $v1, $v0
    bltzl $v0, 2f
     addiu $v0, $v0, 0x3F
2:
    lw $a0, 0x3C($s1)
    sra $v0, $v0, 6
    sw $v0, 0x44($s1)
    lw $a1, 0x44($s1)
    lui $v0, 0x18                        # 0x00180000
    sw $v0, 0x40($s1)
    subu $a0, $zero, $a0
    jal DirectionOfLine
     subu $a1, $zero, $a1
    lui $a0, %hi(ThrownThingEnd)
    addiu $a0, $a0, %lo(ThrownThingEnd)
    sh $v0, 0x48($s1)
    jal TaskSetEnd
     sh $zero, 0x4E($s1)
    lui $a0, %hi(ThrownThingRun)
    jal TaskSetStep
     addiu $a0, $a0, %lo(ThrownThingRun)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 920BB5B0 ThrownThingRun
# WHAT IT DOES: Moves a thrown thing and draws it.
# HOW: In step 0 it knocks down riders it meets, until it falls quicker than 0x180000; then it bounces at 0xC0000
#   and in step 1 only pushes riders, until it falls quicker than 0x1E0000 and ends.
# Entry: the task. Exit: nothing.
.section .text.ThrownThingRun, "ax", @progbits
.globl ThrownThingRun
ThrownThingRun:
    addiu $sp, $sp, -0x38
    sw $s1, 0x24($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x30($sp)
    sw $s3, 0x2C($sp)
    sw $s2, 0x28($sp)
    jal SceneMemory
     sw $s0, 0x20($sp)
    addu $s3, $v0, $zero
    lbu $v0, 0x76($s3)
    bne $v0, $zero, 9f
     nop
    lh $v1, 0x4E($s1)
    beq $v1, $zero, 1f
     li $v0, 0x1
    beq $v1, $v0, 5f
     nop
    j 9f
     nop
1:
    lui $t1, 0xFFFF                      # 0xFFFF0000
    lw $v0, 0x14($s1)
    lw $a2, 0x3C($s1)
    lw $a0, 0x18($s1)
    lw $a3, 0x40($s1)
    lw $a1, 0x1C($s1)
    lw $t0, 0x44($s1)
    lw $v1, 0x40($s1)
    ori $t1, $t1, 0x4000
    addu $v0, $v0, $a2
    addu $a0, $a0, $a3
    addu $a1, $a1, $t0
    addu $v1, $v1, $t1
    sw $v0, 0x14($s1)
    lui $v0, 0xFFE8                      # 0xFFE80000
    sw $v1, 0x40($s1)
    slt $v1, $v1, $v0
    sw $a0, 0x18($s1)
    beq $v1, $zero, 2f
     sw $a1, 0x1C($s1)
    addiu $a0, $s1, 0x14
    lhu $v1, 0x4E($s1)
    li $a1, 0x28
    lui $v0, 0xC                         # 0x000C0000
    sw $v0, 0x40($s1)
    addiu $v1, $v1, 0x1
    jal SoundAt
     sh $v1, 0x4E($s1)
2:
    lhu $v0, 0x4A($s1)
    addiu $v0, $v0, 0x100
    sh $v0, 0x4A($s1)
    lbu $v0, 0x5E($s3)
    blez $v0, 9f
     addu $s0, $zero, $zero
    addu $s2, $zero, $zero
3:
    lw $a0, 0x10($s3)
    addiu $a1, $s1, 0x14
    lui $a2, 0x18                        # 0x00180000
    jal TouchTestRider
     addu $a0, $a0, $s2
    beq $v0, $zero, 4f
     nop
    lw $a0, 0x10($s3)
    jal HitAskByBoss
     addu $a0, $a0, $s2
4:
    lbu $v0, 0x5E($s3)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 3b
     addiu $s2, $s2, 0xBE8
    j 9f
     nop
5:
    lw $v0, 0x14($s1)
    lw $a1, 0x3C($s1)
    lw $v1, 0x18($s1)
    lw $a2, 0x40($s1)
    lw $a0, 0x1C($s1)
    lw $a3, 0x44($s1)
    addu $v0, $v0, $a1
    addu $v1, $v1, $a2
    addu $a0, $a0, $a3
    sw $v0, 0x14($s1)
    sw $v1, 0x18($s1)
    sw $a0, 0x1C($s1)
    lbu $v0, 0x5E($s3)
    blez $v0, 7f
     addu $s0, $zero, $zero
    addu $s2, $zero, $zero
6:
    lw $a2, 0x10($s3)
    addiu $a0, $s1, 0x14
    lui $a1, 0x18                        # 0x00180000
    jal TouchPushByBall
     addu $a2, $a2, $s2
    lbu $v0, 0x5E($s3)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 6b
     addiu $s2, $s2, 0xBE8
7:
    lw $v0, 0x40($s1)
    lui $v1, 0xFFFF                      # 0xFFFF4000
    ori $v1, $v1, 0x4000
    addu $v0, $v0, $v1
    lui $v1, 0xFFE2                      # 0xFFE20000
    sw $v0, 0x40($s1)
    slt $v0, $v0, $v1
    beq $v0, $zero, 8f
     nop
    jal TaskEnd
     nop
8:
    lhu $v0, 0x4A($s1)
    addiu $v0, $v0, 0x100
    sh $v0, 0x4A($s1)
9:
    lhu $a1, 0x4A($s1)
    lhu $a2, 0x48($s1)
    addu $a0, $s1, $zero
    jal TurnXY
     addu $s0, $zero, $zero
    addu $a0, $s0, $zero
10:
    jal SeenModelShow
     addu $a1, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 10b
     addu $a0, $s0, $zero
    lw $ra, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 920BB7B8 ThrownThingEnd
# WHAT IT DOES: Gives back the memory of a thrown thing.
# HOW: Frees the shapes and the pictures.
# Entry: the task. Exit: nothing.
.section .text.ThrownThingEnd, "ax", @progbits
.globl ThrownThingEnd
ThrownThingEnd:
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

# @routine 920BB7F0 ThrownThingMakerStart
# WHAT IT DOES: Starts the task that throws the things.
# HOW: The first to the right comes after 40 frames, the first to the left after 80.
# Entry: the task. Exit: nothing.
.section .text.ThrownThingMakerStart, "ax", @progbits
.globl ThrownThingMakerStart
ThrownThingMakerStart:
    addiu $sp, $sp, -0x18
    li $v0, 0x50
    sw $ra, 0x10($sp)
    sh $v0, 0x2($a0)
    li $v0, 0x28
    sh $zero, 0x0($a0)
    sh $zero, 0x4($a0)
    sh $v0, 0x6($a0)
    lui $a0, %hi(ThrownThingMakerRun)
    jal TaskSetStep
     addiu $a0, $a0, %lo(ThrownThingMakerRun)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 920BB828 ThrownThingMakerRun
# WHAT IT DOES: Throws things to both sides, each every 80 frames.
# HOW: Each side has three lanes that take turns.
# Entry: the task. Exit: nothing.
.section .text.ThrownThingMakerRun, "ax", @progbits
.globl ThrownThingMakerRun
ThrownThingMakerRun:
    addiu $sp, $sp, -0x28
    sw $s0, 0x20($sp)
    sw $ra, 0x24($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $v0, 0x76($v0)
    bne $v0, $zero, 7f
     nop
    lh $v0, 0x2($s0)
    bne $v0, $zero, 2f
     addu $v1, $v0, $zero
    lhu $v0, 0x0($s0)
    li $v1, 0x3
    addiu $v0, $v0, 0x1
    sh $v0, 0x0($s0)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    beql $v0, $v1, 1f
     sh $zero, 0x0($s0)
1:
    lui $a0, %hi(ThrownThingStart)
    addiu $a0, $a0, %lo(ThrownThingStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5F
    addu $v1, $v0, $zero
    beql $v1, $zero, 3f
     li $v0, 0x50
    lhu $v0, 0x0($s0)
    sh $v0, 0x4C($v1)
    j 3f
     li $v0, 0x50
2:
    addiu $v0, $v1, -0x1
3:
    sh $v0, 0x2($s0)
    lh $v0, 0x6($s0)
    bne $v0, $zero, 5f
     addu $v1, $v0, $zero
    lhu $v0, 0x4($s0)
    li $v1, 0x3
    addiu $v0, $v0, 0x1
    sh $v0, 0x4($s0)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    beql $v0, $v1, 4f
     sh $zero, 0x4($s0)
4:
    lui $a0, %hi(ThrownThingStart)
    addiu $a0, $a0, %lo(ThrownThingStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5F
    addu $v1, $v0, $zero
    beql $v1, $zero, 6f
     li $v0, 0x50
    lhu $v0, 0x4($s0)
    addiu $v0, $v0, 0x3
    sh $v0, 0x4C($v1)
    j 6f
     li $v0, 0x50
5:
    addiu $v0, $v1, -0x1
6:
    sh $v0, 0x6($s0)
7:
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28
