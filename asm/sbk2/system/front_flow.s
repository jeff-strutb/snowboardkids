# The front of the game: what follows what from switching on to a chosen game.
# The logos, a demo, then the title, which leads to a demo, to the training
# course, to the options, or out to the menus. Each scene here starts another
# one below itself and waits for its result.

.set noreorder
.set noat
.set nomacro

# @routine 80014480 FrontFlowStart
# WHAT IT DOES: Starts the front of the game for the first time.
# HOW: Takes the memory of the session and of the saved game, which every scene uses, and clears the session.
# Entry: nothing. Exit: nothing.
.section .text.FrontFlowStart, "ax", @progbits
.globl FrontFlowStart
FrontFlowStart:
    addiu $sp, $sp, -0x20
    addu $a0, $zero, $zero
    li $a1, 0x28
    sw $ra, 0x18($sp)
    jal BlockGet
     addiu $a2, $sp, 0x10
    addu $a0, $zero, $zero
    li $a1, 0x5C
    lui $at, %hi(session)
    sw $v0, %lo(session)($at)
    jal BlockGet
     addiu $a2, $sp, 0x10
    lui $at, %hi(saved_game)
    sw $v0, %lo(saved_game)($at)
    lui $at, %hi(story_quit)
    jal SessionReset
     sb $zero, %lo(story_quit)($at)
    lui $a0, %hi(FrontFlowFromLogos)
    jal SceneRunStep
     addiu $a0, $a0, %lo(FrontFlowFromLogos)
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800144DC FrontFlowFromLogos
# WHAT IT DOES: The front of the game with the logos.
# HOW: Clears the screen's fade and what was chosen, then goes on.
# Entry: nothing. Exit: nothing.
.section .text.FrontFlowFromLogos, "ax", @progbits
.globl FrontFlowFromLogos
FrontFlowFromLogos:
    addiu $sp, $sp, -0x18
    li $a0, 0x4
    sw $ra, 0x14($sp)
    jal SceneGetMemory
     sw $s0, 0x10($sp)
    addu $a0, $zero, $zero
    addu $s0, $v0, $zero
    addu $a1, $zero, $zero
    jal ViewFade
     addu $a2, $zero, $zero
    sh $zero, 0x0($s0)
    jal SessionClear
     sb $zero, 0x2($s0)
    lui $a0, %hi(FrontFlowLogos)
    jal SceneRunStep
     addiu $a0, $a0, %lo(FrontFlowLogos)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001452C FrontFlowFromTitle
# WHAT IT DOES: The front of the game from the title on, after a game is over.
# HOW: Clears the screen's fade and what was chosen, then goes on.
# Entry: nothing. Exit: nothing.
.section .text.FrontFlowFromTitle, "ax", @progbits
.globl FrontFlowFromTitle
FrontFlowFromTitle:
    addiu $sp, $sp, -0x18
    li $a0, 0x4
    sw $ra, 0x14($sp)
    jal SceneGetMemory
     sw $s0, 0x10($sp)
    addu $a0, $zero, $zero
    addu $s0, $v0, $zero
    addu $a1, $zero, $zero
    jal ViewFade
     addu $a2, $zero, $zero
    sh $zero, 0x0($s0)
    jal SessionClear
     sb $zero, 0x2($s0)
    lui $a0, %hi(FrontFlowTitle)
    jal SceneRunStep
     addiu $a0, $a0, %lo(FrontFlowTitle)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001457C FrontFlowLogos
# WHAT IT DOES: Shows the logos.
# HOW: Starts their scene and waits for it with FrontFlowWaitLogos.
# Entry: nothing. Exit: nothing.
.section .text.FrontFlowLogos, "ax", @progbits
.globl FrontFlowLogos
FrontFlowLogos:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lui $a0, %hi(LogoSceneStart)
    addiu $a0, $a0, %lo(LogoSceneStart)
    jal SceneStartChild
     li $a1, 0x64
    lui $a0, %hi(FrontFlowWaitLogos)
    jal SceneSetStep
     addiu $a0, $a0, %lo(FrontFlowWaitLogos)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800145AC FrontFlowWaitLogos
# WHAT IT DOES: Waits for the logos to end.
# HOW: Then the first demo.
# Entry: nothing. Exit: nothing.
.section .text.FrontFlowWaitLogos, "ax", @progbits
.globl FrontFlowWaitLogos
FrontFlowWaitLogos:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneTakeResult
     nop
    sll $v0, $v0, 16
    beq $v0, $zero, 1f
     nop
    lui $a0, %hi(FrontFlowFirstDemo)
    jal SceneSetStep
     addiu $a0, $a0, %lo(FrontFlowFirstDemo)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800145E0 FrontFlowFirstDemo
# WHAT IT DOES: Starts the first kind of demo.
# HOW: A race of kind 3.
# Entry: nothing. Exit: nothing.
.section .text.FrontFlowFirstDemo, "ax", @progbits
.globl FrontFlowFirstDemo
FrontFlowFirstDemo:
    addiu $sp, $sp, -0x18
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lui $a0, %hi(RaceSceneInit)
    addiu $a0, $a0, %lo(RaceSceneInit)
    li $v0, 0x3
    li $a1, 0x96
    sw $ra, 0x10($sp)
    jal SceneStartChild
     sb $v0, 0x4($v1)
    lui $a0, %hi(FrontFlowWaitFirstDemo)
    jal SceneSetStep
     addiu $a0, $a0, %lo(FrontFlowWaitFirstDemo)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80014620 FrontFlowWaitFirstDemo
# WHAT IT DOES: Waits for that demo to end.
# HOW: Then the title.
# Entry: nothing. Exit: nothing.
.section .text.FrontFlowWaitFirstDemo, "ax", @progbits
.globl FrontFlowWaitFirstDemo
FrontFlowWaitFirstDemo:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneTakeResult
     nop
    sll $v0, $v0, 16
    beq $v0, $zero, 1f
     nop
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lui $a0, %hi(FrontFlowTitle)
    addiu $a0, $a0, %lo(FrontFlowTitle)
    jal SceneSetStep
     sb $zero, 0x4($v0)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80014660 FrontFlowTitle
# WHAT IT DOES: Shows the title.
# HOW: Starts its scene and waits for it with FrontFlowWaitTitle.
# Entry: nothing. Exit: nothing.
.section .text.FrontFlowTitle, "ax", @progbits
.globl FrontFlowTitle
FrontFlowTitle:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lui $a0, %hi(TitleMenuStart)
    addiu $a0, $a0, %lo(TitleMenuStart)
    jal SceneStartChild
     li $a1, 0x64
    lui $a0, %hi(FrontFlowWaitTitle)
    jal SceneSetStep
     addiu $a0, $a0, %lo(FrontFlowWaitTitle)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80014690 FrontFlowWaitTitle
# WHAT IT DOES: Goes on by what the title found.
# HOW: Demos of the two kinds take turns: the high bits of the demo's number ask for one of the first kind. Any result it does not
#   know leaves the front of the game.
# Entry: nothing. Exit: nothing.
.section .text.FrontFlowWaitTitle, "ax", @progbits
.globl FrontFlowWaitTitle
FrontFlowWaitTitle:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneTakeResult
     nop
    sll $v0, $v0, 16
    sra $v1, $v0, 16
    beq $v1, $zero, 5f
     li $v0, 0x4
    bne $v1, $v0, 2f
     li $v0, 0x2
    lui $a0, %hi(session)
    lw $a0, %lo(session)($a0)
    lbu $v1, 0x5($a0)
    sltiu $v0, $v1, 0x3
    bne $v0, $zero, 1f
     andi $v0, $v1, 0xF
    sb $v0, 0x5($a0)
    lui $a0, %hi(FrontFlowFirstDemo)
    jal SceneSetStep
     addiu $a0, $a0, %lo(FrontFlowFirstDemo)
    j 5f
     nop
1:
    lui $a0, %hi(FrontFlowDemo)
    jal SceneSetStep
     addiu $a0, $a0, %lo(FrontFlowDemo)
    j 5f
     nop
2:
    bne $v1, $v0, 3f
     li $v0, 0x3
    lui $a0, %hi(FrontFlowTraining)
    jal SceneSetStep
     addiu $a0, $a0, %lo(FrontFlowTraining)
    j 5f
     nop
3:
    bne $v1, $v0, 4f
     nop
    lui $a0, %hi(FrontFlowOptions)
    jal SceneSetStep
     addiu $a0, $a0, %lo(FrontFlowOptions)
    j 5f
     nop
4:
    lui $a0, %hi(FrontFlowLeave)
    jal SceneEnd
     addiu $a0, $a0, %lo(FrontFlowLeave)
5:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001474C FrontFlowDemo
# WHAT IT DOES: Starts a demo race.
# HOW: A race of kind 2.
# Entry: nothing. Exit: nothing.
.section .text.FrontFlowDemo, "ax", @progbits
.globl FrontFlowDemo
FrontFlowDemo:
    addiu $sp, $sp, -0x18
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lui $a0, %hi(RaceSceneInit)
    addiu $a0, $a0, %lo(RaceSceneInit)
    li $v0, 0x2
    li $a1, 0x64
    sw $ra, 0x10($sp)
    jal SceneStartChild
     sb $v0, 0x4($v1)
    lui $a0, %hi(FrontFlowWaitDemo)
    jal SceneSetStep
     addiu $a0, $a0, %lo(FrontFlowWaitDemo)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001478C FrontFlowWaitDemo
# WHAT IT DOES: Waits for the demo race to end.
# HOW: Counts to the next of the three, asks for the other kind next time, then the title.
# Entry: nothing. Exit: nothing.
.section .text.FrontFlowWaitDemo, "ax", @progbits
.globl FrontFlowWaitDemo
FrontFlowWaitDemo:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneTakeResult
     nop
    sll $v0, $v0, 16
    beq $v0, $zero, 1f
     lui $v0, 0x5555                      # 0x55555556
    lui $a1, %hi(session)
    lw $a1, %lo(session)($a1)
    lbu $a0, 0x5($a1)
    ori $v0, $v0, 0x5556
    addiu $a0, $a0, 0x1
    mult $a0, $v0
    sra $v1, $a0, 31
    mfhi $a2
    subu $v1, $a2, $v1
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    subu $a0, $a0, $v0
    sb $a0, 0x5($a1)
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lbu $v0, 0x5($v1)
    lui $a0, %hi(FrontFlowTitle)
    addiu $a0, $a0, %lo(FrontFlowTitle)
    ori $v0, $v0, 0xF0
    jal SceneSetStep
     sb $v0, 0x5($v1)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80014808 FrontFlowTraining
# WHAT IT DOES: Starts the training course.
# HOW: A race on course 15.
# Entry: nothing. Exit: nothing.
.section .text.FrontFlowTraining, "ax", @progbits
.globl FrontFlowTraining
FrontFlowTraining:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    addiu $sp, $sp, -0x18
    lui $a0, %hi(RaceSceneInit)
    addiu $a0, $a0, %lo(RaceSceneInit)
    sw $ra, 0x10($sp)
    sb $zero, 0x4($v0)
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    li $a1, 0x64
    li $v0, 0xF
    jal SceneStartChild
     sb $v0, 0x7($v1)
    lui $a0, %hi(FrontFlowWaitTraining)
    jal SceneSetStep
     addiu $a0, $a0, %lo(FrontFlowWaitTraining)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80014854 FrontFlowWaitTraining
# WHAT IT DOES: Waits for the training to end.
# HOW: Result 1 starts it again, any other goes to the title.
# Entry: nothing. Exit: nothing.
.section .text.FrontFlowWaitTraining, "ax", @progbits
.globl FrontFlowWaitTraining
FrontFlowWaitTraining:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneTakeResult
     nop
    sll $v0, $v0, 16
    sra $v1, $v0, 16
    beq $v1, $zero, 2f
     li $v0, 0x1
    lui $a0, %hi(FrontFlowTitle)
    bne $v1, $v0, 1f
     addiu $a0, $a0, %lo(FrontFlowTitle)
    lui $a0, %hi(FrontFlowTraining)
    addiu $a0, $a0, %lo(FrontFlowTraining)
1:
    jal SceneSetStep
     nop
2:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001489C FrontFlowOptions
# WHAT IT DOES: Shows the options.
# HOW: Starts their scene and waits for it with FrontFlowWaitOptions.
# Entry: nothing. Exit: nothing.
.section .text.FrontFlowOptions, "ax", @progbits
.globl FrontFlowOptions
FrontFlowOptions:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lui $a0, %hi(OptionsInit)
    addiu $a0, $a0, %lo(OptionsInit)
    jal SceneStartChild
     li $a1, 0x64
    lui $a0, %hi(FrontFlowWaitOptions)
    jal SceneSetStep
     addiu $a0, $a0, %lo(FrontFlowWaitOptions)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800148CC FrontFlowWaitOptions
# WHAT IT DOES: Waits for the options to end.
# HOW: Then the title.
# Entry: nothing. Exit: nothing.
.section .text.FrontFlowWaitOptions, "ax", @progbits
.globl FrontFlowWaitOptions
FrontFlowWaitOptions:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneTakeResult
     nop
    sll $v0, $v0, 16
    beq $v0, $zero, 1f
     nop
    lui $a0, %hi(FrontFlowTitle)
    jal SceneSetStep
     addiu $a0, $a0, %lo(FrontFlowTitle)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80014900 FrontFlowLeave
# WHAT IT DOES: Starts what comes after the front of the game.
# HOW: By the kind: the menus, the scene that was set aside, or VersusFlowInit.
# Entry: nothing. Exit: nothing.
.section .text.FrontFlowLeave, "ax", @progbits
.globl FrontFlowLeave
FrontFlowLeave:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lbu $v1, 0x4($v0)
    li $v0, 0xFF
    bne $v1, $v0, 1f
     nop
    jal CutsceneAnswerNo
     nop
    j 2f
     addu $a0, $v0, $zero
1:
    lui $a0, %hi(VersusFlowInit)
    bne $v1, $zero, 2f
     addiu $a0, $a0, %lo(VersusFlowInit)
    lui $a0, %hi(StoryFlowStart)
    addiu $a0, $a0, %lo(StoryFlowStart)
2:
    jal SceneStart
     li $a1, 0xC8
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80014958 SessionReset
# WHAT IT DOES: Sets what the session keeps from one game to the next.
# HOW: Three laps, not chosen by the player.
# Entry: nothing. Exit: nothing.
.section .text.SessionReset, "ax", @progbits
.globl SessionReset
SessionReset:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    sb $zero, 0x1F($v0)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    sb $zero, 0x20($v0)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    sb $zero, 0x21($v0)
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    li $v0, 0x3
    jr $ra
     sb $v0, 0x22($v1)

# @routine 80014990 SessionClear
# WHAT IT DOES: Clears what the session holds of a game.
# HOW: The laps are the chosen ones if the player chose them.
# Entry: nothing. Exit: nothing.
.section .text.SessionClear, "ax", @progbits
.globl SessionClear
SessionClear:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    sb $zero, 0x4($v0)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    sb $zero, 0x7($v0)
    lui $a0, %hi(session)
    lw $a0, %lo(session)($a0)
    lbu $v1, 0x21($a0)
    li $v0, 0x1
    bne $v1, $v0, 1f
     li $v0, 0x3
    lbu $v0, 0x22($a0)
    j 2f
     sb $v0, 0x19($a0)
1:
    sb $v0, 0x19($a0)
2:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    sb $zero, 0x8($v0)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    addu $v1, $zero, $zero
    sw $zero, 0x0($v0)
3:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    addu $v0, $v0, $v1
    sb $zero, 0x9($v0)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    addu $v0, $v0, $v1
    sb $zero, 0xD($v0)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    addu $v0, $v0, $v1
    sb $zero, 0x15($v0)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    addu $v0, $v0, $v1
    sb $zero, 0x11($v0)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    addu $v0, $v0, $v1
    addiu $v1, $v1, 0x1
    sb $zero, 0x1A($v0)
    slti $v0, $v1, 0x4
    bne $v0, $zero, 3b
     nop
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    sb $zero, 0x1E($v0)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    sb $zero, 0x5($v0)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    sb $zero, 0x23($v0)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    sb $zero, 0x24($v0)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    jr $ra
     sb $zero, 0x25($v0)
