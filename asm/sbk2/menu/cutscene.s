# The scenes that tell the story between races: a script of one or more parts
# for each course, played with actors on a stage.

.set noreorder
.set noat
.set nomacro

# @routine 80003450 CutsceneChoose
# WHAT IT DOES: Chooses the scene of the story that is shown next.
# HOW: Stores the course and which of its scenes.
# Entry: the course, 0 before the race, 1 or 2 after it. Exit: nothing.
.section .text.CutsceneChoose, "ax", @progbits
.globl CutsceneChoose
CutsceneChoose:
    lui $at, %hi(cutscene_course)
    sh $a0, %lo(cutscene_course)($at)
    lui $at, %hi(cutscene_scene)
    jr $ra
     sh $a1, %lo(cutscene_scene)($at)

# @routine 80003464 CutsceneAnswerNo
# WHAT IT DOES: Tells its callers no; what they ask is not known.
# HOW: A constant.
# Entry: nothing. Exit: 0.
.section .text.CutsceneAnswerNo, "ax", @progbits
.globl CutsceneAnswerNo
CutsceneAnswerNo:
    jr $ra
     addu $v0, $zero, $zero

# @routine 8000346C CutsceneNoteScript
# WHAT IT DOES: Notes which part of which script is looked for.
# HOW: Stores the three.
# Entry: the course, the scene, the part. Exit: nothing.
.section .text.CutsceneNoteScript, "ax", @progbits
.globl CutsceneNoteScript
CutsceneNoteScript:
    lui $at, %hi(script_course)
    sh $a0, %lo(script_course)($at)
    lui $at, %hi(script_scene)
    sh $a1, %lo(script_scene)($at)
    lui $at, %hi(script_part)
    jr $ra
     sh $a2, %lo(script_part)($at)

# @routine 80003488 CutsceneStart
# WHAT IT DOES: Starts the scene of the story: loads its code.
# HOW: Overlay D, with the player for scripts and the scripts themselves.
# Entry: nothing. Exit: nothing.
.section .text.CutsceneStart, "ax", @progbits
.globl CutsceneStart
CutsceneStart:
    addiu $sp, $sp, -0x30
    lui $a0, 0x1E                        # 0x001E0000
    addiu $a0, $a0, -0x2E90
    lui $v0, %hi(cutscene_data)
    addiu $v0, $v0, %lo(cutscene_data)
    sw $v0, 0x10($sp)
    lui $v0, %hi(cutscene_data)
    addiu $v0, $v0, %lo(cutscene_data)
    sw $v0, 0x14($sp)
    lui $v0, %hi(cutscene_copy_full)
    addiu $v0, $v0, %lo(cutscene_copy_full)
    sw $v0, 0x18($sp)
    lui $v0, %hi(cutscene_copy_full)
    addiu $v0, $v0, %lo(cutscene_copy_full)
    sw $v0, 0x1C($sp)
    lui $v0, %hi(WindowBorderMake)
    addiu $v0, $v0, %lo(WindowBorderMake)
    lui $a1, 0x1E                        # 0x001E0000
    addiu $a1, $a1, 0x7F60
    lui $a2, %hi(CutsceneCommandFind)
    addiu $a2, $a2, %lo(CutsceneCommandFind)
    lui $a3, %hi(CutsceneCommandFind)
    addiu $a3, $a3, %lo(CutsceneCommandFind)
    sw $ra, 0x28($sp)
    jal RomLoadOverlay
     sw $v0, 0x20($sp)
    lui $a0, %hi(CutsceneSetUp)
    jal SceneSetStep
     addiu $a0, $a0, %lo(CutsceneSetUp)
    lw $ra, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80003508 CutsceneSetUp
# WHAT IT DOES: Sets a scene of the story up.
# HOW: Makes its tasks and three views of the whole screen: one with depth for the stage and two flat ones that lighten from black.
# Entry: nothing. Exit: nothing.
.section .text.CutsceneSetUp, "ax", @progbits
.globl CutsceneSetUp
CutsceneSetUp:
    addiu $sp, $sp, -0x60
    sw $ra, 0x54($sp)
    sw $s4, 0x50($sp)
    sw $s3, 0x4C($sp)
    sw $s2, 0x48($sp)
    sw $s1, 0x44($sp)
    sw $s0, 0x40($sp)
    sdc1 $f20, 0x58($sp)
    jal SceneGetMemory
     li $a0, 0x17E8
    li $a0, 0x40
    li $a1, 0x30
    li $a2, 0x4
    li $a3, 0x4
    addu $s1, $v0, $zero
    li $v0, 0x4
    sb $zero, 0x2($s1)
    sh $zero, 0x0($s1)
    sb $zero, 0x3($s1)
    sw $v0, 0x10($sp)
    sw $zero, 0x14($sp)
    sw $zero, 0x18($sp)
    jal SceneMakeTasks
     sw $zero, 0x1C($sp)
    addiu $s0, $s1, 0x8
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    lui $at, 0x3F80                      # 1f
    mtc1 $at, $f20
    li $a3, 0xA
    li $v0, 0x1
    jal ViewAdd
     sw $v0, 0x10($sp)
    mfc1 $a1, $f20
    mfc1 $a2, $f20
    nop
    jal ViewSetScale
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal ViewSetGroup
     li $a1, 0x1
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    li $a3, -0xA0
    li $s4, -0x78
    li $s3, 0x9F
    li $s2, 0x77
    sw $s4, 0x10($sp)
    sw $s3, 0x14($sp)
    jal ViewSetPlace
     sw $s2, 0x18($sp)
    lui $a1, 0x4220                      # 0x42200000
    lui $a2, 0x3FAA                      # 0x3FAAAAAB
    ori $a2, $a2, 0xAAAB
    lui $a3, 0x4120                      # 0x41200000
    lui $at, 0x461C                      # 0x461C4000
    ori $at, $at, 0x4000
    mtc1 $at, $f0
    addu $a0, $s0, $zero
    jal ViewSetLens
     swc1 $f0, 0x10($sp)
    addiu $a0, $sp, 0x20
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    lui $a3, 0x100                       # 0x01000000
    sw $zero, 0x10($sp)
    sw $zero, 0x14($sp)
    jal XformOrbit
     sw $zero, 0x18($sp)
    lhu $a0, 0xE2($s1)
    jal ViewGroupSetCamera
     addiu $a1, $sp, 0x20
    addu $a0, $zero, $zero
    addu $a1, $zero, $zero
    jal ViewFade
     addu $a2, $zero, $zero
    addiu $s0, $s1, 0x1E0
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    li $a2, 0x1
    li $a3, 0xB
    jal ViewAdd
     sw $zero, 0x10($sp)
    mfc1 $a1, $f20
    mfc1 $a2, $f20
    nop
    jal ViewSetScale
     addu $a0, $s0, $zero
    addu $a0, $s0, $zero
    jal ViewSetGroup
     li $a1, 0x1
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    li $a3, -0xA0
    sw $s4, 0x10($sp)
    sw $s3, 0x14($sp)
    jal ViewSetPlace
     sw $s2, 0x18($sp)
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal ViewSetFadeColour
     addu $a3, $zero, $zero
    addu $a0, $s0, $zero
    li $a1, 0xFF
    jal ViewFade
     addu $a2, $zero, $zero
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    jal ViewFade
     li $a2, 0x8
    addiu $s1, $s1, 0x3B8
    addu $a0, $s1, $zero
    addu $a1, $zero, $zero
    li $a2, 0x3
    li $a3, 0x8
    jal ViewAdd
     sw $zero, 0x10($sp)
    mfc1 $a1, $f20
    addu $a0, $s1, $zero
    jal ViewSetScale
     addu $a2, $a1, $zero
    addu $a0, $s1, $zero
    jal ViewSetGroup
     li $a1, 0x1
    addu $a0, $s1, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    li $a3, -0xA0
    sw $s4, 0x10($sp)
    sw $s3, 0x14($sp)
    jal ViewSetPlace
     sw $s2, 0x18($sp)
    addu $a0, $s1, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal ViewSetFadeColour
     addu $a3, $zero, $zero
    addu $a0, $s1, $zero
    li $a1, 0xFF
    jal ViewFade
     addu $a2, $zero, $zero
    addu $a0, $s1, $zero
    addu $a1, $zero, $zero
    jal ViewFade
     li $a2, 0x8
    lui $a0, %hi(CutsceneNextPart)
    jal SceneSetStep
     addiu $a0, $a0, %lo(CutsceneNextPart)
    lw $ra, 0x54($sp)
    lw $s4, 0x50($sp)
    lw $s3, 0x4C($sp)
    lw $s2, 0x48($sp)
    lw $s1, 0x44($sp)
    lw $s0, 0x40($sp)
    ldc1 $f20, 0x58($sp)
    jr $ra
     addiu $sp, $sp, 0x60

# @routine 8000378C CutsceneNextPart
# WHAT IT DOES: Goes on to the next part of a scene of the story, or ends it.
# HOW: Ends when all parts were played or it was skipped. The second scene of course 11 asks the player something first.
# Entry: nothing. Exit: nothing.
.section .text.CutsceneNextPart, "ax", @progbits
.globl CutsceneNextPart
CutsceneNextPart:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lui $a0, %hi(cutscene_course)
    lh $a0, %lo(cutscene_course)($a0)
    lui $a1, %hi(cutscene_scene)
    lh $a1, %lo(cutscene_scene)($a1)
    jal CutsceneScriptCount
     addu $s0, $v0, $zero
    lh $a2, 0x0($s0)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    slt $v0, $a2, $v0
    beq $v0, $zero, 1f
     nop
    lbu $v0, 0x3($s0)
    beq $v0, $zero, 3f
     nop
1:
    lui $v1, %hi(cutscene_course)
    lh $v1, %lo(cutscene_course)($v1)
    li $v0, 0xB
    bne $v1, $v0, 2f
     li $v0, 0x1
    lui $v1, %hi(cutscene_scene)
    lh $v1, %lo(cutscene_scene)($v1)
    bne $v1, $v0, 2f
     addiu $a0, $s0, 0x1E0
    addu $a1, $zero, $zero
    jal ViewFade
     addu $a2, $zero, $zero
    jal FadingRowStart
     addiu $a0, $s0, 0x17E0
    lui $a0, %hi(CutsceneWaitAnswer)
    j 4f
     addiu $a0, $a0, %lo(CutsceneWaitAnswer)
2:
    jal SongFadeOut
     li $a0, 0x2
    jal ViewRemove
     addiu $a0, $s0, 0x3B8
    jal ViewRemove
     addiu $a0, $s0, 0x1E0
    jal ViewRemove
     addiu $a0, $s0, 0x8
    lui $a0, %hi(CutsceneOver)
    jal SceneEnd
     addiu $a0, $a0, %lo(CutsceneOver)
    j 5f
     nop
3:
    lui $a0, %hi(cutscene_course)
    lh $a0, %lo(cutscene_course)($a0)
    lui $a1, %hi(cutscene_scene)
    jal CutsceneNoteScript
     lh $a1, %lo(cutscene_scene)($a1)
    lhu $v0, 0x0($s0)
    addiu $a0, $s0, 0x5B0
    addiu $v0, $v0, 0x1
    jal CutsceneScriptInit
     sh $v0, 0x0($s0)
    lui $a0, %hi(CutscenePlayPart)
    addiu $a0, $a0, %lo(CutscenePlayPart)
4:
    jal SceneSetStep
     nop
5:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80003898 CutscenePlayPart
# WHAT IT DOES: Plays one part of a scene of the story.
# HOW: Finds the script, sets the stage up, waits four frames and plays. START skips: sound and views go dark in 16 frames and no other part is played. At the end all tasks and the stage go.
# Entry: nothing. Exit: nothing.
# @table 8009DCE0 CutscenePlayPart_table
.section .text.CutscenePlayPart, "ax", @progbits
.globl CutscenePlayPart
CutscenePlayPart:
    addiu $sp, $sp, -0x40
    sw $ra, 0x38($sp)
    sw $s3, 0x34($sp)
    sw $s2, 0x30($sp)
    sw $s1, 0x2C($sp)
    jal SceneMemory
     sw $s0, 0x28($sp)
    addu $s3, $v0, $zero
    lbu $v1, 0x2($s3)
    sltiu $v0, $v1, 0xC
    beq $v0, $zero, 21f
     sll $v0, $v1, 2
    lui $at, %hi(CutscenePlayPart_table)
    addu $at, $at, $v0
    lw $v0, %lo(CutscenePlayPart_table)($at)
    jr $v0
     nop
1:
    lui $a0, %hi(script_course)
    lh $a0, %lo(script_course)($a0)
    lui $a1, %hi(script_scene)
    lh $a1, %lo(script_scene)($a1)
    lui $a2, %hi(script_part)
    lh $a2, %lo(script_part)($a2)
    li $v0, 0x4
    jal CutsceneScriptLoad
     sh $v0, 0x17DE($s3)
    beq $v0, $zero, 20f
     sw $v0, 0x17D8($s3)
    li $v0, 0x1
    j 22f
     sb $v0, 0x2($s3)
2:
    lw $a0, 0x17D8($s3)
    jal CutsceneScriptTake
     nop
    bne $v0, $zero, 3f
     li $v0, 0x2
    li $v0, 0x8
    j 22f
     sb $v0, 0x2($s3)
3:
    j 22f
     sb $v0, 0x2($s3)
4:
    addiu $s0, $s3, 0x5B0
    addu $a0, $s0, $zero
    addiu $a1, $s3, 0x8
    addiu $a2, $s3, 0x1E0
    jal CutscenePlayerInit
     addiu $a3, $s3, 0x3B8
    jal CutsceneFiguresDisplayOff
     addu $a0, $s0, $zero
    li $v0, 0x4
    j 22f
     sb $v0, 0x2($s3)
5:
    lh $v0, 0x17DE($s3)
    bne $v0, $zero, 6f
     addu $v1, $v0, $zero
    li $v0, 0x3
    j 22f
     sb $v0, 0x2($s3)
6:
    addiu $v0, $v1, -0x1
    j 22f
     sh $v0, 0x17DE($s3)
7:
    lui $v0, %hi(cutscene_scene)
    lh $v0, %lo(cutscene_scene)($v0)
    bne $v0, $zero, 8f
     addiu $s2, $s3, 0x5B0
    lh $v1, 0x0($s3)
    li $v0, 0x1
    bnel $v1, $v0, 9f
     addu $a0, $s2, $zero
    jal CutsceneScriptTitle
     nop
    lui $a1, %hi(cutscene_course+0x1)
    lb $a1, %lo(cutscene_course+0x1)($a1)
    li $a0, 0x1
    jal CutsceneTitleShow
     andi $a2, $v0, 0xFF
8:
    addu $a0, $s2, $zero
9:
    addiu $s0, $s3, 0x5C0
    jal PlaceDrawTaskMake
     addu $a1, $s0, $zero
    addu $a0, $s0, $zero
    addiu $s1, $s3, 0x590
    addu $a1, $s1, $zero
    addiu $s0, $s3, 0x5A8
    jal PlaceLight
     addu $a2, $s0, $zero
    jal PictureRateSet
     addu $a0, $zero, $zero
    addu $a0, $s2, $zero
    addiu $a1, $s3, 0x8
    addu $a2, $s1, $zero
    addu $a3, $s0, $zero
    sw $zero, 0x10($sp)
    jal CutscenePlayerStart
     sw $zero, 0x14($sp)
    li $v0, 0x5
    sb $v0, 0x2($s3)
10:
    jal CutscenePlayerUpdate
     addiu $a0, $s3, 0x5B0
    bne $v0, $zero, 11f
     li $v0, 0x8
    sb $v0, 0x2($s3)
11:
    lui $v0, %hi(pads_pressed)
    lw $v0, %lo(pads_pressed)($v0)
    andi $v0, $v0, 0x1000
    beq $v0, $zero, 22f
     li $v0, 0x6
    j 22f
     sb $v0, 0x2($s3)
12:
    jal CutscenePlayerUpdate
     addiu $a0, $s3, 0x5B0
    bne $v0, $zero, 13f
     li $a0, 0x10
    li $v0, 0x8
    sb $v0, 0x2($s3)
13:
    li $v0, 0x10
    jal SongFadeOut
     sh $v0, 0x17DC($s3)
    jal MusicStopSounds
     li $a0, 0x10
    addiu $s0, $s3, 0x8
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal ViewSetFadeColour
     addu $a3, $zero, $zero
    addu $a0, $s0, $zero
    li $a1, 0xFF
    jal ViewFade
     li $a2, 0x10
    addiu $s0, $s3, 0x1E0
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal ViewSetFadeColour
     addu $a3, $zero, $zero
    addu $a0, $s0, $zero
    li $a1, 0xFF
    jal ViewFade
     li $a2, 0x10
    addiu $s0, $s3, 0x3B8
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal ViewSetFadeColour
     addu $a3, $zero, $zero
    addu $a0, $s0, $zero
    li $a1, 0xFF
    jal ViewFade
     li $a2, 0x10
    li $v0, 0x1
    sb $v0, 0x3($s3)
    li $v0, 0x7
    j 22f
     sb $v0, 0x2($s3)
14:
    jal CutscenePlayerUpdate
     addiu $a0, $s3, 0x5B0
    bne $v0, $zero, 15f
     li $v0, 0x8
    sb $v0, 0x2($s3)
15:
    lh $v0, 0x17DC($s3)
    bne $v0, $zero, 16f
     li $v0, 0x8
    sb $v0, 0x2($s3)
16:
    lhu $v0, 0x17DC($s3)
    addiu $v0, $v0, -0x1
    j 22f
     sh $v0, 0x17DC($s3)
17:
    jal TaskEndKind
     addu $a0, $zero, $zero
    jal TaskEndKind
     li $a0, 0x2
    jal TaskEndKind
     li $a0, 0x3
    jal TaskEndKind
     li $a0, 0x1
    li $v0, 0x9
    j 22f
     sb $v0, 0x2($s3)
18:
    li $v0, 0xA
    j 22f
     sb $v0, 0x2($s3)
19:
    jal CutscenePlayerFree
     addiu $a0, $s3, 0x5B0
20:
    li $v0, 0xB
    j 22f
     sb $v0, 0x2($s3)
21:
    jal PictureRateSet
     addu $a0, $zero, $zero
    addiu $a0, $s3, 0x8
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    li $a3, -0xA0
    li $s2, -0x78
    li $s1, 0x9F
    li $s0, 0x77
    sw $s2, 0x10($sp)
    sw $s1, 0x14($sp)
    jal ViewSetPlace
     sw $s0, 0x18($sp)
    addiu $a0, $s3, 0x1E0
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    li $a3, -0xA0
    sw $s2, 0x10($sp)
    sw $s1, 0x14($sp)
    jal ViewSetPlace
     sw $s0, 0x18($sp)
    addiu $a0, $s3, 0x3B8
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    li $a3, -0xA0
    sw $s2, 0x10($sp)
    sw $s1, 0x14($sp)
    jal ViewSetPlace
     sw $s0, 0x18($sp)
    li $a0, 0x2
    jal MusicStopSounds
     sb $zero, 0x2($s3)
    jal CutsceneScriptFree
     nop
    lui $a0, %hi(CutsceneNextPart)
    jal SceneSetStep
     addiu $a0, $a0, %lo(CutsceneNextPart)
22:
    lw $ra, 0x38($sp)
    lw $s3, 0x34($sp)
    lw $s2, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x40
.section .rodata.CutscenePlayPart_table, "a", @progbits
CutscenePlayPart_table:
    .word 1b
    .word 2b
    .word 4b
    .word 7b
    .word 5b
    .word 10b
    .word 12b
    .word 14b
    .word 17b
    .word 18b
    .word 19b
    .word 21b

# @routine 80003C34 CutsceneWaitAnswer
# WHAT IT DOES: Waits for the player's answer after a scene and ends it.
# HOW: The question's own task writes the answer.
# Entry: nothing. Exit: nothing.
.section .text.CutsceneWaitAnswer, "ax", @progbits
.globl CutsceneWaitAnswer
CutsceneWaitAnswer:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    lb $v0, 0x17E0($s0)
    beq $v0, $zero, 1f
     nop
    jal ViewRemove
     addiu $a0, $s0, 0x3B8
    jal ViewRemove
     addiu $a0, $s0, 0x1E0
    jal ViewRemove
     addiu $a0, $s0, 0x8
    lui $a0, %hi(CutsceneOver)
    jal SceneEnd
     addiu $a0, $a0, %lo(CutsceneOver)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80003C88 CutsceneOver
# WHAT IT DOES: Tells the scene that asked for the story that it is over.
# HOW: Gives it the result 1.
# Entry: nothing. Exit: nothing.
.section .text.CutsceneOver, "ax", @progbits
.globl CutsceneOver
CutsceneOver:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneSetResult
     li $a0, 0x1
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80003CA4 CutsceneTestStart
# WHAT IT DOES: Starts a loop that shows scenes of the story one after another, made for testing. Nothing is known to reach it.
# HOW: Goes on to CutsceneTestShow.
# Entry: nothing. Exit: nothing.
.section .text.CutsceneTestStart, "ax", @progbits
.globl CutsceneTestStart
CutsceneTestStart:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lui $a0, %hi(CutsceneTestShow)
    jal SceneSetStep
     addiu $a0, $a0, %lo(CutsceneTestShow)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80003CC4 CutsceneTestShow
# WHAT IT DOES: Shows the scene the test loop has come to.
# HOW: Course 5 has no first one, so its second is taken.
# Entry: nothing. Exit: nothing.
.section .text.CutsceneTestShow, "ax", @progbits
.globl CutsceneTestShow
CutsceneTestShow:
    lui $v1, %hi(cutscene_test_course)
    lw $v1, %lo(cutscene_test_course)($v1)
    addiu $sp, $sp, -0x18
    li $v0, 0x5
    bne $v1, $v0, 1f
     sw $ra, 0x10($sp)
    lui $v0, %hi(cutscene_test_scene)
    lw $v0, %lo(cutscene_test_scene)($v0)
    bne $v0, $zero, 1f
     li $v0, 0x1
    lui $at, %hi(cutscene_test_scene)
    sw $v0, %lo(cutscene_test_scene)($at)
1:
    lui $a0, %hi(cutscene_test_course+0x2)
    lh $a0, %lo(cutscene_test_course+0x2)($a0)
    lui $a1, %hi(cutscene_test_scene+0x2)
    jal CutsceneChoose
     lh $a1, %lo(cutscene_test_scene+0x2)($a1)
    lui $a0, %hi(CutsceneStart)
    addiu $a0, $a0, %lo(CutsceneStart)
    jal SceneStartChild
     li $a1, 0x64
    lui $a0, %hi(CutsceneTestWait)
    jal SceneSetStep
     addiu $a0, $a0, %lo(CutsceneTestWait)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80003D30 CutsceneTestWait
# WHAT IT DOES: Waits for a scene to end, then goes on with the test loop, or leaves it when B is held.
# HOW: Counts to the next scene and course, and then sets both back to course 0, scene 2, so the loop only ever shows that one: a leftover of the makers' tests.
# Entry: nothing. Exit: nothing.
.section .text.CutsceneTestWait, "ax", @progbits
.globl CutsceneTestWait
CutsceneTestWait:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneTakeResult
     nop
    sll $v0, $v0, 16
    beq $v0, $zero, 4f
     nop
    lui $v0, %hi(pads_held)
    lw $v0, %lo(pads_held)($v0)
    andi $v0, $v0, 0x4000
    beq $v0, $zero, 1f
     li $a2, 0x2
    lui $a0, %hi(CutsceneTestLeave)
    jal SceneEnd
     addiu $a0, $a0, %lo(CutsceneTestLeave)
    j 4f
     nop
1:
    lui $a1, %hi(cutscene_test_scene)
    lw $a1, %lo(cutscene_test_scene)($a1)
    bne $a1, $a2, 2f
     addiu $v0, $a1, 0x1
    lui $a0, %hi(cutscene_test_course)
    lw $a0, %lo(cutscene_test_course)($a0)
    lui $v0, 0x9249                      # 0x92492493
    ori $v0, $v0, 0x2493
    addiu $a0, $a0, 0x1
    mult $a0, $v0
    sra $v0, $a0, 31
    mfhi $a3
    addu $v1, $a3, $a0
    sra $v1, $v1, 3
    subu $v1, $v1, $v0
    sll $v0, $v1, 3
    subu $v0, $v0, $v1
    sll $v0, $v0, 1
    subu $a0, $a0, $v0
    lui $at, %hi(cutscene_test_course)
    sw $a0, %lo(cutscene_test_course)($at)
    addiu $v0, $a1, 0x1
2:
    lui $at, %hi(cutscene_test_scene)
    sw $v0, %lo(cutscene_test_scene)($at)
    slti $v0, $v0, 0x3
    bne $v0, $zero, 3f
     nop
    lui $at, %hi(cutscene_test_scene)
    sw $zero, %lo(cutscene_test_scene)($at)
3:
    lui $a0, %hi(CutsceneTestShow)
    addiu $a0, $a0, %lo(CutsceneTestShow)
    lui $at, %hi(cutscene_test_course)
    sw $zero, %lo(cutscene_test_course)($at)
    lui $at, %hi(cutscene_test_scene)
    jal SceneSetStep
     sw $a2, %lo(cutscene_test_scene)($at)
4:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80003E10 CutsceneTestLeave
# WHAT IT DOES: Goes back to the game after the test loop.
# HOW: Makes the scene of FrontFlowStart.
# Entry: nothing. Exit: nothing.
.section .text.CutsceneTestLeave, "ax", @progbits
.globl CutsceneTestLeave
CutsceneTestLeave:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lui $a0, %hi(FrontFlowStart)
    addiu $a0, $a0, %lo(FrontFlowStart)
    jal SceneStart
     li $a1, 0xC8
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
