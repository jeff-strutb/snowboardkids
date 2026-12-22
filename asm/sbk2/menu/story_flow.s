# The story from the title on: which scene comes after which. One scene makes
# the others as its children and waits for what each tells it.

.set noreorder
.set noat
.set nomacro

# @routine 80014A90 StoryFlowStart
# WHAT IT DOES: Starts the story for one player.
# HOW: Sets one player with the first rider and the town to be entered without walking in.
# Entry: nothing. Exit: nothing.
.section .text.StoryFlowStart, "ax", @progbits
.globl StoryFlowStart
StoryFlowStart:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneGetMemory
     li $a0, 0x4
    sb $zero, 0x2($v0)
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    sh $zero, 0x0($v0)
    li $v0, 0x1
    lui $at, %hi(story_flow_mark)
    sb $zero, %lo(story_flow_mark)($at)
    sb $v0, 0x8($v1)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    addu $a0, $zero, $zero
    jal TownEntrySet
     sb $zero, 0x9($v0)
    lui $a0, %hi(StoryFlowSavesOpen)
    jal SceneRunStep
     addiu $a0, $a0, %lo(StoryFlowSavesOpen)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80014AEC StoryFlowSavesOpen
# WHAT IT DOES: Shows the first scene of the story, the choice of a saved game.
# HOW: Makes it as a child and waits.
# Entry: nothing. Exit: nothing.
.section .text.StoryFlowSavesOpen, "ax", @progbits
.globl StoryFlowSavesOpen
StoryFlowSavesOpen:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lui $a0, %hi(SaveSlotsInit)
    addiu $a0, $a0, %lo(SaveSlotsInit)
    jal SceneStartChild
     li $a1, 0x96
    lui $a0, %hi(StoryFlowSavesDone)
    jal SceneSetStep
     addiu $a0, $a0, %lo(StoryFlowSavesDone)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80014B1C StoryFlowSavesDone
# WHAT IT DOES: Goes on when the saved game is chosen, or back to the title.
# HOW: Waits for the child's result.
# Entry: nothing. Exit: nothing.
.section .text.StoryFlowSavesDone, "ax", @progbits
.globl StoryFlowSavesDone
StoryFlowSavesDone:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneTakeResult
     nop
    sll $v0, $v0, 16
    sra $v1, $v0, 16
    beq $v1, $zero, 2f
     li $v0, 0xFE
    bne $v1, $v0, 1f
     nop
    lui $a0, %hi(StoryFlowTitleAgain)
    jal SceneEnd
     addiu $a0, $a0, %lo(StoryFlowTitleAgain)
    j 2f
     nop
1:
    lui $a0, %hi(StoryFlowOpeningOpen)
    jal SceneSetStep
     addiu $a0, $a0, %lo(StoryFlowOpeningOpen)
2:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80014B70 StoryFlowTownOpen
# WHAT IT DOES: Goes to the town.
# HOW: Makes its scene as a child and waits.
# Entry: nothing. Exit: nothing.
.section .text.StoryFlowTownOpen, "ax", @progbits
.globl StoryFlowTownOpen
StoryFlowTownOpen:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lui $a0, %hi(TownFlowStart)
    addiu $a0, $a0, %lo(TownFlowStart)
    jal SceneStartChild
     li $a1, 0x96
    lui $a0, %hi(StoryFlowTownDone)
    jal SceneSetStep
     addiu $a0, $a0, %lo(StoryFlowTownDone)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80014BA0 StoryFlowTownDone
# WHAT IT DOES: Goes from the town to the choice of a course, or back to the title.
# HOW: Waits for the child's result.
# Entry: nothing. Exit: nothing.
.section .text.StoryFlowTownDone, "ax", @progbits
.globl StoryFlowTownDone
StoryFlowTownDone:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneMemory
     nop
    jal SceneTakeResult
     nop
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    beq $v0, $zero, 2f
     xori $v1, $v0, 0x44
    sltiu $v1, $v1, 0x1
    xori $v0, $v0, 0xFF
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    beq $v1, $zero, 1f
     nop
    lui $a0, %hi(StoryFlowCourseOpen)
    jal SceneSetStep
     addiu $a0, $a0, %lo(StoryFlowCourseOpen)
    j 2f
     nop
1:
    lui $a0, %hi(StoryFlowTitleAgain)
    jal SceneEnd
     addiu $a0, $a0, %lo(StoryFlowTitleAgain)
2:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80014C0C StoryFlowCourseOpen
# WHAT IT DOES: Shows the choice of a course.
# HOW: Makes its scene as a child and waits.
# Entry: nothing. Exit: nothing.
.section .text.StoryFlowCourseOpen, "ax", @progbits
.globl StoryFlowCourseOpen
StoryFlowCourseOpen:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lui $a0, %hi(SoloFlowCourse)
    addiu $a0, $a0, %lo(SoloFlowCourse)
    jal SceneStartChild
     li $a1, 0x96
    lui $a0, %hi(StoryFlowCourseDone)
    jal SceneSetStep
     addiu $a0, $a0, %lo(StoryFlowCourseDone)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80014C3C StoryFlowCourseDone
# WHAT IT DOES: Goes on to the course chosen, or back to the town.
# HOW: Waits for the child's result.
# Entry: nothing. Exit: nothing.
.section .text.StoryFlowCourseDone, "ax", @progbits
.globl StoryFlowCourseDone
StoryFlowCourseDone:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneTakeResult
     nop
    sll $v0, $v0, 16
    sra $v1, $v0, 16
    beq $v1, $zero, 3f
     li $v0, 0xFF
    bne $v1, $v0, 1f
     li $v0, 0x1
    lui $a0, %hi(StoryFlowTownOpen)
    j 2f
     addiu $a0, $a0, %lo(StoryFlowTownOpen)
1:
    bne $v1, $v0, 3f
     nop
    lui $a0, %hi(StoryFlowBeforeRace)
    addiu $a0, $a0, %lo(StoryFlowBeforeRace)
2:
    jal SceneSetStep
     nop
3:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80014C94 StoryFlowOpeningOpen
# WHAT IT DOES: Shows the scene between the choice of a saved game and the town.
# HOW: Makes it as a child and waits.
# Entry: nothing. Exit: nothing.
.section .text.StoryFlowOpeningOpen, "ax", @progbits
.globl StoryFlowOpeningOpen
StoryFlowOpeningOpen:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lui $a0, %hi(RumbleCheckStart)
    addiu $a0, $a0, %lo(RumbleCheckStart)
    jal SceneStartChild
     li $a1, 0x96
    lui $a0, %hi(StoryFlowOpeningDone)
    jal SceneSetStep
     addiu $a0, $a0, %lo(StoryFlowOpeningDone)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80014CC4 StoryFlowOpeningDone
# WHAT IT DOES: Goes to the town when that scene is over.
# HOW: Waits for the child's result.
# Entry: nothing. Exit: nothing.
.section .text.StoryFlowOpeningDone, "ax", @progbits
.globl StoryFlowOpeningDone
StoryFlowOpeningDone:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneTakeResult
     nop
    sll $v0, $v0, 16
    beq $v0, $zero, 1f
     nop
    lui $a0, %hi(StoryFlowTownOpen)
    jal SceneSetStep
     addiu $a0, $a0, %lo(StoryFlowTownOpen)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80014CF8 StoryFlowBeforeRace
# WHAT IT DOES: Shows the course's story scene before the race.
# HOW: Sets the course and scene kind 0, makes the scene and waits.
# Entry: nothing. Exit: nothing.
.section .text.StoryFlowBeforeRace, "ax", @progbits
.globl StoryFlowBeforeRace
StoryFlowBeforeRace:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lbu $a0, 0x7($v0)
    jal CutsceneChoose
     addu $a1, $zero, $zero
    lui $a0, %hi(CutsceneStart)
    addiu $a0, $a0, %lo(CutsceneStart)
    jal SceneStartChild
     li $a1, 0x96
    lui $a0, %hi(StoryFlowBeforeRaceDone)
    jal SceneSetStep
     addiu $a0, $a0, %lo(StoryFlowBeforeRaceDone)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80014D3C StoryFlowBeforeRaceDone
# WHAT IT DOES: Goes to the race after the story scene.
# HOW: Waits for the child's result; the walker is to stand in the open of the town after the race.
# Entry: nothing. Exit: nothing.
.section .text.StoryFlowBeforeRaceDone, "ax", @progbits
.globl StoryFlowBeforeRaceDone
StoryFlowBeforeRaceDone:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneTakeResult
     nop
    sll $v0, $v0, 16
    beq $v0, $zero, 1f
     nop
    jal TownEntrySet
     li $a0, 0x3
    lui $a0, %hi(StoryFlowRaceOpen)
    jal SceneSetStep
     addiu $a0, $a0, %lo(StoryFlowRaceOpen)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80014D78 StoryFlowRaceOpen
# WHAT IT DOES: Runs the race.
# HOW: Makes its scene as a child and waits.
# Entry: nothing. Exit: nothing.
.section .text.StoryFlowRaceOpen, "ax", @progbits
.globl StoryFlowRaceOpen
StoryFlowRaceOpen:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lui $a0, %hi(RaceSceneInit)
    addiu $a0, $a0, %lo(RaceSceneInit)
    jal SceneStartChild
     li $a1, 0x64
    lui $a0, %hi(StoryFlowRaceDone)
    jal SceneSetStep
     addiu $a0, $a0, %lo(StoryFlowRaceDone)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80014DA8 StoryFlowRaceDone
# WHAT IT DOES: Notes how a race of the story went and goes on from there.
# HOW: Result 3 or 5 marks the course as won, a higher one that is neither as tried; then the next courses open. Result 1 runs the race again.
#      After the last course of each of three groups the next one follows at once, after another one the closing scene; a lost race leads to the town.
# Entry: nothing. Exit: nothing.
.section .text.StoryFlowRaceDone, "ax", @progbits
.globl StoryFlowRaceDone
StoryFlowRaceDone:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal SceneTakeResult
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    sll $v0, $s0, 16
    sra $a0, $v0, 16
    beq $a0, $zero, 12f
     slti $v0, $a0, 0x3
    lui $at, %hi(first_race_run)
    sb $zero, %lo(first_race_run)($at)
    bne $v0, $zero, 3f
     li $v0, 0x5
    lui $a1, %hi(saved_game)
    lw $a1, %lo(saved_game)($a1)
    lbu $v1, 0x10($a1)
    bne $v1, $v0, 1f
     xori $v1, $a0, 0x3
    li $v0, 0x1
    lui $at, %hi(first_race_run)
    sb $v0, %lo(first_race_run)($at)
1:
    sltiu $v1, $v1, 0x1
    xori $v0, $a0, 0x5
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    beq $v1, $zero, 2f
     li $v1, 0x1
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x7($v0)
    addu $v0, $a1, $v0
    jal RewardsForCourse
     sb $v1, 0x10($v0)
    j 3f
     nop
2:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x7($v0)
    addu $a0, $a1, $v0
    lbu $v1, 0x10($a0)
    li $v0, 0x1
    beq $v1, $v0, 3f
     li $v0, 0x4
    sb $v0, 0x10($a0)
3:
    jal CourseOpenNext
     nop
    addu $a0, $zero, $zero
    addu $a1, $zero, $zero
    jal ViewFade
     addu $a2, $zero, $zero
    sll $v0, $s0, 16
    sra $a0, $v0, 16
    li $v0, 0x1
    bne $a0, $v0, 4f
     nop
    lui $a0, %hi(StoryFlowRaceOpen)
    j 11f
     addiu $a0, $a0, %lo(StoryFlowRaceOpen)
4:
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    lbu $v1, 0x10($v0)
    li $v0, 0x5
    bne $v1, $v0, 5f
     li $v0, 0x3
    jal TownEntrySet
     addu $a0, $zero, $zero
    j 10f
     nop
5:
    beq $a0, $v0, 6f
     nop
    lui $v0, %hi(story_quit)
    lbu $v0, %lo(story_quit)($v0)
    beq $v0, $zero, 9f
     nop
6:
    lui $a2, %hi(session)
    lw $a2, %lo(session)($a2)
    lbu $a1, 0x7($a2)
    andi $a0, $a1, 0xFF
    xori $v1, $a0, 0x2
    sltiu $v1, $v1, 0x1
    xori $v0, $a0, 0x6
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    bne $v1, $zero, 7f
     addiu $v0, $a1, 0x1
    li $v0, 0xA
    bne $a0, $v0, 8f
     addiu $v0, $a1, 0x1
7:
    lui $a0, %hi(StoryFlowBeforeRace)
    addiu $a0, $a0, %lo(StoryFlowBeforeRace)
    j 11f
     sb $v0, 0x7($a2)
8:
    lui $a0, %hi(StoryFlowAfterRace)
    j 11f
     addiu $a0, $a0, %lo(StoryFlowAfterRace)
9:
    lui $v0, %hi(first_race_run)
    lbu $v0, %lo(first_race_run)($v0)
    beq $v0, $zero, 10f
     nop
    lui $a0, %hi(StoryFlowFirstRaceScene)
    j 11f
     addiu $a0, $a0, %lo(StoryFlowFirstRaceScene)
10:
    lui $a0, %hi(StoryFlowTownOpen)
    addiu $a0, $a0, %lo(StoryFlowTownOpen)
11:
    jal SceneSetStep
     nop
12:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80014F60 StoryFlowAfterRace
# WHAT IT DOES: Shows the course's story scene after a won race.
# HOW: Sets the course and scene kind 1, makes the scene and waits.
# Entry: nothing. Exit: nothing.
.section .text.StoryFlowAfterRace, "ax", @progbits
.globl StoryFlowAfterRace
StoryFlowAfterRace:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lbu $a0, 0x7($v0)
    jal CutsceneChoose
     li $a1, 0x1
    lui $a0, %hi(CutsceneStart)
    addiu $a0, $a0, %lo(CutsceneStart)
    jal SceneStartChild
     li $a1, 0x64
    lui $a0, %hi(StoryFlowAfterRaceDone)
    jal SceneSetStep
     addiu $a0, $a0, %lo(StoryFlowAfterRaceDone)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80014FA4 StoryFlowAfterRaceDone
# WHAT IT DOES: Goes on after the closing scene of a course.
# HOW: The first win leads to its own scene, course 11 to the ending, a scene set by the race to that one, all else to the town.
# Entry: nothing. Exit: nothing.
.section .text.StoryFlowAfterRaceDone, "ax", @progbits
.globl StoryFlowAfterRaceDone
StoryFlowAfterRaceDone:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneTakeResult
     nop
    sll $v0, $v0, 16
    beq $v0, $zero, 4f
     nop
    lui $v0, %hi(first_race_run)
    lbu $v0, %lo(first_race_run)($v0)
    beq $v0, $zero, 1f
     li $v0, 0xB
    lui $a0, %hi(StoryFlowFirstRaceScene)
    j 3f
     addiu $a0, $a0, %lo(StoryFlowFirstRaceScene)
1:
    lui $a0, %hi(session)
    lw $a0, %lo(session)($a0)
    lbu $v1, 0x7($a0)
    bne $v1, $v0, 2f
     nop
    lui $a0, %hi(StoryFlowEndingOpen)
    j 3f
     addiu $a0, $a0, %lo(StoryFlowEndingOpen)
2:
    lbu $v0, 0x23($a0)
    lui $a0, %hi(StoryFlowTownOpen)
    beq $v0, $zero, 3f
     addiu $a0, $a0, %lo(StoryFlowTownOpen)
    lui $a0, %hi(StoryFlowEarnedScene)
    addiu $a0, $a0, %lo(StoryFlowEarnedScene)
3:
    jal SceneSetStep
     nop
4:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80015028 StoryFlowFirstRaceScene
# WHAT IT DOES: Shows the scene that follows the first race of the story.
# HOW: Scene 10 of kind 2, as a child.
# Entry: nothing. Exit: nothing.
.section .text.StoryFlowFirstRaceScene, "ax", @progbits
.globl StoryFlowFirstRaceScene
StoryFlowFirstRaceScene:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    li $a0, 0xA
    jal CutsceneChoose
     li $a1, 0x2
    lui $a0, %hi(CutsceneStart)
    addiu $a0, $a0, %lo(CutsceneStart)
    jal SceneStartChild
     li $a1, 0x64
    lui $a0, %hi(StoryFlowFirstRaceDone)
    jal SceneSetStep
     addiu $a0, $a0, %lo(StoryFlowFirstRaceDone)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80015064 StoryFlowFirstRaceDone
# WHAT IT DOES: Goes to the town when that scene is over.
# HOW: Waits for the child's result.
# Entry: nothing. Exit: nothing.
.section .text.StoryFlowFirstRaceDone, "ax", @progbits
.globl StoryFlowFirstRaceDone
StoryFlowFirstRaceDone:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneTakeResult
     nop
    sll $v0, $v0, 16
    beq $v0, $zero, 1f
     nop
    lui $a0, %hi(StoryFlowTownOpen)
    jal SceneSetStep
     addiu $a0, $a0, %lo(StoryFlowTownOpen)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80015098 StoryFlowEarnedScene
# WHAT IT DOES: Shows the scene a race has earned.
# HOW: The scene noted by the race, of kind 2, as a child.
# Entry: nothing. Exit: nothing.
.section .text.StoryFlowEarnedScene, "ax", @progbits
.globl StoryFlowEarnedScene
StoryFlowEarnedScene:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lbu $a0, 0x23($v0)
    jal CutsceneChoose
     li $a1, 0x2
    lui $a0, %hi(CutsceneStart)
    addiu $a0, $a0, %lo(CutsceneStart)
    jal SceneStartChild
     li $a1, 0x64
    lui $a0, %hi(StoryFlowEarnedDone)
    jal SceneSetStep
     addiu $a0, $a0, %lo(StoryFlowEarnedDone)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800150DC StoryFlowEarnedDone
# WHAT IT DOES: Goes to the town when the earned scene is over.
# HOW: Waits for the child's result and forgets the scene.
# Entry: nothing. Exit: nothing.
.section .text.StoryFlowEarnedDone, "ax", @progbits
.globl StoryFlowEarnedDone
StoryFlowEarnedDone:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneTakeResult
     nop
    sll $v0, $v0, 16
    beq $v0, $zero, 1f
     nop
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lui $a0, %hi(StoryFlowTownOpen)
    addiu $a0, $a0, %lo(StoryFlowTownOpen)
    jal SceneSetStep
     sb $zero, 0x23($v0)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001511C StoryFlowEndingOpen
# WHAT IT DOES: Shows the ending.
# HOW: Makes its scene as a child and waits.
# Entry: nothing. Exit: nothing.
.section .text.StoryFlowEndingOpen, "ax", @progbits
.globl StoryFlowEndingOpen
StoryFlowEndingOpen:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lui $a0, %hi(CreditsSetUp)
    addiu $a0, $a0, %lo(CreditsSetUp)
    jal SceneStartChild
     li $a1, 0x64
    lui $a0, %hi(StoryFlowEndingDone)
    jal SceneSetStep
     addiu $a0, $a0, %lo(StoryFlowEndingDone)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001514C StoryFlowEndingDone
# WHAT IT DOES: Goes on after the ending.
# HOW: Earned scene 8 is not shown now but noted in the saved game, for the town to show.
# Entry: nothing. Exit: nothing.
.section .text.StoryFlowEndingDone, "ax", @progbits
.globl StoryFlowEndingDone
StoryFlowEndingDone:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneTakeResult
     nop
    sll $v0, $v0, 16
    beq $v0, $zero, 2f
     li $v0, 0x8
    lui $a0, %hi(session)
    lw $a0, %lo(session)($a0)
    lbu $v1, 0x23($a0)
    bne $v1, $v0, 1f
     li $v0, 0x1
    sb $zero, 0x23($a0)
    lui $v1, %hi(saved_game)
    lw $v1, %lo(saved_game)($v1)
    sb $v0, 0x51($v1)
1:
    lui $a0, %hi(StoryFlowKeepEnding)
    jal SceneSetStep
     addiu $a0, $a0, %lo(StoryFlowKeepEnding)
2:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800151A4 StoryFlowKeepEnding
# WHAT IT DOES: Shows the saved games after the ending, so that the end can be kept.
# HOW: Marks that the ending has been seen and makes the scene as a child.
# Entry: nothing. Exit: nothing.
.section .text.StoryFlowKeepEnding, "ax", @progbits
.globl StoryFlowKeepEnding
StoryFlowKeepEnding:
    addiu $sp, $sp, -0x18
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lui $a0, %hi(SaveSlotsInit)
    addiu $a0, $a0, %lo(SaveSlotsInit)
    li $v0, 0x1
    li $a1, 0x96
    sw $ra, 0x10($sp)
    jal SceneStartChild
     sb $v0, 0x25($v1)
    lui $a0, %hi(StoryFlowKeepDone)
    jal SceneSetStep
     addiu $a0, $a0, %lo(StoryFlowKeepDone)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800151E4 StoryFlowKeepDone
# WHAT IT DOES: Ends the story when the saving is done.
# HOW: Waits for the child's result.
# Entry: nothing. Exit: nothing.
.section .text.StoryFlowKeepDone, "ax", @progbits
.globl StoryFlowKeepDone
StoryFlowKeepDone:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneTakeResult
     nop
    sll $v0, $v0, 16
    beq $v0, $zero, 1f
     nop
    lui $a0, %hi(StoryFlowTitleAgain)
    jal SceneEnd
     addiu $a0, $a0, %lo(StoryFlowTitleAgain)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80015218 StoryFlowTitleAgain
# WHAT IT DOES: Starts the title again when the story's scene is gone.
# HOW: Makes the scene that leads there.
# Entry: nothing. Exit: nothing.
.section .text.StoryFlowTitleAgain, "ax", @progbits
.globl StoryFlowTitleAgain
StoryFlowTitleAgain:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lui $a0, %hi(FrontFlowFromTitle)
    addiu $a0, $a0, %lo(FrontFlowFromTitle)
    jal SceneStart
     li $a1, 0xC8
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001523C TownEntryGet
# WHAT IT DOES: Tells how the town is entered.
# HOW: Reads the mark.
# Entry: nothing. Exit: the mark.
.section .text.TownEntryGet, "ax", @progbits
.globl TownEntryGet
TownEntryGet:
    lui $v0, %hi(town_entry)
    jr $ra
     lbu $v0, %lo(town_entry)($v0)

# @routine 80015248 TownEntrySet
# WHAT IT DOES: Sets how the town is entered next.
# HOW: Stores the mark.
# Entry: the mark. Exit: nothing.
.section .text.TownEntrySet, "ax", @progbits
.globl TownEntrySet
TownEntrySet:
    lui $at, %hi(town_entry)
    jr $ra
     sb $a0, %lo(town_entry)($at)
