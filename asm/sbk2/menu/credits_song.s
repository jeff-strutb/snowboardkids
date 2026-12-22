# The credits: the words of the song, a line at a time, with the letters changing
# colour as they are sung.

.set noreorder
.set noat
.set nomacro

# @routine 850B02E0 CreditsSongStart
# WHAT IT DOES: Sets the song's words up, before the first line.
# HOW: Two copies of the text in two palettes, one over the other.
# Entry: the credits, with its font, texts and times. Exit: nothing.
.section .text.CreditsSongStart, "ax", @progbits
.globl CreditsSongStart
CreditsSongStart:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    li $v0, -0x1
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    sh $v0, 0x9A0($s0)
    lw $v0, 0x960($s0)
    lw $v1, 0x960($s0)
    lw $a0, 0x964($s0)
    lh $a1, 0x9A0($s0)
    li $s1, 0xFF
    addu $a2, $zero, $zero
    sh $zero, 0x96C($s0)
    sh $zero, 0x96E($s0)
    sh $s1, 0x978($s0)
    sh $s1, 0x97A($s0)
    sb $zero, 0x97C($s0)
    sh $zero, 0x980($s0)
    sh $zero, 0x982($s0)
    sw $v0, 0x974($s0)
    jal MessageFind
     sw $v1, 0x988($s0)
    sw $v0, 0x984($s0)
    li $v0, 0x2
    sh $s1, 0x98C($s0)
    sh $s1, 0x98E($s0)
    sb $v0, 0x990($s0)
    sh $zero, 0x9A4($s0)
    sh $zero, 0x9A6($s0)
    sh $zero, 0x9AC($s0)
    sw $zero, 0x99C($s0)
    sw $zero, 0x998($s0)
    sh $zero, 0x9B0($s0)
    sh $zero, 0x9B2($s0)
    sh $zero, 0x9AE($s0)
    sw $zero, 0x994($s0)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 850B0388 CreditsSongUpdate
# WHAT IT DOES: Runs the song's words for one frame: the next line when its time comes, the fading, and the edge up to which the line is in
#   its second palette. Nothing is known to reach it.
# HOW: An entry of the song's file is a row of times, one for each letter, with TIME_PAUSE set in those that belong to none; in its time the edge
#   goes over one letter. An entry may be empty: then nothing is written until the next. The text is drawn twice, in a view as wide as
#   the line and in one that ends at the edge.
# Entry: the credits. Exit: nothing.
.section .text.CreditsSongUpdate, "ax", @progbits
.globl CreditsSongUpdate
CreditsSongUpdate:
    addiu $sp, $sp, -0x48
    sw $s2, 0x38($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x40($sp)
    sw $s3, 0x3C($sp)
    sw $s1, 0x34($sp)
    sw $s0, 0x30($sp)
    lh $a0, 0x2($s2)
    lh $v1, 0x9AC($s2)
    slt $v0, $a0, $v1
    bne $v0, $zero, 3f
     addiu $v0, $v1, -0x2
    lw $a0, 0x95C($s2)
    lhu $v0, 0x9A6($s2)
    sh $zero, 0x9B0($s2)
    sh $zero, 0x9B2($s2)
    sh $zero, 0x9A4($s2)
    sw $zero, 0x99C($s2)
    sw $zero, 0x998($s2)
    sh $zero, 0x9AE($s2)
    sh $zero, 0x9B4($s2)
    addiu $v0, $v0, 0x1
    sll $a1, $v0, 16
    sra $a1, $a1, 16
    jal SongWordsTimes
     sh $v0, 0x9A6($s2)
    beq $v0, $zero, 1f
     nop
    lhu $v0, 0x9A0($s2)
    addiu $v0, $v0, 0x1
    sh $v0, 0x9A0($s2)
1:
    lw $a0, 0x95C($s2)
    jal SongWordsCount
     lh $s0, 0x9A6($s2)
    addiu $v0, $v0, -0x1
    slt $s0, $s0, $v0
    beq $s0, $zero, 2f
     li $v0, 0x7530
    lh $a1, 0x9A6($s2)
    lw $a0, 0x95C($s2)
    jal SongWordsFrame
     addiu $a1, $a1, 0x1
    j 5f
     sh $v0, 0x9AC($s2)
2:
    j 5f
     sh $v0, 0x9AC($s2)
3:
    slt $v0, $a0, $v0
    bne $v0, $zero, 4f
     lui $v1, 0x80                        # 0x00800000
    lw $v0, 0x994($s2)
    lui $v1, 0xFF80                      # 0xFF800000
    addu $v0, $v0, $v1
    bgez $v0, 5f
     sw $v0, 0x994($s2)
    j 5f
     sw $zero, 0x994($s2)
4:
    lw $v0, 0x994($s2)
    addu $v0, $v0, $v1
    lui $v1, 0xFF                        # 0x00FF0000
    sw $v0, 0x994($s2)
    slt $v0, $v1, $v0
    bnel $v0, $zero, 5f
     sw $v1, 0x994($s2)
5:
    lw $a0, 0x95C($s2)
    jal SongWordsTimes
     lh $a1, 0x9A6($s2)
    beq $v0, $zero, 19f
     nop
    lh $v0, 0x9B4($s2)
    bne $v0, $zero, 7f
     addu $v1, $v0, $zero
    lh $v0, 0x9AE($s2)
    beq $v0, $zero, 9f
     li $s0, -0x1
    lh $v0, 0x9B2($s2)
    beq $v0, $zero, 6f
     li $v0, -0x1
    lw $v1, 0x998($s2)
    beq $v1, $v0, 6f
     nop
    lw $v0, 0x99C($s2)
    addu $v0, $v0, $v1
    sw $v0, 0x99C($s2)
6:
    lhu $v0, 0x9AE($s2)
    addiu $v0, $v0, -0x1
    j 8f
     sh $v0, 0x9AE($s2)
7:
    addiu $v0, $v1, -0x1
    sh $v0, 0x9B4($s2)
8:
    lh $v0, 0x9AE($s2)
    bne $v0, $zero, 16f
     nop
    li $s0, -0x1
9:
    lw $a0, 0x95C($s2)
    jal SongWordsLength
     lh $a1, 0x9A6($s2)
    lh $v1, 0x9B0($s2)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    slt $v1, $v1, $v0
    beq $v1, $zero, 16f
     nop
    lw $a0, 0x95C($s2)
    jal SongWordsTimes
     lh $a1, 0x9A6($s2)
    lh $v1, 0x9B0($s2)
    addu $v0, $v0, $v1
    lbu $v0, 0x0($v0)
    sh $v0, 0x9AE($s2)
    lh $v0, 0x9B2($s2)
    lhu $v1, 0x9AE($s2)
    sll $v0, $v0, 20
    sw $v0, 0x99C($s2)
    andi $v0, $v1, 0x80
    beq $v0, $zero, 10f
     andi $v0, $v1, 0x7F
    sh $v0, 0x9AE($s2)
    j 15f
     sw $s0, 0x998($s2)
10:
    sll $v0, $v1, 16
    sra $v1, $v0, 16
    beq $v1, $zero, 13f
     lui $v0, 0x10                        # 0x00100000
    div $zero, $v0, $v1
    bne $v1, $zero, 11f
     nop
    break 7
11:
    li $at, -0x1
    bne $v1, $at, 12f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 12f
     nop
    break 6
12:
    mflo $v0
    nop
    nop
    j 14f
     sw $v0, 0x998($s2)
13:
    sw $s0, 0x998($s2)
14:
    lhu $v0, 0x9B2($s2)
    addiu $v0, $v0, 0x1
    sh $v0, 0x9B2($s2)
15:
    lhu $v0, 0x9B0($s2)
    lh $v1, 0x9AE($s2)
    addiu $v0, $v0, 0x1
    beq $v1, $zero, 9b
     sh $v0, 0x9B0($s2)
16:
    lh $v0, 0x9A4($s2)
    bne $v0, $zero, 17f
     nop
    lw $a0, 0x964($s2)
    lh $a1, 0x9A0($s2)
    jal MessageFind
     addu $a2, $zero, $zero
    lw $a0, 0x964($s2)
    lh $a1, 0x9A0($s2)
    addu $a2, $zero, $zero
    jal MessageFind
     sw $v0, 0x970($s2)
    lw $a0, 0x970($s2)
    jal MessageWidth
     sw $v0, 0x984($s2)
    sh $v0, 0x9A8($s2)
17:
    lhu $v0, 0x9A8($s2)
    lh $s3, 0x99C($s2)
    sll $v0, $v0, 16
    sra $v1, $v0, 16
    srl $v0, $v0, 31
    addu $v0, $v1, $v0
    sra $v0, $v0, 1
    subu $s0, $zero, $v0
    slt $v0, $v1, $s3
    bnel $v0, $zero, 18f
     addu $s3, $v1, $zero
18:
    addiu $a0, $s2, 0x3B8
    lw $v0, 0x998($s2)
    sll $s0, $s0, 16
    sra $s0, $s0, 16
    addu $a1, $s0, $zero
    li $a2, 0x58
    sw $zero, 0x10($sp)
    lh $v1, 0x9A8($s2)
    addu $a3, $zero, $zero
    li $s1, 0x10
    sw $s1, 0x18($sp)
    sltu $v0, $zero, $v0
    subu $v0, $zero, $v0
    and $s3, $s3, $v0
    jal ViewSetPlace
     sw $v1, 0x14($sp)
    addiu $a0, $s2, 0x590
    addu $a1, $s0, $zero
    li $a2, 0x58
    addu $a3, $zero, $zero
    sll $v0, $s3, 16
    sra $v0, $v0, 16
    sw $zero, 0x10($sp)
    sw $v0, 0x14($sp)
    jal ViewSetPlace
     sw $s1, 0x18($sp)
    lh $v1, 0x994($s2)
    lh $a0, 0x994($s2)
    lh $a2, 0x96C($s2)
    lh $a3, 0x96E($s2)
    lbu $v0, 0x979($s2)
    sh $v1, 0x97A($s2)
    sh $a0, 0x98E($s2)
    sw $v0, 0x10($sp)
    lbu $v0, 0x97B($s2)
    sw $v0, 0x14($sp)
    lbu $v1, 0x97C($s2)
    li $v0, 0x2
    sw $v0, 0x1C($sp)
    sw $zero, 0x20($sp)
    sw $v1, 0x18($sp)
    lw $a0, 0x974($s2)
    jal LettersWrite
     lw $a1, 0x970($s2)
    lbu $v0, 0x98D($s2)
    lh $a2, 0x980($s2)
    lh $a3, 0x982($s2)
    sw $v0, 0x10($sp)
    lbu $v0, 0x98F($s2)
    sw $v0, 0x14($sp)
    lbu $v1, 0x990($s2)
    li $v0, 0x3
    sw $v0, 0x1C($sp)
    li $v0, 0x1
    sw $v0, 0x20($sp)
    sw $v1, 0x18($sp)
    lw $a0, 0x988($s2)
    jal LettersWrite
     lw $a1, 0x984($s2)
19:
    lhu $v0, 0x9A4($s2)
    addiu $v0, $v0, 0x1
    sh $v0, 0x9A4($s2)
    lw $ra, 0x40($sp)
    lw $s3, 0x3C($sp)
    lw $s2, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x48
