# The town and its houses in turn: which one is shown next.

.set noreorder
.set noat
.set nomacro

# @routine 80018EB0 TownFlowStart
# WHAT IT DOES: Starts the town.
# HOW: With the walker in it, or, when he does not walk in, with house 4, the choice of the rider.
# Entry: nothing. Exit: nothing.
.section .text.TownFlowStart, "ax", @progbits
.globl TownFlowStart
TownFlowStart:
    addiu $sp, $sp, -0x18
    li $a0, 0x6
    sw $ra, 0x14($sp)
    jal SceneGetMemory
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    sh $zero, 0x0($s0)
    sb $zero, 0x2($s0)
    jal TownEntryGet
     sb $zero, 0x3($s0)
    andi $v0, $v0, 0xFF
    beq $v0, $zero, 1f
     li $v0, 0x1
    lui $a0, %hi(TownStart)
    addiu $a0, $a0, %lo(TownStart)
    sb $v0, 0x2($s0)
    lui $at, %hi(town_visited)
    sb $v0, %lo(town_visited)($at)
    lui $at, %hi(town_house)
    sb $zero, %lo(town_house)($at)
    jal SceneStartChild
     li $a1, 0x64
    lui $a0, %hi(TownFlowTownDone)
    j 2f
     addiu $a0, $a0, %lo(TownFlowTownDone)
1:
    li $v0, 0x4
    lui $at, %hi(town_house)
    sb $v0, %lo(town_house)($at)
    lui $a0, %hi(HouseVisitStart)
    addiu $a0, $a0, %lo(HouseVisitStart)
    jal SceneStartChild
     li $a1, 0x64
    lui $a0, %hi(TownFlowHouseDone)
    addiu $a0, $a0, %lo(TownFlowHouseDone)
2:
    jal SceneSetStep
     nop
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80018F50 TownFlowTownDone
# WHAT IT DOES: Goes from the town into the house chosen, or away.
# HOW: Houses 3, 6 and 9 hold one of the three extra courses, 13, 14 and 12, each run on its own while the story's course is kept; the others have a scene.
# Entry: nothing. Exit: nothing.
.section .text.TownFlowTownDone, "ax", @progbits
.globl TownFlowTownDone
TownFlowTownDone:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    jal SceneTakeResult
     addu $s0, $v0, $zero
    sll $v0, $v0, 16
    sra $v1, $v0, 16
    beq $v1, $zero, 8f
     li $v0, 0xFF
    bne $v1, $v0, 1f
     nop
    lui $a0, %hi(TownFlowTellCourses)
    jal SceneEnd
     addiu $a0, $a0, %lo(TownFlowTellCourses)
    j 8f
     nop
1:
    lui $a0, %hi(town_house)
    lbu $a0, %lo(town_house)($a0)
    xori $v1, $a0, 0x3
    sltiu $v1, $v1, 0x1
    xori $v0, $a0, 0x9
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    bne $v1, $zero, 2f
     li $v0, 0x6
    bne $a0, $v0, 6f
     nop
2:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x7($v0)
    sb $v0, 0x4($s0)
    lui $v1, %hi(town_house)
    lbu $v1, %lo(town_house)($v1)
    li $v0, 0x3
    bne $v1, $v0, 3f
     li $v0, 0x9
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    j 5f
     li $v0, 0xD
3:
    bne $v1, $v0, 4f
     li $v0, 0xE
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    j 5f
     li $v0, 0xC
4:
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
5:
    sb $v0, 0x7($v1)
    lui $a0, %hi(ExtraCourseStart)
    addiu $a0, $a0, %lo(ExtraCourseStart)
    jal SceneStartChild
     li $a1, 0x64
    j 7f
     nop
6:
    lui $a0, %hi(HouseVisitStart)
    addiu $a0, $a0, %lo(HouseVisitStart)
    jal SceneStartChild
     li $a1, 0x64
    lui $v1, %hi(town_house)
    lbu $v1, %lo(town_house)($v1)
    li $v0, 0x7
    bne $v1, $v0, 7f
     nop
    jal SoundOnceFullLowEcho
     li $a0, 0x22
7:
    lui $a0, %hi(TownFlowHouseDone)
    jal SceneSetStep
     addiu $a0, $a0, %lo(TownFlowHouseDone)
8:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80019078 TownFlowHouseDone
# WHAT IT DOES: Goes on after a house.
# HOW: Result 0x44 leads to the prize course. After a house that did something the town comes again, once with the scene the ending left behind.
#      Leaving the first choice of a rider leads back out of the town. After an extra course the story's course is set again.
# Entry: nothing. Exit: nothing.
.section .text.TownFlowHouseDone, "ax", @progbits
.globl TownFlowHouseDone
TownFlowHouseDone:
    addiu $sp, $sp, -0x20
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    jal SceneTakeResult
     addu $s1, $v0, $zero
    sll $v0, $v0, 16
    sra $s0, $v0, 16
    beq $s0, $zero, 9f
     nop
    jal SongFadeOut
     li $a0, 0xA
    li $v0, 0x44
    bne $s0, $v0, 1f
     li $v0, 0x1
    lui $a0, %hi(TownFlowTellFirst)
    jal SceneEnd
     addiu $a0, $a0, %lo(TownFlowTellFirst)
    j 9f
     nop
1:
    bne $s0, $v0, 3f
     li $v0, 0xFE
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    lbu $v0, 0x51($v0)
    beq $v0, $zero, 2f
     li $a0, 0x8
    jal CutsceneChoose
     li $a1, 0x2
    lui $a0, %hi(CutsceneStart)
    addiu $a0, $a0, %lo(CutsceneStart)
    jal SceneStartChild
     li $a1, 0x64
    lui $a0, %hi(TownFlowSceneDone)
    j 8f
     addiu $a0, $a0, %lo(TownFlowSceneDone)
2:
    lui $a0, %hi(TownStart)
    addiu $a0, $a0, %lo(TownStart)
    li $v0, 0x1
    sb $v0, 0x2($s1)
    lui $at, %hi(town_visited)
    sb $v0, %lo(town_visited)($at)
    j 7f
     li $a1, 0x64
3:
    beq $s0, $v0, 4f
     li $v0, 0xFF
    bne $s0, $v0, 5f
     nop
    lbu $v0, 0x2($s1)
    bne $v0, $zero, 5f
     nop
4:
    lui $a0, %hi(TownFlowTellBack)
    jal SceneEnd
     addiu $a0, $a0, %lo(TownFlowTellBack)
    j 9f
     nop
5:
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lbu $v0, 0x7($v1)
    sltiu $v0, $v0, 0xC
    bne $v0, $zero, 6f
     nop
    lbu $v0, 0x4($s1)
    sb $v0, 0x7($v1)
6:
    lui $a0, %hi(TownStart)
    addiu $a0, $a0, %lo(TownStart)
    li $a1, 0x64
7:
    jal SceneStartChild
     nop
    lui $a0, %hi(TownFlowTownDone)
    addiu $a0, $a0, %lo(TownFlowTownDone)
8:
    jal SceneSetStep
     nop
9:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800191B4 TownFlowSceneDone
# WHAT IT DOES: Goes to the town after the scene the ending left behind.
# HOW: Waits for the child's result and forgets the scene.
# Entry: nothing. Exit: nothing.
.section .text.TownFlowSceneDone, "ax", @progbits
.globl TownFlowSceneDone
TownFlowSceneDone:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    jal SceneTakeResult
     addu $s0, $v0, $zero
    sll $v0, $v0, 16
    beq $v0, $zero, 1f
     nop
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    lui $a0, %hi(TownStart)
    addiu $a0, $a0, %lo(TownStart)
    sb $zero, 0x51($v0)
    li $v0, 0x1
    sb $v0, 0x2($s0)
    lui $at, %hi(town_visited)
    sb $v0, %lo(town_visited)($at)
    jal SceneStartChild
     li $a1, 0x64
    lui $a0, %hi(TownFlowTownDone)
    jal SceneSetStep
     addiu $a0, $a0, %lo(TownFlowTownDone)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80019220 TownFlowTellCourses
# WHAT IT DOES: Tells the parent scene that the walker left the town for the courses.
# HOW: Result 0xFF.
# Entry: nothing. Exit: nothing.
.section .text.TownFlowTellCourses, "ax", @progbits
.globl TownFlowTellCourses
TownFlowTellCourses:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneSetResult
     li $a0, 0xFF
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001923C TownFlowTellBack
# WHAT IT DOES: Tells the parent scene that the first choice of a rider was left.
# HOW: Result 0xFE.
# Entry: nothing. Exit: nothing.
.section .text.TownFlowTellBack, "ax", @progbits
.globl TownFlowTellBack
TownFlowTellBack:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneSetResult
     li $a0, 0xFE
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80019258 TownFlowTellFirst
# WHAT IT DOES: Tells the parent scene that a new story goes to its first course.
# HOW: Result 0x44.
# Entry: nothing. Exit: nothing.
.section .text.TownFlowTellFirst, "ax", @progbits
.globl TownFlowTellFirst
TownFlowTellFirst:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneSetResult
     li $a0, 0x44
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
