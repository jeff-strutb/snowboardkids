# The usual shadow of an actor: a dark square under it that lies flat at the
# height 0 and fades as the actor rises.

.set noreorder
.set noat
.set nomacro

# @routine 80002C70 ActorShadowDraw
# WHAT IT DOES: Draws an actor's shadow.
# HOW: Four corners around the middle, half as wide as the kind says; how dark they are goes down by a step for each unit the actor is above 0. Lies under the body, or under the actor when it has a board, sized as the actor is, at the height 0.
# Entry: the actor. Exit: nothing.
.section .text.ActorShadowDraw, "ax", @progbits
.globl ActorShadowDraw
ActorShadowDraw:
    addiu $sp, $sp, -0x40
    sw $s2, 0x38($sp)
    addu $s2, $a0, $zero
    addiu $a0, $sp, 0x10
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    li $a2, 0x20
    sw $ra, 0x3C($sp)
    sw $s1, 0x34($sp)
    jal memcpy
     sw $s0, 0x30($sp)
    lb $v0, 0x4F($s2)
    blez $v0, 7f
     nop
    jal PictureAlloc
     li $a0, 0x40
    lw $a0, 0x30($s2)
    lbu $a1, 0x96($s2)
    nor $v1, $zero, $a0
    sra $v1, $v1, 31
    and $a0, $a0, $v1
    sra $a0, $a0, 16
    li $v1, 0x50
    subu $a3, $v1, $a0
    mult $a3, $a1
    mflo $a1
    addu $a2, $v0, $zero
    sra $a3, $a1, 8
    slti $v0, $a3, 0x2
    bne $v0, $zero, 7f
     sw $a2, 0x80($s2)
    lb $v1, 0x4F($s2)
    lui $v0, 0x1                         # 0x0001CA00
    ori $v0, $v0, 0xCA00
    mult $v1, $v0
    mflo $v1
    nop
    nop
    beq $a2, $zero, 2f
     subu $a0, $zero, $v1
    sra $a0, $a0, 14
    sh $a0, 0x0($a2)
    lw $v0, 0x80($s2)
    sh $a0, 0x4($v0)
    lw $v0, 0x80($s2)
    sh $a0, 0x10($v0)
    lw $v0, 0x80($s2)
    sra $v1, $v1, 14
    sh $v1, 0x14($v0)
    lw $v0, 0x80($s2)
    sh $v1, 0x20($v0)
    lw $v0, 0x80($s2)
    sh $v1, 0x24($v0)
    lw $v0, 0x80($s2)
    sh $v1, 0x30($v0)
    lw $v0, 0x80($s2)
    addu $a1, $zero, $zero
    sh $a0, 0x34($v0)
1:
    lw $v0, 0x80($s2)
    sll $v1, $a1, 4
    addu $v0, $v1, $v0
    sh $zero, 0x2($v0)
    lw $v0, 0x80($s2)
    addu $v0, $v1, $v0
    sb $zero, 0xC($v0)
    lw $v0, 0x80($s2)
    addu $v0, $v1, $v0
    sb $zero, 0xD($v0)
    lw $v0, 0x80($s2)
    addu $v0, $v1, $v0
    sb $zero, 0xE($v0)
    lw $v0, 0x80($s2)
    addiu $a1, $a1, 0x1
    addu $v1, $v1, $v0
    slti $v0, $a1, 0x4
    bne $v0, $zero, 1b
     sb $a3, 0xF($v1)
    lw $v0, 0x80($s2)
    li $a0, -0x20
    sh $a0, 0x8($v0)
    lw $v0, 0x80($s2)
    sh $a0, 0xA($v0)
    lw $v0, 0x80($s2)
    sh $a0, 0x18($v0)
    lw $v0, 0x80($s2)
    li $v1, 0x3E0
    sh $v1, 0x1A($v0)
    lw $v0, 0x80($s2)
    sh $v1, 0x28($v0)
    lw $v0, 0x80($s2)
    sh $v1, 0x2A($v0)
    lw $v0, 0x80($s2)
    sh $v1, 0x38($v0)
    lw $v0, 0x80($s2)
    sh $a0, 0x3A($v0)
2:
    jal PictureAlloc
     li $a0, 0x40
    beq $v0, $zero, 5f
     sw $v0, 0x84($s2)
    lh $a0, 0x18($s2)
    lh $a1, 0x1E($s2)
    jal LengthOfLine
     lh $a2, 0x24($s2)
    lh $a0, 0x1A($s2)
    lh $a1, 0x20($s2)
    lh $a2, 0x26($s2)
    jal LengthOfLine
     addu $s1, $v0, $zero
    lh $a0, 0x1C($s2)
    lh $a1, 0x22($s2)
    lh $a2, 0x28($s2)
    jal LengthOfLine
     addu $s0, $v0, $zero
    addiu $a0, $sp, 0x10
    sll $s1, $s1, 16
    sra $a1, $s1, 16
    sll $s0, $s0, 16
    sra $a2, $s0, 16
    sll $v0, $v0, 16
    jal TurnScale
     sra $a3, $v0, 16
    lw $v0, 0x0($s2)
    beq $v0, $zero, 3f
     addiu $a0, $sp, 0x24
    jal ActorHasBoard
     addu $a0, $s2, $zero
    bne $v0, $zero, 3f
     addiu $a0, $sp, 0x24
    lw $a1, 0x0($s2)
    li $a2, 0xC
    j 4f
     addiu $a1, $a1, 0x14
3:
    addiu $a1, $s2, 0x2C
    li $a2, 0xC
4:
    jal memcpy
     nop
    sw $zero, 0x28($sp)
    lw $a1, 0x84($s2)
    jal MatrixFromXformSmall
     addiu $a0, $sp, 0x10
5:
    lw $v0, 0x80($s2)
    beq $v0, $zero, 7f
     nop
    lw $v0, 0x84($s2)
    beq $v0, $zero, 7f
     lui $v0, 0xDA38                      # 0xDA380003
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    lui $a0, %hi(drawn_last)
    lh $a0, %lo(drawn_last)($a0)
    ori $v0, $v0, 0x3
    sw $v0, 0x0($a1)
    lw $v1, 0x84($s2)
    addiu $v0, $a1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    li $v0, 0x200
    beq $a0, $v0, 6f
     sw $v1, 0x4($a1)
    li $v0, 0x200
    lui $at, %hi(drawn_last)
    sh $v0, %lo(drawn_last)($at)
    addiu $v0, $a1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xDE00                      # 0xDE000000
    sw $v0, 0x8($a1)
    lui $v0, %hi(actor_shadow_setup)
    addiu $v0, $v0, %lo(actor_shadow_setup)
    sw $v0, 0xC($a1)
6:
    lui $v0, 0x100                       # 0x01004008
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    ori $v0, $v0, 0x4008
    lui $a0, 0x700                       # 0x07000204
    sw $v0, 0x0($v1)
    lw $a1, 0x80($s2)
    ori $a0, $a0, 0x204
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    li $v0, 0x406
    sw $a0, 0x8($v1)
    sw $v0, 0xC($v1)
    sw $a1, 0x4($v1)
7:
    lw $ra, 0x3C($sp)
    lw $s2, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x40
