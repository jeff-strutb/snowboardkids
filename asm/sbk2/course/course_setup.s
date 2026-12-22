# What stands on each course: which scenery, which moving things and which
# coins, items and boxes it gets when it is set up.

.set noreorder
.set noat
.set nomacro

# @routine 800497FC CourseSceneryMake
# WHAT IT DOES: Puts up the scenery of a course.
# HOW: Its model, its moving strips and one set of picture boards, course by course. The strips move by 4 or by 1 a frame.
# Entry: the course. Exit: nothing.
# @table 8009E7E8 CourseSceneryMake_table
.section .text.CourseSceneryMake, "ax", @progbits
.globl CourseSceneryMake
CourseSceneryMake:
    addiu $sp, $sp, -0x28
    sw $s1, 0x1C($sp)
    addu $s1, $a0, $zero
    sltiu $v0, $s1, 0x10
    sw $ra, 0x20($sp)
    beq $v0, $zero, 19f
     sw $s0, 0x18($sp)
    sll $v0, $s1, 2
    lui $at, %hi(CourseSceneryMake_table)
    addu $at, $at, $v0
    lw $v0, %lo(CourseSceneryMake_table)($at)
    jr $v0
     nop
1:
    jal TrackMake
     addu $a0, $s1, $zero
    lui $a0, %hi(course_0_strip)
    addiu $a0, $a0, %lo(course_0_strip)
    addu $a1, $s1, $zero
    addu $a2, $zero, $zero
    li $a3, 0x4
    li $v0, 0x12
    sw $v0, 0x10($sp)
    jal ScrollingStripMake
     sw $zero, 0x14($sp)
    addu $a0, $s1, $zero
    j 18f
     addu $a1, $zero, $zero
2:
    jal TrackMake
     addu $a0, $s1, $zero
    lui $a0, %hi(course_1_strip_first)
    addiu $a0, $a0, %lo(course_1_strip_first)
    addu $a1, $s1, $zero
    li $a2, 0x4
    addu $a3, $zero, $zero
    sw $zero, 0x10($sp)
    jal ScrollingStripMake
     sw $zero, 0x14($sp)
    lui $a0, %hi(course_1_strip_second)
    addiu $a0, $a0, %lo(course_1_strip_second)
    addu $a1, $s1, $zero
    li $a2, 0x4
    addu $a3, $zero, $zero
    li $s0, 0x1
    sw $s0, 0x10($sp)
    jal ScrollingStripMake
     sw $zero, 0x14($sp)
    lui $a0, %hi(course_1_strip_third)
    addiu $a0, $a0, %lo(course_1_strip_third)
    addu $a1, $s1, $zero
    li $a2, 0x4
    addu $a3, $zero, $zero
    sw $zero, 0x10($sp)
    jal ScrollingStripMake
     sw $zero, 0x14($sp)
    lui $a0, %hi(course_1_strip_fourth)
    addiu $a0, $a0, %lo(course_1_strip_fourth)
    addu $a1, $s1, $zero
    addu $a2, $zero, $zero
    li $a3, 0x1
    li $v0, 0x2
    sw $v0, 0x10($sp)
    jal ScrollingStripMake
     sw $s0, 0x14($sp)
    j 19f
     nop
3:
    jal TrackMake
     addu $a0, $s1, $zero
    lui $a0, %hi(course_2_strip_first)
    addiu $a0, $a0, %lo(course_2_strip_first)
    addu $a1, $s1, $zero
    addu $a2, $zero, $zero
    li $a3, 0x4
    sw $zero, 0x10($sp)
    jal ScrollingStripMake
     sw $zero, 0x14($sp)
    lui $a0, %hi(course_2_strip_second)
    addiu $a0, $a0, %lo(course_2_strip_second)
    addu $a1, $s1, $zero
    li $a2, 0x1
    addu $a3, $zero, $zero
    li $v0, 0x2
    j 16f
     sw $v0, 0x10($sp)
4:
    jal TrackMake
     addu $a0, $s1, $zero
    lui $a0, %hi(course_3_strip_first)
    addiu $a0, $a0, %lo(course_3_strip_first)
    addu $a1, $s1, $zero
    addu $a2, $zero, $zero
    li $a3, 0x4
    sw $zero, 0x10($sp)
    jal ScrollingStripMake
     sw $zero, 0x14($sp)
    lui $a0, %hi(course_3_strip_second)
    addiu $a0, $a0, %lo(course_3_strip_second)
    addu $a1, $s1, $zero
    li $a2, 0x1
    addu $a3, $zero, $zero
    li $v0, 0x2
    sw $v0, 0x10($sp)
    jal ScrollingStripMake
     sw $zero, 0x14($sp)
    addu $a0, $s1, $zero
    j 18f
     li $a1, 0x5
5:
    jal TrackMake
     addu $a0, $s1, $zero
    lui $a0, %hi(course_4_strip)
    addiu $a0, $a0, %lo(course_4_strip)
    addu $a1, $s1, $zero
    li $a2, -0x4
    addu $a3, $zero, $zero
    sw $zero, 0x10($sp)
    jal ScrollingStripMake
     sw $zero, 0x14($sp)
    addu $a0, $s1, $zero
    j 18f
     li $a1, 0xA
6:
    jal TrackMake
     addu $a0, $s1, $zero
    j 19f
     nop
7:
    lui $a0, %hi(course_6_strip_first)
    addiu $a0, $a0, %lo(course_6_strip_first)
    addu $a1, $s1, $zero
    addu $a2, $zero, $zero
    li $a3, 0x4
    sw $zero, 0x10($sp)
    jal ScrollingStripMake
     sw $zero, 0x14($sp)
    lui $a0, %hi(course_6_strip_second)
    addiu $a0, $a0, %lo(course_6_strip_second)
    addu $a1, $s1, $zero
    addu $a2, $zero, $zero
    li $a3, 0x4
    li $v0, 0x1
    sw $v0, 0x10($sp)
    jal ScrollingStripMake
     sw $zero, 0x14($sp)
    lui $a0, %hi(course_6_strip_third)
    addiu $a0, $a0, %lo(course_6_strip_third)
    addu $a1, $s1, $zero
    li $a2, 0x4
    addu $a3, $zero, $zero
    li $v0, 0x2
    sw $v0, 0x10($sp)
    jal ScrollingStripMake
     sw $zero, 0x14($sp)
    jal TrackMake
     addu $a0, $s1, $zero
    addu $a0, $s1, $zero
    j 18f
     li $a1, 0x1
8:
    lui $a0, %hi(course_7_strip_first)
    addiu $a0, $a0, %lo(course_7_strip_first)
    addu $a1, $s1, $zero
    addu $a2, $zero, $zero
    li $a3, 0x4
    sw $zero, 0x10($sp)
    jal ScrollingStripMake
     sw $zero, 0x14($sp)
    lui $a0, %hi(course_7_strip_second)
    addiu $a0, $a0, %lo(course_7_strip_second)
    addu $a1, $s1, $zero
    addu $a2, $zero, $zero
    li $a3, 0x4
    li $v0, 0x1
    sw $v0, 0x10($sp)
    jal ScrollingStripMake
     sw $zero, 0x14($sp)
    lui $a0, %hi(course_7_strip_third)
    addiu $a0, $a0, %lo(course_7_strip_third)
    addu $a1, $s1, $zero
    li $a2, 0x4
    addu $a3, $zero, $zero
    li $v0, 0x2
    sw $v0, 0x10($sp)
    jal ScrollingStripMake
     sw $zero, 0x14($sp)
    jal TrackMake
     addu $a0, $s1, $zero
    addu $a0, $s1, $zero
    j 18f
     li $a1, 0x2
9:
    jal TrackMake
     addu $a0, $s1, $zero
    lui $a0, %hi(course_8_strip_first)
    addiu $a0, $a0, %lo(course_8_strip_first)
    addu $a1, $s1, $zero
    li $a2, 0x4
    addu $a3, $zero, $zero
    li $v0, 0x1
    sw $v0, 0x10($sp)
    jal ScrollingStripMake
     sw $zero, 0x14($sp)
    lui $a0, %hi(course_8_strip_second)
    addiu $a0, $a0, %lo(course_8_strip_second)
    addu $a1, $s1, $zero
    addu $a2, $zero, $zero
    li $a3, 0x4
    li $v0, 0x2
    sw $v0, 0x10($sp)
    jal ScrollingStripMake
     sw $zero, 0x14($sp)
    lui $a0, %hi(course_8_strip_third)
    addiu $a0, $a0, %lo(course_8_strip_third)
    addu $a1, $s1, $zero
    li $a2, 0x4
    addu $a3, $zero, $zero
    li $v0, 0x3
    j 16f
     sw $v0, 0x10($sp)
10:
    jal TrackMake
     addu $a0, $s1, $zero
    addu $a0, $s1, $zero
    j 18f
     li $a1, 0xB
11:
    jal TrackMake
     addu $a0, $s1, $zero
    addu $a0, $s1, $zero
    j 18f
     li $a1, 0x8
12:
    jal TrackMake
     addu $a0, $s1, $zero
    addu $a0, $s1, $zero
    j 18f
     li $a1, 0x9
13:
    jal TrackMake
     addu $a0, $s1, $zero
    lui $a0, %hi(course_strip_down_first)
    addiu $a0, $a0, %lo(course_strip_down_first)
    j 15f
     addu $a1, $s1, $zero
14:
    jal TrackMake
     addu $a0, $s1, $zero
    lui $a0, %hi(course_strip_down_second)
    addiu $a0, $a0, %lo(course_strip_down_second)
    addu $a1, $s1, $zero
15:
    addu $a2, $zero, $zero
    li $a3, -0x4
    sw $zero, 0x10($sp)
16:
    jal ScrollingStripMake
     sw $zero, 0x14($sp)
    j 19f
     nop
17:
    jal TrackMake
     addu $a0, $s1, $zero
    addu $a0, $s1, $zero
    li $a1, 0x7
18:
    jal PictureBoardsMake
     nop
19:
    lw $ra, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28
.section .rodata.CourseSceneryMake_table, "a", @progbits
CourseSceneryMake_table:
    .word 1b
    .word 2b
    .word 3b
    .word 4b
    .word 5b
    .word 6b
    .word 7b
    .word 8b
    .word 9b
    .word 10b
    .word 11b
    .word 12b
    .word 13b
    .word 14b
    .word 17b
    .word 17b

# @routine 80049BFC CourseLeapingSpriteMake
# WHAT IT DOES: Puts the leaping sprite on the course.
# HOW: Only in mode 0.
# Entry: nothing. Exit: nothing.
.section .text.CourseLeapingSpriteMake, "ax", @progbits
.globl CourseLeapingSpriteMake
CourseLeapingSpriteMake:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneMemory
     nop
    lbu $v0, 0x7A($v0)
    bne $v0, $zero, 1f
     addu $a1, $zero, $zero
    lui $a0, %hi(LeapingSpriteLoad)
    addiu $a0, $a0, %lo(LeapingSpriteLoad)
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xD3
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80049C38 CourseCoinsMake
# WHAT IT DOES: Puts the coins on the course.
# HOW: Unless the race is to have none.
# Entry: the course. Exit: nothing.
.section .text.CourseCoinsMake, "ax", @progbits
.globl CourseCoinsMake
CourseCoinsMake:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $v0, 0x83($v0)
    bne $v0, $zero, 1f
     nop
    jal PlacedCoinsMake
     addu $a0, $s0, $zero
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80049C70 CourseItemBoxesMake
# WHAT IT DOES: Puts the item boxes on the course.
# HOW: Unless the race is to have none.
# Entry: the course. Exit: nothing.
.section .text.CourseItemBoxesMake, "ax", @progbits
.globl CourseItemBoxesMake
CourseItemBoxesMake:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $v0, 0x84($v0)
    bne $v0, $zero, 1f
     nop
    jal ItemBoxesMake
     addu $a0, $s0, $zero
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80049CA8 CourseThingsMake
# WHAT IT DOES: Puts everything on a course that acts by itself.
# HOW: A goal gate for each rider, the lift, coins and boxes, and what only this course has, much of it in the course's
#   own overlay. The four small courses 3, 7, 11 and 12 have lying items, and course 13 things of its own, in place of
#   coins and boxes, but not in mode 8.
# Entry: the course, how many riders. Exit: the race's count of gates to wait for.
# @table 8009E828 CourseThingsMake_table
.section .text.CourseThingsMake, "ax", @progbits
.globl CourseThingsMake
CourseThingsMake:
    addiu $sp, $sp, -0xA0
    sw $s3, 0x94($sp)
    addu $s3, $a0, $zero
    sw $s2, 0x90($sp)
    addu $s2, $a1, $zero
    sw $ra, 0x98($sp)
    sw $s1, 0x8C($sp)
    jal SceneMemory
     sw $s0, 0x88($sp)
    addu $s1, $v0, $zero
    sltiu $v0, $s3, 0x10
    beq $v0, $zero, 60f
     sll $v0, $s3, 2
    lui $at, %hi(CourseThingsMake_table)
    addu $at, $at, $v0
    lw $v0, %lo(CourseThingsMake_table)($at)
    jr $v0
     nop
1:
    blez $s2, 3f
     addu $s0, $zero, $zero
2:
    lbu $v0, 0x60($s1)
    addu $a0, $s0, $zero
    addiu $s0, $s0, 0x1
    addiu $v0, $v0, 0x1
    jal GoalGateMake
     sb $v0, 0x60($s1)
    slt $v0, $s0, $s2
    bne $v0, $zero, 2b
     nop
3:
    jal CourseLeapingSpriteMake
     nop
    lui $a0, %hi(ClingingGhostDraw)
    addiu $a0, $a0, %lo(ClingingGhostDraw)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xD3
    lui $a0, %hi(LeapingModelLoad)
    addiu $a0, $a0, %lo(LeapingModelLoad)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xD3
    lui $a0, %hi(LiftGateLoad)
    addiu $a0, $a0, %lo(LiftGateLoad)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xD3
    lui $a0, %hi(StartGateInit)
    addiu $a0, $a0, %lo(StartGateInit)
    j 35f
     addu $a1, $zero, $zero
4:
    blez $s2, 6f
     addu $s0, $zero, $zero
5:
    lbu $v0, 0x60($s1)
    addu $a0, $s0, $zero
    addiu $s0, $s0, 0x1
    addiu $v0, $v0, 0x1
    jal GoalGateMake
     sb $v0, 0x60($s1)
    slt $v0, $s0, $s2
    bne $v0, $zero, 5b
     nop
6:
    jal CourseCoinsMake
     addu $a0, $s3, $zero
    jal CourseItemBoxesMake
     addu $a0, $s3, $zero
    lui $a0, %hi(LiftGateLoad)
    addiu $a0, $a0, %lo(LiftGateLoad)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xD3
    lui $a0, %hi(StartGateInit)
    addiu $a0, $a0, %lo(StartGateInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xD3
    addu $a0, $s3, $zero
    jal PictureBoardsMake
     li $a1, 0x4
    jal CourseLeapingSpriteMake
     nop
    j 60f
     nop
7:
    blez $s2, 9f
     addu $s0, $zero, $zero
8:
    lbu $v0, 0x60($s1)
    addu $a0, $s0, $zero
    addiu $s0, $s0, 0x1
    addiu $v0, $v0, 0x1
    jal GoalGateMake
     sb $v0, 0x60($s1)
    slt $v0, $s0, $s2
    bne $v0, $zero, 8b
     nop
9:
    lbu $v1, 0x7A($s1)
    li $v0, 0xB
    beq $v1, $v0, 10f
     addu $a0, $s3, $zero
    jal CourseCoinsMake
     addu $a0, $s3, $zero
    jal CourseItemBoxesMake
     addu $a0, $s3, $zero
    jal HoppersMake
     nop
    jal CourseLeapingSpriteMake
     nop
    addu $a0, $s3, $zero
10:
    jal PictureBoardsMake
     li $a1, 0x3
    j 57f
     nop
11:
    blez $s2, 13f
     addu $s0, $zero, $zero
12:
    lbu $v0, 0x60($s1)
    addu $a0, $s0, $zero
    addiu $s0, $s0, 0x1
    addiu $v0, $v0, 0x1
    jal GoalGateMake
     sb $v0, 0x60($s1)
    slt $v0, $s0, $s2
    bne $v0, $zero, 12b
     nop
13:
    lui $a0, %hi(LiftGateLoad)
    addiu $a0, $a0, %lo(LiftGateLoad)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xD3
    lbu $v1, 0x7A($s1)
    li $v0, 0x8
    bne $v1, $v0, 14f
     nop
    jal CourseCoinsMake
     addu $a0, $s3, $zero
    jal CourseItemBoxesMake
     addu $a0, $s3, $zero
    j 58f
     nop
14:
    jal LyingItemsMake
     li $a0, 0x1
    j 58f
     nop
15:
    blez $s2, 17f
     addu $s0, $zero, $zero
16:
    lbu $v0, 0x60($s1)
    addu $a0, $s0, $zero
    addiu $s0, $s0, 0x1
    addiu $v0, $v0, 0x1
    jal GoalGateMake
     sb $v0, 0x60($s1)
    slt $v0, $s0, $s2
    bne $v0, $zero, 16b
     nop
17:
    lui $a0, %hi(ClingingGhostDraw)
    addiu $a0, $a0, %lo(ClingingGhostDraw)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x32
    lui $a0, %hi(LiftGateLoad)
    addiu $a0, $a0, %lo(LiftGateLoad)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xD3
    lui $a0, %hi(ThrownThingMakerStart)
    addiu $a0, $a0, %lo(ThrownThingMakerStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5E
    jal CourseCoinsMake
     addu $a0, $s3, $zero
    jal CourseItemBoxesMake
     addu $a0, $s3, $zero
    j 58f
     nop
18:
    blez $s2, 20f
     addu $s0, $zero, $zero
19:
    lbu $v0, 0x60($s1)
    addu $a0, $s0, $zero
    addiu $s0, $s0, 0x1
    addiu $v0, $v0, 0x1
    jal GoalGateMake
     sb $v0, 0x60($s1)
    slt $v0, $s0, $s2
    bne $v0, $zero, 19b
     nop
20:
    jal CourseCoinsMake
     addu $a0, $s3, $zero
    jal CourseItemBoxesMake
     addu $a0, $s3, $zero
    lui $a0, %hi(LiftGateLoad)
    addiu $a0, $a0, %lo(LiftGateLoad)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xD3
    addu $a0, $s3, $zero
    jal PictureBoardsMake
     li $a1, 0x6
    lui $a0, %hi(StartGateInit)
    addiu $a0, $a0, %lo(StartGateInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xD3
    lui $a0, %hi(RollerMakerSetUp)
    addiu $a0, $a0, %lo(RollerMakerSetUp)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x31
    lui $a0, %hi(LineSoundSetUp)
    addiu $a0, $a0, %lo(LineSoundSetUp)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    j 31f
     li $a3, 0xF0
21:
    blez $s2, 23f
     addu $s0, $zero, $zero
22:
    lbu $v0, 0x60($s1)
    addu $a0, $s0, $zero
    addiu $s0, $s0, 0x1
    addiu $v0, $v0, 0x1
    jal GoalGateMake
     sb $v0, 0x60($s1)
    slt $v0, $s0, $s2
    bne $v0, $zero, 22b
     nop
23:
    jal RiddenSlabMake
     addu $a0, $zero, $zero
    jal RiddenSlabMake
     li $a0, 0x1
    jal CourseCoinsMake
     addu $a0, $s3, $zero
    jal CourseItemBoxesMake
     addu $a0, $s3, $zero
    lui $a0, %hi(LiftGateLoad)
    addiu $a0, $a0, %lo(LiftGateLoad)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xD3
    jal SnatchersAndGunMake
     nop
    jal CourseLeapingSpriteMake
     nop
    j 58f
     nop
24:
    jal RiddenSlabMake
     li $a0, 0x2
    jal RiddenSlabMake
     li $a0, 0x3
    lbu $v1, 0x7A($s1)
    li $v0, 0x8
    beq $v1, $v0, 56f
     nop
    jal LyingItemsMake
     addu $a0, $zero, $zero
    j 57f
     nop
25:
    blez $s2, 27f
     addu $s0, $zero, $zero
26:
    lbu $v0, 0x60($s1)
    addu $a0, $s0, $zero
    addiu $s0, $s0, 0x1
    addiu $v0, $v0, 0x1
    jal GoalGateMake
     sb $v0, 0x60($s1)
    slt $v0, $s0, $s2
    bne $v0, $zero, 26b
     nop
27:
    jal CourseCoinsMake
     addu $a0, $s3, $zero
    jal CourseItemBoxesMake
     addu $a0, $s3, $zero
    lui $a0, %hi(StartGateInit)
    addiu $a0, $a0, %lo(StartGateInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xD3
    lui $a0, %hi(ClingingGhostDraw)
    addiu $a0, $a0, %lo(ClingingGhostDraw)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xD3
    jal SpringPostsMake
     nop
    lui $a0, %hi(TumblingFlyerMakerSetUp)
    addiu $a0, $a0, %lo(TumblingFlyerMakerSetUp)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xC7
    jal SlidingDoorsMake
     nop
    jal CourseLeapingSpriteMake
     nop
    j 60f
     nop
28:
    blez $s2, 30f
     addu $s0, $zero, $zero
29:
    lbu $v0, 0x60($s1)
    addu $a0, $s0, $zero
    addiu $s0, $s0, 0x1
    addiu $v0, $v0, 0x1
    jal GoalGateMake
     sb $v0, 0x60($s1)
    slt $v0, $s0, $s2
    bne $v0, $zero, 29b
     nop
30:
    jal CourseCoinsMake
     addu $a0, $s3, $zero
    jal CourseItemBoxesMake
     addu $a0, $s3, $zero
    lui $a0, %hi(ClingingGhostMakerStart)
    addiu $a0, $a0, %lo(ClingingGhostMakerStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xC8
    lui $a0, %hi(LiftGateLoad)
    addiu $a0, $a0, %lo(LiftGateLoad)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xD3
    lui $a0, %hi(StartGateInit)
    addiu $a0, $a0, %lo(StartGateInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xD3
    lui $a0, %hi(SwingingThrowerLoad)
    addiu $a0, $a0, %lo(SwingingThrowerLoad)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x32
    lui $a0, %hi(PassingSpriteMakerStart)
    addiu $a0, $a0, %lo(PassingSpriteMakerStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x32
    jal RiddenSlabMake
     li $a0, 0x6
    jal RiddenSlabMake
     li $a0, 0x7
    jal BobbingSpritesMake
     addu $a0, $zero, $zero
    jal BobbingSpritesMake
     li $a0, 0x1
    jal BobbingSpritesMake
     li $a0, 0x2
    jal BobbingSpritesMake
     li $a0, 0x3
    jal BobbingSpritesMake
     li $a0, 0x4
    lui $a0, %hi(WakingLightsLoad)
    addiu $a0, $a0, %lo(WakingLightsLoad)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xD3
    lui $a0, %hi(WakingLightsSoundStart)
    addiu $a0, $a0, %lo(WakingLightsSoundStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    li $a3, 0xD3
31:
    jal TaskStart
     nop
    jal CourseLeapingSpriteMake
     nop
    j 60f
     nop
32:
    blez $s2, 34f
     addu $s0, $zero, $zero
33:
    lbu $v0, 0x60($s1)
    addu $a0, $s0, $zero
    addiu $s0, $s0, 0x1
    addiu $v0, $v0, 0x1
    jal GoalGateMake
     sb $v0, 0x60($s1)
    slt $v0, $s0, $s2
    bne $v0, $zero, 33b
     nop
34:
    jal RiddenSlabMake
     li $a0, 0x4
    lui $a0, %hi(LiftGateLoad)
    addiu $a0, $a0, %lo(LiftGateLoad)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xD3
    lui $a0, %hi(StartGateInit)
    addiu $a0, $a0, %lo(StartGateInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xD3
    lui $a0, %hi(PathFlyerMakerStart)
    addiu $a0, $a0, %lo(PathFlyerMakerStart)
    addu $a1, $zero, $zero
35:
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xD3
    jal CourseCoinsMake
     addu $a0, $s3, $zero
    jal CourseItemBoxesMake
     addu $a0, $s3, $zero
    j 60f
     nop
36:
    blez $s2, 38f
     addu $s0, $zero, $zero
37:
    lbu $v0, 0x60($s1)
    addu $a0, $s0, $zero
    addiu $s0, $s0, 0x1
    addiu $v0, $v0, 0x1
    jal GoalGateMake
     sb $v0, 0x60($s1)
    slt $v0, $s0, $s2
    bne $v0, $zero, 37b
     nop
38:
    lbu $v1, 0x7A($s1)
    li $v0, 0x8
    bne $v1, $v0, 39f
     nop
    jal CourseCoinsMake
     addu $a0, $s3, $zero
    jal CourseItemBoxesMake
     addu $a0, $s3, $zero
    j 40f
     nop
39:
    jal LyingItemsMake
     li $a0, 0x2
40:
    lui $a0, %hi(LiftGateLoad)
    addiu $a0, $a0, %lo(LiftGateLoad)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xD3
    lui $a0, %hi(StartGateInit)
    addiu $a0, $a0, %lo(StartGateInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xD3
    jal SnowfallMakeForRace
     nop
    jal RiddenSlabMake
     li $a0, 0x5
    j 60f
     nop
41:
    blez $s2, 43f
     addu $s0, $zero, $zero
42:
    lbu $v0, 0x60($s1)
    addu $a0, $s0, $zero
    addiu $s0, $s0, 0x1
    addiu $v0, $v0, 0x1
    jal GoalGateMake
     sb $v0, 0x60($s1)
    slt $v0, $s0, $s2
    bne $v0, $zero, 42b
     nop
43:
    lbu $v1, 0x7A($s1)
    li $v0, 0x8
    bne $v1, $v0, 44f
     nop
    jal CourseCoinsMake
     addu $a0, $s3, $zero
    jal CourseItemBoxesMake
     addu $a0, $s3, $zero
    j 45f
     nop
44:
    jal LyingItemsMake
     li $a0, 0x3
45:
    lui $a0, %hi(LiftGateLoad)
    addiu $a0, $a0, %lo(LiftGateLoad)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xD3
    lui $a0, %hi(StartGateInit)
    addiu $a0, $a0, %lo(StartGateInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xD3
    lui $a0, %hi(ClingingGhostDraw)
    addiu $a0, $a0, %lo(ClingingGhostDraw)
    j 59f
     addu $a1, $zero, $zero
46:
    blez $s2, 48f
     addu $s0, $zero, $zero
47:
    lbu $v0, 0x60($s1)
    addu $a0, $s0, $zero
    addiu $s0, $s0, 0x1
    addiu $v0, $v0, 0x1
    jal GoalGateMake
     sb $v0, 0x60($s1)
    slt $v0, $s0, $s2
    bne $v0, $zero, 47b
     nop
48:
    lbu $v1, 0x7A($s1)
    li $v0, 0x8
    bne $v1, $v0, 49f
     nop
    jal CourseCoinsMake
     addu $a0, $s3, $zero
    jal CourseItemBoxesMake
     addu $a0, $s3, $zero
    j 50f
     nop
49:
    jal TargetBoardsMake
     addu $a0, $s3, $zero
50:
    lui $a0, %hi(LiftGateLoad)
    addiu $a0, $a0, %lo(LiftGateLoad)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xD3
    lui $a0, %hi(StartGateInit)
    addiu $a0, $a0, %lo(StartGateInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xD3
    lui $a0, %hi(TurningModelSetUp)
    addiu $a0, $a0, %lo(TurningModelSetUp)
    j 59f
     addu $a1, $zero, $zero
51:
    blez $s2, 53f
     addu $s0, $zero, $zero
52:
    lbu $v0, 0x60($s1)
    addu $a0, $s0, $zero
    addiu $s0, $s0, 0x1
    addiu $v0, $v0, 0x1
    jal GoalGateMake
     sb $v0, 0x60($s1)
    slt $v0, $s0, $s2
    bne $v0, $zero, 52b
     nop
53:
    lbu $v1, 0x7A($s1)
    li $v0, 0x8
    beq $v1, $v0, 56f
     nop
    j 57f
     nop
54:
    blez $s2, 56f
     addu $s0, $zero, $zero
55:
    lbu $v0, 0x60($s1)
    addu $a0, $s0, $zero
    addiu $s0, $s0, 0x1
    addiu $v0, $v0, 0x1
    jal GoalGateMake
     sb $v0, 0x60($s1)
    slt $v0, $s0, $s2
    bne $v0, $zero, 55b
     nop
56:
    jal CourseCoinsMake
     addu $a0, $s3, $zero
    jal CourseItemBoxesMake
     addu $a0, $s3, $zero
57:
    lui $a0, %hi(LiftGateLoad)
    addiu $a0, $a0, %lo(LiftGateLoad)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xD3
58:
    lui $a0, %hi(StartGateInit)
    addiu $a0, $a0, %lo(StartGateInit)
    addu $a1, $zero, $zero
59:
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xD3
60:
    lw $ra, 0x98($sp)
    lw $s3, 0x94($sp)
    lw $s2, 0x90($sp)
    lw $s1, 0x8C($sp)
    lw $s0, 0x88($sp)
    jr $ra
     addiu $sp, $sp, 0xA0
.section .rodata.CourseThingsMake_table, "a", @progbits
CourseThingsMake_table:
    .word 1b
    .word 4b
    .word 7b
    .word 11b
    .word 15b
    .word 18b
    .word 21b
    .word 24b
    .word 25b
    .word 28b
    .word 32b
    .word 36b
    .word 41b
    .word 46b
    .word 51b
    .word 54b
