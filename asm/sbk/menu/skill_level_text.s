# The skill games' menu: the picture caption's start and the text that tells
# what a level asks for.

.set noreorder
.set noat
.set nomacro

# @routine 8002215C SkillCaptionInit
# WHAT IT DOES: Starts the text above the skill games' menu.
# HOW: Puts it at its place, clear, and hands it to CourseTextUpdate.
# Entry: the object. Exit: nothing.
.section .text.SkillCaptionInit, "ax", @progbits
.globl SkillCaptionInit
SkillCaptionInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x84
    li $t7, -0x14
    lui $a1, %hi(CourseTextUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $zero, 0x1C($a0)
    sb $zero, 0x1E($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(CourseTextUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80022198 SkillLevelTextDraw
# WHAT IT DOES: Writes what the skill game's level under the cursor asks for.
# HOW: The slide and the snowmen have three levels, the halfpipe one. The entry
#   after the last one is the way back and has a text of its own.
# Entry: the text object. Exit: nothing.
.section .text.SkillLevelTextDraw, "ax", @progbits
.globl SkillLevelTextDraw
SkillLevelTextDraw:
    lui $a1, %hi(skill_game)
    lbu $a1, %lo(skill_game)($a1)
    addiu $sp, $sp, -0x20
    slti $at, $a1, 0x2
    sw $ra, 0x1C($sp)
    beq $at, $zero, 1f
     sw $a0, 0x20($sp)
    b 2f
     li $v0, 0x2
1:
    move $v0, $zero
2:
    lui $v1, %hi(course)
    lh $v1, %lo(course)($v1)
    lw $t2, 0x20($sp)
    slt $at, $v0, $v1
    bne $at, $zero, 5f
     li $a3, 0x1
    bne $a1, $zero, 3f
     andi $v0, $v1, 0xFFFF
    sll $t6, $v0, 3
    subu $t6, $t6, $v0
    sll $t6, $t6, 2
    addu $t6, $t6, $v0
    lui $t7, %hi(slide_level_texts)
    addiu $t7, $t7, %lo(slide_level_texts)
    sll $t6, $t6, 2
    b 6f
     addu $a2, $t6, $t7
3:
    li $at, 0x1
    bne $a1, $at, 4f
     sll $t0, $v0, 3
    sll $t8, $v0, 2
    subu $t8, $t8, $v0
    lui $t9, %hi(snowmen_level_texts)
    addiu $t9, $t9, %lo(snowmen_level_texts)
    sll $t8, $t8, 5
    b 6f
     addu $a2, $t8, $t9
4:
    subu $t0, $t0, $v0
    lui $t1, %hi(halfpipe_level_texts)
    addiu $t1, $t1, %lo(halfpipe_level_texts)
    sll $t0, $t0, 4
    b 6f
     addu $a2, $t0, $t1
5:
    lui $a2, %hi(skill_return_text)
    addiu $a2, $a2, %lo(skill_return_text)
6:
    lh $t3, 0x1C($t2)
    lh $a0, 0x18($t2)
    lh $a1, 0x1A($t2)
    sw $zero, 0x14($sp)
    jal TextDrawColour
     sw $t3, 0x10($sp)
    lw $ra, 0x1C($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 80022274 SkillLevelTextUpdate
# WHAT IT DOES: Runs the skill level's text: fades it in, moves it out to the
#   left when a level is chosen, back when the choice is taken back.
# HOW: Steps by its state and by the menu's step in the first rider's menu_stage.
# Entry: the object. Exit: nothing; the object is freed once the menu ends.
# @table 800E0D4C SkillLevelTextUpdate_table
.section .text.SkillLevelTextUpdate, "ax", @progbits
.globl SkillLevelTextUpdate
SkillLevelTextUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lbu $v1, 0x1E($a0)
    move $a2, $a0
    sltiu $at, $v1, 0x8
    beq $at, $zero, 17f
     sll $t6, $v1, 2
    lui $at, %hi(SkillLevelTextUpdate_table)
    addu $at, $at, $t6
    lw $t6, %lo(SkillLevelTextUpdate_table)($at)
    nop
    jr $t6
     nop
1:
    lbu $t7, 0x1F($a2)
    li $at, 0x2
    addiu $t8, $t7, 0x1
    andi $t9, $t8, 0xFF
    bne $t9, $at, 2f
     sb $t8, 0x1F($a2)
    li $t0, 0x1
    sb $t0, 0x1E($a2)
    sb $zero, 0x1F($a2)
2:
    lbu $v1, 0x1E($a2)
    b 18f
     li $at, 0x8
3:
    lh $t1, 0x1C($a2)
    li $t4, 0x100
    addiu $t2, $t1, 0x30
    sh $t2, 0x1C($a2)
    lh $t3, 0x1C($a2)
    li $t5, 0x2
    slti $at, $t3, 0x100
    bne $at, $zero, 4f
     nop
    sh $t4, 0x1C($a2)
    sb $t5, 0x1E($a2)
4:
    lbu $v1, 0x1E($a2)
    b 18f
     li $at, 0x8
5:
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    li $at, 0x7
    beq $v0, $at, 6f
     li $t6, 0x3
    li $at, 0x1
    bne $v0, $at, 18f
     li $at, 0x8
6:
    sb $t6, 0x1E($a2)
    b 17f
     andi $v1, $t6, 0xFF
7:
    lh $t7, 0x18($a2)
    lui $t0, %hi(riders+0x8)
    addiu $t8, $t7, -0x20
    sh $t8, 0x18($a2)
    lh $t9, 0x18($a2)
    nop
    slti $at, $t9, -0x11F
    beq $at, $zero, 9f
     nop
    lbu $t0, %lo(riders+0x8)($t0)
    li $at, 0x7
    bne $t0, $at, 8f
     li $t2, 0x4
    li $t1, 0x7
    b 9f
     sb $t1, 0x1E($a2)
8:
    sb $t2, 0x1E($a2)
9:
    lbu $v1, 0x1E($a2)
    b 18f
     li $at, 0x8
10:
    lui $t3, %hi(riders+0x8)
    lbu $t3, %lo(riders+0x8)($t3)
    li $at, 0x5
    bne $t3, $at, 17f
     li $t4, 0x5
    sb $t4, 0x1E($a2)
    b 17f
     andi $v1, $t4, 0xFF
11:
    lh $t5, 0x18($a2)
    li $t8, 0x2
    addiu $t6, $t5, 0x20
    sh $t6, 0x18($a2)
    lh $t7, 0x18($a2)
    nop
    slti $at, $t7, -0x84
    bne $at, $zero, 12f
     nop
    sb $t8, 0x1E($a2)
12:
    lbu $v1, 0x1E($a2)
    b 18f
     li $at, 0x8
13:
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    li $at, 0x7
    bne $v0, $at, 14f
     li $t9, 0x3
    sb $t9, 0x1E($a2)
    lui $v0, %hi(riders+0x8)
    lbu $v0, %lo(riders+0x8)($v0)
    nop
14:
    bne $v0, $zero, 15f
     li $t0, 0x2
    sb $t0, 0x1E($a2)
15:
    lbu $v1, 0x1E($a2)
    b 18f
     li $at, 0x8
16:
    li $t1, 0x8
    sb $t1, 0x1E($a2)
    andi $v1, $t1, 0xFF
17:
    li $at, 0x8
18:
    bne $v1, $at, 19f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a2
    b 20f
     lw $ra, 0x14($sp)
19:
    lui $a1, %hi(SkillLevelTextDraw)
    addiu $a1, $a1, %lo(SkillLevelTextDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
20:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
.section .rodata.SkillLevelTextUpdate_table, "a", @progbits
SkillLevelTextUpdate_table:
    .word 1b
    .word 3b
    .word 5b
    .word 7b
    .word 10b
    .word 11b
    .word 13b
    .word 16b

# @routine 80022464 SkillLevelTextInit
# WHAT IT DOES: Starts the skill level's text.
# HOW: Puts it at its place, clear, and hands it to SkillLevelTextUpdate.
# Entry: the object. Exit: nothing.
.section .text.SkillLevelTextInit, "ax", @progbits
.globl SkillLevelTextInit
SkillLevelTextInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x84
    li $t7, 0xC
    lui $a1, %hi(SkillLevelTextUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $zero, 0x1C($a0)
    sb $zero, 0x1E($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SkillLevelTextUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
