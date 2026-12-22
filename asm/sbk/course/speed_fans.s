# The fans that hang along a course in the speed game: riding through one puts
# it on the board.

.set noreorder
.set noat
.set nomacro

# @routine 800651BC CourseFansDraw
# WHAT IT DOES: Draws the fans that are still there and near the view.
# HOW: Loads the picture again only when it is another than the last, but it is
#   always picture 20 that is loaded, whatever frame was worked out.
# Entry: the fans. Exit: nothing.
.section .text.CourseFansDraw, "ax", @progbits
.globl CourseFansDraw
CourseFansDraw:
    addiu $sp, $sp, -0xB8
    sw $s0, 0x18($sp)
    lui $s0, %hi(gfx_next)
    addiu $s0, $s0, %lo(gfx_next)
    lw $v0, 0x0($s0)
    sw $ra, 0x3C($sp)
    addiu $t7, $v0, 0x8
    sw $fp, 0x38($sp)
    sw $s7, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $t7, 0x0($s0)
    lui $t9, %hi(flat_drawing_begin)
    addiu $t9, $t9, %lo(flat_drawing_begin)
    lui $t8, 0x600                       # 0x06000000
    lui $t4, %hi(course)
    sw $t8, 0x0($v0)
    sw $t9, 0x4($v0)
    lh $t4, %lo(course)($t4)
    li $fp, -0x1
    lui $s1, %hi(course_fan_lists)
    sll $t5, $t4, 2
    sll $s5, $fp, 16
    addu $s1, $s1, $t5
    lw $s1, %lo(course_fan_lists)($s1)
    sra $t6, $s5, 16
    move $s5, $t6
    lh $t6, 0x2($s1)
    move $s3, $a0
    beq $fp, $t6, 4f
     move $s2, $zero
    lui $s7, 0xE700                      # 0xE7000000
    lui $s6, 0xE600                      # 0xE6000000
1:
    lh $t7, 0x0($s1)
    nop
    beq $t7, $zero, 3f
     nop
    jal ViewDrawsPoint
     addiu $a0, $s1, 0x4
    beq $v0, $zero, 3f
     nop
    lh $t8, 0x2($s1)
    lh $t9, 0x1C($s3)
    lui $s4, %hi(course_fan_corners)
    addu $v0, $t8, $t9
    beq $s5, $v0, 2f
     addiu $s4, $s4, %lo(course_fan_corners)
    sll $s5, $v0, 16
    lui $a0, %hi(loaded_blocks+0x3E)
    sra $t4, $s5, 16
    lh $a0, %lo(loaded_blocks+0x3E)($a0)
    jal MemoryAddress
     move $s5, $t4
    move $a0, $v0
    li $a1, 0x14
    addiu $a2, $sp, 0xA0
    jal SpriteFind
     addiu $a3, $sp, 0x9C
    lw $v0, 0x0($s0)
    lui $t6, 0xFD50                      # 0xFD500000
    addiu $t5, $v0, 0x8
    sw $t5, 0x0($s0)
    sw $t6, 0x0($v0)
    lw $t7, 0xA0($sp)
    lui $t4, 0x708                       # 0x07080200
    sw $t7, 0x4($v0)
    lw $v0, 0x0($s0)
    ori $t4, $t4, 0x200
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($s0)
    lui $t9, 0xF550                      # 0xF5500000
    sw $t9, 0x0($v0)
    sw $t4, 0x4($v0)
    lw $v0, 0x0($s0)
    lui $t8, 0x70F                       # 0x070FF400
    addiu $t5, $v0, 0x8
    sw $t5, 0x0($s0)
    sw $zero, 0x4($v0)
    sw $s6, 0x0($v0)
    lw $v0, 0x0($s0)
    ori $t8, $t8, 0xF400
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($s0)
    lui $t7, 0xF300                      # 0xF3000000
    sw $t7, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($s0)
    lui $t6, 0x8                         # 0x00080000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($s0)
    sw $zero, 0x4($v0)
    sw $s7, 0x0($v0)
    lw $v0, 0x0($s0)
    lui $t5, 0xF540                      # 0xF5400400
    addiu $t4, $v0, 0x8
    sw $t4, 0x0($s0)
    ori $t5, $t5, 0x400
    ori $t6, $t6, 0x200
    sw $t6, 0x4($v0)
    sw $t5, 0x0($v0)
    lw $v0, 0x0($s0)
    lui $t9, 0x7                         # 0x0007C07C
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($s0)
    ori $t9, $t9, 0xC07C
    lui $t8, 0xF200                      # 0xF2000000
    sw $t8, 0x0($v0)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($s0)
    lui $t5, 0xFD10                      # 0xFD100000
    addiu $t4, $v0, 0x8
    sw $t4, 0x0($s0)
    sw $t5, 0x0($v0)
    lw $t6, 0x9C($sp)
    lui $t8, 0xE800                      # 0xE8000000
    sw $t6, 0x4($v0)
    lw $v0, 0x0($s0)
    lui $t4, 0xF500                      # 0xF5000100
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($s0)
    sw $zero, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($s0)
    ori $t4, $t4, 0x100
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($s0)
    lui $t5, 0x700                       # 0x07000000
    sw $t5, 0x4($v0)
    sw $t4, 0x0($v0)
    lw $v0, 0x0($s0)
    lui $t9, 0x703                       # 0x0703C000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($s0)
    sw $zero, 0x4($v0)
    sw $s6, 0x0($v0)
    lw $v0, 0x0($s0)
    ori $t9, $t9, 0xC000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($s0)
    lui $t8, 0xF000                      # 0xF0000000
    sw $t8, 0x0($v0)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($s0)
    nop
    addiu $t4, $v0, 0x8
    sw $t4, 0x0($s0)
    sw $zero, 0x4($v0)
    sw $s7, 0x0($v0)
2:
    lw $v0, 0x0($s0)
    lui $t6, 0x102                       # 0x01020040
    addiu $t5, $v0, 0x8
    sw $t5, 0x0($s0)
    ori $t6, $t6, 0x40
    sw $t6, 0x0($v0)
    lw $t7, 0x18($s3)
    sll $t8, $s2, 6
    addu $t9, $t7, $t8
    sw $t9, 0x4($v0)
    lw $v0, 0x0($s0)
    lui $t5, 0x100                       # 0x01000040
    addiu $t4, $v0, 0x8
    sw $t4, 0x0($s0)
    ori $t5, $t5, 0x40
    lui $t6, %hi(billboard_mtx)
    sw $t5, 0x0($v0)
    lw $t6, %lo(billboard_mtx)($t6)
    lui $t8, 0x400                       # 0x0400103F
    sw $t6, 0x4($v0)
    lw $v0, 0x0($s0)
    ori $t8, $t8, 0x103F
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($s0)
    sw $s4, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($s0)
    lui $t5, 0x6                         # 0x00060200
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($s0)
    lui $t4, 0xB106                      # 0xB1060402
    ori $t4, $t4, 0x402
    ori $t5, $t5, 0x200
    sw $t5, 0x4($v0)
    sw $t4, 0x0($v0)
3:
    lh $t6, 0x12($s1)
    addiu $s1, $s1, 0x10
    bne $fp, $t6, 1b
     addiu $s2, $s2, 0x1
4:
    lw $v0, 0x0($s0)
    lui $t9, %hi(flat_drawing_end)
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($s0)
    addiu $t9, $t9, %lo(flat_drawing_end)
    lui $t8, 0x600                       # 0x06000000
    sw $t8, 0x0($v0)
    sw $t9, 0x4($v0)
    lw $ra, 0x3C($sp)
    lw $fp, 0x38($sp)
    lw $s7, 0x34($sp)
    lw $s6, 0x30($sp)
    lw $s5, 0x2C($sp)
    lw $s4, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0xB8

# @routine 80065508 CourseFansUpdate
# WHAT IT DOES: Turns the fans and lets the first rider take them, in a pause
#   too.
# HOW: Within 7 units, 12 high, the fan goes, the count goes up, and he gets a
#   fan for 240 frames: a new one, or more time for the one he has.
# Entry: the fans. Exit: the rider's fan_time and his count.
.section .text.CourseFansUpdate, "ax", @progbits
.globl CourseFansUpdate
CourseFansUpdate:
    addiu $sp, $sp, -0x38
    lui $t6, %hi(course)
    lh $t6, %lo(course)($t6)
    sw $s2, 0x20($sp)
    lui $t8, %hi(frame_counter)
    lh $t8, %lo(frame_counter)($t8)
    lui $s2, %hi(course_fan_lists)
    sll $t7, $t6, 2
    addu $s2, $s2, $t7
    lw $s2, %lo(course_fan_lists)($s2)
    andi $t9, $t8, 0x1
    sw $ra, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    beq $t9, $zero, 1f
     sw $a0, 0x38($sp)
    lh $t1, 0x1C($a0)
    nop
    addiu $t2, $t1, 0x1
    sh $t2, 0x1C($a0)
1:
    lw $t3, 0x38($sp)
    li $s6, 0xF0
    lh $t4, 0x1C($t3)
    lui $s5, 0xC                         # 0x000C0000
    slti $at, $t4, 0x6
    bne $at, $zero, 2f
     lui $s4, 0x7                         # 0x00070000
    sh $zero, 0x1C($t3)
2:
    lh $t5, 0x2($s2)
    li $s3, -0x1
    beq $s3, $t5, 6f
     lui $s1, %hi(riders)
    addiu $s1, $s1, %lo(riders)
3:
    lh $t6, 0x0($s2)
    addiu $s0, $s2, 0x4
    beq $t6, $zero, 5f
     nop
    jal ViewAnyNear
     move $a0, $s0
    beq $v0, $zero, 5f
     move $a0, $s0
    move $a1, $s4
    move $a2, $s5
    jal TouchTestRider
     move $a3, $zero
    beq $v0, $zero, 5f
     li $a0, 0x18
    sh $zero, 0x0($s2)
    move $a1, $s0
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    lh $t7, 0x570($s1)
    lh $t9, 0x2DA($s1)
    addiu $t8, $t7, 0x1
    beq $t9, $zero, 4f
     sh $t8, 0x570($s1)
    b 5f
     sh $s6, 0x2DA($s1)
4:
    jal FanGive
     move $a0, $s1
5:
    lh $t1, 0x12($s2)
    addiu $s2, $s2, 0x10
    bne $s3, $t1, 3b
     nop
6:
    lui $a0, %hi(scene_draw_list_5)
    lui $a1, %hi(CourseFansDraw)
    lw $a2, 0x38($sp)
    addiu $a1, $a1, %lo(CourseFansDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(scene_draw_list_5)
    lw $ra, 0x34($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    lw $s5, 0x2C($sp)
    lw $s6, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 8006565C CourseFansReset
# WHAT IT DOES: Puts all fans back and makes their matrices.
# HOW: They never move, so one matrix each does for the whole race; written out
#   of the cache for the RSP.
# Entry: the fans. Exit: nothing.
.section .text.CourseFansReset, "ax", @progbits
.globl CourseFansReset
CourseFansReset:
    addiu $sp, $sp, -0x38
    lui $t6, %hi(course)
    lh $t6, %lo(course)($t6)
    sw $s0, 0x18($sp)
    sw $ra, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    lui $s0, %hi(course_fan_lists)
    sll $t7, $t6, 2
    lh $v0, 0x1E($a0)
    addu $s0, $s0, $t7
    lw $s0, %lo(course_fan_lists)($s0)
    move $s3, $a0
    move $s4, $a0
    blez $v0, 3f
     move $s1, $zero
    lui $s6, %hi(mtx_identity)
    addiu $s6, $s6, %lo(mtx_identity)
    move $s2, $zero
    li $s5, 0x1
1:
    sh $s5, 0x0($s0)
    lw $t8, 0x18($s3)
    move $t2, $s6
    addiu $t1, $s6, 0x3C
    addu $t9, $t8, $s2
2:
    lw $at, 0x0($t2)
    addiu $t2, $t2, 0xC
    sw $at, 0x0($t9)
    lw $at, -0x8($t2)
    addiu $t9, $t9, 0xC
    sw $at, -0x8($t9)
    lw $at, -0x4($t2)
    bne $t2, $t1, 2b
     sw $at, -0x4($t9)
    lw $at, 0x0($t2)
    sll $t4, $s1, 6
    sw $at, 0x0($t9)
    lw $t3, 0x18($s3)
    addiu $a1, $s0, 0x4
    jal MatrixSetPlace
     addu $a0, $t3, $t4
    lh $t5, 0x1E($s4)
    addiu $s1, $s1, 0x1
    slt $at, $s1, $t5
    addiu $s2, $s2, 0x40
    bne $at, $zero, 1b
     addiu $s0, $s0, 0x10
    lh $v0, 0x1E($s3)
    nop
3:
    lw $a0, 0x18($s3)
    jal osWritebackDCache
     sll $a1, $v0, 6
    lw $ra, 0x34($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    lw $s5, 0x2C($sp)
    lw $s6, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 80065764 CourseFansInit
# WHAT IT DOES: Sets a course's fans up.
# HOW: Counts them and gets memory for their matrices. A course with none keeps
#   coming here every frame, to no effect.
# Entry: the fans. Exit: how many there are, in course_fan_count too.
.section .text.CourseFansInit, "ax", @progbits
.globl CourseFansInit
CourseFansInit:
    lui $t6, %hi(course)
    lh $t6, %lo(course)($t6)
    lui $v0, %hi(course_fan_lists)
    sll $t7, $t6, 2
    addiu $sp, $sp, -0x18
    addu $v0, $v0, $t7
    lw $v0, %lo(course_fan_lists)($v0)
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    lh $t8, 0x2($v0)
    li $a1, -0x1
    beq $a1, $t8, 2f
     move $v1, $zero
1:
    lh $t9, 0x12($v0)
    addiu $v1, $v1, 0x1
    bne $a1, $t9, 1b
     addiu $v0, $v0, 0x10
2:
    lw $t0, 0x18($sp)
    lui $at, %hi(course_fan_count)
    sh $v1, %lo(course_fan_count)($at)
    beq $v1, $zero, 3f
     sh $v1, 0x1E($t0)
    jal MemoryTake
     sll $a0, $v1, 6
    lui $v1, %hi(loaded_blocks)
    addiu $v1, $v1, %lo(loaded_blocks)
    sh $v0, 0x48($v1)
    lh $a0, 0x48($v1)
    jal MemoryAddress
     nop
    lw $a0, 0x18($sp)
    jal CourseFansReset
     sw $v0, 0x18($a0)
    lw $a0, 0x18($sp)
    lui $a1, %hi(CourseFansUpdate)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(CourseFansUpdate)
3:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
