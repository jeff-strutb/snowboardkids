# What comes over the screen once the game is won: a sign that unfolds, and
# the panel with the bonus.

.set noreorder
.set noat
.set nomacro

# @routine 8004F084 UnfoldingSignWait
# WHAT IT DOES: Waits, then starts the sign that unfolds.
# HOW: Counts the frames down and loads the picture at nothing.
# Entry: the sign, its wait already set. Exit: nothing.
.section .text.UnfoldingSignWait, "ax", @progbits
.globl UnfoldingSignWait
UnfoldingSignWait:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x1C($sp)
    lh $v0, 0xC($s0)
    bne $v0, $zero, 1f
     addu $v1, $v0, $zero
    jal CourseThingsLoadLargeFile
     nop
    lui $a0, %hi(UnfoldingSignEnd)
    addiu $a0, $a0, %lo(UnfoldingSignEnd)
    sw $v0, 0x4($s0)
    li $v0, 0x1E
    sh $v0, 0x8($s0)
    li $v0, -0x48
    sh $v0, 0x0($s0)
    li $v0, -0x10
    sh $v0, 0x2($s0)
    li $v0, 0x1
    jal TaskSetEnd
     sh $v0, 0xC($s0)
    lui $a0, %hi(UnfoldingSignShow)
    jal TaskSetStep
     addiu $a0, $a0, %lo(UnfoldingSignShow)
    j 2f
     nop
1:
    addiu $v0, $v1, -0x1
    sh $v0, 0xC($s0)
2:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8004F104 UnfoldingSignShow
# WHAT IT DOES: Shows the sign as it unfolds.
# HOW: A new picture every other frame until the fifth, which stays.
# Entry: the sign. Exit: nothing.
.section .text.UnfoldingSignShow, "ax", @progbits
.globl UnfoldingSignShow
UnfoldingSignShow:
    addiu $sp, $sp, -0x20
    addu $a3, $a0, $zero
    sw $ra, 0x18($sp)
    lh $v0, 0xC($a3)
    bne $v0, $zero, 1f
     addu $v1, $v0, $zero
    lhu $a0, 0x8($a3)
    li $v0, 0x1
    sh $v0, 0xC($a3)
    li $v0, 0x22
    andi $v1, $a0, 0xFFFF
    beq $v1, $v0, 2f
     addiu $v0, $a0, 0x1
    j 2f
     sh $v0, 0x8($a3)
1:
    addiu $v0, $v1, -0x1
    sh $v0, 0xC($a3)
2:
    li $a0, 0x8
    lui $a2, %hi(SheetSpriteDraw)
    addiu $a2, $a2, %lo(SheetSpriteDraw)
    jal DrawAdd
     addu $a1, $zero, $zero
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8004F168 UnfoldingSignEnd
# WHAT IT DOES: Ends the sign that unfolds.
# HOW: Gives its pictures back.
# Entry: the sign. Exit: nothing.
.section .text.UnfoldingSignEnd, "ax", @progbits
.globl UnfoldingSignEnd
UnfoldingSignEnd:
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

# @routine 8004F194 UnfoldingSignMake
# WHAT IT DOES: Shows the sign that unfolds after some frames.
# HOW: Makes its task.
# Entry: how many frames to wait. Exit: nothing.
.section .text.UnfoldingSignMake, "ax", @progbits
.globl UnfoldingSignMake
UnfoldingSignMake:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, %hi(UnfoldingSignWait)
    addiu $a0, $a0, %lo(UnfoldingSignWait)
    li $a1, 0x1
    li $a2, 0x1
    sw $ra, 0x14($sp)
    jal TaskStart
     li $a3, 0xE6
    bnel $v0, $zero, 1f
     sh $s0, 0xC($v0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004F1D4 BonusPanelInit
# WHAT IT DOES: Starts the panel with the bonus.
# HOW: Like the panel with the coins won; it stands higher in the race against the clock.
# Entry: the panel. Exit: nothing.
.section .text.BonusPanelInit, "ax", @progbits
.globl BonusPanelInit
BonusPanelInit:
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
    li $v0, 0x24
    lui $a1, 0x3F                        # 0x003F0000
    addiu $a1, $a1, 0x6BB0
    li $a2, 0x508
    jal LoadPacked
     sh $v0, 0x8($s1)
    sw $v0, 0x10($s1)
    lbu $v1, 0x7A($s0)
    li $v0, 0x4
    bne $v1, $v0, 1f
     li $v0, 0xC
    sh $v0, 0x0($s1)
    j 2f
     li $v0, -0x3C
1:
    sh $v0, 0x0($s1)
    li $v0, -0x20
2:
    lui $a0, %hi(BonusPanelEnd)
    addiu $a0, $a0, %lo(BonusPanelEnd)
    jal TaskSetEnd
     sh $v0, 0x2($s1)
    lui $a0, %hi(BonusPanelShow)
    jal TaskSetStep
     addiu $a0, $a0, %lo(BonusPanelShow)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8004F27C BonusPanelShow
# WHAT IT DOES: Shows the bonus, and brings the panel with the coins there are now when it is up.
# HOW: Against the clock it is 5000; for tricks 5000 from 300 points on; for shooting 10000 when all twenty are hit, and 20000 when ten shots are left as well. The number is put in the middle.
# Entry: the panel. Exit: nothing.
.section .text.BonusPanelShow, "ax", @progbits
.globl BonusPanelShow
BonusPanelShow:
    addiu $sp, $sp, -0x48
    sw $s0, 0x38($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x40($sp)
    jal SceneMemory
     sw $s1, 0x3C($sp)
    lw $v1, 0x14($s0)
    li $a0, 0xFF
    beq $v1, $a0, 1f
     addu $s1, $v0, $zero
    addiu $v0, $v1, 0x10
    sw $v0, 0x14($s0)
    slti $v0, $v0, 0x100
    bnel $v0, $zero, 2f
     li $a0, 0x8
    sw $a0, 0x14($s0)
    lui $a0, %hi(CoinTotalInit)
    addiu $a0, $a0, %lo(CoinTotalInit)
    li $a1, 0x1
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xE6
1:
    li $a0, 0x8
2:
    li $a1, 0x6
    lw $v0, 0x14($s0)
    lui $a2, %hi(SheetSpriteDrawFaded)
    addiu $a2, $a2, %lo(SheetSpriteDrawFaded)
    addu $a3, $s0, $zero
    jal DrawAdd
     sb $v0, 0xE($s0)
    lbu $v1, 0x7A($s1)
    li $v0, 0x4
    beq $v1, $v0, 3f
     addu $t1, $zero, $zero
    li $v0, 0x6
    bne $v1, $v0, 4f
     li $v0, 0x14
    lw $v0, 0x10($s1)
    lw $v0, 0xB70($v0)
    slti $v0, $v0, 0x12C
    bne $v0, $zero, 6f
     addiu $a0, $sp, 0x20
3:
    j 5f
     li $t1, 0x1388
4:
    lbu $v1, 0x5A($s1)
    bne $v1, $v0, 6f
     addiu $a0, $sp, 0x20
    lw $v0, 0x10($s1)
    lbu $v1, 0xBD3($v0)
    li $v0, 0xA
    bne $v1, $v0, 6f
     li $t1, 0x2710
    li $t1, 0x4E20
5:
    addiu $a0, $sp, 0x20
6:
    lui $a1, %hi(D_8009E894)
    addiu $a1, $a1, %lo(D_8009E894)
    jal sprintf
     addu $a2, $t1, $zero
    lbu $v0, 0x21($sp)
    addu $t1, $zero, $zero
    beq $v0, $zero, 8f
     addiu $v1, $sp, 0x21
7:
    addiu $v1, $v1, 0x1
    lbu $v0, 0x0($v1)
    bne $v0, $zero, 7b
     addiu $t1, $t1, 0x1
8:
    lh $a2, 0x2($s0)
    lh $a1, 0x0($s0)
    lh $a3, 0x16($s0)
    lw $t0, 0x10($s0)
    addiu $a0, $sp, 0x20
    li $v0, 0x8
    sw $v0, 0x14($sp)
    li $v0, 0x6
    sll $v1, $t1, 3
    sw $v0, 0x18($sp)
    li $v0, 0x50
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
    lw $ra, 0x40($sp)
    lw $s1, 0x3C($sp)
    lw $s0, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 8004F3EC BonusPanelEnd
# WHAT IT DOES: Ends the panel with the bonus.
# HOW: Gives its picture and the numbers back.
# Entry: the panel. Exit: nothing.
.section .text.BonusPanelEnd, "ax", @progbits
.globl BonusPanelEnd
BonusPanelEnd:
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
