# The screen with the settings of races of several players.

.set noreorder
.set noat
.set nomacro

# @routine 80052550 VersusSettingsDrawWindow
# WHAT IT DOES: Draws the window with what to do, at the top of the screen.
# HOW: Corners, edges and filling are 32 by 32 tiles laid 16 apart.
# Entry: the screen, not used. Exit: nothing.
.section .text.VersusSettingsDrawWindow, "ax", @progbits
.globl VersusSettingsDrawWindow
VersusSettingsDrawWindow:
    addiu $sp, $sp, -0x40
    sw $s4, 0x34($sp)
    lui $s4, %hi(loaded_blocks)
    addiu $s4, $s4, %lo(loaded_blocks)
    sw $a0, 0x40($sp)
    sw $ra, 0x3C($sp)
    lh $a0, 0x54($s4)
    sw $s5, 0x38($sp)
    sw $s3, 0x30($sp)
    sw $s2, 0x2C($sp)
    sw $s1, 0x28($sp)
    jal MemoryAddress
     sw $s0, 0x24($sp)
    li $t6, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    li $a0, -0x84
    li $a1, -0x64
    move $a2, $v0
    li $a3, 0x2
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     sw $zero, 0x1C($sp)
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    li $t8, 0x20
    li $t9, 0x20
    sw $t9, 0x14($sp)
    sw $t8, 0x10($sp)
    li $a0, 0x78
    li $a1, -0x64
    move $a2, $v0
    li $a3, 0x4
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     sw $zero, 0x1C($sp)
    li $s3, -0x74
1:
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    sll $s1, $s3, 16
    sra $t0, $s1, 16
    sll $a0, $t0, 16
    sra $t1, $a0, 16
    li $t2, 0x20
    li $t3, 0x20
    sw $t3, 0x14($sp)
    sw $t2, 0x10($sp)
    move $a0, $t1
    move $s1, $t0
    li $a1, -0x64
    move $a2, $v0
    li $a3, 0x3
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     sw $zero, 0x1C($sp)
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    sll $a0, $s1, 16
    sra $t4, $a0, 16
    li $t5, 0x20
    li $t6, 0x20
    sw $t6, 0x14($sp)
    sw $t5, 0x10($sp)
    move $a0, $t4
    li $a1, -0x2C
    move $a2, $v0
    li $a3, 0x8
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     sw $zero, 0x1C($sp)
    addiu $s3, $s3, 0x10
    slti $at, $s3, 0x7C
    bne $at, $zero, 1b
     nop
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    li $t7, 0x20
    li $t8, 0x20
    sw $t8, 0x14($sp)
    sw $t7, 0x10($sp)
    li $a0, -0x84
    li $a1, -0x2C
    move $a2, $v0
    li $a3, 0x7
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     sw $zero, 0x1C($sp)
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    li $t9, 0x20
    li $t0, 0x20
    sw $t0, 0x14($sp)
    sw $t9, 0x10($sp)
    li $a0, 0x78
    li $a1, -0x2C
    move $a2, $v0
    li $a3, 0x9
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     sw $zero, 0x1C($sp)
    li $s1, -0x54
2:
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    sll $s0, $s1, 16
    sra $t1, $s0, 16
    sll $a1, $t1, 16
    sra $t2, $a1, 16
    li $t3, 0x20
    li $t4, 0x20
    sw $t4, 0x14($sp)
    sw $t3, 0x10($sp)
    move $a1, $t2
    move $s0, $t1
    li $a0, -0x84
    move $a2, $v0
    li $a3, 0x5
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     sw $zero, 0x1C($sp)
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    sll $a1, $s0, 16
    sra $t5, $a1, 16
    li $t6, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    move $a1, $t5
    li $a0, 0x78
    move $a2, $v0
    li $a3, 0x6
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     sw $zero, 0x1C($sp)
    addiu $s1, $s1, 0x10
    slti $at, $s1, -0x24
    bne $at, $zero, 2b
     nop
    li $s3, -0x74
    li $s5, 0x7C
    li $s2, -0x24
    sll $s1, $s3, 16
3:
    sra $t8, $s1, 16
    move $s1, $t8
    li $s0, -0x54
4:
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    sll $a0, $s1, 16
    sll $a1, $s0, 16
    sra $t0, $a1, 16
    sra $t9, $a0, 16
    li $t1, 0x20
    li $t2, 0x20
    sw $t2, 0x14($sp)
    sw $t1, 0x10($sp)
    move $a0, $t9
    move $a1, $t0
    move $a2, $v0
    li $a3, 0xB
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     sw $zero, 0x1C($sp)
    addiu $s0, $s0, 0x10
    bne $s0, $s2, 4b
     nop
    addiu $s3, $s3, 0x10
    bne $s3, $s5, 3b
     sll $s1, $s3, 16
    lui $a2, %hi(versus_settings_text)
    li $t3, 0x100
    li $t4, 0x5
    li $t5, 0x29
    sw $t5, 0x18($sp)
    sw $t4, 0x14($sp)
    sw $t3, 0x10($sp)
    addiu $a2, $a2, %lo(versus_settings_text)
    li $a0, -0x76
    li $a1, -0x58
    jal TextDrawAlphabetColour
     move $a3, $zero
    lw $ra, 0x3C($sp)
    lw $s0, 0x24($sp)
    lw $s1, 0x28($sp)
    lw $s2, 0x2C($sp)
    lw $s3, 0x30($sp)
    lw $s4, 0x34($sp)
    lw $s5, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 80052868 VersusSettingsDrawLines
# WHAT IT DOES: Draws the three settings and the way out.
# HOW: A setting's two values stand side by side, the one that holds lit. It is
#   framed one way on the chosen line and another on the rest. The first
#   setting has its left value for 1, the other two for 0.
# Entry: the screen, not used. Exit: nothing.
.section .text.VersusSettingsDrawLines, "ax", @progbits
.globl VersusSettingsDrawLines
VersusSettingsDrawLines:
    lui $t6, %hi(scene_signal)
    lw $t6, %lo(scene_signal)($t6)
    addiu $sp, $sp, -0x30
    sw $ra, 0x24($sp)
    sw $s0, 0x20($sp)
    sw $a0, 0x30($sp)
    bne $t6, $zero, 1f
     li $v0, 0x1
    li $v0, 0x2
1:
    lui $s0, %hi(loaded_blocks)
    addiu $s0, $s0, %lo(loaded_blocks)
    lh $a0, 0x50($s0)
    jal MemoryAddress
     sw $v0, 0x28($sp)
    lw $t7, 0x28($sp)
    li $t8, 0x1
    sw $t8, 0x28($sp)
    li $a0, -0x78
    li $a1, -0x10
    move $a2, $v0
    li $a3, 0x4
    jal SpriteDrawRecoloured
     sw $t7, 0x10($sp)
    lui $t9, %hi(laps_choosable)
    lbu $t9, %lo(laps_choosable)($t9)
    li $at, 0x1
    bne $t9, $at, 3f
     nop
    lh $a0, 0x50($s0)
    jal MemoryAddress
     nop
    li $t0, 0x2
    sw $t0, 0x10($sp)
    li $a0, 0x10
    li $a1, -0x10
    move $a2, $v0
    jal SpriteDrawRecoloured
     li $a3, 0x7
    lh $a0, 0x50($s0)
    jal MemoryAddress
     nop
    li $t1, 0x1
    sw $t1, 0x10($sp)
    li $a0, 0x48
    li $a1, -0x10
    move $a2, $v0
    jal SpriteDrawRecoloured
     li $a3, 0x8
    lui $t2, %hi(scene_signal)
    lw $t2, %lo(scene_signal)($t2)
    nop
    bne $t2, $zero, 2f
     nop
    lh $a0, 0x50($s0)
    jal MemoryAddress
     nop
    li $a0, 0x10
    li $a1, -0x10
    move $a2, $v0
    jal SpriteDrawGlowing
     li $a3, 0xB
    b 5f
     nop
2:
    lh $a0, 0x50($s0)
    jal MemoryAddress
     nop
    li $a0, 0x10
    li $a1, -0x10
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0xB
    b 5f
     nop
3:
    lh $a0, 0x50($s0)
    jal MemoryAddress
     nop
    li $t3, 0x1
    sw $t3, 0x10($sp)
    li $a0, 0x10
    li $a1, -0x10
    move $a2, $v0
    jal SpriteDrawRecoloured
     li $a3, 0x7
    lh $a0, 0x50($s0)
    jal MemoryAddress
     nop
    li $t4, 0x2
    sw $t4, 0x10($sp)
    li $a0, 0x48
    li $a1, -0x10
    move $a2, $v0
    jal SpriteDrawRecoloured
     li $a3, 0x8
    lui $t5, %hi(scene_signal)
    lw $t5, %lo(scene_signal)($t5)
    nop
    bne $t5, $zero, 4f
     nop
    lh $a0, 0x50($s0)
    jal MemoryAddress
     nop
    li $a0, 0x48
    li $a1, -0x10
    move $a2, $v0
    jal SpriteDrawGlowing
     li $a3, 0xB
    b 5f
     nop
4:
    lh $a0, 0x50($s0)
    jal MemoryAddress
     nop
    li $a0, 0x48
    li $a1, -0x10
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0xB
5:
    lui $t6, %hi(scene_signal)
    lw $t6, %lo(scene_signal)($t6)
    li $at, 0x1
    bne $t6, $at, 6f
     li $t7, 0x2
    sw $t7, 0x28($sp)
6:
    lh $a0, 0x50($s0)
    jal MemoryAddress
     nop
    lw $t8, 0x28($sp)
    li $t9, 0x1
    sw $t9, 0x28($sp)
    li $a0, -0x78
    li $a1, 0x8
    move $a2, $v0
    li $a3, 0x5
    jal SpriteDrawRecoloured
     sw $t8, 0x10($sp)
    lui $t0, %hi(course_boxes_off)
    lbu $t0, %lo(course_boxes_off)($t0)
    nop
    bne $t0, $zero, 8f
     nop
    lh $a0, 0x50($s0)
    jal MemoryAddress
     nop
    li $t1, 0x2
    sw $t1, 0x10($sp)
    li $a0, 0x10
    li $a1, 0x8
    move $a2, $v0
    jal SpriteDrawRecoloured
     li $a3, 0x9
    lh $a0, 0x50($s0)
    jal MemoryAddress
     nop
    li $t2, 0x1
    sw $t2, 0x10($sp)
    li $a0, 0x48
    li $a1, 0x8
    move $a2, $v0
    jal SpriteDrawRecoloured
     li $a3, 0xA
    lui $t3, %hi(scene_signal)
    lw $t3, %lo(scene_signal)($t3)
    li $at, 0x1
    bne $t3, $at, 7f
     nop
    lh $a0, 0x50($s0)
    jal MemoryAddress
     nop
    li $a0, 0x10
    li $a1, 0x8
    move $a2, $v0
    jal SpriteDrawGlowing
     li $a3, 0xB
    b 10f
     nop
7:
    lh $a0, 0x50($s0)
    jal MemoryAddress
     nop
    li $a0, 0x10
    li $a1, 0x8
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0xB
    b 10f
     nop
8:
    lh $a0, 0x50($s0)
    jal MemoryAddress
     nop
    li $t4, 0x1
    sw $t4, 0x10($sp)
    li $a0, 0x10
    li $a1, 0x8
    move $a2, $v0
    jal SpriteDrawRecoloured
     li $a3, 0x9
    lh $a0, 0x50($s0)
    jal MemoryAddress
     nop
    li $t5, 0x2
    sw $t5, 0x10($sp)
    li $a0, 0x48
    li $a1, 0x8
    move $a2, $v0
    jal SpriteDrawRecoloured
     li $a3, 0xA
    lui $t6, %hi(scene_signal)
    lw $t6, %lo(scene_signal)($t6)
    li $at, 0x1
    bne $t6, $at, 9f
     nop
    lh $a0, 0x50($s0)
    jal MemoryAddress
     nop
    li $a0, 0x48
    li $a1, 0x8
    move $a2, $v0
    jal SpriteDrawGlowing
     li $a3, 0xB
    b 10f
     nop
9:
    lh $a0, 0x50($s0)
    jal MemoryAddress
     nop
    li $a0, 0x48
    li $a1, 0x8
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0xB
10:
    lui $t7, %hi(scene_signal)
    lw $t7, %lo(scene_signal)($t7)
    li $at, 0x2
    bne $t7, $at, 11f
     li $t8, 0x2
    sw $t8, 0x28($sp)
11:
    lh $a0, 0x50($s0)
    jal MemoryAddress
     nop
    lw $t9, 0x28($sp)
    li $t0, 0x1
    sw $t0, 0x28($sp)
    li $a0, -0x78
    li $a1, 0x20
    move $a2, $v0
    li $a3, 0x6
    jal SpriteDrawRecoloured
     sw $t9, 0x10($sp)
    lui $t1, %hi(course_coins_off)
    lbu $t1, %lo(course_coins_off)($t1)
    nop
    bne $t1, $zero, 13f
     nop
    lh $a0, 0x50($s0)
    jal MemoryAddress
     nop
    li $t2, 0x2
    sw $t2, 0x10($sp)
    li $a0, 0x10
    li $a1, 0x20
    move $a2, $v0
    jal SpriteDrawRecoloured
     li $a3, 0x9
    lh $a0, 0x50($s0)
    jal MemoryAddress
     nop
    li $t3, 0x1
    sw $t3, 0x10($sp)
    li $a0, 0x48
    li $a1, 0x20
    move $a2, $v0
    jal SpriteDrawRecoloured
     li $a3, 0xA
    lui $t4, %hi(scene_signal)
    lw $t4, %lo(scene_signal)($t4)
    li $at, 0x2
    bne $t4, $at, 12f
     nop
    lh $a0, 0x50($s0)
    jal MemoryAddress
     nop
    li $a0, 0x10
    li $a1, 0x20
    move $a2, $v0
    jal SpriteDrawGlowing
     li $a3, 0xB
    b 15f
     nop
12:
    lh $a0, 0x50($s0)
    jal MemoryAddress
     nop
    li $a0, 0x10
    li $a1, 0x20
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0xB
    b 15f
     nop
13:
    lh $a0, 0x50($s0)
    jal MemoryAddress
     nop
    li $t5, 0x1
    sw $t5, 0x10($sp)
    li $a0, 0x10
    li $a1, 0x20
    move $a2, $v0
    jal SpriteDrawRecoloured
     li $a3, 0x9
    lh $a0, 0x50($s0)
    jal MemoryAddress
     nop
    li $t6, 0x2
    sw $t6, 0x10($sp)
    li $a0, 0x48
    li $a1, 0x20
    move $a2, $v0
    jal SpriteDrawRecoloured
     li $a3, 0xA
    lui $t7, %hi(scene_signal)
    lw $t7, %lo(scene_signal)($t7)
    li $at, 0x2
    bne $t7, $at, 14f
     nop
    lh $a0, 0x50($s0)
    jal MemoryAddress
     nop
    li $a0, 0x48
    li $a1, 0x20
    move $a2, $v0
    jal SpriteDrawGlowing
     li $a3, 0xB
    b 15f
     nop
14:
    lh $a0, 0x50($s0)
    jal MemoryAddress
     nop
    li $a0, 0x48
    li $a1, 0x20
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0xB
15:
    lui $t8, %hi(scene_signal)
    lw $t8, %lo(scene_signal)($t8)
    li $at, 0x3
    bne $t8, $at, 16f
     li $t9, 0x2
    sw $t9, 0x28($sp)
16:
    lh $a0, 0x50($s0)
    jal MemoryAddress
     nop
    lw $t0, 0x28($sp)
    li $a0, -0x68
    li $a1, 0x48
    move $a2, $v0
    li $a3, 0x2
    jal SpriteDrawRecoloured
     sw $t0, 0x10($sp)
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80052E00 VersusSettingsUpdate
# WHAT IT DOES: Runs the screen's picture.
# HOW: Asks for the window and then the settings to be drawn; the choosing is
#   done elsewhere.
# Entry: the screen. Exit: nothing.
.section .text.VersusSettingsUpdate, "ax", @progbits
.globl VersusSettingsUpdate
VersusSettingsUpdate:
    addiu $sp, $sp, -0x18
    sw $a0, 0x18($sp)
    sw $ra, 0x14($sp)
    lw $a2, 0x18($sp)
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(VersusSettingsDrawWindow)
    addiu $a1, $a1, %lo(VersusSettingsDrawWindow)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(VersusSettingsDrawLines)
    lw $a2, 0x18($sp)
    addiu $a1, $a1, %lo(VersusSettingsDrawLines)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80052E4C VersusSettingsInit
# WHAT IT DOES: Starts the screen's picture.
# HOW: It runs from the next frame on.
# Entry: the screen. Exit: nothing.
.section .text.VersusSettingsInit, "ax", @progbits
.globl VersusSettingsInit
VersusSettingsInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a1, %hi(VersusSettingsUpdate)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(VersusSettingsUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
