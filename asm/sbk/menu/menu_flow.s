# The way through the menus: which screen follows which. The main task starts
# each screen as a task of its own, waits for it, and then looks at what the
# screen left in scene_signal and at what was chosen.

.set noreorder
.set noat
.set nomacro

# @routine 80073140 MenuFlowNewGame
# WHAT IT DOES: Begins a game from the title: fresh records, nothing chosen.
# HOW: Every table gets its first times, points and riders; the runs that are
#   kept are forgotten. The places won stay as they are.
# Entry: nothing. Exit: nothing.
.section .text.MenuFlowNewGame, "ax", @progbits
.globl MenuFlowNewGame
MenuFlowNewGame:
    lui $t6, %hi(save_records)
    addiu $sp, $sp, -0x20
    addiu $t1, $t6, %lo(save_records)
    sw $s0, 0x18($sp)
    sw $ra, 0x1C($sp)
    lui $s0, %hi(save_records+0x2C)
    addiu $s0, $s0, %lo(save_records+0x2C)
    li $ra, 0x18
    move $t2, $t1
    move $t3, $t1
    move $t4, $t1
    li $t5, 0x1
    li $t0, 0x5
    li $a3, 0x3B
    li $a2, 0x3
1:
    move $v1, $zero
    move $v0, $t2
    move $a0, $t3
    move $a1, $t4
2:
    sb $a2, 0x4E($v0)
    sb $a3, 0x4F($v0)
    sh $zero, 0x50($v0)
    sb $a2, 0x156($v0)
    sb $zero, 0x157($v0)
    sh $zero, 0x158($v0)
    sb $v1, 0x77FB($a0)
    sb $zero, 0x7832($a0)
    sb $v1, 0x7869($a0)
    sb $v1, 0x78A0($a0)
    sh $zero, 0x7756($a1)
    sb $v1, 0x77C4($a0)
    addiu $v1, $v1, 0x1
    addiu $v0, $v0, 0x4
    addiu $a0, $a0, 0x1
    bne $v1, $t0, 2b
     addiu $a1, $a1, 0x2
    addiu $t1, $t1, 0x4
    addiu $t2, $t2, 0x14
    addiu $t3, $t3, 0x5
    addiu $t4, $t4, 0xA
    sb $t5, 0x126($t1)
    sb $ra, 0x127($t1)
    sh $zero, 0x128($t1)
    bne $t1, $s0, 1b
     sw $zero, 0x4($t1)
    lui $v1, %hi(save_records)
    addiu $v1, $v1, %lo(save_records)
    sh $zero, 0x232($v1)
    sh $zero, 0x236($v1)
    sh $zero, 0x23A($v1)
    sh $zero, 0x23E($v1)
    sh $zero, 0x242($v1)
    sh $zero, 0x246($v1)
    sh $zero, 0x24A($v1)
    sh $zero, 0x24E($v1)
    sh $zero, 0x252($v1)
    li $t7, 0x1
    lui $at, %hi(player_count)
    sb $t7, %lo(player_count)($at)
    lui $at, %hi(skill_game)
    lui $v0, %hi(riders)
    sb $zero, %lo(skill_game)($at)
    addiu $v0, $v0, %lo(riders)
    sb $zero, 0x5($v0)
    sb $zero, 0x611($v0)
    sb $zero, 0xC1D($v0)
    sb $zero, 0x1229($v0)
    sb $zero, 0x6($v0)
    sb $zero, 0x612($v0)
    sb $zero, 0xC1E($v0)
    sb $zero, 0x122A($v0)
    sb $zero, 0x7($v0)
    sb $zero, 0x613($v0)
    sb $zero, 0xC1F($v0)
    sb $zero, 0x122B($v0)
    sw $zero, 0xC($v0)
    sw $zero, 0x618($v0)
    sw $zero, 0xC24($v0)
    sw $zero, 0x1230($v0)
    sh $zero, 0x18($v0)
    sh $zero, 0x624($v0)
    sh $zero, 0xC30($v0)
    sh $zero, 0x123C($v0)
    lui $at, %hi(course)
    sh $zero, %lo(course)($at)
    lui $at, %hi(menu_mode)
    sb $zero, %lo(menu_mode)($at)
    lui $at, %hi(replay_on)
    lui $a0, %hi(MenuFlowFirst)
    sb $zero, %lo(replay_on)($at)
    addiu $a0, $a0, %lo(MenuFlowFirst)
    jal TaskSetStep
     move $a1, $zero
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800732C4 MenuFlowFirst
# WHAT IT DOES: Shows the screen that comes after the title.
# HOW: Sets where to go on, starts the screen as a task and waits for it.
# Entry: nothing. Exit: nothing.
.section .text.MenuFlowFirst, "ax", @progbits
.globl MenuFlowFirst
MenuFlowFirst:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a0, %hi(MenuFlowAfterFirst)
    addiu $a0, $a0, %lo(MenuFlowAfterFirst)
    jal TaskSetStep
     move $a1, $zero
    lui $a1, %hi(PlayerCountSetup)
    addiu $a1, $a1, %lo(PlayerCountSetup)
    li $a0, 0x4
    jal TaskStart
     li $a2, 0x64
    jal TaskPause
     li $a0, 0x2
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80073308 MenuFlowFirstAgain
# WHAT IT DOES: Shows that screen again, for one who came back to it.
# HOW: Sets where to go on, starts the screen as a task and waits for it.
# Entry: nothing. Exit: nothing.
.section .text.MenuFlowFirstAgain, "ax", @progbits
.globl MenuFlowFirstAgain
MenuFlowFirstAgain:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a0, %hi(MenuFlowAfterFirst)
    addiu $a0, $a0, %lo(MenuFlowAfterFirst)
    jal TaskSetStep
     move $a1, $zero
    lui $a1, %hi(RiderSelectSetup)
    addiu $a1, $a1, %lo(RiderSelectSetup)
    li $a0, 0x4
    jal TaskStart
     li $a2, 0x64
    jal TaskPause
     li $a0, 0x2
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8007334C MenuFlowAfterFirst
# WHAT IT DOES: Goes on by how many play.
# HOW: Two or more go to MenuFlowGroup, one to MenuFlowMode.
# Entry: nothing. Exit: nothing.
.section .text.MenuFlowAfterFirst, "ax", @progbits
.globl MenuFlowAfterFirst
MenuFlowAfterFirst:
    lui $t6, %hi(player_count)
    lbu $t6, %lo(player_count)($t6)
    addiu $sp, $sp, -0x18
    slti $at, $t6, 0x2
    bne $at, $zero, 1f
     sw $ra, 0x14($sp)
    lui $a0, %hi(MenuFlowGroup)
    addiu $a0, $a0, %lo(MenuFlowGroup)
    jal TaskSetStep
     move $a1, $zero
    b 2f
     lw $ra, 0x14($sp)
1:
    lui $a0, %hi(MenuFlowMode)
    addiu $a0, $a0, %lo(MenuFlowMode)
    jal TaskSetStep
     move $a1, $zero
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8007339C MenuFlowGroup
# WHAT IT DOES: Shows the screen that only two or more players see.
# HOW: Sets where to go on, starts the screen as a task and waits for it.
# Entry: nothing. Exit: nothing.
.section .text.MenuFlowGroup, "ax", @progbits
.globl MenuFlowGroup
MenuFlowGroup:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a0, %hi(MenuFlowAfterGroup)
    addiu $a0, $a0, %lo(MenuFlowAfterGroup)
    jal TaskSetStep
     move $a1, $zero
    lui $a1, %hi(CourseSelectFromGame)
    addiu $a1, $a1, %lo(CourseSelectFromGame)
    li $a0, 0x4
    jal TaskStart
     li $a2, 0x64
    jal TaskPause
     li $a0, 0x2
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800733E0 MenuFlowAfterGroup
# WHAT IT DOES: Goes on from MenuFlowGroup, or back.
# HOW: By what the screen left.
# Entry: nothing. Exit: nothing.
.section .text.MenuFlowAfterGroup, "ax", @progbits
.globl MenuFlowAfterGroup
MenuFlowAfterGroup:
    lui $v0, %hi(scene_signal)
    addiu $v0, $v0, %lo(scene_signal)
    lw $t6, 0x0($v0)
    addiu $sp, $sp, -0x18
    bne $t6, $zero, 1f
     sw $ra, 0x14($sp)
    lui $a0, %hi(MenuFlowCourse)
    addiu $a0, $a0, %lo(MenuFlowCourse)
    jal TaskSetStep
     move $a1, $zero
    b 2f
     lw $ra, 0x14($sp)
1:
    lui $a0, %hi(MenuFlowFirstAgain)
    sw $zero, 0x0($v0)
    addiu $a0, $a0, %lo(MenuFlowFirstAgain)
    jal TaskSetStep
     move $a1, $zero
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80073434 MenuFlowModeAgain
# WHAT IT DOES: Shows the choice of what to play, for one who came back to it.
# HOW: Where it goes on hangs on what was chosen before: from the skill games
#   it goes to theirs.
# Entry: nothing. Exit: nothing.
.section .text.MenuFlowModeAgain, "ax", @progbits
.globl MenuFlowModeAgain
MenuFlowModeAgain:
    lui $t6, %hi(menu_mode)
    lbu $t6, %lo(menu_mode)($t6)
    addiu $sp, $sp, -0x18
    li $at, 0x1
    bne $t6, $at, 1f
     sw $ra, 0x14($sp)
    lui $a0, %hi(MenuFlowAfterSkill)
    addiu $a0, $a0, %lo(MenuFlowAfterSkill)
    jal TaskSetStep
     move $a1, $zero
    b 2f
     nop
1:
    lui $a0, %hi(MenuFlowAfterMode)
    addiu $a0, $a0, %lo(MenuFlowAfterMode)
    jal TaskSetStep
     move $a1, $zero
2:
    lui $a1, %hi(CourseSelectSetup)
    addiu $a1, $a1, %lo(CourseSelectSetup)
    li $a0, 0x4
    jal TaskStart
     li $a2, 0x64
    jal TaskPause
     li $a0, 0x2
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800734A0 MenuFlowMode
# WHAT IT DOES: Shows the choice of what to play.
# HOW: Sets where to go on, starts the screen as a task and waits for it.
# Entry: nothing. Exit: nothing.
.section .text.MenuFlowMode, "ax", @progbits
.globl MenuFlowMode
MenuFlowMode:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a0, %hi(MenuFlowAfterMode)
    addiu $a0, $a0, %lo(MenuFlowAfterMode)
    jal TaskSetStep
     move $a1, $zero
    lui $a1, %hi(GameSelectSetup)
    addiu $a1, $a1, %lo(GameSelectSetup)
    li $a0, 0x4
    jal TaskStart
     li $a2, 0x64
    jal TaskPause
     li $a0, 0x2
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800734E4 MenuFlowAfterMode
# WHAT IT DOES: Goes on to what was chosen, or back.
# HOW: A switch on the choice.
# Entry: nothing. Exit: nothing.
# @table 800E15E0 MenuFlowAfterMode_table
.section .text.MenuFlowAfterMode, "ax", @progbits
.globl MenuFlowAfterMode
MenuFlowAfterMode:
    lui $v0, %hi(scene_signal)
    addiu $v0, $v0, %lo(scene_signal)
    lw $t6, 0x0($v0)
    addiu $sp, $sp, -0x18
    li $at, 0x1
    bne $t6, $at, 1f
     sw $ra, 0x14($sp)
    lui $a0, %hi(MenuFlowFirstAgain)
    sw $zero, 0x0($v0)
    addiu $a0, $a0, %lo(MenuFlowFirstAgain)
    jal TaskSetStep
     move $a1, $zero
    b 7f
     lw $ra, 0x14($sp)
1:
    lui $t7, %hi(menu_mode)
    lbu $t7, %lo(menu_mode)($t7)
    nop
    sltiu $at, $t7, 0x5
    beq $at, $zero, 6f
     sll $t7, $t7, 2
    lui $at, %hi(MenuFlowAfterMode_table)
    addu $at, $at, $t7
    lw $t7, %lo(MenuFlowAfterMode_table)($at)
    nop
    jr $t7
     nop
2:
    lui $a0, %hi(MenuFlowCourse)
    addiu $a0, $a0, %lo(MenuFlowCourse)
    jal TaskSetStep
     move $a1, $zero
    b 7f
     lw $ra, 0x14($sp)
3:
    lui $a0, %hi(MenuFlowSkill)
    addiu $a0, $a0, %lo(MenuFlowSkill)
    jal TaskSetStep
     move $a1, $zero
    b 7f
     lw $ra, 0x14($sp)
4:
    lui $a0, %hi(MenuFlowFourthChoice)
    addiu $a0, $a0, %lo(MenuFlowFourthChoice)
    jal TaskSetStep
     move $a1, $zero
    b 7f
     lw $ra, 0x14($sp)
5:
    lui $a0, %hi(MenuFlowFifthChoice)
    addiu $a0, $a0, %lo(MenuFlowFifthChoice)
    jal TaskSetStep
     move $a1, $zero
6:
    lw $ra, 0x14($sp)
7:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
.section .rodata.MenuFlowAfterMode_table, "a", @progbits
MenuFlowAfterMode_table:
    .word 2b
    .word 3b
    .word 2b
    .word 4b
    .word 5b

# @routine 800735B4 MenuFlowSkill
# WHAT IT DOES: Shows the choice of a skill game.
# HOW: Sets where to go on, starts the screen as a task and waits for it.
# Entry: nothing. Exit: nothing.
.section .text.MenuFlowSkill, "ax", @progbits
.globl MenuFlowSkill
MenuFlowSkill:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a0, %hi(MenuFlowAfterSkill)
    addiu $a0, $a0, %lo(MenuFlowAfterSkill)
    jal TaskSetStep
     move $a1, $zero
    lui $a1, %hi(SkillMenuOpen)
    addiu $a1, $a1, %lo(SkillMenuOpen)
    li $a0, 0x4
    jal TaskStart
     li $a2, 0x64
    jal TaskPause
     li $a0, 0x2
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800735F8 MenuFlowAfterSkill
# WHAT IT DOES: Goes on from the skill games, or back.
# HOW: By what the screen left: 1 goes back.
# Entry: nothing. Exit: nothing.
.section .text.MenuFlowAfterSkill, "ax", @progbits
.globl MenuFlowAfterSkill
MenuFlowAfterSkill:
    lui $v0, %hi(scene_signal)
    addiu $v0, $v0, %lo(scene_signal)
    lw $t6, 0x0($v0)
    addiu $sp, $sp, -0x18
    li $at, 0x1
    bne $t6, $at, 1f
     sw $ra, 0x14($sp)
    lui $a0, %hi(MenuFlowMode)
    sw $zero, 0x0($v0)
    addiu $a0, $a0, %lo(MenuFlowMode)
    jal TaskSetStep
     move $a1, $zero
    b 2f
     lw $ra, 0x14($sp)
1:
    lui $a0, %hi(MenuFlowCourse)
    addiu $a0, $a0, %lo(MenuFlowCourse)
    jal TaskSetStep
     move $a1, $zero
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80073650 MenuFlowFourthChoice
# WHAT IT DOES: Shows the screen of the fourth choice, and then the choice
#   again.
# HOW: Sets where to go on, starts the screen as a task and waits for it.
# Entry: nothing. Exit: nothing.
.section .text.MenuFlowFourthChoice, "ax", @progbits
.globl MenuFlowFourthChoice
MenuFlowFourthChoice:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a0, %hi(MenuFlowMode)
    addiu $a0, $a0, %lo(MenuFlowMode)
    jal TaskSetStep
     move $a1, $zero
    lui $a1, %hi(ShopOpen)
    addiu $a1, $a1, %lo(ShopOpen)
    li $a0, 0x4
    jal TaskStart
     li $a2, 0x64
    jal TaskPause
     li $a0, 0x2
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80073694 MenuFlowFifthChoice
# WHAT IT DOES: Shows the screen of the fifth choice.
# HOW: Sets where to go on, starts the screen as a task and waits for it.
# Entry: nothing. Exit: nothing.
.section .text.MenuFlowFifthChoice, "ax", @progbits
.globl MenuFlowFifthChoice
MenuFlowFifthChoice:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $at, %hi(rumble_pads)
    lui $a0, %hi(MenuFlowAfterFifthChoice)
    sb $zero, %lo(rumble_pads)($at)
    addiu $a0, $a0, %lo(MenuFlowAfterFifthChoice)
    jal TaskSetStep
     move $a1, $zero
    lui $a1, %hi(PakSaveOpen)
    addiu $a1, $a1, %lo(PakSaveOpen)
    li $a0, 0x4
    jal TaskStart
     li $a2, 0x64
    jal TaskPause
     li $a0, 0x2
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800736E0 MenuFlowAfterFifthChoice
# WHAT IT DOES: Goes back from the fifth choice, or leaves for the title.
# HOW: By what the screen left: 1 goes back.
# Entry: nothing. Exit: nothing.
.section .text.MenuFlowAfterFifthChoice, "ax", @progbits
.globl MenuFlowAfterFifthChoice
MenuFlowAfterFifthChoice:
    lui $v0, %hi(scene_signal)
    addiu $v0, $v0, %lo(scene_signal)
    lw $t6, 0x0($v0)
    addiu $sp, $sp, -0x18
    li $at, 0x1
    bne $t6, $at, 1f
     sw $ra, 0x14($sp)
    lui $a0, %hi(MenuFlowMode)
    sw $zero, 0x0($v0)
    addiu $a0, $a0, %lo(MenuFlowMode)
    jal TaskSetStep
     move $a1, $zero
    b 2f
     lw $ra, 0x14($sp)
1:
    lui $a0, %hi(MenuFlowToTitle)
    addiu $a0, $a0, %lo(MenuFlowToTitle)
    jal TaskSetStep
     move $a1, $zero
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80073738 MenuFlowCourse
# WHAT IT DOES: Shows the choice of the course.
# HOW: Sets where to go on, starts the screen as a task and waits for it.
# Entry: nothing. Exit: nothing.
.section .text.MenuFlowCourse, "ax", @progbits
.globl MenuFlowCourse
MenuFlowCourse:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a0, %hi(MenuFlowAfterCourse)
    addiu $a0, $a0, %lo(MenuFlowAfterCourse)
    jal TaskSetStep
     move $a1, $zero
    lui $a1, %hi(BoardSelectSetup)
    addiu $a1, $a1, %lo(BoardSelectSetup)
    li $a0, 0x4
    jal TaskStart
     li $a2, 0x64
    jal TaskPause
     li $a0, 0x2
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8007377C MenuFlowAfterCourse
# WHAT IT DOES: Goes on from the choice of the course to the race, or back.
# HOW: Back to the screen the players came from, by how many they are.
# Entry: nothing. Exit: nothing.
.section .text.MenuFlowAfterCourse, "ax", @progbits
.globl MenuFlowAfterCourse
MenuFlowAfterCourse:
    lui $v0, %hi(scene_signal)
    addiu $v0, $v0, %lo(scene_signal)
    lw $t6, 0x0($v0)
    addiu $sp, $sp, -0x18
    li $at, 0x1
    bne $t6, $at, 2f
     sw $ra, 0x14($sp)
    sw $zero, 0x0($v0)
    lui $t7, %hi(player_count)
    lbu $t7, %lo(player_count)($t7)
    lui $a0, %hi(MenuFlowModeAgain)
    slti $at, $t7, 0x2
    bne $at, $zero, 1f
     addiu $a0, $a0, %lo(MenuFlowModeAgain)
    lui $a0, %hi(MenuFlowGroup)
    addiu $a0, $a0, %lo(MenuFlowGroup)
    jal TaskSetStep
     move $a1, $zero
    b 3f
     lw $ra, 0x14($sp)
1:
    jal TaskSetStep
     move $a1, $zero
    b 3f
     lw $ra, 0x14($sp)
2:
    lui $a0, %hi(LapChoiceInit)
    addiu $a0, $a0, %lo(LapChoiceInit)
    jal TaskSetStep
     move $a1, $zero
    lw $ra, 0x14($sp)
3:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800737FC MenuFlowToTitle
# WHAT IT DOES: Leaves for the title.
# HOW: Stops the motors and the song, starts the title and ends its own group.
# Entry: nothing. Exit: nothing.
.section .text.MenuFlowToTitle, "ax", @progbits
.globl MenuFlowToTitle
MenuFlowToTitle:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal RumbleFind
     move $a0, $zero
    jal RumbleFind
     li $a0, 0x1
    jal RumbleFind
     li $a0, 0x2
    jal RumbleFind
     li $a0, 0x3
    jal SongStop
     move $a0, $zero
    lui $a1, %hi(TitleToDemo)
    addiu $a1, $a1, %lo(TitleToDemo)
    li $a0, 0x3
    jal TaskStart
     li $a2, 0x64
    jal TaskEnd
     li $a0, 0x2
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80073858 MenuFlowAfterGroupRace
# WHAT IT DOES: Shows the screen that follows a race of two or more.
# HOW: Sets where to go on, starts the screen as a task and waits for it.
# Entry: nothing. Exit: nothing.
.section .text.MenuFlowAfterGroupRace, "ax", @progbits
.globl MenuFlowAfterGroupRace
MenuFlowAfterGroupRace:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a0, %hi(MenuFlowGroupRaceChoice)
    addiu $a0, $a0, %lo(MenuFlowGroupRaceChoice)
    jal TaskSetStep
     move $a1, $zero
    lui $a1, %hi(ContinueScreenOpen)
    addiu $a1, $a1, %lo(ContinueScreenOpen)
    li $a0, 0x4
    jal TaskStart
     li $a2, 0x64
    jal TaskPause
     li $a0, 0x2
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8007389C MenuFlowGroupRaceChoice
# WHAT IT DOES: Goes on after a race of two or more: again, or to the title.
# HOW: By what the screen left: 1 is the title.
# Entry: nothing. Exit: nothing.
.section .text.MenuFlowGroupRaceChoice, "ax", @progbits
.globl MenuFlowGroupRaceChoice
MenuFlowGroupRaceChoice:
    lui $v0, %hi(scene_signal)
    addiu $v0, $v0, %lo(scene_signal)
    lw $t6, 0x0($v0)
    addiu $sp, $sp, -0x18
    li $at, 0x1
    bne $t6, $at, 1f
     sw $ra, 0x14($sp)
    lui $a0, %hi(MenuFlowToTitle)
    sw $zero, 0x0($v0)
    addiu $a0, $a0, %lo(MenuFlowToTitle)
    jal TaskSetStep
     move $a1, $zero
    b 2f
     lw $ra, 0x14($sp)
1:
    lui $a0, %hi(MenuFlowFirstAgain)
    addiu $a0, $a0, %lo(MenuFlowFirstAgain)
    jal TaskSetStep
     move $a1, $zero
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800738F4 MenuFlowCourseWon
# WHAT IT DOES: Shows the pictures for a course that was won, and then the
#   choice again.
# HOW: Only when last_course_won says so.
# Entry: nothing. Exit: nothing.
.section .text.MenuFlowCourseWon, "ax", @progbits
.globl MenuFlowCourseWon
MenuFlowCourseWon:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a0, %hi(MenuFlowMode)
    addiu $a0, $a0, %lo(MenuFlowMode)
    jal TaskSetStep
     move $a1, $zero
    lui $t6, %hi(last_course_won)
    lbu $t6, %lo(last_course_won)($t6)
    li $a0, 0x4
    beq $t6, $zero, 1f
     lui $a1, %hi(EndingScreenOpen)
    addiu $a1, $a1, %lo(EndingScreenOpen)
    jal TaskStart
     li $a2, 0x64
    jal TaskPause
     li $a0, 0x2
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80073944 MenuFlowAfterOwnRace
# WHAT IT DOES: Shows the screen that follows a race of one.
# HOW: Sets where to go on, starts the screen as a task and waits for it.
# Entry: nothing. Exit: nothing.
.section .text.MenuFlowAfterOwnRace, "ax", @progbits
.globl MenuFlowAfterOwnRace
MenuFlowAfterOwnRace:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a0, %hi(MenuFlowCourseWon)
    addiu $a0, $a0, %lo(MenuFlowCourseWon)
    jal TaskSetStep
     move $a1, $zero
    lui $a1, %hi(LevelSceneStart)
    addiu $a1, $a1, %lo(LevelSceneStart)
    li $a0, 0x4
    jal TaskStart
     li $a2, 0x64
    jal TaskPause
     li $a0, 0x2
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
