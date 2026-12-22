# Memory for loaded files and tables: blocks cut from the 1.75 MB behind the
# game's own variables, in the order of their addresses. A block is known by a
# number, so it could be moved together with its neighbours.

.set noreorder
.set noat
.set nomacro

# @routine 80042BC0 MemoryFindEnd
# WHAT IT DOES: Finds again where the highest block ends.
# HOW: Walks to the list's last block; with no block it is the pool's start.
# Entry: nothing. Exit: blocks_end is set.
.section .text.MemoryFindEnd, "ax", @progbits
.globl MemoryFindEnd
MemoryFindEnd:
    lui $v0, %hi(block_list+0x4)
    lw $v0, %lo(block_list+0x4)($v0)
    lui $t6, %hi(memory_pool)
    bne $v0, $zero, 1f
     addiu $t6, $t6, %lo(memory_pool)
    lui $at, %hi(blocks_end)
    jr $ra
     sw $t6, %lo(blocks_end)($at)
1:
    lw $v1, 0x4($v0)
    nop
    beq $v1, $zero, 3f
     nop
2:
    move $v0, $v1
    lw $v1, 0x4($v1)
    nop
    bne $v1, $zero, 2b
     nop
3:
    lw $t7, 0x8($v0)
    lw $t8, 0xC($v0)
    lui $at, %hi(blocks_end)
    addu $t9, $t7, $t8
    sw $t9, %lo(blocks_end)($at)
    jr $ra
     nop

# @routine 80042C20 MemoryNothing
# WHAT IT DOES: Nothing.
# HOW: Returns; the race's set up calls it all the same.
# Entry: nothing. Exit: nothing.
.section .text.MemoryNothing, "ax", @progbits
.globl MemoryNothing
MemoryNothing:
    jr $ra
     nop

# @routine 80042C28 MemoryInit
# WHAT IT DOES: Empties the pool, once when the game starts.
# HOW: Numbers the 80 records, marks them free and clears the list.
# Entry: nothing. Exit: nothing.
.section .text.MemoryInit, "ax", @progbits
.globl MemoryInit
MemoryInit:
    addiu $sp, $sp, -0x18
    lui $a0, %hi(block_record_stack)
    lui $v0, %hi(block_records)
    lui $a1, %hi(block_records+0x14)
    lui $a2, %hi(block_records+0x28)
    lui $a3, %hi(block_records+0x3C)
    sw $ra, 0x14($sp)
    addiu $a3, $a3, %lo(block_records+0x3C)
    addiu $a2, $a2, %lo(block_records+0x28)
    addiu $a1, $a1, %lo(block_records+0x14)
    addiu $v0, $v0, %lo(block_records)
    addiu $a0, $a0, %lo(block_record_stack)
    move $v1, $zero
    li $t0, 0x50
1:
    addiu $t6, $v1, 0x1
    addiu $t7, $v1, 0x2
    addiu $t8, $v1, 0x3
    sb $v1, 0x10($v0)
    addiu $v1, $v1, 0x4
    sw $a1, 0x4($a0)
    sw $a2, 0x8($a0)
    sw $a3, 0xC($a0)
    sw $v0, 0x0($a0)
    addiu $v0, $v0, 0x50
    addiu $a3, $a3, 0x50
    addiu $a2, $a2, 0x50
    addiu $a1, $a1, 0x50
    sb $t8, -0x4($v0)
    sb $t7, -0x18($v0)
    sb $t6, -0x2C($v0)
    sb $zero, -0x2B($v0)
    sb $zero, -0x17($v0)
    sb $zero, -0x3($v0)
    addiu $a0, $a0, 0x10
    bne $v1, $t0, 1b
     sb $zero, -0x3F($v0)
    lui $at, %hi(blocks_used)
    sh $zero, %lo(blocks_used)($at)
    lui $at, %hi(block_list+0x4)
    jal MemoryFindEnd
     sw $zero, %lo(block_list+0x4)($at)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80042CDC MemoryTakeRecord
# WHAT IT DOES: Takes a free block record.
# HOW: The next of block_record_stack, marked movable.
# Entry: nothing. Exit: the record, or NULL when all 80 are in use.
.section .text.MemoryTakeRecord, "ax", @progbits
.globl MemoryTakeRecord
MemoryTakeRecord:
    lui $a1, %hi(blocks_used)
    addiu $a1, $a1, %lo(blocks_used)
    lhu $v1, 0x0($a1)
    lui $a0, %hi(block_record_stack)
    slti $at, $v1, 0x50
    bne $at, $zero, 1f
     sll $t6, $v1, 2
    jr $ra
     move $v0, $zero
1:
    addu $a0, $a0, $t6
    lw $v0, %lo(block_record_stack)($a0)
    li $t7, 0x1
    sb $t7, 0x11($v0)
    lhu $t8, 0x0($a1)
    nop
    addiu $t9, $t8, 0x1
    sh $t9, 0x0($a1)
    jr $ra
     nop

# @routine 80042D28 MemoryGiveRecord
# WHAT IT DOES: Gives a block record back.
# HOW: Puts it on top of block_record_stack and marks it free.
# Entry: the record. Exit: nothing.
.section .text.MemoryGiveRecord, "ax", @progbits
.globl MemoryGiveRecord
MemoryGiveRecord:
    lui $v0, %hi(blocks_used)
    addiu $v0, $v0, %lo(blocks_used)
    lhu $t6, 0x0($v0)
    lui $at, %hi(block_record_stack)
    addiu $t7, $t6, -0x1
    andi $t8, $t7, 0xFFFF
    sll $t9, $t8, 2
    sh $t7, 0x0($v0)
    addu $at, $at, $t9
    sw $a0, %lo(block_record_stack)($at)
    jr $ra
     sb $zero, 0x11($a0)

# @routine 80042D58 MemoryTake
# WHAT IT DOES: Takes a block of memory.
# HOW: Rounds the size up to 16 bytes and takes the first gap between two blocks
#   that holds it, or the space after the last while the pool has room.
# Entry: the size in bytes. Exit: the block's number, or -1 when the pool or the
#   records are used up.
.section .text.MemoryTake, "ax", @progbits
.globl MemoryTake
MemoryTake:
    lui $a3, %hi(block_list)
    addiu $a3, $a3, %lo(block_list)
    lw $a1, 0x4($a3)
    addiu $sp, $sp, -0x30
    sw $ra, 0x14($sp)
    beq $a1, $zero, 5f
     move $a2, $a0
1:
    lw $v1, 0x4($a1)
    addiu $a0, $a2, 0xF
    beq $v1, $zero, 5f
     srl $t0, $a0, 4
    lw $t6, 0x8($v1)
    lw $t7, 0x8($a1)
    lw $t9, 0xC($a1)
    subu $t8, $t6, $t7
    sll $t1, $t0, 4
    subu $v0, $t8, $t9
    sltu $at, $v0, $t1
    bne $at, $zero, 4f
     nop
    sw $t1, 0x1C($sp)
    jal MemoryTakeRecord
     sw $a1, 0x2C($sp)
    lw $a0, 0x1C($sp)
    lw $a1, 0x2C($sp)
    bne $v0, $zero, 2f
     move $a2, $v0
    b 10f
     li $v0, -0x1
2:
    sw $a1, 0x0($v0)
    lw $t2, 0x4($a1)
    nop
    sw $t2, 0x4($v0)
    lw $v1, 0x4($a1)
    nop
    beq $v1, $zero, 3f
     nop
    sw $v0, 0x0($v1)
3:
    lw $t3, 0x8($a1)
    lw $t4, 0xC($a1)
    sw $a2, 0x4($a1)
    lbu $v0, 0x10($a2)
    addu $t5, $t3, $t4
    sw $t5, 0x8($a2)
    b 10f
     sw $a0, 0xC($a2)
4:
    bne $v1, $zero, 1b
     move $a1, $v1
5:
    addiu $a0, $a2, 0xF
    lui $t8, %hi(blocks_end)
    lw $t8, %lo(blocks_end)($t8)
    srl $t6, $a0, 4
    sll $a0, $t6, 4
    lui $t0, %hi(memory_pool)
    addiu $t0, $t0, %lo(memory_pool)
    lui $at, 0x1C                        # 0x001C0001
    addu $t9, $t8, $a0
    subu $v0, $t9, $t0
    ori $at, $at, 0x1
    sltu $at, $v0, $at
    bne $at, $zero, 6f
     nop
    b 10f
     li $v0, -0x1
6:
    bne $a1, $zero, 7f
     nop
    move $a1, $a3
7:
    sw $a0, 0x1C($sp)
    jal MemoryTakeRecord
     sw $a1, 0x2C($sp)
    lw $a0, 0x1C($sp)
    lw $a1, 0x2C($sp)
    bne $v0, $zero, 8f
     move $a2, $v0
    b 10f
     li $v0, -0x1
8:
    sw $a1, 0x0($v0)
    lw $t1, 0x4($a1)
    lui $t2, %hi(blocks_end)
    sw $t1, 0x4($v0)
    lw $v1, 0x4($a1)
    nop
    beq $v1, $zero, 9f
     nop
    sw $v0, 0x0($v1)
9:
    sw $a2, 0x4($a1)
    lw $t2, %lo(blocks_end)($t2)
    sw $a0, 0xC($a2)
    sw $t2, 0x8($a2)
    jal MemoryFindEnd
     sw $a2, 0x28($sp)
    lw $a2, 0x28($sp)
    nop
    lbu $v0, 0x10($a2)
    nop
10:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x30
    jr $ra
     nop

# @routine 80042EE4 MemoryGive
# WHAT IT DOES: Gives a block of memory back.
# HOW: Unlinks it, gives its record back and finds the pool's end again. A number
#   of -1 or of a free block does nothing.
# Entry: the block's number. Exit: -1 always, for the caller to keep in its place.
.section .text.MemoryGive, "ax", @progbits
.globl MemoryGive
MemoryGive:
    addiu $sp, $sp, -0x18
    li $at, -0x1
    sw $ra, 0x14($sp)
    bne $a0, $at, 1f
     move $a1, $a0
    b 4f
     li $v0, -0x1
1:
    sll $t6, $a1, 2
    addu $t6, $t6, $a1
    lui $t7, %hi(block_records)
    addiu $t7, $t7, %lo(block_records)
    sll $t6, $t6, 2
    addu $a0, $t6, $t7
    lbu $t8, 0x11($a0)
    nop
    beq $t8, $zero, 4f
     li $v0, -0x1
    lw $v0, 0x4($a0)
    lui $t9, %hi(blocks_end)
    bne $v0, $zero, 2f
     nop
    lw $t9, %lo(blocks_end)($t9)
    lw $t0, 0xC($a0)
    lui $at, %hi(blocks_end)
    subu $t1, $t9, $t0
    sw $t1, %lo(blocks_end)($at)
    lw $v0, 0x4($a0)
    nop
2:
    lw $t2, 0x0($a0)
    nop
    sw $v0, 0x4($t2)
    lw $v0, 0x4($a0)
    nop
    beq $v0, $zero, 3f
     nop
    lw $t3, 0x0($a0)
    nop
    sw $t3, 0x0($v0)
3:
    jal MemoryGiveRecord
     nop
    jal MemoryFindEnd
     nop
    li $v0, -0x1
4:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80042FA0 MemoryCloseGaps
# WHAT IT DOES: Closes the gaps between the blocks. Nothing is known to reach it.
# HOW: From the lowest on, copies each block down to the end of the one before it;
#   a FIXED block stays, and the next goes on from its end.
# Entry: nothing. Exit: blocks_end is set again.
.section .text.MemoryCloseGaps, "ax", @progbits
.globl MemoryCloseGaps
MemoryCloseGaps:
    lui $a1, %hi(block_list+0x4)
    lw $a1, %lo(block_list+0x4)($a1)
    addiu $sp, $sp, -0x18
    lui $a2, %hi(memory_pool)
    sw $ra, 0x14($sp)
    beq $a1, $zero, 5f
     addiu $a2, $a2, %lo(memory_pool)
    li $t0, 0x2
1:
    lw $v1, 0x8($a1)
    lbu $t6, 0x11($a1)
    subu $v0, $v1, $a2
    beq $t0, $t6, 4f
     nop
    beq $v0, $zero, 4f
     nop
    lw $t7, 0xC($a1)
    move $v0, $zero
    beq $t7, $zero, 3f
     move $a0, $a2
2:
    lbu $t8, 0x0($v1)
    addiu $v0, $v0, 0x1
    sb $t8, 0x0($a0)
    lw $t9, 0xC($a1)
    addiu $v1, $v1, 0x1
    sltu $at, $v0, $t9
    bne $at, $zero, 2b
     addiu $a0, $a0, 0x1
3:
    sw $a2, 0x8($a1)
    move $v1, $a2
4:
    lw $t1, 0xC($a1)
    lw $a1, 0x4($a1)
    addu $a2, $v1, $t1
    bne $a1, $zero, 1b
     nop
5:
    jal MemoryFindEnd
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80043040 MemoryAddress
# WHAT IT DOES: Finds where a block lies.
# HOW: Reads its record.
# Entry: the block's number. Exit: its address.
.section .text.MemoryAddress, "ax", @progbits
.globl MemoryAddress
MemoryAddress:
    sll $t6, $a0, 2
    addu $t6, $t6, $a0
    sll $t6, $t6, 2
    lui $v0, %hi(block_records+0x8)
    addu $v0, $v0, $t6
    lw $v0, %lo(block_records+0x8)($v0)
    jr $ra
     nop

# @routine 80043060 MemoryFix
# WHAT IT DOES: Keeps a block from being moved.
# HOW: Marks it FIXED, unless it is free.
# Entry: the block's number. Exit: nothing.
.section .text.MemoryFix, "ax", @progbits
.globl MemoryFix
MemoryFix:
    sll $t6, $a0, 2
    addu $t6, $t6, $a0
    lui $t7, %hi(block_records)
    addiu $t7, $t7, %lo(block_records)
    sll $t6, $t6, 2
    addu $v0, $t6, $t7
    lbu $t8, 0x11($v0)
    li $t9, 0x2
    beq $t8, $zero, 1f
     nop
    sb $t9, 0x11($v0)
1:
    jr $ra
     nop

# @routine 80043094 MemoryUnfix
# WHAT IT DOES: Lets a block be moved again. Nothing is known to reach it.
# HOW: Marks it MOVABLE, unless it is free.
# Entry: the block's number. Exit: nothing.
.section .text.MemoryUnfix, "ax", @progbits
.globl MemoryUnfix
MemoryUnfix:
    sll $t6, $a0, 2
    addu $t6, $t6, $a0
    lui $t7, %hi(block_records)
    addiu $t7, $t7, %lo(block_records)
    sll $t6, $t6, 2
    addu $v0, $t6, $t7
    lbu $t8, 0x11($v0)
    li $t9, 0x1
    beq $t8, $zero, 1f
     nop
    sb $t9, 0x11($v0)
1:
    jr $ra
     nop
