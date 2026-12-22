# The screen with the three saved games: reading them from the cartridge, choosing
# one to play or to save over, and the windows that ask first.

.set noreorder
.set noat
.set nomacro

# @routine 8001C920 SaveSlotsInit
# WHAT IT DOES: Opens the screen of the three saved games.
# HOW: Sets up its memory, files, views and tasks and asks the cartridge's memory up to three times whether it is there. The mark in the save data in use tells whether a game is being played already, which is then to be saved; its own panel shows it.
# Entry: nothing. Exit: nothing.
.section .text.SaveSlotsInit, "ax", @progbits
.globl SaveSlotsInit
SaveSlotsInit:
    addiu $sp, $sp, -0x38
    li $a0, 0xAE0
    sw $ra, 0x34($sp)
    sw $s4, 0x30($sp)
    sw $s3, 0x2C($sp)
    sw $s2, 0x28($sp)
    sw $s1, 0x24($sp)
    jal SceneGetMemory
     sw $s0, 0x20($sp)
    li $a0, 0x14
    li $a1, 0x14
    li $a2, 0x14
    addu $a3, $zero, $zero
    addu $s2, $v0, $zero
    sw $zero, 0x10($sp)
    sw $zero, 0x14($sp)
    sw $zero, 0x18($sp)
    jal SceneMakeTasks
     sw $zero, 0x1C($sp)
    addu $a0, $s2, $zero
    jal BytesClear
     li $a1, 0xAE0
    lui $a0, 0x46                        # 0x00460000
    addiu $a0, $a0, -0x6CF0
    lui $a1, 0x46                        # 0x00460000
    addiu $a1, $a1, -0x6200
    li $a2, 0x2278
    li $v0, 0x28
    sh $v0, 0xAC6($s2)
    li $v0, 0x3
    sb $v0, 0xAC8($s2)
    li $v0, -0x140
    sh $v0, 0xABC($s2)
    li $v0, -0x58
    sh $v0, 0xABE($s2)
    li $v0, -0xE0
    sh $zero, 0xAC4($s2)
    sb $zero, 0xACC($s2)
    sh $v0, 0xAC0($s2)
    sb $zero, 0xAD2($s2)
    sb $zero, 0xAD4($s2)
    sb $zero, 0xAD3($s2)
    sb $zero, 0xAD5($s2)
    jal LoadPacked
     sb $zero, 0xAD6($s2)
    li $a0, 0x1
    jal LettersLoad
     sw $v0, 0xAA8($s2)
    lui $a0, 0x3F                        # 0x003F0000
    addiu $a0, $a0, 0x6670
    lui $a1, 0x3F                        # 0x003F0000
    addiu $a1, $a1, 0x6950
    li $a2, 0x388
    jal LoadPacked
     sw $v0, 0xAB4($s2)
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, -0x5E30
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, -0x5280
    li $a2, 0x1B48
    jal LoadPacked
     sw $v0, 0xAB8($s2)
    lui $a0, 0x45                        # 0x00450000
    addiu $a0, $a0, 0x47D0
    lui $a1, 0x46                        # 0x00460000
    addiu $a1, $a1, -0x71D0
    ori $a2, $zero, 0x9488
    jal LoadPacked
     sw $v0, 0xAAC($s2)
    addu $a0, $s2, $zero
    li $a1, 0x8
    li $a2, 0xA
    li $a3, 0x1
    jal MenuViewFullScreen
     sw $v0, 0xAB0($s2)
    addu $s1, $zero, $zero
    lui $s4, 0xFFD0                      # 0xFFD00000
    li $s3, 0x1D8
1:
    sw $zero, 0x10($sp)
    addu $s0, $s2, $s3
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    addiu $a2, $s1, 0x9
    andi $a2, $a2, 0xFFFF
    jal ViewAdd
     li $a3, 0x5
    addu $a0, $s0, $zero
    addiu $a1, $s1, 0xA
    jal ViewSetGroup
     andi $a1, $a1, 0xFFFF
    andi $v0, $s1, 0x1
    beq $v0, $zero, 2f
     nop
    lh $v0, 0xABC($s2)
    j 3f
     subu $v0, $zero, $v0
2:
    lhu $v0, 0xABC($s2)
3:
    addu $s0, $s2, $s3
    addu $a0, $s0, $zero
    sll $a1, $v0, 16
    sra $a1, $a1, 16
    sra $a2, $s4, 16
    li $a3, -0xA0
    li $v0, -0x18
    sw $v0, 0x10($sp)
    li $v0, 0xA0
    sw $v0, 0x14($sp)
    li $v0, 0x18
    jal ViewSetPlace
     sw $v0, 0x18($sp)
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    jal ViewFade
     addu $a2, $zero, $zero
    addu $a0, $zero, $zero
    addu $a1, $zero, $zero
    jal ViewFade
     addu $a2, $zero, $zero
    lui $v0, 0x38                        # 0x00380000
    addu $s4, $s4, $v0
    addu $v0, $s2, $s1
    addiu $s1, $s1, 0x1
    sb $zero, 0xACE($v0)
    slti $v0, $s1, 0x3
    bne $v0, $zero, 1b
     addiu $s3, $s3, 0x1D8
    addu $s1, $zero, $zero
    li $s0, -0x1
    li $s4, 0x1
    li $s3, 0x2
4:
    jal EepromLookAsk
     nop
5:
    jal EepromLookAnswer
     nop
    beq $v0, $s0, 5b
     nop
    beql $v0, $s4, 6f
     sb $zero, 0xACD($s2)
    beql $v0, $s3, 10f
     li $v0, 0x63
    beq $v0, $zero, 9f
     addiu $s1, $s1, 0x1
    lbu $v0, 0xACD($s2)
    addiu $v0, $v0, 0x1
    sb $v0, 0xACD($s2)
    slti $v0, $s1, 0x3
    bne $v0, $zero, 4b
     nop
6:
    addu $s1, $zero, $zero
7:
    lui $a0, %hi(SlotLabelInit)
    addiu $a0, $a0, %lo(SlotLabelInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
    sb $s1, 0xD0($v0)
    lbu $v0, 0xACD($s2)
    beql $v0, $zero, 8f
     addiu $s1, $s1, 0x1
    lui $a0, %hi(SlotEmptyInit)
    addiu $a0, $a0, %lo(SlotEmptyInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5B
    sb $s1, 0x1C($v0)
    addiu $s1, $s1, 0x1
8:
    slti $v0, $s1, 0x3
    bne $v0, $zero, 7b
     nop
    lbu $v0, 0xACD($s2)
    beq $v0, $zero, 12f
     addu $a1, $zero, $zero
    j 13f
     sh $zero, 0xAC6($s2)
9:
    li $v0, 0x63
10:
    j 6b
     sb $v0, 0xACD($s2)
11:
    li $v0, 0x1
    j 15f
     sb $v0, 0xAC9($s2)
12:
    lui $a0, %hi(SlotPointerInit)
    addiu $a0, $a0, %lo(SlotPointerInit)
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5B
13:
    addu $s1, $zero, $zero
    sb $zero, 0xAC9($s2)
    lui $v1, %hi(saved_game)
    lw $v1, %lo(saved_game)($v1)
14:
    lbu $v0, 0x0($v1)
    bne $v0, $zero, 11b
     addiu $s1, $s1, 0x1
    slti $v0, $s1, 0x8
    bne $v0, $zero, 14b
     addiu $v1, $v1, 0x1
15:
    lui $a0, %hi(SlotMoneyInit)
    addiu $a0, $a0, %lo(SlotMoneyInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5B
    lui $a0, %hi(SlotWaitPictureInit)
    addiu $a0, $a0, %lo(SlotWaitPictureInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5B
    lui $a0, %hi(SlotQuestionInit)
    addiu $a0, $a0, %lo(SlotQuestionInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5B
    lbu $v1, 0xAC9($s2)
    li $v0, 0x1
    bne $v1, $v0, 16f
     addu $a1, $zero, $zero
    lui $a0, %hi(SlotLabelInit)
    addiu $a0, $a0, %lo(SlotLabelInit)
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
    addiu $s0, $s2, 0x760
    addu $a0, $s0, $zero
    addu $a1, $zero, $zero
    li $a2, 0xC
    li $a3, 0x6
    li $v1, 0x3
    sb $v1, 0xD0($v0)
    sb $zero, 0xAD1($s2)
    jal ViewAdd
     sw $zero, 0x10($sp)
    addu $a0, $s0, $zero
    jal ViewSetGroup
     li $a1, 0xD
    addu $a0, $s0, $zero
    li $a1, -0x140
    li $a2, -0x30
    li $a3, -0xA0
    li $v0, -0x18
    sw $v0, 0x10($sp)
    li $v0, 0xA0
    sw $v0, 0x14($sp)
    li $v0, 0x18
    jal ViewSetPlace
     sw $v0, 0x18($sp)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lui $v1, %hi(saved_game)
    lw $v1, %lo(saved_game)($v1)
    lw $v0, 0x0($v0)
    lui $a0, %hi(SaveSlotsMarkCurrent)
    addiu $a0, $a0, %lo(SaveSlotsMarkCurrent)
    j 17f
     sw $v0, 0xC($v1)
16:
    lui $a0, %hi(SaveSlotsUpdate)
    addiu $a0, $a0, %lo(SaveSlotsUpdate)
17:
    jal SceneSetStep
     nop
    jal TaskRoom
     addu $a0, $zero, $zero
    lw $ra, 0x34($sp)
    lw $s4, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 8001CD58 SaveSlotsMarkCurrent
# WHAT IT DOES: Puts the mark on the slot of the game being played.
# HOW: Runs for one frame before the screen itself does.
# Entry: nothing. Exit: nothing.
.section .text.SaveSlotsMarkCurrent, "ax", @progbits
.globl SaveSlotsMarkCurrent
SaveSlotsMarkCurrent:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneMemory
     nop
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lbu $v1, 0x1E($v1)
    lui $a0, %hi(SaveSlotsUpdate)
    addiu $a0, $a0, %lo(SaveSlotsUpdate)
    jal SceneSetStep
     sb $v1, 0xAC8($v0)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001CD90 SaveSlotsUpdate
# WHAT IT DOES: Runs the screen of the saved games.
# HOW: By state: the three slots are read one after the other, the panels slide in, a slot is chosen, and then it is loaded, or the game being played is written into it while its panel moves there. The windows are drawn by a task that reads window and choice; when one shuts, what was chosen in it decides where to go on. When the cartridge did not answer, the window leads to state 54, which nothing here handles, so the screen stays as it is.
# Entry: nothing. Exit: nothing.
# @table 8009E0E0 SaveSlotsUpdate_table
.section .text.SaveSlotsUpdate, "ax", @progbits
.globl SaveSlotsUpdate
SaveSlotsUpdate:
    addiu $sp, $sp, -0x40
    sw $ra, 0x3C($sp)
    sw $s6, 0x38($sp)
    sw $s5, 0x34($sp)
    sw $s4, 0x30($sp)
    sw $s3, 0x2C($sp)
    sw $s2, 0x28($sp)
    sw $s1, 0x24($sp)
    jal SceneMemory
     sw $s0, 0x20($sp)
    addu $s1, $v0, $zero
    lhu $v1, 0xAC6($s1)
    sltiu $v0, $v1, 0x3D
    beq $v0, $zero, 105f
     sll $v0, $v1, 2
    lui $at, %hi(SaveSlotsUpdate_table)
    addu $at, $at, $v0
    lw $v0, %lo(SaveSlotsUpdate_table)($at)
    jr $v0
     nop
1:
    lhu $v0, 0xAC4($s1)
    andi $a0, $v0, 0xFF
    andi $v0, $v0, 0xFFFF
    sll $a1, $v0, 1
    addu $a1, $a1, $v0
    sll $a1, $a1, 3
    subu $a1, $a1, $v0
    sll $a1, $a1, 2
    addiu $a1, $a1, 0x938
    jal EepromReadAsk
     addu $a1, $s1, $a1
    j 103f
     li $v0, 0x29
2:
    jal EepromReadAnswer
     nop
    addu $a1, $v0, $zero
    li $v0, -0x1
    beq $a1, $v0, 104f
     nop
    jal SaveSlotsCheckRead
     lhu $a0, 0xAC4($s1)
    lbu $v0, 0xACD($s1)
    bne $v0, $zero, 6f
     nop
    lhu $a2, 0xAC4($s1)
    addu $v0, $a2, $s1
    lbu $v0, 0xACE($v0)
    beq $v0, $zero, 3f
     addu $s2, $zero, $zero
    lui $a0, %hi(SlotMarksInit)
    addiu $a0, $a0, %lo(SlotMarksInit)
    li $a1, 0x2
    andi $a2, $a2, 0xFF
    jal TaskStart
     li $a3, 0x5B
    addu $s0, $v0, $zero
    lui $a0, %hi(SlotNumbersInit)
    addiu $a0, $a0, %lo(SlotNumbersInit)
    lbu $a2, 0xAC5($s1)
    li $a1, 0x2
    jal TaskStart
     li $a3, 0x5B
    j 4f
     addu $s2, $v0, $zero
3:
    lui $a0, %hi(SlotEmptyInit)
    addiu $a0, $a0, %lo(SlotEmptyInit)
    li $a1, 0x2
    andi $a2, $a2, 0xFF
    jal TaskStart
     li $a3, 0x5B
    addu $s0, $v0, $zero
4:
    beq $s0, $zero, 5f
     nop
    lhu $v0, 0xAC4($s1)
    sb $v0, 0x1C($s0)
5:
    beq $s2, $zero, 6f
     nop
    lhu $v0, 0xAC4($s1)
    sb $v0, 0xF0($s2)
6:
    lhu $v0, 0xAC4($s1)
    li $v1, 0x3
    addiu $v0, $v0, 0x1
    sh $v0, 0xAC4($s1)
    andi $v0, $v0, 0xFFFF
    bne $v0, $v1, 103f
     li $v0, 0x28
    sh $zero, 0xAC4($s1)
    j 104f
     sh $zero, 0xAC6($s1)
7:
    lhu $v0, 0xABC($s1)
    addiu $v0, $v0, 0x20
    sh $v0, 0xABC($s1)
    sll $v0, $v0, 16
    bne $v0, $zero, 14f
     addu $s0, $zero, $zero
    lbu $v0, 0xACD($s1)
    sltiu $v0, $v0, 0x62
    bne $v0, $zero, 9f
     nop
    lbu $v0, 0xAC9($s1)
    bne $v0, $zero, 9f
     li $v1, 0x32
    lbu $v0, 0xACD($s1)
    sh $v1, 0xAC6($s1)
    li $v1, 0x62
    bne $v0, $v1, 8f
     li $v0, 0x8
    li $v0, 0x9
    j 13f
     sb $v0, 0xAD5($s1)
8:
    j 13f
     sb $v0, 0xAD5($s1)
9:
    lbu $v1, 0xAC9($s1)
    li $v0, 0x32
    bne $v1, $zero, 10f
     sh $v0, 0xAC6($s1)
    lbu $v0, 0xACC($s1)
    sb $zero, 0xACB($s1)
    beq $v0, $zero, 12f
     sb $zero, 0xAD5($s1)
    li $v0, 0x1
    j 13f
     sb $v0, 0xAD6($s1)
10:
    li $v0, 0x9
    sb $v0, 0xACB($s1)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x25($v0)
    bne $v0, $zero, 11f
     li $v0, 0x2
    li $v0, 0x1
11:
    sb $v0, 0xAD5($s1)
12:
    sb $zero, 0xAD6($s1)
13:
    lui $a0, %hi(SlotTitleInit)
    addiu $a0, $a0, %lo(SlotTitleInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x59
    addu $s0, $zero, $zero
14:
    li $s6, -0x18
    li $s5, 0xA0
    li $s4, 0x18
    lui $s3, 0xFFD0                      # 0xFFD00000
    li $s2, 0x1D8
15:
    andi $v0, $s0, 0x1
    beq $v0, $zero, 16f
     nop
    lh $v0, 0xABC($s1)
    j 17f
     subu $v0, $zero, $v0
16:
    lhu $v0, 0xABC($s1)
17:
    addu $a0, $s1, $s2
    sll $a1, $v0, 16
    sra $a1, $a1, 16
    sra $a2, $s3, 16
    li $a3, -0xA0
    sw $s6, 0x10($sp)
    sw $s5, 0x14($sp)
    jal ViewSetPlace
     sw $s4, 0x18($sp)
    lui $v0, 0x38                        # 0x00380000
    addu $s3, $s3, $v0
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x3
    bne $v0, $zero, 15b
     addiu $s2, $s2, 0x1D8
    j 104f
     nop
18:
    lbu $s0, 0xAC8($s1)
    lui $v1, %hi(pads_pressed)
    lw $v1, %lo(pads_pressed)($v1)
    lui $v0, 0x1                         # 0x00010800
    ori $v0, $v0, 0x800
    and $v0, $v1, $v0
    beql $v0, $zero, 19f
     lui $v0, 0x2                         # 0x00020000
    beq $s0, $zero, 27f
     addiu $v0, $s0, -0x1
    j 27f
     sb $v0, 0xAC8($s1)
19:
    ori $v0, $v0, 0x400
    and $v0, $v1, $v0
    beq $v0, $zero, 20f
     sltiu $v0, $s0, 0x2
    beq $v0, $zero, 27f
     addiu $v0, $s0, 0x1
    j 27f
     sb $v0, 0xAC8($s1)
20:
    andi $v0, $v1, 0x8000
    beq $v0, $zero, 23f
     andi $v0, $v1, 0x4000
    jal SoundOnceFullLowEcho
     li $a0, 0x2C
    lbu $v0, 0xAC9($s1)
    bne $v0, $zero, 22f
     li $v0, 0x2
    lbu $v0, 0xAC8($s1)
    addu $v0, $s1, $v0
    lbu $v1, 0xACE($v0)
    li $v0, 0x1
    beq $v1, $v0, 21f
     li $v0, 0x63
    sb $v0, 0xAD6($s1)
    li $v0, 0x2
    sb $v0, 0xACB($s1)
    j 26f
     li $v0, 0x3C
21:
    li $v0, 0x2
22:
    sh $v0, 0xAC6($s1)
    j 27f
     sh $zero, 0xAC4($s1)
23:
    beq $v0, $zero, 27f
     nop
    jal SoundOnceFullLowEcho
     li $a0, 0x2E
    lbu $v0, 0xAC9($s1)
    bne $v0, $zero, 24f
     li $v0, 0x9
    li $v0, 0x32
    sh $v0, 0xAC6($s1)
    li $v0, 0x1
    sb $zero, 0xAD5($s1)
    sb $v0, 0xAD6($s1)
    j 27f
     sb $zero, 0xACB($s1)
24:
    sb $v0, 0xACB($s1)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x25($v0)
    bne $v0, $zero, 25f
     li $v0, 0x2
    li $v0, 0x1
25:
    sb $v0, 0xAD5($s1)
    li $v0, 0x32
26:
    sh $v0, 0xAC6($s1)
27:
    lbu $v0, 0xAC8($s1)
    beq $s0, $v0, 104f
     nop
    j 76f
     nop
28:
    lhu $v0, 0xAC4($s1)
    li $v1, 0x11
    addiu $v0, $v0, 0x1
    sh $v0, 0xAC4($s1)
    andi $v0, $v0, 0xFFFF
    bne $v0, $v1, 104f
     nop
    lbu $v1, 0xAC8($s1)
    sh $zero, 0xAC4($s1)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 3
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $s1, $v0
    lbu $v1, 0x953($v0)
    li $v0, 0x1
    bne $v1, $v0, 29f
     nop
    lbu $v0, 0xAC9($s1)
    bne $v0, $zero, 103f
     li $v0, 0x3
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x4($v0)
    bne $v0, $zero, 29f
     li $v0, 0x32
    sh $v0, 0xAC6($s1)
    li $v0, 0xA
    sb $v0, 0xAD5($s1)
    li $v0, 0xB
    sb $v0, 0xACB($s1)
    j 104f
     sb $zero, 0xAD6($s1)
29:
    lbu $v0, 0xAC9($s1)
    beql $v0, $zero, 30f
     sb $zero, 0xAD5($s1)
30:
    j 103f
     li $v0, 0x3
31:
    lui $v1, %hi(pads_pressed)
    lw $v1, %lo(pads_pressed)($v1)
    andi $v0, $v1, 0x8000
    beq $v0, $zero, 41f
     andi $v0, $v1, 0x4000
    jal SoundOnceFullLowEcho
     li $a0, 0x2C
    lbu $v0, 0xAC9($s1)
    bne $v0, $zero, 32f
     addiu $a0, $s1, 0xA4C
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lbu $v0, 0xAC8($s1)
    sb $v0, 0x1E($v1)
    li $v0, 0x1
    sb $v0, 0xACB($s1)
    lui $a0, %hi(saved_game)
    lw $a0, %lo(saved_game)($a0)
    lbu $v1, 0xAC8($s1)
    li $a2, 0x5C
    li $v0, 0x5
    sh $v0, 0xAC6($s1)
    sll $a1, $v1, 1
    addu $a1, $a1, $v1
    sll $a1, $a1, 3
    subu $a1, $a1, $v1
    sll $a1, $a1, 2
    addu $a1, $a1, $s1
    jal memcpy
     addiu $a1, $a1, 0x938
    lbu $v1, 0xAC8($s1)
    lui $a0, %hi(session)
    lw $a0, %lo(session)($a0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 3
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $s1, $v0
    lw $v0, 0x944($v0)
    j 104f
     sw $v0, 0x0($a0)
32:
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lbu $v0, 0xAC8($s1)
    sb $v0, 0x1E($v1)
    lbu $v1, 0xAC8($s1)
    li $a2, 0x5C
    li $v0, 0x18
    sh $v0, 0xAC6($s1)
    li $v0, 0x3
    sb $v0, 0xAD8($s1)
    lbu $v0, 0xAC8($s1)
    addu $v1, $s1, $v1
    lbu $v1, 0xACE($v1)
    sll $a1, $v0, 1
    addu $a1, $a1, $v0
    sll $a1, $a1, 3
    subu $a1, $a1, $v0
    sll $a1, $a1, 2
    addu $a1, $a1, $s1
    addiu $a1, $a1, 0x938
    jal memcpy
     sb $v1, 0xAD1($s1)
    lbu $v0, 0xAC8($s1)
    lui $a1, %hi(saved_game)
    lw $a1, %lo(saved_game)($a1)
    li $a2, 0x5C
    sll $a0, $v0, 1
    addu $a0, $a0, $v0
    sll $a0, $a0, 3
    subu $a0, $a0, $v0
    sll $a0, $a0, 2
    addu $a0, $a0, $s1
    jal memcpy
     addiu $a0, $a0, 0x938
    lbu $v0, 0xAC8($s1)
    lbu $v1, 0xAC8($s1)
    addiu $v0, $v0, 0x1
    addu $v1, $s1, $v1
    sb $v0, 0xAD2($s1)
    lbu $v0, 0xACE($v1)
    bne $v0, $zero, 33f
     li $v0, 0x1
    sb $v0, 0xACE($v1)
    lbu $v0, 0xACC($s1)
    addiu $v0, $v0, 0x1
    j 34f
     sb $v0, 0xACC($s1)
33:
    sb $v0, 0xAD1($s1)
34:
    lbu $a0, 0xAC8($s1)
    jal EepromSaveAsk
     addu $s2, $zero, $zero
    lbu $v0, 0xAD1($s1)
    sb $zero, 0xACD($s1)
    beq $v0, $zero, 35f
     sb $zero, 0xACA($s1)
    lui $a0, %hi(SlotMarksInit)
    addiu $a0, $a0, %lo(SlotMarksInit)
    li $a1, 0x1
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
    addu $s0, $v0, $zero
    lui $a0, %hi(SlotNumbersInit)
    addiu $a0, $a0, %lo(SlotNumbersInit)
    li $a1, 0x1
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
    j 36f
     addu $s2, $v0, $zero
35:
    lui $a0, %hi(SlotEmptyInit)
    addiu $a0, $a0, %lo(SlotEmptyInit)
    li $a1, 0x1
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
    addu $s0, $v0, $zero
36:
    beq $s0, $zero, 37f
     li $v0, 0x3
    sb $v0, 0x1C($s0)
37:
    beq $s2, $zero, 38f
     li $v0, 0x3
    sb $v0, 0xF0($s2)
38:
    addu $s0, $zero, $zero
39:
    jal TaskRoom
     addu $a0, $zero, $zero
    lui $a0, %hi(SlotSparksInit)
    addiu $a0, $a0, %lo(SlotSparksInit)
    li $a1, 0x1
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x59
    bnel $v0, $zero, 40f
     sb $s0, 0x48($v0)
40:
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x2
    bne $v0, $zero, 39b
     addu $a1, $zero, $zero
    addiu $s0, $s1, 0x760
    addu $a0, $s0, $zero
    lbu $v1, 0xAC8($s1)
    li $v0, 0x78
    sh $v0, 0xABC($s1)
    li $v0, -0x18
    sw $v0, 0x10($sp)
    lh $t0, 0xABC($s1)
    li $a3, -0x78
    li $v0, 0x18
    sw $v0, 0x18($sp)
    sll $a2, $v1, 3
    subu $a2, $a2, $v1
    sll $a2, $a2, 3
    addiu $a2, $a2, -0x30
    sll $a2, $a2, 16
    sra $a2, $a2, 16
    jal ViewSetPlace
     sw $t0, 0x14($sp)
    jal ViewKeepColour
     addu $a0, $s0, $zero
    j 104f
     nop
41:
    beq $v0, $zero, 104f
     nop
    jal SoundOnceFullLowEcho
     li $a0, 0x2E
    lbu $v1, 0xAD5($s1)
    li $v0, 0xA
    bne $v1, $v0, 103f
     li $v0, 0x1
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    sb $zero, 0x24($v0)
    li $v0, 0x32
    sh $v0, 0xAC6($s1)
    li $v0, 0xB
    j 104f
     sb $v0, 0xACB($s1)
42:
    lui $a0, %hi(SlotPakWindowInit)
    addiu $a0, $a0, %lo(SlotPakWindowInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
    j 103f
     li $v0, 0x6
43:
    lhu $v0, 0xAC0($s1)
    addiu $v0, $v0, 0x1E
    sh $v0, 0xAC0($s1)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    slti $v0, $v0, -0x28
    bne $v0, $zero, 104f
     li $v0, -0x28
    sh $v0, 0xAC0($s1)
    sh $v0, 0xAC2($s1)
    j 78f
     li $v0, 0x7
44:
    lhu $v0, 0xAC4($s1)
    li $v1, 0x5
    addiu $v0, $v0, 0x1
    sh $v0, 0xAC4($s1)
    andi $v0, $v0, 0xFFFF
    bne $v0, $v1, 104f
     li $v0, 0x8
    j 103f
     sh $zero, 0xAC4($s1)
45:
    jal SaveSlotsShakePanel
     nop
    lui $v0, %hi(pads_pressed)
    lw $v0, %lo(pads_pressed)($v0)
    andi $v0, $v0, 0x8000
    beq $v0, $zero, 104f
     nop
    jal SoundOnceFullLowEcho
     li $a0, 0x2C
    lhu $v1, 0xAC2($s1)
    li $v0, 0x9
    sh $v0, 0xAC6($s1)
    sh $zero, 0xAC4($s1)
    j 104f
     sh $v1, 0xAC0($s1)
46:
    lhu $v0, 0xAC4($s1)
    li $v1, 0x10
    addiu $v0, $v0, 0x1
    sh $v0, 0xAC4($s1)
    andi $v0, $v0, 0xFFFF
    bne $v0, $v1, 104f
     li $v0, 0xA
    lhu $v1, 0xAC6($s1)
    bne $v1, $v0, 47f
     sh $zero, 0xAC4($s1)
    li $v0, 0x1
    sh $v0, 0xAC4($s1)
    j 103f
     li $v0, 0xC
47:
    j 103f
     li $v0, 0xB
48:
    jal SaveSlotsShakePanel
     nop
    lui $v0, %hi(pads_pressed)
    lw $v0, %lo(pads_pressed)($v0)
    andi $v0, $v0, 0x8000
    beq $v0, $zero, 104f
     nop
    lhu $v0, 0xAC2($s1)
    li $a0, 0x2D
    sh $zero, 0xAC4($s1)
    jal SoundOnceFullLowEcho
     sh $v0, 0xAC0($s1)
    j 103f
     li $v0, 0xA
49:
    lui $v1, %hi(pads_pressed)
    lw $v1, %lo(pads_pressed)($v1)
    andi $v0, $v1, 0x9000
    beq $v0, $zero, 50f
     andi $v0, $v1, 0x4000
    jal SoundOnceFullLowEcho
     li $a0, 0x2C
    li $v0, 0x5
    j 87f
     sh $v0, 0xAC6($s1)
50:
    beq $v0, $zero, 104f
     nop
    jal SoundOnceFullLowEcho
     li $a0, 0x2E
    lbu $v1, 0xAD6($s1)
    li $v0, 0x63
    beq $v1, $v0, 92f
     li $v0, 0x32
    lbu $v1, 0xAD7($s1)
    sh $v0, 0xAC6($s1)
    sb $zero, 0xACB($s1)
    j 104f
     sb $v1, 0xAC8($s1)
51:
    lbu $a0, 0xAC8($s1)
    jal EepromSaveAsk
     nop
    jal SaveSlotsShutPanel
     nop
    j 103f
     li $v0, 0x15
52:
    lbu $v0, 0xAD8($s1)
    addiu $v0, $v0, -0x1
    sb $v0, 0xAD8($s1)
    andi $v0, $v0, 0xFF
    bne $v0, $zero, 104f
     nop
    jal SoundOnceFullLowEcho
     li $a0, 0xB
    lbu $a1, 0xAC8($s1)
    li $a0, 0x2
    li $v0, 0x15
    jal TaskEndKindId
     sh $v0, 0xAC6($s1)
    lui $a0, %hi(SlotMarksInit)
    addiu $a0, $a0, %lo(SlotMarksInit)
    lbu $a2, 0xAC8($s1)
    li $a1, 0x2
    jal TaskStart
     li $a3, 0x5B
    addu $s0, $v0, $zero
    lui $a0, %hi(SlotNumbersInit)
    addiu $a0, $a0, %lo(SlotNumbersInit)
    lbu $a2, 0xAC8($s1)
    li $a1, 0x2
    jal TaskStart
     li $a3, 0x5B
    beq $s0, $zero, 53f
     addu $s2, $v0, $zero
    lbu $v0, 0xAC8($s1)
    sb $v0, 0x1C($s0)
53:
    beq $s2, $zero, 54f
     addiu $a0, $s1, 0x760
    lbu $v0, 0xAC8($s1)
    sb $v0, 0xF0($s2)
54:
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal ViewClearColour
     addu $a3, $zero, $zero
    j 104f
     nop
55:
    lbu $v0, 0xACA($s1)
    bne $v0, $zero, 58f
     nop
    jal EepromSaveAnswer
     nop
    li $v1, -0x1
    beq $v0, $v1, 58f
     nop
    jal SaveSlotsVerifyWrite
     nop
    lhu $v0, 0xAC4($s1)
    beq $v0, $zero, 57f
     li $v0, 0x1
    lbu $v0, 0xACD($s1)
    addiu $v0, $v0, 0x1
    sb $v0, 0xACD($s1)
    andi $v0, $v0, 0xFF
    sltiu $v0, $v0, 0x3
    beq $v0, $zero, 56f
     li $v0, 0x14
    j 58f
     sh $v0, 0xAC6($s1)
56:
    li $v0, 0x2
    sb $zero, 0xACD($s1)
57:
    sb $v0, 0xACA($s1)
58:
    jal SaveSlotsShutPanel
     nop
    lh $v0, 0xABC($s1)
    bne $v0, $zero, 104f
     nop
    lbu $v0, 0xACA($s1)
    beq $v0, $zero, 104f
     li $v1, 0x32
    sh $v1, 0xAC6($s1)
    li $v1, 0x1
    bne $v0, $v1, 59f
     li $v0, 0xE
    li $v0, 0x8
    j 63f
     sb $v0, 0xACB($s1)
59:
    lbu $v1, 0xAC8($s1)
    lbu $a0, 0xAD1($s1)
    sb $v0, 0xACB($s1)
    addu $v1, $s1, $v1
    sb $a0, 0xACE($v1)
    lbu $v0, 0xAC8($s1)
    addiu $a1, $s1, 0xA4C
    li $a2, 0x5C
    sll $a0, $v0, 1
    addu $a0, $a0, $v0
    sll $a0, $a0, 3
    subu $a0, $a0, $v0
    sll $a0, $a0, 2
    addu $a0, $a0, $s1
    jal memcpy
     addiu $a0, $a0, 0x938
    lbu $a1, 0xAC8($s1)
    jal TaskEndKindId
     li $a0, 0x2
    lbu $a2, 0xAC8($s1)
    addu $v0, $s1, $a2
    lbu $v0, 0xACE($v0)
    beq $v0, $zero, 60f
     addu $s2, $zero, $zero
    lui $a0, %hi(SlotMarksInit)
    addiu $a0, $a0, %lo(SlotMarksInit)
    li $a1, 0x2
    jal TaskStart
     li $a3, 0x5B
    addu $s0, $v0, $zero
    lui $a0, %hi(SlotNumbersInit)
    addiu $a0, $a0, %lo(SlotNumbersInit)
    lbu $a2, 0xAC8($s1)
    li $a1, 0x2
    jal TaskStart
     li $a3, 0x5B
    j 61f
     addu $s2, $v0, $zero
60:
    lui $a0, %hi(SlotEmptyInit)
    addiu $a0, $a0, %lo(SlotEmptyInit)
    li $a1, 0x2
    jal TaskStart
     li $a3, 0x5B
    addu $s0, $v0, $zero
61:
    beq $s0, $zero, 62f
     nop
    lbu $v0, 0xAC8($s1)
    sb $v0, 0x1C($s0)
62:
    beq $s2, $zero, 63f
     nop
    lbu $v0, 0xAC8($s1)
    sb $v0, 0xF0($s2)
63:
    jal TaskEndKind
     li $a0, 0x1
    j 104f
     nop
64:
    lui $v0, %hi(pads_pressed)
    lw $v0, %lo(pads_pressed)($v0)
    andi $v0, $v0, 0x8000
    beq $v0, $zero, 104f
     nop
    jal SoundOnceFullLowEcho
     li $a0, 0x2C
    li $v0, 0x17
    sh $v0, 0xAC6($s1)
    li $v0, 0x7
    j 104f
     sb $v0, 0xACB($s1)
65:
    lui $v1, %hi(pads_pressed)
    lw $v1, %lo(pads_pressed)($v1)
    andi $v0, $v1, 0x8000
    beq $v0, $zero, 66f
     andi $v0, $v1, 0x4000
    jal SoundOnceFullLowEcho
     li $a0, 0x2D
    j 94f
     li $v0, 0xC
66:
    beq $v0, $zero, 104f
     nop
    jal SoundOnceFullLowEcho
     li $a0, 0x2E
    li $v0, 0x9
    sb $v0, 0xACB($s1)
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    li $v0, 0x32
    sh $v0, 0xAC6($s1)
    lbu $v0, 0x25($v1)
    bne $v0, $zero, 67f
     li $v0, 0x2
    li $v0, 0x1
67:
    sb $v0, 0xAD5($s1)
    lbu $v0, 0xAD7($s1)
    j 104f
     sb $v0, 0xAC8($s1)
68:
    lbu $v1, 0xAD5($s1)
    li $v0, 0xA
    bne $v1, $v0, 69f
     li $a0, 0x6
    lbu $v0, 0xAD3($s1)
    li $a0, 0x4
    j 70f
     addiu $v0, $v0, 0x3
69:
    lbu $v0, 0xAD3($s1)
    addiu $v0, $v0, 0x2
70:
    sb $v0, 0xAD3($s1)
    lbu $v0, 0xAD4($s1)
    addiu $v0, $v0, 0x1
    sb $v0, 0xAD4($s1)
    andi $v0, $v0, 0xFF
    bne $v0, $a0, 104f
     nop
    lbu $v1, 0xACD($s1)
    bne $v1, $zero, 71f
     li $v0, 0x63
    j 103f
     li $v0, 0x33
71:
    bne $v1, $v0, 103f
     li $v0, 0x35
    j 103f
     li $v0, 0x36
72:
    lbu $v1, 0xAD5($s1)
    lbu $s0, 0xAD6($s1)
    xori $v0, $v1, 0xA
    sltiu $v0, $v0, 0x1
    xori $v1, $v1, 0x2
    sltiu $v1, $v1, 0x1
    or $v0, $v0, $v1
    beq $v0, $zero, 73f
     li $a0, 0x2
    li $a0, 0x1
73:
    lui $v1, %hi(pads_pressed)
    lw $v1, %lo(pads_pressed)($v1)
    lui $v0, 0x1                         # 0x00010800
    ori $v0, $v0, 0x800
    and $v0, $v1, $v0
    beql $v0, $zero, 74f
     lui $v0, 0x2                         # 0x00020000
    beq $s0, $zero, 75f
     addiu $v0, $s0, -0x1
    j 75f
     sb $v0, 0xAD6($s1)
74:
    ori $v0, $v0, 0x400
    and $v0, $v1, $v0
    beq $v0, $zero, 75f
     nop
    beq $s0, $a0, 75f
     addiu $v0, $s0, 0x1
    sb $v0, 0xAD6($s1)
75:
    lbu $v0, 0xAD6($s1)
    beq $s0, $v0, 77f
     nop
76:
    jal SoundOnceFullLowEcho
     li $a0, 0x2B
    j 104f
     nop
77:
    lui $v1, %hi(pads_pressed)
    lw $v1, %lo(pads_pressed)($v1)
    andi $v0, $v1, 0x9000
    beq $v0, $zero, 79f
     andi $v0, $v1, 0x4000
    jal SoundOnceFullLowEcho
     li $a0, 0x2C
    li $v0, 0x34
78:
    sh $v0, 0xAC6($s1)
    j 104f
     sh $zero, 0xAC4($s1)
79:
    beq $v0, $zero, 104f
     nop
    jal SoundOnceFullLowEcho
     li $a0, 0x2E
    lbu $v1, 0xAD5($s1)
    li $v0, 0xA
    bne $v1, $v0, 80f
     li $v0, 0x1
    sh $v0, 0xAC6($s1)
    li $v0, 0xA
    sb $v0, 0xACB($s1)
    sb $zero, 0xAD4($s1)
    j 104f
     sb $zero, 0xAD3($s1)
80:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x25($v0)
    beq $v0, $zero, 81f
     li $v0, 0x7
    lbu $v1, 0xAC8($s1)
    sb $v0, 0xACB($s1)
    li $v0, 0x17
    sh $v0, 0xAC6($s1)
    li $v0, 0x63
    sb $v0, 0xAC8($s1)
    sb $zero, 0xAD4($s1)
    sb $zero, 0xAD3($s1)
    j 104f
     sb $v1, 0xAD7($s1)
81:
    lbu $v0, 0xAC9($s1)
    li $v1, 0xC
    sh $v1, 0xAC6($s1)
    li $v1, 0x63
    bne $v0, $zero, 82f
     sb $v1, 0xAC8($s1)
    j 104f
     sh $zero, 0xAC4($s1)
82:
    li $v0, 0x1
    j 104f
     sh $v0, 0xAC4($s1)
83:
    lhu $v0, 0xAC4($s1)
    li $v1, 0x11
    addiu $v0, $v0, 0x1
    sh $v0, 0xAC4($s1)
    andi $v0, $v0, 0xFFFF
    bne $v0, $v1, 104f
     li $v0, 0x37
    j 103f
     sh $zero, 0xAC4($s1)
84:
    lbu $v1, 0xAD5($s1)
    li $v0, 0xA
    bne $v1, $v0, 85f
     nop
    lbu $v0, 0xAD3($s1)
    j 86f
     addiu $v0, $v0, -0x3
85:
    lbu $v0, 0xAD3($s1)
    addiu $v0, $v0, -0x2
86:
    sb $v0, 0xAD3($s1)
    lbu $v0, 0xAD4($s1)
    addiu $v0, $v0, -0x1
    sb $v0, 0xAD4($s1)
    andi $v0, $v0, 0xFF
    bne $v0, $zero, 104f
     li $v0, 0x62
    lbu $v1, 0xACD($s1)
    bne $v1, $v0, 103f
     li $v0, 0x38
    li $v0, 0x5
    sh $v0, 0xAC6($s1)
    li $v0, 0x2
    sb $v0, 0xACB($s1)
87:
    li $v0, 0x4
    j 104f
     sb $v0, 0xAC8($s1)
88:
    lbu $v0, 0xAC9($s1)
    bne $v0, $zero, 95f
     li $v0, 0x2
    lbu $v1, 0xAD5($s1)
    li $v0, 0xA
    bne $v1, $v0, 90f
     li $v0, 0x3
    lbu $v1, 0xAD6($s1)
    bne $v1, $zero, 89f
     sh $v0, 0xAC6($s1)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    li $v1, 0x1
    sb $v1, 0x24($v0)
    li $v0, 0xC
    j 104f
     sb $v0, 0xACB($s1)
89:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    sb $zero, 0x24($v0)
    li $v0, 0xD
    j 104f
     sb $v0, 0xACB($s1)
90:
    lbu $v1, 0xAD6($s1)
    bne $v1, $zero, 91f
     li $v0, 0x1
    lbu $v1, 0xAC8($s1)
    li $v0, 0x3C
    sh $v0, 0xAC6($s1)
    li $v0, 0x2
    j 101f
     sb $v0, 0xACB($s1)
91:
    bne $v1, $v0, 94f
     li $v0, 0xC
    lbu $v0, 0xACC($s1)
    bne $v0, $zero, 93f
     li $v0, 0x1
    li $v0, 0x3C
    sh $v0, 0xAC6($s1)
    li $v0, 0x2
    j 104f
     sb $v0, 0xACB($s1)
92:
    li $v0, 0x1
93:
    sh $v0, 0xAC6($s1)
    li $v0, 0xA
    j 104f
     sb $v0, 0xACB($s1)
94:
    sh $v0, 0xAC6($s1)
    li $v0, 0x63
    sh $zero, 0xAC4($s1)
    j 104f
     sb $v0, 0xAC8($s1)
95:
    lbu $v1, 0xAD5($s1)
    bne $v1, $v0, 96f
     nop
    lbu $v0, 0xAD6($s1)
    beq $v0, $zero, 97f
     li $v0, 0x1
    j 100f
     nop
96:
    lbu $v1, 0xAD6($s1)
    bne $v1, $zero, 99f
     li $v0, 0x1
    lbu $v0, 0xACD($s1)
    bne $v0, $zero, 98f
     li $v0, 0x32
    li $v0, 0x1
97:
    sh $v0, 0xAC6($s1)
    li $v0, 0x6
    j 104f
     sb $v0, 0xACB($s1)
98:
    sh $v0, 0xAC6($s1)
    li $v0, 0x6
    j 104f
     sb $v0, 0xAD5($s1)
99:
    bne $v1, $v0, 100f
     nop
    jal SoundOnceFullLowEcho
     li $a0, 0x2D
    li $v0, 0xC
    sh $v0, 0xAC6($s1)
    li $v0, 0x1
    sh $v0, 0xAC4($s1)
    li $v0, 0x63
    j 104f
     sb $v0, 0xAC8($s1)
100:
    lbu $v1, 0xAC8($s1)
    li $v0, 0x7
    sb $v0, 0xACB($s1)
    li $v0, 0x17
    sh $v0, 0xAC6($s1)
101:
    li $v0, 0x63
    sb $v0, 0xAC8($s1)
    j 104f
     sb $v1, 0xAD7($s1)
102:
    lui $v0, %hi(pads_pressed)
    lw $v0, %lo(pads_pressed)($v0)
    andi $v0, $v0, 0x9000
    beq $v0, $zero, 104f
     nop
    jal SoundOnceFullLowEcho
     li $a0, 0x2C
    li $v0, 0x37
103:
    sh $v0, 0xAC6($s1)
104:
    lhu $v1, 0xAC6($s1)
105:
    li $v0, 0xC
    bne $v1, $v0, 106f
     addu $a0, $zero, $zero
    li $a1, 0xFF
    jal ViewFade
     li $a2, 0x10
    lui $a0, %hi(SaveSlotsClose)
    jal SceneSetStep
     addiu $a0, $a0, %lo(SaveSlotsClose)
106:
    lw $ra, 0x3C($sp)
    lw $s6, 0x38($sp)
    lw $s5, 0x34($sp)
    lw $s4, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x40
.section .rodata.SaveSlotsUpdate_table, "a", @progbits
SaveSlotsUpdate_table:
    .word 7b
    .word 18b
    .word 28b
    .word 31b
    .word 104b
    .word 42b
    .word 43b
    .word 44b
    .word 45b
    .word 46b
    .word 46b
    .word 48b
    .word 104b
    .word 104b
    .word 104b
    .word 104b
    .word 104b
    .word 104b
    .word 104b
    .word 104b
    .word 51b
    .word 55b
    .word 64b
    .word 65b
    .word 52b
    .word 104b
    .word 104b
    .word 104b
    .word 104b
    .word 104b
    .word 104b
    .word 104b
    .word 104b
    .word 104b
    .word 104b
    .word 104b
    .word 104b
    .word 104b
    .word 104b
    .word 104b
    .word 1b
    .word 2b
    .word 104b
    .word 104b
    .word 104b
    .word 104b
    .word 104b
    .word 104b
    .word 104b
    .word 104b
    .word 68b
    .word 72b
    .word 83b
    .word 102b
    .word 104b
    .word 84b
    .word 88b
    .word 104b
    .word 104b
    .word 104b
    .word 49b

# @routine 8001DD54 SaveSlotsClose
# WHAT IT DOES: Closes the screen once it is dark.
# HOW: Ends its views, gives its files back and, for a game just begun, puts the mark into the save data in use. The timer tells whether the player goes on or back.
# Entry: nothing. Exit: nothing.
.section .text.SaveSlotsClose, "ax", @progbits
.globl SaveSlotsClose
SaveSlotsClose:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    sw $s1, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $a0, $zero, $zero
    jal ViewFadeLeft
     addu $s2, $v0, $zero
    bne $v0, $zero, 7f
     nop
    jal ViewRemove
     addu $a0, $s2, $zero
    lw $a0, 0xAA8($s2)
    jal BlockFree
     nop
    lw $a0, 0xAAC($s2)
    jal BlockFree
     sw $v0, 0xAA8($s2)
    lw $a0, 0xAB0($s2)
    jal BlockFree
     sw $v0, 0xAAC($s2)
    lw $a0, 0xAB4($s2)
    jal BlockFree
     sw $v0, 0xAB0($s2)
    lw $a0, 0xAB8($s2)
    jal BlockFree
     sw $v0, 0xAB4($s2)
    lbu $v1, 0xAC9($s2)
    bne $v1, $zero, 3f
     sw $v0, 0xAB8($s2)
    addu $s0, $zero, $zero
    li $s1, 0x1D8
1:
    jal ViewRemove
     addu $a0, $s2, $s1
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x3
    bne $v0, $zero, 1b
     addiu $s1, $s1, 0x1D8
    addu $s0, $zero, $zero
2:
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    lui $v1, %hi(save_mark)
    addu $v1, $v1, $s0
    lbu $v1, %lo(save_mark)($v1)
    addu $v0, $v0, $s0
    addiu $s0, $s0, 0x1
    sb $v1, 0x0($v0)
    slti $v0, $s0, 0x8
    beq $v0, $zero, 5f
     nop
    j 2b
     nop
3:
    addu $s0, $zero, $zero
    li $s1, 0x1D8
4:
    jal ViewRemove
     addu $a0, $s2, $s1
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 4b
     addiu $s1, $s1, 0x1D8
5:
    lhu $v1, 0xAC4($s2)
    li $v0, 0x1
    lui $a0, %hi(SaveSlotsReturnBack)
    bne $v1, $v0, 6f
     addiu $a0, $a0, %lo(SaveSlotsReturnBack)
    lui $a0, %hi(SaveSlotsReturnOn)
    addiu $a0, $a0, %lo(SaveSlotsReturnOn)
6:
    jal SceneEnd
     nop
7:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8001DE84 SaveSlotsReturnOn
# WHAT IT DOES: Tells the scene that opened the screen to go on.
# HOW: Its result is 1.
# Entry: nothing. Exit: nothing.
.section .text.SaveSlotsReturnOn, "ax", @progbits
.globl SaveSlotsReturnOn
SaveSlotsReturnOn:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneSetResult
     li $a0, 0x1
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001DEA0 SaveSlotsReturnBack
# WHAT IT DOES: Tells the scene that opened the screen that the player went back.
# HOW: Its result is 0xFE.
# Entry: nothing. Exit: nothing.
.section .text.SaveSlotsReturnBack, "ax", @progbits
.globl SaveSlotsReturnBack
SaveSlotsReturnBack:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneSetResult
     li $a0, 0xFE
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001DEBC SaveSlotsShakePanel
# WHAT IT DOES: Shakes the panel that waits for the player, then lets it rest.
# HOW: Up and down by two pixels for 15 of every 25 frames.
# Entry: nothing. Exit: nothing.
.section .text.SaveSlotsShakePanel, "ax", @progbits
.globl SaveSlotsShakePanel
SaveSlotsShakePanel:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneMemory
     nop
    addu $a1, $v0, $zero
    lhu $v1, 0xAC4($a1)
    sltiu $v0, $v1, 0xF
    beq $v0, $zero, 3f
     andi $v0, $v1, 0x1
    beq $v0, $zero, 1f
     nop
    lhu $v0, 0xAC2($a1)
    j 2f
     addiu $v0, $v0, -0x2
1:
    lhu $v0, 0xAC2($a1)
    addiu $v0, $v0, 0x2
2:
    sh $v0, 0xAC0($a1)
    lhu $v1, 0xAC4($a1)
3:
    lui $v0, 0x51EB                      # 0x51EB851F
    ori $v0, $v0, 0x851F
    addiu $v1, $v1, 0x1
    andi $v1, $v1, 0xFFFF
    multu $v1, $v0
    mfhi $a2
    srl $a0, $a2, 3
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 3
    addu $v0, $v0, $a0
    subu $v1, $v1, $v0
    sh $v1, 0xAC4($a1)
    andi $v1, $v1, 0xFFFF
    li $v0, 0xF
    bne $v1, $v0, 4f
     nop
    lhu $v0, 0xAC2($a1)
    sh $v0, 0xAC0($a1)
4:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001DF5C SaveSlotsCheckRead
# WHAT IT DOES: Decides whether a slot that was read holds a good game.
# HOW: The mark must be there and the sum of the bytes must agree; one with values that had to be mended counts as empty. A slot that does not pass is read again, up to three times: the caller counts its number up, so it is counted down here.
# Entry: the slot, 0 when the reading went well. Exit: nothing.
.section .text.SaveSlotsCheckRead, "ax", @progbits
.globl SaveSlotsCheckRead
SaveSlotsCheckRead:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a1, $zero
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x1C($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    bne $s0, $zero, 7f
     addu $s1, $v0, $zero
    addu $a0, $zero, $zero
    andi $v1, $s2, 0xFFFF
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 3
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $a1, $s1, $v0
    addu $v0, $a1, $a0
1:
    lbu $v1, 0x938($v0)
    lui $v0, %hi(save_mark)
    addu $v0, $v0, $a0
    lbu $v0, %lo(save_mark)($v0)
    bne $v1, $v0, 4f
     nop
    addiu $a0, $a0, 0x1
    slti $v0, $a0, 0x8
    bne $v0, $zero, 1b
     addu $v0, $a1, $a0
2:
    li $v0, 0x8
    bne $a0, $v0, 8f
     li $t0, 0x58
    andi $v0, $s2, 0xFFFF
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v1, $v1, 3
    subu $v1, $v1, $v0
    sll $v1, $v1, 2
    addiu $v0, $v1, 0x938
    addu $a2, $s1, $v0
    addu $v1, $s1, $v1
    lw $a3, 0x940($v1)
    addu $a1, $zero, $zero
    addu $a0, $zero, $zero
    sw $zero, 0x940($v1)
3:
    lbu $v0, 0x0($a2)
    addiu $a0, $a0, 0x1
    addu $a1, $a1, $v0
    slt $v0, $a0, $t0
    bne $v0, $zero, 3b
     addiu $a2, $a2, 0x1
    beq $a1, $a3, 5f
     andi $s0, $s2, 0xFFFF
    j 7f
     nop
4:
    lbu $v0, 0xACD($s1)
    addiu $v0, $v0, 0x1
    j 2b
     sb $v0, 0xACD($s1)
5:
    sll $a0, $s0, 1
    addu $a0, $a0, $s0
    sll $a0, $a0, 3
    subu $a0, $a0, $s0
    sll $a0, $a0, 2
    addiu $a0, $a0, 0x938
    jal SaveDataMend
     addu $a0, $s1, $a0
    andi $v0, $v0, 0xFF
    bne $v0, $zero, 6f
     sb $zero, 0xACD($s1)
    lbu $v0, 0xACC($s1)
    addu $v1, $s1, $s0
    addiu $v0, $v0, 0x1
    sb $v0, 0xACC($s1)
    li $v0, 0x1
    sb $v0, 0xACE($v1)
    lbu $v0, 0xAC8($s1)
    sltiu $v0, $v0, 0x3
    beql $v0, $zero, 8f
     sb $s2, 0xAC8($s1)
    j 8f
     nop
6:
    addu $v0, $s1, $s0
    j 8f
     sb $zero, 0xACE($v0)
7:
    lbu $v0, 0xACD($s1)
    addiu $v0, $v0, 0x1
    sb $v0, 0xACD($s1)
8:
    lbu $v0, 0xACD($s1)
    beq $v0, $zero, 10f
     sltiu $v0, $v0, 0x3
    beq $v0, $zero, 9f
     andi $v0, $s2, 0xFFFF
    lhu $v0, 0xAC4($s1)
    addiu $v0, $v0, -0x1
    j 10f
     sh $v0, 0xAC4($s1)
9:
    addu $v0, $s1, $v0
    sb $zero, 0xACD($s1)
    sb $zero, 0xACE($v0)
10:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8001E104 SaveDataMend
# WHAT IT DOES: Mends a saved game whose values cannot be.
# HOW: Every value past its bounds is set back: money, the state of each course, the boards, the riders' equipment and four switches. The first course and the first boards must be there.
# Entry: the save data. Exit: 1 when anything had to be mended.
.section .text.SaveDataMend, "ax", @progbits
.globl SaveDataMend
SaveDataMend:
    lw $a1, 0xC($a0)
    lui $v1, 0x98                        # 0x0098967F
    ori $v1, $v1, 0x967F
    slt $v0, $v1, $a1
    beq $v0, $zero, 1f
     addu $a2, $zero, $zero
    j 2f
     sw $v1, 0xC($a0)
1:
    bgez $a1, 3f
     addu $v1, $zero, $zero
    sw $zero, 0xC($a0)
2:
    li $a2, 0x1
    addu $v1, $zero, $zero
3:
    addu $a1, $a0, $v1
4:
    lbu $v0, 0x10($a1)
    sltiu $v0, $v0, 0x6
    bne $v0, $zero, 5f
     nop
    sb $zero, 0x10($a1)
    li $a2, 0x1
5:
    lbu $v0, 0x20($a1)
    sltiu $v0, $v0, 0x6
    bne $v0, $zero, 6f
     addiu $v1, $v1, 0x1
    sb $zero, 0x20($a1)
    li $a2, 0x1
6:
    slti $v0, $v1, 0x10
    bne $v0, $zero, 4b
     addu $a1, $a0, $v1
    lbu $v0, 0x10($a0)
    bne $v0, $zero, 7f
     addu $v1, $zero, $zero
    li $v0, 0x5
    sb $v0, 0x10($a0)
    li $a2, 0x1
7:
    li $a3, 0x5
    addu $a1, $a0, $v1
8:
    lbu $v0, 0x20($a1)
    bne $v0, $zero, 9f
     nop
    sb $a3, 0x20($a1)
    li $a2, 0x1
9:
    lbu $v0, 0x24($a1)
    bne $v0, $zero, 10f
     addiu $v1, $v1, 0x1
    sb $a3, 0x24($a1)
    li $a2, 0x1
10:
    slti $v0, $v1, 0x3
    bne $v0, $zero, 8b
     addu $a1, $a0, $v1
    addu $v1, $zero, $zero
    addu $a1, $a0, $v1
11:
    lbu $v0, 0x30($a1)
    sltiu $v0, $v0, 0x1A
    bne $v0, $zero, 12f
     addiu $v1, $v1, 0x1
    sb $zero, 0x30($a1)
    li $a2, 0x1
12:
    slti $v0, $v1, 0x12
    bne $v0, $zero, 11b
     addu $a1, $a0, $v1
    addu $v1, $zero, $zero
    addu $a1, $a0, $zero
13:
    lbu $v0, 0x30($a1)
    bnel $v0, $zero, 14f
     addiu $v1, $v1, 0x1
    addiu $v0, $v1, 0x1
    sb $v0, 0x30($a1)
    li $a2, 0x1
    addiu $v1, $v1, 0x1
14:
    slti $v0, $v1, 0x3
    bne $v0, $zero, 13b
     addiu $a1, $a1, 0x3
    addu $v1, $zero, $zero
    li $a3, 0x1
    addu $a1, $a0, $v1
15:
    lbu $v0, 0x30($a1)
    sltiu $v0, $v0, 0x1A
    bne $v0, $zero, 16f
     addiu $v1, $v1, 0x1
    sb $a3, 0x30($a1)
    li $a2, 0x1
16:
    slti $v0, $v1, 0x12
    bne $v0, $zero, 15b
     addu $a1, $a0, $v1
    addu $v1, $zero, $zero
    li $a3, 0x11
    addu $a1, $a0, $v1
17:
    lbu $v0, 0x42($a1)
    sltiu $v0, $v0, 0x12
    bne $v0, $zero, 18f
     addiu $v1, $v1, 0x1
    sb $a3, 0x42($a1)
    li $a2, 0x1
18:
    slti $v0, $v1, 0x9
    bne $v0, $zero, 17b
     addu $a1, $a0, $v1
    addu $v1, $zero, $zero
    li $a3, 0xF
    addu $a1, $a0, $v1
19:
    lbu $v0, 0x4B($a1)
    sltiu $v0, $v0, 0x10
    bne $v0, $zero, 20f
     addiu $v1, $v1, 0x1
    sb $a3, 0x4B($a1)
    li $a2, 0x1
20:
    slti $v0, $v1, 0x3
    bne $v0, $zero, 19b
     addu $a1, $a0, $v1
    lbu $v0, 0x4E($a0)
    sltiu $v0, $v0, 0x2
    bne $v0, $zero, 21f
     nop
    sb $zero, 0x4E($a0)
    li $a2, 0x1
21:
    lbu $v0, 0x4F($a0)
    sltiu $v0, $v0, 0x2
    bne $v0, $zero, 22f
     nop
    sb $zero, 0x4F($a0)
    li $a2, 0x1
22:
    lbu $v0, 0x50($a0)
    sltiu $v0, $v0, 0x2
    bne $v0, $zero, 23f
     nop
    sb $zero, 0x50($a0)
    li $a2, 0x1
23:
    lbu $v0, 0x51($a0)
    sltiu $v0, $v0, 0x2
    bne $v0, $zero, 24f
     nop
    sb $zero, 0x51($a0)
    li $a2, 0x1
24:
    jr $ra
     addu $v0, $a2, $zero

# @routine 8001E320 SaveSlotsVerifyWrite
# WHAT IT DOES: Reads the slot just written back and checks it.
# HOW: Up to three times until the reading succeeds, then by the sum of the bytes. Waits for the cartridge's memory each time.
# Entry: nothing. Exit: the scene's timer: 0 when the slot is good.
.section .text.SaveSlotsVerifyWrite, "ax", @progbits
.globl SaveSlotsVerifyWrite
SaveSlotsVerifyWrite:
    addiu $sp, $sp, -0x88
    sw $ra, 0x80($sp)
    sw $s3, 0x7C($sp)
    sw $s2, 0x78($sp)
    sw $s1, 0x74($sp)
    jal SceneMemory
     sw $s0, 0x70($sp)
    addu $s2, $v0, $zero
    addu $s1, $zero, $zero
    addu $s0, $zero, $zero
    li $s3, -0x1
    sh $zero, 0xAC4($s2)
1:
    lbu $a0, 0xAC8($s2)
    jal EepromReadAsk
     addiu $a1, $sp, 0x10
2:
    jal EepromReadAnswer
     nop
    beq $v0, $s3, 2b
     nop
    beq $v0, $zero, 3f
     slti $v0, $s0, 0x3
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x3
    bne $v0, $zero, 1b
     nop
3:
    beq $v0, $zero, 5f
     li $a1, 0x58
    lw $a0, 0x18($sp)
    addiu $v1, $sp, 0x10
    addu $s0, $zero, $zero
    sw $zero, 0x18($sp)
4:
    lbu $v0, 0x0($v1)
    addiu $s0, $s0, 0x1
    addu $s1, $s1, $v0
    slt $v0, $s0, $a1
    bne $v0, $zero, 4b
     addiu $v1, $v1, 0x1
    bne $s1, $a0, 6f
     li $v0, 0x1
    j 7f
     sh $zero, 0xAC4($s2)
5:
    li $v0, 0x1
6:
    sh $v0, 0xAC4($s2)
7:
    lw $ra, 0x80($sp)
    lw $s3, 0x7C($sp)
    lw $s2, 0x78($sp)
    lw $s1, 0x74($sp)
    lw $s0, 0x70($sp)
    jr $ra
     addiu $sp, $sp, 0x88

# @routine 8001E3E8 SaveSlotsShutPanel
# WHAT IT DOES: Shuts the panel of the game being written a little further.
# HOW: Takes three pixels off each side of its view until nothing is left.
# Entry: nothing. Exit: nothing.
.section .text.SaveSlotsShutPanel, "ax", @progbits
.globl SaveSlotsShutPanel
SaveSlotsShutPanel:
    addiu $sp, $sp, -0x30
    sw $ra, 0x28($sp)
    jal SceneMemory
     nop
    addu $a1, $v0, $zero
    lh $v0, 0xABC($a1)
    beq $v0, $zero, 1f
     addu $a3, $v0, $zero
    lbu $a0, 0xAC8($a1)
    addiu $a3, $a3, -0x3
    li $v0, -0x18
    sh $a3, 0xABC($a1)
    sw $v0, 0x10($sp)
    lh $v1, 0xABC($a1)
    li $v0, 0x18
    subu $a3, $zero, $a3
    sll $a3, $a3, 16
    sra $a3, $a3, 16
    sw $v0, 0x18($sp)
    sll $a2, $a0, 3
    subu $a2, $a2, $a0
    sll $a2, $a2, 3
    addiu $a2, $a2, -0x30
    sll $a2, $a2, 16
    addiu $a0, $a1, 0x760
    addu $a1, $zero, $zero
    sra $a2, $a2, 16
    jal ViewSetPlace
     sw $v1, 0x14($sp)
1:
    lw $ra, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30
