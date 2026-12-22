# Two panels shown for a moment during a race. One has a number and, at times, a
# line with 300 under it; it slides in from the right, stays in the middle and
# slides on. The other is a single picture that goes through the same steps
# but stands still.

.set noreorder
.set noat
.set nomacro

# @routine 80057854 NumberPanelDraw
# WHAT IT DOES: Draws the panel with the number, in the first view only.
# HOW: A picture each side of two figures, and under it, if asked for, the
#   same with "300". A figure's picture is its character less 5.
# Entry: the object. Exit: nothing.
.section .text.NumberPanelDraw, "ax", @progbits
.globl NumberPanelDraw
NumberPanelDraw:
    addiu $sp, $sp, -0x78
    lui $t6, %hi(view_number)
    lbu $t6, %lo(view_number)($t6)
    sw $s3, 0x2C($sp)
    move $s3, $a0
    sw $ra, 0x3C($sp)
    sw $s6, 0x38($sp)
    sw $s5, 0x34($sp)
    sw $s4, 0x30($sp)
    sw $s2, 0x28($sp)
    sw $s1, 0x24($sp)
    bne $t6, $zero, 5f
     sw $s0, 0x20($sp)
    lui $s6, %hi(loaded_blocks)
    addiu $s6, $s6, %lo(loaded_blocks)
    lh $a0, 0x3E($s6)
    jal MemoryAddress
     nop
    lw $a0, 0x1C($s3)
    lh $a1, 0x22($s3)
    addiu $a0, $a0, -0x3C
    sll $t7, $a0, 16
    sra $a0, $t7, 16
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x8B
    lh $a0, 0x3E($s6)
    jal MemoryAddress
     nop
    lw $a0, 0x1C($s3)
    lh $a1, 0x22($s3)
    addiu $a0, $a0, 0x14
    sll $t9, $a0, 16
    sra $a0, $t9, 16
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x8E
    addiu $s4, $sp, 0x50
    lui $a1, %hi(D_800E1240)
    lw $a2, 0x2C($s3)
    addiu $a1, $a1, %lo(D_800E1240)
    jal sprintf
     move $a0, $s4
    move $s0, $zero
    addiu $s1, $sp, 0x50
    li $s5, 0x20
1:
    lbu $t1, 0x0($s1)
    nop
    beq $s5, $t1, 2f
     nop
    lh $a0, 0x3E($s6)
    jal MemoryAddress
     sll $s2, $s0, 3
    lw $t2, 0x1C($s3)
    lbu $a3, 0x0($s1)
    addu $a0, $t2, $s2
    addiu $a0, $a0, 0x4
    addiu $a3, $a3, -0x5
    andi $t5, $a3, 0xFFFF
    sll $t3, $a0, 16
    lh $a1, 0x22($s3)
    li $t6, 0xE
    sw $t6, 0x10($sp)
    sra $a0, $t3, 16
    move $a3, $t5
    jal SpriteDrawRecoloured
     move $a2, $v0
2:
    addiu $s0, $s0, 0x1
    slti $at, $s0, 0x2
    bne $at, $zero, 1b
     addiu $s1, $s1, 0x1
    lb $t7, 0x30($s3)
    nop
    beq $t7, $zero, 6f
     lw $ra, 0x3C($sp)
    lh $a0, 0x3E($s6)
    jal MemoryAddress
     nop
    lw $a0, 0x1C($s3)
    lw $a1, 0x20($s3)
    addiu $a0, $a0, -0x48
    addiu $a1, $a1, 0x12
    sll $t0, $a1, 16
    sll $t8, $a0, 16
    sra $a0, $t8, 16
    sra $a1, $t0, 16
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x8D
    lh $a0, 0x3E($s6)
    jal MemoryAddress
     nop
    lw $a0, 0x1C($s3)
    lw $a1, 0x20($s3)
    addiu $a0, $a0, 0x20
    addiu $a1, $a1, 0x12
    sll $t4, $a1, 16
    sll $t2, $a0, 16
    sra $a0, $t2, 16
    sra $a1, $t4, 16
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x8E
    lui $a1, %hi(D_800E1244)
    addiu $a1, $a1, %lo(D_800E1244)
    move $a0, $s4
    jal sprintf
     li $a2, 0x12C
    move $s0, $zero
    addiu $s1, $sp, 0x50
    li $s4, 0x3
3:
    lbu $t6, 0x0($s1)
    nop
    beq $s5, $t6, 4f
     nop
    lh $a0, 0x3E($s6)
    jal MemoryAddress
     sll $s2, $s0, 3
    lw $t7, 0x1C($s3)
    lw $a1, 0x20($s3)
    lbu $a3, 0x0($s1)
    addu $a0, $t7, $s2
    addiu $a0, $a0, 0x8
    addiu $a1, $a1, 0x12
    addiu $a3, $a3, -0x5
    andi $t2, $a3, 0xFFFF
    sll $t0, $a1, 16
    sll $t8, $a0, 16
    li $t3, 0xE
    sw $t3, 0x10($sp)
    sra $a0, $t8, 16
    sra $a1, $t0, 16
    move $a3, $t2
    jal SpriteDrawRecoloured
     move $a2, $v0
4:
    addiu $s0, $s0, 0x1
    bne $s0, $s4, 3b
     addiu $s1, $s1, 0x1
5:
    lw $ra, 0x3C($sp)
6:
    lw $s0, 0x20($sp)
    lw $s1, 0x24($sp)
    lw $s2, 0x28($sp)
    lw $s3, 0x2C($sp)
    lw $s4, 0x30($sp)
    lw $s5, 0x34($sp)
    lw $s6, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x78

# @routine 80057AA4 NumberPanelSlideOut
# WHAT IT DOES: Slides the panel with the number on, out of the view, and ends it.
# HOW: Its step grows by 4 a frame, up to 0x38.
# Entry: the object. Exit: nothing.
.section .text.NumberPanelSlideOut, "ax", @progbits
.globl NumberPanelSlideOut
NumberPanelSlideOut:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lw $v0, 0x28($a0)
    lw $t6, 0x1C($a0)
    li $at, 0x38
    addiu $t8, $v0, 0x4
    addu $t7, $t6, $v0
    move $a2, $a0
    sw $t7, 0x1C($a0)
    bne $t8, $at, 1f
     sw $t8, 0x28($a0)
    jal ObjectFree
     nop
    b 2f
     lw $ra, 0x14($sp)
1:
    lui $a0, %hi(view_front_draw_list)
    lui $a1, %hi(NumberPanelDraw)
    addiu $a1, $a1, %lo(NumberPanelDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(view_front_draw_list)
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80057B04 NumberPanelStay
# WHAT IT DOES: Keeps the panel with the number in the middle for 45 frames.
# HOW: Then NumberPanelSlideOut takes it on.
# Entry: the object. Exit: nothing.
.section .text.NumberPanelStay, "ax", @progbits
.globl NumberPanelStay
NumberPanelStay:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lhu $t6, 0x18($a0)
    move $a2, $a0
    addiu $t7, $t6, -0x1
    andi $t8, $t7, 0xFFFF
    bne $t8, $zero, 1f
     sh $t7, 0x18($a0)
    lui $a1, %hi(NumberPanelSlideOut)
    addiu $a1, $a1, %lo(NumberPanelSlideOut)
    jal ObjectSetUpdate
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    nop
1:
    lui $a0, %hi(view_front_draw_list)
    lui $a1, %hi(NumberPanelDraw)
    addiu $a1, $a1, %lo(NumberPanelDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(view_front_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80057B60 NumberPanelSlideIn
# WHAT IT DOES: Slides the panel with the number in from the right.
# HOW: Its step shrinks by 4 a frame, so it comes to rest in the middle.
# Entry: the object. Exit: nothing.
.section .text.NumberPanelSlideIn, "ax", @progbits
.globl NumberPanelSlideIn
NumberPanelSlideIn:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lw $v0, 0x28($a0)
    lw $t6, 0x1C($a0)
    addiu $t8, $v0, -0x4
    subu $t7, $t6, $v0
    move $a2, $a0
    sw $t7, 0x1C($a0)
    bne $t8, $zero, 1f
     sw $t8, 0x28($a0)
    li $t0, 0x2D
    sh $t0, 0x18($a0)
    lui $a1, %hi(NumberPanelStay)
    addiu $a1, $a1, %lo(NumberPanelStay)
    jal ObjectSetUpdate
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    nop
1:
    lui $a0, %hi(view_front_draw_list)
    lui $a1, %hi(NumberPanelDraw)
    addiu $a1, $a1, %lo(NumberPanelDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(view_front_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80057BCC NumberPanelInit
# WHAT IT DOES: Starts the panel with the number off the right of the screen.
# HOW: A first step of 0x38 brings it to the middle.
# Entry: the object. Exit: nothing.
.section .text.NumberPanelInit, "ax", @progbits
.globl NumberPanelInit
NumberPanelInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x2C
    li $t7, 0x38
    li $t8, 0x1A4
    lui $a1, %hi(NumberPanelSlideIn)
    sw $t6, 0x20($a0)
    sw $t7, 0x28($a0)
    sw $t8, 0x1C($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(NumberPanelSlideIn)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80057C08 NumberPanelMake
# WHAT IT DOES: Makes the panel with the number.
# HOW: Nothing is shown when there is no object left.
# Entry: the number, and whether the line with 300 is shown. Exit: nothing.
.section .text.NumberPanelMake, "ax", @progbits
.globl NumberPanelMake
NumberPanelMake:
    addiu $sp, $sp, -0x18
    sw $a0, 0x18($sp)
    sw $ra, 0x14($sp)
    sw $a1, 0x1C($sp)
    lui $a0, %hi(NumberPanelInit)
    addiu $a0, $a0, %lo(NumberPanelInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    beq $v0, $zero, 1f
     lw $ra, 0x14($sp)
    lw $t6, 0x18($sp)
    nop
    sw $t6, 0x2C($v0)
    lh $t7, 0x1E($sp)
    nop
    sb $t7, 0x30($v0)
    lw $ra, 0x14($sp)
1:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80057C5C PicturePanelDraw
# WHAT IT DOES: Draws the other panel, in the first view only.
# HOW: One picture. Its x is a fixed one, so it does not slide: it stands
#   there as long as the panel lasts.
# Entry: the object. Exit: nothing.
.section .text.PicturePanelDraw, "ax", @progbits
.globl PicturePanelDraw
PicturePanelDraw:
    lui $t6, %hi(view_number)
    lbu $t6, %lo(view_number)($t6)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    bne $t6, $zero, 1f
     sw $a0, 0x18($sp)
    lui $a0, %hi(loaded_blocks+0x3E)
    lh $a0, %lo(loaded_blocks+0x3E)($a0)
    jal MemoryAddress
     nop
    lw $t7, 0x18($sp)
    li $a0, -0x3C
    lh $a1, 0x22($t7)
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x8F
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80057CAC PicturePanelSlideOut
# WHAT IT DOES: Counts the picture panel's way out, then ends it.
# HOW: As NumberPanelSlideOut; the picture itself does not move.
# Entry: the object. Exit: nothing.
.section .text.PicturePanelSlideOut, "ax", @progbits
.globl PicturePanelSlideOut
PicturePanelSlideOut:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lw $v0, 0x28($a0)
    lw $t6, 0x1C($a0)
    li $at, 0x38
    addiu $t8, $v0, 0x4
    addu $t7, $t6, $v0
    move $a2, $a0
    sw $t7, 0x1C($a0)
    bne $t8, $at, 1f
     sw $t8, 0x28($a0)
    jal ObjectFree
     nop
    b 2f
     lw $ra, 0x14($sp)
1:
    lui $a0, %hi(view_front_draw_list)
    lui $a1, %hi(PicturePanelDraw)
    addiu $a1, $a1, %lo(PicturePanelDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(view_front_draw_list)
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80057D0C PicturePanelStay
# WHAT IT DOES: Keeps the picture panel for 45 frames.
# HOW: Then PicturePanelSlideOut takes it on.
# Entry: the object. Exit: nothing.
.section .text.PicturePanelStay, "ax", @progbits
.globl PicturePanelStay
PicturePanelStay:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lhu $t6, 0x18($a0)
    move $a2, $a0
    addiu $t7, $t6, -0x1
    andi $t8, $t7, 0xFFFF
    bne $t8, $zero, 1f
     sh $t7, 0x18($a0)
    lui $a1, %hi(PicturePanelSlideOut)
    addiu $a1, $a1, %lo(PicturePanelSlideOut)
    jal ObjectSetUpdate
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    nop
1:
    lui $a0, %hi(view_front_draw_list)
    lui $a1, %hi(PicturePanelDraw)
    addiu $a1, $a1, %lo(PicturePanelDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(view_front_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80057D68 PicturePanelSlideIn
# WHAT IT DOES: Counts the picture panel's way in.
# HOW: As NumberPanelSlideIn; the picture itself does not move.
# Entry: the object. Exit: nothing.
.section .text.PicturePanelSlideIn, "ax", @progbits
.globl PicturePanelSlideIn
PicturePanelSlideIn:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lw $v0, 0x28($a0)
    lw $t6, 0x1C($a0)
    addiu $t8, $v0, -0x4
    subu $t7, $t6, $v0
    move $a2, $a0
    sw $t7, 0x1C($a0)
    bne $t8, $zero, 1f
     sw $t8, 0x28($a0)
    li $t0, 0x2D
    sh $t0, 0x18($a0)
    lui $a1, %hi(PicturePanelStay)
    addiu $a1, $a1, %lo(PicturePanelStay)
    jal ObjectSetUpdate
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    nop
1:
    lui $a0, %hi(view_front_draw_list)
    lui $a1, %hi(PicturePanelDraw)
    addiu $a1, $a1, %lo(PicturePanelDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(view_front_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80057DD4 PicturePanelInit
# WHAT IT DOES: Starts the picture panel.
# HOW: As the other one, lower.
# Entry: the object. Exit: nothing.
.section .text.PicturePanelInit, "ax", @progbits
.globl PicturePanelInit
PicturePanelInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, 0xC
    li $t7, 0x38
    li $t8, 0x1A4
    lui $a1, %hi(PicturePanelSlideIn)
    sw $t6, 0x20($a0)
    sw $t7, 0x28($a0)
    sw $t8, 0x1C($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(PicturePanelSlideIn)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
