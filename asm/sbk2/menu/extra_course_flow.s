# An extra course entered from the town: its choices, its scenes and its
# race in turn.

.set noreorder
.set noat
.set nomacro

# @routine 80019D50 ExtraCourseStart
# WHAT IT DOES: Starts an extra course.
# HOW: Takes its memory and clears it.
# Entry: nothing. Exit: nothing.
.section .text.ExtraCourseStart, "ax", @progbits
.globl ExtraCourseStart
ExtraCourseStart:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneGetMemory
     li $a0, 0x1E0
    addu $a0, $v0, $zero
    jal BytesClear
     li $a1, 0x1E0
    lui $a0, %hi(ExtraCourseFirstOpen)
    jal SceneSetStep
     addiu $a0, $a0, %lo(ExtraCourseFirstOpen)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80019D84 ExtraCourseFirstOpen
# WHAT IT DOES: Shows the extra course's first screen.
# HOW: When the last fade is over, makes its scene as a child and waits.
# Entry: nothing. Exit: nothing.
.section .text.ExtraCourseFirstOpen, "ax", @progbits
.globl ExtraCourseFirstOpen
ExtraCourseFirstOpen:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal ViewFadeLeft
     addu $a0, $zero, $zero
    bne $v0, $zero, 1f
     nop
    lui $a0, %hi(CourseSelectOpenSingle)
    addiu $a0, $a0, %lo(CourseSelectOpenSingle)
    jal SceneStartChild
     li $a1, 0x64
    lui $a0, %hi(ExtraCourseFirstDone)
    jal SceneSetStep
     addiu $a0, $a0, %lo(ExtraCourseFirstDone)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80019DC4 ExtraCourseFirstDone
# WHAT IT DOES: Goes on after the first screen, or back to the town.
# HOW: Waits for the child's result.
# Entry: nothing. Exit: nothing.
.section .text.ExtraCourseFirstDone, "ax", @progbits
.globl ExtraCourseFirstDone
ExtraCourseFirstDone:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneTakeResult
     nop
    sll $v0, $v0, 16
    sra $v1, $v0, 16
    beq $v1, $zero, 2f
     li $v0, 0xFF
    bne $v1, $v0, 1f
     nop
    lui $a0, %hi(ExtraCourseTell)
    jal SceneEnd
     addiu $a0, $a0, %lo(ExtraCourseTell)
    j 2f
     nop
1:
    lui $a0, %hi(ExtraCourseSecondOpen)
    jal SceneSetStep
     addiu $a0, $a0, %lo(ExtraCourseSecondOpen)
2:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80019E18 ExtraCourseSecondOpen
# WHAT IT DOES: Shows the extra course's second screen, the choice of a board.
# HOW: When the last fade is over, starts the music and makes its scene as a child.
# Entry: nothing. Exit: nothing.
.section .text.ExtraCourseSecondOpen, "ax", @progbits
.globl ExtraCourseSecondOpen
ExtraCourseSecondOpen:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal ViewFadeLeft
     addu $a0, $zero, $zero
    bne $v0, $zero, 1f
     nop
    jal SongPlay
     li $a0, 0x2
    lui $a0, %hi(RiderSelectInit)
    addiu $a0, $a0, %lo(RiderSelectInit)
    jal SceneStartChild
     li $a1, 0x64
    lui $a0, %hi(ExtraCourseSecondDone)
    jal SceneSetStep
     addiu $a0, $a0, %lo(ExtraCourseSecondDone)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80019E60 ExtraCourseSecondDone
# WHAT IT DOES: Goes on after the second screen, or back to the first.
# HOW: Waits for the child's result.
# Entry: nothing. Exit: nothing.
.section .text.ExtraCourseSecondDone, "ax", @progbits
.globl ExtraCourseSecondDone
ExtraCourseSecondDone:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneTakeResult
     nop
    sll $v0, $v0, 16
    sra $v1, $v0, 16
    beq $v1, $zero, 2f
     li $v0, 0xFF
    lui $a0, %hi(ExtraCourseSceneOpen)
    bne $v1, $v0, 1f
     addiu $a0, $a0, %lo(ExtraCourseSceneOpen)
    lui $a0, %hi(ExtraCourseFirstOpen)
    addiu $a0, $a0, %lo(ExtraCourseFirstOpen)
1:
    jal SceneSetStep
     nop
2:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80019EA8 ExtraCourseSceneOpen
# WHAT IT DOES: Shows the course's story scene before the race.
# HOW: Sets the course and scene kind 0 and makes the scene as a child.
# Entry: nothing. Exit: nothing.
.section .text.ExtraCourseSceneOpen, "ax", @progbits
.globl ExtraCourseSceneOpen
ExtraCourseSceneOpen:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal ViewFadeLeft
     addu $a0, $zero, $zero
    bne $v0, $zero, 1f
     nop
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $a0, 0x7($v0)
    jal CutsceneChoose
     addu $a1, $zero, $zero
    lui $a0, %hi(CutsceneStart)
    addiu $a0, $a0, %lo(CutsceneStart)
    jal SceneStartChild
     li $a1, 0x96
    lui $a0, %hi(ExtraCourseSceneDone)
    jal SceneSetStep
     addiu $a0, $a0, %lo(ExtraCourseSceneDone)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80019EFC ExtraCourseSceneDone
# WHAT IT DOES: Goes to the race when the story scene is over.
# HOW: Waits for the child's result.
# Entry: nothing. Exit: nothing.
.section .text.ExtraCourseSceneDone, "ax", @progbits
.globl ExtraCourseSceneDone
ExtraCourseSceneDone:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneTakeResult
     nop
    sll $v0, $v0, 16
    beq $v0, $zero, 1f
     nop
    lui $a0, %hi(ExtraCourseRaceOpen)
    jal SceneSetStep
     addiu $a0, $a0, %lo(ExtraCourseRaceOpen)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80019F30 ExtraCourseRaceOpen
# WHAT IT DOES: Runs the race.
# HOW: Makes its scene as a child and waits.
# Entry: nothing. Exit: nothing.
.section .text.ExtraCourseRaceOpen, "ax", @progbits
.globl ExtraCourseRaceOpen
ExtraCourseRaceOpen:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lui $a0, %hi(RaceSceneInit)
    addiu $a0, $a0, %lo(RaceSceneInit)
    jal SceneStartChild
     li $a1, 0x64
    lui $a0, %hi(ExtraCourseRaceDone)
    jal SceneSetStep
     addiu $a0, $a0, %lo(ExtraCourseRaceDone)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80019F60 ExtraCourseRaceDone
# WHAT IT DOES: Notes how the race on an extra course went and goes on from there.
# HOW: Result 5, 7 or more marks the course as won, another from 3 on as tried; then the next courses open.
#      Result 1 runs it again, a scene set by the race is shown, all else leads back to the town.
# Entry: nothing. Exit: nothing.
.section .text.ExtraCourseRaceDone, "ax", @progbits
.globl ExtraCourseRaceDone
ExtraCourseRaceDone:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal SceneTakeResult
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    sll $v0, $s0, 16
    sra $a0, $v0, 16
    beq $a0, $zero, 5f
     slti $v0, $a0, 0x3
    bne $v0, $zero, 2f
     xori $v1, $a0, 0x5
    sltiu $v1, $v1, 0x1
    slti $v0, $a0, 0x7
    xori $v0, $v0, 0x1
    or $v1, $v1, $v0
    beq $v1, $zero, 1f
     nop
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lui $v1, %hi(saved_game)
    lw $v1, %lo(saved_game)($v1)
    lbu $v0, 0x7($v0)
    addu $v1, $v1, $v0
    li $v0, 0x1
    jal RewardsForCourse
     sb $v0, 0x10($v1)
    j 2f
     nop
1:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lui $v1, %hi(saved_game)
    lw $v1, %lo(saved_game)($v1)
    lbu $v0, 0x7($v0)
    addu $a0, $v1, $v0
    lbu $v1, 0x10($a0)
    li $v0, 0x1
    beq $v1, $v0, 2f
     li $v0, 0x4
    sb $v0, 0x10($a0)
2:
    jal CourseOpenNext
     nop
    sll $v0, $s0, 16
    sra $v0, $v0, 16
    li $v1, 0x1
    bne $v0, $v1, 3f
     nop
    lui $a0, %hi(ExtraCourseRaceOpen)
    jal SceneSetStep
     addiu $a0, $a0, %lo(ExtraCourseRaceOpen)
    j 5f
     nop
3:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x23($v0)
    beq $v0, $zero, 4f
     nop
    lui $a0, %hi(ExtraCourseEarnedOpen)
    jal SceneSetStep
     addiu $a0, $a0, %lo(ExtraCourseEarnedOpen)
    j 5f
     nop
4:
    lui $a0, %hi(ExtraCourseTell)
    jal SceneEnd
     addiu $a0, $a0, %lo(ExtraCourseTell)
5:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001A070 ExtraCourseEarnedOpen
# WHAT IT DOES: Shows the scene the race has earned.
# HOW: The scene noted by the race, of kind 2, as a child.
# Entry: nothing. Exit: nothing.
.section .text.ExtraCourseEarnedOpen, "ax", @progbits
.globl ExtraCourseEarnedOpen
ExtraCourseEarnedOpen:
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
    lui $a0, %hi(ExtraCourseEarnedDone)
    jal SceneSetStep
     addiu $a0, $a0, %lo(ExtraCourseEarnedDone)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001A0B4 ExtraCourseEarnedDone
# WHAT IT DOES: Goes back to the town when the earned scene is over.
# HOW: Waits for the child's result and forgets the scene.
# Entry: nothing. Exit: nothing.
.section .text.ExtraCourseEarnedDone, "ax", @progbits
.globl ExtraCourseEarnedDone
ExtraCourseEarnedDone:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneTakeResult
     nop
    sll $v0, $v0, 16
    beq $v0, $zero, 1f
     nop
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lui $a0, %hi(ExtraCourseTell)
    addiu $a0, $a0, %lo(ExtraCourseTell)
    jal SceneEnd
     sb $zero, 0x23($v0)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001A0F4 ExtraCourseTell
# WHAT IT DOES: Tells the parent scene that the extra course is over.
# HOW: Result 0xFF.
# Entry: nothing. Exit: nothing.
.section .text.ExtraCourseTell, "ax", @progbits
.globl ExtraCourseTell
ExtraCourseTell:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneSetResult
     li $a0, 0xFF
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
