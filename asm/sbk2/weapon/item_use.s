# Using what a rider has got: his weapon (weapon, weapon_shots shots left) and his item
# (item). A player does it with a button; for the others it is drawn by lot how
# long they wait and whether they do it, by a table with rows from bold to shy.

.set noreorder
.set noat
.set nomacro

# @routine 80058BB0 ItemGiveFastHelper
# WHAT IT DOES: Gives a rider the fast one of the two helpers on his back.
# HOW: back_helper says which he has: 3 or 4, by his flag 2. It lasts 90 frames.
# Entry: the rider. Exit: 1 when he got it, 0 when he has one or there is no room.
.section .text.ItemGiveFastHelper, "ax", @progbits
.globl ItemGiveFastHelper
ItemGiveFastHelper:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lbu $v0, 0xBD0($s0)
    bne $v0, $zero, 2f
     addu $v0, $zero, $zero
    jal WornRocketMake
     nop
    beq $v0, $zero, 2f
     addu $v0, $zero, $zero
    lw $v0, 0xB84($s0)
    andi $v0, $v0, 0x2
    beql $v0, $zero, 1f
     li $v0, 0x3
    li $v0, 0x4
1:
    sb $v0, 0xBD0($s0)
    li $v0, 0x5A
    sh $v0, 0xB9A($s0)
    li $v0, 0x1
2:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80058C10 ItemGiveLongHelper
# WHAT IT DOES: Gives a rider the helper of item 10.
# HOW: It lasts 300 frames.
# Entry: the rider. Exit: 1 when he got it, 0 when he has it or there is no room.
.section .text.ItemGiveLongHelper, "ax", @progbits
.globl ItemGiveLongHelper
ItemGiveLongHelper:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lbu $v0, 0xBD1($s0)
    bne $v0, $zero, 2f
     addu $v0, $zero, $zero
    jal WornModelMake
     nop
    beq $v0, $zero, 1f
     li $v0, 0x1
    li $v1, 0x1
    sb $v1, 0xBD1($s0)
    li $v1, 0x12C
    j 2f
     sh $v1, 0xBA6($s0)
1:
    addu $v0, $zero, $zero
2:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80058C64 ItemGiveSlowHelper
# WHAT IT DOES: Gives a rider the slow one of the two helpers on his back.
# HOW: back_helper says which he has: 1 or 2, by his flag 2. It lasts 180 frames.
# Entry: the rider. Exit: 1 when he got it, 0 when he has one or there is no room.
.section .text.ItemGiveSlowHelper, "ax", @progbits
.globl ItemGiveSlowHelper
ItemGiveSlowHelper:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lbu $v0, 0xBD0($s0)
    bne $v0, $zero, 2f
     addu $v0, $zero, $zero
    jal WornFanMake
     nop
    beq $v0, $zero, 2f
     addu $v0, $zero, $zero
    lw $v0, 0xB84($s0)
    andi $v0, $v0, 0x2
    beql $v0, $zero, 1f
     li $v0, 0x1
    li $v0, 0x2
1:
    sb $v0, 0xBD0($s0)
    li $v0, 0xB4
    sh $v0, 0xB9A($s0)
    li $v0, 0x1
2:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80058CC4 ItemMakeUnseen
# WHAT IT DOES: Makes a rider unseen.
# HOW: For 150 frames, with a sound.
# Entry: the rider. Exit: 1 when he is now, 0 when he was already.
.section .text.ItemMakeUnseen, "ax", @progbits
.globl ItemMakeUnseen
ItemMakeUnseen:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lhu $v0, 0xBA4($a0)
    bne $v0, $zero, 1f
     addu $v0, $zero, $zero
    li $v0, 0x96
    sh $v0, 0xBA4($a0)
    addiu $a0, $a0, 0x434
    jal SoundAt
     li $a1, 0x48
    li $v0, 0x1
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80058CFC ItemUseUpdate
# WHAT IT DOES: Has a rider use his weapon and his item, when he wants to.
# HOW: Fires a shot and counts it off. Then does what the item does: some go to all the others, one after the other; some to one, by lot or by the order they ride in; with nobody else to go to they go to himself. The item is only used up when it could be done. Last, boards and riders that have a helper by nature get it again.
# Entry: the rider. Exit: nothing.
# @table 8009E9D8 ItemUseUpdate_table
.section .text.ItemUseUpdate, "ax", @progbits
.globl ItemUseUpdate
ItemUseUpdate:
    addiu $sp, $sp, -0x58
    sw $s3, 0x44($sp)
    addu $s3, $a0, $zero
    sw $ra, 0x50($sp)
    sw $s5, 0x4C($sp)
    sw $s4, 0x48($sp)
    sw $s2, 0x40($sp)
    sw $s1, 0x3C($sp)
    jal SceneMemory
     sw $s0, 0x38($sp)
    addu $a0, $s3, $zero
    jal ItemWantsToFire
     addu $s4, $v0, $zero
    addu $s2, $v0, $zero
    bltz $s2, 1f
     addu $a2, $s2, $zero
    lbu $a0, 0xBD2($s3)
    lbu $a1, 0xBB8($s3)
    jal WeaponShotThrow
     addiu $a0, $a0, -0x1
    beq $v0, $zero, 1f
     nop
    lbu $v0, 0xBD3($s3)
    addiu $v0, $v0, -0x1
    sb $v0, 0xBD3($s3)
    andi $v0, $v0, 0xFF
    beql $v0, $zero, 1f
     sb $zero, 0xBD2($s3)
1:
    jal ItemWantsToUse
     addu $a0, $s3, $zero
    beq $v0, $zero, 47f
     nop
    lbu $v0, 0xBD4($s3)
    addiu $v1, $v0, -0x1
    sltiu $v0, $v1, 0xA
    beq $v0, $zero, 47f
     sll $v0, $v1, 2
    lui $at, %hi(ItemUseUpdate_table)
    addu $at, $at, $v0
    lw $v0, %lo(ItemUseUpdate_table)($at)
    jr $v0
     nop
2:
    lbu $v0, 0x5E($s4)
    addiu $s2, $v0, -0x1
    beq $s2, $zero, 5f
     addu $a0, $s3, $zero
    jal TaskRoom
     addu $a0, $zero, $zero
    slt $v0, $v0, $s2
    bne $v0, $zero, 47f
     addu $s0, $zero, $zero
    lbu $v0, 0x5E($s4)
    blez $v0, 6f
     addu $s1, $zero, $zero
    addu $s2, $zero, $zero
3:
    lw $v0, 0x10($s4)
    lbu $v1, 0xBB8($s3)
    addu $a1, $s2, $v0
    lbu $v0, 0xBB8($a1)
    beq $v1, $v0, 4f
     addu $a0, $s3, $zero
    sll $a2, $s0, 16
    jal FallingWeightMake
     sra $a2, $a2, 16
    addiu $s0, $s0, 0x4
4:
    lbu $v0, 0x5E($s4)
    addiu $s1, $s1, 0x1
    slt $v0, $s1, $v0
    bne $v0, $zero, 3b
     addiu $s2, $s2, 0xBE8
    j 7f
     sb $zero, 0xBD4($s3)
5:
    addu $a1, $s3, $zero
    jal FallingWeightMake
     addu $a2, $zero, $zero
    beq $v0, $zero, 47f
     nop
6:
    sb $zero, 0xBD4($s3)
7:
    addiu $a0, $s3, 0x434
    jal SoundAt
     li $a1, 0x18
    j 47f
     nop
8:
    jal RandomNext
     addu $s5, $s3, $zero
    andi $v0, $v0, 0xFF
    beq $v0, $zero, 11f
     addu $a0, $s3, $zero
    lbu $v0, 0x5E($s4)
    blez $v0, 11f
     addu $s2, $zero, $zero
    lw $a2, 0x10($s4)
    lbu $a1, 0xBB8($s3)
    addu $a0, $v0, $zero
    addu $v0, $s4, $s2
9:
    lbu $v0, 0x64($v0)
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v1, $v0, $a2
    lbu $v0, 0xBB8($v1)
    beq $v0, $a1, 10f
     addiu $s2, $s2, 0x1
    addu $s5, $v1, $zero
    lbu $v0, 0xBC6($s5)
    beql $v0, $zero, 11f
     addu $a0, $s3, $zero
10:
    slt $v0, $s2, $a0
    bne $v0, $zero, 9b
     addu $v0, $s4, $s2
    addu $a0, $s3, $zero
11:
    addu $a1, $s5, $zero
    jal HauntingGhostSend
     addu $a2, $zero, $zero
    j 45f
     nop
12:
    jal RandomNext
     nop
    jal TaskRoom
     addu $a0, $zero, $zero
    slti $v0, $v0, 0x3
    bne $v0, $zero, 47f
     li $v0, 0x2
    lbu $v1, 0x5E($s4)
    beq $v1, $v0, 16f
     slti $v0, $v1, 0x3
    beq $v0, $zero, 13f
     li $v0, 0x1
    beq $v1, $v0, 14f
     addu $s1, $zero, $zero
    j 47f
     sb $zero, 0xBD4($s3)
13:
    li $v0, 0x3
    beq $v1, $v0, 20f
     li $v0, 0x4
    beq $v1, $v0, 23f
     addu $s0, $zero, $zero
    j 47f
     sb $zero, 0xBD4($s3)
14:
    addu $a0, $s3, $zero
15:
    addu $a1, $s3, $zero
    sll $a2, $s1, 19
    jal HauntingGhostSend
     sra $a2, $a2, 16
    addiu $s1, $s1, 0x1
    slti $v0, $s1, 0x3
    bne $v0, $zero, 15b
     addu $a0, $s3, $zero
    j 47f
     sb $zero, 0xBD4($s3)
16:
    addu $s1, $zero, $zero
    addu $a0, $zero, $zero
17:
    lw $v0, 0x10($s4)
    lbu $v1, 0xBB8($s3)
    addu $v0, $a0, $v0
    lbu $v0, 0xBB8($v0)
    beq $v1, $v0, 19f
     addu $s0, $zero, $zero
    addu $s1, $a0, $zero
    addu $a0, $s3, $zero
18:
    lw $a1, 0x10($s4)
    sll $a2, $s0, 19
    sra $a2, $a2, 16
    addiu $s0, $s0, 0x1
    jal HauntingGhostSend
     addu $a1, $a1, $s1
    slti $v0, $s0, 0x3
    bne $v0, $zero, 18b
     addu $a0, $s3, $zero
    j 47f
     sb $zero, 0xBD4($s3)
19:
    lbu $v0, 0x5E($s4)
    addiu $s1, $s1, 0x1
    slt $v0, $s1, $v0
    bne $v0, $zero, 17b
     addiu $a0, $a0, 0xBE8
    j 47f
     sb $zero, 0xBD4($s3)
20:
    addu $s1, $zero, $zero
    addiu $a2, $sp, 0x10
    addu $v0, $s4, $s1
21:
    lbu $a1, 0x64($v0)
    lw $a0, 0x10($s4)
    sll $v1, $a1, 1
    addu $v1, $v1, $a1
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v0, $v0, $a0
    lbu $v1, 0xBB8($s3)
    lbu $v0, 0xBB8($v0)
    beq $v1, $v0, 22f
     nop
    sw $a1, 0x0($a2)
    addiu $a2, $a2, 0x4
22:
    lbu $v0, 0x5E($s4)
    addiu $s1, $s1, 0x1
    slt $v0, $s1, $v0
    bne $v0, $zero, 21b
     addu $v0, $s4, $s1
    lw $v1, 0x10($sp)
    addu $a0, $s3, $zero
    addu $a2, $zero, $zero
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $a1, $v0, 7
    lw $v1, 0x10($s4)
    subu $a1, $a1, $v0
    sll $a1, $a1, 3
    jal HauntingGhostSend
     addu $a1, $v1, $a1
    lw $v1, 0x10($sp)
    addu $a0, $s3, $zero
    li $a2, 0x8
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $a1, $v0, 7
    lw $v1, 0x10($s4)
    subu $a1, $a1, $v0
    sll $a1, $a1, 3
    jal HauntingGhostSend
     addu $a1, $v1, $a1
    lw $v1, 0x14($sp)
    addu $a0, $s3, $zero
    li $a2, 0x10
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $a1, $v0, 7
    lw $v1, 0x10($s4)
    subu $a1, $a1, $v0
    sll $a1, $a1, 3
    jal HauntingGhostSend
     addu $a1, $v1, $a1
    j 47f
     sb $zero, 0xBD4($s3)
23:
    addu $s1, $zero, $zero
    addu $s2, $zero, $zero
24:
    lw $v0, 0x10($s4)
    lbu $v1, 0xBB8($s3)
    addu $a1, $s2, $v0
    lbu $v0, 0xBB8($a1)
    beq $v1, $v0, 25f
     addu $a0, $s3, $zero
    sll $a2, $s0, 16
    jal HauntingGhostSend
     sra $a2, $a2, 16
    addiu $s0, $s0, 0x8
25:
    lbu $v0, 0x5E($s4)
    addiu $s1, $s1, 0x1
    slt $v0, $s1, $v0
    bne $v0, $zero, 24b
     addiu $s2, $s2, 0xBE8
    j 47f
     sb $zero, 0xBD4($s3)
26:
    jal ItemGiveSlowHelper
     addu $a0, $s3, $zero
    bnel $v0, $zero, 27f
     sb $zero, 0xBD4($s3)
27:
    lbu $v0, 0xBD0($s3)
    bne $v0, $zero, 47f
     nop
    jal WornFanMake
     addu $a0, $s3, $zero
    beq $v0, $zero, 47f
     nop
    lw $v0, 0xB84($s3)
    andi $v0, $v0, 0x2
    bne $v0, $zero, 28f
     li $v0, 0x2
    li $v0, 0x1
28:
    sb $v0, 0xBD0($s3)
    li $v0, 0xB4
    j 46f
     sh $v0, 0xB9A($s3)
29:
    jal ItemGiveFastHelper
     addu $a0, $s3, $zero
    beq $v0, $zero, 47f
     nop
    sb $zero, 0xBD4($s3)
    jal VoiceFastHelper
     addu $a0, $s3, $zero
    j 47f
     nop
30:
    jal ItemMakeUnseen
     addu $a0, $s3, $zero
    j 45f
     nop
31:
    jal LaidRockMake
     addu $a0, $s3, $zero
    j 45f
     nop
32:
    jal RandomNext
     addu $s5, $s3, $zero
    andi $s2, $v0, 0xFF
    li $v0, 0x1
    bne $s2, $v0, 33f
     sltiu $s1, $s2, 0x1
    li $s1, 0x2
33:
    lbu $v1, 0x5E($s4)
    slt $v0, $s1, $v1
    beql $v0, $zero, 34f
     addiu $s1, $v1, -0x1
34:
    addu $s2, $zero, $zero
    beq $v1, $zero, 38f
     addu $s0, $zero, $zero
    lw $a2, 0x10($s4)
    lbu $a1, 0xBB8($s3)
    addu $a0, $v1, $zero
    addu $v0, $s4, $s2
35:
    lbu $v0, 0x64($v0)
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v1, $v0, $a2
    lbu $v0, 0xBB8($v1)
    beql $v0, $a1, 37f
     addiu $s2, $s2, 0x1
    slt $v0, $s0, $s1
    bne $v0, $zero, 36f
     addu $s5, $v1, $zero
    lbu $v0, 0xBC6($s5)
    beql $v0, $zero, 39f
     addu $a0, $s3, $zero
36:
    addiu $s0, $s0, 0x1
    addiu $s2, $s2, 0x1
37:
    slt $v0, $s2, $a0
    bne $v0, $zero, 35b
     addu $v0, $s4, $s2
38:
    addu $a0, $s3, $zero
39:
    addu $a1, $s5, $zero
    jal CoinThiefSend
     addu $a2, $zero, $zero
    j 45f
     nop
40:
    lbu $v0, 0x5E($s4)
    addiu $s2, $v0, -0x1
    beq $s2, $zero, 43f
     addu $a0, $s3, $zero
    jal TaskRoom
     addu $a0, $zero, $zero
    slt $v0, $v0, $s2
    bne $v0, $zero, 47f
     addu $s0, $zero, $zero
    lbu $v0, 0x5E($s4)
    blez $v0, 46f
     addu $s1, $zero, $zero
    addu $s2, $zero, $zero
41:
    lw $v0, 0x10($s4)
    lbu $v1, 0xBB8($s3)
    addu $a1, $s2, $v0
    lbu $v0, 0xBB8($a1)
    beq $v1, $v0, 42f
     addu $a0, $s3, $zero
    sll $a2, $s0, 16
    jal CoinThiefSend
     sra $a2, $a2, 16
    addiu $s0, $s0, 0x10
42:
    lbu $v0, 0x5E($s4)
    addiu $s1, $s1, 0x1
    slt $v0, $s1, $v0
    bne $v0, $zero, 41b
     addiu $s2, $s2, 0xBE8
    j 47f
     sb $zero, 0xBD4($s3)
43:
    addu $a1, $s3, $zero
    jal CoinThiefSend
     addu $a2, $zero, $zero
    j 45f
     nop
44:
    jal ItemGiveLongHelper
     addu $a0, $s3, $zero
45:
    beq $v0, $zero, 47f
     nop
46:
    sb $zero, 0xBD4($s3)
47:
    lbu $v1, 0xBC9($s3)
    li $v0, 0x3
    bne $v1, $v0, 48f
     nop
    jal ItemGiveFastHelper
     addu $a0, $s3, $zero
48:
    lw $v0, 0xB84($s3)
    lui $v1, 0x8                         # 0x00080000
    and $v0, $v0, $v1
    bne $v0, $zero, 52f
     li $v0, 0x10
    lbu $v1, 0xBBB($s3)
    beq $v1, $v0, 50f
     slti $v0, $v1, 0x11
    beq $v0, $zero, 49f
     li $v0, 0xF
    beq $v1, $v0, 51f
     nop
    j 52f
     nop
49:
    li $v0, 0x11
    bne $v1, $v0, 52f
     nop
    jal ItemGiveFastHelper
     addu $a0, $s3, $zero
    jal ItemGiveLongHelper
     addu $a0, $s3, $zero
    j 52f
     nop
50:
    jal ItemGiveSlowHelper
     addu $a0, $s3, $zero
    j 52f
     nop
51:
    jal ItemMakeUnseen
     addu $a0, $s3, $zero
52:
    lw $ra, 0x50($sp)
    lw $s5, 0x4C($sp)
    lw $s4, 0x48($sp)
    lw $s3, 0x44($sp)
    lw $s2, 0x40($sp)
    lw $s1, 0x3C($sp)
    lw $s0, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x58
.section .rodata.ItemUseUpdate_table, "a", @progbits
ItemUseUpdate_table:
    .word 2b
    .word 8b
    .word 12b
    .word 26b
    .word 29b
    .word 30b
    .word 31b
    .word 32b
    .word 40b
    .word 44b

# @routine 80059394 ItemWantsToFire
# WHAT IT DOES: Tells whether a rider fires his weapon now, and which way.
# HOW: A player: with the button, backward when the stick is pulled down and held in the middle (stick_across 0 and stick_along -7). The others: when their wait is over they look for one before them, or behind them with weapon 5, and then fire by lot; a person (by_computer 0) is then fired at, one the computer plays only by a further lot and when no person is ahead. Weapons 3 and 5 are not used on one who is too near.
# Entry: the rider. Exit: 0 forward, 1 backward, -1 not now.
.section .text.ItemWantsToFire, "ax", @progbits
.globl ItemWantsToFire
ItemWantsToFire:
    addiu $sp, $sp, -0x58
    sw $s0, 0x30($sp)
    addu $s0, $a0, $zero
    sw $s7, 0x4C($sp)
    addu $s7, $zero, $zero
    sw $ra, 0x54($sp)
    sw $fp, 0x50($sp)
    sw $s6, 0x48($sp)
    sw $s5, 0x44($sp)
    sw $s4, 0x40($sp)
    sw $s3, 0x3C($sp)
    sw $s2, 0x38($sp)
    jal SceneMemory
     sw $s1, 0x34($sp)
    lbu $v1, 0xBDA($s0)
    addu $fp, $zero, $zero
    bne $v1, $zero, 1f
     addu $s6, $v0, $zero
    lbu $v0, 0xBD3($s0)
    beq $v0, $zero, 13f
     li $v0, -0x1
    lhu $v0, 0xB7E($s0)
    andi $v0, $v0, 0x2000
    beql $v0, $zero, 13f
     li $v0, -0x1
    lhu $v0, 0xB7A($s0)
    xori $v0, $v0, 0xF9
    j 13f
     sltiu $v0, $v0, 0x1
1:
    lbu $v0, 0xBD3($s0)
    beq $v0, $zero, 11f
     li $v0, 0x100
    lbu $a0, 0xBDD($s0)
    lh $v1, 0xB76($s0)
    lbu $a1, 0xBD2($s0)
    sll $v0, $a0, 4
    addu $v0, $v0, $a0
    addu $v0, $v0, $a1
    sll $v0, $v0, 2
    lui $at, %hi(use_odds+0x1)
    addu $at, $at, $v0
    lbu $v0, %lo(use_odds+0x1)($at)
    slt $v1, $v0, $v1
    beq $v1, $zero, 2f
     nop
    jal RandomNext
     sh $v0, 0xB76($s0)
    lbu $a0, 0xBDD($s0)
    sll $v1, $a0, 4
    addu $v1, $v1, $a0
    sll $v1, $v1, 2
    lui $at, %hi(use_odds+0x1)
    addu $at, $at, $v1
    lbu $v1, %lo(use_odds+0x1)($at)
    andi $v0, $v0, 0xFF
    mult $v0, $v1
    mflo $v0
    lui $v1, 0x8080                      # 0x80808081
    ori $v1, $v1, 0x8081
    mult $v0, $v1
    lhu $a0, 0xB76($s0)
    mfhi $a2
    addu $v1, $a2, $v0
    sra $v1, $v1, 7
    sra $v0, $v0, 31
    subu $v1, $v1, $v0
    subu $a0, $a0, $v1
    sh $a0, 0xB76($s0)
2:
    lh $v0, 0xB76($s0)
    bgtz $v0, 10f
     addu $v1, $v0, $zero
    lbu $v0, 0x5E($s6)
    blez $v0, 7f
     addu $s1, $zero, $zero
    lui $s4, 0x4FF                       # 0x04FFFFFF
    ori $s4, $s4, 0xFFFF
    lui $s3, 0x9FF                       # 0x09FFFFFE
    ori $s3, $s3, 0xFFFE
    addu $s5, $zero, $zero
3:
    lw $v0, 0x10($s6)
    addu $s2, $v0, $s5
    lbu $v1, 0xBB8($s2)
    lbu $v0, 0xBB8($s0)
    beq $v1, $v0, 6f
     nop
    lw $a0, 0x434($s2)
    lw $v0, 0x434($s0)
    subu $a0, $a0, $v0
    sw $a0, 0x10($sp)
    lw $v0, 0x43C($s2)
    lw $v1, 0x43C($s0)
    subu $a0, $zero, $a0
    subu $v0, $v0, $v1
    subu $a1, $zero, $v0
    jal DirectionOfLine
     sw $v0, 0x18($sp)
    lhu $v1, 0xA94($s0)
    subu $v0, $v0, $v1
    andi $a0, $v0, 0x1FFF
    addiu $v0, $a0, -0x200
    sltiu $v0, $v0, 0x1C01
    bne $v0, $zero, 5f
     li $v0, 0x5
    lw $a0, 0x10($sp)
    addu $v0, $a0, $s4
    sltu $v0, $s3, $v0
    bne $v0, $zero, 6f
     nop
    lw $a1, 0x18($sp)
    addu $v0, $a1, $s4
    sltu $v0, $s3, $v0
    bne $v0, $zero, 6f
     nop
    jal LengthFlat
     nop
    lbu $v1, 0xBD2($s0)
    addu $a0, $v0, $zero
    xori $v0, $v1, 0x3
    sltiu $v0, $v0, 0x1
    xori $v1, $v1, 0x5
    sltiu $v1, $v1, 0x1
    or $v0, $v0, $v1
    beq $v0, $zero, 4f
     lui $v0, 0x9F                        # 0x009FFFFF
    ori $v0, $v0, 0xFFFF
    slt $v0, $v0, $a0
    beql $v0, $zero, 4f
     lui $a0, 0x500                       # 0x05000000
4:
    lui $a2, 0x500                       # 0x05000000
    slt $v0, $a0, $a2
    beq $v0, $zero, 6f
     nop
    addu $s7, $s2, $zero
    j 6f
     addu $fp, $zero, $zero
5:
    lbu $v1, 0xBD2($s0)
    bne $v1, $v0, 6f
     addiu $v0, $a0, -0xE01
    sltiu $v0, $v0, 0x3FF
    beq $v0, $zero, 6f
     nop
    lw $a0, 0x10($sp)
    addu $v0, $a0, $s4
    sltu $v0, $s3, $v0
    bne $v0, $zero, 6f
     nop
    lw $a1, 0x18($sp)
    addu $v0, $a1, $s4
    sltu $v0, $s3, $v0
    bne $v0, $zero, 6f
     nop
    jal LengthFlat
     nop
    lui $a2, 0x500                       # 0x05000000
    slt $v0, $v0, $a2
    beq $v0, $zero, 6f
     nop
    addu $s7, $s2, $zero
    li $fp, 0x1
6:
    lbu $v0, 0x5E($s6)
    addiu $s1, $s1, 0x1
    slt $v0, $s1, $v0
    bne $v0, $zero, 3b
     addiu $s5, $s5, 0xBE8
7:
    lbu $v1, 0xBDD($s0)
    lbu $a0, 0xBD2($s0)
    sll $v0, $v1, 4
    addu $v0, $v0, $v1
    addu $v0, $v0, $a0
    sll $v0, $v0, 2
    lui $at, %hi(use_odds+0x1)
    addu $at, $at, $v0
    lbu $v0, %lo(use_odds+0x1)($at)
    jal RandomNext
     sh $v0, 0xB76($s0)
    lbu $a0, 0xBDD($s0)
    sll $v1, $a0, 4
    addu $v1, $v1, $a0
    sll $v1, $v1, 2
    lui $at, %hi(use_odds+0x1)
    addu $at, $at, $v1
    lbu $v1, %lo(use_odds+0x1)($at)
    andi $v0, $v0, 0xFF
    mult $v0, $v1
    mflo $v0
    lui $v1, 0x8080                      # 0x80808081
    ori $v1, $v1, 0x8081
    mult $v0, $v1
    lhu $a0, 0xB76($s0)
    mfhi $a2
    addu $v1, $a2, $v0
    sra $v1, $v1, 7
    sra $v0, $v0, 31
    subu $v1, $v1, $v0
    subu $a0, $a0, $v1
    beq $s7, $zero, 12f
     sh $a0, 0xB76($s0)
    jal RandomNext
     nop
    lbu $a0, 0xBDD($s0)
    lbu $a1, 0xBD2($s0)
    sll $v1, $a0, 4
    addu $v1, $v1, $a0
    addu $v1, $v1, $a1
    sll $v1, $v1, 2
    lui $at, %hi(use_odds)
    addu $at, $at, $v1
    lbu $v1, %lo(use_odds)($at)
    andi $v0, $v0, 0xFF
    sltu $v0, $v0, $v1
    beq $v0, $zero, 13f
     li $v0, -0x1
    lbu $v0, 0xBC7($s7)
    beq $v0, $zero, 13f
     addu $v0, $fp, $zero
    jal RandomNext
     nop
    lbu $a0, 0xBDD($s0)
    lbu $a1, 0xBD2($s0)
    sll $v1, $a0, 4
    addu $v1, $v1, $a0
    addu $v1, $v1, $a1
    sll $v1, $v1, 2
    lui $at, %hi(use_odds+0x2)
    addu $at, $at, $v1
    lbu $v1, %lo(use_odds+0x2)($at)
    andi $v0, $v0, 0xFF
    sltu $v0, $v0, $v1
    beql $v0, $zero, 13f
     li $v0, -0x1
    lbu $s1, 0xBC4($s0)
    bltz $s1, 13f
     addu $v0, $fp, $zero
    lw $a0, 0x10($s6)
    addu $v0, $s6, $s1
8:
    lbu $v0, 0x64($v0)
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v0, $v0, $a0
    lbu $v0, 0xBC7($v0)
    beq $v0, $zero, 9f
     nop
    addiu $s1, $s1, -0x1
    bgez $s1, 8b
     addu $v0, $s6, $s1
9:
    bgez $s1, 13f
     li $v0, -0x1
    j 13f
     addu $v0, $fp, $zero
10:
    addiu $v0, $v1, -0x1
11:
    sh $v0, 0xB76($s0)
12:
    li $v0, -0x1
13:
    lw $ra, 0x54($sp)
    lw $fp, 0x50($sp)
    lw $s7, 0x4C($sp)
    lw $s6, 0x48($sp)
    lw $s5, 0x44($sp)
    lw $s4, 0x40($sp)
    lw $s3, 0x3C($sp)
    lw $s2, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x58

# @routine 800597C0 ItemWantsToUse
# WHAT IT DOES: Tells whether a rider uses his item now.
# HOW: A player: with the button. The others: when their wait is over, by lot; items that go to others not while flag 0x100 of the leader is set, being unseen when warnings says something is after him, and item 7 not from the fourth place.
# Entry: the rider. Exit: 1 now, 0 not now.
# @table 8009EA00 ItemWantsToUse_table
.section .text.ItemWantsToUse, "ax", @progbits
.globl ItemWantsToUse
ItemWantsToUse:
    addiu $sp, $sp, -0x28
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x20($sp)
    jal SceneMemory
     sw $s1, 0x1C($sp)
    lbu $v1, 0xBDA($s0)
    bne $v1, $zero, 1f
     addu $s1, $v0, $zero
    lbu $v0, 0xBD4($s0)
    beql $v0, $zero, 13f
     addu $v0, $zero, $zero
    lhu $v0, 0xB7E($s0)
    j 8f
     andi $v0, $v0, 0x4000
1:
    lbu $a1, 0xBD4($s0)
    beq $a1, $zero, 10f
     addiu $a1, $a1, 0x6
    lbu $a0, 0xBDD($s0)
    lh $v1, 0xB78($s0)
    sll $v0, $a0, 4
    addu $v0, $v0, $a0
    addu $v0, $v0, $a1
    sll $v0, $v0, 2
    lui $at, %hi(use_odds+0x1)
    addu $at, $at, $v0
    lbu $v0, %lo(use_odds+0x1)($at)
    slt $v1, $v0, $v1
    beq $v1, $zero, 2f
     nop
    jal RandomNext
     sh $v0, 0xB78($s0)
    lbu $a0, 0xBDD($s0)
    sll $v1, $a0, 4
    addu $v1, $v1, $a0
    sll $v1, $v1, 2
    lui $at, %hi(use_odds+0x2)
    addu $at, $at, $v1
    lbu $v1, %lo(use_odds+0x2)($at)
    andi $v0, $v0, 0xFF
    mult $v0, $v1
    mflo $v0
    lui $v1, 0x8080                      # 0x80808081
    ori $v1, $v1, 0x8081
    mult $v0, $v1
    lhu $a0, 0xB78($s0)
    mfhi $a2
    addu $v1, $a2, $v0
    sra $v1, $v1, 7
    sra $v0, $v0, 31
    subu $v1, $v1, $v0
    subu $a0, $a0, $v1
    sh $a0, 0xB78($s0)
2:
    lh $v0, 0xB78($s0)
    bgtz $v0, 9f
     addu $v1, $v0, $zero
    lbu $v1, 0xBD4($s0)
    lbu $a0, 0xBDD($s0)
    addiu $v1, $v1, 0x6
    sll $v0, $a0, 4
    addu $v0, $v0, $a0
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    lui $at, %hi(use_odds+0x1)
    addu $at, $at, $v0
    lbu $v0, %lo(use_odds+0x1)($at)
    jal RandomNext
     sh $v0, 0xB78($s0)
    lbu $a0, 0xBDD($s0)
    sll $v1, $a0, 4
    addu $v1, $v1, $a0
    sll $v1, $v1, 2
    lui $at, %hi(use_odds+0x2)
    addu $at, $at, $v1
    lbu $v1, %lo(use_odds+0x2)($at)
    andi $v0, $v0, 0xFF
    mult $v0, $v1
    mflo $v0
    lui $v1, 0x8080                      # 0x80808081
    ori $v1, $v1, 0x8081
    mult $v0, $v1
    lbu $a1, 0xBD4($s0)
    lhu $a0, 0xB78($s0)
    addiu $a1, $a1, -0x1
    mfhi $a2
    addu $v1, $a2, $v0
    sra $v1, $v1, 7
    sra $v0, $v0, 31
    subu $v1, $v1, $v0
    subu $a0, $a0, $v1
    sltiu $v0, $a1, 0xA
    beq $v0, $zero, 12f
     sh $a0, 0xB78($s0)
    sll $v0, $a1, 2
    lui $at, %hi(ItemWantsToUse_table)
    addu $at, $at, $v0
    lw $v0, %lo(ItemWantsToUse_table)($at)
    jr $v0
     nop
3:
    lbu $v0, 0x64($s1)
    lw $a0, 0x10($s1)
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v0, $v0, $a0
    lw $v0, 0xB84($v0)
    andi $v0, $v0, 0x100
    bne $v0, $zero, 13f
     addu $v0, $zero, $zero
    j 6f
     nop
4:
    lbu $v0, 0xBDE($s0)
    beq $v0, $zero, 6f
     nop
    jal RandomNext
     nop
    lbu $a0, 0xBD4($s0)
    lbu $a1, 0xBDD($s0)
    addiu $a0, $a0, 0x6
    sll $v1, $a1, 4
    addu $v1, $v1, $a1
    addu $v1, $v1, $a0
    sll $v1, $v1, 2
    lui $at, %hi(use_odds+0x2)
    addu $at, $at, $v1
    lbu $v1, %lo(use_odds+0x2)($at)
    j 7f
     andi $v0, $v0, 0xFF
5:
    lbu $v0, 0xBC4($s0)
    sltiu $v0, $v0, 0x3
    beq $v0, $zero, 13f
     addu $v0, $zero, $zero
6:
    jal RandomNext
     nop
    lbu $a0, 0xBD4($s0)
    lbu $a1, 0xBDD($s0)
    addiu $a0, $a0, 0x6
    sll $v1, $a1, 4
    addu $v1, $v1, $a1
    addu $v1, $v1, $a0
    sll $v1, $v1, 2
    lui $at, %hi(use_odds)
    addu $at, $at, $v1
    lbu $v1, %lo(use_odds)($at)
    andi $v0, $v0, 0xFF
7:
    sltu $v0, $v0, $v1
8:
    beq $v0, $zero, 12f
     li $v0, 0x1
    j 13f
     nop
9:
    j 11f
     addiu $v0, $v1, -0x1
10:
    li $v0, 0x100
11:
    sh $v0, 0xB78($s0)
12:
    addu $v0, $zero, $zero
13:
    lw $ra, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28
.section .rodata.ItemWantsToUse_table, "a", @progbits
ItemWantsToUse_table:
    .word 3b
    .word 3b
    .word 3b
    .word 6b
    .word 6b
    .word 4b
    .word 5b
    .word 6b
    .word 6b
    .word 6b
