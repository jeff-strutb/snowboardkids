# The staff roll of the ending: pages of names that fade in and out while the
# riders act, and the closing picture after them.

.set noreorder
.set noat
.set nomacro

# @routine 8003B7C0 StaffRollDrawPage
# WHAT IT DOES: Draws one page of the staff roll.
# HOW: The page's letters stand in one row, each line ended by 0xFFFF; a line is
#   copied to the stack and written at its place from the layout table. The
#   palette given to the writer is never set: whatever lies on the stack.
# Entry: the staff roll. Exit: nothing.
.section .text.StaffRollDrawPage, "ax", @progbits
.globl StaffRollDrawPage
StaffRollDrawPage:
    addiu $sp, $sp, -0xC8
    sw $ra, 0x44($sp)
    sw $fp, 0x40($sp)
    sw $s7, 0x3C($sp)
    sw $s6, 0x38($sp)
    sw $s5, 0x34($sp)
    sw $s4, 0x30($sp)
    sw $s3, 0x2C($sp)
    sw $s2, 0x28($sp)
    sw $s1, 0x24($sp)
    sw $s0, 0x20($sp)
    lhu $t6, 0x20($a0)
    lui $a2, %hi(staff_roll_layout)
    sll $t7, $t6, 2
    subu $t7, $t7, $t6
    addiu $a2, $a2, %lo(staff_roll_layout)
    sll $t7, $t7, 3
    addu $t8, $a2, $t7
    lh $fp, 0x0($t8)
    move $s1, $a0
    blez $fp, 4f
     move $s4, $zero
    lui $s3, %hi(staff_roll_text)
    addiu $s3, $s3, %lo(staff_roll_text)
    move $s5, $zero
    move $s0, $zero
    addiu $s7, $sp, 0x74
    ori $s2, $zero, 0xFFFF
1:
    lhu $v1, 0x20($s1)
    lui $a2, %hi(staff_roll_layout)
    sll $t2, $v1, 2
    subu $t2, $t2, $v1
    sll $t2, $t2, 2
    subu $t2, $t2, $v1
    sll $t2, $t2, 2
    sll $t9, $v1, 2
    subu $t9, $t9, $v1
    addu $t2, $t2, $v1
    addiu $a2, $a2, %lo(staff_roll_layout)
    sll $t9, $t9, 3
    sll $t2, $t2, 2
    addu $t1, $a2, $t9
    addu $t3, $s3, $t2
    addu $a0, $t1, $s5
    addu $t4, $t3, $s0
    lhu $v0, 0x0($t4)
    lh $s6, 0x2($a0)
    lh $a1, 0x4($a0)
    beq $s2, $v0, 3f
     move $t0, $zero
    addiu $v1, $sp, 0x74
2:
    sh $v0, 0x0($v1)
    lhu $t5, 0x20($s1)
    addiu $s0, $s0, 0x2
    sll $t6, $t5, 2
    subu $t6, $t6, $t5
    sll $t6, $t6, 2
    subu $t6, $t6, $t5
    sll $t6, $t6, 2
    addu $t6, $t6, $t5
    sll $t6, $t6, 2
    addu $t7, $s3, $t6
    addu $t8, $t7, $s0
    lhu $v0, 0x0($t8)
    addiu $t0, $t0, 0x1
    bne $s2, $v0, 2b
     addiu $v1, $v1, 0x2
3:
    sll $t1, $t0, 1
    addu $t2, $s7, $t1
    ori $t9, $zero, 0xFFFF
    sh $t9, 0x0($t2)
    lhu $t5, 0x5E($sp)
    lh $t4, 0x24($s1)
    sll $a0, $s6, 16
    sra $t3, $a0, 16
    addiu $s0, $s0, 0x2
    move $a0, $t3
    move $a2, $s7
    move $a3, $zero
    sw $t5, 0x14($sp)
    jal TextDrawColour
     sw $t4, 0x10($sp)
    addiu $s4, $s4, 0x1
    bne $s4, $fp, 1b
     addiu $s5, $s5, 0x4
4:
    lw $ra, 0x44($sp)
    lw $s0, 0x20($sp)
    lw $s1, 0x24($sp)
    lw $s2, 0x28($sp)
    lw $s3, 0x2C($sp)
    lw $s4, 0x30($sp)
    lw $s5, 0x34($sp)
    lw $s6, 0x38($sp)
    lw $s7, 0x3C($sp)
    lw $fp, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0xC8

# @routine 8003B944 StaffRollDrawClosing
# WHAT IT DOES: Draws the closing picture.
# HOW: Two halves side by side, pictures 0x35 and 0x36, as solid as alpha says.
# Entry: the staff roll. Exit: nothing.
.section .text.StaffRollDrawClosing, "ax", @progbits
.globl StaffRollDrawClosing
StaffRollDrawClosing:
    addiu $sp, $sp, -0x38
    sw $s0, 0x30($sp)
    move $s0, $a0
    lui $a0, %hi(menu_sprites_block)
    sw $ra, 0x34($sp)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lh $a0, 0x1C($s0)
    lh $a1, 0x1E($s0)
    li $t6, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    sw $zero, 0x18($sp)
    lh $t8, 0x24($s0)
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x35
    jal SheetSpriteDrawLit
     sw $t8, 0x1C($sp)
    lui $a0, %hi(menu_sprites_block)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lh $a0, 0x1C($s0)
    lh $a1, 0x1E($s0)
    li $t1, 0x20
    li $t2, 0x20
    sw $t2, 0x14($sp)
    sw $t1, 0x10($sp)
    sw $zero, 0x18($sp)
    lh $t3, 0x24($s0)
    addiu $a0, $a0, 0x40
    sll $t9, $a0, 16
    sra $a0, $t9, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x36
    jal SheetSpriteDrawLit
     sw $t3, 0x1C($sp)
    lw $ra, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 8003B9F8 StaffRollShowClosing
# WHAT IT DOES: Fades the closing picture in and keeps it.
# HOW: Nothing is drawn before step 0x43 of the scene, its last.
# Entry: the staff roll. Exit: nothing.
.section .text.StaffRollShowClosing, "ax", @progbits
.globl StaffRollShowClosing
StaffRollShowClosing:
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    addiu $sp, $sp, -0x18
    li $at, 0x43
    sw $ra, 0x14($sp)
    bne $t6, $at, 2f
     move $a2, $a0
    lh $v0, 0x24($a0)
    li $v1, 0x100
    beq $v1, $v0, 1f
     lui $a1, %hi(StaffRollDrawClosing)
    addiu $t7, $v0, 0x10
    sh $t7, 0x24($a0)
    lh $t8, 0x24($a0)
    nop
    slti $at, $t8, 0x100
    bne $at, $zero, 1f
     nop
    sh $v1, 0x24($a0)
1:
    lui $a0, %hi(front_draw_list)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     addiu $a1, $a1, %lo(StaffRollDrawClosing)
2:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003BA64 StaffRollRun
# WHAT IT DOES: Runs the staff roll, page after page.
# HOW: A page fades in, stands for 150 frames, fades out and is followed by a
#   gap of 32. After the last page the closing picture takes over. The first
#   page that has gone starts the riders.
# Entry: the staff roll. Exit: the scene step 1 once the first page is gone.
.section .text.StaffRollRun, "ax", @progbits
.globl StaffRollRun
StaffRollRun:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lbu $v0, 0x26($a0)
    move $a2, $a0
    beq $v0, $zero, 1f
     li $at, 0x1
    beq $v0, $at, 2f
     li $at, 0x2
    beq $v0, $at, 3f
     li $at, 0x3
    beq $v0, $at, 5f
     nop
    b 6f
     nop
1:
    lh $t6, 0x24($a2)
    li $t9, 0x100
    addiu $t7, $t6, 0xA
    sh $t7, 0x24($a2)
    lh $t8, 0x24($a2)
    li $t0, 0x1
    slti $at, $t8, 0x100
    bne $at, $zero, 6f
     nop
    sh $t9, 0x24($a2)
    sb $t0, 0x26($a2)
    b 6f
     sh $zero, 0x22($a2)
2:
    lhu $t1, 0x22($a2)
    li $at, 0x96
    addiu $t2, $t1, 0x1
    andi $t3, $t2, 0xFFFF
    bne $t3, $at, 6f
     sh $t2, 0x22($a2)
    li $t4, 0x2
    sh $zero, 0x22($a2)
    b 6f
     sb $t4, 0x26($a2)
3:
    lh $t5, 0x24($a2)
    li $t8, 0x3
    addiu $t6, $t5, -0xA
    sh $t6, 0x24($a2)
    lh $t7, 0x24($a2)
    li $at, 0x19
    bgtz $t7, 6f
     nop
    lhu $t9, 0x20($a2)
    sh $zero, 0x24($a2)
    addiu $t0, $t9, 0x1
    andi $t1, $t0, 0xFFFF
    sb $t8, 0x26($a2)
    bne $t1, $at, 4f
     sh $t0, 0x20($a2)
    sh $zero, 0x20($a2)
    lui $a1, %hi(StaffRollShowClosing)
    addiu $a1, $a1, %lo(StaffRollShowClosing)
    sw $a2, 0x18($sp)
    jal ObjectSetUpdate
     move $a0, $a2
    lw $a2, 0x18($sp)
    nop
4:
    lui $v0, %hi(ending_step)
    addiu $v0, $v0, %lo(ending_step)
    lhu $t2, 0x0($v0)
    li $t3, 0x1
    bne $t2, $zero, 6f
     nop
    b 6f
     sh $t3, 0x0($v0)
5:
    lhu $t4, 0x22($a2)
    nop
    addiu $t5, $t4, 0x1
    andi $t6, $t5, 0xFFFF
    slti $at, $t6, 0x20
    bne $at, $zero, 6f
     sh $t5, 0x22($a2)
    sh $zero, 0x22($a2)
    sb $zero, 0x26($a2)
6:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(StaffRollDrawPage)
    addiu $a1, $a1, %lo(StaffRollDrawPage)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003BBBC StaffRollInit
# WHAT IT DOES: Starts the staff roll.
# HOW: Page 0, in the gap before it. The place is the closing picture's. The
#   timer is left as it was.
# Entry: the staff roll. Exit: nothing.
.section .text.StaffRollInit, "ax", @progbits
.globl StaffRollInit
StaffRollInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, 0x3
    li $t7, -0x40
    li $t8, 0x10
    lui $a1, %hi(StaffRollRun)
    sb $t6, 0x26($a0)
    sh $zero, 0x20($a0)
    sh $t7, 0x1C($a0)
    sh $t8, 0x1E($a0)
    sh $zero, 0x24($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(StaffRollRun)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
