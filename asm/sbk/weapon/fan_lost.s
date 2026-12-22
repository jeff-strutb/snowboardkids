# A fan whose time is up: it comes off the board and drops away spinning.

.set noreorder
.set noat
.set nomacro

# @routine 8005F2DC LostFanDraw
# WHAT IT DOES: Draws the lost fan.
# HOW: Makes the body's and the blades' matrix once a frame, keeps them for the
#   other views, then a display list each.
# Entry: the fan. Exit: nothing.
.section .text.LostFanDraw, "ax", @progbits
.globl LostFanDraw
LostFanDraw:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0x50
    sw $s0, 0x18($sp)
    move $s0, $a0
    beq $t6, $zero, 1f
     sw $ra, 0x1C($sp)
    li $t7, 0x1
    sb $t7, 0x94($a0)
1:
    lbu $t8, 0x94($s0)
    addiu $a0, $s0, 0x40
    beq $t8, $zero, 2f
     nop
    jal MatrixMake
     sb $zero, 0x94($s0)
    sw $v0, 0x88($s0)
    jal MatrixMake
     addiu $a0, $s0, 0x60
    sw $v0, 0x8C($s0)
2:
    lw $t9, 0x88($s0)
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
    lui $a0, %hi(course_things_model_block)
    sw $t7, 0x0($v1)
    lh $a0, %lo(course_things_model_block)($a0)
    jal MemoryAddress
     sw $v1, 0x24($sp)
    lw $a2, 0x24($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($a2)
    lw $v1, 0x0($a1)
    lui $t9, 0xBC00                      # 0xBC000C06
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a1)
    ori $t9, $t9, 0xC06
    lui $a0, %hi(course_things_pictures_block)
    sw $t9, 0x0($v1)
    lh $a0, %lo(course_things_pictures_block)($a0)
    jal MemoryAddress
     sw $v1, 0x20($sp)
    lw $t1, 0x20($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($t1)
    lw $v1, 0x0($a1)
    lui $t2, 0x102                       # 0x01020040
    addiu $t4, $v1, 0x8
    ori $t2, $t2, 0x40
    sw $t4, 0x0($a1)
    sw $t2, 0x0($v1)
    lw $t5, 0x88($s0)
    lui $t7, 0x200                       # 0x02000000
    sw $t5, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t3, 0x600                       # 0x06000000
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a1)
    addiu $t7, $t7, 0x2208
    sw $t7, 0x4($v1)
    sw $t3, 0x0($v1)
    lw $v1, 0x0($a1)
    lui $t5, 0x200                       # 0x02000000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a1)
    sw $t2, 0x0($v1)
    lw $t9, 0x8C($s0)
    addiu $t5, $t5, 0x23A8
    sw $t9, 0x4($v1)
    lw $v1, 0x0($a1)
    nop
    addiu $t4, $v1, 0x8
    sw $t4, 0x0($a1)
    sw $t5, 0x4($v1)
    sw $t3, 0x0($v1)
3:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @routine 8005F448 LostFanFall
# WHAT IT DOES: Drops the lost fan for 15 frames, then is done.
# HOW: Its rise gets half a unit less each frame; the blades turn on even in a
#   pause. Not drawn while its rider's is_ghost is set.
# Entry: the fan. Exit: nothing.
.section .text.LostFanFall, "ax", @progbits
.globl LostFanFall
LostFanFall:
    addiu $sp, $sp, -0x50
    sw $ra, 0x14($sp)
    lh $t6, 0x84($a0)
    lui $t8, %hi(race_paused)
    addiu $t7, $t6, 0x240
    sh $t7, 0x84($a0)
    lbu $t8, %lo(race_paused)($t8)
    move $a3, $a0
    bne $t8, $zero, 1f
     li $at, -0x8000
    lw $v0, 0x3C($a0)
    lw $t9, 0x34($a0)
    addu $t1, $v0, $at
    addu $t0, $t9, $v0
    sw $t0, 0x34($a0)
    sw $t1, 0x3C($a0)
1:
    lw $t2, 0x30($a3)
    lw $t3, 0x34($a3)
    lw $t4, 0x38($a3)
    lh $a1, 0x84($a3)
    sw $t2, 0x54($a3)
    sw $t3, 0x58($a3)
    sw $t4, 0x5C($a3)
    sw $a3, 0x50($sp)
    jal TurnX
     addiu $a0, $sp, 0x30
    lw $a3, 0x50($sp)
    addiu $a0, $sp, 0x30
    lw $t5, 0x24($a3)
    addiu $a1, $a3, 0x40
    sw $t5, 0x44($sp)
    lw $t6, 0x28($a3)
    addiu $a2, $a3, 0x60
    sw $t6, 0x48($sp)
    lw $t7, 0x2C($a3)
    jal XformJoin
     sw $t7, 0x4C($sp)
    lw $a3, 0x50($sp)
    nop
    lh $t8, 0x92($a3)
    nop
    addiu $t9, $t8, -0x1
    sh $t9, 0x92($a3)
    lh $t0, 0x92($a3)
    nop
    bne $t0, $zero, 2f
     nop
    jal ObjectFree
     move $a0, $a3
    b 4f
     lw $ra, 0x14($sp)
2:
    lh $t1, 0x80($a3)
    lui $t3, %hi(riders+0x14)
    sll $t2, $t1, 2
    subu $t2, $t2, $t1
    sll $t2, $t2, 5
    addu $t2, $t2, $t1
    sll $t2, $t2, 2
    subu $t2, $t2, $t1
    sll $t2, $t2, 2
    addu $t3, $t3, $t2
    lb $t3, %lo(riders+0x14)($t3)
    lui $a0, %hi(scene_draw_list_2)
    bne $t3, $zero, 3f
     addiu $a0, $a0, %lo(scene_draw_list_2)
    lui $a1, %hi(LostFanDraw)
    addiu $a1, $a1, %lo(LostFanDraw)
    jal DrawQueueAdd
     move $a2, $a3
3:
    lw $ra, 0x14($sp)
4:
    addiu $sp, $sp, 0x50
    jr $ra
     nop

# @routine 8005F56C LostFanInit
# WHAT IT DOES: Sets a lost fan up and runs it for the first time.
# HOW: Four units a frame upwards to begin with.
# Entry: the fan. Exit: nothing.
.section .text.LostFanInit, "ax", @progbits
.globl LostFanInit
LostFanInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, 0x1
    lui $t7, 0xF                         # 0x000F0000
    lui $t8, 0x23                        # 0x00230000
    li $t9, 0xF
    lui $t0, 0x2                         # 0x00020000
    sh $t6, 0x90($a0)
    sw $t7, 0x24($a0)
    sw $t8, 0x28($a0)
    sw $zero, 0x2C($a0)
    sh $t9, 0x92($a0)
    sw $t0, 0x3C($a0)
    jal LostFanFall
     sw $a0, 0x18($sp)
    lw $a0, 0x18($sp)
    lui $a1, %hi(LostFanFall)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(LostFanFall)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8005F5C8 LostFanMake
# WHAT IT DOES: Makes the fan on a rider's board come off.
# HOW: An object with the place, turn and spin the fan has on the board.
# Entry: the rider. Exit: nothing.
.section .text.LostFanMake, "ax", @progbits
.globl LostFanMake
LostFanMake:
    addiu $sp, $sp, -0x18
    move $a3, $a0
    sw $ra, 0x14($sp)
    lui $a0, %hi(LostFanInit)
    addiu $a0, $a0, %lo(LostFanInit)
    sw $a3, 0x18($sp)
    move $a1, $zero
    jal ObjectMakeRaw
     li $a2, 0x62
    lw $a3, 0x18($sp)
    beq $v0, $zero, 1f
     lw $ra, 0x14($sp)
    lhu $t6, 0x0($a3)
    nop
    sh $t6, 0x80($v0)
    lw $at, 0x5A8($a3)
    nop
    sw $at, 0x30($v0)
    lw $t8, 0x5AC($a3)
    nop
    sw $t8, 0x34($v0)
    lw $at, 0x5B0($a3)
    nop
    sw $at, 0x38($v0)
    lw $at, 0x5B4($a3)
    nop
    sw $at, 0x40($v0)
    lw $t0, 0x5B8($a3)
    nop
    sw $t0, 0x44($v0)
    lw $at, 0x5BC($a3)
    nop
    sw $at, 0x48($v0)
    lw $t0, 0x5C0($a3)
    nop
    sw $t0, 0x4C($v0)
    lw $at, 0x5C4($a3)
    nop
    sw $at, 0x50($v0)
    lw $t0, 0x5C8($a3)
    nop
    sw $t0, 0x54($v0)
    lw $at, 0x5CC($a3)
    nop
    sw $at, 0x58($v0)
    lw $t0, 0x5D0($a3)
    nop
    sw $t0, 0x5C($v0)
    lh $t1, 0x5F6($a3)
    nop
    sh $t1, 0x84($v0)
    lw $ra, 0x14($sp)
1:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
