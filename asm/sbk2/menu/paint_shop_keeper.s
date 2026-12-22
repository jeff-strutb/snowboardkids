# The paint shop's keeper.

.set noreorder
.set noat
.set nomacro

# @routine 80031A0C PaintShopKeeperStart
# WHAT IT DOES: Makes the shopkeeper.
# HOW: Places him on the left, a little turned to the counter, in the view of his own.
# Entry: the task. Exit: nothing.
.section .text.PaintShopKeeperStart, "ax", @progbits
.globl PaintShopKeeperStart
PaintShopKeeperStart:
    addiu $sp, $sp, -0x28
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x20($sp)
    jal SceneMemory
     sw $s1, 0x1C($sp)
    li $a0, 0x3A
    addiu $a1, $v0, 0x1D8
    addu $a2, $zero, $zero
    li $v0, 0x12
    li $a3, -0x1
    sw $zero, 0x10($sp)
    jal ActorMake
     sw $v0, 0x14($sp)
    addiu $s1, $s0, 0x4
    addu $a0, $s1, $zero
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    li $a2, 0x20
    jal memcpy
     sw $v0, 0x0($s0)
    addu $a0, $s1, $zero
    li $a1, 0x200
    lui $v0, 0xFFE7                      # 0xFFE70000
    sw $v0, 0x18($s0)
    lui $v0, 0xFFE0                      # 0xFFE00000
    sw $v0, 0x1C($s0)
    jal TurnY
     sw $zero, 0x20($s0)
    lui $a0, %hi(PaintShopKeeperEnd)
    addiu $a0, $a0, %lo(PaintShopKeeperEnd)
    li $v0, 0x10
    sh $v0, 0x24($s0)
    sh $v0, 0x26($s0)
    jal TaskSetEnd
     sb $zero, 0x28($s0)
    lui $a0, %hi(PaintShopKeeperWait)
    jal TaskSetStep
     addiu $a0, $a0, %lo(PaintShopKeeperWait)
    lw $ra, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80031ABC PaintShopKeeperWait
# WHAT IT DOES: Shows the shopkeeper standing until the shop is open.
# HOW: Gives the model its place and movement again each frame.
# Entry: the task. Exit: nothing.
.section .text.PaintShopKeeperWait, "ax", @progbits
.globl PaintShopKeeperWait
PaintShopKeeperWait:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s1, 0x14($sp)
    lw $a0, 0x0($s0)
    addiu $a1, $s0, 0x4
    jal ActorSetPlace
     addu $s1, $v0, $zero
    lw $a0, 0x0($s0)
    jal ActorShowHeld
     li $a1, 0x1
    lw $a0, 0x0($s0)
    jal ActorPlay
     lh $a1, 0x24($s0)
    jal ActorDraw
     lw $a0, 0x0($s0)
    lbu $v0, 0x79B($s1)
    beq $v0, $zero, 1f
     nop
    lui $a0, %hi(PaintShopKeeperUpdate)
    jal TaskSetStep
     addiu $a0, $a0, %lo(PaintShopKeeperUpdate)
1:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80031B30 PaintShopKeeperUpdate
# WHAT IT DOES: Moves the shopkeeper, who talks when the scene wants him to.
# HOW: A speech is a row of movements; after the last he stands again. A new one starts when he is silent or may be cut short.
# Entry: the task. Exit: the shop's talk, 0, and its interrupt mark, 0.
.section .text.PaintShopKeeperUpdate, "ax", @progbits
.globl PaintShopKeeperUpdate
PaintShopKeeperUpdate:
    addiu $sp, $sp, -0x28
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x20($sp)
    jal SceneMemory
     sw $s1, 0x1C($sp)
    lbu $v1, 0x28($s0)
    addu $s1, $v0, $zero
    li $v0, 0x2
    beq $v1, $v0, 2f
     li $v0, 0x1
    lw $a0, 0x0($s0)
    jal ActorStep
     nop
    lbu $v1, 0x28($s0)
    addu $a0, $v0, $zero
    li $v0, 0x1
    bne $v1, $v0, 3f
     nop
    beq $a0, $zero, 2f
     nop
    lhu $v0, 0x24($s0)
    lhu $v1, 0x26($s0)
    addiu $v0, $v0, 0x1
    sh $v0, 0x24($s0)
    andi $v0, $v0, 0xFFFF
    sltu $v1, $v1, $v0
    beq $v1, $zero, 1f
     li $v0, 0x10
    sb $zero, 0x28($s0)
    sh $v0, 0x24($s0)
1:
    lw $a0, 0x0($s0)
    jal ActorPlay
     lh $a1, 0x24($s0)
    lbu $v1, 0x28($s0)
    li $v0, 0x1
2:
    bne $v1, $v0, 3f
     nop
    lbu $v0, 0x7A3($s1)
    beq $v0, $zero, 4f
     nop
3:
    lhu $v0, 0x77E($s1)
    beq $v0, $zero, 4f
     sll $v0, $v0, 2
    lui $at, %hi(D_8008F16C)
    addu $at, $at, $v0
    lhu $v0, %lo(D_8008F16C)($at)
    sh $v0, 0x24($s0)
    lhu $v0, 0x77E($s1)
    lw $a0, 0x0($s0)
    lh $a1, 0x24($s0)
    sll $v0, $v0, 2
    lui $at, %hi(D_8008F16E)
    addu $at, $at, $v0
    lhu $v0, %lo(D_8008F16E)($at)
    jal ActorPlay
     sh $v0, 0x26($s0)
    li $v0, 0x1
    sh $zero, 0x77E($s1)
    sb $v0, 0x28($s0)
    sb $zero, 0x7A3($s1)
4:
    jal ViewClearDepth
     addiu $a0, $s1, 0x1D8
    lw $a0, 0x0($s0)
    jal ActorDraw
     nop
    lw $ra, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80031C4C PaintShopKeeperEnd
# WHAT IT DOES: Gives the shopkeeper's model back.
# HOW: Frees it.
# Entry: the task. Exit: nothing.
.section .text.PaintShopKeeperEnd, "ax", @progbits
.globl PaintShopKeeperEnd
PaintShopKeeperEnd:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal ActorFree
     lw $a0, 0x0($a0)
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
