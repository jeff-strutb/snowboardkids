# The staff roll: pictures that fade in and out behind, a lighter copy that
# glows over them, and pages of names, all led by a list of cues.

.set noreorder
.set noat
.set nomacro

# @routine 850B0760 StaffRollInit
# WHAT IT DOES: Sets the staff roll up: the two layers of the picture, the tinted colours and the first page of names.
# HOW: Fills 18 strips for the picture and 18 for its glow, makes a tinted copy of each of the six sheets, and centres the first line of the page for all eight lines.
# Entry: the staff roll. Exit: nothing.
.section .text.StaffRollInit, "ax", @progbits
.globl StaffRollInit
StaffRollInit:
    addiu $sp, $sp, -0x38
    sw $s1, 0x1C($sp)
    addu $s1, $a0, $zero
    sw $s2, 0x20($sp)
    addu $s2, $zero, $zero
    li $a1, 0x400
    li $t0, 0xFF
    li $a3, 0x64
    li $a2, 0x11
    li $a0, -0x60
    addu $v1, $s1, $zero
    sw $ra, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s0, 0x18($sp)
    sh $zero, 0xD3A($s1)
    sh $zero, 0xD8C($s1)
    sw $zero, 0xD30($s1)
    sh $zero, 0xD38($s1)
    sb $zero, 0xD8E($s1)
1:
    sh $zero, 0x9D0($v1)
    sh $a0, 0x9D2($v1)
    lh $v0, 0xD3A($s1)
    sll $v0, $v0, 2
    addu $v0, $v0, $s1
    lw $v0, 0x9B8($v0)
    sh $s2, 0x9D8($v1)
    sh $a1, 0x9DC($v1)
    sh $a1, 0x9DA($v1)
    sh $zero, 0x9DE($v1)
    sh $t0, 0x9E0($v1)
    sb $zero, 0x9E2($v1)
    sb $zero, 0x9E3($v1)
    sb $zero, 0x9E4($v1)
    sh $zero, 0xB80($v1)
    sh $a0, 0xB82($v1)
    sw $v0, 0x9D4($v1)
    lh $v0, 0xD3A($s1)
    sll $v0, $v0, 2
    addu $v0, $v0, $s1
    lw $v0, 0x9B8($v0)
    addiu $a0, $a0, 0x8
    sh $s2, 0xB88($v1)
    addiu $s2, $s2, 0x1
    sh $a1, 0xB8C($v1)
    sh $a1, 0xB8A($v1)
    sh $zero, 0xB8E($v1)
    sh $a3, 0xB90($v1)
    sb $zero, 0xB92($v1)
    sb $a2, 0xB93($v1)
    sb $zero, 0xB94($v1)
    sw $v0, 0xB84($v1)
    slti $v0, $s2, 0x12
    bne $v0, $zero, 1b
     addiu $v1, $v1, 0x18
    addu $s2, $zero, $zero
    lui $s5, 0x64                        # 0x00640000
    addu $s4, $s1, $zero
    li $s3, 0xD3C
    addu $s0, $s1, $s3
2:
    addu $a0, $s0, $zero
    lw $a1, 0x9B8($s4)
    addiu $s4, $s4, 0x4
    addiu $s3, $s3, 0xC
    jal PaletteTintOpen
     addiu $s2, $s2, 0x1
    addu $a0, $s0, $zero
    lui $a1, 0xF0                        # 0x00F00000
    lui $a2, 0xB8                        # 0x00B80000
    lui $a3, 0x80                        # 0x00800000
    jal PaletteTintApply
     sw $s5, 0x10($sp)
    slti $v0, $s2, 0x6
    bne $v0, $zero, 2b
     addu $s0, $s1, $s3
    addu $s2, $zero, $zero
    li $s4, -0x18
    addu $s3, $s1, $zero
    addu $s0, $s3, $zero
    sw $zero, 0xD84($s1)
    sw $zero, 0xD88($s1)
    sh $zero, 0xDE0($s1)
    sw $zero, 0xDE4($s1)
    sw $zero, 0xDE8($s1)
    sb $zero, 0xD8F($s1)
3:
    lw $a0, 0x968($s1)
    lh $a1, 0xDE0($s1)
    addu $a2, $zero, $zero
    jal MessageFind
     addiu $s2, $s2, 0x1
    addu $a0, $v0, $zero
    jal MessageWidth
     sw $a0, 0xD90($s3)
    sll $v0, $v0, 16
    sra $v1, $v0, 16
    srl $v0, $v0, 31
    addu $v1, $v1, $v0
    sra $v1, $v1, 1
    subu $v1, $zero, $v1
    sh $v1, 0xDB0($s0)
    sh $s4, 0xDC0($s0)
    sh $zero, 0xDD0($s0)
    addiu $s0, $s0, 0x2
    slti $v0, $s2, 0x8
    bne $v0, $zero, 3b
     addiu $s3, $s3, 0x4
    lw $ra, 0x30($sp)
    lw $s5, 0x2C($sp)
    lw $s4, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 850B0930 StaffRollUpdate
# WHAT IT DOES: Runs the staff roll for one frame: takes the cues that are due, fades the picture, its glow and the names, and draws them.
# HOW: A cue starts a fade; a new sheet or page is put in when the old one has faded out. The names are drawn line by line, centred. The glow's strength is not set on the way where its fade is 0, so what the register held is used: a bug.
# Entry: the staff roll. Exit: nothing.
# @table 850B0FB0 StaffRollUpdate_table
.section .text.StaffRollUpdate, "ax", @progbits
.globl StaffRollUpdate
StaffRollUpdate:
    addiu $sp, $sp, -0x50
    sw $s0, 0x28($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x4C($sp)
    sw $fp, 0x48($sp)
    sw $s7, 0x44($sp)
    sw $s6, 0x40($sp)
    sw $s5, 0x3C($sp)
    sw $s4, 0x38($sp)
    sw $s3, 0x34($sp)
    sw $s2, 0x30($sp)
    sw $s1, 0x2C($sp)
    lh $v1, 0x2($s0)
    lh $v0, 0xD38($s0)
    bne $v1, $v0, 9f
     li $s7, 0x1
    lui $t0, %hi(staff_roll_cues)
    addiu $t0, $t0, %lo(staff_roll_cues)
    lui $t3, %hi(StaffRollUpdate_table)
    addiu $t3, $t3, %lo(StaffRollUpdate_table)
    li $a3, 0x1
    lui $a2, %hi(staff_roll_picture_speeds)
    addiu $a2, $a2, %lo(staff_roll_picture_speeds)
    lui $t2, %hi(staff_roll_glow_speeds)
    addiu $t2, $t2, %lo(staff_roll_glow_speeds)
    lui $a1, %hi(staff_roll_text_speeds)
    addiu $a1, $a1, %lo(staff_roll_text_speeds)
    addu $t1, $v1, $zero
1:
    lh $v1, 0xD8C($s0)
    lui $v0, %hi(staff_roll_cue_count)
    lh $v0, %lo(staff_roll_cue_count)($v0)
    slt $v0, $v1, $v0
    beq $v0, $zero, 9f
     sll $v0, $v1, 2
    addu $v1, $v0, $t0
    lb $a0, 0x2($v1)
    sltiu $v0, $a0, 0x5
    beq $v0, $zero, 8f
     sll $v0, $a0, 2
    addu $v0, $v0, $t3
    lw $v0, 0x0($v0)
    jr $v0
     nop
2:
    lbu $v0, 0x3($v1)
    sb $a3, 0xD8E($s0)
    sll $v0, $v0, 24
    sra $v0, $v0, 24
    sh $v0, 0xD3A($s0)
    lw $v0, 0x0($a2)
    j 8f
     sw $v0, 0xD34($s0)
3:
    lb $v0, 0x3($v1)
    sll $v0, $v0, 2
    addu $v0, $v0, $t2
    lw $v0, 0x0($v0)
    j 8f
     sw $v0, 0xD88($s0)
4:
    lb $v0, 0x3($v1)
    sll $v0, $v0, 2
    addu $v0, $v0, $a2
    lw $v0, 0x0($v0)
    sb $zero, 0xD8E($s0)
    j 8f
     sw $v0, 0xD34($s0)
5:
    lbu $v0, 0x3($v1)
    sll $v0, $v0, 24
    sra $v0, $v0, 24
    sh $v0, 0xDE0($s0)
    lw $v0, 0x0($a1)
    j 7f
     sb $a3, 0xD8F($s0)
6:
    lb $v0, 0x3($v1)
    sll $v0, $v0, 2
    addu $v0, $v0, $a1
    lw $v0, 0x0($v0)
7:
    sw $v0, 0xDE8($s0)
8:
    lhu $v0, 0xD8C($s0)
    lui $v1, %hi(staff_roll_cue_count)
    lh $v1, %lo(staff_roll_cue_count)($v1)
    addiu $v0, $v0, 0x1
    sh $v0, 0xD8C($s0)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    slt $v1, $v0, $v1
    beq $v1, $zero, 9f
     sll $v0, $v0, 2
    addu $v1, $v0, $t0
    lhu $v0, 0x0($v1)
    sh $v0, 0xD38($s0)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    beq $t1, $v0, 1b
     nop
9:
    lw $v0, 0xD30($s0)
    lw $v1, 0xD34($s0)
    lui $a0, 0xFF                        # 0x00FF0000
    addu $v1, $v0, $v1
    slt $v0, $a0, $v1
    beq $v0, $zero, 10f
     sw $v1, 0xD30($s0)
    j 12f
     sw $a0, 0xD30($s0)
10:
    bgez $v1, 12f
     nop
    lb $v0, 0xD8E($s0)
    beq $v0, $zero, 12f
     sw $zero, 0xD30($s0)
    addu $s1, $zero, $zero
    addu $v1, $s0, $zero
11:
    lh $v0, 0xD3A($s0)
    sll $v0, $v0, 2
    addu $v0, $v0, $s0
    lw $v0, 0x9B8($v0)
    sw $v0, 0x9D4($v1)
    lh $v0, 0xD3A($s0)
    sll $v0, $v0, 2
    addu $v0, $v0, $s0
    lw $v0, 0x9B8($v0)
    addiu $s1, $s1, 0x1
    sw $v0, 0xB84($v1)
    slti $v0, $s1, 0x12
    bne $v0, $zero, 11b
     addiu $v1, $v1, 0x18
    lui $v0, %hi(staff_roll_picture_speeds+0x4)
    lw $v0, %lo(staff_roll_picture_speeds+0x4)($v0)
    sb $zero, 0xD8E($s0)
    sw $zero, 0xD84($s0)
    sw $zero, 0xD88($s0)
    sw $v0, 0xD34($s0)
12:
    lh $v0, 0xD30($s0)
    beq $v0, $zero, 21f
     lui $a0, 0xFF                        # 0x00FF0000
    lw $v0, 0xD84($s0)
    lw $v1, 0xD88($s0)
    addu $v0, $v0, $v1
    sw $v0, 0xD84($s0)
    slt $v0, $a0, $v0
    bnel $v0, $zero, 13f
     sw $a0, 0xD84($s0)
13:
    lw $v0, 0xD84($s0)
    bltzl $v0, 14f
     sw $zero, 0xD84($s0)
14:
    lw $v0, 0xD84($s0)
    beq $v0, $zero, 16f
     sra $v0, $v0, 8
    lh $v1, 0xD30($s0)
    mult $v1, $v0
    mflo $v1
    lui $v0, 0x8080                      # 0x80808081
    ori $v0, $v0, 0x8081
    mult $v1, $v0
    mfhi $t4
    addu $v0, $t4, $v1
    sra $v0, $v0, 7
    sra $v1, $v1, 31
    subu $v0, $v0, $v1
    sll $s5, $v0, 8
    slt $v0, $a0, $s5
    bnel $v0, $zero, 15f
     lui $s5, 0xFF                        # 0x00FF0000
15:
    nor $v0, $zero, $s5
    sra $v0, $v0, 31
    and $s5, $s5, $v0
16:
    addu $s1, $zero, $zero
    sra $s6, $s5, 16
    lui $fp, 0xFF                        # 0x00FF0000
    li $s4, 0x9D0
    addu $s2, $s0, $zero
    li $s3, 0xB80
17:
    beq $s5, $zero, 18f
     addu $a0, $zero, $zero
    sb $s6, 0xB94($s2)
    li $a1, 0x2
    lui $a2, %hi(SheetSpriteDrawScaledFaded)
    addiu $a2, $a2, %lo(SheetSpriteDrawScaledFaded)
    jal DrawAdd
     addu $a3, $s0, $s3
18:
    lw $v0, 0xD34($s0)
    bgez $v0, 19f
     nop
    lw $v0, 0xD84($s0)
    xor $v0, $v0, $fp
    sltu $v0, $zero, $v0
    subu $v0, $zero, $v0
    and $s7, $s7, $v0
19:
    beq $s7, $zero, 20f
     addu $a0, $zero, $zero
    li $a1, 0x2
    lh $v0, 0xD30($s0)
    lui $a2, %hi(SheetSpriteDrawScaledFaded)
    addiu $a2, $a2, %lo(SheetSpriteDrawScaledFaded)
    addu $a3, $s0, $s4
    jal DrawAdd
     sb $v0, 0x9E4($s2)
20:
    addiu $s4, $s4, 0x18
    addiu $s2, $s2, 0x18
    addiu $s1, $s1, 0x1
    slti $v0, $s1, 0x12
    bne $v0, $zero, 17b
     addiu $s3, $s3, 0x18
21:
    lw $v0, 0xDE4($s0)
    lw $v1, 0xDE8($s0)
    lui $a0, 0xFF                        # 0x00FF0000
    addu $v1, $v0, $v1
    slt $v0, $a0, $v1
    beq $v0, $zero, 22f
     sw $v1, 0xDE4($s0)
    j 25f
     sw $a0, 0xDE4($s0)
22:
    bgez $v1, 25f
     nop
    lb $v0, 0xD8F($s0)
    beq $v0, $zero, 25f
     sw $zero, 0xDE4($s0)
    addu $s1, $zero, $zero
    li $s4, -0x18
    addu $s2, $s0, $zero
    addu $s3, $s0, $zero
23:
    lw $a0, 0x968($s0)
    lh $a1, 0xDE0($s0)
    jal MessageFind
     addu $a2, $s1, $zero
    beq $v0, $zero, 24f
     sw $v0, 0xD90($s3)
    jal MessageWidth
     addu $a0, $v0, $zero
    sll $v0, $v0, 16
    sra $v1, $v0, 16
    srl $v0, $v0, 31
    addu $v1, $v1, $v0
    sra $v1, $v1, 1
    subu $v1, $zero, $v1
    sh $v1, 0xDB0($s2)
    lw $a0, 0x968($s0)
    lh $a1, 0xDE0($s0)
    addu $a2, $s1, $zero
    addiu $s3, $s3, 0x4
    jal MessageGroupCount
     addiu $s1, $s1, 0x1
    sll $v0, $v0, 16
    sra $v0, $v0, 13
    addiu $v0, $v0, 0x8
    subu $v0, $s4, $v0
    sh $v0, 0xDC0($s2)
    lui $v0, %hi(staff_roll_picture_speeds+0x4)
    lw $v0, %lo(staff_roll_picture_speeds+0x4)($v0)
    addiu $s4, $s4, 0x10
    sw $v0, 0xDE8($s0)
    slti $v0, $s1, 0x8
    bne $v0, $zero, 23b
     addiu $s2, $s2, 0x2
24:
    sb $zero, 0xD8F($s0)
25:
    lh $v0, 0xDE4($s0)
    beq $v0, $zero, 27f
     addu $s1, $zero, $zero
    li $s6, 0xFF
    li $s5, 0x1
    li $s4, 0x4
    addu $s2, $s0, $zero
    addu $s3, $s2, $zero
26:
    lw $v0, 0xD90($s2)
    beq $v0, $zero, 27f
     addiu $s1, $s1, 0x1
    lh $a2, 0xDB0($s3)
    lh $a3, 0xDC0($s3)
    sw $s6, 0x10($sp)
    lbu $v0, 0xDE5($s0)
    addiu $s3, $s3, 0x2
    sw $zero, 0x18($sp)
    sw $s5, 0x1C($sp)
    sw $s4, 0x20($sp)
    sw $v0, 0x14($sp)
    lw $a0, 0x960($s0)
    lw $a1, 0xD90($s2)
    jal LettersWrite
     addiu $s2, $s2, 0x4
    slti $v0, $s1, 0x8
    bne $v0, $zero, 26b
     nop
27:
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
.section .rodata.StaffRollUpdate_table, "a", @progbits
StaffRollUpdate_table:
    .word 2b
    .word 3b
    .word 4b
    .word 5b
    .word 6b
