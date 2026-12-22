# What stands behind and in front of a scene that tells the story: its place,
# and rows of pictures that roll by as the camera turns.

.set noreorder
.set noat
.set nomacro

# @routine 80002F80 PlaceDrawTaskMake
# WHAT IT DOES: Makes the task that draws a stage's place.
# HOW: Late in the order of tasks, so that all has moved by then.
# Entry: the stage, its place. Exit: nothing.
.section .text.PlaceDrawTaskMake, "ax", @progbits
.globl PlaceDrawTaskMake
PlaceDrawTaskMake:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a1, $zero
    lui $a0, %hi(PlaceDrawTaskUpdate)
    addiu $a0, $a0, %lo(PlaceDrawTaskUpdate)
    li $a1, 0x2
    addu $a2, $zero, $zero
    sw $ra, 0x18($sp)
    jal TaskStart
     li $a3, 0xF0
    beq $v0, $zero, 1f
     nop
    sw $s0, 0x0($v0)
    sw $s1, 0x4($v0)
1:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80002FD4 PlaceDrawTaskUpdate
# WHAT IT DOES: Draws a stage's place in each frame.
# HOW: Only while the stage is shown.
# Entry: the task. Exit: nothing.
.section .text.PlaceDrawTaskUpdate, "ax", @progbits
.globl PlaceDrawTaskUpdate
PlaceDrawTaskUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lw $v0, 0x0($a0)
    lb $v0, 0xFF5($v0)
    beq $v0, $zero, 1f
     nop
    jal PlaceDraw
     lw $a0, 0x4($a0)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80003000 PictureRowsMake
# WHAT IT DOES: Makes the two rows of pictures of a stage.
# HOW: The second one named is made first and lies behind.
# Entry: the stage, the near row's kind and speed, the far row's kind and speed. Exit: nothing.
.section .text.PictureRowsMake, "ax", @progbits
.globl PictureRowsMake
PictureRowsMake:
    addiu $sp, $sp, -0x30
    sw $s1, 0x14($sp)
    lw $s1, 0x40($sp)
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sw $s4, 0x20($sp)
    lui $s4, %hi(PictureRowStart)
    addiu $s4, $s4, %lo(PictureRowStart)
    addu $a0, $s4, $zero
    sw $s5, 0x24($sp)
    addu $s5, $a1, $zero
    li $a1, 0x3
    sw $s3, 0x1C($sp)
    addu $s3, $a2, $zero
    addu $a2, $zero, $zero
    sw $s0, 0x10($sp)
    addu $s0, $a3, $zero
    sw $ra, 0x28($sp)
    jal TaskStart
     addu $a3, $zero, $zero
    beq $v0, $zero, 1f
     addu $a0, $s4, $zero
    sw $s2, 0x0($v0)
    sb $s0, 0xC4($v0)
    sw $s1, 0x8($v0)
    sb $zero, 0xC5($v0)
1:
    li $a1, 0x3
    addu $a2, $zero, $zero
    jal TaskStart
     addu $a3, $zero, $zero
    beq $v0, $zero, 2f
     nop
    sw $s2, 0x0($v0)
    sb $s5, 0xC4($v0)
    sw $s3, 0x8($v0)
    sb $zero, 0xC5($v0)
2:
    lw $ra, 0x28($sp)
    lw $s5, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 800030B4 PictureRowStart
# WHAT IT DOES: Starts a row of pictures.
# HOW: Loads every file its kind names.
# Entry: the task. Exit: nothing.
.section .text.PictureRowStart, "ax", @progbits
.globl PictureRowStart
PictureRowStart:
    addiu $sp, $sp, -0x30
    sw $s3, 0x24($sp)
    addu $s3, $a0, $zero
    sw $ra, 0x28($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    lbu $v1, 0xC4($s3)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    lui $v1, %hi(picture_row_kinds)
    addiu $v1, $v1, %lo(picture_row_kinds)
    addu $s2, $v0, $v1
    lw $s0, 0x0($s2)
    lui $a0, %hi(PictureRowEnd)
    addiu $a0, $a0, %lo(PictureRowEnd)
    jal TaskSetEnd
     addu $s1, $zero, $zero
    sw $zero, 0x10($s3)
    sw $zero, 0xC($s3)
    lbu $a0, 0x8($s2)
    jal TaskGetBlock
     sll $a0, $a0, 2
    sw $v0, 0x4($s3)
    lbu $v0, 0x8($s2)
    blez $v0, 2f
     nop
1:
    lw $a0, 0x0($s0)
    lw $a1, 0x4($s0)
    lw $a2, 0x8($s0)
    jal LoadPacked
     addiu $s0, $s0, 0xC
    lw $v1, 0x4($s3)
    sll $a0, $s1, 2
    addu $a0, $a0, $v1
    sw $v0, 0x0($a0)
    lbu $v0, 0x8($s2)
    addiu $s1, $s1, 0x1
    slt $v0, $s1, $v0
    bne $v0, $zero, 1b
     nop
2:
    lui $a0, %hi(PictureRowUpdate)
    jal TaskSetStep
     addiu $a0, $a0, %lo(PictureRowUpdate)
    lw $ra, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80003184 PictureRowUpdate
# WHAT IT DOES: Rolls a row of pictures as the camera turns and draws it.
# HOW: State 0 only fills the four pictures in. Later the camera's turn times the row's speed says how far it has rolled; each 128 dots the next picture of the order comes in.
# Entry: the task. Exit: nothing.
.section .text.PictureRowUpdate, "ax", @progbits
.globl PictureRowUpdate
PictureRowUpdate:
    addiu $sp, $sp, -0x38
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x30($sp)
    sw $s7, 0x2C($sp)
    sw $s6, 0x28($sp)
    sw $s5, 0x24($sp)
    sw $s4, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $s2, 0x18($sp)
    sw $s0, 0x10($sp)
    lbu $v1, 0xC4($s1)
    lb $a0, 0xC5($s1)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    lui $v1, %hi(picture_row_kinds)
    addiu $v1, $v1, %lo(picture_row_kinds)
    bne $a0, $zero, 4f
     addu $s5, $v0, $v1
    addu $s2, $zero, $zero
    li $s4, 0x81
    addu $s0, $s1, $zero
    li $s3, 0x14
1:
    lbu $v0, 0x8($s5)
    div $zero, $s2, $v0
    bne $v0, $zero, 2f
     nop
    break 7
2:
    li $at, -0x1
    bne $v0, $at, 3f
     lui $at, 0x8000                      # 0x80000000
    bne $s2, $at, 3f
     nop
    break 6
3:
    mfhi $v1
    lw $v0, 0x4($s1)
    addu $a0, $s1, $s3
    sll $v1, $v1, 2
    addu $v1, $v1, $v0
    lw $a1, 0x0($v1)
    addiu $s3, $s3, 0x2C
    jal TileMapInit
     addiu $s2, $s2, 0x1
    sh $s4, 0x28($s0)
    sh $s4, 0x2A($s0)
    slti $v0, $s2, 0x4
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0x2C
    li $v0, 0x1
    j 11f
     sb $v0, 0xC5($s1)
4:
    lw $v0, 0x0($s1)
    lw $v0, 0xC($v0)
    lw $v1, 0x34($v0)
    lw $v0, 0x8($s1)
    sra $v1, $v1, 8
    sra $v0, $v0, 8
    mult $v1, $v0
    mflo $v1
    addu $s2, $zero, $zero
    li $s7, 0x81
    addu $s3, $s1, $zero
    li $s6, 0x14
    li $v0, 0x44
    sw $v0, 0x10($s1)
    sra $v1, $v1, 16
    sw $v1, 0xC($s1)
5:
    lw $v0, 0xC($s1)
    sll $s0, $s2, 7
    lbu $v1, 0x9($s5)
    addu $v0, $v0, $s0
    srl $v0, $v0, 7
    divu $zero, $v0, $v1
    bne $v1, $zero, 6f
     nop
    break 7
6:
    mfhi $v1
    lw $v0, 0x4($s5)
    addu $v0, $v0, $v1
    lbu $v1, 0x0($v0)
    lbu $v0, 0x8($s5)
    div $zero, $v1, $v0
    bne $v0, $zero, 7f
     nop
    break 7
7:
    li $at, -0x1
    bne $v0, $at, 8f
     lui $at, 0x8000                      # 0x80000000
    bne $v1, $at, 8f
     nop
    break 6
8:
    mfhi $v0
    lw $v1, 0x4($s1)
    sll $v0, $v0, 2
    addu $v0, $v0, $v1
    lw $a1, 0x0($v0)
    addu $s4, $s1, $s6
    jal TileMapInit
     addu $a0, $s4, $zero
    sh $s7, 0x28($s3)
    sh $s7, 0x2A($s3)
    lw $v0, 0xC($s1)
    nor $v0, $zero, $v0
    andi $v0, $v0, 0x7F
    addiu $v0, $v0, -0x80
    addu $v0, $v0, $s0
    sh $v0, 0x24($s3)
    lw $v0, 0x10($s1)
    sh $v0, 0x26($s3)
    lw $v1, 0x0($s1)
    lb $v0, 0xFF5($v1)
    beql $v0, $zero, 10f
     addiu $s3, $s3, 0x2C
    lb $v0, 0x97($v1)
    beq $v0, $zero, 9f
     li $a0, 0x3
    li $a1, 0x2
    lui $a2, %hi(TileMapDraw)
    addiu $a2, $a2, %lo(TileMapDraw)
    jal DrawAdd
     addu $a3, $s4, $zero
9:
    addiu $s3, $s3, 0x2C
10:
    addiu $s2, $s2, 0x1
    slti $v0, $s2, 0x4
    bne $v0, $zero, 5b
     addiu $s6, $s6, 0x2C
11:
    lw $ra, 0x30($sp)
    lw $s7, 0x2C($sp)
    lw $s6, 0x28($sp)
    lw $s5, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 800033AC PictureRowEnd
# WHAT IT DOES: Gives a row's memory back.
# HOW: Frees every file and then the list of them.
# Entry: the task. Exit: nothing.
.section .text.PictureRowEnd, "ax", @progbits
.globl PictureRowEnd
PictureRowEnd:
    addiu $sp, $sp, -0x30
    sw $s2, 0x20($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    lbu $v1, 0xC4($s2)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    lui $v1, %hi(picture_row_kinds)
    addiu $v1, $v1, %lo(picture_row_kinds)
    addu $s3, $v0, $v1
    lbu $v0, 0x8($s3)
    blez $v0, 2f
     addu $s1, $zero, $zero
1:
    lw $v0, 0x4($s2)
    sll $s0, $s1, 2
    addu $v0, $s0, $v0
    lw $a0, 0x0($v0)
    jal BlockFree
     addiu $s1, $s1, 0x1
    lw $v1, 0x4($s2)
    addu $s0, $s0, $v1
    sw $v0, 0x0($s0)
    lbu $v0, 0x8($s3)
    slt $v0, $s1, $v0
    bne $v0, $zero, 1b
     nop
2:
    jal BlockFree
     lw $a0, 0x4($s2)
    sw $v0, 0x4($s2)
    lw $ra, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x30
