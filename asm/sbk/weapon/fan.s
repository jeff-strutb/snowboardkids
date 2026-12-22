# The fan: it hangs behind a rider for four seconds and pushes him on.

.set noreorder
.set noat
.set nomacro

# @routine 800837D0 FanDraw
# WHAT IT DOES: Draws a fan: the frame, then the blades.
# HOW: The matrices are made once a frame, by the first view that draws it.
# Entry: the fan. Exit: nothing.
.section .text.FanDraw, "ax", @progbits
.globl FanDraw
FanDraw:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0x30
    sw $s0, 0x18($sp)
    move $s0, $a0
    beq $t6, $zero, 1f
     sw $ra, 0x1C($sp)
    li $t7, 0x1
    sb $t7, 0x76($a0)
1:
    lbu $t8, 0x76($s0)
    addiu $a0, $s0, 0x28
    beq $t8, $zero, 2f
     nop
    jal MatrixMake
     sb $zero, 0x76($s0)
    sw $v0, 0x6C($s0)
    jal MatrixMake
     addiu $a0, $s0, 0x48
    sw $v0, 0x70($s0)
2:
    lw $t9, 0x6C($s0)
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
    lw $t5, 0x6C($s0)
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
    lw $t9, 0x70($s0)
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
     addiu $sp, $sp, 0x30

# @routine 8008393C FanStep
# WHAT IT DOES: Runs a rider's fan: it grows, runs for its time, and goes.
# HOW: Placed each frame from the rider's body and spun. It ends when fan_time has
#   counted down, or at once in the states that flags 0x3040 mark. The state is
#   cleared before LostFanMake is told.
# Entry: the rider. Exit: nothing.
.section .text.FanStep, "ax", @progbits
.globl FanStep
FanStep:
    addiu $sp, $sp, -0x58
    sw $ra, 0x1C($sp)
    sw $s1, 0x18($sp)
    sw $s0, 0x14($sp)
    lh $v0, 0x58C($a0)
    move $s1, $a0
    beq $v0, $zero, 17f
     li $at, 0x1
    beq $v0, $at, 1f
     addiu $s0, $s1, 0x58C
    li $at, 0x2
    beq $v0, $at, 13f
     addiu $s0, $s1, 0x58C
    b 18f
     lw $ra, 0x1C($sp)
1:
    lh $t6, 0x6A($s0)
    addiu $a0, $s1, 0x94
    addiu $t7, $t6, 0x240
    sh $t7, 0x6A($s0)
    sw $a0, 0x28($sp)
    addiu $a1, $s0, 0x4
    jal TurnPoint
     addiu $a2, $s0, 0x1C
    lw $t8, 0x1C($s0)
    lw $t9, 0xA8($s1)
    lw $t1, 0x20($s0)
    addu $t0, $t8, $t9
    sw $t0, 0x1C($s0)
    lw $t2, 0xAC($s1)
    lw $t4, 0x24($s0)
    addu $t3, $t1, $t2
    sw $t3, 0x20($s0)
    lw $t5, 0xB0($s1)
    lh $a1, 0x68($s0)
    addu $t6, $t4, $t5
    sw $t6, 0x24($s0)
    jal TurnY
     addiu $a0, $sp, 0x34
    lw $a1, 0x28($sp)
    addiu $a2, $s0, 0x28
    sw $a2, 0x24($sp)
    jal TurnJoin
     addiu $a0, $sp, 0x34
    lh $v0, 0x74($s0)
    lh $t0, 0x28($s0)
    lh $t3, 0x2A($s0)
    multu $t0, $v0
    lh $t6, 0x2C($s0)
    lw $t7, 0x1C($s0)
    lw $t9, 0x24($s0)
    sw $t7, 0x3C($s0)
    sw $t9, 0x44($s0)
    lh $t9, 0x2E($s0)
    lw $t8, 0x20($s0)
    lh $a1, 0x6A($s0)
    sw $t8, 0x40($s0)
    addiu $a0, $sp, 0x34
    mflo $t1
    bgez $t1, 2f
     sra $t2, $t1, 4
    addiu $at, $t1, 0xF
    sra $t2, $at, 4
2:
    multu $t3, $v0
    sh $t2, 0x28($s0)
    lh $t2, 0x30($s0)
    mflo $t4
    bgez $t4, 3f
     sra $t5, $t4, 4
    addiu $at, $t4, 0xF
    sra $t5, $at, 4
3:
    multu $t6, $v0
    sh $t5, 0x2A($s0)
    lh $t5, 0x32($s0)
    mflo $t7
    bgez $t7, 4f
     sra $t8, $t7, 4
    addiu $at, $t7, 0xF
    sra $t8, $at, 4
4:
    multu $t9, $v0
    sh $t8, 0x2C($s0)
    lh $t8, 0x34($s0)
    mflo $t0
    bgez $t0, 5f
     sra $t1, $t0, 4
    addiu $at, $t0, 0xF
    sra $t1, $at, 4
5:
    multu $t2, $v0
    sh $t1, 0x2E($s0)
    lh $t1, 0x36($s0)
    mflo $t3
    bgez $t3, 6f
     sra $t4, $t3, 4
    addiu $at, $t3, 0xF
    sra $t4, $at, 4
6:
    multu $t5, $v0
    sh $t4, 0x30($s0)
    lh $t4, 0x38($s0)
    mflo $t6
    bgez $t6, 7f
     sra $t7, $t6, 4
    addiu $at, $t6, 0xF
    sra $t7, $at, 4
7:
    multu $t8, $v0
    sh $t7, 0x32($s0)
    mflo $t9
    bgez $t9, 8f
     sra $t0, $t9, 4
    addiu $at, $t9, 0xF
    sra $t0, $at, 4
8:
    multu $t1, $v0
    sh $t0, 0x34($s0)
    mflo $t2
    bgez $t2, 9f
     sra $t3, $t2, 4
    addiu $at, $t2, 0xF
    sra $t3, $at, 4
9:
    multu $t4, $v0
    sh $t3, 0x36($s0)
    mflo $t5
    bgez $t5, 10f
     sra $t6, $t5, 4
    addiu $at, $t5, 0xF
    sra $t6, $at, 4
10:
    jal TurnX
     sh $t6, 0x38($s0)
    lw $t7, 0x10($s0)
    lw $a1, 0x24($sp)
    sw $t7, 0x48($sp)
    lw $t8, 0x14($s0)
    addiu $a0, $sp, 0x34
    sw $t8, 0x4C($sp)
    lw $t9, 0x18($s0)
    addiu $a2, $s0, 0x48
    jal XformJoin
     sw $t9, 0x50($sp)
    lui $t0, %hi(race_paused)
    lbu $t0, %lo(race_paused)($t0)
    li $t4, 0x2
    bne $t0, $zero, 11f
     lui $a0, %hi(scene_draw_list_3)
    lh $t1, 0x74($s0)
    nop
    addiu $t2, $t1, 0x1
    sh $t2, 0x74($s0)
11:
    lh $t3, 0x74($s0)
    li $at, 0x10
    bne $t3, $at, 12f
     addiu $a0, $a0, %lo(scene_draw_list_3)
    sh $t4, 0x0($s0)
12:
    lb $t5, 0x14($s1)
    lui $a1, %hi(FanDraw)
    bne $t5, $zero, 17f
     addiu $a1, $a1, %lo(FanDraw)
    jal DrawQueueAdd
     move $a2, $s0
    b 18f
     lw $ra, 0x1C($sp)
13:
    lh $t6, 0x6A($s0)
    addiu $a0, $s1, 0x94
    addiu $t7, $t6, 0x240
    sh $t7, 0x6A($s0)
    sw $a0, 0x28($sp)
    addiu $a1, $s0, 0x4
    jal TurnPoint
     addiu $a2, $s0, 0x1C
    lw $t8, 0x1C($s0)
    lw $t9, 0xA8($s1)
    lw $t1, 0x20($s0)
    addu $t0, $t8, $t9
    sw $t0, 0x1C($s0)
    lw $t2, 0xAC($s1)
    lw $t4, 0x24($s0)
    addu $t3, $t1, $t2
    sw $t3, 0x20($s0)
    lw $t5, 0xB0($s1)
    lh $a1, 0x68($s0)
    addu $t6, $t4, $t5
    sw $t6, 0x24($s0)
    jal TurnY
     addiu $a0, $sp, 0x34
    lw $a1, 0x28($sp)
    addiu $a2, $s0, 0x28
    sw $a2, 0x24($sp)
    jal TurnJoin
     addiu $a0, $sp, 0x34
    lw $t7, 0x1C($s0)
    lw $t8, 0x20($s0)
    lw $t9, 0x24($s0)
    lh $a1, 0x6A($s0)
    addiu $a0, $sp, 0x34
    sw $t7, 0x3C($s0)
    sw $t8, 0x40($s0)
    jal TurnX
     sw $t9, 0x44($s0)
    lw $t0, 0x10($s0)
    lw $a1, 0x24($sp)
    sw $t0, 0x48($sp)
    lw $t1, 0x14($s0)
    addiu $a0, $sp, 0x34
    sw $t1, 0x4C($sp)
    lw $t2, 0x18($s0)
    addiu $a2, $s0, 0x48
    jal XformJoin
     sw $t2, 0x50($sp)
    lw $t3, 0x2FC($s1)
    lui $t5, %hi(race_paused)
    andi $t4, $t3, 0x3040
    beq $t4, $zero, 14f
     move $a0, $s1
    sh $zero, 0x2DA($s1)
14:
    lbu $t5, %lo(race_paused)($t5)
    nop
    bne $t5, $zero, 15f
     nop
    lh $v0, 0x2DA($s1)
    nop
    beq $v0, $zero, 15f
     addiu $t6, $v0, -0x1
    sh $t6, 0x2DA($s1)
15:
    lh $t7, 0x2DA($s1)
    nop
    bne $t7, $zero, 16f
     nop
    jal LostFanMake
     sh $zero, 0x0($s0)
    b 18f
     lw $ra, 0x1C($sp)
16:
    lb $t8, 0x14($s1)
    lui $a0, %hi(scene_draw_list_3)
    bne $t8, $zero, 17f
     addiu $a0, $a0, %lo(scene_draw_list_3)
    lui $a1, %hi(FanDraw)
    addiu $a1, $a1, %lo(FanDraw)
    jal DrawQueueAdd
     move $a2, $s0
17:
    lw $ra, 0x1C($sp)
18:
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x58

# @routine 80083CFC FanGive
# WHAT IT DOES: Gives a rider a fan.
# HOW: Hangs it on the side away from where he rides, which flag 0x400 tells,
#   smallest size, for FAN_TIME frames.
# Entry: the rider. Exit: nothing; fan_side says which side.
.section .text.FanGive, "ax", @progbits
.globl FanGive
FanGive:
    lw $t7, 0x2FC($a0)
    li $t6, 0xF0
    andi $t8, $t7, 0x400
    beq $t8, $zero, 1f
     sh $t6, 0x2DA($a0)
    addiu $v0, $a0, 0x58C
    lui $t9, 0x30                        # 0x00300000
    sw $t9, 0x4($v0)
    sw $zero, 0x8($v0)
    sw $zero, 0xC($v0)
    sh $zero, 0x68($v0)
    li $t0, 0x1
    b 2f
     sb $t0, 0x2DC($a0)
1:
    addiu $v0, $a0, 0x58C
    lui $t1, 0xFFD0                      # 0xFFD00000
    li $t2, 0x800
    sw $t1, 0x4($v0)
    sw $zero, 0x8($v0)
    sw $zero, 0xC($v0)
    sh $t2, 0x68($v0)
    sb $zero, 0x2DC($a0)
2:
    li $v1, 0x1
    lui $t3, 0xF                         # 0x000F0000
    lui $t4, 0x23                        # 0x00230000
    sh $zero, 0x6A($v0)
    sw $t3, 0x10($v0)
    sw $t4, 0x14($v0)
    sw $zero, 0x18($v0)
    sh $v1, 0x74($v0)
    jr $ra
     sh $v1, 0x0($v0)
