# The memory a picture is built in: two blocks of each sort, or one, given out
# from the front and taken back all at once.

.set noreorder
.set noat
.set nomacro

# @routine 8006F504 PictureMemoryTake
# WHAT IT DOES: Takes the two blocks for the matrices, lights and vertices of
#   a picture.
# HOW: One is filled while the other is drawn from.
# Entry: nothing. Exit: picture_memory.
.section .text.PictureMemoryTake, "ax", @progbits
.globl PictureMemoryTake
PictureMemoryTake:
    addiu $sp, $sp, -0x20
    addu $a0, $zero, $zero
    lui $a1, 0x1                         # 0x00018000
    ori $a1, $a1, 0x8000
    sw $ra, 0x18($sp)
    jal BlockGet
     addiu $a2, $sp, 0x10
    addu $a0, $zero, $zero
    lui $a1, 0x1                         # 0x00018000
    ori $a1, $a1, 0x8000
    lui $at, %hi(picture_memory)
    sw $v0, %lo(picture_memory)($at)
    jal BlockGet
     addiu $a2, $sp, 0x10
    lui $at, %hi(picture_memory+0x4)
    sw $v0, %lo(picture_memory+0x4)($at)
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8006F550 PictureMemoryEmpty
# WHAT IT DOES: Empties one of a picture's two blocks and has it filled from
#   now on.
# HOW: Sets what is free and the end.
# Entry: which. Exit: picture_memory_free, picture_memory_limit.
.section .text.PictureMemoryEmpty, "ax", @progbits
.globl PictureMemoryEmpty
PictureMemoryEmpty:
    sll $a0, $a0, 2
    lui $v0, %hi(picture_memory)
    addu $v0, $v0, $a0
    lw $v0, %lo(picture_memory)($v0)
    lui $v1, 0x1                         # 0x00018000
    ori $v1, $v1, 0x8000
    lui $at, %hi(picture_memory_free)
    sw $v0, %lo(picture_memory_free)($at)
    addu $v0, $v0, $v1
    lui $at, %hi(picture_memory_limit)
    jr $ra
     sw $v0, %lo(picture_memory_limit)($at)

# @routine 8006F580 PictureAlloc
# WHAT IT DOES: Gives memory that lasts until the picture is drawn.
# HOW: From the front of the current block, in steps of 16 bytes.
# Entry: the size. Exit: the memory, or NULL when the block is full.
.section .text.PictureAlloc, "ax", @progbits
.globl PictureAlloc
PictureAlloc:
    addiu $a0, $a0, 0xF
    li $v1, -0x10
    lui $a1, %hi(picture_memory_free)
    lw $a1, %lo(picture_memory_free)($a1)
    lui $v0, %hi(picture_memory_limit)
    lw $v0, %lo(picture_memory_limit)($v0)
    and $a0, $a0, $v1
    addu $v1, $a1, $a0
    sltu $v0, $v0, $v1
    bne $v0, $zero, 1f
     addu $v0, $zero, $zero
    lui $at, %hi(picture_memory_free)
    sw $v1, %lo(picture_memory_free)($at)
    addu $v0, $a1, $zero
1:
    jr $ra
     nop

# @routine 8006F5C0 NodeMemoryTake
# WHAT IT DOES: Takes the block for the records of what is to be drawn.
# HOW: One is enough: they are used up when the display list is built.
# Entry: nothing. Exit: node_memory.
.section .text.NodeMemoryTake, "ax", @progbits
.globl NodeMemoryTake
NodeMemoryTake:
    addiu $sp, $sp, -0x20
    addu $a0, $zero, $zero
    lui $a1, 0x1                         # 0x00010000
    sw $ra, 0x18($sp)
    jal BlockGet
     addiu $a2, $sp, 0x10
    lui $at, %hi(node_memory)
    sw $v0, %lo(node_memory)($at)
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8006F5EC NodeMemoryEmpty
# WHAT IT DOES: Empties the block of what is to be drawn.
# HOW: Sets what is free and the end.
# Entry: nothing. Exit: node_memory_free, node_memory_limit.
.section .text.NodeMemoryEmpty, "ax", @progbits
.globl NodeMemoryEmpty
NodeMemoryEmpty:
    lui $v0, %hi(node_memory)
    lw $v0, %lo(node_memory)($v0)
    lui $v1, 0x1                         # 0x00010000
    lui $at, %hi(node_memory_free)
    sw $v0, %lo(node_memory_free)($at)
    addu $v0, $v0, $v1
    lui $at, %hi(node_memory_limit)
    jr $ra
     sw $v0, %lo(node_memory_limit)($at)

# @routine 8006F610 NodeAlloc
# WHAT IT DOES: Gives memory that lasts until the display list is built.
# HOW: From the front of the block; the size is taken as it is.
# Entry: the size, a multiple of 4. Exit: the memory, or NULL when the block
#   is full.
.section .text.NodeAlloc, "ax", @progbits
.globl NodeAlloc
NodeAlloc:
    lui $a1, %hi(node_memory_free)
    lw $a1, %lo(node_memory_free)($a1)
    lui $v0, %hi(node_memory_limit)
    lw $v0, %lo(node_memory_limit)($v0)
    addu $v1, $a1, $a0
    sltu $v0, $v0, $v1
    bne $v0, $zero, 1f
     addu $v0, $zero, $zero
    lui $at, %hi(node_memory_free)
    sw $v1, %lo(node_memory_free)($at)
    addu $v0, $a1, $zero
1:
    jr $ra
     nop

# @routine 8006F644 NodeAllocAny
# WHAT IT DOES: Gives memory of any size that lasts until the display list is
#   built.
# HOW: Makes the size a multiple of 8.
# Entry: the size. Exit: the memory, or NULL when the block is full.
.section .text.NodeAllocAny, "ax", @progbits
.globl NodeAllocAny
NodeAllocAny:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    addiu $v0, $a0, 0x7
    li $a0, -0x8
    jal NodeAlloc
     and $a0, $v0, $a0
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8006F668 DrawListMemoryTake
# WHAT IT DOES: Takes the two blocks for the display lists.
# HOW: One is filled while the other is drawn from.
# Entry: nothing. Exit: draw_list_memory.
.section .text.DrawListMemoryTake, "ax", @progbits
.globl DrawListMemoryTake
DrawListMemoryTake:
    addiu $sp, $sp, -0x20
    addu $a0, $zero, $zero
    lui $a1, 0x1                         # 0x00010000
    sw $ra, 0x18($sp)
    jal BlockGet
     addiu $a2, $sp, 0x10
    addu $a0, $zero, $zero
    lui $a1, 0x1                         # 0x00010000
    lui $at, %hi(draw_list_memory)
    sw $v0, %lo(draw_list_memory)($at)
    jal BlockGet
     addiu $a2, $sp, 0x10
    lui $at, %hi(draw_list_memory+0x4)
    sw $v0, %lo(draw_list_memory+0x4)($at)
    lw $ra, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8006F6AC DrawListBegin
# WHAT IT DOES: Begins a new display list in one of the two blocks.
# HOW: Sets where the next command goes and the end.
# Entry: which. Exit: draw_list_end, draw_list_limit.
.section .text.DrawListBegin, "ax", @progbits
.globl DrawListBegin
DrawListBegin:
    sll $a0, $a0, 2
    lui $v0, %hi(draw_list_memory)
    addu $v0, $v0, $a0
    lw $v0, %lo(draw_list_memory)($v0)
    lui $v1, 0x1                         # 0x00010000
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addu $v0, $v0, $v1
    lui $at, %hi(draw_list_limit)
    jr $ra
     sw $v0, %lo(draw_list_limit)($at)

# @routine 8006F6D8 DrawListFull
# WHAT IT DOES: Whether the display list is nearly full.
# HOW: Fewer than 860 commands of room count as full; what is left is for the
#   ends of the lists.
# Entry: nothing. Exit: 1 when nothing more should be drawn.
.section .text.DrawListFull, "ax", @progbits
.globl DrawListFull
DrawListFull:
    lui $v0, %hi(draw_list_limit)
    lw $v0, %lo(draw_list_limit)($v0)
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    subu $v0, $v0, $v1
    jr $ra
     sltiu $v0, $v0, 0x1AE1
