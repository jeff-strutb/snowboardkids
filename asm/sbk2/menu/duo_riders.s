# Two riders in the menu's scenery who play a small scene together: making
# them, choosing the scene, and how they stop it, turn to the player, say
# their lines and go back to what they did. The scenes are in duo_scenes.c.

.set noreorder
.set noat
.set nomacro

# @routine 8002BCF0 DuoCreate
# WHAT IT DOES: Makes the two riders of a scene in the menu.
# HOW: The cast table tells how many and which; the second one of scene 2 is made with a movement of its own.
# Entry: the task, its scene set by its maker. Exit: nothing.
.section .text.DuoCreate, "ax", @progbits
.globl DuoCreate
DuoCreate:
    addiu $sp, $sp, -0x40
    sw $s3, 0x34($sp)
    addu $s3, $a0, $zero
    sw $ra, 0x3C($sp)
    sw $s4, 0x38($sp)
    sw $s2, 0x30($sp)
    sw $s1, 0x2C($sp)
    jal SceneMemory
     sw $s0, 0x28($sp)
    lbu $a0, 0xD4($s3)
    sll $v1, $a0, 1
    addu $v1, $v1, $a0
    lui $at, %hi(duo_cast)
    addu $at, $at, $v1
    lbu $v1, %lo(duo_cast)($at)
    addu $s2, $v0, $zero
    sb $v1, 0xD5($s3)
    sw $v1, 0x41C($s2)
    lbu $v0, 0xD4($s3)
    lui $at, %hi(duo_plain_firsts)
    addu $at, $at, $v0
    lbu $v0, %lo(duo_plain_firsts)($at)
    sb $v0, 0x421($s2)
    lbu $v0, 0xD5($s3)
    lui $v1, %hi(duo_cast)
    addiu $v1, $v1, %lo(duo_cast)
    blez $v0, 6f
     addu $s1, $zero, $zero
    addiu $s4, $v1, 0x1
    addu $s0, $s3, $zero
1:
    lbu $v0, 0xD4($s3)
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    addu $v1, $v1, $s1
    addu $v1, $v1, $s4
    lbu $a0, 0x0($v1)
    sb $a0, 0x5C($s0)
    lbu $v0, 0x421($s2)
    bnel $v0, $zero, 3f
     addiu $a0, $a0, 0x50
    lbu $v1, 0xD4($s3)
    xori $v0, $s1, 0x1
    sltiu $v0, $v0, 0x1
    xori $v1, $v1, 0x2
    sltiu $v1, $v1, 0x1
    and $v1, $v1, $v0
    beq $v1, $zero, 2f
     addu $a1, $s2, $zero
    addiu $a0, $a0, 0x50
    addu $a2, $zero, $zero
    li $a3, -0x1
    j 4f
     li $v0, 0x5
2:
    addiu $a0, $a0, 0x50
    jal ActorMakePlain
     addu $a1, $s2, $zero
    j 5f
     sw $v0, 0x0($s0)
3:
    addu $a1, $s2, $zero
    addu $a2, $zero, $zero
    addu $a3, $zero, $zero
    li $v0, -0x1
4:
    sw $zero, 0x10($sp)
    jal ActorMake
     sw $v0, 0x14($sp)
    sw $v0, 0x0($s0)
5:
    lbu $v0, 0xD5($s3)
    addiu $s1, $s1, 0x1
    slt $v0, $s1, $v0
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0x64
6:
    lui $a0, %hi(DuoEnd)
    jal TaskSetEnd
     addiu $a0, $a0, %lo(DuoEnd)
    lui $a0, %hi(DuoWaitMenu)
    jal TaskSetStep
     addiu $a0, $a0, %lo(DuoWaitMenu)
    lw $ra, 0x3C($sp)
    lw $s4, 0x38($sp)
    lw $s3, 0x34($sp)
    lw $s2, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 8002BE44 DuoWaitMenu
# WHAT IT DOES: Waits until the menu lets the riders begin, then starts their scene.
# HOW: Takes the scene's first routine from a table.
# Entry: the task. Exit: nothing.
.section .text.DuoWaitMenu, "ax", @progbits
.globl DuoWaitMenu
DuoWaitMenu:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    lbu $v0, 0x429($v0)
    bne $v0, $zero, 1f
     nop
    lbu $v0, 0xD4($s0)
    sll $v0, $v0, 2
    lui $a0, %hi(duo_scene_starts)
    addu $a0, $a0, $v0
    jal TaskSetStep
     lw $a0, %lo(duo_scene_starts)($a0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8002BE8C DuoNothing
# WHAT IT DOES: Nothing. Nothing is known to reach it.
# HOW: Returns.
# Entry: nothing. Exit: nothing.
.section .text.DuoNothing, "ax", @progbits
.globl DuoNothing
DuoNothing:
    jr $ra
     nop

# @routine 8002BE94 DuoEnd
# WHAT IT DOES: Gives the riders' models back.
# HOW: Frees each.
# Entry: the task. Exit: nothing.
.section .text.DuoEnd, "ax", @progbits
.globl DuoEnd
DuoEnd:
    addiu $sp, $sp, -0x28
    sw $s2, 0x20($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x24($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    lbu $v0, 0xD5($s2)
    blez $v0, 2f
     addu $s1, $zero, $zero
    addu $s0, $s2, $zero
1:
    lw $a0, 0x0($s0)
    jal ActorFree
     addiu $s1, $s1, 0x1
    sw $v0, 0x0($s0)
    lbu $v0, 0xD5($s2)
    slt $v0, $s1, $v0
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0x64
2:
    lw $ra, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8002BEF4 DuoTalkRun
# WHAT IT DOES: Runs the riders while the player talks to them.
# HOW: First the talk, then the way back to their scene; when the menu is no longer talking the scene goes on.
# Entry: the task. Exit: nothing.
.section .text.DuoTalkRun, "ax", @progbits
.globl DuoTalkRun
DuoTalkRun:
    addiu $sp, $sp, -0x38
    sw $s3, 0x2C($sp)
    addu $s3, $a0, $zero
    sw $ra, 0x30($sp)
    sw $s2, 0x28($sp)
    sw $s1, 0x24($sp)
    jal SceneMemory
     sw $s0, 0x20($sp)
    lbu $v1, 0xD3($s3)
    beq $v1, $zero, 1f
     addu $s2, $v0, $zero
    li $v0, 0x1
    beq $v1, $v0, 3f
     nop
    j 5f
     nop
1:
    jal DuoTalkUpdate
     addu $a0, $s3, $zero
    lw $v0, 0x41C($s2)
    blez $v0, 5f
     addu $s1, $zero, $zero
    addu $s0, $s3, $zero
2:
    lhu $a1, 0x30($s0)
    jal TurnY
     addiu $a0, $s0, 0x4
    jal TownPersonShow
     addu $a0, $s0, $zero
    lw $v0, 0x41C($s2)
    addiu $s1, $s1, 0x1
    slt $v0, $s1, $v0
    bne $v0, $zero, 2b
     addiu $s0, $s0, 0x64
    j 5f
     nop
3:
    jal DuoTurnBack
     addu $a0, $s3, $zero
    lw $v0, 0x41C($s2)
    blez $v0, 5f
     addu $s1, $zero, $zero
    addu $s0, $s3, $zero
4:
    lhu $a1, 0x30($s0)
    jal TurnY
     addiu $a0, $s0, 0x4
    jal TownPersonShow
     addu $a0, $s0, $zero
    lw $v0, 0x41C($s2)
    addiu $s1, $s1, 0x1
    slt $v0, $s1, $v0
    bne $v0, $zero, 4b
     addiu $s0, $s0, 0x64
5:
    lbu $v0, 0x42A($s2)
    bne $v0, $zero, 6f
     nop
    jal TaskSetStep
     lw $a0, 0xC8($s3)
6:
    lw $ra, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 8002BFEC DuoTalkUpdate
# WHAT IT DOES: Leads both riders through the talk: they turn to the player, speak one after the other, and wait to go back.
# HOW: Each has a state of its own. The low half of the talk byte is what they answer the menu: 3 both have turned, 5 both have spoken, 15 they go back.
# Entry: the task. Exit: the talk byte.
# @table 8009E2A8 DuoTalkUpdate_table
.section .text.DuoTalkUpdate, "ax", @progbits
.globl DuoTalkUpdate
DuoTalkUpdate:
    addiu $sp, $sp, -0x48
    sw $s2, 0x28($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x44($sp)
    sw $fp, 0x40($sp)
    sw $s7, 0x3C($sp)
    sw $s6, 0x38($sp)
    sw $s5, 0x34($sp)
    sw $s4, 0x30($sp)
    sw $s3, 0x2C($sp)
    sw $s1, 0x24($sp)
    jal SceneMemory
     sw $s0, 0x20($sp)
    addu $s7, $zero, $zero
    addu $s5, $v0, $zero
    lbu $v0, 0x42A($s5)
    addu $s3, $zero, $zero
    lw $v1, 0x41C($s5)
    andi $t0, $v0, 0xF
    andi $v0, $v0, 0xF0
    sb $t0, 0x17($sp)
    blez $v1, 34f
     sb $v0, 0x42A($s5)
    addu $s1, $s2, $zero
    addu $s6, $s1, $zero
    addu $s4, $s6, $zero
    addu $fp, $zero, $zero
1:
    lbu $v0, 0xD0($s4)
    addiu $v1, $v0, -0x1
    sltiu $v0, $v1, 0x5A
    beq $v0, $zero, 32f
     sll $v0, $v1, 2
    lui $at, %hi(DuoTalkUpdate_table)
    addu $at, $at, $v0
    lw $v0, %lo(DuoTalkUpdate_table)($at)
    jr $v0
     nop
2:
    lhu $v0, 0x2C($s1)
    lw $a2, 0x18($s1)
    lw $a3, 0x20($s1)
    sh $v0, 0x30($s1)
    lw $a0, 0x3EC($s5)
    lw $a1, 0x3F0($s5)
    jal DirectionBetween
     addu $s0, $v0, $zero
    sll $a0, $s0, 16
    sra $a0, $a0, 16
    sll $a1, $v0, 16
    sra $a1, $a1, 16
    jal AngleDistance
     sh $v0, 0x32($s1)
    addu $a0, $v0, $zero
    sll $v0, $a0, 16
    bgezl $v0, 3f
     sb $zero, 0x36($s1)
    li $v0, 0x1
    sb $v0, 0x36($s1)
    sll $v0, $a0, 16
3:
    sra $v0, $v0, 16
    bltzl $v0, 4f
     subu $v0, $zero, $v0
4:
    slti $v0, $v0, 0xAAB
    bne $v0, $zero, 5f
     li $t0, 0x2
    lhu $v0, 0x30($s1)
    lh $a1, 0x32($s1)
    addiu $v0, $v0, 0x1000
    andi $v0, $v0, 0x1FFF
    sh $v0, 0x30($s1)
    lh $a0, 0x30($s1)
    li $t0, 0x1
    sh $t0, 0x50($s1)
    jal AngleDistance
     sb $zero, 0x37($s1)
    sll $v0, $v0, 16
    bgezl $v0, 6f
     sb $zero, 0x36($s1)
    li $v0, 0x1
    j 6f
     sb $v0, 0x36($s1)
5:
    li $v0, 0x1
    sh $t0, 0x50($s1)
    sb $v0, 0x37($s1)
6:
    li $v0, 0x2
    j 32f
     sb $v0, 0xD0($s4)
7:
    lh $a0, 0x30($s1)
    jal AngleDistance
     lh $a1, 0x32($s1)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    bgez $v0, 8f
     addu $v1, $v0, $zero
    subu $v1, $zero, $v1
8:
    slti $v0, $v1, 0xA0
    beq $v0, $zero, 10f
     li $t0, 0x2
    lh $v0, 0x50($s1)
    beql $v0, $t0, 9f
     sh $zero, 0x50($s1)
9:
    addu $a0, $v1, $zero
    li $v0, 0x3
    j 11f
     sb $v0, 0xD0($s4)
10:
    li $a0, 0xA0
11:
    lbu $v0, 0x36($s1)
    beq $v0, $zero, 12f
     sll $v0, $a0, 16
    sra $v0, $v0, 16
    subu $a0, $zero, $v0
12:
    lhu $v0, 0x30($s1)
    lh $v1, 0x50($s1)
    li $t0, 0x1
    addu $v0, $v0, $a0
    bne $v1, $t0, 32f
     sh $v0, 0x30($s1)
    lbu $v0, 0x37($s1)
    beql $v0, $zero, 33f
     addiu $s1, $s1, 0x64
    j 32f
     sh $zero, 0x50($s1)
13:
    lw $v0, 0x41C($s5)
    addiu $s7, $s7, 0x1
    bne $s7, $v0, 17f
     li $t0, 0x1
    lbu $v0, 0xD4($s2)
    lui $t0, %hi(duo_turns_to_player)
    addiu $t0, $t0, %lo(duo_turns_to_player)
    sll $v0, $v0, 1
    addu $v0, $v0, $t0
    lbu $v0, 0x0($v0)
    li $t0, 0x3
    bne $v0, $zero, 14f
     sb $t0, 0x17($sp)
    li $v0, 0x1
    sb $v0, 0x37($s2)
14:
    lbu $v0, 0xD4($s2)
    lui $t0, %hi(D_8008F045)
    addiu $t0, $t0, %lo(D_8008F045)
    sll $v0, $v0, 1
    addu $v0, $v0, $t0
    lbu $v0, 0x0($v0)
    bne $v0, $zero, 15f
     li $v0, 0x1
    sb $v0, 0x9B($s2)
15:
    lbu $v0, 0x42B($s5)
    bne $v0, $zero, 16f
     li $t0, 0x4
    li $v0, 0x5A
    sb $t0, 0xD0($s2)
    j 32f
     sb $v0, 0xD1($s2)
16:
    li $v0, 0x5A
    sb $t0, 0xD1($s2)
    j 32f
     sb $v0, 0xD0($s2)
17:
    lh $v0, 0x50($s1)
    bnel $v0, $t0, 33f
     addiu $s1, $s1, 0x64
    lbu $v0, 0x37($s1)
    beql $v0, $zero, 33f
     addiu $s1, $s1, 0x64
    j 32f
     sh $zero, 0x50($s1)
18:
    lbu $v1, 0x42A($s5)
    li $v0, 0x30
    bnel $v1, $v0, 33f
     addiu $s1, $s1, 0x64
    lbu $v0, 0x37($s1)
    beql $v0, $zero, 33f
     addiu $s1, $s1, 0x64
    lbu $v0, 0xD4($s2)
    lui $t0, %hi(duo_has_script)
    addiu $t0, $t0, %lo(duo_has_script)
    sll $v0, $v0, 1
    addu $v1, $v0, $s3
    addu $v0, $v1, $t0
    lbu $v0, 0x0($v0)
    beq $v0, $zero, 19f
     sll $v0, $v1, 2
    lui $at, %hi(duo_scripts)
    addu $at, $at, $v0
    lw $v0, %lo(duo_scripts)($at)
    addu $a0, $s2, $zero
    addu $a1, $s3, $zero
    jal DuoLastRankScript
     sw $v0, 0x4C($s1)
    lw $v1, 0x4C($s1)
    lw $v0, 0x4C($s1)
    lhu $v1, 0x0($v1)
    addiu $v0, $v0, 0x2
    sw $v0, 0x4C($s1)
    j 20f
     sh $v1, 0x50($s1)
19:
    addu $v0, $fp, $s2
    sh $zero, 0xCC($v0)
    addu $a0, $s2, $zero
    jal DuoLastRankScript
     addu $a1, $s3, $zero
20:
    sb $zero, 0x37($s1)
    lbu $v0, 0xD4($s2)
    lui $a1, %hi(duo_voices)
    addiu $a1, $a1, %lo(duo_voices)
    lui $a0, %hi(session)
    lw $a0, %lo(session)($a0)
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    lbu $v0, 0x9($a0)
    sll $v1, $v1, 3
    addu $v1, $v1, $a1
    sll $v0, $v0, 1
    addu $v0, $v0, $s3
    sll $v0, $v0, 1
    addu $v0, $v0, $v1
    lhu $a0, 0x0($v0)
    beq $a0, $zero, 21f
     nop
    jal ChannelPlayFullLowEcho
     addiu $a1, $s3, 0x1
21:
    lh $v0, 0x50($s1)
    bne $v0, $zero, 22f
     li $v0, 0x5
    li $v0, 0xA
    sb $v0, 0xD0($s4)
    addu $v0, $fp, $s2
    j 32f
     sh $zero, 0xCC($v0)
22:
    j 32f
     sb $v0, 0xD0($s4)
23:
    lbu $v0, 0xD4($s2)
    lui $t0, %hi(duo_has_script)
    addiu $t0, $t0, %lo(duo_has_script)
    sll $v0, $v0, 1
    addu $v0, $v0, $s3
    addu $v0, $v0, $t0
    lbu $v0, 0x0($v0)
    beq $v0, $zero, 24f
     nop
    lbu $v0, 0x37($s1)
    beql $v0, $zero, 33f
     addiu $s1, $s1, 0x64
    lw $v0, 0x4C($s1)
    sb $zero, 0x37($s1)
    lhu $a0, 0x0($v0)
    ori $v0, $zero, 0xFFFF
    andi $v1, $a0, 0xFFFF
    beq $v1, $v0, 31f
     li $v0, 0x6
    lw $v0, 0x4C($s1)
    sh $a0, 0x50($s1)
    addiu $v0, $v0, 0x2
    j 32f
     sw $v0, 0x4C($s1)
24:
    lhu $v0, 0xCC($s6)
    addiu $v0, $v0, 0x1
    sh $v0, 0xCC($s6)
    lbu $v1, 0xD4($s2)
    sll $v1, $v1, 1
    addu $v1, $v1, $s3
    lui $at, %hi(duo_speak_frames)
    addu $at, $at, $v1
    lbu $v1, %lo(duo_speak_frames)($at)
    andi $v0, $v0, 0xFFFF
    bnel $v0, $v1, 33f
     addiu $s1, $s1, 0x64
    li $v0, 0x6
    sh $zero, 0xCC($s6)
    j 32f
     sb $v0, 0xD0($s4)
25:
    li $v0, 0x7
    sb $v0, 0xD0($s4)
    lbu $v0, 0x42B($s5)
    bnel $s3, $v0, 33f
     addiu $s1, $s1, 0x64
    addiu $v0, $s3, 0x1
    andi $v0, $v0, 0x1
    addu $v0, $s2, $v0
    li $t0, 0x4
    j 32f
     sb $t0, 0xD0($v0)
26:
    lw $v0, 0x41C($s5)
    addiu $s7, $s7, 0x1
    bnel $s7, $v0, 33f
     addiu $s1, $s1, 0x64
    li $t0, 0x5
    li $v0, 0x8
    sb $t0, 0x17($sp)
    sb $v0, 0xD0($s2)
    j 32f
     sb $v0, 0xD1($s2)
27:
    lbu $v0, 0x42A($s5)
    bnel $v0, $zero, 33f
     addiu $s1, $s1, 0x64
    lbu $v0, 0xD4($s2)
    li $v1, 0x1
    lui $t0, %hi(duo_turns_to_player)
    addiu $t0, $t0, %lo(duo_turns_to_player)
    sb $v1, 0xD3($s2)
    sll $v0, $v0, 1
    addu $v0, $v0, $s3
    addu $v0, $v0, $t0
    lbu $v0, 0x0($v0)
    beq $v0, $zero, 28f
     li $v0, 0x2
    j 29f
     sh $zero, 0x32($s1)
28:
    sh $v0, 0x32($s1)
    sb $v1, 0x37($s1)
29:
    li $v0, 0x9
    li $t0, 0xF
    sb $v0, 0xD0($s4)
    j 32f
     sb $t0, 0x17($sp)
30:
    lhu $v0, 0xCC($s6)
    addiu $v0, $v0, 0x1
    sh $v0, 0xCC($s6)
    lbu $v1, 0xD4($s2)
    sll $v1, $v1, 1
    addu $v1, $v1, $s3
    lui $at, %hi(duo_stay_frames)
    addu $at, $at, $v1
    lbu $v1, %lo(duo_stay_frames)($at)
    andi $v0, $v0, 0xFFFF
    bnel $v0, $v1, 33f
     addiu $s1, $s1, 0x64
    li $v0, 0x6
    sh $zero, 0xCC($s6)
31:
    sb $v0, 0xD0($s4)
    sh $zero, 0x50($s1)
32:
    addiu $s1, $s1, 0x64
33:
    addiu $s4, $s4, 0x1
    addiu $s6, $s6, 0x2
    lw $v0, 0x41C($s5)
    addiu $s3, $s3, 0x1
    slt $v0, $s3, $v0
    bne $v0, $zero, 1b
     addiu $fp, $fp, 0x2
34:
    lbu $v0, 0x42A($s5)
    lbu $t0, 0x17($sp)
    or $v0, $v0, $t0
    sb $v0, 0x42A($s5)
    lw $ra, 0x44($sp)
    lw $fp, 0x40($sp)
    lw $s7, 0x3C($sp)
    lw $s6, 0x38($sp)
    lw $s5, 0x34($sp)
    lw $s4, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x48
.section .rodata.DuoTalkUpdate_table, "a", @progbits
DuoTalkUpdate_table:
    .word 2b
    .word 7b
    .word 13b
    .word 18b
    .word 23b
    .word 25b
    .word 26b
    .word 27b
    .word 32b
    .word 30b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b
    .word 32b

# @routine 8002C570 DuoTurnBack
# WHAT IT DOES: Turns both riders back to how they stood in their scene.
# HOW: As they turned to the player; when all are round it restores their movements and faces and ends the talk.
# Entry: the task. Exit: the talk byte, 0 when they are back.
.section .text.DuoTurnBack, "ax", @progbits
.globl DuoTurnBack
DuoTurnBack:
    addiu $sp, $sp, -0x48
    sw $s7, 0x3C($sp)
    addu $s7, $a0, $zero
    sw $ra, 0x40($sp)
    sw $s6, 0x38($sp)
    sw $s5, 0x34($sp)
    sw $s4, 0x30($sp)
    sw $s3, 0x2C($sp)
    sw $s2, 0x28($sp)
    sw $s1, 0x24($sp)
    jal SceneMemory
     sw $s0, 0x20($sp)
    addu $s4, $v0, $zero
    lw $v0, 0x41C($s4)
    addu $s2, $zero, $zero
    blez $v0, 14f
     addu $s1, $zero, $zero
    li $s3, 0x1
    li $s5, 0x2
    li $s6, 0x3
    addu $s0, $s7, $zero
1:
    lh $v1, 0x32($s0)
    beq $v1, $s3, 7f
     slti $v0, $v1, 0x2
    beq $v0, $zero, 2f
     nop
    beq $v1, $zero, 3f
     nop
    j 13f
     nop
2:
    beql $v1, $s5, 13f
     addiu $s2, $s2, 0x1
    beq $v1, $s6, 12f
     nop
    j 13f
     nop
3:
    lh $a0, 0x30($s0)
    jal AngleDistance
     lh $a1, 0x2E($s0)
    addu $a0, $v0, $zero
    sll $v0, $a0, 16
    bgezl $v0, 4f
     sb $zero, 0x36($s0)
    sb $s3, 0x36($s0)
4:
    sra $v0, $v0, 16
    bltzl $v0, 5f
     subu $v0, $zero, $v0
5:
    slti $v0, $v0, 0xAAB
    sh $s5, 0x50($s0)
    bne $v0, $zero, 6f
     sb $s3, 0x37($s0)
    lhu $v0, 0x30($s0)
    lh $a1, 0x2E($s0)
    addiu $v0, $v0, 0x1000
    andi $v0, $v0, 0x1FFF
    sh $v0, 0x30($s0)
    lh $a0, 0x30($s0)
    sh $s3, 0x50($s0)
    jal AngleDistance
     sb $zero, 0x37($s0)
    sll $v0, $v0, 16
    bgezl $v0, 6f
     sb $zero, 0x36($s0)
    sb $s3, 0x36($s0)
6:
    j 13f
     sh $s3, 0x32($s0)
7:
    lh $a0, 0x30($s0)
    jal AngleDistance
     lh $a1, 0x2E($s0)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    bgez $v0, 8f
     addu $v1, $v0, $zero
    subu $v1, $zero, $v1
8:
    slti $v0, $v1, 0xA0
    beq $v0, $zero, 10f
     li $a0, 0xA0
    lh $v0, 0x50($s0)
    beql $v0, $s5, 9f
     sh $zero, 0x50($s0)
9:
    addu $a0, $v1, $zero
    sh $s6, 0x32($s0)
10:
    lbu $v0, 0x36($s0)
    beq $v0, $zero, 11f
     sll $v0, $a0, 16
    sra $v0, $v0, 16
    subu $a0, $zero, $v0
11:
    lhu $v0, 0x30($s0)
    lh $v1, 0x50($s0)
    addu $v0, $v0, $a0
    bne $v1, $s3, 13f
     sh $v0, 0x30($s0)
    lbu $v0, 0x37($s0)
    bnel $v0, $zero, 13f
     sh $zero, 0x50($s0)
    j 13f
     nop
12:
    lbu $v0, 0x37($s0)
    beq $v0, $zero, 13f
     nop
    sh $zero, 0x50($s0)
    addiu $s2, $s2, 0x1
13:
    lw $v0, 0x41C($s4)
    addiu $s1, $s1, 0x1
    slt $v0, $s1, $v0
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0x64
14:
    lw $v1, 0x41C($s4)
    andi $v0, $s2, 0xFF
    bne $v0, $v1, 16f
     addu $s1, $zero, $zero
    lw $v0, 0x41C($s4)
    blez $v0, 16f
     sb $zero, 0x42A($s4)
    addu $s0, $s7, $zero
15:
    lhu $v0, 0x2E($s0)
    lw $a0, 0x0($s0)
    lb $a1, 0x5F($s0)
    lhu $v1, 0x56($s0)
    sh $v0, 0x2C($s0)
    jal ActorSetFace
     sh $v1, 0x50($s0)
    lw $v0, 0x41C($s4)
    addiu $s1, $s1, 0x1
    slt $v0, $s1, $v0
    bne $v0, $zero, 15b
     addiu $s0, $s0, 0x64
16:
    lw $ra, 0x40($sp)
    lw $s7, 0x3C($sp)
    lw $s6, 0x38($sp)
    lw $s5, 0x34($sp)
    lw $s4, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 8002C798 DuoLastRankScript
# WHAT IT DOES: Gives two riders another speech once the player has the last rank.
# HOW: The first of scene 1 gets a short script and a mark over the head, the second of scene 6 only a script.
# Entry: the task, which of the two. Exit: nothing.
.section .text.DuoLastRankScript, "ax", @progbits
.globl DuoLastRankScript
DuoLastRankScript:
    addiu $sp, $sp, -0x30
    addu $a2, $a0, $zero
    sw $ra, 0x28($sp)
    lbu $v0, 0xD4($a2)
    sltiu $v1, $a1, 0x1
    xori $v0, $v0, 0x1
    sltiu $v0, $v0, 0x1
    and $v0, $v0, $v1
    beq $v0, $zero, 1f
     nop
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v1, 0x9($v0)
    li $v0, 0x3
    bne $v1, $v0, 1f
     sll $a0, $a1, 1
    addu $a0, $a0, $a1
    sll $a0, $a0, 3
    addu $a0, $a0, $a1
    sll $a0, $a0, 2
    addu $a0, $a2, $a0
    lui $v0, %hi(duo_script_other)
    addiu $v0, $v0, %lo(duo_script_other)
    sw $v0, 0x4C($a0)
    lbu $v0, 0xD4($a2)
    lui $v1, 0x30                        # 0x00300000
    sw $v1, 0x44($a2)
    sll $v0, $v0, 1
    addu $v0, $v0, $a1
    lui $a3, %hi(duo_stay_frames)
    addu $a3, $a3, $v0
    lbu $a3, %lo(duo_stay_frames)($a3)
    li $a2, 0x1F
    addiu $v0, $a0, 0x40
    sw $v0, 0x10($sp)
    lui $v0, 0x1                         # 0x00010000
    sw $v0, 0x14($sp)
    li $v0, 0x2
    sw $zero, 0x18($sp)
    sw $v0, 0x1C($sp)
    sw $zero, 0x20($sp)
    sw $zero, 0x24($sp)
    lw $a0, 0x0($a0)
    addu $a1, $zero, $zero
    jal PuffMake
     addiu $a3, $a3, -0x4
    j 2f
     nop
1:
    lbu $v0, 0xD4($a2)
    xori $v1, $a1, 0x1
    sltiu $v1, $v1, 0x1
    xori $v0, $v0, 0x6
    sltiu $v0, $v0, 0x1
    and $v0, $v0, $v1
    beq $v0, $zero, 2f
     nop
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v1, 0x9($v0)
    li $v0, 0x3
    bne $v1, $v0, 2f
     sll $v0, $a1, 1
    addu $v0, $v0, $a1
    sll $v0, $v0, 3
    addu $v0, $v0, $a1
    sll $v0, $v0, 2
    addu $v0, $a2, $v0
    lui $v1, %hi(duo_script_usual)
    addiu $v1, $v1, %lo(duo_script_usual)
    sw $v1, 0x4C($v0)
2:
    lw $ra, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30
