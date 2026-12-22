# The screen where the number of players is chosen: the numbers that drop in and
# the signs around them.

.set noreorder
.set noat
.set nomacro

# @routine 840B00C0 CountNumberStart
# WHAT IT DOES: Makes one of the numbers, above its place.
# HOW: Two pictures one over the other, 0x40 dots from number to number.
# Entry: the task, with the number. Exit: nothing.
.section .text.CountNumberStart, "ax", @progbits
.globl CountNumberStart
CountNumberStart:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, 0x6EF0
    addu $s2, $v0, $zero
    lui $a1, 0x43                        # 0x00430000
    addiu $a1, $a1, -0xE30
    jal LoadPacked
     ori $a2, $zero, 0xEEE8
    lui $a0, %hi(CountNumberEnd)
    addiu $a0, $a0, %lo(CountNumberEnd)
    jal TaskSetEnd
     addu $s1, $v0, $zero
    addu $a2, $zero, $zero
    li $t0, 0x400
    li $t1, 0xFF
    li $a3, -0x9C
    addu $a1, $s0, $zero
1:
    lbu $v0, 0x2B($s0)
    sh $a3, 0x2($a1)
    addiu $a3, $a3, 0x20
    sll $v0, $v0, 6
    addiu $v0, $v0, -0x60
    sh $v0, 0x0($a1)
    lbu $a0, 0x2B($s0)
    addiu $v1, $a2, 0x8
    addiu $a2, $a2, 0x1
    sh $t0, 0xA($a1)
    sh $t0, 0xC($a1)
    sh $t1, 0x10($a1)
    sh $zero, 0xE($a1)
    sb $zero, 0x13($a1)
    sb $zero, 0x12($a1)
    sw $s1, 0x4($a1)
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 1
    addu $v1, $v1, $v0
    sh $v1, 0x8($a1)
    slti $v0, $a2, 0x2
    bne $v0, $zero, 1b
     addiu $a1, $a1, 0x14
    sb $zero, 0x2C($s0)
    sb $zero, 0x2D($s0)
    lhu $v0, 0x1E2($s2)
    lui $a0, %hi(CountNumberUpdate)
    addiu $a0, $a0, %lo(CountNumberUpdate)
    sb $zero, 0x28($s0)
    sb $zero, 0x29($s0)
    jal TaskSetStep
     sb $v0, 0x2A($s0)
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 840B01B8 CountNumberUpdate
# WHAT IT DOES: Moves and draws one of the numbers.
# HOW: It falls to its place, waits for the view and three frames more. From then on the number pointed at turns at full size and the others
#   are small and half seen through; when it is chosen its colours change by the scene's counter. On the choice the picture of the
#   pointed number is set back with the loop's counter already past the end, so that the store lands behind the two halves: a mistake
#   of the original.
# Entry: the task. Exit: nothing.
# @table 840B09D0 CountNumberUpdate_table
.section .text.CountNumberUpdate, "ax", @progbits
.globl CountNumberUpdate
CountNumberUpdate:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lbu $v1, 0x2C($s1)
    addu $a2, $v0, $zero
    sltiu $v0, $v1, 0x5
    beq $v0, $zero, 21f
     sll $v0, $v1, 2
    lui $at, %hi(CountNumberUpdate_table)
    addu $at, $at, $v0
    lw $v0, %lo(CountNumberUpdate_table)($at)
    jr $v0
     nop
1:
    addu $s0, $zero, $zero
    addu $v1, $s1, $zero
2:
    lhu $v0, 0x2($v1)
    addiu $s0, $s0, 0x1
    addiu $v0, $v0, 0x10
    sh $v0, 0x2($v1)
    slti $v0, $s0, 0x2
    bne $v0, $zero, 2b
     addiu $v1, $v1, 0x14
    lh $v1, 0x2($s1)
    li $v0, -0x1C
    bne $v1, $v0, 22f
     addu $s0, $zero, $zero
    j 20f
     li $v0, 0x1
3:
    jal ViewFadeLeft
     addu $a0, $a2, $zero
    bne $v0, $zero, 22f
     addu $s0, $zero, $zero
    j 20f
     li $v0, 0x2
4:
    lbu $v0, 0x2D($s1)
    li $v1, 0x3
    addiu $v0, $v0, 0x1
    sb $v0, 0x2D($s1)
    andi $v0, $v0, 0xFF
    bne $v0, $v1, 22f
     addu $s0, $zero, $zero
    j 20f
     li $v0, 0x3
5:
    lhu $v1, 0x1E2($a2)
    lbu $v0, 0x2A($s1)
    beq $v1, $v0, 6f
     nop
    sb $v1, 0x2A($s1)
    sb $zero, 0x28($s1)
    j 7f
     sb $zero, 0x29($s1)
6:
    lbu $v0, 0x29($s1)
    addiu $v0, $v0, 0x1
    andi $v0, $v0, 0x3
    bne $v0, $zero, 7f
     sb $v0, 0x29($s1)
    lbu $v0, 0x28($s1)
    addiu $v0, $v0, 0x1
    andi $v0, $v0, 0x3
    sb $v0, 0x28($s1)
7:
    lhu $v1, 0x1E2($a2)
    lbu $v0, 0x2B($s1)
    beq $v1, $v0, 11f
     addu $s0, $zero, $zero
    li $t0, 0x500
    li $t1, 0x80
    ori $a3, $zero, 0x8000
    addu $a1, $s1, $zero
8:
    sh $t0, 0xC($a1)
    lhu $v0, 0xC($a1)
    div $zero, $a3, $v0
    bne $v0, $zero, 9f
     nop
    break 7
9:
    li $at, -0x1
    bne $v0, $at, 10f
     lui $at, 0x8000                      # 0x80000000
    bne $a3, $at, 10f
     nop
    break 6
10:
    mflo $v0
    sll $v0, $v0, 16
    sra $v1, $v0, 16
    mult $s0, $v1
    mflo $a0
    sh $t0, 0xA($a1)
    sh $t1, 0x10($a1)
    srl $v0, $v0, 31
    addu $v1, $v1, $v0
    sra $v1, $v1, 1
    addiu $a0, $a0, -0xC
    subu $a0, $a0, $v1
    sh $a0, 0x2($a1)
    lbu $a0, 0x2B($s1)
    addiu $v1, $s0, 0x8
    addiu $s0, $s0, 0x1
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 1
    addu $v1, $v1, $v0
    sh $v1, 0x8($a1)
    slti $v0, $s0, 0x2
    bne $v0, $zero, 8b
     addiu $a1, $a1, 0x14
    j 15f
     nop
11:
    li $t0, 0x400
    li $t2, 0xFF
    ori $a3, $zero, 0x8000
    lui $t1, %hi(count_number_frames)
    addiu $t1, $t1, %lo(count_number_frames)
    addu $a1, $s1, $zero
12:
    sh $t0, 0xC($a1)
    lhu $v0, 0xC($a1)
    div $zero, $a3, $v0
    bne $v0, $zero, 13f
     nop
    break 7
13:
    li $at, -0x1
    bne $v0, $at, 14f
     lui $at, 0x8000                      # 0x80000000
    bne $a3, $at, 14f
     nop
    break 6
14:
    mflo $v0
    sll $v0, $v0, 16
    sra $v1, $v0, 16
    mult $s0, $v1
    mflo $a0
    sh $t0, 0xA($a1)
    sh $t2, 0x10($a1)
    srl $v0, $v0, 31
    addu $v1, $v1, $v0
    sra $v1, $v1, 1
    addiu $a0, $a0, -0xC
    subu $a0, $a0, $v1
    sh $a0, 0x2($a1)
    lbu $v1, 0x2B($s1)
    addiu $a0, $s0, 0x8
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    addu $a0, $a0, $v0
    sh $a0, 0x8($a1)
    lbu $v0, 0x28($s1)
    sll $v0, $v0, 1
    addu $v0, $v0, $t1
    lhu $v0, 0x0($v0)
    addiu $s0, $s0, 0x1
    sll $v0, $v0, 1
    addu $a0, $a0, $v0
    sh $a0, 0x8($a1)
    slti $v0, $s0, 0x2
    bne $v0, $zero, 12b
     addiu $a1, $a1, 0x14
15:
    lbu $v1, 0x1E6($a2)
    li $v0, 0x1
    bnel $v1, $v0, 22f
     addu $s0, $zero, $zero
    lbu $a1, 0x2B($s1)
    li $v0, 0x4
    sb $v0, 0x2C($s1)
    lbu $v0, 0x1E3($a2)
    bnel $a1, $v0, 22f
     addu $s0, $zero, $zero
    sll $v0, $s0, 2
    addu $v0, $v0, $s0
    sll $v0, $v0, 2
    addu $v0, $s1, $v0
    addiu $a0, $s0, 0x8
    sll $v1, $a1, 1
    addu $v1, $v1, $a1
    sll $v1, $v1, 1
    addu $a0, $a0, $v1
    sh $a0, 0x8($v0)
    sb $zero, 0x28($s1)
    j 21f
     sb $zero, 0x29($s1)
16:
    lbu $v1, 0x2B($s1)
    lhu $v0, 0x1E2($a2)
    bne $v1, $v0, 19f
     nop
    addu $s0, $zero, $zero
    li $a0, 0xFF
    addu $v1, $s1, $zero
17:
    lhu $v0, 0x1E0($a2)
    andi $v0, $v0, 0x1
    beql $v0, $zero, 18f
     sb $zero, 0x13($v1)
    sb $a0, 0x13($v1)
18:
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x2
    bne $v0, $zero, 17b
     addiu $v1, $v1, 0x14
19:
    lbu $v0, 0x1E6($a2)
    bne $v0, $zero, 22f
     addu $s0, $zero, $zero
    li $v0, 0x3
20:
    sb $v0, 0x2C($s1)
21:
    addu $s0, $zero, $zero
22:
    li $a0, 0x8
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDrawScaledLit)
    addiu $a2, $a2, %lo(SheetSpriteDrawScaledLit)
    jal DrawAdd
     addu $a3, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x2
    bne $v0, $zero, 22b
     addiu $s1, $s1, 0x14
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20
.section .rodata.CountNumberUpdate_table, "a", @progbits
CountNumberUpdate_table:
    .word 1b
    .word 3b
    .word 4b
    .word 5b
    .word 16b

# @routine 840B0520 CountNumberEnd
# WHAT IT DOES: Gives a number's pictures back.
# HOW: Called when the task ends.
# Entry: the task. Exit: nothing.
.section .text.CountNumberEnd, "ax", @progbits
.globl CountNumberEnd
CountNumberEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    sw $v0, 0x4($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 840B054C CountCornersStart
# WHAT IT DOES: Makes the four corners of the frame.
# HOW: Two pictures, each used twice, the second time turned about.
# Entry: the task. Exit: nothing.
.section .text.CountCornersStart, "ax", @progbits
.globl CountCornersStart
CountCornersStart:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, 0x6EF0
    lui $a1, 0x43                        # 0x00430000
    addiu $a1, $a1, -0xE30
    jal LoadPacked
     ori $a2, $zero, 0xEEE8
    lui $a0, %hi(CountCornersEnd)
    addiu $a0, $a0, %lo(CountCornersEnd)
    jal TaskSetEnd
     addu $s1, $v0, $zero
    addu $a1, $zero, $zero
    li $t0, 0xFF
    lui $v0, %hi(count_corner_places)
    addiu $v0, $v0, %lo(count_corner_places)
    addiu $a3, $v0, 0x2
    addu $a2, $v0, $zero
1:
    lhu $v1, 0x0($a2)
    addiu $a2, $a2, 0x4
    srl $v0, $a1, 31
    addu $v0, $a1, $v0
    andi $a0, $a1, 0x1
    addiu $a1, $a1, 0x1
    sh $v1, 0x0($s0)
    lhu $v1, 0x0($a3)
    sra $v0, $v0, 1
    addiu $a3, $a3, 0x4
    sh $v0, 0x8($s0)
    slti $v0, $a1, 0x4
    sb $zero, 0xD($s0)
    sb $a0, 0xC($s0)
    sh $t0, 0xA($s0)
    sw $s1, 0x4($s0)
    sh $v1, 0x2($s0)
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0x10
    lui $a0, %hi(CountCornersDraw)
    jal TaskSetStep
     addiu $a0, $a0, %lo(CountCornersDraw)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 840B0610 CountCornersDraw
# WHAT IT DOES: Draws the four corners.
# HOW: Puts each on the list of the sprites' view.
# Entry: the task. Exit: nothing.
.section .text.CountCornersDraw, "ax", @progbits
.globl CountCornersDraw
CountCornersDraw:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $zero, $zero
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
1:
    li $a0, 0x8
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDrawLit)
    addiu $a2, $a2, %lo(SheetSpriteDrawLit)
    jal DrawAdd
     addu $a3, $s0, $zero
    addiu $s1, $s1, 0x1
    slti $v0, $s1, 0x4
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0x10
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 840B0664 CountCornersEnd
# WHAT IT DOES: Gives the corners' pictures back.
# HOW: Called when the task ends.
# Entry: the task. Exit: nothing.
.section .text.CountCornersEnd, "ax", @progbits
.globl CountCornersEnd
CountCornersEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    sw $v0, 0x4($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 840B0690 CountLineStart
# WHAT IT DOES: Makes the line over the numbers.
# HOW: Picture 6 of the sheet; the frames after choose between it and 7.
# Entry: the task. Exit: nothing.
.section .text.CountLineStart, "ax", @progbits
.globl CountLineStart
CountLineStart:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, 0x6EF0
    lui $a1, 0x43                        # 0x00430000
    addiu $a1, $a1, -0xE30
    jal LoadPacked
     ori $a2, $zero, 0xEEE8
    lui $a0, %hi(CountSignEnd)
    addiu $a0, $a0, %lo(CountSignEnd)
    jal TaskSetEnd
     addu $s1, $v0, $zero
    lui $a0, %hi(CountLineDraw)
    addiu $a0, $a0, %lo(CountLineDraw)
    li $v0, -0x60
    sh $v0, 0x0($s0)
    li $v0, -0x50
    sh $v0, 0x2($s0)
    li $v0, 0x6
    sh $v0, 0x8($s0)
    jal TaskSetStep
     sw $s1, 0x4($s0)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 840B070C CountLineDraw
# WHAT IT DOES: Draws the line over the numbers.
# HOW: The scene's state picks which of the two, and its place.
# Entry: the task. Exit: nothing.
.section .text.CountLineDraw, "ax", @progbits
.globl CountLineDraw
CountLineDraw:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $v1, 0x1E6($v0)
    li $v0, 0xA
    bnel $v1, $v0, 1f
     li $v0, -0x60
    li $v0, -0x50
    sh $v0, 0x0($s0)
    j 2f
     li $v0, 0x7
1:
    sh $v0, 0x0($s0)
    li $v0, 0x6
2:
    sh $v0, 0x8($s0)
    li $a0, 0x8
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    jal DrawAdd
     addu $a3, $s0, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 840B0774 CountSignEnd
# WHAT IT DOES: Gives the picture of the line, or of the sign at the number, back.
# HOW: Called when either task ends.
# Entry: the task. Exit: nothing.
.section .text.CountSignEnd, "ax", @progbits
.globl CountSignEnd
CountSignEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    sw $v0, 0x4($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 840B07A0 CountSignStart
# WHAT IT DOES: Makes the sign that goes with the number pointed at.
# HOW: Loads its pictures; the frames after place it.
# Entry: the task. Exit: nothing.
.section .text.CountSignStart, "ax", @progbits
.globl CountSignStart
CountSignStart:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, 0x6EF0
    lui $a1, 0x43                        # 0x00430000
    addiu $a1, $a1, -0xE30
    jal LoadPacked
     ori $a2, $zero, 0xEEE8
    lui $a0, %hi(CountSignEnd)
    addiu $a0, $a0, %lo(CountSignEnd)
    jal TaskSetEnd
     addu $s0, $v0, $zero
    lui $a0, %hi(CountSignDraw)
    addiu $a0, $a0, %lo(CountSignDraw)
    jal TaskSetStep
     sw $s0, 0x4($s1)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 840B0804 CountSignDraw
# WHAT IT DOES: Draws the sign that goes with the number pointed at.
# HOW: Each number has its place and its picture.
# Entry: the task. Exit: nothing.
.section .text.CountSignDraw, "ax", @progbits
.globl CountSignDraw
CountSignDraw:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    sw $ra, 0x1C($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lhu $v1, 0x1E2($v0)
    sll $v1, $v1, 2
    lui $at, %hi(count_sign_places)
    addu $at, $at, $v1
    lhu $v1, %lo(count_sign_places)($at)
    sh $v1, 0x0($s0)
    lhu $v1, 0x1E2($v0)
    sll $v1, $v1, 2
    lui $at, %hi(count_sign_places+0x2)
    addu $at, $at, $v1
    lhu $v1, %lo(count_sign_places+0x2)($at)
    li $a0, 0x8
    li $a1, 0x7
    sh $v1, 0x2($s0)
    lhu $v0, 0x1E2($v0)
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    addu $a3, $s0, $zero
    addiu $v0, $v0, 0x2
    jal DrawAdd
     sh $v0, 0x8($s0)
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 840B087C CountSpriteEndUnused
# WHAT IT DOES: Gives a sprite's picture back. Nothing is known to reach it.
# HOW: As the others of its kind.
# Entry: the task. Exit: nothing.
.section .text.CountSpriteEndUnused, "ax", @progbits
.globl CountSpriteEndUnused
CountSpriteEndUnused:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    sw $v0, 0x4($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 840B08A8 CountAskedSignStart
# WHAT IT DOES: Makes the sign shown while the scene is in STATE_ASKED.
# HOW: Loads its picture, from the sheet the choice of the riders uses too.
# Entry: the task. Exit: nothing.
.section .text.CountAskedSignStart, "ax", @progbits
.globl CountAskedSignStart
CountAskedSignStart:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, -0x5E30
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, -0x5280
    li $a2, 0x1B48
    sw $ra, 0x18($sp)
    jal LoadPacked
     sw $s1, 0x14($sp)
    lui $a0, %hi(CountAskedSignEnd)
    addiu $a0, $a0, %lo(CountAskedSignEnd)
    jal TaskSetEnd
     addu $s1, $v0, $zero
    lui $a0, %hi(CountAskedSignDraw)
    addiu $a0, $a0, %lo(CountAskedSignDraw)
    li $v0, -0x2C
    sh $v0, 0x0($s0)
    li $v0, -0x14
    sh $v0, 0x2($s0)
    li $v0, 0xD
    sh $v0, 0x8($s0)
    jal TaskSetStep
     sw $s1, 0x4($s0)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 840B0920 CountAskedSignDraw
# WHAT IT DOES: Draws that sign.
# HOW: Looks at the scene's state in each frame.
# Entry: the task. Exit: nothing.
.section .text.CountAskedSignDraw, "ax", @progbits
.globl CountAskedSignDraw
CountAskedSignDraw:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $v1, 0x1E6($v0)
    li $v0, 0x2
    bne $v1, $v0, 1f
     li $a0, 0x8
    li $a1, 0x7
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    jal DrawAdd
     addu $a3, $s0, $zero
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 840B0968 CountAskedSignEnd
# WHAT IT DOES: Gives that sign's picture back.
# HOW: Called when the task ends.
# Entry: the task. Exit: nothing.
.section .text.CountAskedSignEnd, "ax", @progbits
.globl CountAskedSignEnd
CountAskedSignEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    sw $v0, 0x4($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
