# A thing that stands spinning on a course, throws back whoever touches it and
# swells while it does.

.set noreorder
.set noat
.set nomacro

# @routine 80062AF0 BumperDraw
# WHAT IT DOES: Draws the bumper, when it is near the view.
# HOW: Its turn with the two level axes scaled, so that it swells sideways only.
# Entry: the bumper. Exit: nothing.
.section .text.BumperDraw, "ax", @progbits
.globl BumperDraw
BumperDraw:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0x58
    sw $s0, 0x18($sp)
    move $s0, $a0
    beq $t6, $zero, 1f
     sw $ra, 0x1C($sp)
    li $t7, 0x1
    sb $t7, 0x30($a0)
1:
    jal ViewDrawsPoint
     addiu $a0, $s0, 0x18
    beq $v0, $zero, 10f
     lw $ra, 0x1C($sp)
    lbu $t8, 0x30($s0)
    addiu $a0, $sp, 0x34
    beq $t8, $zero, 8f
     nop
    lh $a1, 0x2C($s0)
    jal TurnY
     sb $zero, 0x30($s0)
    lh $t9, 0x34($sp)
    lh $t0, 0x24($s0)
    lh $t3, 0x3A($sp)
    multu $t9, $t0
    lh $t7, 0x40($sp)
    addiu $a0, $sp, 0x34
    mflo $t1
    bgez $t1, 2f
     sra $t2, $t1, 12
    addiu $at, $t1, 0xFFF
    sra $t2, $at, 12
2:
    sh $t2, 0x34($sp)
    lh $t4, 0x24($s0)
    lh $t1, 0x38($sp)
    multu $t3, $t4
    mflo $t5
    bgez $t5, 3f
     sra $t6, $t5, 12
    addiu $at, $t5, 0xFFF
    sra $t6, $at, 12
3:
    sh $t6, 0x3A($sp)
    lh $t8, 0x24($s0)
    lh $t5, 0x3E($sp)
    multu $t7, $t8
    mflo $t9
    bgez $t9, 4f
     sra $t0, $t9, 12
    addiu $at, $t9, 0xFFF
    sra $t0, $at, 12
4:
    sh $t0, 0x40($sp)
    lh $t2, 0x24($s0)
    lh $t9, 0x44($sp)
    multu $t1, $t2
    mflo $t3
    bgez $t3, 5f
     sra $t4, $t3, 12
    addiu $at, $t3, 0xFFF
    sra $t4, $at, 12
5:
    sh $t4, 0x38($sp)
    lh $t6, 0x24($s0)
    nop
    multu $t5, $t6
    mflo $t7
    bgez $t7, 6f
     sra $t8, $t7, 12
    addiu $at, $t7, 0xFFF
    sra $t8, $at, 12
6:
    sh $t8, 0x3E($sp)
    lh $t0, 0x24($s0)
    nop
    multu $t9, $t0
    mflo $t1
    bgez $t1, 7f
     sra $t2, $t1, 12
    addiu $at, $t1, 0xFFF
    sra $t2, $at, 12
7:
    sh $t2, 0x44($sp)
    lw $t3, 0x18($s0)
    nop
    sw $t3, 0x48($sp)
    lw $t4, 0x1C($s0)
    nop
    sw $t4, 0x4C($sp)
    lw $t5, 0x20($s0)
    jal MatrixMake
     sw $t5, 0x50($sp)
    sw $v0, 0x28($s0)
8:
    lw $t6, 0x28($s0)
    lui $a1, %hi(gfx_next)
    beq $t6, $zero, 9f
     addiu $a1, $a1, %lo(gfx_next)
    lw $v1, 0x0($a1)
    lui $t8, 0xE700                      # 0xE7000000
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t0, 0xBC00                      # 0xBC000806
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a1)
    ori $t0, $t0, 0x806
    lui $a0, %hi(loaded_blocks+0x10)
    sw $t0, 0x0($v1)
    lh $a0, %lo(loaded_blocks+0x10)($a0)
    jal MemoryAddress
     sw $v1, 0x2C($sp)
    lw $a2, 0x2C($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($a2)
    lw $v1, 0x0($a1)
    lui $t2, 0xBC00                      # 0xBC000C06
    addiu $t1, $v1, 0x8
    sw $t1, 0x0($a1)
    ori $t2, $t2, 0xC06
    lui $a0, %hi(loaded_blocks+0x12)
    sw $t2, 0x0($v1)
    lh $a0, %lo(loaded_blocks+0x12)($a0)
    jal MemoryAddress
     sw $v1, 0x28($sp)
    lw $a3, 0x28($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($a3)
    lw $v1, 0x0($a1)
    lui $t4, 0x102                       # 0x01020040
    addiu $t3, $v1, 0x8
    sw $t3, 0x0($a1)
    ori $t4, $t4, 0x40
    sw $t4, 0x0($v1)
    lw $t5, 0x28($s0)
    lui $t8, 0x201                       # 0x02010000
    sw $t5, 0x4($v1)
    lw $v1, 0x0($a1)
    addiu $t8, $t8, -0x36F0
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a1)
    lui $t7, 0x600                       # 0x06000000
    sw $t7, 0x0($v1)
    sw $t8, 0x4($v1)
9:
    lw $ra, 0x1C($sp)
10:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x58

# @routine 80062D34 BumperUpdate
# WHAT IT DOES: Spins the bumper and bumps the riders.
# HOW: Only when near a view. A rider within 32 units, 15 high, makes it swell to
#   half as much again, sounds, and is thrown out to 44. It shrinks back over
#   eight frames.
# Entry: the bumper. Exit: nothing.
.section .text.BumperUpdate, "ax", @progbits
.globl BumperUpdate
BumperUpdate:
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    addiu $sp, $sp, -0x20
    sw $s0, 0x14($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    bne $t6, $zero, 5f
     sw $s1, 0x18($sp)
    addiu $s1, $a0, 0x18
    jal ViewAnyNear
     move $a0, $s1
    beq $v0, $zero, 5f
     move $a0, $s1
    lh $t7, 0x2C($s0)
    lh $t8, 0x2E($s0)
    lui $a1, 0x20                        # 0x00200000
    addu $t9, $t7, $t8
    sh $t9, 0x2C($s0)
    lui $a2, 0xF                         # 0x000F0000
    jal TouchTestRider
     move $a3, $zero
    beq $v0, $zero, 1f
     li $t0, 0x1800
    sh $t0, 0x24($s0)
    li $a0, 0x67
    move $a1, $s1
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    move $a0, $s1
    lui $a1, 0x2C                        # 0x002C0000
    lui $a2, 0xF                         # 0x000F0000
    jal TouchPushRiderOnly
     move $a3, $zero
1:
    move $a0, $s1
    lui $a1, 0x20                        # 0x00200000
    lui $a2, 0xF                         # 0x000F0000
    jal TouchTestRider
     li $a3, 0x1
    beq $v0, $zero, 2f
     li $t1, 0x1800
    sh $t1, 0x24($s0)
    li $a0, 0x67
    move $a1, $s1
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    move $a0, $s1
    lui $a1, 0x2C                        # 0x002C0000
    lui $a2, 0xF                         # 0x000F0000
    jal TouchPushRiderOnly
     li $a3, 0x1
2:
    move $a0, $s1
    lui $a1, 0x20                        # 0x00200000
    lui $a2, 0xF                         # 0x000F0000
    jal TouchTestRider
     li $a3, 0x2
    beq $v0, $zero, 3f
     li $t2, 0x1800
    sh $t2, 0x24($s0)
    li $a0, 0x67
    move $a1, $s1
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    move $a0, $s1
    lui $a1, 0x2C                        # 0x002C0000
    lui $a2, 0xF                         # 0x000F0000
    jal TouchPushRiderOnly
     li $a3, 0x2
3:
    move $a0, $s1
    lui $a1, 0x20                        # 0x00200000
    lui $a2, 0xF                         # 0x000F0000
    jal TouchTestRider
     li $a3, 0x3
    beq $v0, $zero, 4f
     li $t3, 0x1800
    sh $t3, 0x24($s0)
    li $a0, 0x67
    move $a1, $s1
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    move $a0, $s1
    lui $a1, 0x2C                        # 0x002C0000
    lui $a2, 0xF                         # 0x000F0000
    jal TouchPushRiderOnly
     li $a3, 0x3
4:
    lh $v0, 0x24($s0)
    li $at, 0x1000
    beq $v0, $at, 5f
     addiu $t4, $v0, -0x100
    sh $t4, 0x24($s0)
5:
    lui $a0, %hi(scene_draw_list_3)
    lui $a1, %hi(BumperDraw)
    addiu $a1, $a1, %lo(BumperDraw)
    addiu $a0, $a0, %lo(scene_draw_list_3)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80062ED4 BumperInit
# WHAT IT DOES: Puts a bumper in its place.
# HOW: Any angle, spinning one way or the other by chance; the place by arg.
# Entry: the bumper. Exit: nothing.
.section .text.BumperInit, "ax", @progbits
.globl BumperInit
BumperInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal RandomDrawCourse
     sw $a0, 0x18($sp)
    lw $a0, 0x18($sp)
    sll $t6, $v0, 4
    jal RandomDrawCourse
     sh $t6, 0x2C($a0)
    lw $a0, 0x18($sp)
    andi $t7, $v0, 0x1
    beq $t7, $zero, 1f
     li $t0, 0x1000
    li $t8, 0x40
    b 2f
     sh $t8, 0x2E($a0)
1:
    li $t9, -0x40
    sh $t9, 0x2E($a0)
2:
    lhu $t1, 0x10($a0)
    lui $t3, %hi(bumper_places)
    sll $t2, $t1, 2
    subu $t2, $t2, $t1
    sll $t2, $t2, 2
    addiu $t3, $t3, %lo(bumper_places)
    sh $t0, 0x24($a0)
    addu $t4, $t2, $t3
    lw $at, 0x0($t4)
    lui $a1, %hi(BumperUpdate)
    sw $at, 0x18($a0)
    lw $t6, 0x4($t4)
    addiu $a1, $a1, %lo(BumperUpdate)
    sw $t6, 0x1C($a0)
    lw $at, 0x8($t4)
    jal ObjectSetUpdate
     sw $at, 0x20($a0)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
