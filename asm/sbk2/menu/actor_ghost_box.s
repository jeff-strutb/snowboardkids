# The ghost and the item box among the actors: one fades in and out, the other
# stretches and rocks.

.set noreorder
.set noat
.set nomacro

# @routine 80006C50 GhostFadeStart
# WHAT IT DOES: Starts the ghost's own task.
# HOW: Loads its sprite; it starts at its most solid.
# Entry: the task. Exit: nothing.
.section .text.GhostFadeStart, "ax", @progbits
.globl GhostFadeStart
GhostFadeStart:
    addiu $sp, $sp, -0x18
    addu $v1, $a0, $zero
    sw $s0, 0x10($sp)
    addiu $s0, $v1, 0x4
    addu $a0, $s0, $zero
    li $a1, 0x7
    lui $v0, 0xC8                        # 0x00C80000
    sw $ra, 0x14($sp)
    sw $v0, 0x54($v1)
    lui $v0, 0x8                         # 0x00080000
    jal SpriteOpen
     sw $v0, 0x58($v1)
    addu $a0, $s0, $zero
    lui $a1, 0x1                         # 0x00010000
    addu $a2, $zero, $zero
    jal SpritePlay
     li $a3, -0x1
    lui $a0, %hi(GhostFadeEnd)
    jal TaskSetEnd
     addiu $a0, $a0, %lo(GhostFadeEnd)
    lui $a0, %hi(GhostFadeUpdate)
    jal TaskSetStep
     addiu $a0, $a0, %lo(GhostFadeUpdate)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80006CBC GhostFadeUpdate
# WHAT IT DOES: Fades the ghost and draws it at its actor, until the actor ends.
# HOW: By itself it goes to and fro between 100 and 200; signal 1 makes it vanish, signal 2 come back and then go on by itself. The original's slip stays: when it is back the top value goes into its step instead of how solid it is, so the next frame jumps. Two signs lie on its stack unused.
# Entry: the task. Exit: nothing.
.section .text.GhostFadeUpdate, "ax", @progbits
.globl GhostFadeUpdate
GhostFadeUpdate:
    addiu $sp, $sp, -0x48
    sw $s0, 0x30($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x44($sp)
    sw $s4, 0x40($sp)
    sw $s3, 0x3C($sp)
    sw $s2, 0x38($sp)
    sw $s1, 0x34($sp)
    li $v0, 0x1
    sb $v0, 0x28($sp)
    li $v0, -0x1
    sb $v0, 0x29($sp)
    lw $v1, 0x0($s0)
    lb $v0, 0x3C($v1)
    li $a0, 0x1
    bne $v0, $a0, 1f
     nop
    jal TaskEnd
     nop
    j 7f
     nop
1:
    lb $v1, 0x3D($v1)
    beq $v1, $a0, 4f
     slti $v0, $v1, 0x2
    bne $v0, $zero, 2f
     li $v0, 0x2
    beq $v1, $v0, 5f
     lui $v1, 0x4                         # 0x00040000
2:
    lw $v1, 0x54($s0)
    lw $v0, 0x58($s0)
    addu $v1, $v1, $v0
    lui $v0, 0xC8                        # 0x00C80000
    slt $v0, $v0, $v1
    beq $v0, $zero, 3f
     sw $v1, 0x54($s0)
    lui $v0, 0xFFF8                      # 0xFFF80000
    j 6f
     sw $v0, 0x58($s0)
3:
    lui $v0, 0x63                        # 0x0063FFFF
    ori $v0, $v0, 0xFFFF
    slt $v0, $v0, $v1
    bne $v0, $zero, 6f
     lui $v0, 0x8                         # 0x00080000
    j 6f
     sw $v0, 0x58($s0)
4:
    lw $v0, 0x54($s0)
    lui $v1, 0xFFF8                      # 0xFFF80000
    addu $v0, $v0, $v1
    bgez $v0, 6f
     sw $v0, 0x54($s0)
    j 6f
     sw $zero, 0x54($s0)
5:
    lw $v0, 0x54($s0)
    addu $v0, $v0, $v1
    lui $v1, 0xC8                        # 0x00C80000
    sw $v0, 0x54($s0)
    slt $v0, $v1, $v0
    beq $v0, $zero, 6f
     nop
    lw $v0, 0x0($s0)
    sw $v1, 0x58($s0)
    sb $zero, 0x3D($v0)
6:
    lw $v0, 0x0($s0)
    addiu $s2, $s0, 0x4
    addu $a0, $s2, $zero
    lw $s3, 0x2C($v0)
    lw $s4, 0x30($v0)
    lw $s1, 0x34($v0)
    jal SpriteAdvance
     lui $a1, 0x1                         # 0x00010000
    lw $v1, 0x0($s0)
    lb $v0, 0x88($v1)
    beq $v0, $zero, 7f
     nop
    lb $v0, 0x3F($v1)
    beq $v0, $zero, 7f
     addu $a0, $s2, $zero
    lw $v0, 0x10($v1)
    lhu $a1, 0x16($v0)
    lui $v0, 0x1                         # 0x00010000
    sw $s1, 0x10($sp)
    sw $v0, 0x14($sp)
    sw $v0, 0x18($sp)
    sw $zero, 0x1C($sp)
    sw $zero, 0x20($sp)
    lbu $v0, 0x55($s0)
    addu $a2, $s3, $zero
    addu $a3, $s4, $zero
    jal SpriteDrawFaded
     sw $v0, 0x24($sp)
7:
    lw $ra, 0x44($sp)
    lw $s4, 0x40($sp)
    lw $s3, 0x3C($sp)
    lw $s2, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 80006E44 GhostFadeEnd
# WHAT IT DOES: Gives the ghost's memory back.
# HOW: Hands the sprite on.
# Entry: the task. Exit: nothing.
.section .text.GhostFadeEnd, "ax", @progbits
.globl GhostFadeEnd
GhostFadeEnd:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SpriteClose
     addiu $a0, $a0, 0x4
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80006E60 ItemBoxRockStart
# WHAT IT DOES: Starts the item box's own task.
# HOW: Loads the actor's files once more for the box it moves.
# Entry: the task. Exit: nothing.
.section .text.ItemBoxRockStart, "ax", @progbits
.globl ItemBoxRockStart
ItemBoxRockStart:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    addiu $a0, $s0, 0x4
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    sw $ra, 0x14($sp)
    jal memcpy
     li $a2, 0x20
    lw $a0, 0x0($s0)
    jal ActorLoadLists
     nop
    lw $a0, 0x0($s0)
    jal ActorLoadTextures
     sw $v0, 0x28($s0)
    lui $a0, %hi(ItemBoxRockEnd)
    addiu $a0, $a0, %lo(ItemBoxRockEnd)
    sw $v0, 0x2C($s0)
    lui $v0, %hi(item_box_lists)
    addiu $v0, $v0, %lo(item_box_lists)
    sw $zero, 0x30($s0)
    sw $v0, 0x24($s0)
    sh $zero, 0x40($s0)
    jal TaskSetEnd
     sh $zero, 0x42($s0)
    lui $a0, %hi(ItemBoxRockUpdate)
    jal TaskSetStep
     addiu $a0, $a0, %lo(ItemBoxRockUpdate)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80006EE0 ItemBoxRockUpdate
# WHAT IT DOES: Stretches and rocks the item box and draws it, until its actor ends.
# HOW: Two waves, the stretching one twice as fast. Copies the actor's place to its stack without using it.
# Entry: the task. Exit: nothing.
.section .text.ItemBoxRockUpdate, "ax", @progbits
.globl ItemBoxRockUpdate
ItemBoxRockUpdate:
    addiu $sp, $sp, -0x80
    sw $s1, 0x74($sp)
    addu $s1, $a0, $zero
    sw $s2, 0x78($sp)
    addiu $s2, $sp, 0x10
    addu $a0, $s2, $zero
    sw $s0, 0x70($sp)
    lui $s0, %hi(identity_matrix)
    addiu $s0, $s0, %lo(identity_matrix)
    addu $a1, $s0, $zero
    sw $ra, 0x7C($sp)
    jal memcpy
     li $a2, 0x20
    addiu $a0, $sp, 0x30
    addu $a1, $s0, $zero
    jal memcpy
     li $a2, 0x20
    lw $a1, 0x0($s1)
    addiu $a0, $sp, 0x50
    li $a2, 0x20
    jal memcpy
     addiu $a1, $a1, 0x18
    lw $v0, 0x0($s1)
    lb $v1, 0x3C($v0)
    li $v0, 0x1
    bne $v1, $v0, 1f
     nop
    jal TaskEnd
     nop
    j 2f
     nop
1:
    jal Sine
     lh $a0, 0x42($s1)
    lh $a0, 0x40($s1)
    sll $s0, $v0, 3
    addu $s0, $s0, $v0
    sll $v1, $s0, 4
    addu $s0, $s0, $v1
    sll $s0, $s0, 1
    addu $s0, $s0, $v0
    sra $s0, $s0, 8
    jal Sine
     addiu $s0, $s0, 0x3000
    sra $v0, $v0, 7
    sll $a1, $v0, 1
    addu $a1, $a1, $v0
    sll $a1, $a1, 1
    addu $a0, $s2, $zero
    jal TurnZ
     andi $a1, $a1, 0xFFFE
    addu $a0, $s2, $zero
    li $a1, 0x2000
    sll $s0, $s0, 16
    sra $a2, $s0, 16
    jal TurnScale
     li $a3, 0x2000
    addu $a0, $s2, $zero
    lw $a1, 0x0($s1)
    addiu $s0, $s1, 0x4
    addu $a2, $s0, $zero
    jal XformJoin
     addiu $a1, $a1, 0x18
    lui $v1, 0x3                         # 0x00033333
    ori $v1, $v1, 0x3333
    lw $v0, 0x1C($s1)
    lw $a0, 0x0($s1)
    addu $a1, $s0, $zero
    addu $v0, $v0, $v1
    jal ActorDrawModel
     sw $v0, 0x1C($s1)
    lhu $v0, 0x40($s1)
    lhu $v1, 0x42($s1)
    addiu $v0, $v0, 0xB6
    andi $v0, $v0, 0x1FFF
    addiu $v1, $v1, 0x16C
    andi $v1, $v1, 0x1FFF
    sh $v0, 0x40($s1)
    sh $v1, 0x42($s1)
2:
    lw $ra, 0x7C($sp)
    lw $s2, 0x78($sp)
    lw $s1, 0x74($sp)
    lw $s0, 0x70($sp)
    jr $ra
     addiu $sp, $sp, 0x80

# @routine 80007030 ItemBoxRockEnd
# WHAT IT DOES: Gives the item box's memory back.
# HOW: Frees both files.
# Entry: the task. Exit: nothing.
.section .text.ItemBoxRockEnd, "ax", @progbits
.globl ItemBoxRockEnd
ItemBoxRockEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x28($s0)
    lw $a0, 0x2C($s0)
    jal BlockFree
     sw $v0, 0x28($s0)
    sw $v0, 0x2C($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
