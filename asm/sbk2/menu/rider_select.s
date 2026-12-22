# Choosing a rider, a board and its colour: up to four players at once, each in a
# part of the screen of his own.

.set noreorder
.set noat
.set nomacro

# @routine 800226F0 RiderSelectInit
# WHAT IT DOES: Opens the choice of a rider.
# HOW: Splits the screen for the players, stands the camera further off the fewer they are, and finds rider and board from the board each had last. Six tasks for every player and seven for all draw it.
# Entry: nothing. Exit: nothing.
.section .text.RiderSelectInit, "ax", @progbits
.globl RiderSelectInit
RiderSelectInit:
    addiu $sp, $sp, -0x70
    li $a0, 0x18E0
    sw $ra, 0x6C($sp)
    sw $s6, 0x68($sp)
    sw $s5, 0x64($sp)
    sw $s4, 0x60($sp)
    sw $s3, 0x5C($sp)
    sw $s2, 0x58($sp)
    sw $s1, 0x54($sp)
    jal SceneGetMemory
     sw $s0, 0x50($sp)
    li $a0, 0x30
    li $a1, 0x8
    li $a2, 0x4
    li $a3, 0x8
    addu $s4, $v0, $zero
    sw $zero, 0x10($sp)
    sw $zero, 0x14($sp)
    sw $zero, 0x18($sp)
    jal SceneMakeTasks
     sw $zero, 0x1C($sp)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x4($v0)
    bne $v0, $zero, 1f
     li $v0, 0x3
    li $v0, 0x2
1:
    sb $v0, 0x18CC($s4)
    addu $s1, $zero, $zero
    li $s6, 0x800
    lui $s5, 0xFFEA                      # 0xFFEA0000
    addu $s3, $s4, $zero
    addu $s2, $s4, $zero
2:
    addiu $a0, $s3, 0x17F8
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    li $a2, 0x20
    addu $s0, $s4, $s1
    sh $zero, 0x1898($s2)
    sb $zero, 0x18CE($s0)
    sh $zero, 0x18A0($s2)
    sh $s6, 0x1888($s2)
    jal memcpy
     sb $zero, 0x18C8($s0)
    sw $s5, 0x1814($s3)
    addiu $s3, $s3, 0x20
    sh $zero, 0x1880($s2)
    lbu $v0, 0x18CC($s4)
    addiu $s1, $s1, 0x1
    addiu $v0, $v0, -0x2
    sb $v0, 0x18D2($s0)
    slti $v0, $s1, 0x4
    bne $v0, $zero, 2b
     addiu $s2, $s2, 0x2
    addiu $a0, $s4, 0x1620
    li $a1, 0x7
    li $a2, 0x1
    jal MenuViewFullScreen
     li $a3, 0x1
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v1, 0x8($v0)
    li $v0, 0x2
    beq $v1, $v0, 5f
     slti $v0, $v1, 0x3
    beq $v0, $zero, 3f
     li $v0, 0x1
    beq $v1, $v0, 4f
     addu $a0, $s4, $zero
    j 7f
     addu $a0, $zero, $zero
3:
    slti $v0, $v1, 0x5
    beq $v0, $zero, 7f
     addu $a0, $zero, $zero
    j 6f
     addu $a0, $s4, $zero
4:
    addu $a1, $zero, $zero
    li $a2, 0xA
    jal MenuViewFullScreen
     addu $a3, $zero, $zero
    addiu $a0, $s4, 0x760
    li $a1, 0x8
    li $a2, 0x8
    jal MenuViewFullScreen
     li $a3, 0x1
    addiu $a0, $s4, 0xEC0
    li $a1, 0xC
    li $a2, 0x14
    jal MenuViewFullScreen
     li $a3, 0x1
    j 7f
     addu $a0, $zero, $zero
5:
    addu $a0, $s4, $zero
    addu $a1, $zero, $zero
    li $a2, 0xA
    jal MenuViewsHalves
     addu $a3, $zero, $zero
    addu $a0, $s4, $zero
    li $a1, -0x30
    li $a2, -0x35
    li $a3, -0x70
    li $s2, -0x34
    li $s1, 0xD0
    li $s0, 0x34
    sw $s2, 0x10($sp)
    sw $s1, 0x14($sp)
    jal ViewSetPlace
     sw $s0, 0x18($sp)
    addiu $a0, $s4, 0x1D8
    li $a1, -0x30
    li $a2, 0x35
    li $a3, -0x70
    sw $s2, 0x10($sp)
    sw $s1, 0x14($sp)
    jal ViewSetPlace
     sw $s0, 0x18($sp)
    addiu $a0, $s4, 0x760
    li $a1, 0x8
    li $a2, 0x8
    jal MenuViewsHalves
     li $a3, 0x1
    addiu $a0, $s4, 0xEC0
    li $a1, 0xC
    li $a2, 0x14
    jal MenuViewsHalves
     li $a3, 0x1
    j 7f
     addu $a0, $zero, $zero
6:
    addu $a1, $zero, $zero
    li $a2, 0xA
    jal MenuViewsQuarters
     addu $a3, $zero, $zero
    addiu $a0, $s4, 0x760
    li $a1, 0x8
    li $a2, 0x8
    jal MenuViewsQuarters
     li $a3, 0x1
    addiu $a0, $s4, 0xEC0
    li $a1, 0xC
    li $a2, 0x14
    jal MenuViewsQuarters
     li $a3, 0x1
    addu $a0, $zero, $zero
7:
    li $a1, 0xFF
    jal ViewFade
     addu $a2, $zero, $zero
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v1, 0x8($v0)
    li $v0, 0x1
    bne $v1, $v0, 8f
     li $v0, 0x2
    addiu $a0, $sp, 0x20
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    j 10f
     lui $a3, 0x54                        # 0x00540000
8:
    bne $v1, $v0, 9f
     addiu $a0, $sp, 0x20
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    j 10f
     lui $a3, 0x48                        # 0x00480000
9:
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    lui $a3, 0x38                        # 0x00380000
10:
    sw $zero, 0x10($sp)
    sw $zero, 0x14($sp)
    jal XformOrbit
     sw $zero, 0x18($sp)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x8($v0)
    blez $v0, 12f
     addu $s1, $zero, $zero
    addu $s0, $s4, $zero
11:
    lhu $a0, 0xDA($s0)
    jal ViewGroupSetCamera
     addiu $a1, $sp, 0x20
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x8($v0)
    addiu $s1, $s1, 0x1
    slt $v0, $s1, $v0
    bne $v0, $zero, 11b
     addiu $s0, $s0, 0x1D8
12:
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, 0x37C0
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, 0x6EF0
    jal LoadPacked
     ori $a2, $zero, 0x8A08
    lui $a0, 0x46                        # 0x00460000
    addiu $a0, $a0, -0x71D0
    lui $a1, 0x46                        # 0x00460000
    addiu $a1, $a1, -0x6CF0
    li $a2, 0xAE0
    jal LoadPacked
     sw $v0, 0x1878($s4)
    li $a0, 0x3
    sw $v0, 0x187C($s4)
    jal RiderBoardsCount
     sb $zero, 0x18CD($s4)
    beq $v0, $zero, 13f
     li $v0, 0x1
    sb $v0, 0x18CD($s4)
13:
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lbu $v0, 0x8($v1)
    blez $v0, 17f
     addu $s1, $zero, $zero
    lui $s2, 0xAAAA                      # 0xAAAAAAAB
    ori $s2, $s2, 0xAAAB
    addu $s0, $s4, $zero
14:
    addu $v0, $v1, $s1
    lbu $v1, 0xD($v0)
    sltiu $v0, $v1, 0x9
    beq $v0, $zero, 15f
     multu $v1, $s2
    mfhi $t0
    srl $v0, $t0, 1
    sb $v0, 0x18A8($s0)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    addu $v0, $v0, $s1
    lbu $a0, 0xD($v0)
    multu $a0, $s2
    mfhi $t0
    srl $v1, $t0, 1
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    subu $a0, $a0, $v0
    j 16f
     sb $a0, 0x18B0($s0)
15:
    li $v0, 0x3
    sb $v0, 0x18A8($s0)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    addu $v0, $v0, $s1
    lbu $v0, 0xD($v0)
    addiu $v0, $v0, -0x9
    sb $v0, 0x18B0($s0)
16:
    lbu $v0, 0x18A8($s0)
    lbu $v1, 0x18B0($s0)
    sb $v0, 0x18AC($s0)
    sb $v1, 0x18B4($s0)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lui $a0, %hi(ChoiceRiderInit)
    addiu $a0, $a0, %lo(ChoiceRiderInit)
    addu $a1, $zero, $zero
    addu $v0, $v0, $s1
    lbu $v0, 0x15($v0)
    addu $a2, $zero, $zero
    li $a3, 0x5A
    sb $v0, 0x18B8($s0)
    jal TaskStart
     sb $v0, 0x18BC($s0)
    lui $a0, %hi(ChoiceBoardInit)
    addiu $a0, $a0, %lo(ChoiceBoardInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    li $a3, 0x5A
    jal TaskStart
     sb $s1, 0x28($v0)
    lui $a0, %hi(ChoiceEntriesInit)
    addiu $a0, $a0, %lo(ChoiceEntriesInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    li $a3, 0x5A
    jal TaskStart
     sb $s1, 0xA1($v0)
    lui $a0, %hi(QualityMarksInit)
    addiu $a0, $a0, %lo(QualityMarksInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    li $a3, 0x5A
    jal TaskStart
     sb $s1, 0x34($v0)
    lui $a0, %hi(QualityNumbersInit)
    addiu $a0, $a0, %lo(QualityNumbersInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    li $a3, 0x5A
    jal TaskStart
     sb $s1, 0x24($v0)
    lui $a0, %hi(DropWindowInit)
    addiu $a0, $a0, %lo(DropWindowInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    li $a3, 0x5A
    jal TaskStart
     sb $s1, 0x75($v0)
    sb $s1, 0x24($v0)
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lbu $v0, 0x8($v1)
    addiu $s1, $s1, 0x1
    slt $v0, $s1, $v0
    bne $v0, $zero, 14b
     addiu $s0, $s0, 0x1
17:
    lui $a0, %hi(QualityNamesInit)
    addiu $a0, $a0, %lo(QualityNamesInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
    lui $a0, %hi(BoardArrowsInit)
    addiu $a0, $a0, %lo(BoardArrowsInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
    lui $a0, %hi(ColorArrowsInit)
    addiu $a0, $a0, %lo(ColorArrowsInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
    lui $a0, %hi(WindowMarksInit)
    addiu $a0, $a0, %lo(WindowMarksInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
    lui $a0, %hi(BoardKindNamesInit)
    addiu $a0, $a0, %lo(BoardKindNamesInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
    lui $a0, %hi(BoardNamesInit)
    addiu $a0, $a0, %lo(BoardNamesInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
    lui $a0, %hi(ChoiceBackgroundInit)
    addiu $a0, $a0, %lo(ChoiceBackgroundInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
    lui $a0, %hi(RiderSelectWaitLoad)
    jal SceneSetStep
     addiu $a0, $a0, %lo(RiderSelectWaitLoad)
    lw $ra, 0x6C($sp)
    lw $s6, 0x68($sp)
    lw $s5, 0x64($sp)
    lw $s4, 0x60($sp)
    lw $s3, 0x5C($sp)
    lw $s2, 0x58($sp)
    lw $s1, 0x54($sp)
    lw $s0, 0x50($sp)
    jr $ra
     addiu $sp, $sp, 0x70

# @routine 80022C80 RiderSelectWaitLoad
# WHAT IT DOES: Waits until everything is loaded, then lets the picture come up.
# HOW: At least three frames, and no loading left in hand.
# Entry: nothing. Exit: nothing.
.section .text.RiderSelectWaitLoad, "ax", @progbits
.globl RiderSelectWaitLoad
RiderSelectWaitLoad:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    lhu $v0, 0x18A0($s0)
    addiu $v0, $v0, 0x1
    sh $v0, 0x18A0($s0)
    andi $v0, $v0, 0xFFFF
    sltiu $v0, $v0, 0x3
    bne $v0, $zero, 1f
     li $v0, 0x2
    jal RomLoadsLeft
     sh $v0, 0x18A0($s0)
    bne $v0, $zero, 1f
     addu $a0, $zero, $zero
    sh $zero, 0x18A0($s0)
    addu $a1, $zero, $zero
    jal ViewFade
     li $a2, 0xA
    lui $a0, %hi(RiderSelectWaitFade)
    jal SceneSetStep
     addiu $a0, $a0, %lo(RiderSelectWaitFade)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80022CEC RiderSelectWaitFade
# WHAT IT DOES: Waits until the picture is bright, then gives every player his menu.
# HOW: Makes a task for each and lets them choose from the next frame on.
# Entry: nothing. Exit: nothing.
.section .text.RiderSelectWaitFade, "ax", @progbits
.globl RiderSelectWaitFade
RiderSelectWaitFade:
    addiu $sp, $sp, -0x20
    addu $a0, $zero, $zero
    sw $ra, 0x1C($sp)
    jal ViewFadeLeft
     sw $s0, 0x18($sp)
    bne $v0, $zero, 4f
     nop
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x8($v0)
    blez $v0, 3f
     addu $s0, $zero, $zero
1:
    lui $a0, %hi(QualityBarsInit)
    addiu $a0, $a0, %lo(QualityBarsInit)
    li $a1, 0x1
    andi $a2, $s0, 0xFF
    jal TaskStart
     li $a3, 0x5A
    bnel $v0, $zero, 2f
     sb $s0, 0x52($v0)
2:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x8($v0)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 1b
     nop
3:
    lui $a0, %hi(RiderSelectUpdate)
    jal SceneSetStep
     addiu $a0, $a0, %lo(RiderSelectUpdate)
4:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80022D74 RiderSelectUpdate
# WHAT IT DOES: Runs every player's choice.
# HOW: Each has a state of his own: the menu on its wheel, the rider and then one of the boards the player owns, the colour, and being ready. The scene ends when all are ready, or when one of them leaves the menu, which takes the others along.
# Entry: nothing. Exit: nothing.
# @table 8009E208 RiderSelectUpdate_table
.section .text.RiderSelectUpdate, "ax", @progbits
.globl RiderSelectUpdate
RiderSelectUpdate:
    addiu $sp, $sp, -0x80
    sw $ra, 0x7C($sp)
    sw $fp, 0x78($sp)
    sw $s7, 0x74($sp)
    sw $s6, 0x70($sp)
    sw $s5, 0x6C($sp)
    sw $s4, 0x68($sp)
    sw $s3, 0x64($sp)
    sw $s2, 0x60($sp)
    sw $s1, 0x5C($sp)
    jal SceneMemory
     sw $s0, 0x58($sp)
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    addu $s6, $zero, $zero
    sw $zero, 0x24($sp)
    lbu $v1, 0x8($v1)
    addu $s1, $zero, $zero
    blez $v1, 84f
     addu $s2, $v0, $zero
    lui $s4, %hi(pads_pressed)
    addiu $s4, $s4, %lo(pads_pressed)
    lui $s7, 0xAAAA                      # 0xAAAAAAAB
    ori $s7, $s7, 0xAAAB
    li $fp, 0x3
    addiu $s5, $sp, 0x10
    sll $v0, $s1, 1
1:
    addu $v0, $v0, $s2
    lhu $v1, 0x1898($v0)
    addu $v0, $s2, $s1
    lbu $a3, 0x18D2($v0)
    sltiu $v0, $v1, 0x1F
    beq $v0, $zero, 80f
     sll $v0, $v1, 2
    lui $at, %hi(RiderSelectUpdate_table)
    addu $at, $at, $v0
    lw $v0, %lo(RiderSelectUpdate_table)($at)
    jr $v0
     nop
2:
    sll $v0, $s1, 2
    addu $v0, $v0, $s4
    lw $v1, 0x0($v0)
    lui $v0, 0x4                         # 0x00040100
    ori $v0, $v0, 0x100
    and $v0, $v1, $v0
    beq $v0, $zero, 3f
     addu $a0, $s2, $s1
    lbu $v0, 0x18CC($s2)
    lbu $v1, 0x18D2($a0)
    addiu $v0, $v0, -0x1
    slt $v0, $v1, $v0
    beq $v0, $zero, 4f
     addiu $v0, $v1, 0x1
    j 4f
     sb $v0, 0x18D2($a0)
3:
    lui $v0, 0x8                         # 0x00080200
    ori $v0, $v0, 0x200
    and $v0, $v1, $v0
    beq $v0, $zero, 4f
     addu $v1, $s2, $s1
    lbu $v0, 0x18D2($v1)
    beq $v0, $zero, 4f
     addiu $v0, $v0, -0x1
    sb $v0, 0x18D2($v1)
4:
    addu $a2, $s2, $s1
    lbu $v0, 0x18D2($a2)
    beq $a3, $v0, 5f
     li $a0, 0x2B
    addu $a1, $s1, $zero
    sll $v0, $s1, 1
    addu $v0, $v0, $s2
    li $v1, 0x1
    sh $v1, 0x1898($v0)
    jal ChannelPlayFullLowEcho
     sb $a3, 0x18D6($a2)
    j 81f
     addu $v0, $s2, $s1
5:
    sll $v0, $s1, 2
    addu $v0, $v0, $s4
    lw $v1, 0x0($v0)
    andi $v0, $v1, 0x8000
    beq $v0, $zero, 6f
     sll $v0, $s1, 1
    addu $v0, $v0, $s2
    li $v1, 0x2
    sh $v1, 0x1898($v0)
    j 31f
     li $a0, 0x2C
6:
    andi $v0, $v1, 0x4000
    beq $v0, $zero, 81f
     addu $v0, $s2, $s1
    jal SoundOnceFullLowEcho
     li $a0, 0x2E
    lui $a0, %hi(session)
    lw $a0, %lo(session)($a0)
    lbu $v0, 0x8($a0)
    blez $v0, 8f
     addu $a1, $zero, $zero
    li $a2, 0x14
    addu $v1, $s2, $zero
7:
    sh $a2, 0x1898($v1)
    lbu $v0, 0x8($a0)
    addiu $a1, $a1, 0x1
    slt $v0, $a1, $v0
    bne $v0, $zero, 7b
     addiu $v1, $v1, 0x2
8:
    j 80f
     addu $s1, $a1, $zero
9:
    addu $a1, $s2, $s1
    lbu $v0, 0x18CC($s2)
    lbu $v1, 0x18D2($a1)
    addiu $a0, $v0, -0x1
    bne $v1, $a0, 10f
     addiu $v0, $v0, -0x3
    j 12f
     li $v1, -0x200
10:
    bne $v1, $v0, 11f
     li $v1, -0x200
    j 12f
     li $v1, 0x200
11:
    lbu $v0, 0x18D6($a1)
    xor $v0, $v0, $a0
    sltu $v0, $zero, $v0
    subu $v0, $zero, $v0
    and $v0, $v0, $v1
    ori $v1, $v0, 0x200
12:
    sll $v0, $s1, 1
    addu $a1, $v0, $s2
    lhu $v0, 0x1880($a1)
    addu $v0, $v0, $v1
    andi $v0, $v0, 0x1FFF
    addu $a0, $v0, $zero
    xori $v1, $a0, 0x1800
    sltiu $v1, $v1, 0x1
    sh $v0, 0x1880($a1)
    xori $v0, $a0, 0x800
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    bnel $v1, $zero, 13f
     sh $zero, 0x1898($a1)
    bne $a0, $zero, 14f
     sll $v0, $s1, 1
    sh $zero, 0x1898($a1)
13:
    sll $v0, $s1, 1
14:
    addu $v0, $v0, $s2
    lhu $a1, 0x1880($v0)
    sll $a0, $s1, 5
    addiu $a0, $a0, 0x17F8
    jal TurnY
     addu $a0, $s2, $a0
    j 81f
     addu $v0, $s2, $s1
15:
    sll $v0, $s1, 1
    addu $a1, $v0, $s2
    lhu $v0, 0x18A0($a1)
    li $v1, 0x10
    addiu $v0, $v0, 0x1
    sh $v0, 0x18A0($a1)
    andi $v0, $v0, 0xFFFF
    bne $v0, $v1, 81f
     addu $v0, $s2, $s1
    addu $a2, $s2, $s1
    sh $fp, 0x1898($a1)
    sh $zero, 0x18A0($a1)
    lbu $a0, 0x18CC($s2)
    lbu $v1, 0x18D2($a2)
    addiu $v0, $a0, -0x1
    bne $v1, $v0, 16f
     addiu $v0, $a0, -0x3
    sll $v0, $s1, 4
    subu $v0, $v0, $s1
    sll $v0, $v0, 2
    subu $v0, $v0, $s1
    sll $v0, $v0, 3
    addu $v0, $s2, $v0
    lhu $a0, 0xDA($v0)
    lui $a2, %hi(chosen_light_near)
    addiu $a2, $a2, %lo(chosen_light_near)
    lui $a3, %hi(chosen_light_far)
    addiu $a3, $a3, %lo(chosen_light_far)
    jal ViewGroupSetLights
     li $a1, 0x1
    j 50f
     li $a0, 0x1
16:
    bne $v1, $v0, 17f
     addiu $v0, $a0, -0x2
    li $v0, 0xF
    sh $v0, 0x1898($a1)
    li $v0, 0x1
    j 80f
     sb $v0, 0x18C8($a2)
17:
    bne $v1, $v0, 81f
     addu $v0, $s2, $s1
    li $v0, 0x19
    j 80f
     sh $v0, 0x1898($a1)
18:
    sll $v0, $s1, 2
    addu $v0, $v0, $s4
    lw $v1, 0x0($v0)
    andi $v0, $v1, 0x4000
    beq $v0, $zero, 21f
     li $a0, 0x2E
    jal ChannelPlayFullLowEcho
     addu $a1, $s1, $zero
    sll $v0, $s1, 1
    addu $s3, $v0, $s2
    sh $zero, 0x1898($s3)
    lui $a0, %hi(QualityBarsInit)
    addiu $a0, $a0, %lo(QualityBarsInit)
    li $a1, 0x1
    andi $a2, $s1, 0xFF
    jal TaskStart
     li $a3, 0x5A
    bnel $v0, $zero, 19f
     sb $s1, 0x52($v0)
19:
    sll $a0, $s1, 5
    addiu $a0, $a0, 0x17F8
    addu $a0, $s2, $a0
    lbu $v0, 0x18CC($s2)
    addu $a1, $zero, $zero
    addu $s0, $s2, $s1
    addiu $v0, $v0, -0x2
    sb $v0, 0x18D2($s0)
    jal TurnY
     sh $zero, 0x1880($s3)
    sll $v0, $s1, 4
    subu $v0, $v0, $s1
    sll $v0, $v0, 2
    subu $v0, $v0, $s1
    sll $v0, $v0, 3
    addu $v0, $s2, $v0
    lhu $a0, 0xDA($v0)
    lui $a2, %hi(usual_light_near)
    addiu $a2, $a2, %lo(usual_light_near)
    lui $a3, %hi(usual_light_far)
    addiu $a3, $a3, %lo(usual_light_far)
    jal ViewGroupSetLights
     li $a1, 0x1
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    addu $v0, $v0, $s1
    lbu $v1, 0xD($v0)
    sltiu $v0, $v1, 0x9
    beq $v0, $zero, 20f
     multu $v1, $s7
    mfhi $t1
    srl $v0, $t1, 1
    sb $v0, 0x18A8($s0)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    addu $v0, $v0, $s1
    lbu $a0, 0xD($v0)
    multu $a0, $s7
    mfhi $t1
    srl $v1, $t1, 1
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    subu $a0, $a0, $v0
    j 80f
     sb $a0, 0x18B0($s0)
20:
    li $v0, 0x3
    sb $v0, 0x18A8($s0)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    addu $v0, $v0, $s1
    lbu $v0, 0xD($v0)
    addiu $v0, $v0, -0x9
    j 80f
     sb $v0, 0x18B0($s0)
21:
    lui $v0, 0x4                         # 0x00040100
    ori $v0, $v0, 0x100
    addu $a0, $s2, $s1
    lbu $a2, 0x18A8($a0)
    and $v0, $v1, $v0
    beq $v0, $zero, 23f
     lui $v0, 0x8                         # 0x00080000
    addiu $v1, $a2, 0x1
    sb $v1, 0x18A8($a0)
    lbu $v0, 0x18CD($s2)
    andi $v1, $v1, 0xFF
    addiu $v0, $v0, 0x2
    slt $v0, $v0, $v1
    bnel $v0, $zero, 22f
     sb $zero, 0x18A8($a0)
22:
    j 25f
     sb $zero, 0x18C0($a0)
23:
    ori $v0, $v0, 0x200
    and $v0, $v1, $v0
    beq $v0, $zero, 25f
     addiu $v1, $a2, -0x1
    sb $v1, 0x18A8($a0)
    lbu $a1, 0x18CD($s2)
    andi $v1, $v1, 0xFF
    addiu $v0, $a1, 0x2
    slt $v0, $v0, $v1
    beq $v0, $zero, 24f
     addiu $v0, $a1, 0x2
    sb $v0, 0x18A8($a0)
24:
    li $v0, 0x1
    sb $v0, 0x18C0($a0)
25:
    addu $s0, $s2, $s1
    lbu $v0, 0x18A8($s0)
    beq $a2, $v0, 32f
     sll $v0, $s1, 1
    addu $v0, $v0, $s2
    li $v1, 0x4
    sh $v1, 0x1898($v0)
    lbu $v0, 0x18B0($s0)
    lbu $v1, 0x18A8($s0)
    sb $zero, 0x18C4($s0)
    sb $a2, 0x18AC($s0)
    bne $v1, $fp, 28f
     sb $v0, 0x18B4($s0)
    addu $v1, $zero, $zero
    lui $a0, %hi(saved_game)
    lw $a0, %lo(saved_game)($a0)
    addu $v0, $a0, $v1
26:
    lbu $v0, 0x39($v0)
    bne $v0, $zero, 27f
     addu $v0, $s2, $s1
    addiu $v1, $v1, 0x1
    slti $v0, $v1, 0x9
    bne $v0, $zero, 26b
     addu $v0, $a0, $v1
    j 29f
     nop
27:
    j 29f
     sb $v1, 0x18B0($v0)
28:
    sb $zero, 0x18B0($s0)
29:
    lui $a0, %hi(ChoiceOldBoardInit)
    addiu $a0, $a0, %lo(ChoiceOldBoardInit)
    li $a1, 0x2
    andi $a2, $s1, 0xFF
    jal TaskStart
     li $a3, 0x59
    bnel $v0, $zero, 30f
     sb $s1, 0xA1($v0)
30:
    li $a0, 0x2B
31:
    jal ChannelPlayFullLowEcho
     addu $a1, $s1, $zero
    j 81f
     addu $v0, $s2, $s1
32:
    sll $v0, $s1, 2
    addu $v0, $v0, $s4
    lw $v0, 0x0($v0)
    andi $v0, $v0, 0x8000
    beq $v0, $zero, 80f
     li $a0, 0x2C
    addu $a1, $s1, $zero
    sll $v1, $s1, 1
    addu $v1, $v1, $s2
    li $v0, 0x5
    sh $zero, 0x18A0($v1)
    sb $zero, 0x18CE($s0)
    jal ChannelPlayFullLowEcho
     sh $v0, 0x1898($v1)
    lbu $v0, 0x18A8($s0)
    sll $v0, $v0, 1
    lui $a0, %hi(rider_chosen_sounds)
    addu $a0, $a0, $v0
    jal SoundOnceFullLowEcho
     lhu $a0, %lo(rider_chosen_sounds)($a0)
    j 81f
     addu $v0, $s2, $s1
33:
    addu $a0, $s2, $s1
    lbu $v1, 0x18C4($a0)
    li $v0, 0x2
    bne $v1, $v0, 81f
     addu $v0, $s2, $s1
    sll $v0, $s1, 1
    sb $zero, 0x18C4($a0)
    addu $a0, $v0, $s2
    lhu $v1, 0x1898($a0)
    li $v0, 0x4
    bne $v1, $v0, 34f
     li $v0, 0xA
    li $v0, 0x3
    j 80f
     sh $v0, 0x1898($a0)
34:
    j 80f
     sh $v0, 0x1898($a0)
35:
    sll $v0, $s1, 1
    addu $v0, $v0, $s2
    lhu $v1, 0x18A0($v0)
    lhu $a0, 0x1898($v0)
    addiu $v1, $v1, 0x1
    sh $v1, 0x18A0($v0)
    li $v0, 0x6
    bne $a0, $v0, 38f
     sll $v0, $s1, 1
    andi $v0, $v1, 0x1
    beq $v0, $zero, 36f
     addu $v1, $s2, $s1
    li $v0, 0x2
    j 37f
     sb $v0, 0x18C8($v1)
36:
    addu $v0, $s2, $s1
    sb $zero, 0x18C8($v0)
37:
    sll $v0, $s1, 1
38:
    addu $a2, $v0, $s2
    lhu $v1, 0x18A0($a2)
    li $v0, 0x10
    bne $v1, $v0, 81f
     addu $v0, $s2, $s1
    addu $a3, $s2, $s1
    sh $zero, 0x18A0($a2)
    sb $zero, 0x18C8($a3)
    lhu $v1, 0x1898($a2)
    li $v0, 0x5
    bnel $v1, $v0, 48f
     sh $zero, 0x1898($a2)
    li $v0, 0xA
    sh $v0, 0x1898($a2)
    lbu $v0, 0x18A8($a3)
    li $a2, 0x3
    beql $v0, $a2, 39f
     li $a2, 0x9
39:
    blez $a2, 42f
     addu $a1, $zero, $zero
    addu $t0, $a3, $zero
    addu $a3, $s5, $zero
40:
    lbu $v1, 0x18A8($t0)
    lui $a0, %hi(saved_game)
    lw $a0, %lo(saved_game)($a0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    addu $v1, $v0, $a1
    addu $a0, $a0, $v1
    lbu $v0, 0x30($a0)
    beq $v0, $zero, 41f
     addiu $a1, $a1, 0x1
    sb $v1, 0x0($a3)
    addiu $a3, $a3, 0x1
41:
    slt $v0, $a1, $a2
    bne $v0, $zero, 40b
     nop
42:
    addu $s0, $s2, $s1
    jal RiderBoardsCount
     lbu $a0, 0x18A8($s0)
    addu $a1, $v0, $zero
    blez $a1, 47f
     addu $a2, $zero, $zero
    addu $t0, $s0, $zero
    addu $a3, $s5, $zero
43:
    lbu $v0, 0x18A8($t0)
    lbu $s3, 0x0($a3)
    bne $v0, $fp, 44f
     andi $a0, $s3, 0xFF
    j 45f
     addiu $s3, $s3, -0x9
44:
    nop
    multu $a0, $s7
    mfhi $t1
    srl $v1, $t1, 1
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    subu $s3, $a0, $v0
45:
    lbu $v1, 0x18B0($t0)
    andi $v0, $s3, 0xFF
    beql $v0, $v1, 46f
     sb $a2, 0x18CE($t0)
46:
    addiu $a2, $a2, 0x1
    slt $v0, $a2, $a1
    bne $v0, $zero, 43b
     addiu $a3, $a3, 0x1
47:
    lui $a0, %hi(QualityBarsInit)
    addiu $a0, $a0, %lo(QualityBarsInit)
    li $a1, 0x1
    andi $a2, $s1, 0xFF
    jal TaskStart
     li $a3, 0x5A
    bnel $v0, $zero, 80f
     sb $s1, 0x52($v0)
    j 81f
     addu $v0, $s2, $s1
48:
    lbu $v0, 0x18CC($s2)
    sll $a0, $s1, 5
    addiu $a0, $a0, 0x17F8
    addu $a0, $s2, $a0
    addu $a1, $zero, $zero
    addiu $v0, $v0, -0x2
    sb $v0, 0x18D2($a3)
    jal TurnY
     sh $zero, 0x1880($a2)
    sll $v0, $s1, 4
    subu $v0, $v0, $s1
    sll $v0, $v0, 2
    subu $v0, $v0, $s1
    sll $v0, $v0, 3
    addu $v0, $s2, $v0
    lhu $a0, 0xDA($v0)
    lui $a2, %hi(usual_light_near)
    addiu $a2, $a2, %lo(usual_light_near)
    lui $a3, %hi(usual_light_far)
    addiu $a3, $a3, %lo(usual_light_far)
    jal ViewGroupSetLights
     li $a1, 0x1
    j 81f
     addu $v0, $s2, $s1
49:
    sll $v0, $s1, 2
    addu $v0, $v0, $s4
    lw $v0, 0x0($v0)
    andi $v0, $v0, 0x4000
    beq $v0, $zero, 51f
     li $a0, 0x2E
    jal ChannelPlayFullLowEcho
     addu $a1, $s1, $zero
    sll $v0, $s1, 1
    addu $v0, $v0, $s2
    li $v1, 0x3
    sh $v1, 0x1898($v0)
    li $a0, 0x1
50:
    jal TaskEndKindId
     andi $a1, $s1, 0xFF
    j 81f
     addu $v0, $s2, $s1
51:
    addu $v1, $s2, $s1
    lbu $v0, 0x18A8($v1)
    lbu $s3, 0x18CE($v1)
    li $a2, 0x3
    beql $v0, $a2, 52f
     li $a2, 0x9
52:
    blez $a2, 55f
     addu $a1, $zero, $zero
    addu $t0, $v1, $zero
    addu $a3, $s5, $zero
53:
    lbu $v1, 0x18A8($t0)
    lui $a0, %hi(saved_game)
    lw $a0, %lo(saved_game)($a0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    addu $v1, $v0, $a1
    addu $a0, $a0, $v1
    lbu $v0, 0x30($a0)
    beq $v0, $zero, 54f
     addiu $a1, $a1, 0x1
    sb $v1, 0x0($a3)
    addiu $a3, $a3, 0x1
54:
    slt $v0, $a1, $a2
    bne $v0, $zero, 53b
     nop
55:
    addu $s0, $s2, $s1
    jal RiderBoardsCount
     lbu $a0, 0x18A8($s0)
    addu $a1, $v0, $zero
    sll $v0, $s1, 2
    addu $v0, $v0, $s4
    lw $v1, 0x0($v0)
    lui $v0, 0x4                         # 0x00040100
    ori $v0, $v0, 0x100
    and $v0, $v1, $v0
    beq $v0, $zero, 57f
     lui $v0, 0x8                         # 0x00080000
    lbu $v0, 0x18CE($s0)
    addiu $v1, $a1, -0x1
    addiu $v0, $v0, 0x1
    sb $v0, 0x18CE($s0)
    sll $v0, $v0, 24
    sra $v0, $v0, 24
    slt $v1, $v1, $v0
    bnel $v1, $zero, 56f
     sb $zero, 0x18CE($s0)
56:
    j 59f
     sb $zero, 0x18C0($s0)
57:
    ori $v0, $v0, 0x200
    and $v0, $v1, $v0
    beql $v0, $zero, 60f
     addu $a1, $s2, $s1
    lbu $v0, 0x18CE($s0)
    addiu $v0, $v0, -0x1
    sb $v0, 0x18CE($s0)
    sll $v0, $v0, 24
    bgez $v0, 58f
     li $v0, 0x1
    addiu $v0, $a1, -0x1
    sb $v0, 0x18CE($s0)
    li $v0, 0x1
58:
    sb $v0, 0x18C0($s0)
59:
    addu $a1, $s2, $s1
60:
    lb $v0, 0x18CE($a1)
    addu $v0, $s5, $v0
    lbu $a0, 0x0($v0)
    lbu $v0, 0x18A8($a1)
    bne $v0, $fp, 61f
     sb $a0, 0x18B0($a1)
    addiu $v0, $a0, -0x9
    j 62f
     sb $v0, 0x18B0($a1)
61:
    andi $a0, $a0, 0xFF
    multu $a0, $s7
    mfhi $t1
    srl $v1, $t1, 1
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    subu $a0, $a0, $v0
    sb $a0, 0x18B0($a1)
62:
    addu $s0, $s2, $s1
    lb $v0, 0x18CE($s0)
    andi $s3, $s3, 0xFF
    beq $s3, $v0, 65f
     li $a0, 0x2B
    addu $a1, $s1, $zero
    sll $v0, $s1, 1
    addu $v0, $v0, $s2
    li $v1, 0x9
    sh $v1, 0x1898($v0)
    jal ChannelPlayFullLowEcho
     sb $zero, 0x18C4($s0)
    lbu $v0, 0x18A8($s0)
    sb $v0, 0x18AC($s0)
    addu $v0, $s5, $s3
    lbu $a0, 0x0($v0)
    lbu $v0, 0x18A8($s0)
    bne $v0, $fp, 63f
     sb $a0, 0x18B4($s0)
    addiu $v0, $a0, -0x9
    j 64f
     sb $v0, 0x18B4($s0)
63:
    andi $a0, $a0, 0xFF
    multu $a0, $s7
    mfhi $t1
    srl $v1, $t1, 1
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    subu $a0, $a0, $v0
    sb $a0, 0x18B4($s0)
64:
    lui $a0, %hi(ChoiceOldBoardInit)
    addiu $a0, $a0, %lo(ChoiceOldBoardInit)
    li $a1, 0x2
    andi $a2, $s1, 0xFF
    jal TaskStart
     li $a3, 0x59
    bnel $v0, $zero, 80f
     sb $s1, 0xA1($v0)
    j 81f
     addu $v0, $s2, $s1
65:
    sll $v0, $s1, 2
    addu $v0, $v0, $s4
    lw $v0, 0x0($v0)
    andi $v0, $v0, 0x8000
    beq $v0, $zero, 80f
     li $a0, 0x2C
    addu $a1, $s1, $zero
    sll $v1, $s1, 1
    addu $v1, $v1, $s2
    li $v0, 0x6
    sh $zero, 0x18A0($v1)
    jal ChannelPlayFullLowEcho
     sh $v0, 0x1898($v1)
    lb $v0, 0x18CE($s0)
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    addu $v0, $s5, $v0
    lbu $v0, 0x0($v0)
    addu $v1, $v1, $s1
    sb $v0, 0xD($v1)
    lui $a0, %hi(session)
    lw $a0, %lo(session)($a0)
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    addu $a0, $a0, $s1
    lbu $v1, 0xD($a0)
    addu $v0, $v0, $v1
    lbu $v0, 0x30($v0)
    addiu $v0, $v0, -0x1
    j 80f
     sb $v0, 0x11($a0)
66:
    sll $v0, $s1, 2
    addu $v0, $v0, $s4
    lw $a0, 0x0($v0)
    andi $v0, $a0, 0x4000
    beq $v0, $zero, 67f
     lui $v0, 0x4                         # 0x00040000
    li $a0, 0x2E
    jal ChannelPlayFullLowEcho
     addu $a1, $s1, $zero
    sll $a0, $s1, 5
    addiu $a0, $a0, 0x17F8
    addu $a0, $s2, $a0
    sll $v1, $s1, 1
    addu $v1, $v1, $s2
    sh $zero, 0x1898($v1)
    lbu $v0, 0x18CC($s2)
    addu $a1, $zero, $zero
    addu $s0, $s2, $s1
    addiu $v0, $v0, -0x2
    sb $v0, 0x18D2($s0)
    jal TurnY
     sh $zero, 0x1880($v1)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    addu $v0, $v0, $s1
    lbu $v0, 0x15($v0)
    sb $zero, 0x18C8($s0)
    j 80f
     sb $v0, 0x18B8($s0)
67:
    ori $v0, $v0, 0x100
    addu $v1, $s2, $s1
    lbu $a2, 0x18B8($v1)
    and $v0, $a0, $v0
    beq $v0, $zero, 68f
     addiu $v0, $a2, 0x1
    sb $v0, 0x18B8($v1)
    j 69f
     sb $zero, 0x18C0($v1)
68:
    lui $v0, 0x8                         # 0x00080200
    ori $v0, $v0, 0x200
    and $v0, $a0, $v0
    beq $v0, $zero, 69f
     addiu $v0, $a2, -0x1
    sb $v0, 0x18B8($v1)
    li $v0, 0x1
    sb $v0, 0x18C0($v1)
69:
    addu $s0, $s2, $s1
    lbu $v0, 0x18B8($s0)
    andi $v0, $v0, 0x3
    beq $a2, $v0, 70f
     sb $v0, 0x18B8($s0)
    li $a0, 0x2B
    addu $a1, $s1, $zero
    sll $v0, $s1, 1
    addu $v0, $v0, $s2
    li $v1, 0x10
    sh $v1, 0x1898($v0)
    sb $zero, 0x18C4($s0)
    jal ChannelPlayFullLowEcho
     sb $a2, 0x18BC($s0)
    lui $a0, %hi(ChoiceOldRiderInit)
    addiu $a0, $a0, %lo(ChoiceOldRiderInit)
    li $a1, 0x3
    andi $a2, $s1, 0xFF
    jal TaskStart
     li $a3, 0x59
    bnel $v0, $zero, 80f
     sb $s1, 0x28($v0)
    j 81f
     addu $v0, $s2, $s1
70:
    sll $v0, $s1, 2
    addu $v0, $v0, $s4
    lw $v0, 0x0($v0)
    andi $v0, $v0, 0x8000
    beq $v0, $zero, 80f
     li $a0, 0x2C
    sll $v1, $s1, 1
    addu $v1, $v1, $s2
    li $v0, 0x11
    sh $v0, 0x1898($v1)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $a2, 0x18B8($s0)
    addu $a1, $s1, $zero
    addu $v0, $v0, $s1
    sb $a2, 0x15($v0)
    jal ChannelPlayFullLowEcho
     sh $zero, 0x18A0($v1)
    lbu $v0, 0x18B8($s0)
    sll $v0, $v0, 1
    lui $a0, %hi(color_chosen_sounds)
    addu $a0, $a0, $v0
    jal SoundOnceFullLowEcho
     lhu $a0, %lo(color_chosen_sounds)($a0)
    j 81f
     addu $v0, $s2, $s1
71:
    addu $a0, $s2, $s1
    lbu $v1, 0x18C4($a0)
    li $v0, 0x2
    bne $v1, $v0, 81f
     addu $v0, $s2, $s1
    sll $v0, $s1, 1
    addu $v0, $v0, $s2
    li $v1, 0xF
    sb $zero, 0x18C4($a0)
    j 80f
     sh $v1, 0x1898($v0)
72:
    sll $v1, $s1, 1
    addu $v1, $v1, $s2
    lhu $v0, 0x18A0($v1)
    addiu $v0, $v0, 0x1
    sh $v0, 0x18A0($v1)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 73f
     sll $v0, $s1, 4
    subu $v0, $v0, $s1
    sll $v0, $v0, 2
    subu $v0, $v0, $s1
    sll $v0, $v0, 3
    addu $v0, $s2, $v0
    lhu $a0, 0xDA($v0)
    lui $a2, %hi(flash_light_near)
    addiu $a2, $a2, %lo(flash_light_near)
    lui $a3, %hi(flash_light_far)
    addiu $a3, $a3, %lo(flash_light_far)
    j 74f
     li $a1, 0x1
73:
    subu $v0, $v0, $s1
    sll $v0, $v0, 2
    subu $v0, $v0, $s1
    sll $v0, $v0, 3
    addu $v0, $s2, $v0
    lhu $a0, 0xDA($v0)
    li $a1, 0x1
    lui $a2, %hi(usual_light_near)
    addiu $a2, $a2, %lo(usual_light_near)
    lui $a3, %hi(usual_light_far)
    addiu $a3, $a3, %lo(usual_light_far)
74:
    jal ViewGroupSetLights
     nop
    sll $v0, $s1, 1
    addu $a2, $v0, $s2
    lhu $v1, 0x18A0($a2)
    li $v0, 0x10
    bne $v1, $v0, 81f
     addu $v0, $s2, $s1
    sll $a0, $s1, 5
    addiu $a0, $a0, 0x17F8
    addu $a0, $s2, $a0
    sh $zero, 0x18A0($a2)
    sh $zero, 0x1898($a2)
    lbu $v0, 0x18CC($s2)
    addu $a1, $zero, $zero
    addu $v1, $s2, $s1
    sb $zero, 0x18C8($v1)
    addiu $v0, $v0, -0x2
    sb $v0, 0x18D2($v1)
    jal TurnY
     sh $zero, 0x1880($a2)
    j 81f
     addu $v0, $s2, $s1
75:
    lw $t1, 0x24($sp)
    addiu $t1, $t1, 0x1
    j 80f
     sw $t1, 0x24($sp)
76:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x8($v0)
    sltiu $v0, $v0, 0x2
    bne $v0, $zero, 77f
     sll $v0, $s1, 1
    addu $v0, $v0, $s2
    li $v1, 0x1A
    j 80f
     sh $v1, 0x1898($v0)
77:
    addu $v0, $v0, $s2
    li $v1, 0x1B
    j 79f
     sh $v1, 0x1898($v0)
78:
    sll $v0, $s1, 2
    addu $v0, $v0, $s4
    lw $v0, 0x0($v0)
    andi $v0, $v0, 0x4000
    beql $v0, $zero, 80f
     addiu $s6, $s6, 0x1
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v1, 0x8($v0)
    li $v0, 0x1
    beq $v1, $v0, 79f
     li $a0, 0x2E
    jal ChannelPlayFullLowEcho
     addu $a1, $s1, $zero
    sll $v0, $s1, 1
    addu $v0, $v0, $s2
    li $v1, 0x1E
    j 80f
     sh $v1, 0x1898($v0)
79:
    addiu $s6, $s6, 0x1
80:
    addu $v0, $s2, $s1
81:
    lbu $v1, 0x18CC($s2)
    lbu $v0, 0x18D2($v0)
    addiu $v1, $v1, -0x1
    bne $v0, $v1, 82f
     sll $v0, $s1, 1
    addu $a0, $v0, $s2
    lhu $v0, 0x1898($a0)
    xori $v1, $v0, 0x1
    sltu $v1, $zero, $v1
    xori $v0, $v0, 0x6
    sltu $v0, $zero, $v0
    and $v1, $v1, $v0
    beq $v1, $zero, 82f
     sll $v0, $s1, 1
    lhu $v0, 0x1888($a0)
    addiu $v0, $v0, 0x28
    andi $v0, $v0, 0x1FFF
    j 83f
     sh $v0, 0x1888($a0)
82:
    addu $v0, $v0, $s2
    li $v1, 0x800
    sh $v1, 0x1888($v0)
83:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x8($v0)
    addiu $s1, $s1, 0x1
    slt $v0, $s1, $v0
    bne $v0, $zero, 1b
     sll $v0, $s1, 1
84:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lw $t1, 0x24($sp)
    lbu $v0, 0x8($v0)
    bne $t1, $v0, 85f
     nop
    jal SongFadeOut
     li $a0, 0xA
    li $v0, 0x63
    lui $a0, %hi(RiderSelectClose)
    addiu $a0, $a0, %lo(RiderSelectClose)
    jal SceneSetStep
     sh $v0, 0x18A0($s2)
    addu $a0, $zero, $zero
    li $a1, 0xFF
    jal ViewFade
     li $a2, 0x8
    j 88f
     nop
85:
    bne $s6, $v0, 88f
     nop
    jal SongFadeOut
     li $a0, 0xA
    lui $a0, %hi(session)
    lw $a0, %lo(session)($a0)
    sh $zero, 0x18A0($s2)
    lbu $v0, 0x8($a0)
    blez $v0, 87f
     addu $s1, $zero, $zero
    addu $a0, $a0, $s1
86:
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    lbu $v1, 0xD($a0)
    addu $v0, $v0, $v1
    lbu $v0, 0x30($v0)
    addiu $v0, $v0, -0x1
    sb $v0, 0x11($a0)
    lui $a0, %hi(session)
    lw $a0, %lo(session)($a0)
    lbu $v0, 0x8($a0)
    addiu $s1, $s1, 0x1
    slt $v0, $s1, $v0
    bne $v0, $zero, 86b
     addu $a0, $a0, $s1
87:
    lui $a0, %hi(RiderSelectClose)
    jal SceneSetStep
     addiu $a0, $a0, %lo(RiderSelectClose)
    addu $a0, $zero, $zero
    li $a1, 0xFF
    jal ViewFade
     li $a2, 0x10
    li $a0, 0x2D
    jal ChannelPlayFullLowEcho
     addu $a1, $zero, $zero
88:
    lw $ra, 0x7C($sp)
    lw $fp, 0x78($sp)
    lw $s7, 0x74($sp)
    lw $s6, 0x70($sp)
    lw $s5, 0x6C($sp)
    lw $s4, 0x68($sp)
    lw $s3, 0x64($sp)
    lw $s2, 0x60($sp)
    lw $s1, 0x5C($sp)
    lw $s0, 0x58($sp)
    jr $ra
     addiu $sp, $sp, 0x80
.section .rodata.RiderSelectUpdate_table, "a", @progbits
RiderSelectUpdate_table:
    .word 2b
    .word 9b
    .word 15b
    .word 18b
    .word 33b
    .word 35b
    .word 35b
    .word 80b
    .word 80b
    .word 33b
    .word 49b
    .word 80b
    .word 80b
    .word 80b
    .word 80b
    .word 66b
    .word 71b
    .word 72b
    .word 80b
    .word 80b
    .word 75b
    .word 80b
    .word 80b
    .word 80b
    .word 80b
    .word 76b
    .word 80b
    .word 78b
    .word 80b
    .word 80b
    .word 80b

# @routine 80023C7C RiderSelectClose
# WHAT IT DOES: Closes the scene once it is dark.
# HOW: Ends the views of the players there are and gives the files back. The first timer tells whether to go on or back.
# Entry: nothing. Exit: nothing.
.section .text.RiderSelectClose, "ax", @progbits
.globl RiderSelectClose
RiderSelectClose:
    addiu $sp, $sp, -0x30
    sw $ra, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    jal SceneMemory
     sw $s0, 0x18($sp)
    addu $a0, $zero, $zero
    jal ViewFadeLeft
     addu $s1, $v0, $zero
    bne $v0, $zero, 4f
     nop
    jal ViewRemove
     addiu $a0, $s1, 0x1620
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x8($v0)
    blez $v0, 2f
     addu $s0, $zero, $zero
    li $s4, 0xEC0
    li $s3, 0x760
    addu $s2, $s1, $zero
1:
    jal ViewRemove
     addu $a0, $s2, $zero
    jal ViewRemove
     addu $a0, $s1, $s3
    jal ViewRemove
     addu $a0, $s1, $s4
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    addiu $s4, $s4, 0x1D8
    addiu $s3, $s3, 0x1D8
    lbu $v0, 0x8($v0)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 1b
     addiu $s2, $s2, 0x1D8
2:
    lw $a0, 0x1878($s1)
    jal BlockFree
     nop
    lw $a0, 0x187C($s1)
    jal BlockFree
     sw $v0, 0x1878($s1)
    lhu $v1, 0x18A0($s1)
    sw $v0, 0x187C($s1)
    li $v0, 0x63
    lui $a0, %hi(RiderSelectReturnOn)
    bne $v1, $v0, 3f
     addiu $a0, $a0, %lo(RiderSelectReturnOn)
    lui $a0, %hi(RiderSelectReturnBack)
    addiu $a0, $a0, %lo(RiderSelectReturnBack)
3:
    jal SceneEnd
     nop
4:
    lw $ra, 0x2C($sp)
    lw $s4, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80023D74 RiderSelectReturnOn
# WHAT IT DOES: Tells the scene before that the riders are chosen.
# HOW: Makes the picture bright again at once; its result is 1.
# Entry: nothing. Exit: nothing.
.section .text.RiderSelectReturnOn, "ax", @progbits
.globl RiderSelectReturnOn
RiderSelectReturnOn:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    addu $a0, $zero, $zero
    addu $a1, $zero, $zero
    jal ViewFade
     addu $a2, $zero, $zero
    jal SceneSetResult
     li $a0, 0x1
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80023DA0 RiderSelectReturnBack
# WHAT IT DOES: Tells the scene before that the player went back.
# HOW: Makes the picture bright again at once; its result is 0xFF.
# Entry: nothing. Exit: nothing.
.section .text.RiderSelectReturnBack, "ax", @progbits
.globl RiderSelectReturnBack
RiderSelectReturnBack:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    addu $a0, $zero, $zero
    addu $a1, $zero, $zero
    jal ViewFade
     addu $a2, $zero, $zero
    jal SceneSetResult
     li $a0, 0xFF
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80023DCC RiderBoardsCount
# WHAT IT DOES: Counts the boards the player has for a rider.
# HOW: Three belong to each of the first riders, nine to the one who comes later.
# Entry: the rider. Exit: how many.
.section .text.RiderBoardsCount, "ax", @progbits
.globl RiderBoardsCount
RiderBoardsCount:
    li $a2, 0x3
    andi $a0, $a0, 0xFF
    bne $a0, $a2, 1f
     addu $a1, $zero, $zero
    li $a2, 0x9
1:
    slt $v0, $a1, $a2
    beq $v0, $zero, 3f
     addu $v1, $zero, $zero
    lui $a3, %hi(saved_game)
    lw $a3, %lo(saved_game)($a3)
    sll $v0, $a0, 1
    addu $a0, $v0, $a0
    addu $v0, $a0, $v1
2:
    addu $v0, $a3, $v0
    lbu $v0, 0x30($v0)
    addiu $v1, $v1, 0x1
    sltu $v0, $zero, $v0
    addu $a1, $a1, $v0
    slt $v0, $v1, $a2
    bnel $v0, $zero, 2b
     addu $v0, $a0, $v1
3:
    jr $ra
     addu $v0, $a1, $zero
