# A snowman beside the course that sways from side to side, bobs, and throws
# at the riders.

.set noreorder
.set noat
.set nomacro

# @routine 800617EC SwayingSnowmanDraw
# WHAT IT DOES: Draws the snowman, when it is near the view.
# HOW: Looks back over its angle, a quarter of the model's size, bobbing 2
#   units about a place 3 units up.
# Entry: the snowman. Exit: nothing.
.section .text.SwayingSnowmanDraw, "ax", @progbits
.globl SwayingSnowmanDraw
SwayingSnowmanDraw:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0xA8
    sw $s0, 0x18($sp)
    move $s0, $a0
    beq $t6, $zero, 1f
     sw $ra, 0x1C($sp)
    li $t7, 0x1
    sb $t7, 0x36($a0)
1:
    jal ViewDrawsPoint
     addiu $a0, $s0, 0x18
    beq $v0, $zero, 4f
     lw $ra, 0x1C($sp)
    lbu $t8, 0x36($s0)
    nop
    beq $t8, $zero, 2f
     nop
    lh $a0, 0x2C($s0)
    jal Sine
     sb $zero, 0x36($s0)
    sw $v0, 0xA0($sp)
    lh $a1, 0x28($s0)
    addiu $a0, $sp, 0x80
    addiu $a1, $a1, 0x800
    sll $t9, $a1, 16
    jal TurnY
     sra $a1, $t9, 16
    lw $t1, 0x18($s0)
    lw $t3, 0xA0($sp)
    sw $t1, 0x94($sp)
    lw $t2, 0x1C($s0)
    addiu $t4, $t3, 0x1000
    sll $t5, $t4, 5
    lui $at, 0x1                         # 0x00010000
    addu $t6, $t2, $t5
    addu $t7, $t6, $at
    sw $t7, 0x98($sp)
    lw $t8, 0x20($s0)
    addiu $a0, $sp, 0x80
    jal XformQuarter
     sw $t8, 0x9C($sp)
    jal MatrixMake
     addiu $a0, $sp, 0x80
    sw $v0, 0x30($s0)
2:
    lw $t9, 0x30($s0)
    lui $a1, %hi(gfx_next)
    beq $t9, $zero, 3f
     addiu $a1, $a1, %lo(gfx_next)
    lw $v1, 0x0($a1)
    lui $t1, 0xE700                      # 0xE7000000
    addiu $t0, $v1, 0x8
    sw $t0, 0x0($a1)
    sw $t1, 0x0($v1)
    sw $zero, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t4, 0xBC00                      # 0xBC000806
    addiu $t3, $v1, 0x8
    sw $t3, 0x0($a1)
    ori $t4, $t4, 0x806
    lui $a0, %hi(course_things_model_block)
    sw $t4, 0x0($v1)
    lh $a0, %lo(course_things_model_block)($a0)
    jal MemoryAddress
     sw $v1, 0x30($sp)
    lw $a2, 0x30($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($a2)
    lw $v1, 0x0($a1)
    lui $t5, 0xBC00                      # 0xBC000C06
    addiu $t2, $v1, 0x8
    sw $t2, 0x0($a1)
    ori $t5, $t5, 0xC06
    lui $a0, %hi(course_things_pictures_block)
    sw $t5, 0x0($v1)
    lh $a0, %lo(course_things_pictures_block)($a0)
    jal MemoryAddress
     sw $v1, 0x2C($sp)
    lw $a3, 0x2C($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($a3)
    lw $v1, 0x0($a1)
    lui $t7, 0x102                       # 0x01020040
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a1)
    ori $t7, $t7, 0x40
    sw $t7, 0x0($v1)
    lw $t8, 0x30($s0)
    lui $t1, 0x200                       # 0x02000000
    sw $t8, 0x4($v1)
    lw $v1, 0x0($a1)
    addiu $t1, $t1, 0x19C0
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a1)
    lui $t0, 0x600                       # 0x06000000
    sw $t0, 0x0($v1)
    sw $t1, 0x4($v1)
3:
    lw $ra, 0x1C($sp)
4:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0xA8

# @routine 80061984 SwayingSnowmanUpdate
# WHAT IT DOES: Sways and bobs the snowman; near a view it is solid and throws
#   every 16 frames.
# HOW: The shot leaves from 56 units up, the way it looks. The sway turns round
#   0x140 to either side of where it faces.
# Entry: the snowman. Exit: nothing.
.section .text.SwayingSnowmanUpdate, "ax", @progbits
.globl SwayingSnowmanUpdate
SwayingSnowmanUpdate:
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    addiu $sp, $sp, -0x48
    sw $s0, 0x20($sp)
    move $s0, $a0
    bne $t6, $zero, 5f
     sw $ra, 0x24($sp)
    addiu $a0, $a0, 0x18
    jal ViewAnyNear
     sw $a0, 0x2C($sp)
    beq $v0, $zero, 2f
     lui $a1, 0x1A                        # 0x001A0000
    lw $a0, 0x2C($sp)
    lui $a2, 0x60                        # 0x00600000
    jal TouchPushRiders
     li $a3, 0x2
    lh $v0, 0x34($s0)
    li $a0, 0xD
    bne $v0, $zero, 1f
     addiu $t9, $v0, -0x1
    lw $a1, 0x2C($sp)
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x31
    lw $a1, 0x1C($s0)
    lh $t7, 0x28($s0)
    lw $a0, 0x18($s0)
    lui $at, 0x70                        # 0x00700000
    lw $a2, 0x20($s0)
    lh $a3, 0x24($s0)
    addu $a1, $a1, $at
    jal SnowballThrow
     sw $t7, 0x10($sp)
    li $t8, 0xF
    b 2f
     sh $t8, 0x34($s0)
1:
    sh $t9, 0x34($s0)
2:
    lh $t0, 0x28($s0)
    lh $t1, 0x2A($s0)
    lh $v1, 0x26($s0)
    addu $t2, $t0, $t1
    sh $t2, 0x28($s0)
    lh $v0, 0x28($s0)
    addiu $t3, $v1, 0x140
    slt $at, $t3, $v0
    beq $at, $zero, 3f
     li $t4, -0x8
    lh $v0, 0x28($s0)
    lh $v1, 0x26($s0)
    sh $t4, 0x2A($s0)
3:
    addiu $t5, $v1, -0x140
    slt $at, $v0, $t5
    beq $at, $zero, 4f
     li $t6, 0x8
    sh $t6, 0x2A($s0)
4:
    lh $t7, 0x2C($s0)
    nop
    addiu $t8, $t7, 0x40
    sh $t8, 0x2C($s0)
5:
    lui $a0, %hi(scene_draw_list_1)
    lui $a1, %hi(SwayingSnowmanDraw)
    addiu $a1, $a1, %lo(SwayingSnowmanDraw)
    addiu $a0, $a0, %lo(scene_draw_list_1)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 80061A98 SwayingSnowmanInit
# WHAT IT DOES: Stands the snowman on the ground.
# HOW: Asks the ground for its height. The first angle is taken from the sway,
#   not from the way it faces: a slip of the original.
# Entry: the snowman. Exit: nothing.
.section .text.SwayingSnowmanInit, "ax", @progbits
.globl SwayingSnowmanInit
SwayingSnowmanInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, 0xF
    move $a3, $a0
    sh $t6, 0x34($a0)
    lw $a2, 0x20($a3)
    lw $a1, 0x18($a3)
    lh $a0, 0x24($a0)
    jal GroundHeight
     sw $a3, 0x18($sp)
    lw $a0, 0x18($sp)
    li $t7, 0x8
    sh $t7, 0x2A($a0)
    lh $t8, 0x2A($a0)
    lui $a1, %hi(SwayingSnowmanUpdate)
    addiu $a1, $a1, %lo(SwayingSnowmanUpdate)
    sw $v0, 0x1C($a0)
    jal ObjectSetUpdate
     sh $t8, 0x28($a0)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80061AF4 SwayingSnowmanMake
# WHAT IT DOES: Makes a throwing snowman.
# HOW: Priority 0x64. It faces against the angle given.
# Entry: the piece of ground, where on it, the angle. Exit: nothing.
.section .text.SwayingSnowmanMake, "ax", @progbits
.globl SwayingSnowmanMake
SwayingSnowmanMake:
    addiu $sp, $sp, -0x18
    sw $a0, 0x18($sp)
    sw $ra, 0x14($sp)
    sw $a1, 0x1C($sp)
    sw $a2, 0x20($sp)
    lui $a0, %hi(SwayingSnowmanInit)
    sw $a3, 0x24($sp)
    addiu $a0, $a0, %lo(SwayingSnowmanInit)
    li $a2, 0x64
    jal ObjectMake
     move $a1, $zero
    beq $v0, $zero, 1f
     lw $ra, 0x14($sp)
    lw $t6, 0x1C($sp)
    nop
    sw $t6, 0x18($v0)
    lw $t7, 0x20($sp)
    nop
    sw $t7, 0x20($v0)
    lh $t8, 0x26($sp)
    nop
    addiu $t9, $t8, 0x800
    andi $t0, $t9, 0xFFF
    sh $t0, 0x26($v0)
    lh $t1, 0x1A($sp)
    nop
    sh $t1, 0x24($v0)
    lw $ra, 0x14($sp)
1:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
