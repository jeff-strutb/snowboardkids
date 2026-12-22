# Models of several parts that bring their own lights: the pass for their see-through parts, and what asks for a draw.

.set noreorder
.set noat
.set nomacro

# @routine 80065670 LitModelDrawThird
# WHAT IT DOES: Draws the third display list of each part of a model under the model's own lights.
# HOW: Sets the two light colours to the model's, sets up and calls the list of each part that has one, and puts the
#   colours of the view back.
# Entry: the parts. Exit: draw_list_end moves on.
.section .text.LitModelDrawThird, "ax", @progbits
.globl LitModelDrawThird
LitModelDrawThird:
    addiu $sp, $sp, -0x70
    sw $s2, 0x60($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x68($sp)
    sw $s3, 0x64($sp)
    sw $s1, 0x5C($sp)
    jal ModelRowSetUp
     sw $s0, 0x58($sp)
    lui $a3, 0xDB0A                      # 0xDB0A0004
    lui $a2, %hi(draw_list_end)
    lw $a2, %lo(draw_list_end)($a2)
    ori $a3, $a3, 0x4
    lui $t0, 0xDB0A                      # 0xDB0A0000
    addiu $v0, $a2, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xDB0A                      # 0xDB0A0000
    sw $v0, 0x0($a2)
    lbu $v0, 0x34($s2)
    lbu $a0, 0x35($s2)
    lbu $a1, 0x36($s2)
    ori $t0, $t0, 0x18
    addiu $v1, $a2, 0x10
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $a3, 0x8($a2)
    sll $v0, $v0, 24
    sll $a0, $a0, 16
    or $v0, $v0, $a0
    sll $a1, $a1, 8
    or $v0, $v0, $a1
    sw $v0, 0x4($a2)
    lbu $v0, 0x34($s2)
    lbu $a0, 0x35($s2)
    lbu $a1, 0x36($s2)
    lui $a3, 0xDB0A                      # 0xDB0A0000
    addiu $v1, $a2, 0x18
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $t0, 0x10($a2)
    sll $v0, $v0, 24
    sll $a0, $a0, 16
    or $v0, $v0, $a0
    sll $a1, $a1, 8
    or $v0, $v0, $a1
    sw $v0, 0xC($a2)
    lbu $v0, 0x38($s2)
    lbu $a0, 0x39($s2)
    lbu $a1, 0x3A($s2)
    ori $a3, $a3, 0x1C
    addiu $v1, $a2, 0x20
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $a3, 0x18($a2)
    sll $v0, $v0, 24
    sll $a0, $a0, 16
    or $v0, $v0, $a0
    sll $a1, $a1, 8
    or $v0, $v0, $a1
    sw $v0, 0x14($a2)
    lbu $v0, 0x38($s2)
    lbu $v1, 0x39($s2)
    lbu $a0, 0x3A($s2)
    sll $v0, $v0, 24
    sll $v1, $v1, 16
    or $v0, $v0, $v1
    sll $a0, $a0, 8
    or $v0, $v0, $a0
    sw $v0, 0x1C($a2)
    lbu $v0, 0x37($s2)
    blez $v0, 3f
     addu $s1, $zero, $zero
    lui $s3, 0xDE00                      # 0xDE000000
    addu $s0, $s2, $zero
1:
    lw $v0, 0x20($s0)
    lw $v0, 0xC($v0)
    beq $v0, $zero, 2f
     addu $a0, $s2, $zero
    jal ModelRowMemberSetUp
     addu $a1, $s1, $zero
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    sw $s3, 0x0($v1)
    lw $v0, 0x20($s0)
    lw $a0, 0xC($v0)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a0, 0x4($v1)
2:
    lbu $v0, 0x37($s2)
    addiu $s1, $s1, 0x1
    slt $v0, $s1, $v0
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0x3C
3:
    lui $t0, 0xDB0A                      # 0xDB0A0004
    ori $t0, $t0, 0x4
    lui $a3, %hi(draw_list_end)
    lw $a3, %lo(draw_list_end)($a3)
    lui $a2, %hi(view_now)
    lw $a2, %lo(view_now)($a2)
    lui $t1, 0xDB0A                      # 0xDB0A0000
    addiu $v0, $a3, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xDB0A                      # 0xDB0A0000
    sw $v0, 0x0($a3)
    lbu $v0, 0x148($a2)
    lbu $a0, 0x149($a2)
    lbu $a1, 0x14A($a2)
    ori $t1, $t1, 0x18
    addiu $v1, $a3, 0x10
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $t0, 0x8($a3)
    sll $v0, $v0, 24
    sll $a0, $a0, 16
    or $v0, $v0, $a0
    sll $a1, $a1, 8
    or $v0, $v0, $a1
    sw $v0, 0x4($a3)
    lbu $v0, 0x148($a2)
    lbu $a0, 0x149($a2)
    lbu $a1, 0x14A($a2)
    lui $t0, 0xDB0A                      # 0xDB0A0000
    addiu $v1, $a3, 0x18
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $t1, 0x10($a3)
    sll $v0, $v0, 24
    sll $a0, $a0, 16
    or $v0, $v0, $a0
    sll $a1, $a1, 8
    or $v0, $v0, $a1
    sw $v0, 0xC($a3)
    lbu $v0, 0x158($a2)
    lbu $a0, 0x159($a2)
    lbu $a1, 0x15A($a2)
    ori $t0, $t0, 0x1C
    addiu $v1, $a3, 0x20
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $t0, 0x18($a3)
    sll $v0, $v0, 24
    sll $a0, $a0, 16
    or $v0, $v0, $a0
    sll $a1, $a1, 8
    or $v0, $v0, $a1
    sw $v0, 0x14($a3)
    lbu $v0, 0x158($a2)
    lbu $v1, 0x159($a2)
    lbu $a0, 0x15A($a2)
    sll $v0, $v0, 24
    sll $v1, $v1, 16
    or $v0, $v0, $v1
    sll $a0, $a0, 8
    or $v0, $v0, $a0
    sw $v0, 0x1C($a3)
    lw $ra, 0x68($sp)
    lw $s3, 0x64($sp)
    lw $s2, 0x60($sp)
    lw $s1, 0x5C($sp)
    lw $s0, 0x58($sp)
    jr $ra
     addiu $sp, $sp, 0x70

# @routine 80065900 LitModelShow
# WHAT IT DOES: Asks for a model with its own lights to be drawn in a view.
# HOW: Notes the count of parts, forgets their matrices, and asks for each of the three layers that any part has a list for.
# Entry: the view, the parts, how many. Exit: nothing.
.section .text.LitModelShow, "ax", @progbits
.globl LitModelShow
LitModelShow:
    addiu $sp, $sp, -0x28
    sw $s2, 0x20($sp)
    addu $s2, $a0, $zero
    sw $s1, 0x1C($sp)
    addu $s1, $a1, $zero
    addu $a1, $zero, $zero
    sw $s0, 0x18($sp)
    addu $s0, $zero, $zero
    sw $ra, 0x24($sp)
    blez $a2, 5f
     sb $a2, 0x37($s1)
    addu $a0, $s1, $zero
1:
    lw $v1, 0x20($a0)
    sw $zero, 0x30($a0)
    lw $v0, 0x4($v1)
    bnel $v0, $zero, 2f
     ori $s0, $s0, 0x1
2:
    lw $v0, 0x8($v1)
    bnel $v0, $zero, 3f
     ori $s0, $s0, 0x2
3:
    lw $v0, 0xC($v1)
    bnel $v0, $zero, 4f
     ori $s0, $s0, 0x4
4:
    addiu $a1, $a1, 0x1
    slt $v0, $a1, $a2
    bne $v0, $zero, 1b
     addiu $a0, $a0, 0x3C
5:
    andi $v0, $s0, 0x1
    beq $v0, $zero, 6f
     andi $a0, $s2, 0xFFFF
    li $a1, 0x1
    lui $a2, %hi(LitModelDrawFirst)
    addiu $a2, $a2, %lo(LitModelDrawFirst)
    jal DrawAdd
     addu $a3, $s1, $zero
6:
    andi $v0, $s0, 0x2
    beq $v0, $zero, 7f
     andi $a0, $s2, 0xFFFF
    li $a1, 0x3
    lui $a2, %hi(LitModelDrawSecond)
    addiu $a2, $a2, %lo(LitModelDrawSecond)
    jal DrawAdd
     addu $a3, $s1, $zero
7:
    andi $v0, $s0, 0x4
    beq $v0, $zero, 8f
     andi $a0, $s2, 0xFFFF
    li $a1, 0x5
    lui $a2, %hi(LitModelDrawThird)
    addiu $a2, $a2, %lo(LitModelDrawThird)
    jal DrawAdd
     addu $a3, $s1, $zero
8:
    lw $ra, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28
