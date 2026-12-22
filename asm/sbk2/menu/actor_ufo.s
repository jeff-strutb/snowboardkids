# The flying saucer among the actors: its body, the ring that spins around it
# and the beam it lets down.

.set noreorder
.set noat
.set nomacro

# @routine 80005808 UfoStart
# WHAT IT DOES: Starts the flying saucer's own task.
# HOW: Loads the actor's files once for each of the three models, and the pictures of the beam.
# Entry: the task. Exit: nothing.
.section .text.UfoStart, "ax", @progbits
.globl UfoStart
UfoStart:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    addiu $a0, $s0, 0x4
    sw $s1, 0x14($sp)
    lui $s1, %hi(identity_matrix)
    addiu $s1, $s1, %lo(identity_matrix)
    addu $a1, $s1, $zero
    sw $ra, 0x18($sp)
    jal memcpy
     li $a2, 0x20
    lw $a0, 0x0($s0)
    jal ActorLoadLists
     nop
    lw $a0, 0x0($s0)
    jal ActorLoadTextures
     sw $v0, 0x28($s0)
    addiu $a0, $s0, 0x40
    addu $a1, $s1, $zero
    li $a2, 0x20
    sw $v0, 0x2C($s0)
    lui $v0, %hi(ufo_body_lists)
    addiu $v0, $v0, %lo(ufo_body_lists)
    sw $zero, 0x30($s0)
    jal memcpy
     sw $v0, 0x24($s0)
    lw $a0, 0x0($s0)
    jal ActorLoadLists
     nop
    lw $a0, 0x0($s0)
    jal ActorLoadTextures
     sw $v0, 0x64($s0)
    addiu $a0, $s0, 0x94
    addu $a1, $s1, $zero
    li $a2, 0x20
    sw $v0, 0x68($s0)
    lui $v0, %hi(ufo_ring_lists)
    addiu $v0, $v0, %lo(ufo_ring_lists)
    sw $zero, 0x6C($s0)
    jal memcpy
     sw $v0, 0x60($s0)
    lw $a0, 0x0($s0)
    jal ActorLoadLists
     nop
    lw $a0, 0x0($s0)
    jal ActorLoadTextures
     sw $v0, 0xB8($s0)
    lw $a0, 0x0($s0)
    sw $v0, 0xBC($s0)
    lui $v0, %hi(ufo_beam_lists)
    addiu $v0, $v0, %lo(ufo_beam_lists)
    sw $v0, 0xB4($s0)
    li $v0, 0x2000
    sw $zero, 0xC0($s0)
    sw $v0, 0x7C($s0)
    sh $zero, 0x80($s0)
    sb $zero, 0x82($s0)
    sb $zero, 0x83($s0)
    sw $zero, 0x84($s0)
    jal ActorLoadExtra
     sw $zero, 0x88($s0)
    lui $a0, %hi(UfoEnd)
    addiu $a0, $a0, %lo(UfoEnd)
    sw $v0, 0xD0($s0)
    li $v0, -0x10
    sh $zero, 0xD8($s0)
    sh $zero, 0xDA($s0)
    sh $zero, 0xDC($s0)
    sh $v0, 0xDE($s0)
    sh $zero, 0xE0($s0)
    sh $zero, 0xE2($s0)
    sh $zero, 0xE4($s0)
    sb $zero, 0x92($s0)
    sh $zero, 0x90($s0)
    sw $zero, 0x8C($s0)
    jal TaskSetEnd
     sb $zero, 0x93($s0)
    lui $a0, %hi(UfoUpdate)
    jal TaskSetStep
     addiu $a0, $a0, %lo(UfoUpdate)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8000595C UfoUpdate
# WHAT IT DOES: Runs and draws the flying saucer, until its actor ends.
# HOW: The actor's signal says what changes: how high the body is, whether the ring is there, the beam, and whether it all bobs up and down. The beam opens to twice its height and closes again while its texture runs down. Nothing makes the body shrink, though the code for it is there.
# Entry: the task. Exit: nothing.
# @table 8009DD10 UfoUpdate_table
.section .text.UfoUpdate, "ax", @progbits
.globl UfoUpdate
UfoUpdate:
    addiu $sp, $sp, -0x60
    sw $s1, 0x54($sp)
    addu $s1, $a0, $zero
    addiu $a0, $sp, 0x10
    sw $s0, 0x50($sp)
    lui $s0, %hi(identity_matrix)
    addiu $s0, $s0, %lo(identity_matrix)
    addu $a1, $s0, $zero
    sw $ra, 0x58($sp)
    jal memcpy
     li $a2, 0x20
    addiu $a0, $sp, 0x30
    addu $a1, $s0, $zero
    jal memcpy
     li $a2, 0x20
    lw $a0, 0x0($s1)
    lb $v1, 0x3C($a0)
    li $v0, 0x1
    bne $v1, $v0, 1f
     addu $a1, $zero, $zero
    jal TaskEnd
     nop
    j 27f
     nop
1:
    lb $v1, 0x3D($a0)
    sltiu $v0, $v1, 0xA
    beq $v0, $zero, 2f
     sll $v0, $v1, 2
    lui $at, %hi(UfoUpdate_table)
    addu $at, $at, $v0
    lw $v0, %lo(UfoUpdate_table)($at)
    jr $v0
     nop
2:
    li $v0, 0x2000
    sw $v0, 0x7C($s1)
    j 12f
     sb $zero, 0x93($s1)
3:
    li $v0, 0x2
    j 12f
     sb $v0, 0x93($s1)
4:
    li $v0, 0x3
    sb $v0, 0x93($s1)
    j 12f
     sw $zero, 0x7C($s1)
5:
    li $v0, 0x1
    j 12f
     sb $v0, 0x82($s1)
6:
    j 12f
     sb $zero, 0x82($s1)
7:
    li $v0, 0x1
    j 12f
     sb $v0, 0x83($s1)
8:
    li $v0, 0x2
    j 12f
     sb $v0, 0x83($s1)
9:
    lb $v0, 0x92($s1)
    beql $v0, $zero, 10f
     sh $zero, 0x90($s1)
10:
    li $v0, 0x1
    j 12f
     sb $v0, 0x92($s1)
11:
    sb $zero, 0x92($s1)
12:
    lb $v1, 0x93($s1)
    li $v0, 0x1
    beq $v1, $v0, 13f
     li $v0, 0x2
    beq $v1, $v0, 14f
     nop
    j 15f
     nop
13:
    lw $v0, 0x7C($s1)
    addiu $v0, $v0, -0x111
    bgez $v0, 15f
     sw $v0, 0x7C($s1)
    j 15f
     sw $zero, 0x7C($s1)
14:
    lw $v0, 0x7C($s1)
    addiu $v0, $v0, 0x111
    sw $v0, 0x7C($s1)
    slti $v0, $v0, 0x2001
    bne $v0, $zero, 15f
     li $v0, 0x2000
    sw $v0, 0x7C($s1)
15:
    lhu $v0, 0x90($s1)
    lb $v1, 0x92($s1)
    addiu $v0, $v0, 0x88
    beq $v1, $zero, 16f
     sh $v0, 0x90($s1)
    j 17f
     li $a1, 0x1
16:
    sw $zero, 0x8C($s1)
    sh $zero, 0x90($s1)
17:
    beq $a1, $zero, 18f
     nop
    jal Sine
     lh $a0, 0x90($s1)
    sll $v0, $v0, 2
    sra $v0, $v0, 8
    sll $v0, $v0, 11
    sw $v0, 0x8C($s1)
18:
    lw $v0, 0x0($s1)
    lw $v1, 0x8C($s1)
    sw $v1, 0x44($v0)
    lb $v1, 0x83($s1)
    li $v0, 0x1
    beq $v1, $v0, 19f
     li $v0, 0x2
    beq $v1, $v0, 21f
     addiu $a0, $sp, 0x10
    j 24f
     nop
19:
    lw $v0, 0x84($s1)
    addiu $v0, $v0, 0x222
    sw $v0, 0x84($s1)
    lw $v0, 0x88($s1)
    lw $v1, 0x84($s1)
    addiu $v0, $v0, 0x111
    slti $v1, $v1, 0x4001
    bne $v1, $zero, 20f
     sw $v0, 0x88($s1)
    li $v0, 0x4000
    sw $v0, 0x84($s1)
20:
    lw $v0, 0x88($s1)
    slti $v0, $v0, 0x2001
    bne $v0, $zero, 24f
     addiu $a0, $sp, 0x10
    li $v0, 0x2000
    j 24f
     sw $v0, 0x88($s1)
21:
    lw $v0, 0x84($s1)
    addiu $v0, $v0, -0x222
    sw $v0, 0x84($s1)
    lw $v0, 0x88($s1)
    lw $v1, 0x84($s1)
    addiu $v0, $v0, -0x111
    bgez $v1, 22f
     sw $v0, 0x88($s1)
    sw $zero, 0x84($s1)
22:
    lw $v0, 0x88($s1)
    bltzl $v0, 23f
     sw $zero, 0x88($s1)
23:
    lw $v0, 0x84($s1)
    bne $v0, $zero, 24f
     addiu $a0, $sp, 0x10
    lw $v0, 0x88($s1)
    beql $v0, $zero, 24f
     sb $zero, 0x83($s1)
    addiu $a0, $sp, 0x10
24:
    jal TurnY
     li $a1, 0x400
    addiu $a0, $sp, 0x10
    lw $a1, 0x0($s1)
    addiu $s0, $s1, 0x4
    addu $a2, $s0, $zero
    jal XformJoin
     addiu $a1, $a1, 0x18
    lw $a1, 0x0($s1)
    addiu $a0, $s1, 0x18
    li $a2, 0xC
    jal memcpy
     addiu $a1, $a1, 0x2C
    addu $a0, $s0, $zero
    li $a1, 0x2000
    lw $v0, 0x1C($s1)
    lw $v1, 0x8C($s1)
    lh $a2, 0x7E($s1)
    li $a3, 0x2000
    addu $v0, $v0, $v1
    jal TurnScale
     sw $v0, 0x1C($s1)
    lw $v0, 0x7C($s1)
    beq $v0, $zero, 25f
     nop
    lw $a0, 0x0($s1)
    jal ActorDrawModel
     addu $a1, $s0, $zero
25:
    lb $v0, 0x82($s1)
    bne $v0, $zero, 26f
     addiu $s0, $sp, 0x30
    lhu $v0, 0x80($s1)
    addu $a0, $s0, $zero
    addiu $v0, $v0, -0xF
    andi $a1, $v0, 0xFFFF
    jal TurnY
     sh $v0, 0x80($s1)
    addu $a0, $s0, $zero
    lw $a1, 0x0($s1)
    addiu $s0, $s1, 0x40
    addu $a2, $s0, $zero
    jal XformJoin
     addiu $a1, $a1, 0x18
    lui $a2, 0x16                        # 0x00166666
    ori $a2, $a2, 0x6666
    lw $a0, 0x0($s1)
    lw $v0, 0x58($s1)
    lw $v1, 0x8C($s1)
    addu $a1, $s0, $zero
    addu $v0, $v0, $a2
    sw $v0, 0x58($s1)
    addu $v0, $v0, $v1
    jal ActorDrawModel
     sw $v0, 0x58($s1)
26:
    lb $v0, 0x83($s1)
    beq $v0, $zero, 27f
     nop
    jal ActorIsSeen
     lw $a0, 0x0($s1)
    beq $v0, $zero, 27f
     addiu $s0, $s1, 0x94
    lw $a1, 0x0($s1)
    addu $a0, $s0, $zero
    li $a2, 0x20
    jal memcpy
     addiu $a1, $a1, 0x18
    addu $a0, $s0, $zero
    lh $a1, 0x8A($s1)
    lw $v0, 0xAC($s1)
    lw $v1, 0x8C($s1)
    lh $a2, 0x86($s1)
    addu $a3, $a1, $zero
    addu $v0, $v0, $v1
    jal TurnScale
     sw $v0, 0xAC($s1)
    lhu $v0, 0xD8($s1)
    lhu $a0, 0xDC($s1)
    lhu $v1, 0xDA($s1)
    lhu $a1, 0xDE($s1)
    addu $v0, $v0, $a0
    sh $v0, 0xD8($s1)
    lbu $v0, 0xD9($s1)
    addu $v1, $v1, $a1
    sh $v1, 0xDA($s1)
    lbu $v1, 0xDB($s1)
    lw $a0, 0x0($s1)
    sh $v0, 0xD8($s1)
    sh $v1, 0xDA($s1)
    lw $v0, 0x10($a0)
    lhu $a0, 0x16($v0)
    jal SlidingAdd
     addu $a1, $s0, $zero
27:
    lw $ra, 0x58($sp)
    lw $s1, 0x54($sp)
    lw $s0, 0x50($sp)
    jr $ra
     addiu $sp, $sp, 0x60
.section .rodata.UfoUpdate_table, "a", @progbits
UfoUpdate_table:
    .word 2b
    .word 12b
    .word 3b
    .word 4b
    .word 5b
    .word 6b
    .word 7b
    .word 8b
    .word 9b
    .word 11b

# @routine 80005D30 UfoEnd
# WHAT IT DOES: Gives the flying saucer's memory back.
# HOW: Frees the pictures and the files of all three models.
# Entry: the task. Exit: nothing.
.section .text.UfoEnd, "ax", @progbits
.globl UfoEnd
UfoEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0xD0($s0)
    lw $a0, 0xB8($s0)
    jal BlockFree
     sw $v0, 0xD0($s0)
    lw $a0, 0xBC($s0)
    jal BlockFree
     sw $v0, 0xB8($s0)
    lw $a0, 0x28($s0)
    jal BlockFree
     sw $v0, 0xBC($s0)
    lw $a0, 0x2C($s0)
    jal BlockFree
     sw $v0, 0x28($s0)
    lw $a0, 0x64($s0)
    jal BlockFree
     sw $v0, 0x2C($s0)
    lw $a0, 0x68($s0)
    jal BlockFree
     sw $v0, 0x64($s0)
    sw $v0, 0x68($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
