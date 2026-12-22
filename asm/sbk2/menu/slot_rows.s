# The rows of the screen where a saved game is picked: each slot's number and
# course marks, the window that speaks of the Rumble Pak, and its words.

.set noreorder
.set noat
.set nomacro

# @routine 800333E0 SlotLabelInit
# WHAT IT DOES: Starts the label of a slot.
# HOW: Loads the screen's pictures and gives them to all thirteen pieces.
# Entry: the label. Exit: nothing.
.section .text.SlotLabelInit, "ax", @progbits
.globl SlotLabelInit
SlotLabelInit:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    lui $a0, 0x46                        # 0x00460000
    addiu $a0, $a0, -0x6CF0
    lui $a1, 0x46                        # 0x00460000
    addiu $a1, $a1, -0x6200
    jal LoadPacked
     li $a2, 0x2278
    lui $a0, %hi(SlotLabelEnd)
    addiu $a0, $a0, %lo(SlotLabelEnd)
    jal TaskSetEnd
     addu $s1, $v0, $zero
    li $v0, 0xC
    addiu $s0, $s0, 0xC0
1:
    sw $s1, 0x4($s0)
    addiu $v0, $v0, -0x1
    bgez $v0, 1b
     addiu $s0, $s0, -0x10
    lui $a0, %hi(SlotLabelDraw)
    jal TaskSetStep
     addiu $a0, $a0, %lo(SlotLabelDraw)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80033458 SlotLabelDraw
# WHAT IT DOES: Draws the label of a slot.
# HOW: Bright and wide when the slot is picked, dim and a little narrower when not. Piece 6 carries the
#      slot's number (the last slot shows the number of the picked one), the pieces from 7 on are
#      turned over. A slot just chosen flashes every second frame.
# Entry: the label. Exit: nothing.
.section .text.SlotLabelDraw, "ax", @progbits
.globl SlotLabelDraw
SlotLabelDraw:
    addiu $sp, $sp, -0x48
    sw $s2, 0x28($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x44($sp)
    sw $fp, 0x40($sp)
    sw $s7, 0x3C($sp)
    sw $s6, 0x38($sp)
    sw $s5, 0x34($sp)
    sw $s4, 0x30($sp)
    sw $s3, 0x2C($sp)
    sw $s1, 0x24($sp)
    jal SceneMemory
     sw $s0, 0x20($sp)
    addu $s4, $v0, $zero
    lhu $v0, 0xAC6($s4)
    sltiu $v0, $v0, 0x32
    beq $v0, $zero, 2f
     li $s6, 0xF
    lbu $v0, 0xAC8($s4)
    lbu $v1, 0xD0($s2)
    beq $v0, $v1, 1f
     li $v0, 0x3
    bne $v1, $v0, 3f
     li $fp, 0x48
1:
    li $s6, 0x10
    li $fp, 0x48
    li $s1, -0x90
    j 4f
     li $s7, 0xFF
2:
    li $fp, 0x48
3:
    li $s1, -0x8A
    li $s7, 0x60
4:
    lhu $v0, 0xAC6($s4)
    bne $v0, $zero, 5f
     addu $s3, $zero, $zero
    li $s6, 0x10
    li $fp, 0x48
    li $s1, -0x90
    li $s7, 0xFF
5:
    srl $t2, $s6, 1
    sw $t2, 0x14($sp)
    li $t1, 0x3
    addu $s0, $s2, $zero
    lui $t0, %hi(slot_number_pictures)
    addiu $t0, $t0, %lo(slot_number_pictures)
    addu $s5, $t0, $zero
    li $v0, 0x7
6:
    bnel $s3, $v0, 7f
     addu $s1, $s1, $s6
    addu $s1, $s1, $fp
7:
    li $v0, 0x6
    bne $s3, $v0, 9f
     addu $a1, $zero, $zero
    lbu $v0, 0xD0($s2)
    lw $t2, 0x14($sp)
    lhu $v1, 0xC($t0)
    lbu $a0, 0xD0($s2)
    subu $s1, $s1, $t2
    addu $v1, $v1, $v0
    bne $a0, $t1, 8f
     sh $v1, 0x68($s2)
    lbu $v1, 0xAC8($s4)
    lhu $v0, 0xC($t0)
    addu $v0, $v0, $v1
    sh $v0, 0x68($s2)
8:
    j 10f
     li $a1, 0x1
9:
    lhu $v0, 0x0($s5)
    sh $v0, 0x8($s0)
10:
    li $v0, -0x18
    sh $s1, 0x0($s0)
    sh $v0, 0x2($s0)
    lbu $v0, 0xD0($s2)
    addiu $v0, $v0, 0x1
    sb $v0, 0xD($s0)
    lbu $v0, 0xD0($s2)
    bne $v0, $t1, 11f
     slti $v0, $s3, 0x7
    lbu $v0, 0xAC8($s4)
    addiu $v0, $v0, 0x1
    sb $v0, 0xD($s0)
    slti $v0, $s3, 0x7
11:
    bne $v0, $zero, 12f
     sh $s7, 0xA($s0)
    li $v0, 0x1
    j 13f
     sb $v0, 0xC($s0)
12:
    sb $zero, 0xC($s0)
13:
    lbu $v1, 0xD0($s2)
    lbu $v0, 0xAC8($s4)
    bne $v1, $v0, 14f
     addu $a3, $s0, $zero
    lhu $v1, 0xAC6($s4)
    li $v0, 0x2
    bnel $v1, $v0, 15f
     addiu $s0, $s0, 0x10
    lhu $v0, 0xAC4($s4)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 14f
     li $v0, 0xFF
    sb $v0, 0xD($s0)
    addu $a3, $s0, $zero
14:
    addiu $s0, $s0, 0x10
15:
    lbu $a0, 0xD0($s2)
    addiu $s5, $s5, 0x2
    addiu $s3, $s3, 0x1
    lui $a2, %hi(SheetSpriteDrawLit)
    addiu $a2, $a2, %lo(SheetSpriteDrawLit)
    sw $t0, 0x18($sp)
    sw $t1, 0x1C($sp)
    jal DrawAdd
     addiu $a0, $a0, 0x9
    slti $v0, $s3, 0xD
    lw $t0, 0x18($sp)
    lw $t1, 0x1C($sp)
    bne $v0, $zero, 6b
     li $v0, 0x7
    lw $ra, 0x44($sp)
    lw $fp, 0x40($sp)
    lw $s7, 0x3C($sp)
    lw $s6, 0x38($sp)
    lw $s5, 0x34($sp)
    lw $s4, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 8003365C SlotLabelEnd
# WHAT IT DOES: Ends the label.
# HOW: Gives the pictures back.
# Entry: the label. Exit: nothing.
.section .text.SlotLabelEnd, "ax", @progbits
.globl SlotLabelEnd
SlotLabelEnd:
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

# @routine 80033688 SlotPakWindowInit
# WHAT IT DOES: Starts the window that asks for the Rumble Pak, and the mark in its corner.
# HOW: Fills 55 tiles, 11 across and 5 down, from the list of runs at slot_panel_tiles.
# Entry: the window. Exit: nothing.
.section .text.SlotPakWindowInit, "ax", @progbits
.globl SlotPakWindowInit
SlotPakWindowInit:
    addiu $sp, $sp, -0x28
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x24($sp)
    sw $s2, 0x20($sp)
    jal SceneMemory
     sw $s1, 0x1C($sp)
    lui $a0, 0x46                        # 0x00460000
    addiu $a0, $a0, -0x6CF0
    addu $s2, $v0, $zero
    lui $a1, 0x46                        # 0x00460000
    addiu $a1, $a1, -0x6200
    jal LoadPacked
     li $a2, 0x2278
    lui $a0, %hi(SlotPakWindowEnd)
    addiu $a0, $a0, %lo(SlotPakWindowEnd)
    jal TaskSetEnd
     addu $s1, $v0, $zero
    jal TaskGetBlock
     li $a0, 0x370
    addu $a0, $zero, $zero
    li $a1, 0xFF
    sw $v0, 0x0($s0)
1:
    lw $v0, 0x0($s0)
    sll $v1, $a0, 4
    addu $v0, $v1, $v0
    sw $s1, 0x4($v0)
    lw $v0, 0x0($s0)
    addu $v0, $v1, $v0
    sh $a1, 0xA($v0)
    lw $v0, 0x0($s0)
    addiu $a0, $a0, 0x1
    addu $v1, $v1, $v0
    slti $v0, $a0, 0x37
    bne $v0, $zero, 1b
     sb $zero, 0xD($v1)
    lui $a0, %hi(slot_panel_tiles)
    addiu $a0, $a0, %lo(slot_panel_tiles)
    lhu $v1, 0x0($a0)
    ori $v0, $zero, 0xFFFF
    beq $v1, $v0, 5f
     addu $a3, $zero, $zero
    ori $t5, $zero, 0xFFFF
    addu $a2, $zero, $zero
    addiu $t0, $a0, 0x4
    addiu $t3, $a0, 0x2
    addu $t2, $a0, $zero
2:
    lhu $v0, 0x0($t3)
    lhu $t1, 0x0($t2)
    blez $v0, 4f
     addu $a1, $zero, $zero
    lui $t4, %hi(D_8008F22E)
    addiu $t4, $t4, %lo(D_8008F22E)
3:
    lw $v1, 0x0($s0)
    andi $v0, $a3, 0xFFFF
    sll $v0, $v0, 4
    addu $v1, $v0, $v1
    sh $t1, 0x8($v1)
    lw $v1, 0x0($s0)
    lhu $a0, 0x0($t0)
    addu $v0, $v0, $v1
    sb $a0, 0xC($v0)
    addu $v0, $a2, $t4
    lhu $v0, 0x0($v0)
    addiu $a1, $a1, 0x1
    slt $v0, $a1, $v0
    bne $v0, $zero, 3b
     addiu $a3, $a3, 0x1
4:
    addiu $a2, $a2, 0x6
    addiu $t0, $t0, 0x6
    lui $v0, %hi(slot_panel_tiles)
    addu $v0, $v0, $a2
    lhu $v0, %lo(slot_panel_tiles)($v0)
    addiu $t3, $t3, 0x6
    bne $v0, $t5, 2b
     addiu $t2, $t2, 0x6
5:
    lhu $v0, 0xABE($s2)
    addiu $v0, $v0, 0x98
    sh $v0, 0x4($s0)
    lhu $v1, 0xAC0($s2)
    lui $a0, %hi(SlotPakWindowDraw)
    addiu $a0, $a0, %lo(SlotPakWindowDraw)
    li $v0, 0x13
    sw $s1, 0x8($s0)
    sh $v0, 0xC($s0)
    addiu $v1, $v1, 0x38
    jal TaskSetStep
     sh $v1, 0x6($s0)
    lw $ra, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80033800 SlotPakWindowDraw
# WHAT IT DOES: Draws the window and its blinking mark.
# HOW: The tiles follow the scene's place. The mark changes between two pictures every eighth frame
#      and stands at the moved place in states 8 and 11.
# Entry: the window. Exit: nothing.
.section .text.SlotPakWindowDraw, "ax", @progbits
.globl SlotPakWindowDraw
SlotPakWindowDraw:
    addiu $sp, $sp, -0x38
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x30($sp)
    sw $s7, 0x2C($sp)
    sw $s6, 0x28($sp)
    sw $s5, 0x24($sp)
    sw $s4, 0x20($sp)
    sw $s3, 0x1C($sp)
    sw $s1, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s4, $v0, $zero
    addu $s3, $zero, $zero
    addu $s6, $zero, $zero
    addu $s5, $zero, $zero
1:
    addu $s1, $zero, $zero
    addu $s0, $zero, $zero
    addu $s7, $s5, $zero
    li $a0, 0x8
2:
    addu $a1, $zero, $zero
    addu $a3, $s7, $s0
    lw $v1, 0x0($s2)
    lhu $v0, 0xABE($s4)
    sll $a3, $a3, 4
    addu $v1, $a3, $v1
    addu $v0, $v0, $s1
    sh $v0, 0x0($v1)
    lw $v1, 0x0($s2)
    lhu $v0, 0xAC0($s4)
    lui $a2, %hi(SheetSpriteDrawLit)
    addiu $a2, $a2, %lo(SheetSpriteDrawLit)
    addu $v1, $a3, $v1
    addu $v0, $v0, $s3
    sh $v0, 0x2($v1)
    lw $v0, 0x0($s2)
    addiu $s0, $s0, 0x1
    addiu $s1, $s1, 0x10
    jal DrawAdd
     addu $a3, $v0, $a3
    slti $v0, $s0, 0xB
    bne $v0, $zero, 2b
     li $a0, 0x8
    addiu $s3, $s3, 0x10
    addiu $s6, $s6, 0x1
    slti $v0, $s6, 0x5
    bne $v0, $zero, 1b
     addiu $s5, $s5, 0xB
    lhu $v0, 0xAC6($s4)
    xori $v1, $v0, 0x8
    sltiu $v1, $v1, 0x1
    xori $v0, $v0, 0xB
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    beq $v1, $zero, 3f
     nop
    lhu $v0, 0xAC2($s4)
    j 4f
     addiu $v0, $v0, 0x38
3:
    lhu $v0, 0xAC0($s4)
    addiu $v0, $v0, 0x38
4:
    sh $v0, 0x6($s2)
    lui $v0, %hi(frame_counter)
    lhu $v0, %lo(frame_counter)($v0)
    andi $v0, $v0, 0x7
    bne $v0, $zero, 5f
     li $a0, 0x8
    lhu $v0, 0xC($s2)
    addiu $v0, $v0, 0x1
    sh $v0, 0xC($s2)
    andi $v0, $v0, 0xFFFF
    sltiu $v0, $v0, 0x15
    bne $v0, $zero, 6f
     li $a1, 0x1
    li $v0, 0x13
    sh $v0, 0xC($s2)
    li $a0, 0x8
5:
    li $a1, 0x1
6:
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    jal DrawAdd
     addiu $a3, $s2, 0x4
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

# @routine 80033974 SlotPakWindowEnd
# WHAT IT DOES: Ends the window.
# HOW: Gives the pictures and the tiles back.
# Entry: the window. Exit: nothing.
.section .text.SlotPakWindowEnd, "ax", @progbits
.globl SlotPakWindowEnd
SlotPakWindowEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x8($s0)
    lw $a0, 0x0($s0)
    jal BlockFree
     sw $v0, 0x8($s0)
    sw $v0, 0x0($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800339AC SlotMarksInit
# WHAT IT DOES: Starts the fifteen course marks of a slot's row.
# HOW: A course that was not won has its mark put off the screen.
# Entry: the row. Exit: nothing.
.section .text.SlotMarksInit, "ax", @progbits
.globl SlotMarksInit
SlotMarksInit:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    li $a0, 0xF0
    jal TaskGetBlock
     addu $s1, $v0, $zero
    lui $a0, 0x46                        # 0x00460000
    addiu $a0, $a0, -0x6CF0
    lui $a1, 0x46                        # 0x00460000
    addiu $a1, $a1, -0x6200
    li $a2, 0x2278
    jal LoadPacked
     sw $v0, 0x4($s0)
    lbu $v1, 0x1C($s0)
    sw $v0, 0x0($s0)
    addu $v1, $s1, $v1
    lbu $v0, 0xACE($v1)
    lui $a0, %hi(SlotMarksEnd)
    addiu $a0, $a0, %lo(SlotMarksEnd)
    jal TaskSetEnd
     sb $v0, 0x1E($s0)
    addu $a1, $zero, $zero
    li $t1, -0x8
    li $t0, 0x5
    li $a3, 0xFF
    li $a2, -0x78
1:
    lbu $v1, 0x1C($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 3
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $s1, $v0
    addu $v0, $v0, $a1
    lw $v1, 0x4($s0)
    lbu $v0, 0x948($v0)
    sll $a0, $a1, 4
    addu $v1, $a0, $v1
    sltu $v0, $zero, $v0
    subu $v0, $zero, $v0
    sh $a2, 0x0($v1)
    lw $v1, 0x4($s0)
    and $v0, $v0, $t1
    ori $v0, $v0, 0xFF70
    addu $v1, $a0, $v1
    sh $v0, 0x2($v1)
    lw $v0, 0x4($s0)
    lw $v1, 0x0($s0)
    addu $v0, $a0, $v0
    sw $v1, 0x4($v0)
    lw $v0, 0x4($s0)
    addu $v0, $a0, $v0
    sh $t0, 0x8($v0)
    lw $v0, 0x4($s0)
    addu $v0, $a0, $v0
    sh $a3, 0xA($v0)
    lw $v0, 0x4($s0)
    addu $v0, $a0, $v0
    sb $zero, 0xD($v0)
    lw $v0, 0x4($s0)
    addiu $a1, $a1, 0x1
    addiu $a2, $a2, 0x10
    addu $a0, $a0, $v0
    slti $v0, $a1, 0xF
    bne $v0, $zero, 1b
     sb $zero, 0xC($a0)
    lui $a0, %hi(SlotMarksDraw)
    addiu $a0, $a0, %lo(SlotMarksDraw)
    jal TaskSetStep
     sb $zero, 0x1D($s0)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80033AE4 SlotMarksDraw
# WHAT IT DOES: Draws the course marks of a slot's row.
# HOW: The picked slot's won marks swell from bright to dark and back over 32 frames, the others and the
#      marks of courses not won stay dim. A dim row stands closer together, a chosen one flashes.
# Entry: the row. Exit: nothing.
.section .text.SlotMarksDraw, "ax", @progbits
.globl SlotMarksDraw
SlotMarksDraw:
    addiu $sp, $sp, -0x48
    sw $s0, 0x20($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x44($sp)
    sw $fp, 0x40($sp)
    sw $s7, 0x3C($sp)
    sw $s6, 0x38($sp)
    sw $s5, 0x34($sp)
    sw $s4, 0x30($sp)
    sw $s3, 0x2C($sp)
    sw $s2, 0x28($sp)
    jal SceneMemory
     sw $s1, 0x24($sp)
    addu $s2, $v0, $zero
    lhu $a0, 0xAC6($s2)
    sltiu $v0, $a0, 0x32
    bne $v0, $zero, 1f
     li $s5, 0x60
    j 3f
     sb $zero, 0x1D($s0)
1:
    beq $a0, $zero, 3f
     li $s5, 0xFF
    lbu $v1, 0xAC8($s2)
    lbu $v0, 0x1C($s0)
    bnel $v1, $v0, 2f
     sb $zero, 0x1D($s0)
    sltiu $v0, $a0, 0x2
    bne $v0, $zero, 3f
     li $s5, 0xFE
    li $s5, 0xFF
    j 3f
     sb $zero, 0x1D($s0)
2:
    xori $v0, $v0, 0x3
    sltiu $v0, $v0, 0x1
    subu $v0, $zero, $v0
    andi $v0, $v0, 0xFE
    ori $s5, $v0, 0x60
3:
    addu $s4, $zero, $zero
    andi $s3, $s5, 0xFFFF
    li $t2, 0xFE
    li $s7, 0x1
    li $t1, 0xFF
    li $t0, 0x2
    li $fp, 0x60
    addu $s1, $zero, $zero
    li $s6, -0x72
4:
    bne $s3, $t2, 11f
     li $v0, 0x3
    lbu $v1, 0x1C($s0)
    beq $v1, $v0, 8f
     sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 3
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $s2, $v0
    addu $v0, $v0, $s4
    lbu $v0, 0x948($v0)
    bne $v0, $s7, 7f
     nop
    lbu $a0, 0x1D($s0)
    sltiu $v0, $a0, 0x10
    beq $v0, $zero, 5f
     addiu $v0, $a0, 0x1
    lw $v1, 0x4($s0)
    sll $v0, $v0, 3
    j 6f
     subu $v0, $s3, $v0
5:
    li $v0, 0x1F
    beq $a0, $v0, 9f
     sll $v0, $a0, 3
    lw $v1, 0x4($s0)
    ori $v0, $v0, 0x6
6:
    addu $v1, $s1, $v1
    j 15f
     sh $v0, 0xA($v1)
7:
    lw $v0, 0x4($s0)
    addu $v0, $s1, $v0
    j 15f
     sh $fp, 0xA($v0)
8:
    addu $v0, $s2, $s4
    lbu $v0, 0xA5C($v0)
    bne $v0, $s7, 10f
     nop
9:
    lw $v0, 0x4($s0)
    addu $v0, $s1, $v0
    j 15f
     sh $s3, 0xA($v0)
10:
    lw $v0, 0x4($s0)
    j 14f
     li $v1, 0x60
11:
    lw $v0, 0x4($s0)
    addu $v0, $s1, $v0
    bne $s3, $t1, 13f
     sh $s5, 0xA($v0)
    lhu $v0, 0xAC6($s2)
    beq $v0, $t0, 13f
     nop
    lbu $v0, 0x1C($s0)
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v1, $v1, 3
    subu $v1, $v1, $v0
    sll $v1, $v1, 2
    addu $v1, $s2, $v1
    addu $v1, $v1, $s4
    lbu $v0, 0x948($v1)
    bne $v0, $s7, 12f
     nop
    lw $v0, 0x4($s0)
    addu $v0, $s1, $v0
    j 15f
     sh $t2, 0xA($v0)
12:
    lw $v0, 0x4($s0)
    j 14f
     li $v1, 0x60
13:
    bne $s3, $fp, 16f
     nop
    lbu $v0, 0x1C($s0)
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v1, $v1, 3
    subu $v1, $v1, $v0
    sll $v1, $v1, 2
    addu $v1, $s2, $v1
    addu $v1, $v1, $s4
    lbu $v0, 0x948($v1)
    beq $v0, $s7, 15f
     li $v1, 0x30
    lw $v0, 0x4($s0)
14:
    addu $v0, $s1, $v0
    sh $v1, 0xA($v0)
15:
    beq $s3, $fp, 17f
     nop
16:
    lw $v0, 0x4($s0)
    addiu $v1, $s1, -0x78
    addu $v0, $s1, $v0
    j 18f
     sh $v1, 0x0($v0)
17:
    lw $v0, 0x4($s0)
    addu $v0, $s1, $v0
    sh $s6, 0x0($v0)
18:
    lw $v0, 0x4($s0)
    addu $v0, $s1, $v0
    sb $zero, 0xD($v0)
    lhu $v0, 0xAC6($s2)
    bnel $v0, $t0, 19f
     addiu $s6, $s6, 0xF
    lbu $v1, 0x1C($s0)
    lbu $v0, 0xAC8($s2)
    bne $v1, $v0, 19f
     addiu $s6, $s6, 0xF
    lhu $v0, 0xAC4($s2)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 19f
     nop
    lw $v0, 0x4($s0)
    addu $v0, $s1, $v0
    sb $t1, 0xD($v0)
19:
    lbu $a0, 0x1C($s0)
    addiu $s4, $s4, 0x1
    lw $a3, 0x4($s0)
    addu $a1, $zero, $zero
    lui $a2, %hi(SheetSpriteDrawLit)
    addiu $a2, $a2, %lo(SheetSpriteDrawLit)
    sw $t0, 0x10($sp)
    sw $t1, 0x14($sp)
    sw $t2, 0x18($sp)
    addiu $a0, $a0, 0x9
    jal DrawAdd
     addu $a3, $a3, $s1
    slti $v0, $s4, 0xF
    lw $t0, 0x10($sp)
    lw $t1, 0x14($sp)
    lw $t2, 0x18($sp)
    bne $v0, $zero, 4b
     addiu $s1, $s1, 0x10
    andi $v1, $s5, 0xFFFF
    li $v0, 0xFE
    bnel $v1, $v0, 20f
     sb $zero, 0x1D($s0)
    lbu $v1, 0x1C($s0)
    li $v0, 0x3
    beql $v1, $v0, 20f
     sb $zero, 0x1D($s0)
    lbu $v0, 0x1D($s0)
    addiu $v0, $v0, 0x1
    andi $v0, $v0, 0x1F
    sb $v0, 0x1D($s0)
20:
    lw $ra, 0x44($sp)
    lw $fp, 0x40($sp)
    lw $s7, 0x3C($sp)
    lw $s6, 0x38($sp)
    lw $s5, 0x34($sp)
    lw $s4, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 80033E08 SlotMarksEnd
# WHAT IT DOES: Ends a row's course marks.
# HOW: Gives the pictures and the marks back.
# Entry: the row. Exit: nothing.
.section .text.SlotMarksEnd, "ax", @progbits
.globl SlotMarksEnd
SlotMarksEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x0($s0)
    lw $a0, 0x4($s0)
    jal BlockFree
     sw $v0, 0x0($s0)
    sw $v0, 0x4($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80033E40 SlotEmptyInit
# WHAT IT DOES: Starts the line of text an empty slot shows.
# HOW: Loads the letters and sets the line up.
# Entry: the row. Exit: nothing.
.section .text.SlotEmptyInit, "ax", @progbits
.globl SlotEmptyInit
SlotEmptyInit:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    li $a0, 0x1
    jal LettersLoad
     addu $s0, $v0, $zero
    lbu $v1, 0x1C($s1)
    sw $v0, 0x0($s1)
    addu $s0, $s0, $v1
    lbu $v0, 0xACE($s0)
    lui $a0, %hi(SlotEmptyEnd)
    addiu $a0, $a0, %lo(SlotEmptyEnd)
    jal TaskSetEnd
     sb $v0, 0x1E($s1)
    li $v0, -0x26
    sh $v0, 0x8($s1)
    li $v0, -0x4
    sh $v0, 0xA($s1)
    lui $v1, %hi(D_8008F7D8)
    lw $v1, %lo(D_8008F7D8)($v1)
    lw $a1, 0x0($s1)
    lui $a0, %hi(SlotEmptyDraw)
    addiu $a0, $a0, %lo(SlotEmptyDraw)
    li $v0, 0xFF
    sh $v0, 0x14($s1)
    sb $zero, 0x18($s1)
    sh $v0, 0x16($s1)
    sb $zero, 0x1D($s1)
    sw $v1, 0xC($s1)
    jal TaskSetStep
     sw $a1, 0x10($s1)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80033EDC SlotEmptyDraw
# WHAT IT DOES: Draws the line of an empty slot.
# HOW: Bright while the slot is picked or is the last one, dim otherwise and from state 50 on.
# Entry: the row. Exit: nothing.
.section .text.SlotEmptyDraw, "ax", @progbits
.globl SlotEmptyDraw
SlotEmptyDraw:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    addu $a0, $v0, $zero
    lbu $v1, 0x1C($s0)
    lbu $v0, 0xAC8($a0)
    beq $v1, $v0, 1f
     li $v0, 0x3
    bne $v1, $v0, 2f
     li $v0, 0x60
1:
    lhu $v0, 0xAC6($a0)
    sltiu $v0, $v0, 0x32
    bne $v0, $zero, 2f
     li $v0, 0xFF
    li $v0, 0x60
2:
    sh $v0, 0x14($s0)
    lbu $a0, 0x1C($s0)
    addu $a1, $zero, $zero
    lui $a2, %hi(LettersDrawLine)
    addiu $a2, $a2, %lo(LettersDrawLine)
    addiu $a3, $s0, 0x8
    jal DrawAdd
     addiu $a0, $a0, 0x9
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80033F50 SlotEmptyEnd
# WHAT IT DOES: Ends the line.
# HOW: Gives the letters back.
# Entry: the row. Exit: nothing.
.section .text.SlotEmptyEnd, "ax", @progbits
.globl SlotEmptyEnd
SlotEmptyEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x0($s0)
    sw $v0, 0x0($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80033F7C SlotNumbersInit
# WHAT IT DOES: Starts the fifteen course numbers of a slot's row.
# HOW: 1 to 9 are written in the small letters, the six after them have pictures of their own. The
#      number of a course that was won is lower, off the row's mark; the others stand off the screen.
# Entry: the row. Exit: nothing.
.section .text.SlotNumbersInit, "ax", @progbits
.globl SlotNumbersInit
SlotNumbersInit:
    addiu $sp, $sp, -0x50
    sw $s4, 0x38($sp)
    addu $s4, $a0, $zero
    sw $ra, 0x4C($sp)
    sw $fp, 0x48($sp)
    sw $s7, 0x44($sp)
    sw $s6, 0x40($sp)
    sw $s5, 0x3C($sp)
    sw $s3, 0x34($sp)
    sw $s2, 0x30($sp)
    sw $s1, 0x2C($sp)
    jal SceneMemory
     sw $s0, 0x28($sp)
    lui $a0, 0x46                        # 0x00460000
    addiu $a0, $a0, -0x6CF0
    lui $a1, 0x46                        # 0x00460000
    addiu $a1, $a1, -0x6200
    li $a2, 0x2278
    jal LoadPacked
     sw $v0, 0x14($sp)
    lui $a0, %hi(SlotNumbersEnd)
    addiu $a0, $a0, %lo(SlotNumbersEnd)
    jal TaskSetEnd
     sw $v0, 0x1C($sp)
    addu $s3, $zero, $zero
    li $a3, 0xFF
    li $fp, -0x78
    li $s7, -0x90
    li $s6, -0x70
    addu $s1, $s4, $zero
    li $s5, 0xCC
1:
    lbu $v1, 0xF0($s4)
    lw $t0, 0x14($sp)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 3
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $t0, $v0
    addu $v0, $v0, $s3
    lbu $v0, 0x948($v0)
    li $t0, -0x90
    sltiu $v0, $v0, 0x1
    subu $v0, $zero, $v0
    and $s2, $v0, $t0
    slti $v0, $s3, 0x9
    beq $v0, $zero, 2f
     addu $s0, $s4, $s5
    addu $a0, $s0, $zero
    lui $a1, %hi(D_8009E488)
    addiu $a1, $a1, %lo(D_8009E488)
    addiu $a2, $s3, 0x1
    jal sprintf
     sw $a3, 0x20($sp)
    sh $s6, 0x60($s1)
    sh $s2, 0x62($s1)
    sw $s0, 0x68($s1)
    sh $zero, 0x64($s1)
    lw $a3, 0x20($sp)
    j 3f
     sh $a3, 0x66($s1)
2:
    addu $v0, $s4, $s7
    sh $fp, 0x0($v0)
    sh $s2, 0x2($v0)
    lw $t0, 0x1C($sp)
    addiu $v1, $s3, 0x4
    sh $v1, 0x8($v0)
    sh $a3, 0xA($v0)
    sb $zero, 0xD($v0)
    sb $zero, 0xC($v0)
    sw $t0, 0x4($v0)
3:
    addiu $fp, $fp, 0x10
    addiu $s7, $s7, 0x10
    addiu $s6, $s6, 0x10
    addiu $s1, $s1, 0xC
    addiu $s3, $s3, 0x1
    slti $v0, $s3, 0xF
    bne $v0, $zero, 1b
     addiu $s5, $s5, 0x4
    lui $a0, %hi(SlotNumbersDraw)
    jal TaskSetStep
     addiu $a0, $a0, %lo(SlotNumbersDraw)
    lw $ra, 0x4C($sp)
    lw $fp, 0x48($sp)
    lw $s7, 0x44($sp)
    lw $s6, 0x40($sp)
    lw $s5, 0x3C($sp)
    lw $s4, 0x38($sp)
    lw $s3, 0x34($sp)
    lw $s2, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @routine 800340F4 SlotNumbersDraw
# WHAT IT DOES: Draws the course numbers of a slot's row.
# HOW: As the marks, without their swelling: bright for a won course of the picked slot, half dark for
#      the others, and flashing when the slot has been chosen.
# Entry: the row. Exit: nothing.
.section .text.SlotNumbersDraw, "ax", @progbits
.globl SlotNumbersDraw
SlotNumbersDraw:
    addiu $sp, $sp, -0x48
    sw $s0, 0x20($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x44($sp)
    sw $fp, 0x40($sp)
    sw $s7, 0x3C($sp)
    sw $s6, 0x38($sp)
    sw $s5, 0x34($sp)
    sw $s4, 0x30($sp)
    sw $s3, 0x2C($sp)
    sw $s2, 0x28($sp)
    jal SceneMemory
     sw $s1, 0x24($sp)
    addu $s4, $v0, $zero
    lhu $v1, 0xAC6($s4)
    sltiu $v0, $v1, 0x32
    beq $v0, $zero, 2f
     li $s6, 0x60
    beq $v1, $zero, 2f
     li $s6, 0xFF
    lbu $v0, 0xAC8($s4)
    lbu $a0, 0xF0($s0)
    bne $v0, $a0, 1f
     xori $v0, $a0, 0x3
    sltiu $v0, $v1, 0x2
    xori $v0, $v0, 0x1
    subu $v0, $zero, $v0
    andi $v0, $v0, 0xFF
    j 2f
     ori $s6, $v0, 0xFE
1:
    sltiu $v0, $v0, 0x1
    subu $v0, $zero, $v0
    andi $v0, $v0, 0xFE
    ori $s6, $v0, 0x60
2:
    addu $s1, $zero, $zero
    andi $t0, $s6, 0xFFFF
    li $s2, -0x90
    addu $s5, $zero, $zero
    li $t1, 0x60
    addu $s3, $s0, $zero
    li $fp, -0x72
    li $s7, -0x6A
    sw $t0, 0x14($sp)
    sw $t1, 0x1C($sp)
3:
    slti $v0, $s1, 0x9
    beq $v0, $zero, 4f
     addu $v0, $s0, $s2
    j 5f
     sh $s6, 0x66($s3)
4:
    sh $s6, 0xA($v0)
5:
    lw $t0, 0x14($sp)
    li $t1, 0xFF
    bne $t0, $t1, 9f
     li $t0, 0x2
    lhu $v0, 0xAC6($s4)
    beq $v0, $t0, 9f
     li $t1, 0x1
    lbu $v0, 0xF0($s0)
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v1, $v1, 3
    subu $v1, $v1, $v0
    sll $v1, $v1, 2
    addu $v1, $s4, $v1
    addu $v1, $v1, $s1
    lbu $v0, 0x948($v1)
    bne $v0, $t1, 7f
     slti $v0, $s1, 0x9
    beq $v0, $zero, 6f
     li $v0, 0xFE
    j 12f
     sh $v0, 0x66($s3)
6:
    j 11f
     addu $v1, $s0, $s2
7:
    beq $v0, $zero, 8f
     li $t0, 0x60
    j 12f
     sh $t0, 0x66($s3)
8:
    addu $v1, $s0, $s2
    j 11f
     li $v0, 0x60
9:
    lw $t1, 0x14($sp)
    li $t0, 0x60
    bne $t1, $t0, 13f
     slti $v0, $s1, 0x9
    lbu $v0, 0xF0($s0)
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v1, $v1, 3
    subu $v1, $v1, $v0
    sll $v1, $v1, 2
    addu $v1, $s4, $v1
    addu $v1, $v1, $s1
    lbu $v0, 0x948($v1)
    li $t1, 0x1
    beq $v0, $t1, 12f
     slti $v0, $s1, 0x9
    beq $v0, $zero, 10f
     li $v0, 0x30
    j 12f
     sh $v0, 0x66($s3)
10:
    addu $v1, $s0, $s2
11:
    sh $v0, 0xA($v1)
12:
    lw $t0, 0x14($sp)
    li $t1, 0x60
    beq $t0, $t1, 15f
     slti $v0, $s1, 0x9
13:
    beq $v0, $zero, 14f
     addiu $v0, $s5, -0x70
    j 17f
     sh $v0, 0x60($s3)
14:
    addu $v1, $s0, $s2
    addiu $v0, $s5, -0x78
    j 17f
     sh $v0, 0x0($v1)
15:
    beq $v0, $zero, 16f
     addu $v0, $s0, $s2
    j 17f
     sh $s7, 0x60($s3)
16:
    sh $fp, 0x0($v0)
17:
    slti $v0, $s1, 0x9
    beq $v0, $zero, 18f
     addu $v0, $s0, $s2
    j 19f
     sh $zero, 0x64($s3)
18:
    sb $zero, 0xD($v0)
19:
    lhu $v0, 0xAC6($s4)
    li $t0, 0x2
    bne $v0, $t0, 22f
     slti $v0, $s1, 0x9
    lbu $v1, 0xF0($s0)
    lbu $v0, 0xAC8($s4)
    bne $v1, $v0, 22f
     slti $v0, $s1, 0x9
    lhu $v0, 0xAC4($s4)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 21f
     slti $v0, $s1, 0x9
    beq $v0, $zero, 20f
     li $t1, 0xFF
    j 22f
     sh $t1, 0x64($s3)
20:
    addu $v0, $s0, $s2
    li $t0, 0xFF
    sb $t0, 0xD($v0)
21:
    slti $v0, $s1, 0x9
22:
    beq $v0, $zero, 23f
     li $a1, 0x1
    lw $t1, 0x1C($sp)
    lbu $a0, 0xF0($s0)
    lui $a2, %hi(SmallLettersDrawDark)
    addiu $a2, $a2, %lo(SmallLettersDrawDark)
    j 24f
     addu $a3, $s0, $t1
23:
    lbu $a0, 0xF0($s0)
    lui $a2, %hi(SheetSpriteDrawLit)
    addiu $a2, $a2, %lo(SheetSpriteDrawLit)
    addu $a3, $s0, $s2
24:
    jal DrawAdd
     addiu $a0, $a0, 0x9
    addiu $s2, $s2, 0x10
    addiu $s5, $s5, 0x10
    lw $t0, 0x1C($sp)
    addiu $s3, $s3, 0xC
    addiu $fp, $fp, 0xF
    addiu $s7, $s7, 0xF
    addiu $s1, $s1, 0x1
    slti $v0, $s1, 0xF
    addiu $t0, $t0, 0xC
    bne $v0, $zero, 3b
     sw $t0, 0x1C($sp)
    lw $ra, 0x44($sp)
    lw $fp, 0x40($sp)
    lw $s7, 0x3C($sp)
    lw $s6, 0x38($sp)
    lw $s5, 0x34($sp)
    lw $s4, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 800343D0 SlotNumbersEnd
# WHAT IT DOES: Ends a row's course numbers.
# HOW: Gives the pictures back.
# Entry: the row. Exit: nothing.
.section .text.SlotNumbersEnd, "ax", @progbits
.globl SlotNumbersEnd
SlotNumbersEnd:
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

# @routine 800343FC SlotTitleInit
# WHAT IT DOES: Starts the screen's title and the words about the Rumble Pak.
# HOW: Loads the letters and sets up both lines.
# Entry: the two lines. Exit: nothing.
.section .text.SlotTitleInit, "ax", @progbits
.globl SlotTitleInit
SlotTitleInit:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    li $a0, 0x1
    jal LettersLoad
     addu $s2, $v0, $zero
    lui $a0, %hi(SlotTitleEnd)
    addiu $a0, $a0, %lo(SlotTitleEnd)
    jal TaskSetEnd
     addu $s1, $v0, $zero
    li $v0, -0x78
    sh $v0, 0x0($s0)
    li $v0, -0x60
    li $a1, 0xFF
    sh $v0, 0x2($s0)
    sw $s1, 0x8($s0)
    sh $a1, 0xC($s0)
    sb $zero, 0x10($s0)
    sh $a1, 0xE($s0)
    lhu $v0, 0xABE($s2)
    addiu $v0, $v0, 0xA
    sh $v0, 0x14($s0)
    lhu $v1, 0xAC0($s2)
    lui $a0, %hi(SlotTitleDraw)
    addiu $a0, $a0, %lo(SlotTitleDraw)
    li $v0, 0x4
    sw $s1, 0x1C($s0)
    sh $a1, 0x20($s0)
    sb $v0, 0x24($s0)
    sh $a1, 0x22($s0)
    addiu $v1, $v1, 0xA
    jal TaskSetStep
     sh $v1, 0x16($s0)
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800344A8 SlotTitleDraw
# WHAT IT DOES: Writes the title in the middle and, from state 6 on, what is to be done with the Rumble Pak.
# HOW: First to put it in, from state 10 on not to take it out; in states 9 and 10 the words flash.
# Entry: the two lines. Exit: nothing.
.section .text.SlotTitleDraw, "ax", @progbits
.globl SlotTitleDraw
SlotTitleDraw:
    addiu $sp, $sp, -0x38
    sw $s0, 0x28($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x30($sp)
    jal SceneMemory
     sw $s1, 0x2C($sp)
    addu $s1, $v0, $zero
    lhu $v0, 0xAC6($s1)
    sltiu $v0, $v0, 0x3D
    bne $v0, $zero, 1f
     nop
    lbu $v0, 0xAC9($s1)
    beq $v0, $zero, 7f
     nop
1:
    lbu $v0, 0xACB($s1)
    sll $v0, $v0, 2
    lui $a0, %hi(slot_row_texts)
    addu $a0, $a0, $v0
    lw $a0, %lo(slot_row_texts)($a0)
    jal MessageWidth
     sw $a0, 0x4($s0)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    li $a2, 0x120
    subu $a2, $a2, $v0
    srl $v0, $a2, 31
    addu $a2, $a2, $v0
    lh $a3, 0x2($s0)
    lbu $v0, 0xD($s0)
    sra $a2, $a2, 1
    addiu $a2, $a2, -0x90
    sh $a2, 0x0($s0)
    sw $v0, 0x10($sp)
    lbu $v0, 0xF($s0)
    sw $v0, 0x14($sp)
    lbu $v1, 0x10($s0)
    li $v0, 0x8
    sw $v0, 0x1C($sp)
    sw $zero, 0x20($sp)
    sw $v1, 0x18($sp)
    lw $a0, 0x8($s0)
    lw $a1, 0x4($s0)
    sll $a2, $a2, 16
    jal LettersWrite
     sra $a2, $a2, 16
    lhu $v1, 0xAC6($s1)
    sltiu $v0, $v1, 0x6
    bne $v0, $zero, 7f
     sltiu $v0, $v1, 0xA
    bne $v0, $zero, 2f
     nop
    lui $v0, %hi(slot_help_other)
    lw $v0, %lo(slot_help_other)($v0)
    j 3f
     sw $v0, 0x18($s0)
2:
    lui $v0, %hi(slot_help_usual)
    lw $v0, %lo(slot_help_usual)($v0)
    sw $v0, 0x18($s0)
3:
    lhu $v0, 0xAC6($s1)
    xori $v1, $v0, 0x8
    sltiu $v1, $v1, 0x1
    xori $v0, $v0, 0xB
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    beq $v1, $zero, 4f
     nop
    lhu $v0, 0xAC2($s1)
    j 5f
     addiu $v0, $v0, 0xA
4:
    lhu $v0, 0xAC0($s1)
    addiu $v0, $v0, 0xA
5:
    sh $v0, 0x16($s0)
    lhu $v0, 0xAC6($s1)
    addiu $v0, $v0, -0x9
    sltiu $v0, $v0, 0x2
    beq $v0, $zero, 6f
     li $v0, 0x4
    lhu $v0, 0xAC4($s1)
    andi $v0, $v0, 0x1
    bne $v0, $zero, 6f
     li $v0, 0xFF
    li $v0, 0x4
6:
    sb $v0, 0x24($s0)
    lbu $v0, 0x21($s0)
    lh $a2, 0x14($s0)
    lh $a3, 0x16($s0)
    sw $v0, 0x10($sp)
    lbu $v0, 0x23($s0)
    sw $v0, 0x14($sp)
    lbu $v1, 0x24($s0)
    li $v0, 0x8
    sw $v0, 0x1C($sp)
    sw $zero, 0x20($sp)
    sw $v1, 0x18($sp)
    lw $a0, 0x1C($s0)
    jal LettersWrite
     lw $a1, 0x18($s0)
7:
    lw $ra, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 80034640 SlotTitleEnd
# WHAT IT DOES: Ends the title and the words.
# HOW: Gives the letters back.
# Entry: the two lines. Exit: nothing.
.section .text.SlotTitleEnd, "ax", @progbits
.globl SlotTitleEnd
SlotTitleEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x8($s0)
    sw $v0, 0x8($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
