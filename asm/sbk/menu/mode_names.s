# The main menu's list: the names of the five things to do.

.set noreorder
.set noat
.set nomacro

# @routine 800191D0 ModeNamesDraw
# WHAT IT DOES: Draws the names of the main menu's modes.
# HOW: One sprite a name, 20 lines apart. The chosen one blinks on every other
#   frame after A was pressed.
# Entry: the list. Exit: nothing.
.section .text.ModeNamesDraw, "ax", @progbits
.globl ModeNamesDraw
ModeNamesDraw:
    addiu $sp, $sp, -0x58
    sw $ra, 0x4C($sp)
    sw $fp, 0x48($sp)
    sw $s7, 0x44($sp)
    sw $s6, 0x40($sp)
    sw $s5, 0x3C($sp)
    sw $s4, 0x38($sp)
    sw $s3, 0x34($sp)
    sw $s2, 0x30($sp)
    sw $s1, 0x2C($sp)
    sw $s0, 0x28($sp)
    sw $a0, 0x54($sp)
    lbu $t6, 0x26($a0)
    move $s4, $a0
    blez $t6, 3f
     move $s0, $zero
    lui $fp, %hi(loaded_blocks)
    lui $s7, %hi(menu_mode)
    lui $s6, %hi(menu_cancelled)
    lui $s5, %hi(choice_blink)
    addiu $s5, $s5, %lo(choice_blink)
    addiu $s6, $s6, %lo(menu_cancelled)
    addiu $s7, $s7, %lo(menu_mode)
    addiu $fp, $fp, %lo(loaded_blocks)
    move $s2, $zero
    move $s3, $a0
1:
    lbu $v0, 0x0($s5)
    move $s1, $zero
    beq $v0, $zero, 2f
     slti $at, $v0, 0x8
    beq $at, $zero, 2f
     nop
    lbu $t7, 0x0($s6)
    nop
    bne $t7, $zero, 2f
     nop
    lbu $t8, 0x0($s7)
    andi $t9, $v0, 0x1
    bne $s0, $t8, 2f
     nop
    beq $t9, $zero, 2f
     nop
    li $s1, 0xFF
2:
    lh $a0, 0x42($fp)
    jal MemoryAddress
     nop
    lh $t0, 0x22($s4)
    lh $a0, 0x18($s3)
    addiu $a3, $s0, 0x8
    addu $a1, $t0, $s2
    sll $t1, $a1, 16
    andi $t3, $a3, 0xFFFF
    li $t4, 0x20
    li $t5, 0x20
    sw $t5, 0x14($sp)
    sw $t4, 0x10($sp)
    move $a3, $t3
    sra $a1, $t1, 16
    sw $s1, 0x1C($sp)
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     move $a2, $v0
    lw $t6, 0x54($sp)
    addiu $s0, $s0, 0x1
    lbu $t7, 0x26($t6)
    addiu $s2, $s2, 0x14
    slt $at, $s0, $t7
    bne $at, $zero, 1b
     addiu $s3, $s3, 0x2
3:
    lw $ra, 0x4C($sp)
    lw $s0, 0x28($sp)
    lw $s1, 0x2C($sp)
    lw $s2, 0x30($sp)
    lw $s3, 0x34($sp)
    lw $s4, 0x38($sp)
    lw $s5, 0x3C($sp)
    lw $s6, 0x40($sp)
    lw $s7, 0x44($sp)
    lw $fp, 0x48($sp)
    jr $ra
     addiu $sp, $sp, 0x58

# @routine 80019314 ModeNamesUpdate
# WHAT IT DOES: Moves the main menu's names in, waits for a choice and moves
#   them out again.
# HOW: A name more is let in every second frame. When all stand still the
#   five pictures are made. When the menu is left all names slide out at once.
# Entry: the list. Exit: nothing; it frees itself when the names are gone.
.section .text.ModeNamesUpdate, "ax", @progbits
.globl ModeNamesUpdate
ModeNamesUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lbu $v1, 0x24($a0)
    move $a3, $a0
    move $t0, $a0
    beq $v1, $zero, 1f
     move $v0, $v1
    li $a0, 0x1
    beq $v1, $a0, 7f
     lui $t7, %hi(riders+0x8)
    li $at, 0x2
    beq $v0, $at, 8f
     li $a0, 0x1
    li $at, 0x3
    beq $v0, $at, 11f
     li $at, 0x3
    b 11f
     li $at, 0x3
1:
    lbu $t6, 0x26($a3)
    move $a1, $zero
    blez $t6, 4f
     move $a0, $zero
    move $v0, $a3
    li $a2, -0x7C
2:
    lh $v1, 0x18($v0)
    nop
    slti $at, $v1, -0x7C
    beq $at, $zero, 3f
     addiu $t7, $v1, 0x10
    sh $t7, 0x18($v0)
    lh $t8, 0x18($v0)
    addiu $a1, $a1, 0x1
    slti $at, $t8, -0x7C
    bne $at, $zero, 3f
     nop
    sh $a2, 0x18($v0)
3:
    lbu $t9, 0x26($t0)
    addiu $a0, $a0, 0x1
    slt $at, $a0, $t9
    bne $at, $zero, 2b
     addiu $v0, $v0, 0x2
4:
    lbu $t1, 0x25($a3)
    li $t6, 0x1
    addiu $t3, $t1, 0x1
    andi $t4, $t3, 0x1
    bne $t4, $zero, 5f
     sb $t3, 0x25($a3)
    lbu $v0, 0x26($a3)
    nop
    slti $at, $v0, 0x5
    beq $at, $zero, 5f
     addiu $t5, $v0, 0x1
    sb $t5, 0x26($a3)
5:
    bne $a1, $zero, 6f
     lui $a0, %hi(ModePictureRaceInit)
    sb $t6, 0x24($a3)
    sw $a3, 0x18($sp)
    addiu $a0, $a0, %lo(ModePictureRaceInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x5F
    lui $a0, %hi(ModePictureSkillInit)
    addiu $a0, $a0, %lo(ModePictureSkillInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x60
    lui $a0, %hi(ModePictureTimeAttackInit)
    addiu $a0, $a0, %lo(ModePictureTimeAttackInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x61
    lui $a0, %hi(ModePictureShopInit)
    addiu $a0, $a0, %lo(ModePictureShopInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x62
    lui $a0, %hi(ModePictureSaveInit)
    addiu $a0, $a0, %lo(ModePictureSaveInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x63
    lw $a3, 0x18($sp)
    nop
6:
    lbu $v1, 0x24($a3)
    b 11f
     li $at, 0x3
7:
    lbu $t7, %lo(riders+0x8)($t7)
    li $t8, 0x2
    bne $a0, $t7, 11f
     li $at, 0x3
    sb $t8, 0x24($a3)
    b 10f
     andi $v1, $t8, 0xFF
8:
    lh $t9, 0x18($a3)
    sll $t2, $a0, 1
    addiu $t1, $t9, -0x20
    sh $t1, 0x18($a3)
    addu $v0, $a3, $t2
    lh $t5, 0x1A($v0)
    lh $t7, 0x1C($v0)
    lh $t9, 0x1E($v0)
    lh $t3, 0x18($v0)
    addiu $t6, $t5, -0x20
    addiu $t8, $t7, -0x20
    addiu $t1, $t9, -0x20
    addiu $t4, $t3, -0x20
    sh $t1, 0x1E($v0)
    sh $t8, 0x1C($v0)
    sh $t6, 0x1A($v0)
    sh $t4, 0x18($v0)
    lh $t2, 0x18($a3)
    li $t3, 0x3
    slti $at, $t2, -0x103
    beq $at, $zero, 9f
     nop
    sb $t3, 0x24($a3)
9:
    lbu $v1, 0x24($a3)
    nop
10:
    li $at, 0x3
11:
    bne $v1, $at, 12f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a3
    b 13f
     lw $ra, 0x14($sp)
12:
    lui $a1, %hi(ModeNamesDraw)
    addiu $a1, $a1, %lo(ModeNamesDraw)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $a3
    lw $ra, 0x14($sp)
13:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8001952C ModeNamesInit
# WHAT IT DOES: Sets up the main menu's list of names, all off the screen.
# HOW: Fills in the record and goes on as ModeNamesUpdate.
# Entry: the list. Exit: nothing.
.section .text.ModeNamesInit, "ax", @progbits
.globl ModeNamesInit
ModeNamesInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $a1, 0x1
    sll $t6, $a1, 1
    li $v1, -0x104
    sh $v1, 0x18($a0)
    addu $v0, $a0, $t6
    sh $v1, 0x18($v0)
    sh $v1, 0x1A($v0)
    sh $v1, 0x1C($v0)
    sh $v1, 0x1E($v0)
    li $t7, -0x60
    li $t8, 0x1
    lui $a1, %hi(ModeNamesUpdate)
    sh $t7, 0x22($a0)
    sb $zero, 0x25($a0)
    sb $t8, 0x26($a0)
    sb $zero, 0x24($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(ModeNamesUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
