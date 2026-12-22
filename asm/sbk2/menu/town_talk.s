# Talking to the people in the town: the walker turns to them, and his figure
# makes the movements that go with what is said.

.set noreorder
.set noat
.set nomacro

# @routine 80036C20 TownTalkBegins
# WHAT IT DOES: Says whether the walker begins to talk to someone, and to whom.
# HOW: He does when he is near one of the people and A is pressed. Nobody is spoken to while the town
#      forbids it.
# Entry: the walker. Exit: 0 for nobody, 1 or 2 for the nearer person.
.section .text.TownTalkBegins, "ax", @progbits
.globl TownTalkBegins
TownTalkBegins:
    addiu $sp, $sp, -0x40
    sw $s4, 0x30($sp)
    addu $s4, $a0, $zero
    sw $ra, 0x3C($sp)
    sw $s6, 0x38($sp)
    sw $s5, 0x34($sp)
    sw $s3, 0x2C($sp)
    sw $s2, 0x28($sp)
    sw $s1, 0x24($sp)
    jal SceneMemory
     sw $s0, 0x20($sp)
    addu $s2, $v0, $zero
    lw $v0, 0x41C($s2)
    beq $v0, $zero, 5f
     li $v1, 0x1
    lbu $v0, 0x421($s2)
    beq $v0, $v1, 7f
     addu $v0, $zero, $zero
    lbu $v0, 0x422($s2)
    beq $v0, $v1, 5f
     lui $v0, 0x100                       # 0x01000000
    sw $v0, 0x14($sp)
    lbu $v0, 0x42A($s2)
    bne $v0, $zero, 4f
     nop
    lw $v0, 0x41C($s2)
    blez $v0, 4f
     addu $s1, $zero, $zero
    lui $s5, 0x37                        # 0x0037FFFF
    ori $s5, $s5, 0xFFFF
    li $s6, 0x11
    addiu $s3, $sp, 0x10
    addu $s0, $s2, $zero
1:
    lw $v1, 0x408($s0)
    lw $a0, 0x34($s4)
    lw $v0, 0x410($s0)
    lw $a1, 0x3C($s4)
    subu $a0, $v1, $a0
    jal LengthFlat
     subu $a1, $v0, $a1
    sw $v0, 0x0($s3)
    slt $v0, $s5, $v0
    bnel $v0, $zero, 3f
     addiu $s3, $s3, 0x4
    lui $v0, %hi(pads_pressed)
    lw $v0, %lo(pads_pressed)($v0)
    andi $v0, $v0, 0x8000
    bnel $v0, $zero, 2f
     sb $s6, 0x42A($s2)
2:
    addiu $s3, $s3, 0x4
3:
    lw $v0, 0x41C($s2)
    addiu $s1, $s1, 0x1
    slt $v0, $s1, $v0
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0x4
4:
    lbu $v1, 0x42A($s2)
    li $v0, 0x11
    beq $v1, $v0, 6f
     nop
5:
    j 7f
     addu $v0, $zero, $zero
6:
    lw $v1, 0x10($sp)
    lw $a0, 0x14($sp)
    slt $v1, $v1, $a0
    bne $v1, $zero, 7f
     li $v0, 0x1
    li $v0, 0x2
7:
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

# @routine 80036D54 TownTalkRun
# WHAT IT DOES: Runs the walker while he talks.
# HOW: He turns to the person, or to the middle between two, at once by half a turn when they are nearly
#      behind him and then by a 64th of a turn a frame. When the person has begun to speak he makes the
#      movements of a list that goes with the chapter and the person. After it he walks on.
# Entry: the walker. Exit: nothing.
# @table 8009E4B0 TownTalkRun_table
.section .text.TownTalkRun, "ax", @progbits
.globl TownTalkRun
TownTalkRun:
    addiu $sp, $sp, -0x48
    sw $s1, 0x34($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x40($sp)
    sw $s3, 0x3C($sp)
    sw $s2, 0x38($sp)
    jal SceneMemory
     sw $s0, 0x30($sp)
    addu $s2, $v0, $zero
    lbu $v0, 0x42A($s2)
    srl $s3, $v0, 4
    andi $v0, $v0, 0xF
    addiu $v1, $s3, -0x1
    sb $v0, 0x42A($s2)
    sltiu $v0, $v1, 0x6
    beq $v0, $zero, 29f
     sll $v0, $v1, 2
    lui $at, %hi(TownTalkRun_table)
    addu $at, $at, $v0
    lw $v0, %lo(TownTalkRun_table)($at)
    jr $v0
     nop
1:
    lw $v1, 0x41C($s2)
    li $v0, 0x2
    bne $v1, $v0, 2f
     nop
    lw $v0, 0x408($s2)
    lw $v1, 0x40C($s2)
    lw $a1, 0x414($s2)
    addu $v0, $v0, $v1
    srl $a0, $v0, 31
    lw $v1, 0x410($s2)
    addu $v0, $v0, $a0
    sra $a0, $v0, 1
    addu $v1, $v1, $a1
    srl $v0, $v1, 31
    addu $v1, $v1, $v0
    j 3f
     sra $a1, $v1, 1
2:
    lw $a0, 0x408($s2)
    lw $a1, 0x410($s2)
3:
    lhu $s0, 0x44($s1)
    lhu $v0, 0x48($s1)
    lw $a2, 0x34($s1)
    lw $a3, 0x3C($s1)
    addu $s0, $s0, $v0
    jal DirectionBetween
     andi $s0, $s0, 0x1FFF
    addu $a0, $s0, $zero
    sll $a1, $v0, 16
    sra $a1, $a1, 16
    jal AngleDistance
     addu $s0, $v0, $zero
    addu $a2, $v0, $zero
    sll $v0, $a2, 16
    bgezl $v0, 4f
     sb $zero, 0x5D($s1)
    li $v0, 0x1
    sb $v0, 0x5D($s1)
    sll $v0, $a2, 16
4:
    sra $v0, $v0, 16
    bgez $v0, 5f
     addu $v1, $v0, $zero
    subu $v1, $zero, $v1
5:
    slti $v0, $v1, 0xAAB
    bne $v0, $zero, 7f
     slti $v0, $v1, 0x2AA
    lhu $a0, 0x44($s1)
    lhu $v0, 0x48($s1)
    sll $a1, $s0, 16
    sra $a1, $a1, 16
    li $s0, 0x1
    sb $s0, 0x400($s2)
    sb $zero, 0x401($s2)
    addu $a0, $a0, $v0
    addiu $a0, $a0, 0x1000
    jal AngleDistance
     andi $a0, $a0, 0x1FFF
    addu $a2, $v0, $zero
    sll $v0, $a2, 16
    bgezl $v0, 6f
     sb $zero, 0x5D($s1)
    sb $s0, 0x5D($s1)
6:
    lhu $v0, 0x44($s1)
    addiu $v0, $v0, 0x1000
    andi $v0, $v0, 0x1FFF
    j 10f
     sh $v0, 0x44($s1)
7:
    beq $v0, $zero, 8f
     li $v0, 0x2
    j 9f
     sb $zero, 0x400($s2)
8:
    sb $v0, 0x400($s2)
9:
    li $v0, 0x1
    sb $v0, 0x401($s2)
10:
    addu $a0, $s1, $zero
    lhu $a1, 0x44($s1)
    lhu $v0, 0x44($s1)
    li $s3, 0x2
    andi $a1, $a1, 0x1FFF
    addu $v0, $v0, $a2
    andi $v0, $v0, 0x1FFF
    j 17f
     sh $v0, 0x46($s1)
11:
    lh $a0, 0x44($s1)
    jal AngleDistance
     lh $a1, 0x46($s1)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    bgez $v0, 12f
     addu $v1, $v0, $zero
    subu $v1, $zero, $v1
12:
    slti $v0, $v1, 0x80
    beq $v0, $zero, 13f
     addu $a2, $v1, $zero
    sb $zero, 0x400($s2)
    j 14f
     li $s3, 0x3
13:
    li $a2, 0x80
14:
    lbu $v0, 0x5D($s1)
    beq $v0, $zero, 15f
     sll $v0, $a2, 16
    sra $v0, $v0, 16
    subu $a2, $zero, $v0
15:
    lbu $v1, 0x400($s2)
    li $v0, 0x1
    bne $v1, $v0, 16f
     nop
    lbu $v0, 0x401($s2)
    bnel $v0, $zero, 16f
     sb $zero, 0x400($s2)
16:
    lhu $v0, 0x44($s1)
    addu $a0, $s1, $zero
    addu $v0, $v0, $a2
    andi $a1, $v0, 0x1FFF
    sh $v0, 0x44($s1)
17:
    jal TurnY
     addiu $s0, $s1, 0x20
    lhu $a1, 0x48($s1)
    jal TurnY
     addu $a0, $s0, $zero
    addu $a0, $s1, $zero
    addu $a1, $s0, $zero
    jal XformJoin
     addiu $a2, $sp, 0x10
    addiu $a0, $s2, 0x3B0
    addiu $a1, $sp, 0x10
    jal memcpy
     li $a2, 0x20
    j 29f
     nop
18:
    lbu $v1, 0x42A($s2)
    li $v0, 0x5
    bne $v1, $v0, 22f
     li $v0, 0x1
    lw $v1, 0x41C($s2)
    bne $v1, $v0, 19f
     nop
    lui $a1, %hi(session)
    lw $a1, %lo(session)($a1)
    lbu $v1, 0x9($a1)
    lui $a0, %hi(town_person_moves)
    addiu $a0, $a0, %lo(town_person_moves)
    sll $v0, $v1, 3
    subu $v0, $v0, $v1
    lbu $v1, 0x420($s2)
    sll $v0, $v0, 2
    addu $v0, $v0, $a0
    sll $v1, $v1, 2
    addu $v1, $v1, $v0
    lw $v0, 0x0($v1)
    sw $v0, 0x40($s1)
    lbu $v1, 0x9($a1)
    lui $a0, %hi(town_person_talk)
    addiu $a0, $a0, %lo(town_person_talk)
    sll $v0, $v1, 3
    subu $v0, $v0, $v1
    lbu $v1, 0x420($s2)
    sll $v0, $v0, 1
    addu $v0, $v0, $a0
    sll $v1, $v1, 1
    addu $v1, $v1, $v0
    j 20f
     lhu $a0, 0x0($v1)
19:
    lbu $v0, 0x42C($s2)
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    sll $v0, $v0, 2
    lui $at, %hi(town_pair_moves)
    addu $at, $at, $v0
    lw $v0, %lo(town_pair_moves)($at)
    sw $v0, 0x40($s1)
    lbu $v1, 0x9($v1)
    lui $a0, %hi(town_pair_talk)
    addiu $a0, $a0, %lo(town_pair_talk)
    lbu $v0, 0x42C($s2)
    sll $v1, $v1, 4
    addu $v1, $v1, $a0
    sll $v0, $v0, 1
    addu $v0, $v0, $v1
    lhu $a0, 0x0($v0)
20:
    jal ChannelPlayFullLowEcho
     addu $a1, $zero, $zero
    jal TownTalkSpecialLine
     addu $a0, $s1, $zero
    lw $v0, 0x40($s1)
    lhu $v0, 0x0($v0)
    sb $v0, 0x400($s2)
    lw $v0, 0x40($s1)
    addiu $v0, $v0, 0x2
    sw $v0, 0x40($s1)
    lbu $v0, 0x400($s2)
    bne $v0, $zero, 21f
     sb $zero, 0x401($s2)
    lw $v1, 0x41C($s2)
    li $v0, 0x2
    beq $v1, $v0, 24f
     li $s3, 0x6
21:
    j 29f
     li $s3, 0x4
22:
    lbu $v1, 0x400($s2)
    bne $v1, $v0, 29f
     nop
    lbu $v0, 0x401($s2)
    bnel $v0, $zero, 29f
     sb $zero, 0x400($s2)
    j 29f
     nop
23:
    lbu $v0, 0x401($s2)
    beq $v0, $zero, 29f
     nop
    sb $zero, 0x401($s2)
    lw $v0, 0x40($s1)
    lhu $a0, 0x0($v0)
    ori $v0, $zero, 0xFFFF
    andi $v1, $a0, 0xFFFF
    bnel $v1, $v0, 26f
     sb $a0, 0x400($s2)
    lbu $v0, 0x400($s2)
    bne $v0, $zero, 25f
     li $s3, 0x5
    li $s3, 0x6
24:
    j 29f
     sb $zero, 0x402($s2)
25:
    j 29f
     sb $zero, 0x400($s2)
26:
    lw $v0, 0x40($s1)
    addiu $v0, $v0, 0x2
    j 29f
     sw $v0, 0x40($s1)
27:
    addu $s3, $zero, $zero
    li $v0, 0xFF
    lui $a0, %hi(TownWalkUpdate)
    addiu $a0, $a0, %lo(TownWalkUpdate)
    jal TaskSetStep
     sb $v0, 0x403($s2)
    j 29f
     nop
28:
    lbu $v0, 0x402($s2)
    li $v1, 0x14
    addiu $v0, $v0, 0x1
    sb $v0, 0x402($s2)
    andi $v0, $v0, 0xFF
    bne $v0, $v1, 29f
     nop
    sb $zero, 0x402($s2)
    li $s3, 0x5
29:
    lbu $v0, 0x42A($s2)
    lbu $a0, 0x422($s2)
    sll $v1, $s3, 4
    or $v0, $v0, $v1
    sb $v0, 0x42A($s2)
    li $v0, 0x1
    bne $a0, $v0, 30f
     nop
    lui $a0, %hi(TownWalkUpdate)
    addiu $a0, $a0, %lo(TownWalkUpdate)
    jal TaskSetStep
     sb $zero, 0x42A($s2)
30:
    lw $ra, 0x40($sp)
    lw $s3, 0x3C($sp)
    lw $s2, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x48
.section .rodata.TownTalkRun_table, "a", @progbits
TownTalkRun_table:
    .word 1b
    .word 11b
    .word 18b
    .word 23b
    .word 27b
    .word 28b

# @routine 800371CC TownTalkSpecialLine
# WHAT IT DOES: Changes what is said and done in one case: person 3 with line 8.
# HOW: Puts another list of movements, another sound and another look in place.
# Entry: the walker. Exit: nothing.
.section .text.TownTalkSpecialLine, "ax", @progbits
.globl TownTalkSpecialLine
TownTalkSpecialLine:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    lbu $v1, 0x420($s0)
    li $v0, 0x3
    bne $v1, $v0, 1f
     li $v0, 0x8
    lbu $v1, 0x42D($s0)
    bne $v1, $v0, 1f
     nop
    lui $v1, %hi(session)
    lw $v1, %lo(session)($v1)
    lui $v0, %hi(town_chapter_moves)
    addiu $v0, $v0, %lo(town_chapter_moves)
    sw $v0, 0x40($s1)
    lbu $v0, 0x9($v1)
    sll $v0, $v0, 1
    lui $a0, %hi(town_chapter_talk)
    addu $a0, $a0, $v0
    lhu $a0, %lo(town_chapter_talk)($a0)
    jal ChannelPlayFullLowEcho
     addu $a1, $zero, $zero
    lui $v0, %hi(session)
    lw $v0, %lo(session)($v0)
    lbu $v0, 0x9($v0)
    lui $at, %hi(town_chapter_looks)
    addu $at, $at, $v0
    lbu $v0, %lo(town_chapter_looks)($at)
    sb $v0, 0x403($s0)
1:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20
