# The race's scene: how it is set up, its flow from the start to the goal and
# the results, the pause, the demos, and its end.

.set noreorder
.set noat
.set nomacro

# @routine 8003D560 RaceSceneInit
# WHAT IT DOES: Sets up a race: the course, the mode, the laps, who rides and on what.
# HOW: Copies in the race's code and the course's. The settings give the mode: a story race whose course has a game of its
#   own, a race between players, a demo or the intro. Every rider not chosen by a player comes from the course's table; one
#   that is there twice is changed for a rider not yet taken, by chance. In a race between players the computer riders get
#   boards as good as the best one of the players.
# Entry: nothing. Exit: nothing.
# @table 8009E708 RaceSceneInit_table
.section .text.RaceSceneInit, "ax", @progbits
.globl RaceSceneInit
RaceSceneInit:
    addiu $sp, $sp, -0x88
    lui $a0, 0xA                         # 0x000A0000
    addiu $a0, $a0, -0x90
    lui $a1, 0xB                         # 0x000B0000
    addiu $a1, $a1, -0x4EA0
    lui $a2, %hi(RiderSetState)
    addiu $a2, $a2, %lo(RiderSetState)
    lui $a3, %hi(RiderSetState)
    addiu $a3, $a3, %lo(RiderSetState)
    lui $v0, %hi(race_data)
    addiu $v0, $v0, %lo(race_data)
    sw $v0, 0x10($sp)
    lui $v0, %hi(race_data)
    addiu $v0, $v0, %lo(race_data)
    sw $v0, 0x14($sp)
    lui $v0, %hi(RollerDraw)
    addiu $v0, $v0, %lo(RollerDraw)
    sw $v0, 0x18($sp)
    lui $v0, %hi(RollerDraw)
    addiu $v0, $v0, %lo(RollerDraw)
    sw $v0, 0x1C($sp)
    lui $v0, %hi(RollerDraw)
    addiu $v0, $v0, %lo(RollerDraw)
    sw $ra, 0x80($sp)
    sw $s5, 0x7C($sp)
    sw $s4, 0x78($sp)
    sw $s3, 0x74($sp)
    sw $s2, 0x70($sp)
    sw $s1, 0x6C($sp)
    sw $s0, 0x68($sp)
    jal RomLoadOverlay
     sw $v0, 0x20($sp)
    jal SceneSetMark
     li $a0, 0x37
    jal SceneGetMemory
     li $a0, 0x88
    li $s2, 0x87
    addu $s0, $v0, $zero
    addiu $v0, $s0, 0x87
1:
    sb $zero, 0x0($v0)
    addiu $s2, $s2, -0x1
    bgez $s2, 1b
     addiu $v0, $v0, -0x1
    li $s2, 0x2
    li $v0, 0x7F
    lui $at, %hi(race_result)
    sb $s2, %lo(race_result)($at)
    sb $v0, 0x75($s0)
    sb $s2, 0x79($s0)
    sb $zero, 0x83($s0)
    sb $zero, 0x84($s0)
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    li $v0, 0x7FFF
    sh $v0, 0x58($s0)
    lbu $s1, 0x4($v1)
    li $s3, 0x1
    beq $s1, $s3, 14f
     slti $v0, $s1, 0x2
    beql $v0, $zero, 2f
     li $v0, 0x2
    beq $s1, $zero, 3f
     nop
    j 21f
     nop
2:
    beq $s1, $v0, 15f
     li $v0, 0x3
    beq $s1, $v0, 20f
     nop
    j 21f
     nop
3:
    lbu $v0, 0x7($v1)
    sb $v0, 0x5C($s0)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x19($v0)
    addiu $v0, $v0, -0x1
    sb $v0, 0x74($s0)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v1, 0x5C($s0)
    lbu $v0, 0x24($v0)
    addiu $v1, $v1, -0x3
    sb $v0, 0x86($s0)
    sltiu $v0, $v1, 0xD
    beq $v0, $zero, 4f
     sll $v0, $v1, 2
    lui $at, %hi(RaceSceneInit_table)
    addu $at, $at, $v0
    lw $v0, %lo(RaceSceneInit_table)($at)
    jr $v0
     nop
4:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x8($v0)
    sb $v0, 0x5D($s0)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $a0, 0x86($s0)
    lbu $v1, 0x8($v0)
    li $v0, 0x4
    sb $v0, 0x5E($s0)
    beq $a0, $zero, 21f
     sb $v1, 0x5F($s0)
    li $v0, 0x1
    j 21f
     sb $v0, 0x83($s0)
5:
    li $v0, 0x1
    sb $v0, 0x7A($s0)
    sb $v0, 0x5D($s0)
    sb $v0, 0x5F($s0)
    j 12f
     li $v0, 0x2
6:
    li $v1, 0x2
    li $v0, 0x1
    sb $v1, 0x7A($s0)
    sb $v0, 0x5D($s0)
    sb $v0, 0x5F($s0)
    sb $v1, 0x5E($s0)
    j 21f
     sb $zero, 0x74($s0)
7:
    li $v0, 0x3
    sb $v0, 0x7A($s0)
    li $v0, 0x1
    sb $v0, 0x5D($s0)
    sb $v0, 0x5F($s0)
    j 12f
     li $v0, 0x2
8:
    j 11f
     li $v0, 0x4
9:
    j 11f
     li $v0, 0x5
10:
    li $v0, 0x6
11:
    sb $v0, 0x7A($s0)
    li $v0, 0x1
    sb $v0, 0x5D($s0)
    sb $v0, 0x5F($s0)
12:
    sb $v0, 0x5E($s0)
    j 21f
     sb $zero, 0x74($s0)
13:
    li $v0, 0x9
    li $v1, 0x1
    sb $v0, 0x7A($s0)
    li $v0, 0x2
    sb $v1, 0x5D($s0)
    sb $v1, 0x5F($s0)
    sb $v0, 0x5E($s0)
    sb $v1, 0x74($s0)
    j 21f
     sb $v1, 0x7B($s0)
14:
    lbu $v0, 0x7($v1)
    sb $v0, 0x5C($s0)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x19($v0)
    li $v1, 0x8
    sb $v1, 0x7A($s0)
    addiu $v0, $v0, -0x1
    sb $v0, 0x74($s0)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x8($v0)
    sb $v0, 0x5D($s0)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v1, 0x8($v0)
    li $v0, 0x4
    sb $v0, 0x5E($s0)
    li $v0, 0x1
    sb $v0, 0x7B($s0)
    sb $v1, 0x5F($s0)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x1F($v0)
    sb $v0, 0x83($s0)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x20($v0)
    j 21f
     sb $v0, 0x84($s0)
15:
    jal RandomRestart
     nop
    li $v0, 0xA
    sb $v0, 0x7A($s0)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x5($v0)
    andi $v1, $v0, 0xFF
    beq $v1, $s3, 18f
     sb $v0, 0x7F($s0)
    slti $v0, $v1, 0x2
    beq $v0, $zero, 16f
     nop
    beq $v1, $zero, 17f
     li $v0, 0x1
    j 21f
     nop
16:
    beq $v1, $s1, 19f
     li $v0, 0x5
    j 21f
     nop
17:
    sb $v0, 0x5D($s0)
    sb $v0, 0x5F($s0)
    li $v0, 0x4
    sb $zero, 0x5C($s0)
    sb $s2, 0x74($s0)
    j 21f
     sb $v0, 0x5E($s0)
18:
    li $v0, 0x1
    sb $v0, 0x5C($s0)
    li $v0, 0x4
    sb $s2, 0x74($s0)
    sb $s2, 0x5D($s0)
    sb $s2, 0x5F($s0)
    j 21f
     sb $v0, 0x5E($s0)
19:
    sb $v0, 0x5C($s0)
    li $v0, 0x4
    sb $s2, 0x74($s0)
    sb $v0, 0x5D($s0)
    sb $v0, 0x5F($s0)
    j 21f
     sb $v0, 0x5E($s0)
20:
    jal RandomRestart
     nop
    sb $zero, 0x7F($s0)
    lbu $v1, 0x7F($s0)
    li $v0, 0xB
    sb $v0, 0x7A($s0)
    li $v0, 0x4
    sb $s2, 0x5C($s0)
    sb $s2, 0x74($s0)
    sb $v0, 0x5F($s0)
    sb $v0, 0x5E($s0)
    slti $v0, $v1, 0x2
    beq $v0, $zero, 21f
     nop
    bltz $v1, 21f
     ori $a2, $zero, 0xB8E0
    lui $a0, 0x41                        # 0x00410000
    addiu $a0, $a0, -0x1790
    lui $a1, 0x41                        # 0x00410000
    addiu $a1, $a1, 0x4CF0
    li $v0, 0x1
    jal LoadPacked
     sb $v0, 0x5D($s0)
    sw $v0, 0x14($s0)
21:
    lbu $v1, 0x5C($s0)
    sll $v0, $v1, 3
    addu $v0, $v0, $v1
    sll $v1, $v0, 2
    lui $a0, %hi(course_overlays)
    addu $a0, $a0, $v1
    lw $a0, %lo(course_overlays)($a0)
    beq $a0, $zero, 22f
     nop
    lui $v0, %hi(course_overlays+0x10)
    addu $v0, $v0, $v1
    lw $v0, %lo(course_overlays+0x10)($v0)
    lui $a1, %hi(course_overlays+0x4)
    addu $a1, $a1, $v1
    lw $a1, %lo(course_overlays+0x4)($a1)
    lui $a2, %hi(course_overlays+0x8)
    addu $a2, $a2, $v1
    lw $a2, %lo(course_overlays+0x8)($a2)
    lui $a3, %hi(course_overlays+0xC)
    addu $a3, $a3, $v1
    lw $a3, %lo(course_overlays+0xC)($a3)
    sw $v0, 0x10($sp)
    lbu $v1, 0x5C($s0)
    sll $v0, $v1, 3
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    lui $at, %hi(course_overlays+0x14)
    addu $at, $at, $v0
    lw $v0, %lo(course_overlays+0x14)($at)
    sw $v0, 0x14($sp)
    lbu $v1, 0x5C($s0)
    sll $v0, $v1, 3
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    lui $at, %hi(course_overlays+0x18)
    addu $at, $at, $v0
    lw $v0, %lo(course_overlays+0x18)($at)
    sw $v0, 0x18($sp)
    lbu $v1, 0x5C($s0)
    sll $v0, $v1, 3
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    lui $at, %hi(course_overlays+0x1C)
    addu $at, $at, $v0
    lw $v0, %lo(course_overlays+0x1C)($at)
    sw $v0, 0x1C($sp)
    lbu $v1, 0x5C($s0)
    sll $v0, $v1, 3
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    lui $at, %hi(course_overlays+0x20)
    addu $at, $at, $v0
    lw $v0, %lo(course_overlays+0x20)($at)
    jal RomLoadOverlay
     sw $v0, 0x20($sp)
22:
    jal TaskGetBlock
     li $a0, 0x1D8
    lbu $v1, 0x5D($s0)
    sw $v0, 0x0($s0)
    sll $a0, $v1, 4
    subu $a0, $a0, $v1
    sll $a0, $a0, 2
    subu $a0, $a0, $v1
    jal TaskGetBlock
     sll $a0, $a0, 3
    lbu $v1, 0x5D($s0)
    sw $v0, 0x4($s0)
    sll $a0, $v1, 4
    subu $a0, $a0, $v1
    sll $a0, $a0, 2
    subu $a0, $a0, $v1
    jal TaskGetBlock
     sll $a0, $a0, 3
    lbu $v1, 0x5D($s0)
    sw $v0, 0x8($s0)
    sll $a0, $v1, 4
    subu $a0, $a0, $v1
    sll $a0, $a0, 2
    subu $a0, $a0, $v1
    jal TaskGetBlock
     sll $a0, $a0, 3
    lbu $v1, 0x5E($s0)
    sw $v0, 0xC($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $a0, $v0, 7
    subu $a0, $a0, $v0
    jal TaskGetBlock
     sll $a0, $a0, 3
    lbu $v1, 0x5E($s0)
    addu $s2, $zero, $zero
    blez $v1, 25f
     sw $v0, 0x10($s0)
    addu $a0, $zero, $zero
23:
    lw $v0, 0x10($s0)
    li $v1, 0xBE7
    addu $v0, $v0, $a0
    addiu $v0, $v0, 0xBE7
24:
    sb $zero, 0x0($v0)
    addiu $v1, $v1, -0x1
    bgez $v1, 24b
     addiu $v0, $v0, -0x1
    lw $v0, 0x10($s0)
    addu $v0, $a0, $v0
    sb $s2, 0xBB8($v0)
    addu $v0, $s0, $s2
    sb $s2, 0x64($v0)
    lbu $v0, 0x5E($s0)
    addiu $s2, $s2, 0x1
    slt $v0, $s2, $v0
    bne $v0, $zero, 23b
     addiu $a0, $a0, 0xBE8
25:
    li $s2, 0xB
    addiu $v0, $sp, 0x33
26:
    sb $zero, 0x0($v0)
    addiu $s2, $s2, -0x1
    bgez $s2, 26b
     addiu $v0, $v0, -0x1
    lbu $v0, 0x7A($s0)
    sltiu $v0, $v0, 0x9
    beq $v0, $zero, 28f
     nop
    lbu $v0, 0x5F($s0)
    blez $v0, 28f
     addu $s2, $zero, $zero
    addu $a0, $zero, $zero
27:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lw $v1, 0x10($s0)
    addu $v0, $v0, $s2
    lbu $v0, 0x9($v0)
    addu $v1, $a0, $v1
    sb $v0, 0xBB9($v1)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lw $v1, 0x10($s0)
    addu $v0, $v0, $s2
    lbu $v0, 0x15($v0)
    addu $v1, $a0, $v1
    sb $v0, 0xBBA($v1)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lw $v1, 0x10($s0)
    addu $v0, $v0, $s2
    lbu $v0, 0xD($v0)
    addu $v1, $a0, $v1
    sb $v0, 0xBBB($v1)
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lw $v1, 0x10($s0)
    addu $v0, $v0, $s2
    lbu $v0, 0x11($v0)
    addu $v1, $a0, $v1
    sb $v0, 0xBBC($v1)
    lbu $v0, 0x5F($s0)
    addiu $s2, $s2, 0x1
    slt $v0, $s2, $v0
    bne $v0, $zero, 27b
     addiu $a0, $a0, 0xBE8
28:
    lbu $s2, 0x5F($s0)
    lbu $v0, 0x5E($s0)
    slt $v0, $s2, $v0
    beq $v0, $zero, 30f
     li $a1, 0x1
    lui $a2, %hi(course_opponents)
    addiu $a2, $a2, %lo(course_opponents)
    sll $v1, $s2, 1
    addu $v1, $v1, $s2
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $a0, $v0, 3
29:
    lbu $v0, 0x5C($s0)
    lw $v1, 0x10($s0)
    sll $v0, $v0, 2
    addu $v0, $v0, $a2
    addu $v0, $v0, $s2
    lbu $v0, 0x0($v0)
    addu $v1, $a0, $v1
    sb $v0, 0xBB9($v1)
    lbu $v1, 0x5C($s0)
    lw $v0, 0x10($s0)
    lui $at, %hi(course_opponent_dress)
    addu $at, $at, $v1
    lbu $v1, %lo(course_opponent_dress)($at)
    addu $v0, $a0, $v0
    sb $v1, 0xBBA($v0)
    lw $v0, 0x10($s0)
    addu $v0, $a0, $v0
    sb $a1, 0xBC7($v0)
    lw $v0, 0x10($s0)
    addu $v0, $a0, $v0
    sb $a1, 0xBDA($v0)
    lbu $v0, 0x5E($s0)
    addiu $s2, $s2, 0x1
    slt $v0, $s2, $v0
    bne $v0, $zero, 29b
     addiu $a0, $a0, 0xBE8
30:
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $a0, 0x4($v0)
    li $a1, 0x1
    beq $a0, $a1, 49f
     slti $v0, $a0, 0x2
    beql $v0, $zero, 31f
     li $v0, 0x2
    beq $a0, $zero, 32f
     li $v0, 0x7
    j 49f
     nop
31:
    beq $a0, $v0, 38f
     li $v0, 0x3
    beql $a0, $v0, 45f
     addu $s2, $zero, $zero
    j 49f
     nop
32:
    lbu $v1, 0x5C($s0)
    beq $v1, $v0, 34f
     slti $v0, $v1, 0x8
    beq $v0, $zero, 33f
     li $v0, 0x3
    beq $v1, $v0, 35f
     li $v0, 0x2
    j 49f
     nop
33:
    li $v0, 0xB
    beq $v1, $v0, 36f
     li $v0, 0xF
    beq $v1, $v0, 37f
     nop
    j 49f
     nop
34:
    lw $v1, 0x10($s0)
    li $v0, 0x1
    sb $v0, 0x17C1($v1)
    lw $v1, 0x10($s0)
    li $v0, 0x9
    j 49f
     sb $v0, 0x17A1($v1)
35:
    lw $v1, 0x10($s0)
    sb $v0, 0x17C1($v1)
    lw $v1, 0x10($s0)
    li $v0, 0xA
    j 49f
     sb $v0, 0x17A1($v1)
36:
    lw $v1, 0x10($s0)
    li $v0, 0x3
    sb $v0, 0x17C1($v1)
    lw $v1, 0x10($s0)
    li $v0, 0xB
    j 49f
     sb $v0, 0x17A1($v1)
37:
    lw $v0, 0x10($s0)
    sb $zero, 0xBB9($v0)
    lw $v0, 0x10($s0)
    sb $zero, 0xBBA($v0)
    lw $v0, 0x10($s0)
    sb $zero, 0xBBB($v0)
    lw $v0, 0x10($s0)
    j 49f
     sb $zero, 0xBBC($v0)
38:
    lbu $v1, 0x7F($s0)
    beq $v1, $a1, 41f
     slti $v0, $v1, 0x2
    beq $v0, $zero, 39f
     nop
    beq $v1, $zero, 40f
     nop
    j 49f
     nop
39:
    beql $v1, $a0, 43f
     addu $s2, $zero, $zero
    j 49f
     nop
40:
    lw $v0, 0x10($s0)
    sb $zero, 0xBB9($v0)
    lw $v0, 0x10($s0)
    sb $zero, 0xBBA($v0)
    lw $v0, 0x10($s0)
    sb $zero, 0xBBB($v0)
    lw $v0, 0x10($s0)
    sb $zero, 0xBBC($v0)
    lw $v1, 0x10($s0)
    li $v0, 0x1
    sb $v0, 0xBE3($v1)
    lw $v0, 0x10($s0)
    j 49f
     sb $zero, 0xBE4($v0)
41:
    addu $s2, $zero, $zero
    li $a1, 0x1
42:
    lw $a0, 0x10($s0)
    sll $v0, $s2, 1
    addu $v0, $v0, $s2
    sll $v1, $v0, 7
    subu $v1, $v1, $v0
    sll $v1, $v1, 3
    addu $a0, $v1, $a0
    sb $s2, 0xBB9($a0)
    lw $v0, 0x10($s0)
    addu $v0, $v1, $v0
    sb $a1, 0xBBA($v0)
    lw $v0, 0x10($s0)
    addu $v0, $v1, $v0
    sb $zero, 0xBBB($v0)
    lw $v0, 0x10($s0)
    addu $v0, $v1, $v0
    sb $s2, 0xBBC($v0)
    lw $v0, 0x10($s0)
    addu $v0, $v1, $v0
    sb $a1, 0xBE3($v0)
    lw $a0, 0x10($s0)
    addiu $v0, $s2, 0x1
    addu $s2, $v0, $zero
    slti $v0, $s2, 0x2
    addu $v1, $v1, $a0
    bne $v0, $zero, 42b
     sb $s2, 0xBE4($v1)
    j 49f
     nop
43:
    li $a1, 0x1
    addu $a0, $zero, $zero
44:
    lw $v0, 0x10($s0)
    addu $v0, $a0, $v0
    sb $s2, 0xBB9($v0)
    lw $v0, 0x10($s0)
    addu $v0, $a0, $v0
    sb $a1, 0xBBA($v0)
    lw $v0, 0x10($s0)
    addu $v0, $a0, $v0
    sb $zero, 0xBBB($v0)
    lw $v0, 0x10($s0)
    addu $v0, $a0, $v0
    sb $s2, 0xBBC($v0)
    lw $v0, 0x10($s0)
    addu $v0, $a0, $v0
    sb $a1, 0xBE3($v0)
    lw $v0, 0x10($s0)
    addiu $v1, $s2, 0x3
    addiu $s2, $s2, 0x1
    addu $v0, $a0, $v0
    sb $v1, 0xBE4($v0)
    slti $v0, $s2, 0x4
    bne $v0, $zero, 44b
     addiu $a0, $a0, 0xBE8
    j 49f
     nop
45:
    lw $v0, 0x10($s0)
    li $a3, 0x3
    sb $zero, 0xBB9($v0)
    lw $v1, 0x10($s0)
    li $a2, 0x2
    li $v0, 0x3
    sb $v0, 0x17A1($v1)
    lw $v1, 0x10($s0)
    li $a1, 0x1
    li $v0, 0x5
    sb $v0, 0x2389($v1)
    lw $v1, 0x10($s0)
    addu $a0, $zero, $zero
    li $v0, 0x2
    sb $v0, 0x2F71($v1)
46:
    lw $v0, 0x10($s0)
    addu $v0, $a0, $v0
    sb $zero, 0xBBA($v0)
    lw $v0, 0x10($s0)
    addu $v0, $a0, $v0
    sb $zero, 0xBBB($v0)
    lw $v0, 0x10($s0)
    addu $v0, $a0, $v0
    sb $s2, 0xBBC($v0)
    lw $v0, 0x10($s0)
    addiu $v1, $s2, 0x7
    addu $v0, $a0, $v0
    sb $v1, 0xBE4($v0)
    lbu $v0, 0x7F($s0)
    bne $v0, $a3, 47f
     nop
    lw $v0, 0x10($s0)
    addu $v0, $a0, $v0
    j 48f
     sb $a2, 0xBE3($v0)
47:
    lw $v0, 0x10($s0)
    addu $v0, $a0, $v0
    sb $a1, 0xBE3($v0)
48:
    addiu $s2, $s2, 0x1
    slti $v0, $s2, 0x4
    bne $v0, $zero, 46b
     addiu $a0, $a0, 0xBE8
49:
    lbu $v0, 0x5E($s0)
    blez $v0, 51f
     addu $s2, $zero, $zero
    addiu $a1, $sp, 0x28
    addu $a0, $zero, $zero
50:
    lw $v0, 0x10($s0)
    addu $v0, $a0, $v0
    lbu $v1, 0xBB9($v0)
    addu $v1, $a1, $v1
    lbu $v0, 0x0($v1)
    addiu $v0, $v0, 0x1
    sb $v0, 0x0($v1)
    lbu $v0, 0x5E($s0)
    addiu $s2, $s2, 0x1
    slt $v0, $s2, $v0
    bne $v0, $zero, 50b
     addiu $a0, $a0, 0xBE8
51:
    lbu $s2, 0x5F($s0)
    lbu $v0, 0x5E($s0)
    slt $v0, $s2, $v0
    beq $v0, $zero, 57f
     sll $v1, $s2, 1
    addiu $s4, $sp, 0x28
    addiu $s5, $sp, 0x38
    addu $v1, $v1, $s2
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $s3, $v0, 3
52:
    lw $v0, 0x10($s0)
    addu $v0, $s3, $v0
    lbu $v0, 0xBB9($v0)
    addu $a0, $s4, $v0
    lbu $v1, 0x0($a0)
    sltiu $v0, $v1, 0x2
    bne $v0, $zero, 56f
     addiu $v0, $v1, -0x1
    sb $v0, 0x0($a0)
    addu $s1, $zero, $zero
    addu $v1, $zero, $zero
    addu $a0, $s4, $zero
53:
    lbu $v0, 0x0($a0)
    bnel $v0, $zero, 54f
     addiu $v1, $v1, 0x1
    andi $v0, $s1, 0xFF
    addu $v0, $s5, $v0
    sb $v1, 0x0($v0)
    addiu $s1, $s1, 0x1
    addiu $v1, $v1, 0x1
54:
    slti $v0, $v1, 0x6
    bne $v0, $zero, 53b
     addiu $a0, $a0, 0x1
    jal RandomNext
     nop
    andi $v0, $v0, 0xFF
    andi $v1, $s1, 0xFF
    divu $zero, $v0, $v1
    bne $v1, $zero, 55f
     nop
    break 7
55:
    mfhi $v1
    lw $v0, 0x10($s0)
    addu $v1, $s5, $v1
    lbu $v1, 0x0($v1)
    addu $v0, $s3, $v0
    sb $v1, 0xBB9($v0)
    lw $v0, 0x10($s0)
    addu $v0, $s3, $v0
    lbu $v1, 0xBB9($v0)
    addu $v1, $s4, $v1
    lbu $v0, 0x0($v1)
    addiu $v0, $v0, 0x1
    sb $v0, 0x0($v1)
56:
    lbu $v0, 0x5E($s0)
    addiu $s2, $s2, 0x1
    slt $v0, $s2, $v0
    bne $v0, $zero, 52b
     addiu $s3, $s3, 0xBE8
    lbu $s2, 0x5F($s0)
57:
    lbu $v0, 0x5E($s0)
    slt $v0, $s2, $v0
    beq $v0, $zero, 66f
     sll $v1, $s2, 1
    li $t0, 0x1
    li $a3, 0x5
    li $t2, 0x7
    li $t1, 0x8
    addu $v1, $v1, $s2
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $a2, $v0, 3
58:
    lw $v0, 0x10($s0)
    addu $a1, $a2, $v0
    lbu $v1, 0xBB9($a1)
    sltiu $v0, $v1, 0x6
    beq $v0, $zero, 61f
     sll $v1, $v1, 2
    lbu $a0, 0x5C($s0)
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 3
    addu $v1, $v1, $v0
    lui $v0, %hi(course_opponent_boards)
    addu $v0, $v0, $v1
    lbu $v0, %lo(course_opponent_boards)($v0)
    sb $v0, 0xBBB($a1)
    lw $a1, 0x10($s0)
    lbu $a0, 0x5C($s0)
    addu $a1, $a2, $a1
    lbu $v1, 0xBB9($a1)
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 3
    sll $v1, $v1, 2
    addu $v1, $v1, $v0
    lui $v0, %hi(course_opponent_boards+0x1)
    addu $v0, $v0, $v1
    lbu $v0, %lo(course_opponent_boards+0x1)($v0)
    sb $v0, 0xBBC($a1)
    lbu $v0, 0x5F($s0)
    bne $v0, $t0, 59f
     nop
    lw $a1, 0x10($s0)
    lbu $a0, 0x5C($s0)
    addu $a1, $a2, $a1
    lbu $v1, 0xBB9($a1)
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 3
    sll $v1, $v1, 2
    addu $v1, $v1, $v0
    lui $v0, %hi(course_opponent_boards+0x2)
    addu $v0, $v0, $v1
    lbu $v0, %lo(course_opponent_boards+0x2)($v0)
    j 60f
     sb $v0, 0xBDD($a1)
59:
    lw $a1, 0x10($s0)
    lbu $a0, 0x5C($s0)
    addu $a1, $a2, $a1
    lbu $v1, 0xBB9($a1)
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 3
    sll $v1, $v1, 2
    addu $v1, $v1, $v0
    lui $v0, %hi(course_opponent_boards+0x3)
    addu $v0, $v0, $v1
    lbu $v0, %lo(course_opponent_boards+0x3)($v0)
    sb $v0, 0xBDD($a1)
60:
    lbu $v0, 0x86($s0)
    beq $v0, $zero, 65f
     li $v1, 0x2
    lw $v0, 0x10($s0)
    addu $v0, $a2, $v0
    bne $s2, $t0, 64f
     sb $v1, 0xBBB($v0)
    lbu $v0, 0x5C($s0)
    lw $v1, 0x10($s0)
    lui $at, %hi(boss_race_boards)
    addu $at, $at, $v0
    lbu $v0, %lo(boss_race_boards)($at)
    j 64f
     sb $v0, 0x17A3($v1)
61:
    li $v0, 0xD
    sb $v0, 0xBBB($a1)
    lw $v0, 0x10($s0)
    addu $v0, $a2, $v0
    sb $a3, 0xBBC($v0)
    lw $v0, 0x10($s0)
    addu $v0, $a2, $v0
    sb $t2, 0xBDD($v0)
    lbu $v0, 0x7A($s0)
    bne $v0, $t1, 62f
     nop
    lw $v0, 0x10($s0)
    addu $v0, $a2, $v0
    sb $a3, 0xBDD($v0)
62:
    lw $v0, 0x10($s0)
    addu $a0, $a2, $v0
    lbu $v1, 0xBB9($a0)
    li $v0, 0x6
    beq $v1, $v0, 64f
     li $v0, 0x9
    sb $v0, 0xBBB($a0)
    lbu $v0, 0x7A($s0)
    bne $v0, $t1, 63f
     nop
    lw $v0, 0x10($s0)
    addu $v0, $a2, $v0
    j 64f
     sb $a3, 0xBDD($v0)
63:
    lw $v0, 0x10($s0)
    addu $v0, $a2, $v0
    sb $zero, 0xBDD($v0)
    lw $v0, 0x10($s0)
    addu $v0, $a2, $v0
    sb $t0, 0xBBB($v0)
64:
    lbu $v0, 0x86($s0)
    beq $v0, $zero, 65f
     nop
    lw $v0, 0x10($s0)
    addu $v0, $a2, $v0
    sb $t2, 0xBDD($v0)
65:
    lbu $v0, 0x5E($s0)
    addiu $s2, $s2, 0x1
    slt $v0, $s2, $v0
    bne $v0, $zero, 58b
     addiu $a2, $a2, 0xBE8
66:
    lbu $v1, 0x7A($s0)
    li $v0, 0x8
    bne $v1, $v0, 77f
     li $v0, 0x28
    lbu $v0, 0x5F($s0)
    addu $a3, $zero, $zero
    blez $v0, 69f
     addu $s2, $zero, $zero
    addu $a1, $v0, $zero
    lw $a0, 0x10($s0)
67:
    lbu $v0, 0xBBB($a0)
    lui $v1, %hi(board_ranks)
    addu $v1, $v1, $v0
    lbu $v1, %lo(board_ranks)($v1)
    sltu $v0, $a3, $v1
    bnel $v0, $zero, 68f
     addu $a3, $v1, $zero
68:
    addiu $s2, $s2, 0x1
    slt $v0, $s2, $a1
    bne $v0, $zero, 67b
     addiu $a0, $a0, 0xBE8
69:
    lbu $s2, 0x5F($s0)
    lbu $v0, 0x5E($s0)
    slt $v0, $s2, $v0
    beq $v0, $zero, 76f
     sll $v1, $s2, 1
    li $t3, 0x4
    li $t2, 0x10
    li $t1, 0x5
    li $t0, 0x11
    andi $a2, $a3, 0xFF
    sltiu $t4, $a2, 0x3
    lui $t7, 0xAAAA                      # 0xAAAAAAAB
    ori $t7, $t7, 0xAAAB
    li $t6, 0x3
    li $t5, 0x9
    addu $v1, $v1, $s2
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $a1, $v0, 3
70:
    lw $v0, 0x10($s0)
    addu $a0, $a1, $v0
    lbu $v1, 0xBBB($a0)
    sltiu $v0, $v1, 0x9
    bne $v0, $zero, 71f
     nop
    beql $a2, $t3, 74f
     sb $t2, 0xBBB($a0)
    j 74f
     nop
71:
    beq $t4, $zero, 72f
     multu $v1, $t7
    mfhi $t8
    srl $v1, $t8, 1
    andi $v1, $v1, 0xFF
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    addu $v0, $a3, $v0
    j 75f
     sb $v0, 0xBBB($a0)
72:
    beql $a2, $t6, 73f
     sb $t5, 0xBBB($a0)
73:
    bne $a2, $t3, 74f
     nop
    lw $v0, 0x10($s0)
    addu $v0, $a1, $v0
    sb $t2, 0xBBB($v0)
74:
    bne $a2, $t1, 75f
     nop
    lw $v0, 0x10($s0)
    addu $v0, $a1, $v0
    sb $t0, 0xBBB($v0)
75:
    lbu $v0, 0x5E($s0)
    addiu $s2, $s2, 0x1
    slt $v0, $s2, $v0
    bne $v0, $zero, 70b
     addiu $a1, $a1, 0xBE8
76:
    lbu $v1, 0x7A($s0)
    li $v0, 0x28
77:
    sb $v0, 0x5B($s0)
    li $v0, 0x2
    beq $v1, $v0, 80f
     slti $v0, $v1, 0x3
    beq $v0, $zero, 78f
     li $v0, 0x1
    beq $v1, $v0, 82f
     li $a0, 0x50
    j 79f
     li $a1, 0x1E
78:
    li $v0, 0x3
    beq $v1, $v0, 81f
     li $v0, 0x5
    beq $v1, $v0, 83f
     li $a0, 0x50
    li $a1, 0x1E
79:
    li $a2, 0x50
    li $a3, 0x28
    li $v0, 0xA
    sw $v0, 0x10($sp)
    sw $v0, 0x14($sp)
    sw $v0, 0x18($sp)
    j 85f
     sw $v0, 0x1C($sp)
80:
    li $a0, 0x50
    li $a1, 0x1E
    li $a2, 0x50
    li $a3, 0x28
    li $v0, 0xA
    sw $v0, 0x10($sp)
    li $v0, 0x1E
    j 84f
     sw $v0, 0x14($sp)
81:
    li $a0, 0x50
82:
    li $a1, 0x1E
    li $a2, 0x50
    li $a3, 0x3C
    li $v0, 0xA
    sw $v0, 0x10($sp)
    li $v0, 0x14
    sw $v0, 0x14($sp)
    sw $zero, 0x18($sp)
    jal SceneMakeTasks
     sw $zero, 0x1C($sp)
    li $v0, 0x3C
    j 86f
     sb $v0, 0x5B($s0)
83:
    li $a1, 0x1E
    li $a2, 0x50
    li $a3, 0x28
    li $v0, 0x1E
    sw $v0, 0x10($sp)
    sw $zero, 0x14($sp)
84:
    sw $zero, 0x18($sp)
    sw $zero, 0x1C($sp)
85:
    jal SceneMakeTasks
     nop
86:
    li $v0, 0x1
    lui $at, %hi(reset_seen)
    sb $v0, %lo(reset_seen)($at)
    addu $a0, $zero, $zero
    li $a1, 0xFF
    jal ViewFade
     addu $a2, $zero, $zero
    lui $a0, %hi(RaceSceneMakeViews)
    jal SceneRunStep
     addiu $a0, $a0, %lo(RaceSceneMakeViews)
    lw $ra, 0x80($sp)
    lw $s5, 0x7C($sp)
    lw $s4, 0x78($sp)
    lw $s3, 0x74($sp)
    lw $s2, 0x70($sp)
    lw $s1, 0x6C($sp)
    lw $s0, 0x68($sp)
    jr $ra
     addiu $sp, $sp, 0x88
.section .rodata.RaceSceneInit_table, "a", @progbits
RaceSceneInit_table:
    .word 6b
    .word 4b
    .word 4b
    .word 4b
    .word 5b
    .word 4b
    .word 4b
    .word 4b
    .word 7b
    .word 8b
    .word 9b
    .word 10b
    .word 13b

# @routine 8003E4F0 RaceSceneMakeViews
# WHAT IT DOES: Makes the race's views and divides the screen among the people playing.
# HOW: Each has three, one drawn over the other: the sky, the course, the display. Two players have halves, three and four quarters.
#   The course's record gives the light and the haze.
# Entry: nothing. Exit: nothing.
.section .text.RaceSceneMakeViews, "ax", @progbits
.globl RaceSceneMakeViews
RaceSceneMakeViews:
    addiu $sp, $sp, -0x80
    sw $ra, 0x4C($sp)
    sw $fp, 0x48($sp)
    sw $s7, 0x44($sp)
    sw $s6, 0x40($sp)
    sw $s5, 0x3C($sp)
    sw $s4, 0x38($sp)
    sw $s3, 0x34($sp)
    sw $s2, 0x30($sp)
    sw $s1, 0x2C($sp)
    sw $s0, 0x28($sp)
    sdc1 $f30, 0x78($sp)
    sdc1 $f28, 0x70($sp)
    sdc1 $f26, 0x68($sp)
    sdc1 $f24, 0x60($sp)
    sdc1 $f22, 0x58($sp)
    sdc1 $f20, 0x50($sp)
    jal SceneMemory
     addu $s5, $zero, $zero
    addu $s3, $v0, $zero
    jal CourseFactsFind
     lbu $a0, 0x5C($s3)
    li $a0, 0x60
    li $a1, 0x1400
    jal SoundSetReach
     addu $s2, $v0, $zero
    sw $zero, 0x10($sp)
    lw $a0, 0x0($s3)
    addu $a1, $zero, $zero
    li $a2, 0xC
    jal ViewAdd
     li $a3, 0x1E
    li $v0, -0x78
    sw $v0, 0x10($sp)
    li $v0, 0xA0
    sw $v0, 0x14($sp)
    li $v0, 0x78
    sw $v0, 0x18($sp)
    lw $a0, 0x0($s3)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal ViewSetPlace
     li $a3, -0xA0
    lbu $v0, 0x5D($s3)
    blez $v0, 6f
     nop
    li $s7, 0x1
    li $s6, 0xB
    li $s4, 0x64
    addu $s1, $zero, $zero
1:
    addu $a1, $zero, $zero
    lw $a0, 0xC($s3)
    addiu $a2, $s5, 0x4
    andi $a2, $a2, 0xFFFF
    li $a3, 0x5
    sw $s7, 0x10($sp)
    jal ViewAdd
     addu $a0, $a0, $s1
    lw $a0, 0x8($s3)
    lw $a1, 0xC($s3)
    andi $a2, $s5, 0xFFFF
    li $a3, 0xA
    sw $s7, 0x10($sp)
    addu $a0, $a0, $s1
    jal ViewAdd
     addu $a1, $a1, $s1
    lw $a0, 0x4($s3)
    lw $a1, 0x8($s3)
    addiu $a2, $s5, 0x8
    andi $a2, $a2, 0xFFFF
    li $a3, 0x14
    sw $zero, 0x10($sp)
    addu $a0, $a0, $s1
    jal ViewAdd
     addu $a1, $a1, $s1
    lw $a0, 0x8($s3)
    andi $s0, $s4, 0xFFFF
    addu $a1, $s0, $zero
    jal ViewSetGroup
     addu $a0, $a0, $s1
    lw $a0, 0xC($s3)
    addu $a1, $s0, $zero
    jal ViewSetGroup
     addu $a0, $a0, $s1
    lbu $v0, 0x7A($s3)
    bne $v0, $s6, 2f
     addu $a0, $s0, $zero
    lui $a2, %hi(intro_light)
    addiu $a2, $a2, %lo(intro_light)
    lui $a3, %hi(intro_shade)
    addiu $a3, $a3, %lo(intro_shade)
    j 3f
     li $a1, 0x1
2:
    li $a1, 0x1
    addiu $a2, $s2, 0x18
    addiu $a3, $s2, 0x20
3:
    jal ViewGroupSetLights
     nop
    lbu $v0, 0x5C($s3)
    beq $v0, $s6, 4f
     andi $a0, $s4, 0xFFFF
    lbu $a3, 0x24($s2)
    lbu $v0, 0x25($s2)
    sw $v0, 0x10($sp)
    lbu $v0, 0x26($s2)
    j 5f
     li $a1, 0x3E3
4:
    lbu $a3, 0x24($s2)
    lbu $v0, 0x25($s2)
    sw $v0, 0x10($sp)
    lbu $v0, 0x26($s2)
    li $a1, 0x384
5:
    li $a2, 0x3E7
    jal ViewGroupSetFog
     sw $v0, 0x14($sp)
    addiu $s4, $s4, 0x1
    lbu $v0, 0x5D($s3)
    addiu $s5, $s5, 0x1
    slt $v0, $s5, $v0
    bne $v0, $zero, 1b
     addiu $s1, $s1, 0x1D8
6:
    lbu $v1, 0x5D($s3)
    li $v0, 0x2
    beq $v1, $v0, 11f
     slti $v0, $v1, 0x3
    beq $v0, $zero, 7f
     li $v0, 0x1
    beq $v1, $v0, 8f
     li $s2, -0x78
    j 23f
     nop
7:
    li $v0, 0x3
    beq $v1, $v0, 15f
     li $v0, 0x4
    beq $v1, $v0, 19f
     nop
    j 23f
     nop
8:
    li $s1, 0xA0
    li $s0, 0x78
    sw $s2, 0x10($sp)
    sw $s1, 0x14($sp)
    sw $s0, 0x18($sp)
    lw $a0, 0xC($s3)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal ViewSetPlace
     li $a3, -0xA0
    sw $s2, 0x10($sp)
    sw $s1, 0x14($sp)
    sw $s0, 0x18($sp)
    lw $a0, 0x8($s3)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal ViewSetPlace
     li $a3, -0xA0
    sw $s2, 0x10($sp)
    sw $s1, 0x14($sp)
    sw $s0, 0x18($sp)
    lw $a0, 0x4($s3)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal ViewSetPlace
     li $a3, -0xA0
    lbu $v1, 0x5C($s3)
    li $v0, 0xB
    beq $v1, $v0, 9f
     nop
    lui $at, 0x456D                      # 0x456D8000
    ori $at, $at, 0x8000
    mtc1 $at, $f0
    j 10f
     nop
9:
    lui $at, 0x44FA                      # 2000f
    mtc1 $at, $f0
10:
    lui $at, 0x428C                      # 70f
    mtc1 $at, $f20
    lui $at, 0x3FAA                      # 0x3FAAAAAB
    ori $at, $at, 0xAAAB
    mtc1 $at, $f22
    lui $at, 0x41A0                      # 20f
    mtc1 $at, $f24
    swc1 $f0, 0x10($sp)
    lw $a0, 0x8($s3)
    mfc1 $a1, $f20
    mfc1 $a2, $f22
    mfc1 $a3, $f24
    jal ViewSetLens
     nop
    lui $at, 0x461C                      # 0x461C4000
    ori $at, $at, 0x4000
    mtc1 $at, $f0
    nop
    swc1 $f0, 0x10($sp)
    lw $a0, 0xC($s3)
    mfc1 $a1, $f20
    mfc1 $a2, $f22
    mfc1 $a3, $f24
    jal ViewSetLens
     nop
    j 23f
     nop
11:
    jal PictureRateSet
     li $a0, 0x1
    li $s2, -0x34
    li $s1, 0xA0
    li $s0, 0x34
    sw $s2, 0x10($sp)
    sw $s1, 0x14($sp)
    sw $s0, 0x18($sp)
    lw $a0, 0xC($s3)
    addu $a1, $zero, $zero
    li $a2, -0x35
    li $a3, -0xA0
    addu $s5, $zero, $zero
    li $fp, -0x34
    li $s7, 0xA0
    li $s6, 0x34
    lui $at, 0x3F80                      # 1f
    mtc1 $at, $f30
    lui $at, 0x3F00                      # 0.5f
    mtc1 $at, $f28
    lui $at, 0x428C                      # 70f
    mtc1 $at, $f24
    lui $at, 0x402A                      # 0x402AAAAB
    ori $at, $at, 0xAAAB
    mtc1 $at, $f22
    lui $at, 0x41A0                      # 20f
    mtc1 $at, $f20
    lui $at, 0x461C                      # 0x461C4000
    ori $at, $at, 0x4000
    mtc1 $at, $f26
    nop
    jal ViewSetPlace
     addu $s4, $zero, $zero
    addu $a1, $zero, $zero
    lw $a0, 0xC($s3)
    li $a2, 0x35
    li $a3, -0xA0
    sw $s2, 0x10($sp)
    sw $s1, 0x14($sp)
    sw $s0, 0x18($sp)
    jal ViewSetPlace
     addiu $a0, $a0, 0x1D8
12:
    addu $a1, $zero, $zero
    lw $a0, 0x8($s3)
    addu $a2, $zero, $zero
    li $a3, -0xA0
    sw $fp, 0x10($sp)
    sw $s7, 0x14($sp)
    sw $s6, 0x18($sp)
    jal ViewSetPlace
     addu $a0, $a0, $s4
    addu $a1, $zero, $zero
    lw $a0, 0x4($s3)
    addu $a2, $zero, $zero
    li $a3, -0xA0
    sw $fp, 0x10($sp)
    sw $s7, 0x14($sp)
    sw $s6, 0x18($sp)
    jal ViewSetPlace
     addu $a0, $a0, $s4
    lw $a0, 0x8($s3)
    mfc1 $a1, $f30
    mfc1 $a2, $f28
    nop
    jal ViewSetScale
     addu $a0, $a0, $s4
    lw $a0, 0xC($s3)
    mfc1 $a1, $f30
    mfc1 $a2, $f28
    nop
    jal ViewSetScale
     addu $a0, $a0, $s4
    lbu $v1, 0x5C($s3)
    li $v0, 0xB
    beq $v1, $v0, 13f
     nop
    lw $a0, 0x8($s3)
    lui $at, 0x453B                      # 0x453B8000
    ori $at, $at, 0x8000
    mtc1 $at, $f0
    j 14f
     nop
13:
    lw $a0, 0x8($s3)
    lui $at, 0x44FA                      # 2000f
    mtc1 $at, $f0
14:
    mfc1 $a1, $f24
    mfc1 $a2, $f22
    mfc1 $a3, $f20
    addu $a0, $a0, $s4
    jal ViewSetLens
     swc1 $f0, 0x10($sp)
    lw $a0, 0xC($s3)
    mfc1 $a1, $f24
    mfc1 $a2, $f22
    mfc1 $a3, $f20
    swc1 $f26, 0x10($sp)
    jal ViewSetLens
     addu $a0, $a0, $s4
    addiu $s5, $s5, 0x1
    slti $v0, $s5, 0x2
    bne $v0, $zero, 12b
     addiu $s4, $s4, 0x1D8
    j 23f
     nop
15:
    jal PictureRateSet
     li $a0, 0x1
    li $s2, -0x34
    li $s1, 0x48
    li $s0, 0x34
    sw $s2, 0x10($sp)
    sw $s1, 0x14($sp)
    sw $s0, 0x18($sp)
    lw $a0, 0xC($s3)
    li $a1, -0x49
    li $a2, -0x35
    li $a3, -0x48
    addu $s5, $zero, $zero
    li $fp, -0x34
    li $s7, 0x48
    li $s6, 0x34
    lui $at, 0x3F00                      # 0.5f
    mtc1 $at, $f26
    lui $at, 0x428C                      # 70f
    mtc1 $at, $f24
    lui $at, 0x3FAA                      # 0x3FAAAAAB
    ori $at, $at, 0xAAAB
    mtc1 $at, $f22
    lui $at, 0x41A0                      # 20f
    mtc1 $at, $f20
    lui $at, 0x461C                      # 0x461C4000
    ori $at, $at, 0x4000
    mtc1 $at, $f28
    nop
    jal ViewSetPlace
     addu $s4, $zero, $zero
    li $a1, -0x49
    lw $a0, 0xC($s3)
    li $a2, 0x35
    li $a3, -0x48
    sw $s2, 0x10($sp)
    sw $s1, 0x14($sp)
    sw $s0, 0x18($sp)
    jal ViewSetPlace
     addiu $a0, $a0, 0x1D8
    li $a1, 0x49
    lw $a0, 0xC($s3)
    li $a2, -0x35
    li $a3, -0x48
    sw $s2, 0x10($sp)
    sw $s1, 0x14($sp)
    sw $s0, 0x18($sp)
    jal ViewSetPlace
     addiu $a0, $a0, 0x3B0
16:
    addu $a1, $zero, $zero
    lw $a0, 0x8($s3)
    addu $a2, $zero, $zero
    li $a3, -0x48
    sw $fp, 0x10($sp)
    sw $s7, 0x14($sp)
    sw $s6, 0x18($sp)
    jal ViewSetPlace
     addu $a0, $a0, $s4
    addu $a1, $zero, $zero
    lw $a0, 0x4($s3)
    addu $a2, $zero, $zero
    li $a3, -0x48
    sw $fp, 0x10($sp)
    sw $s7, 0x14($sp)
    sw $s6, 0x18($sp)
    jal ViewSetPlace
     addu $a0, $a0, $s4
    lw $a0, 0x8($s3)
    mfc1 $a1, $f26
    mfc1 $a2, $f26
    nop
    jal ViewSetScale
     addu $a0, $a0, $s4
    lw $a0, 0xC($s3)
    mfc1 $a1, $f26
    mfc1 $a2, $f26
    nop
    jal ViewSetScale
     addu $a0, $a0, $s4
    lbu $v1, 0x5C($s3)
    li $v0, 0xB
    beq $v1, $v0, 17f
     nop
    lw $a0, 0x8($s3)
    lui $at, 0x453B                      # 0x453B8000
    ori $at, $at, 0x8000
    mtc1 $at, $f0
    j 18f
     nop
17:
    lw $a0, 0x8($s3)
    lui $at, 0x44FA                      # 2000f
    mtc1 $at, $f0
18:
    mfc1 $a1, $f24
    mfc1 $a2, $f22
    mfc1 $a3, $f20
    addu $a0, $a0, $s4
    jal ViewSetLens
     swc1 $f0, 0x10($sp)
    lw $a0, 0xC($s3)
    mfc1 $a1, $f24
    mfc1 $a2, $f22
    mfc1 $a3, $f20
    swc1 $f28, 0x10($sp)
    jal ViewSetLens
     addu $a0, $a0, $s4
    addiu $s5, $s5, 0x1
    slti $v0, $s5, 0x3
    bne $v0, $zero, 16b
     addiu $s4, $s4, 0x1D8
    j 23f
     nop
19:
    jal PictureRateSet
     li $a0, 0x1
    li $s2, -0x34
    li $s1, 0x48
    li $s0, 0x34
    sw $s2, 0x10($sp)
    sw $s1, 0x14($sp)
    sw $s0, 0x18($sp)
    lw $a0, 0xC($s3)
    li $a1, -0x49
    li $a2, -0x35
    li $a3, -0x48
    addu $s5, $zero, $zero
    li $fp, -0x34
    li $s7, 0x48
    li $s6, 0x34
    lui $at, 0x3F00                      # 0.5f
    mtc1 $at, $f26
    lui $at, 0x428C                      # 70f
    mtc1 $at, $f24
    lui $at, 0x3FAA                      # 0x3FAAAAAB
    ori $at, $at, 0xAAAB
    mtc1 $at, $f22
    lui $at, 0x41A0                      # 20f
    mtc1 $at, $f20
    lui $at, 0x461C                      # 0x461C4000
    ori $at, $at, 0x4000
    mtc1 $at, $f28
    nop
    jal ViewSetPlace
     addu $s4, $zero, $zero
    li $a1, -0x49
    lw $a0, 0xC($s3)
    li $a2, 0x35
    li $a3, -0x48
    sw $s2, 0x10($sp)
    sw $s1, 0x14($sp)
    sw $s0, 0x18($sp)
    jal ViewSetPlace
     addiu $a0, $a0, 0x1D8
    li $a1, 0x49
    lw $a0, 0xC($s3)
    li $a2, -0x35
    li $a3, -0x48
    sw $s2, 0x10($sp)
    sw $s1, 0x14($sp)
    sw $s0, 0x18($sp)
    jal ViewSetPlace
     addiu $a0, $a0, 0x3B0
    li $a1, 0x49
    lw $a0, 0xC($s3)
    li $a2, 0x35
    li $a3, -0x48
    sw $s2, 0x10($sp)
    sw $s1, 0x14($sp)
    sw $s0, 0x18($sp)
    jal ViewSetPlace
     addiu $a0, $a0, 0x588
20:
    addu $a1, $zero, $zero
    lw $a0, 0x8($s3)
    addu $a2, $zero, $zero
    li $a3, -0x48
    sw $fp, 0x10($sp)
    sw $s7, 0x14($sp)
    sw $s6, 0x18($sp)
    jal ViewSetPlace
     addu $a0, $a0, $s4
    addu $a1, $zero, $zero
    lw $a0, 0x4($s3)
    addu $a2, $zero, $zero
    li $a3, -0x48
    sw $fp, 0x10($sp)
    sw $s7, 0x14($sp)
    sw $s6, 0x18($sp)
    jal ViewSetPlace
     addu $a0, $a0, $s4
    lw $a0, 0x8($s3)
    mfc1 $a1, $f26
    mfc1 $a2, $f26
    nop
    jal ViewSetScale
     addu $a0, $a0, $s4
    lw $a0, 0xC($s3)
    mfc1 $a1, $f26
    mfc1 $a2, $f26
    nop
    jal ViewSetScale
     addu $a0, $a0, $s4
    lbu $v1, 0x5C($s3)
    li $v0, 0xB
    beq $v1, $v0, 21f
     nop
    lw $a0, 0x8($s3)
    lui $at, 0x453B                      # 0x453B8000
    ori $at, $at, 0x8000
    mtc1 $at, $f0
    j 22f
     nop
21:
    lw $a0, 0x8($s3)
    lui $at, 0x44FA                      # 2000f
    mtc1 $at, $f0
22:
    mfc1 $a1, $f24
    mfc1 $a2, $f22
    mfc1 $a3, $f20
    addu $a0, $a0, $s4
    jal ViewSetLens
     swc1 $f0, 0x10($sp)
    lw $a0, 0xC($s3)
    mfc1 $a1, $f24
    mfc1 $a2, $f22
    mfc1 $a3, $f20
    swc1 $f28, 0x10($sp)
    jal ViewSetLens
     addu $a0, $a0, $s4
    addiu $s5, $s5, 0x1
    slti $v0, $s5, 0x4
    bne $v0, $zero, 20b
     addiu $s4, $s4, 0x1D8
23:
    lui $a0, %hi(RaceSceneLoadGround)
    jal SceneRunStep
     addiu $a0, $a0, %lo(RaceSceneLoadGround)
    lw $ra, 0x4C($sp)
    lw $fp, 0x48($sp)
    lw $s7, 0x44($sp)
    lw $s6, 0x40($sp)
    lw $s5, 0x3C($sp)
    lw $s4, 0x38($sp)
    lw $s3, 0x34($sp)
    lw $s2, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    ldc1 $f30, 0x78($sp)
    ldc1 $f28, 0x70($sp)
    ldc1 $f26, 0x68($sp)
    ldc1 $f24, 0x60($sp)
    ldc1 $f22, 0x58($sp)
    ldc1 $f20, 0x50($sp)
    jr $ra
     addiu $sp, $sp, 0x80

# @routine 8003EDA0 RaceSceneLoadGround
# WHAT IT DOES: Loads the course's ground.
# HOW: Asks for the file and goes on in the same frame; the scene waits for the load.
# Entry: nothing. Exit: nothing.
.section .text.RaceSceneLoadGround, "ax", @progbits
.globl RaceSceneLoadGround
RaceSceneLoadGround:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    jal CourseLoadFirstFile
     lbu $a0, 0x5C($s0)
    lui $a0, 0x40                        # 0x00400000
    addiu $a0, $a0, -0xFF0
    lui $a1, 0x40                        # 0x00400000
    addiu $a1, $a1, -0x6F0
    li $a2, 0x16E0
    jal LoadPacked
     sw $v0, 0x30($s0)
    lui $a0, %hi(RaceSceneFindGround)
    addiu $a0, $a0, %lo(RaceSceneFindGround)
    jal SceneRunStep
     sw $v0, 0x28($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8003EDF8 RaceSceneFindGround
# WHAT IT DOES: Finds the parts of the files just loaded.
# HOW: The first two words of the second file are the places of its two parts.
# Entry: nothing. Exit: nothing.
.section .text.RaceSceneFindGround, "ax", @progbits
.globl RaceSceneFindGround
RaceSceneFindGround:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    jal GroundInit
     addiu $a0, $s0, 0x30
    lw $v0, 0x28($s0)
    lw $a0, 0x0($v0)
    lw $v1, 0x28($s0)
    addu $v0, $v0, $a0
    sw $v0, 0x44($s0)
    lw $v0, 0x4($v1)
    lui $a0, %hi(RaceSceneLoadRiders)
    addiu $a0, $a0, %lo(RaceSceneLoadRiders)
    addu $v1, $v1, $v0
    jal SceneRunStep
     sw $v1, 0x48($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8003EE50 RaceSceneLoadRiders
# WHAT IT DOES: Loads the riders and what all races use.
# HOW: One call for each rider, then three files.
# Entry: nothing. Exit: nothing.
.section .text.RaceSceneLoadRiders, "ax", @progbits
.globl RaceSceneLoadRiders
RaceSceneLoadRiders:
    addiu $sp, $sp, -0x28
    sw $ra, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    jal SceneMemory
     sw $s0, 0x18($sp)
    addu $s2, $v0, $zero
    lbu $v0, 0x5E($s2)
    blez $v0, 2f
     addu $s0, $zero, $zero
    addu $s1, $zero, $zero
1:
    lw $a0, 0x10($s2)
    jal RiderFilesLoad
     addu $a0, $a0, $s1
    lbu $v0, 0x5E($s2)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 1b
     addiu $s1, $s1, 0xBE8
2:
    lui $a0, 0x35                        # 0x00350000
    addiu $a0, $a0, -0x34B0
    lui $a1, 0x35                        # 0x00350000
    addiu $a1, $a1, -0x820
    jal LoadPacked
     li $a2, 0x5E28
    jal CommonLoadPlainFile
     sw $v0, 0x18($s2)
    jal CommonLoadPackedFile
     sw $v0, 0x1C($s2)
    lui $a0, %hi(RaceSceneMakeTasks)
    addiu $a0, $a0, %lo(RaceSceneMakeTasks)
    jal SceneRunStep
     sw $v0, 0x20($s2)
    lw $ra, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8003EEEC RaceSceneMakeTasks
# WHAT IT DOES: Makes the race's tasks: the riders, what stands on the course, the display.
# HOW: The lesson has one more, from its own code; a demo has a line of text instead of the display.
# Entry: nothing. Exit: nothing.
.section .text.RaceSceneMakeTasks, "ax", @progbits
.globl RaceSceneMakeTasks
RaceSceneMakeTasks:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    jal SceneMemory
     sw $s0, 0x18($sp)
    lui $a0, %hi(RidersRun)
    addiu $a0, $a0, %lo(RidersRun)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    li $a3, 0x1
    addu $s0, $v0, $zero
    jal TaskStart
     sb $zero, 0x60($s0)
    lui $a0, %hi(RidersFinishFrame)
    addiu $a0, $a0, %lo(RidersFinishFrame)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0x64
    lui $a0, %hi(PauseWindowInit)
    addiu $a0, $a0, %lo(PauseWindowInit)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xC8
    lbu $a0, 0x5C($s0)
    jal CourseSceneryMake
     nop
    lbu $a0, 0x5C($s0)
    jal CourseThingsMake
     lbu $a1, 0x5F($s0)
    jal RacePanelsMake
     nop
    lbu $v1, 0x7A($s0)
    li $v0, 0x9
    bne $v1, $v0, 1f
     addu $a1, $zero, $zero
    lui $a0, %hi(RollerDraw)
    addiu $a0, $a0, %lo(RollerDraw)
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xC8
1:
    lbu $v0, 0x7A($s0)
    sltiu $v0, $v0, 0xA
    bne $v0, $zero, 2f
     addu $a0, $zero, $zero
    li $a1, 0x28
    addu $a2, $zero, $zero
    addu $a3, $zero, $zero
    li $v0, 0xC
    sw $v0, 0x10($sp)
    li $v0, 0x6
    jal PushStartMake
     sw $v0, 0x14($sp)
2:
    lui $a0, %hi(RaceSceneShow)
    jal SceneSetStep
     addiu $a0, $a0, %lo(RaceSceneShow)
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8003EFDC RaceSceneShow
# WHAT IT DOES: Shows the race once everything is loaded.
# HOW: One person sees the camera turn round the start first, with the music for it. Then the screen comes up, but not yet in the intro.
# Entry: nothing. Exit: nothing.
.section .text.RaceSceneShow, "ax", @progbits
.globl RaceSceneShow
RaceSceneShow:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    jal RomLoadsLeft
     addu $s0, $v0, $zero
    bne $v0, $zero, 6f
     nop
    lbu $v0, 0x7A($s0)
    sltiu $v0, $v0, 0x9
    beq $v0, $zero, 1f
     nop
    lui $at, %hi(reset_seen)
    sb $zero, %lo(reset_seen)($at)
1:
    lbu $v1, 0x5F($s0)
    li $v0, 0x1
    bne $v1, $v0, 2f
     li $v0, 0x1
    lbu $v0, 0x7A($s0)
    sltiu $v0, $v0, 0xA
    beq $v0, $zero, 2f
     li $v0, 0x1
    jal StartCameraMake
     nop
    li $v0, 0x2
    sb $v0, 0x79($s0)
    jal SongPlay
     li $a0, 0x7
    j 3f
     nop
2:
    sb $v0, 0x79($s0)
3:
    lbu $v0, 0x7A($s0)
    li $v1, 0x10
    sw $v1, 0x4C($s0)
    li $v1, 0xB
    beq $v0, $v1, 4f
     addu $a0, $zero, $zero
    addu $a1, $zero, $zero
    jal ViewFade
     li $a2, 0x10
    j 5f
     nop
4:
    sw $zero, 0x4C($s0)
5:
    jal ViewKeepColour
     addu $a0, $zero, $zero
    lui $a0, %hi(RaceSceneMakeSignals)
    jal SceneSetStep
     addiu $a0, $a0, %lo(RaceSceneMakeSignals)
6:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8003F0AC RaceSceneMakeSignals
# WHAT IT DOES: Makes the start's signal for each person once the camera is done.
# HOW: Waits for the timer, then until one thing is left to wait for. waiting counts the signals; a demo has none.
# Entry: nothing. Exit: nothing.
.section .text.RaceSceneMakeSignals, "ax", @progbits
.globl RaceSceneMakeSignals
RaceSceneMakeSignals:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    sw $s1, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    lw $a0, 0x4C($s0)
    bne $a0, $zero, 4f
     addiu $v0, $a0, -0x1
    lbu $v1, 0x79($s0)
    li $v0, 0x1
    bne $v1, $v0, 5f
     nop
    lbu $v0, 0x7A($s0)
    sltiu $v0, $v0, 0xA
    beq $v0, $zero, 2f
     sb $zero, 0x79($s0)
    lbu $v0, 0x5F($s0)
    slt $v0, $a0, $v0
    beq $v0, $zero, 2f
     addu $s2, $zero, $zero
    addu $s1, $zero, $zero
1:
    lw $a0, 0x10($s0)
    addiu $s2, $s2, 0x1
    jal StartSignalMake
     addu $a0, $a0, $s1
    lbu $v0, 0x79($s0)
    lbu $v1, 0x5F($s0)
    addiu $s1, $s1, 0xBE8
    addiu $v0, $v0, 0x1
    slt $v1, $s2, $v1
    bne $v1, $zero, 1b
     sb $v0, 0x79($s0)
2:
    lbu $v1, 0x7A($s0)
    li $v0, 0xB
    bne $v1, $v0, 3f
     li $v0, 0x1
    sb $v0, 0x79($s0)
3:
    lui $a0, %hi(RaceSceneStart)
    jal SceneSetStep
     addiu $a0, $a0, %lo(RaceSceneStart)
    j 5f
     nop
4:
    sw $v0, 0x4C($s0)
5:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8003F178 RaceSceneStart
# WHAT IT DOES: Starts the race and its music when nothing is waited for any more.
# HOW: The course's record gives the music; the intro has its own and does not wait.
# Entry: nothing. Exit: nothing.
.section .text.RaceSceneStart, "ax", @progbits
.globl RaceSceneStart
RaceSceneStart:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    lbu $v0, 0x79($s0)
    beq $v0, $zero, 1f
     li $v0, 0xB
    lbu $v1, 0x7A($s0)
    bne $v1, $v0, 4f
     nop
1:
    jal CourseFactsFind
     lbu $a0, 0x5C($s0)
    lbu $v1, 0x7A($s0)
    addu $a0, $v0, $zero
    li $v0, 0xB
    bne $v1, $v0, 2f
     nop
    j 3f
     li $a0, 0x20
2:
    lh $a0, 0x28($a0)
3:
    jal SongPlay
     nop
    lui $a0, %hi(RaceSceneRun)
    jal SceneSetStep
     addiu $a0, $a0, %lo(RaceSceneRun)
4:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8003F1F0 RaceSceneTakeSnapshot
# WHAT IT DOES: Puts the intro's four riders where the next snapshot has them.
# HOW: A snapshot is the last 0x7B4 bytes of each rider's record, one rider after the other.
# Entry: nothing. Exit: nothing.
.section .text.RaceSceneTakeSnapshot, "ax", @progbits
.globl RaceSceneTakeSnapshot
RaceSceneTakeSnapshot:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneMemory
     nop
    addu $a2, $v0, $zero
    lbu $v0, 0x82($a2)
    sll $v0, $v0, 2
    lui $v1, %hi(intro_snapshot_cuts+0x2)
    addu $v1, $v1, $v0
    lhu $v1, %lo(intro_snapshot_cuts+0x2)($v1)
    li $v0, 0x1ED0
    mult $v1, $v0
    mflo $v1
    lw $v0, 0x10($a2)
    li $t0, 0x7B4
    lw $a0, 0x14($a2)
    addiu $a1, $v0, 0x434
    addiu $a3, $v0, 0xBE8
    addu $a0, $a0, $v1
1:
    lbu $v0, 0x0($a0)
    sb $v0, 0x0($a1)
    addiu $a1, $a1, 0x1
    sltu $v0, $a1, $a3
    bne $v0, $zero, 1b
     addiu $a0, $a0, 0x1
    lbu $v0, 0x82($a2)
    sll $v0, $v0, 2
    lui $at, %hi(intro_snapshot_cuts+0x2)
    addu $at, $at, $v0
    lhu $v0, %lo(intro_snapshot_cuts+0x2)($at)
    sll $v0, $v0, 2
    addiu $v0, $v0, 0x1
    mult $t0, $v0
    mflo $v0
    lw $v1, 0x10($a2)
    lw $a0, 0x14($a2)
    addiu $v1, $v1, 0x101C
    beq $t0, $zero, 3f
     addu $v0, $a0, $v0
    addu $a0, $v0, $zero
    addu $a1, $t0, $v1
2:
    lbu $v0, 0x0($a0)
    sb $v0, 0x0($v1)
    addiu $v1, $v1, 0x1
    sltu $v0, $v1, $a1
    bne $v0, $zero, 2b
     addiu $a0, $a0, 0x1
3:
    lbu $v0, 0x82($a2)
    sll $v0, $v0, 2
    lui $at, %hi(intro_snapshot_cuts+0x2)
    addu $at, $at, $v0
    lhu $v0, %lo(intro_snapshot_cuts+0x2)($at)
    sll $v0, $v0, 2
    addiu $v0, $v0, 0x2
    mult $t0, $v0
    mflo $v0
    lw $v1, 0x10($a2)
    lw $a0, 0x14($a2)
    addiu $v1, $v1, 0x1C04
    beq $t0, $zero, 5f
     addu $v0, $a0, $v0
    addu $a0, $v0, $zero
    addu $a1, $t0, $v1
4:
    lbu $v0, 0x0($a0)
    sb $v0, 0x0($v1)
    addiu $v1, $v1, 0x1
    sltu $v0, $v1, $a1
    bne $v0, $zero, 4b
     addiu $a0, $a0, 0x1
5:
    lbu $v0, 0x82($a2)
    sll $v0, $v0, 2
    lui $at, %hi(intro_snapshot_cuts+0x2)
    addu $at, $at, $v0
    lhu $v0, %lo(intro_snapshot_cuts+0x2)($at)
    sll $v0, $v0, 2
    addiu $v0, $v0, 0x3
    mult $t0, $v0
    mflo $v0
    lw $v1, 0x10($a2)
    lw $a0, 0x14($a2)
    addiu $v1, $v1, 0x27EC
    beq $t0, $zero, 7f
     addu $v0, $a0, $v0
    addu $a0, $v0, $zero
    addu $a1, $t0, $v1
6:
    lbu $v0, 0x0($a0)
    sb $v0, 0x0($v1)
    addiu $v1, $v1, 0x1
    sltu $v0, $v1, $a1
    bne $v0, $zero, 6b
     addiu $a0, $a0, 0x1
7:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8003F368 RaceSceneRun
# WHAT IT DOES: The race itself: the pause and its menu, and the wait for the end each mode has.
# HOW: START opens the pause; the stick moves among three choices, and START takes one: go on, or leave the race with 1 or 2 as its
#   end. The other nine values set the pause to their own number, but nothing chooses them. A race ends when all people
#   are through the goal, one against a boss or a game when the first is. A demo ends after 0x349 frames or with
#   START. The intro cuts to its snapshots and shots at the frames its tables give.
# Entry: nothing. Exit: nothing.
# @table 8009E740 RaceSceneRun_table1
# @table 8009E770 RaceSceneRun_table2
.section .text.RaceSceneRun, "ax", @progbits
.globl RaceSceneRun
RaceSceneRun:
    addiu $sp, $sp, -0x60
    sw $ra, 0x58($sp)
    sw $s1, 0x54($sp)
    jal SceneMemory
     sw $s0, 0x50($sp)
    addu $s0, $v0, $zero
    lbu $v1, 0x7A($s0)
    li $v0, 0xA
    beq $v1, $v0, 44f
     li $v0, 0xB
    beq $v1, $v0, 46f
     addu $v1, $zero, $zero
    lbu $v0, 0x5F($s0)
    blez $v0, 2f
     addu $s1, $zero, $zero
    addu $a1, $v0, $zero
    lui $a0, %hi(pads_pressed)
    addiu $a0, $a0, %lo(pads_pressed)
1:
    lw $v0, 0x0($a0)
    addiu $v1, $v1, 0x1
    or $s1, $s1, $v0
    slt $v0, $v1, $a1
    bne $v0, $zero, 1b
     addiu $a0, $a0, 0x4
2:
    lbu $v1, 0x76($s0)
    beq $v1, $zero, 23f
     li $v0, 0x1
    beq $v1, $v0, 3f
     li $v0, 0xC
    beq $v1, $v0, 22f
     li $v0, -0x1
    j 20f
     nop
3:
    lui $v0, 0x2                         # 0x00020400
    ori $v0, $v0, 0x400
    and $v0, $s1, $v0
    beq $v0, $zero, 6f
     li $v0, 0x2
    lbu $a0, 0x77($s0)
    andi $v1, $a0, 0xFF
    beq $v1, $v0, 4f
     addiu $v0, $a0, 0x1
    j 5f
     sb $v0, 0x77($s0)
4:
    sb $zero, 0x77($s0)
5:
    jal SoundOnceFullLowEcho
     li $a0, 0x2B
6:
    lui $v0, 0x1                         # 0x00010800
    ori $v0, $v0, 0x800
    and $v0, $s1, $v0
    beq $v0, $zero, 8f
     andi $v0, $s1, 0x1000
    lbu $v0, 0x77($s0)
    bne $v0, $zero, 7f
     addiu $v0, $v0, -0x1
    li $v0, 0x2
7:
    sb $v0, 0x77($s0)
    jal SoundOnceFullLowEcho
     li $a0, 0x2B
    andi $v0, $s1, 0x1000
8:
    beq $v0, $zero, 57f
     nop
    lbu $v1, 0x77($s0)
    sltiu $v0, $v1, 0xC
    beq $v0, $zero, 57f
     sll $v0, $v1, 2
    lui $at, %hi(RaceSceneRun_table1)
    addu $at, $at, $v0
    lw $v0, %lo(RaceSceneRun_table1)($at)
    jr $v0
     nop
9:
    li $v0, 0x1
    lui $at, %hi(race_result)
    sb $v0, %lo(race_result)($at)
10:
    addu $a0, $zero, $zero
    li $a1, 0xFF
    jal ViewFade
     li $a2, 0x10
    jal SongFadeOut
     li $a0, 0x3C
    lui $a0, %hi(RaceSceneTakeDown)
    jal SceneSetStep
     addiu $a0, $a0, %lo(RaceSceneTakeDown)
    jal SoundOnceFullLowEcho
     li $a0, 0x2E
    j 57f
     nop
11:
    li $v0, 0x3
    j 57f
     sb $v0, 0x76($s0)
12:
    li $v0, 0x4
    j 57f
     sb $v0, 0x76($s0)
13:
    li $v0, 0x5
    j 57f
     sb $v0, 0x76($s0)
14:
    li $v0, 0x6
    j 57f
     sb $v0, 0x76($s0)
15:
    li $v0, 0x7
    j 57f
     sb $v0, 0x76($s0)
16:
    li $v0, 0x8
    j 57f
     sb $v0, 0x76($s0)
17:
    li $v0, 0x9
    j 57f
     sb $v0, 0x76($s0)
18:
    li $v0, 0xA
    j 57f
     sb $v0, 0x76($s0)
19:
    li $v0, 0xB
    j 57f
     sb $v0, 0x76($s0)
20:
    lui $v0, %hi(pads_pressed)
    lw $v0, %lo(pads_pressed)($v0)
    andi $v0, $v0, 0x1000
    beq $v0, $zero, 57f
     nop
21:
    j 57f
     sb $zero, 0x76($s0)
22:
    lb $v1, 0x78($s0)
    bne $v1, $v0, 57f
     nop
    sb $zero, 0x76($s0)
    j 57f
     sb $zero, 0x78($s0)
23:
    lw $v0, 0x50($s0)
    lbu $v1, 0x7A($s0)
    addiu $v0, $v0, 0x1
    sw $v0, 0x50($s0)
    sltiu $v0, $v1, 0xA
    beq $v0, $zero, 41f
     sll $v0, $v1, 2
    lui $at, %hi(RaceSceneRun_table2)
    addu $at, $at, $v0
    lw $v0, %lo(RaceSceneRun_table2)($at)
    jr $v0
     nop
24:
    lbu $v0, 0x5F($s0)
    addu $v1, $zero, $zero
    blez $v0, 26f
     addu $a0, $zero, $zero
    lui $a3, 0x8                         # 0x00080000
    addu $a2, $v0, $zero
    lw $a1, 0x10($s0)
25:
    lw $v0, 0xB84($a1)
    addiu $v1, $v1, 0x1
    and $v0, $v0, $a3
    sltu $v0, $zero, $v0
    addu $a0, $a0, $v0
    slt $v0, $v1, $a2
    bne $v0, $zero, 25b
     addiu $a1, $a1, 0xBE8
    lbu $v0, 0x5F($s0)
26:
    bne $v0, $a0, 42f
     andi $v0, $s1, 0x1000
    li $v0, 0x3C
    lui $a0, %hi(PlainRaceEnd)
    addiu $a0, $a0, %lo(PlainRaceEnd)
    j 56f
     sw $v0, 0x4C($s0)
27:
    lw $v0, 0x10($s0)
    lw $v0, 0xB84($v0)
    lui $v1, 0x8                         # 0x00080000
    and $v0, $v0, $v1
    beq $v0, $zero, 42f
     andi $v0, $s1, 0x1000
    jal SongFadeOut
     li $a0, 0x3C
    li $v0, 0x1E
    lui $a0, %hi(BossRaceEndCourse7)
    addiu $a0, $a0, %lo(BossRaceEndCourse7)
    j 56f
     sw $v0, 0x4C($s0)
28:
    lw $v0, 0x10($s0)
    lw $v0, 0xB84($v0)
    lui $v1, 0x8                         # 0x00080000
    and $v0, $v0, $v1
    beq $v0, $zero, 42f
     andi $v0, $s1, 0x1000
    jal SongFadeOut
     li $a0, 0x3C
    li $v0, 0x1E
    lui $a0, %hi(BossRaceEndOthers)
    addiu $a0, $a0, %lo(BossRaceEndOthers)
    j 56f
     sw $v0, 0x4C($s0)
29:
    lbu $v0, 0x5F($s0)
    addu $v1, $zero, $zero
    blez $v0, 31f
     addu $a0, $zero, $zero
    lui $a3, 0x8                         # 0x00080000
    addu $a2, $v0, $zero
    lw $a1, 0x10($s0)
30:
    lw $v0, 0xB84($a1)
    addiu $v1, $v1, 0x1
    and $v0, $v0, $a3
    sltu $v0, $zero, $v0
    addu $a0, $a0, $v0
    slt $v0, $v1, $a2
    bne $v0, $zero, 30b
     addiu $a1, $a1, 0xBE8
    lbu $v0, 0x5F($s0)
31:
    bne $v0, $a0, 42f
     andi $v0, $s1, 0x1000
    li $v0, 0x1E
    sw $v0, 0x4C($s0)
    jal SongFadeOut
     li $a0, 0x3C
    lui $a0, %hi(VersusRaceEnd)
    j 56f
     addiu $a0, $a0, %lo(VersusRaceEnd)
32:
    lbu $v0, 0x5F($s0)
    addu $v1, $zero, $zero
    blez $v0, 34f
     addu $a0, $zero, $zero
    lui $a3, 0x8                         # 0x00080000
    addu $a2, $v0, $zero
    lw $a1, 0x10($s0)
33:
    lw $v0, 0xB84($a1)
    addiu $v1, $v1, 0x1
    and $v0, $v0, $a3
    sltu $v0, $zero, $v0
    addu $a0, $a0, $v0
    slt $v0, $v1, $a2
    bne $v0, $zero, 33b
     addiu $a1, $a1, 0xBE8
    lbu $v0, 0x5F($s0)
34:
    bne $v0, $a0, 42f
     andi $v0, $s1, 0x1000
    li $v0, 0x1E
    sw $v0, 0x4C($s0)
    jal SongFadeOut
     li $a0, 0x3C
    lui $a0, %hi(LessonRaceEnd)
    j 56f
     addiu $a0, $a0, %lo(LessonRaceEnd)
35:
    lw $v0, 0x10($s0)
    lw $v0, 0xB84($v0)
    lui $v1, 0x8                         # 0x00080000
    and $v0, $v0, $v1
    beq $v0, $zero, 42f
     andi $v0, $s1, 0x1000
    lbu $v0, 0x7D($s0)
    beq $v0, $zero, 36f
     li $v0, 0x1
    sb $v0, 0x7B($s0)
36:
    li $v0, 0x3C
    sw $v0, 0x4C($s0)
    jal SongFadeOut
     li $a0, 0x3C
    lui $a0, %hi(CoinGameEnd)
    j 56f
     addiu $a0, $a0, %lo(CoinGameEnd)
37:
    lw $v0, 0x10($s0)
    lw $v0, 0xB84($v0)
    lui $v1, 0x8                         # 0x00080000
    and $v0, $v0, $v1
    beq $v0, $zero, 42f
     andi $v0, $s1, 0x1000
    lbu $v0, 0x7D($s0)
    beq $v0, $zero, 38f
     li $v0, 0x1
    sb $v0, 0x7B($s0)
38:
    li $v0, 0x3C
    sw $v0, 0x4C($s0)
    jal SongFadeOut
     li $a0, 0x3C
    lui $a0, %hi(ShootingGameEnd)
    j 56f
     addiu $a0, $a0, %lo(ShootingGameEnd)
39:
    lw $v0, 0x10($s0)
    lw $v0, 0xB84($v0)
    lui $v1, 0x8                         # 0x00080000
    and $v0, $v0, $v1
    beq $v0, $zero, 42f
     andi $v0, $s1, 0x1000
    lbu $v0, 0x7D($s0)
    beq $v0, $zero, 40f
     li $v0, 0x1
    sb $v0, 0x7B($s0)
40:
    li $v0, 0x3C
    sw $v0, 0x4C($s0)
    jal SongFadeOut
     li $a0, 0x3C
    lui $a0, %hi(TrickGameEnd)
    j 56f
     addiu $a0, $a0, %lo(TrickGameEnd)
41:
    andi $v0, $s1, 0x1000
42:
    beq $v0, $zero, 43f
     li $a0, 0x2B
    lbu $v0, 0x76($s0)
    sb $zero, 0x77($s0)
    sltiu $v0, $v0, 0x1
    jal SoundOnceFullLowEcho
     sb $v0, 0x76($s0)
    jal RumbleStopAll
     nop
43:
    lb $v1, 0x78($s0)
    li $v0, 0x1
    bne $v1, $v0, 57f
     li $v0, 0xC
    sb $v0, 0x76($s0)
    j 57f
     sb $zero, 0x77($s0)
44:
    lw $v0, 0x50($s0)
    addiu $v0, $v0, 0x1
    sw $v0, 0x50($s0)
    sltiu $v0, $v0, 0x349
    bne $v0, $zero, 45f
     li $v0, 0x1
    lui $at, %hi(race_result)
    sb $v0, %lo(race_result)($at)
    addu $a0, $zero, $zero
    li $a1, 0xFF
    jal ViewFade
     li $a2, 0x10
    jal SongFadeOut
     li $a0, 0x3C
    j 55f
     nop
45:
    lui $v0, %hi(pads_pressed)
    lw $v0, %lo(pads_pressed)($v0)
    andi $v0, $v0, 0x1000
    beq $v0, $zero, 57f
     li $v0, 0x2
    lui $at, %hi(race_result)
    sb $v0, %lo(race_result)($at)
    addu $a0, $zero, $zero
    li $a1, 0xFF
    jal ViewFade
     li $a2, 0x10
    jal SongFadeOut
     li $a0, 0x3C
    j 55f
     nop
46:
    lbu $v0, 0x76($s0)
    bne $v0, $zero, 48f
     nop
    lw $v0, 0x50($s0)
    bne $v0, $zero, 47f
     addiu $v0, $v0, 0x1
    addu $a0, $zero, $zero
    addu $a1, $zero, $zero
    jal ViewFade
     li $a2, 0x8
    lw $v0, 0x50($s0)
    addiu $v0, $v0, 0x1
47:
    sw $v0, 0x50($s0)
48:
    lbu $v0, 0x7F($s0)
    bltz $v0, 57f
     sb $zero, 0x79($s0)
    slti $v0, $v0, 0x2
    beq $v0, $zero, 57f
     nop
    lbu $v0, 0x82($s0)
    sll $v0, $v0, 2
    lui $v1, %hi(intro_snapshot_cuts)
    addu $v1, $v1, $v0
    lhu $v1, %lo(intro_snapshot_cuts)($v1)
    lw $v0, 0x50($s0)
    bne $v1, $v0, 49f
     nop
    jal RaceSceneTakeSnapshot
     nop
    lbu $v0, 0x82($s0)
    addiu $v0, $v0, 0x1
    sb $v0, 0x82($s0)
49:
    lbu $v0, 0x85($s0)
    sll $v0, $v0, 2
    lui $v1, %hi(intro_shot_cuts)
    addu $v1, $v1, $v0
    lhu $v1, %lo(intro_shot_cuts)($v1)
    lw $v0, 0x50($s0)
    bne $v1, $v0, 51f
     addu $a0, $zero, $zero
    jal TaskEndKindId
     li $a1, 0x2
    lbu $v0, 0x85($s0)
    sll $v0, $v0, 2
    lui $a0, %hi(intro_shot_cuts+0x2)
    addu $a0, $a0, $v0
    lh $a0, %lo(intro_shot_cuts+0x2)($a0)
    bltz $a0, 50f
     nop
    jal DemoShotMake
     nop
50:
    lbu $v0, 0x85($s0)
    addiu $v0, $v0, 0x1
    sb $v0, 0x85($s0)
51:
    lbu $v1, 0x61($s0)
    beq $v1, $zero, 52f
     li $v0, 0x1
    beq $v1, $v0, 54f
     nop
    j 57f
     nop
52:
    lw $v0, 0x50($s0)
    sltiu $v0, $v0, 0x39E
    bne $v0, $zero, 53f
     li $v0, 0x2
    lui $at, %hi(race_result)
    sb $v0, %lo(race_result)($at)
    addu $a0, $zero, $zero
    li $a1, 0xFF
    li $a2, 0xFF
    jal ViewSetFadeColour
     li $a3, 0xFF
    addu $a0, $zero, $zero
    li $a1, 0xFF
    jal ViewFade
     li $a2, 0x10
    jal SongFadeOut
     li $a0, 0x20
    j 55f
     nop
53:
    lui $v0, %hi(pads_pressed)
    lw $v0, %lo(pads_pressed)($v0)
    andi $v0, $v0, 0x1000
    beq $v0, $zero, 57f
     addu $a0, $zero, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    li $v0, 0x2
    lui $at, %hi(race_result)
    sb $v0, %lo(race_result)($at)
    jal ViewSetFadeColour
     addu $a3, $zero, $zero
    addu $a0, $zero, $zero
    li $a1, 0xFF
    jal ViewFade
     li $a2, 0x10
    jal SongFadeOut
     li $a0, 0x20
    lbu $v0, 0x61($s0)
    addiu $v0, $v0, 0x1
    j 57f
     sb $v0, 0x61($s0)
54:
    jal ViewFadeLeft
     addu $a0, $zero, $zero
    bne $v0, $zero, 57f
     nop
55:
    lui $a0, %hi(RaceSceneTakeDown)
    addiu $a0, $a0, %lo(RaceSceneTakeDown)
56:
    jal SceneSetStep
     nop
57:
    lw $ra, 0x58($sp)
    lw $s1, 0x54($sp)
    lw $s0, 0x50($sp)
    jr $ra
     addiu $sp, $sp, 0x60
.section .rodata.RaceSceneRun_table1, "a", @progbits
RaceSceneRun_table1:
    .word 21b
    .word 9b
    .word 10b
    .word 11b
    .word 12b
    .word 13b
    .word 14b
    .word 15b
    .word 16b
    .word 17b
    .word 18b
    .word 19b
.section .rodata.RaceSceneRun_table2, "a", @progbits
RaceSceneRun_table2:
    .word 24b
    .word 27b
    .word 28b
    .word 28b
    .word 35b
    .word 37b
    .word 39b
    .word 41b
    .word 29b
    .word 32b

# @routine 8003FA78 BossRaceEndCourse7
# WHAT IT DOES: Ends the race against the boss of course 7.
# HOW: Won when the player was first through the goal: 3 as the race's end and the music for it, else 4.
# Entry: nothing. Exit: nothing.
.section .text.BossRaceEndCourse7, "ax", @progbits
.globl BossRaceEndCourse7
BossRaceEndCourse7:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    lw $v0, 0x4C($s0)
    addiu $v0, $v0, -0x1
    bne $v0, $zero, 3f
     sw $v0, 0x4C($s0)
    lw $v0, 0x10($s0)
    lbu $v0, 0xBC4($v0)
    bne $v0, $zero, 1f
     li $v0, 0x4
    li $v0, 0x3
    lui $at, %hi(race_result)
    sb $v0, %lo(race_result)($at)
    j 2f
     li $a0, 0x8
1:
    lui $at, %hi(race_result)
    sb $v0, %lo(race_result)($at)
    li $a0, 0x9
2:
    jal SongPlay
     nop
    lui $a0, %hi(BossRaceLeave)
    addiu $a0, $a0, %lo(BossRaceLeave)
    li $v0, 0x96
    sw $v0, 0x4C($s0)
    li $v0, 0x1
    jal SceneSetStep
     sb $v0, 0x7B($s0)
3:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8003FB00 BossRaceEndOthers
# WHAT IT DOES: Ends the race against the bosses of courses 3 and 11.
# HOW: As BossRaceEndCourse7, but won when the boss is beaten (0x100000 in its state).
# Entry: nothing. Exit: nothing.
.section .text.BossRaceEndOthers, "ax", @progbits
.globl BossRaceEndOthers
BossRaceEndOthers:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    lw $v0, 0x4C($s0)
    addiu $v0, $v0, -0x1
    bne $v0, $zero, 3f
     sw $v0, 0x4C($s0)
    lw $v0, 0x10($s0)
    lw $v0, 0x176C($v0)
    lui $v1, 0x10                        # 0x00100000
    and $v0, $v0, $v1
    beq $v0, $zero, 1f
     li $v0, 0x3
    lui $at, %hi(race_result)
    sb $v0, %lo(race_result)($at)
    j 2f
     li $a0, 0x8
1:
    li $v0, 0x4
    lui $at, %hi(race_result)
    sb $v0, %lo(race_result)($at)
    li $a0, 0x9
2:
    jal SongPlay
     nop
    lui $a0, %hi(BossRaceLeave)
    addiu $a0, $a0, %lo(BossRaceLeave)
    li $v0, 0x96
    sw $v0, 0x4C($s0)
    li $v0, 0x1
    jal SceneSetStep
     sb $v0, 0x7B($s0)
3:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8003FB90 BossRaceLeave
# WHAT IT DOES: Leaves a race against a boss after a while.
# HOW: Counts the timer down, then fades the screen and the music out and goes on with RaceSceneTakeDown.
# Entry: nothing. Exit: nothing.
.section .text.BossRaceLeave, "ax", @progbits
.globl BossRaceLeave
BossRaceLeave:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneMemory
     nop
    lw $v1, 0x4C($v0)
    addiu $v1, $v1, -0x1
    bne $v1, $zero, 1f
     sw $v1, 0x4C($v0)
    addu $a0, $zero, $zero
    li $a1, 0xFF
    jal ViewFade
     li $a2, 0x10
    jal SongFadeOut
     li $a0, 0x3C
    lui $a0, %hi(RaceSceneTakeDown)
    jal SceneSetStep
     addiu $a0, $a0, %lo(RaceSceneTakeDown)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8003FBE0 CoinGameEnd
# WHAT IT DOES: Ends the game of course 12.
# HOW: Won unless lost is set: 5 as the race's end, or 9 when in_time is set too, the music for it and 5000 of money. Else 6.
# Entry: nothing. Exit: nothing.
.section .text.CoinGameEnd, "ax", @progbits
.globl CoinGameEnd
CoinGameEnd:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    lw $v0, 0x4C($s0)
    bne $v0, $zero, 3f
     addiu $v0, $v0, -0x1
    lbu $v1, 0x7D($s0)
    li $v0, 0xB4
    bne $v1, $zero, 2f
     sw $v0, 0x4C($s0)
    addu $a0, $zero, $zero
    jal TaskEndKindId
     li $a1, 0x1
    li $v0, 0x5
    lui $at, %hi(race_result)
    sb $v0, %lo(race_result)($at)
    lbu $v0, 0x7E($s0)
    beq $v0, $zero, 1f
     li $v0, 0x9
    lui $at, %hi(race_result)
    sb $v0, %lo(race_result)($at)
1:
    jal SongPlay
     li $a0, 0x8
    jal UnfoldingSignMake
     li $a0, 0x78
    addu $a0, $zero, $zero
    jal FallingPictureMakerMake
     addu $a1, $zero, $zero
    li $v0, 0x1
    sb $v0, 0x7B($s0)
    lui $a0, %hi(GoalClockInit)
    addiu $a0, $a0, %lo(GoalClockInit)
    li $a1, 0x1
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xE6
    jal PlayerMoneyAdd
     li $a0, 0x1388
    lui $a0, %hi(CoinGameShowResults)
    jal SceneSetStep
     addiu $a0, $a0, %lo(CoinGameShowResults)
    j 4f
     nop
2:
    li $v0, 0x6
    lui $at, %hi(race_result)
    sb $v0, %lo(race_result)($at)
    jal SongPlay
     li $a0, 0x9
    lui $a0, %hi(CoinGameLeaveLost)
    addiu $a0, $a0, %lo(CoinGameLeaveLost)
    li $v0, 0x1
    jal SceneSetStep
     sb $v0, 0x7B($s0)
    j 4f
     nop
3:
    sw $v0, 0x4C($s0)
4:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8003FCD8 CoinGameShowResults
# WHAT IT DOES: Shows the results of the game of course 12 after a while.
# HOW: Counts the timer down, then makes the task that shows them and starts the music for it.
# Entry: nothing. Exit: nothing.
.section .text.CoinGameShowResults, "ax", @progbits
.globl CoinGameShowResults
CoinGameShowResults:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneMemory
     nop
    addu $v1, $v0, $zero
    lw $v0, 0x4C($v1)
    addiu $v0, $v0, -0x1
    bne $v0, $zero, 1f
     sw $v0, 0x4C($v1)
    li $v0, 0x1
    sb $v0, 0x7C($v1)
    lui $a0, %hi(BonusPanelInit)
    addiu $a0, $a0, %lo(BonusPanelInit)
    li $a1, 0x1
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xE6
    jal SongPlay
     li $a0, 0xA
    lui $a0, %hi(CoinGameLeave)
    jal SceneSetStep
     addiu $a0, $a0, %lo(CoinGameLeave)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8003FD3C CoinGameLeave
# WHAT IT DOES: Leaves the results of the game of course 12 when A is pressed.
# HOW: Fades the screen and the music out and goes on with RaceSceneTakeDown.
# Entry: nothing. Exit: nothing.
.section .text.CoinGameLeave, "ax", @progbits
.globl CoinGameLeave
CoinGameLeave:
    lui $v0, %hi(pads_pressed)
    lw $v0, %lo(pads_pressed)($v0)
    addiu $sp, $sp, -0x18
    andi $v0, $v0, 0x8000
    beq $v0, $zero, 1f
     sw $ra, 0x10($sp)
    addu $a0, $zero, $zero
    li $a1, 0xFF
    jal ViewFade
     li $a2, 0x10
    jal SongFadeOut
     li $a0, 0x3C
    lui $a0, %hi(RaceSceneTakeDown)
    jal SceneSetStep
     addiu $a0, $a0, %lo(RaceSceneTakeDown)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8003FD84 CoinGameLeaveLost
# WHAT IT DOES: Leaves the game of course 12 when it is lost after a while.
# HOW: Counts the timer down, then fades the screen and the music out and goes on with RaceSceneTakeDown.
# Entry: nothing. Exit: nothing.
.section .text.CoinGameLeaveLost, "ax", @progbits
.globl CoinGameLeaveLost
CoinGameLeaveLost:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneMemory
     nop
    lw $v1, 0x4C($v0)
    addiu $v1, $v1, -0x1
    bne $v1, $zero, 1f
     sw $v1, 0x4C($v0)
    addu $a0, $zero, $zero
    li $a1, 0xFF
    jal ViewFade
     li $a2, 0x10
    jal SongFadeOut
     li $a0, 0x3C
    lui $a0, %hi(RaceSceneTakeDown)
    jal SceneSetStep
     addiu $a0, $a0, %lo(RaceSceneTakeDown)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8003FDD4 ShootingGameEnd
# WHAT IT DOES: Ends the game of shooting the targets.
# HOW: Waits until no shot is in the air any more (all 30 tasks of kind 4 are free). The prize is 300 for each target. All 20
#   win: 5 and 10000 more, or 7 and 20000 more when weapon_shots is 10. Fewer give 6, and so does lost, without a prize.
# Entry: nothing. Exit: nothing.
.section .text.ShootingGameEnd, "ax", @progbits
.globl ShootingGameEnd
ShootingGameEnd:
    addiu $sp, $sp, -0x20
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    lw $v0, 0x4C($s0)
    bne $v0, $zero, 6f
     addiu $v0, $v0, -0x1
    jal TaskRoom
     li $a0, 0x4
    li $v1, 0x1E
    bne $v0, $v1, 7f
     nop
    lbu $v0, 0x7D($s0)
    bne $v0, $zero, 4f
     li $v0, 0x6
    addu $a0, $zero, $zero
    jal TaskEndKindId
     li $a1, 0x1
    jal HitCountMake
     li $a0, 0x1
    lbu $a0, 0x5A($s0)
    sll $v1, $a0, 2
    addu $v1, $v1, $a0
    sll $v0, $v1, 4
    subu $v0, $v0, $v1
    sll $s1, $v0, 2
    li $v0, 0x14
    bne $a0, $v0, 2f
     li $v0, 0x6
    li $v0, 0x5
    lui $at, %hi(race_result)
    sb $v0, %lo(race_result)($at)
    jal SongPlay
     li $a0, 0x8
    lw $v0, 0x10($s0)
    lbu $v1, 0xBD3($v0)
    li $v0, 0xA
    bnel $v1, $v0, 1f
     addiu $s1, $s1, 0x2710
    li $v0, 0x7
    lui $at, %hi(race_result)
    sb $v0, %lo(race_result)($at)
    addiu $s1, $s1, 0x4E20
1:
    jal UnfoldingSignMake
     li $a0, 0x78
    addu $a0, $zero, $zero
    jal FallingPictureMakerMake
     addu $a1, $zero, $zero
    j 3f
     li $v0, 0x1
2:
    lui $at, %hi(race_result)
    sb $v0, %lo(race_result)($at)
    jal SongPlay
     li $a0, 0x9
    li $v0, 0x1
3:
    sb $v0, 0x7B($s0)
    jal PlayerMoneyAdd
     addu $a0, $s1, $zero
    lui $a0, %hi(ShootingGameShowResults)
    j 5f
     addiu $a0, $a0, %lo(ShootingGameShowResults)
4:
    lui $at, %hi(race_result)
    sb $v0, %lo(race_result)($at)
    jal SongPlay
     li $a0, 0x9
    lui $a0, %hi(ShootingGameLeaveLost)
    addiu $a0, $a0, %lo(ShootingGameLeaveLost)
    li $v0, 0x1
    sb $v0, 0x7B($s0)
5:
    jal SceneSetStep
     nop
    li $v0, 0xB4
6:
    sw $v0, 0x4C($s0)
7:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8003FF14 ShootingGameShowResults
# WHAT IT DOES: Shows the results of the shooting game after a while.
# HOW: Counts the timer down, then starts the music for it and makes the task that adds up the money.
# Entry: nothing. Exit: nothing.
.section .text.ShootingGameShowResults, "ax", @progbits
.globl ShootingGameShowResults
ShootingGameShowResults:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneMemory
     nop
    addu $v1, $v0, $zero
    lw $v0, 0x4C($v1)
    addiu $v0, $v0, -0x1
    bne $v0, $zero, 1f
     sw $v0, 0x4C($v1)
    li $v0, 0x1
    sb $v0, 0x7C($v1)
    jal SongPlay
     li $a0, 0xA
    lui $a0, %hi(CoinsWonInit)
    addiu $a0, $a0, %lo(CoinsWonInit)
    li $a1, 0x1
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xE6
    lui $a0, %hi(ShootingGameLeave)
    jal SceneSetStep
     addiu $a0, $a0, %lo(ShootingGameLeave)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8003FF78 ShootingGameLeave
# WHAT IT DOES: Leaves the results of the shooting game when A is pressed.
# HOW: Fades the screen and the music out and goes on with RaceSceneTakeDown.
# Entry: nothing. Exit: nothing.
.section .text.ShootingGameLeave, "ax", @progbits
.globl ShootingGameLeave
ShootingGameLeave:
    lui $v0, %hi(pads_pressed)
    lw $v0, %lo(pads_pressed)($v0)
    addiu $sp, $sp, -0x18
    andi $v0, $v0, 0x8000
    beq $v0, $zero, 1f
     sw $ra, 0x10($sp)
    addu $a0, $zero, $zero
    li $a1, 0xFF
    jal ViewFade
     li $a2, 0x10
    jal SongFadeOut
     li $a0, 0x3C
    lui $a0, %hi(RaceSceneTakeDown)
    jal SceneSetStep
     addiu $a0, $a0, %lo(RaceSceneTakeDown)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8003FFC0 ShootingGameLeaveLost
# WHAT IT DOES: Leaves the shooting game when it is lost after a while.
# HOW: Counts the timer down, then fades the screen and the music out and goes on with RaceSceneTakeDown.
# Entry: nothing. Exit: nothing.
.section .text.ShootingGameLeaveLost, "ax", @progbits
.globl ShootingGameLeaveLost
ShootingGameLeaveLost:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneMemory
     nop
    lw $v1, 0x4C($v0)
    addiu $v1, $v1, -0x1
    bne $v1, $zero, 1f
     sw $v1, 0x4C($v0)
    addu $a0, $zero, $zero
    li $a1, 0xFF
    jal ViewFade
     li $a2, 0x10
    jal SongFadeOut
     li $a0, 0x3C
    lui $a0, %hi(RaceSceneTakeDown)
    jal SceneSetStep
     addiu $a0, $a0, %lo(RaceSceneTakeDown)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80040010 TrickGameEnd
# WHAT IT DOES: Ends the game of tricks.
# HOW: The prize is 50 for each point. 300 points win: 5 and 5000 more; with 600 the race's end is 8. Fewer give 6, and so does lost, without a prize.
# Entry: nothing. Exit: nothing.
.section .text.TrickGameEnd, "ax", @progbits
.globl TrickGameEnd
TrickGameEnd:
    addiu $sp, $sp, -0x20
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    lw $v0, 0x4C($s0)
    bne $v0, $zero, 6f
     addiu $v0, $v0, -0x1
    lbu $v0, 0x7D($s0)
    bne $v0, $zero, 4f
     li $v0, 0x6
    addu $a0, $zero, $zero
    jal TaskEndKindId
     li $a1, 0x1
    jal TrickPointsMake
     li $a0, 0x1
    lw $v0, 0x10($s0)
    lw $v1, 0xB70($v0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v0, $v0, $v1
    slti $v1, $v1, 0x12C
    bne $v1, $zero, 1f
     sll $s1, $v0, 1
    li $v0, 0x5
    lui $at, %hi(race_result)
    sb $v0, %lo(race_result)($at)
    jal SongPlay
     li $a0, 0x8
    jal UnfoldingSignMake
     li $a0, 0x78
    addu $a0, $zero, $zero
    jal FallingPictureMakerMake
     addu $a1, $zero, $zero
    lw $v0, 0x10($s0)
    lw $v0, 0xB70($v0)
    slti $v0, $v0, 0x258
    bne $v0, $zero, 2f
     addiu $s1, $s1, 0x1388
    li $v0, 0x8
    lui $at, %hi(race_result)
    sb $v0, %lo(race_result)($at)
    j 3f
     li $v0, 0x1
1:
    li $v0, 0x6
    lui $at, %hi(race_result)
    sb $v0, %lo(race_result)($at)
    jal SongPlay
     li $a0, 0x9
2:
    li $v0, 0x1
3:
    sb $v0, 0x7B($s0)
    jal PlayerMoneyAdd
     addu $a0, $s1, $zero
    lui $a0, %hi(TrickGameShowResults)
    j 5f
     addiu $a0, $a0, %lo(TrickGameShowResults)
4:
    lui $at, %hi(race_result)
    sb $v0, %lo(race_result)($at)
    jal SongPlay
     li $a0, 0x9
    lui $a0, %hi(TrickGameLeaveLost)
    addiu $a0, $a0, %lo(TrickGameLeaveLost)
    li $v0, 0x1
    sb $v0, 0x7B($s0)
5:
    jal SceneSetStep
     nop
    li $v0, 0xB4
6:
    sw $v0, 0x4C($s0)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8004013C TrickGameShowResults
# WHAT IT DOES: Shows the results of the game of tricks after a while.
# HOW: Counts the timer down, then starts the music for it and makes the task that adds up the money.
# Entry: nothing. Exit: nothing.
.section .text.TrickGameShowResults, "ax", @progbits
.globl TrickGameShowResults
TrickGameShowResults:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneMemory
     nop
    addu $v1, $v0, $zero
    lw $v0, 0x4C($v1)
    addiu $v0, $v0, -0x1
    bne $v0, $zero, 1f
     sw $v0, 0x4C($v1)
    li $v0, 0x1
    sb $v0, 0x7C($v1)
    jal SongPlay
     li $a0, 0xA
    lui $a0, %hi(CoinsWonInit)
    addiu $a0, $a0, %lo(CoinsWonInit)
    li $a1, 0x1
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xE6
    lui $a0, %hi(TrickGameLeave)
    jal SceneSetStep
     addiu $a0, $a0, %lo(TrickGameLeave)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800401A0 TrickGameLeave
# WHAT IT DOES: Leaves the results of the game of tricks when A is pressed.
# HOW: Fades the screen and the music out and goes on with RaceSceneTakeDown.
# Entry: nothing. Exit: nothing.
.section .text.TrickGameLeave, "ax", @progbits
.globl TrickGameLeave
TrickGameLeave:
    lui $v0, %hi(pads_pressed)
    lw $v0, %lo(pads_pressed)($v0)
    addiu $sp, $sp, -0x18
    andi $v0, $v0, 0x8000
    beq $v0, $zero, 1f
     sw $ra, 0x10($sp)
    addu $a0, $zero, $zero
    li $a1, 0xFF
    jal ViewFade
     li $a2, 0x10
    jal SongFadeOut
     li $a0, 0x3C
    lui $a0, %hi(RaceSceneTakeDown)
    jal SceneSetStep
     addiu $a0, $a0, %lo(RaceSceneTakeDown)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800401E8 TrickGameLeaveLost
# WHAT IT DOES: Leaves the game of tricks when it is lost after a while.
# HOW: Counts the timer down, then fades the screen and the music out and goes on with RaceSceneTakeDown.
# Entry: nothing. Exit: nothing.
.section .text.TrickGameLeaveLost, "ax", @progbits
.globl TrickGameLeaveLost
TrickGameLeaveLost:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneMemory
     nop
    lw $v1, 0x4C($v0)
    addiu $v1, $v1, -0x1
    bne $v1, $zero, 1f
     sw $v1, 0x4C($v0)
    addu $a0, $zero, $zero
    li $a1, 0xFF
    jal ViewFade
     li $a2, 0x10
    jal SongFadeOut
     li $a0, 0x3C
    lui $a0, %hi(RaceSceneTakeDown)
    jal SceneSetStep
     addiu $a0, $a0, %lo(RaceSceneTakeDown)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80040238 PlainRaceEnd
# WHAT IT DOES: Ends an ordinary race.
# HOW: Waits, then makes the task that shows the places. The first place gives 3 as the race's end and the music of the winner, the others 4.
# Entry: nothing. Exit: nothing.
.section .text.PlainRaceEnd, "ax", @progbits
.globl PlainRaceEnd
PlainRaceEnd:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    lw $v0, 0x4C($s0)
    bne $v0, $zero, 3f
     addiu $v0, $v0, -0x1
    lui $a0, %hi(GoalPlaceInit)
    addiu $a0, $a0, %lo(GoalPlaceInit)
    li $a1, 0x1
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xE6
    lw $v0, 0x10($s0)
    li $v1, 0xB4
    sw $v1, 0x4C($s0)
    lbu $v0, 0xBC4($v0)
    bne $v0, $zero, 1f
     li $v0, 0x4
    li $v0, 0x3
    lui $at, %hi(race_result)
    sb $v0, %lo(race_result)($at)
    jal SongPlay
     li $a0, 0x8
    addu $a0, $zero, $zero
    jal FallingPictureMakerMake
     addu $a1, $zero, $zero
    jal UnfoldingSignMake
     li $a0, 0x78
    j 2f
     addu $a0, $zero, $zero
1:
    lui $at, %hi(race_result)
    sb $v0, %lo(race_result)($at)
    jal SongPlay
     li $a0, 0x9
    addu $a0, $zero, $zero
2:
    jal TaskEndKindId
     li $a1, 0x1
    li $v0, 0x1
    lui $a0, %hi(PlainRacePayPrize)
    addiu $a0, $a0, %lo(PlainRacePayPrize)
    jal SceneSetStep
     sb $v0, 0x7B($s0)
    j 4f
     nop
3:
    sw $v0, 0x4C($s0)
4:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80040304 PlainRacePayPrize
# WHAT IT DOES: Pays the player of an ordinary race and shows the results.
# HOW: The coins picked up and the course's prize for the place; the fourth loses the coins.
# Entry: nothing. Exit: nothing.
.section .text.PlainRacePayPrize, "ax", @progbits
.globl PlainRacePayPrize
PlainRacePayPrize:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    lw $v0, 0x4C($s0)
    addiu $v0, $v0, -0x1
    bne $v0, $zero, 6f
     sw $v0, 0x4C($s0)
    lw $a0, 0x10($s0)
    li $v0, 0x1
    sb $v0, 0x7C($s0)
    lbu $v1, 0xBC4($a0)
    li $v0, 0x1
    beq $v1, $v0, 3f
     slti $v0, $v1, 0x2
    beql $v0, $zero, 1f
     li $v0, 0x2
    beq $v1, $zero, 2f
     nop
    j 5f
     nop
1:
    beq $v1, $v0, 4f
     li $v0, 0x3
    beql $v1, $v0, 5f
     sw $zero, 0xB6C($a0)
    j 5f
     nop
2:
    jal PlayerMoneyAdd
     lw $a0, 0xB6C($a0)
    lbu $v0, 0x5C($s0)
    sll $v0, $v0, 2
    lui $a0, %hi(first_prizes)
    addu $a0, $a0, $v0
    jal PlayerMoneyAdd
     lw $a0, %lo(first_prizes)($a0)
    j 5f
     nop
3:
    jal PlayerMoneyAdd
     lw $a0, 0xB6C($a0)
    lbu $v0, 0x5C($s0)
    sll $v0, $v0, 2
    lui $a0, %hi(second_prizes)
    addu $a0, $a0, $v0
    jal PlayerMoneyAdd
     lw $a0, %lo(second_prizes)($a0)
    j 5f
     nop
4:
    jal PlayerMoneyAdd
     lw $a0, 0xB6C($a0)
    lbu $v0, 0x5C($s0)
    sll $v0, $v0, 2
    lui $a0, %hi(third_prizes)
    addu $a0, $a0, $v0
    jal PlayerMoneyAdd
     lw $a0, %lo(third_prizes)($a0)
5:
    lui $a0, %hi(CoinsWonInit)
    addiu $a0, $a0, %lo(CoinsWonInit)
    li $a1, 0x1
    addu $a2, $zero, $zero
    jal TaskStart
     li $a3, 0xE6
    jal SongPlay
     li $a0, 0xA
    lui $a0, %hi(PlainRaceLeave)
    jal SceneSetStep
     addiu $a0, $a0, %lo(PlainRaceLeave)
6:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80040420 PlainRaceLeave
# WHAT IT DOES: Leaves the results of an ordinary race when A is pressed.
# HOW: Fades the screen and the music out and goes on with RaceSceneTakeDown.
# Entry: nothing. Exit: nothing.
.section .text.PlainRaceLeave, "ax", @progbits
.globl PlainRaceLeave
PlainRaceLeave:
    lui $v0, %hi(pads_pressed)
    lw $v0, %lo(pads_pressed)($v0)
    addiu $sp, $sp, -0x18
    andi $v0, $v0, 0x8000
    beq $v0, $zero, 1f
     sw $ra, 0x10($sp)
    addu $a0, $zero, $zero
    li $a1, 0xFF
    jal ViewFade
     li $a2, 0x10
    jal SongFadeOut
     li $a0, 0x3C
    lui $a0, %hi(RaceSceneTakeDown)
    jal SceneSetStep
     addiu $a0, $a0, %lo(RaceSceneTakeDown)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80040468 VersusRaceEnd
# WHAT IT DOES: Ends a race between players.
# HOW: Counts the timer down, then starts the music of the results.
# Entry: nothing. Exit: nothing.
.section .text.VersusRaceEnd, "ax", @progbits
.globl VersusRaceEnd
VersusRaceEnd:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneMemory
     nop
    lw $v1, 0x4C($v0)
    addiu $v1, $v1, -0x1
    bne $v1, $zero, 1f
     sw $v1, 0x4C($v0)
    jal SongPlay
     li $a0, 0xA
    lui $a0, %hi(VersusRaceLeave)
    jal SceneSetStep
     addiu $a0, $a0, %lo(VersusRaceLeave)
1:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800404A8 VersusRaceLeave
# WHAT IT DOES: Leaves the results of a race between players when one of the people presses A.
# HOW: Looks at each controller; the first one fades the screen and the music out and goes on with RaceSceneTakeDown.
# Entry: nothing. Exit: nothing.
.section .text.VersusRaceLeave, "ax", @progbits
.globl VersusRaceLeave
VersusRaceLeave:
    addiu $sp, $sp, -0x20
    sw $ra, 0x18($sp)
    jal SceneMemory
     nop
    addu $a1, $v0, $zero
    lbu $v0, 0x5F($a1)
    blez $v0, 3f
     addu $v1, $zero, $zero
    lui $a0, %hi(pads_pressed)
    addiu $a0, $a0, %lo(pads_pressed)
1:
    lw $v0, 0x0($a0)
    andi $v0, $v0, 0x8000
    beq $v0, $zero, 2f
     addiu $v1, $v1, 0x1
    addu $a0, $zero, $zero
    li $a1, 0xFF
    jal ViewFade
     li $a2, 0x10
    jal SongFadeOut
     li $a0, 0x3C
    lui $a0, %hi(RaceSceneTakeDown)
    jal SceneSetStep
     addiu $a0, $a0, %lo(RaceSceneTakeDown)
    j 3f
     nop
2:
    lbu $v0, 0x5F($a1)
    slt $v0, $v1, $v0
    bne $v0, $zero, 1b
     addiu $a0, $a0, 0x4
3:
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80040528 LessonRaceEnd
# WHAT IT DOES: Ends the race of course 15.
# HOW: Counts the timer down; the first place gives 3 as the race's end, the others 4. Then starts the music of the results.
# Entry: nothing. Exit: nothing.
.section .text.LessonRaceEnd, "ax", @progbits
.globl LessonRaceEnd
LessonRaceEnd:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneMemory
     nop
    addu $v1, $v0, $zero
    lw $v0, 0x4C($v1)
    addiu $v0, $v0, -0x1
    bne $v0, $zero, 2f
     sw $v0, 0x4C($v1)
    lw $v0, 0x10($v1)
    lbu $v0, 0xBC4($v0)
    bne $v0, $zero, 1f
     li $v0, 0x4
    li $v0, 0x3
1:
    lui $at, %hi(race_result)
    sb $v0, %lo(race_result)($at)
    jal SongPlay
     li $a0, 0xA
    lui $a0, %hi(LessonRaceLeave)
    jal SceneSetStep
     addiu $a0, $a0, %lo(LessonRaceLeave)
2:
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80040588 LessonRaceLeave
# WHAT IT DOES: Leaves the results of the race of course 15 when one of the people presses A.
# HOW: Looks at each controller; the first one fades the screen and the music out and goes on with RaceSceneTakeDown.
# Entry: nothing. Exit: nothing.
.section .text.LessonRaceLeave, "ax", @progbits
.globl LessonRaceLeave
LessonRaceLeave:
    addiu $sp, $sp, -0x20
    sw $ra, 0x18($sp)
    jal SceneMemory
     nop
    addu $a1, $v0, $zero
    lbu $v0, 0x5F($a1)
    blez $v0, 3f
     addu $v1, $zero, $zero
    lui $a0, %hi(pads_pressed)
    addiu $a0, $a0, %lo(pads_pressed)
1:
    lw $v0, 0x0($a0)
    andi $v0, $v0, 0x8000
    beq $v0, $zero, 2f
     addiu $v1, $v1, 0x1
    addu $a0, $zero, $zero
    li $a1, 0xFF
    jal ViewFade
     li $a2, 0x10
    jal SongFadeOut
     li $a0, 0x3C
    lui $a0, %hi(RaceSceneTakeDown)
    jal SceneSetStep
     addiu $a0, $a0, %lo(RaceSceneTakeDown)
    j 3f
     nop
2:
    lbu $v0, 0x5F($a1)
    slt $v0, $v1, $v0
    bne $v0, $zero, 1b
     addiu $a0, $a0, 0x4
3:
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80040608 RaceSceneTakeDown
# WHAT IT DOES: Takes the race down once the screen is dark.
# HOW: Ends its tasks, closes the views and the riders, and gives every block of memory back.
# Entry: nothing. Exit: nothing.
.section .text.RaceSceneTakeDown, "ax", @progbits
.globl RaceSceneTakeDown
RaceSceneTakeDown:
    addiu $sp, $sp, -0x40
    sw $ra, 0x3C($sp)
    sw $s2, 0x38($sp)
    sw $s1, 0x34($sp)
    jal SceneMemory
     sw $s0, 0x30($sp)
    addu $a0, $zero, $zero
    jal ViewFadeLeft
     addu $s1, $v0, $zero
    bne $v0, $zero, 8f
     addu $a0, $zero, $zero
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    jal ViewClearColour
     addu $a3, $zero, $zero
    jal TaskEndAll
     addu $s0, $zero, $zero
    lbu $v0, 0x5D($s1)
    blezl $v0, 3f
     addu $s0, $zero, $zero
    addu $s2, $zero, $zero
1:
    lw $a0, 0x4($s1)
    jal ViewRemove
     addu $a0, $a0, $s2
    lbu $v0, 0x5D($s1)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 1b
     addiu $s2, $s2, 0x1D8
    lbu $v0, 0x5D($s1)
    blez $v0, 3f
     addu $s0, $zero, $zero
    addu $s2, $zero, $zero
2:
    lw $a0, 0x8($s1)
    jal ViewRemove
     addu $a0, $a0, $s2
    lbu $v0, 0x5D($s1)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 2b
     addiu $s2, $s2, 0x1D8
    lbu $v0, 0x5D($s1)
3:
    blez $v0, 5f
     addu $s0, $zero, $zero
    addu $s2, $zero, $zero
4:
    lw $a0, 0xC($s1)
    jal ViewRemove
     addu $a0, $a0, $s2
    lbu $v0, 0x5D($s1)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 4b
     addiu $s2, $s2, 0x1D8
5:
    lbu $v0, 0x5E($s1)
    blez $v0, 7f
     addu $s0, $zero, $zero
    addu $s2, $zero, $zero
6:
    lw $a0, 0x10($s1)
    jal RiderFilesFree
     addu $a0, $a0, $s2
    lbu $v0, 0x5E($s1)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 6b
     addiu $s2, $s2, 0xBE8
7:
    lw $a0, 0x0($s1)
    jal ViewRemove
     nop
    jal BlockFree
     lw $a0, 0x10($s1)
    jal BlockFree
     lw $a0, 0x0($s1)
    jal BlockFree
     lw $a0, 0x4($s1)
    jal BlockFree
     lw $a0, 0x8($s1)
    jal BlockFree
     lw $a0, 0xC($s1)
    jal BlockFree
     lw $a0, 0x30($s1)
    jal BlockFree
     lw $a0, 0x18($s1)
    jal BlockFree
     lw $a0, 0x1C($s1)
    jal BlockFree
     lw $a0, 0x20($s1)
    jal BlockFree
     lw $a0, 0x28($s1)
    jal BlockFree
     lw $a0, 0x14($s1)
    jal PictureRateSet
     addu $a0, $zero, $zero
    jal MusicStopSounds
     li $a0, 0x14
    lui $a0, %hi(RaceSceneTellResult)
    jal SceneEnd
     addiu $a0, $a0, %lo(RaceSceneTellResult)
    li $v0, 0x1
    lui $at, %hi(reset_seen)
    jal RumbleStopAll
     sb $v0, %lo(reset_seen)($at)
8:
    lw $ra, 0x3C($sp)
    lw $s2, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 800407B4 RaceSceneTellResult
# WHAT IT DOES: Tells the scene that made the race how it ended.
# HOW: Called when the race's memory is free again.
# Entry: nothing. Exit: nothing.
.section .text.RaceSceneTellResult, "ax", @progbits
.globl RaceSceneTellResult
RaceSceneTellResult:
    lui $a0, %hi(race_result)
    lbu $a0, %lo(race_result)($a0)
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SceneSetResult
     nop
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
