# The title screen's background, its three choices, and the mark beside them.

.set noreorder
.set noat
.set nomacro

# @routine 80032620 TitleBackdropDraw
# WHAT IT DOES: Draws the title screen's background.
# HOW: Hands its tiles to TileMapDraw.
# Entry: self, the background. Exit: nothing.
.section .text.TitleBackdropDraw, "ax", @progbits
.globl TitleBackdropDraw
TitleBackdropDraw:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    move $t6, $a0
    lh $a2, 0x18($t6)
    lh $a3, 0x1A($t6)
    addiu $a0, $a0, 0x1C
    jal TileMapDraw
     li $a1, 0x1
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80032654 TitleBackdropRun
# WHAT IT DOES: Has the title screen's background drawn each frame.
# HOW: Puts it on the drawing list.
# Entry: self, the background. Exit: nothing.
.section .text.TitleBackdropRun, "ax", @progbits
.globl TitleBackdropRun
TitleBackdropRun:
    addiu $sp, $sp, -0x18
    move $a2, $a0
    sw $ra, 0x14($sp)
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(TitleBackdropDraw)
    addiu $a1, $a1, %lo(TitleBackdropDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80032684 TitleBackdropInit
# WHAT IT DOES: Sets the title screen's background up.
# HOW: Reads the loaded picture's layout and moves it 16 across and down.
# Entry: self, the background. Exit: nothing.
.section .text.TitleBackdropInit, "ax", @progbits
.globl TitleBackdropInit
TitleBackdropInit:
    move $a2, $a0
    addiu $sp, $sp, -0x18
    lui $a0, %hi(loaded_blocks+0x4A)
    sw $ra, 0x14($sp)
    lh $a0, %lo(loaded_blocks+0x4A)($a0)
    jal MemoryAddress
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    move $a1, $v0
    jal TileMapOpen
     addiu $a0, $a2, 0x1C
    lw $a0, 0x18($sp)
    li $v0, 0x10
    lh $t6, 0x24($a0)
    lh $t7, 0x26($a0)
    lui $a1, %hi(TitleBackdropRun)
    addiu $a1, $a1, %lo(TitleBackdropRun)
    sh $v0, 0x1C($a0)
    sh $v0, 0x1E($a0)
    sh $t6, 0x18($a0)
    jal ObjectSetUpdate
     sh $t7, 0x1A($a0)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800326EC TitleChoicesDraw
# WHAT IT DOES: Draws the title screen's three choices and the lines that are
#   always there: two pictures at the bottom and the "TM" of the logo.
# HOW: Each choice has a tile and a palette for chosen and one for not chosen.
#   They are left out while controller_count is 0.
# Entry: self, the choices. Exit: nothing.
.section .text.TitleChoicesDraw, "ax", @progbits
.globl TitleChoicesDraw
TitleChoicesDraw:
    addiu $sp, $sp, -0x50
    lui $t6, %hi(controller_count)
    lbu $t6, %lo(controller_count)($t6)
    sw $s5, 0x40($sp)
    move $s5, $a0
    sw $ra, 0x4C($sp)
    sw $s7, 0x48($sp)
    sw $s6, 0x44($sp)
    sw $s4, 0x3C($sp)
    sw $s3, 0x38($sp)
    sw $s2, 0x34($sp)
    sw $s1, 0x30($sp)
    beq $t6, $zero, 4f
     sw $s0, 0x2C($sp)
    lui $s7, %hi(loaded_blocks)
    addiu $s7, $s7, %lo(loaded_blocks)
    move $s2, $zero
    move $s3, $zero
    move $s4, $zero
    li $s6, 0x3
1:
    lhu $t7, 0x20($s5)
    addiu $s0, $s3, 0x5
    bne $s2, $t7, 2f
     andi $t9, $s0, 0xFFFF
    addiu $s0, $s3, 0x4
    andi $t8, $s0, 0xFFFF
    move $s0, $t8
    b 3f
     li $s1, 0x2
2:
    move $s0, $t9
    li $s1, 0x3
3:
    lh $a0, 0x42($s7)
    jal MemoryAddress
     nop
    lh $t0, 0x1C($s5)
    lh $a0, 0x18($s5)
    addu $a1, $t0, $s4
    sll $t1, $a1, 16
    li $t3, 0x20
    li $t4, 0x20
    li $t5, 0x100
    addiu $t6, $s1, 0x1
    sw $t6, 0x20($sp)
    sw $t5, 0x1C($sp)
    sw $t4, 0x14($sp)
    sw $t3, 0x10($sp)
    sra $a1, $t1, 16
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     andi $a3, $s0, 0xFFFF
    addiu $s2, $s2, 0x1
    addiu $s3, $s3, 0x2
    bne $s2, $s6, 1b
     addiu $s4, $s4, 0x10
4:
    lui $s7, %hi(loaded_blocks)
    addiu $s7, $s7, %lo(loaded_blocks)
    lh $a0, 0x42($s7)
    jal MemoryAddress
     nop
    li $t7, 0x20
    li $t8, 0x20
    sw $t8, 0x14($sp)
    sw $t7, 0x10($sp)
    li $a0, -0x48
    li $a1, 0x4F
    move $a2, $v0
    li $a3, 0xA
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     sw $zero, 0x1C($sp)
    lui $a2, %hi(D_800E1050)
    li $t9, 0x100
    sw $t9, 0x10($sp)
    addiu $a2, $a2, %lo(D_800E1050)
    li $a0, 0x68
    li $a1, -0x1A
    jal AsciiTextDraw
     move $a3, $zero
    lh $a0, 0x42($s7)
    jal MemoryAddress
     nop
    li $t0, 0x20
    li $t1, 0x20
    sw $t1, 0x14($sp)
    sw $t0, 0x10($sp)
    li $a0, -0x48
    li $a1, 0x5A
    move $a2, $v0
    li $a3, 0xB
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     sw $zero, 0x1C($sp)
    lw $ra, 0x4C($sp)
    lw $s0, 0x2C($sp)
    lw $s1, 0x30($sp)
    lw $s2, 0x34($sp)
    lw $s3, 0x38($sp)
    lw $s4, 0x3C($sp)
    lw $s5, 0x40($sp)
    lw $s6, 0x44($sp)
    lw $s7, 0x48($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @routine 8003288C TitleChoicesRun
# WHAT IT DOES: Runs the title screen's choices: follows the screen's choice.
# HOW: Also keeps a glow that starts anew with each choice, falls for 16 frames
#   and rises for 16; the drawing does not use it.
# Entry: self, the choices. Exit: nothing.
.section .text.TitleChoicesRun, "ax", @progbits
.globl TitleChoicesRun
TitleChoicesRun:
    lui $v0, %hi(current_task)
    addiu $v0, $v0, %lo(current_task)
    addiu $sp, $sp, -0x18
    lw $t6, 0x0($v0)
    sw $ra, 0x14($sp)
    lhu $t8, 0x20($a0)
    lw $t7, 0x1C($t6)
    move $a2, $a0
    beq $t7, $t8, 1f
     lui $a1, %hi(TitleChoicesDraw)
    li $t9, 0x100
    sh $t9, 0x24($a0)
    sh $zero, 0x22($a0)
    lw $t0, 0x0($v0)
    nop
    lw $t1, 0x1C($t0)
    nop
    sh $t1, 0x20($a0)
1:
    lhu $t2, 0x22($a2)
    lui $a0, %hi(front_draw_list)
    slti $at, $t2, 0x10
    beq $at, $zero, 2f
     addiu $a0, $a0, %lo(front_draw_list)
    lh $t3, 0x24($a2)
    nop
    addiu $t4, $t3, -0x9
    b 3f
     sh $t4, 0x24($a2)
2:
    lh $t5, 0x24($a2)
    nop
    addiu $t6, $t5, 0x9
    sh $t6, 0x24($a2)
3:
    lhu $t7, 0x22($a2)
    addiu $a1, $a1, %lo(TitleChoicesDraw)
    addiu $t8, $t7, 0x1
    andi $t9, $t8, 0x1F
    jal DrawQueueAdd
     sh $t9, 0x22($a2)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80032934 TitleChoicesInit
# WHAT IT DOES: Sets the title screen's choices up.
# HOW: Their place, the first one chosen, full brightness.
# Entry: self, the choices. Exit: nothing.
.section .text.TitleChoicesInit, "ax", @progbits
.globl TitleChoicesInit
TitleChoicesInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $v0, -0x2C
    li $t6, 0x20
    li $t7, 0x30
    li $t8, 0x100
    lui $a1, %hi(TitleChoicesRun)
    sh $v0, 0x18($a0)
    sh $v0, 0x1A($a0)
    sh $t6, 0x1C($a0)
    sh $t7, 0x1E($a0)
    sh $zero, 0x20($a0)
    sh $zero, 0x22($a0)
    sh $t8, 0x24($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(TitleChoicesRun)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80032984 TitleMarkDraw
# WHAT IT DOES: Draws the mark beside the title screen's choice.
# HOW: One tile of the title's sheet.
# Entry: self, the mark. Exit: nothing.
.section .text.TitleMarkDraw, "ax", @progbits
.globl TitleMarkDraw
TitleMarkDraw:
    addiu $sp, $sp, -0x28
    sw $a0, 0x28($sp)
    lui $a0, %hi(menu_sprites_block)
    sw $ra, 0x24($sp)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lw $v1, 0x28($sp)
    li $t6, 0x20
    lh $a0, 0x18($v1)
    lh $a1, 0x1A($v1)
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    sw $t6, 0x10($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x3
    lw $ra, 0x24($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @routine 800329E0 TitleMarkRun
# WHAT IT DOES: Runs the mark: keeps it beside the choice.
# HOW: 16 down for each choice; the middle one is wider, so the mark stands 8
#   further left there.
# Entry: self, the mark. Exit: nothing.
.section .text.TitleMarkRun, "ax", @progbits
.globl TitleMarkRun
TitleMarkRun:
    lui $v0, %hi(current_task)
    addiu $v0, $v0, %lo(current_task)
    lw $t6, 0x0($v0)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lw $t7, 0x1C($t6)
    li $at, 0x1
    beq $t7, $at, 1f
     move $a2, $a0
    li $t8, -0x34
    b 2f
     sh $t8, 0x18($a0)
1:
    li $t9, -0x3C
    sh $t9, 0x18($a2)
2:
    lw $t0, 0x0($v0)
    lui $a0, %hi(front_draw_list)
    lw $t1, 0x1C($t0)
    lui $a1, %hi(TitleMarkDraw)
    sll $t2, $t1, 4
    addiu $t3, $t2, 0x20
    sh $t3, 0x1A($a2)
    addiu $a1, $a1, %lo(TitleMarkDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80032A50 TitleMarkInit
# WHAT IT DOES: Sets the mark up beside the first choice.
# HOW: Only its height; the rest is set each frame.
# Entry: self, the mark. Exit: nothing.
.section .text.TitleMarkInit, "ax", @progbits
.globl TitleMarkInit
TitleMarkInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, 0x20
    lui $a1, %hi(TitleMarkRun)
    sh $t6, 0x1A($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(TitleMarkRun)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
