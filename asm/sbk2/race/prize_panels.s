# The panels at the end of a race: the place, the coins won, the coins there
# are now, and the rounds a rider has won. They come up out of nothing.

.set noreorder
.set noat
.set nomacro

# @routine 8004D8E4 GoalPlaceInit
# WHAT IT DOES: Starts the sign that shows the player's place when he is over the goal.
# HOW: Loads the large pictures; the player is the first rider.
# Entry: the sign. Exit: nothing.
.section .text.GoalPlaceInit, "ax", @progbits
.globl GoalPlaceInit
GoalPlaceInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lw $v0, 0x10($v0)
    lui $a0, 0x3F                        # 0x003F0000
    addiu $a0, $a0, 0x3940
    lui $a1, 0x3F                        # 0x003F0000
    addiu $a1, $a1, 0x3D10
    li $a2, 0x888
    jal LoadPacked
     sw $v0, 0xC($s0)
    lui $a0, %hi(GoalPlaceEnd)
    addiu $a0, $a0, %lo(GoalPlaceEnd)
    sw $v0, 0x4($s0)
    li $v0, -0x48
    sh $v0, 0x0($s0)
    li $v0, -0x38
    jal TaskSetEnd
     sh $v0, 0x2($s0)
    lui $a0, %hi(GoalPlaceShow)
    jal TaskSetStep
     addiu $a0, $a0, %lo(GoalPlaceShow)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004D954 GoalPlaceShow
# WHAT IT DOES: Shows the player's place.
# HOW: The place is the picture's number.
# Entry: the sign. Exit: nothing.
.section .text.GoalPlaceShow, "ax", @progbits
.globl GoalPlaceShow
GoalPlaceShow:
    addiu $sp, $sp, -0x18
    addu $a3, $a0, $zero
    sw $ra, 0x10($sp)
    lw $v0, 0xC($a3)
    li $a0, 0x8
    lbu $v0, 0xBC4($v0)
    li $a1, 0x6
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    jal DrawAdd
     sh $v0, 0x8($a3)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004D98C GoalPlaceEnd
# WHAT IT DOES: Ends the sign that shows the player's place.
# HOW: Gives its pictures back.
# Entry: the sign. Exit: nothing.
.section .text.GoalPlaceEnd, "ax", @progbits
.globl GoalPlaceEnd
GoalPlaceEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    sw $v0, 0x4($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004D9B8 PrizePanelClear
# WHAT IT DOES: Makes a panel that cannot be seen yet.
# HOW: Clears its flip, palette and alpha.
# Entry: the panel. Exit: nothing.
.section .text.PrizePanelClear, "ax", @progbits
.globl PrizePanelClear
PrizePanelClear:
    li $v0, 0xFF
    sb $zero, 0xC($a0)
    sb $zero, 0xD($a0)
    sb $zero, 0xE($a0)
    jr $ra
     sh $v0, 0xA($a0)

# @routine 8004D9D0 CoinsWonInit
# WHAT IT DOES: Starts the panel that shows the coins won.
# HOW: Shooting snowmen gives 300 for each hit, tricks 50 for each point. In a race the place and the course give the prize, and the coins picked up are added, up to 99999.
# Entry: the panel. Exit: nothing.
.section .text.CoinsWonInit, "ax", @progbits
.globl CoinsWonInit
CoinsWonInit:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    addu $s1, $v0, $zero
    jal CourseThingsLoadLargeFile
     sw $zero, 0x14($s0)
    addu $a0, $s0, $zero
    jal PrizePanelClear
     sw $v0, 0x4($s0)
    lui $a0, 0x3F                        # 0x003F0000
    addiu $a0, $a0, 0x6950
    li $v0, 0x14
    lui $a1, 0x3F                        # 0x003F0000
    addiu $a1, $a1, 0x6BB0
    li $a2, 0x508
    jal LoadPacked
     sh $v0, 0x8($s0)
    sw $v0, 0x10($s0)
    lbu $v1, 0x7A($s1)
    li $v0, 0x5
    beq $v1, $v0, 1f
     li $v0, 0x6
    beq $v1, $v0, 2f
     nop
    j 3f
     nop
1:
    lbu $a0, 0x5A($s1)
    li $v0, 0x10
    sh $v0, 0x0($s0)
    li $v0, -0x48
    sh $v0, 0x2($s0)
    sll $v1, $a0, 2
    addu $v1, $v1, $a0
    sll $v0, $v1, 4
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    j 9f
     sw $v0, 0x18($s0)
2:
    lw $v0, 0x10($s1)
    lw $v1, 0xB70($v0)
    li $v0, 0x10
    sh $v0, 0x0($s0)
    li $v0, -0x48
    sh $v0, 0x2($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    j 9f
     sw $v0, 0x18($s0)
3:
    lw $v0, 0x10($s1)
    lbu $v1, 0xBC4($v0)
    li $v0, 0x1
    beq $v1, $v0, 6f
     slti $v0, $v1, 0x2
    beql $v0, $zero, 4f
     li $v0, 0x2
    beq $v1, $zero, 5f
     nop
    j 8f
     sw $zero, 0x18($s0)
4:
    beq $v1, $v0, 7f
     nop
    j 8f
     sw $zero, 0x18($s0)
5:
    lbu $v0, 0x5C($s1)
    sll $v0, $v0, 2
    lui $at, %hi(first_prizes)
    addu $at, $at, $v0
    lw $v0, %lo(first_prizes)($at)
    j 8f
     sw $v0, 0x18($s0)
6:
    lbu $v0, 0x5C($s1)
    sll $v0, $v0, 2
    lui $at, %hi(second_prizes)
    addu $at, $at, $v0
    lw $v0, %lo(second_prizes)($at)
    j 8f
     sw $v0, 0x18($s0)
7:
    lbu $v0, 0x5C($s1)
    sll $v0, $v0, 2
    lui $at, %hi(third_prizes)
    addu $at, $at, $v0
    lw $v0, %lo(third_prizes)($at)
    sw $v0, 0x18($s0)
8:
    li $v0, 0x10
    sh $v0, 0x0($s0)
    li $v0, -0x3C
    sh $v0, 0x2($s0)
    lw $v1, 0x10($s1)
    lw $v0, 0x18($s0)
    lw $v1, 0xB6C($v1)
    lui $a0, 0x1                         # 0x0001869F
    ori $a0, $a0, 0x869F
    addu $v0, $v0, $v1
    sw $v0, 0x18($s0)
    slt $v0, $a0, $v0
    bnel $v0, $zero, 9f
     sw $a0, 0x18($s0)
9:
    lui $a0, %hi(CoinsWonEnd)
    jal TaskSetEnd
     addiu $a0, $a0, %lo(CoinsWonEnd)
    lui $a0, %hi(CoinsWonShow)
    jal TaskSetStep
     addiu $a0, $a0, %lo(CoinsWonShow)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8004DB98 CoinsWonShow
# WHAT IT DOES: Shows the coins won, and brings the next panel when it is up.
# HOW: After shooting or tricks the next is the bonus, else the coins there are now. The number is put in the middle: 72 points less eight for each letter, halved; the first character is only its color.
# Entry: the panel. Exit: nothing.
.section .text.CoinsWonShow, "ax", @progbits
.globl CoinsWonShow
CoinsWonShow:
    addiu $sp, $sp, -0x40
    sw $s0, 0x38($sp)
    sw $ra, 0x3C($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lw $v1, 0x14($s0)
    li $a1, 0xFF
    beq $v1, $a1, 3f
     addu $a0, $v0, $zero
    addiu $v0, $v1, 0x10
    sw $v0, 0x14($s0)
    slti $v0, $v0, 0x100
    bnel $v0, $zero, 4f
     li $a0, 0x8
    sw $a1, 0x14($s0)
    lbu $v1, 0x7A($a0)
    slti $v0, $v1, 0x7
    lui $a0, %hi(CoinTotalInit)
    addiu $a0, $a0, %lo(CoinTotalInit)
    beq $v0, $zero, 1f
     slti $v0, $v1, 0x5
    bne $v0, $zero, 2f
     li $a1, 0x1
    lui $a0, %hi(BonusPanelInit)
    addiu $a0, $a0, %lo(BonusPanelInit)
1:
    li $a1, 0x1
2:
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xE6
3:
    li $a0, 0x8
4:
    li $a1, 0x6
    lw $v0, 0x14($s0)
    lui $a2, %hi(SheetSpriteDrawFaded)
    addiu $a2, $a2, %lo(SheetSpriteDrawFaded)
    addu $a3, $s0, $zero
    jal DrawAdd
     sb $v0, 0xE($s0)
    lw $a2, 0x18($s0)
    lui $a1, %hi(D_8009E894)
    addiu $a1, $a1, %lo(D_8009E894)
    jal sprintf
     addiu $a0, $sp, 0x20
    lbu $v0, 0x21($sp)
    addu $v1, $zero, $zero
    beq $v0, $zero, 6f
     addiu $a0, $sp, 0x21
5:
    addiu $a0, $a0, 0x1
    lbu $v0, 0x0($a0)
    bne $v0, $zero, 5b
     addiu $v1, $v1, 0x1
6:
    lh $a2, 0x2($s0)
    lh $a1, 0x0($s0)
    lh $a3, 0x16($s0)
    lw $t0, 0x10($s0)
    addiu $a0, $sp, 0x20
    li $v0, 0x8
    sw $v0, 0x14($sp)
    li $v0, 0x6
    sll $v1, $v1, 3
    sw $v0, 0x18($sp)
    li $v0, 0x48
    subu $v0, $v0, $v1
    sra $v0, $v0, 1
    addu $a1, $a1, $v0
    sll $a1, $a1, 16
    sra $a1, $a1, 16
    addiu $a2, $a2, 0x14
    sll $a2, $a2, 16
    sra $a2, $a2, 16
    jal MarkTextDraw
     sw $t0, 0x10($sp)
    lw $ra, 0x3C($sp)
    lw $s0, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 8004DCC4 CoinsWonEnd
# WHAT IT DOES: Ends the panel that shows the coins won.
# HOW: Gives its picture and the letters back.
# Entry: the panel. Exit: nothing.
.section .text.CoinsWonEnd, "ax", @progbits
.globl CoinsWonEnd
CoinsWonEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    lw $a0, 0x10($s0)
    jal BlockFree
     sw $v0, 0x4($s0)
    sw $v0, 0x10($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004DCFC CoinTotalInit
# WHAT IT DOES: Starts the panel that shows the coins there are now.
# HOW: It stands lower where a bonus is shown above it.
# Entry: the panel. Exit: nothing.
.section .text.CoinTotalInit, "ax", @progbits
.globl CoinTotalInit
CoinTotalInit:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    jal CourseThingsLoadLargeFile
     sw $zero, 0x14($s1)
    addu $a0, $s1, $zero
    jal PrizePanelClear
     sw $v0, 0x4($s1)
    lui $a0, 0x3F                        # 0x003F0000
    addiu $a0, $a0, 0x6950
    li $v0, 0x15
    lui $a1, 0x3F                        # 0x003F0000
    addiu $a1, $a1, 0x6BB0
    li $a2, 0x508
    jal LoadPacked
     sh $v0, 0x8($s1)
    sw $v0, 0x10($s1)
    lbu $v1, 0x7A($s0)
    li $v0, 0x5
    beq $v1, $v0, 1f
     li $v0, 0x10
    slti $v0, $v1, 0x6
    bne $v0, $zero, 3f
     li $v0, 0x10
    li $v0, 0x6
    beq $v1, $v0, 2f
     li $v0, 0x10
    j 4f
     sh $v0, 0x0($s1)
1:
    sh $v0, 0x0($s1)
    j 5f
     li $v0, 0x8
2:
    sh $v0, 0x0($s1)
    j 5f
     li $v0, 0x8
3:
    sh $v0, 0x0($s1)
4:
    li $v0, -0x10
5:
    lui $a0, %hi(CoinTotalEnd)
    addiu $a0, $a0, %lo(CoinTotalEnd)
    jal TaskSetEnd
     sh $v0, 0x2($s1)
    lui $a0, %hi(CoinTotalShow)
    jal TaskSetStep
     addiu $a0, $a0, %lo(CoinTotalShow)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8004DDD0 CoinTotalShow
# WHAT IT DOES: Shows the coins there are now.
# HOW: As CoinsWonShow; the number is asked for each frame.
# Entry: the panel. Exit: nothing.
.section .text.CoinTotalShow, "ax", @progbits
.globl CoinTotalShow
CoinTotalShow:
    addiu $sp, $sp, -0x40
    sw $s0, 0x38($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x3C($sp)
    lw $v0, 0x14($s0)
    li $v1, 0xFF
    beq $v0, $v1, 1f
     addiu $v0, $v0, 0x10
    sw $v0, 0x14($s0)
    slti $v0, $v0, 0x100
    beql $v0, $zero, 1f
     sw $v1, 0x14($s0)
1:
    li $a0, 0x8
    li $a1, 0x6
    lw $v0, 0x14($s0)
    lui $a2, %hi(SheetSpriteDrawFaded)
    addiu $a2, $a2, %lo(SheetSpriteDrawFaded)
    addu $a3, $s0, $zero
    jal DrawAdd
     sb $v0, 0xE($s0)
    jal PlayerMoneyGet
     nop
    addiu $a0, $sp, 0x20
    lui $a1, %hi(D_8009E894)
    addiu $a1, $a1, %lo(D_8009E894)
    jal sprintf
     addu $a2, $v0, $zero
    lbu $v0, 0x21($sp)
    addu $v1, $zero, $zero
    beq $v0, $zero, 3f
     addiu $a0, $sp, 0x21
2:
    addiu $a0, $a0, 0x1
    lbu $v0, 0x0($a0)
    bne $v0, $zero, 2b
     addiu $v1, $v1, 0x1
3:
    lh $a2, 0x2($s0)
    lh $a1, 0x0($s0)
    lh $a3, 0x16($s0)
    lw $t0, 0x10($s0)
    addiu $a0, $sp, 0x20
    li $v0, 0x8
    sw $v0, 0x14($sp)
    li $v0, 0x6
    sll $v1, $v1, 3
    sw $v0, 0x18($sp)
    li $v0, 0x48
    subu $v0, $v0, $v1
    sra $v0, $v0, 1
    addu $a1, $a1, $v0
    sll $a1, $a1, 16
    sra $a1, $a1, 16
    addiu $a2, $a2, 0x14
    sll $a2, $a2, 16
    sra $a2, $a2, 16
    jal MarkTextDraw
     sw $t0, 0x10($sp)
    lw $ra, 0x3C($sp)
    lw $s0, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 8004DEC0 CoinTotalEnd
# WHAT IT DOES: Ends the panel that shows the coins there are now.
# HOW: Gives its picture and the letters back.
# Entry: the panel. Exit: nothing.
.section .text.CoinTotalEnd, "ax", @progbits
.globl CoinTotalEnd
CoinTotalEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    lw $a0, 0x10($s0)
    jal BlockFree
     sw $v0, 0x4($s0)
    sw $v0, 0x10($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004DEF8 RoundsWonInit
# WHAT IT DOES: Starts the panel that shows how many rounds a rider has won.
# HOW: A number of one digit stands four points further left.
# Entry: the panel, its rider already set. Exit: nothing.
.section .text.RoundsWonInit, "ax", @progbits
.globl RoundsWonInit
RoundsWonInit:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    jal CourseThingsLoadLargeFile
     sw $zero, 0x14($s0)
    addu $a0, $s0, $zero
    jal PrizePanelClear
     sw $v0, 0x4($s0)
    lw $v1, 0x18($s0)
    li $v0, 0x16
    sh $v0, 0x8($s0)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    sh $zero, 0x0($s0)
    lbu $v1, 0xBB8($v1)
    addu $v0, $v0, $v1
    lbu $v0, 0x1A($v0)
    sltiu $v0, $v0, 0xA
    beq $v0, $zero, 1f
     li $v0, -0x4
    sh $v0, 0x0($s0)
1:
    lui $a0, 0x3F                        # 0x003F0000
    addiu $a0, $a0, 0x6950
    li $v0, 0x10
    lui $a1, 0x3F                        # 0x003F0000
    addiu $a1, $a1, 0x6BB0
    li $a2, 0x508
    jal LoadPacked
     sh $v0, 0x2($s0)
    lui $a0, %hi(RoundsWonEnd)
    addiu $a0, $a0, %lo(RoundsWonEnd)
    jal TaskSetEnd
     sw $v0, 0x10($s0)
    lui $a0, %hi(RoundsWonShow)
    jal TaskSetStep
     addiu $a0, $a0, %lo(RoundsWonShow)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004DFA0 RoundsWonShow
# WHAT IT DOES: Shows how many rounds a rider has won.
# HOW: The number of the one who came first changes its color every frame.
# Entry: the panel. Exit: nothing.
.section .text.RoundsWonShow, "ax", @progbits
.globl RoundsWonShow
RoundsWonShow:
    addiu $sp, $sp, -0x38
    sw $s0, 0x30($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x34($sp)
    lw $v0, 0x14($s0)
    li $v1, 0xFF
    beq $v0, $v1, 1f
     addiu $v0, $v0, 0x10
    sw $v0, 0x14($s0)
    slti $v0, $v0, 0x100
    beql $v0, $zero, 1f
     sw $v1, 0x14($s0)
1:
    lw $v1, 0x18($s0)
    lbu $v0, 0xBC4($v1)
    bne $v0, $zero, 2f
     nop
    lui $v0, %hi(frame_made)
    lw $v0, %lo(frame_made)($v0)
    andi $v0, $v0, 0x1
    beq $v0, $zero, 2f
     nop
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v1, 0xBB8($v1)
    addu $v0, $v0, $v1
    lbu $a2, 0x1A($v0)
    lui $a1, %hi(D_8009E89C)
    addiu $a1, $a1, %lo(D_8009E89C)
    j 3f
     addiu $a0, $sp, 0x20
2:
    lw $v0, 0x18($s0)
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lbu $v0, 0xBB8($v0)
    addu $v1, $v1, $v0
    lbu $a2, 0x1A($v1)
    addiu $a0, $sp, 0x20
    lui $a1, %hi(D_8009E8A0)
    addiu $a1, $a1, %lo(D_8009E8A0)
3:
    jal sprintf
     nop
    lw $v0, 0x14($s0)
    lw $v1, 0x18($s0)
    li $a1, 0x6
    sb $v0, 0xE($s0)
    lbu $a0, 0xBB8($v1)
    lui $a2, %hi(SheetSpriteDrawFaded)
    addiu $a2, $a2, %lo(SheetSpriteDrawFaded)
    addu $a3, $s0, $zero
    jal DrawAdd
     addiu $a0, $a0, 0x8
    lhu $a1, 0x0($s0)
    lh $a2, 0x2($s0)
    lh $a3, 0x16($s0)
    lw $v0, 0x10($s0)
    addiu $a0, $sp, 0x20
    sw $v0, 0x10($sp)
    lw $v0, 0x18($s0)
    addiu $a1, $a1, -0x18
    sll $a1, $a1, 16
    lbu $v1, 0xBB8($v0)
    sra $a1, $a1, 16
    li $v0, 0x6
    sw $v0, 0x18($sp)
    addiu $v1, $v1, 0x8
    jal MarkTextDraw
     sw $v1, 0x14($sp)
    lw $ra, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 8004E0BC RoundsWonEnd
# WHAT IT DOES: Ends the panel that shows how many rounds a rider has won.
# HOW: Gives its picture and the letters back.
# Entry: the panel. Exit: nothing.
.section .text.RoundsWonEnd, "ax", @progbits
.globl RoundsWonEnd
RoundsWonEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    lw $a0, 0x10($s0)
    jal BlockFree
     sw $v0, 0x4($s0)
    sw $v0, 0x10($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004E0F4 RoundsWonMake
# WHAT IT DOES: Shows how many rounds a rider has won.
# HOW: Makes the panel's task.
# Entry: the rider. Exit: nothing.
.section .text.RoundsWonMake, "ax", @progbits
.globl RoundsWonMake
RoundsWonMake:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, %hi(RoundsWonInit)
    addiu $a0, $a0, %lo(RoundsWonInit)
    li $a1, 0x1
    addu $a2, $zero, $zero
    sw $ra, 0x14($sp)
    jal TaskStart
     li $a3, 0xE6
    bnel $v0, $zero, 1f
     sw $s0, 0x18($v0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
