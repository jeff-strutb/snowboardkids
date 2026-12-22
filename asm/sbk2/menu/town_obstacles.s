# What the walker bumps into in the town: two round things that stand there
# and the people.

.set noreorder
.set noat
.set nomacro

# @routine 80019510 TownObstacleFind
# WHAT IT DOES: Tells whether a place in the town is inside one of the things that stand there.
# HOW: Compares its distance from each one's middle with both radii together.
# Entry: the place, the radius of who stands on it. Exit: the thing's number from 1 on, or 0.
.section .text.TownObstacleFind, "ax", @progbits
.globl TownObstacleFind
TownObstacleFind:
    addiu $sp, $sp, -0x38
    sw $s5, 0x2C($sp)
    addu $s5, $a0, $zero
    sw $s6, 0x30($sp)
    addu $s6, $a1, $zero
    sw $s0, 0x18($sp)
    addu $s0, $a2, $zero
    sw $ra, 0x34($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    jal SceneMemory
     sw $s1, 0x1C($sp)
    addu $s1, $zero, $zero
    sll $s0, $s0, 16
    sra $s4, $s0, 16
    lui $v0, %hi(town_obstacles)
    addiu $v0, $v0, %lo(town_obstacles)
    addiu $s3, $v0, 0x4
    addiu $s2, $v0, 0x2
    addu $s0, $v0, $zero
1:
    lh $v0, 0x0($s0)
    sll $v0, $v0, 16
    subu $v0, $s5, $v0
    mult $v0, $v0
    lh $v0, 0x0($s2)
    mfhi $a0
    mflo $a1
    sll $v0, $v0, 16
    subu $v0, $s6, $v0
    mult $v0, $v0
    mfhi $t0
    mflo $t1
    sw $t0, 0x10($sp)
    sw $t1, 0x14($sp)
    addu $a1, $a1, $t1
    sltu $v0, $a1, $t1
    addu $a0, $a0, $t0
    jal SquareRootLong
     addu $a0, $a0, $v0
    lh $v1, 0x0($s3)
    addu $v1, $v1, $s4
    sll $v1, $v1, 16
    slt $v0, $v0, $v1
    bne $v0, $zero, 2f
     addiu $v0, $s1, 0x1
    addiu $s3, $s3, 0x6
    addiu $s2, $s2, 0x6
    addiu $s1, $s1, 0x1
    slti $v0, $s1, 0x2
    bne $v0, $zero, 1b
     addiu $s0, $s0, 0x6
    addu $v0, $zero, $zero
2:
    lw $ra, 0x34($sp)
    lw $s6, 0x30($sp)
    lw $s5, 0x2C($sp)
    lw $s4, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 8001960C TownObstaclePush
# WHAT IT DOES: Pushes a place out of the thing it is inside of.
# HOW: To the thing's edge, along the line from its middle.
# Entry: the place, the radius of who stands on it, the thing's number from 1 on. Exit: nothing.
.section .text.TownObstaclePush, "ax", @progbits
.globl TownObstaclePush
TownObstaclePush:
    addiu $sp, $sp, -0x38
    sw $s4, 0x20($sp)
    addu $s4, $a0, $zero
    sw $s3, 0x1C($sp)
    addu $s3, $a1, $zero
    sw $s0, 0x10($sp)
    addu $s0, $a2, $zero
    sw $ra, 0x30($sp)
    sw $s7, 0x2C($sp)
    sw $s6, 0x28($sp)
    sw $s5, 0x24($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    addiu $s0, $s0, -0x1
    lui $s2, %hi(town_obstacles)
    addiu $s2, $s2, %lo(town_obstacles)
    sll $s1, $s0, 1
    addu $s1, $s1, $s0
    sll $s1, $s1, 1
    addu $s7, $s1, $s2
    lh $a0, 0x0($s7)
    addiu $v0, $s2, 0x2
    addu $s6, $s1, $v0
    lh $a1, 0x0($s6)
    lw $a2, 0x0($s4)
    lw $a3, 0x8($s4)
    sll $a0, $a0, 16
    jal DirectionBetween
     sll $a1, $a1, 16
    sll $v0, $v0, 16
    sra $s5, $v0, 16
    addu $a0, $s5, $zero
    addu $s2, $s2, $s1
    lh $s0, 0x4($s2)
    sll $s3, $s3, 16
    sra $s3, $s3, 16
    addu $s0, $s0, $s3
    jal Sine
     sll $s0, $s0, 16
    sra $s0, $s0, 8
    subu $s0, $zero, $s0
    mult $v0, $s0
    mflo $v0
    nop
    nop
    bltzl $v0, 1f
     addiu $v0, $v0, 0x1FFF
1:
    sra $v0, $v0, 13
    sll $s1, $v0, 8
    jal Cosine
     addu $a0, $s5, $zero
    nop
    mult $v0, $s0
    mflo $s0
    nop
    nop
    bltzl $s0, 2f
     addiu $s0, $s0, 0x1FFF
2:
    lh $v0, 0x0($s7)
    lh $v1, 0x0($s6)
    sll $v0, $v0, 16
    addu $s1, $s1, $v0
    sra $v0, $s0, 13
    sll $v0, $v0, 8
    sll $v1, $v1, 16
    addu $v0, $v0, $v1
    sw $s1, 0x0($s4)
    sw $v0, 0x8($s4)
    lw $ra, 0x30($sp)
    lw $s7, 0x2C($sp)
    lw $s6, 0x28($sp)
    lw $s5, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 8001974C TownPersonFind
# WHAT IT DOES: Tells whether a place in the town is inside one of the people.
# HOW: Compares the distance with both radii together.
# Entry: the place, which person. Exit: the person's number from 1 on, or 0.
.section .text.TownPersonFind, "ax", @progbits
.globl TownPersonFind
TownPersonFind:
    addiu $sp, $sp, -0x28
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $s2, 0x18($sp)
    addu $s2, $a1, $zero
    sw $s3, 0x1C($sp)
    addu $s3, $a2, $zero
    sw $ra, 0x20($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    sll $v0, $s3, 2
    addu $v0, $v0, $s0
    lw $a0, 0x408($v0)
    lw $a1, 0x410($v0)
    subu $a0, $s1, $a0
    jal LengthFlat
     subu $a1, $s2, $a1
    lh $a0, 0x3FE($s0)
    sll $v1, $s3, 1
    addu $v1, $v1, $s0
    lh $v1, 0x418($v1)
    addu $a0, $a0, $v1
    sll $a0, $a0, 16
    slt $v0, $v0, $a0
    bne $v0, $zero, 1f
     addiu $v0, $s3, 0x1
    addu $v0, $zero, $zero
1:
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 800197D8 TownPersonPush
# WHAT IT DOES: Pushes the walker out of a person.
# HOW: To the person's edge, along the line from his middle, and takes the new distance from the town's middle.
# Entry: the walker, the place, the person's number from 1 on. Exit: nothing.
.section .text.TownPersonPush, "ax", @progbits
.globl TownPersonPush
TownPersonPush:
    addiu $sp, $sp, -0x30
    sw $s5, 0x24($sp)
    addu $s5, $a0, $zero
    sw $s3, 0x1C($sp)
    addu $s3, $a1, $zero
    sw $s0, 0x10($sp)
    addu $s0, $a2, $zero
    sw $ra, 0x28($sp)
    sw $s4, 0x20($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    addiu $s0, $s0, -0x1
    addu $s1, $v0, $zero
    sll $v0, $s0, 2
    addu $s2, $v0, $s1
    lw $a0, 0x408($s2)
    lw $a1, 0x410($s2)
    lw $a2, 0x0($s3)
    lw $a3, 0x8($s3)
    jal DirectionBetween
     sll $s0, $s0, 1
    addu $s0, $s0, $s1
    lh $s0, 0x418($s0)
    lh $v1, 0x3FE($s1)
    sll $v0, $v0, 16
    sra $s4, $v0, 16
    addu $a0, $s4, $zero
    addu $s0, $s0, $v1
    jal Sine
     sll $s0, $s0, 16
    sra $s0, $s0, 8
    subu $s0, $zero, $s0
    mult $v0, $s0
    mflo $v0
    nop
    nop
    bltzl $v0, 1f
     addiu $v0, $v0, 0x1FFF
1:
    sra $v0, $v0, 13
    sll $s1, $v0, 8
    jal Cosine
     addu $a0, $s4, $zero
    nop
    mult $v0, $s0
    mflo $a1
    nop
    nop
    bltzl $a1, 2f
     addiu $a1, $a1, 0x1FFF
2:
    lw $v0, 0x408($s2)
    lw $v1, 0x410($s2)
    sra $a1, $a1, 13
    addu $s1, $s1, $v0
    sw $s1, 0x0($s3)
    lw $a0, 0x0($s3)
    sll $a1, $a1, 8
    addu $a1, $a1, $v1
    jal LengthFlat
     sw $a1, 0x8($s3)
    sw $v0, 0x4C($s5)
    lw $ra, 0x28($sp)
    lw $s5, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 800198F0 TownPersonMeets
# WHAT IT DOES: Tells whether a person would run into the walker.
# HOW: Compares the distance with both radii together.
# Entry: the place, which person. Exit: 1 or 0.
.section .text.TownPersonMeets, "ax", @progbits
.globl TownPersonMeets
TownPersonMeets:
    addiu $sp, $sp, -0x28
    sw $s2, 0x18($sp)
    addu $s2, $a0, $zero
    sw $s3, 0x1C($sp)
    addu $s3, $a1, $zero
    sw $s0, 0x10($sp)
    addu $s0, $a2, $zero
    sw $ra, 0x20($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    addu $s1, $v0, $zero
    lw $a0, 0x3EC($s1)
    lw $a1, 0x3F0($s1)
    subu $a0, $s2, $a0
    jal LengthFlat
     subu $a1, $s3, $a1
    lh $a0, 0x3FE($s1)
    andi $s0, $s0, 0xFF
    sll $s0, $s0, 1
    addu $s0, $s0, $s1
    lh $v1, 0x418($s0)
    addu $a0, $a0, $v1
    sll $a0, $a0, 16
    slt $v0, $v0, $a0
    lw $ra, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x28
