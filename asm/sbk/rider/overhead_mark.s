# The mark that opens over a rider while attack_coming is set, and turns with him.

.set noreorder
.set noat
.set nomacro

# @routine 80054130 OverheadMarkDraw
# WHAT IT DOES: Draws the mark into the current view.
# HOW: The matrix is made on the frame's first view and kept for the others.
# Entry: the mark. Exit: nothing.
.section .text.OverheadMarkDraw, "ax", @progbits
.globl OverheadMarkDraw
OverheadMarkDraw:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0xA8
    sw $s0, 0x18($sp)
    move $s0, $a0
    beq $t6, $zero, 1f
     sw $ra, 0x1C($sp)
    li $t7, 0x1
    sb $t7, 0x2F($a0)
1:
    lbu $t8, 0x2F($s0)
    lui $t9, %hi(xform_identity)
    beq $t8, $zero, 2f
     addiu $t9, $t9, %lo(xform_identity)
    sb $zero, 0x2F($s0)
    lw $at, 0x0($t9)
    addiu $a0, $sp, 0x74
    sw $at, 0x0($a0)
    lw $t7, 0x4($t9)
    nop
    sw $t7, 0x4($a0)
    lw $at, 0x8($t9)
    nop
    sw $at, 0x8($a0)
    lw $t7, 0xC($t9)
    nop
    sw $t7, 0xC($a0)
    lw $at, 0x10($t9)
    nop
    sw $at, 0x10($a0)
    lw $t7, 0x14($t9)
    nop
    sw $t7, 0x14($a0)
    lw $at, 0x18($t9)
    nop
    sw $at, 0x18($a0)
    lw $t7, 0x1C($t9)
    nop
    sw $t7, 0x1C($a0)
    lw $t8, 0x18($s0)
    nop
    sw $t8, 0x88($sp)
    lw $t6, 0x1C($s0)
    nop
    sw $t6, 0x8C($sp)
    lw $t9, 0x20($s0)
    jal MatrixMake
     sw $t9, 0x90($sp)
    sw $v0, 0x24($s0)
2:
    lw $t7, 0x24($s0)
    lui $v1, %hi(gfx_next)
    beq $t7, $zero, 3f
     addiu $v1, $v1, %lo(gfx_next)
    lw $v0, 0x0($v1)
    lui $t9, %hi(cutout_setup_dl)
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    addiu $t9, $t9, %lo(cutout_setup_dl)
    lui $t6, 0x600                       # 0x06000000
    lui $a0, %hi(loaded_blocks+0x3C)
    sw $t6, 0x0($v0)
    sw $t9, 0x4($v0)
    lh $a0, %lo(loaded_blocks+0x3C)($a0)
    jal MemoryAddress
     nop
    lbu $a1, 0x2E($s0)
    move $a0, $v0
    addiu $a1, $a1, 0x24
    andi $t7, $a1, 0xFFFF
    move $a1, $t7
    addiu $a2, $sp, 0xA4
    jal SpriteFind
     addiu $a3, $sp, 0xA0
    lui $v1, %hi(gfx_next)
    addiu $v1, $v1, %lo(gfx_next)
    lw $v0, 0x0($v1)
    lui $t6, 0xFD50                      # 0xFD500000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $t6, 0x0($v0)
    lw $t9, 0xA4($sp)
    lui $t6, 0x708                       # 0x07080200
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t6, $t6, 0x200
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lui $t8, 0xF550                      # 0xF5500000
    sw $t8, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t5, 0xE600                      # 0xE6000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t5, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x70F                       # 0x070FF400
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t6, $t6, 0xF400
    lui $t8, 0xF300                      # 0xF3000000
    sw $t8, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $ra, 0xE700                      # 0xE7000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $ra, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x8                         # 0x00080200
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lui $t8, 0xF540                      # 0xF5400400
    ori $t8, $t8, 0x400
    ori $t6, $t6, 0x200
    sw $t6, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x7                         # 0x0007C07C
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t8, $t8, 0xC07C
    lui $t7, 0xF200                      # 0xF2000000
    sw $t7, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xFD10                      # 0xFD100000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $t9, 0x0($v0)
    lw $t7, 0xA0($sp)
    lui $t6, 0xE800                      # 0xE8000000
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xF500                      # 0xF5000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x700                       # 0x07000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t7, $t7, 0x100
    sw $t7, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x703                       # 0x0703C000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t5, 0x0($v0)
    lw $v0, 0x0($v1)
    ori $t8, $t8, 0xC000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lui $t7, 0xF000                      # 0xF0000000
    sw $t7, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0x102                       # 0x01020040
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $ra, 0x0($v0)
    lw $v0, 0x0($v1)
    ori $t7, $t7, 0x40
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $t7, 0x0($v0)
    lw $t8, 0x24($s0)
    lui $t9, 0x100                       # 0x01000040
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t9, $t9, 0x40
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    lui $t7, %hi(billboard_mtx)
    sw $t9, 0x0($v0)
    lw $t7, %lo(billboard_mtx)($t7)
    lui $t9, %hi(overhead_mark_square)
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x400                       # 0x0400103F
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    ori $t6, $t6, 0x103F
    addiu $t9, $t9, %lo(overhead_mark_square)
    sw $t9, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x6                         # 0x00060200
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lui $t8, 0xB106                      # 0xB1060402
    ori $t8, $t8, 0x402
    ori $t6, $t6, 0x200
    sw $t6, 0x4($v0)
    sw $t8, 0x0($v0)
3:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0xA8

# @routine 80054460 OverheadMarkUpdate
# WHAT IT DOES: Runs the mark while it is shown.
# HOW: It opens in six images and stays at the last until attack_coming is 0. Its place
#   is an offset turned as the rider is, added to where he stands.
# Entry: the mark. Exit: nothing.
.section .text.OverheadMarkUpdate, "ax", @progbits
.globl OverheadMarkUpdate
OverheadMarkUpdate:
    addiu $sp, $sp, -0x58
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lhu $t6, 0x10($a0)
    lui $t8, %hi(riders)
    sll $t7, $t6, 2
    subu $t7, $t7, $t6
    sll $t7, $t7, 5
    addu $t7, $t7, $t6
    sll $t7, $t7, 2
    subu $t7, $t7, $t6
    sll $t7, $t7, 2
    addiu $t8, $t8, %lo(riders)
    addu $v0, $t7, $t8
    lw $t9, 0x2FC($v0)
    move $s0, $a0
    andi $t0, $t9, 0x2000
    beq $t0, $zero, 1f
     lui $a1, %hi(OverheadMarkAwait)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(OverheadMarkAwait)
    b 4f
     lw $ra, 0x1C($sp)
1:
    lbu $v1, 0x2E($s0)
    li $at, 0x5
    beq $v1, $at, 2f
     addiu $t1, $v1, 0x1
    b 3f
     sb $t1, 0x2E($s0)
2:
    lbu $t2, 0x51A($v0)
    move $a0, $s0
    bne $t2, $zero, 3f
     lui $a1, %hi(OverheadMarkAwait)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(OverheadMarkAwait)
3:
    lui $t3, 0x4                         # 0x00040000
    lui $t4, 0x18                        # 0x00180000
    sw $t3, 0x2C($sp)
    sw $t4, 0x30($sp)
    sw $zero, 0x34($sp)
    lhu $t5, 0x10($s0)
    lui $t7, %hi(riders)
    sll $t6, $t5, 2
    subu $t6, $t6, $t5
    sll $t6, $t6, 5
    addu $t6, $t6, $t5
    sll $t6, $t6, 2
    subu $t6, $t6, $t5
    sll $t6, $t6, 2
    addiu $t7, $t7, %lo(riders)
    addu $v0, $t6, $t7
    lh $a1, 0x2EA($v0)
    lh $a2, 0x2EC($v0)
    jal TurnXY
     addiu $a0, $sp, 0x38
    addiu $a0, $sp, 0x38
    addiu $a1, $sp, 0x2C
    jal TurnPoint
     addiu $a2, $s0, 0x18
    lhu $t8, 0x10($s0)
    lui $t0, %hi(riders)
    sll $t9, $t8, 2
    subu $t9, $t9, $t8
    sll $t9, $t9, 5
    addu $t9, $t9, $t8
    sll $t9, $t9, 2
    subu $t9, $t9, $t8
    sll $t9, $t9, 2
    addiu $t0, $t0, %lo(riders)
    addu $v0, $t9, $t0
    lw $t2, 0x28($v0)
    lw $t1, 0x18($s0)
    lw $t4, 0x1C($s0)
    addu $t3, $t1, $t2
    sw $t3, 0x18($s0)
    lw $t5, 0x2C($v0)
    lw $t7, 0x20($s0)
    addu $t6, $t4, $t5
    sw $t6, 0x1C($s0)
    lw $t8, 0x30($v0)
    lui $a0, %hi(scene_draw_list_3)
    lui $a1, %hi(OverheadMarkDraw)
    addu $t9, $t7, $t8
    sw $t9, 0x20($s0)
    addiu $a1, $a1, %lo(OverheadMarkDraw)
    addiu $a0, $a0, %lo(scene_draw_list_3)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
4:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x58

# @routine 800545D0 OverheadMarkAwait
# WHAT IT DOES: Waits until the rider gets the mark.
# HOW: The step is set to -1, which the first frame makes 0.
# Entry: the mark. Exit: nothing.
.section .text.OverheadMarkAwait, "ax", @progbits
.globl OverheadMarkAwait
OverheadMarkAwait:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lhu $t6, 0x10($a0)
    lui $t8, %hi(riders)
    sll $t7, $t6, 2
    subu $t7, $t7, $t6
    sll $t7, $t7, 5
    addu $t7, $t7, $t6
    sll $t7, $t7, 2
    subu $t7, $t7, $t6
    sll $t7, $t7, 2
    addiu $t8, $t8, %lo(riders)
    addu $v0, $t7, $t8
    lw $t9, 0x2FC($v0)
    nop
    andi $t0, $t9, 0x2000
    bne $t0, $zero, 2f
     lw $ra, 0x14($sp)
    lbu $t1, 0x51A($v0)
    li $t2, 0xFF
    beq $t1, $zero, 1f
     lui $a1, %hi(OverheadMarkUpdate)
    sb $t2, 0x2E($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(OverheadMarkUpdate)
1:
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
