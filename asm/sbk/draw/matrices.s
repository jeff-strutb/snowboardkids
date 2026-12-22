# The matrices the display list points at: a heap for each of the two frames in
# the works, and the turns and places of the game made into the machine's form.
#
# The machine wants 16.16 numbers in rows of four, all the whole parts first,
# then all the fractions. The game's turns are 4.12, so they go up by four bits;
# its places are 16.16 already.

.set noreorder
.set noat
.set nomacro

# @routine 800484F0 MatrixHeapInit
# WHAT IT DOES: Sets the two matrix heaps aside, when the game starts.
# HOW: 32 KB each, in data slots 1 and 2.
# Entry: nothing. Exit: the two slots.
.section .text.MatrixHeapInit, "ax", @progbits
.globl MatrixHeapInit
MatrixHeapInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal MemoryTake
     ori $a0, $zero, 0x8000
    lui $at, %hi(loaded_blocks+0x2)
    sh $v0, %lo(loaded_blocks+0x2)($at)
    jal MemoryTake
     ori $a0, $zero, 0x8000
    lw $ra, 0x14($sp)
    lui $at, %hi(loaded_blocks+0x4)
    sh $v0, %lo(loaded_blocks+0x4)($at)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80048524 MatrixHeapBegin
# WHAT IT DOES: Empties one of the matrix heaps and makes it the current one.
# HOW: Finds the block; its start is its first free word.
# Entry: which of the two frames. Exit: matrix_heap_start, matrix_heap_next, matrix_heap_used.
.section .text.MatrixHeapBegin, "ax", @progbits
.globl MatrixHeapBegin
MatrixHeapBegin:
    addiu $sp, $sp, -0x18
    lui $at, %hi(matrix_heap_used)
    sw $ra, 0x14($sp)
    bne $a0, $zero, 1f
     sw $zero, %lo(matrix_heap_used)($at)
    lui $a0, %hi(loaded_blocks+0x2)
    lh $a0, %lo(loaded_blocks+0x2)($a0)
    jal MemoryAddress
     nop
    lui $v1, %hi(matrix_heap_start)
    addiu $v1, $v1, %lo(matrix_heap_start)
    sw $v0, 0x0($v1)
    lui $at, %hi(matrix_heap_next)
    b 2f
     sw $v0, %lo(matrix_heap_next)($at)
1:
    lui $a0, %hi(loaded_blocks+0x4)
    lh $a0, %lo(loaded_blocks+0x4)($a0)
    jal MemoryAddress
     nop
    lui $v1, %hi(matrix_heap_start)
    addiu $v1, $v1, %lo(matrix_heap_start)
    sw $v0, 0x0($v1)
    lui $at, %hi(matrix_heap_next)
    sw $v0, %lo(matrix_heap_next)($at)
2:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80048594 MatrixHeapAlloc
# WHAT IT DOES: Takes room from the current matrix heap.
# HOW: Rounds up to whole words, and keeps the bytes in use for the cache's
#   sake.
# Entry: the bytes wanted. Exit: the room, or NULL when it is full.
.section .text.MatrixHeapAlloc, "ax", @progbits
.globl MatrixHeapAlloc
MatrixHeapAlloc:
    lui $v0, %hi(matrix_heap_next)
    addiu $t6, $a0, 0x3
    lw $v1, %lo(matrix_heap_next)($v0)
    srl $t7, $t6, 2
    lui $t9, %hi(matrix_heap_start)
    lw $t9, %lo(matrix_heap_start)($t9)
    sll $t8, $t7, 2
    addu $a2, $v1, $t8
    ori $at, $zero, 0x8000
    subu $a1, $a2, $t9
    sltu $at, $a1, $at
    bne $at, $zero, 1f
     move $v0, $v1
    jr $ra
     move $v0, $zero
1:
    lui $at, %hi(matrix_heap_next)
    sw $a2, %lo(matrix_heap_next)($at)
    lui $at, %hi(matrix_heap_used)
    sw $a1, %lo(matrix_heap_used)($at)
    jr $ra
     nop

# @routine 800485E8 MatrixHeapFlush
# WHAT IT DOES: Writes a matrix heap back from the cache, for the machine to
#   see. Nothing is known to reach it.
# HOW: Only the bytes in use.
# Entry: which of the two frames. Exit: nothing.
.section .text.MatrixHeapFlush, "ax", @progbits
.globl MatrixHeapFlush
MatrixHeapFlush:
    addiu $sp, $sp, -0x18
    bne $a0, $zero, 1f
     sw $ra, 0x14($sp)
    lui $a0, %hi(loaded_blocks+0x2)
    lh $a0, %lo(loaded_blocks+0x2)($a0)
    jal MemoryAddress
     nop
    lui $a1, %hi(matrix_heap_used)
    lw $a1, %lo(matrix_heap_used)($a1)
    jal osWritebackDCache
     move $a0, $v0
    b 2f
     lw $ra, 0x14($sp)
1:
    lui $a0, %hi(loaded_blocks+0x4)
    lh $a0, %lo(loaded_blocks+0x4)($a0)
    jal MemoryAddress
     nop
    lui $a1, %hi(matrix_heap_used)
    lw $a1, %lo(matrix_heap_used)($a1)
    jal osWritebackDCache
     move $a0, $v0
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8004864C MatrixCopy
# WHAT IT DOES: Puts a copy of a finished matrix on the heap. Nothing is known
#   to reach it.
# HOW: Takes room for one and copies it.
# Entry: the matrix. Exit: the copy, or NULL.
.section .text.MatrixCopy, "ax", @progbits
.globl MatrixCopy
MatrixCopy:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    jal MatrixHeapAlloc
     li $a0, 0x40
    bne $v0, $zero, 1f
     move $v1, $v0
    b 3f
     move $v0, $zero
1:
    lw $t6, 0x18($sp)
    move $t9, $v1
    addiu $t8, $t6, 0x3C
2:
    lw $at, 0x0($t6)
    addiu $t6, $t6, 0xC
    sw $at, 0x0($t9)
    lw $at, -0x8($t6)
    addiu $t9, $t9, 0xC
    sw $at, -0x8($t9)
    lw $at, -0x4($t6)
    bne $t6, $t8, 2b
     sw $at, -0x4($t9)
    lw $at, 0x0($t6)
    move $v0, $v1
    sw $at, 0x0($t9)
3:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800486BC MatrixFromXform
# WHAT IT DOES: Makes a turn and a place into the machine's matrix.
# HOW: Two numbers to a word: the whole parts in the first eight words, the
#   fractions in the last eight.
# Entry: the turn and place, the matrix to fill. Exit: the matrix.
.section .text.MatrixFromXform, "ax", @progbits
.globl MatrixFromXform
MatrixFromXform:
    lh $t6, 0x2($a0)
    lh $t9, 0x0($a0)
    lui $v0, 0xFFFF                      # 0xFFFF0000
    sra $t7, $t6, 12
    sll $t0, $t9, 4
    and $t1, $t0, $v0
    andi $t8, $t7, 0xFFFF
    or $t2, $t8, $t1
    sw $t2, 0x0($a1)
    lh $t3, 0x4($a0)
    nop
    sll $t4, $t3, 4
    and $t5, $t4, $v0
    sw $t5, 0x4($a1)
    lh $t0, 0x6($a0)
    lh $t6, 0x8($a0)
    sll $t8, $t0, 4
    sra $t7, $t6, 12
    andi $t9, $t7, 0xFFFF
    and $t1, $t8, $v0
    or $t2, $t9, $t1
    sw $t2, 0x8($a1)
    lh $t3, 0xA($a0)
    nop
    sll $t4, $t3, 4
    and $t5, $t4, $v0
    sw $t5, 0xC($a1)
    lh $t8, 0xC($a0)
    lh $t6, 0xE($a0)
    sll $t9, $t8, 4
    sra $t7, $t6, 12
    andi $t0, $t7, 0xFFFF
    and $t1, $t9, $v0
    or $t2, $t0, $t1
    sw $t2, 0x10($a1)
    lh $t3, 0x10($a0)
    nop
    sll $t4, $t3, 4
    and $t5, $t4, $v0
    sw $t5, 0x14($a1)
    lw $t6, 0x18($a0)
    lw $t9, 0x14($a0)
    sra $t7, $t6, 16
    andi $t8, $t7, 0xFFFF
    and $t0, $t9, $v0
    or $t1, $t8, $t0
    sw $t1, 0x18($a1)
    lw $t2, 0x1C($a0)
    nop
    and $t3, $t2, $v0
    ori $t4, $t3, 0x1
    sw $t4, 0x1C($a1)
    lh $t9, 0x0($a0)
    lh $t5, 0x2($a0)
    sll $t8, $t9, 20
    sll $t6, $t5, 4
    andi $t7, $t6, 0xFFFF
    and $t0, $t8, $v0
    or $t1, $t7, $t0
    sw $t1, 0x20($a1)
    lh $t2, 0x4($a0)
    nop
    sll $t3, $t2, 20
    and $t4, $t3, $v0
    sw $t4, 0x24($a1)
    lh $t8, 0x6($a0)
    lh $t5, 0x8($a0)
    sll $t7, $t8, 20
    sll $t6, $t5, 4
    andi $t9, $t6, 0xFFFF
    and $t0, $t7, $v0
    or $t1, $t9, $t0
    sw $t1, 0x28($a1)
    lh $t2, 0xA($a0)
    nop
    sll $t3, $t2, 20
    and $t4, $t3, $v0
    sw $t4, 0x2C($a1)
    lh $t7, 0xC($a0)
    lh $t5, 0xE($a0)
    sll $t9, $t7, 20
    sll $t6, $t5, 4
    andi $t8, $t6, 0xFFFF
    and $t0, $t9, $v0
    or $t1, $t8, $t0
    sw $t1, 0x30($a1)
    lh $t2, 0x10($a0)
    nop
    sll $t3, $t2, 20
    and $t4, $t3, $v0
    sw $t4, 0x34($a1)
    lw $t7, 0x14($a0)
    lw $t5, 0x18($a0)
    sll $t9, $t7, 16
    and $t8, $t9, $v0
    andi $t6, $t5, 0xFFFF
    or $t0, $t6, $t8
    sw $t0, 0x38($a1)
    lw $t1, 0x1C($a0)
    nop
    sll $t2, $t1, 16
    and $t3, $t2, $v0
    jr $ra
     sw $t3, 0x3C($a1)

# @routine 8004885C MatrixMake
# WHAT IT DOES: Makes a turn and a place into a matrix on the heap, the way
#   nearly all that is drawn gets its own.
# HOW: Takes room for it, then as MatrixFromXform.
# Entry: the turn and place. Exit: the matrix, or NULL when the heap is full.
.section .text.MatrixMake, "ax", @progbits
.globl MatrixMake
MatrixMake:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a1, $a0
    sw $a1, 0x18($sp)
    jal MatrixHeapAlloc
     li $a0, 0x40
    lw $a1, 0x18($sp)
    bne $v0, $zero, 1f
     move $a0, $v0
    b 2f
     move $v0, $zero
1:
    lh $t6, 0x2($a1)
    lh $t9, 0x0($a1)
    lui $v1, 0xFFFF                      # 0xFFFF0000
    sra $t7, $t6, 12
    sll $t0, $t9, 4
    and $t1, $t0, $v1
    andi $t8, $t7, 0xFFFF
    or $t2, $t8, $t1
    sw $t2, 0x0($v0)
    lh $t3, 0x4($a1)
    nop
    sll $t4, $t3, 4
    and $t5, $t4, $v1
    sw $t5, 0x4($v0)
    lh $t0, 0x6($a1)
    lh $t6, 0x8($a1)
    sll $t8, $t0, 4
    sra $t7, $t6, 12
    andi $t9, $t7, 0xFFFF
    and $t1, $t8, $v1
    or $t2, $t9, $t1
    sw $t2, 0x8($v0)
    lh $t3, 0xA($a1)
    nop
    sll $t4, $t3, 4
    and $t5, $t4, $v1
    sw $t5, 0xC($v0)
    lh $t8, 0xC($a1)
    lh $t6, 0xE($a1)
    sll $t9, $t8, 4
    sra $t7, $t6, 12
    andi $t0, $t7, 0xFFFF
    and $t1, $t9, $v1
    or $t2, $t0, $t1
    sw $t2, 0x10($v0)
    lh $t3, 0x10($a1)
    nop
    sll $t4, $t3, 4
    and $t5, $t4, $v1
    sw $t5, 0x14($v0)
    lw $t6, 0x18($a1)
    lw $t9, 0x14($a1)
    sra $t7, $t6, 16
    andi $t8, $t7, 0xFFFF
    and $t0, $t9, $v1
    or $t1, $t8, $t0
    sw $t1, 0x18($v0)
    lw $t2, 0x1C($a1)
    nop
    and $t3, $t2, $v1
    ori $t4, $t3, 0x1
    sw $t4, 0x1C($v0)
    lh $t9, 0x0($a1)
    lh $t5, 0x2($a1)
    sll $t8, $t9, 20
    sll $t6, $t5, 4
    andi $t7, $t6, 0xFFFF
    and $t0, $t8, $v1
    or $t1, $t7, $t0
    sw $t1, 0x20($v0)
    lh $t2, 0x4($a1)
    nop
    sll $t3, $t2, 20
    and $t4, $t3, $v1
    sw $t4, 0x24($v0)
    lh $t8, 0x6($a1)
    lh $t5, 0x8($a1)
    sll $t7, $t8, 20
    sll $t6, $t5, 4
    andi $t9, $t6, 0xFFFF
    and $t0, $t7, $v1
    or $t1, $t9, $t0
    sw $t1, 0x28($v0)
    lh $t2, 0xA($a1)
    nop
    sll $t3, $t2, 20
    and $t4, $t3, $v1
    sw $t4, 0x2C($v0)
    lh $t7, 0xC($a1)
    lh $t5, 0xE($a1)
    sll $t9, $t7, 20
    sll $t6, $t5, 4
    andi $t8, $t6, 0xFFFF
    and $t0, $t9, $v1
    or $t1, $t8, $t0
    sw $t1, 0x30($v0)
    lh $t2, 0x10($a1)
    nop
    sll $t3, $t2, 20
    and $t4, $t3, $v1
    sw $t4, 0x34($v0)
    lw $t7, 0x14($a1)
    lw $t5, 0x18($a1)
    sll $t9, $t7, 16
    and $t8, $t9, $v1
    andi $t6, $t5, 0xFFFF
    or $t0, $t6, $t8
    sw $t0, 0x38($v0)
    lw $t1, 0x1C($a1)
    nop
    sll $t2, $t1, 16
    and $t3, $t2, $v1
    sw $t3, 0x3C($v0)
    move $v0, $a0
2:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80048A38 MatrixMakeTurn
# WHAT IT DOES: Makes only the turn into a matrix on the heap. Nothing is known
#   to reach it.
# HOW: As MatrixMake, with no place.
# Entry: the turn. Exit: the matrix, or NULL.
.section .text.MatrixMakeTurn, "ax", @progbits
.globl MatrixMakeTurn
MatrixMakeTurn:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a1, $a0
    sw $a1, 0x18($sp)
    jal MatrixHeapAlloc
     li $a0, 0x40
    lw $a1, 0x18($sp)
    bne $v0, $zero, 1f
     move $a0, $v0
    b 2f
     move $v0, $zero
1:
    lh $t6, 0x2($a1)
    lh $t9, 0x0($a1)
    lui $v1, 0xFFFF                      # 0xFFFF0000
    sra $t7, $t6, 12
    sll $t0, $t9, 4
    and $t1, $t0, $v1
    andi $t8, $t7, 0xFFFF
    or $t2, $t8, $t1
    sw $t2, 0x0($v0)
    lh $t3, 0x4($a1)
    nop
    sll $t4, $t3, 4
    and $t5, $t4, $v1
    sw $t5, 0x4($v0)
    lh $t0, 0x6($a1)
    lh $t6, 0x8($a1)
    sll $t8, $t0, 4
    sra $t7, $t6, 12
    andi $t9, $t7, 0xFFFF
    and $t1, $t8, $v1
    or $t2, $t9, $t1
    sw $t2, 0x8($v0)
    lh $t3, 0xA($a1)
    nop
    sll $t4, $t3, 4
    and $t5, $t4, $v1
    sw $t5, 0xC($v0)
    lh $t8, 0xC($a1)
    lh $t6, 0xE($a1)
    sll $t9, $t8, 4
    sra $t7, $t6, 12
    andi $t0, $t7, 0xFFFF
    and $t1, $t9, $v1
    or $t2, $t0, $t1
    sw $t2, 0x10($v0)
    lh $t3, 0x10($a1)
    li $t6, 0x1
    sll $t4, $t3, 4
    and $t5, $t4, $v1
    sw $t5, 0x14($v0)
    sw $zero, 0x18($v0)
    sw $t6, 0x1C($v0)
    lh $t0, 0x0($a1)
    lh $t7, 0x2($a1)
    sll $t1, $t0, 20
    sll $t8, $t7, 4
    andi $t9, $t8, 0xFFFF
    and $t2, $t1, $v1
    or $t3, $t9, $t2
    sw $t3, 0x20($v0)
    lh $t4, 0x4($a1)
    move $v0, $a0
    sll $t5, $t4, 20
    and $t6, $t5, $v1
    sw $t6, 0x24($a0)
    lh $t1, 0x6($a1)
    lh $t7, 0x8($a1)
    sll $t9, $t1, 20
    sll $t8, $t7, 4
    andi $t0, $t8, 0xFFFF
    and $t2, $t9, $v1
    or $t3, $t0, $t2
    sw $t3, 0x28($a0)
    lh $t4, 0xA($a1)
    nop
    sll $t5, $t4, 20
    and $t6, $t5, $v1
    sw $t6, 0x2C($a0)
    lh $t9, 0xC($a1)
    lh $t7, 0xE($a1)
    sll $t0, $t9, 20
    sll $t8, $t7, 4
    andi $t1, $t8, 0xFFFF
    and $t2, $t0, $v1
    or $t3, $t1, $t2
    sw $t3, 0x30($a0)
    lh $t4, 0x10($a1)
    sw $zero, 0x38($a0)
    sll $t5, $t4, 20
    and $t6, $t5, $v1
    sw $t6, 0x34($a0)
    sw $zero, 0x3C($a0)
2:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80048BBC MatrixMakePlace
# WHAT IT DOES: Makes only the place into a matrix on the heap. Nothing is known
#   to reach it.
# HOW: As MatrixMake, with no turn.
# Entry: the place. Exit: the matrix, or NULL.
.section .text.MatrixMakePlace, "ax", @progbits
.globl MatrixMakePlace
MatrixMakePlace:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a1, $a0
    sw $a1, 0x18($sp)
    jal MatrixHeapAlloc
     li $a0, 0x40
    lw $a1, 0x18($sp)
    bne $v0, $zero, 1f
     move $v1, $v0
    b 2f
     move $v0, $zero
1:
    lui $a2, 0x1                         # 0x00010000
    li $t6, 0x1
    sw $a2, 0x0($v0)
    sw $zero, 0x4($v0)
    sw $t6, 0x8($v0)
    sw $zero, 0xC($v0)
    sw $zero, 0x10($v0)
    sw $a2, 0x14($v0)
    lw $t7, 0x18($a1)
    lw $t0, 0x14($a1)
    lui $a0, 0xFFFF                      # 0xFFFF0000
    sra $t8, $t7, 16
    andi $t9, $t8, 0xFFFF
    and $t1, $t0, $a0
    or $t2, $t9, $t1
    sw $t2, 0x18($v0)
    lw $t3, 0x1C($a1)
    sw $zero, 0x20($v0)
    and $t4, $t3, $a0
    ori $t5, $t4, 0x1
    sw $t5, 0x1C($v0)
    sw $zero, 0x24($v0)
    sw $zero, 0x28($v0)
    sw $zero, 0x2C($v0)
    sw $zero, 0x30($v0)
    sw $zero, 0x34($v0)
    lw $t8, 0x14($a1)
    lw $t6, 0x18($a1)
    sll $t0, $t8, 16
    and $t9, $t0, $a0
    andi $t7, $t6, 0xFFFF
    or $t1, $t7, $t9
    sw $t1, 0x38($v0)
    lw $t2, 0x1C($a1)
    move $v0, $v1
    sll $t3, $t2, 16
    and $t4, $t3, $a0
    sw $t4, 0x3C($v1)
2:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80048C90 MatrixSetPlace
# WHAT IT DOES: Puts a place into a finished matrix and leaves its turn alone.
# HOW: Writes the four words that hold it.
# Entry: the matrix, the place. Exit: the matrix.
.section .text.MatrixSetPlace, "ax", @progbits
.globl MatrixSetPlace
MatrixSetPlace:
    lw $t8, 0x4($a1)
    lw $t6, 0x0($a1)
    lui $v0, 0xFFFF                      # 0xFFFF0000
    sra $t9, $t8, 16
    andi $t0, $t9, 0xFFFF
    and $t7, $t6, $v0
    or $t1, $t7, $t0
    sw $t1, 0x18($a0)
    lw $t2, 0x8($a1)
    nop
    and $t3, $t2, $v0
    ori $t4, $t3, 0x1
    sw $t4, 0x1C($a0)
    lw $t5, 0x0($a1)
    lw $t9, 0x4($a1)
    sll $t6, $t5, 16
    and $t8, $t6, $v0
    andi $t7, $t9, 0xFFFF
    or $t0, $t8, $t7
    sw $t0, 0x38($a0)
    lw $t1, 0x8($a1)
    nop
    sll $t2, $t1, 16
    and $t3, $t2, $v0
    jr $ra
     sw $t3, 0x3C($a0)

# @routine 80048CF8 MatrixSetPlaceFromXform
# WHAT IT DOES: Puts the place of a turn and place into a finished matrix.
#   Nothing is known to reach it.
# HOW: Writes the four words that hold it.
# Entry: the turn and place, the matrix. Exit: the matrix.
.section .text.MatrixSetPlaceFromXform, "ax", @progbits
.globl MatrixSetPlaceFromXform
MatrixSetPlaceFromXform:
    lw $t6, 0x18($a0)
    lw $t9, 0x14($a0)
    lui $v0, 0xFFFF                      # 0xFFFF0000
    sra $t7, $t6, 16
    andi $t8, $t7, 0xFFFF
    and $t0, $t9, $v0
    or $t1, $t8, $t0
    sw $t1, 0x18($a1)
    lw $t2, 0x1C($a0)
    nop
    and $t3, $t2, $v0
    ori $t4, $t3, 0x1
    sw $t4, 0x1C($a1)
    lw $t7, 0x14($a0)
    lw $t5, 0x18($a0)
    sll $t9, $t7, 16
    and $t8, $t9, $v0
    andi $t6, $t5, 0xFFFF
    or $t0, $t6, $t8
    sw $t0, 0x38($a1)
    lw $t1, 0x1C($a0)
    nop
    sll $t2, $t1, 16
    and $t3, $t2, $v0
    jr $ra
     sw $t3, 0x3C($a1)

# @routine 80048D60 XformQuarter
# WHAT IT DOES: Makes a turn a quarter as big, so what it turns is drawn small.
# HOW: Divides its nine numbers by four.
# Entry: the turn and place. Exit: the turn.
.section .text.XformQuarter, "ax", @progbits
.globl XformQuarter
XformQuarter:
    lh $t6, 0x0($a0)
    lh $t8, 0x2($a0)
    bgez $t6, 1f
     sra $t7, $t6, 2
    addiu $at, $t6, 0x3
    sra $t7, $at, 2
1:
    lh $t0, 0x4($a0)
    lh $t2, 0x6($a0)
    lh $t4, 0x8($a0)
    lh $t6, 0xA($a0)
    sh $t7, 0x0($a0)
    bgez $t8, 2f
     sra $t9, $t8, 2
    addiu $at, $t8, 0x3
    sra $t9, $at, 2
2:
    lh $t8, 0xC($a0)
    sh $t9, 0x2($a0)
    bgez $t0, 3f
     sra $t1, $t0, 2
    addiu $at, $t0, 0x3
    sra $t1, $at, 2
3:
    lh $t0, 0xE($a0)
    sh $t1, 0x4($a0)
    bgez $t2, 4f
     sra $t3, $t2, 2
    addiu $at, $t2, 0x3
    sra $t3, $at, 2
4:
    lh $t2, 0x10($a0)
    sh $t3, 0x6($a0)
    bgez $t4, 5f
     sra $t5, $t4, 2
    addiu $at, $t4, 0x3
    sra $t5, $at, 2
5:
    sh $t5, 0x8($a0)
    bgez $t6, 6f
     sra $t7, $t6, 2
    addiu $at, $t6, 0x3
    sra $t7, $at, 2
6:
    sh $t7, 0xA($a0)
    bgez $t8, 7f
     sra $t9, $t8, 2
    addiu $at, $t8, 0x3
    sra $t9, $at, 2
7:
    sh $t9, 0xC($a0)
    bgez $t0, 8f
     sra $t1, $t0, 2
    addiu $at, $t0, 0x3
    sra $t1, $at, 2
8:
    sh $t1, 0xE($a0)
    bgez $t2, 9f
     sra $t3, $t2, 2
    addiu $at, $t2, 0x3
    sra $t3, $at, 2
9:
    jr $ra
     sh $t3, 0x10($a0)

# @routine 80048E3C MatrixEmptyThree
# WHAT IT DOES: Nothing. Nothing is known to reach it.
# HOW: Returns.
# Entry: three numbers, not looked at. Exit: nothing.
.section .text.MatrixEmptyThree, "ax", @progbits
.globl MatrixEmptyThree
MatrixEmptyThree:
    sw $a0, 0x0($sp)
    sw $a1, 0x4($sp)
    jr $ra
     sw $a2, 0x8($sp)

# @routine 80048E4C MatrixEmptyFour
# WHAT IT DOES: Nothing. Nothing is known to reach it.
# HOW: Returns.
# Entry: four numbers, not looked at. Exit: nothing.
.section .text.MatrixEmptyFour, "ax", @progbits
.globl MatrixEmptyFour
MatrixEmptyFour:
    sw $a0, 0x0($sp)
    sw $a1, 0x4($sp)
    sw $a2, 0x8($sp)
    jr $ra
     sw $a3, 0xC($sp)
