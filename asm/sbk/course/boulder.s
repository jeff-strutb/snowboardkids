# The boulders of a course: thrown in at the edge of the track, they bounce
# down the slope and are gone at the second bounce.

.set noreorder
.set noat
.set nomacro

# @routine 800671F4 BoulderDraw
# WHAT IT DOES: Draws a boulder.
# HOW: The matrix is made once a frame, at the first view that sees it, with
#   the middle of the boulder 0x190000 over the place it touches the ground.
# Entry: the object. Exit: nothing.
.section .text.BoulderDraw, "ax", @progbits
.globl BoulderDraw
BoulderDraw:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0x58
    sw $s0, 0x18($sp)
    move $s0, $a0
    beq $t6, $zero, 1f
     sw $ra, 0x1C($sp)
    li $t7, 0x1
    sb $t7, 0x2E($a0)
1:
    jal ViewDrawsPoint
     addiu $a0, $s0, 0x1C
    beq $v0, $zero, 4f
     lw $ra, 0x1C($sp)
    lb $t8, 0x2E($s0)
    nop
    beq $t8, $zero, 2f
     nop
    lh $a1, 0x28($s0)
    lh $a2, 0x2A($s0)
    jal TurnXY
     addiu $a0, $sp, 0x34
    lw $t9, 0x1C($s0)
    lui $at, 0x19                        # 0x00190000
    sw $t9, 0x48($sp)
    lw $t0, 0x20($s0)
    addiu $a0, $sp, 0x34
    addu $t1, $t0, $at
    sw $t1, 0x4C($sp)
    lw $t2, 0x24($s0)
    jal MatrixMake
     sw $t2, 0x50($sp)
    sw $v0, 0x18($s0)
    sb $zero, 0x2E($s0)
2:
    lw $t3, 0x18($s0)
    lui $a1, %hi(gfx_next)
    beq $t3, $zero, 3f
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
     sw $v1, 0x2C($sp)
    lw $a2, 0x2C($sp)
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
     sw $v1, 0x28($sp)
    lw $a3, 0x28($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($a3)
    lw $v1, 0x0($a1)
    lui $t1, 0x102                       # 0x01020040
    addiu $t0, $v1, 0x8
    sw $t0, 0x0($a1)
    ori $t1, $t1, 0x40
    sw $t1, 0x0($v1)
    lw $t2, 0x18($s0)
    lui $t4, 0x600                       # 0x06000000
    sw $t2, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t5, %hi(D_800DA1F0)
    addiu $t3, $v1, 0x8
    sw $t3, 0x0($a1)
    sw $t4, 0x0($v1)
    lw $t5, %lo(D_800DA1F0)($t5)
    nop
    sw $t5, 0x4($v1)
3:
    lw $ra, 0x1C($sp)
4:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x58

# @routine 80067364 BoulderFly
# WHAT IT DOES: Moves a boulder in the air and lets it bounce.
# HOW: Adds the speed and the pull downward. After its wait it looks up the
#   ground: under it, it is put back on top and leaves with half the speed
#   it was thrown with. While it falls it knocks riders over. It is removed
#   at the second bounce.
# Entry: the object. Exit: nothing.
.section .text.BoulderFly, "ax", @progbits
.globl BoulderFly
BoulderFly:
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    addiu $sp, $sp, -0x28
    sw $s0, 0x18($sp)
    move $s0, $a0
    bne $t6, $zero, 4f
     sw $ra, 0x1C($sp)
    lw $t7, 0x1C($a0)
    lw $t8, 0x30($a0)
    lw $v0, 0x34($a0)
    lw $t0, 0x20($a0)
    lw $t2, 0x24($a0)
    lw $t3, 0x38($a0)
    lh $t6, 0x28($a0)
    lh $v1, 0x4A($a0)
    addu $t9, $t7, $t8
    addiu $t5, $v0, -0x5000
    addu $t1, $t0, $v0
    addu $t4, $t2, $t3
    addiu $t7, $t6, -0x20
    sw $t9, 0x1C($a0)
    sw $t1, 0x20($a0)
    sw $t4, 0x24($a0)
    sw $t5, 0x34($a0)
    bne $v1, $zero, 3f
     sh $t7, 0x28($a0)
    lh $a0, 0x2C($a0)
    lw $a1, 0x1C($s0)
    lw $a2, 0x24($s0)
    jal GroundCellFind
     nop
    sh $v0, 0x2C($s0)
    lh $a0, 0x2C($s0)
    lw $a1, 0x1C($s0)
    lw $a2, 0x24($s0)
    jal GroundHeight
     nop
    lw $t8, 0x20($s0)
    li $a0, 0x20
    slt $at, $t8, $v0
    beq $at, $zero, 2f
     addiu $a1, $s0, 0x1C
    li $a2, 0x7F
    li $a3, 0x32
    jal SoundRequestOnce
     sw $v0, 0x20($sp)
    lw $t9, 0x40($s0)
    lw $v1, 0x20($sp)
    lh $t1, 0x48($s0)
    sw $v1, 0x20($s0)
    bgez $t9, 1f
     sra $t0, $t9, 1
    addiu $at, $t9, 0x1
    sra $t0, $at, 1
1:
    addiu $t2, $t1, 0x1
    sw $t0, 0x34($s0)
    sh $t2, 0x48($s0)
2:
    lw $t3, 0x34($s0)
    addiu $a0, $s0, 0x1C
    bgtz $t3, 4f
     lui $a1, 0x17                        # 0x00170000
    jal TouchBallRiders
     li $a2, 0x20
    b 5f
     lh $t5, 0x48($s0)
3:
    addiu $t4, $v1, -0x1
    sh $t4, 0x4A($s0)
4:
    lh $t5, 0x48($s0)
5:
    li $at, 0x2
    bne $t5, $at, 6f
     lui $a0, %hi(scene_draw_list_2)
    jal ObjectFree
     move $a0, $s0
    b 7f
     lw $ra, 0x1C($sp)
6:
    lui $a1, %hi(BoulderDraw)
    addiu $a1, $a1, %lo(BoulderDraw)
    addiu $a0, $a0, %lo(scene_draw_list_2)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
7:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 800674B4 BoulderInit
# WHAT IT DOES: Throws a new boulder.
# HOW: Turns the starting speed, up and forward, by the boulder's turn.
# Entry: the object. Exit: nothing.
.section .text.BoulderInit, "ax", @progbits
.globl BoulderInit
BoulderInit:
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    addiu $sp, $sp, -0x48
    sw $ra, 0x14($sp)
    bne $t6, $zero, 1f
     move $a3, $a0
    lh $a1, 0x2A($a3)
    sw $a3, 0x48($sp)
    jal TurnY
     addiu $a0, $sp, 0x1C
    lw $a3, 0x48($sp)
    li $t7, 0x32
    lui $t8, 0xB                         # 0x000B0000
    lui $t9, 0xFFF9                      # 0xFFF90000
    addiu $a0, $sp, 0x1C
    sh $t7, 0x4A($a3)
    sw $zero, 0x3C($a3)
    sw $t8, 0x40($a3)
    sw $t9, 0x44($a3)
    addiu $a1, $a3, 0x3C
    jal TurnPoint
     addiu $a2, $a3, 0x30
    lw $a0, 0x48($sp)
    lui $a1, %hi(BoulderFly)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(BoulderFly)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x48
    jr $ra
     nop

# @routine 8006752C BoulderMake
# WHAT IT DOES: Makes a boulder at a place. Nothing is known to reach it.
# HOW: Takes an object and fills in the place, the turn and the course piece.
# Entry: x, y, z, the turn, the piece of the course. Exit: nothing.
.section .text.BoulderMake, "ax", @progbits
.globl BoulderMake
BoulderMake:
    addiu $sp, $sp, -0x18
    sw $a0, 0x18($sp)
    sw $ra, 0x14($sp)
    sw $a1, 0x1C($sp)
    sw $a2, 0x20($sp)
    lui $a0, %hi(BoulderInit)
    sw $a3, 0x24($sp)
    addiu $a0, $a0, %lo(BoulderInit)
    li $a2, 0x64
    jal ObjectMake
     move $a1, $zero
    beq $v0, $zero, 1f
     lw $ra, 0x14($sp)
    lw $t6, 0x18($sp)
    nop
    sw $t6, 0x1C($v0)
    lw $t7, 0x1C($sp)
    nop
    sw $t7, 0x20($v0)
    lw $t8, 0x20($sp)
    nop
    sw $t8, 0x24($v0)
    lh $t9, 0x26($sp)
    nop
    sh $t9, 0x2A($v0)
    lh $t0, 0x2A($sp)
    nop
    sh $t0, 0x2C($v0)
    lw $ra, 0x14($sp)
1:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800675AC BoulderMakerUpdate
# WHAT IT DOES: Throws a boulder every 33 frames while a rider is near.
# HOW: In mode 2 it always throws. Else a rider must be within 0x14000000 of
#   the first of the four places, along x and along z. One of the four is
#   picked at random; if it is the last one again, the next is taken.
# Entry: the object; its arg is the number of its places. Exit: nothing.
.section .text.BoulderMakerUpdate, "ax", @progbits
.globl BoulderMakerUpdate
BoulderMakerUpdate:
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    addiu $sp, $sp, -0x40
    sw $ra, 0x14($sp)
    bne $t6, $zero, 8f
     sw $a0, 0x40($sp)
    lh $v0, 0x18($a0)
    lw $t4, 0x40($sp)
    bne $v0, $zero, 7f
     li $t8, 0x20
    lhu $t9, 0x10($a0)
    sh $t8, 0x18($a0)
    lui $a3, %hi(boulder_places)
    lui $t2, %hi(menu_mode)
    sll $t1, $t9, 2
    lbu $t2, %lo(menu_mode)($t2)
    addu $a3, $a3, $t1
    lw $a3, %lo(boulder_places)($a3)
    li $at, 0x2
    beq $t2, $at, 4f
     move $a2, $zero
    lui $t3, %hi(riders+0x13)
    lb $t3, %lo(riders+0x13)($t3)
    lui $t7, %hi(riders+0x61F)
    beq $t3, $zero, 1f
     lui $t4, %hi(riders+0x1C)
    lw $t4, %lo(riders+0x1C)($t4)
    lw $t5, 0x0($a3)
    lui $a0, 0x1400                      # 0x14000000
    subu $v1, $t4, $t5
    slt $at, $v1, $a0
    beq $at, $zero, 1f
     lui $a1, 0xEC00                      # 0xEC000001
    ori $a1, $a1, 0x1
    slt $at, $v1, $a1
    bne $at, $zero, 1f
     lui $t6, %hi(riders+0x24)
    lw $t6, %lo(riders+0x24)($t6)
    lw $t8, 0x8($a3)
    nop
    subu $v0, $t6, $t8
    slt $at, $v0, $a0
    beq $at, $zero, 1f
     slt $at, $v0, $a1
    bne $at, $zero, 1f
     nop
    li $a2, 0x1
1:
    lb $t7, %lo(riders+0x61F)($t7)
    lui $a1, 0xEC00                      # 0xEC000001
    ori $a1, $a1, 0x1
    beq $t7, $zero, 2f
     lui $a0, 0x1400                      # 0x14000000
    lui $t9, %hi(riders+0x628)
    lw $t9, %lo(riders+0x628)($t9)
    lw $t1, 0x0($a3)
    lui $t2, %hi(riders+0x630)
    lw $t2, %lo(riders+0x630)($t2)
    lw $t3, 0x8($a3)
    subu $v0, $t9, $t1
    slt $at, $v0, $a0
    beq $at, $zero, 2f
     subu $v1, $t2, $t3
    slt $at, $v0, $a1
    bne $at, $zero, 2f
     slt $at, $v1, $a0
    beq $at, $zero, 2f
     slt $at, $v1, $a1
    bne $at, $zero, 2f
     nop
    li $a2, 0x1
2:
    lui $t4, %hi(riders+0xC2B)
    lb $t4, %lo(riders+0xC2B)($t4)
    lui $t9, %hi(riders+0x1237)
    beq $t4, $zero, 3f
     lui $t5, %hi(riders+0xC34)
    lw $t5, %lo(riders+0xC34)($t5)
    lw $t6, 0x0($a3)
    lui $t8, %hi(riders+0xC3C)
    lw $t8, %lo(riders+0xC3C)($t8)
    lw $t7, 0x8($a3)
    subu $v0, $t5, $t6
    slt $at, $v0, $a0
    beq $at, $zero, 3f
     subu $v1, $t8, $t7
    slt $at, $v0, $a1
    bne $at, $zero, 3f
     slt $at, $v1, $a0
    beq $at, $zero, 3f
     slt $at, $v1, $a1
    bne $at, $zero, 3f
     nop
    li $a2, 0x1
3:
    lb $t9, %lo(riders+0x1237)($t9)
    lui $t1, %hi(riders+0x1240)
    beq $t9, $zero, 5f
     lui $t3, %hi(riders+0x1248)
    lw $t1, %lo(riders+0x1240)($t1)
    lw $t2, 0x0($a3)
    lw $t3, %lo(riders+0x1248)($t3)
    lw $t4, 0x8($a3)
    subu $v0, $t1, $t2
    slt $at, $v0, $a0
    beq $at, $zero, 5f
     subu $v1, $t3, $t4
    slt $at, $v0, $a1
    bne $at, $zero, 5f
     slt $at, $v1, $a0
    beq $at, $zero, 5f
     slt $at, $v1, $a1
    bne $at, $zero, 5f
     nop
    b 5f
     li $a2, 0x1
4:
    li $a2, 0x1
5:
    beq $a2, $zero, 8f
     lui $a0, %hi(BoulderInit)
    addiu $a0, $a0, %lo(BoulderInit)
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMake
     sw $a3, 0x1C($sp)
    lw $a3, 0x1C($sp)
    beq $v0, $zero, 9f
     lw $ra, 0x14($sp)
    sw $v0, 0x3C($sp)
    jal RandomDrawCourse
     sw $a3, 0x1C($sp)
    lw $t0, 0x40($sp)
    lw $v1, 0x3C($sp)
    lb $a2, 0x1A($t0)
    lw $a3, 0x1C($sp)
    andi $a1, $v0, 0x3
    bne $a1, $a2, 6f
     sll $t6, $a1, 4
    addiu $a1, $a2, 0x1
    andi $t5, $a1, 0x3
    move $a1, $t5
    sll $t6, $a1, 4
6:
    sb $a1, 0x1A($t0)
    addu $v0, $a3, $t6
    lw $t8, 0x0($v0)
    nop
    sw $t8, 0x1C($v1)
    lw $t7, 0x4($v0)
    nop
    sw $t7, 0x20($v1)
    lw $t9, 0x8($v0)
    nop
    sw $t9, 0x24($v1)
    lh $t1, 0xC($v0)
    nop
    sh $t1, 0x2A($v1)
    lh $t2, 0xE($v0)
    b 8f
     sh $t2, 0x2C($v1)
7:
    addiu $t3, $v0, -0x1
    sh $t3, 0x18($t4)
8:
    lw $ra, 0x14($sp)
9:
    addiu $sp, $sp, 0x40
    jr $ra
     nop
