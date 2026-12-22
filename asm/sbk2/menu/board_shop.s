# The shop: choosing one of the nine places for a board, three to a kind, and
# buying a board for it from the row of boards on sale.

.set noreorder
.set noat
.set nomacro

# @routine 8001A110 BoardShopStart
# WHAT IT DOES: Makes the shop.
# HOW: Four cameras, seven files and the first tasks. On sale are thirteen boards and those of the three special ones that were earned.
# Entry: nothing. Exit: nothing.
.section .text.BoardShopStart, "ax", @progbits
.globl BoardShopStart
BoardShopStart:
    addiu $sp, $sp, -0x48
    li $a0, 0x7A8
    sw $ra, 0x44($sp)
    jal SceneGetMemory
     sw $s0, 0x40($sp)
    li $a0, 0x14
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    addu $a3, $zero, $zero
    addu $s0, $v0, $zero
    sw $zero, 0x10($sp)
    sw $zero, 0x14($sp)
    sw $zero, 0x18($sp)
    jal SceneMakeTasks
     sw $zero, 0x1C($sp)
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    li $a2, 0xA
    addu $a3, $zero, $zero
    sh $zero, 0x77C($s0)
    sb $zero, 0x799($s0)
    sb $zero, 0x79A($s0)
    sb $zero, 0x7A2($s0)
    sb $zero, 0x7A1($s0)
    sb $zero, 0x79F($s0)
    sb $zero, 0x79E($s0)
    sh $zero, 0x77E($s0)
    jal MenuViewFullScreen
     sb $zero, 0x79B($s0)
    addiu $a0, $s0, 0x1D8
    li $a1, 0x2
    li $a2, 0x14
    jal MenuViewFullScreen
     addu $a3, $zero, $zero
    addiu $a0, $s0, 0x3B0
    li $a1, 0x8
    li $a2, 0x14
    jal MenuViewFullScreen
     li $a3, 0x1
    addiu $a0, $s0, 0x588
    li $a1, 0x9
    li $a2, 0x5
    jal MenuViewFullScreen
     li $a3, 0x1
    addiu $a0, $sp, 0x20
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    lui $a3, 0x58                        # 0x00580000
    sw $zero, 0x10($sp)
    sw $zero, 0x14($sp)
    jal XformOrbit
     sw $zero, 0x18($sp)
    lhu $a0, 0xDA($s0)
    jal ViewGroupSetCamera
     addiu $a1, $sp, 0x20
    lhu $a0, 0x2B2($s0)
    jal ViewGroupSetCamera
     addiu $a1, $sp, 0x20
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, 0x37C0
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, 0x6EF0
    jal LoadPacked
     ori $a2, $zero, 0x8A08
    lui $a0, 0x45                        # 0x00450000
    addiu $a0, $a0, -0x7720
    lui $a1, 0x45                        # 0x00450000
    addiu $a1, $a1, 0x47D0
    lui $a2, 0x1                         # 0x00014410
    ori $a2, $a2, 0x4410
    jal LoadPacked
     sw $v0, 0x760($s0)
    lui $a0, 0x45                        # 0x00450000
    addiu $a0, $a0, 0x47D0
    lui $a1, 0x46                        # 0x00460000
    addiu $a1, $a1, -0x71D0
    ori $a2, $zero, 0x9488
    jal LoadPacked
     sw $v0, 0x764($s0)
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, -0x63A0
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, -0x5E30
    li $a2, 0x1548
    jal LoadPacked
     sw $v0, 0x768($s0)
    lui $a0, 0x3F                        # 0x003F0000
    addiu $a0, $a0, 0x6950
    lui $a1, 0x3F                        # 0x003F0000
    addiu $a1, $a1, 0x6BB0
    li $a2, 0x508
    jal LoadPacked
     sw $v0, 0x76C($s0)
    lui $a0, 0x3F                        # 0x003F0000
    addiu $a0, $a0, 0x6670
    lui $a1, 0x3F                        # 0x003F0000
    addiu $a1, $a1, 0x6950
    li $a2, 0x388
    jal LoadPacked
     sw $v0, 0x770($s0)
    li $a0, 0x1
    jal LettersLoad
     sw $v0, 0x778($s0)
    li $a0, 0x3
    addiu $v1, $s0, 0x3
    sw $v0, 0x774($s0)
1:
    sb $a0, 0x784($v1)
    addiu $a0, $a0, -0x1
    bgez $a0, 1b
     addiu $v1, $v1, -0x1
    sb $zero, 0x798($s0)
    addu $a0, $zero, $zero
2:
    lbu $v0, 0x798($s0)
    addiu $v0, $v0, 0x1
    sb $v0, 0x798($s0)
    addu $v0, $s0, $a0
    sb $a0, 0x788($v0)
    addiu $a0, $a0, 0x1
    slti $v0, $a0, 0xD
    bne $v0, $zero, 2b
     nop
    addu $a0, $zero, $zero
3:
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    addu $v0, $v0, $a0
    lbu $v0, 0x4B($v0)
    beql $v0, $zero, 4f
     addiu $a0, $a0, 0x1
    lbu $v0, 0x798($s0)
    addiu $v0, $v0, 0x1
    sb $v0, 0x798($s0)
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    addu $v0, $v0, $a0
    lbu $v1, 0x4B($v0)
    addu $v0, $s0, $a0
    sb $v1, 0x795($v0)
    addiu $a0, $a0, 0x1
4:
    slti $v0, $a0, 0x3
    bne $v0, $zero, 3b
     addu $a1, $zero, $zero
    lui $a0, %hi(PaintShopKeeperStart)
    addiu $a0, $a0, %lo(PaintShopKeeperStart)
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x63
    lui $a0, %hi(PaintShopBoardStart)
    addiu $a0, $a0, %lo(PaintShopBoardStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
    lui $a0, %hi(PaintShopRoomLoad)
    addiu $a0, $a0, %lo(PaintShopRoomLoad)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
    lui $a0, %hi(PaintShopQuestionStart)
    addiu $a0, $a0, %lo(PaintShopQuestionStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
    addu $a0, $zero, $zero
    li $a1, 0xFF
    jal ViewFade
     addu $a2, $zero, $zero
    lui $a0, %hi(BoardShopWaitLoad)
    addiu $a0, $a0, %lo(BoardShopWaitLoad)
    li $v0, 0x2
    sb $zero, 0x7A4($s0)
    jal SceneSetStep
     sh $v0, 0x77C($s0)
    lw $ra, 0x44($sp)
    lw $s0, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 8001A3D8 BoardShopWaitLoad
# WHAT IT DOES: Lets the shop come up when all of it is loaded.
# HOW: Two frames, then waits for the loads and starts the fade.
# Entry: nothing. Exit: nothing.
.section .text.BoardShopWaitLoad, "ax", @progbits
.globl BoardShopWaitLoad
BoardShopWaitLoad:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneMemory
     nop
    addu $v1, $v0, $zero
    lhu $v0, 0x77C($v1)
    beq $v0, $zero, 1f
     addiu $v0, $v0, -0x1
    j 2f
     sh $v0, 0x77C($v1)
1:
    jal RomLoadsLeft
     nop
    bne $v0, $zero, 2f
     addu $a0, $zero, $zero
    addu $a1, $zero, $zero
    jal ViewFade
     li $a2, 0x10
    lui $a0, %hi(BoardShopOpen)
    jal SceneSetStep
     addiu $a0, $a0, %lo(BoardShopOpen)
2:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001A434 BoardShopOpen
# WHAT IT DOES: Opens the shop when the fade is over.
# HOW: Makes the window's task and hands over to the choosing.
# Entry: nothing. Exit: nothing.
.section .text.BoardShopOpen, "ax", @progbits
.globl BoardShopOpen
BoardShopOpen:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal ViewFadeLeft
     addu $a0, $zero, $zero
    bne $v0, $zero, 1f
     addu $a1, $zero, $zero
    lui $a0, %hi(PaintShopMoneyStart)
    addiu $a0, $a0, %lo(PaintShopMoneyStart)
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
    lui $a0, %hi(BoardShopUpdate)
    jal SceneSetStep
     addiu $a0, $a0, %lo(BoardShopUpdate)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001A478 BoardShopUpdate
# WHAT IT DOES: Serves in the shop.
# HOW: First the kind of board and then one of its three places, both to the side; then a board, up and down a row that goes round;
#      then A to buy and B not to. Paying puts the board into the place chosen. Tasks of the shop's things move some of the states on.
# Entry: nothing. Exit: nothing.
# @table 8009DFE8 BoardShopUpdate_table
.section .text.BoardShopUpdate, "ax", @progbits
.globl BoardShopUpdate
BoardShopUpdate:
    addiu $sp, $sp, -0x30
    sw $ra, 0x28($sp)
    sw $s1, 0x24($sp)
    jal SceneMemory
     sw $s0, 0x20($sp)
    addu $s0, $v0, $zero
    lbu $v1, 0x79B($s0)
    sltiu $v0, $v1, 0x1E
    beq $v0, $zero, 39f
     sll $v0, $v1, 2
    lui $at, %hi(BoardShopUpdate_table)
    addu $at, $at, $v0
    lw $v0, %lo(BoardShopUpdate_table)($at)
    jr $v0
     nop
1:
    li $a0, 0xEA
    jal ChannelPlayFullLowEcho
     li $a1, 0x1
    j 38f
     li $v0, 0x1
2:
    lui $a0, %hi(PaintShopArrowsStart)
    addiu $a0, $a0, %lo(PaintShopArrowsStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
    lui $a0, %hi(PaintShopKindStart)
    addiu $a0, $a0, %lo(PaintShopKindStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
    lui $a0, %hi(PaintShopLevelStart)
    addiu $a0, $a0, %lo(PaintShopLevelStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
    lui $a0, %hi(PaintShopWordsStart)
    addiu $a0, $a0, %lo(PaintShopWordsStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    li $a3, 0x5A
    li $v0, 0x1
    jal TaskStart
     sb $v0, 0x7A4($s0)
    lui $a0, %hi(PaintShopWindowStart)
    addiu $a0, $a0, %lo(PaintShopWindowStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
    j 38f
     li $v0, 0x2
3:
    lbu $s1, 0x7A1($s0)
    lui $v1, %hi(pads_pressed)
    lw $v1, %lo(pads_pressed)($v1)
    lui $v0, 0x8                         # 0x00080200
    ori $v0, $v0, 0x200
    and $v0, $v1, $v0
    beq $v0, $zero, 4f
     lui $v0, 0x4                         # 0x00040000
    lbu $v0, 0x7A1($s0)
    sb $zero, 0x79C($s0)
    addiu $v0, $v0, -0x1
    sb $v0, 0x7A1($s0)
    sll $v0, $v0, 24
    bgez $v0, 5f
     li $v0, 0x2
    j 5f
     sb $v0, 0x7A1($s0)
4:
    ori $v0, $v0, 0x100
    and $v0, $v1, $v0
    beq $v0, $zero, 5f
     li $v1, 0x1
    lbu $v0, 0x7A1($s0)
    sb $v1, 0x79C($s0)
    addiu $v0, $v0, 0x1
    sb $v0, 0x7A1($s0)
    sll $v0, $v0, 24
    sra $v0, $v0, 24
    slti $v0, $v0, 0x3
    beql $v0, $zero, 5f
     sb $zero, 0x7A1($s0)
5:
    lb $v1, 0x7A1($s0)
    sll $v0, $s1, 24
    sra $s1, $v0, 24
    beq $s1, $v1, 6f
     li $a0, 0x2B
    jal ChannelPlayFullLowEcho
     addu $a1, $zero, $zero
    lui $a0, %hi(PaintShopOldBoardStart)
    addiu $a0, $a0, %lo(PaintShopOldBoardStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    li $a3, 0x5A
    lb $v1, 0x7A1($s0)
    sll $v0, $s1, 1
    addu $v0, $v0, $s1
    sb $v0, 0x79F($s0)
    li $v0, 0x3
    sb $v0, 0x79B($s0)
    li $v0, 0x1
    sb $v0, 0x79D($s0)
    sb $zero, 0x7A2($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    jal TaskStart
     sb $v0, 0x79E($s0)
    j 39f
     nop
6:
    lui $v1, %hi(pads_pressed)
    lw $v1, %lo(pads_pressed)($v1)
    andi $v0, $v1, 0x9000
    beq $v0, $zero, 7f
     li $a0, 0x2C
    jal ChannelPlayFullLowEcho
     addu $a1, $zero, $zero
    li $v0, 0x4
    j 38f
     sh $zero, 0x77C($s0)
7:
    andi $v0, $v1, 0x4000
    beq $v0, $zero, 39f
     li $v0, 0x1
    j 39f
     sb $v0, 0x79A($s0)
8:
    lb $v1, 0x79D($s0)
    bne $v1, $zero, 9f
     li $v0, -0x2
    j 38f
     li $v0, 0x2
9:
    bne $v1, $v0, 39f
     li $v0, 0x5
    j 39f
     sb $v0, 0x79B($s0)
10:
    lhu $v0, 0x77C($s0)
    li $v1, 0x11
    addiu $v0, $v0, 0x1
    sh $v0, 0x77C($s0)
    andi $v0, $v0, 0xFFFF
    bne $v0, $v1, 39f
     li $v0, 0x7
    lbu $v1, 0x79B($s0)
    bne $v1, $v0, 12f
     sh $zero, 0x77C($s0)
    lui $a0, %hi(PaintListStart)
    addiu $a0, $a0, %lo(PaintListStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    li $a3, 0x5A
    li $v0, 0xF
    sb $zero, 0x7A4($s0)
    sb $v0, 0x79B($s0)
    jal TaskStart
     sh $zero, 0x77C($s0)
    li $v0, 0x3
    addiu $v1, $s0, 0x3
11:
    sb $v0, 0x784($v1)
    addiu $v0, $v0, -0x1
    bgez $v0, 11b
     addiu $v1, $v1, -0x1
    j 39f
     nop
12:
    j 38f
     li $v0, 0x5
13:
    jal BoardShopCountOwned
     nop
    lbu $s1, 0x7A2($s0)
    lui $v1, 0x8                         # 0x00080200
    lui $a0, %hi(pads_pressed)
    lw $a0, %lo(pads_pressed)($a0)
    ori $v1, $v1, 0x200
    and $v1, $a0, $v1
    beq $v1, $zero, 14f
     addu $a1, $v0, $zero
    lbu $v0, 0x7A2($s0)
    sb $zero, 0x79C($s0)
    addiu $v0, $v0, -0x1
    sb $v0, 0x7A2($s0)
    sll $v0, $v0, 24
    bgez $v0, 15f
     addiu $v0, $a1, -0x1
    j 15f
     sb $v0, 0x7A2($s0)
14:
    lui $v0, 0x4                         # 0x00040100
    ori $v0, $v0, 0x100
    and $v0, $a0, $v0
    beq $v0, $zero, 15f
     li $v1, 0x1
    lbu $v0, 0x7A2($s0)
    sb $v1, 0x79C($s0)
    andi $v1, $a1, 0xFF
    addiu $v0, $v0, 0x1
    sb $v0, 0x7A2($s0)
    sll $v0, $v0, 24
    sra $v0, $v0, 24
    beql $v0, $v1, 15f
     sb $zero, 0x7A2($s0)
15:
    lb $v1, 0x7A2($s0)
    sll $v0, $s1, 24
    sra $v0, $v0, 24
    beq $v0, $v1, 16f
     li $a0, 0x2B
    jal ChannelPlayFullLowEcho
     addu $a1, $zero, $zero
    lui $a0, %hi(PaintShopOldBoardStart)
    addiu $a0, $a0, %lo(PaintShopOldBoardStart)
    addu $a1, $zero, $zero
    lb $v1, 0x7A1($s0)
    lb $t0, 0x7A1($s0)
    addu $a2, $zero, $zero
    li $v0, 0x3
    sb $v0, 0x79B($s0)
    li $v0, -0x1
    sb $v0, 0x79D($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    lbu $v1, 0x7A2($s0)
    li $a3, 0x5A
    addu $v0, $s1, $v0
    sb $v0, 0x79F($s0)
    sll $v0, $t0, 1
    addu $v0, $v0, $t0
    addu $v1, $v1, $v0
    jal TaskStart
     sb $v1, 0x79E($s0)
    j 39f
     nop
16:
    lui $v1, %hi(pads_pressed)
    lw $v1, %lo(pads_pressed)($v1)
    andi $v0, $v1, 0x9000
    beq $v0, $zero, 17f
     li $a0, 0x2C
    jal ChannelPlayFullLowEcho
     addu $a1, $zero, $zero
    li $v0, 0x7
    j 38f
     sh $zero, 0x77C($s0)
17:
    andi $v0, $v1, 0x4000
    beq $v0, $zero, 39f
     nop
    jal SoundOnceFullLowEcho
     li $a0, 0x2E
    j 38f
     li $v0, 0x2
18:
    lhu $v0, 0x77C($s0)
    beq $v0, $zero, 39f
     addiu $a0, $s0, 0x3B0
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    li $a3, -0x98
    li $v0, -0x4D
    sh $zero, 0x77C($s0)
    sb $zero, 0x799($s0)
    sw $v0, 0x10($sp)
    li $v0, 0x97
    sw $v0, 0x14($sp)
    li $v0, 0x5A
    jal ViewSetPlace
     sw $v0, 0x18($sp)
    li $v0, 0x10
    sb $v0, 0x79B($s0)
    li $v0, 0x2
    j 39f
     sb $v0, 0x7A4($s0)
19:
    lbu $s1, 0x799($s0)
    sb $zero, 0x79C($s0)
    lui $v1, %hi(pads_pressed)
    lw $v1, %lo(pads_pressed)($v1)
    lui $v0, 0x1                         # 0x00010800
    ori $v0, $v0, 0x800
    and $v0, $v1, $v0
    beq $v0, $zero, 20f
     lui $v0, 0x2                         # 0x00020000
    lbu $v0, 0x799($s0)
    bne $v0, $zero, 22f
     addiu $v0, $v0, -0x1
    lbu $v0, 0x787($s0)
    j 21f
     li $v1, 0x2
20:
    ori $v0, $v0, 0x400
    and $v0, $v1, $v0
    beq $v0, $zero, 23f
     li $v0, 0x3
    lbu $a0, 0x799($s0)
    andi $v1, $a0, 0xFF
    bne $v1, $v0, 22f
     addiu $v0, $a0, 0x1
    lbu $v0, 0x784($s0)
    li $v1, 0x1
21:
    sb $v1, 0x79C($s0)
    jal BoardShopRollRow
     sb $v0, 0x7A0($s0)
    li $v0, 0x12
    j 23f
     sb $v0, 0x79B($s0)
22:
    sb $v0, 0x799($s0)
23:
    lbu $v1, 0x799($s0)
    sll $v0, $s1, 24
    sra $a0, $v0, 24
    bnel $a0, $v1, 24f
     li $a0, 0x2B
    lbu $v0, 0x79C($s0)
    beq $v0, $zero, 25f
     nop
    li $a0, 0x2B
24:
    jal ChannelPlayFullLowEcho
     addu $a1, $zero, $zero
    j 39f
     sh $zero, 0x77C($s0)
25:
    lui $v1, %hi(pads_pressed)
    lw $v1, %lo(pads_pressed)($v1)
    andi $v0, $v1, 0x4000
    beq $v0, $zero, 26f
     andi $v0, $v1, 0x9000
    jal SoundOnceFullLowEcho
     li $a0, 0x2E
    addiu $a0, $s0, 0x3B0
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    li $a3, -0x98
    li $v0, 0x11
    sb $v0, 0x79B($s0)
    li $v0, -0x70
    sb $zero, 0x7A4($s0)
    sh $zero, 0x77C($s0)
    sw $v0, 0x10($sp)
    li $v0, 0x97
    sw $v0, 0x14($sp)
    li $v0, 0x6F
    jal ViewSetPlace
     sw $v0, 0x18($sp)
    j 39f
     nop
26:
    beq $v0, $zero, 28f
     addu $v0, $s0, $a0
    lbu $v0, 0x784($v0)
    addu $v0, $s0, $v0
    lbu $v0, 0x788($v0)
    lui $a0, %hi(session)
    lw $a0, %lo(session)($a0)
    sll $v0, $v0, 1
    lui $v1, %hi(shop_board_prices)
    addu $v1, $v1, $v0
    lhu $v1, %lo(shop_board_prices)($v1)
    lw $v0, 0x0($a0)
    slt $v0, $v0, $v1
    bne $v0, $zero, 27f
     li $a0, 0xEC
    li $a0, 0x2C
    jal ChannelPlayFullLowEcho
     addu $a1, $zero, $zero
    li $v0, 0x14
    sb $v0, 0x79B($s0)
    li $v0, 0x1
    sh $v0, 0x77E($s0)
    j 39f
     sh $zero, 0x77C($s0)
27:
    lhu $v0, 0x77C($s0)
    li $a1, 0x1
    jal ChannelPlayFullLowEcho
     sh $v0, 0x77C($s0)
    li $v0, 0x2
    j 39f
     sh $v0, 0x77E($s0)
28:
    lhu $v1, 0x77C($s0)
    sltiu $v0, $v1, 0x5
    beq $v0, $zero, 39f
     addiu $v0, $v1, 0x1
    j 39f
     sh $v0, 0x77C($s0)
29:
    lhu $v0, 0x77C($s0)
    beq $v0, $zero, 39f
     li $v0, 0x2
    sb $v0, 0x79B($s0)
    li $v0, 0x1
    j 39f
     sb $v0, 0x7A4($s0)
30:
    lui $a0, %hi(PaintListLeaverStart)
    addiu $a0, $a0, %lo(PaintListLeaverStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
    j 38f
     li $v0, 0x13
31:
    lhu $v0, 0x77C($s0)
    li $v1, 0x11
    addiu $v0, $v0, 0x1
    sh $v0, 0x77C($s0)
    andi $v0, $v0, 0xFFFF
    bne $v0, $v1, 39f
     li $a0, 0xEF
    jal ChannelPlayFullLowEcho
     li $a1, 0x1
    li $v0, 0x19
    j 38f
     sh $zero, 0x77C($s0)
32:
    lui $v1, %hi(pads_pressed)
    lw $v1, %lo(pads_pressed)($v1)
    andi $v0, $v1, 0x4000
    beq $v0, $zero, 33f
     andi $v0, $v1, 0x8000
    jal SoundOnceFullLowEcho
     li $a0, 0x2E
    j 38f
     li $v0, 0x10
33:
    beq $v0, $zero, 39f
     addu $a2, $zero, $zero
    lui $a0, %hi(PaintRevealStart)
    addiu $a0, $a0, %lo(PaintRevealStart)
    addu $a1, $zero, $zero
    li $a3, 0x59
    li $v0, 0x1A
    sb $v0, 0x79B($s0)
    li $v0, 0x3
    sh $v0, 0x77E($s0)
    li $v0, 0x1
    sb $zero, 0x7A4($s0)
    jal TaskStart
     sb $v0, 0x7A3($s0)
    lui $a0, %hi(PaintSparksStart)
    addiu $a0, $a0, %lo(PaintSparksStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5F
    j 39f
     nop
34:
    li $v0, 0x1B
    sb $v0, 0x79B($s0)
    j 39f
     sh $zero, 0x77C($s0)
35:
    lhu $v0, 0x77C($s0)
    beq $v0, $zero, 39f
     li $v0, 0x1C
    lbu $v1, 0x799($s0)
    lb $a1, 0x7A1($s0)
    sb $v0, 0x79B($s0)
    li $v0, 0x1
    sh $zero, 0x77C($s0)
    sh $v0, 0x77E($s0)
    addu $v1, $s0, $v1
    lbu $v0, 0x784($v1)
    lui $a0, %hi(saved_game)
    lw $a0, %lo(saved_game)($a0)
    lb $a2, 0x7A2($s0)
    addu $v0, $s0, $v0
    lbu $v1, 0x788($v0)
    sll $v0, $a1, 1
    addu $v0, $v0, $a1
    addu $v0, $v0, $a2
    addu $a0, $a0, $v0
    addiu $v1, $v1, 0x1
    j 39f
     sb $v1, 0x30($a0)
36:
    lbu $v0, 0x799($s0)
    sh $zero, 0x77C($s0)
    addu $v0, $s0, $v0
    lbu $v0, 0x784($v0)
    addu $v0, $s0, $v0
    lbu $v0, 0x788($v0)
    sll $v0, $v0, 1
    lui $a0, %hi(shop_board_prices)
    addu $a0, $a0, $v0
    lhu $a0, %lo(shop_board_prices)($a0)
    jal PlayerMoneyAdd
     subu $a0, $zero, $a0
    j 38f
     li $v0, 0x1D
37:
    li $a0, 0xEB
    jal ChannelPlayFullLowEcho
     li $a1, 0x1
    li $v0, 0x11
38:
    sb $v0, 0x79B($s0)
39:
    lbu $v0, 0x79A($s0)
    beq $v0, $zero, 40f
     li $a0, 0xED
    jal ChannelPlayFullLowEcho
     li $a1, 0x1
    lui $a0, %hi(BoardShopGoodbye)
    addiu $a0, $a0, %lo(BoardShopGoodbye)
    li $v0, 0x1
    sh $v0, 0x77E($s0)
    li $v0, 0x1E
    sh $v0, 0x77C($s0)
    li $v0, 0x32
    jal SceneSetStep
     sb $v0, 0x79B($s0)
40:
    lw $ra, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30
.section .rodata.BoardShopUpdate_table, "a", @progbits
BoardShopUpdate_table:
    .word 1b
    .word 39b
    .word 3b
    .word 8b
    .word 10b
    .word 13b
    .word 39b
    .word 10b
    .word 39b
    .word 39b
    .word 39b
    .word 39b
    .word 2b
    .word 39b
    .word 39b
    .word 18b
    .word 19b
    .word 29b
    .word 30b
    .word 39b
    .word 31b
    .word 39b
    .word 39b
    .word 39b
    .word 39b
    .word 32b
    .word 34b
    .word 35b
    .word 36b
    .word 37b

# @routine 8001AC30 BoardShopGoodbye
# WHAT IT DOES: Lets the shopkeeper say goodbye.
# HOW: Waits half a second.
# Entry: nothing. Exit: nothing.
.section .text.BoardShopGoodbye, "ax", @progbits
.globl BoardShopGoodbye
BoardShopGoodbye:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneMemory
     nop
    lhu $v1, 0x77C($v0)
    addiu $v1, $v1, -0x1
    sh $v1, 0x77C($v0)
    andi $v1, $v1, 0xFFFF
    bne $v1, $zero, 1f
     nop
    lui $a0, %hi(BoardShopFade)
    jal SceneSetStep
     addiu $a0, $a0, %lo(BoardShopFade)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001AC70 BoardShopFade
# WHAT IT DOES: Starts the shop's last fade.
# HOW: The leaving's kind gives its speed.
# Entry: nothing. Exit: nothing.
.section .text.BoardShopFade, "ax", @progbits
.globl BoardShopFade
BoardShopFade:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneMemory
     nop
    lbu $v1, 0x79A($v0)
    beq $v1, $zero, 3f
     li $v0, 0x2
    bne $v1, $v0, 1f
     addu $a0, $zero, $zero
    li $a1, 0xFF
    j 2f
     li $a2, 0xA
1:
    li $a1, 0xFF
    li $a2, 0x10
2:
    jal ViewFade
     nop
    lui $a0, %hi(BoardShopClose)
    jal SceneSetStep
     addiu $a0, $a0, %lo(BoardShopClose)
3:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001ACC8 BoardShopClose
# WHAT IT DOES: Takes the shop down when the fade is over.
# HOW: Ends the four cameras and gives the seven files back.
# Entry: nothing. Exit: nothing.
.section .text.BoardShopClose, "ax", @progbits
.globl BoardShopClose
BoardShopClose:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $a0, $zero, $zero
    jal ViewFadeLeft
     addu $s0, $v0, $zero
    bne $v0, $zero, 1f
     nop
    jal ViewRemove
     addu $a0, $s0, $zero
    jal ViewRemove
     addiu $a0, $s0, 0x1D8
    jal ViewRemove
     addiu $a0, $s0, 0x3B0
    jal ViewRemove
     addiu $a0, $s0, 0x588
    lw $a0, 0x760($s0)
    jal BlockFree
     nop
    lw $a0, 0x764($s0)
    jal BlockFree
     sw $v0, 0x760($s0)
    lw $a0, 0x768($s0)
    jal BlockFree
     sw $v0, 0x764($s0)
    lw $a0, 0x76C($s0)
    jal BlockFree
     sw $v0, 0x768($s0)
    lw $a0, 0x770($s0)
    jal BlockFree
     sw $v0, 0x76C($s0)
    lw $a0, 0x774($s0)
    jal BlockFree
     sw $v0, 0x770($s0)
    lw $a0, 0x778($s0)
    jal BlockFree
     sw $v0, 0x774($s0)
    lui $a0, %hi(BoardShopTell)
    addiu $a0, $a0, %lo(BoardShopTell)
    jal SceneEnd
     sw $v0, 0x778($s0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001AD80 BoardShopTell
# WHAT IT DOES: Tells the parent scene that the shop was left.
# HOW: Result 1.
# Entry: nothing. Exit: nothing.
.section .text.BoardShopTell, "ax", @progbits
.globl BoardShopTell
BoardShopTell:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneSetResult
     li $a0, 0x1
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001AD9C BoardShopCountOwned
# WHAT IT DOES: Counts the player's boards of the kind chosen.
# HOW: Looks through the kind's three places.
# Entry: nothing. Exit: how many are not empty.
.section .text.BoardShopCountOwned, "ax", @progbits
.globl BoardShopCountOwned
BoardShopCountOwned:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneMemory
     nop
    addu $a1, $zero, $zero
    lb $v1, 0x7A1($v0)
    addu $a0, $zero, $zero
    lui $a2, %hi(saved_game)
    lw $a2, %lo(saved_game)($a2)
    sll $v0, $v1, 1
    addu $v1, $v0, $v1
    addu $v0, $v1, $a0
1:
    addu $v0, $a2, $v0
    lbu $v0, 0x30($v0)
    bnel $v0, $zero, 2f
     addiu $a1, $a1, 0x1
2:
    addiu $a0, $a0, 0x1
    slti $v0, $a0, 0x3
    bnel $v0, $zero, 1b
     addu $v0, $v1, $a0
    lw $ra, 0x10($sp)
    andi $v0, $a1, 0xFF
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001ADFC BoardShopRollRow
# WHAT IT DOES: Moves the row of boards on sale on by one.
# HOW: Steps all four that are shown; the row goes round.
# Entry: nothing. Exit: nothing.
.section .text.BoardShopRollRow, "ax", @progbits
.globl BoardShopRollRow
BoardShopRollRow:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneMemory
     nop
    addu $a2, $v0, $zero
    lbu $v0, 0x79C($a2)
    addu $a1, $zero, $zero
    xori $v0, $v0, 0x1
    sltu $v0, $zero, $v0
    subu $v0, $zero, $v0
    ori $a3, $v0, 0x1
    addu $a0, $a2, $a1
1:
    lbu $v0, 0x784($a0)
    addu $v0, $v0, $a3
    sb $v0, 0x784($a0)
    sll $v0, $v0, 24
    sra $v1, $v0, 24
    bgez $v1, 2f
     nop
    lbu $v0, 0x798($a2)
    addiu $v0, $v0, -0x1
    j 3f
     sb $v0, 0x784($a0)
2:
    lbu $v0, 0x798($a2)
    beql $v1, $v0, 3f
     sb $zero, 0x784($a0)
3:
    addiu $a1, $a1, 0x1
    slti $v0, $a1, 0x4
    bne $v0, $zero, 1b
     addu $a0, $a2, $a1
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
