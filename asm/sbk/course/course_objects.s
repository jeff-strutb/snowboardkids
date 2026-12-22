# What stands and moves on each course, and the colour of its distance.

.set noreorder
.set noat
.set nomacro

# @routine 80044294 CourseMakeObjects
# WHAT IT DOES: Makes the objects of the race's course and sets the colour its
#   distance fades into.
# HOW: Each course has its list written out. The coins and the boxes are left
#   out in the skill games and the shown lessons, and with more than one view
#   when course_coins_off or course_boxes_off turns them off. The skill games add their own
#   targets on courses 0, 1 and 9.
# Entry: nothing; the race's globals are set. Exit: nothing.
# @table 800E11C8 CourseMakeObjects_table
.section .text.CourseMakeObjects, "ax", @progbits
.globl CourseMakeObjects
CourseMakeObjects:
    addiu $sp, $sp, -0x30
    lui $t8, %hi(player_count)
    lbu $t8, %lo(player_count)($t8)
    li $t6, 0x1
    li $t7, 0x1
    li $at, 0x1
    sw $ra, 0x24($sp)
    sw $s0, 0x20($sp)
    sw $t7, 0x28($sp)
    beq $t8, $at, 2f
     sw $t6, 0x2C($sp)
    lui $t9, %hi(course_boxes_off)
    lbu $t9, %lo(course_boxes_off)($t9)
    lui $t0, %hi(course_coins_off)
    beq $t9, $zero, 1f
     nop
    sw $zero, 0x28($sp)
1:
    lbu $t0, %lo(course_coins_off)($t0)
    nop
    beq $t0, $zero, 2f
     nop
    sw $zero, 0x2C($sp)
2:
    lui $t1, %hi(course)
    lhu $t1, %lo(course)($t1)
    nop
    sltiu $at, $t1, 0xA
    beq $at, $zero, 46f
     sll $t1, $t1, 2
    lui $at, %hi(CourseMakeObjects_table)
    addu $at, $at, $t1
    lw $t1, %lo(CourseMakeObjects_table)($at)
    nop
    jr $t1
     nop
3:
    lui $a0, %hi(SceneryInit)
    addiu $a0, $a0, %lo(SceneryInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(CourseModelsInit)
    addiu $a0, $a0, %lo(CourseModelsInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(GateInit)
    addiu $a0, $a0, %lo(GateInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $s0, %hi(GoalGateInit)
    addiu $s0, $s0, %lo(GoalGateInit)
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     move $a3, $zero
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x1
    lui $a0, %hi(WaterInit)
    addiu $a0, $a0, %lo(WaterInit)
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     move $a3, $zero
    lui $t2, %hi(menu_mode)
    lbu $t2, %lo(menu_mode)($t2)
    lui $t3, %hi(opening_scene_on)
    bne $t2, $zero, 5f
     nop
    lbu $t3, %lo(opening_scene_on)($t3)
    lui $t4, %hi(lesson_tried)
    bne $t3, $zero, 5f
     nop
    lbu $t4, %lo(lesson_tried)($t4)
    lui $t5, %hi(lesson_shown)
    bne $t4, $zero, 5f
     nop
    lbu $t5, %lo(lesson_shown)($t5)
    lw $t6, 0x2C($sp)
    bne $t5, $zero, 5f
     nop
    beq $t6, $zero, 4f
     lui $a0, %hi(CoinsInit)
    addiu $a0, $a0, %lo(CoinsInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
4:
    lw $t7, 0x28($sp)
    lui $s0, %hi(ItemBoxInit)
    beq $t7, $zero, 5f
     addiu $s0, $s0, %lo(ItemBoxInit)
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     move $a3, $zero
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x1
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x2
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x3
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x4
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x5
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x3F
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x4E
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x4F
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x50
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x51
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x52
5:
    lui $t8, %hi(menu_mode)
    lbu $t8, %lo(menu_mode)($t8)
    li $v1, 0x1
    bne $v1, $t8, 7f
     lui $v0, %hi(skill_game)
    lbu $v0, %lo(skill_game)($v0)
    lui $a0, %hi(CourseFansInit)
    bne $v0, $zero, 6f
     addiu $a0, $a0, %lo(CourseFansInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $v0, %hi(skill_game)
    lbu $v0, %lo(skill_game)($v0)
    li $v1, 0x1
6:
    bne $v1, $v0, 7f
     lui $a0, %hi(TargetSnowmenInit)
    addiu $a0, $a0, %lo(TargetSnowmenInit)
    move $a1, $zero
    jal ObjectMake
     move $a2, $v1
    li $v1, 0x1
7:
    lui $t9, %hi(menu_mode)
    lbu $t9, %lo(menu_mode)($t9)
    lui $t0, %hi(skill_game)
    bne $v1, $t9, 8f
     lui $a0, %hi(StandingSpritesInit)
    lbu $t0, %lo(skill_game)($t0)
    nop
    beq $v1, $t0, 9f
8:
     addiu $a0, $a0, %lo(StandingSpritesInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
9:
    li $a0, 0x80
    li $a1, 0xC0
    jal FogSetThin
     li $a2, 0xFF
    b 46f
     nop
10:
    lui $a0, %hi(SceneryInit)
    addiu $a0, $a0, %lo(SceneryInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(StandingSpritesInit)
    addiu $a0, $a0, %lo(StandingSpritesInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $t1, 0xEA17                      # 0xEA17F202
    ori $t1, $t1, 0xF202
    lui $a1, 0xF682                      # 0xF682AF46
    lui $a2, 0xEB74                      # 0xEB74F202
    lui $a3, 0xF82B                      # 0xF82BAF46
    ori $a3, $a3, 0xAF46
    ori $a2, $a2, 0xF202
    ori $a1, $a1, 0xAF46
    sw $t1, 0x10($sp)
    jal PenguinMake
     li $a0, 0x17
    lui $t2, 0xEA58                      # 0xEA58F202
    ori $t2, $t2, 0xF202
    lui $a1, 0xF706                      # 0xF7062F46
    lui $a2, 0xE897                      # 0xE897F202
    lui $a3, 0xF5C8                      # 0xF5C82F46
    ori $a3, $a3, 0x2F46
    ori $a2, $a2, 0xF202
    ori $a1, $a1, 0x2F46
    sw $t2, 0x10($sp)
    jal PenguinMake
     li $a0, 0x17
    lui $t3, 0xE792                      # 0xE7927202
    ori $t3, $t3, 0x7202
    lui $a1, 0xF45B                      # 0xF45B2F46
    lui $a2, 0xE876                      # 0xE876F202
    lui $a3, 0xF650                      # 0xF6502F46
    ori $a3, $a3, 0x2F46
    ori $a2, $a2, 0xF202
    ori $a1, $a1, 0x2F46
    sw $t3, 0x10($sp)
    jal PenguinMake
     li $a0, 0x17
    lui $t4, 0xE61F                      # 0xE61F7202
    ori $t4, $t4, 0x7202
    lui $a1, 0xF53F                      # 0xF53F2F46
    lui $a2, 0xE598                      # 0xE5987202
    lui $a3, 0xF2E4                      # 0xF2E4AF46
    ori $a3, $a3, 0xAF46
    ori $a2, $a2, 0x7202
    ori $a1, $a1, 0x2F46
    sw $t4, 0x10($sp)
    jal PenguinMake
     li $a0, 0x17
    lui $t5, 0xE3AF                      # 0xE3AF7202
    ori $t5, $t5, 0x7202
    lui $a1, 0xF2BD                      # 0xF2BDAF46
    lui $a2, 0xE548                      # 0xE548F202
    lui $a3, 0xF3AE                      # 0xF3AE2F46
    ori $a3, $a3, 0x2F46
    ori $a2, $a2, 0xF202
    ori $a1, $a1, 0xAF46
    sw $t5, 0x10($sp)
    jal PenguinMake
     li $a0, 0x17
    lui $t6, 0xE56E                      # 0xE56EEC94
    ori $t6, $t6, 0xEC94
    lui $a1, 0xF25E                      # 0xF25E41BF
    lui $a2, 0xE5FB                      # 0xE5FB38EE
    lui $a3, 0xF316                      # 0xF3169B57
    ori $a3, $a3, 0x9B57
    ori $a2, $a2, 0x38EE
    ori $a1, $a1, 0x41BF
    sw $t6, 0x10($sp)
    jal PenguinMake
     li $a0, 0x17
    lui $t7, 0xE700                      # 0xE70079E8
    ori $t7, $t7, 0x79E8
    lui $a1, 0xF50D                      # 0xF50D1255
    lui $a2, 0xE703                      # 0xE7032BEC
    lui $a3, 0xF2E8                      # 0xF2E89861
    ori $a3, $a3, 0x9861
    ori $a2, $a2, 0x2BEC
    ori $a1, $a1, 0x1255
    sw $t7, 0x10($sp)
    jal PenguinMake
     li $a0, 0x17
    lui $t8, 0xE9A4                      # 0xE9A4FC34
    ori $t8, $t8, 0xFC34
    lui $a1, 0xF3EF                      # 0xF3EFF851
    lui $a2, 0xE8BC                      # 0xE8BCCFE0
    lui $a3, 0xF565                      # 0xF5650CCB
    ori $a3, $a3, 0xCCB
    ori $a2, $a2, 0xCFE0
    ori $a1, $a1, 0xF851
    sw $t8, 0x10($sp)
    jal PenguinMake
     li $a0, 0x17
    lui $t9, 0xEBF8                      # 0xEBF8B05E
    ori $t9, $t9, 0xB05E
    lui $a1, 0xF6BE                      # 0xF6BEB9D1
    lui $a2, 0xEA69                      # 0xEA69C4DE
    lui $a3, 0xF6F1                      # 0xF6F1B095
    ori $a3, $a3, 0xB095
    ori $a2, $a2, 0xC4DE
    ori $a1, $a1, 0xB9D1
    sw $t9, 0x10($sp)
    jal PenguinMake
     li $a0, 0x17
    lui $a0, %hi(CourseModelsInit)
    addiu $a0, $a0, %lo(CourseModelsInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $s0, %hi(ScrollingStripInit)
    addiu $s0, $s0, %lo(ScrollingStripInit)
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x6
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x7
    lui $a0, %hi(SlabInit)
    addiu $a0, $a0, %lo(SlabInit)
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     move $a3, $zero
    lui $a0, %hi(PlacedModelsInit)
    addiu $a0, $a0, %lo(PlacedModelsInit)
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     move $a3, $zero
    lui $a0, %hi(GateInit)
    addiu $a0, $a0, %lo(GateInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $s0, %hi(BoulderMakerUpdate)
    addiu $s0, $s0, %lo(BoulderMakerUpdate)
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     move $a3, $zero
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x1
    lui $a0, %hi(GoalGateInit)
    addiu $a0, $a0, %lo(GoalGateInit)
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x1
    lui $v0, %hi(menu_mode)
    lbu $v0, %lo(menu_mode)($v0)
    lui $t0, %hi(lesson_shown)
    bne $v0, $zero, 13f
     li $at, 0x1
    lbu $t0, %lo(lesson_shown)($t0)
    lw $t1, 0x2C($sp)
    bne $t0, $zero, 13f
     li $at, 0x1
    beq $t1, $zero, 11f
     lui $a0, %hi(CoinsInit)
    addiu $a0, $a0, %lo(CoinsInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
11:
    lw $t2, 0x28($sp)
    lui $s0, %hi(ItemBoxInit)
    beq $t2, $zero, 12f
     addiu $s0, $s0, %lo(ItemBoxInit)
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x6
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x7
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x8
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x9
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0xA
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0xB
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0xC
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0xD
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x53
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x54
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x55
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x56
12:
    lui $a1, 0x2290                      # 0x2290CDA1
    lui $a2, 0xC5F8                      # 0xC5F82815
    ori $a2, $a2, 0x2815
    ori $a1, $a1, 0xCDA1
    li $a0, 0x59
    jal SwayingSnowmanMake
     li $a3, 0xAF0
    lui $v0, %hi(menu_mode)
    lbu $v0, %lo(menu_mode)($v0)
    nop
    li $at, 0x1
13:
    bne $v0, $at, 15f
     lui $v0, %hi(skill_game)
    lbu $v0, %lo(skill_game)($v0)
    lui $a0, %hi(CourseFansInit)
    bne $v0, $zero, 14f
     addiu $a0, $a0, %lo(CourseFansInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $v0, %hi(skill_game)
    lbu $v0, %lo(skill_game)($v0)
    nop
14:
    li $at, 0x1
    bne $v0, $at, 15f
     lui $a0, %hi(TargetSnowmenInit)
    addiu $a0, $a0, %lo(TargetSnowmenInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x1
15:
    li $a0, 0xFF
    li $a1, 0x80
    jal FogSetThin
     move $a2, $zero
    b 46f
     nop
16:
    lui $a0, %hi(SceneryInit)
    addiu $a0, $a0, %lo(SceneryInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(CourseModelsInit)
    addiu $a0, $a0, %lo(CourseModelsInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(GateInit)
    addiu $a0, $a0, %lo(GateInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(ScrollingStripInit)
    addiu $a0, $a0, %lo(ScrollingStripInit)
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x2
    lui $s0, %hi(GateSignInit)
    addiu $s0, $s0, %lo(GateSignInit)
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     move $a3, $zero
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x1
    lui $t3, %hi(menu_mode)
    lbu $t3, %lo(menu_mode)($t3)
    lui $t4, %hi(lesson_shown)
    bne $t3, $zero, 19f
     move $a0, $zero
    lbu $t4, %lo(lesson_shown)($t4)
    lw $t5, 0x2C($sp)
    bne $t4, $zero, 19f
     move $a0, $zero
    beq $t5, $zero, 17f
     lui $a0, %hi(CoinsInit)
    addiu $a0, $a0, %lo(CoinsInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
17:
    lw $t6, 0x28($sp)
    lui $s0, %hi(ItemBoxInit)
    beq $t6, $zero, 18f
     addiu $s0, $s0, %lo(ItemBoxInit)
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0xE
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0xF
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x10
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x11
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x12
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x13
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x14
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x42
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x57
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x58
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x59
18:
    move $a0, $zero
19:
    move $a1, $zero
    jal FogSetThin
     li $a2, 0x32
    b 46f
     nop
20:
    lui $a0, %hi(SceneryInit)
    addiu $a0, $a0, %lo(SceneryInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(CourseModelsInit)
    addiu $a0, $a0, %lo(CourseModelsInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(GateInit)
    addiu $a0, $a0, %lo(GateInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $s0, %hi(WaterInit)
    addiu $s0, $s0, %lo(WaterInit)
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x1
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x2
    lui $a0, %hi(GoalGateInit)
    addiu $a0, $a0, %lo(GoalGateInit)
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x1
    lui $a0, %hi(StillBoardsInit)
    addiu $a0, $a0, %lo(StillBoardsInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $t7, %hi(menu_mode)
    lbu $t7, %lo(menu_mode)($t7)
    lui $t8, %hi(lesson_shown)
    bne $t7, $zero, 22f
     nop
    lbu $t8, %lo(lesson_shown)($t8)
    lw $t9, 0x2C($sp)
    bne $t8, $zero, 22f
     nop
    beq $t9, $zero, 21f
     lui $a0, %hi(CoinsInit)
    addiu $a0, $a0, %lo(CoinsInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
21:
    lw $t0, 0x28($sp)
    lui $s0, %hi(ItemBoxInit)
    beq $t0, $zero, 22f
     addiu $s0, $s0, %lo(ItemBoxInit)
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x15
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x16
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x17
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x18
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x19
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x1A
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x1B
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x1C
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x1D
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x43
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x44
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x45
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x5A
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x5B
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x5C
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x5D
22:
    lui $t1, %hi(player_count)
    lbu $t1, %lo(player_count)($t1)
    li $at, 0x1
    bne $t1, $at, 23f
     lui $a0, %hi(HelicopterInit)
    addiu $a0, $a0, %lo(HelicopterInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
23:
    li $a0, 0x82
    li $a1, 0xAF
    jal FogSetThin
     li $a2, 0xFF
    b 46f
     nop
24:
    lui $a0, %hi(SceneryInit)
    addiu $a0, $a0, %lo(SceneryInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(CourseModelsInit)
    addiu $a0, $a0, %lo(CourseModelsInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(GateInit)
    addiu $a0, $a0, %lo(GateInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(MerryGoRoundInit)
    addiu $a0, $a0, %lo(MerryGoRoundInit)
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     move $a3, $zero
    lui $a0, %hi(BigWheelInit)
    addiu $a0, $a0, %lo(BigWheelInit)
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     move $a3, $zero
    lui $a0, %hi(TippingDiscInit)
    addiu $a0, $a0, %lo(TippingDiscInit)
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     move $a3, $zero
    lui $s0, %hi(ScrollingStripInit)
    addiu $s0, $s0, %lo(ScrollingStripInit)
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x4
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x5
    lui $a0, %hi(GoalGateInit)
    addiu $a0, $a0, %lo(GoalGateInit)
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x1
    lui $t2, %hi(menu_mode)
    lbu $t2, %lo(menu_mode)($t2)
    nop
    bne $t2, $zero, 26f
     lui $t3, %hi(lesson_shown)
    lbu $t3, %lo(lesson_shown)($t3)
    lw $t4, 0x2C($sp)
    bne $t3, $zero, 26f
     nop
    beq $t4, $zero, 25f
     lui $a0, %hi(CoinsInit)
    addiu $a0, $a0, %lo(CoinsInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
25:
    lw $t5, 0x28($sp)
    lui $s0, %hi(ItemBoxInit)
    beq $t5, $zero, 26f
     addiu $s0, $s0, %lo(ItemBoxInit)
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x1E
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x1F
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x20
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x21
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x22
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x23
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x24
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x25
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x26
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x5E
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x5F
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x60
26:
    lui $s0, %hi(BumperInit)
    addiu $s0, $s0, %lo(BumperInit)
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     move $a3, $zero
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x1
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x2
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x3
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x4
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x5
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x6
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x7
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x8
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x9
    move $a0, $zero
    move $a1, $zero
    jal FogSetThin
     li $a2, 0x40
    b 46f
     nop
27:
    lui $a0, %hi(SceneryInit)
    addiu $a0, $a0, %lo(SceneryInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $s0, %hi(ScrollingStripInit)
    addiu $s0, $s0, %lo(ScrollingStripInit)
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     move $a3, $zero
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x1
    lui $a0, %hi(CourseModelsInit)
    addiu $a0, $a0, %lo(CourseModelsInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(GoalGateInit)
    addiu $a0, $a0, %lo(GoalGateInit)
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x1
    lui $a0, %hi(GateInit)
    addiu $a0, $a0, %lo(GateInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $t6, %hi(menu_mode)
    lbu $t6, %lo(menu_mode)($t6)
    lui $t7, %hi(lesson_shown)
    bne $t6, $zero, 30f
     li $a0, 0xF0
    lbu $t7, %lo(lesson_shown)($t7)
    lw $t8, 0x2C($sp)
    bne $t7, $zero, 30f
     li $a0, 0xF0
    beq $t8, $zero, 28f
     lui $a0, %hi(CoinsInit)
    addiu $a0, $a0, %lo(CoinsInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
28:
    lw $t9, 0x28($sp)
    lui $s0, %hi(ItemBoxInit)
    beq $t9, $zero, 29f
     addiu $s0, $s0, %lo(ItemBoxInit)
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x27
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x28
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x29
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x2A
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x2B
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x2C
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x2D
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x2E
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x40
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x41
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x61
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x62
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x63
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x64
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x65
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x66
29:
    li $a0, 0xF0
30:
    li $a1, 0xE6
    jal FogSetThin
     li $a2, 0xBE
    b 46f
     nop
31:
    lui $a0, %hi(SceneryInit)
    addiu $a0, $a0, %lo(SceneryInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(SnowfallInit)
    addiu $a0, $a0, %lo(SnowfallInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x1
    lui $a0, %hi(CourseModelsInit)
    addiu $a0, $a0, %lo(CourseModelsInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(GateInit)
    addiu $a0, $a0, %lo(GateInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(StillBoardsInit)
    addiu $a0, $a0, %lo(StillBoardsInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $s0, %hi(LeapingSpriteInit)
    addiu $s0, $s0, %lo(LeapingSpriteInit)
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     move $a3, $zero
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x1
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x2
    lui $a0, %hi(GoalGateInit)
    addiu $a0, $a0, %lo(GoalGateInit)
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x1
    lui $t0, %hi(menu_mode)
    lbu $t0, %lo(menu_mode)($t0)
    lui $t1, %hi(lesson_shown)
    bne $t0, $zero, 33f
     nop
    lbu $t1, %lo(lesson_shown)($t1)
    lw $t2, 0x2C($sp)
    bne $t1, $zero, 33f
     nop
    beq $t2, $zero, 32f
     lui $a0, %hi(CoinsInit)
    addiu $a0, $a0, %lo(CoinsInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
32:
    lw $t3, 0x28($sp)
    lui $s0, %hi(ItemBoxInit)
    beq $t3, $zero, 33f
     addiu $s0, $s0, %lo(ItemBoxInit)
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x2F
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x30
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x31
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x32
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x33
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x34
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x35
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x36
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x67
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x68
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x69
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x6A
33:
    lui $t4, %hi(player_count)
    lbu $t4, %lo(player_count)($t4)
    li $at, 0x1
    bne $t4, $at, 34f
     lui $a0, %hi(HelicopterInit)
    addiu $a0, $a0, %lo(HelicopterInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
34:
    li $a0, 0xFF
    li $a1, 0xFF
    jal FogSetThick
     li $a2, 0xFF
    b 46f
     nop
35:
    lui $a0, %hi(SceneryInit)
    addiu $a0, $a0, %lo(SceneryInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(ScrollingStripInit)
    addiu $a0, $a0, %lo(ScrollingStripInit)
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x3
    lui $a0, %hi(SlabInit)
    addiu $a0, $a0, %lo(SlabInit)
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x1
    lui $a0, %hi(CourseModelsInit)
    addiu $a0, $a0, %lo(CourseModelsInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    li $a0, 0xFF
    li $a1, 0xFF
    jal FogSetThin
     li $a2, 0xFF
    b 46f
     nop
36:
    lui $a0, %hi(SceneryInit)
    addiu $a0, $a0, %lo(SceneryInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(CourseModelsInit)
    addiu $a0, $a0, %lo(CourseModelsInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(GateInit)
    addiu $a0, $a0, %lo(GateInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(GoalGateInit)
    addiu $a0, $a0, %lo(GoalGateInit)
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x1
    lui $t5, %hi(menu_mode)
    lbu $t5, %lo(menu_mode)($t5)
    lui $t6, %hi(lesson_shown)
    bne $t5, $zero, 39f
     li $a0, 0xFF
    lbu $t6, %lo(lesson_shown)($t6)
    lw $t7, 0x2C($sp)
    bne $t6, $zero, 39f
     li $a0, 0xFF
    beq $t7, $zero, 37f
     lui $a0, %hi(CoinsInit)
    addiu $a0, $a0, %lo(CoinsInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
37:
    lw $t8, 0x28($sp)
    lui $s0, %hi(ItemBoxInit)
    beq $t8, $zero, 38f
     addiu $s0, $s0, %lo(ItemBoxInit)
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x46
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x47
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x48
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x49
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x4A
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x4B
38:
    li $a0, 0xFF
39:
    li $a1, 0xFF
    jal FogSetThin
     li $a2, 0xFF
    b 46f
     nop
40:
    lui $a0, %hi(SceneryInit)
    addiu $a0, $a0, %lo(SceneryInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(CourseModelsInit)
    addiu $a0, $a0, %lo(CourseModelsInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(GateInit)
    addiu $a0, $a0, %lo(GateInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(BlinkingBoardsInit)
    addiu $a0, $a0, %lo(BlinkingBoardsInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(GoalGateInit)
    addiu $a0, $a0, %lo(GoalGateInit)
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x1
    lui $t9, %hi(menu_mode)
    lbu $t9, %lo(menu_mode)($t9)
    lui $t0, %hi(lesson_shown)
    bne $t9, $zero, 43f
     nop
    lbu $t0, %lo(lesson_shown)($t0)
    lui $v0, %hi(lesson_tried)
    bne $t0, $zero, 43f
     nop
    lbu $v0, %lo(lesson_tried)($v0)
    lw $t1, 0x2C($sp)
    beq $v0, $zero, 41f
     li $at, 0x7
    beq $v0, $at, 41f
     li $at, 0x8
    bne $v0, $at, 43f
     nop
41:
    beq $t1, $zero, 42f
     lui $a0, %hi(CoinsInit)
    addiu $a0, $a0, %lo(CoinsInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
42:
    lw $t2, 0x28($sp)
    lui $s0, %hi(ItemBoxInit)
    beq $t2, $zero, 43f
     addiu $s0, $s0, %lo(ItemBoxInit)
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x37
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x38
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x39
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x3B
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x3C
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x64
    jal ObjectMakeWithArg
     li $a3, 0x3D
43:
    lui $t3, %hi(menu_mode)
    lbu $t3, %lo(menu_mode)($t3)
    li $at, 0x1
    bne $t3, $at, 45f
     lui $v0, %hi(skill_game)
    lbu $v0, %lo(skill_game)($v0)
    lui $a0, %hi(CourseFansInit)
    bne $v0, $zero, 44f
     addiu $a0, $a0, %lo(CourseFansInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $v0, %hi(skill_game)
    lbu $v0, %lo(skill_game)($v0)
    nop
44:
    li $at, 0x1
    bne $v0, $at, 45f
     lui $a0, %hi(TargetSnowmenInit)
    addiu $a0, $a0, %lo(TargetSnowmenInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x1
45:
    li $a0, 0x20
    li $a1, 0x40
    jal FogSetThin
     li $a2, 0x50
46:
    lui $a0, %hi(SnowTracksInit)
    addiu $a0, $a0, %lo(SnowTracksInit)
    li $a1, 0x5
    jal ObjectMake
     li $a2, 0x6E
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30
.section .rodata.CourseMakeObjects_table, "a", @progbits
CourseMakeObjects_table:
    .word 3b
    .word 10b
    .word 16b
    .word 20b
    .word 24b
    .word 27b
    .word 31b
    .word 35b
    .word 36b
    .word 40b
