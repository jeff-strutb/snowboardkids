# The choice of the riders: nine of them in two rows, for up to four players
# at once.

.set noreorder
.set noat
.set nomacro

# @routine 8001AFA0 RiderChoiceLoad
# WHAT IT DOES: Loads the program that draws the choice of the riders.
# HOW: Its place in the cartridge and its bounds in memory.
# Entry: nothing. Exit: nothing.
.section .text.RiderChoiceLoad, "ax", @progbits
.globl RiderChoiceLoad
RiderChoiceLoad:
    addiu $sp, $sp, -0x30
    lui $a0, 0x1E                        # 0x001E0000
    addiu $a0, $a0, -0x59A0
    lui $v0, %hi(character_mark_lists)
    addiu $v0, $v0, %lo(character_mark_lists)
    sw $v0, 0x10($sp)
    lui $v0, %hi(character_mark_lists)
    addiu $v0, $v0, %lo(character_mark_lists)
    sw $v0, 0x14($sp)
    lui $v0, %hi(rider_choice_data_end)
    addiu $v0, $v0, %lo(rider_choice_data_end)
    sw $v0, 0x18($sp)
    lui $v0, %hi(rider_choice_data_end)
    addiu $v0, $v0, %lo(rider_choice_data_end)
    sw $v0, 0x1C($sp)
    lui $v0, %hi(rider_choice_data_end)
    addiu $v0, $v0, %lo(rider_choice_data_end)
    lui $a1, 0x1E                        # 0x001E0000
    addiu $a1, $a1, -0x4860
    lui $a2, %hi(CharacterMarksRank)
    addiu $a2, $a2, %lo(CharacterMarksRank)
    lui $a3, %hi(CharacterMarksRank)
    addiu $a3, $a3, %lo(CharacterMarksRank)
    sw $ra, 0x28($sp)
    jal RomLoadOverlay
     sw $v0, 0x20($sp)
    lui $a0, %hi(RiderChoiceStart)
    jal SceneSetStep
     addiu $a0, $a0, %lo(RiderChoiceStart)
    lw $ra, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 8001B020 RiderChoiceStart
# WHAT IT DOES: Makes the choice of the riders.
# HOW: Puts each player's cursor on the rider he has, closes the riders not yet earned, and makes the pictures and the first tasks. In the story the three hidden ones are always closed.
# Entry: nothing. Exit: nothing.
.section .text.RiderChoiceStart, "ax", @progbits
.globl RiderChoiceStart
RiderChoiceStart:
    addiu $sp, $sp, -0x68
    li $a0, 0x5C8
    sw $ra, 0x64($sp)
    sw $s2, 0x60($sp)
    sw $s1, 0x5C($sp)
    jal SceneGetMemory
     sw $s0, 0x58($sp)
    li $a0, 0x19
    jal SongPlay
     addu $s2, $v0, $zero
    li $a0, 0x14
    li $a1, 0x14
    addu $a2, $zero, $zero
    addu $a3, $zero, $zero
    sw $zero, 0x10($sp)
    sw $zero, 0x14($sp)
    sw $zero, 0x18($sp)
    jal SceneMakeTasks
     sw $zero, 0x1C($sp)
    addu $a0, $s2, $zero
    addu $a1, $zero, $zero
    li $a2, 0xA
    addu $a3, $zero, $zero
    li $v0, 0x1
    sh $zero, 0x590($s2)
    jal MenuViewFullScreen
     sb $v0, 0x5B3($s2)
    addiu $a0, $s2, 0x1D8
    li $a1, 0x8
    li $a2, 0x14
    jal MenuViewFullScreen
     li $a3, 0x1
    addiu $a0, $s2, 0x3B0
    li $a1, 0x9
    li $a2, 0x5
    jal MenuViewFullScreen
     li $a3, 0x1
    addu $a0, $zero, $zero
    li $a1, 0xFF
    jal ViewFade
     addu $a2, $zero, $zero
    addiu $a0, $sp, 0x20
    addu $a1, $zero, $zero
    lui $a2, 0x8                         # 0x00080000
    lui $a3, 0x6                         # 0x00060000
    sw $zero, 0x10($sp)
    sw $zero, 0x14($sp)
    jal XformOrbit
     sw $zero, 0x18($sp)
    lhu $a0, 0xDA($s2)
    jal ViewGroupSetCamera
     addiu $a1, $sp, 0x20
    jal PictureRateSet
     addu $a0, $zero, $zero
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x8($v0)
    blez $v0, 5f
     addu $s0, $zero, $zero
    li $t2, 0x1
    addu $a3, $s2, $zero
    addu $t1, $s2, $zero
1:
    sb $zero, 0x59E($a3)
    sb $zero, 0x59A($a3)
    sb $zero, 0x5C1($a3)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    addu $v0, $v0, $s0
    lbu $v0, 0x9($v0)
    lui $at, %hi(place_of_rider)
    addu $at, $at, $v0
    lbu $v0, %lo(place_of_rider)($at)
    addu $a1, $zero, $zero
    sh $v0, 0x592($t1)
    blez $t2, 4f
     sb $zero, 0x5A2($a3)
    addu $t3, $t1, $zero
    addu $a2, $a3, $zero
    addu $t0, $t2, $zero
    addu $a0, $s2, $zero
2:
    lhu $v1, 0x592($t3)
    lhu $v0, 0x592($a0)
    bne $v1, $v0, 3f
     addiu $a1, $a1, 0x1
    lbu $v0, 0x5A2($a2)
    addiu $v0, $v0, 0x1
    sb $v0, 0x5A2($a2)
3:
    slt $v0, $a1, $t0
    bne $v0, $zero, 2b
     addiu $a0, $a0, 0x2
4:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    addiu $t2, $t2, 0x1
    addiu $a3, $a3, 0x1
    lbu $v0, 0x8($v0)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 1b
     addiu $t1, $t1, 0x2
5:
    sb $zero, 0x5AA($s2)
    sb $zero, 0x5AB($s2)
    sb $zero, 0x5AC($s2)
    sb $zero, 0x5AD($s2)
    sb $zero, 0x5AE($s2)
    sb $zero, 0x5AF($s2)
    sb $zero, 0x5B0($s2)
    sb $zero, 0x5B1($s2)
    sb $zero, 0x5B2($s2)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x4($v0)
    bne $v0, $zero, 6f
     li $v0, -0x1
    sb $v0, 0x5B2($s2)
    j 9f
     sb $v0, 0x5AE($s2)
6:
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    lbu $v0, 0x4E($v0)
    bne $v0, $zero, 7f
     li $v0, -0x1
    sb $v0, 0x5B2($s2)
7:
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    lbu $v0, 0x4F($v0)
    bne $v0, $zero, 8f
     li $v0, -0x1
    sb $v0, 0x5AE($s2)
8:
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    lbu $v0, 0x50($v0)
    bne $v0, $zero, 10f
     addu $s0, $zero, $zero
    li $v0, -0x1
9:
    sb $v0, 0x5AD($s2)
    addu $s0, $zero, $zero
10:
    lui $s1, %hi(choice_faces)
    addiu $s1, $s1, %lo(choice_faces)
11:
    lui $a0, %hi(CharacterModelStart)
    addiu $a0, $a0, %lo(CharacterModelStart)
    li $a1, 0x1
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
    lhu $a0, 0x0($s1)
    addiu $s1, $s1, 0x2
    addu $v1, $s2, $s0
    addiu $s0, $s0, 0x1
    sh $a0, 0x24($v0)
    slti $v0, $s0, 0x9
    bne $v0, $zero, 11b
     sb $zero, 0x5B8($v1)
    lui $a0, %hi(CharacterSceneryStart)
    addiu $a0, $a0, %lo(CharacterSceneryStart)
    li $a1, 0x1
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, -0x5E30
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, -0x5280
    jal LoadPacked
     li $a2, 0x1B48
    lui $a0, 0x42                        # 0x00420000
    addiu $a0, $a0, -0x5280
    lui $a1, 0x42                        # 0x00420000
    addiu $a1, $a1, 0x2C60
    lui $a2, 0x1                         # 0x00013FF0
    ori $a2, $a2, 0x3FF0
    jal LoadPacked
     sw $v0, 0x588($s2)
    lui $a0, %hi(CharacterMarksStart)
    addiu $a0, $a0, %lo(CharacterMarksStart)
    li $a1, 0x1
    addu $a2, $zero, $zero
    li $a3, 0x5A
    jal TaskStart
     sw $v0, 0x58C($s2)
    lui $a0, %hi(CharacterBackgroundLoad)
    addiu $a0, $a0, %lo(CharacterBackgroundLoad)
    li $a1, 0x1
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5A
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lbu $v0, 0x8($v1)
    blez $v0, 13f
     addu $s0, $zero, $zero
    addu $v0, $v1, $s0
12:
    lbu $v1, 0x9($v0)
    addu $v0, $s2, $s0
    sb $v1, 0x5A6($v0)
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lbu $v0, 0x8($v1)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 12b
     addu $v0, $v1, $s0
13:
    lui $a0, %hi(RiderChoiceWaitLoad)
    jal SceneSetStep
     addiu $a0, $a0, %lo(RiderChoiceWaitLoad)
    lw $ra, 0x64($sp)
    lw $s2, 0x60($sp)
    lw $s1, 0x5C($sp)
    lw $s0, 0x58($sp)
    jr $ra
     addiu $sp, $sp, 0x68

# @routine 8001B368 RiderChoiceWaitLoad
# WHAT IT DOES: Lets the choice come up when all of it is loaded.
# HOW: Waits for the pictures and the loads and starts the fade.
# Entry: nothing. Exit: nothing.
.section .text.RiderChoiceWaitLoad, "ax", @progbits
.globl RiderChoiceWaitLoad
RiderChoiceWaitLoad:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneMemory
     nop
    lbu $v0, 0x5B3($v0)
    bne $v0, $zero, 1f
     nop
    jal RomLoadsLeft
     nop
    bne $v0, $zero, 1f
     addu $a0, $zero, $zero
    addu $a1, $zero, $zero
    jal ViewFade
     li $a2, 0x10
    lui $a0, %hi(RiderChoiceBegin)
    jal SceneSetStep
     addiu $a0, $a0, %lo(RiderChoiceBegin)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001B3B8 RiderChoiceBegin
# WHAT IT DOES: Gives the cursors to the players when the fade is over.
# HOW: Waits for it.
# Entry: nothing. Exit: nothing.
.section .text.RiderChoiceBegin, "ax", @progbits
.globl RiderChoiceBegin
RiderChoiceBegin:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal ViewFadeLeft
     addu $a0, $zero, $zero
    bne $v0, $zero, 1f
     nop
    lui $a0, %hi(RiderChoiceUpdate)
    jal SceneSetStep
     addiu $a0, $a0, %lo(RiderChoiceUpdate)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001B3E8 RiderChoiceUpdate
# WHAT IT DOES: Lets the players choose their riders.
# HOW: Each player's pad moves his cursor over the two rows, past the closed riders; A takes the rider under it, who calls out a little later, and B lets go.
#      When all have taken one they are asked whether to go, by one task for each player; B with an open cursor asks whether to leave.
#      While the question of leaving is made with the walker already in the town, the state is set for the one who pressed B, over and over, and not for all.
# Entry: nothing. Exit: the riders in the game's memory.
# @table 8009E060 RiderChoiceUpdate_table
.section .text.RiderChoiceUpdate, "ax", @progbits
.globl RiderChoiceUpdate
RiderChoiceUpdate:
    addiu $sp, $sp, -0x88
    sw $ra, 0x84($sp)
    sw $fp, 0x80($sp)
    sw $s7, 0x7C($sp)
    sw $s6, 0x78($sp)
    sw $s5, 0x74($sp)
    sw $s4, 0x70($sp)
    sw $s3, 0x6C($sp)
    sw $s2, 0x68($sp)
    sw $s1, 0x64($sp)
    jal SceneMemory
     sw $s0, 0x60($sp)
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    addu $s7, $zero, $zero
    addu $fp, $zero, $zero
    sb $zero, 0x1F($sp)
    lbu $v1, 0x8($v1)
    addu $s1, $zero, $zero
    blez $v1, 48f
     addu $s2, $v0, $zero
    lui $s3, %hi(pads_pressed)
    addiu $s3, $s3, %lo(pads_pressed)
    li $s4, 0x4
    li $s6, 0x3
    li $s5, 0x1
    addu $v0, $s2, $s1
1:
    lbu $v1, 0x59A($v0)
    sltiu $v0, $v1, 0xB
    beq $v0, $zero, 46f
     sll $v0, $v1, 2
    lui $at, %hi(RiderChoiceUpdate_table)
    addu $at, $at, $v0
    lw $v0, %lo(RiderChoiceUpdate_table)($at)
    jr $v0
     nop
2:
    addu $a2, $zero, $zero
    addu $a3, $zero, $zero
    sll $v0, $s1, 1
    addu $v0, $v0, $s2
    lbu $v1, 0x593($v0)
    sll $v0, $s1, 2
    addu $v0, $v0, $s3
    lw $a0, 0x0($v0)
    lui $v0, 0x4                         # 0x00040100
    ori $v0, $v0, 0x100
    and $v0, $a0, $v0
    beq $v0, $zero, 3f
     sb $v1, 0x10($sp)
    j 4f
     li $a3, 0x1
3:
    lui $v0, 0x8                         # 0x00080200
    ori $v0, $v0, 0x200
    and $v0, $a0, $v0
    bnel $v0, $zero, 4f
     li $a3, -0x1
4:
    sll $v0, $s1, 2
    addu $v0, $v0, $s3
    lw $v1, 0x0($v0)
    lui $v0, 0x1                         # 0x00010800
    ori $v0, $v0, 0x800
    and $v0, $v1, $v0
    beq $v0, $zero, 5f
     li $t0, 0x8
    lb $v0, 0x10($sp)
    beq $v0, $t0, 6f
     li $a2, -0x5
    j 6f
     li $a2, -0x4
5:
    lui $v0, 0x2                         # 0x00020400
    ori $v0, $v0, 0x400
    and $v0, $v1, $v0
    bnel $v0, $zero, 6f
     li $a2, 0x5
6:
    sll $v0, $a3, 24
    sra $a1, $v0, 24
    sltu $v1, $zero, $a1
    sll $v0, $a2, 24
    sra $a0, $v0, 24
    sltu $v0, $zero, $a0
    and $v1, $v1, $v0
    beq $v1, $zero, 9f
     srl $v1, $a1, 31
    srl $a3, $a0, 31
    and $v0, $v1, $a3
    bne $v0, $zero, 8f
     li $a2, -0x5
    slt $v0, $zero, $a0
    and $v0, $v1, $v0
    beq $v0, $zero, 7f
     slt $v0, $zero, $a1
    j 8f
     li $a2, 0x4
7:
    and $v0, $v0, $a3
    beq $v0, $zero, 8f
     li $a2, 0x5
    li $a2, -0x4
8:
    addu $a3, $zero, $zero
    li $fp, 0x1
9:
    lbu $v1, 0x10($sp)
    addu $v0, $a3, $a2
    addu $v1, $v1, $v0
    andi $v0, $v1, 0xFF
    sltiu $v0, $v0, 0x9
    beq $v0, $zero, 13f
     sb $v1, 0x10($sp)
    sll $v0, $v1, 24
    sra $v1, $v0, 24
    bne $v1, $s4, 10f
     sll $v0, $s1, 1
    addu $v0, $v0, $s2
    lhu $v0, 0x592($v0)
    beq $v0, $s6, 14f
     sll $v0, $s1, 1
10:
    bne $v1, $s6, 11f
     sll $v0, $s1, 1
    addu $v0, $v0, $s2
    lhu $v0, 0x592($v0)
    beq $v0, $s4, 14f
     sll $v0, $s1, 1
11:
    bne $v1, $s4, 12f
     li $t0, 0x8
    sll $v0, $s1, 1
    addu $v0, $v0, $s2
    lhu $v0, 0x592($v0)
    beq $v0, $t0, 14f
     sll $v0, $s1, 1
12:
    bne $v1, $t0, 15f
     sll $v0, $s1, 1
    addu $v0, $v0, $s2
    lhu $v0, 0x592($v0)
    bne $v0, $s4, 15f
     nop
13:
    sll $v0, $s1, 1
14:
    addu $v0, $v0, $s2
    lbu $v0, 0x593($v0)
    sb $v0, 0x10($sp)
15:
    lb $v0, 0x10($sp)
    addu $v0, $s2, $v0
    lb $v1, 0x5AA($v0)
    li $v0, -0x1
    bne $v1, $v0, 17f
     sll $v0, $s1, 1
    sll $v0, $a3, 24
    sltiu $v0, $v0, 0x1
    xori $v1, $fp, 0x1
    and $v0, $v0, $v1
    beq $v0, $zero, 16f
     sll $v0, $s1, 1
    jal RiderChoiceSkipClosed
     addiu $a0, $sp, 0x10
    j 17f
     sll $v0, $s1, 1
16:
    addu $v0, $v0, $s2
    lhu $v0, 0x592($v0)
    sb $v0, 0x10($sp)
    sll $v0, $s1, 1
17:
    addu $s0, $v0, $s2
    lhu $v1, 0x592($s0)
    lb $v0, 0x10($sp)
    beq $v1, $v0, 18f
     addu $v0, $s2, $s1
    sb $zero, 0x5A2($v0)
    li $a0, 0x2B
    jal ChannelPlayFullLowEcho
     addu $a1, $s1, $zero
18:
    lbu $v0, 0x10($sp)
    addu $v1, $s2, $s1
    sll $v0, $v0, 24
    sra $v0, $v0, 24
    sh $v0, 0x592($s0)
    lbu $v0, 0x5A2($v1)
    bne $v0, $zero, 22f
     sll $v0, $s1, 2
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x8($v0)
    blez $v0, 21f
     addu $s0, $zero, $zero
    addu $a1, $v1, $zero
    addu $a0, $s2, $zero
19:
    lb $v1, 0x10($sp)
    lhu $v0, 0x592($a0)
    bne $v1, $v0, 20f
     nop
    lbu $v0, 0x5A2($a1)
    addiu $v0, $v0, 0x1
    sb $v0, 0x5A2($a1)
20:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x8($v0)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 19b
     addiu $a0, $a0, 0x2
21:
    sll $v0, $s1, 2
22:
    addu $v0, $v0, $s3
    lw $v1, 0x0($v0)
    andi $v0, $v1, 0x8000
    beq $v0, $zero, 23f
     sll $v0, $s1, 1
    addu $v0, $v0, $s2
    lhu $v1, 0x592($v0)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lui $at, %hi(rider_at_place)
    addu $at, $at, $v1
    lbu $v1, %lo(rider_at_place)($at)
    addu $v0, $v0, $s1
    sb $v1, 0x9($v0)
    addu $v1, $s2, $s1
    li $v0, 0xA
    sb $v0, 0x59A($v1)
    sb $zero, 0x5C1($v1)
    sb $zero, 0x5B4($v1)
    lb $v0, 0x10($sp)
    sll $v0, $v0, 1
    lui $a0, %hi(rider_taken_sounds)
    addu $a0, $a0, $v0
    lhu $a0, %lo(rider_taken_sounds)($a0)
    jal ChannelPlayFullLowEcho
     addiu $a1, $s1, 0x8
    j 46f
     nop
23:
    andi $v0, $v1, 0x4000
    beq $v0, $zero, 46f
     nop
    jal SoundOnceFullLowEcho
     li $a0, 0x2E
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lbu $v0, 0x8($v1)
    blez $v0, 27f
     addu $a0, $zero, $zero
    addu $a1, $s2, $s1
    addu $a2, $s2, $a0
24:
    lbu $v0, 0x5A6($a2)
    addu $v1, $v1, $a0
    sb $v0, 0x9($v1)
    lui $v0, %hi(town_visited)
    lbu $v0, %lo(town_visited)($v0)
    beq $v0, $zero, 25f
     li $t0, 0x2
    j 26f
     sb $s4, 0x59A($a1)
25:
    sb $t0, 0x59A($a2)
26:
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lbu $v0, 0x8($v1)
    addiu $a0, $a0, 0x1
    slt $v0, $a0, $v0
    bne $v0, $zero, 24b
     addu $a2, $s2, $a0
27:
    lui $a0, %hi(CharacterAskedSignStart)
    addiu $a0, $a0, %lo(CharacterAskedSignStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x5B
    j 42f
     nop
28:
    sll $v0, $s1, 2
    addu $v0, $v0, $s3
    lw $v0, 0x0($v0)
    andi $v0, $v0, 0x4000
    beq $v0, $zero, 29f
     li $a0, 0x2E
    jal ChannelPlayFullLowEcho
     addu $a1, $s1, $zero
    addu $v0, $s2, $s1
    sb $zero, 0x59A($v0)
29:
    sll $v0, $s1, 1
    addu $a1, $v0, $s2
    lhu $v0, 0x592($a1)
    addu $a0, $s2, $s1
    lbu $v1, 0x5B4($a0)
    lui $at, %hi(rider_call_delays)
    addu $at, $at, $v0
    lbu $v0, %lo(rider_call_delays)($at)
    sltu $v0, $v1, $v0
    beq $v0, $zero, 30f
     addiu $v0, $v1, 0x1
    sb $v0, 0x5B4($a0)
    lhu $a0, 0x592($a1)
    lui $v1, %hi(rider_call_delays)
    addu $v1, $v1, $a0
    lbu $v1, %lo(rider_call_delays)($v1)
    andi $v0, $v0, 0xFF
    bne $v0, $v1, 30f
     addu $v1, $s2, $a0
    lbu $v0, 0x5B8($v1)
    bne $v0, $zero, 30f
     nop
    sb $s5, 0x5B8($v1)
    lhu $v0, 0x592($a1)
    sll $v0, $v0, 1
    lui $a0, %hi(rider_call_sounds)
    addu $a0, $a0, $v0
    lhu $a0, %lo(rider_call_sounds)($a0)
    jal ChannelPlayFullLowEcho
     addiu $a1, $s1, 0x4
30:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v1, 0x8($v0)
    addiu $v0, $v1, -0x1
    bne $s1, $v0, 46f
     addu $s0, $zero, $zero
    beq $v1, $zero, 32f
     addu $a0, $zero, $zero
    addu $v0, $s2, $s0
31:
    lbu $v0, 0x59A($v0)
    addiu $s0, $s0, 0x1
    xori $v0, $v0, 0x1
    sltiu $v0, $v0, 0x1
    addu $a0, $a0, $v0
    slt $v0, $s0, $v1
    bne $v0, $zero, 31b
     addu $v0, $s2, $s0
32:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x8($v0)
    bne $a0, $v0, 46f
     nop
    blez $a0, 46f
     addu $s0, $zero, $zero
33:
    lui $a0, %hi(CharacterReadySignStart)
    addiu $a0, $a0, %lo(CharacterReadySignStart)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    li $a3, 0x5B
    addu $v0, $s2, $s0
    jal TaskStart
     sb $s6, 0x59A($v0)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x8($v0)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 33b
     nop
    j 46f
     nop
34:
    sll $v0, $s1, 2
    addu $v0, $v0, $s3
    lw $v1, 0x0($v0)
    andi $v0, $v1, 0x8000
    bne $v0, $zero, 44f
     andi $v0, $v1, 0x4000
    beq $v0, $zero, 46f
     nop
    jal SoundOnceFullLowEcho
     li $a0, 0x2E
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x8($v0)
    blez $v0, 42f
     addu $a0, $zero, $zero
    addu $v0, $s2, $a0
35:
    sb $zero, 0x59A($v0)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x8($v0)
    addiu $a0, $a0, 0x1
    slt $v0, $a0, $v0
    bne $v0, $zero, 35b
     addu $v0, $s2, $a0
    j 42f
     nop
36:
    sll $v0, $s1, 1
    addu $a1, $v0, $s2
    lhu $v0, 0x592($a1)
    addu $a0, $s2, $s1
    lbu $v1, 0x5B4($a0)
    lui $at, %hi(rider_call_delays)
    addu $at, $at, $v0
    lbu $v0, %lo(rider_call_delays)($at)
    sltu $v0, $v1, $v0
    beq $v0, $zero, 37f
     addiu $v0, $v1, 0x1
    sb $v0, 0x5B4($a0)
    lhu $a0, 0x592($a1)
    lui $v1, %hi(rider_call_delays)
    addu $v1, $v1, $a0
    lbu $v1, %lo(rider_call_delays)($v1)
    andi $v0, $v0, 0xFF
    bne $v0, $v1, 38f
     sll $v0, $s1, 2
    addu $v1, $s2, $a0
    lbu $v0, 0x5B8($v1)
    bne $v0, $zero, 38f
     sll $v0, $s1, 2
    sb $s5, 0x5B8($v1)
    lhu $v0, 0x592($a1)
    sll $v0, $v0, 1
    lui $a0, %hi(rider_call_sounds)
    addu $a0, $a0, $v0
    lhu $a0, %lo(rider_call_sounds)($a0)
    jal ChannelPlayFullLowEcho
     addiu $a1, $s1, 0x4
37:
    sll $v0, $s1, 2
38:
    addu $v0, $v0, $s3
    lw $v1, 0x0($v0)
    andi $v0, $v1, 0x4000
    beq $v0, $zero, 43f
     li $a0, 0x2E
    jal ChannelPlayFullLowEcho
     addu $a1, $s1, $zero
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x8($v0)
    blez $v0, 42f
     addu $a0, $zero, $zero
    addu $v1, $s2, $s1
39:
    bne $s1, $a0, 40f
     addu $v0, $s2, $a0
    j 41f
     sb $zero, 0x59A($v1)
40:
    sb $s5, 0x59A($v0)
41:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x8($v0)
    addiu $a0, $a0, 0x1
    slt $v0, $a0, $v0
    bne $v0, $zero, 39b
     nop
42:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    j 46f
     lbu $s1, 0x8($v0)
43:
    andi $v0, $v1, 0x8000
    beq $v0, $zero, 46f
     li $t0, 0x1
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    sb $t0, 0x1F($sp)
    lbu $s1, 0x8($v0)
    jal SoundOnceFullLowEcho
     li $a0, 0x2D
    j 46f
     nop
44:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $s1, 0x8($v0)
    j 47f
     li $s7, 0x1
45:
    addu $a0, $s2, $s1
    lbu $v0, 0x5C1($a0)
    li $v1, 0x11
    addiu $v0, $v0, 0x1
    sb $v0, 0x5C1($a0)
    andi $v0, $v0, 0xFF
    bne $v0, $v1, 46f
     nop
    sb $zero, 0x5C1($a0)
    sb $s5, 0x59A($a0)
46:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
47:
    lbu $v0, 0x8($v0)
    addiu $s1, $s1, 0x1
    slt $v0, $s1, $v0
    bne $v0, $zero, 1b
     addu $v0, $s2, $s1
48:
    lbu $t0, 0x1F($sp)
    addu $v1, $s7, $zero
    or $v0, $t0, $v1
    beq $v0, $zero, 53f
     nop
    beq $v1, $zero, 49f
     sh $v1, 0x590($s2)
    j 52f
     li $a2, 0x8
49:
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lbu $v0, 0x8($v1)
    li $a2, 0xE
    blez $v0, 52f
     addu $s1, $zero, $zero
    addu $v0, $s2, $s1
50:
    addu $a0, $v1, $s1
    lbu $v1, 0x5A6($v0)
    lbu $v0, 0x9($a0)
    bnel $v1, $v0, 51f
     sb $zero, 0x15($a0)
51:
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lbu $v0, 0x8($v1)
    addiu $s1, $s1, 0x1
    slt $v0, $s1, $v0
    bne $v0, $zero, 50b
     addu $v0, $s2, $s1
52:
    addu $a0, $zero, $zero
    jal ViewFade
     li $a1, 0xFF
    jal SongFadeOut
     li $a0, 0xA
    lui $a0, %hi(RiderChoiceClose)
    jal SceneSetStep
     addiu $a0, $a0, %lo(RiderChoiceClose)
53:
    jal RiderChoiceVoicesFree
     nop
    lw $ra, 0x84($sp)
    lw $fp, 0x80($sp)
    lw $s7, 0x7C($sp)
    lw $s6, 0x78($sp)
    lw $s5, 0x74($sp)
    lw $s4, 0x70($sp)
    lw $s3, 0x6C($sp)
    lw $s2, 0x68($sp)
    lw $s1, 0x64($sp)
    lw $s0, 0x60($sp)
    jr $ra
     addiu $sp, $sp, 0x88
.section .rodata.RiderChoiceUpdate_table, "a", @progbits
RiderChoiceUpdate_table:
    .word 2b
    .word 28b
    .word 34b
    .word 36b
    .word 44b
    .word 46b
    .word 46b
    .word 46b
    .word 46b
    .word 46b
    .word 45b

# @routine 8001BBE8 RiderChoiceClose
# WHAT IT DOES: Takes the choice down when the fade is over.
# HOW: Ends the three cameras and gives the two files back.
# Entry: nothing. Exit: nothing.
.section .text.RiderChoiceClose, "ax", @progbits
.globl RiderChoiceClose
RiderChoiceClose:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $a0, $zero, $zero
    jal ViewFadeLeft
     addu $s0, $v0, $zero
    bne $v0, $zero, 2f
     nop
    jal ViewRemove
     addu $a0, $s0, $zero
    jal ViewRemove
     addiu $a0, $s0, 0x1D8
    jal ViewRemove
     addiu $a0, $s0, 0x3B0
    jal PictureRateSet
     addu $a0, $zero, $zero
    lw $a0, 0x588($s0)
    jal BlockFree
     nop
    lw $a0, 0x58C($s0)
    jal BlockFree
     sw $v0, 0x588($s0)
    lhu $v1, 0x590($s0)
    lui $a0, %hi(RiderChoiceTellDone)
    addiu $a0, $a0, %lo(RiderChoiceTellDone)
    beq $v1, $zero, 1f
     sw $v0, 0x58C($s0)
    lui $a0, %hi(RiderChoiceTellBack)
    addiu $a0, $a0, %lo(RiderChoiceTellBack)
1:
    jal SceneEnd
     nop
2:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001BC78 RiderChoiceTellDone
# WHAT IT DOES: Tells the parent scene that the riders were chosen.
# HOW: Result 1, or 0x44 in a new story, which has not been to its first course.
# Entry: nothing. Exit: nothing.
.section .text.RiderChoiceTellDone, "ax", @progbits
.globl RiderChoiceTellDone
RiderChoiceTellDone:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    lbu $v0, 0x4($v0)
    bne $v0, $zero, 1f
     li $a0, 0x1
    lui $v0, %hi(saved_game)
    lw $v0, %lo(saved_game)($v0)
    lbu $v1, 0x10($v0)
    li $v0, 0x5
    beql $v1, $v0, 1f
     li $a0, 0x44
1:
    jal SceneSetResult
     nop
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001BCC0 RiderChoiceTellBack
# WHAT IT DOES: Tells the parent scene that the choice was left.
# HOW: Result 0xFF.
# Entry: nothing. Exit: nothing.
.section .text.RiderChoiceTellBack, "ax", @progbits
.globl RiderChoiceTellBack
RiderChoiceTellBack:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneSetResult
     li $a0, 0xFF
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8001BCDC RiderChoiceVoicesFree
# WHAT IT DOES: Lets the riders call out again.
# HOW: Meant for each rider nobody holds, but it never looks which rider a player has: all nine are freed only when no player holds any.
# Entry: nothing. Exit: nothing.
.section .text.RiderChoiceVoicesFree, "ax", @progbits
.globl RiderChoiceVoicesFree
RiderChoiceVoicesFree:
    addiu $sp, $sp, -0x20
    sw $ra, 0x18($sp)
    jal SceneMemory
     nop
    addu $t0, $v0, $zero
    addu $a2, $zero, $zero
1:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x8($v0)
    addu $a1, $zero, $zero
    blez $v0, 4f
     addu $a0, $zero, $zero
    addu $a3, $v0, $zero
    addu $v0, $t0, $a0
2:
    lbu $v0, 0x59A($v0)
    xori $v1, $v0, 0x1
    sltiu $v1, $v1, 0x1
    xori $v0, $v0, 0x3
    sltiu $v0, $v0, 0x1
    or $v1, $v1, $v0
    bnel $v1, $zero, 3f
     addiu $a1, $a1, 0x1
3:
    addiu $a0, $a0, 0x1
    slt $v0, $a0, $a3
    bne $v0, $zero, 2b
     addu $v0, $t0, $a0
4:
    andi $v0, $a1, 0xFF
    bnel $v0, $zero, 5f
     addiu $a2, $a2, 0x1
    addu $v0, $t0, $a2
    sb $zero, 0x5B8($v0)
    addiu $a2, $a2, 0x1
5:
    slti $v0, $a2, 0x9
    bne $v0, $zero, 1b
     nop
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8001BD74 RiderChoiceSkipClosed
# WHAT IT DOES: Finds the neighbor of a closed place.
# HOW: 3 to 2, 8 to 7, 4 to 0.
# Entry: the place. Exit: the place, moved.
.section .text.RiderChoiceSkipClosed, "ax", @progbits
.globl RiderChoiceSkipClosed
RiderChoiceSkipClosed:
    lb $v1, 0x0($a0)
    li $v0, 0x3
    bne $v1, $v0, 1f
     li $v0, 0x8
    li $v0, 0x2
    j 3f
     sb $v0, 0x0($a0)
1:
    bne $v1, $v0, 2f
     li $v0, 0x4
    li $v0, 0x7
    j 3f
     sb $v0, 0x0($a0)
2:
    beql $v1, $v0, 3f
     sb $zero, 0x0($a0)
3:
    jr $ra
     nop
