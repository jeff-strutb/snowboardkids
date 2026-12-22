# The board shop's keeper.

.set noreorder
.set noat
.set nomacro

# @routine 8002EF3C BoardShopKeeperStart
# WHAT IT DOES: Makes the shopkeeper.
# HOW: Places him on the right, a little turned to the counter.
# Entry: the task. Exit: nothing.
.section .text.BoardShopKeeperStart, "ax", @progbits
.globl BoardShopKeeperStart
BoardShopKeeperStart:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    li $a0, 0x3A
    jal ActorMakePlain
     addu $a1, $v0, $zero
    addiu $s1, $s0, 0x4
    addu $a0, $s1, $zero
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    li $a2, 0x20
    jal memcpy
     sw $v0, 0x0($s0)
    addu $a0, $s1, $zero
    li $a1, 0x1E00
    lui $v0, 0x20                        # 0x00200000
    sw $v0, 0x18($s0)
    lui $v0, 0xFFE0                      # 0xFFE00000
    sw $v0, 0x1C($s0)
    lui $v0, 0x8                         # 0x00080000
    sw $v0, 0x20($s0)
    li $v0, 0x4
    sh $v0, 0x24($s0)
    jal TurnY
     sb $zero, 0x26($s0)
    lui $a0, %hi(BoardShopKeeperEnd)
    jal TaskSetEnd
     addiu $a0, $a0, %lo(BoardShopKeeperEnd)
    lui $a0, %hi(BoardShopKeeperFirst)
    jal TaskSetStep
     addiu $a0, $a0, %lo(BoardShopKeeperFirst)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8002EFD8 BoardShopKeeperFirst
# WHAT IT DOES: Shows the shopkeeper for the first time.
# HOW: Gives the model its place and movement.
# Entry: the task. Exit: nothing.
.section .text.BoardShopKeeperFirst, "ax", @progbits
.globl BoardShopKeeperFirst
BoardShopKeeperFirst:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lw $a0, 0x0($s0)
    jal ActorSetPlace
     addiu $a1, $s0, 0x4
    lw $a0, 0x0($s0)
    jal ActorPlay
     lh $a1, 0x24($s0)
    jal ActorDraw
     lw $a0, 0x0($s0)
    lui $a0, %hi(BoardShopKeeperUpdate)
    jal TaskSetStep
     addiu $a0, $a0, %lo(BoardShopKeeperUpdate)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8002F024 BoardShopKeeperUpdate
# WHAT IT DOES: Moves the shopkeeper, who talks when the scene wants him to.
# HOW: A speech is a row of movements; after the last he stands again. What the scene asks for is taken and cleared.
# Entry: the task. Exit: the shop's talk, 0.
.section .text.BoardShopKeeperUpdate, "ax", @progbits
.globl BoardShopKeeperUpdate
BoardShopKeeperUpdate:
    addiu $sp, $sp, -0x28
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x20($sp)
    jal SceneMemory
     sw $s1, 0x1C($sp)
    lw $a0, 0x0($s0)
    addiu $a1, $s0, 0x4
    jal ActorSetPlace
     addu $s1, $v0, $zero
    lw $a0, 0x0($s0)
    jal ActorStep
     nop
    beq $v0, $zero, 2f
     nop
    lbu $v0, 0x26($s0)
    beq $v0, $zero, 2f
     sll $v0, $v0, 2
    lhu $a0, 0x24($s0)
    addiu $a0, $a0, 0x1
    sh $a0, 0x24($s0)
    lui $v1, %hi(D_8008F0B4)
    addu $v1, $v1, $v0
    lhu $v1, %lo(D_8008F0B4)($v1)
    lui $at, %hi(D_8008F0B6)
    addu $at, $at, $v0
    lhu $v0, %lo(D_8008F0B6)($at)
    andi $a0, $a0, 0xFFFF
    addu $v1, $v1, $v0
    andi $v1, $v1, 0xFFFF
    bne $a0, $v1, 1f
     li $v0, 0x4
    sb $zero, 0x26($s0)
    sh $v0, 0x24($s0)
1:
    lw $a0, 0x0($s0)
    jal ActorPlay
     lh $a1, 0x24($s0)
2:
    jal ActorDraw
     lw $a0, 0x0($s0)
    lbu $v0, 0x5D6($s1)
    beq $v0, $zero, 3f
     nop
    sb $v0, 0x26($s0)
    lbu $v0, 0x5D6($s1)
    sll $v0, $v0, 2
    lui $at, %hi(D_8008F0B4)
    addu $at, $at, $v0
    lhu $v0, %lo(D_8008F0B4)($at)
    lw $a0, 0x0($s0)
    sll $a1, $v0, 16
    sra $a1, $a1, 16
    jal ActorPlay
     sh $v0, 0x24($s0)
    sb $zero, 0x5D6($s1)
3:
    lw $ra, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8002F110 BoardShopKeeperEnd
# WHAT IT DOES: Gives the shopkeeper's model back.
# HOW: Frees it.
# Entry: the task. Exit: nothing.
.section .text.BoardShopKeeperEnd, "ax", @progbits
.globl BoardShopKeeperEnd
BoardShopKeeperEnd:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal ActorFree
     lw $a0, 0x0($a0)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
