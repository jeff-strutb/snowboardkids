# Memory for loaded files, scenes and tasks: blocks cut from 2 MB behind the game's own variables, in the order of their
# addresses. A block that is given back stays until the last frame that may have used it is drawn.

.set noreorder
.set noat
.set nomacro

# @routine 8006A220 BlockReset
# WHAT IT DOES: Empties the pool, once when the game starts.
# HOW: Drops the list and clears every byte.
# Entry: nothing. Exit: block_first is NULL.
.section .text.BlockReset, "ax", @progbits
.globl BlockReset
BlockReset:
    lui $at, %hi(block_first)
    sw $zero, %lo(block_first)($at)
    lui $a0, %hi(block_pool)
    addiu $a0, $a0, %lo(block_pool)
    addu $v1, $zero, $zero
    lui $a1, 0x1F                        # 0x001FFFFF
    ori $a1, $a1, 0xFFFF
1:
    sb $zero, 0x0($a0)
    addiu $v1, $v1, 0x1
    slt $v0, $a1, $v1
    beq $v0, $zero, 1b
     addiu $a0, $a0, 0x1
    jr $ra
     nop

# @routine 8006A258 BlockGet
# WHAT IT DOES: Gives a block of memory, or the one its owner has already.
# HOW: A block of the same owner is shared; if its size is another one the result is NULL, though the user is counted.
#   Else it takes the first gap between two blocks that is wide enough, or the room behind the last.
# Entry: the owner or 0, the size, where to say whether the block was there before. Exit: the block, or NULL when there
#   is no room.
.section .text.BlockGet, "ax", @progbits
.globl BlockGet
BlockGet:
    sb $zero, 0x0($a2)
    addiu $a1, $a1, 0xF
    srl $a1, $a1, 4
    sll $a1, $a1, 4
    beq $a0, $zero, 3f
     addiu $a1, $a1, 0x20
    lui $a3, %hi(block_first)
    lw $a3, %lo(block_first)($a3)
    beq $a3, $zero, 3f
     nop
    li $t0, 0x1
1:
    lw $v0, 0x8($a3)
    bne $v0, $a0, 2f
     nop
    lw $v0, 0xC($a3)
    lw $v1, 0x10($a3)
    addiu $v0, $v0, 0x1
    bne $v1, $a1, 7f
     sw $v0, 0xC($a3)
    sb $t0, 0x0($a2)
    j 10f
     addiu $v0, $a3, 0x20
2:
    lw $a3, 0x4($a3)
    bne $a3, $zero, 1b
     nop
3:
    lui $v0, %hi(block_first)
    lw $v0, %lo(block_first)($v0)
    bnel $v0, $zero, 4f
     addu $a3, $v0, $zero
    lui $v0, 0x20                        # 0x00200000
    sltu $v0, $v0, $a1
    bne $v0, $zero, 10f
     addu $v0, $zero, $zero
    lui $v1, %hi(block_pool)
    addiu $v1, $v1, %lo(block_pool)
    addiu $v0, $v1, 0x20
    lui $at, %hi(block_first)
    sw $v1, %lo(block_first)($at)
    sw $zero, 0x0($v1)
    li $v1, 0x1
    lui $at, %hi(block_pool+0xC)
    sw $v1, %lo(block_pool+0xC)($at)
    li $v1, -0x1
    lui $at, %hi(block_pool+0x4)
    sw $zero, %lo(block_pool+0x4)($at)
    lui $at, %hi(block_pool+0x8)
    sw $a0, %lo(block_pool+0x8)($at)
    lui $at, %hi(block_pool+0x10)
    sw $a1, %lo(block_pool+0x10)($at)
    lui $at, %hi(block_pool+0x14)
    sw $zero, %lo(block_pool+0x14)($at)
    lui $at, %hi(block_pool+0x18)
    j 10f
     sw $v1, %lo(block_pool+0x18)($at)
4:
    lw $v0, 0x4($a3)
    beq $v0, $zero, 6f
     nop
5:
    lw $a2, 0x4($a3)
    lw $t0, 0x10($a3)
    subu $v1, $a2, $a3
    addu $v0, $a1, $t0
    sltu $v0, $v1, $v0
    beql $v0, $zero, 8f
     addu $a2, $a3, $t0
    lw $v0, 0x4($a2)
    bne $v0, $zero, 5b
     addu $a3, $a2, $zero
6:
    lw $a2, 0x10($a3)
    lui $v0, %hi(framebuffers)
    addiu $v0, $v0, %lo(framebuffers)
    subu $v1, $v0, $a3
    addu $v0, $a1, $a2
    sltu $v0, $v1, $v0
    beq $v0, $zero, 9f
     addu $a2, $a3, $a2
7:
    j 10f
     addu $v0, $zero, $zero
8:
    sw $a3, 0x0($a2)
    lw $v1, 0x4($a3)
    li $v0, 0x1
    sw $v0, 0xC($a2)
    li $v0, -0x1
    sw $a0, 0x8($a2)
    sw $a1, 0x10($a2)
    sw $zero, 0x14($a2)
    sw $v0, 0x18($a2)
    sw $v1, 0x4($a2)
    sw $a2, 0x4($a3)
    lw $v1, 0x4($a2)
    addiu $v0, $a2, 0x20
    j 10f
     sw $a2, 0x0($v1)
9:
    addiu $v0, $a2, 0x20
    li $v1, 0x1
    sw $v1, 0xC($a2)
    li $v1, -0x1
    sw $a3, 0x0($a2)
    sw $zero, 0x4($a2)
    sw $a0, 0x8($a2)
    sw $a1, 0x10($a2)
    sw $zero, 0x14($a2)
    sw $v1, 0x18($a2)
    sw $a2, 0x4($a3)
10:
    jr $ra
     nop

# @routine 8006A3FC BlockRelease
# WHAT IT DOES: Gives a block of memory back.
# HOW: Counts one user less and notes the frame; BlockSweep takes it off the list later.
# Entry: the block, or NULL. Exit: NULL, to be stored in its place.
.section .text.BlockRelease, "ax", @progbits
.globl BlockRelease
BlockRelease:
    addu $a1, $a0, $zero
    beq $a1, $zero, 1f
     addu $v0, $zero, $zero
    lw $v1, -0x14($a1)
    lui $a0, %hi(frame_made)
    lw $a0, %lo(frame_made)($a0)
    addiu $v1, $v1, -0x1
    sw $v1, -0x14($a1)
    sw $a0, -0x8($a1)
1:
    jr $ra
     nop

# @routine 8006A428 BlockSweep
# WHAT IT DOES: Makes room: drops the blocks that nothing uses any more.
# HOW: A block goes when it has no user, no load is on its way into it and the frame it was given back in is drawn.
# Entry: nothing. Exit: nothing.
.section .text.BlockSweep, "ax", @progbits
.globl BlockSweep
BlockSweep:
    lui $v1, %hi(block_first)
    lw $v1, %lo(block_first)($v1)
    beq $v1, $zero, 6f
     nop
    lui $a3, %hi(frame_drawn)
    lw $a3, %lo(frame_drawn)($a3)
    lui $a2, 0xFFF                       # 0x0FFFFFFF
    ori $a2, $a2, 0xFFFF
    lui $a1, 0x7FF                       # 0x07FFFFFF
    ori $a1, $a1, 0xFFFF
    li $t0, -0x1
1:
    lw $v0, 0x18($v1)
    subu $v0, $a3, $v0
    and $v0, $v0, $a2
    slt $v0, $a1, $v0
    beql $v0, $zero, 2f
     sw $t0, 0x18($v1)
2:
    lw $v0, 0xC($v1)
    bne $v0, $zero, 5f
     nop
    lw $v0, 0x14($v1)
    bne $v0, $zero, 5f
     nop
    lw $v0, 0x18($v1)
    bgez $v0, 5f
     nop
    lw $a0, 0x0($v1)
    beq $a0, $zero, 3f
     nop
    lw $v0, 0x4($v1)
    j 4f
     sw $v0, 0x4($a0)
3:
    lw $v0, 0x4($v1)
    lui $at, %hi(block_first)
    sw $v0, %lo(block_first)($at)
4:
    lw $a0, 0x4($v1)
    beq $a0, $zero, 5f
     nop
    lw $v0, 0x0($v1)
    sw $v0, 0x0($a0)
5:
    lw $v1, 0x4($v1)
    bne $v1, $zero, 1b
     nop
6:
    jr $ra
     nop

# @routine 8006A4DC BlockSetLoading
# WHAT IT DOES: Notes that something is on its way into a block.
# HOW: Sets the mark in its head.
# Entry: the block. Exit: nothing.
.section .text.BlockSetLoading, "ax", @progbits
.globl BlockSetLoading
BlockSetLoading:
    li $v0, 0x1
    jr $ra
     sw $v0, -0xC($a0)

# @routine 8006A4E8 BlockSetLoaded
# WHAT IT DOES: Notes that a block's load is there.
# HOW: Clears the mark in its head with interrupts off; the loading thread calls it.
# Entry: the block. Exit: nothing.
.section .text.BlockSetLoaded, "ax", @progbits
.globl BlockSetLoaded
BlockSetLoaded:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal osSetIntMask
     li $a0, 0x1
    addu $a0, $v0, $zero
    jal osSetIntMask
     sw $zero, -0xC($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8006A51C BlockIsLoading
# WHAT IT DOES: Tells whether something is still on its way into a block.
# HOW: Reads the mark in its head.
# Entry: the block. Exit: 1 or 0.
.section .text.BlockIsLoading, "ax", @progbits
.globl BlockIsLoading
BlockIsLoading:
    jr $ra
     lw $v0, -0xC($a0)

# @routine 8006A524 BlockSetLoadOrder
# WHAT IT DOES: Gives a block's load its number.
# HOW: Stores it in its head; later loads have higher numbers.
# Entry: the block, the number. Exit: nothing.
.section .text.BlockSetLoadOrder, "ax", @progbits
.globl BlockSetLoadOrder
BlockSetLoadOrder:
    jr $ra
     sw $a1, -0x4($a0)

# @routine 8006A52C BlockLoadOrder
# WHAT IT DOES: Tells the number of a block's load.
# HOW: Reads it from its head.
# Entry: the block. Exit: the number.
.section .text.BlockLoadOrder, "ax", @progbits
.globl BlockLoadOrder
BlockLoadOrder:
    jr $ra
     lw $v0, -0x4($a0)
