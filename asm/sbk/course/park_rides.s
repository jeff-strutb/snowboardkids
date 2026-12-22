# Two fairground rides beside a course: a wheel on its stand, and a disc that
# spins and tips on a pole.

.set noreorder
.set noat
.set nomacro

# @routine 80062F6C BigWheelDraw
# WHAT IT DOES: Draws the wheel and its stand, when near the view.
# HOW: The stand faces its way; the wheel's hub goes by the table and turns
#   about its axle.
# Entry: the wheel. Exit: nothing.
.section .text.BigWheelDraw, "ax", @progbits
.globl BigWheelDraw
BigWheelDraw:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0x70
    sw $s0, 0x18($sp)
    move $s0, $a0
    beq $t6, $zero, 1f
     sw $ra, 0x1C($sp)
    li $t7, 0x1
    sb $t7, 0x30($a0)
1:
    jal ViewDrawsPoint
     addiu $a0, $s0, 0x18
    beq $v0, $zero, 4f
     lw $ra, 0x1C($sp)
    lbu $t8, 0x30($s0)
    addiu $a0, $sp, 0x4C
    beq $t8, $zero, 2f
     nop
    lh $a1, 0x2C($s0)
    jal TurnY
     sb $zero, 0x30($s0)
    lw $t9, 0x18($s0)
    addiu $a0, $sp, 0x4C
    sw $t9, 0x60($sp)
    lw $t4, 0x1C($s0)
    nop
    sw $t4, 0x64($sp)
    lw $t5, 0x20($s0)
    jal MatrixMake
     sw $t5, 0x68($sp)
    lui $a1, %hi(big_wheel_hub)
    sw $v0, 0x24($s0)
    addiu $a1, $a1, %lo(big_wheel_hub)
    addiu $a0, $sp, 0x4C
    jal TurnPoint
     addiu $a2, $sp, 0x40
    lw $t6, 0x60($sp)
    lw $t7, 0x40($sp)
    lw $t9, 0x64($sp)
    addu $t8, $t6, $t7
    lw $t4, 0x44($sp)
    lw $t7, 0x48($sp)
    lw $t6, 0x68($sp)
    sw $t8, 0x60($sp)
    addu $t5, $t9, $t4
    addu $t8, $t6, $t7
    sw $t5, 0x64($sp)
    sw $t8, 0x68($sp)
    lh $a2, 0x2E($s0)
    lh $a1, 0x2C($s0)
    jal TurnZY
     addiu $a0, $sp, 0x4C
    jal MatrixMake
     addiu $a0, $sp, 0x4C
    sw $v0, 0x28($s0)
2:
    lw $t9, 0x28($s0)
    lui $a1, %hi(gfx_next)
    beq $t9, $zero, 3f
     addiu $a1, $a1, %lo(gfx_next)
    lw $v1, 0x0($a1)
    lui $t5, 0xE700                      # 0xE7000000
    addiu $t4, $v1, 0x8
    sw $t4, 0x0($a1)
    sw $t5, 0x0($v1)
    sw $zero, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t7, 0xBC00                      # 0xBC000806
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a1)
    ori $t7, $t7, 0x806
    lui $a0, %hi(loaded_blocks+0x10)
    sw $t7, 0x0($v1)
    lh $a0, %lo(loaded_blocks+0x10)($a0)
    jal MemoryAddress
     sw $v1, 0x38($sp)
    lw $a2, 0x38($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($a2)
    lw $v1, 0x0($a1)
    lui $t9, 0xBC00                      # 0xBC000C06
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a1)
    ori $t9, $t9, 0xC06
    lui $a0, %hi(loaded_blocks+0x12)
    sw $t9, 0x0($v1)
    lh $a0, %lo(loaded_blocks+0x12)($a0)
    jal MemoryAddress
     sw $v1, 0x34($sp)
    lw $t1, 0x34($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($t1)
    lw $v1, 0x0($a1)
    lui $t2, 0x102                       # 0x01020040
    addiu $t4, $v1, 0x8
    ori $t2, $t2, 0x40
    sw $t4, 0x0($a1)
    sw $t2, 0x0($v1)
    lw $t5, 0x24($s0)
    lui $t7, 0x201                       # 0x02010000
    sw $t5, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t3, 0x600                       # 0x06000000
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a1)
    addiu $t7, $t7, -0x31B8
    sw $t7, 0x4($v1)
    sw $t3, 0x0($v1)
    lw $v1, 0x0($a1)
    lui $t5, 0x201                       # 0x02010000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a1)
    sw $t2, 0x0($v1)
    lw $t9, 0x28($s0)
    addiu $t5, $t5, -0x33E0
    sw $t9, 0x4($v1)
    lw $v1, 0x0($a1)
    nop
    addiu $t4, $v1, 0x8
    sw $t4, 0x0($a1)
    sw $t5, 0x4($v1)
    sw $t3, 0x0($v1)
3:
    lw $ra, 0x1C($sp)
4:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x70

# @routine 80063164 BigWheelUpdate
# WHAT IT DOES: Turns the wheel.
# HOW: 512 frames for a full turn.
# Entry: the wheel. Exit: nothing.
.section .text.BigWheelUpdate, "ax", @progbits
.globl BigWheelUpdate
BigWheelUpdate:
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    bne $t6, $zero, 1f
     move $a2, $a0
    lh $t7, 0x2E($a0)
    nop
    addiu $t8, $t7, 0x8
    sh $t8, 0x2E($a0)
1:
    lui $a0, %hi(scene_draw_list_3)
    lui $a1, %hi(BigWheelDraw)
    addiu $a1, $a1, %lo(BigWheelDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(scene_draw_list_3)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800631B0 BigWheelInit
# WHAT IT DOES: Puts the wheel in its place.
# HOW: Place and facing from two tables, by arg.
# Entry: the wheel. Exit: nothing.
.section .text.BigWheelInit, "ax", @progbits
.globl BigWheelInit
BigWheelInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lhu $t6, 0x10($a0)
    lui $t8, %hi(big_wheel_places)
    sll $t7, $t6, 2
    subu $t7, $t7, $t6
    sll $t7, $t7, 2
    addiu $t8, $t8, %lo(big_wheel_places)
    addu $t9, $t7, $t8
    lw $at, 0x0($t9)
    lhu $t3, 0x10($a0)
    sw $at, 0x18($a0)
    lw $t2, 0x4($t9)
    lui $t5, %hi(big_wheel_facings)
    sw $t2, 0x1C($a0)
    lw $at, 0x8($t9)
    sll $t4, $t3, 1
    addu $t5, $t5, $t4
    sw $at, 0x20($a0)
    lh $t5, %lo(big_wheel_facings)($t5)
    lui $a1, %hi(BigWheelUpdate)
    addiu $a1, $a1, %lo(BigWheelUpdate)
    jal ObjectSetUpdate
     sh $t5, 0x2C($a0)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80063220 TippingDiscDraw
# WHAT IT DOES: Draws the disc and its pole, when near the view.
# HOW: The disc lies 256 units up; it spins, and tips by two sines of different
#   speed.
# Entry: the disc. Exit: nothing.
.section .text.TippingDiscDraw, "ax", @progbits
.globl TippingDiscDraw
TippingDiscDraw:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0x70
    sw $s0, 0x18($sp)
    move $s0, $a0
    beq $t6, $zero, 1f
     sw $ra, 0x1C($sp)
    li $t7, 0x1
    sb $t7, 0x34($a0)
1:
    jal ViewDrawsPoint
     addiu $a0, $s0, 0x18
    beq $v0, $zero, 4f
     lw $ra, 0x1C($sp)
    lbu $t8, 0x34($s0)
    addiu $a0, $sp, 0x4C
    beq $t8, $zero, 2f
     nop
    lh $a1, 0x2C($s0)
    jal TurnY
     sb $zero, 0x34($s0)
    lw $t9, 0x18($s0)
    addiu $a0, $sp, 0x4C
    sw $t9, 0x60($sp)
    lw $t4, 0x1C($s0)
    nop
    sw $t4, 0x64($sp)
    lw $t5, 0x20($s0)
    jal MatrixMake
     sw $t5, 0x68($sp)
    sw $v0, 0x24($s0)
    lw $t6, 0x64($sp)
    lui $at, 0x100                       # 0x01000000
    addu $t7, $t6, $at
    sw $t7, 0x64($sp)
    lh $a0, 0x30($s0)
    jal Sine
     nop
    sra $t8, $v0, 5
    sh $t8, 0x3E($sp)
    lh $a0, 0x32($s0)
    jal Sine
     nop
    sra $a3, $v0, 5
    sll $t9, $a3, 16
    lh $a1, 0x3E($sp)
    lh $a2, 0x2E($s0)
    sra $a3, $t9, 16
    jal TurnYZX
     addiu $a0, $sp, 0x4C
    jal MatrixMake
     addiu $a0, $sp, 0x4C
    sw $v0, 0x28($s0)
2:
    lw $t5, 0x28($s0)
    lui $a1, %hi(gfx_next)
    beq $t5, $zero, 3f
     addiu $a1, $a1, %lo(gfx_next)
    lw $v1, 0x0($a1)
    lui $t7, 0xE700                      # 0xE7000000
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a1)
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t9, 0xBC00                      # 0xBC000806
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a1)
    ori $t9, $t9, 0x806
    lui $a0, %hi(loaded_blocks+0x10)
    sw $t9, 0x0($v1)
    lh $a0, %lo(loaded_blocks+0x10)($a0)
    jal MemoryAddress
     sw $v1, 0x34($sp)
    lw $a2, 0x34($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($a2)
    lw $v1, 0x0($a1)
    lui $t5, 0xBC00                      # 0xBC000C06
    addiu $t4, $v1, 0x8
    sw $t4, 0x0($a1)
    ori $t5, $t5, 0xC06
    lui $a0, %hi(loaded_blocks+0x12)
    sw $t5, 0x0($v1)
    lh $a0, %lo(loaded_blocks+0x12)($a0)
    jal MemoryAddress
     sw $v1, 0x30($sp)
    lw $t1, 0x30($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($t1)
    lw $v1, 0x0($a1)
    lui $t2, 0x102                       # 0x01020040
    addiu $t6, $v1, 0x8
    ori $t2, $t2, 0x40
    sw $t6, 0x0($a1)
    sw $t2, 0x0($v1)
    lw $t7, 0x24($s0)
    lui $t9, 0x201                       # 0x02010000
    sw $t7, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t3, 0x600                       # 0x06000000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a1)
    addiu $t9, $t9, -0x2C58
    sw $t9, 0x4($v1)
    sw $t3, 0x0($v1)
    lw $v1, 0x0($a1)
    lui $t7, 0x201                       # 0x02010000
    addiu $t4, $v1, 0x8
    sw $t4, 0x0($a1)
    sw $t2, 0x0($v1)
    lw $t5, 0x28($s0)
    addiu $t7, $t7, -0x3050
    sw $t5, 0x4($v1)
    lw $v1, 0x0($a1)
    nop
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a1)
    sw $t7, 0x4($v1)
    sw $t3, 0x0($v1)
3:
    lw $ra, 0x1C($sp)
4:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x70

# @routine 80063410 TippingDiscUpdate
# WHAT IT DOES: Spins and tips the disc.
# HOW: Moves its angle and its two waves on.
# Entry: the disc. Exit: nothing.
.section .text.TippingDiscUpdate, "ax", @progbits
.globl TippingDiscUpdate
TippingDiscUpdate:
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    bne $t6, $zero, 1f
     move $a2, $a0
    lh $t7, 0x2E($a0)
    lh $t9, 0x30($a0)
    lh $t1, 0x32($a0)
    addiu $t8, $t7, 0x60
    addiu $t0, $t9, 0x10
    addiu $t2, $t1, 0x4
    sh $t8, 0x2E($a0)
    sh $t0, 0x30($a0)
    sh $t2, 0x32($a0)
1:
    lui $a0, %hi(scene_draw_list_3)
    lui $a1, %hi(TippingDiscDraw)
    addiu $a1, $a1, %lo(TippingDiscDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(scene_draw_list_3)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80063470 TippingDiscInit
# WHAT IT DOES: Puts the disc in its place.
# HOW: From the table, by arg.
# Entry: the disc. Exit: nothing.
.section .text.TippingDiscInit, "ax", @progbits
.globl TippingDiscInit
TippingDiscInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lhu $t6, 0x10($a0)
    lui $t8, %hi(tipping_disc_places)
    sll $t7, $t6, 2
    subu $t7, $t7, $t6
    sll $t7, $t7, 2
    addiu $t8, $t8, %lo(tipping_disc_places)
    addu $t9, $t7, $t8
    lw $at, 0x0($t9)
    lui $a1, %hi(TippingDiscUpdate)
    sw $at, 0x18($a0)
    lw $t2, 0x4($t9)
    addiu $a1, $a1, %lo(TippingDiscUpdate)
    sw $t2, 0x1C($a0)
    lw $at, 0x8($t9)
    jal ObjectSetUpdate
     sw $at, 0x20($a0)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
