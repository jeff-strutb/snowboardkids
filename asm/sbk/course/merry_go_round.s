# A merry-go-round beside a course: half of its horses go up when the others
# go down.

.set noreorder
.set noat
.set nomacro

# @routine 80061088 MerryGoRoundDraw
# WHAT IT DOES: Draws the merry-go-round.
# HOW: Only when near the view. The two halves of its horses lie 8 units up and
#   swing 8 more against each other, 16 times in a turn of the whole.
# Entry: the merry-go-round. Exit: nothing.
.section .text.MerryGoRoundDraw, "ax", @progbits
.globl MerryGoRoundDraw
MerryGoRoundDraw:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0xD0
    sw $s0, 0x18($sp)
    move $s0, $a0
    beq $t6, $zero, 1f
     sw $ra, 0x1C($sp)
    li $t7, 0x1
    sb $t7, 0x32($a0)
1:
    jal ViewDrawsPoint
     addiu $a0, $s0, 0x18
    beq $v0, $zero, 4f
     lw $ra, 0x1C($sp)
    lbu $t8, 0x32($s0)
    addiu $a0, $sp, 0xAC
    beq $t8, $zero, 2f
     nop
    lh $a1, 0x30($s0)
    jal TurnY
     sb $zero, 0x32($s0)
    lw $t9, 0x18($s0)
    addiu $t8, $sp, 0xAC
    sw $t9, 0xC0($sp)
    lw $t6, 0x1C($s0)
    addiu $v0, $sp, 0x24
    sw $t6, 0xC4($sp)
    lw $t7, 0x20($s0)
    addiu $t6, $sp, 0x6C
    sw $t7, 0xC8($sp)
    lw $at, 0x0($t8)
    nop
    sw $at, 0x0($v0)
    lw $t7, 0x4($t8)
    nop
    sw $t7, 0x4($v0)
    lw $at, 0x8($t8)
    nop
    sw $at, 0x8($v0)
    lw $t7, 0xC($t8)
    nop
    sw $t7, 0xC($v0)
    lw $at, 0x10($t8)
    nop
    sw $at, 0x10($v0)
    lw $t7, 0x14($t8)
    nop
    sw $t7, 0x14($v0)
    lw $at, 0x18($t8)
    nop
    sw $at, 0x18($v0)
    lw $t7, 0x1C($t8)
    lw $at, 0x0($v0)
    sw $t7, 0x1C($v0)
    sw $at, 0x0($t6)
    lw $t7, 0x4($v0)
    addiu $t8, $sp, 0x8C
    sw $t7, 0x4($t6)
    lw $at, 0x8($v0)
    nop
    sw $at, 0x8($t6)
    lw $t7, 0xC($v0)
    nop
    sw $t7, 0xC($t6)
    lw $at, 0x10($v0)
    nop
    sw $at, 0x10($t6)
    lw $t7, 0x14($v0)
    nop
    sw $t7, 0x14($t6)
    lw $at, 0x18($v0)
    nop
    sw $at, 0x18($t6)
    lw $t7, 0x1C($v0)
    nop
    sw $t7, 0x1C($t6)
    lw $at, 0x0($v0)
    nop
    sw $at, 0x0($t8)
    lw $t7, 0x4($v0)
    nop
    sw $t7, 0x4($t8)
    lw $at, 0x8($v0)
    nop
    sw $at, 0x8($t8)
    lw $t7, 0xC($v0)
    nop
    sw $t7, 0xC($t8)
    lw $at, 0x10($v0)
    nop
    sw $at, 0x10($t8)
    lw $t7, 0x14($v0)
    nop
    sw $t7, 0x14($t8)
    lw $at, 0x18($v0)
    nop
    sw $at, 0x18($t8)
    lw $t7, 0x1C($v0)
    nop
    sw $t7, 0x1C($t8)
    lh $t6, 0x30($s0)
    nop
    sll $t9, $t6, 20
    jal Sine
     sra $a0, $t9, 16
    lw $t7, 0xA4($sp)
    sll $v1, $v0, 7
    lw $t8, 0x84($sp)
    subu $t6, $t7, $v1
    lui $a1, 0x8                         # 0x00080000
    addu $t9, $t6, $a1
    addu $t7, $t8, $v1
    addu $t6, $t7, $a1
    sw $t9, 0xA4($sp)
    sw $t6, 0x84($sp)
    jal MatrixMake
     addiu $a0, $sp, 0xAC
    sw $v0, 0x24($s0)
    jal MatrixMake
     addiu $a0, $sp, 0x8C
    sw $v0, 0x28($s0)
    jal MatrixMake
     addiu $a0, $sp, 0x6C
    sw $v0, 0x2C($s0)
2:
    lw $t9, 0x24($s0)
    nop
    beq $t9, $zero, 4f
     lw $ra, 0x1C($sp)
    lw $t8, 0x28($s0)
    nop
    beq $t8, $zero, 4f
     lw $ra, 0x1C($sp)
    lw $t7, 0x2C($s0)
    lui $a1, %hi(gfx_next)
    beq $t7, $zero, 3f
     addiu $a1, $a1, %lo(gfx_next)
    lw $v1, 0x0($a1)
    lui $t9, 0xE700                      # 0xE7000000
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a1)
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t7, 0xBC00                      # 0xBC000806
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a1)
    ori $t7, $t7, 0x806
    lui $a0, %hi(loaded_blocks+0x10)
    sw $t7, 0x0($v1)
    lh $a0, %lo(loaded_blocks+0x10)($a0)
    jal MemoryAddress
     sw $v1, 0x60($sp)
    lw $a2, 0x60($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($a2)
    lw $v1, 0x0($a1)
    lui $t9, 0xBC00                      # 0xBC000C06
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a1)
    ori $t9, $t9, 0xC06
    lui $a0, %hi(loaded_blocks+0x12)
    sw $t9, 0x0($v1)
    lh $a0, %lo(loaded_blocks+0x12)($a0)
    jal MemoryAddress
     sw $v1, 0x5C($sp)
    lw $t5, 0x5C($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($t5)
    lw $v1, 0x0($a1)
    lui $t3, 0x102                       # 0x01020040
    addiu $t8, $v1, 0x8
    ori $t3, $t3, 0x40
    sw $t8, 0x0($a1)
    sw $t3, 0x0($v1)
    lw $t7, 0x24($s0)
    lui $t9, 0x201                       # 0x02010000
    sw $t7, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t4, 0x600                       # 0x06000000
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a1)
    addiu $t9, $t9, -0x3E38
    sw $t9, 0x4($v1)
    sw $t4, 0x0($v1)
    lw $v1, 0x0($a1)
    lui $t9, 0x201                       # 0x02010000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a1)
    sw $t3, 0x0($v1)
    lw $t7, 0x28($s0)
    addiu $t9, $t9, -0x3960
    sw $t7, 0x4($v1)
    lw $v1, 0x0($a1)
    nop
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a1)
    sw $t9, 0x4($v1)
    sw $t4, 0x0($v1)
    lw $v1, 0x0($a1)
    lui $t9, 0x201                       # 0x02010000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a1)
    sw $t3, 0x0($v1)
    lw $t7, 0x2C($s0)
    addiu $t9, $t9, -0x3828
    sw $t7, 0x4($v1)
    lw $v1, 0x0($a1)
    nop
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a1)
    sw $t9, 0x4($v1)
    sw $t4, 0x0($v1)
3:
    lw $ra, 0x1C($sp)
4:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0xD0

# @routine 800613EC MerryGoRoundUpdate
# WHAT IT DOES: Turns the merry-go-round, in a pause too.
# HOW: 1024 frames for a full turn.
# Entry: the merry-go-round. Exit: nothing.
.section .text.MerryGoRoundUpdate, "ax", @progbits
.globl MerryGoRoundUpdate
MerryGoRoundUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $t6, 0x30($a0)
    move $a2, $a0
    addiu $t7, $t6, 0x4
    sh $t7, 0x30($a0)
    lui $a0, %hi(scene_draw_list_2)
    lui $a1, %hi(MerryGoRoundDraw)
    addiu $a1, $a1, %lo(MerryGoRoundDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(scene_draw_list_2)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80061428 MerryGoRoundInit
# WHAT IT DOES: Puts the merry-go-round in its place.
# HOW: From the table, by arg.
# Entry: the merry-go-round. Exit: nothing.
.section .text.MerryGoRoundInit, "ax", @progbits
.globl MerryGoRoundInit
MerryGoRoundInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lhu $t6, 0x10($a0)
    lui $t8, %hi(merry_go_round_places)
    sll $t7, $t6, 2
    subu $t7, $t7, $t6
    sll $t7, $t7, 2
    addiu $t8, $t8, %lo(merry_go_round_places)
    sh $zero, 0x30($a0)
    addu $t9, $t7, $t8
    lw $at, 0x0($t9)
    lui $a1, %hi(MerryGoRoundUpdate)
    sw $at, 0x18($a0)
    lw $t1, 0x4($t9)
    addiu $a1, $a1, %lo(MerryGoRoundUpdate)
    sw $t1, 0x1C($a0)
    lw $at, 0x8($t9)
    jal ObjectSetUpdate
     sw $at, 0x20($a0)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
