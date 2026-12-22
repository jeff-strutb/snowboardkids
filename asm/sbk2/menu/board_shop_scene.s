# The board shop: its scene, from loading to leaving, and buying a board. What
# stands in it is drawn by tasks of their own.

.set noreorder
.set noat
.set nomacro

# @routine 8001BDC0 BoardSaleInit
# WHAT IT DOES: Opens the board shop.
# HOW: Sets up its memory, views and files, asks which boards are for sale, and makes a task for each of the up to three shown at once and for the rest of the room. With two boards for sale each stands one place further on.
# Entry: nothing. Exit: nothing.
.section .text.BoardSaleInit, "ax", @progbits
.globl BoardSaleInit
BoardSaleInit:
    addiu $sp, $sp, -0x60
    li $a0, 0x5E0
    sw $ra, 0x58($sp)
    sw $s3, 0x54($sp)
    sw $s2, 0x50($sp)
    sw $s1, 0x4C($sp)
    jal SceneGetMemory
     sw $s0, 0x48($sp)
    li $a0, 0x44
    li $a1, 0x6
    addu $a2, $zero, $zero
    addu $a3, $zero, $zero
    addu $s1, $v0, $zero
    sw $zero, 0x10($sp)
    sw $zero, 0x14($sp)
    sw $zero, 0x18($sp)
    jal SceneMakeTasks
     sw $zero, 0x1C($sp)
    addu $a0, $s1, $zero
    addu $a1, $zero, $zero
    li $a2, 0xA
    addu $a3, $zero, $zero
    li $v0, 0x1
    sh $zero, 0x5C0($s1)
    sb $zero, 0x5C5($s1)
    sb $zero, 0x5C6($s1)
    sb $zero, 0x5C7($s1)
    sb $zero, 0x5C9($s1)
    sb $zero, 0x5D6($s1)
    jal MenuViewFullScreen
     sb $v0, 0x5D8($s1)
    addiu $a0, $s1, 0x1D8
    li $a1, 0x8
    li $a2, 0xF
    jal MenuViewFullScreen
     li $a3, 0x1
    addiu $a0, $s1, 0x3B0
    li $a1, 0x1
    li $a2, 0x8
    jal MenuViewFullScreen
     li $a3, 0x1
    addiu $a0, $sp, 0x20
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    lui $a3, 0x60                        # 0x00600000
    sw $zero, 0x10($sp)
    sw $zero, 0x14($sp)
    jal XformOrbit
     sw $zero, 0x18($sp)
    lhu $a0, 0xDA($s1)
    jal ViewGroupSetCamera
     addiu $a1, $sp, 0x20
    addu $a0, $zero, $zero
    li $a1, 0xFF
    jal ViewFade
     addu $a2, $zero, $zero
    addiu $a0, $s1, 0x5A0
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    jal memcpy
     li $a2, 0x20
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, 0x37C0
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, 0x6EF0
    ori $a2, $zero, 0x8A08
    jal LoadPacked
     sh $zero, 0x5C2($s1)
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, -0x5E30
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, -0x5280
    li $a2, 0x1B48
    jal LoadPacked
     sw $v0, 0x588($s1)
    lui $a0, 0x43                        # 0x00430000
    addiu $a0, $a0, -0xE30
    lui $a1, 0x44                        # 0x00440000
    addiu $a1, $a1, -0x6000
    lui $a2, 0x1                         # 0x00014410
    ori $a2, $a2, 0x4410
    jal LoadPacked
     sw $v0, 0x58C($s1)
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, -0x63A0
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, -0x5E30
    li $a2, 0x1548
    jal LoadPacked
     sw $v0, 0x590($s1)
    lui $a0, 0x3F                        # 0x003F0000
    addiu $a0, $a0, 0x6950
    lui $a1, 0x3F                        # 0x003F0000
    addiu $a1, $a1, 0x6BB0
    li $a2, 0x508
    jal LoadPacked
     sw $v0, 0x594($s1)
    lui $a0, 0x3F                        # 0x003F0000
    addiu $a0, $a0, 0x6670
    lui $a1, 0x3F                        # 0x003F0000
    addiu $a1, $a1, 0x6950
    li $a2, 0x388
    jal LoadPacked
     sw $v0, 0x598($s1)
    lui $a0, %hi(BoardShopKeeperStart)
    addiu $a0, $a0, %lo(BoardShopKeeperStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    li $a3, 0x5A
    jal TaskStart
     sw $v0, 0x59C($s1)
    jal BoardShopListBoards
     addiu $a0, $s1, 0x5CA
    andi $v1, $v0, 0xFF
    addu $s2, $v1, $zero
    sb $v0, 0x5C9($s1)
    sltiu $v0, $s2, 0x3
    beql $v0, $zero, 1f
     li $s2, 0x3
1:
    beq $s2, $zero, 4f
     addu $s0, $zero, $zero
    li $s3, 0x2
2:
    lui $a0, %hi(BoardShopBoardStart)
    addiu $a0, $a0, %lo(BoardShopBoardStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
    addu $v1, $v0, $zero
    beql $v1, $zero, 3f
     addiu $s0, $s0, 0x1
    sb $s0, 0x61($v1)
    sb $s0, 0x62($v1)
    lbu $v0, 0x5C9($s1)
    bnel $v0, $s3, 3f
     addiu $s0, $s0, 0x1
    addiu $v0, $s0, 0x1
    sb $v0, 0x62($v1)
    addiu $s0, $s0, 0x1
3:
    slt $v0, $s0, $s2
    bne $v0, $zero, 2b
     nop
4:
    lbu $v0, 0x5C9($s1)
    sltiu $v0, $v0, 0x3
    bne $v0, $zero, 5f
     addu $a1, $zero, $zero
    lui $a0, %hi(BoardShopSpareStart)
    addiu $a0, $a0, %lo(BoardShopSpareStart)
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
5:
    lui $a0, %hi(BoardShopRoomLoad)
    addiu $a0, $a0, %lo(BoardShopRoomLoad)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
    lui $a0, %hi(BoardShopMoneyStart)
    addiu $a0, $a0, %lo(BoardShopMoneyStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
    lbu $v0, 0x5C9($s1)
    beq $v0, $zero, 6f
     li $a1, 0x1
    lui $a0, %hi(BoardShopNameStart)
    addiu $a0, $a0, %lo(BoardShopNameStart)
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
    lui $a0, %hi(BoardShopLevelStart)
    addiu $a0, $a0, %lo(BoardShopLevelStart)
    li $a1, 0x1
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
    lui $a0, %hi(BoardShopQuestionStart)
    addiu $a0, $a0, %lo(BoardShopQuestionStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
6:
    slti $v0, $s2, 0x3
    bnel $v0, $zero, 7f
     sb $zero, 0x5C8($s1)
    li $v0, 0x1
    sb $v0, 0x5C8($s1)
7:
    lui $a0, %hi(BoardSaleWaitLoad)
    jal SceneSetStep
     addiu $a0, $a0, %lo(BoardSaleWaitLoad)
    lw $ra, 0x58($sp)
    lw $s3, 0x54($sp)
    lw $s2, 0x50($sp)
    lw $s1, 0x4C($sp)
    lw $s0, 0x48($sp)
    jr $ra
     addiu $sp, $sp, 0x60

# @routine 8001C0D8 BoardSaleWaitLoad
# WHAT IT DOES: Waits until the shop is ready to be seen, then fades it in.
# HOW: Lets three frames pass and then waits for the loads.
# Entry: nothing. Exit: nothing.
.section .text.BoardSaleWaitLoad, "ax", @progbits
.globl BoardSaleWaitLoad
BoardSaleWaitLoad:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    lhu $v0, 0x5C0($s0)
    addiu $v0, $v0, 0x1
    sh $v0, 0x5C0($s0)
    andi $v0, $v0, 0xFFFF
    sltiu $v0, $v0, 0x3
    bne $v0, $zero, 1f
     li $v0, 0x2
    jal RomLoadsLeft
     sh $v0, 0x5C0($s0)
    bne $v0, $zero, 1f
     addu $a0, $zero, $zero
    sh $zero, 0x5C0($s0)
    addu $a1, $zero, $zero
    jal ViewFade
     li $a2, 0xE
    lui $a0, %hi(BoardSaleGreet)
    jal SceneSetStep
     addiu $a0, $a0, %lo(BoardSaleGreet)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001C144 BoardSaleGreet
# WHAT IT DOES: Lets the shopkeeper greet the player, or say that nothing is left.
# HOW: Waits for the fade. With no board for sale the shop only waits for a button after that.
# Entry: nothing. Exit: nothing.
.section .text.BoardSaleGreet, "ax", @progbits
.globl BoardSaleGreet
BoardSaleGreet:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $a0, $zero, $zero
    jal ViewFadeLeft
     addu $s0, $v0, $zero
    bne $v0, $zero, 2f
     nop
    lbu $v0, 0x5C9($s0)
    beq $v0, $zero, 1f
     li $v0, 0x1
    sb $v0, 0x5D6($s0)
    li $a0, 0xEA
    jal ChannelPlayFullLowEcho
     li $a1, 0x1
    lui $a0, %hi(BoardSaleGreeted)
    jal SceneSetStep
     addiu $a0, $a0, %lo(BoardSaleGreeted)
    j 2f
     nop
1:
    li $v0, 0x3
    sb $v0, 0x5D6($s0)
    li $a0, 0xEE
    jal ChannelPlayFullLowEcho
     li $a1, 0x1
    lui $a0, %hi(BoardSaleEmptyWait)
    jal SceneSetStep
     addiu $a0, $a0, %lo(BoardSaleEmptyWait)
    lui $a0, %hi(BoardShopSoldStart)
    addiu $a0, $a0, %lo(BoardShopSoldStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
2:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001C1E0 BoardSaleGreeted
# WHAT IT DOES: Starts the choosing once the greeting is over.
# HOW: Makes the tasks of the price, the money and the cursor, and the arrows when there are two boards or more.
# Entry: nothing. Exit: nothing.
.section .text.BoardSaleGreeted, "ax", @progbits
.globl BoardSaleGreeted
BoardSaleGreeted:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    lbu $v0, 0x5D6($s0)
    bne $v0, $zero, 2f
     li $a1, 0x1
    lui $a0, %hi(BoardShopPriceStart)
    addiu $a0, $a0, %lo(BoardShopPriceStart)
    addu $a2, $zero, $zero
    li $a3, 0x5A
    li $v0, 0x14
    jal TaskStart
     sb $v0, 0x5C5($s0)
    lui $a0, %hi(BoardShopStrengthsStart)
    addiu $a0, $a0, %lo(BoardShopStrengthsStart)
    li $a1, 0x1
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
    lui $a0, %hi(BoardShopGreetingStart)
    addiu $a0, $a0, %lo(BoardShopGreetingStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
    lbu $v0, 0x5C9($s0)
    sltiu $v0, $v0, 0x2
    bne $v0, $zero, 1f
     li $a1, 0x1
    lui $a0, %hi(BoardShopArrowsStart)
    addiu $a0, $a0, %lo(BoardShopArrowsStart)
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
1:
    lui $a0, %hi(BoardSaleChoose)
    jal SceneSetStep
     addiu $a0, $a0, %lo(BoardSaleChoose)
2:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001C28C BoardSaleEmptyWait
# WHAT IT DOES: Leaves the empty shop at the press of a button.
# HOW: Waits until all is said, then says goodbye and fades out.
# Entry: nothing. Exit: nothing.
.section .text.BoardSaleEmptyWait, "ax", @progbits
.globl BoardSaleEmptyWait
BoardSaleEmptyWait:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    lbu $v0, 0x5D6($s0)
    bne $v0, $zero, 1f
     nop
    lui $v0, %hi(pads_pressed)
    lw $v0, %lo(pads_pressed)($v0)
    andi $v0, $v0, 0xD000
    beq $v0, $zero, 1f
     li $a0, 0xED
    jal ChannelPlayFullLowEcho
     li $a1, 0x1
    li $v0, 0x2
    sb $v0, 0x5D6($s0)
    addu $a0, $zero, $zero
    li $a1, 0xFF
    jal ViewFade
     li $a2, 0x10
    lui $a0, %hi(BoardSaleClose)
    jal SceneSetStep
     addiu $a0, $a0, %lo(BoardSaleClose)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001C2FC BoardSaleChoose
# WHAT IT DOES: Runs the shop: choosing a board, asking, paying and leaving.
# HOW: By state. The cursor goes round only when there are three boards or more. The board under it turns unless it is sold. A bought board goes into the save data as the level its colour gives, the special ones as their own number, and is marked sold.
# Entry: nothing. Exit: nothing.
# @table 8009E090 BoardSaleChoose_table
.section .text.BoardSaleChoose, "ax", @progbits
.globl BoardSaleChoose
BoardSaleChoose:
    addiu $sp, $sp, -0x20
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    lbu $v0, 0x5C5($s0)
    addiu $v1, $v0, -0x1
    sltiu $v0, $v1, 0x14
    beq $v0, $zero, 24f
     addu $s1, $zero, $zero
    sll $v0, $v1, 2
    lui $at, %hi(BoardSaleChoose_table)
    addu $at, $at, $v0
    lw $v0, %lo(BoardSaleChoose_table)($at)
    jr $v0
     nop
1:
    lui $v0, 0x8                         # 0x00080200
    lui $v1, %hi(pads_pressed)
    lw $v1, %lo(pads_pressed)($v1)
    ori $v0, $v0, 0x200
    lbu $a1, 0x5C8($s0)
    and $v0, $v1, $v0
    beq $v0, $zero, 2f
     addiu $v0, $a1, -0x1
    sb $v0, 0x5C8($s0)
    lb $v1, 0x5C8($s0)
    li $v0, 0x1
    bgez $v1, 4f
     sb $v0, 0x5C6($s0)
    lbu $v1, 0x5C9($s0)
    sltiu $v0, $v1, 0x3
    bnel $v0, $zero, 3f
     sb $a1, 0x5C8($s0)
    addiu $v0, $v1, -0x1
    j 4f
     sb $v0, 0x5C8($s0)
2:
    lui $v0, 0x4                         # 0x00040100
    ori $v0, $v0, 0x100
    and $v0, $v1, $v0
    beq $v0, $zero, 4f
     addiu $v0, $a1, 0x1
    sb $v0, 0x5C8($s0)
    lb $a0, 0x5C8($s0)
    lbu $v1, 0x5C9($s0)
    li $v0, 0x2
    bne $a0, $v1, 4f
     sb $v0, 0x5C6($s0)
    sltiu $v0, $a0, 0x3
    bnel $v0, $zero, 3f
     sb $a1, 0x5C8($s0)
    j 4f
     sb $zero, 0x5C8($s0)
3:
    sb $zero, 0x5C6($s0)
4:
    lb $v0, 0x5C8($s0)
    beq $v0, $a1, 5f
     li $a0, 0x2B
    addu $a1, $zero, $zero
    li $v0, 0x2
    sb $v0, 0x5C5($s0)
    j 8f
     sb $zero, 0x5C7($s0)
5:
    addu $v0, $s0, $v0
    lbu $a0, 0x5CA($v0)
    andi $v0, $a0, 0xFF
    sltiu $v0, $v0, 0x80
    beql $v0, $zero, 6f
     sh $zero, 0x5C2($s0)
    lhu $v0, 0x5C2($s0)
    addiu $v0, $v0, 0x10
    sh $v0, 0x5C2($s0)
6:
    lui $v1, %hi(pads_pressed)
    lw $v1, %lo(pads_pressed)($v1)
    andi $v0, $v1, 0x8000
    beq $v0, $zero, 10f
     andi $v0, $v1, 0x4000
    andi $v1, $a0, 0xFF
    sltiu $v0, $v1, 0x80
    bne $v0, $zero, 7f
     sll $v1, $v1, 2
    li $a0, 0xEE
    li $a1, 0x1
    li $v0, 0x8
    jal ChannelPlayFullLowEcho
     sb $v0, 0x5C5($s0)
    li $v0, 0x3
    j 11f
     sb $v0, 0x5D6($s0)
7:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lui $at, %hi(board_sale_costs)
    addu $at, $at, $v1
    lw $v1, %lo(board_sale_costs)($at)
    lw $v0, 0x0($v0)
    slt $v0, $v0, $v1
    bne $v0, $zero, 9f
     li $a0, 0xEC
    li $a0, 0x2C
    addu $a1, $zero, $zero
    li $v0, 0x3
    sb $v0, 0x5C5($s0)
    sh $zero, 0x5C0($s0)
8:
    jal ChannelPlayFullLowEcho
     sh $zero, 0x5C2($s0)
    j 11f
     nop
9:
    jal ChannelPlayFullLowEcho
     li $a1, 0x1
    li $v0, 0x3
    sb $v0, 0x5D6($s0)
    li $v0, 0x7
    j 11f
     sb $v0, 0x5C5($s0)
10:
    beq $v0, $zero, 11f
     li $a0, 0x1
    li $s1, 0x1
    li $v0, 0x9
    sb $v0, 0x5C5($s0)
    jal TaskEndKind
     sb $zero, 0x5D8($s0)
11:
    lhu $a1, 0x5C2($s0)
    addiu $a0, $s0, 0x5A0
    andi $a1, $a1, 0x1FFF
    jal TurnY
     sh $a1, 0x5C2($s0)
    j 25f
     andi $v0, $s1, 0xFF
12:
    lbu $v0, 0x5C9($s0)
    addu $a0, $v0, $zero
    sltiu $v0, $a0, 0x3
    beql $v0, $zero, 13f
     li $a0, 0x4
13:
    lbu $v0, 0x5C7($s0)
    bne $v0, $a0, 25f
     andi $v0, $s1, 0xFF
    j 22f
     li $v0, 0x1
14:
    lhu $v0, 0x5C0($s0)
    li $v1, 0x11
    addiu $v0, $v0, 0x1
    sh $v0, 0x5C0($s0)
    andi $v0, $v0, 0xFFFF
    bne $v0, $v1, 25f
     andi $v0, $s1, 0xFF
    li $a0, 0xEF
    li $a1, 0x1
    li $v0, 0x4
    sh $zero, 0x5C0($s0)
    jal ChannelPlayFullLowEcho
     sb $v0, 0x5C5($s0)
    j 25f
     andi $v0, $s1, 0xFF
15:
    lui $v1, %hi(pads_pressed)
    lw $v1, %lo(pads_pressed)($v1)
    andi $v0, $v1, 0x4000
    beq $v0, $zero, 16f
     li $a0, 0x2E
    jal ChannelPlayFullLowEcho
     addu $a1, $zero, $zero
    j 22f
     li $v0, 0x1
16:
    andi $v0, $v1, 0x8000
    beq $v0, $zero, 24f
     li $a0, 0xEB
    jal ChannelPlayFullLowEcho
     li $a1, 0x1
    li $v0, 0x1
    sb $v0, 0x5D6($s0)
    li $v0, 0x5
    j 24f
     sb $v0, 0x5C5($s0)
17:
    lhu $v0, 0x5C0($s0)
    li $v1, 0x11
    addiu $v0, $v0, 0x1
    sh $v0, 0x5C0($s0)
    andi $v0, $v0, 0xFFFF
    bne $v0, $v1, 25f
     andi $v0, $s1, 0xFF
    li $v0, 0x6
    sh $zero, 0x5C0($s0)
    j 24f
     sb $v0, 0x5C5($s0)
18:
    lb $v0, 0x5C8($s0)
    addu $v0, $s0, $v0
    lbu $a0, 0x5CA($v0)
    addiu $v1, $a0, 0x80
    andi $a1, $a0, 0xFF
    sb $v1, 0x5CA($v0)
    sltiu $v0, $a1, 0x9
    beq $v0, $zero, 19f
     addiu $v1, $a0, 0x7
    lui $v0, 0xAAAA                      # 0xAAAAAAAB
    ori $v0, $v0, 0xAAAB
    multu $a1, $v0
    lui $v1, %hi(saved_game)
    lw $v1, %lo(saved_game)($v1)
    addu $v1, $v1, $a1
    mfhi $t0
    srl $v0, $t0, 1
    addiu $v0, $v0, 0x1
    j 20f
     sb $v0, 0x30($v1)
19:
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    addu $v0, $v0, $a1
    sb $v1, 0x30($v0)
20:
    lb $v0, 0x5C8($s0)
    addu $v0, $s0, $v0
    lbu $v0, 0x5CA($v0)
    sll $v0, $v0, 2
    lui $a0, %hi(D_8008D760)
    addu $a0, $a0, $v0
    lw $a0, %lo(D_8008D760)($a0)
    jal PlayerMoneyAdd
     subu $a0, $zero, $a0
21:
    li $v0, 0x1
22:
    j 24f
     sb $v0, 0x5C5($s0)
23:
    lbu $v0, 0x5D7($s0)
    li $v1, 0x3
    addiu $v0, $v0, 0x1
    sb $v0, 0x5D7($s0)
    andi $v0, $v0, 0xFF
    bne $v0, $v1, 25f
     andi $v0, $s1, 0xFF
    li $v0, 0x1
    sb $v0, 0x5C5($s0)
    lui $a0, %hi(BoardShopSoldStart)
    addiu $a0, $a0, %lo(BoardShopSoldStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
24:
    andi $v0, $s1, 0xFF
25:
    beq $v0, $zero, 26f
     li $a0, 0xED
    li $a1, 0x1
    li $v0, 0x2
    jal ChannelPlayFullLowEcho
     sb $v0, 0x5D6($s0)
    lui $a0, %hi(BoardSaleGoodbye)
    addiu $a0, $a0, %lo(BoardSaleGoodbye)
    li $v0, 0x28
    jal SceneSetStep
     sh $v0, 0x5C0($s0)
26:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20
.section .rodata.BoardSaleChoose_table, "a", @progbits
BoardSaleChoose_table:
    .word 1b
    .word 12b
    .word 14b
    .word 15b
    .word 17b
    .word 18b
    .word 21b
    .word 21b
    .word 24b
    .word 24b
    .word 24b
    .word 24b
    .word 24b
    .word 24b
    .word 24b
    .word 24b
    .word 24b
    .word 24b
    .word 24b
    .word 23b

# @routine 8001C6E4 BoardSaleGoodbye
# WHAT IT DOES: Lets the shopkeeper say goodbye before the shop fades out.
# HOW: Counts the 40 frames down; the words are gone after one.
# Entry: nothing. Exit: nothing.
.section .text.BoardSaleGoodbye, "ax", @progbits
.globl BoardSaleGoodbye
BoardSaleGoodbye:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    lhu $v0, 0x5C0($s0)
    addiu $v0, $v0, -0x1
    sh $v0, 0x5C0($s0)
    andi $v0, $v0, 0xFFFF
    bne $v0, $zero, 1f
     addu $a0, $zero, $zero
    li $a1, 0xFF
    jal ViewFade
     li $a2, 0x10
    lui $a0, %hi(BoardSaleClose)
    jal SceneSetStep
     addiu $a0, $a0, %lo(BoardSaleClose)
1:
    lbu $v0, 0x5D6($s0)
    bnel $v0, $zero, 2f
     sb $zero, 0x5D6($s0)
2:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001C744 BoardSaleClose
# WHAT IT DOES: Closes the shop once it is dark.
# HOW: Ends its views, gives its files back and ends the scene.
# Entry: nothing. Exit: nothing.
.section .text.BoardSaleClose, "ax", @progbits
.globl BoardSaleClose
BoardSaleClose:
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
    lw $a0, 0x588($s0)
    jal BlockFree
     nop
    lw $a0, 0x58C($s0)
    jal BlockFree
     sw $v0, 0x588($s0)
    lw $a0, 0x590($s0)
    jal BlockFree
     sw $v0, 0x58C($s0)
    lw $a0, 0x594($s0)
    jal BlockFree
     sw $v0, 0x590($s0)
    lw $a0, 0x598($s0)
    jal BlockFree
     sw $v0, 0x594($s0)
    lw $a0, 0x59C($s0)
    jal BlockFree
     sw $v0, 0x598($s0)
    lui $a0, %hi(BoardSaleReturn)
    addiu $a0, $a0, %lo(BoardSaleReturn)
    jal SceneEnd
     sw $v0, 0x59C($s0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001C7E8 BoardSaleReturn
# WHAT IT DOES: Tells the scene that opened the shop that it is closed.
# HOW: Its result is 1.
# Entry: nothing. Exit: nothing.
.section .text.BoardSaleReturn, "ax", @progbits
.globl BoardSaleReturn
BoardSaleReturn:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneSetResult
     li $a0, 0x1
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
