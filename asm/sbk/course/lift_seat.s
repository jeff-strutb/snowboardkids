# The seat of the lift, which hangs in the air at two places of a course: it
# comes to the lower one for a rider and takes him up, and from the upper one,
# where he is set down, it leaves in a curve. On course 8 it is a basket on a
# rope.

.set noreorder
.set noat
.set nomacro

# @routine 8006B7E0 LiftSeatDrawComing
# WHAT IT DOES: Draws the seat that comes for a rider.
# HOW: Its matrix is made once a frame, seen or not, with the turn of the
#   place and a quarter turn more; it does not follow the way it flies.
# Entry: the object. Exit: nothing.
.section .text.LiftSeatDrawComing, "ax", @progbits
.globl LiftSeatDrawComing
LiftSeatDrawComing:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0x68
    sw $s0, 0x18($sp)
    move $s0, $a0
    beq $t6, $zero, 1f
     sw $ra, 0x1C($sp)
    lui $t7, %hi(course)
    lh $t7, %lo(course)($t7)
    lui $a1, %hi(course_info+0x16)
    sll $t8, $t7, 3
    addu $t8, $t8, $t7
    sll $t8, $t8, 3
    addu $a1, $a1, $t8
    lh $a1, %lo(course_info+0x16)($a1)
    addiu $a0, $sp, 0x44
    addiu $a1, $a1, 0x400
    sll $t9, $a1, 16
    jal TurnY
     sra $a1, $t9, 16
    lw $t1, 0x24($s0)
    addiu $a0, $sp, 0x44
    sw $t1, 0x58($sp)
    lw $t2, 0x28($s0)
    nop
    sw $t2, 0x5C($sp)
    lw $t3, 0x2C($s0)
    jal MatrixMake
     sw $t3, 0x60($sp)
    sw $v0, 0x54($s0)
1:
    lw $t4, 0x54($s0)
    nop
    beq $t4, $zero, 4f
     lw $ra, 0x1C($sp)
    jal ViewDrawsPoint
     addiu $a0, $s0, 0x24
    beq $v0, $zero, 3f
     lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    lw $v1, 0x0($a1)
    lui $t6, 0xE700                      # 0xE7000000
    addiu $t5, $v1, 0x8
    sw $t5, 0x0($a1)
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t8, 0xBC00                      # 0xBC000806
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    ori $t8, $t8, 0x806
    lui $a0, %hi(course_things_model_block)
    sw $t8, 0x0($v1)
    lh $a0, %lo(course_things_model_block)($a0)
    jal MemoryAddress
     sw $v1, 0x34($sp)
    lw $a2, 0x34($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($a2)
    lw $v1, 0x0($a1)
    lui $t0, 0xBC00                      # 0xBC000C06
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a1)
    ori $t0, $t0, 0xC06
    lui $a0, %hi(course_things_pictures_block)
    sw $t0, 0x0($v1)
    lh $a0, %lo(course_things_pictures_block)($a0)
    jal MemoryAddress
     sw $v1, 0x30($sp)
    lw $a3, 0x30($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($a3)
    lw $v1, 0x0($a1)
    lui $t2, 0x102                       # 0x01020040
    addiu $t1, $v1, 0x8
    sw $t1, 0x0($a1)
    ori $t2, $t2, 0x40
    sw $t2, 0x0($v1)
    lw $t3, 0x54($s0)
    lui $t4, %hi(course)
    sw $t3, 0x4($v1)
    lh $t4, %lo(course)($t4)
    li $at, 0x8
    beq $t4, $at, 2f
     lui $t9, 0x600                       # 0x06000000
    lw $v1, 0x0($a1)
    lui $t7, 0x200                       # 0x02000000
    addiu $t5, $v1, 0x8
    sw $t5, 0x0($a1)
    addiu $t7, $t7, 0x910
    lui $t6, 0x600                       # 0x06000000
    sw $t6, 0x0($v1)
    b 3f
     sw $t7, 0x4($v1)
2:
    lw $v1, 0x0($a1)
    lui $t0, 0x200                       # 0x02000000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a1)
    addiu $t0, $t0, 0x3218
    sw $t0, 0x4($v1)
    sw $t9, 0x0($v1)
3:
    lw $ra, 0x1C($sp)
4:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x68

# @routine 8006B988 LiftSeatComingDepart
# WHAT IT DOES: Flies the seat away again, faster and faster.
# HOW: 100 frames, up to a speed of 10 units a frame, then it is removed.
# Entry: the object. Exit: nothing.
.section .text.LiftSeatComingDepart, "ax", @progbits
.globl LiftSeatComingDepart
LiftSeatComingDepart:
    addiu $sp, $sp, -0x30
    sw $ra, 0x14($sp)
    lh $v0, 0x50($a0)
    move $a3, $a0
    beq $v0, $zero, 3f
     lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    addiu $t7, $v0, -0x1
    bne $t6, $zero, 2f
     lui $at, 0xFFF6                      # 0xFFF60001
    lw $v1, 0x20($a0)
    ori $at, $at, 0x1
    slt $at, $v1, $at
    bne $at, $zero, 1f
     sh $t7, 0x50($a0)
    addiu $t8, $v1, -0x2000
    sw $t8, 0x20($a0)
1:
    addiu $a0, $a3, 0x30
    addiu $a1, $a3, 0x18
    addiu $a2, $sp, 0x24
    jal TurnPoint
     sw $a3, 0x30($sp)
    lw $a3, 0x30($sp)
    lw $t0, 0x24($sp)
    lw $t9, 0x24($a3)
    lw $t2, 0x28($a3)
    addu $t1, $t9, $t0
    sw $t1, 0x24($a3)
    lw $t3, 0x28($sp)
    lw $t5, 0x2C($a3)
    addu $t4, $t2, $t3
    sw $t4, 0x28($a3)
    lw $t6, 0x2C($sp)
    nop
    addu $t7, $t5, $t6
    sw $t7, 0x2C($a3)
2:
    lui $a0, %hi(scene_draw_list_1)
    lui $a1, %hi(LiftSeatDrawComing)
    addiu $a1, $a1, %lo(LiftSeatDrawComing)
    addiu $a0, $a0, %lo(scene_draw_list_1)
    jal DrawQueueAdd
     move $a2, $a3
    b 4f
     lw $ra, 0x14($sp)
3:
    jal ObjectFree
     move $a0, $a3
    lw $ra, 0x14($sp)
4:
    addiu $sp, $sp, 0x30
    jr $ra
     nop

# @routine 8006BA50 LiftSeatComingApproach
# WHAT IT DOES: Brings the seat in to its place.
# HOW: Slow at first, twice as fast in the last 18 frames; then its way is
#   tilted up and it flies off.
# Entry: the object. Exit: nothing.
.section .text.LiftSeatComingApproach, "ax", @progbits
.globl LiftSeatComingApproach
LiftSeatComingApproach:
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    addiu $sp, $sp, -0x38
    sw $s0, 0x18($sp)
    move $s0, $a0
    bne $t6, $zero, 2f
     sw $ra, 0x1C($sp)
    lh $t7, 0x50($a0)
    lui $t0, 0xFFFC                      # 0xFFFC0000
    addiu $t8, $t7, -0x1
    sh $t8, 0x50($a0)
    lh $t9, 0x50($a0)
    addiu $a1, $s0, 0x18
    slti $at, $t9, 0x13
    beq $at, $zero, 1f
     addiu $a2, $sp, 0x2C
    sw $t0, 0x20($a0)
1:
    addiu $a0, $s0, 0x30
    jal TurnPoint
     sw $a0, 0x24($sp)
    lw $t1, 0x24($s0)
    lw $t2, 0x2C($sp)
    lw $t4, 0x28($s0)
    addu $t3, $t1, $t2
    sw $t3, 0x24($s0)
    lw $t5, 0x30($sp)
    lw $t7, 0x2C($s0)
    addu $t6, $t4, $t5
    sw $t6, 0x28($s0)
    lw $t8, 0x34($sp)
    lh $t0, 0x50($s0)
    addu $t9, $t7, $t8
    bne $t0, $zero, 2f
     sw $t9, 0x2C($s0)
    lui $a1, %hi(LiftSeatComingDepart)
    addiu $a1, $a1, %lo(LiftSeatComingDepart)
    jal ObjectSetUpdate
     move $a0, $s0
    lui $t1, %hi(course)
    lh $t1, %lo(course)($t1)
    lui $a2, %hi(course_info+0x16)
    sll $t2, $t1, 3
    addu $t2, $t2, $t1
    sll $t2, $t2, 3
    addu $a2, $a2, $t2
    lh $a2, %lo(course_info+0x16)($a2)
    lw $a0, 0x24($sp)
    addiu $a2, $a2, 0x400
    sll $t3, $a2, 16
    sra $a2, $t3, 16
    jal TurnXY
     li $a1, 0x100
    li $t5, 0x64
    sh $t5, 0x50($s0)
2:
    lui $a0, %hi(scene_draw_list_1)
    lui $a1, %hi(LiftSeatDrawComing)
    addiu $a1, $a1, %lo(LiftSeatDrawComing)
    addiu $a0, $a0, %lo(scene_draw_list_1)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 8006BB50 LiftSeatComingInit
# WHAT IT DOES: Sets up the seat that comes for a rider.
# HOW: It starts 0x680000 before the place, on the line it will fly.
# Entry: the object. Exit: nothing.
.section .text.LiftSeatComingInit, "ax", @progbits
.globl LiftSeatComingInit
LiftSeatComingInit:
    addiu $sp, $sp, -0x20
    sw $ra, 0x14($sp)
    li $t6, 0x46
    lui $t7, 0x68                        # 0x00680000
    sh $t6, 0x50($a0)
    sw $t7, 0x20($a0)
    lui $t8, %hi(course)
    lh $t8, %lo(course)($t8)
    lui $a1, %hi(course_info+0x16)
    sll $t9, $t8, 3
    addu $t9, $t9, $t8
    sll $t9, $t9, 3
    addu $a1, $a1, $t9
    lh $a1, %lo(course_info+0x16)($a1)
    move $a3, $a0
    addiu $a1, $a1, 0x400
    sll $t0, $a1, 16
    addiu $a0, $a0, 0x30
    sw $a0, 0x18($sp)
    sra $a1, $t0, 16
    jal TurnY
     sw $a3, 0x20($sp)
    lw $a3, 0x20($sp)
    lw $a0, 0x18($sp)
    addiu $a1, $a3, 0x18
    jal TurnPoint
     addiu $a2, $a3, 0x24
    lw $a0, 0x20($sp)
    lui $v1, %hi(course)
    lui $t2, 0xFFFE                      # 0xFFFE0000
    addiu $v1, $v1, %lo(course)
    sw $t2, 0x20($a0)
    lh $t4, 0x0($v1)
    li $a2, 0x48
    multu $t4, $a2
    lui $v0, %hi(course_info)
    addiu $v0, $v0, %lo(course_info)
    lw $t3, 0x24($a0)
    lw $t9, 0x28($a0)
    lui $a1, %hi(LiftSeatComingApproach)
    addiu $a1, $a1, %lo(LiftSeatComingApproach)
    mflo $t5
    addu $t6, $v0, $t5
    lw $t7, 0x20($t6)
    lw $t6, 0x2C($a0)
    addu $t8, $t3, $t7
    sw $t8, 0x24($a0)
    lh $t0, 0x0($v1)
    nop
    multu $t0, $a2
    mflo $t1
    addu $t2, $v0, $t1
    lw $t4, 0x24($t2)
    nop
    addu $t5, $t9, $t4
    sw $t5, 0x28($a0)
    lh $t3, 0x0($v1)
    nop
    multu $t3, $a2
    mflo $t7
    addu $t8, $v0, $t7
    lw $t0, 0x28($t8)
    nop
    addu $t1, $t6, $t0
    jal ObjectSetUpdate
     sw $t1, 0x2C($a0)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 8006BC68 LiftSeatDrawLeaving
# WHAT IT DOES: Draws the seat that leaves.
# HOW: Its matrix is made once a frame, seen or not, with its own turn.
# Entry: the object. Exit: nothing.
.section .text.LiftSeatDrawLeaving, "ax", @progbits
.globl LiftSeatDrawLeaving
LiftSeatDrawLeaving:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0x68
    sw $s0, 0x18($sp)
    move $s0, $a0
    beq $t6, $zero, 1f
     sw $ra, 0x1C($sp)
    lh $a1, 0x52($s0)
    jal TurnY
     addiu $a0, $sp, 0x44
    lw $t7, 0x24($s0)
    addiu $a0, $sp, 0x44
    sw $t7, 0x58($sp)
    lw $t8, 0x28($s0)
    nop
    sw $t8, 0x5C($sp)
    lw $t9, 0x2C($s0)
    jal MatrixMake
     sw $t9, 0x60($sp)
    sw $v0, 0x54($s0)
1:
    jal ViewDrawsPoint
     addiu $a0, $s0, 0x24
    beq $v0, $zero, 4f
     lw $ra, 0x1C($sp)
    lw $t0, 0x54($s0)
    lui $a1, %hi(gfx_next)
    beq $t0, $zero, 3f
     addiu $a1, $a1, %lo(gfx_next)
    lw $v1, 0x0($a1)
    lui $t2, 0xE700                      # 0xE7000000
    addiu $t1, $v1, 0x8
    sw $t1, 0x0($a1)
    sw $t2, 0x0($v1)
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
     sw $v1, 0x34($sp)
    lw $a2, 0x34($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($a2)
    lw $v1, 0x0($a1)
    lui $t6, 0xBC00                      # 0xBC000C06
    addiu $t5, $v1, 0x8
    sw $t5, 0x0($a1)
    ori $t6, $t6, 0xC06
    lui $a0, %hi(course_things_pictures_block)
    sw $t6, 0x0($v1)
    lh $a0, %lo(course_things_pictures_block)($a0)
    jal MemoryAddress
     sw $v1, 0x30($sp)
    lw $a3, 0x30($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($a3)
    lw $v1, 0x0($a1)
    lui $t8, 0x102                       # 0x01020040
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    ori $t8, $t8, 0x40
    sw $t8, 0x0($v1)
    lw $t9, 0x54($s0)
    lui $t0, %hi(course)
    sw $t9, 0x4($v1)
    lh $t0, %lo(course)($t0)
    li $at, 0x8
    beq $t0, $at, 2f
     lui $t5, 0x600                       # 0x06000000
    lw $v1, 0x0($a1)
    lui $t3, 0x200                       # 0x02000000
    addiu $t1, $v1, 0x8
    sw $t1, 0x0($a1)
    addiu $t3, $t3, 0x910
    lui $t2, 0x600                       # 0x06000000
    sw $t2, 0x0($v1)
    b 3f
     sw $t3, 0x4($v1)
2:
    lw $v1, 0x0($a1)
    lui $t6, 0x200                       # 0x02000000
    addiu $t4, $v1, 0x8
    sw $t4, 0x0($a1)
    addiu $t6, $t6, 0x3218
    sw $t6, 0x4($v1)
    sw $t5, 0x0($v1)
3:
    lw $ra, 0x1C($sp)
4:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x68

# @routine 8006BDE4 LiftSeatLeavingDepart
# WHAT IT DOES: Flies the leaving seat straight on until its time is up.
# HOW: One step a frame; then it is removed.
# Entry: the object. Exit: nothing.
.section .text.LiftSeatLeavingDepart, "ax", @progbits
.globl LiftSeatLeavingDepart
LiftSeatLeavingDepart:
    addiu $sp, $sp, -0x30
    sw $ra, 0x14($sp)
    lh $v0, 0x50($a0)
    move $a3, $a0
    beq $v0, $zero, 2f
     lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    addiu $t7, $v0, -0x1
    bne $t6, $zero, 1f
     addiu $a1, $a3, 0x18
    sh $t7, 0x50($a0)
    sw $a3, 0x30($sp)
    addiu $a0, $a0, 0x30
    jal TurnPoint
     addiu $a2, $sp, 0x24
    lw $a3, 0x30($sp)
    lw $t9, 0x24($sp)
    lw $t8, 0x24($a3)
    lw $t1, 0x28($a3)
    addu $t0, $t8, $t9
    sw $t0, 0x24($a3)
    lw $t2, 0x28($sp)
    lw $t4, 0x2C($a3)
    addu $t3, $t1, $t2
    sw $t3, 0x28($a3)
    lw $t5, 0x2C($sp)
    nop
    addu $t6, $t4, $t5
    sw $t6, 0x2C($a3)
1:
    lui $a0, %hi(scene_draw_list_1)
    lui $a1, %hi(LiftSeatDrawLeaving)
    addiu $a1, $a1, %lo(LiftSeatDrawLeaving)
    addiu $a0, $a0, %lo(scene_draw_list_1)
    jal DrawQueueAdd
     move $a2, $a3
    b 3f
     lw $ra, 0x14($sp)
2:
    jal ObjectFree
     move $a0, $a3
    lw $ra, 0x14($sp)
3:
    addiu $sp, $sp, 0x30
    jr $ra
     nop

# @routine 8006BE90 LiftSeatLeavingCurve
# WHAT IT DOES: Flies the leaving seat through its curve.
# HOW: Two steps a frame, each turning it by 0x2A, for 24 frames.
# Entry: the object. Exit: nothing.
.section .text.LiftSeatLeavingCurve, "ax", @progbits
.globl LiftSeatLeavingCurve
LiftSeatLeavingCurve:
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    addiu $sp, $sp, -0x38
    sw $s0, 0x14($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    bne $t6, $zero, 1f
     sw $s1, 0x18($sp)
    lh $t7, 0x50($a0)
    lh $t9, 0x52($a0)
    addiu $t8, $t7, -0x1
    addiu $t0, $t9, -0x2A
    sh $t8, 0x50($a0)
    sh $t0, 0x52($a0)
    lh $a1, 0x52($s0)
    addiu $s1, $a0, 0x30
    jal TurnY
     move $a0, $s1
    addiu $a1, $s0, 0x18
    sw $a1, 0x20($sp)
    move $a0, $s1
    jal TurnPoint
     addiu $a2, $sp, 0x2C
    lw $t1, 0x24($s0)
    lw $t2, 0x2C($sp)
    lw $t4, 0x28($s0)
    addu $t3, $t1, $t2
    sw $t3, 0x24($s0)
    lw $t5, 0x30($sp)
    lh $t0, 0x52($s0)
    addu $t6, $t4, $t5
    sw $t6, 0x28($s0)
    lw $t8, 0x34($sp)
    lw $t7, 0x2C($s0)
    addiu $t1, $t0, -0x2A
    sh $t1, 0x52($s0)
    lh $a1, 0x52($s0)
    addu $t9, $t7, $t8
    sw $t9, 0x2C($s0)
    jal TurnY
     move $a0, $s1
    lw $a1, 0x20($sp)
    move $a0, $s1
    jal TurnPoint
     addiu $a2, $sp, 0x2C
    lw $t2, 0x24($s0)
    lw $t3, 0x2C($sp)
    lw $t5, 0x28($s0)
    addu $t4, $t2, $t3
    sw $t4, 0x24($s0)
    lw $t6, 0x30($sp)
    lw $t8, 0x2C($s0)
    addu $t7, $t5, $t6
    sw $t7, 0x28($s0)
    lw $t9, 0x34($sp)
    lh $t1, 0x50($s0)
    addu $t0, $t8, $t9
    bne $t1, $zero, 1f
     sw $t0, 0x2C($s0)
    lui $a1, %hi(LiftSeatLeavingDepart)
    addiu $a1, $a1, %lo(LiftSeatLeavingDepart)
    jal ObjectSetUpdate
     move $a0, $s0
    li $t2, 0x38
    sh $t2, 0x50($s0)
1:
    lui $a0, %hi(scene_draw_list_1)
    lui $a1, %hi(LiftSeatDrawLeaving)
    addiu $a1, $a1, %lo(LiftSeatDrawLeaving)
    addiu $a0, $a0, %lo(scene_draw_list_1)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 8006BFC0 LiftSeatLeavingPass
# WHAT IT DOES: Flies the leaving seat straight past its place.
# HOW: Double steps for 40 frames, then the curve.
# Entry: the object. Exit: nothing.
.section .text.LiftSeatLeavingPass, "ax", @progbits
.globl LiftSeatLeavingPass
LiftSeatLeavingPass:
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    addiu $sp, $sp, -0x28
    sw $ra, 0x14($sp)
    bne $t6, $zero, 1f
     move $a3, $a0
    lh $t7, 0x50($a0)
    addiu $a0, $a0, 0x30
    addiu $t8, $t7, -0x1
    sh $t8, 0x20($a0)
    sw $a3, 0x28($sp)
    addiu $a1, $a3, 0x18
    jal TurnPoint
     addiu $a2, $sp, 0x1C
    lw $a3, 0x28($sp)
    lw $t0, 0x1C($sp)
    lw $t9, 0x24($a3)
    sll $t1, $t0, 1
    addu $t2, $t9, $t1
    sw $t2, 0x24($a3)
    lw $t4, 0x20($sp)
    lw $t3, 0x28($a3)
    sll $t5, $t4, 1
    addu $t6, $t3, $t5
    sw $t6, 0x28($a3)
    lw $t8, 0x24($sp)
    lw $t7, 0x2C($a3)
    lh $t1, 0x50($a3)
    sll $t0, $t8, 1
    addu $t9, $t7, $t0
    bne $t1, $zero, 1f
     sw $t9, 0x2C($a3)
    lui $a1, %hi(LiftSeatLeavingCurve)
    addiu $a1, $a1, %lo(LiftSeatLeavingCurve)
    move $a0, $a3
    jal ObjectSetUpdate
     sw $a3, 0x28($sp)
    lw $a3, 0x28($sp)
    li $t2, 0x18
    sh $t2, 0x50($a3)
1:
    lui $a0, %hi(scene_draw_list_1)
    lui $a1, %hi(LiftSeatDrawLeaving)
    addiu $a1, $a1, %lo(LiftSeatDrawLeaving)
    addiu $a0, $a0, %lo(scene_draw_list_1)
    jal DrawQueueAdd
     move $a2, $a3
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @routine 8006C088 LiftSeatLeavingInit
# WHAT IT DOES: Sets up the seat that leaves.
# HOW: It starts beside and behind the place, 0x40000 over it, and makes its
#   first step at once.
# Entry: the object. Exit: nothing.
.section .text.LiftSeatLeavingInit, "ax", @progbits
.globl LiftSeatLeavingInit
LiftSeatLeavingInit:
    addiu $sp, $sp, -0x28
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    li $t6, 0x28
    sh $t6, 0x50($a0)
    lui $t7, %hi(course)
    lh $t7, %lo(course)($t7)
    lui $t9, %hi(course_info+0x14)
    sll $t8, $t7, 3
    addu $t8, $t8, $t7
    sll $t8, $t8, 3
    addu $t9, $t9, $t8
    lh $t9, %lo(course_info+0x14)($t9)
    move $s0, $a0
    lui $t0, 0xFFE0                      # 0xFFE00000
    lui $t1, 0x40                        # 0x00400000
    sw $t0, 0x18($a0)
    sw $t1, 0x20($a0)
    sh $t9, 0x52($a0)
    lh $a1, 0x52($s0)
    addiu $a0, $a0, 0x30
    jal TurnY
     sw $a0, 0x20($sp)
    lw $a0, 0x20($sp)
    addiu $a1, $s0, 0x18
    jal TurnPoint
     addiu $a2, $s0, 0x24
    lui $v1, %hi(course)
    lui $t2, 0xFFFE                      # 0xFFFE0000
    addiu $v1, $v1, %lo(course)
    sw $zero, 0x18($s0)
    sw $t2, 0x20($s0)
    lh $t4, 0x0($v1)
    li $a2, 0x48
    multu $t4, $a2
    lui $v0, %hi(course_info)
    addiu $v0, $v0, %lo(course_info)
    lw $t3, 0x24($s0)
    lw $t9, 0x28($s0)
    lui $at, 0x4                         # 0x00040000
    lui $a1, %hi(LiftSeatLeavingPass)
    addiu $a1, $a1, %lo(LiftSeatLeavingPass)
    move $a0, $s0
    mflo $t5
    addu $t6, $v0, $t5
    lw $t7, 0x8($t6)
    nop
    addu $t8, $t3, $t7
    sw $t8, 0x24($s0)
    lh $t0, 0x0($v1)
    lw $t3, 0x2C($s0)
    multu $t0, $a2
    mflo $t1
    addu $t2, $v0, $t1
    lw $t4, 0xC($t2)
    nop
    addu $t5, $t9, $t4
    addu $t6, $t5, $at
    sw $t6, 0x28($s0)
    lh $t7, 0x0($v1)
    nop
    multu $t7, $a2
    mflo $t8
    addu $t0, $v0, $t8
    lw $t1, 0x10($t0)
    nop
    addu $t2, $t3, $t1
    jal ObjectSetUpdate
     sw $t2, 0x2C($s0)
    jal LiftSeatLeavingPass
     move $a0, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28
