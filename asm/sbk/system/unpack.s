# Files out of the ROM: as they are, or packed by a Huffman code, with or
# without repeats named under it. A packed file begins with its full size, a
# byte that tells the kind, and the counts the code is built from.

.set noreorder
.set noat
.set nomacro

# @routine 800431B0 UnpackListAdd
# WHAT IT DOES: Puts a node into the list, behind every node as heavy as it.
# HOW: Walks from the heaviest to the first lighter one and links it in before.
# Entry: the node's number. Exit: nothing.
.section .text.UnpackListAdd, "ax", @progbits
.globl UnpackListAdd
UnpackListAdd:
    lui $a1, %hi(unpack_waiting)
    addiu $a1, $a1, %lo(unpack_waiting)
    lui $a3, %hi(unpack_heaviest)
    lh $t8, 0x0($a1)
    addiu $a3, $a3, %lo(unpack_heaviest)
    lh $v1, 0x0($a3)
    sll $t6, $a0, 16
    sra $t7, $t6, 16
    sw $a0, 0x0($sp)
    li $t0, -0x1
    addiu $t9, $t8, 0x1
    move $a0, $t7
    sh $t9, 0x0($a1)
    bne $v1, $t0, 1f
     move $v0, $v1
    li $t2, 0xC
    multu $t7, $t2
    lui $a2, %hi(unpack_lightest)
    addiu $a2, $a2, %lo(unpack_lightest)
    lui $t1, %hi(unpack_nodes)
    lh $t4, 0x0($a2)
    addiu $t1, $t1, %lo(unpack_nodes)
    sh $t7, 0x0($a3)
    sh $t7, 0x0($a2)
    mflo $t3
    addu $a1, $t1, $t3
    sh $v1, 0x2($a1)
    jr $ra
     sh $t4, 0x0($a1)
1:
    bltz $v0, 3f
     sll $t8, $a0, 2
    sll $t5, $a0, 2
    subu $t5, $t5, $a0
    sll $t5, $t5, 2
    lui $a1, %hi(unpack_nodes+0x4)
    addu $a1, $a1, $t5
    lui $t1, %hi(unpack_nodes)
    lh $a1, %lo(unpack_nodes+0x4)($a1)
    addiu $t1, $t1, %lo(unpack_nodes)
    li $t2, 0xC
2:
    multu $v0, $t2
    mflo $t6
    addu $v1, $t1, $t6
    lh $t7, 0x4($v1)
    nop
    slt $at, $t7, $a1
    bne $at, $zero, 3f
     nop
    lh $v0, 0x0($v1)
    nop
    bgez $v0, 2b
     nop
3:
    lui $t1, %hi(unpack_nodes)
    subu $t8, $t8, $a0
    addiu $t1, $t1, %lo(unpack_nodes)
    sll $t8, $t8, 2
    li $t2, 0xC
    bne $v0, $t0, 4f
     addu $a1, $t1, $t8
    lui $a2, %hi(unpack_lightest)
    addiu $a2, $a2, %lo(unpack_lightest)
    lh $v0, 0x0($a2)
    nop
    multu $v0, $t2
    mflo $t9
    addu $t3, $t1, $t9
    sh $a0, 0x0($t3)
    sh $t0, 0x0($a1)
    sh $a0, 0x0($a2)
    jr $ra
     sh $v0, 0x2($a1)
4:
    multu $v0, $t2
    sh $v0, 0x0($a1)
    mflo $t4
    addu $v1, $t1, $t4
    lh $t5, 0x2($v1)
    nop
    sh $t5, 0x2($a1)
    sh $a0, 0x2($v1)
    lh $a2, 0x2($a1)
    nop
    bne $t0, $a2, 5f
     nop
    jr $ra
     sh $a0, 0x0($a3)
5:
    multu $a2, $t2
    mflo $t6
    addu $t7, $t1, $t6
    sh $a0, 0x0($t7)
    jr $ra
     nop

# @routine 8004331C UnpackListRemove
# WHAT IT DOES: Takes a node out of the list.
# HOW: Joins its neighbours, or moves the list's ends.
# Entry: the node's number. Exit: nothing.
.section .text.UnpackListRemove, "ax", @progbits
.globl UnpackListRemove
UnpackListRemove:
    lui $a2, %hi(unpack_heaviest)
    addiu $a2, $a2, %lo(unpack_heaviest)
    lh $t8, 0x0($a2)
    sll $t6, $a0, 16
    li $a1, -0x1
    sra $t7, $t6, 16
    beq $a1, $t8, 4f
     sw $a0, 0x0($sp)
    li $t1, 0xC
    multu $t7, $t1
    lui $a3, %hi(unpack_waiting)
    lui $t0, %hi(unpack_nodes)
    addiu $t0, $t0, %lo(unpack_nodes)
    addiu $a3, $a3, %lo(unpack_waiting)
    lh $t9, 0x0($a3)
    nop
    addiu $t2, $t9, -0x1
    sh $t2, 0x0($a3)
    mflo $t3
    addu $v0, $t0, $t3
    lh $v1, 0x2($v0)
    nop
    beq $a1, $v1, 1f
     nop
    multu $v1, $t1
    lh $t4, 0x0($v0)
    mflo $t5
    addu $t6, $t0, $t5
    sh $t4, 0x0($t6)
    lh $a0, 0x0($v0)
    lh $v1, 0x2($v0)
    b 2f
     nop
1:
    lh $a0, 0x0($v0)
    nop
    sh $a0, 0x0($a2)
2:
    beq $a1, $a0, 3f
     nop
    multu $a0, $t1
    mflo $t7
    addu $t8, $t0, $t7
    jr $ra
     sh $v1, 0x2($t8)
3:
    lui $at, %hi(unpack_lightest)
    sh $v1, %lo(unpack_lightest)($at)
4:
    jr $ra
     nop

# @routine 800433D8 UnpackData
# WHAT IT DOES: Unpacks a file.
# HOW: Reads the counts, in runs of a first and a last value and a count for each,
#   up to a first value of 0; a last value below the first starts the run anew.
#   Joins the two lightest nodes until one is left, the tree's root. Then each
#   value is the way from the root to a leaf, bit by bit, high bits first. With
#   repeats the values come in pairs: a first of 0 gives the second as it is,
#   any other gives four bits of length and twelve of distance.
# Entry: repeats, the header's kind; in, just behind the header; out; size, how
#   many bytes to make. Exit: nothing.
.section .text.UnpackData, "ax", @progbits
.globl UnpackData
UnpackData:
    addiu $sp, $sp, -0x40
    sw $s5, 0x2C($sp)
    li $s5, -0x1
    lui $at, %hi(unpack_heaviest)
    sh $s5, %lo(unpack_heaviest)($at)
    lui $at, %hi(unpack_lightest)
    sw $s4, 0x28($sp)
    sh $s5, %lo(unpack_lightest)($at)
    lui $s4, %hi(unpack_node_count)
    sw $s7, 0x34($sp)
    lui $at, %hi(unpack_waiting)
    addiu $s4, $s4, %lo(unpack_node_count)
    sw $fp, 0x38($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sh $zero, %lo(unpack_waiting)($at)
    lui $s7, %hi(unpack_nodes)
    sw $ra, 0x3C($sp)
    sw $s6, 0x30($sp)
    sw $s3, 0x24($sp)
    sw $s0, 0x18($sp)
    sw $a0, 0x40($sp)
    sw $a1, 0x44($sp)
    sw $a2, 0x48($sp)
    sw $a3, 0x4C($sp)
    sw $zero, 0x0($s4)
    move $s2, $zero
    addiu $s7, $s7, %lo(unpack_nodes)
    move $s1, $a1
    li $fp, 0xC
1:
    lbu $s3, 0x0($s1)
2:
    addiu $s2, $s2, 0x1
    li $at, 0x1
    beq $s2, $at, 3f
     addiu $s1, $s1, 0x1
    beq $s3, $zero, 5f
     nop
3:
    lbu $s6, 0x0($s1)
    addiu $s2, $s2, 0x1
    slt $at, $s6, $s3
    addiu $s1, $s1, 0x1
    bne $at, $zero, 1b
     move $s0, $s3
    addiu $s3, $s6, 0x1
4:
    lw $v1, 0x0($s4)
    lbu $t7, 0x0($s1)
    multu $v1, $fp
    sll $a0, $v1, 16
    sra $t8, $a0, 16
    addiu $s2, $s2, 0x1
    addiu $s1, $s1, 0x1
    move $a0, $t8
    mflo $t6
    addu $v0, $s7, $t6
    sh $s5, 0x6($v0)
    sh $s5, 0x8($v0)
    sh $s0, 0xA($v0)
    jal UnpackListAdd
     sh $t7, 0x4($v0)
    lw $t9, 0x0($s4)
    addiu $s0, $s0, 0x1
    addiu $t5, $t9, 0x1
    bne $s3, $s0, 4b
     sw $t5, 0x0($s4)
    b 2b
     lbu $s3, 0x0($s1)
5:
    lui $t6, %hi(unpack_waiting)
    lh $t6, %lo(unpack_waiting)($t6)
    lui $s0, %hi(unpack_lightest)
    slti $at, $t6, 0x2
    bne $at, $zero, 6f
     lbu $t5, 0x43($sp)
    lh $s3, %lo(unpack_lightest)($s0)
    nop
    sll $a0, $s3, 16
    sra $t7, $a0, 16
    jal UnpackListRemove
     move $a0, $t7
    lui $s0, %hi(unpack_lightest)
    lh $s6, %lo(unpack_lightest)($s0)
    nop
    sll $a0, $s6, 16
    sra $t8, $a0, 16
    jal UnpackListRemove
     move $a0, $t8
    lw $v1, 0x0($s4)
    nop
    multu $v1, $fp
    sll $a0, $v1, 16
    mflo $t9
    addu $v0, $s7, $t9
    nop
    multu $s3, $fp
    mflo $t5
    addu $t6, $s7, $t5
    lh $t7, 0x4($t6)
    multu $s6, $fp
    mflo $t8
    addu $t9, $s7, $t8
    lh $t5, 0x4($t9)
    sra $t8, $a0, 16
    addu $t6, $t7, $t5
    sh $t6, 0x4($v0)
    sh $s6, 0x6($v0)
    sh $s3, 0x8($v0)
    sh $s5, 0xA($v0)
    jal UnpackListAdd
     move $a0, $t8
    lw $t9, 0x0($s4)
    nop
    addiu $t7, $t9, 0x1
    b 5b
     sw $t7, 0x0($s4)
    lbu $t5, 0x43($sp)
6:
    move $a0, $zero
    bne $t5, $zero, 13f
     move $t2, $zero
    lw $a1, 0x48($sp)
    li $t0, 0x7
    li $a3, 0x8
7:
    lw $s0, 0x0($s4)
    nop
    addiu $s0, $s0, -0x1
8:
    multu $s0, $fp
    li $t7, 0x1
    mflo $t6
    addu $v1, $s7, $t6
    lh $v0, 0xA($v1)
    nop
    beq $s5, $v0, 9f
     nop
    b 12f
     andi $a2, $v0, 0xFF
9:
    bne $a0, $a3, 10f
     nop
    addiu $s1, $s1, 0x1
    move $a0, $zero
10:
    lbu $t8, 0x0($s1)
    subu $t9, $t0, $a0
    sllv $t5, $t7, $t9
    and $v0, $t8, $t5
    bne $v0, $zero, 11f
     addiu $a0, $a0, 0x1
    lh $s0, 0x6($v1)
    b 8b
     nop
11:
    lh $s0, 0x8($v1)
    b 8b
     nop
12:
    sb $a2, 0x0($a1)
    lw $t6, 0x4C($sp)
    addiu $t2, $t2, 0x1
    bne $t2, $t6, 7b
     addiu $a1, $a1, 0x1
    b 27f
     lw $ra, 0x3C($sp)
13:
    lui $a1, %hi(unpack_node_count)
    lw $a1, %lo(unpack_node_count)($a1)
    li $t0, 0x7
    li $a3, 0x8
    addiu $a1, $a1, -0x1
14:
    move $s0, $a1
15:
    multu $s0, $fp
    li $t5, 0x1
    mflo $t7
    addu $v1, $s7, $t7
    lh $v0, 0xA($v1)
    nop
    beq $s5, $v0, 16f
     andi $a2, $v0, 0xFF
    b 19f
     move $s0, $a1
16:
    bne $a0, $a3, 17f
     nop
    addiu $s1, $s1, 0x1
    move $a0, $zero
17:
    lbu $t9, 0x0($s1)
    subu $t8, $t0, $a0
    sllv $t6, $t5, $t8
    and $v0, $t9, $t6
    bne $v0, $zero, 18f
     addiu $a0, $a0, 0x1
    lh $s0, 0x6($v1)
    b 15b
     nop
18:
    lh $s0, 0x8($v1)
    b 15b
     nop
19:
    multu $s0, $fp
    li $t9, 0x1
    mflo $t7
    addu $v1, $s7, $t7
    lh $v0, 0xA($v1)
    nop
    beq $s5, $v0, 20f
     nop
    b 23f
     andi $t3, $v0, 0xFF
20:
    bne $a0, $a3, 21f
     nop
    addiu $s1, $s1, 0x1
    move $a0, $zero
21:
    lbu $t5, 0x0($s1)
    subu $t8, $t0, $a0
    sllv $t6, $t9, $t8
    and $v0, $t5, $t6
    bne $v0, $zero, 22f
     addiu $a0, $a0, 0x1
    lh $s0, 0x6($v1)
    b 19b
     nop
22:
    lh $s0, 0x8($v1)
    b 19b
     nop
23:
    bne $a2, $zero, 24f
     move $a1, $a2
    lw $t7, 0x48($sp)
    nop
    addu $t9, $t7, $t2
    sb $t3, 0x0($t9)
    b 26f
     addiu $t2, $t2, 0x1
24:
    sll $t5, $a1, 8
    sra $v1, $a1, 4
    or $t6, $t5, $t3
    andi $a2, $v1, 0xF
    andi $t7, $t6, 0xFFF
    subu $t4, $t2, $t7
    blez $a2, 26f
     move $v0, $zero
    lw $t9, 0x48($sp)
    nop
    addu $a1, $t9, $t2
    addu $v1, $t4, $t9
25:
    lbu $t8, 0x0($v1)
    addiu $v0, $v0, 0x1
    slt $at, $v0, $a2
    addiu $t2, $t2, 0x1
    addiu $a1, $a1, 0x1
    addiu $v1, $v1, 0x1
    bne $at, $zero, 25b
     sb $t8, -0x1($a1)
26:
    lw $t5, 0x4C($sp)
    lui $a1, %hi(unpack_node_count)
    slt $at, $t2, $t5
    beq $at, $zero, 27f
     lw $ra, 0x3C($sp)
    lw $a1, %lo(unpack_node_count)($a1)
    b 14b
     addiu $a1, $a1, -0x1
    lw $ra, 0x3C($sp)
27:
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    lw $s5, 0x2C($sp)
    lw $s6, 0x30($sp)
    lw $s7, 0x34($sp)
    lw $fp, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 800437F0 FileLoadPacked
# WHAT IT DOES: Loads a packed file into a block of its own.
# HOW: Reads the header for the size, takes a block for the file and one for its
#   packed form, reads that, unpacks it and gives its block back.
# Entry: where the file starts and ends in the ROM; the place in loaded_blocks that
#   is to hold the block's number. Exit: nothing.
.section .text.FileLoadPacked, "ax", @progbits
.globl FileLoadPacked
FileLoadPacked:
    addiu $sp, $sp, -0x38
    sw $a1, 0x3C($sp)
    sw $ra, 0x1C($sp)
    sw $a2, 0x40($sp)
    lui $a1, %hi(pack_header)
    sw $s0, 0x18($sp)
    sw $a0, 0x38($sp)
    addiu $a1, $a1, %lo(pack_header)
    jal CartRead
     li $a2, 0x8
    lui $a0, %hi(pack_header)
    lw $a0, %lo(pack_header)($a0)
    jal MemoryTake
     nop
    lw $t6, 0x40($sp)
    lw $t8, 0x3C($sp)
    lw $t9, 0x38($sp)
    lui $s0, %hi(loaded_blocks)
    addiu $s0, $s0, %lo(loaded_blocks)
    sll $t7, $t6, 1
    addu $v1, $s0, $t7
    subu $a0, $t8, $t9
    sh $v0, 0x0($v1)
    sw $a0, 0x24($sp)
    jal MemoryTake
     sw $v1, 0x28($sp)
    sh $v0, 0x40($s0)
    lh $a0, 0x40($s0)
    jal MemoryAddress
     nop
    lw $a0, 0x38($sp)
    lw $a2, 0x24($sp)
    jal CartRead
     move $a1, $v0
    lh $a0, 0x40($s0)
    jal MemoryAddress
     nop
    lw $t1, 0x28($sp)
    addiu $t0, $v0, 0x5
    sw $t0, 0x30($sp)
    lh $a0, 0x0($t1)
    jal MemoryAddress
     nop
    lui $v1, %hi(pack_header)
    addiu $v1, $v1, %lo(pack_header)
    lbu $a0, 0x4($v1)
    lw $a3, 0x0($v1)
    lw $a1, 0x30($sp)
    jal UnpackData
     move $a2, $v0
    lw $t2, 0x28($sp)
    nop
    lh $a0, 0x0($t2)
    jal MemoryAddress
     nop
    lh $a0, 0x40($s0)
    jal MemoryGive
     nop
    lw $ra, 0x1C($sp)
    sh $v0, 0x40($s0)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 800438EC FileLoad
# WHAT IT DOES: Loads a file that is not packed into a block of its own.
# HOW: Takes a block of the file's size and reads the ROM into it.
# Entry: where the file starts and ends in the ROM; the place in loaded_blocks that
#   is to hold the block's number. Exit: nothing.
.section .text.FileLoad, "ax", @progbits
.globl FileLoad
FileLoad:
    addiu $sp, $sp, -0x28
    sw $a0, 0x28($sp)
    sw $ra, 0x14($sp)
    subu $a0, $a1, $a0
    sw $a2, 0x30($sp)
    jal MemoryTake
     sw $a0, 0x18($sp)
    lw $t7, 0x30($sp)
    lui $t9, %hi(loaded_blocks)
    addiu $t9, $t9, %lo(loaded_blocks)
    sll $t8, $t7, 1
    addu $v1, $t8, $t9
    sh $v0, 0x0($v1)
    lh $a0, 0x0($v1)
    jal MemoryAddress
     nop
    lw $a0, 0x28($sp)
    lw $a2, 0x18($sp)
    jal CartRead
     move $a1, $v0
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop
