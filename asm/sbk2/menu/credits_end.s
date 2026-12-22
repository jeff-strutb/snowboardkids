# The credits: the two pairs of pictures that come and go near their end.

.set noreorder
.set noat
.set nomacro

# @routine 850B00C0 CreditsEndPicturesStart
# WHAT IT DOES: Sets the last pictures of the credits up, not yet to be seen.
# HOW: Two pairs at the same place, each an upper and a lower half.
# Entry: the credits. Exit: nothing.
.section .text.CreditsEndPicturesStart, "ax", @progbits
.globl CreditsEndPicturesStart
CreditsEndPicturesStart:
    lw $a3, 0xDEC($a0)
    lw $t0, 0xDEC($a0)
    lw $t1, 0xDEC($a0)
    lw $t2, 0xDEC($a0)
    li $v1, -0x40
    li $a2, -0x10
    li $a1, 0xFF
    li $v0, 0x1
    sh $v0, 0xE18($a0)
    li $v0, 0x2
    sh $v0, 0xE28($a0)
    li $v0, 0x3
    sw $zero, 0xDF0($a0)
    sw $zero, 0xDF4($a0)
    sw $zero, 0xDF8($a0)
    sw $zero, 0xDFC($a0)
    sh $v1, 0xE00($a0)
    sh $a2, 0xE02($a0)
    sh $zero, 0xE08($a0)
    sh $a1, 0xE0A($a0)
    sb $zero, 0xE0C($a0)
    sb $zero, 0xE0D($a0)
    sh $v1, 0xE10($a0)
    sh $zero, 0xE12($a0)
    sh $a1, 0xE1A($a0)
    sb $zero, 0xE1C($a0)
    sb $zero, 0xE1D($a0)
    sh $v1, 0xE20($a0)
    sh $a2, 0xE22($a0)
    sh $a1, 0xE2A($a0)
    sb $zero, 0xE2C($a0)
    sb $zero, 0xE2D($a0)
    sh $v1, 0xE30($a0)
    sh $zero, 0xE32($a0)
    sh $v0, 0xE38($a0)
    sw $a3, 0xE04($a0)
    sw $t0, 0xE14($a0)
    sw $t1, 0xE24($a0)
    sw $t2, 0xE34($a0)
    sh $a1, 0xE3A($a0)
    sb $zero, 0xE3C($a0)
    jr $ra
     sb $zero, 0xE3D($a0)

# @routine 850B016C CreditsEndPicturesUpdate
# WHAT IT DOES: Lets the second pair come and go, then the first come, and draws what can be seen of them.
# HOW: At three frames of the credits a speed is set; the levels run between 0 and full.
# Entry: the credits. Exit: nothing.
.section .text.CreditsEndPicturesUpdate, "ax", @progbits
.globl CreditsEndPicturesUpdate
CreditsEndPicturesUpdate:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    sw $s0, 0x10($sp)
    lh $v1, 0x2($s1)
    li $v0, 0x1AD6
    beq $v1, $v0, 3f
     slti $v0, $v1, 0x1AD7
    beq $v0, $zero, 1f
     li $v0, 0x1A22
    beq $v1, $v0, 2f
     lui $v0, 0xC                         # 0x000C0000
    j 5f
     nop
1:
    li $v0, 0x1B30
    beq $v1, $v0, 4f
     lui $v0, 0xC                         # 0x000C0000
    j 5f
     nop
2:
    j 5f
     sw $v0, 0xDFC($s1)
3:
    lui $v0, 0xFFF4                      # 0xFFF40000
    j 5f
     sw $v0, 0xDFC($s1)
4:
    sw $v0, 0xDF4($s1)
5:
    lw $v1, 0xDF4($s1)
    beq $v1, $zero, 7f
     nop
    lw $v0, 0xDF0($s1)
    addu $v0, $v0, $v1
    lui $v1, 0xFF                        # 0x00FF0000
    sw $v0, 0xDF0($s1)
    slt $v0, $v1, $v0
    bnel $v0, $zero, 6f
     sw $v1, 0xDF0($s1)
6:
    lw $v0, 0xDF0($s1)
    bltzl $v0, 7f
     sw $zero, 0xDF0($s1)
7:
    lw $v1, 0xDFC($s1)
    beq $v1, $zero, 9f
     nop
    lw $v0, 0xDF8($s1)
    addu $v0, $v0, $v1
    lui $v1, 0xFF                        # 0x00FF0000
    sw $v0, 0xDF8($s1)
    slt $v0, $v1, $v0
    bnel $v0, $zero, 8f
     sw $v1, 0xDF8($s1)
8:
    lw $v0, 0xDF8($s1)
    bltzl $v0, 9f
     sw $zero, 0xDF8($s1)
9:
    lw $v0, 0xDF0($s1)
    beq $v0, $zero, 10f
     srl $v0, $v0, 16
    li $a0, 0x1
    li $a1, 0x4
    lui $s0, %hi(SheetSpriteDrawLit)
    addiu $s0, $s0, %lo(SheetSpriteDrawLit)
    addu $a2, $s0, $zero
    addiu $a3, $s1, 0xE00
    sh $v0, 0xE1A($s1)
    jal DrawAdd
     sh $v0, 0xE0A($s1)
    li $a0, 0x1
    li $a1, 0x4
    addu $a2, $s0, $zero
    jal DrawAdd
     addiu $a3, $s1, 0xE10
10:
    lw $v0, 0xDF8($s1)
    beq $v0, $zero, 11f
     srl $v0, $v0, 16
    li $a0, 0x1
    li $a1, 0x4
    lui $s0, %hi(SheetSpriteDrawLit)
    addiu $s0, $s0, %lo(SheetSpriteDrawLit)
    addu $a2, $s0, $zero
    addiu $a3, $s1, 0xE20
    sh $v0, 0xE3A($s1)
    jal DrawAdd
     sh $v0, 0xE2A($s1)
    li $a0, 0x1
    li $a1, 0x4
    addu $a2, $s0, $zero
    jal DrawAdd
     addiu $a3, $s1, 0xE30
11:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20
