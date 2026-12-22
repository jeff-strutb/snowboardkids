# The title screen's menu: the modes, and new or saved game for the story.

.set noreorder
.set noat
.set nomacro

# @routine 800154E0 TitleMenuTell
# WHAT IT DOES: Tells the parent scene what was chosen on the title.
# HOW: Passes the mark on.
# Entry: nothing. Exit: nothing.
.section .text.TitleMenuTell, "ax", @progbits
.globl TitleMenuTell
TitleMenuTell:
    lui $a0, %hi(title_choice)
    lbu $a0, %lo(title_choice)($a0)
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneSetResult
     nop
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80015504 TitleMenuLeave
# WHAT IT DOES: Leaves the title menu once it is dark.
# HOW: Turns the line chosen into the game's mode and the mark for the parent (1 for the story and the last line, 2 for the second, 3 for the third, 4 when nothing was pressed for a long time),
#      then gives the memory back.
# Entry: nothing. Exit: the mode and the course.
.section .text.TitleMenuLeave, "ax", @progbits
.globl TitleMenuLeave
TitleMenuLeave:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $a0, $zero, $zero
    jal ViewFadeLeft
     addu $s0, $v0, $zero
    bne $v0, $zero, 6f
     addu $a0, $zero, $zero
    addu $a1, $zero, $zero
    jal ViewFade
     addu $a2, $zero, $zero
    li $v0, 0x1
    lui $at, %hi(title_choice)
    sb $v0, %lo(title_choice)($at)
    lbu $a1, 0x3BB($s0)
    li $v0, 0x3
    andi $a0, $a1, 0xFF
    bne $a0, $v0, 1f
     li $v1, 0x1
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    li $v0, 0xFF
    j 4f
     sb $v0, 0x4($v1)
1:
    lbu $v0, 0x3BD($s0)
    bne $v0, $v1, 2f
     nop
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    sb $a1, 0x4($v0)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    j 4f
     sb $zero, 0x7($v0)
2:
    bne $a0, $v1, 3f
     li $v1, 0x3
    li $v0, 0x2
    lui $at, %hi(title_choice)
    j 4f
     sb $v0, %lo(title_choice)($at)
3:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lui $at, %hi(title_choice)
    sb $v1, %lo(title_choice)($at)
    li $v1, 0xFE
    sb $v1, 0x4($v0)
4:
    lhu $v1, 0x3B8($s0)
    li $v0, 0x384
    bne $v1, $v0, 5f
     nop
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    sb $zero, 0x4($v0)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    sb $zero, 0x7($v0)
    li $v0, 0x4
    lui $at, %hi(title_choice)
    sb $v0, %lo(title_choice)($at)
5:
    jal ViewRemove
     addu $a0, $s0, $zero
    jal ViewRemove
     addiu $a0, $s0, 0x1D8
    lw $a0, 0x3B0($s0)
    jal BlockFree
     nop
    lw $a0, 0x3B4($s0)
    jal BlockFree
     sw $v0, 0x3B0($s0)
    lui $a0, %hi(TitleMenuTell)
    addiu $a0, $a0, %lo(TitleMenuTell)
    jal SceneEnd
     sw $v0, 0x3B4($s0)
6:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001563C TitleMenuSendBlock
# WHAT IT DOES: Sends a cleared block through a slow transfer, waits for the answer and goes to the menu. Nothing is known to reach it.
# HOW: Asks until there is an answer and plays one of two sounds for it.
# Entry: nothing. Exit: nothing.
.section .text.TitleMenuSendBlock, "ax", @progbits
.globl TitleMenuSendBlock
TitleMenuSendBlock:
    addiu $sp, $sp, -0x218
    li $v1, 0x1FF
    addiu $v0, $sp, 0x20F
    sw $ra, 0x214($sp)
    sw $s0, 0x210($sp)
1:
    sb $zero, 0x0($v0)
    addiu $v1, $v1, -0x1
    bgez $v1, 1b
     addiu $v0, $v0, -0x1
    jal EepromWriteAllAsk
     addiu $a0, $sp, 0x10
    li $s0, -0x1
2:
    jal EepromWriteAllAnswer
     nop
    beq $v0, $s0, 2b
     nop
    bne $v0, $zero, 3f
     li $a0, 0x2B
    li $a0, 0x2C
3:
    jal SoundOnceFullLowEcho
     nop
    lui $a0, %hi(TitleMenuUpdate)
    jal SceneSetStep
     addiu $a0, $a0, %lo(TitleMenuUpdate)
    lw $ra, 0x214($sp)
    lw $s0, 0x210($sp)
    jr $ra
     addiu $sp, $sp, 0x218

# @routine 800156AC TitleMenuUpdate
# WHAT IT DOES: Runs the title menu.
# HOW: Moves the cursor on the page shown and takes the line; the story opens the second page. Fifteen seconds without a button end it.
#      While a debug mark is set, two buttons held open everything in the saved game.
# Entry: nothing. Exit: nothing.
.section .text.TitleMenuUpdate, "ax", @progbits
.globl TitleMenuUpdate
TitleMenuUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    lbu $v0, 0x3C1($s0)
    beq $v0, $zero, 1f
     addiu $v0, $v0, -0x1
    sb $v0, 0x3C1($s0)
    andi $v0, $v0, 0xFF
    bne $v0, $zero, 1f
     nop
    jal SongPlay
     li $a0, 0x1C
1:
    lui $a1, %hi(pads_pressed)
    lw $a1, %lo(pads_pressed)($a1)
    andi $v0, $a1, 0x20
    beq $v0, $zero, 2f
     nop
    lui $v0, %hi(pads_pressed+0xC)
    lw $v0, %lo(pads_pressed+0xC)($v0)
    andi $v0, $v0, 0x10
    bne $v0, $zero, 20f
     nop
2:
    lbu $v1, 0x3BD($s0)
    beq $v1, $zero, 3f
     li $v0, 0x1
    beq $v1, $v0, 11f
     lui $v0, 0x1                         # 0x00010000
    j 20f
     nop
3:
    lbu $a0, 0x3BB($s0)
    lui $v0, 0x1                         # 0x00010800
    ori $v0, $v0, 0x800
    and $v0, $a1, $v0
    beql $v0, $zero, 5f
     lui $v0, 0x2                         # 0x00020000
    beq $a0, $zero, 4f
     addiu $v0, $a0, -0x1
    j 7f
     sb $v0, 0x3BB($s0)
4:
    lbu $v0, 0x3BC($s0)
    addiu $v0, $v0, -0x1
    j 7f
     sb $v0, 0x3BB($s0)
5:
    ori $v0, $v0, 0x400
    and $v0, $a1, $v0
    beq $v0, $zero, 7f
     nop
    lbu $v0, 0x3BC($s0)
    addiu $v0, $v0, -0x1
    slt $v0, $a0, $v0
    beq $v0, $zero, 6f
     addiu $v0, $a0, 0x1
    j 7f
     sb $v0, 0x3BB($s0)
6:
    sb $zero, 0x3BB($s0)
7:
    lhu $v0, 0x3B8($s0)
    lbu $v1, 0x3BB($s0)
    addiu $v0, $v0, 0x1
    beq $a0, $v1, 8f
     sh $v0, 0x3B8($s0)
    li $a0, 0x2B
    jal ChannelPlayFullLowEcho
     li $a1, 0x1
    lhu $v0, 0x3B8($s0)
    sltiu $v0, $v0, 0x2D1
    bne $v0, $zero, 8f
     li $v0, 0x2D0
    sh $v0, 0x3B8($s0)
8:
    lui $v0, %hi(pads_pressed)
    lw $v0, %lo(pads_pressed)($v0)
    andi $v0, $v0, 0x9000
    beq $v0, $zero, 10f
     li $a0, 0x2C
    jal ChannelPlayFullLowEcho
     li $a1, 0x1
    lbu $v0, 0x3BB($s0)
    bne $v0, $zero, 9f
     li $v0, 0x1
    j 20f
     sb $v0, 0x3BD($s0)
9:
    jal SongFadeOut
     li $a0, 0x20
    addu $a0, $zero, $zero
    li $a1, 0xFF
    j 19f
     li $a2, 0x10
10:
    lhu $v1, 0x3B8($s0)
    li $v0, 0x384
    bne $v1, $v0, 20f
     nop
    jal SongFadeOut
     li $a0, 0x20
    addu $a0, $zero, $zero
    li $a1, 0xFF
    j 19f
     li $a2, 0x10
11:
    lbu $a0, 0x3BB($s0)
    ori $v0, $v0, 0x800
    and $v0, $a1, $v0
    beql $v0, $zero, 13f
     lui $v0, 0x2                         # 0x00020000
    beq $a0, $zero, 12f
     addiu $v0, $a0, -0x1
    j 14f
     sb $v0, 0x3BB($s0)
12:
    li $v0, 0x1
    j 14f
     sb $v0, 0x3BB($s0)
13:
    ori $v0, $v0, 0x400
    and $v0, $a1, $v0
    beq $v0, $zero, 14f
     nop
    bnel $a0, $zero, 14f
     sb $zero, 0x3BB($s0)
    addiu $v0, $a0, 0x1
    sb $v0, 0x3BB($s0)
14:
    lbu $v0, 0x3BB($s0)
    beq $a0, $v0, 15f
     li $a0, 0x2B
    jal ChannelPlayFullLowEcho
     li $a1, 0x1
15:
    lui $v1, %hi(pads_pressed)
    lw $v1, %lo(pads_pressed)($v1)
    andi $v0, $v1, 0x4000
    beq $v0, $zero, 16f
     andi $v0, $v1, 0x9000
    jal SoundOnceFullLowEcho
     li $a0, 0x2E
    sb $zero, 0x3BB($s0)
    j 20f
     sb $zero, 0x3BD($s0)
16:
    beq $v0, $zero, 20f
     nop
    lui $v0, %hi(story_quit)
    lbu $v0, %lo(story_quit)($v0)
    beq $v0, $zero, 18f
     li $a0, 0x2C
    lui $v1, %hi(pads_held)
    lw $v1, %lo(pads_held)($v1)
    andi $v0, $v1, 0x100
    beq $v0, $zero, 17f
     andi $v0, $v1, 0x200
    jal ProgressOpenAll
     nop
    j 18f
     li $a0, 0x2C
17:
    beql $v0, $zero, 18f
     li $a0, 0x2C
    jal ProgressOpenMost
     nop
    li $a0, 0x2C
18:
    jal ChannelPlayFullLowEcho
     li $a1, 0x1
    jal SongFadeOut
     li $a0, 0x20
    addu $a0, $zero, $zero
    li $a1, 0xFF
    li $a2, 0x8
19:
    jal ViewFade
     nop
    lui $a0, %hi(TitleMenuLeave)
    jal SceneRunStep
     addiu $a0, $a0, %lo(TitleMenuLeave)
20:
    jal TitleCodeShorter
     nop
    jal TitleCodeLonger
     nop
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80015960 TitleMenuBegin
# WHAT IT DOES: Starts the menu once the title has come up.
# HOW: Waits for the fade, plays the title's call.
# Entry: nothing. Exit: nothing.
.section .text.TitleMenuBegin, "ax", @progbits
.globl TitleMenuBegin
TitleMenuBegin:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal ViewFadeLeft
     addu $a0, $zero, $zero
    bne $v0, $zero, 1f
     addu $a0, $zero, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal ViewSetFadeColour
     addu $a3, $zero, $zero
    li $a0, 0x135
    jal ChannelPlayFullLowEcho
     addu $a1, $zero, $zero
    lui $a0, %hi(TitleMenuUpdate)
    jal SceneSetStep
     addiu $a0, $a0, %lo(TitleMenuUpdate)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800159AC TitleMenuWaitLoad
# WHAT IT DOES: Lets the title come up when all of it is loaded.
# HOW: Waits three frames and then for the loads, and starts the fade.
# Entry: nothing. Exit: nothing.
.section .text.TitleMenuWaitLoad, "ax", @progbits
.globl TitleMenuWaitLoad
TitleMenuWaitLoad:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    lhu $v0, 0x3B8($s0)
    addiu $v0, $v0, 0x1
    sh $v0, 0x3B8($s0)
    andi $v0, $v0, 0xFFFF
    sltiu $v0, $v0, 0x3
    bne $v0, $zero, 1f
     li $v0, 0x2
    jal RomLoadsLeft
     sh $v0, 0x3B8($s0)
    bne $v0, $zero, 1f
     addu $a0, $zero, $zero
    sh $zero, 0x3B8($s0)
    addu $a1, $zero, $zero
    jal ViewFade
     li $a2, 0x10
    lui $a0, %hi(TitleMenuBegin)
    jal SceneSetStep
     addiu $a0, $a0, %lo(TitleMenuBegin)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80015A18 TitleMenuStart
# WHAT IT DOES: Makes the title screen.
# HOW: Two cameras, the files, a new saved game in memory, and the tasks: backdrop, lines, prompt, seven riders and their light.
#      The cursor starts on the mode that was played last.
# Entry: nothing. Exit: nothing.
.section .text.TitleMenuStart, "ax", @progbits
.globl TitleMenuStart
TitleMenuStart:
    addiu $sp, $sp, -0x30
    li $a0, 0x3C8
    sw $ra, 0x28($sp)
    sw $s1, 0x24($sp)
    jal SceneGetMemory
     sw $s0, 0x20($sp)
    addu $a0, $zero, $zero
    li $a1, 0xFF
    addu $a2, $zero, $zero
    jal ViewFade
     addu $s1, $v0, $zero
    jal SheetSpriteMakeWhitePalette
     addiu $s0, $s1, 0x1D8
    li $a0, 0x14
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    addu $a3, $zero, $zero
    sw $zero, 0x10($sp)
    sw $zero, 0x14($sp)
    sw $zero, 0x18($sp)
    jal SceneMakeTasks
     sw $zero, 0x1C($sp)
    addu $a0, $s1, $zero
    addu $a1, $zero, $zero
    li $a2, 0x8
    li $a3, 0xA
    jal ViewAdd
     sw $zero, 0x10($sp)
    addu $a0, $s1, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    li $a3, -0xA0
    li $v0, -0x78
    sw $v0, 0x10($sp)
    li $v0, 0x9F
    sw $v0, 0x14($sp)
    li $v0, 0x77
    jal ViewSetPlace
     sw $v0, 0x18($sp)
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    li $a2, 0x8
    jal MenuViewFullScreen
     addu $a3, $zero, $zero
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
    lhu $a0, 0x2B2($s1)
    lui $a1, %hi(title_front_place)
    jal ViewGroupSetCamera
     addiu $a1, $a1, %lo(title_front_place)
    lui $a0, 0x41                        # 0x00410000
    addiu $a0, $a0, 0x4CF0
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, -0x7AE0
    jal LoadPacked
     li $a2, 0x7B50
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, -0x7AE0
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, -0x6BC0
    li $a2, 0x2238
    jal LoadPacked
     sw $v0, 0x3B0($s1)
    li $v1, 0x3C
    sb $zero, 0x3BB($s1)
    sb $zero, 0x3BC($s1)
    sb $zero, 0x3BD($s1)
    sb $zero, 0x3BE($s1)
    sb $v1, 0x3C1($s1)
    sb $zero, 0x3BF($s1)
    sb $zero, 0x3C0($s1)
    lui $a0, %hi(session)
    lw $a0, %lo(session)($a0)
    sw $v0, 0x3B4($s1)
    sh $zero, 0x3B8($s1)
    lbu $v1, 0x4($a0)
    li $v0, 0xFE
    bne $v1, $v0, 1f
     li $v0, 0xF
    j 2f
     li $v0, 0x2
1:
    lbu $v1, 0x7($a0)
    bne $v1, $v0, 3f
     li $v0, 0x1
2:
    sb $v0, 0x3BB($s1)
3:
    jal ProgressNew
     addu $s0, $zero, $zero
4:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    addu $v0, $v0, $s0
    addiu $s0, $s0, 0x1
    sb $zero, 0x1A($v0)
    slti $v0, $s0, 0x4
    bne $v0, $zero, 4b
     nop
    lui $at, %hi(town_visited)
    jal CutsceneAnswerNo
     sb $zero, %lo(town_visited)($at)
    bne $v0, $zero, 5f
     li $v0, 0x4
    li $v0, 0x3
5:
    sb $v0, 0x3BC($s1)
    lui $a0, %hi(TitleBackdropStart)
    addiu $a0, $a0, %lo(TitleBackdropStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x64
    lui $a0, %hi(TitleLinesStart)
    addiu $a0, $a0, %lo(TitleLinesStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x62
    lui $a0, %hi(TitleBlinkStart)
    addiu $a0, $a0, %lo(TitleBlinkStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x62
    addu $s0, $zero, $zero
6:
    lui $a0, %hi(TitleRiderStart)
    addiu $a0, $a0, %lo(TitleRiderStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x62
    bnel $v0, $zero, 7f
     sb $s0, 0x2F($v0)
7:
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x7
    bne $v0, $zero, 6b
     addu $a1, $zero, $zero
    lui $a0, %hi(TitlePlaceStart)
    addiu $a0, $a0, %lo(TitlePlaceStart)
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x62
    li $a0, 0x1
    li $a1, 0x20
    addu $a2, $zero, $zero
    addu $a3, $zero, $zero
    li $v0, 0x8
    sw $v0, 0x10($sp)
    li $v0, 0x7
    jal PushStartMake
     sw $v0, 0x14($sp)
    lui $a0, %hi(TitleMenuWaitLoad)
    jal SceneSetStep
     addiu $a0, $a0, %lo(TitleMenuWaitLoad)
    lw $ra, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30
