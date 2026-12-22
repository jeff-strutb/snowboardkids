# The gate at the start: its frame, the bar that opens when the race begins,
# and the lamps.

.set noreorder
.set noat
.set nomacro

# @routine 800409B4 StartGateInit
# WHAT IT DOES: Puts the gate up at the course's start.
# HOW: The ground gives the height and the direction, the course's record the place and a turn of its own. The bar and the lamps hang from the frame.
# Entry: its work. Exit: nothing.
.section .text.StartGateInit, "ax", @progbits
.globl StartGateInit
StartGateInit:
    addiu $sp, $sp, -0x58
    sw $s1, 0x44($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x50($sp)
    sw $s3, 0x4C($sp)
    sw $s2, 0x48($sp)
    jal SceneMemory
     sw $s0, 0x40($sp)
    addu $s2, $v0, $zero
    jal CourseFactsFind
     lbu $a0, 0x5C($s2)
    lbu $a0, 0x5C($s2)
    jal CourseThirdRecord
     addu $s3, $v0, $zero
    addiu $v0, $v0, 0x50
    sw $v0, 0x20($s1)
    jal CourseLoadPlainFile
     lbu $a0, 0x5C($s2)
    sw $v0, 0x24($s1)
    jal CourseLoadThirdFile
     lbu $a0, 0x5C($s2)
    addiu $a0, $s2, 0x30
    addiu $a1, $sp, 0x30
    sw $v0, 0x28($s1)
    jal GroundChainEnd
     sw $zero, 0x2C($s1)
    lhu $a1, 0x8($s3)
    addu $a0, $s1, $zero
    addu $s0, $v0, $zero
    addu $a1, $s0, $a1
    jal TurnY
     andi $a1, $a1, 0xFFFF
    lhu $v0, 0x8($s3)
    lui $a0, %hi(start_gate_offset)
    addiu $a0, $a0, %lo(start_gate_offset)
    addiu $a2, $s1, 0x14
    addu $s0, $s0, $v0
    sll $s0, $s0, 16
    jal PointTurnY
     sra $a1, $s0, 16
    lw $v0, 0x14($s1)
    lw $v1, 0x0($s3)
    addu $v0, $v0, $v1
    sw $v0, 0x14($s1)
    lw $v0, 0x1C($s1)
    lw $v1, 0x4($s3)
    addu $v0, $v0, $v1
    sw $v0, 0x1C($s1)
    lw $v0, 0x34($sp)
    sw $v0, 0x18($s1)
    jal CourseThirdRecord
     lbu $a0, 0x5C($s2)
    addiu $s0, $sp, 0x10
    addu $a0, $s0, $zero
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    lw $v1, 0x24($s1)
    lw $a3, 0x28($s1)
    lw $t0, 0x2C($s1)
    li $a2, 0x20
    addiu $v0, $v0, 0x60
    sw $v0, 0x5C($s1)
    sw $v1, 0x60($s1)
    sw $a3, 0x64($s1)
    jal memcpy
     sw $t0, 0x68($s1)
    addu $a0, $s0, $zero
    addu $a1, $s1, $zero
    addiu $a2, $s1, 0x3C
    lui $v0, 0x18                        # 0x00180000
    jal XformJoin
     sw $v0, 0x28($sp)
    lui $t0, 0xA                         # 0x000A3333
    ori $t0, $t0, 0x3333
    addu $a0, $s0, $zero
    lw $v0, 0x24($s1)
    lw $v1, 0x28($s1)
    lw $a3, 0x2C($s1)
    addu $a1, $s1, $zero
    addiu $a2, $s1, 0x78
    sw $v0, 0x9C($s1)
    lui $v0, 0x16                        # 0x00160000
    sw $v1, 0xA0($s1)
    sw $a3, 0xA4($s1)
    sw $v0, 0x28($sp)
    jal XformJoin
     sw $t0, 0x2C($sp)
    lui $a0, %hi(StartGateFree)
    addiu $a0, $a0, %lo(StartGateFree)
    sh $zero, 0xB4($s1)
    jal TaskSetEnd
     sh $zero, 0xB6($s1)
    lui $a0, %hi(StartGateRun)
    jal TaskSetStep
     addiu $a0, $a0, %lo(StartGateRun)
    lw $ra, 0x50($sp)
    lw $s3, 0x4C($sp)
    lw $s2, 0x48($sp)
    lw $s1, 0x44($sp)
    lw $s0, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x58

# @routine 80040B4C StartGateRun
# WHAT IT DOES: Opens the gate's bar when the race starts, closes it again and draws the gate.
# HOW: The bar turns by 0x80 a frame up to a quarter less a half, waits ten frames and comes back twice as fast. The lamps have another model at the last step of the signal.
# Entry: its work. Exit: nothing.
# @table 8009E798 StartGateRun_table
.section .text.StartGateRun, "ax", @progbits
.globl StartGateRun
StartGateRun:
    addiu $sp, $sp, -0x40
    sw $s1, 0x34($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x3C($sp)
    sw $s2, 0x38($sp)
    jal SceneMemory
     sw $s0, 0x30($sp)
    lh $v1, 0xB6($s1)
    addu $s2, $v0, $zero
    sltiu $v0, $v1, 0x5
    beq $v0, $zero, 12f
     sll $v0, $v1, 2
    lui $at, %hi(StartGateRun_table)
    addu $at, $at, $v0
    lw $v0, %lo(StartGateRun_table)($at)
    jr $v0
     nop
1:
    lbu $v1, 0x63($s2)
    li $v0, 0x3
    bne $v1, $v0, 14f
     addiu $a0, $s1, 0x14
    lhu $v0, 0xB6($s1)
    li $a1, 0xA
    addiu $v0, $v0, 0x1
    jal SoundAt
     sh $v0, 0xB6($s1)
2:
    lbu $v0, 0x76($s2)
    bne $v0, $zero, 3f
     nop
    lhu $v0, 0xB4($s1)
    addiu $v0, $v0, -0x80
    sh $v0, 0xB4($s1)
3:
    lh $v1, 0xB4($s1)
    li $v0, -0x800
    bne $v1, $v0, 4f
     li $v1, 0xA
    lhu $v0, 0xB6($s1)
    sh $v1, 0xB8($s1)
    addiu $v0, $v0, 0x1
    sh $v0, 0xB6($s1)
4:
    lhu $a1, 0xB4($s1)
    jal TurnZ
     addiu $a0, $sp, 0x10
    addiu $a0, $sp, 0x10
    addu $a1, $s1, $zero
    j 10f
     addiu $a2, $s1, 0x3C
5:
    lbu $v0, 0x76($s2)
    bne $v0, $zero, 6f
     nop
    lhu $v0, 0xB8($s1)
    addiu $v0, $v0, -0x1
    sh $v0, 0xB8($s1)
6:
    lh $v0, 0xB8($s1)
    bne $v0, $zero, 12f
     nop
    lhu $v0, 0xB6($s1)
    addiu $v0, $v0, 0x1
    j 12f
     sh $v0, 0xB6($s1)
7:
    lbu $v0, 0x76($s2)
    bne $v0, $zero, 8f
     nop
    lhu $v0, 0xB4($s1)
    addiu $v0, $v0, 0x100
    sh $v0, 0xB4($s1)
8:
    lh $v0, 0xB4($s1)
    bne $v0, $zero, 9f
     nop
    lhu $v0, 0xB6($s1)
    addiu $v0, $v0, 0x1
    sh $v0, 0xB6($s1)
9:
    lhu $a1, 0xB4($s1)
    addiu $s0, $s1, 0x3C
    jal TurnZ
     addu $a0, $s0, $zero
    lhu $a1, 0xB4($s1)
    jal TurnZ
     addiu $a0, $sp, 0x10
    addiu $a0, $sp, 0x10
    addu $a1, $s1, $zero
    addu $a2, $s0, $zero
10:
    lui $v0, 0xC                         # 0x000C0000
    sw $zero, 0x24($sp)
    sw $v0, 0x28($sp)
    jal XformJoin
     sw $zero, 0x2C($sp)
    j 12f
     nop
11:
    lbu $v1, 0x63($s2)
    li $v0, 0x3
    beq $v1, $v0, 13f
     nop
    sh $zero, 0xB6($s1)
12:
    lbu $v1, 0x63($s2)
    li $v0, 0x3
    bne $v1, $v0, 14f
     nop
13:
    jal CourseThirdRecord
     lbu $a0, 0x5C($s2)
    j 15f
     addiu $v0, $v0, 0x70
14:
    lbu $a0, 0x5C($s2)
    jal CourseThirdRecord
     nop
    addiu $v0, $v0, 0x80
15:
    sw $v0, 0x98($s1)
    addu $s0, $zero, $zero
    addu $a0, $s0, $zero
16:
    jal SeenModelShow
     addu $a1, $s1, $zero
    addu $a0, $s0, $zero
    jal SeenModelShow
     addiu $a1, $s1, 0x3C
    addu $a0, $s0, $zero
    jal SeenModelShow
     addiu $a1, $s1, 0x78
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 16b
     addu $a0, $s0, $zero
    lw $ra, 0x3C($sp)
    lw $s2, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x40
.section .rodata.StartGateRun_table, "a", @progbits
StartGateRun_table:
    .word 1b
    .word 2b
    .word 5b
    .word 7b
    .word 11b

# @routine 80040D48 StartGateFree
# WHAT IT DOES: Gives the gate's files back when it ends.
# HOW: The three models share them.
# Entry: its work. Exit: nothing.
.section .text.StartGateFree, "ax", @progbits
.globl StartGateFree
StartGateFree:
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
