# The window that asks "CONTINUE?" with its two answers.

.set noreorder
.set noat
.set nomacro

# @routine 8002FFD0 ContinueWindowDraw
# WHAT IT DOES: Draws the "CONTINUE?" window, its two answers and the cursor.
# HOW: Corners first, then the top and bottom edges column by column, then the
#   middle row by row. The answer under the cursor is bright, the other dim.
# Entry: self, the window. Exit: nothing.
.section .text.ContinueWindowDraw, "ax", @progbits
.globl ContinueWindowDraw
ContinueWindowDraw:
    addiu $sp, $sp, -0x48
    sw $s4, 0x40($sp)
    lui $s4, %hi(loaded_blocks)
    sw $s2, 0x38($sp)
    move $s2, $a0
    addiu $s4, $s4, %lo(loaded_blocks)
    sw $ra, 0x44($sp)
    lh $a0, 0x52($s4)
    sw $s3, 0x3C($sp)
    sw $s1, 0x34($sp)
    jal MemoryAddress
     sw $s0, 0x30($sp)
    lh $a0, 0x18($s2)
    lh $a1, 0x1A($s2)
    addiu $a0, $a0, -0x4
    addiu $a1, $a1, -0x4
    sll $t8, $a1, 16
    sll $t6, $a0, 16
    li $t0, 0x20
    li $t1, 0x20
    sw $t1, 0x14($sp)
    sw $t0, 0x10($sp)
    sra $a0, $t6, 16
    sra $a1, $t8, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x2
    lh $a0, 0x52($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s2)
    lh $a1, 0x1A($s2)
    addiu $a0, $a0, 0xD4
    addiu $a1, $a1, -0x4
    sll $t4, $a1, 16
    sll $t2, $a0, 16
    li $t6, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    sra $a0, $t2, 16
    sra $a1, $t4, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x4
    move $s1, $zero
1:
    lh $a0, 0x52($s4)
    jal MemoryAddress
     nop
    lh $t8, 0x18($s2)
    lh $a1, 0x1A($s2)
    addu $a0, $t8, $s1
    addiu $a1, $a1, -0x4
    sll $t1, $a1, 16
    sll $t9, $a0, 16
    li $t3, 0x20
    li $t4, 0x20
    sw $t4, 0x14($sp)
    sw $t3, 0x10($sp)
    sra $a0, $t9, 16
    sra $a1, $t1, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x3
    lh $a0, 0x52($s4)
    jal MemoryAddress
     nop
    lh $t5, 0x18($s2)
    lh $a1, 0x1A($s2)
    addu $a0, $t5, $s1
    addiu $a1, $a1, 0x24
    sll $t8, $a1, 16
    sll $t6, $a0, 16
    li $t0, 0x20
    li $t1, 0x20
    sw $t1, 0x14($sp)
    sw $t0, 0x10($sp)
    sra $a0, $t6, 16
    sra $a1, $t8, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x8
    addiu $s1, $s1, 0x10
    slti $at, $s1, 0xE0
    bne $at, $zero, 1b
     nop
    lh $a0, 0x52($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s2)
    lh $a1, 0x1A($s2)
    addiu $a0, $a0, -0x4
    addiu $a1, $a1, 0x24
    sll $t4, $a1, 16
    sll $t2, $a0, 16
    li $t6, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    sra $a0, $t2, 16
    sra $a1, $t4, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x7
    lh $a0, 0x52($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s2)
    lh $a1, 0x1A($s2)
    addiu $a0, $a0, 0xD4
    addiu $a1, $a1, 0x24
    sll $t0, $a1, 16
    sll $t8, $a0, 16
    li $t2, 0x20
    li $t3, 0x20
    sw $t3, 0x14($sp)
    sw $t2, 0x10($sp)
    sra $a0, $t8, 16
    sra $a1, $t0, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x9
    move $s1, $zero
    li $s3, 0xE0
2:
    lh $a0, 0x52($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s2)
    lh $t6, 0x1A($s2)
    addiu $a0, $a0, -0x4
    addu $a1, $t6, $s1
    sll $t7, $a1, 16
    sll $t4, $a0, 16
    li $t9, 0x20
    li $t0, 0x20
    sw $t0, 0x14($sp)
    sw $t9, 0x10($sp)
    sra $a0, $t4, 16
    sra $a1, $t7, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x5
    lh $a0, 0x52($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s2)
    lh $t3, 0x1A($s2)
    addiu $a0, $a0, 0xD4
    addu $a1, $t3, $s1
    sll $t4, $a1, 16
    sll $t1, $a0, 16
    li $t6, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    sra $a0, $t1, 16
    sra $a1, $t4, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x6
    move $s0, $zero
3:
    lh $a0, 0x52($s4)
    jal MemoryAddress
     nop
    lh $t8, 0x18($s2)
    lh $t1, 0x1A($s2)
    addu $a0, $t8, $s0
    addu $a1, $t1, $s1
    sll $t2, $a1, 16
    sll $t9, $a0, 16
    li $t4, 0x20
    li $t5, 0x20
    sw $t5, 0x14($sp)
    sw $t4, 0x10($sp)
    sra $a0, $t9, 16
    sra $a1, $t2, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0xB
    addiu $s0, $s0, 0x10
    bne $s0, $s3, 3b
     nop
    addiu $s1, $s1, 0x10
    li $at, 0x30
    bne $s1, $at, 2b
     nop
    lh $a0, 0x18($s2)
    lh $a1, 0x1A($s2)
    addiu $a0, $a0, 0x30
    sll $t6, $a0, 16
    lui $a2, %hi(text_continue)
    li $t8, 0x100
    sw $t8, 0x10($sp)
    addiu $a2, $a2, %lo(text_continue)
    sra $a0, $t6, 16
    sw $zero, 0x14($sp)
    jal TextDrawColour
     move $a3, $zero
    lw $t9, 0x20($s2)
    li $s0, 0x60
    bne $t9, $zero, 4f
     nop
    b 4f
     li $s0, 0x100
4:
    lh $a0, 0x48($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s2)
    lh $a1, 0x1A($s2)
    addiu $a0, $a0, 0x4C
    addiu $a1, $a1, 0x10
    sll $t2, $a1, 16
    sll $t0, $a0, 16
    li $t4, 0x20
    li $t5, 0x20
    sw $t5, 0x14($sp)
    sw $t4, 0x10($sp)
    sra $a0, $t0, 16
    sra $a1, $t2, 16
    sw $zero, 0x20($sp)
    sw $s0, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     li $a3, 0x17
    li $at, 0x100
    bne $s0, $at, 5f
     li $s0, 0x100
    b 5f
     li $s0, 0x60
    li $s0, 0x100
5:
    lh $a0, 0x48($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s2)
    lh $a1, 0x1A($s2)
    addiu $a0, $a0, 0x4C
    addiu $a1, $a1, 0x20
    sll $t8, $a1, 16
    sll $t6, $a0, 16
    li $t0, 0x20
    li $t1, 0x20
    sw $t1, 0x14($sp)
    sw $t0, 0x10($sp)
    sra $a0, $t6, 16
    sra $a1, $t8, 16
    sw $zero, 0x20($sp)
    sw $s0, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     li $a3, 0x18
    lh $a0, 0x48($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s2)
    lh $t4, 0x1A($s2)
    lw $t5, 0x20($s2)
    li $t9, 0x20
    li $t0, 0x20
    sll $t6, $t5, 4
    sw $t0, 0x14($sp)
    sw $t9, 0x10($sp)
    sw $zero, 0x18($sp)
    addu $a1, $t4, $t6
    lh $t1, 0x1C($s2)
    addiu $a1, $a1, 0x10
    addiu $a0, $a0, 0x4C
    sll $t2, $a0, 16
    sll $t7, $a1, 16
    sra $a1, $t7, 16
    sra $a0, $t2, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x12
    jal SheetSpriteDrawLit
     sw $t1, 0x1C($sp)
    lw $ra, 0x44($sp)
    lw $s0, 0x30($sp)
    lw $s1, 0x34($sp)
    lw $s2, 0x38($sp)
    lw $s3, 0x3C($sp)
    lw $s4, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 8003048C ContinueWindowRun
# WHAT IT DOES: Runs the "CONTINUE?" window: follows the screen's choice and
#   makes the cursor glow while the player chooses.
# HOW: Takes a new state from continue_order with its brightness. While asking, the
#   brightness falls for 16 frames and rises for 16. State 3 removes the window.
# Entry: self, the window. Exit: nothing.
.section .text.ContinueWindowRun, "ax", @progbits
.globl ContinueWindowRun
ContinueWindowRun:
    addiu $sp, $sp, -0x18
    lui $a1, %hi(continue_order)
    addiu $a1, $a1, %lo(continue_order)
    sw $ra, 0x14($sp)
    lbu $v1, 0x24($a0)
    lbu $v0, 0x2($a1)
    move $a2, $a0
    beq $v1, $v0, 1f
     li $at, 0x1
    sb $v0, 0x24($a0)
    lhu $t6, 0x0($a1)
    andi $v1, $v0, 0xFF
    sh $t6, 0x1C($a0)
1:
    beq $v1, $zero, 5f
     move $v0, $v1
    beq $v0, $at, 2f
     lui $t7, %hi(current_task)
    li $at, 0x2
    beq $v0, $at, 6f
     li $at, 0x3
    b 6f
     li $at, 0x3
2:
    lw $t7, %lo(current_task)($t7)
    lhu $t9, 0x1E($a2)
    lw $t8, 0x1C($t7)
    slti $at, $t9, 0x10
    beq $at, $zero, 3f
     sw $t8, 0x20($a2)
    lh $t0, 0x1C($a2)
    nop
    addiu $t1, $t0, -0x9
    b 4f
     sh $t1, 0x1C($a2)
3:
    lh $t2, 0x1C($a2)
    nop
    addiu $t3, $t2, 0x9
    sh $t3, 0x1C($a2)
4:
    lhu $t4, 0x1E($a2)
    lbu $v1, 0x24($a2)
    addiu $t5, $t4, 0x1
    andi $t6, $t5, 0x1F
    sh $t6, 0x1E($a2)
5:
    li $at, 0x3
6:
    bne $v1, $at, 7f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a2
    b 8f
     lw $ra, 0x14($sp)
7:
    lui $a1, %hi(ContinueWindowDraw)
    addiu $a1, $a1, %lo(ContinueWindowDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
8:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80030570 ContinueWindowInit
# WHAT IT DOES: Sets the "CONTINUE?" window up.
# HOW: Its place, the cursor on the first answer, full brightness.
# Entry: self, the window. Exit: nothing.
.section .text.ContinueWindowInit, "ax", @progbits
.globl ContinueWindowInit
ContinueWindowInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x70
    li $t7, -0x28
    li $t8, 0x100
    lui $a1, %hi(ContinueWindowRun)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sw $zero, 0x20($a0)
    sb $zero, 0x24($a0)
    sh $t8, 0x1C($a0)
    sh $zero, 0x1E($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(ContinueWindowRun)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
