# What several players go through: how many they are, the saved game, the kind of
# game, the course, the riders, and one race after the other.

.set noreorder
.set noat
.set nomacro

# @routine 80021D20 VersusFlowInit
# WHAT IT DOES: Starts the game for several players.
# HOW: Clears its few bytes of memory and goes on in the same frame.
# Entry: nothing. Exit: nothing.
.section .text.VersusFlowInit, "ax", @progbits
.globl VersusFlowInit
VersusFlowInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneGetMemory
     li $a0, 0x4
    lui $a0, %hi(VersusFlowPlayers)
    addiu $a0, $a0, %lo(VersusFlowPlayers)
    sh $zero, 0x0($v0)
    jal SceneRunStep
     sb $zero, 0x2($v0)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80021D50 VersusFlowPlayers
# WHAT IT DOES: Asks how many players there are.
# HOW: Starts that scene and waits for it.
# Entry: nothing. Exit: nothing.
.section .text.VersusFlowPlayers, "ax", @progbits
.globl VersusFlowPlayers
VersusFlowPlayers:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SongPlay
     li $a0, 0x2
    lui $a0, %hi(PlayerCountInit)
    addiu $a0, $a0, %lo(PlayerCountInit)
    jal SceneStartChild
     li $a1, 0x64
    lui $a0, %hi(VersusFlowPlayersDone)
    jal SceneSetStep
     addiu $a0, $a0, %lo(VersusFlowPlayersDone)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80021D88 VersusFlowPlayersDone
# WHAT IT DOES: Goes on or back once the number of players is known.
# HOW: By what the scene told.
# Entry: nothing. Exit: nothing.
.section .text.VersusFlowPlayersDone, "ax", @progbits
.globl VersusFlowPlayersDone
VersusFlowPlayersDone:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneMemory
     nop
    jal SceneTakeResult
     nop
    sll $v0, $v0, 16
    sra $v1, $v0, 16
    li $v0, 0x1
    bne $v1, $v0, 1f
     li $v0, 0xFF
    lui $a0, %hi(VersusFlowSaveSlots)
    jal SceneSetStep
     addiu $a0, $a0, %lo(VersusFlowSaveSlots)
    j 2f
     nop
1:
    bne $v1, $v0, 2f
     nop
    lui $a0, %hi(VersusFlowLeave)
    jal SceneEnd
     addiu $a0, $a0, %lo(VersusFlowLeave)
2:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80021DE8 VersusFlowSaveSlots
# WHAT IT DOES: Lets the players choose a saved game.
# HOW: Starts that scene and waits for it.
# Entry: nothing. Exit: nothing.
.section .text.VersusFlowSaveSlots, "ax", @progbits
.globl VersusFlowSaveSlots
VersusFlowSaveSlots:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lui $a0, %hi(SaveSlotsInit)
    addiu $a0, $a0, %lo(SaveSlotsInit)
    jal SceneStartChild
     li $a1, 0x64
    lui $a0, %hi(VersusFlowSaveSlotsDone)
    jal SceneSetStep
     addiu $a0, $a0, %lo(VersusFlowSaveSlotsDone)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80021E18 VersusFlowSaveSlotsDone
# WHAT IT DOES: Goes on or back after the saved games.
# HOW: By what the scene told.
# Entry: nothing. Exit: nothing.
.section .text.VersusFlowSaveSlotsDone, "ax", @progbits
.globl VersusFlowSaveSlotsDone
VersusFlowSaveSlotsDone:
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
    lui $a0, %hi(VersusFlowLeave)
    jal SceneEnd
     addiu $a0, $a0, %lo(VersusFlowLeave)
    j 2f
     nop
1:
    lui $a0, %hi(VersusFlowInterlude)
    jal SceneSetStep
     addiu $a0, $a0, %lo(VersusFlowInterlude)
2:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80021E6C VersusFlowGameKind
# WHAT IT DOES: Lets the players choose the kind of game.
# HOW: Starts that scene and waits for it.
# Entry: nothing. Exit: nothing.
.section .text.VersusFlowGameKind, "ax", @progbits
.globl VersusFlowGameKind
VersusFlowGameKind:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lui $a0, %hi(RiderChoiceLoad)
    addiu $a0, $a0, %lo(RiderChoiceLoad)
    jal SceneStartChild
     li $a1, 0x64
    lui $a0, %hi(VersusFlowGameKindDone)
    jal SceneSetStep
     addiu $a0, $a0, %lo(VersusFlowGameKindDone)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80021E9C VersusFlowGameKindDone
# WHAT IT DOES: Goes on to the course, or ends the game for several players.
# HOW: By what the scene told; at the end the music fades.
# Entry: nothing. Exit: nothing.
.section .text.VersusFlowGameKindDone, "ax", @progbits
.globl VersusFlowGameKindDone
VersusFlowGameKindDone:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneTakeResult
     nop
    sll $v0, $v0, 16
    sra $v1, $v0, 16
    li $v0, 0xFF
    bne $v1, $v0, 1f
     li $v0, 0x1
    jal SongFadeOut
     li $a0, 0x14
    lui $a0, %hi(VersusFlowLeave)
    jal SceneEnd
     addiu $a0, $a0, %lo(VersusFlowLeave)
    j 2f
     nop
1:
    bne $v1, $v0, 2f
     nop
    lui $a0, %hi(VersusFlowCourse)
    jal SceneSetStep
     addiu $a0, $a0, %lo(VersusFlowCourse)
2:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80021EFC VersusFlowCourse
# WHAT IT DOES: Lets the players choose a course.
# HOW: Starts that scene and waits for it.
# Entry: nothing. Exit: nothing.
.section .text.VersusFlowCourse, "ax", @progbits
.globl VersusFlowCourse
VersusFlowCourse:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lui $a0, %hi(CourseSelectOpenList)
    addiu $a0, $a0, %lo(CourseSelectOpenList)
    jal SceneStartChild
     li $a1, 0x64
    lui $a0, %hi(VersusFlowCourseDone)
    jal SceneSetStep
     addiu $a0, $a0, %lo(VersusFlowCourseDone)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80021F2C VersusFlowCourseDone
# WHAT IT DOES: Goes on or back after the choice of a course.
# HOW: By what the scene told.
# Entry: nothing. Exit: nothing.
.section .text.VersusFlowCourseDone, "ax", @progbits
.globl VersusFlowCourseDone
VersusFlowCourseDone:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneTakeResult
     nop
    sll $v0, $v0, 16
    sra $v1, $v0, 16
    li $v0, 0xFF
    bne $v1, $v0, 1f
     li $v0, 0x1
    lui $a0, %hi(VersusFlowGameKind)
    j 2f
     addiu $a0, $a0, %lo(VersusFlowGameKind)
1:
    bne $v1, $v0, 3f
     nop
    lui $a0, %hi(VersusFlowRiders)
    addiu $a0, $a0, %lo(VersusFlowRiders)
2:
    jal SceneSetStep
     nop
3:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80021F80 VersusFlowRiders
# WHAT IT DOES: Lets the players choose their riders and boards.
# HOW: Starts that scene and waits for it.
# Entry: nothing. Exit: nothing.
.section .text.VersusFlowRiders, "ax", @progbits
.globl VersusFlowRiders
VersusFlowRiders:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SongPlay
     li $a0, 0x2
    lui $a0, %hi(RiderSelectInit)
    addiu $a0, $a0, %lo(RiderSelectInit)
    jal SceneStartChild
     li $a1, 0x64
    lui $a0, %hi(VersusFlowRidersDone)
    jal SceneSetStep
     addiu $a0, $a0, %lo(VersusFlowRidersDone)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80021FB8 VersusFlowRidersDone
# WHAT IT DOES: Goes on to the race or back to the course.
# HOW: By what the scene told; before a race the music fades.
# Entry: nothing. Exit: nothing.
.section .text.VersusFlowRidersDone, "ax", @progbits
.globl VersusFlowRidersDone
VersusFlowRidersDone:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneTakeResult
     nop
    sll $v0, $v0, 16
    sra $v1, $v0, 16
    beq $v1, $zero, 3f
     li $v0, 0x1
    bne $v1, $v0, 1f
     li $v0, 0xFF
    jal SongFadeOut
     li $a0, 0x10
    lui $a0, %hi(VersusFlowRace)
    j 2f
     addiu $a0, $a0, %lo(VersusFlowRace)
1:
    bne $v1, $v0, 3f
     nop
    lui $a0, %hi(VersusFlowCourse)
    addiu $a0, $a0, %lo(VersusFlowCourse)
2:
    jal SceneSetStep
     nop
3:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80022018 VersusFlowInterlude
# WHAT IT DOES: Shows the scene between the saved games and the kind of game.
# HOW: Starts it and waits for it.
# Entry: nothing. Exit: nothing.
.section .text.VersusFlowInterlude, "ax", @progbits
.globl VersusFlowInterlude
VersusFlowInterlude:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lui $a0, %hi(RumbleCheckStart)
    addiu $a0, $a0, %lo(RumbleCheckStart)
    jal SceneStartChild
     li $a1, 0x96
    lui $a0, %hi(VersusFlowInterludeDone)
    jal SceneSetStep
     addiu $a0, $a0, %lo(VersusFlowInterludeDone)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80022048 VersusFlowInterludeDone
# WHAT IT DOES: Goes on to the kind of game once that scene has ended.
# HOW: Any result will do.
# Entry: nothing. Exit: nothing.
.section .text.VersusFlowInterludeDone, "ax", @progbits
.globl VersusFlowInterludeDone
VersusFlowInterludeDone:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneTakeResult
     nop
    sll $v0, $v0, 16
    beq $v0, $zero, 1f
     nop
    lui $a0, %hi(VersusFlowGameKind)
    jal SceneSetStep
     addiu $a0, $a0, %lo(VersusFlowGameKind)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8002207C VersusFlowRace
# WHAT IT DOES: Runs a race.
# HOW: Starts its scene and waits for it.
# Entry: nothing. Exit: nothing.
.section .text.VersusFlowRace, "ax", @progbits
.globl VersusFlowRace
VersusFlowRace:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lui $a0, %hi(RaceSceneInit)
    addiu $a0, $a0, %lo(RaceSceneInit)
    jal SceneStartChild
     li $a1, 0x64
    lui $a0, %hi(VersusFlowRaceDone)
    jal SceneSetStep
     addiu $a0, $a0, %lo(VersusFlowRaceDone)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800220AC VersusFlowRaceDone
# WHAT IT DOES: Races again, or goes back to the kind of game.
# HOW: A result of 1 asks for the same race once more.
# Entry: nothing. Exit: nothing.
.section .text.VersusFlowRaceDone, "ax", @progbits
.globl VersusFlowRaceDone
VersusFlowRaceDone:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal SceneTakeResult
     sw $s0, 0x10($sp)
    sll $v0, $v0, 16
    sra $s0, $v0, 16
    beq $s0, $zero, 2f
     addu $a0, $zero, $zero
    addu $a1, $zero, $zero
    jal ViewFade
     addu $a2, $zero, $zero
    li $v0, 0x1
    lui $a0, %hi(VersusFlowGameKind)
    bne $s0, $v0, 1f
     addiu $a0, $a0, %lo(VersusFlowGameKind)
    lui $a0, %hi(VersusFlowRace)
    addiu $a0, $a0, %lo(VersusFlowRace)
1:
    jal SceneSetStep
     nop
2:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80022108 VersusFlowLeave
# WHAT IT DOES: Leaves the game for several players.
# HOW: Starts the title again as a scene of its own.
# Entry: nothing. Exit: nothing.
.section .text.VersusFlowLeave, "ax", @progbits
.globl VersusFlowLeave
VersusFlowLeave:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lui $a0, %hi(FrontFlowFromTitle)
    addiu $a0, $a0, %lo(FrontFlowFromTitle)
    jal SceneStart
     li $a1, 0xC8
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
