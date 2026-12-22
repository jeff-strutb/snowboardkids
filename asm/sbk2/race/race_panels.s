# Which panels stand on the screen in each kind of race.

.set noreorder
.set noat
.set nomacro

# @routine 8005011C RacePanelsMake
# WHAT IT DOES: Puts up the panels a race needs.
# HOW: Goes through the views. A plain race has the place, the things held, the lap, the coins and the bar; race 1 goes without coins; races 2 and 3 have a boss's gauge and no place; 4 is against the clock, 5 is shooting and 6 is tricks. Race 7 has none.
# Entry: nothing. Exit: nothing.
# @table 8009E930 RacePanelsMake_table
.section .text.RacePanelsMake, "ax", @progbits
.globl RacePanelsMake
RacePanelsMake:
    addiu $sp, $sp, -0x28
    sw $ra, 0x20($sp)
    sw $s1, 0x1C($sp)
    jal SceneMemory
     sw $s0, 0x18($sp)
    addu $s1, $v0, $zero
    lbu $v0, 0x5F($s1)
    blez $v0, 26f
     addu $s0, $zero, $zero
1:
    lbu $v1, 0x7A($s1)
    sltiu $v0, $v1, 0xB
    beq $v0, $zero, 25f
     sll $v0, $v1, 2
    lui $at, %hi(RacePanelsMake_table)
    addu $at, $at, $v0
    lw $v0, %lo(RacePanelsMake_table)($at)
    jr $v0
     nop
2:
    lui $a0, %hi(PlacePanelInit)
    addiu $a0, $a0, %lo(PlacePanelInit)
    addu $a1, $zero, $zero
    li $a2, 0x1
    jal TaskStart
     li $a3, 0xE6
    bnel $v0, $zero, 3f
     sw $s0, 0x10($v0)
3:
    lui $a0, %hi(ItemPanelInit)
    addiu $a0, $a0, %lo(ItemPanelInit)
    addu $a1, $zero, $zero
    li $a2, 0x1
    jal TaskStart
     li $a3, 0xE6
    bnel $v0, $zero, 4f
     sw $s0, 0x38($v0)
4:
    lui $a0, %hi(LapPanelInit)
    addiu $a0, $a0, %lo(LapPanelInit)
    addu $a1, $zero, $zero
    li $a2, 0x1
    jal TaskStart
     li $a3, 0xE6
    bnel $v0, $zero, 5f
     sw $s0, 0x48($v0)
5:
    lui $a0, %hi(CoinPanelInit)
    addiu $a0, $a0, %lo(CoinPanelInit)
    addu $a1, $zero, $zero
    li $a2, 0x1
    jal TaskStart
     li $a3, 0xE6
    bnel $v0, $zero, 6f
     sh $s0, 0x2C($v0)
6:
    lui $a0, %hi(ProgressBarInit)
    addiu $a0, $a0, %lo(ProgressBarInit)
    addu $a1, $zero, $zero
    li $a2, 0x1
    j 24f
     li $a3, 0xE6
7:
    lui $a0, %hi(PlacePanelInit)
    addiu $a0, $a0, %lo(PlacePanelInit)
    addu $a1, $zero, $zero
    li $a2, 0x1
    jal TaskStart
     li $a3, 0xE6
    bnel $v0, $zero, 8f
     sw $s0, 0x10($v0)
8:
    lui $a0, %hi(ItemPanelInit)
    addiu $a0, $a0, %lo(ItemPanelInit)
    addu $a1, $zero, $zero
    li $a2, 0x1
    jal TaskStart
     li $a3, 0xE6
    bnel $v0, $zero, 9f
     sw $s0, 0x38($v0)
9:
    lui $a0, %hi(LapPanelInit)
    addiu $a0, $a0, %lo(LapPanelInit)
    addu $a1, $zero, $zero
    li $a2, 0x1
    jal TaskStart
     li $a3, 0xE6
    bnel $v0, $zero, 10f
     sw $s0, 0x48($v0)
10:
    lui $a0, %hi(ProgressBarInit)
    addiu $a0, $a0, %lo(ProgressBarInit)
    addu $a1, $zero, $zero
    li $a2, 0x1
    j 24f
     li $a3, 0xE6
11:
    lui $a0, %hi(ItemPanelInit)
    addiu $a0, $a0, %lo(ItemPanelInit)
    addu $a1, $zero, $zero
    li $a2, 0x1
    jal TaskStart
     li $a3, 0xE6
    bnel $v0, $zero, 12f
     sw $s0, 0x38($v0)
12:
    lui $a0, %hi(LapPanelInit)
    addiu $a0, $a0, %lo(LapPanelInit)
    addu $a1, $zero, $zero
    li $a2, 0x1
    jal TaskStart
     li $a3, 0xE6
    bnel $v0, $zero, 13f
     sw $s0, 0x48($v0)
13:
    lui $a0, %hi(BossGaugeInit)
    addiu $a0, $a0, %lo(BossGaugeInit)
    addu $a1, $zero, $zero
    li $a2, 0x1
    jal TaskStart
     li $a3, 0xE6
    addu $v1, $v0, $zero
    beq $v1, $zero, 14f
     li $v0, 0xA
    sh $v0, 0x78($v1)
14:
    lui $a0, %hi(ProgressBarInit)
    addiu $a0, $a0, %lo(ProgressBarInit)
    addu $a1, $zero, $zero
    li $a2, 0x1
    j 24f
     li $a3, 0xE6
15:
    lui $a0, %hi(ItemPanelInit)
    addiu $a0, $a0, %lo(ItemPanelInit)
    addu $a1, $zero, $zero
    li $a2, 0x1
    jal TaskStart
     li $a3, 0xE6
    bnel $v0, $zero, 16f
     sw $s0, 0x38($v0)
16:
    lui $a0, %hi(LapPanelInit)
    addiu $a0, $a0, %lo(LapPanelInit)
    addu $a1, $zero, $zero
    li $a2, 0x1
    jal TaskStart
     li $a3, 0xE6
    bnel $v0, $zero, 17f
     sw $s0, 0x48($v0)
17:
    lui $a0, %hi(BossGaugeInit)
    addiu $a0, $a0, %lo(BossGaugeInit)
    addu $a1, $zero, $zero
    li $a2, 0x1
    jal TaskStart
     li $a3, 0xE6
    addu $v1, $v0, $zero
    beq $v1, $zero, 18f
     li $v0, 0xB
    sh $v0, 0x78($v1)
18:
    lui $a0, %hi(ProgressBarInit)
    addiu $a0, $a0, %lo(ProgressBarInit)
    addu $a1, $zero, $zero
    li $a2, 0x1
    j 24f
     li $a3, 0xE6
19:
    lui $a0, %hi(RaceClockInit)
    addiu $a0, $a0, %lo(RaceClockInit)
    addu $a1, $zero, $zero
    li $a2, 0x1
    jal TaskStart
     li $a3, 0xF0
    lui $a0, %hi(ItemBoxAloneInit)
    addiu $a0, $a0, %lo(ItemBoxAloneInit)
    addu $a1, $zero, $zero
    li $a2, 0x1
    jal TaskStart
     li $a3, 0xE6
    bnel $v0, $zero, 20f
     sw $s0, 0x10($v0)
20:
    lui $a0, %hi(CornerSignInit)
    addiu $a0, $a0, %lo(CornerSignInit)
    j 23f
     addu $a1, $zero, $zero
21:
    lw $a0, 0x10($s1)
    jal ShotCountMake
     nop
    jal HitCountMake
     addu $a0, $zero, $zero
    lui $a0, %hi(TimeLeftInit)
    addiu $a0, $a0, %lo(TimeLeftInit)
    addu $a1, $zero, $zero
    li $a2, 0x1
    jal TaskStart
     li $a3, 0xF0
    lui $a0, %hi(CornerSignInit)
    addiu $a0, $a0, %lo(CornerSignInit)
    j 23f
     addu $a1, $zero, $zero
22:
    jal TrickPointsMake
     addu $a0, $zero, $zero
    lui $a0, %hi(CornerSignInit)
    addiu $a0, $a0, %lo(CornerSignInit)
    addu $a1, $zero, $zero
    li $a2, 0x1
    jal TaskStart
     li $a3, 0xF0
    lui $a0, %hi(TimeLeftInit)
    addiu $a0, $a0, %lo(TimeLeftInit)
    addu $a1, $zero, $zero
23:
    li $a2, 0x1
    li $a3, 0xF0
24:
    jal TaskStart
     nop
25:
    lbu $v0, 0x5F($s1)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 1b
     nop
26:
    lw $ra, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28
.section .rodata.RacePanelsMake_table, "a", @progbits
RacePanelsMake_table:
    .word 2b
    .word 7b
    .word 11b
    .word 15b
    .word 19b
    .word 21b
    .word 22b
    .word 25b
    .word 2b
    .word 2b
    .word 2b
